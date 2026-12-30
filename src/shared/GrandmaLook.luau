-- WHAT EVERYBODY LOOKS LIKE. The base kid is the same for everyone: this puts the face, hair and SKIN on, out of ordinary parts.
-- Look.apply(char, { skin = id, tone = n, hair = n, hairColour = n, cover = nil|"hat"|"all" }) -> look   (cover = what's on your head hides your hair)
--   look.step(t, ctx)   moves the bits that move       look.show(on)   lights and sparkles off when you can't see the body
--   look.ghost(on)      see-through                    look.destroy()
-- The skins themselves are in GrandmaSkinsA, B and C.
local RS = game:GetService("ReplicatedStorage")
local V, A, rad, sin, cos, pi = Vector3.new, CFrame.Angles, math.rad, math.sin, math.cos, math.pi
local M = Enum.Material
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function cf(x, y, z, rx, ry, rz) return CFrame.new(x, y, z) * A(rad(rx or 0), rad(ry or 0), rad(rz or 0)) end
local Look = {}
local K = { M = M, rgb = rgb, cf = cf, V = V, A = A, rad = rad, sin = sin, cos = cos, pi = pi }

Look.TONES = { rgb(255, 224, 200), rgb(244, 202, 170), rgb(230, 182, 146), rgb(212, 160, 120), rgb(190, 136, 98), rgb(162, 110, 76), rgb(130, 86, 60), rgb(100, 66, 48), rgb(76, 50, 38) }
Look.HAIR = { rgb(40, 30, 30), rgb(84, 54, 36), rgb(134, 86, 50), rgb(178, 112, 58), rgb(226, 180, 104), rgb(196, 82, 44), rgb(236, 236, 240), rgb(232, 110, 160), rgb(80, 130, 220), rgb(110, 190, 120) }
Look.STYLES = { "Messy", "Bob", "Bunches", "Curls", "Quiff", "Ponytail", "Plaits", "Bowl cut", "Big hair", "Shaved" }

local LIMBS = {
	H = "Head", U = "UpperTorso", P = "LowerTorso", LUA = "LeftUpperArm", RUA = "RightUpperArm", LLA = "LeftLowerArm", RLA = "RightLowerArm", LH = "LeftHand", RH = "RightHand",
	LUL = "LeftUpperLeg", RUL = "RightUpperLeg", LLL = "LeftLowerLeg", RLL = "RightLowerLeg", LF = "LeftFoot", RF = "RightFoot",
}
local shapes
local b -- the look being put on

---------------------------------------------------------------- PARTS
local BASIC = { box = Enum.PartType.Block, ball = Enum.PartType.Ball, cyl = Enum.PartType.Cylinder }
local function new(shape, size, colour, mat, more)
	local p
	if BASIC[shape] then
		p = Instance.new("Part")
		p.Shape = BASIC[shape]
		p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	elseif shape == "wedge" then p = Instance.new("WedgePart")
	else p = shapes[shape]:Clone() end
	p.Name = "Look"
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, false, true, size.X * size.Y * size.Z > 0.05
	p.Size, p.Color, p.Material = size, colour, mat or M.SmoothPlastic
	for key, v in more or {} do p[key] = v end
	return p
end
-- a disc: size = width, height, depth, standing on its flat side
local UP = A(0, 0, pi / 2)
function K.add(on, shape, size, at, colour, mat, more)
	local limb = b.limbs[on]
	if shape == "disc" then shape, size, at = "cyl", V(size.Y, size.X, size.Z), at * UP end
	local p = new(shape, size, colour, mat, more)
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0 = limb, p, at
	p.CFrame = limb.CFrame * at
	w.Parent, p.Parent = p, b.model
	if b.moving then table.insert(b.moving.parts, { w = w, at = at }) w.C0 = b.moving.pivot * at p.CFrame = limb.CFrame * w.C0 end
	return p
end
local add = K.add
local function mirror(c) local x, y, z, a, d, e, f, g, h, i, j, k = c:GetComponents() return CFrame.new(-x, y, z, a, -d, -e, -f, g, h, -i, j, k) end
K.mirror = mirror
-- the same on both sides. on = "UA", "LA", "H", "UL", "LL", "F". The numbers are for the right side (+X)
function K.pair(on, shape, size, at, ...) return add("L" .. on, shape, size, mirror(at), ...), add("R" .. on, shape, size, at, ...) end
-- the same on both sides of ONE part of the body
function K.twin(on, shape, size, at, ...) return add(on, shape, size, mirror(at), ...), add(on, shape, size, at, ...) end
-- everything added inside f() turns round `pivot` together. motion(t, ctx) gives how far
function K.move(pivot, motion, f)
	local was = b.moving
	b.moving = { pivot = pivot, motion = motion, parts = {} }
	f()
	table.insert(b.moves, b.moving)
	b.moving = was
end
function K.rod(on, from, to, thick, colour, mat, more)
	local d = to - from
	return add(on, "cyl", V(d.Magnitude, thick, thick), CFrame.lookAt((from + to) / 2, to, math.abs(d.Unit.Y) > 0.98 and V(1, 0, 0) or V(0, 1, 0)) * A(0, pi / 2, 0), colour, mat, more)
end
-- a rope of balls and rods through a list of points
function K.rope(on, points, thick, colour, mat, more)
	for i = 1, #points - 1 do K.rod(on, points[i], points[i + 1], thick, colour, mat, more) if i > 1 then add(on, "ball", V(thick, thick, thick), CFrame.new(points[i]), colour, mat, more) end end
end
local ALL = { "H", "U", "P", "LUA", "RUA", "LLA", "RLA", "LH", "RH", "LUL", "RUL", "LLL", "RLL", "LF", "RF" }
local SETS = {
	all = ALL, top = { "U", "LUA", "RUA", "LLA", "RLA" }, vest = { "U" }, sleeves = { "LUA", "RUA", "LLA", "RLA" }, short = { "LUA", "RUA" }, forearms = { "LLA", "RLA" },
	bottoms = { "P", "LUL", "RUL", "LLL", "RLL" }, shorts = { "P", "LUL", "RUL" }, socks = { "LLL", "RLL" }, legs = { "LUL", "RUL", "LLL", "RLL" }, hands = { "LH", "RH" }, feet = { "LF", "RF" }, head = { "H" }, hips = { "P" },
	body = { "U", "P", "LUA", "RUA", "LLA", "RLA", "LUL", "RUL", "LLL", "RLL" },
}
function K.paint(set, colour, mat, more)
	for _, name in SETS[set] or { set } do
		local p = b.limbs[name]
		p.Color, p.Material = colour, mat or M.Fabric
		for key, v in more or {} do p[key] = v end
	end
end
function K.hide(set) for _, name in SETS[set] or { set } do b.limbs[name].Transparency = 1 end end
function K.size(name, s) b.limbs[name].Size = s end
function K.light(part, colour, range, bright)
	local l = Instance.new("PointLight")
	l.Color, l.Range, l.Brightness, l.Shadows, l.Parent = colour, range or 6, bright or 0.8, false, part
	return l
end
local TEXTURES = { spark = "rbxasset://textures/particles/sparkles_main.dds", smoke = "rbxasset://textures/particles/smoke_main.dds", fire = "rbxasset://textures/particles/fire_main.dds" }
function K.fx(part, kind, colour, props)
	local e = Instance.new("ParticleEmitter")
	e.Texture, e.Color = TEXTURES[kind], typeof(colour) == "Color3" and ColorSequence.new(colour) or colour
	if kind == "smoke" then e.Rate, e.Lifetime, e.Speed, e.Size, e.Transparency, e.LightEmission = 7, NumberRange.new(0.8, 1.5), NumberRange.new(0.2, 0.7), NumberSequence.new(0.35, 1), NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.6), NumberSequenceKeypoint.new(1, 1) }), 0
	elseif kind == "fire" then e.Rate, e.Lifetime, e.Speed, e.Size, e.Transparency, e.LightEmission = 16, NumberRange.new(0.3, 0.6), NumberRange.new(0.8, 1.8), NumberSequence.new(0.5, 0), NumberSequence.new(0.2, 1), 1
	else e.Rate, e.Lifetime, e.Speed, e.Size, e.Transparency, e.LightEmission = 8, NumberRange.new(0.6, 1.2), NumberRange.new(0.2, 0.8), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.3, 0.22), NumberSequenceKeypoint.new(1, 0) }), NumberSequence.new(0), 1 end
	e.SpreadAngle, e.RotSpeed, e.Rotation = Vector2.new(180, 180), NumberRange.new(-60, 60), NumberRange.new(0, 360)
	for key, v in props or {} do e[key] = v end
	e.Parent = part
	return e
