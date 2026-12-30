-- LITTLE STAGES for four of the minigames: the clock, the wireless, the projector and the dolls' house. Real Roblox parts, all of it.
-- Run in Studio: require(ServerStorage.GrandmaV4.Tools.GrandmaBenchBuild:Clone()).all()  -> ReplicatedStorage.GrandmaSets
local B = {}
local P = require(game.ServerStorage.GrandmaV4.Tools.GrandmaProps:Clone())
local Place = require(game.ServerStorage.GrandmaV4.Shared.GrandmaPlace:Clone())
local shapes = game.ReplicatedStorage.GrandmaShapes
local SETS = game.ReplicatedStorage.GrandmaSets
local V, M, rgb, rad, A = Vector3.new, Enum.Material, Color3.fromRGB, math.rad, CFrame.Angles
local HOME = CFrame.new(0, 1000, 1000)
local FLAT = { shadow = false }
local ROMAN = { "I", "II", "III", "IIII", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII" }

local function start(name, cam, look, fov, key, fill)
	local old = SETS:FindFirstChild(name) if old then old:Destroy() end
	local p = P.pen(name, HOME)
	local m = p.m
	m:SetAttribute("Cam", cam) m:SetAttribute("Look", look) m:SetAttribute("Fov", fov)
	local function mark(n, at, size)
		local q = Instance.new("Part")
		q.Name, q.Size, q.CFrame, q.Transparency, q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch, q.CastShadow, q.Parent = n, size or V(0.2, 0.2, 0.2), HOME * at, 1, true, false, false, false, false, m
		return q
	end
	m.PrimaryPart = mark("Origin", CFrame.identity)
	local k = mark("Key", CFrame.lookAt(key[1], key[2]))
	p:light(k, key[3] or rgb(255, 214, 160), key[4] or 2.4, 42, true, "SpotLight").Angle = 130
	k.SpotLight.Face = Enum.NormalId.Front
	local f = mark("Fill", CFrame.new(fill[1]))
	p:light(f, fill[2] or rgb(130, 150, 255), fill[3] or 0.5, 17)
	for _, n in { "Sparks", "Zap" } do local q = SETS.fusebox[n]:Clone() q.CFrame = HOME q.Parent = m end
	local d = SETS.dial.Dust:Clone() d.CFrame = HOME * CFrame.new(0, 3, 0.5) d.Parent = m
	return p, mark
end
local function shape(p, name, x, y, z, size, look, turn, o)
	look = type(look) == "table" and look or P.K[look]
	local u = shapes[name]:Clone()
	u.Size, u.CFrame = size, p.cf * CFrame.new(x, y, z) * (turn or CFrame.identity)
	u.UsePartColor, u.Material, u.Color, u.Transparency, u.Reflectance = true, look[1], look[2], look[3] or 0, look[4] or 0
	u.Anchored, u.CanCollide, u.CanQuery, u.CanTouch, u.CastShadow, u.Name = true, false, false, false, not (o and o.shadow == false), o and o.n or "Part"
	u.Parent = p.m
	return u
end
local STAND = A(math.pi / 2, 0, 0) -- a flat ring stood up to face you
local function sub(p, name, at) -- a piece that moves on its own
	local q = P.pen(name, HOME * (at or CFrame.identity))
	q.m.Parent = p.m
	return q
end

---------------------------------------------------------------- THE CLOCK
function B.clock()
	local p, mark = start("clock", V(0, 0.4, 15.4), V(0, 0.1, 0), 44, { V(-5, 7, 11), V(0, -0.5, 0) }, { V(6, -3, 7) })
	for i = -13, 13 do p:b(i * 1.62, -14, -1.1, 1.6, 30, 0.5, i % 2 == 0 and "walnut" or { M.Wood, rgb(80, 53, 36) }, FLAT) end
	for s = -1, 1, 2 do -- barley-sugar posts
		p:c(s * 6.1, -8, -0.4, 0.42, 16, "mahog")
		for i = 0, 15 do p:c(s * 6.1, -7.8 + i, -0.4, 0.52, 0.34, "dark", { r = A(0, 0, s * 0.42) }) end
		p:s(s * 6.1, 6.9, -0.4, 1.2, "brass")
	end
	p:b(0, 5.9, -0.5, 13.6, 0.5, 1.6, "mahog") p:b(0, 6.4, -0.6, 12.6, 0.3, 1.2, "dark")
	-- the face
	p:cz(0, 0.5, -0.75, 5.2, 0.4, "mahog") p:cz(0, 0.5, -0.6, 4.95, 0.4, "dark")
	shape(p, "tube", 0, 0.5, -0.32, V(10, 0.5, 10), "brass", STAND)
	p:cz(0, 0.5, -0.42, 4.55, 0.3, { M.SmoothPlastic, rgb(236, 226, 198), 0, 0.02 }, { n = "Face" })
	p:cz(0, 0.5, -0.262, 2.5, 0.02, { M.SmoothPlastic, rgb(222, 206, 168) }, FLAT)
	for i = 0, 59 do -- minutes
		local a = rad(i * 6)
		p:b(math.sin(a) * 4.12, 0.5 + math.cos(a) * 4.12 - (i % 5 == 0 and 0.17 or 0.09), -0.25, i % 5 == 0 and 0.14 or 0.06, i % 5 == 0 and 0.34 or 0.18, 0.02, "black", { r = CFrame.new(0, 0, 0) * A(0, 0, -a), shadow = false })
	end
	for i = 1, 12 do
		local a = rad(i * 30)
		local q = p:b(math.sin(a) * 3.35, 0.5 + math.cos(a) * 3.35 - 0.55, -0.25, 1.3, 1.1, 0.03, "black", { t = 1, shadow = false, r = A(0, 0, -a) })
		P.words(q, Enum.NormalId.Back, ROMAN[i], { px = 60, font = P.TITLE, col = rgb(28, 22, 20), w = 1, h = 1 })
	end
	local maker = p:b(0, 1.5, -0.24, 2.6, 0.5, 0.02, "black", { t = 1, shadow = false }) P.words(maker, Enum.NormalId.Back, "M. SWEETPEA", { px = 60, font = P.TITLE, col = rgb(60, 44, 36), w = 1, h = 1 })
	local place = p:b(0, 1.15, -0.24, 2.6, 0.36, 0.02, "black", { t = 1, shadow = false }) P.words(place, Enum.NormalId.Back, "St Morwen", { px = 60, col = rgb(60, 44, 36), w = 1, h = 1 })
	for i, k in { { -1.1, 0.1 }, { 1.1, 0.1 } } do shape(p, "tube", k[1], k[2], -0.2, V(0.5, 0.1, 0.5), "brass", STAND, { shadow = false }) p:cz(k[1], k[2], -0.21, 0.16, 0.04, "black", FLAT) end -- where the key goes
	-- the hands: both turn about the middle of the face
	local h = sub(p, "HourHand", CFrame.new(0, 0.5, 0))
	h:b(0, -0.5, 0.02, 0.2, 1.7, 0.1, "black", FLAT) shape(h, "tube", 0, 1.5, 0.07, V(0.9, 0.12, 0.9), "black", STAND, { shadow = false }) shape(h, "spike", 0, 2.35, 0.07, V(0.42, 0.9, 0.12), "black", nil, { shadow = false })
	local m = sub(p, "MinuteHand", CFrame.new(0, 0.5, 0))
	m:b(0, -0.8, 0.2, 0.16, 3.7, 0.1, "black", FLAT) shape(m, "tube", 0, 2.55, 0.25, V(0.56, 0.12, 0.56), "black", STAND, { shadow = false }) shape(m, "spike", 0, 3.35, 0.25, V(0.3, 1, 0.1), "black", nil, { shadow = false })
	p:cz(0, 0.5, 0.28, 0.34, 0.24, "brass") p:cz(0, 0.5, 0.44, 0.18, 0.1, "black", FLAT)
	mark("Grab_Hand", CFrame.new(0, 0.5, 0.5), V(9.4, 9.4, 0.4))
	mark("Grab_Pendulum", CFrame.new(0, -7, -0.2), V(3.6, 3.2, 0.8))
	-- a little window, and the pendulum behind it
	p:b(0, -8.6, -0.8, 4.6, 3.7, 0.3, { M.SmoothPlastic, rgb(18, 13, 12) }, FLAT)
	for s = -1, 1, 2 do p:b(s * 2.35, -8.7, -0.55, 0.24, 3.9, 0.4, "brass") end p:b(0, -5, -0.55, 4.9, 0.24, 0.4, "brass")
	local d = sub(p, "Pendulum", CFrame.new(0, 0.5, -0.62))
	d:b(0, -8, 0, 0.1, 6, 0.05, "brass", FLAT) d:cz(0, -7.5, 0.02, 0.75, 0.16, "brass") d:cz(0, -7.5, 0.12, 0.5, 0.06, { M.Metal, rgb(214, 176, 96), 0, 0.2 }, FLAT)
	p.m.Parent = SETS
end

---------------------------------------------------------------- THE WIRELESS
function B.radio()
	local p, mark = start("radio", V(0, 1.1, 15), V(0, 0.3, 0), 44, { V(-4, 8, 10), V(0, 0, 0) }, { V(6, -2, 7) })
	p:b(0, -5.2, -1, 56, 0.6, 10, "oak") for i = -8, 8 do p:b(i * 2.9, -4.62, 1, 0.05, 0.03, 6, "dark", FLAT) end p:b(0, -15, 3.6, 56, 10, 0.4, "dark")
	local LACE = { M.Fabric, rgb(158, 146, 124) }
	p:c(0, -4.62, 0.4, 5.4, 0.04, LACE, FLAT)
	for i = 0, 23 do local a = i / 24 * math.pi * 2 p:c(math.cos(a) * 5.4, -4.62, 0.4 + math.sin(a) * 5.4, 0.72, 0.035, LACE, FLAT) p:c(math.cos(a) * 5.45, -4.6, 0.4 + math.sin(a) * 5.45, 0.24, 0.03, { M.Fabric, rgb(92, 70, 50) }, FLAT) end
	for i = -5, 14 do p:b(-13 + i * 2.9, -5, -5.6, 2.8, 26, 0.3, i % 2 == 0 and { M.Fabric, rgb(74, 88, 74) } or { M.Fabric, rgb(66, 80, 68) }, FLAT) end
	-- the case
	p:b(0, -4.6, -1.4, 13.4, 7.2, 4, "mahog") p:cz(0, 2.6, -1.4, 0.1, 4, "mahog")
	shape(p, "soft", 0, 2.7, -1.4, V(13.5, 3, 4.1), "mahog")
	p:b(0, -4.6, 0.66, 12.6, 6.8, 0.12, "walnut") p:b(0, -4.75, -1.4, 13.9, 0.4, 4.4, "dark")
	for s = -1, 1, 2 do p:c(s * 6.55, -4.4, 0.55, 0.3, 7, "dark") p:s(s * 6.55, 2.7, 0.55, 0.7, "brass") end
	-- speaker: cloth, with a sunrise cut out of the wood in front of it
	p:cz(-3.2, -0.9, 0.7, 2.7, 0.14, "dark") p:cz(-3.2, -0.9, 0.76, 2.45, 0.1, { M.Fabric, rgb(196, 164, 108) }, FLAT)
	shape(p, "tube", -3.2, -0.9, 0.84, V(5.4, 0.22, 5.4), "brass", STAND)
	for i = 0, 8 do local a = rad(10 + i * 20) p:bar(-3.2 + math.cos(a) * 0.7, -2 + math.sin(a) * 0.7, 0.86, -3.2 + math.cos(a) * 3.1 * (0.62 + 0.38 * math.sin(a)), -2 + math.sin(a) * 3.1, 0.86, 0.16, "walnut", FLAT) end
	shape(p, "dome", -3.2, -2.05, 0.86, V(1.6, 0.8, 0.2), "walnut", nil, { shadow = false })
	-- the dial: lit from behind
	p:b(2.9, -0.35, 0.68, 6, 2.7, 0.14, "brass") 
	local glass = p:b(2.9, -0.15, 0.78, 5.6, 2.3, 0.06, { M.Neon, rgb(236, 190, 112) }, { n = "Glass", shadow = false })
	local back = p:b(2.9, -0.1, 0.83, 5.5, 2.2, 0.02, { M.SmoothPlastic, rgb(250, 224, 164), 0 }, { shadow = false, n = "Scale" })
	local g = Instance.new("SurfaceGui") g.Face, g.SizingMode, g.PixelsPerStud, g.LightInfluence, g.Parent = Enum.NormalId.Back, Enum.SurfaceGuiSizingMode.PixelsPerStud, 70, 0.15, back
	local names = { "HOME", "LIGHT", "PARIS", "THIRD", "OSLO", "NORTH", "WEST", "MOON" }
	for i, n in names do
		local l = Instance.new("TextLabel")
		l.Size, l.Position, l.BackgroundTransparency, l.Text, l.TextSize, l.FontFace, l.TextColor3 = UDim2.fromScale(0.125, 0.26), UDim2.fromScale((i - 1) * 0.125, i % 2 == 0 and 0.08 or 0.68), 1, n, 13, P.BODY, rgb(96, 42, 24)
		l.Parent = g
	end
	for i = 0, 40 do local f = Instance.new("Frame") f.BorderSizePixel, f.BackgroundColor3, f.Size, f.Position, f.AnchorPoint, f.Parent = 0, rgb(96, 42, 24), UDim2.fromOffset(2, i % 5 == 0 and 34 or 18), UDim2.fromScale(0.03 + i / 40 * 0.94, 0.5), Vector2.new(0.5, 0.5), g end
	local n = sub(p, "Needle", CFrame.new(0.3, 1, 0.92)) n:b(0, -1.05, 0, 0.08, 2.1, 0.05, { M.Neon, rgb(220, 40, 30) }, FLAT)
	local lamp = mark("Glow", CFrame.new(2.9, 1, 1.8)) p:light(lamp, rgb(255, 190, 110), 0.7, 8)
	-- knobs
	local k = sub(p, "Knob", CFrame.new(4.1, -2.5, 0.9))
	k:cz(0, 0, 0.1, 1.15, 0.3, "brass") k:cz(0, 0, 0.42, 0.98, 0.5, "bakelite") k:cz(0, 0, 0.72, 0.7, 0.14, "bakelite")
	for i = 0, 19 do local a = i / 20 * math.pi * 2 k:cz(math.cos(a) * 0.98, math.sin(a) * 0.98, 0.42, 0.07, 0.5, "bakelite", FLAT) end
	k:b(0, 0.35, 0.8, 0.12, 0.5, 0.05, "brass", FLAT)
	mark("Grab_Knob", CFrame.new(4.1, -2.5, 1.4), V(3.2, 3.2, 1))
	p:cz(0.9, -2.75, 0.95, 0.62, 0.24, "brass") -- the button that keeps the station
	local b = sub(p, "Push", CFrame.new(0.9, -2.75, 1.05)) b:cz(0, 0, 0.12, 0.46, 0.4, "redplastic")
	mark("Grab_Push", CFrame.new(0.9, -2.75, 1.4), V(1.5, 1.5, 0.9))
	local tag = p:b(0.9, -4.36, 0.75, 1.5, 0.45, 0.04, "brass", FLAT) P.words(tag, Enum.NormalId.Back, "KEEP", { px = 60, font = P.TITLE })
	local tag2 = p:b(4.1, -4.36, 0.75, 1.9, 0.45, 0.04, "brass", FLAT) P.words(tag2, Enum.NormalId.Back, "TUNING", { px = 60, font = P.TITLE })
	-- a photo and a mug, like on anybody's wireless
	p:c(-8.6, -4.6, 2.2, 0.75, 1.6, "bluechina") p:c(-8.6, -3.06, 2.2, 0.62, 0.03, { M.SmoothPlastic, rgb(104, 60, 30) }, FLAT) shape(p, "tube", -9.45, -3.8, 2.2, V(0.9, 0.2, 0.9), "bluechina", STAND)
	local fr = p:b(8.9, -4.6, 0.4, 2.6, 3.2, 0.2, "brass", { r = A(-0.16, -0.3, 0) }) local ph = p:b(8.9, -4.4, 0.52, 2.2, 2.8, 0.05, "paper", { r = A(-0.16, -0.3, 0), shadow = false }) ph.CFrame = fr.CFrame * CFrame.new(0, 0, 0.11) * A(0, math.pi, 0) P.portrait(ph, 31, { photo = true })
	p.m.Parent = SETS
end

---------------------------------------------------------------- THE PROJECTOR
B.ROLLERS = { V(-3.1, 1.9, 1.05), V(-1.1, 2.5, 1.05), V(0.9, 1.6, 1.05), V(1.5, -0.4, 1.05), V(0.3, -2.1, 1.05), V(-1.9, -2.6, 1.05), V(-4.1, -2, 1.05) }
function B.projector()
	local p, mark = start("projector", V(0, 0.6, 16.6), V(0, 0.4, 0), 45, { V(-4, 8, 11), V(0, 0, 0) }, { V(7, -1, 7) })
	for i = -13, 13 do p:b(i * 1.9, -14, -3, 1.86, 32, 0.4, i % 2 == 0 and { M.Wood, rgb(70, 48, 36) } or { M.Wood, rgb(64, 43, 32) }, FLAT) end
	p:b(0, -7.2, 0, 56, 0.6, 8, "oak") p:b(0, -17, 3.6, 56, 10, 0.4, "dark")
	local body = { M.Metal, rgb(46, 66, 56), 0, 0.03 }
	p:b(-0.8, -4.6, -0.6, 7.2, 8.4, 2.4, body) shape(p, "soft", -0.8, 3.9, -0.6, V(7.3, 1.6, 2.5), body)
	p:b(-0.8, -6.6, -0.6, 8, 2, 3, body) for s = -1, 1, 2 do p:c(-0.8 + s * 3.2, -7, 0, 0.6, 0.5, "rubber") end
	p:b(-0.8, -4.2, 0.62, 6.6, 7.6, 0.08, { M.Metal, rgb(58, 82, 70) }, FLAT)
	local plate = p:b(-0.8, -6.1, 0.94, 3.4, 0.9, 0.06, "brass", FLAT) P.words(plate, Enum.NormalId.Back, "SWEETPEA  No. 31", { px = 50, font = P.TITLE })
	-- lamp house, lens, and the beam that comes out of it
	p:b(4.3, -1.6, -0.6, 3, 3.6, 2, "iron") for i = 0, 4 do p:b(4.3, 0.2 + i * 0.28, 0.42, 2.2, 0.1, 0.06, "black", FLAT) end p:c(4.3, 2, -0.6, 0.7, 1, "iron") p:c(4.3, 3, -0.6, 0.9, 0.2, "iron")
	p:cx(6.7, -0.4, -0.2, 0.9, 1.9, "brass") p:cx(7.9, -0.4, -0.2, 1.1, 0.6, "brass") p:cx(8.22, -0.4, -0.2, 0.86, 0.1, { M.Glass, rgb(150, 180, 210), 0.1, 0.3 }, { n = "Lens" })
	local beam = shape(p, "frustum", 13, -0.4, -0.2, V(6.4, 9.4, 6.4), { M.Neon, rgb(255, 236, 190), 1 }, A(0, 0, math.pi / 2), { shadow = false, n = "Beam" }) beam.Transparency = 1
	-- the reels, on their arms
	p:bar(-2, 3.6, -0.2, -5.4, 5.4, -0.2, 0.5, "iron") p:bar(-2.6, -4, -0.2, -6.4, -3.4, -0.2, 0.5, "iron")
	for _, r in { { "Feed", CFrame.new(-5.6, 5.4, 0.5), 2.7, 2.1 }, { "Take", CFrame.new(-7.4, -3.2, 0.5), 2.7, 0.7 } } do
		local q = sub(p, r[1], r[2])
		q:cz(0, 0, -0.42, r[3], 0.08, "steel") q:cz(0, 0, 0, r[4], 0.7, { M.SmoothPlastic, rgb(40, 28, 26), 0, 0.12 }, { n = "Film" })
		shape(q, "tube", 0, 0, 0.44, V(r[3] * 2, 0.1, r[3] * 2), "steel", STAND)
		for i = 0, 2 do local a = rad(i * 120 + 30) q:bar(math.cos(a) * 0.3, math.sin(a) * 0.3, 0.44, math.cos(a) * (r[3] - 0.2), math.sin(a) * (r[3] - 0.2), 0.44, 0.1, "steel", { w = 0.6, shadow = false }) end
		q:cz(0, 0, 0.5, 0.42, 0.24, "brass")
	end
	-- the rollers it has to go round, in order
	for i, at in B.ROLLERS do
		local q = sub(p, "Roller" .. i, CFrame.new(at))
		q:cz(0, 0, -0.2, 0.42, 0.7, "steel") q:cz(0, 0, 0.18, 0.56, 0.1, "brass", { n = "Rim" })
		for j = 0, 7 do local a = j / 8 * math.pi * 2 q:cz(math.cos(a) * 0.44, math.sin(a) * 0.44, -0.2, 0.06, 0.5, "steel", FLAT) end
		local t = q:b(0, -0.3, 0.26, 0.6, 0.6, 0.02, "black", { t = 1, shadow = false }) P.words(t, Enum.NormalId.Back, tostring(i), { px = 70, font = P.TITLE, col = rgb(50, 30, 24), w = 1, h = 1 })
	end
	local gate = p:b(1.5, -0.4 - 0.9, 0.75, 1.5, 1.8, 0.24, "iron") gate.Name = "Gate"
	-- the end of the film, with a tab to hold it by
	local e = sub(p, "Tab", CFrame.new(-4.4, 3.2, 1.2)) e:b(0, -0.3, 0, 0.9, 0.6, 0.08, { M.SmoothPlastic, rgb(230, 206, 150) }, FLAT) e:b(0.3, -0.3, 0.05, 0.14, 0.6, 0.03, { M.SmoothPlastic, rgb(190, 40, 34) }, FLAT)
	mark("Grab_Tab", CFrame.new(-4.4, 3.2, 1.2), V(1.7, 1.5, 0.8))
	-- the switch
	p:b(-3.2, -6.3, 0.95, 1.5, 1.5, 0.1, "brass") local sw = sub(p, "Switch", CFrame.new(-3.2, -5.6, 1)) sw:rod(0, 0, 0, 0, -0.7, 0.75, 0.13, "steel") sw:s(0, -0.75, 0.8, 0.44, "redplastic")
	mark("Grab_Switch", CFrame.new(-3.2, -5.7, 1.7), V(1.7, 1.9, 1.2))
	local on, off = p:b(-3.2, -4.72, 1.02, 0.9, 0.36, 0.03, "brass", FLAT), nil P.words(on, Enum.NormalId.Back, "ON", { px = 60, font = P.TITLE })
	-- tins of film
	for i = 0, 2 do p:c(9.4, -6.6 + i * 0.62, 1.4, 1.9 - i * 0.06, 0.56, i % 2 == 0 and "steel" or "lead", { r = CFrame.new(i * 0.2, 0, 0) }) end
	local lab = p:c(9.6, -4.74, 1.4, 1.1, 0.03, "paper", FLAT) lab.Name = "Label"
	p.m.Parent = SETS
end

---------------------------------------------------------------- THE DOLLS' HOUSE: the whole building, a floor at a time, on a board. 1 stud = 17 real ones
B.SCALE = 1 / 17
B.MIDDLE = V(0, 0, 47)
local PAINT = { GH = rgb(150, 98, 60), SG = rgb(124, 40, 44), FO = rgb(160, 60, 54), KI = rgb(196, 190, 170), PA = rgb(170, 150, 112), SR = rgb(120, 110, 96), LA = rgb(150, 170, 176), NU = rgb(150, 176, 196), LI = rgb(70, 100, 74), GP = rgb(186, 120, 134), GB = rgb(170, 110, 150), SE = rgb(196, 160, 110), CL = rgb(130, 96, 70), OF = rgb(110, 90, 72), LO = rgb(206, 190, 196), GE = rgb(180, 192, 204), TO = rgb(190, 190, 190), UL = rgb(134, 52, 48), BX = rgb(124, 104, 80), CO = rgb(120, 80, 130), AW = rgb(104, 88, 74), AE = rgb(170, 130, 140) }
function B.dollhouse()
	local p, mark = start("dollhouse", V(0, 14.6, 10.2), V(0, 0.2, 0.5), 46, { V(-5, 12, 7), V(0, 0, 0), rgb(255, 216, 168), 3 }, { V(6, 5, 6) })
	p:b(0, -1.2, -4, 70, 0.5, 44, "dark") p:b(0, -0.7, 0, 17.4, 0.6, 14, "mahog") p:b(0, -0.12, 0, 16.6, 0.1, 13.2, { M.Fabric, rgb(44, 74, 56) }, FLAT)
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:s(sx * 8.5, 0, sz * 6.8, 0.7, "brass") end end
	local FLOORS = { { "Up", "attic", { "UL", "BX", "CO", "AW", "AE" } }, { "Down", "house", { "GH", "SG", "DR", "PS", "BS", "WC", "EC", "FO", "CL", "OF", "TO", "LO", "GE", "KI", "PA", "SR", "LA", "NU", "LI", "GP", "GB", "SE" } }, { "Cellar", "cellar", { "BO", "CC", "PI", "GT", "CG" } } }
	for _, f in FLOORS do
		local q = sub(p, "Floor" .. f[1])
		if f[1] == "Up" then -- the balcony goes round three sides of the hall
			for i, r in { { -60, 0, 60, 12 }, { -60, 12, -50, 101 }, { 50, 12, 60, 101 } } do
				local x1, x2, z1, z2 = -r[3] * B.SCALE, -r[1] * B.SCALE, -(r[4] - B.MIDDLE.Z) * B.SCALE, -(r[2] - B.MIDDLE.Z) * B.SCALE
				local floor = q:b((x1 + x2) / 2, 0, (z1 + z2) / 2, x2 - x1 - 0.04, 0.1, z2 - z1 - 0.02, { M.Wood, rgb(146, 100, 62) }, { shadow = false })
				if i == 1 then P.words(floor, Enum.NormalId.Top, "balcony", { px = 60, font = P.TITLE, col = rgb(252, 244, 224) }).Rotation = 90 end
			end
		end
		for _, key in f[3] do
			local r = Place.ROOMS[key]
			local x1, x2, z1, z2 = (r[3] - B.MIDDLE.X) * B.SCALE, (r[5] - B.MIDDLE.X) * B.SCALE, (r[4] - B.MIDDLE.Z) * B.SCALE, (r[6] - B.MIDDLE.Z) * B.SCALE
			-- seen from the front door: x goes the other way, and the front of the house is nearest you
			x1, x2, z1, z2 = -x2, -x1, -z2, -z1
			local w, d, x, z = x2 - x1, z2 - z1, (x1 + x2) / 2, (z1 + z2) / 2
			local lift = key == "SG" and 0.24 or 0
			local floor = q:b(x, 0, z, w - 0.06, 0.1 + lift, d - 0.06, { M.Wood, PAINT[key] or rgb(140, 116, 92) }, { n = "Room" .. key, shadow = false })
			for _, e in { { 0, -1 }, { 0, 1 }, { -1, 0 }, { 1, 0 } } do -- walls you can see over
				q:b(x + e[1] * (w / 2 - 0.05), 0.02, z + e[2] * (d / 2 - 0.05), e[1] ~= 0 and 0.08 or w, 0.42, e[1] ~= 0 and d or 0.08, { M.Wood, rgb(214, 200, 168) }, FLAT)
			end
			local sg = Instance.new("SurfaceGui") sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 0.6
			local l = Instance.new("TextLabel") l.AnchorPoint, l.Position, l.BackgroundTransparency, l.TextScaled, l.TextWrapped, l.FontFace, l.TextColor3 = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 1, true, true, P.TITLE, rgb(252, 244, 224)
			local tall = w < d * 0.45 -- long thin rooms have their names written up the middle
			l.Rotation, l.Size = tall and 0 or 90, tall and UDim2.fromOffset(d * 60 - 20, w * 60 - 8) or UDim2.fromOffset(w * 60 - 14, d * 60 - 14)
			l.Text = (r[1]:gsub("^the ", ""))
			l.TextStrokeTransparency, l.TextStrokeColor3 = 0.4, rgb(40, 26, 20)
			local c = Instance.new("UITextSizeConstraint") c.MaxTextSize = 30 c.Parent = l

			l.Parent, sg.Parent = sg, floor
		end
	end
	-- three wooden tabs along the front to choose a floor
	for i, t in { { "Up", "UPSTAIRS" }, { "Down", "DOWNSTAIRS" }, { "Cellar", "CELLAR" } } do
		local q = sub(p, "Tab" .. t[1], CFrame.new(-10.4 + i * 5.2, 0, 8.1))
		q:b(0, -0.75, 0, 4.4, 0.6, 1.3, "mahog") local f = q:b(0, -0.15, 0, 4.2, 0.06, 1.1, "cream", { n = "Paint", shadow = false })
		local sg = Instance.new("SurfaceGui") sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence, sg.Parent = Enum.NormalId.Top, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 0.8, f
		local l = Instance.new("TextLabel") l.Name, l.Size, l.BackgroundTransparency, l.TextScaled, l.FontFace, l.TextColor3, l.Text, l.Parent = "Label", UDim2.fromOffset(4.2 * 50 - 16, 1.1 * 50 - 10), 1, true, P.TITLE, rgb(70, 34, 26), t[2], sg
		l.AnchorPoint, l.Position, l.Rotation = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), 90
		mark("Grab_" .. t[1], CFrame.new(-10.4 + i * 5.2, 0, 8.1), V(4.6, 0.9, 1.5))
	end
	-- the dolls. Pegs with faces painted on
	local function doll(name, body, hair, extra)
		local q = sub(p, name, CFrame.new(-10.6, 0, 0))
		shape(q, "skirt", 0, 0.3, 0, V(0.62, 0.6, 0.62), body) shape(q, "egg", 0, 0.7, 0, V(0.42, 0.6, 0.4), body) q:s(0, 1.12, 0, 0.44, { M.SmoothPlastic, rgb(240, 208, 180) })
		shape(q, "dome", 0, 1.24, -0.03, V(0.5, 0.3, 0.5), hair)
		for s = -1, 1, 2 do q:s(s * 0.09, 1.14, 0.2, 0.06, "black", FLAT) end
		if extra then extra(q) end
		return q
	end
	doll("DollGran", { M.Fabric, rgb(196, 126, 146) }, { M.Fabric, rgb(236, 234, 238) }, function(q) q:s(0, 1.46, -0.06, 0.24, { M.Fabric, rgb(236, 234, 238) }) for s = -1, 1, 2 do shape(q, "tube", s * 0.1, 1.14, 0.22, V(0.17, 0.03, 0.17), "brass", STAND, { shadow = false }) end q:rod(0.34, 0, 0.1, 0.34, 0.7, 0.1, 0.03, "dark") end)
	for i = 1, 4 do doll("DollKid" .. i, { M.Fabric, rgb(120, 160, 220) }, { M.Fabric, rgb(96, 60, 38) }) end
	for _, n in { "DollGran", "DollKid1", "DollKid2", "DollKid3", "DollKid4" } do local d = p.m[n] if n ~= "DollGran" then d:ScaleTo(0.72) end end
	p.m.Parent = SETS
