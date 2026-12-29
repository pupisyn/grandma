-- ROOMS: furnishes the whole building with GrandmaProps. Edit only.
--   require(game.ServerStorage.GrandmaV4.Tools.GrandmaRooms:Clone()).build("FO")      one room (or several, or "all")
-- Building numbers everywhere: x across, y up from the ground floor, z from the front door (-44) to the back (138).
local RS = game:GetService("ReplicatedStorage")
local tools = game.ServerStorage.GrandmaV4.Tools
local P = require(tools.GrandmaProps:Clone())
local Place = require(game.ServerStorage.GrandmaV4.Shared.GrandmaPlace:Clone())
local V, M, rgb, rad = Vector3.new, Enum.Material, Color3.fromRGB, math.rad
local O = Place.ORIGIN
local map = workspace.GrandmaGame
local R = { P = P, Place = Place, O = O, map = map, rooms = {}, V = V, rgb = rgb }
local FOLDERS = Place.AREA_FOLDERS

local function folder(parent, name) local f = parent:FindFirstChild(name) if not f then f = Instance.new("Folder") f.Name = name f.Parent = parent end return f end
R.folder = folder
-- things that hang on a wall, and how far their back is from the wall line; everything else stands on the floor
local HUNG = { portrait = 0.52, mirror = 0.52, notice = 0.52, clockwall = 0.52, blackboard = 0.52, keyrack = 0.62, wallunit = 0.54, mask = 0.52, heightchart = 0.62, rollertowel = 0.54, wreath = 0.52, valvewheel = 0.55, pipes = 0.55, curtains = 0.95, sconce = 0.52, fusebox = 0.54, codedial = 0.62, chute = 0.54, honours = 0.54, signhang = 0.52, tannoy = 0.52, departures = 0.56, firebucket = 0.62, cobweb = 0.6, spools = 0.62 }
local DEPTH = { bench = 1.6, table = 3, counter = 2.2, radiator = 0.72, bookcase = 1.3, shelves = 1.5, leaflets = 1.2, coatrail = 1.8, teabar = 2.6, crate = 1.6, barrel = 1.8, suitcase = 0.8, roundtable = 3.6, sheeted = 3, raffle = 3, cubicle = 6, hedge = 2.4, bed = 4 }
local YAW = { N = 180, S = 0, W = -90, E = 90 }

local Room = {}
Room.__index = Room
function R.room(key)
	local r = Place.ROOMS[key]
	local area = map[FOLDERS[r.area]]
	local home = folder(folder(area, "Rooms"), key)
	return setmetatable({ key = key, r = r, area = area, home = home, x1 = r.x1, x2 = r.x2, z1 = r.z1, z2 = r.z2, y = r.y, h = r.h, f = folder(home, "Furniture"), n = 0 }, Room)
end
-- anywhere else (the grounds, the lobby): its own folder and its own zero point
function R.place(area, f, key, origin) return setmetatable({ key = key, area = area, home = area, f = f, y = 0, h = 20, o = origin, x1 = 0, x2 = 0, z1 = 0, z2 = 0, n = 0 }, Room) end
-- take out the old furniture and this room's lamps. keep = { name = true } leaves some of it
function Room:clear(keep, keepLamps)
	for _, c in self.f:GetChildren() do if not (keep and keep[c.Name]) then c:Destroy() end end
	if not keepLamps then for _, l in folder(self.area, "Lamps"):GetChildren() do if l:GetAttribute("Room") == self.key then l:Destroy() end end end
	local inner = self.home:FindFirstChild("Inner") if inner then inner:Destroy() end
end
local function at(self, x, y, z, yaw, o) return CFrame.new((self.o or O) + V(x, self.y + (y or 0), z)) * CFrame.Angles(0, rad(yaw or 0), 0) * CFrame.Angles(rad(o and o.pitch or 0), 0, rad(o and o.roll or 0)) end
-- free-standing. y is measured from this room's floor
function Room:put(name, x, y, z, yaw, o)
	self.n += 1
	o = o or {}
	if o.seed == nil then o.seed = self.n * 7 + #self.key end
	return P.make(name, at(self, x, y, z, yaw, o), o.into or self.f, o)
end
-- against a wall. side = "N" (front), "S" (back), "W", "E"; t = how far along; o.y = height for things that hang
function Room:wall(name, side, t, o)
	o = o or {}
	local d = P.defs[name] or error("no prop " .. name)
	local gap = o.gap
	if not gap then
		if HUNG[name] or o.wall then gap = HUNG[name] or 0.62
		else local hit = d.hit gap = (o.d or DEPTH[name] or hit and type(hit[1]) == "number" and hit[3] or 1.6) / 2 + 0.86 end
	end
	local x, z
	if side == "N" then x, z = t, self.z1 + gap elseif side == "S" then x, z = t, self.z2 - gap elseif side == "W" then x, z = self.x1 + gap, t else x, z = self.x2 - gap, t end
	if o.at then if side == "N" or side == "S" then z = o.at + (side == "N" and gap or -gap) else x = o.at + (side == "W" and gap or -gap) end end -- some other wall's line
	return self:put(name, x, o.y or 0, z, YAW[side] + (o.turn or 0), o)