end
function K.words(part, side, words, colour, size, font)
	local g = Instance.new("SurfaceGui")
	g.Face, g.SizingMode, g.CanvasSize, g.LightInfluence = side, Enum.SurfaceGuiSizingMode.FixedSize, size or Vector2.new(64, 64), 0.5
	local l = Instance.new("TextLabel")
	l.Size, l.BackgroundTransparency, l.TextColor3, l.FontFace, l.TextScaled, l.Text = UDim2.fromScale(1, 1), 1, colour, Font.new(font or "rbxasset://fonts/families/RomanAntique.json", Enum.FontWeight.Bold), true, words
	l.Parent, g.Parent = g, part
	return l
end
function K.tone() return b.tone end
function K.hairColour() return b.hairColour end
function K.every(f) table.insert(b.steps, f) end

---------------------------------------------------------------- FACES
-- a spot on the front of the face, looking outwards. x and y in studs from the middle of the head
local function on(x, y, lift)
	local z = -0.63 * math.sqrt(math.max(0.02, 1 - (x / 0.65) ^ 2 - (y / 0.62) ^ 2))
	local n = V(x / 0.4225, y / 0.3844, z / 0.3969).Unit
	local at = V(x, y, z)
	return CFrame.lookAt(at + n * (lift or 0), at + n * 3)
