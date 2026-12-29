-- BUILDS THE SHELL of the new building from a floor plan. Only used in Edit, never in the game. (Delete once the map is finished.)
local Place = require(script.Parent.Parent.Shared.GrandmaPlace)
local O = Place.ORIGIN
local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
local K = {}
local T = 0.5 -- each room has its own half of the wall

local WOOD, DARK, CREAM = rgb(92, 60, 40), rgb(58, 36, 26), rgb(222, 210, 184)
-- walls, floor, ceiling, and whether it gets wood panelling
K.FINISH = {
	GH = { M.Plaster, rgb(176, 160, 128), M.WoodPlanks, rgb(134, 92, 58), nil, nil, true },
	SG = { M.Brick, rgb(70, 52, 48), M.WoodPlanks, rgb(84, 56, 38), M.Plaster, rgb(30, 26, 28) },
	US = { M.WoodPlanks, rgb(70, 48, 34), M.Concrete, rgb(86, 80, 74) },
	DR = { M.Plaster, rgb(150, 120, 118), M.WoodPlanks, rgb(110, 76, 52), M.Plaster, CREAM, true },
	PS = { M.Brick, rgb(120, 86, 72), M.WoodPlanks, rgb(100, 70, 48), M.Plaster, rgb(180, 170, 150) },
	BS = { M.Plaster, rgb(132, 140, 120), M.CeramicTiles, rgb(120, 96, 80), M.Plaster, CREAM, true },
	WC = { M.Plaster, rgb(140, 148, 124), M.CeramicTiles, rgb(124, 98, 82), M.Plaster, CREAM, true },
	EC = { M.Plaster, rgb(140, 148, 124), M.CeramicTiles, rgb(124, 98, 82), M.Plaster, CREAM, true },
	FO = { M.Plaster, rgb(158, 134, 96), M.CeramicTiles, rgb(150, 128, 104), M.Plaster, CREAM, true },
	CL = { M.Plaster, rgb(126, 136, 128), M.WoodPlanks, rgb(116, 80, 54), M.Plaster, CREAM, true },
	OF = { M.Plaster, rgb(118, 128, 110), M.Carpet, rgb(96, 60, 50), M.Plaster, CREAM, true },
	TO = { M.CeramicTiles, rgb(196, 206, 198), M.CeramicTiles, rgb(150, 156, 150), M.Plaster, rgb(206, 204, 194) },
	KI = { M.CeramicTiles, rgb(220, 214, 196), M.CeramicTiles, rgb(168, 150, 128), M.Plaster, CREAM },
	PA = { M.Plaster, rgb(190, 180, 152), M.Slate, rgb(120, 112, 104), M.WoodPlanks, rgb(120, 92, 66) },
	SR = { M.Brick, rgb(150, 134, 120), M.Concrete, rgb(120, 114, 106), M.WoodPlanks, rgb(104, 80, 58) },
	LA = { M.Plaster, rgb(178, 184, 176), M.CeramicTiles, rgb(140, 140, 136), M.Plaster, rgb(206, 204, 194) },
	NU = { M.Plaster, rgb(168, 186, 188), M.WoodPlanks, rgb(150, 110, 74), M.Plaster, CREAM, true },
	LI = { M.Plaster, rgb(98, 72, 60), M.WoodPlanks, rgb(104, 68, 44), M.Plaster, rgb(190, 176, 146), true },
	GP = { M.Plaster, rgb(148, 92, 88), M.Carpet, rgb(104, 46, 46), M.Plaster, CREAM, true },
	GB = { M.Plaster, rgb(176, 138, 146), M.Carpet, rgb(120, 82, 84), M.Plaster, CREAM, true },
	SE = { M.Plaster, rgb(168, 160, 134), M.WoodPlanks, rgb(116, 82, 56), M.Plaster, CREAM, true },
	UL = { M.Plaster, rgb(150, 126, 92), M.WoodPlanks, rgb(112, 74, 48), M.Plaster, CREAM, true },
	BX = { M.WoodPlanks, rgb(112, 84, 60), M.WoodPlanks, rgb(98, 70, 48), M.WoodPlanks, rgb(92, 68, 48) },
	CO = { M.Plaster, rgb(130, 96, 108), M.WoodPlanks, rgb(104, 72, 50), M.Plaster, CREAM },
	AW = { M.WoodPlanks, rgb(110, 82, 58), M.WoodPlanks, rgb(94, 68, 46), M.WoodPlanks, rgb(88, 64, 44) },
	AE = { M.WoodPlanks, rgb(120, 92, 74), M.WoodPlanks, rgb(100, 74, 52), M.WoodPlanks, rgb(92, 68, 48) },
	BO = { M.Brick, rgb(110, 84, 74), M.Concrete, rgb(92, 86, 80), M.Concrete, rgb(80, 74, 70) },
	CC = { M.Brick, rgb(104, 80, 70), M.Cobblestone, rgb(88, 82, 76), M.Brick, rgb(84, 66, 58) },
	PI = { M.Cobblestone, rgb(110, 102, 92), M.Slate, rgb(84, 78, 72), M.WoodPlanks, rgb(80, 58, 42) },
	GT = { M.Brick, rgb(96, 88, 78), M.Concrete, rgb(84, 80, 74), M.Brick, rgb(76, 68, 60) },
	CG = { M.Cobblestone, rgb(92, 84, 80), M.Slate, rgb(74, 68, 66), M.WoodPlanks, rgb(66, 48, 38) },
	DN = { M.Rock, rgb(84, 72, 70), M.WoodPlanks, rgb(74, 46, 36), M.Rock, rgb(60, 52, 52) },
}

