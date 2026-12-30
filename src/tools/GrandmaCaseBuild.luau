-- THE CASES: a biscuit tin, a suitcase, a handbag, a bingo cage and two crates, all made of real parts.
-- Run in Studio: require(ServerStorage.GrandmaV4.Tools.GrandmaCaseBuild:Clone()).all()  -> GrandmaV4.Shared.GrandmaCases (then sync)
-- Each one stands on the floor at 0,0,0 facing -Z. "Lid" opens: its pivot is the hinge (or it spins round, attribute Open = "spin").
local B = {}
local RS, SS = game:GetService("ReplicatedStorage"), game:GetService("ServerStorage")
local V, A, rad, cos, sin, pi = Vector3.new, CFrame.Angles, math.rad, math.cos, math.sin, math.pi
local M = Enum.Material
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function at(x, y, z) return CFrame.new(x, y, z) end
local UP, SIDE = A(0, 0, pi / 2), A(0, pi / 2, 0)
local GOLD, BRASS, DARK, CREAM = rgb(238, 190, 92), rgb(196, 150, 74), rgb(38, 24, 22), rgb(246, 234, 206)
local into
local function p(shape, size, cf, colour, mat, tr, name)
	local made = RS.GrandmaShapes:FindFirstChild(shape)
	local o = made and made:Clone() or Instance.new(shape == "wedge" and "WedgePart" or "Part")
	if shape == "ball" then o.Shape = Enum.PartType.Ball elseif shape == "cyl" then o.Shape = Enum.PartType.Cylinder end
	if not made then o.TopSurface, o.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth end
	o.Name, o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch, o.Massless, o.CastShadow = name or "Part", true, false, false, false, true, true
	o.Size, o.CFrame, o.Color, o.Material, o.Transparency = size, cf, colour, mat or M.SmoothPlastic, tr or 0
	o.Parent = into
	return o
end
local function disc(d, h, x, y, z, colour, mat, tr, name) return p("cyl", V(h, d, d), at(x, y, z) * UP, colour, mat, tr, name) end
local function rod(a, b, d, colour, mat) return p("pill", V(d, (b - a).Magnitude + d, d), CFrame.lookAt((a + b) / 2, b) * A(-pi / 2, 0, 0), colour, mat) end
local function bend(points, d, colour, mat) for i = 2, #points do rod(points[i - 1], points[i], d, colour, mat) end end
local D = {}

function D.tin(body, lid)
	local blue, deep = rgb(44, 104, 176), rgb(28, 66, 122)
	into = body
	disc(2.6, 1.1, 0, 0.58, 0, blue, M.SmoothPlastic)
	disc(2.7, 0.12, 0, 0.06, 0, GOLD, M.Metal)
	disc(2.66, 0.07, 0, 0.98, 0, GOLD, M.Metal)
	disc(2.64, 0.3, 0, 0.3, 0, deep)
	for i = 0, 11 do -- hearts and flowers all the way round
		local a = i / 12 * 2 * pi
		local cf = A(0, a, 0) * at(0, 0.7, -1.3)
		if i % 2 == 0 then p("heart", V(0.42, 0.4, 0.07), cf, rgb(226, 60, 66))
		else for k = 0, 4 do p("ball", V(0.13, 0.13, 0.13), cf * A(0, 0, k / 5 * 2 * pi) * at(0, 0.12, 0), CREAM) end p("ball", V(0.13, 0.13, 0.13), cf * at(0, 0, -0.03), GOLD) end
	end
	for i = 0, 23 do local a = i / 24 * 2 * pi p("ball", V(0.13, 0.13, 0.13), at(cos(a) * 1.31, 0.3, sin(a) * 1.31), CREAM) end
	disc(2.4, 0.04, 0, 1.13, 0, rgb(255, 214, 120), M.Neon, 0, "Glow")
	into = lid
	disc(2.76, 0.34, 0, 1.31, 0, blue)
	disc(2.82, 0.09, 0, 1.2, 0, GOLD, M.Metal)
	disc(2.5, 0.06, 0, 1.5, 0, CREAM)
	disc(2.2, 0.06, 0, 1.53, 0, deep)
	p("button", V(1.3, 1.3, 0.3), at(0, 1.68, 0) * A(pi / 2, 0, 0), rgb(226, 60, 66))
	for i = 0, 9 do local a = i / 10 * 2 * pi p("leaf", V(0.2, 0.42, 0.07), at(cos(a) * 0.9, 1.57, sin(a) * 0.9) * A(0, -a + pi / 2, 0) * A(pi / 2, 0, 0), i % 2 == 0 and GOLD or rgb(120, 196, 130)) end
	return at(0, 1.14, 1.36), 1.8
