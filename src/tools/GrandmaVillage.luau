-- THE VILLAGE: everything added to the old lobby (cobbles, road, street, chapel, tea hut, forest). Edit only.
-- require(this:Clone()).build() throws the last one away and builds it again. The old lobby itself is never touched here.
local SS = game:GetService("ServerStorage")
local V = {}
local M = Enum.Material
local rgb = Color3.fromRGB
local G = 6 -- ground level
local LIT, DARK = rgb(255, 176, 92), rgb(16, 20, 32)
local GLOW = rgb(214, 122, 52) -- lit windows (neon looks brighter than its colour)
local WOOD, WHITE, STONE = rgb(58, 40, 30), rgb(196, 188, 170), rgb(120, 114, 106)

local function part(parent, name, cf, size, mat, col, solid)
	local p = Instance.new("Part")
	p.Name, p.Size, p.CFrame, p.Material, p.Color = name, size, cf, mat, col
	p.Anchored, p.CanCollide, p.TopSurface, p.BottomSurface = true, solid == true, 0, 0
	p.CastShadow = size.Magnitude > 3
	p.Parent = parent
	return p
end
local function wedge(parent, cf, size, mat, col)
	local p = Instance.new("WedgePart")
	p.Name, p.Size, p.CFrame, p.Material, p.Color, p.Anchored, p.CanCollide = "Gable", size, cf, mat, col, true, false
	p.Parent = parent
	return p
end
local function words(p, face, text, col, font)
	local g = Instance.new("SurfaceGui")
	g.Face, g.PixelsPerStud, g.SizingMode, g.LightInfluence = face, 40, Enum.SurfaceGuiSizingMode.PixelsPerStud, 0.7
	local l = Instance.new("TextLabel")
	l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextColor3, l.TextScaled = UDim2.fromScale(0.92, 0.8), UDim2.fromScale(0.04, 0.1), 1, text, col, true
	l.Font = font or Enum.Font.Garamond
	l.Parent = g
	g.Parent = p
end
local function light(p, col, bright, range)
	local l = Instance.new("PointLight")
	l.Color, l.Brightness, l.Range, l.Shadows = col, bright, range, false
	l.Parent = p
end

-- a window: frame, sill, bars, curtains, lit or dark
local function window(f, cf, x, y, w, h, lit, frame, someone)
	part(f, "WinFrame", cf * CFrame.new(x, y, -0.1), Vector3.new(w + 0.6, h + 0.6, 0.3), M.Wood, frame)
	local g = part(f, "WinGlass", cf * CFrame.new(x, y, -0.2), Vector3.new(w, h, 0.2), lit and M.Neon or M.Glass, lit and GLOW or DARK)
	if lit then g.Transparency = 0.35 end
	part(f, "Bar", cf * CFrame.new(x, y, -0.32), Vector3.new(0.16, h, 0.12), M.Wood, frame)
	part(f, "Bar", cf * CFrame.new(x, y + h * 0.12, -0.32), Vector3.new(w, 0.16, 0.12), M.Wood, frame)
	part(f, "Sill", cf * CFrame.new(x, y - h / 2 - 0.35, -0.4), Vector3.new(w + 1, 0.3, 0.9), M.Concrete, STONE)
	part(f, "Lintel", cf * CFrame.new(x, y + h / 2 + 0.6, -0.08), Vector3.new(w + 1.2, 0.8, 0.3), M.Concrete, STONE)
	if lit then
		for _, s in { -1, 1 } do part(f, "Curtain", cf * CFrame.new(x + s * (w / 2 - w * 0.11), y, -0.31), Vector3.new(w * 0.2, h, 0.06), M.Fabric, rgb(110, 44, 40)) end
	end
	if someone then -- somebody big, standing very still, looking out
		part(f, "Silhouette", cf * CFrame.new(x, y - h * 0.24, -0.31), Vector3.new(w * 0.4, h * 0.5, 0.04), M.SmoothPlastic, rgb(14, 9, 8))
		local head = part(f, "SilhouetteHead", cf * CFrame.new(x, y + h * 0.13, -0.31), Vector3.new(0.04, h * 0.28, h * 0.28), M.SmoothPlastic, rgb(14, 9, 8))
		head.Shape = Enum.PartType.Cylinder
		head.CFrame = cf * CFrame.new(x, y + h * 0.13, -0.31) * CFrame.Angles(0, math.rad(90), 0)
	end