end
K.on = on
local WHITE, BLACK = rgb(255, 255, 255), rgb(24, 18, 24)
local F = {}
local function eyes(w, h, y, colour, mat)
	for _, x in { -0.235, 0.235 } do
		add("H", "egg", V(w, h, 0.09), on(x, y, 0.005), colour or BLACK, mat)
	end
end
local function shine(y, s) for _, x in { -0.235, 0.235 } do add("H", "egg", V(0.06, 0.075, 0.03) * (s or 1), on(x + 0.035, y + 0.065, 0.045), WHITE, M.Neon) end end
local function brows(y, tilt, colour) for _, x in { -1, 1 } do add("H", "egg", V(0.2, 0.055, 0.06), on(x * 0.245, y, 0.01) * A(0, 0, rad(-x * tilt)), colour or b.hairColour:Lerp(BLACK, 0.25)) end end
local function cheeks() for _, x in { -0.41, 0.41 } do add("H", "egg", V(0.17, 0.1, 0.03), on(x, -0.17, 0.002), b.tone:Lerp(rgb(240, 90, 90), 0.45)) end end
function F.happy() eyes(0.155, 0.235, 0) shine(0) brows(0.21, 6) cheeks() add("H", "smile", V(0.24, 0.09, 0.05), on(0, -0.27, 0.01), rgb(120, 44, 44)) end
function F.grin() eyes(0.155, 0.235, 0) shine(0) brows(0.22, -12) cheeks() add("H", "mouth", V(0.3, 0.15, 0.06), on(0, -0.28, 0.0) * A(0, 0, pi), rgb(96, 26, 34)) add("H", "box", V(0.24, 0.045, 0.05), on(0, -0.235, 0.014), WHITE) end
function F.wow() for _, x in { -0.235, 0.235 } do add("H", "egg", V(0.27, 0.3, 0.09), on(x, 0.02, 0), WHITE) add("H", "egg", V(0.1, 0.13, 0.05), on(x * 0.96, 0.01, 0.035), BLACK) end brows(0.27, 16) add("H", "egg", V(0.12, 0.16, 0.06), on(0, -0.29, 0), rgb(96, 26, 34)) end
function F.sleepy() eyes(0.16, 0.18, -0.02) for _, x in { -0.235, 0.235 } do add("H", "egg", V(0.22, 0.13, 0.11), on(x, 0.055, 0.005), b.tone:Lerp(BLACK, 0.12)) end brows(0.19, 4) cheeks() add("H", "egg", V(0.09, 0.07, 0.05), on(0, -0.27, 0), rgb(120, 44, 44)) end
function F.cross() eyes(0.15, 0.2, -0.01) shine(-0.02) brows(0.17, -24) add("H", "smile", V(0.2, 0.06, 0.05), on(0, -0.27, 0.01) * A(0, 0, pi), rgb(110, 40, 40)) end
function F.glow(o) eyes(o.w or 0.17, o.h or 0.24, 0, o.colour or WHITE, M.Neon) if o.light ~= false then K.light(add("H", "ball", V(0.05, 0.05, 0.05), on(0, 0, -0.1), o.colour or WHITE), o.colour or WHITE, 4, 0.6) end end
function F.buttons(o)
	for _, x in { -0.24, 0.24 } do add("H", "button", V(0.3, 0.3, 0.09), on(x, 0.02, 0.02) * A(0, 0, x * 2), o.colour or rgb(30, 24, 28), o.mat) end
	if o.stitch ~= false then
		for i = -3, 3 do add("H", "box", V(0.018, 0.09, 0.03), on(i * 0.065, -0.28 + i * i * 0.006, 0.01), o.thread or BLACK) end
		K.rope("H", { on(-0.22, -0.23, 0.015).Position, on(-0.1, -0.27, 0.015).Position, on(0.1, -0.27, 0.015).Position, on(0.22, -0.23, 0.015).Position }, 0.022, o.thread or BLACK)
	end
