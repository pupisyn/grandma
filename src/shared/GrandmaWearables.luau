-- ACCESSORIES from The Lost Property Office. Every one is made of ordinary parts, and most of them move.
-- W.build(id) -> rig;  W.pose(rig, anchors, k, t, ctx) puts it on. anchors = { Head = CFrame, Torso = CFrame }.
-- Numbers are for a head 1.2 studs big; k scales them to whoever is wearing it. -Z is the face, +Z is the back.
-- (anchors.kT is the size for things on the chest: the kids have big heads and little chests.) More accessories are in GrandmaWearables2.
local W = {}
local shapes = game:GetService("ReplicatedStorage"):FindFirstChild("GrandmaShapes")
local posing -- the rig being moved right now
local V, A, rad = Vector3.new, CFrame.Angles, math.rad
local function cf(x, y, z, rx, ry, rz) return CFrame.new(x, y, z) * A(rad(rx or 0), rad(ry or 0), rad(rz or 0)) end
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local sin, cos, pi = math.sin, math.cos, math.pi
local M = Enum.Material

local rig -- the one being built
local function group(on, pivot, motion)
	local g = { on = on, pivot = pivot or CFrame.new(), motion = motion, parts = {} }
	table.insert(rig.groups, g)
	return g
end
-- shape: "box", "ball", "egg" (stretched ball), "cyl" (along X), "disc" (flat round, size = width, height, depth), "wedge"
local function add(g, shape, size, at, colour, mat, more)
	local made = shapes and shapes:FindFirstChild(shape)
	local p = made and made:Clone() or Instance.new(shape == "wedge" and "WedgePart" or "Part")
	p.Name = "Part"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = true, false, false, false, true, false
	if not made then p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth end
	p.Color, p.Material = colour, mat or M.SmoothPlastic
	local mesh
	if made then -- (one of our own shapes)
	elseif shape == "egg" then
		mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Parent = Enum.MeshType.Sphere, p
	elseif shape == "disc" then
		mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Parent = Enum.MeshType.Cylinder, p
		size, at = V(size.Y, size.X, size.Z), at * A(0, 0, rad(90))
	elseif shape == "ball" then p.Shape = Enum.PartType.Ball
	elseif shape == "cyl" then p.Shape = Enum.PartType.Cylinder end
	for key, v in more or {} do p[key] = v end
	size = p:IsA("PartOperation") and more and more.Size or size
	p.Parent = rig.model
	table.insert(g.parts, { p = p, at = at, size = size })
	return p
end
-- a thin rod from one point to another
local function rod(g, a, b, thick, colour, mat)
	local mid, len = (a + b) / 2, (b - a).Magnitude
	return add(g, "box", V(thick, thick, len), CFrame.lookAt(mid, b), colour, mat)
end
local function ring(g, centre, radius, n, thick, colour, mat, tilt)
	local base = CFrame.new(centre) * (tilt or CFrame.new())
	for i = 1, n do
		local a, b = (i - 1) / n * 2 * pi, i / n * 2 * pi
		rod(g, base:PointToWorldSpace(V(cos(a) * radius, 0, sin(a) * radius)), base:PointToWorldSpace(V(cos(b) * radius, 0, sin(b) * radius)), thick, colour, mat)
	end
end
local function light(part, colour, range, bright)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = colour, range or 5, bright or 0.8, false, part
	return l
end
local function number(part, face, words, colour)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence = face, Enum.SurfaceGuiSizingMode.FixedSize, Vector2.new(60, 60), 0.4
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.TextColor3, l.FontFace, l.TextScaled, l.Text = UDim2.fromScale(1, 1), 1, colour or rgb(40, 20, 16), Font.new("rbxasset://fonts/families/RomanAntique.json", Enum.FontWeight.Bold), true, words
	l.Parent, g.Parent = g, part
end