end
local function door(f, cf, x, col, frame)
	part(f, "DoorFrame", cf * CFrame.new(x, 3.95, -0.12), Vector3.new(4.6, 7.9, 0.4), M.Wood, frame)
	part(f, "Door", cf * CFrame.new(x, 3.6, -0.3), Vector3.new(3.7, 7, 0.3), M.Wood, col)
	for _, px in { -0.85, 0.85 } do
		part(f, "Panel", cf * CFrame.new(x + px, 5, -0.47), Vector3.new(1.2, 2.8, 0.1), M.Wood, col:Lerp(Color3.new(), 0.25))
		part(f, "Panel", cf * CFrame.new(x + px, 1.9, -0.47), Vector3.new(1.2, 2, 0.1), M.Wood, col:Lerp(Color3.new(), 0.25))
	end
	local k = part(f, "Knob", cf * CFrame.new(x + 1.4, 3.4, -0.6), Vector3.new(0.35, 0.35, 0.35), M.Metal, rgb(170, 130, 60))
	k.Shape = Enum.PartType.Ball
	part(f, "Letterbox", cf * CFrame.new(x, 3.4, -0.5), Vector3.new(1, 0.3, 0.08), M.Metal, rgb(170, 130, 60))
	part(f, "Step", cf * CFrame.new(x, 0.2, -1), Vector3.new(5, 0.4, 1.8), M.Concrete, STONE, true)
end
local function shopfront(f, cf, x, w, text, col, lit)
	part(f, "ShopFrame", cf * CFrame.new(x, 3.9, -0.15), Vector3.new(w, 7.8, 0.5), M.Wood, col)
	part(f, "StallRiser", cf * CFrame.new(x, 1, -0.35), Vector3.new(w, 2, 0.5), M.Wood, col:Lerp(Color3.new(), 0.3))
	local g = part(f, "ShopGlass", cf * CFrame.new(x, 4.4, -0.35), Vector3.new(w - 1.2, 4.6, 0.3), lit and M.Neon or M.Glass, lit and GLOW or DARK)
	if lit then g.Transparency = 0.4 end
	for i = 1, math.floor(w / 3) - 1 do part(f, "Bar", cf * CFrame.new(x - w / 2 + 0.6 + (w - 1.2) * i / math.floor(w / 3), 4.4, -0.55), Vector3.new(0.2, 4.6, 0.12), M.Wood, col) end
	local s = part(f, "Fascia", cf * CFrame.new(x, 8.3, -0.45), Vector3.new(w + 0.8, 1.7, 0.7), M.Wood, col:Lerp(Color3.new(), 0.45))
	words(s, Enum.NormalId.Front, text, rgb(226, 200, 140))
end