end
function F.dots(o) eyes(0.11, 0.13, 0, o.colour or BLACK) end
function K.face(kind, o) if F[kind] then F[kind](o or {}) end end
local function ears() K.twin("H", "egg", V(0.12, 0.24, 0.2), cf(0.64, -0.03, 0.02), b.tone:Lerp(rgb(200, 90, 80), 0.08)) add("H", "egg", V(0.1, 0.08, 0.1), on(0, -0.115, 0.01), b.tone:Lerp(rgb(200, 90, 80), 0.16)) end
K.ears = ears

---------------------------------------------------------------- HAIR
-- the hood shape is most of a ball: this puts it round the head with a ball of radius r
function K.hood(r, colour, mat, more, dy, dz) return add("H", "hood", V(2 * r, 1.65 * r, 1.795 * r), CFrame.new(0, 0.175 * r + (dy or 0), 0.1025 * r + (dz or 0)), colour, mat, more) end
-- the round part of a hat: `at` is how high up the head it starts, `tall` how high it goes
function K.hat(colour, mat, at, tall, wide, more) return add("H", "dome", V(wide or 1.42, tall or 0.6, (wide or 1.42) * 0.985), cf(0, (at or 0.2) + (tall or 0.6) / 2, 0.02), colour, mat, more) end
local R = {}
local function spikes(list, colour) for _, s in list do add("H", "drop", V(s[4] or 0.34, s[5] or 0.62, s[6] or 0.24), cf(s[1], s[2], s[3], s[7], s[8], s[9]), colour) end end
R[1] = function(c) -- messy
	K.hood(0.69, c, nil, nil, 0.03, 0.02)
	spikes({ { -0.3, 0.62, -0.18, 0.34, 0.5, 0.3, -30, 0, 24 }, { 0.02, 0.7, -0.14, 0.38, 0.6, 0.32, -34, 0, -6 }, { 0.32, 0.6, -0.16, 0.34, 0.5, 0.3, -26, 0, -30 }, { -0.18, 0.68, 0.2, 0.36, 0.56, 0.3, 26, 0, 16 }, { 0.22, 0.68, 0.22, 0.36, 0.56, 0.3, 30, 0, -18 }, { -0.4, 0.34, -0.42, 0.26, 0.42, 0.16, 30, 20, 160 }, { -0.12, 0.4, -0.54, 0.3, 0.46, 0.16, 24, 6, 168 }, { 0.2, 0.41, -0.53, 0.3, 0.44, 0.16, 24, -6, -166 }, { 0.44, 0.32, -0.38, 0.24, 0.4, 0.16, 30, -20, -160 } }, c)