local H = { M = M, V = V, A = A, rad = rad, sin = sin, cos = cos, pi = pi, cf = cf, rgb = rgb, group = group, add = add, rod = rod, ring = ring, light = light, number = number }
function H.last() return rig.groups[#rig.groups] end
function H.follow(o) rig.follow = o end
-- an angle that keeps going at whatever speed you ask for
function H.spin(key, step) posing.spins = posing.spins or {} posing.spins[key] = (posing.spins[key] or 0) + step return posing.spins[key] end
local CREAM, OX, BRASS, DARK, WOOD = rgb(236, 224, 194), rgb(128, 28, 36), rgb(196, 160, 84), rgb(32, 26, 28), rgb(96, 62, 40)
local D = {}

function D.hat_party()
	local g = group("Head", cf(0.12, 0.6, 0, 0, 0, -9))
	for i = 0, 7 do add(g, "disc", V(0.78 - i * 0.092, 0.13, 0.78 - i * 0.092), cf(0, 0.06 + i * 0.12, 0), i % 2 == 0 and rgb(214, 46, 90) or rgb(250, 206, 70), M.Fabric) end
	add(g, "ball", V(0.26, 0.26, 0.26), cf(0, 1.12, 0), CREAM, M.Fabric)
	for i = 1, 6 do -- streamers that will not settle
		local s = group("Head", cf(0.12, 1.66, 0, 0, i * 60, 0), function(t) return A(0, 0, rad(sin(t * 3 + i) * 14)) end)
		for j = 1, 3 do add(s, "box", V(0.2, 0.035, 0.07), cf(0.1 + j * 0.17, -j * j * 0.05, 0, 0, 0, -j * 18), Color3.fromHSV(i / 6, 0.6, 1), M.Neon) end
	end
end
function D.hat_beanie()
	local g = group("Head", cf(0, 0.36, 0.04, -6, 0, 0))
	add(g, "egg", V(1.34, 1.0, 1.34), cf(0, 0.14, 0), rgb(60, 110, 100), M.Fabric)
	add(g, "disc", V(1.4, 0.26, 1.4), cf(0, 0.04, 0), rgb(232, 220, 188), M.Fabric)
	for i = 1, 18 do local a = i / 18 * 2 * pi add(g, "box", V(0.06, 0.28, 0.06), cf(cos(a) * 0.71, 0.04, sin(a) * 0.71), rgb(206, 190, 150), M.Fabric) end
	local b = group("Head", cf(0, 0.98, 0.04), function(t, c) return A(rad(sin(t * 7) * (3 + c.speed)), 0, rad(cos(t * 5) * (3 + c.speed))) end)
	add(b, "ball", V(0.44, 0.44, 0.44), cf(0, 0.18, 0), OX, M.Fabric)
	for i = 1, 14 do local v = V(cos(i * 2.4) * sin(i), cos(i), sin(i * 2.4) * sin(i)).Unit add(b, "ball", V(0.14, 0.14, 0.14), CFrame.new(V(0, 0.18, 0) + v * 0.2), OX, M.Fabric) end
end
function D.hat_bun()
	local g = group("Head", cf(0, 0.42, 0.04))
	local hair = rgb(188, 188, 196)
	add(g, "egg", V(1.34, 0.66, 1.34), cf(0, 0.1, 0.02), hair, M.Fabric)
	add(g, "ball", V(0.72, 0.72, 0.72), cf(0, 0.56, 0.24), hair, M.Fabric)
	ring(g, V(0, 0.56, 0.24), 0.37, 10, 0.1, rgb(150, 150, 160), M.Fabric, A(rad(62), 0, 0))
	rod(g, V(-0.66, 0.34, 0.24), V(0.6, 0.94, 0.24), 0.055, BRASS, M.Metal)
	rod(g, V(0.66, 0.34, 0.24), V(-0.6, 0.94, 0.24), 0.055, BRASS, M.Metal)
	add(g, "ball", V(0.17, 0.17, 0.17), cf(0.6, 0.94, 0.24), OX)
	add(g, "ball", V(0.17, 0.17, 0.17), cf(-0.6, 0.94, 0.24), OX)
end
function D.hat_specs()
	local g = group("Head", cf(0, 0.1, -0.66))
	for _, x in { -0.29, 0.29 } do
		ring(g, V(x, 0, 0), 0.23, 14, 0.065, rgb(188, 30, 42), M.SmoothPlastic, A(rad(90), 0, 0))
		add(g, "cyl", V(0.02, 0.42, 0.42), cf(x, 0, 0.01, 0, 90, 0), rgb(190, 225, 255), M.Glass, { Transparency = 0.55 })
		rod(g, V(x * 1.8, 0.1, 0), V(x * 2.25, 0.08, 0.66), 0.05, rgb(188, 30, 42))
		add(g, "wedge", V(0.05, 0.12, 0.2), cf(x * 1.8, 0.23, 0.02, 0, x < 0 and 90 or -90, 0), rgb(188, 30, 42))
	end
	rod(g, V(-0.07, 0.04, 0), V(0.07, 0.04, 0), 0.05, rgb(188, 30, 42))
	local gl = group("Head", cf(0, 0.1, -0.69), function(t) local p = (t % 3) / 0.5 return CFrame.new(p < 1 and -0.45 + p * 0.9 or -9, 0, 0) end)
	add(gl, "box", V(0.04, 0.26, 0.02), cf(0, 0, 0, 0, 0, -30), Color3.new(1, 1, 1), M.Neon)
	for i = 1, 14 do -- a bead chain, down to the shoulders
		local u = i / 14
		for _, side in { -1, 1 } do
			local c = group("Head", cf(side * (0.66 + sin(u * pi) * 0.08), 0.1 - u * 0.9, -0.02 + sin(u * pi) * 0.1), function(t) return CFrame.new(sin(t * 2 + u * 3) * 0.02 * u, 0, 0) end)
			if i % 2 == 0 then add(c, "ball", V(0.07, 0.07, 0.07), cf(0, 0, 0), BRASS, M.Metal) end
		end
	end
end
function D.hat_yarnball()
	local g = group("Follow", cf(0, 0, 0))
	g.roll = true
	add(g, "ball", V(0.9, 0.9, 0.9), cf(0, 0, 0), rgb(176, 30, 44), M.Fabric)
	for i = 1, 5 do ring(g, V(0, 0, 0), 0.46, 14, 0.055, i % 2 == 0 and rgb(210, 60, 70) or rgb(140, 18, 34), M.Fabric, A(rad(i * 37), rad(i * 71), 0)) end
	g.tail = {}
	for i = 1, 12 do
		local s = group("World", nil)
		add(s, "box", V(0.07, 0.07, 1), cf(0, 0, 0), rgb(190, 36, 50), M.Fabric)
		table.insert(g.tail, s)
	end
end
function D.hat_bonnet()
	local g = group("Head", cf(0, 0.16, 0.16, -6, 0, 0))
	local cloth, frill = rgb(214, 190, 214), rgb(246, 238, 232)
	add(g, "egg", V(1.56, 1.42, 1.2), cf(0, 0.14, 0.16), cloth, M.Fabric)
	for i = -7, 7 do
		local a = rad(i * 19)
		add(g, "egg", V(0.34, 0.34, 0.14), cf(sin(a) * 0.82, 0.08 + cos(a) * 0.76, -0.42, 0, 0, -i * 19), frill, M.Fabric)
		add(g, "ball", V(0.11, 0.11, 0.11), cf(sin(a) * 0.7, 0.08 + cos(a) * 0.65, -0.46), OX, M.Fabric)
	end
	for _, x in { -1, 1 } do
		local r = group("Head", cf(x * 0.5, -0.5, -0.3), function(t, c) return A(rad(c.speed * 3 + sin(t * 4 + x) * 5), 0, rad(x * 8)) end)
		add(r, "box", V(0.14, 0.62, 0.035), cf(0, -0.3, 0), OX, M.Fabric)
		add(g, "egg", V(0.24, 0.16, 0.1), cf(x * 0.16, -0.66, -0.62, 0, 0, x * 24), OX, M.Fabric)
	end
end
function D.hat_scarf()
	local g = group("Torso", cf(0, 0.78, 0))
	local cols = { rgb(170, 34, 40), rgb(226, 170, 60), rgb(60, 110, 90), CREAM }
	ring(g, V(0, 0, 0), 0.62, 12, 0.3, cols[1], M.Fabric)
	ring(g, V(0, 0.17, 0), 0.54, 12, 0.22, cols[2], M.Fabric)
	for side, x in { -0.3, 0.34 } do
		local prev = group("Torso", cf(x, 0.72, 0.58))
		for i = 1, (side == 1 and 11 or 7) do
			local s = group("Torso", cf(x, 0.72, 0.58), function(t, c)
				local lift = math.clamp(c.speed / 14, 0, 1)
				local d = i * 0.24
				return CFrame.new(sin(t * 3 - i * 0.55 + side) * 0.03 * i, -d * (1 - lift * 0.8) + sin(t * 5 - i) * lift * 0.08, d * (0.18 + lift * 0.75))
					* A(rad(-12 - lift * 62), 0, 0)
			end)
			add(s, "box", V(0.4, 0.27, 0.09), cf(0, 0, 0), cols[(i + side) % 4 + 1], M.Fabric)
		end
	end
end
function D.hat_jar()
	local g = group("Torso", cf(0, -0.05, 0.98), function(t, c) return CFrame.new(0, sin(t * 8) * 0.012 * c.speed, 0) end)
	add(g, "disc", V(1.1, 1.3, 1.1), cf(0, 0, 0), rgb(200, 235, 240), M.Glass, { Transparency = 0.7 })
	add(g, "disc", V(0.92, 0.2, 0.92), cf(0, 0.76, 0), BRASS, M.Metal)
	add(g, "disc", V(1.14, 0.12, 1.14), cf(0, -0.68, 0), BRASS, M.Metal)
	local r = Random.new(7)
	for i = 1, 34 do
		local h = Color3.fromHSV(r:NextNumber(), 0.65, r:NextNumber(0.6, 0.95))
		add(g, "disc", V(0.27, 0.08, 0.27), cf(r:NextNumber(-0.33, 0.33), -0.55 + i * 0.022, r:NextNumber(-0.33, 0.33), r:NextNumber(-40, 40), 0, r:NextNumber(-40, 40)), h)
	end
	for _, x in { -0.38, 0.38 } do
		rod(g, V(x, 0.45, -0.42), V(x, 0.8, -0.95), 0.13, WOOD, M.Leather)
		rod(g, V(x, -0.45, -0.42), V(x, -0.55, -0.66), 0.13, WOOD, M.Leather)
	end
end
function D.hat_key()
	local g = group("Torso", cf(0, 0.05, 0.6))
	add(g, "cyl", V(0.16, 0.56, 0.56), cf(0, 0, 0, 0, 90, 0), BRASS, M.Metal)
	local k = group("Torso", cf(0, 0.05, 0.6), function(t) local turn = (t % 2.4) < 1.5 and (t % 2.4) * 240 or 360 return A(0, 0, rad(turn)) end)
	add(k, "cyl", V(0.62, 0.17, 0.17), cf(0, 0, 0.36, 0, 90, 0), BRASS, M.Metal)
	for _, x in { -1, 1 } do ring(k, V(x * 0.42, 0, 0.72), 0.32, 12, 0.14, BRASS, M.Metal, A(rad(90), 0, 0)) end
	add(k, "ball", V(0.3, 0.3, 0.3), cf(0, 0, 0.72), BRASS, M.Metal)
end
function D.hat_candles()
	local g = group("Head", cf(0, 0.54, 0))
	ring(g, V(0, 0, 0), 0.56, 16, 0.13, rgb(74, 60, 48), M.Metal)
	for i = 1, 7 do
		local a = i / 7 * 2 * pi
		local x, z, h = cos(a) * 0.56, sin(a) * 0.56, 0.28 + (i * 37 % 5) * 0.08
		add(g, "disc", V(0.15, h, 0.15), cf(x, h / 2 + 0.04, z), CREAM)
		add(g, "ball", V(0.12, 0.12, 0.12), cf(x + 0.07, h * 0.7, z), CREAM)
		local flame = group("Head", cf(x, 0.54 + h + 0.15, z), function(t) return CFrame.new(math.noise(t * 5, i) * 0.04, math.noise(i, t * 6) * 0.04, 0) end)
		local fl = add(flame, "egg", V(0.11, 0.24, 0.11), cf(0, 0, 0), rgb(255, 176, 60), M.Neon)
		add(flame, "egg", V(0.06, 0.12, 0.06), cf(0, -0.05, -0.03), rgb(255, 244, 190), M.Neon)
		if i == 2 or i == 5 then light(fl, rgb(255, 170, 80), 7, 0.7) end
		local e = Instance.new("ParticleEmitter")
		e.Texture, e.Rate, e.Lifetime, e.Speed, e.LightEmission = "rbxasset://textures/particles/fire_main.dds", 9, NumberRange.new(0.25, 0.4), NumberRange.new(0.4, 0.8), 1
		e.Size, e.Color, e.LockedToPart = NumberSequence.new(0.16, 0), ColorSequence.new(rgb(255, 190, 80), rgb(255, 80, 20)), true
		e.Parent = fl
	end
end
function D.hat_crown()
	local g = group("Head", cf(0, 0.56, 0, -4, 0, 5))
	ring(g, V(0, 0.08, 0), 0.54, 16, 0.2, BRASS, M.Metal)
	for i = 1, 8 do
		local a = i / 8 * 2 * pi
		local x, z = cos(a) * 0.54, sin(a) * 0.54
		rod(g, V(x, 0.14, z), V(x * 1.14, i % 2 == 0 and 0.72 or 0.5, z * 1.14), 0.09, BRASS, M.Metal)
		add(g, "ball", V(0.2, 0.2, 0.2), cf(x * 1.14, i % 2 == 0 and 0.76 or 0.54, z * 1.14), i % 2 == 0 and OX or CREAM, M.Glass, { Reflectance = 0.15 })
	end
	local b = group("Head", cf(0, 1.55, 0), function(t) return CFrame.new(0, sin(t * 2) * 0.09, 0) * A(0, t * 1.6, 0) end)
	local ball = add(b, "ball", V(0.46, 0.46, 0.46), cf(0, 0, 0), CREAM)
	number(add(b, "box", V(0.3, 0.3, 0.02), cf(0, 0, -0.235), CREAM), Enum.NormalId.Front, "1", OX)
	light(ball, rgb(255, 214, 120), 6, 0.6)
end
function D.hat_mask()
	local g = group("Head", cf(0, -0.02, -0.63, 0, 0, 3))
	local china = rgb(238, 232, 222)
	add(g, "egg", V(1.14, 1.3, 0.34), cf(0, 0, 0.02), china, M.SmoothPlastic, { Reflectance = 0.08 })
	for _, x in { -0.25, 0.25 } do
		add(g, "egg", V(0.3, 0.2, 0.08), cf(x, 0.12, -0.14), rgb(14, 8, 8))
		add(g, "egg", V(0.36, 0.05, 0.06), cf(x, 0.3, -0.15, 0, 0, x * -30), WOOD)
		add(g, "egg", V(0.22, 0.16, 0.03), cf(x * 1.45, -0.14, -0.145), rgb(230, 140, 140))
		for i = -1, 1 do rod(g, V(x + i * 0.08, 0.21, -0.18), V(x + i * 0.11, 0.29, -0.2), 0.02, DARK) end
	end
	local eye = group("Head", cf(-0.25, 0.1, -0.82), function(t) return CFrame.new(math.noise(math.floor(t * 0.8), 3) * 0.12, 0, 0) end)
	add(eye, "ball", V(0.06, 0.06, 0.06), cf(0, 0, 0), rgb(255, 240, 200), M.Neon)
	add(g, "egg", V(0.22, 0.12, 0.07), cf(0, -0.34, -0.15), rgb(150, 30, 40))
	local crack = { V(0.14, 0.64, -0.1), V(0.24, 0.44, -0.17), V(0.14, 0.3, -0.19), V(0.3, 0.2, -0.2), V(0.26, -0.06, -0.2), V(0.4, -0.24, -0.14), V(0.33, -0.46, -0.1) }
	for i = 1, #crack - 1 do rod(g, crack[i], crack[i + 1], 0.022, DARK) end
	rod(g, crack[4], V(0.47, 0.26, -0.12), 0.018, DARK)
end
function D.hat_lantern()
	local g = group("Torso", cf(0, 0, 0))
	rod(g, V(0.35, -0.8, 0.62), V(0.78, 2.3, 0.75), 0.13, WOOD, M.Wood)
	rod(g, V(0.78, 2.3, 0.75), V(1.3, 2.45, 0), 0.09, BRASS, M.Metal)
	local l = group("Torso", cf(1.3, 2.45, 0), function(t, c) return A(rad(sin(t * 4) * (4 + c.speed)), 0, rad(sin(t * 2.3) * (6 + c.speed * 1.4))) end)
	rod(l, V(0, 0, 0), V(0, -0.34, 0), 0.04, DARK, M.Metal)
	add(l, "disc", V(0.56, 0.12, 0.56), cf(0, -0.4, 0), DARK, M.Metal)
	add(l, "disc", V(0.36, 0.1, 0.36), cf(0, -0.3, 0), DARK, M.Metal)
	for _, x in { -0.19, 0.19 } do for _, z in { -0.19, 0.19 } do rod(l, V(x, -0.44, z), V(x, -0.94, z), 0.05, DARK, M.Metal) end end
	local flame = add(l, "egg", V(0.22, 0.34, 0.22), cf(0, -0.7, 0), rgb(255, 190, 80), M.Neon)
	light(flame, rgb(255, 180, 90), 11, 1.1)
	add(l, "box", V(0.36, 0.48, 0.36), cf(0, -0.69, 0), rgb(255, 214, 150), M.Glass, { Transparency = 0.75 })
	add(l, "disc", V(0.54, 0.1, 0.54), cf(0, -0.98, 0), DARK, M.Metal)
end
function D.hat_raven()
	local black, sheen = rgb(20, 20, 28), rgb(44, 46, 72)
	local g = group("Torso", cf(-0.86, 0.95, 0.05))
	for _, x in { -0.12, 0.12 } do rod(g, V(x, 0, 0), V(x, 0.2, 0), 0.05, rgb(90, 80, 70)) end
	add(g, "egg", V(0.5, 0.52, 0.8), cf(0, 0.42, 0.08, 18, 0, 0), black, M.Fabric)
	for _, x in { -1, 1 } do add(g, "egg", V(0.1, 0.36, 0.74), cf(x * 0.25, 0.44, 0.18, 24, 0, 0), sheen) end
	for i = -1, 1 do add(g, "box", V(0.12, 0.035, 0.55), cf(i * 0.11, 0.22, 0.58, 24, i * 12, 0), black) end
	local h = group("Torso", cf(-0.86, 1.66, -0.16), function(t) local s = math.floor(t / 1.7) return A(0, rad(math.noise(s * 3.7, 0.5) * 150), rad(math.noise(0.5, s * 5.1) * 30)) end)
	add(h, "ball", V(0.4, 0.4, 0.4), cf(0, 0, 0), black, M.Fabric)
	add(h, "wedge", V(0.12, 0.09, 0.32), cf(0, 0.01, -0.31), rgb(70, 70, 76))
	add(h, "wedge", V(0.1, 0.05, 0.26), cf(0, -0.06, -0.28, 0, 0, 180), rgb(50, 50, 56))
	for _, x in { -0.13, 0.13 } do add(h, "ball", V(0.09, 0.09, 0.09), cf(x, 0.06, -0.15), rgb(255, 60, 40), M.Neon) end
end
function D.hat_cat()
	local fur = rgb(190, 214, 236)
	local see = { Transparency = 0.3 }
	local g = group("Torso", cf(0.82, 0.98, 0), function(t) return CFrame.new(0, sin(t * 1.8) * 0.025, 0) end)
	add(g, "egg", V(0.66, 0.5, 0.82), cf(0, 0.2, 0.1), fur, M.Neon, { Transparency = 0.55 })
	add(g, "ball", V(0.5, 0.5, 0.5), cf(-0.04, 0.5, -0.24), fur, M.Neon, see)
	for _, x in { -1, 1 } do
		add(g, "wedge", V(0.09, 0.2, 0.1), cf(-0.04 + x * 0.16, 0.77, -0.24, 0, 0, 0), fur, M.Neon, see)
		add(g, "egg", V(0.16, 0.13, 0.3), cf(x * 0.18, 0.02, -0.28), fur, M.Neon, see)
		for i = -1, 1 do rod(g, V(-0.04 + x * 0.1, 0.43, -0.48), V(-0.04 + x * 0.36, 0.43 + i * 0.07, -0.44), 0.012, Color3.new(1, 1, 1), M.Neon) end
		local eye = group("Torso", cf(0.78 + x * 0.1, 1.53, -0.47), function(t) return CFrame.new(0, (t % 4 < 0.16) and -9 or 0, 0) end)
		add(eye, "egg", V(0.1, 0.13, 0.05), cf(0, 0, 0), rgb(255, 214, 40), M.Neon)
		add(eye, "box", V(0.025, 0.1, 0.02), cf(0, 0, -0.03), DARK)
	end
	light(add(g, "ball", V(0.08, 0.08, 0.08), cf(-0.04, 0.4, -0.5), rgb(240, 150, 170), M.Neon), rgb(180, 210, 255), 5, 0.5)
	for i = 1, 7 do
		local s = group("Torso", cf(0.82, 1.1, 0.48), function(t) return CFrame.new(-i * 0.1 + sin(t * 2 - i * 0.5) * 0.025 * i, -sin(i / 7 * 2.4) * 0.55, sin(i / 7 * pi) * 0.14) end)
		add(s, "ball", V(0.2 - i * 0.012, 0.2 - i * 0.012, 0.2 - i * 0.012), cf(0, 0, 0), fur, M.Neon, see)
	end
end
function D.hat_spider()
	local black, red = rgb(26, 20, 24), rgb(200, 30, 40)
	local g = group("Torso", cf(0, 0, 0.66))
	add(g, "egg", V(0.82, 0.96, 0.56), cf(0, -0.04, 0.04), black, M.Fabric)
	add(g, "wedge", V(0.2, 0.2, 0.05), cf(0, 0.1, 0.33), red, M.Neon)
	add(g, "wedge", V(0.2, 0.2, 0.05), cf(0, -0.1, 0.33, 0, 0, 180), red, M.Neon)
	for _, side in { -1, 1 } do
		for i = 1, 4 do
			local up = 2.2 - i * 0.62
			local leg = group("Torso", cf(side * 0.28, 0.45 - i * 0.2, 0.72), function(t, c)
				local w = sin(t * (2.2 + c.speed * 0.5) + i * 1.7 + side) 
				return A(0, side * rad(w * 7), side * rad(w * 9))
			end)
			local knee = V(side * 1.05, up * 0.75 + 0.15, 0.34)
			local foot = V(side * 1.62, up * 0.75 - 0.95, -0.22 - i * 0.04)
			rod(leg, V(0, 0, 0), knee, 0.15, black)
			add(leg, "ball", V(0.19, 0.19, 0.19), CFrame.new(knee), red)
			rod(leg, knee, foot, 0.11, black)
			rod(leg, foot, foot + V(-side * 0.04, -0.28, -0.08), 0.06, red)
		end
	end
end
function D.hat_moth()
	local g = group("Torso", cf(0, 0.2, 0.72))
	add(g, "egg", V(0.34, 1.05, 0.34), cf(0, -0.1, 0.02), rgb(150, 126, 100), M.Fabric)
	add(g, "ball", V(0.3, 0.3, 0.3), cf(0, 0.5, 0.04), rgb(190, 170, 140), M.Fabric)
	for _, x in { -1, 1 } do
		rod(g, V(x * 0.08, 0.6, 0.04), V(x * 0.45, 1.3, 0.1), 0.035, WOOD)
		for i = 1, 5 do rod(g, V(x * (0.08 + i * 0.07), 0.6 + i * 0.13, 0.05), V(x * (0.2 + i * 0.08), 0.56 + i * 0.13, 0.05), 0.02, WOOD) end
		local w = group("Torso", cf(x * 0.12, 0.2, 0.8), function(t, c) local f = sin(t * (2.4 + c.speed * 0.45)) return A(0, -x * rad(18 + f * 30), 0) end)
		add(w, "egg", V(1.9, 1.25, 0.07), cf(x * 0.92, 0.45, 0, 0, 0, x * 24), rgb(196, 176, 140), M.Fabric)
		add(w, "egg", V(1.1, 0.66, 0.085), cf(x * 1.22, 0.58, 0, 0, 0, x * 24), rgb(120, 92, 70), M.Fabric)
		add(w, "egg", V(0.5, 0.5, 0.1), cf(x * 1.3, 0.62, 0), rgb(232, 196, 90))
		add(w, "egg", V(0.26, 0.26, 0.115), cf(x * 1.3, 0.62, 0), DARK)
		add(w, "egg", V(0.08, 0.08, 0.13), cf(x * 1.35, 0.68, 0), CREAM, M.Neon)
		add(w, "egg", V(1.2, 1.05, 0.055), cf(x * 0.62, -0.44, 0.01, 0, 0, x * -36), rgb(160, 130, 100), M.Fabric)
		add(w, "egg", V(0.32, 0.32, 0.08), cf(x * 0.8, -0.56, 0.01), rgb(150, 40, 44))
	end
end
function D.hat_orbit()
	local cols = { rgb(214, 50, 60), rgb(250, 196, 60), rgb(70, 150, 90), rgb(70, 110, 210), rgb(190, 90, 200) }
	local nums = { "7", "31", "22", "88", "13" }
	for i = 1, 5 do
		local b = group("Head", cf(0, 0.2, 0), function(t)
			local a = t * 1.5 + i / 5 * 2 * pi
			return CFrame.new(cos(a) * 1.45, sin(t * 2.2 + i * 2) * 0.28 + sin(a) * 0.2, sin(a) * 1.45) * A(0, -a - pi / 2, 0)
		end)
		local ball = add(b, "ball", V(0.44, 0.44, 0.44), cf(0, 0, 0), cols[i], M.Neon, { Transparency = 0.12 })
		number(add(b, "box", V(0.28, 0.28, 0.02), cf(0, 0, -0.228), CREAM), Enum.NormalId.Front, nums[i])
		light(ball, cols[i], 5, 0.7)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Position, a1.Position, a0.Parent, a1.Parent = V(0, 0.09, 0), V(0, -0.09, 0), ball, ball
		local tr = Instance.new("Trail")
		tr.Attachment0, tr.Attachment1, tr.Color, tr.Lifetime, tr.Transparency, tr.LightEmission = a0, a1, ColorSequence.new(cols[i]), 0.3, NumberSequence.new(0.4, 1), 0.8
		tr.Parent = ball
	end
end
function D.hat_tv()
	local g = group("Head", cf(0, 0.06, 0))
	-- the cabinet goes right over your head: four walls, a front frame and the screen
	local wood = rgb(112, 68, 40)
	add(g, "box", V(2.0, 0.16, 1.5), cf(0, 0.8, 0), wood, M.Wood)
	add(g, "box", V(2.0, 0.16, 1.5), cf(0, -0.74, 0), wood, M.Wood)
	for _, x in { -0.93, 0.93 } do add(g, "box", V(0.14, 1.38, 1.48), cf(x, 0.03, 0), wood, M.Wood) end
	add(g, "box", V(1.72, 1.38, 0.1), cf(0, 0.03, 0.7), rgb(70, 50, 36), M.Wood)
	add(g, "box", V(0.38, 1.38, 0.1), cf(0.67, 0.03, -0.7), rgb(196, 170, 120), M.Fabric)
	for _, y in { 0.45, 0.1 } do add(g, "cyl", V(0.14, 0.22, 0.22), cf(0.67, y, -0.8, 0, 90, 0), BRASS, M.Metal) end
	for i = 0, 3 do add(g, "box", V(0.28, 0.05, 0.05), cf(0.67, -0.25 - i * 0.11, -0.76), DARK) end
	local screen = add(g, "box", V(1.3, 1.2, 0.08), cf(-0.19, 0.03, -0.68), rgb(150, 190, 200), M.Neon)
	light(screen, rgb(170, 210, 255), 7, 0.8)
	for i = 1, 26 do -- the static
		local s = group("Head", cf(-0.19, 0.09, -0.725), function(t)
			local n = math.floor(t * 14)
			return CFrame.new(math.noise(n * 0.37 + i, i * 1.3) * 1.1, math.noise(i * 2.1, n * 0.41) * 1.05, -(i % 3) * 0.002)
		end)
		add(s, "box", V(0.05 + (i % 4) * 0.06, 0.035, 0.012), cf(0, 0, 0), i % 2 == 0 and Color3.new(1, 1, 1) or rgb(40, 50, 60), M.Neon)
	end
	local face = group("Head", cf(-0.19, 0.09, -0.75), function(t) local gl = (t % 5 > 4.75) return CFrame.new(gl and math.noise(t * 40, 1) * 0.3 or 0, gl and 0.05 or 0, 0) end)
	for _, x in { -0.28, 0.28 } do add(face, "egg", V(0.2, 0.27, 0.03), cf(x, 0.16, 0), rgb(12, 16, 22)) end
	for i = -4, 4 do add(face, "box", V(0.11, 0.07, 0.025), cf(i * 0.095, -0.26 + i * i * 0.011, -0.004), rgb(12, 16, 22)) end
	for _, x in { -1, 1 } do
		local a = group("Head", cf(x * 0.2, 0.94, 0.2), function(t) return A(0, 0, rad(-x * (30 + sin(t * 3 + x) * 6))) end)
		rod(a, V(0, 0, 0), V(0, 0.95, 0), 0.045, rgb(200, 200, 210), M.Metal)
		add(a, "ball", V(0.12, 0.12, 0.12), cf(0, 0.95, 0), OX)
	end
end
function D.hat_rosette()
	local g = group("Head", cf(0.54, 0.42, -0.46, 0, -35, 0))
	for i = 1, 14 do local a = i / 14 * 2 * pi add(g, "egg", V(0.27, 0.27, 0.07), cf(cos(a) * 0.29, sin(a) * 0.29, i % 2 * 0.025), i % 2 == 0 and rgb(40, 80, 200) or rgb(80, 130, 236), M.Fabric) end
	number(add(g, "box", V(0.34, 0.34, 0.06), cf(0, 0, -0.06), BRASS, M.Metal), Enum.NormalId.Front, "1st")
	for _, x in { -1, 1 } do
		local r = group("Head", cf(0.54, 0.16, -0.44, 0, -35, 0), function(t) return A(0, 0, rad(x * 18 + sin(t * 3 + x) * 6)) end)
		add(r, "box", V(0.18, 0.66, 0.035), cf(0, -0.36, x * 0.02), rgb(40, 80, 200), M.Fabric)
	end
end
function D.hat_halo()
	local g = group("Head", cf(0, 1.15, 0), function(t) return CFrame.new(0, sin(t * 2) * 0.09, 0) * A(rad(8), t * 0.7, 0) end)
	ring(g, V(0, 0, 0), 0.66, 20, 0.11, rgb(255, 230, 140), M.Neon)
	light(g.parts[1].p, rgb(255, 226, 150), 8, 0.9)
	for i = 1, 8 do local a = i / 8 * 2 * pi rod(g, V(cos(a) * 0.76, 0, sin(a) * 0.76), V(cos(a) * (i % 2 == 0 and 1.1 or 0.96), 0, sin(a) * (i % 2 == 0 and 1.1 or 0.96)), 0.045, rgb(255, 230, 140), M.Neon) end
end
function D.hat_32()
	local g = group("Torso", cf(0, 0, 0.72))
	for _, x in { -0.56, 0.56 } do add(g, "box", V(0.15, 2.3, 0.15), cf(x, 0.15, 0), WOOD, M.Wood) add(g, "ball", V(0.24, 0.24, 0.24), cf(x, 1.36, 0), WOOD, M.Wood) end
	add(g, "box", V(0.98, 0.42, 0.11), cf(0, 1.0, 0), WOOD, M.Wood)
	number(add(g, "box", V(0.62, 0.34, 0.03), cf(0, 1.0, 0.085), CREAM), Enum.NormalId.Back, "32", OX)
	add(g, "box", V(0.98, 0.16, 0.09), cf(0, 0.35, 0), WOOD, M.Wood)
	add(g, "box", V(1.25, 0.13, 0.7), cf(0, -0.45, 0.3), WOOD, M.Wood)
	for _, x in { -0.56, 0.56 } do add(g, "box", V(0.13, 0.62, 0.13), cf(x, -0.83, 0.56), WOOD, M.Wood) end
	local tag = group("Torso", cf(0.56, 1.25, 0.86), function(t, c) return A(0, 0, rad(sin(t * 3) * (8 + c.speed))) end)
	rod(tag, V(0, 0, 0), V(0, -0.35, 0), 0.02, OX)
	add(tag, "box", V(0.26, 0.36, 0.03), cf(0, -0.52, 0), rgb(224, 196, 140), M.Cardboard)
end
function D.hat_ember()
	local g = group("Head", cf(0, 0.56, 0))
	ring(g, V(0, 0, 0), 0.56, 14, 0.15, rgb(36, 28, 26), M.CorrodedMetal)
	ring(g, V(0, 0.09, 0), 0.56, 14, 0.04, rgb(255, 100, 30), M.Neon)
	for i = 1, 9 do
		local a = i / 9 * 2 * pi
		local x, z, h = cos(a) * 0.56, sin(a) * 0.56, i % 3 == 0 and 0.66 or 0.4
		rod(g, V(x, 0, z), V(x * 1.2, h, z * 1.2), 0.09, rgb(36, 28, 26), M.CorrodedMetal)
		local e = group("Head", cf(x * 1.2, 0.56 + h, z * 1.2), function(t) local p = (t * 0.6 + i * 0.37) % 1 return CFrame.new(math.noise(t, i) * 0.2, p * 0.7, 0) * A(p * 5, p * 7, 0) end)
		add(e, "box", V(0.08, 0.08, 0.08), cf(0, 0, 0), rgb(255, 140, 40), M.Neon)
	end
	light(g.parts[1].p, rgb(255, 110, 40), 7, 1)
end
function D.hat_web()
	local reds = { rgb(176, 26, 40), rgb(138, 14, 30), rgb(204, 50, 60) }
	local g = group("Torso", cf(0, 0, 0))
	for i = 1, 8 do ring(g, V(0, -0.7 + i * 0.18, 0.02), 0.78 + sin(i / 8 * pi) * 0.1, 10, 0.055, reds[i % 3 + 1], M.Fabric, A(rad((i * 47 % 17) - 8), rad(i * 33), rad((i * 29 % 19) - 9))) end
	for i = 1, 5 do
		local s = group("Torso", cf(cos(i * 1.3) * 0.75, -0.6, sin(i * 1.3) * 0.75), function(t) return A(rad(sin(t * 2 + i) * 9), 0, rad(cos(t * 1.7 + i) * 9)) end)
		rod(s, V(0, 0, 0), V(0, -0.5 - i * 0.08, 0), 0.035, reds[1], M.Fabric)
		add(s, "ball", V(0.12, 0.12, 0.12), cf(0, -0.54 - i * 0.08, 0), reds[2], M.Fabric)
	end
	for _, x in { -1, 1 } do rod(g, V(x * 0.7, 0.3, 0.3), V(x * 0.45, 1.7, 0.3), 0.06, BRASS, M.Metal) add(g, "ball", V(0.17, 0.17, 0.17), cf(x * 0.45, 1.72, 0.3), CREAM) end
end
function D.hat_horns()
	for _, x in { -1, 1 } do
		local g = group("Head", cf(x * 0.42, 0.42, -0.05))
		local from = V(0, 0, 0)
		for i = 1, 7 do
			local a = i / 7
			local to = V(x * (sin(a * 2.4) * 0.55), a * 0.95 - a * a * 0.12, -(a * a) * 0.45)
			rod(g, from, to, 0.34 - i * 0.04, rgb(44, 22, 22):Lerp(rgb(190, 40, 30), a * a), M.Slate)
			add(g, "ball", V(0.33 - i * 0.04, 0.33 - i * 0.04, 0.33 - i * 0.04), CFrame.new(to), rgb(44, 22, 22):Lerp(rgb(190, 40, 30), a * a), M.Slate)
			from = to
		end
		local tip = add(g, "ball", V(0.09, 0.09, 0.09), CFrame.new(from), rgb(255, 60, 30), M.Neon)
		light(tip, rgb(255, 50, 30), 4, 0.8)
	end
end

do
	local more = script.Parent:FindFirstChild("GrandmaWearables2") or script.Parent:WaitForChild("GrandmaWearables2", 5)
	if more then for id, f in require(more)(H) do D[id] = f end end
end
local SHIFT = {
	hat_raven = { CFrame.new(0.86, -0.95, 0), { back = 1.3, side = -0.95, hop = 0.55, quick = 4 } },
	hat_cat = { CFrame.new(-0.82, -0.95, 0), { back = 1.2, side = 1.0, fly = 0.35 } },
}
function W.has(id) return D[id] ~= nil end
function W.build(id)
	if not D[id] then return nil end
	rig = { id = id, groups = {}, model = Instance.new("Model") }
	rig.model.Name = "Wear_" .. id
	D[id]()
	local s = SHIFT[id] -- these used to sit on a shoulder. There's no room up there next to a head this size, so now they come along behind
	if s then
		rig.follow = s[2]
		for _, g in rig.groups do if g.on == "Torso" then g.on, g.pivot = "Pet", s[1] * g.pivot end end
	end
	local made = rig
	rig = nil
	return made
end

local function scaled(c, k) return c.Rotation + c.Position * k end
function W.pose(r, anchors, k, t, ctx)
	local parts, cfs = {}, {}
	posing = r
	local kT = anchors.kT or k
	if r.k ~= k then
		r.k = k
		for _, g in r.groups do
			g.k = (g.on == "Torso" or g.on == "Follow" or g.on == "World") and kT or k
			for _, e in g.parts do
				e.p.Size = e.size * g.k
				local mesh = e.p:FindFirstChildOfClass("SpecialMesh")
				if mesh and mesh.MeshType == Enum.MeshType.Cylinder then mesh.Scale = V(1, 1, 1) end
			end
		end
	end
	local function place(g, base)
		local s = g.pulse and g.pulse(t, ctx) -- some things swell and shrink
		for _, e in g.parts do
			table.insert(parts, e.p)
			if s then
				e.p.Size = e.size * s * g.k
				table.insert(cfs, base * (e.at.Rotation + e.at.Position * s * g.k))
			else table.insert(cfs, base * scaled(e.at, g.k)) end
		end
	end
	local petBase
	if r.follow and anchors.Torso then
		-- a follower: trots, hops or flies along just behind you
		local o, torso = r.follow, anchors.Torso
		local floor = anchors.Floor or (torso.Position.Y - 2)
		local look = torso.LookVector * V(1, 0, 1)
		look = look.Magnitude > 0.01 and look.Unit or V(0, 0, -1)
		local want = torso.Position - look * o.back + look:Cross(V(0, 1, 0)) * o.side
		if o.circle then want += V(cos(t * 1.3), 0, sin(t * 1.3)) * o.circle end
		want = V(want.X, 0, want.Z)
		if not r.pet or (r.pet - want).Magnitude > 14 then r.pet, r.petLook = want, look end
		local dt = ctx.dt or 0.016
		local step = (want - r.pet) * (1 - math.exp(-dt * (o.quick or 3.4)))
		r.pet += step
		local v = step.Magnitude / math.max(dt, 0.001)
		r.petSpeed = (r.petSpeed or 0) + (v - (r.petSpeed or 0)) * math.min(1, dt * 8)
		local face = v > 0.7 and step.Unit or look
		r.petLook = r.petLook:Lerp(face, 1 - math.exp(-dt * 7))
		if r.petLook.Magnitude < 0.05 then r.petLook = face end
		r.petPhase = (r.petPhase or 0) + dt * (4 + math.min(r.petSpeed, 20) * 0.7)
		local going = math.clamp(r.petSpeed / 3, 0, 1)
		local up = o.fly and o.fly or o.hop and math.abs(sin(r.petPhase)) * o.hop * going or 0
		r.petY = (r.petY or floor) + (floor - (r.petY or floor)) * (1 - math.exp(-dt * 12))
		ctx.pet = r.petSpeed
		petBase = CFrame.lookAlong(r.pet + V(0, r.petY + up, 0), r.petLook) * A(0, 0, rad(o.waddle and sin(r.petPhase * 1.6) * o.waddle * going or 0))
	end
	for _, g in r.groups do
		if g.on == "World" then continue end
		if g.on == "Pet" then
			if petBase then place(g, petBase * scaled(g.pivot, k) * (g.motion and scaled(g.motion(t, ctx), k) or CFrame.new())) end
		elseif g.on == "Follow" then
			-- a ball of yarn that rolls along behind, trailing its thread back to you
			local torso = anchors.Torso
			local k = kT
			local floor = anchors.Floor or (torso.Position.Y - 2.2 * k)
			local back = torso.Position - torso.LookVector * Vector3.new(1, 0, 1) * 2.6 * k + torso.RightVector * 0.7 * k
			local want = V(back.X, floor + 0.45 * k, back.Z)
			if not r.at or (r.at - want).Magnitude > 12 then r.at, r.spin = want, CFrame.new() end
			local d = want - r.at
			local step = d * (1 - math.exp(-(ctx.dt or 0.016) * 3.5))
			local flat = V(step.X, 0, step.Z)
			if flat.Magnitude > 0.001 then r.spin = CFrame.fromAxisAngle(V(flat.Z, 0, -flat.X).Unit, flat.Magnitude / (0.45 * k)) * r.spin end
			r.at = V(r.at.X + step.X, floor + 0.45 * k, r.at.Z + step.Z)
			place(g, CFrame.new(r.at) * r.spin)
			local a = torso.Position - torso.LookVector * 0.55 * k + V(0, -0.5 * k, 0)
			local prev = a
			for i, s in g.tail do
				local u = i / #g.tail
				local p = a:Lerp(r.at, u)
				p = V(p.X, math.max(floor + 0.05, p.Y - sin(u * pi) * 1.1 * k), p.Z)
				local e = s.parts[1]
				e.p.Size = V(0.07 * k, 0.07 * k, (p - prev).Magnitude + 0.03)
				table.insert(parts, e.p)
				table.insert(cfs, CFrame.lookAt((p + prev) / 2, p))
				prev = p
			end
		else
			local a = anchors[g.on]
			if a then
				local base = a * scaled(g.pivot, g.k)
				if g.motion then base *= scaled(g.motion(t, ctx), g.k) end
				place(g, base)
			end
		end
	end
	(ctx.world or workspace):BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
	return parts, cfs
end
return W