end

function D.suitcase(body, lid)
	local hide, dark = rgb(158, 100, 58), rgb(84, 50, 32)
	local function half(y, h)
		p("soft", V(3.3, h, 2.2), at(0, y, 0), hide, M.Leather)
		for _, x in { -1, 1 } do for _, z in { -1, 1 } do p("cushion", V(0.56, h * 0.86, 0.56), at(x * 1.44, y, z * 0.89), dark, M.Leather) p("ball", V(0.12, 0.12, 0.12), at(x * 1.62, y, z * 1.07), GOLD, M.Metal) end end
		for _, x in { -0.86, 0.86 } do p("box", V(0.3, h * 0.96, 0.08), at(x, y, -1.11), dark, M.Leather) end
	end
	into = body
	half(0.52, 1.0)
	p("box", V(3.18, 0.07, 2.12), at(0, 0.99, 0), BRASS, M.Metal)
	p("box", V(2.7, 0.04, 1.6), at(0, 1.03, 0), rgb(255, 206, 130), M.Neon, 0, "Glow")
	for _, x in { -0.86, 0.86 } do p("soft", V(0.44, 0.34, 0.14), at(x, 0.74, -1.17), GOLD, M.Metal) p("box", V(0.24, 0.16, 0.16), at(x, 0.74, -1.18), dark) p("box", V(0.05, 0.3, 0.17), at(x, 0.74, -1.19), GOLD, M.Metal) end
	for _, x in { -0.36, 0.36 } do p("ball", V(0.2, 0.2, 0.2), at(x, 0.66, -1.16), GOLD, M.Metal) end
	bend({ V(-0.36, 0.66, -1.18), V(-0.3, 0.62, -1.42), V(0, 0.6, -1.5), V(0.3, 0.62, -1.42), V(0.36, 0.66, -1.18) }, 0.15, dark, M.Leather)
	bend({ V(0.3, 0.6, -1.42), V(0.42, 0.44, -1.4), V(0.5, 0.36, -1.33) }, 0.035, CREAM, M.Fabric) -- a luggage label: somebody's name
	p("soft", V(0.42, 0.62, 0.05), at(0.58, 0.14, -1.26) * A(rad(10), 0, rad(16)), CREAM, M.Cardboard)
	for i = 0, 2 do p("box", V(0.24, 0.025, 0.02), at(0.58, 0.14, -1.26) * A(rad(10), 0, rad(16)) * at(0, 0.1 - i * 0.12, -0.03), rgb(120, 40, 40)) end
	into = lid
	half(1.32, 0.6)
	p("box", V(3.18, 0.05, 2.12), at(0, 1.05, 0), BRASS, M.Metal)
	for _, x in { -0.86, 0.86 } do p("box", V(0.3, 0.06, 2.24), at(x, 1.63, 0), dark, M.Leather) p("box", V(0.34, 0.2, 0.12), at(x, 1.12, -1.14), GOLD, M.Metal) end
	-- everywhere it's been
	local function sticker(x, z, turn, colour, shape, ink, s) local cf = at(x, 1.64, z) * A(0, rad(turn), 0) disc(s or 0.7, 0.03, 0, 0, 0, colour).CFrame = cf * UP if shape then p(shape, V((s or 0.7) * 0.62, (s or 0.7) * 0.62, 0.05), cf * A(pi / 2, pi, 0), ink) end end
	sticker(0.02, -0.4, 14, rgb(230, 72, 60), "star", CREAM) sticker(-0.22, 0.42, -20, rgb(62, 150, 170), "heart", CREAM, 0.62) sticker(0.36, 0.34, 40, rgb(240, 196, 80), "bolt", rgb(60, 40, 90), 0.5)
	for _, x in { -1.28, 1.28 } do sticker(x, x > 0 and -0.3 or 0.2, 0, x > 0 and rgb(96, 168, 92) or rgb(150, 84, 170), x > 0 and "button" or "gear", CREAM, 0.52) end
	return at(0, 1.04, 1.08), 1.66
