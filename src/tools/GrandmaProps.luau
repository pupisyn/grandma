-- PROPS: every piece of furniture and clutter in the game, built out of ordinary Roblox parts (no meshes). Edit only.
--   local P = require(game.ServerStorage.GrandmaV4.Tools.GrandmaProps:Clone())
--   P.make("armchair", cframe, parent, options)     cframe = where it stands on the floor. Its front looks along -Z.
-- The pieces themselves are in GrandmaPropsA, B, C and D.
local V, M, rgb, rad = Vector3.new, Enum.Material, Color3.fromRGB, math.rad
local P = { defs = {}, K = {}, TITLE = Font.new("rbxasset://fonts/families/RomanAntique.json"), BODY = Font.new("rbxasset://fonts/families/SpecialElite.json"), HAND = Font.new("rbxasset://fonts/families/IndieFlower.json") }
local K = P.K
local function k(name, mat, r, g, b, t, refl) K[name] = { mat, rgb(r, g, b), t or 0, refl or 0 } end
-- woods
k("oak", M.Wood, 134, 92, 56) k("dark", M.Wood, 62, 40, 30) k("walnut", M.Wood, 86, 58, 40) k("mahog", M.Wood, 94, 44, 30) k("pine", M.Wood, 178, 134, 86) k("planks", M.WoodPlanks, 120, 84, 56) k("oldplanks", M.WoodPlanks, 92, 70, 52) k("driftwood", M.Wood, 126, 112, 96)
-- paint
k("white", M.Wood, 224, 218, 202) k("cream", M.Wood, 216, 202, 166) k("sage", M.Wood, 116, 134, 110) k("teal", M.Wood, 54, 88, 84) k("duckegg", M.Wood, 156, 184, 180) k("redpaint", M.Wood, 142, 40, 36) k("bluepaint", M.Wood, 58, 84, 120) k("yellowpaint", M.Wood, 206, 164, 74) k("pinkpaint", M.SmoothPlastic, 178, 122, 120) k("blackpaint", M.Wood, 28, 25, 27)
-- metal
k("brass", M.Metal, 178, 138, 66, 0, 0.08) k("iron", M.Metal, 36, 36, 40) k("steel", M.Metal, 150, 152, 156, 0, 0.06) k("copper", M.Metal, 176, 98, 60, 0, 0.1) k("rust", M.CorrodedMetal, 128, 84, 62) k("silver", M.Metal, 198, 196, 190, 0, 0.16) k("lead", M.Metal, 92, 94, 98) k("enamel", M.SmoothPlastic, 230, 226, 212) k("greenmetal", M.Metal, 58, 80, 66)
-- cloth and leather
k("oxblood", M.Leather, 104, 36, 32) k("bottle", M.Leather, 40, 64, 48) k("tan", M.Leather, 148, 100, 62) k("redcloth", M.Fabric, 128, 32, 36) k("velvet", M.Fabric, 112, 18, 30) k("mustard", M.Fabric, 188, 142, 58) k("linen", M.Fabric, 216, 206, 182) k("lace", M.Fabric, 236, 230, 214) k("rose", M.Fabric, 182, 124, 128) k("navy", M.Fabric, 42, 52, 82) k("greencloth", M.Fabric, 50, 82, 62) k("greycloth", M.Fabric, 112, 112, 116) k("tweed", M.Fabric, 110, 92, 70) k("blackcloth", M.Fabric, 26, 24, 28) k("sheet", M.Fabric, 226, 224, 216) k("yarn", M.Fabric, 188, 30, 44) k("wool", M.Fabric, 206, 194, 168) k("rugred", M.Carpet, 118, 34, 36) k("ruggold", M.Carpet, 182, 142, 82) k("rugblue", M.Carpet, 46, 58, 88) k("ruggreen", M.Carpet, 58, 78, 60) k("rugcream", M.Carpet, 206, 192, 158)
-- pottery, glass, stone, paper
k("china", M.SmoothPlastic, 236, 232, 220, 0, 0.03) k("bluechina", M.SmoothPlastic, 92, 120, 158) k("clay", M.Sand, 158, 88, 58) k("glass", M.Glass, 206, 222, 220, 0.62) k("darkglass", M.Glass, 40, 48, 56, 0.2, 0.05) k("greenglass", M.Glass, 74, 120, 84, 0.4) k("amber", M.Glass, 206, 132, 44, 0.3) k("mirror", M.Glass, 176, 190, 196, 0, 0.45) k("marble", M.Marble, 212, 204, 192) k("blackmarble", M.Marble, 44, 42, 46) k("stone", M.Concrete, 132, 126, 118) k("slate", M.Slate, 70, 70, 76) k("brick", M.Brick, 126, 72, 56) k("sootbrick", M.Brick, 58, 44, 40) k("cobble", M.Cobblestone, 112, 106, 100) k("tile", M.CeramicTiles, 214, 210, 196) k("greentile", M.CeramicTiles, 58, 92, 74) k("redtile", M.CeramicTiles, 122, 50, 42)
k("paper", M.Cardboard, 226, 214, 184) k("card", M.Cardboard, 176, 140, 98) k("parcel", M.Cardboard, 150, 114, 76) k("black", M.SmoothPlastic, 20, 18, 20) k("bakelite", M.SmoothPlastic, 40, 26, 22, 0, 0.05) k("plastic", M.SmoothPlastic, 214, 206, 190) k("redplastic", M.SmoothPlastic, 172, 38, 36) k("rubber", M.Rubber, 38, 38, 40) k("wellygreen", M.Rubber, 44, 66, 48)
-- plants and food
k("leaf", M.LeafyGrass, 62, 92, 52) k("deadleaf", M.LeafyGrass, 122, 104, 66) k("soil", M.Ground, 62, 46, 36) k("bread", M.Sand, 184, 130, 76) k("cake", M.Sand, 206, 162, 104) k("icing", M.SmoothPlastic, 240, 214, 216) k("jam", M.SmoothPlastic, 146, 24, 34) k("coal", M.Basalt, 26, 25, 28) k("ash", M.Sand, 110, 106, 102)
-- things that shine
k("bulb", M.Neon, 255, 196, 120) k("flame", M.Neon, 255, 158, 62) k("ember", M.Neon, 232, 84, 30) k("redglow", M.Neon, 220, 44, 34) k("moon", M.Neon, 176, 196, 226)
P.k = k