-- id, axis (x = a wall at that x, running along z), at, from, to, bottom, top, kind, extra
K.OPENINGS = {
	{ "FrontDoor", "z", -44, -6, 6, 0, 11, "double", { out = -1, locked = true } },
	{ "HallA", "z", 0, -20, -10, 0, 10, "double" }, { "HallB", "z", 0, 10, 20, 0, 10, "double" },
	{ "FoyerCloak", "x", -48, -6.5, -1, 0, 9, "door" }, { "FoyerOffice", "x", 48, -6.5, -1, 0, 9, "door" },
	{ "CloakToilets", "x", -72, -25, -19.5, 0, 9, "door" }, { "CloakCorridor", "z", 0, -69, -63, 0, 9, "arch" },
	{ "OfficeCorridor", "z", 0, 63.25, 68.75, 0, 9, "door" }, { "OfficeNursery", "x", 72, -25, -19.5, 0, 9, "door" },
	{ "HallWest1", "x", -60, 26, 34, 0, 9.5, "double" }, { "HallWest2", "x", -60, 78, 86, 0, 9.5, "double" },
	{ "HallEast1", "x", 60, 26, 34, 0, 9.5, "double" }, { "HallEast2", "x", 60, 78, 86, 0, 9.5, "double" },
	{ "Kitchen1", "x", -72, 8, 13.5, 0, 9, "door" }, { "Kitchen2", "x", -72, 36, 41.5, 0, 9, "door" },
	{ "ServingHatch", "x", -72, 18, 30, 3, 8, "hatch" }, { "KitchenPantry", "z", 46, -84, -78.5, 0, 9, "door" },
	{ "Store", "x", -72, 90, 95.5, 0, 9, "door" }, { "StoreLaundry", "z", 104, -84, -78.5, 0, 9, "door" },
	{ "Laundry", "x", -72, 129.5, 135, 0, 9, "door" },
	{ "Library1", "x", 72, 8, 13.5, 0, 9, "door" }, { "Library2", "x", 72, 32, 37.5, 0, 9, "door" },
	{ "GrandmaDoor", "x", 72, 61, 66.5, 0, 9, "door", { locked = true } }, { "ParlourBedroom", "z", 86, 82, 87.5, 0, 9, "door" },
	{ "BedroomSewing", "z", 118, 98, 103.5, 0, 9, "door" }, { "SewingDoor", "x", 72, 129.5, 135, 0, 9, "door", { locked = true } },
	{ "DressingWest", "x", -60, 104, 109.5, 0, 9, "door" }, { "DressingBack", "z", 126, -54, -48.5, 0, 9, "door" }, { "DressingStage", "x", -36, 112, 117.5, 4, 13, "arch" },
	{ "PropEast", "x", 60, 104, 109.5, 0, 9, "door" }, { "PropBack", "z", 126, 48.5, 54, 0, 9, "door" }, { "PropStage", "x", 36, 112, 117.5, 4, 13, "arch" },
	{ "Proscenium", "z", 100, -28, 28, 4, 24, "void" }, { "BackDoor", "z", 138, -33, -27.5, 0, 9, "door", { out = 1, locked = true } },
	{ "CorridorBackW", "z", 126, -72, -60, 0, 16, "void" }, { "CorridorBackE", "z", 126, 60, 72, 0, 16, "void" },
	{ "CellarDoor", "z", 76.5, -111.75, -106.25, 0, 9, "door", { locked = true } },
	-- little holes only kids can crawl through
	{ "CrawlStageFront", "z", 100, -12, -8.6, 0, 3.1, "crawl" }, { "CrawlStageBack", "z", 126, 22, 25.4, 0, 3.1, "crawl" },
	{ "CrawlToiletsKitchen", "z", 0, -106, -102.6, 0, 3.1, "crawl" }, { "CrawlNurseryLibrary", "z", 0, 102.6, 106, 0, 3.1, "crawl" },
	{ "CrawlPantryStore", "z", 70, -92, -88.6, 0, 3.1, "crawl" },
	{ "CrawlDenW", "x", -48, -31, -27.6, 0, 3.1, "crawl" }, { "CrawlDenE", "x", 48, -31, -27.6, 0, 3.1, "crawl" },
	-- upstairs
	{ "BalconySW", "z", 0, -34, -26, 17, 26, "double" }, { "BalconySE", "z", 0, 26, 34, 17, 26, "double" },
	{ "AtticDoorBox", "x", -48, -42, -36.5, 17, 26, "door", { locked = true } }, { "AtticDoorCostume", "x", 48, -42, -36.5, 17, 26, "door", { locked = true } },
	{ "Projection", "z", -14, 4, 9.5, 17, 26, "door" }, { "ProjectionWindow", "z", 0, -10, 10, 20, 26, "window", { inside = true } },
	{ "BoxAttic", "z", 0, -69, -63.5, 17, 26, "door" }, { "CostumeAttic", "z", 0, 63.5, 69, 17, 26, "door" },
	{ "AtticDoorWest", "x", -60, 38, 43.5, 17, 26, "door", { locked = true } }, { "AtticDoorEast", "x", 60, 38, 43.5, 17, 26, "door", { locked = true } },
	-- down below
	{ "BoilerPassage", "x", -72, 116, 122, -20, -11, "arch" }, { "BoilerGas", "x", -72, 131, 137, -20, -11, "arch" },
	{ "Pickle1", "z", 112, -62, -56.5, -20, -11, "door" }, { "Pickle2", "z", 112, -34, -28.5, -20, -11, "door" },
	{ "PassageCage", "x", -20, 116, 122, -20, -11, "arch" }, { "GasCage", "x", -20, 131, 137, -20, -11, "arch" },
	{ "HiddenDoor", "z", 84, -50, -42, -20, -11, "arch" }, { "CellarStairFoot", "z", 100, -112, -106, -20, -5, "void" },
	{ "HatchFoot", "z", 142, -31, -25, -20, -11, "arch" }, { "DiningStairs", "z", 60, -50, -42, -44, -27, "void" },
}
local function windows(axis, at, out, y1, y2, list, w)
	for i, a in list do table.insert(K.OPENINGS, { "Window", axis, at, a, a + w, y1, y2, "window", { out = out } }) end