-- a whole house. cf = the middle of its front, at the ground, looking out at the street
local function house(parent, name, cf, w, d, h, o)
	local f = Instance.new("Model")
	f.Name = name
	local a = math.rad(o.pitch or 44)
	local rise = d / 2 * math.tan(a)
	part(f, "Body", cf * CFrame.new(0, h / 2, d / 2), Vector3.new(w, h, d), o.mat or M.Brick, o.col, true)
	part(f, "Plinth", cf * CFrame.new(0, 0.6, d / 2), Vector3.new(w + 0.5, 1.2, d + 0.5), M.Concrete, STONE)
	part(f, "Eaves", cf * CFrame.new(0, h - 0.3, -0.35), Vector3.new(w + 0.6, 0.6, 0.7), M.Wood, o.frame)
	wedge(f, cf * CFrame.new(0, h + rise / 2, d / 4), Vector3.new(w, rise, d / 2), o.mat or M.Brick, o.col)
	wedge(f, cf * CFrame.new(0, h + rise / 2, d * 3 / 4) * CFrame.Angles(0, math.pi, 0), Vector3.new(w, rise, d / 2), o.mat or M.Brick, o.col)
	local over, len = 1, (d / 2 + 1) / math.cos(a)
	local mid = (d / 2 - over) / 2
	part(f, "Roof", cf * CFrame.new(0, h + math.tan(a) * mid + 0.3, mid) * CFrame.Angles(-a, 0, 0), Vector3.new(w + 1.2, 0.6, len), M.RoofShingles, o.roof or rgb(52, 50, 56))
	part(f, "Roof", cf * CFrame.new(0, h + math.tan(a) * mid + 0.3, d - mid) * CFrame.Angles(a, 0, 0), Vector3.new(w + 1.2, 0.6, len), M.RoofShingles, o.roof or rgb(52, 50, 56))
	part(f, "Ridge", cf * CFrame.new(0, h + rise + 0.45, d / 2), Vector3.new(w + 1.4, 0.5, 0.9), M.Slate, rgb(40, 38, 44))
	for _, s in o.chimneys or { 1 } do
		part(f, "Chimney", cf * CFrame.new(s * (w / 2 - 2), h + rise + 0.6, d / 2), Vector3.new(2.6, 6, 2.2), M.Brick, rgb(92, 54, 44))
		part(f, "ChimneyCap", cf * CFrame.new(s * (w / 2 - 2), h + rise + 3.7, d / 2), Vector3.new(3.1, 0.5, 2.7), M.Concrete, STONE)
		for _, px in { -0.6, 0.6 } do
			local pot = part(f, "Pot", cf * CFrame.new(s * (w / 2 - 2) + px, h + rise + 4.6, d / 2) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(1.4, 0.8, 0.8), M.Sand, rgb(130, 74, 52))
			pot.Shape = Enum.PartType.Cylinder
			if o.smoke and px > 0 then
				local e = Instance.new("ParticleEmitter")
				e.Texture, e.Rate, e.Lifetime, e.Speed, e.SpreadAngle = "rbxasset://textures/particles/smoke_main.dds", 3, NumberRange.new(6, 9), NumberRange.new(1.5, 2.5), Vector2.new(8, 8)
				e.EmissionDirection, e.Color, e.LightInfluence = Enum.NormalId.Right, ColorSequence.new(rgb(120, 122, 130)), 0.6
				e.Size, e.Transparency = NumberSequence.new(1, 7), NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.8), NumberSequenceKeypoint.new(1, 1) })
				e.Acceleration = Vector3.new(0.4, 0.2, 0)
				e.Parent = pot
			end
		end
	end
	for _, s in { -1, 1 } do -- corner stones
		for i = 0, math.floor(h / 1.6) - 1 do part(f, "Quoin", cf * CFrame.new(s * (w / 2 - (i % 2 == 0 and 0.6 or 0.4)), 1.9 + i * 1.6, -0.04), Vector3.new(i % 2 == 0 and 1.3 or 0.9, 1.4, 0.3), M.Concrete, STONE:Lerp(WHITE, 0.15)) end
	end
	local pipe = part(f, "Drainpipe", cf * CFrame.new(-w / 2 + 1.7, h / 2, -0.3) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(h, 0.35, 0.35), M.Metal, rgb(28, 28, 30))
	pipe.Shape = Enum.PartType.Cylinder
	for _, q in o.windows or {} do window(f, cf, q[1], q[2], q[3], q[4], q[5], o.frame, q[6]) end
	if o.shop then shopfront(f, cf, o.shop[1], o.shop[2], o.shop[3], o.shop[4], o.shop[5]) end
	if o.door then door(f, cf, o.door[1], o.door[2], o.frame) end
	if o.lamp then
		part(f, "LampArm", cf * CFrame.new(o.lamp, 8.7, -0.7), Vector3.new(0.15, 0.15, 1.3), M.Metal, rgb(24, 24, 26))
		light(part(f, "LampGlass", cf * CFrame.new(o.lamp, 8.2, -1.3), Vector3.new(0.6, 0.9, 0.6), M.Neon, LIT), LIT, 0.9, 16)
	end
	if o.hanging then
		part(f, "SignPole", cf * CFrame.new(o.hanging[1], 13, -1.7), Vector3.new(0.2, 0.2, 3.6), M.Metal, rgb(24, 24, 26))
		local s = part(f, "HangingSign", cf * CFrame.new(o.hanging[1], 11.2, -2), Vector3.new(0.3, 3.2, 2.8), M.Wood, rgb(40, 24, 22))
		words(s, Enum.NormalId.Left, o.hanging[2], rgb(226, 200, 140))
		words(s, Enum.NormalId.Right, o.hanging[2], rgb(226, 200, 140))
	end
	f.Parent = parent
	return f
end