end
-- a light the fuse box can switch off (o.steady: candles and fires that stay lit)
function Room:lamp(name, x, y, z, yaw, o)
	o = o or {}
	o.into = folder(self.area, "Lamps") o.name = "Lamp"
	local m = self:put(name, x, y, z, yaw, o)
	m:SetAttribute("Room", self.key)
	if o.steady then m:SetAttribute("Steady", true) end
	return m
end
function Room:walllamp(name, side, t, o) o = o or {} o.into = folder(self.area, "Lamps") o.name = "Lamp" local m = self:wall(name, side, t, o) m:SetAttribute("Room", self.key) if o.steady then m:SetAttribute("Steady", true) end return m end
function Room:ceiling(name, x, z, o) return self:lamp(name, x, (o and o.top or self.h) - 0.5, z, 0, o) end
-- a named spot. look = the way it faces: degrees, or a point { x, z } to face
function Room:spot(name, x, y, z, look)
	local spots = folder(self.area, "Spots")
	local s = spots:FindFirstChild(name)
	if not s then s = Instance.new("Part") s.Name, s.Anchored, s.CanCollide, s.CanTouch, s.CanQuery, s.Transparency, s.Size = name, true, false, false, false, 1, V(1, 1, 1) s.Parent = spots end
	local pos = (self.o or O) + V(x, self.y + y, z)
	if type(look) == "table" then s.CFrame = CFrame.lookAt(pos, V((self.o or O).X + look[1], pos.Y, (self.o or O).Z + look[2])) elseif look then s.CFrame = CFrame.new(pos) * CFrame.Angles(0, rad(look), 0) else s.CFrame = CFrame.new(pos) * s.CFrame.Rotation end
	return s
end
-- what an invisible spot stands for (the glow goes round this)
function Room:shows(name, thing) local s = folder(self.area, "Spots"):FindFirstChild(name) if not s then return end local v = s:FindFirstChild("Shows") or Instance.new("ObjectValue") v.Name, v.Value, v.Parent = "Shows", thing, s end
function Room:box(name, x1, y1, z1, x2, y2, z2, mat, col, props, into)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.TopSurface, p.BottomSurface = name, true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size, p.Position, p.Material, p.Color = V(math.abs(x2 - x1), math.abs(y2 - y1), math.abs(z2 - z1)), (self.o or O) + V((x1 + x2) / 2, self.y + (y1 + y2) / 2, (z1 + z2) / 2), mat, col
	for k, v in props or {} do p[k] = v end
	p.Parent = into or self.f
	return p
end
-- a wall inside a room (it blocks prompts, torches and Grandma like any other wall). doors = { { from, to, height }, ... }
function Room:inner(axis, line, a1, a2, h, mat, col, doors)
	local f = folder(self.home, "Inner")
	local function piece(b1, b2, y1, y2) if b2 - b1 < 0.05 or y2 - y1 < 0.05 then return end if axis == "z" then self:box("Wall", b1, y1, line - 0.25, b2, y2, line + 0.25, mat, col, nil, f) else self:box("Wall", line - 0.25, y1, b1, line + 0.25, y2, b2, mat, col, nil, f) end end
	local from = a1
	table.sort(doors or {}, function(a, b) return a[1] < b[1] end)
	for _, d in doors or {} do
		piece(from, d[1], 0, h) piece(d[1], d[2], d[3], h) from = d[2]
		local function trim(b1, b2, y1, y2) if axis == "z" then self:box("Trim", b1, y1, line - 0.4, b2, y2, line + 0.4, M.Wood, rgb(58, 36, 26), nil, f) else self:box("Trim", line - 0.4, y1, b1, line + 0.4, y2, b2, M.Wood, rgb(58, 36, 26), nil, f) end end
		trim(d[1] - 0.4, d[1] + 0.05, 0, d[3] + 0.35) trim(d[2] - 0.05, d[2] + 0.4, 0, d[3] + 0.35) trim(d[1] + 0.05, d[2] - 0.05, d[3] - 0.05, d[3] + 0.35)
	end
	piece(from, a2, 0, h)
end
-- words painted straight on a wall
function Room:words(side, t, y, w, h, text, o) o = o or {} o.w, o.h, o.text, o.y = w, h, text, y return self:wall("signhang", side, t, o) end

for _, n in { "GrandmaRoomsA", "GrandmaRoomsB", "GrandmaRoomsC", "GrandmaRoomsD" } do local m = tools:FindFirstChild(n) if m then require(m:Clone())(R) end end
function R.build(...)
	local list = { ... }
	if list[1] == "all" then list = {} for k in R.rooms do table.insert(list, k) end table.sort(list) end
	local out = {}
	for _, key in list do
		local b = R.room(key)
		local ok, err = pcall(R.rooms[key], b)
		table.insert(out, key .. " " .. (ok and #b.f:GetDescendants() or "ERROR " .. tostring(err)))
		task.wait()
	end
	return table.concat(out, "\n")
end
return R