end
windows("z", -44, -1, 6, 9.5, { -110, -98, -86 }, 5) windows("z", -44, -1, 3, 12, { -64, 57 }, 7) windows("z", -44, -1, 3, 12.5, { -30, -18, 10, 22 }, 8)
windows("z", -44, -1, 3, 10.5, { 80, 96 }, 8) windows("z", -44, -1, 20, 29, { -40, -22, -4, 14, 32 }, 8) windows("z", -44, -1, 20, 27, { -64, 57 }, 7)
windows("x", -114, -1, 6, 9.5, { -34, -18 }, 5) windows("x", -114, -1, 4, 11.5, { 8, 22 }, 8) windows("x", -114, -1, 5, 8, { 57 }, 3) windows("x", -114, -1, 4, 10, { 110, 124 }, 7)
windows("x", -114, -1, 18.2, 21.2, { 12, 32, 52 }, 6)
windows("x", 114, 1, 3, 10.5, { -36, -18 }, 8) windows("x", 114, 1, 3, 12, { 6, 24 }, 9) windows("x", 114, 1, 3, 11, { 47, 60, 73 }, 8) windows("x", 114, 1, 3, 10.5, { 97 }, 9) windows("x", 114, 1, 3, 9.5, { 124 }, 7)
windows("x", 114, 1, 18.2, 21.2, { 12, 32, 52 }, 6)
windows("z", 138, 1, 4, 10, { -98 }, 8) windows("z", 138, 1, 3, 11.5, { -60, -16, 8, 44 }, 8) windows("z", 138, 1, 3, 9.5, { 90 }, 7)
windows("x", -60, -1, 32.5, 40.5, { 6, 22, 38, 54, 74, 88 }, 8) windows("x", 60, 1, 32.5, 40.5, { 6, 22, 38, 54, 74, 88 }, 8) windows("z", 0, -1, 35.8, 41.6, { -6 }, 12)

