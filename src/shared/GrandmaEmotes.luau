-- EMOTES: what each one does. The shop window and the game both use this, so they look the same in both.
--   local e = Emotes.start(kid, id, folder)   puts it on (kid = anything with a kid's joints)
--   e.step(t, dt)   every PreSimulation, t = seconds since it began.   e.stop()   when it's over.   e.secs = how long it lasts (nil: till you move)
-- The names, how rare they are and where they come from are in GrandmaCosmetics.
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Film = require(RS:WaitForChild("GrandmaFilm"))
local Items = require(RS:WaitForChild("GrandmaItemModels"))
local shapes = RS:WaitForChild("GrandmaShapes")
local V, A, M, rgb = Vector3.new, CFrame.Angles, Enum.Material, Color3.fromRGB
local sin, cos, rad, pi, abs, max, clamp, noise = math.sin, math.cos, math.rad, math.pi, math.abs, math.max, math.clamp, math.noise
local smooth = Film.smooth
local E = { list = {} }
local L = E.list
local function make(class, props, parent) local o = Instance.new(class) for k, v in props do o[k] = v end o.Parent = parent return o end
local FLOOR = -1.9 -- from the middle of a kid to the floor

---------------------------------------------------------------- THE ONES ROBLOX MADE
L.emote_wave = { anim = 507770239, secs = 3.2 }
L.emote_point = { anim = 507770453, secs = 2.6 }
L.emote_laugh = { anim = 507770818, secs = 4.4 }
L.emote_cheer = { anim = 507770677, secs = 4.2 }
L.emote_dance = { anim = 507771019 }
L.emote_dance2 = { anim = 507776043 }
L.emote_dance3 = { anim = 507777268 }

---------------------------------------------------------------- AND OURS.  pose(b, t, e, dt): b("Neck", cframe) bends a joint on top of standing still
-- (e.on(part, cframe) keeps something in the right place: the cframe is from the middle of the kid. e.hand(side) is where a hand is)
L.emote_bow = { secs = 3.6, pose = function(b, t)
	local u = smooth(t / 0.6) * (1 - smooth((t - 2.5) / 0.7))
	b("Waist", A(-1.05 * u, 0, 0)) b("Neck", A(-0.2 * u, 0, 0)) b("RightShoulder", A(0.9 * u, 0, -0.75 * u)) b("RightElbow", A(1.5 * u, 0, 0)) b("LeftShoulder", A(-0.5 * u, 0, -0.7 * u))
	b("LeftHip", A(-0.35 * u, 0, 0))
end, extra = function(e, t) if not e.roses and t > 0.9 then e.roses = true for i = 1, 9 do e.toss(rgb(214, 36, 60), i) end end end }
L.emote_gran = { prop = function(e)
	e.stick = e.part(V(0.12, 2.1, 0.12), rgb(92, 54, 32), M.Wood) e.knob = e.part(V(0.6, 0.14, 0.14), rgb(92, 54, 32), M.Wood)
end, pose = function(b, t, e)
	local s = sin(t * 2.2)
	b("Root", CFrame.new(sin(t * 1.1) * 0.12, -0.12, 0) * A(0, 0, sin(t * 1.1) * 0.05))
	b("Waist", A(-0.62 + s * 0.04, 0, sin(t * 1.1) * 0.06)) b("Neck", A(0.5, sin(t * 0.9) * 0.45, sin(t * 7) * 0.03))
	b("RightShoulder", A(0.95 + s * 0.05, 0, 0)) b("RightElbow", A(0.25, 0, 0)) b("LeftShoulder", A(-0.55, 0, -0.1)) b("LeftElbow", A(1.3, 0, 0))
	for n, side in { "Left", "Right" } do b(side .. "Hip", A(0.24 + (n == 1 and s or -s) * 0.12, 0, 0)) b(side .. "Knee", A(-0.42, 0, 0)) end
	local h = e.hand("Right")
	if h then e.stick.CFrame = CFrame.new(V(h.X, e.floor() + 1.05, h.Z)) e.knob.CFrame = CFrame.new(V(h.X, e.floor() + 2.1, h.Z)) * e.turn() * A(0, rad(90), 0) end
end }
L.emote_tea = { anim = 2506281703, prop = function(e) e.cup = Items.build("tea") e.cup:ScaleTo(0.8) e.cup.Parent = e.folder e.steam = e.puff(rgb(240, 240, 246), 5, 0.24, 1.2, V(0, 1, 0)) end, pose = function(b, t, e)
	local sip = smooth(sin(t * 1.5) * 1.6 - 0.4)
	b("Root", CFrame.new(0, -0.92, 0)) b("Waist", A(0.06 * sip, 0, 0)) b("Neck", A(0.2 * sip, sin(t * 0.7) * 0.25 * (1 - sip), 0))
	b("RightShoulder", A(0.75 + 0.75 * sip, 0, -0.25)) b("RightElbow", A(1 + 0.65 * sip, 0, 0)) b("LeftShoulder", A(0.7, 0, 0.1)) b("LeftElbow", A(0.5, 0, 0))
	local h = e.hand("Right")
	if h then e.cup:PivotTo(CFrame.new(h + V(0, 0.22, 0)) * e.turn() * A(-0.5 * sip, 0, 0)) e.steam.CFrame = CFrame.new(h + V(0, 0.5, 0)) end
end }
L.emote_sleep = { prop = function(e) e.next = 0 end, pose = function(b, t)
	local u = smooth(t / 0.8)
	b("Root", CFrame.new(0, -1.42 * u, 0) * A(rad(88) * u, 0, 0)) b("LeftShoulder", A(0.2, 0, -0.3 * u)) b("RightShoulder", A(2.5 * u, 0, -0.4 * u)) b("RightElbow", A(1.3 * u, 0, 0)) b("Waist", A(sin(t * 1.8) * 0.03, 0, 0))
end, extra = function(e, t) if t > e.next and t > 1 then e.next = t + 0.8 e.word("Z", rgb(200, 220, 255), V(0.4, -0.6, 1.3)) end end }
L.emote_dab = { prop = function(e) e.n = 0 end, pose = function(b, t)
	local u = t % 1.7
	local k = smooth(u / 0.16) * (1 - smooth((u - 1.05) / 0.3))
	local m = math.floor(t / 1.7) % 2 == 0 and 1 or -1
	local one, two = m == 1 and "Right" or "Left", m == 1 and "Left" or "Right"
	b("Waist", A(-0.12 * k, m * 0.3 * k, m * 0.14 * k)) b("Neck", A(-0.5 * k, m * 0.6 * k, 0))
	b(one .. "Shoulder", A(1.7 * k, 0, -m * 0.7 * k)) b(one .. "Elbow", A(1.5 * k, 0, 0)) b(two .. "Shoulder", A(1.5 * k, 0, -m * 1.5 * k))
	b("LeftKnee", A(-0.3 * k, 0, 0)) b("LeftHip", A(0.2 * k, 0, 0))
end, extra = function(e, t)
	local n = math.floor((t - 0.1) / 1.7)
	if t > 0.1 and n ~= e.n - 1 then e.n = n + 1 e.splat(({ rgb(226, 40, 60), rgb(60, 110, 240), rgb(60, 190, 90), rgb(250, 200, 50) })[n % 4 + 1]) e.sound("plop", 0.4, 1.1) end
end }
L.emote_house = { prop = function(e)
	e.card = e.part(V(1.1, 1.3, 0.06), rgb(246, 238, 216), M.Cardboard) e.dots = {}
	for i = 0, 14 do e.dots[i] = e.part(V(0.14, 0.14, 0.02), rgb(214, 34, 46)) end
	e.next = 0
end, pose = function(b, t, e)
	local s, up = sin(t * 7), abs(sin(t * 7))
	b("Root", CFrame.new(0, up * 0.9, 0)) b("RightShoulder", A(2.8, 0, 0.15 + s * 0.2)) b("LeftShoulder", A(2.5, 0, -0.5 - s * 0.2)) b("Neck", A(0.25, 0, s * 0.12))
	for _, side in { "Left", "Right" } do b(side .. "Hip", A(0.7 * up, 0, 0)) b(side .. "Knee", A(-1.2 * up, 0, 0)) end
	local h = e.hand("Right")
	if h then
		local cf = CFrame.new(h + V(0, 0.75, 0)) * e.turn() * A(0, 0, s * 0.14)
		e.card.CFrame = cf
		for i = 0, 14 do e.dots[i].CFrame = cf * CFrame.new(-0.4 + i % 5 * 0.2, 0.3 - i // 5 * 0.34, -0.04) end
	end
end, extra = function(e, t) if t > e.next then e.next = t + 1.35 e.word("HOUSE!", rgb(255, 60, 70), V(0, 2.9, 0), 1.5) e.sound("bell", 0.4, 1.1) for i = 1, 12 do e.toss(Color3.fromHSV(i / 12, 0.75, 1), i) end end end }
L.emote_haunt = { prop = function(e) e.mist = e.puff(rgb(190, 214, 255), 14, 1.1, 1.6, V(0, 0.6, 0)) end, pose = function(b, t, e)
	local u = smooth(t / 1.2)
	b("Root", CFrame.new(0, (1.1 + sin(t * 1.5) * 0.28) * u, 0) * A(0.24 * u, t * 0.9, 0)) b("Neck", A(-0.5 * u, 0, sin(t * 0.8) * 0.3)) b("Waist", A(-0.1, 0, sin(t) * 0.08))
	b("RightShoulder", A(1.3 * u, 0, sin(t * 2) * 0.12)) b("LeftShoulder", A(1.3 * u, 0, cos(t * 2) * 0.12)) b("RightElbow", A(0.3, 0, 0)) b("LeftElbow", A(0.3, 0, 0))
	b("RightHip", A(-0.2 + sin(t * 1.3) * 0.14, 0, 0)) b("LeftHip", A(-0.2 - sin(t * 1.3) * 0.14, 0, 0)) b("RightKnee", A(-0.5, 0, 0)) b("LeftKnee", A(-0.7, 0, 0))
	e.on(e.mist, CFrame.new(0, FLOOR + 0.3, 0))
end, extra = function(e, t) if not e.said then e.said = true e.sound("wind", 0.35, 1.4, 3) end end }
L.emote_tantrum = { pose = function(b, t)
	local u, s = smooth(t / 0.4), sin(t * 17)
	b("Root", CFrame.new(0, -1.38 * u, 0) * A(-rad(86) * u, 0, 0)) b("Neck", A(0.8 * u, sin(t * 9) * 0.3, 0))
	b("RightShoulder", A(2.6 + max(0, s) * 0.5, 0, 0.3)) b("LeftShoulder", A(2.6 + max(0, -s) * 0.5, 0, -0.3)) b("RightElbow", A(0.4, 0, 0)) b("LeftElbow", A(0.4, 0, 0))
	b("RightKnee", A(-0.8 - max(0, s) * 0.9, 0, 0)) b("LeftKnee", A(-0.8 - max(0, -s) * 0.9, 0, 0))
end, extra = function(e, t) if t > (e.next or 0.4) then e.next = t + 0.185 e.sound("tap", 0.35, 0.8 + math.random() * 0.3, 0.2) end if t > (e.wah or 0.6) then e.wah = t + 2.4 e.word(({ "NOT FAIR!", "I WON THAT!", "WAAAAH!" })[math.random(1, 3)], rgb(255, 210, 90), V(0, 1.6, -1), 1.3) end end }
L.emote_thing = { prop = function(e)
	e.legs = {}
	for i = 1, 4 do e.legs[i] = { e.shape("pill", V(0.16, 1.7, 0.16), rgb(46, 32, 34)), e.shape("cone", V(0.16, 2, 0.16), rgb(30, 22, 26)) } end
	e.twist = 0
end, pose = function(b, t, e, dt)
	local u = smooth(t / 0.5)
	if math.random() < dt * 2.4 then e.twist = (math.random() - 0.5) * 2.6 end
	e.twist *= math.exp(-dt * 2.2)
	local s = sin(t * 9)
	b("Root", CFrame.new(sin(t * 2) * 0.2, -0.95 * u + abs(s) * 0.06, 0) * A(-rad(78) * u, 0, sin(t * 2) * 0.12)) b("Waist", A(0.3 * u, 0, s * 0.08)) b("Neck", A(1.1 * u, 0, e.twist + sin(t * 1.3) * 0.5))
	for n, side in { "Left", "Right" } do
		local m = n == 1 and -1 or 1
		local k = n == 1 and s or -s
		b(side .. "Shoulder", A((1.9 + k * 0.3) * u, 0, m * 1.0 * u)) b(side .. "Elbow", A(0.75 * u, 0, 0)) b(side .. "Hip", A((1.0 - k * 0.3) * u, 0, m * 0.9 * u)) b(side .. "Knee", A(-1.5 * u, 0, 0))
	end
	for i, l in e.legs do
		local m = i % 2 == 0 and 1 or -1
		local z = i <= 2 and -0.6 or 0.7
		local k = sin(t * 9 + i * 1.9)
		local hip, foot = V(m * 0.3, -0.5, z * 0.4), V(m * (2.1 + k * 0.14), FLOOR, z * (1.9 + k * 0.2))
		local knee = V(m * 1.35, 0.9 + max(0, k) * 0.25, z * 1.2)
		e.span(l[1], hip:Lerp(hip, 1) * u + V(0, 0, 0), knee * u, 0.16) e.span(l[2], knee * u, foot * u + V(0, FLOOR * (1 - u), 0), 0.16)
	end
end, extra = function(e, t) if t > (e.next or 0) then e.next = t + 0.55 + math.random() * 0.8 e.sound("bones", 0.35, 1 + math.random() * 0.5, 0.5) end end }
L.emote_fireworks = { prop = function(e) e.next = 0.3 end, pose = function(b, t)
	local s = sin(t * 4)
	b("RightShoulder", A(2.7, 0, 0.35 + s * 0.1)) b("LeftShoulder", A(2.7, 0, -0.35 - s * 0.1)) b("Neck", A(0.45, sin(t * 1.3) * 0.4, 0)) b("Root", CFrame.new(0, abs(s) * 0.16, 0))
end, extra = function(e, t) if t > e.next then e.next = t + 0.55 + math.random() * 0.5 e.rocket(Color3.fromHSV(math.random(), 0.75, 1), V((math.random() - 0.5) * 6, 5.4 + math.random() * 2.6, (math.random() - 0.5) * 3)) end end }
L.emote_ride = { anim = 2506281703, prop = function(e)
	e.bus = {}
	local function p(size, at, colour, mat, turn) table.insert(e.bus, { e.part(size, colour, mat or M.Cardboard), CFrame.new(at) * (turn or CFrame.identity) }) end
	local RED, CREAM, DARK = rgb(196, 34, 40), rgb(244, 236, 214), rgb(28, 26, 30)
	for _, x in { -1.1, 1.1 } do p(V(0.12, 1.2, 4.2), V(x, -0.95, 0), RED) p(V(0.14, 0.18, 4.22), V(x, -0.3, 0), CREAM) end
	p(V(2.3, 1.2, 0.12), V(0, -0.95, -2.1), RED) p(V(2.3, 1.2, 0.12), V(0, -0.95, 2.1), RED) p(V(2.34, 0.18, 0.14), V(0, -0.3, -2.1), CREAM) p(V(1.2, 0.5, 0.06), V(0, -0.92, -2.18), CREAM)
	for _, x in { -0.8, 0.8 } do p(V(0.08, 0.42, 0.42), V(x, -1, -2.18), rgb(255, 236, 170), M.Neon, A(0, rad(90), 0)) end
	for _, q in { { -1.2, -1.3 }, { 1.2, -1.3 }, { -1.2, 1.3 }, { 1.2, 1.3 } } do p(V(0.24, 0.86, 0.86), V(q[1], -1.5, q[2]), DARK, M.Rubber) end
	for _, z in { -1, 1 } do for _, x in { -1.05, 1.05 } do p(V(0.1, 2.9, 0.1), V(x, 0.7, z * 2), CREAM) end end
	p(V(2.5, 0.14, 4.4), V(0, 2.15, 0), RED) p(V(1.8, 0.5, 0.1), V(0, 1.84, -2.16), DARK)
	for i, b in e.bus do if b[1].Size == V(0.24, 0.86, 0.86) then b[1].Shape = Enum.PartType.Cylinder elseif b[1].Material == M.Neon then b[1].Shape = Enum.PartType.Cylinder end end
end, pose = function(b, t, e)
	local a, u = t * 0.95, smooth(t / 0.8)
	local at = CFrame.new((1 - cos(a)) * 2.4 * u, 0, -sin(a) * 2.4 * u) * A(0, -a * u, sin(t * 9) * 0.02) * CFrame.new(0, abs(sin(t * 11)) * 0.06, 0)
	b("Root", at * CFrame.new(0, -0.55, 0.3)) b("RightShoulder", A(1.15 + sin(t * 3) * 0.2, 0, -0.1)) b("LeftShoulder", A(1.15 - sin(t * 3) * 0.2, 0, 0.1)) b("Neck", A(0.05, -0.2, sin(t * 3) * 0.08))
	for _, q in e.bus do e.on(q[1], at * q[2]) end
end, extra = function(e, t) if t > (e.next or 0.5) then e.next = t + 3.4 e.sound("horn", 0.4, 1.35, 1.2) e.word("BEEP BEEP!", rgb(255, 226, 120), V(0, 3, 0), 1.2) end end }
L.emote_lightning = { prop = function(e) e.n = 0 end, pose = function(b, t)
	local u = t % 3.6
	local up = smooth(u / 0.5) * (1 - smooth((u - 2.2) / 0.6))
	local hit = u > 1.1 and u < 1.9 and 1 or 0
	local j = hit * sin(t * 71) * 0.16
	b("Root", CFrame.new(0, hit * 0.35, 0)) b("RightShoulder", A(2.8 * up, 0, 0.3 * up + j)) b("LeftShoulder", A(2.8 * up, 0, -0.3 * up - j)) b("Neck", A(0.4 * up + j, j, j)) b("Waist", A(j, 0, -j))
	b("RightHip", A(0, 0, hit * 0.4)) b("LeftHip", A(0, 0, -hit * 0.4))
end, extra = function(e, t)
	local n = math.floor((t - 1.1) / 3.6) + 1
	if t > 1.1 and n > e.n then e.n = n e.zap() e.sound("zap", 0.6, 0.9, 1) task.delay(0.9, function() if e.alive then e.cloud(rgb(60, 58, 62)) e.word("ow.", rgb(230, 230, 240), V(0, 2.6, 0), 1.2) end end) end
end }
L.emote_hands = { prop = function(e)
	e.arms = {}
	for i = 1, 5 do
		local a = { e.shape("pill", V(0.3, 2.2, 0.3), rgb(122, 116, 108)), e.shape("ball", V(0.42, 0.4, 0.3), rgb(134, 126, 116)) }
		for n = 1, 4 do a[n + 2] = e.shape("pill", V(0.11, 0.55, 0.11), rgb(134, 126, 116)) end
		e.arms[i] = a
	end
end, pose = function(b, t, e)
	local u = t % 5
	local grab, down, up = smooth((u - 0.3) / 0.6), smooth((u - 1.2) / 1.5), smooth((u - 3.6) / 0.3)
	local y = -4.6 * down * (1 - up) + sin(clamp((u - 3.6) / 0.8, 0, 1) * pi) * 1.4
	local f = down * (1 - up)
	b("Root", CFrame.new(sin(t * 13) * 0.08 * f, y, 0) * A(0, up < 1 and 0 or (u - 3.9) * 9 * (1 - smooth((u - 3.6) / 0.9)), 0))
	b("RightShoulder", A(2.8 * f, 0, 0.3 + sin(t * 15) * 0.4 * f)) b("LeftShoulder", A(2.8 * f, 0, -0.3 - sin(t * 13) * 0.4 * f)) b("Neck", A(0.5 * f, sin(t * 11) * 0.5 * f, 0))
	for i, a in e.arms do
		local w = i / 5 * pi * 2
		local rise = grab * (1 - smooth((u - 2.7) / 0.5)) * (1 - down * 0.35)
		local at = CFrame.new(sin(w) * 1.05, FLOOR - 1.3 + rise * 2.2, cos(w) * 1.05) * A(0, w, 0) * A(-0.3 * grab + sin(t * 4 + i) * 0.06, 0, sin(t * 3 + i * 2) * 0.1)
		e.on(a[1], at) e.on(a[2], at * CFrame.new(0, 1.2, 0))
		for n = 1, 4 do e.on(a[n + 2], at * CFrame.new((n - 2.5) * 0.11, 1.5, -0.08) * A(-0.5 - sin(t * 6 + n + i) * 0.3, 0, 0)) end
	end
end, extra = function(e, t) local u = t % 5 if u < 0.3 then e.rang = nil elseif not e.rang then e.rang = true e.sound("bones2", 0.5, 0.7, 1) end end }
L.emote_torment = { prop = function(e)
	e.balls, e.eyes = {}, {}
	for i = 1, 6 do e.balls[i] = { e.shape("ball", Vector3.one * 0.62, ({ rgb(226, 44, 52), rgb(255, 150, 40), rgb(250, 210, 60), rgb(70, 190, 100), rgb(80, 130, 250), rgb(180, 80, 240) })[i]), e.shape("ball", V(0.36, 0.36, 0.12), rgb(250, 246, 232)) } end
	for i = 1, 2 do e.eyes[i] = e.shape("ball", Vector3.one * 0.26, rgb(255, 30, 24), M.Neon) end
	e.mist = e.puff(rgb(34, 10, 14), 18, 1.5, 1.7, V(0, 1.2, 0))
end, pose = function(b, t, e)
	local u = smooth(t / 1.4)
	b("Root", CFrame.new(0, (1.5 + sin(t * 1.4) * 0.2) * u, 0)) b("Neck", A(-0.12 + 0.2 * u, 0, sin(t * 0.7) * 0.14)) b("Waist", A(0.1 * u, 0, 0))
	b("RightShoulder", A(0.5 * u, 0, 1.25 * u)) b("LeftShoulder", A(0.5 * u, 0, -1.25 * u)) b("RightElbow", A(0.5 * u, 0, 0)) b("LeftElbow", A(0.5 * u, 0, 0)) b("RightKnee", A(-0.6 * u, 0, 0)) b("LeftKnee", A(-0.35 * u, 0, 0))
	for i, q in e.balls do
		local a = t * 2.1 + i / 6 * pi * 2
		local at = CFrame.new(sin(a) * 2.3 * u, 1.1 * u + sin(a * 2) * 0.4, cos(a) * 2.3 * u)
		e.on(q[1], at) e.on(q[2], at * A(0, a, 0) * CFrame.new(0, 0, 0.27))
	end
	local h = e.head()
	if h then for i, x in { -0.235, 0.235 } do e.eyes[i].CFrame = h * CFrame.new(x, 0.01, -0.56) end end
	e.on(e.mist, CFrame.new(0, FLOOR + 0.2, 0))
end, extra = function(e) if not e.said then e.said = true e.sound("gong", 0.5, 0.6, 4) end end }

---------------------------------------------------------------- DOING IT
-- how = { quiet = no sounds (the shop), play = function(name, volume, speed, secs, at) }
function E.start(kid, id, parent, how)
	local def = L[id]
	local root, head = kid:FindFirstChild("HumanoidRootPart"), kid:FindFirstChild("Head")
	if not def or not root or not head then return nil end
	how = how or {}
	local e = { id = id, secs = def.secs, alive = true, folder = make("Model", { Name = "Emote" }, parent) }
	local function P(size, colour, mat) return make("Part", { Size = size, Color = colour, Material = mat or M.SmoothPlastic, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth }, e.folder) end
	e.part = P
	function e.shape(name, size, colour, mat)
		if name == "ball" then name = "egg" end
		local p = shapes[name]:Clone()
		p.UsePartColor, p.Size, p.Color, p.Material, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = true, size, colour, mat or M.SmoothPlastic, true, false, false, false, false, e.folder
		return p
	end
	function e.turn() return root.CFrame.Rotation end
	function e.floor() return root.Position.Y + FLOOR end
	function e.on(p, cf) p.CFrame = root.CFrame * cf end
	function e.head() return head.Parent and head.CFrame end
	function e.hand(side) local h = kid:FindFirstChild(side .. "Hand") return h and h.Position end
	function e.span(p, a, b, thick) -- a bone from here to there
		local d = b - a
		local len = max(d.Magnitude, 0.05)
		local x = d:Cross(Vector3.zAxis)
		x = x.Magnitude > 1e-3 and x.Unit or Vector3.xAxis
		p.Size = V(thick, len + thick * 0.5, thick)
		p.CFrame = root.CFrame * CFrame.fromMatrix((a + b) / 2, x, d / len, x:Cross(d / len))
	end
	function e.sound(name, volume, speed, secs) if how.play then how.play(name, volume, speed, secs, root) end end
	function e.puff(colour, rate, size, long, drift)
		local p = P(V(1, 0.2, 1), colour) p.Transparency = 1
		make("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(colour), Size = NumberSequence.new(size * 0.5, size), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.72), NumberSequenceKeypoint.new(1, 1) }), Rate = rate, Lifetime = NumberRange.new(long * 0.7, long), Speed = NumberRange.new(0.3, 0.9), SpreadAngle = Vector2.new(40, 40), Acceleration = drift, LightInfluence = 1 }, p)
		return p
	end
	local loose = {}
	function e.toss(colour, i) -- a bit of paper (or a rose)
		local p = P(V(0.2, 0.03, 0.28), colour)
		local a = i * 2.4
		table.insert(loose, { p = p, at = root.Position + V(0, 1.9, 0), v = V(sin(a) * 3.4, 5 + i % 4, cos(a) * 3.4), t = 0, spin = i })
	end
	function e.word(what, colour, at, big)
		if not how.play then return end -- (not in the shop: they don't show up in there)
		local p = P(V(0.1, 0.1, 0.1), colour) p.Transparency = 1
		local g = make("BillboardGui", { Size = UDim2.fromScale(4 * (big or 1), 1 * (big or 1)), LightInfluence = 0, MaxDistance = 70 }, p)
		local l = make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = what, TextScaled = true, TextColor3 = colour, TextStrokeTransparency = 0.2, FontFace = Font.new(Config.TitleFont) }, g)
		table.insert(loose, { p = p, at = (root.CFrame * CFrame.new(at)).Position, v = V(0.2, 0.9, 0), t = 0, float = true, l = l })
	end
	function e.splat(colour)
		local p = e.shape("ball", V(1.1, 0.04, 1.1), colour)
		local a = math.random() * pi * 2
		p.CFrame = CFrame.new(root.Position + V(sin(a) * 1.7, FLOOR + 0.03, cos(a) * 1.7))
		table.insert(loose, { p = p, still = true, t = 0, at = p.Position, v = Vector3.zero })
	end
	function e.cloud(colour) local p = e.puff(colour, 0, 1.6, 1.4, V(0, 2, 0)) p.CFrame = root.CFrame p.ParticleEmitter:Emit(16) end
	function e.rocket(colour, at)
		local p = P(V(0.2, 0.2, 0.2), colour) p.Transparency = 1 p.CFrame = root.CFrame * CFrame.new(at)
		make("ParticleEmitter", { Color = ColorSequence.new(colour), LightEmission = 1, LightInfluence = 0, Brightness = 2, Size = NumberSequence.new(0.34, 0), Lifetime = NumberRange.new(0.6, 1.1), Speed = NumberRange.new(6, 9), SpreadAngle = Vector2.new(180, 180), Rate = 0, Drag = 2, Acceleration = V(0, -5, 0) }, p):Emit(46)
		e.sound("gavel", 0.22, 1.5 + math.random() * 0.4, 0.4)
		task.delay(1.4, p.Destroy, p)
	end
	function e.zap()
		local a, b, parts = V((math.random() - 0.5) * 4, 15, 0), V(0, 1.6, 0), {}
		local last = a
		for i = 1, 8 do
			local q = a:Lerp(b, i / 8) + (i < 8 and V((math.random() - 0.5) * 1.6, 0, (math.random() - 0.5)) or Vector3.zero)
			local p = P(V(0.12, 0.12, (q - last).Magnitude + 0.06), rgb(210, 226, 255), M.Neon)
			p.CFrame = root.CFrame * CFrame.lookAt((last + q) / 2, q)
			table.insert(parts, p)
			last = q
		end
		task.delay(0.16, function() for _, p in parts do p:Destroy() end end)
	end

	local track
	local animator = kid:FindFirstChildOfClass("Humanoid") and kid:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator")
	if animator and not how.noAnim then
		local a = make("Animation", { AnimationId = "rbxassetid://" .. (def.anim or 507766388) }, nil)
		local ok, tr = pcall(animator.LoadAnimation, animator, a)
		if ok then track = tr track.Priority, track.Looped = Enum.AnimationPriority.Action2, def.secs == nil or def.anim == nil track:Play(0.2) end
	end
	e.track = track
	local bend = def.pose and Film.bender(kid)
	if def.prop then def.prop(e) end
	function e.step(t, dt)
		if not e.alive or not root.Parent then return end
		if def.pose then def.pose(bend, t, e, dt) end
		if def.extra then def.extra(e, t) end
		if def.sound and not e.sang then e.sang = true e.sound(def.sound[1], def.sound[2]) end
		for i = #loose, 1, -1 do
			local q = loose[i]
			q.t += dt
			if q.t > (q.float and 1.5 or 2.6) then q.p:Destroy() table.remove(loose, i) continue end
			if q.still then q.p.Transparency = clamp((q.t - 1.6) / 1, 0, 1)
			else
				if not q.float then q.v = V(q.v.X * (1 - dt), max(q.v.Y - 13 * dt, -3.2), q.v.Z * (1 - dt)) else q.l.TextTransparency = clamp((q.t - 0.9) / 0.6, 0, 1) q.l.TextStrokeTransparency = 0.2 + q.l.TextTransparency end
				q.at += q.v * dt
				q.p.CFrame = CFrame.new(q.at) * (q.float and CFrame.identity or A(q.t * 6 + i, q.t * 4, q.spin or 0))
			end
		end
	end
	function e.stop()
		e.alive = false
		if track then track:Stop(0.25) end
		e.folder:Destroy()
	end
	return e
end
return E