end

function D.handbag(body, lid)
	local plum, deep = rgb(166, 40, 70), rgb(108, 22, 46)
	into = body
	p("cushion", V(2.9, 1.7, 1.5), at(0, 0.86, 0), plum, M.Leather)
	p("band", V(2.5, 0.2, 1.3), at(0, 0.1, 0), deep, M.Leather)
	for i = -4, 4 do for j = 0, 2 do local x = i * 0.27 + (j % 2) * 0.135 if math.abs(x) < 1.1 then local z = -0.75 * math.sqrt(math.max(0.2, 1 - (x / 1.62) ^ 4 - ((j - 1) * 0.34 / 0.92) ^ 4)) p("ball", V(0.09, 0.09, 0.09), at(x, 0.5 + j * 0.34, z), GOLD, M.Metal) end end end
	for _, x in { -1, 1 } do p("ring", V(0.4, 0.1, 0.4), at(x * 1.12, 1.62, 0) * A(pi / 2, 0, 0), GOLD, M.Metal) end
	local arc = {} for i = 0, 12 do local a = pi * i / 12 arc[i + 1] = V(-cos(a) * 1.12, 1.72 + sin(a) * 1.35, 0) end bend(arc, 0.17, deep, M.Leather)
	p("band", V(2.1, 0.05, 0.8), at(0, 1.68, 0), rgb(255, 190, 200), M.Neon, 0, "Glow")
	-- her big flower
	for i = 0, 5 do local a = i / 6 * 2 * pi p("egg", V(0.36, 0.5, 0.14), at(-0.72, 1.12, -0.74) * A(rad(6), 0, a) * at(0, 0.27, 0), rgb(255, 170, 190), M.Fabric) end
	p("button", V(0.36, 0.36, 0.16), at(-0.72, 1.12, -0.86) * A(rad(6), 0, 0), GOLD)
	-- a hanky and her knitting, sticking out of the end
	p("egg", V(0.52, 0.52, 0.52), at(0.98, 1.78, 0.2), rgb(120, 190, 200), M.Fabric)
	for i = -1, 1, 2 do local a, b = V(0.98, 1.74, 0.2), V(0.98 + 0.42 + i * 0.2, 2.62, 0.16 - i * 0.3) rod(a, b, 0.07, BRASS, M.Wood) p("ball", V(0.17, 0.17, 0.17), CFrame.new(b), rgb(226, 60, 66)) end
	into = lid
	p("cushion", V(2.3, 0.46, 1.16), at(0, 1.72, 0), plum, M.Leather)
	for _, z in { -0.55, 0.55 } do rod(V(-1.02, 1.72, z), V(1.02, 1.72, z), 0.13, GOLD, M.Metal) end
	for _, x in { -1.04, 1.04 } do rod(V(x, 1.72, -0.55), V(x, 1.72, 0.55), 0.13, GOLD, M.Metal) end
	p("ball", V(0.3, 0.3, 0.3), at(-0.11, 1.98, -0.5), GOLD, M.Metal) p("ball", V(0.3, 0.3, 0.3), at(0.13, 2.02, -0.38), GOLD, M.Metal)
	return at(0, 1.68, 0.56), 3.1
end