end
---------------------------------------------------------------- THE REAL THING: the dolls' house on the landing. It's the village hall, with its front open
function B.landing()
	local attic = workspace.GrandmaGame.Attic
	local UL = attic.Rooms.UL.Furniture
	local old = UL:FindFirstChild("grandhouse") if old then old:Destroy() end
	local O = Place.ORIGIN
	local p = P.pen("grandhouse", CFrame.new(O + V(0, 17, -38.6)) * A(0, math.pi, 0)) -- (its front is -Z, so it's turned to face the landing)
	local BRICK, SLATE, TRIM = { M.Brick, rgb(132, 70, 56) }, { M.Slate, rgb(62, 64, 74) }, { M.SmoothPlastic, rgb(232, 224, 206) }
	local PANE = { M.SmoothPlastic, rgb(255, 206, 128), 0, 0.1 }
	-- the cabinet it stands on
	p:b(0, 0, 0, 9.8, 0.22, 4.8, "dark") p:b(0, 0.22, 0, 9.3, 1.68, 4.3, "mahog") p:b(0, 1.9, 0, 9.9, 0.2, 4.9, "walnut")
	for i = -1, 1 do p:b(i * 2.98, 0.5, -2.17, 2.66, 1.16, 0.1, "walnut") p:b(i * 2.98, 0.62, -2.23, 2.36, 0.92, 0.04, "mahog", FLAT) p:cz(i * 2.98, 1.08, -2.3, 0.13, 0.14, "brass", FLAT) end
	for s = -1, 1, 2 do for z = -1, 1, 2 do p:c(s * 4.62, 0.1, z * 2.12, 0.2, 1.8, "dark") end end
	p:b(0, 2.1, 0, 9.3, 0.06, 4.3, { M.Grass, rgb(66, 96, 56) }, FLAT) p:b(0, 2.12, -1.6, 1.1, 0.06, 1.2, { M.Slate, rgb(150, 142, 128) }, FLAT)
	-- the house
	local Z = 0.75
	p:b(0, 2.14, Z, 8.3, 0.12, 2.9, "oak") p:b(0, 2.26, Z + 1.42, 8.3, 3.64, 0.12, BRICK)
	for s = -1, 1, 2 do
		p:b(s * 4.1, 2.26, Z, 0.12, 3.64, 2.9, BRICK)
		p:b(s * 1.72, 2.26, Z, 0.08, 3.64, 2.8, TRIM) p:b(s * 2.9, 2.26, Z, 0.08, 1.7, 2.8, TRIM) p:b(s * 2.9, 4.06, Z, 0.08, 1.84, 2.8, TRIM)
		p:b(s * 2.92, 3.96, Z, 2.36, 0.1, 2.86, "oak")
		p:b(s * 3.35, 6.5, Z + 0.5, 0.5, 1.25, 0.5, BRICK) for i = -1, 1, 2 do p:c(s * 3.35 + i * 0.12, 7.75, Z + 0.5, 0.09, 0.26, { M.Slate, rgb(150, 84, 60) }, FLAT) end
	end
	for _, w in { { -3.5, 2.26, "sage" }, { -2.3, 2.26, "cream" }, { 2.3, 2.26, "greencloth" }, { 3.5, 2.26, "navy" }, { -3.5, 4.06, "tan" }, { -2.3, 4.06, "rose" }, { 2.3, 4.06, "redcloth" }, { 3.5, 4.06, "mustard" } } do p:b(w[1], w[2], Z + 1.33, 1.1, 1.64, 0.05, w[3], FLAT) end
	p:b(0, 2.26, Z + 1.33, 3.36, 3.6, 0.05, "oxblood", FLAT)
	p:w(0, 5.9, Z - 0.8, 8.9, 1.3, 1.62, SLATE, 0) p:w(0, 5.9, Z + 0.82, 8.9, 1.3, 1.62, SLATE, 180) p:b(0, 7.16, Z + 0.01, 8.95, 0.1, 0.16, "dark", FLAT)
	p:b(0, 5.88, Z - 1.5, 8.6, 0.14, 0.2, TRIM, FLAT)
	-- the sign over the door, with its bulbs
	local sign = p:b(0, 5.95, Z - 1.62, 3.3, 0.86, 0.14, "oxblood") P.words(sign, Enum.NormalId.Front, "ST MORWEN VILLAGE HALL", { px = 90, font = P.TITLE, col = rgb(255, 222, 150), glow = true })
	for i = -5, 5 do for _, y in { 5.95, 6.8 } do p:s(i * 0.32, y, Z - 1.7, 0.1, "bulb", { shadow = false }) end end
	-- the front, folded open on its hinges
	for s = -1, 1, 2 do
		local hinge = CFrame.new(s * 4.12, 0, Z - 1.5) * A(0, s * rad(62), 0)
		local function on(x, y, z, w, h, d, look, o) o = o or {} local at = hinge * CFrame.new(-s * x, 0, z) o.r = at.Rotation return p:b(at.X, y, at.Z, w, h, d, look, o) end
		on(-1.2, 2.26, 0, 2.4, 3.64, 0.12, BRICK) on(-1.2, 3.98, -0.02, 2.44, 0.12, 0.16, TRIM, FLAT) on(-1.2, 5.8, -0.02, 2.44, 0.12, 0.16, TRIM, FLAT)
		for _, x in { -0.62, -1.78 } do for _, y in { 2.62, 4.36 } do for _, z in { -0.07, 0.07 } do on(x, y - 0.05, z, 0.74, 1.12, 0.04, TRIM, { shadow = false }) on(x, y, z * 1.35, 0.6, 0.98, 0.03, PANE, { shadow = false }) on(x, y, z * 1.6, 0.05, 0.98, 0.02, TRIM, { shadow = false }) on(x, y + 0.46, z * 1.6, 0.6, 0.05, 0.02, TRIM, { shadow = false }) end end end
	end
	-- the hall: a stage, curtains, the cage, and rows of people facing it
	p:b(0, 2.26, Z + 0.9, 3.3, 0.34, 0.95, "redcloth") for s = -1, 1, 2 do p:b(s * 1.36, 2.6, Z + 0.62, 0.5, 2.6, 0.22, "velvet") end p:b(0, 4.9, Z + 0.6, 3.3, 0.36, 0.2, "velvet")
	shape(p, "tube", 0.8, 3, Z + 0.95, V(0.62, 0.36, 0.62), "brass", STAND, FLAT) p:c(0.8, 2.6, Z + 0.95, 0.14, 0.12, "dark", FLAT)
	local COAT = { "navy", "rose", "mustard", "sage", "oxblood", "cream", "tan", "redcloth" }
	for r = 0, 2 do for c = -2, 2 do if (r * 5 + c) % 7 ~= 0 then local x, z = c * 0.56, Z + 0.1 - r * 0.46 p:b(x, 2.26, z, 0.32, 0.22, 0.26, "dark", FLAT) shape(p, "egg", x, 2.62, z, V(0.26, 0.4, 0.24), COAT[(r * 3 + c + 9) % 8 + 1], nil, FLAT) p:s(x, 2.9, z, 0.22, "china", { shadow = false }) p:s(x, 2.95, z - 0.03, 0.2, "sheet", { shadow = false }) end end end
	-- little rooms: kitchen, laundry, library, nursery, and what's upstairs
	p:b(-2.3, 2.26, Z + 1, 0.7, 0.62, 0.42, "black", FLAT) p:b(-2.3, 2.42, Z + 0.78, 0.34, 0.24, 0.03, "flame", FLAT) p:b(-2.3, 2.26, Z - 0.1, 0.74, 0.44, 0.5, "pine", FLAT) p:c(-2.3, 2.7, Z - 0.1, 0.1, 0.14, "bluechina", FLAT)
	for i = 0, 1 do p:c(-3.3 - i * 0.42, 2.26, Z + 0.9, 0.18, 0.4, "copper", FLAT) end p:rod(-4, 3.5, Z, -3, 3.5, Z, 0.015, "iron", FLAT) for i = 0, 2 do p:b(-3.8 + i * 0.32, 3.02, Z, 0.24, 0.46, 0.03, i % 2 == 0 and "sheet" or "rose", FLAT) end
	for i = 0, 2 do p:b(2.3, 2.32 + i * 0.46, Z + 1.14, 1, 0.05, 0.3, "oak", FLAT) for j = 0, 6 do p:b(1.92 + j * 0.13, 2.37 + i * 0.46, Z + 1.14, 0.09, 0.3 + (j * i) % 3 * 0.03, 0.2, COAT[(i * 3 + j) % 8 + 1], FLAT) end end p:b(2.3, 2.26, Z - 0.1, 0.5, 0.3, 0.5, "velvet", FLAT)
	for _, x in { 3.24, 3.76 } do p:b(x, 2.26, Z + 0.7, 0.36, 0.24, 0.9, "sheet", FLAT) p:b(x, 2.5, Z + 0.55, 0.38, 0.06, 0.6, "redcloth", FLAT) end
	p:b(-2.3, 4.06, Z + 0.7, 0.4, 0.5, 0.4, "iron", FLAT) p:cx(-2.05, 4.42, Z + 0.7, 0.07, 0.2, "brass", FLAT) shape(p, "tube", -2.42, 4.72, Z + 0.7, V(0.34, 0.06, 0.34), "steel", STAND, FLAT)
	for i, x in { -3.75, -3.3, -3.6 } do p:b(x, i == 3 and 4.4 or 4.06, Z + 0.9, 0.38, 0.34, 0.36, "pine", FLAT) end
	for i = 0, 3 do p:b(2 + i * 0.22, 4.06, Z + 1, 0.16, 0.4, 0.16, COAT[i + 1], FLAT) p:s(2.08 + i * 0.22 - 0.08, 4.54, Z + 1, 0.16, "china", FLAT) end
	p:b(3.5, 4.06, Z + 0.8, 0.6, 0.5, 0.36, "cream", FLAT) p:w(3.5, 4.56, Z + 0.8, 0.66, 0.26, 0.42, "slate", 90, FLAT)
	-- lights in every window
	for _, l in { { 0, 4.7, Z, 1.1, 6 }, { -2.9, 3.7, Z - 0.3, 0.5, 3.4 }, { 2.9, 3.7, Z - 0.3, 0.5, 3.4 }, { -2.9, 5.5, Z - 0.3, 0.4, 3 }, { 2.9, 5.5, Z - 0.3, 0.4, 3 } } do local q = p:s(l[1], l[2], l[3], 0.13, "bulb", { n = "Bulb", shadow = false }) p:light(q, rgb(255, 190, 110), l[4], l[5]) end
	-- and her, on the stage, bigger than everybody else
	shape(p, "skirt", -0.3, 2.78, Z + 0.8, V(0.42, 0.42, 0.42), { M.Fabric, rgb(196, 126, 146) }, nil, FLAT) shape(p, "egg", -0.3, 3.1, Z + 0.8, V(0.3, 0.46, 0.28), { M.Fabric, rgb(196, 126, 146) }, nil, FLAT) p:s(-0.3, 3.42, Z + 0.8, 0.3, "china", FLAT) p:s(-0.3, 3.5, Z + 0.84, 0.3, "sheet", FLAT) p:s(-0.3, 3.68, Z + 0.86, 0.16, "sheet", FLAT)
	for i, c in { rgb(214, 70, 60), rgb(70, 130, 220), rgb(80, 180, 96), rgb(236, 190, 60) } do local x = -0.9 + (i - 1) * 0.6 p:c(x, 2.16, -1.75, 0.09, 0.3, { M.Fabric, c }, FLAT) p:s(x, 2.54, -1.75, 0.2, "china", FLAT) end -- four little ones, outside the front door
	local plate = p:b(0, 1.93, -2.47, 3.4, 0.14, 0.03, "brass", FLAT) P.words(plate, Enum.NormalId.Front, "A PLACE FOR EVERYONE", { px = 160, font = P.TITLE })
	p:hit(9.8, 7.4, 4.8, 0, 0, 0)
	p.m.Parent = UL
	local spot = attic.Spots:FindFirstChild("DollHouse") or attic.Spots.Loot1:Clone()
	spot.Name, spot.CFrame, spot.Parent = "DollHouse", CFrame.new(O + V(0, 20.6, -35.4)), attic.Spots
	return #p.m:GetDescendants()
end
---------------------------------------------------------------- THE CAT. From across the room she looks fine. Close up: a button for an eye, and stitches
function B.cat()
	local home = game.ServerStorage.GrandmaV4.Characters
	local old = home:FindFirstChild("Cat") if old then old:Destroy() end
	local p = P.pen("Cat", CFrame.new(0, 0, 0))
	local FUR, DARK, WHITE = { M.Fabric, rgb(74, 74, 84) }, { M.Fabric, rgb(48, 48, 58) }, { M.Fabric, rgb(232, 228, 220) }
	local PINK, THREAD = { M.SmoothPlastic, rgb(214, 140, 140) }, { M.SmoothPlastic, rgb(180, 40, 40) }
	local function thread(x1, y1, z1, x2, y2, z2, t, look) -- thinner than a part can be (they stop at 0.05)
		local q = p:bar(x1, y1, z1, x2, y2, z2, 0.05, look or THREAD, FLAT)
		local mesh = Instance.new("SpecialMesh")
		mesh.MeshType, mesh.Scale, mesh.Parent = Enum.MeshType.Brick, V(t / 0.05, t / 0.05, 1), q
		return q
	end
	shape(p, "egg", 0, 0.62, 0.26, V(1.02, 1.12, 1.1), FUR)
	shape(p, "egg", 0, 0.9, -0.08, V(0.78, 1.2, 0.74), FUR, A(rad(-10), 0, 0))
	shape(p, "egg", 0, 0.92, -0.24, V(0.5, 0.92, 0.5), WHITE, A(rad(-10), 0, 0), FLAT)
	for s = -1, 1, 2 do
		shape(p, "egg", s * 0.4, 0.38, 0.2, V(0.42, 0.76, 0.86), FUR, A(0, 0, s * -0.12))
		p:e(s * 0.44, 0.09, -0.16, 0.27, 0.18, 0.56, FUR, FLAT) p:e(s * 0.44, 0.085, -0.34, 0.25, 0.17, 0.24, WHITE, FLAT)
		p:rod(s * 0.2, 0.86, -0.3, s * 0.2, 0.1, -0.46, 0.125, FUR, FLAT) p:e(s * 0.2, 0.09, -0.54, 0.27, 0.18, 0.36, WHITE, FLAT)
		for i = -1, 1, 2 do thread(s * 0.2 + i * 0.05, 0.05, -0.712, s * 0.2 + i * 0.05, 0.13, -0.69, 0.012, DARK) end
	end
	-- her head
	p:e(0, 1.62, -0.24, 0.88, 0.76, 0.76, FUR) p:e(0, 1.52, -0.44, 0.52, 0.42, 0.44, WHITE, FLAT)
	for s = -1, 1, 2 do
		p:e(s * 0.11, 1.49, -0.6, 0.25, 0.2, 0.2, WHITE, FLAT)
		shape(p, "spike", s * 0.27, 2, -0.2, V(0.36, 0.46, 0.18), FUR, A(rad(6), 0, s * -0.26)) shape(p, "spike", s * 0.265, 1.97, -0.26, V(0.2, 0.3, 0.1), PINK, A(rad(6), 0, s * -0.26), FLAT)
		for i = -1, 1 do thread(s * 0.16, 1.49 + i * 0.03, -0.66, s * 0.6, 1.49 + i * 0.1, -0.6, 0.011, WHITE) end
	end
	p:e(0, 1.575, -0.675, 0.12, 0.08, 0.07, PINK, FLAT) thread(0, 1.55, -0.7, 0, 1.47, -0.7, 0.014, DARK) for s = -1, 1, 2 do thread(0, 1.47, -0.7, s * 0.09, 1.43, -0.685, 0.014, DARK) end
	for i, y in { 1.86, 1.93, 1.98 } do p:e(0, y, -0.42 + i * 0.09, 0.34 - i * 0.05, 0.045, 0.2, DARK, FLAT) end -- tabby marks
	-- one glass eye, that shines, and one button
	p:s(-0.19, 1.69, -0.535, 0.2, { M.Neon, rgb(214, 226, 84) }, { shadow = false, n = "Eye" }) p:e(-0.193, 1.69, -0.628, 0.05, 0.16, 0.03, "black", FLAT)
	local r = A(0, rad(-14), 0)
	p:cz(0.2, 1.69, -0.585, 0.115, 0.05, { M.SmoothPlastic, rgb(26, 24, 26), 0, 0.12 }, { shadow = false, r = r }) p:cz(0.203, 1.69, -0.592, 0.085, 0.05, { M.SmoothPlastic, rgb(52, 48, 50) }, { shadow = false, r = r })
	thread(0.165, 1.655, -0.632, 0.246, 1.725, -0.612, 0.018) thread(0.165, 1.725, -0.632, 0.246, 1.655, -0.612, 0.018)
	-- stitches down her side, and across the top of her head
	thread(0.395, 1.12, -0.06, 0.5, 0.86, 0.16, 0.018) thread(0.5, 0.86, 0.16, 0.62, 0.5, 0.22, 0.018)
	for i = 0, 6 do local t = i / 6 local x, y, z = 0.41 + t * 0.21, 1.09 - t * 0.56, -0.02 + t * 0.24 thread(x, y - 0.02, z - 0.09, x + 0.015, y + 0.02, z + 0.08, 0.02) end
	thread(0.3, 1.93, -0.36, 0.415, 1.72, -0.42, 0.016) for i = 0, 4 do local t = i / 4 local x, y, z = 0.31 + t * 0.1, 1.91 - t * 0.17, -0.375 - t * 0.04 thread(x - 0.045, y - 0.03, z - 0.03, x + 0.045, y + 0.03, z + 0.03, 0.016) end
	-- her tail, round her feet, and her collar
	p:bend({ { 0, 0.2, 0.74 }, { 0.34, 0.16, 0.86 }, { 0.68, 0.14, 0.72 }, { 0.86, 0.13, 0.36 }, { 0.86, 0.13, -0.04 }, { 0.72, 0.13, -0.38 } }, 0.12, FUR, FLAT) p:e(0.66, 0.13, -0.5, 0.24, 0.23, 0.36, WHITE, { shadow = false, r = A(0, rad(24), 0) })
	shape(p, "tube", 0, 1.27, -0.18, V(0.66, 0.11, 0.62), "redcloth", A(rad(-8), 0, 0), FLAT)
	p:cz(0, 1.14, -0.52, 0.11, 0.03, "brass", FLAT)
	local mid = Instance.new("Part") mid.Name, mid.Size, mid.Transparency, mid.CFrame = "Middle", V(0.2, 0.2, 0.2), 1, CFrame.new(0, 0, 0)
	mid.Anchored, mid.CanCollide, mid.CanQuery, mid.CanTouch, mid.Parent = true, false, false, false, p.m
	p.m.PrimaryPart = mid
	for _, d in p.m:GetDescendants() do if d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch = false, false, false end end
	p.m.Parent = home
	return #p.m:GetDescendants()
end
---------------------------------------------------------------- THE BALCONY RAIL: turned posts you can peep through, instead of a wall
function B.balcony()
	local map = workspace.GrandmaGame
	local old = map.Hall.Props:FindFirstChild("BalconyRail") if old then old:Destroy() end
	local p = P.pen("BalconyRail", CFrame.new(Place.ORIGIN))
	local n = 0
	for _, w in map.Structure:GetChildren() do
		if w.Name == "Parapet" and w.Position.Y - Place.ORIGIN.Y > 16 then
			w.Transparency, w.CastShadow, w.CanQuery = 1, false, false -- (it still stops you falling off)
			local at, along = w.Position - Place.ORIGIN, w.Size.X > w.Size.Z
			local long, base = along and w.Size.X or w.Size.Z, at.Y - w.Size.Y / 2
			local count = math.floor(long / 1.55)
			p:b(at.X, base + 0.12, at.Z, along and long or 0.42, 0.2, along and 0.42 or long, "dark", FLAT)
			for i = 1, count do
				local d = (i - 0.5) / count * long - long / 2
				local x, z = at.X + (along and d or 0), at.Z + (along and 0 or d)
				if i % 8 == 1 then p:b(x, base, z, 0.62, w.Size.Y, 0.62, "mahog", FLAT)
				else p:c(x, base + 0.3, z, 0.12, w.Size.Y - 0.3, "mahog", FLAT) shape(p, "egg", x, base + 1.15, z, V(0.4, 1.1, 0.4), "mahog", nil, FLAT) end
				n += 1
			end
		end
	end
	for _, d in p.m:GetDescendants() do if d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch = false, false, false end end
	for _, d in map.Hall:GetDescendants() do if d.Name == "Baluster" and d.Parent.Name == "Balcony" and d:IsA("BasePart") then d.Transparency, d.CastShadow, d.CanCollide, d.CanQuery = 1, false, false, false end end -- (the flat ones they replace)
	p.m.Parent = map.Hall.Props
	return n
end
function B.all() local out = {} for _, n in { "clock", "radio", "projector", "dollhouse" } do B[n]() table.insert(out, n .. " " .. #SETS[n]:GetDescendants()) end return table.concat(out, ", ") end
return B
