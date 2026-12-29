-- HELPERS FOR BUILDING THE NEW MAP. Edit only, never used in the game.
--   local B = require(game.ServerStorage.GrandmaV4.Tools.GrandmaBuildKit:Clone())
-- All positions are "building numbers" (see GrandmaPlace): x, height above the ground floor, z. Pass real = true to B.origin(...) to build somewhere else (the lobby).
-- yaw is in degrees: 0 looks at the front of the building (-Z), 90 looks west (-X), 180 looks at the stage (+Z), -90 looks east (+X)
local SS = game:GetService("ServerStorage")
local CollectionService = game:GetService("CollectionService")
local V4 = SS.GrandmaV4
local Place = require(V4.Shared.GrandmaPlace:Clone())
local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
local B = { Place = Place, V = V, M = M, rgb = rgb, O = Place.ORIGIN }
B.TITLE, B.BODY = Font.new("rbxasset://fonts/families/RomanAntique.json"), Font.new("rbxasset://fonts/families/SpecialElite.json")

function B.origin(v) B.O = v end
function B.at(x, y, z) return B.O + V(x, y, z) end
function B.map() return workspace.GrandmaV4Map end
function B.folder(parent, name)
	local f = parent:FindFirstChild(name)
	if not f then f = Instance.new("Folder") f.Name = name f.Parent = parent end
	return f
end
function B.area(area) return B.map()[Place.AREA_FOLDERS[area]] end -- "house", "attic", "cellar", "sub", "yard"
-- the folder your furniture for one room goes in. B.room("KI")
function B.room(key) return B.folder(B.folder(B.folder(B.area(Place.ROOMS[key].area), "Rooms"), key), "Furniture") end
function B.shell(key) return B.area(Place.ROOMS[key].area).Rooms[key].Shell end -- its walls, floor, ceiling, skirting...
-- restyle a room's shell: B.style("KI", { Wall = { material, colour, "VariantName" }, Floor = {...} })
function B.style(key, looks)
	for _, p in B.shell(key):GetChildren() do
		local l = looks[p.Name]
		if l then p.Material, p.Color, p.MaterialVariant = l[1], l[2], l[3] or "" end
	end
end

function B.part(parent, name, size, cf, mat, col, props)
	local p = Instance.new(props and props.ClassName or "Part")
	p.Name, p.Anchored, p.Size, p.CFrame, p.Material, p.Color = name, true, size, cf, mat or M.SmoothPlastic, col or rgb(200, 200, 200)
	if p:IsA("Part") then p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth end
	for k, v in props or {} do if k ~= "ClassName" then p[k] = v end end
	p.Parent = parent
	return p
end
-- a box from one corner to the other
function B.box(parent, name, x1, y1, z1, x2, y2, z2, mat, col, props)
	return B.part(parent, name, V(math.abs(x2 - x1), math.abs(y2 - y1), math.abs(z2 - z1)), CFrame.new(B.at((x1 + x2) / 2, (y1 + y2) / 2, (z1 + z2) / 2)), mat, col, props)
end
-- an upright cylinder standing on (x, y, z)
function B.cyl(parent, name, radius, height, x, y, z, mat, col, props)
	local p = B.part(parent, name, V(height, radius * 2, radius * 2), CFrame.new(B.at(x, y + height / 2, z)) * CFrame.Angles(0, 0, math.pi / 2), mat, col, props)
	p.Shape = Enum.PartType.Cylinder
	return p
end
-- a ball or egg of any proportions (plain Ball parts always go round, so this uses a mesh)
function B.egg(parent, name, size, cf, mat, col, props)
	local p = B.part(parent, name, size, cf, mat, col, props)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
	return p
end