end
R[2] = function(c) -- bob
	K.hood(0.74, c, nil, nil, -0.04, 0.03)
	K.twin("H", "egg", V(0.3, 0.8, 0.62), cf(0.6, -0.26, 0.04), c)
	add("H", "egg", V(1.16, 0.8, 0.5), cf(0, -0.24, 0.46), c)
	for i = -2, 2 do add("H", "egg", V(0.3, 0.34, 0.16), on(i * 0.2, 0.36 - math.abs(i) * 0.03, 0.03), c) end
end
R[3] = function(c) -- bunches
	K.hood(0.69, c, nil, nil, 0.02, 0.02)
	for i = -2, 2 do add("H", "egg", V(0.3, 0.3, 0.16), on(i * 0.2, 0.38 - math.abs(i) * 0.03, 0.02), c) end
	K.twin("H", "ball", V(0.18, 0.18, 0.18), cf(0.68, 0.32, 0.12), rgb(222, 60, 80))
	for side = -1, 1, 2 do K.move(cf(side * 0.7, 0.32, 0.12), function(t, x) return A(rad(sin(t * 6 + side) * (2 + x.speed)), 0, rad(side * (14 + sin(t * 3) * 4))) end, function() add("H", "drop", V(0.4, 0.86, 0.36), cf(side * 0.12, -0.36, 0, 0, 0, 180), c) end) end
end
R[4] = function(c) -- curls
	K.hood(0.67, c, nil, nil, 0.03, 0.03)
	local r = Random.new(5)
	for i = 1, 24 do
		local a, h = i * 2.4, 0.95 - (i / 24) * 1.15
		local q = math.sqrt(math.max(0, 1 - h * h * 0.9))
		local x, y, z = cos(a) * q * 0.66, h * 0.62 + 0.08, sin(a) * q * 0.62 + 0.06
		if z < -0.3 and y < 0.26 then continue end
		local s = r:NextNumber(0.3, 0.4)
		add("H", "ball", V(s, s, s), cf(x, y, z), c)
	end
end
R[5] = function(c) -- quiff
	K.hood(0.665, c:Lerp(BLACK, 0.2), nil, nil, 0.0, 0.04)
	spikes({ { 0, 0.62, -0.32, 0.86, 0.66, 0.66, -36, 0, 0 }, { -0.24, 0.62, -0.1, 0.5, 0.62, 0.6, -28, 0, 8 }, { 0.24, 0.62, -0.1, 0.5, 0.62, 0.6, -28, 0, -8 }, { 0, 0.6, 0.16, 0.7, 0.5, 0.6, -10, 0, 0 } }, c)
end
R[6] = function(c) -- ponytail
	K.hood(0.685, c, nil, nil, 0.02, 0.02)
	add("H", "egg", V(0.9, 0.24, 0.2), on(0, 0.4, 0.02), c)
	add("H", "ball", V(0.24, 0.24, 0.24), cf(0, 0.42, 0.58), rgb(90, 160, 230))
	K.move(cf(0, 0.44, 0.64), function(t, x) return A(rad(-8 - x.speed * 1.6 + sin(t * 4) * 4), 0, rad(sin(t * 7) * (2 + x.speed * 0.8))) end, function() add("H", "drop", V(0.42, 1.1, 0.4), cf(0, -0.42, 0.14, 14, 0, 180), c) end)