local function chapel(parent, cf)
	local f = Instance.new("Model")
	f.Name = "Chapel"
	local grey, slate = rgb(104, 100, 94), rgb(46, 46, 54)
	part(f, "Nave", cf * CFrame.new(0, 7, 22), Vector3.new(16, 14, 28), M.Cobblestone, grey, true)
	local a = math.rad(54)
	local rise = 8 * math.tan(a)
	for _, s in { -1, 1 } do
		wedge(f, cf * CFrame.new(s * 4, 14 + rise / 2, 22) * CFrame.Angles(0, math.rad(-90 * s), 0) * CFrame.Angles(0, math.pi, 0), Vector3.new(28, rise, 8), M.Cobblestone, grey)
		part(f, "Roof", cf * CFrame.new(s * 4.3, 14 + rise / 2 + 0.1, 22) * CFrame.Angles(0, 0, -s * a), Vector3.new(9 / math.cos(a), 0.6, 29.4), M.Slate, slate)
	end
	part(f, "Tower", cf * CFrame.new(0, 15, 4), Vector3.new(10, 30, 10), M.Cobblestone, grey:Lerp(Color3.new(), 0.08), true)
	part(f, "Band", cf * CFrame.new(0, 17, 4), Vector3.new(10.6, 0.7, 10.6), M.Concrete, STONE)
	part(f, "Band", cf * CFrame.new(0, 29.8, 4), Vector3.new(11.2, 1, 11.2), M.Concrete, STONE)
	for i = 0, 3 do -- the spire
		local w = Instance.new("CornerWedgePart")
		w.Name, w.Anchored, w.CanCollide, w.Material, w.Color, w.Size = "Spire", true, false, M.Slate, slate, Vector3.new(5.2, 20, 5.2)
		w.CFrame = cf * CFrame.new(0, 40.3, 4) * CFrame.Angles(0, math.rad(90 * i), 0) * CFrame.new(-2.6, 0, 2.6)
		w.Parent = f
	end
	part(f, "CrossV", cf * CFrame.new(0, 52, 4), Vector3.new(0.35, 4, 0.35), M.Metal, rgb(30, 30, 32))
	part(f, "CrossH", cf * CFrame.new(0, 52.8, 4), Vector3.new(2, 0.35, 0.35), M.Metal, rgb(30, 30, 32))
	part(f, "DoorArch", cf * CFrame.new(0, 4.6, -1.1), Vector3.new(6.4, 9.2, 0.6), M.Concrete, STONE)
	part(f, "Door", cf * CFrame.new(0, 4.2, -1.3), Vector3.new(5, 8.2, 0.5), M.WoodPlanks, rgb(48, 32, 26))
	for _, s in { -1, 1 } do part(f, "Hinge", cf * CFrame.new(s * 1.5, 6.4, -1.6), Vector3.new(1.8, 0.25, 0.1), M.Metal, rgb(24, 24, 26)) end
	-- the belfry: louvres on each side, one of them glowing a bit
	for i = 0, 3 do
		local side = cf * CFrame.new(0, 24, 4) * CFrame.Angles(0, math.rad(90 * i), 0)
		part(f, "Louvre", side * CFrame.new(0, 0, -5.05), Vector3.new(4, 7, 0.3), M.Wood, rgb(18, 14, 14))
		for k = -3, 3 do part(f, "Slat", side * CFrame.new(0, k * 0.95, -5.2) * CFrame.Angles(math.rad(35), 0, 0), Vector3.new(4, 0.15, 0.7), M.Wood, rgb(52, 42, 36)) end
	end
	-- a tall coloured window over the door
	part(f, "RoseFrame", cf * CFrame.new(0, 12.7, -1.05), Vector3.new(4.4, 6, 0.4), M.Concrete, STONE)
	part(f, "Stained", cf * CFrame.new(0, 12.7, -1.24), Vector3.new(3.4, 5, 0.12), M.Neon, rgb(150, 70, 34)).Transparency = 0.3
	part(f, "StainedMiddle", cf * CFrame.new(0, 12.9, -1.29), Vector3.new(1, 3.4, 0.1), M.Neon, rgb(120, 30, 30)).Transparency = 0.3
	for x = -1, 1 do part(f, "Lead", cf * CFrame.new(x * 0.85, 12.7, -1.36), Vector3.new(0.12, 5, 0.08), M.Metal, rgb(20, 18, 18)) end
	for y = -2, 2 do part(f, "Lead", cf * CFrame.new(0, 12.7 + y, -1.36), Vector3.new(3.4, 0.1, 0.08), M.Metal, rgb(20, 18, 18)) end
	for _, s in { -1, 1 } do
		for i = 0, 3 do
			part(f, "Buttress", cf * CFrame.new(s * 8.6, 4.5, 11 + i * 7), Vector3.new(1.6, 9, 1.6), M.Cobblestone, grey)
			if i < 3 then local g = part(f, "SideWindow", cf * CFrame.new(s * 8.05, 7.5, 14.5 + i * 7), Vector3.new(0.3, 7, 2.4), M.Neon, GLOW:Lerp(rgb(90, 30, 40), 0.5)) g.Transparency = 0.4 end
		end
	end
	f.Parent = parent
end