-- put a copy of an asset somewhere, standing on the floor at (x, y, z).
-- opts: scale = 1.2, height = 6 (scaled to be this tall), name, solid = "box" (one simple box round it: best for furniture), "mesh", or false
function B.put(asset, parent, x, y, z, yaw, opts)
	opts = opts or {}
	local source = V4.Assets:FindFirstChild(asset) or SS.GrandmaAssets:FindFirstChild(asset)
	assert(source, "no asset called " .. asset)
	local model = source:Clone()
	model.Name = opts.name or asset
	local _, size = model:GetBoundingBox()
	if opts.height then model:ScaleTo(model:GetScale() * opts.height / size.Y) elseif opts.scale then model:ScaleTo(model:GetScale() * opts.scale) end
	model:PivotTo(CFrame.new(B.at(x, y, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0) * (model:GetAttribute("Front") and CFrame.Angles(0, math.rad(model:GetAttribute("Front")), 0) or CFrame.identity))
	local cf
	cf, size = model:GetBoundingBox()
	-- stand it on the floor, centred on the spot (measured flat to the world, whatever way it's turned)
	local low, a, b, c, d = math.huge, math.huge, -math.huge, math.huge, -math.huge
	for _, p in model:GetDescendants() do
		if p:IsA("BasePart") then
			p.Anchored, p.CanTouch = true, false
			local e, r = p.Size / 2, p.CFrame
			local ex = math.abs(r.RightVector.X) * e.X + math.abs(r.UpVector.X) * e.Y + math.abs(r.LookVector.X) * e.Z
			local ey = math.abs(r.RightVector.Y) * e.X + math.abs(r.UpVector.Y) * e.Y + math.abs(r.LookVector.Y) * e.Z
			local ez = math.abs(r.RightVector.Z) * e.X + math.abs(r.UpVector.Z) * e.Y + math.abs(r.LookVector.Z) * e.Z
			low, a, b, c, d = math.min(low, p.Position.Y - ey), math.min(a, p.Position.X - ex), math.max(b, p.Position.X + ex), math.min(c, p.Position.Z - ez), math.max(d, p.Position.Z + ez)
		end
	end
	model:PivotTo(model:GetPivot() + V(B.O.X + x - (a + b) / 2, B.O.Y + y - low, B.O.Z + z - (c + d) / 2))
	local solid = opts.solid
	if solid == nil then solid = "box" end
	for _, p in model:GetDescendants() do if p:IsA("BasePart") then p.CanCollide = solid == "mesh" end end
	if solid == "box" then
		cf, size = model:GetBoundingBox()
		local hit = B.part(model, "Hitbox", size * V(0.92, 1, 0.92), cf, M.SmoothPlastic, rgb(255, 0, 255), { Transparency = 1, CastShadow = false, CanTouch = false })
		hit.CanQuery = true
	end
	model.Parent = parent
	return model
end
-- one mesh, many copies in a line: B.row("Chair", parent, {x,y,z}, {dx,dy,dz}, 6, yaw, opts)
function B.row(asset, parent, from, step, n, yaw, opts)
	local list = {}
	for i = 0, n - 1 do table.insert(list, B.put(asset, parent, from[1] + step[1] * i, from[2] + step[2] * i, from[3] + step[3] * i, yaw, opts)) end
	return list
end

-- a named place the scripts look for. look = the point it faces (optional)
function B.spot(area, name, x, y, z, look)
	local f = B.folder(B.area(area), "Spots")
	local p = f:FindFirstChild(name) or Instance.new("Part")
	p.Name, p.Anchored, p.Size, p.Transparency = name, true, V(1, 1, 1), 1
	p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = false, false, false, false
	local at = B.at(x, y, z)
	p.CFrame = look and CFrame.lookAt(at, B.at(look[1], y, look[3] or look[2])) or CFrame.new(at)
	p.Parent = f
	return p
end
-- something you can sit on. (x, y, z) = the middle of the top of the cushion
function B.seat(parent, x, y, z, yaw, attributes)
	local s = Instance.new("Seat")
	s.Name, s.Anchored, s.Disabled, s.Transparency, s.Size = "Sit", true, true, 1, V(1.6, 0.3, 1.5)
	s.CanCollide, s.CanTouch, s.CastShadow, s.CanQuery = false, false, false, false
	s.CFrame = CFrame.new(B.at(x, y - 0.15, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0)
	for k, v in attributes or {} do s:SetAttribute(k, v) end
	CollectionService:AddTag(s, "GrandmaSeat")
	s.Parent = parent
	return s
end
-- a lamp. Make the pretty bits yourself and pass the model, or leave it out for a bare bulb.
-- opts: colour, brightness, range, shadows (keep these few!), spot = angle (shines down), size, steady = true for candles and fires (they don't need the power), model
function B.lamp(area, room, x, y, z, opts)
	opts = opts or {}
	local model = opts.model or Instance.new("Model")
	model.Name = "Lamp"
	local bulb = B.egg(model, "Bulb", V(1, 1, 1) * (opts.size or 0.5), CFrame.new(B.at(x, y, z)), M.Neon, opts.colour or rgb(255, 214, 150), { CanCollide = false, CastShadow = false, CanTouch = false })
	local light = Instance.new(opts.spot and "SpotLight" or "PointLight")
	light.Color, light.Brightness, light.Range, light.Shadows = opts.colour or rgb(255, 206, 140), opts.brightness or 1.2, opts.range or 22, opts.shadows == true
	if opts.spot then light.Angle, light.Face = opts.spot, Enum.NormalId.Bottom end
	light.Parent = bulb
	model:SetAttribute("Room", room)
	if opts.steady then model:SetAttribute("Steady", true) end
	model.Parent = B.folder(B.area(area), "Lamps")
	return model, bulb, light
end
-- somewhere to hide. (x, y, z) is on the floor; yaw is the way you look OUT. The Body agent swaps this marker for the real wardrobe
function B.hide(area, room, name, x, y, z, yaw, kind)
	local f = B.folder(B.area(area), "HidingSpots")
	if f:FindFirstChild(name) then f[name]:Destroy() end
	local p = B.part(f, name, V(4, 8.2, 3), CFrame.new(B.at(x, y + 4.1, z)) * CFrame.Angles(0, math.rad(yaw or 0), 0), M.Neon, rgb(255, 0, 200), { Transparency = 0.6, CanQuery = false, CastShadow = false })
	p:SetAttribute("Kind", kind or "Wardrobe")
	p:SetAttribute("Room", room)
	return p
end
-- words on something. face = Enum.NormalId of the part. opts: font, colour, back (a colour), size (letters per stud, default 40), wrap
function B.sign(part, face, words, opts)
	opts = opts or {}
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.ZOffset = face, Enum.SurfaceGuiSizingMode.PixelsPerStud, opts.size or 40, opts.glow and 0 or 1, 0.01
	local l = Instance.new("TextLabel")
	l.Name, l.Size, l.BackgroundTransparency, l.TextScaled, l.TextWrapped, l.Text = "Label", UDim2.fromScale(1, 1), 1, true, true, words
	l.FontFace, l.TextColor3 = opts.font or B.BODY, opts.colour or rgb(40, 26, 20)
	if opts.back then l.BackgroundTransparency, l.BackgroundColor3 = 0, opts.back end
	l.Parent, g.Parent = g, part
	return l
end

-- CHECKS. Run this before you say you're finished: B.check({ "KI", "PA" })
function B.check(keys)
	local PF, out = game:GetService("PathfindingService"), {}
	local opened = {}
	for _, d in B.map().Doors:GetDescendants() do if d:IsA("PathfindingModifier") and not d.PassThrough then d.PassThrough = true table.insert(opened, d) end end
	task.wait(3)
	local function reach(p, r)
		local path = PF:CreatePath({ AgentRadius = r or 1.8, AgentHeight = 6, AgentCanJump = false })
		local ok = pcall(path.ComputeAsync, path, Place.at(0, 1, 90), p)
		return ok and path.Status == Enum.PathStatus.Success
	end
	for _, key in keys do
		local r = Place.ROOMS[key]
		local home, n, loose, big = B.area(r.area).Rooms[key], 0, 0, 0
		for _, d in home:GetDescendants() do
			if d:IsA("BasePart") then
				n += 1
				if not d.Anchored then loose += 1 end
			elseif d:IsA("LuaSourceContainer") then table.insert(out, key .. ": SCRIPT INSIDE " .. d:GetFullName()) end
		end
		local lights, shadows = 0, 0
		for _, l in B.area(r.area).Lamps:GetChildren() do if l:GetAttribute("Room") == key then for _, d in l:GetDescendants() do if d:IsA("Light") then lights += 1 if d.Shadows then shadows += 1 end end end end end
		table.insert(out, string.format("%s: %d parts, %d loose (must be 0), %d lights (%d with shadows)", key, n, loose, lights, shadows))
		for _, s in B.area(r.area).Spots:GetChildren() do
			if Place.roomAt(s.Position) == key and s.Name:find("^Patrol") and not reach(s.Position) then table.insert(out, key .. ": Grandma can't get to " .. s.Name) end
		end
		if not reach(r.centre + V(0, 1, 0)) then table.insert(out, key .. ": the middle of the room is blocked for Grandma (fine if there's furniture there)") end
	end
	for _, d in opened do d.PassThrough = false end
	return table.concat(out, "\n")
end
return B