K.FLOOR_HOLES = { UL = { { -47.5, -36, -34, -8 }, { 36, 47.5, -34, -8 } }, SR = { { -112, -106, 77, 94 } } }
K.CEIL_HOLES = { FO = { { -47.5, -36, -34, -8 }, { 36, 47.5, -34, -8 } } }
-- brick on the outside: axis, at, from, to, bottom, top, which way is out
K.OUTSIDE = {
	{ "z", -44, -115, -73, -1, 13, -1 }, { "z", -44, -73, 73, -1, 33, -1 }, { "z", -44, 73, 115, -1, 14, -1 },
	{ "z", 138, -115, -73, -1, 13, 1 }, { "z", 138, -73, 73, -1, 17.5, 1 }, { "z", 138, 73, 115, -1, 13, 1 },
	{ "x", -114, -44, 0, -1, 13, -1 }, { "x", -114, 0, 70, -1, 22, -1 }, { "x", -114, 70, 138, -1, 13, -1 },
	{ "x", 114, -44, 0, -1, 14, 1 }, { "x", 114, 0, 70, -1, 22, 1 }, { "x", 114, 70, 138, -1, 13, 1 },
	{ "x", -72, -44, 0, 12, 33, -1 }, { "x", 72, -44, 0, 12, 33, 1 },
	{ "z", 0, -90, -72, 12, 29, -1 }, { "z", 0, 72, 90, 12, 29, -1 }, { "z", 70, -90, -60, 11, 29, 1 }, { "z", 70, 60, 90, 11, 29, 1 },
	{ "z", 0, -114, -90, 12, 22, -1 }, { "z", 0, 90, 114, 12, 22, -1 }, { "z", 70, -114, -90, 11, 22, 1 }, { "z", 70, 90, 114, 11, 22, 1 },
	{ "x", -60, 0, 100, 16, 42, -1 }, { "x", 60, 0, 100, 16, 42, 1 }, { "z", 0, -60, 60, 32, 42, -1 },
	{ "z", 100, -61, -36, 16, 42, 1 }, { "z", 100, 36, 61, 16, 42, 1 }, { "x", -36, 100, 126, 16, 43, -1 }, { "x", 36, 100, 126, 16, 43, 1 }, { "z", 126, -37, 37, 16, 43, 1 },
}