-- the ground: proper cobbles, kerbs, a road
local function ground(f)
	local cob, kerb = rgb(112, 106, 100), rgb(140, 134, 124)
	local function slab(name, x1, x2, z1, z2, y, mat, col) return part(f, name, CFrame.new((x1 + x2) / 2, y - 0.5, (z1 + z2) / 2), Vector3.new(x2 - x1, 1, z2 - z1), mat, col, true) end
	slab("Plaza", 353, 449, -59, -28, G + 0.1, M.Cobblestone, cob)
	slab("Square", 376, 424, -28, 27, G + 0.1, M.Cobblestone, cob)
	slab("SouthPath", 391, 409, 27, 52, G + 0.1, M.Cobblestone, cob)
	slab("GardenPath", 424, 494, -3, 11, G + 0.1, M.Cobblestone, cob)
	slab("GravePath", 354, 376, -5, 5, G + 0.08, M.Cobblestone, cob:Lerp(rgb(70, 84, 60), 0.3))
	slab("NorthPavement", 313, 487, 49.5, 53.5, G + 0.22, M.Pavement, rgb(118, 114, 110))
	slab("SouthPavement", 313, 487, 67.5, 77, G + 0.22, M.Pavement, rgb(118, 114, 110))
	slab("Road", 236, 487, 54, 67, G + 0.05, M.Asphalt, rgb(58, 58, 62))
	for x = 313, 484, 6 do
		slab("Kerb", x + 0.05, x + 5.95, 53.5, 54.2, G + 0.4, M.Concrete, kerb)
		slab("Kerb", x + 0.05, x + 5.95, 66.8, 67.5, G + 0.4, M.Concrete, kerb)
	end
	for x = 318, 480, 12 do slab("Line", x, x + 6, 60.3, 60.7, G + 0.09, M.SmoothPlastic, rgb(190, 186, 170)) end
	for _, q in f:GetChildren() do -- bare earth underneath, so no grass grows up through the stones
		if q.Name ~= "Kerb" and q.Name ~= "Line" then
			local a, b = q.Position - q.Size / 2 - Vector3.new(3, 6, 3), q.Position + q.Size / 2 + Vector3.new(3, 6, 3)
			local r = Region3.new(a, b):ExpandToGrid(4)
			for _, mat in { M.Grass, M.LeafyGrass } do workspace.Terrain:ReplaceMaterial(r, 4, mat, M.Ground) end
		end
	end
end

-- a wooden tea hut, and a bus shelter by the stop
local function hut(f, cf)
	local assets = SS.GrandmaV4.Assets
	local green, dark = rgb(72, 92, 74), rgb(44, 30, 24)
	part(f, "HutBack", cf * CFrame.new(0, 4.5, 8), Vector3.new(14, 9, 0.5), M.WoodPlanks, green, true)
	for _, s in { -1, 1 } do
		part(f, "HutSide", cf * CFrame.new(s * 6.8, 4.5, 4), Vector3.new(0.5, 9, 8.4), M.WoodPlanks, green, true)
		part(f, "HutRoof", cf * CFrame.new(s * 3.9, 11, 3.6) * CFrame.Angles(0, 0, -s * math.rad(28)), Vector3.new(9.2, 0.4, 11), M.RoofShingles, rgb(52, 50, 56))
		part(f, "HutPost", cf * CFrame.new(s * 6.7, 4.5, -0.2), Vector3.new(0.7, 9, 0.7), M.Wood, dark, true)
	end
	part(f, "Counter", cf * CFrame.new(0, 1.6, 0.2), Vector3.new(12.6, 3.2, 0.6), M.WoodPlanks, green:Lerp(Color3.new(), 0.25), true)
	part(f, "CounterTop", cf * CFrame.new(0, 3.3, 0.2), Vector3.new(13, 0.25, 2), M.Wood, rgb(110, 76, 50), true)
	words(part(f, "HutSign", cf * CFrame.new(0, 9, -0.5), Vector3.new(11, 1.8, 0.3), M.Wood, dark), Enum.NormalId.Front, "TEAS & BUNS", rgb(226, 200, 140))
	light(part(f, "HutBulb", cf * CFrame.new(0, 7.6, 3), Vector3.new(0.5, 0.5, 0.5), M.Neon, LIT), LIT, 1, 18)
	for i = -6, 6 do part(f, "Awning", cf * CFrame.new(i, 7.8, -1.6) * CFrame.Angles(math.rad(-24), 0, 0), Vector3.new(1, 0.1, 3), M.Fabric, i % 2 == 0 and rgb(150, 52, 46) or rgb(214, 204, 180)) end
	for n, x in { TeaUrn = -3.5, CakeStand = 3.2 } do
		local m = assets:FindFirstChild(n)
		if m then
			m = m:Clone()
			local box, size = m:GetBoundingBox()
			m:PivotTo(cf * CFrame.new(x, 3.42 + size.Y / 2, 0.3) * CFrame.Angles(0, math.pi, 0) * box:ToObjectSpace(m:GetPivot()))
			m.Parent = f
		end
	end
	for i = 0, 3 do local c = part(f, "Cup", cf * CFrame.new(-1 + i * 0.7, 3.65, 0) * CFrame.Angles(0, 0, math.rad(90)), Vector3.new(0.45, 0.45, 0.45), M.SmoothPlastic, rgb(190, 204, 188)) c.Shape = Enum.PartType.Cylinder end