local NONE = {}
local UP = CFrame.Angles(0, 0, math.pi / 2)
local Pen = {}
Pen.__index = Pen
function P.pen(name, cf)
	local m = Instance.new("Model")
	m.Name = name
	m.WorldPivot = cf
	return setmetatable({ m = m, cf = cf, n = 0 }, Pen)
end
function Pen:raw(class, shape, size, cf, look, o)
	o = o or NONE
	look = type(look) == "table" and look or K[look] or error("no look called " .. tostring(look))
	local q = Instance.new(class)
	self.n += 1
	local e = (self.n % 6) * 0.004 -- no two faces of one thing are ever at exactly the same depth, so nothing flickers
	if shape then q.Shape = shape end
	q.Size = V(math.max(size.X - e, 0.05), math.max(size.Y - e, 0.05), math.max(size.Z - e, 0.05))
	q.CFrame = self.cf * cf
	q.Material, q.Color, q.Transparency, q.Reflectance = look[1], o.col or look[2], o.t or look[3] or 0, look[4] or 0
	q.Anchored, q.CanTouch, q.CanCollide = true, false, o.solid == true
	q.TopSurface, q.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	q.CastShadow = o.shadow ~= false and look[1] ~= M.Neon and math.max(size.X, size.Y, size.Z) > 1.1
	q.Name = o.n or "Part"
	q.Parent = self.m
	return q