function K.box(parent, name, x1, y1, z1, x2, y2, z2, mat, col, props)
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.TopSurface, p.BottomSurface = name, true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	p.Size = V(math.abs(x2 - x1), math.abs(y2 - y1), math.abs(z2 - z1))
	p.Position = O + V((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2)
	p.Material, p.Color = mat, col
	for k, v in props or {} do p[k] = v end
	p.Parent = parent
	return p
end
-- a rectangle with holes cut out of it, as a list of smaller rectangles
function K.cut(a1, a2, b1, b2, holes)
	local edges = { a1, a2 }
	for _, h in holes do
		if h[2] > a1 and h[1] < a2 and h[4] > b1 and h[3] < b2 then table.insert(edges, math.clamp(h[1], a1, a2)) table.insert(edges, math.clamp(h[2], a1, a2)) end
	end
	table.sort(edges)
	local out, open = {}, {}
	for i = 1, #edges - 1 do
		local e1, e2 = edges[i], edges[i + 1]
		if e2 - e1 > 0.01 then
			local mid, free = (e1 + e2) / 2, { { b1, b2 } }
			for _, h in holes do
				if h[1] < mid and h[2] > mid then
					local left = {}
					for _, f in free do
						if h[4] <= f[1] or h[3] >= f[2] then table.insert(left, f)
						else
							if h[3] > f[1] + 0.01 then table.insert(left, { f[1], h[3] }) end
							if h[4] < f[2] - 0.01 then table.insert(left, { h[4], f[2] }) end
						end
					end
					free = left
				end
			end
			local still = {}
			for _, f in free do
				local key = string.format("%.2f:%.2f", f[1], f[2])
				local o = open[key]
				if o and math.abs(o[2] - e1) < 0.01 then o[2] = e2 still[key] = o
				else local r = { e1, e2, f[1], f[2] } table.insert(out, r) still[key] = r end
			end
			open = still
		end
	end
	return out
end
-- the holes in one wall
function K.holesOn(axis, at)
	local h = {}
	for _, o in K.OPENINGS do if o[2] == axis and math.abs(o[3] - at) < 0.05 then table.insert(h, { o[4], o[5], o[6], o[7] }) end end
	return h
end
-- a box given along a wall: axis, distance across the wall (d1..d2), along it (a1..a2) and up (y1..y2)
function K.wallBox(parent, name, axis, at, d1, d2, a1, a2, y1, y2, mat, col, props)
	if axis == "x" then return K.box(parent, name, at + d1, y1, a1, at + d2, y2, a2, mat, col, props) end
	return K.box(parent, name, a1, y1, at + d1, a2, y2, at + d2, mat, col, props)
end
function K.panel(parent, name, axis, at, d1, d2, a1, a2, y1, y2, mat, col, props)
	for _, r in K.cut(a1, a2, y1, y2, K.holesOn(axis, at)) do K.wallBox(parent, name, axis, at, d1, d2, r[1], r[2], r[3], r[4], mat, col, props) end
end
-- a sloping slab. axis = the way it slopes; from (a1, y1) to (a2, y2); b1..b2 is the other way
function K.slope(parent, name, axis, a1, y1, a2, y2, b1, b2, thick, mat, col, props)
	local da, dy = a2 - a1, y2 - y1
	local p = Instance.new("Part")
	p.Name, p.Anchored, p.TopSurface, p.BottomSurface, p.Material, p.Color = name, true, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth, mat, col
	local len = math.sqrt(da * da + dy * dy)
	local ma, my, mb = (a1 + a2) / 2, (y1 + y2) / 2, (b1 + b2) / 2
	if axis == "x" then
		p.Size = V(len, thick, b2 - b1)
		p.CFrame = CFrame.new(O + V(ma, my, mb)) * CFrame.Angles(0, 0, math.atan2(dy * math.sign(da), math.abs(da)))
	else
		p.Size = V(b2 - b1, thick, len)
		p.CFrame = CFrame.new(O + V(mb, my, ma)) * CFrame.Angles(-math.atan2(dy * math.sign(da), math.abs(da)), 0, 0)
	end
	for k, v in props or {} do p[k] = v end
	p.Parent = parent
	return p
end
-- a triangle of wall in the x direction, tall end at xHigh
function K.gable(parent, name, xLow, xHigh, y1, y2, z, thick, mat, col)
	local p = Instance.new("WedgePart")
	p.Name, p.Anchored, p.Material, p.Color = name, true, mat, col
	p.Size = V(thick, y2 - y1, math.abs(xHigh - xLow))
	p.CFrame = CFrame.new(O + V((xLow + xHigh) / 2, (y1 + y2) / 2, z)) * CFrame.Angles(0, xHigh > xLow and math.pi / 2 or -math.pi / 2, 0)
	p.Parent = parent
	return p
end

function K.folder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then f = Instance.new("Folder") f.Name = name f.Parent = parent end
	return f
end
function K.areaFolder(map, area) return K.folder(map, Place.AREA_FOLDERS[area]) end

---------------------------------------------------------------- ONE ROOM
function K.room(map, key)
	local r, f = Place.ROOMS[key], K.FINISH[key]
	local home = K.folder(K.folder(K.areaFolder(map, r.area), "Rooms"), key)
	local old = home:FindFirstChild("Shell")
	if old then old:Destroy() end
	local s = Instance.new("Folder")
	s.Name = "Shell"
	local top = r.y + r.h
	local attic = key == "AW" or key == "AE"
	local sides = {
		{ "x", r.x1, 1, r.z1, r.z2 }, { "x", r.x2, -1, r.z1, r.z2 }, { "z", r.z1, 1, r.x1, r.x2 }, { "z", r.z2, -1, r.x1, r.x2 },
	}
	for _, w in sides do
		local axis, at, dir, a1, a2 = w[1], w[2], w[3], w[4], w[5]
		if attic and axis == "x" and math.abs(at) > 100 then
			K.panel(s, "Wall", axis, at, 0, dir * T, a1, a2, r.y, r.y + 5, f[1], f[2])
		elseif attic and axis == "z" then -- the roof slopes down at the outside edge
			local sign = r.x1 < 0 and -1 or 1
			K.panel(s, "Wall", axis, at, 0, dir * T, math.min(sign * 60, sign * 90), math.max(sign * 60, sign * 90), r.y, top, f[1], f[2])
			K.panel(s, "Wall", axis, at, 0, dir * T, math.min(sign * 90, sign * 114), math.max(sign * 90, sign * 114), r.y, r.y + 5, f[1], f[2])
			K.gable(s, "Wall", sign * 114, sign * 90, r.y + 5, top, at + dir * T / 2, T, f[1], f[2])
		else K.panel(s, "Wall", axis, at, 0, dir * T, a1, a2, r.y, top, f[1], f[2]) end
		local fancy = r.area == "house" or key == "UL" or key == "CO"
		if fancy and key ~= "US" and key ~= "SG" then
			K.panel(s, "Skirting", axis, at, dir * T, dir * (T + 0.22), a1, a2, r.y, r.y + 0.9, M.Wood, f[7] and DARK or WOOD)
			if key ~= "GH" then K.panel(s, "Cornice", axis, at, dir * T, dir * (T + 0.5), a1, a2, top - 1, top - 0.5, M.Plaster, CREAM) end
		end
		if f[7] then
			K.panel(s, "Panelling", axis, at, dir * T, dir * (T + 0.1), a1, a2, r.y + 0.9, r.y + 4.6, M.Wood, WOOD)
			K.panel(s, "DadoRail", axis, at, dir * T, dir * (T + 0.32), a1, a2, r.y + 4.6, r.y + 4.95, M.Wood, DARK)
		end
	end
	if key == "SG" then K.box(s, "Floor", r.x1, 3.4, r.z1, r.x2, 4, r.z2, f[3], f[4])
	else
		for _, c in K.cut(r.x1, r.x2, r.z1, r.z2, K.FLOOR_HOLES[key] or {}) do K.box(s, "Floor", c[1], r.y - 1, c[3], c[2], r.y, c[4], f[3], f[4]) end
	end
	if key ~= "GH" and key ~= "US" then
		if attic then
			local sign = r.x1 < 0 and -1 or 1
			K.box(s, "Ceiling", math.min(sign * 60, sign * 90), top - 0.5, r.z1, math.max(sign * 60, sign * 90), top, r.z2, f[5], f[6])
			K.slope(s, "Ceiling", "x", sign * 114, r.y + 4.8, sign * 90, top - 0.25, r.z1, r.z2, 0.5, f[5], f[6])
		else
			for _, c in K.cut(r.x1, r.x2, r.z1, r.z2, K.CEIL_HOLES[key] or {}) do K.box(s, "Ceiling", c[1], top - 0.5, c[3], c[2], top, c[4], f[5], f[6]) end
		end
	end
	s.Parent = home
	return s
end

---------------------------------------------------------------- FRAMES, DOORS AND WINDOWS
local function hingeFrame(axis, at, a, y, along) -- X runs along the door from its hinge
	local pos = O + (axis == "x" and V(at, y, a) or V(a, y, at))
	local right = (axis == "x" and V(0, 0, 1) or V(1, 0, 0)) * along
	return CFrame.fromMatrix(pos, right, V(0, 1, 0), right:Cross(V(0, 1, 0)))
end
local function leaf(parent, name, hinge, w, h, side)
	local model = Instance.new("Model")
	model.Name = name
	local function bit(n, size, at, mat, col, props)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Size, p.CFrame, p.Material, p.Color, p.TopSurface, p.BottomSurface = n, true, size, hinge * CFrame.new(at), mat, col, Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		p.CanCollide, p.CanTouch = n == "Slab", false
		for k, v in props or {} do p[k] = v end
		p.Parent = model
		return p
	end
	local slab = bit("Slab", V(w, h, 0.28), V(w / 2, h / 2, 0), M.Wood, rgb(82, 52, 36))
	for _, z in { -0.18, 0.18 } do
		for _, row in { { 0.75, h * 0.4 }, { h * 0.4 + 0.7, h - 0.8 } } do
			for _, col in { { 0.6, w / 2 - 0.25 }, { w / 2 + 0.25, w - 0.6 } } do
				bit("Panel", V(col[2] - col[1], row[2] - row[1], 0.1), V((col[1] + col[2]) / 2, (row[1] + row[2]) / 2, z), M.Wood, rgb(100, 66, 46))
			end
		end
		bit("HandlePlate", V(0.32, 1, 0.06), V(w - 0.5, 3.3, z * 1.15), M.Metal, rgb(150, 116, 60))
		bit("Handle", V(0.34, 0.34, 0.34), V(w - 0.5, 3.4, z * 2.3), M.Metal, rgb(186, 146, 74), { Shape = Enum.PartType.Ball })
	end
	model.PrimaryPart = slab
	local pass = Instance.new("PathfindingModifier") -- she can walk through a shut door (it opens for her), but not a locked one
	pass.Label, pass.PassThrough, pass.Parent = "Door", true, slab
	slab.PivotOffset = slab.CFrame:ToObjectSpace(hinge)
	model:SetAttribute("Closed", hinge)
	model:SetAttribute("Side", side)
	model.Parent = parent
	return model
end
function K.opening(map, o)
	local id, axis, at, a1, a2, y1, y2, kind, x = o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8], o[9] or {}
	if kind == "void" then return end
	local d1, d2 = -T, T
	if x.out == -1 then d1 = -1 elseif x.out == 1 then d2 = 1 end
	if axis == "z" and at == 76.5 or axis == "z" and at == -14 then d1, d2 = -0.25, 0.25 end
	local frames = K.folder(map, "Frames")
	local f = Instance.new("Model")
	f.Name = id .. "Frame"
	local mat, col = M.Wood, kind == "window" and rgb(196, 184, 160) or DARK
	if kind == "crawl" then col = rgb(74, 52, 38) end
	local j, trim = kind == "crawl" and 0.18 or 0.3, kind == "crawl" and 0.35 or 0.6
	K.wallBox(f, "Jamb", axis, at, d1 - 0.1, d2 + 0.1, a1, a1 + j, y1, y2, mat, col)
	K.wallBox(f, "Jamb", axis, at, d1 - 0.1, d2 + 0.1, a2 - j, a2, y1, y2, mat, col)
	K.wallBox(f, "Head", axis, at, d1 - 0.1, d2 + 0.1, a1 + j, a2 - j, y2 - j, y2, mat, col)
	for _, face in { { d2, d2 + 0.16 }, { d1 - 0.16, d1 } } do
		local low = kind == "window" and y1 - 0.2 or y1
		K.wallBox(f, "Trim", axis, at, face[1], face[2], a1 - trim, a1, low, y2 + trim, mat, col)
		K.wallBox(f, "Trim", axis, at, face[1], face[2], a2, a2 + trim, low, y2 + trim, mat, col)
		K.wallBox(f, "Trim", axis, at, face[1], face[2], a1, a2, y2, y2 + trim, mat, col)
	end
	if kind == "window" or kind == "hatch" then K.wallBox(f, "Sill", axis, at, d1 - 0.35, d2 + (kind == "hatch" and 0.9 or 0.6), a1 - 0.6, a2 + 0.6, y1 - 0.3, y1, mat, col) end
	f:SetAttribute("Opening", id)
	f.Parent = frames
	if kind == "window" then
		local w = Instance.new("Model")
		w.Name = "Window"
		local mid = (d1 + d2) / 2
		local out = x.out or 1
		local glass = K.wallBox(w, x.inside and "InnerGlass" or "MoonGlass", axis, at, mid - 0.06, mid + 0.06, a1 + j, a2 - j, y1, y2 - j, M.Glass, rgb(96, 116, 168), { Transparency = 0.45, Reflectance = 0.05, CastShadow = false })
		local nx, ny = math.max(1, math.floor((a2 - a1) / 2.6 + 0.5)), math.max(1, math.floor((y2 - y1) / 2.8 + 0.5))
		for i = 1, nx - 1 do local a = a1 + (a2 - a1) * i / nx K.wallBox(w, "Bar", axis, at, mid - 0.14, mid + 0.14, a - 0.11, a + 0.11, y1, y2 - j, mat, col) end
		for i = 1, ny - 1 do local y = y1 + (y2 - y1) * i / ny K.wallBox(w, "Bar", axis, at, mid - 0.13, mid + 0.13, a1 + j, a2 - j, y - 0.11, y + 0.11, mat, col) end
		local inward = (axis == "x" and V(1, 0, 0) or V(0, 0, 1)) * -out
		w.PrimaryPart = glass
		w:SetAttribute("Inward", inward) -- points into the room
		w:SetAttribute("Room", (Place.roomAt(glass.Position + inward * 3)) or "")
		w.Parent = K.folder(map, "Windows")
	elseif kind == "door" or kind == "double" then
		local d = Instance.new("Model")
		d.Name = id
		local w, h = a2 - a1 - 0.6 - 0.08, y2 - y1 - 0.3 - 0.08
		if kind == "double" then
			leaf(d, "LeafL", hingeFrame(axis, at, a1 + 0.34, y1 + 0.04, 1), w / 2 - 0.02, h, 1)
			leaf(d, "LeafR", hingeFrame(axis, at, a2 - 0.34, y1 + 0.04, -1), w / 2 - 0.02, h, -1)
		else leaf(d, "LeafL", hingeFrame(axis, at, a1 + 0.34, y1 + 0.04, 1), w, h, 1) end
		for _, p in d:GetDescendants() do if p:IsA("PathfindingModifier") then p.PassThrough = not x.locked end end
		d:SetAttribute("Locked", x.locked == true)
		d:SetAttribute("StartsLocked", x.locked == true)
		local mid = O + (axis == "x" and V(at, y1 + 3.4, (a1 + a2) / 2) or V((a1 + a2) / 2, y1 + 3.4, at))
		local n = axis == "x" and V(3, 0, 0) or V(0, 0, 3)
		d:SetAttribute("Centre", mid)
		d:SetAttribute("RoomA", (Place.roomAt(mid - n)) or "outside")
		d:SetAttribute("RoomB", (Place.roomAt(mid + n)) or "outside")
		d.Parent = K.folder(map, "Doors")
	end