end
local function shelter(f, cf)
	local green = rgb(36, 58, 48)
	part(f, "ShelterBack", cf * CFrame.new(0, 4.4, 4.6), Vector3.new(12, 7.4, 0.3), M.WoodPlanks, green, true)
	for _, s in { -1, 1 } do
		part(f, "ShelterSide", cf * CFrame.new(s * 5.9, 4.4, 2.6), Vector3.new(0.3, 7.4, 4), M.WoodPlanks, green, true)
		part(f, "ShelterPost", cf * CFrame.new(s * 5.8, 4.2, 0.3), Vector3.new(0.5, 8.4, 0.5), M.Wood, green, true)
	end
	part(f, "ShelterRoof", cf * CFrame.new(0, 8.6, 2.2) * CFrame.Angles(math.rad(6), 0, 0), Vector3.new(13.4, 0.4, 6.6), M.Slate, rgb(46, 46, 54))
	part(f, "ShelterBench", cf * CFrame.new(0, 1.7, 3.6), Vector3.new(10, 0.3, 1.8), M.WoodPlanks, rgb(92, 62, 42), true)
	for _, x in { -4, 0, 4 } do part(f, "BenchLeg", cf * CFrame.new(x, 0.8, 3.6), Vector3.new(0.3, 1.6, 1.4), M.Metal, rgb(28, 28, 30)) end
	words(part(f, "Timetable", cf * CFrame.new(3.4, 5.2, 4.4), Vector3.new(2.6, 3.2, 0.1), M.SmoothPlastic, rgb(206, 194, 164)), Enum.NormalId.Front, "LAST BUS\n9.31\nNO RETURNS", rgb(60, 24, 20), Enum.Font.SpecialElite)
	light(part(f, "ShelterBulb", cf * CFrame.new(0, 7.9, 2.4), Vector3.new(1.6, 0.2, 0.4), M.Neon, rgb(200, 220, 190)), rgb(200, 220, 190), 0.7, 14)
	for i, x in { -2.8, 0.2, 3 } do -- somewhere to sit
		local s = Instance.new("Seat")
		s.Name, s.Size, s.Transparency, s.Anchored, s.CanCollide, s.CFrame = "Sit", Vector3.new(1.6, 0.2, 1.4), 1, true, false, cf * CFrame.new(x, 1.8, 3.5)
		s:AddTag("GrandmaSeat")
		s.Parent = f
	end
end

local FOOT = {} -- where buildings stand, so no tree grows through a roof
local function flatten(cf, w, d)
	local c = cf * CFrame.new(0, 40, d / 2 + 0.5)
	workspace.Terrain:FillBlock(c, Vector3.new(w + 3, 80 - 0.4, d + 5), M.Air)
	table.insert(FOOT, { cf * CFrame.new(0, 0, d / 2), w / 2 + 7, d / 2 + 7 })
end