end
R[7] = function(c) -- plaits
	K.hood(0.69, c, nil, nil, 0.02, 0.02)
	for i = -2, 2 do add("H", "egg", V(0.3, 0.3, 0.16), on(i * 0.2, 0.38 - math.abs(i) * 0.03, 0.02), c) end
	for side = -1, 1, 2 do
		K.move(cf(side * 0.6, -0.2, 0.06), function(t, x) return A(rad(sin(t * 5 + side) * (2 + x.speed)), 0, rad(side * 5)) end, function()
			for i = 0, 4 do add("H", "egg", V(0.27 - i * 0.02, 0.2, 0.25 - i * 0.02), cf(side * 0.05, -i * 0.15, 0, 0, 0, i % 2 == 0 and 24 or -24), c) end
			add("H", "ball", V(0.16, 0.16, 0.16), cf(side * 0.05, -0.74, 0), rgb(240, 200, 70))
			add("H", "drop", V(0.17, 0.24, 0.17), cf(side * 0.05, -0.88, 0, 0, 0, 180), c)
		end)
	end
end
R[8] = function(c) -- bowl cut
	K.hat(c, nil, 0.24, 0.52)
	add("H", "disc", V(1.41, 0.12, 1.39), cf(0, 0.25, 0.02), c)
	K.hood(0.69, c, nil, nil, 0, 0.05)
end
R[9] = function(c) -- big hair
	for i = 1, 40 do
		local y = 1 - (i - 0.5) / 40 * 1.5
		local q, a = math.sqrt(1 - y * y * 0.98), i * 2.399
		local x, z = cos(a) * q * 0.82, sin(a) * q * 0.78 + 0.1
		if z < -0.36 and y < 0.42 then continue end
		add("H", "ball", V(0.56, 0.56, 0.56), cf(x, y * 0.8 + 0.1, z), c, M.Fabric)
	end
end
R[10] = function(c) K.hood(0.658, c:Lerp(b.tone, 0.35), M.Fabric, nil, 0.02, 0.03) end -- shaved
local FLAT = { [1] = true, [4] = true, [5] = true, [9] = true } -- too tall to go under a hat
function K.hair(style, colour)
	style, colour = style or b.hair, colour or b.hairColour
	if b.cover == "all" then return end
	if b.cover == "hat" and FLAT[style] then
		K.hood(0.675, colour, nil, nil, -0.02, 0.03)
		for i = -2, 2 do add("H", "egg", V(0.28, 0.26, 0.14), on(i * 0.19, 0.36 - math.abs(i) * 0.03, 0.01), colour) end
	elseif R[style] then R[style](colour) end
end

---------------------------------------------------------------- CLOTHES everybody can use
-- the front of the chest is z = -0.34, the back is z = 0.34
function K.stripes(colour, mat)
	for i = -1, 1 do add("U", "band", V(1.012, 0.09, 0.692), cf(0, i * 0.23, 0), colour, mat or M.Fabric) end
	add("P", "band", V(0.972, 0.08, 0.672), cf(0, 0, 0), colour, mat or M.Fabric)
	for _, s in { "L", "R" } do
		for i = -1, 1, 2 do
			add(s .. "UA", "disc", V(0.352, 0.07, 0.372), cf(0, i * 0.1, 0), colour, mat or M.Fabric)
			add(s .. "LA", "disc", V(0.332, 0.07, 0.352), cf(0, i * 0.1, 0), colour, mat or M.Fabric)
			add(s .. "UL", "disc", V(0.462, 0.07, 0.482), cf(0, i * 0.11, 0), colour, mat or M.Fabric)
			add(s .. "LL", "disc", V(0.412, 0.07, 0.432), cf(0, i * 0.1, 0), colour, mat or M.Fabric)
		end
	end