end

---------------------------------------------------------------- STAIRS
-- along z (or x) from (a1, y1) up or down to (a2, y2), b1..b2 wide. A smooth ramp you can't see does the walking
function K.stairs(parent, name, axis, a1, y1, a2, y2, b1, b2, mat, col, open)
	local model = Instance.new("Model")
	model.Name = name
	local da, dy = a2 - a1, y2 - y1
	local n = math.max(2, math.floor(math.abs(dy) / 0.8 + 0.5))
	local up = dy > 0
	for i = 1, n do
		local s, e = a1 + da * (i - 1) / n, a1 + da * i / n
		local y = up and y1 + dy * i / n or y1 + dy * (i - 1) / n
		if not up and i == 1 then y = y1 end
		local bottom = y - (open and 0.9 or 1.6)
		if axis == "z" then
			K.box(model, "Step", b1, bottom, s, b2, y - 0.14, e, mat, col, { CanCollide = false })
			K.box(model, "Tread", b1, y - 0.14, s - 0.12 * math.sign(da) * (up and 1 or 0), b2, y, e + 0.12 * math.sign(da) * (up and 0 or 1), M.Wood, rgb(116, 78, 52), { CanCollide = false })
		else
			K.box(model, "Step", s, bottom, b1, e, y - 0.14, b2, mat, col, { CanCollide = false })
			K.box(model, "Tread", s - 0.12 * math.sign(da) * (up and 1 or 0), y - 0.14, b1, e + 0.12 * math.sign(da) * (up and 0 or 1), y, b2, M.Wood, rgb(116, 78, 52), { CanCollide = false })
		end
	end
	local ramp = K.slope(model, "Ramp", axis, a1, y1 - 0.2, a2, y2 - 0.2, b1, b2, 0.4, M.SmoothPlastic, rgb(255, 0, 255), { Transparency = 1, CastShadow = false })
	model.Parent = parent
	return model