end
-- box: x and z are its middle, y is its bottom. o.r = turn it
function Pen:b(x, y, z, w, h, d, look, o) return self:raw("Part", nil, V(w, h, d), CFrame.new(x, y + h / 2, z) * (o and o.r or CFrame.identity), look, o) end
-- upright cylinder: y is its bottom, r its radius
function Pen:c(x, y, z, r, h, look, o) return self:raw("Part", Enum.PartType.Cylinder, V(h, r * 2, r * 2), CFrame.new(x, y + h / 2, z) * (o and o.r or CFrame.identity) * UP, look, o) end
-- cylinders lying along x, or along z (x, y, z is the middle)
function Pen:cx(x, y, z, r, len, look, o) return self:raw("Part", Enum.PartType.Cylinder, V(len, r * 2, r * 2), CFrame.new(x, y, z) * (o and o.r or CFrame.identity), look, o) end
function Pen:cz(x, y, z, r, len, look, o) return self:raw("Part", Enum.PartType.Cylinder, V(len, r * 2, r * 2), CFrame.new(x, y, z) * (o and o.r or CFrame.identity) * CFrame.Angles(0, math.pi / 2, 0), look, o) end
-- ball (x, y, z is the middle), and an egg of any proportions
function Pen:s(x, y, z, d, look, o) return self:raw("Part", Enum.PartType.Ball, V(d, d, d), CFrame.new(x, y, z), look, o) end
function Pen:e(x, y, z, w, h, d, look, o)
	local q = self:raw("Part", nil, V(w, h, d), CFrame.new(x, y, z) * (o and o.r or CFrame.identity), look, o)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, q
	return q
end
-- wedge: like a box with its front (-Z) edge sliced down to nothing. yaw turns it
function Pen:w(x, y, z, w, h, d, look, yaw, o) return self:raw("WedgePart", nil, V(w, h, d), CFrame.new(x, y + h / 2, z) * CFrame.Angles(0, rad(yaw or 0), 0) * (o and o.r or CFrame.identity), look, o) end
local function along(a, b)
	local d = b - a
	local up = math.abs(d.Unit.Y) > 0.99 and Vector3.xAxis or Vector3.yAxis
	return CFrame.lookAlong((a + b) / 2, d, up), d.Magnitude
end
-- a square bar, or a round rod, from one point to another
function Pen:bar(x1, y1, z1, x2, y2, z2, t, look, o)
	local cf, len = along(V(x1, y1, z1), V(x2, y2, z2))
	return self:raw("Part", nil, V(t, o and o.w or t, len), cf, look, o)
end
function Pen:rod(x1, y1, z1, x2, y2, z2, r, look, o)
	local cf, len = along(V(x1, y1, z1), V(x2, y2, z2))
	return self:raw("Part", Enum.PartType.Cylinder, V(len, r * 2, r * 2), cf * CFrame.Angles(0, math.pi / 2, 0), look, o)
end
-- a rod bent through several points { {x,y,z}, ... }
function Pen:bend(points, r, look, o)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		self:rod(a[1], a[2], a[3], b[1], b[2], b[3], r, look, o)
		if i > 1 then self:s(a[1], a[2], a[3], r * 2, look, o) end
	end
end
-- a ring lying flat (or stood up, facing the front) made of short rods
function Pen:ring(x, y, z, radius, r, look, n, stand, o)
	n = n or 12
	local function at(i)
		local a = i / n * math.pi * 2
		return stand and { x + math.cos(a) * radius, y + math.sin(a) * radius, z } or { x + math.cos(a) * radius, y, z + math.sin(a) * radius }
	end
	for i = 0, n - 1 do
		local a, b = at(i), at(i + 1)
		self:rod(a[1], a[2], a[3], b[1], b[2], b[3], r, look, o)
	end