end
function K.collar(colour, mat) K.twin("U", "egg", V(0.42, 0.16, 0.2), cf(0.2, 0.4, -0.27, 0, 0, -22), colour, mat or M.Fabric) add("U", "egg", V(0.8, 0.2, 0.5), cf(0, 0.44, 0.06), colour, mat or M.Fabric) end
function K.buttons(n, colour, top, gap) for i = 0, n - 1 do add("U", "button", V(0.13, 0.13, 0.05), cf(0, (top or 0.2) - i * (gap or 0.23), -0.352), colour) end end
function K.cuffs(colour, mat) K.pair("LA", "disc", V(0.37, 0.12, 0.39), cf(0, -0.2, 0), colour, mat or M.Fabric) end
function K.turnups(colour, mat) K.pair("LL", "disc", V(0.46, 0.12, 0.48), cf(0, -0.17, 0), colour, mat or M.Fabric) end
function K.belt(colour, buckle, mat) add("P", "band", V(1.02, 0.15, 0.72), cf(0, 0.12, 0), colour, mat or M.Leather) if buckle then add("P", "soft", V(0.24, 0.2, 0.06), cf(0, 0.12, -0.36), buckle, M.Metal) add("P", "box", V(0.13, 0.09, 0.03), cf(0, 0.12, -0.385), colour, mat or M.Leather) end end
function K.boots(colour, mat, top) K.paint("feet", colour, mat or M.Leather) K.pair("LL", "disc", V(0.47, 0.36, 0.49), cf(0, -0.1, 0), colour, mat or M.Leather) if top then K.pair("LL", "disc", V(0.52, 0.09, 0.54), cf(0, 0.09, 0), top, mat or M.Leather) end end
function K.gloves(colour, mat) K.paint("hands", colour, mat) end
function K.sole(colour) K.pair("F", "band", V(0.46, 0.08, 0.76), cf(0, -0.18, 0), colour) end
function K.skirt(colour, wide, tall, mat, y) return add("P", "skirt", V(wide or 1.5, tall or 0.8, (wide or 1.5) * 0.86), cf(0, y or -0.24, 0), colour, mat or M.Fabric) end
function K.cape(colour, lining, long)
	K.move(cf(0, 0.42, 0.16), function(t, x) return A(rad(-4 - math.min(x.speed * 2.6, 46) + sin(t * 5) * (1 + x.speed * 0.2)), 0, rad(sin(t * 2.3) * 1.5)) end, function()
		add("U", "cape", V(1.5, long or 1.6, 0.8), cf(0, -(long or 1.6) / 2, 0.1), colour, M.Fabric)
		if lining then add("U", "cape", V(1.4, (long or 1.6) - 0.02, 0.72), cf(0, -(long or 1.6) / 2, 0.06), lining, M.Fabric) end
	end)
end
-- a onesie: the whole body one colour, a hood up, a tummy
function K.onesie(colour, tummy, mat)
	K.paint("body", colour, mat) K.paint("feet", colour, mat)
	K.hood(0.79, colour, mat or M.Fabric, nil, 0, 0.02)
	add("H", "ring", V(1.2, 0.16, 1.16), cf(0, -0.1, -0.5, 90, 0, 0), colour:Lerp(WHITE, 0.25), mat or M.Fabric)
	if tummy then add("U", "egg", V(0.78, 0.98, 0.2), cf(0, -0.08, -0.27), tummy, mat or M.Fabric) add("P", "egg", V(0.7, 0.44, 0.2), cf(0, 0.06, -0.26), tummy, mat or M.Fabric) end
	add("U", "disc", V(0.9, 0.2, 0.66), cf(0, 0.44, 0), colour, mat or M.Fabric)
end
function K.tail(list, colour, mat, wag, at) -- list = { size, size, size ... } balls getting smaller
	local pivot = at or cf(0, -0.06, 0.3)
	K.move(pivot, function(t, x) return A(rad(sin(t * 2) * 3), rad(sin(t * (2 + x.speed * 0.4)) * (wag or 14)), 0) end, function()
		local z, y = 0, 0
		for i, s in list do z += s * 0.42 y -= 0.03 add("P", "egg", V(s, s, s * 1.35), cf(0, y, z), colour, mat or M.Fabric) end
	end)
end
function K.default() K.ears() end

---------------------------------------------------------------- PUTTING IT ON
local skins
local function load()
	if skins then return end
	shapes = RS:WaitForChild("GrandmaShapes")
	skins = {}
	for _, n in { "GrandmaSkinsA", "GrandmaSkinsB", "GrandmaSkinsC" } do
		local m = script.Parent:WaitForChild(n, 5)
		if m then for id, f in require(m)(K) do skins[id] = f end end
	end