end
-- a solid, panelled rail you can just see over if you're four feet tall
function K.parapet(parent, axis, at, a1, a2, y, h)
	K.wallBox(parent, "Parapet", axis, at, -0.2, 0.2, a1, a2, y, y + h, M.Wood, WOOD)
	K.wallBox(parent, "ParapetCap", axis, at, -0.38, 0.38, a1 - 0.1, a2 + 0.1, y + h, y + h + 0.28, M.Wood, DARK)
end
-- planks nailed across a doorway
function K.boards(map, name, id)
	for _, o in K.OPENINGS do
		if o[1] == id then
			local model = Instance.new("Model")
			model.Name = name
			local rng = Random.new(#name * 7 + o[4])
			for i = 0, math.floor((o[7] - o[6]) / 1.9) do
				local y = o[6] + 1 + i * 1.9
				local p = K.wallBox(model, "Plank", o[2], o[3], 0.55, 0.85, o[4] - 0.8, o[5] + 0.8, y - 0.62, y + 0.62, M.WoodPlanks, rgb(118, 88, 60))
				p.CFrame *= o[2] == "x" and CFrame.Angles(math.rad(rng:NextNumber(-5, 5)), 0, 0) or CFrame.Angles(0, 0, math.rad(rng:NextNumber(-5, 5)))
			end
			model.Parent = K.areaFolder(map, "house")
			return model
		end
	end
end
K.Place, K.O, K.WOOD, K.DARK, K.CREAM = Place, O, WOOD, DARK, CREAM
return K