function V.build()
	local lobby = workspace.GrandmaGame.Lobby
	local old = lobby:FindFirstChild("Village")
	if old then old:Destroy() end
	local root = Instance.new("Folder")
	root.Name = "Village"
	local g = Instance.new("Folder") g.Name = "Ground" g.Parent = root ground(g)
	local street = Instance.new("Folder") street.Name = "Street" street.Parent = root
	local front = function(x) return CFrame.new(x, G, 77) end -- the front of a part looks at -Z: across the road at the square
	local red, cream, brown = rgb(112, 62, 50), rgb(176, 166, 142), rgb(98, 70, 56)
	local air = function(x1, x2, z1, z2) workspace.Terrain:FillBlock(CFrame.new((x1 + x2) / 2, G + 39.6, (z1 + z2) / 2), Vector3.new(x2 - x1, 80, z2 - z1), M.Air) end
	air(236, 488, 48, 78)
	air(284, 316, -24, 8)
	workspace.Terrain:FillBlock(CFrame.new(300, G - 3.4, -8), Vector3.new(32, 6, 32), M.Grass)
	local alley = Instance.new("Model") alley.Name = "Alley" alley.Parent = street
	part(alley, "AlleyWall", CFrame.new(401, G + 5, 88), Vector3.new(7, 10, 1), M.Brick, rgb(70, 44, 38), true)
	part(alley, "AlleyFloor", CFrame.new(401, G - 0.3, 82), Vector3.new(7, 1, 12), M.Cobblestone, rgb(80, 76, 72), true)
	for i = -3, 3 do part(alley, "GateBar", CFrame.new(401 + i * 0.85, G + 3.6, 78), Vector3.new(0.18, 7.2, 0.18), M.Metal, rgb(20, 20, 22), true) end
	for _, y in { 1, 6.4 } do part(alley, "GateRail", CFrame.new(401, G + y, 78), Vector3.new(6.2, 0.2, 0.2), M.Metal, rgb(20, 20, 22)) end
	for _, q in { { 341.6, 2 }, { 366.5, 3 }, { 425.8, 4 }, { 445, 1 }, { 462.6, 1.4 } } do part(alley, "GapWall", CFrame.new(q[1], G + 4.5, 80), Vector3.new(q[2], 9, 1), M.Brick, rgb(84, 50, 42), true) end
	local list = {
		{ "Cottage1", front(331), 20, 16, 13, { col = cream, mat = M.Plaster, frame = WOOD, chimneys = { -1 }, smoke = true, door = { -5, rgb(66, 84, 70) }, lamp = -1.6, windows = { { 4.5, 4.6, 4.4, 4, true }, { -5, 10.2, 3.6, 3, false }, { 4.5, 10.2, 3.6, 3, false } } } },
		{ "PostOffice", front(354), 22, 17, 15, { col = red, frame = WHITE, chimneys = { 1 }, door = { 7.6, rgb(110, 26, 24) }, lamp = 4.6, shop = { -3.2, 13, "POST OFFICE & GENERAL STORES", rgb(96, 30, 28), true }, windows = { { -6.5, 12, 3.8, 3.6, false }, { 0, 12, 3.8, 3.6, true, true }, { 6.5, 12, 3.8, 3.6, false } } } },
		{ "Pub", front(383), 30, 19, 15, { col = cream, mat = M.Plaster, frame = rgb(30, 24, 22), chimneys = { -1, 1 }, smoke = true, door = { 0, rgb(34, 50, 40) }, lamp = 3.4, hanging = { -13, "THE FULL HOUSE" }, windows = { { -8.6, 4.8, 6.4, 4.4, true }, { 8.6, 4.8, 6.4, 4.4, true }, { -9.5, 12, 3.8, 3.4, false }, { -3.2, 12, 3.8, 3.4, true }, { 3.2, 12, 3.8, 3.4, false }, { 9.5, 12, 3.8, 3.4, false } } } },
		{ "SweetShop", front(414), 20, 16, 14, { col = brown, frame = WHITE, chimneys = { 1 }, door = { -6.6, rgb(150, 110, 60) }, shop = { 2.8, 12, "M. PELLOW  SWEETS", rgb(74, 88, 70), false }, windows = { { -5, 11.6, 3.6, 3.4, false }, { 5, 11.6, 3.6, 3.4, false } } } },
		{ "Terrace1", front(436.5), 17, 16, 13.5, { col = red, frame = WHITE, chimneys = { -1 }, smoke = true, door = { 5, rgb(44, 58, 84) }, lamp = 1.8, windows = { { -3.6, 4.7, 4.6, 4.2, true }, { -4, 10.6, 3.6, 3, false }, { 4, 10.6, 3.6, 3, true } } } },
		{ "Terrace2", front(453.5), 17, 16, 13.5, { col = red, frame = WHITE, chimneys = { 1 }, door = { 5, rgb(88, 34, 34) }, windows = { { -3.6, 4.7, 4.6, 4.2, false }, { -4, 10.6, 3.6, 3, true, true }, { 4, 10.6, 3.6, 3, false } } } },
	}
	for _, q in list do
		flatten(q[2], q[3], q[4])
		house(street, q[1], q[2], q[3], q[4], q[5], q[6])
	end
	local church = CFrame.new(304, G, -8) * CFrame.Angles(0, math.rad(-90), 0) -- behind the graves, facing them
	flatten(church, 20, 38)
	chapel(root, church)
	local bits = Instance.new("Model") bits.Name = "TeaHut" bits.Parent = root
	hut(bits, CFrame.new(466, G, -40) * CFrame.Angles(0, math.rad(123), 0))
	local stop = Instance.new("Model") stop.Name = "BusShelter" stop.Parent = root
	shelter(stop, CFrame.new(428, G, 48.6) * CFrame.Angles(0, math.pi, 0))
	-- the way out is shut
	local shut = Instance.new("Model") shut.Name = "RoadClosed" shut.Parent = root
	for i = 0, 6 do
		local p = part(shut, "Plank", CFrame.new(315, G + 3.4, 55.4 + i * 1.75), Vector3.new(0.3, 1.2, 1.75), M.WoodPlanks, i % 2 == 0 and rgb(150, 44, 38) or rgb(210, 204, 190), true)
	end
	for _, z in { 55, 66 } do part(shut, "Leg", CFrame.new(315.3, G + 2, z), Vector3.new(0.5, 4, 0.5), M.Wood, WOOD, true) end
	words(part(shut, "ClosedSign", CFrame.new(314.7, G + 5.4, 60.5), Vector3.new(0.2, 2.2, 6), M.Wood, rgb(210, 200, 176)), Enum.NormalId.Right, "ROAD CLOSED\nTURN BACK", rgb(90, 24, 20), Enum.Font.SpecialElite)
	root.Parent = lobby
	return #root:GetDescendants()