end
function Look.has(id) load() return skins[id] ~= nil end
local KEEP = { "Color", "Material", "Transparency", "Reflectance", "Size" }
function Look.apply(char, want)
	load()
	local limbs = {}
	for key, name in LIMBS do limbs[key] = char:FindFirstChild(name) if not limbs[key] then return nil end end
	local old = char:FindFirstChild("GrandmaLook")
	if old then old:Destroy() end
	b = { char = char, limbs = limbs, cover = want.cover, moves = {}, steps = {}, was = {}, model = Instance.new("Model"), tone = Look.TONES[want.tone or 3] or Look.TONES[3], hair = want.hair or 1, hairColour = Look.HAIR[want.hairColour or 2] or Look.HAIR[2] }
	b.model.Name = "GrandmaLook"
	for _, p in limbs do
		local w = p:GetAttribute("BaseSize")
		if not w then p:SetAttribute("BaseSize", p.Size) else p.Size = w end
		p.Transparency, p.Reflectance = 0, 0
	end
	K.paint("head", b.tone, M.SmoothPlastic) K.paint("hands", b.tone, M.SmoothPlastic)
	local made = b
	local ok, info = pcall(skins[want.skin] or skins.skin_pyjamas)
	if not ok then warn("Grandma skin", want.skin, info) info = nil end
	info = info or {}
	-- the skin says which bits of the plain kid still show: { face = "happy"|false, hair = true|false, ears = true|false }
	if info.ears ~= false then ears() end
	if info.hair ~= false then K.hair(type(info.hair) == "number" and info.hair or nil) end
	if info.face ~= false then K.face(info.face or "happy", info.faceWith) end
	b = nil
	made.info = info
	made.model.Parent = char
	function made.step(t, ctx)
		for _, m in made.moves do
			local at = m.pivot * m.motion(t, ctx)
			for _, e in m.parts do e.w.C0 = at * e.at end
		end
		for _, f in made.steps do f(t, ctx) end
	end
	made.busy = #made.moves + #made.steps > 0
	function made.show(yes)
		if made.shown == yes then return end
		made.shown = yes
		for _, d in made.model:GetDescendants() do if d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("SurfaceGui") then d.Enabled = yes end end
	end
	function made.ghost(yes)
		if made.faint == yes or (made.faint == nil and not yes) then return end
		made.faint = yes
		for _, d in char:GetDescendants() do
			if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and (d.Parent == char or d:IsDescendantOf(made.model)) then
				local w = d:GetAttribute("Solid")
				if yes and not w and d.Transparency < 0.5 then d:SetAttribute("Solid", d.Transparency) d.Transparency = 0.5 elseif not yes and w then d.Transparency = w d:SetAttribute("Solid", nil) end
			end
		end
	end
	function made.destroy() made.model:Destroy() end
	return made
end
-- what somebody has chosen, from their attributes
function Look.of(player)
	return { skin = player:GetAttribute("Skin") or "skin_pyjamas", tone = player:GetAttribute("Tone"), hair = player:GetAttribute("Hair"), hairColour = player:GetAttribute("HairColour"), cover = player:GetAttribute("Cover") }
end
function Look.key(w) return table.concat({ w.skin, tostring(w.tone), tostring(w.hair), tostring(w.hairColour), tostring(w.cover) }, "|") end
-- a brand new kid to point a camera at (shop windows, films, portraits)
function Look.kid(want)
	local kid = RS:WaitForChild("GrandmaKid"):Clone()
	kid.HumanoidRootPart.Anchored = true
	kid.HumanoidRootPart.CanCollide = false
	local hum = kid:FindFirstChildOfClass("Humanoid")
	hum.DisplayDistanceType, hum.HealthDisplayType, hum.EvaluateStateMachine = Enum.HumanoidDisplayDistanceType.None, Enum.HumanoidHealthDisplayType.AlwaysOff, false
	for _, d in kid:GetChildren() do if d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch = false, false, false end end
	return kid, Look.apply(kid, want or {})
end
return Look