end
-- a turned leg: fat bits and thin bits
function Pen:leg(x, z, h, r, look, y)
	y = y or 0
	self:c(x, y, z, r * 0.6, h * 0.12, look)
	self:c(x, y + h * 0.1, z, r * 0.45, h * 0.62, look)
	self:s(x, y + h * 0.3, z, r * 1.7, look)
	self:s(x, y + h * 0.68, z, r * 1.9, look)
	self:b(x, y + h * 0.7, z, r * 1.7, h * 0.3, r * 1.7, look)
end
-- the invisible box you bump into. y is its bottom
function Pen:hit(w, h, d, x, y, z)
	local q = Instance.new("Part")
	q.Name, q.Anchored, q.Transparency, q.CastShadow, q.CanTouch = "Hit", true, 1, false, false
	q.Size, q.CFrame, q.Parent = V(w, h, d), self.cf * CFrame.new(x or 0, (y or 0) + h / 2, z or 0), self.m
	return q
end
-- somewhere to sit. y is the top of the cushion
function Pen:sit(x, y, z, yaw, attributes)
	local s = Instance.new("Seat")
	s.Name, s.Anchored, s.Disabled, s.Transparency, s.Size = "Sit", true, true, 1, V(1.6, 0.3, 1.5)
	s.CanCollide, s.CanTouch, s.CastShadow, s.CanQuery = false, false, false, false
	s.CFrame = self.cf * CFrame.new(x, y - 0.15, z) * CFrame.Angles(0, rad(yaw or 0), 0)
	for n, v in attributes or NONE do s:SetAttribute(n, v) end
	s:AddTag("GrandmaSeat")
	s.Parent = self.m
	return s