function D.cage(body, lid)
	local wood = rgb(112, 60, 38)
	into = body
	p("soft", V(3.2, 0.34, 2), at(0, 0.17, 0), wood, M.Wood)
	p("soft", V(2.8, 0.2, 1.6), at(0, 0.4, 0), rgb(140, 78, 46), M.Wood)
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do p("ball", V(0.26, 0.26, 0.26), at(x * 1.42, 0.1, z * 0.82), GOLD, M.Metal) end end
	for _, x in { -1.28, 1.28 } do disc(0.4, 0.12, x, 0.54, 0, GOLD, M.Metal) disc(0.17, 1.5, x, 1.2, 0, GOLD, M.Metal) disc(0.3, 0.1, x, 1.24, 0, BRASS, M.Metal) p("ball", V(0.34, 0.34, 0.34), at(x, 1.86, 0), GOLD, M.Metal) p("ball", V(0.18, 0.18, 0.18), at(x, 2.08, 0), GOLD, M.Metal) end
	p("soft", V(1, 0.16, 0.6), at(0, 0.54, -0.68), GOLD, M.Metal) p("ball", V(0.44, 0.44, 0.44), at(0, 0.8, -0.68), rgb(250, 246, 232)) p("cyl", V(0.04, 0.26, 0.26), at(0, 0.82, -0.9) * SIDE, rgb(200, 40, 46))
	into = lid
	for i = 0, 5 do p("ring", V(2.2, 0.12, 2.2), at(0, 1.86, 0) * A(i / 6 * pi, 0, 0), GOLD, M.Metal) end
	for _, x in { -0.62, 0, 0.62 } do local r = math.sqrt(1.1 ^ 2 - x * x) * 2 p("ring", V(r, 0.12, r), at(x, 1.86, 0) * UP, GOLD, M.Metal) end
	for _, x in { -1.06, 1.06 } do p("cyl", V(0.2, 0.42, 0.42), at(x, 1.86, 0), BRASS, M.Metal) end
	local r, cols = Random.new(9), { rgb(226, 60, 66), rgb(62, 140, 220), rgb(250, 200, 70), rgb(96, 190, 110), rgb(180, 96, 210), rgb(250, 246, 232) }
	for i = 1, 22 do
		local d repeat d = V(r:NextNumber(-0.7, 0.7), r:NextNumber(-0.8, 0.35), r:NextNumber(-0.7, 0.7)) until d.Magnitude < 0.78
		local c = at(d.X, 1.86 + d.Y, d.Z) * A(r:NextNumber(0, 6), r:NextNumber(0, 6), 0)
		p("ball", V(0.38, 0.38, 0.38), c, cols[i % #cols + 1]) for s = -1, 1, 2 do p("cyl", V(0.03, 0.2, 0.2), c * SIDE * at(s * 0.185, 0, 0), i % #cols == 5 and rgb(200, 40, 46) or CREAM) end
	end
	p("ball", V(0.5, 0.5, 0.5), at(0, 1.86, 0), rgb(255, 224, 140), M.Neon, 0, "Glow")
	rod(V(1.42, 1.86, 0), V(1.62, 1.86, 0), 0.14, BRASS, M.Metal) rod(V(1.62, 1.86, 0), V(1.62, 1.3, 0), 0.12, BRASS, M.Metal) rod(V(1.62, 1.3, 0), V(1.92, 1.3, 0), 0.1, BRASS, M.Metal) p("egg", V(0.42, 0.3, 0.3), at(1.96, 1.3, 0), rgb(226, 60, 66))
	return at(0, 1.86, 0), 3.1, "spin"
end

function D.storm(body, lid)
	local wood, wet, iron, ice = rgb(82, 104, 118), rgb(62, 82, 96), rgb(40, 50, 62), rgb(120, 220, 255)
	into = body
	p("box", V(2.36, 1.5, 1.8), at(0, 0.8, 0), ice, M.Neon, 0, "Glow")
	for i = 0, 3 do for _, z in { -1, 1 } do p("box", V(2.5, 0.32, 0.12), at(0, 0.24 + i * 0.375, z * 0.93) * A(0, 0, rad((i * 7 % 3 - 1) * 0.8)), i % 2 == 0 and wood or wet, M.WoodPlanks) end for _, x in { -1, 1 } do p("box", V(0.12, 0.32, 1.9), at(x * 1.22, 0.24 + i * 0.375, 0), i % 2 == 0 and wet or wood, M.WoodPlanks) end end
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do p("box", V(0.3, 1.66, 0.3), at(x * 1.18, 0.82, z * 0.88), iron, M.DiamondPlate) for _, y in { 0.2, 1.42 } do p("ball", V(0.14, 0.14, 0.14), at(x * 1.18, y, z * 1.04), rgb(190, 210, 224), M.Metal) end end end
	p("cyl", V(0.12, 1.24, 1.24), at(0, 0.82, -1.03) * SIDE, iron, M.Metal) p("ring", V(1.3, 0.16, 1.3), at(0, 0.82, -1.06) * A(pi / 2, 0, 0), rgb(190, 210, 224), M.Metal) p("bolt", V(0.62, 1.06, 0.14), at(0, 0.82, -1.14), rgb(255, 240, 130), M.Neon)
	disc(3.3, 0.04, 0.1, 0.02, 0.1, rgb(70, 110, 140), M.Glass, 0.35) disc(1.5, 0.04, -1.3, 0.025, -0.9, rgb(70, 110, 140), M.Glass, 0.35)
	for i = 0, 4 do p("leaf", V(0.26, 0.9 - i * 0.08, 0.06), at(1.06 + i * 0.07, 1.12 - i * 0.1, -1.08 - (i % 2) * 0.06) * A(0, 0, rad(160 + i * 13)), i % 2 == 0 and rgb(52, 120, 76) or rgb(78, 150, 88), M.Grass) end
	into = lid
	for i = 0, 4 do p("box", V(0.5, 0.14, 2.06), at(-1.06 + i * 0.53, 1.72, 0) * A(0, rad((i * 5 % 3 - 1) * 0.7), 0), i % 2 == 0 and wood or wet, M.WoodPlanks) end
	for _, z in { -0.7, 0.7 } do p("box", V(2.7, 0.1, 0.26), at(0, 1.82, z), iron, M.DiamondPlate) end
	-- its very own weather
	for _, c in { { 0, 2.62, 0, 1.2 }, { -0.62, 2.5, 0.05, 0.9 }, { 0.62, 2.5, 0, 0.94 }, { 0.3, 2.84, 0.1, 0.8 }, { -0.3, 2.78, -0.06, 0.8 }, { 0.98, 2.42, 0.05, 0.56 }, { -0.98, 2.42, 0, 0.54 } } do p("egg", V(c[4], c[4] * 0.76, c[4] * 0.8), at(c[1], c[2], c[3]), rgb(96, 104, 128):Lerp(rgb(150, 160, 186), math.clamp(c[2] - 2.3, 0, 1)), M.SmoothPlastic) end
	p("bolt", V(0.24, 0.5, 0.08), at(-0.36, 2.06, -0.1) * A(0, 0, rad(8)), rgb(255, 240, 130), M.Neon) p("bolt", V(0.2, 0.42, 0.07), at(0.44, 2.08, -0.1) * A(0, 0, rad(-12)), rgb(255, 240, 130), M.Neon)
	return at(0, 1.66, 0.95), 3.2
end

function D.nightmare(body, lid)
	local wood, dark, iron, bone, red = rgb(74, 24, 38), rgb(44, 14, 26), rgb(36, 32, 40), rgb(240, 226, 192), rgb(255, 46, 52)
	into = body
	p("box", V(2.6, 1.24, 1.8), at(0, 0.8, 0), dark, M.Wood)
	for i = 0, 5 do for _, z in { -1, 1 } do p("box", V(0.4, 1.2, 0.08), at(-1.08 + i * 0.432, 0.8, z * 0.92), i % 2 == 0 and wood or dark, M.WoodPlanks) end end
	for _, x in { -1, 1 } do p("box", V(0.24, 1.32, 1.96), at(x * 1.2, 0.8, 0), iron, M.CorrodedMetal) for _, y in { 0.4, 0.84, 1.22 } do p("ball", V(0.13, 0.13, 0.13), at(x * 1.2, y, -0.99), rgb(120, 110, 116), M.Metal) end end
	p("box", V(2.7, 0.16, 1.94), at(0, 0.24, 0), iron, M.CorrodedMetal)
	p("box", V(2.3, 0.05, 1.5), at(0, 1.43, 0), red, M.Neon, 0, "Glow")
	for _, x in { -1, 1 } do for _, z in { -1, 1 } do for k = -1, 1 do p("cone", V(0.17, 0.4, 0.17), at(x * 1.14 + k * 0.15, 0.09, z * 0.86 - 0.24) * A(rad(-104), 0, rad(k * -14)), bone) end p("egg", V(0.6, 0.34, 0.6), at(x * 1.14, 0.17, z * 0.86), wood, M.Leather) end end
	for i = 0, 5 do p("cone", V(0.26, 0.42 + (i % 2) * 0.12, 0.24), at(-0.9 + i * 0.36, 1.56, -0.84) * A(rad(-6), 0, rad((i % 3 - 1) * 5)), bone) end
	-- a long wet tongue, lolling out of the front
	local tongue = rgb(214, 62, 84) p("soft", V(0.62, 0.16, 0.7), at(0.34, 1.5, -0.8) * A(rad(-14), 0, 0), tongue) p("soft", V(0.6, 0.72, 0.16), at(0.36, 1.12, -1.12) * A(rad(6), 0, rad(3)), tongue) p("cushion", V(0.56, 0.5, 0.18), at(0.38, 0.74, -1.2) * A(rad(24), 0, rad(5)), tongue) p("box", V(0.05, 0.6, 0.03), at(0.36, 1.1, -1.21) * A(rad(6), 0, rad(3)), rgb(150, 30, 56))
	for i = 0, 5 do p("ring", V(0.3, 0.09, 0.4), at(-1.34 - math.sin(i) * 0.04, 1.26 - i * 0.2, -0.5 - i * 0.05) * A(rad(i % 2 * 90), 0, pi / 2), rgb(120, 116, 124), M.Metal) end
	p("soft", V(0.4, 0.36, 0.18), at(-1.36, 0.02 + 0.18, -0.86) * A(0, rad(20), rad(24)), BRASS, M.Metal)
	into = lid
	p("mouth", V(1.86, 0.92, 2.6), at(0, 2.14, 0) * SIDE, wood, M.Wood)
	p("box", V(2.6, 0.18, 1.86), at(0, 1.72, 0), dark, M.Wood)
	for _, x in { -1.2, 0, 1.2 } do p("mouth", V(1.98, 1, 0.22), at(x, 2.16, 0) * SIDE, iron, M.CorrodedMetal) p("box", V(0.22, 0.2, 1.98), at(x, 1.72, 0), iron, M.CorrodedMetal) end
	for i = 0, 6 do p("cone", V(0.27, 0.46 + ((i + 1) % 2) * 0.16, 0.25), at(-1.02 + i * 0.34, 1.48, -0.86) * A(rad(174), 0, rad((i % 3 - 1) * 5)), bone) end
	for _, x in { -0.6, 0.6 } do -- eyes that follow you
		p("egg", V(0.66, 0.62, 0.34), at(x, 2.24, -0.78) * A(rad(24), 0, 0), rgb(255, 226, 120), M.Neon) p("egg", V(0.14, 0.5, 0.12), at(x * 0.94, 2.23, -0.95) * A(rad(24), 0, 0), rgb(16, 4, 8)) p("shell", V(0.8, 0.42, 0.56), at(x, 2.3, -0.76) * A(rad(30), 0, rad(x > 0 and 20 or -20)), dark, M.Leather)
	end
	for _, x in { -0.9, 0.9 } do p("horn", V(x > 0 and 0.7 or 0.7, 0.72, 0.3), at(x * 1.1, 2.76, 0.1) * A(0, x > 0 and 0 or pi, 0), bone) end
	return at(0, 1.62, 0.92), 3
end

B.list = { "tin", "suitcase", "handbag", "cage", "storm", "nightmare" }
function B.all()
	local home = SS.GrandmaV4.Shared
	local old = home:FindFirstChild("GrandmaCases") if old then old:Destroy() end
	local folder, out = Instance.new("Folder"), {}
	folder.Name = "GrandmaCases"
	for _, id in B.list do
		local m, body, lid = Instance.new("Model"), Instance.new("Model"), Instance.new("Model")
		m.Name, body.Name, lid.Name = id, "Body", "Lid"
		local hinge, tall, open = D[id](body, lid)
		lid.WorldPivot = hinge
		body.WorldPivot, m.WorldPivot = CFrame.new(), CFrame.new()
		body.Parent, lid.Parent = m, m
		m:SetAttribute("Tall", tall) m:SetAttribute("Open", open or "lid")
		m.Parent = folder
		table.insert(out, id .. " " .. #m:GetDescendants())
	end
	folder.Parent = home
	return table.concat(out, ", ")
end
return B