end

-- the forest: dark spruces shoulder to shoulder behind the walls, bare trees along the front edge
function V.forest()
	local lobby = workspace.GrandmaGame.Lobby
	local old = lobby:FindFirstChild("Forest")
	if old then old:Destroy() end
	local assets = SS.GrandmaV4.Assets
	local rng = Random.new(31)
	local rp = RaycastParams.new()
	rp.FilterType, rp.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { workspace.Terrain }
	local root = Instance.new("Folder")
	root.Name = "Forest"
	local function near(p) for _, q in FOOT do local l = q[1]:PointToObjectSpace(p) if math.abs(l.X) < q[2] and math.abs(l.Z) < q[3] then return true end end end
	local count = 0
	local function tree(kind, x, z, high)
		local p = Vector3.new(x, G, z)
		if near(p) then return end
		if x > 236 and x < 318 and z > 51 and z < 70 then return end -- the road goes on into the dark
		local hit = workspace:Raycast(Vector3.new(x, 90, z), Vector3.new(0, -160, 0), rp)
		if not hit then return end
		local m = assets[kind]:Clone()
		local s = m:GetExtentsSize()
		m:ScaleTo(m:GetScale() * high / s.Y)
		local box, size = m:GetBoundingBox()
		m:PivotTo(CFrame.new(x, hit.Position.Y + size.Y / 2 - 0.6, z) * CFrame.Angles(math.rad(rng:NextNumber(-3, 3)), rng:NextNumber(0, 6.28), math.rad(rng:NextNumber(-3, 3))) * box.Rotation:ToObjectSpace(CFrame.identity) * CFrame.new(m:GetPivot().Position - box.Position))
		for _, d in m:GetDescendants() do if d:IsA("SurfaceAppearance") then d.Color = kind:find("Spruce") and rgb(92, 104, 100) or rgb(120, 116, 112) end if d:IsA("BasePart") then d.Anchored, d.CanCollide, d.CanQuery, d.CanTouch, d.CastShadow = true, false, false, false, false end end
		m.Name = kind
		m.Parent = root
		count += 1
		if count % 60 == 0 then task.wait() end
	end
	-- how far behind the walls a point is: nil inside the lobby or the garden
	local function depth(x, z)
		local function out(x1, x2, z1, z2) return math.max(x1 - x, x - x2, z1 - z, z - z2) end
		local d = math.min(out(312, 488, -58, 77), out(488, 607, -58, 70))
		if x > 352 and x < 448 and z < -40 and z > -100 then return nil end -- the hall
		return d > 3 and d or nil
	end
	for x = 250, 660, 9.5 do
		for z = -122, 134, 9.5 do
			local px, pz = x + rng:NextNumber(-3.6, 3.6), z + rng:NextNumber(-3.6, 3.6)
			local d = depth(px, pz)
			if d and d < 44 then
				if d < 9 and rng:NextNumber() < 0.4 then tree(rng:NextNumber() < 0.6 and "ForestBeech" or "TreeBirch", px, pz, rng:NextNumber(26, 38))
				elseif d > 30 and rng:NextNumber() < 0.35 then continue -- thinner where nobody can see
				else tree(rng:NextNumber() < 0.55 and "ForestSpruce" or "TreeSpruce", px, pz, rng:NextNumber(24, 34) + math.min(d, 30) * 0.35) end
			end
		end
	end
	root.Parent = lobby
	return count
end
return V