end
function Pen:light(part, colour, brightness, range, shadows, class)
	local l = Instance.new(class or "PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows = colour or rgb(255, 206, 140), brightness or 0.7, range or 16, shadows == true
	l.Parent = part
	return l
end
-- words on a part
function P.words(part, face, text, o)
	o = o or NONE
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.MaxDistance = face or Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, o.px or 50, o.glow and 0 or 1, o.far or 90
	local l = Instance.new("TextLabel")
	l.Name, l.Size, l.Position, l.BackgroundTransparency, l.TextScaled, l.TextWrapped, l.Text = "Label", UDim2.fromScale(o.w or 0.9, o.h or 0.86), UDim2.fromScale((1 - (o.w or 0.9)) / 2, (1 - (o.h or 0.86)) / 2), 1, true, true, text
	l.FontFace, l.TextColor3 = o.font or P.BODY, o.col or rgb(44, 28, 22)
	if o.left then l.TextXAlignment = Enum.TextXAlignment.Left end
	l.Parent, g.Parent = g, part
	return l
end
-- a painted portrait of a nice old lady (always the same one) or a faded photo of somebody, drawn on the front of a part
function P.portrait(part, seed, o)
	o = o or NONE
	local r = Random.new(seed or 1)
	local g = Instance.new("SurfaceGui")
	g.ClipsDescendants = true g.Name, g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence, g.MaxDistance = "Portrait", Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(200, 250), 1, 60
	local function shape(x, y, w, h, col, round, rot, name)
		local f = Instance.new("Frame")
		f.Name, f.AnchorPoint, f.Position, f.Size, f.BackgroundColor3, f.BorderSizePixel, f.Rotation = name or "Paint", Vector2.new(0.5, 0.5), UDim2.fromOffset(x, y), UDim2.fromOffset(w, h), col, 0, rot or 0
		if round then local u = Instance.new("UICorner") u.CornerRadius = UDim.new(round, 0) u.Parent = f end
		f.Parent = g
		return f
	end
	local function mix(a, b, t) return a:Lerp(b, t) end
	local sepia = o.photo
	local back = shape(100, 125, 200, 250, sepia and rgb(120, 98, 72) or ({ rgb(46, 34, 26), rgb(30, 40, 36), rgb(52, 26, 26), rgb(34, 32, 46) })[r:NextInteger(1, 4)])
	local grad = Instance.new("UIGradient") grad.Rotation = 60 grad.Color = ColorSequence.new(rgb(255, 255, 255), rgb(110, 100, 90)) grad.Parent = back
	local dress = sepia and rgb(60, 46, 36) or ({ rgb(88, 60, 96), rgb(116, 50, 54), rgb(52, 76, 66), rgb(66, 62, 88) })[r:NextInteger(1, 4)]
	local skin = sepia and rgb(196, 170, 134) or rgb(224, 184, 158)
	local hair = sepia and mix(rgb(222, 206, 176), rgb(60, 44, 34), o.young and r:NextNumber(0.4, 1) or 0) or rgb(226, 224, 226)
	shape(100, 232, 170, 120, dress, 0.45)
	shape(100, 178, 52, 26, mix(rgb(240, 236, 226), dress, 0.25), 0.5)
	if not o.young then shape(100, 52, 50, 46, hair, 0.5) end -- the bun
	shape(100, 96, 112, 104, hair, 0.5)
	shape(100, 116, 82, 104, skin, 0.5)
	for _, s in { -1, 1 } do
		shape(100 + s * 45, 104, 26, 52, hair, 0.5)
		if o.noeyes then shape(100 + s * 19, 108, 20, 6, mix(skin, rgb(60, 30, 20), 0.6), 0.5)
		else
			local ball = shape(100 + s * 19, 108, 17, 12, rgb(244, 240, 230), 0.5, 0, "Eye")
			local pupil = Instance.new("Frame") pupil.Name, pupil.AnchorPoint, pupil.Position, pupil.Size, pupil.BackgroundColor3, pupil.BorderSizePixel = "Pupil", Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(7, 8), rgb(24, 18, 16), 0
			local u = Instance.new("UICorner") u.CornerRadius = UDim.new(1, 0) u.Parent = pupil pupil.Parent = ball
		end
		if not o.young then
			local ring = shape(100 + s * 19, 109, 30, 26, skin, 0.5, 0, "Glasses") ring.BackgroundTransparency = 1
			local st = Instance.new("UIStroke") st.Thickness = 2.5 st.Color = sepia and rgb(50, 38, 30) or rgb(120, 86, 40) st.Parent = ring
		end
		if not sepia then shape(100 + s * 26, 132, 20, 12, rgb(220, 140, 128), 0.5) end
	end
	shape(100, 126, 10, 16, mix(skin, rgb(120, 70, 50), 0.25), 0.5)
	-- the smile gets a bit too wide on some of them
	local wide = o.wide or (r:NextNumber() < 0.25 and 52 or 30)
	shape(100, 146, wide, wide > 40 and 7 or 5, sepia and rgb(90, 60, 46) or rgb(150, 60, 58), 0.5)
	for _, s in { -1, 1 } do shape(100 + s * wide / 2, 143, 9, 4, sepia and rgb(90, 60, 46) or rgb(150, 60, 58), 0.5, s * -38) end
	g.Parent = part
	return g
end

-- def("name", { width, height, depth } of the box you bump into (or a list of them, or false), function(pen, options) ... end)
function P.def(name, hit, f) P.defs[name] = { hit = hit, f = f } end
function P.make(name, cf, parent, o)
	local d = P.defs[name] or error("no prop called " .. tostring(name))
	o = o or {}
	local p = P.pen(o.name or name, cf)
	d.f(p, o)
	local hit = p.hitbox or d.hit
	if hit and o.solid ~= false then
		if type(hit[1]) == "table" then for _, h in hit do p:hit(table.unpack(h)) end else p:hit(table.unpack(hit)) end
	end
	p.m:SetAttribute("Prop", name)
	if o.scale then p.m:ScaleTo(o.scale) end
	p.m.Parent = parent
	return p.m, p
end
for _, n in { "GrandmaPropsA", "GrandmaPropsB", "GrandmaPropsC", "GrandmaPropsD", "GrandmaPropsE" } do
	local m = game.ServerStorage.GrandmaV4.Tools:FindFirstChild(n)
	if m then require(m:Clone())(P) end
end
return P
