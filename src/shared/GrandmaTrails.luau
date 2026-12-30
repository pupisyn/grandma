-- WHAT YOU LEAVE BEHIND YOU: footprints, petals, lost buttons, echoes... All real little parts, drawn on each screen.
-- T.make(id, parent) -> trail;  trail.step(dt, t, { foot = CFrame on the floor, facing the way you're going, speed = n, limbs = { CFrame, Size ... } });  trail.destroy()
local T = {}
local shapes = game:GetService("ReplicatedStorage"):WaitForChild("GrandmaShapes", 10)
local V, A, rad, sin, cos, pi, rnd = Vector3.new, CFrame.Angles, math.rad, math.sin, math.cos, math.pi, math.random
local M = Enum.Material
local N = M.Neon
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function new(self, shape, size, colour, mat, tr)
	local made = shapes and shapes:FindFirstChild(shape)
	local p = made and made:Clone() or Instance.new("Part")
	if shape == "ball" then p.Shape = Enum.PartType.Ball elseif shape == "cyl" then p.Shape = Enum.PartType.Cylinder end
	if not made then p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth end
	p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = "Trail", true, false, false, false, false
	p.Size, p.Color, p.Material, p.Transparency = size, colour, mat or M.SmoothPlastic, tr or 0
	p.CFrame = CFrame.new(0, -500, 0)
	p.Parent = self.folder
	return p
end
local function live(self, parts, life, update) table.insert(self.bits, { parts = parts, born = self.t, life = life, update = update }) end
local function pick(list) return list[rnd(1, #list)] end
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end

-- a footprint that fades. o = { colours, mat, life, glow }
local function print_(self, foot, o)
	self.side = -(self.side or 1)
	local c, at = pick(o.colours), foot * CFrame.new(self.side * 0.24, 0.03 + rnd() * 0.012, rnd() * 0.1)
	local sole, heel = new(self, "egg", V(0.3, 0.035, 0.44), c, o.mat), new(self, "egg", V(0.24, 0.035, 0.24), c, o.mat)
	sole.CFrame, heel.CFrame = at * CFrame.new(0, 0, -0.12), at * CFrame.new(0, 0, 0.24)
	live(self, { sole, heel }, o.life or 3.4, function(u) local tr = (o.see or 0) + (1 - (o.see or 0)) * smooth((u - 0.45) / 0.55) sole.Transparency, heel.Transparency = tr, tr end)
	return at, c
end
-- something that pops out and bounces. o = { shapes, colours, size, mat, up, gravity, life, see }
local function toss(self, foot, o)
	local shape, s = pick(o.shapes), o.size * (0.75 + rnd() * 0.5)
	local thin = shape == "ball" or shape == "cushion" or shape == "gem" or shape == "egg"
	local p = new(self, shape, thin and V(s, s, s) or V(s, s, s * 0.24), pick(o.colours), o.mat, o.see)
	local floor = foot.Position.Y
	local pos, v = foot.Position + V((rnd() - 0.5) * 0.9, 0.2 + rnd() * (o.high or 0.8), (rnd() - 0.5) * 0.9), V((rnd() - 0.5) * 2.4, (o.up or 5) * (0.6 + rnd() * 0.6), (rnd() - 0.5) * 2.4)
	local turn, spin = A(rnd() * 6, rnd() * 6, rnd() * 6), V(rnd() - 0.5, rnd() - 0.5, rnd() - 0.5) * (o.spin or 12)
	local size = p.Size
	live(self, { p }, o.life or 1.8, function(u, dt)
		v += V(sin(self.t * 3 + pos.X) * (o.sway or 0), -(o.gravity or 16), cos(self.t * 2.4 + pos.Z) * (o.sway or 0)) * dt
		if o.drag then v *= math.exp(-dt * o.drag) end
		pos += v * dt
		if pos.Y < floor + s * 0.3 and v.Y < 0 then pos = V(pos.X, floor + s * 0.3, pos.Z) v = V(v.X * 0.6, -v.Y * (o.bounce or 0.45), v.Z * 0.6) spin *= 0.6 end
		turn *= A(spin.X * dt, spin.Y * dt, spin.Z * dt)
		local k = math.min(1, u * 9) * (1 - smooth((u - 0.7) / 0.3))
		p.Size = size * math.max(0.02, k)
		p.CFrame = CFrame.new(pos) * turn
	end)
end
local function flower(self, at, petal, middle, mat)
	local stem, head = new(self, "cyl", V(0.5, 0.05, 0.05), rgb(96, 150, 70)), new(self, "ball", V(0.13, 0.13, 0.13), middle, N)
	local parts, tall = { stem, head }, 0.35 + rnd() * 0.35
	for i = 1, 5 do parts[i + 2] = new(self, "egg", V(0.13, 0.05, 0.24), petal, mat) end
	at = CFrame.new(at.Position) * A(0, rnd() * 6, 0) * A(rad(rnd(-12, 12)), 0, rad(rnd(-12, 12)))
	live(self, parts, 2.8, function(u)
		local k = smooth(u / 0.14) * (1 - smooth((u - 0.82) / 0.18))
		local h = math.max(0.02, tall * k)
		stem.Size, stem.CFrame = V(h, 0.05, 0.05), at * CFrame.new(0, h / 2, 0) * A(0, 0, pi / 2)
		local top = at * CFrame.new(0, h, 0) * A(rad(-24), 0, 0)
		head.CFrame = top
		for i = 1, 5 do parts[i + 2].Size = V(0.13, 0.05, 0.24) * math.max(0.05, k) parts[i + 2].CFrame = top * A(0, i / 5 * 2 * pi, 0) * CFrame.new(0, 0, -0.17 * k) * A(rad(16), 0, 0) end
	end)
end

local RAINBOW = { rgb(255, 70, 80), rgb(255, 150, 50), rgb(255, 230, 80), rgb(90, 220, 110), rgb(80, 160, 255), rgb(170, 100, 255) }
local D = {} -- each: { stride = studs between steps, step = f(self, foot), every = seconds, tick = f(self, foot, ctx), frame = f(self, ctx) }
local function prints(o, more) return { stride = 1.05, step = function(self, foot) local at, c = print_(self, foot, o) if more then more(self, at, c) end end } end
local function tosses(every, o) return { every = every, tick = function(self, foot) toss(self, foot, o) end } end
D.trail_mud = prints({ colours = { rgb(84, 60, 42), rgb(70, 50, 36) }, mat = M.Mud, life = 5 })
D.trail_flour = prints({ colours = { rgb(250, 248, 240) }, life = 5, see = 0.15 })
D.trail_crumbs = tosses(0.1, { shapes = { "cushion" }, colours = { rgb(206, 150, 84), rgb(170, 112, 58), rgb(232, 190, 120) }, size = 0.15, up = 2, high = 1.4, life = 1.6 })
D.trail_petals = tosses(0.1, { shapes = { "leaf" }, colours = { rgb(255, 170, 200), rgb(255, 120, 170), rgb(255, 210, 226) }, size = 0.3, up = 2.4, high = 2.4, gravity = 3, drag = 1.2, sway = 5, spin = 5, life = 2.6, bounce = 0 })
D.trail_bubbles = tosses(0.12, { shapes = { "ball" }, colours = { rgb(170, 220, 255), rgb(255, 200, 240), rgb(200, 255, 230) }, size = 0.4, mat = M.Glass, see = 0.5, up = 1, high = 1.4, gravity = -2.6, drag = 1, sway = 4, life = 2.4 })
D.trail_leaves = tosses(0.1, { shapes = { "leaf" }, colours = { rgb(220, 110, 40), rgb(190, 60, 40), rgb(236, 176, 60), rgb(130, 90, 50) }, size = 0.36, mat = M.Fabric, up = 4, high = 1, gravity = 4, drag = 1.2, sway = 6, spin = 7, life = 2.8, bounce = 0 })
D.trail_ink = { stride = 0.9, step = function(self, foot)
	local c = pick({ rgb(214, 40, 60), rgb(50, 90, 210), rgb(40, 160, 90), rgb(240, 180, 40), rgb(150, 60, 190) })
	self.side = -(self.side or 1)
	local at, parts = foot * CFrame.new(self.side * 0.24, 0.03, 0), {}
	for i = 0, 6 do local a, s = i * 0.9 + rnd(), i == 0 and 0.62 or 0.1 + rnd() * 0.17 local p = new(self, "egg", V(s, 0.035, s), c, nil, 0.1) p.CFrame = at * CFrame.new(i == 0 and 0 or cos(a) * 0.42, i * 0.001, i == 0 and 0 or sin(a) * 0.42) parts[i + 1] = p end
	live(self, parts, 4, function(u) for _, p in parts do p.Transparency = 0.1 + 0.9 * smooth((u - 0.5) / 0.5) end end)
end }
D.trail_buttons = tosses(0.13, { shapes = { "button" }, colours = { rgb(214, 60, 70), rgb(70, 130, 210), rgb(250, 200, 70), rgb(110, 180, 100), rgb(236, 226, 204), rgb(190, 110, 200) }, size = 0.36, up = 7, high = 1, life = 2 })
D.trail_hearts = tosses(0.15, { shapes = { "heart" }, colours = { rgb(255, 80, 120), rgb(255, 150, 180) }, size = 0.36, mat = N, up = 2, high = 1.6, gravity = -3, drag = 1, sway = 3, spin = 3, life = 1.8 })
D.trail_snow = { stride = 1.05, step = function(self, foot) print_(self, foot, { colours = { rgb(214, 236, 255) }, mat = M.Snow, life = 4 }) end, every = 0.07, tick = function(self, foot) toss(self, foot * CFrame.new((rnd() - 0.5) * 1.6, 3.4, (rnd() - 0.5) * 1.6), { shapes = { "star", "ball" }, colours = { rgb(255, 255, 255), rgb(200, 230, 255) }, size = 0.13, up = 0, gravity = 3, drag = 1, sway = 5, spin = 3, life = 1.9, bounce = 0, mat = N }) end }
D.trail_stars = tosses(0.07, { shapes = { "star" }, colours = { rgb(255, 230, 120), rgb(255, 255, 255), rgb(150, 200, 255), rgb(255, 170, 240) }, size = 0.34, mat = N, up = 3, high = 2.2, gravity = 5, drag = 0.8, sway = 3, spin = 8, life = 1.5 })
D.trail_balls = tosses(0.16, { shapes = { "ball" }, colours = { rgb(255, 70, 90), rgb(255, 210, 70), rgb(80, 210, 120), rgb(90, 140, 255), rgb(210, 110, 255) }, size = 0.42, mat = N, up = 9, high = 0.8, gravity = 24, bounce = 0.72, life = 2.4 })
D.trail_echo = { every = 0.13, tick = function(self, foot, ctx) -- where you were, a moment ago
	self.hue = ((self.hue or 0.5) + 0.05) % 1
	local c, parts = Color3.fromHSV(0.48 + self.hue * 0.32, 0.65, 1), {}
	for i, l in ctx.limbs or {} do local p = new(self, l[3] or "cushion", l[2] * 0.98, c, N, 0.55) p.CFrame = l[1] parts[i] = p end
	live(self, parts, 0.62, function(u) for _, p in parts do p.Transparency = 0.55 + 0.45 * u end end)
end }
D.trail_fire = { stride = 0.8, step = function(self, foot)
	local at = print_(self, foot, { colours = { rgb(255, 120, 30) }, mat = N, life = 2.4 })
	for i = 1, 3 do
		local f, core = new(self, "drop", V(0.24, 0.5, 0.24), rgb(255, 110, 30), N, 0.1), i == 1 and new(self, "drop", V(0.13, 0.3, 0.13), rgb(255, 236, 150), N)
		local spot, tall, seed = at * CFrame.new((rnd() - 0.5) * 0.26, 0, (rnd() - 0.5) * 0.5), 0.5 + rnd() * 0.6, rnd() * 10
		live(self, core and { f, core } or { f }, 1.3 + rnd() * 0.6, function(u) local k = smooth(u / 0.12) * (1 - smooth((u - 0.4) / 0.6)) * (0.85 + math.noise(self.t * 6, seed) * 0.6) local h = math.max(0.03, tall * k) f.Size = V(0.1 + 0.17 * k, h, 0.1 + 0.17 * k) f.CFrame = spot * CFrame.new(0, h / 2, 0) * A(rad(math.noise(self.t * 4, seed) * 26), 0, rad(math.noise(seed, self.t * 4) * 26)) if core then core.Size = V(0.13 * k + 0.02, h * 0.6, 0.13 * k + 0.02) core.CFrame = spot * CFrame.new(0, h * 0.32, 0) end end)
	end
end }
D.trail_rainbow = { frame = function(self, ctx)
	local n = 13
	if not self.strips then self.strips, self.past = {}, {} for c = 1, 6 do for i = 1, n do table.insert(self.strips, new(self, "box", V(0.02, 0.13, 0.3), RAINBOW[c], N, 0.1 + i / n * 0.8)) end end end
	local here = ctx.foot * CFrame.new(0, 1.35, 0.3)
	local last = self.past[1]
	if not last or (last.Position - here.Position).Magnitude > 0.36 then table.insert(self.past, 1, here) self.past[n + 2] = nil end
	local k = 0
	for c = 1, 6 do for i = 1, n do k += 1 local p, a, b = self.strips[k], i == 1 and here or self.past[i - 1], self.past[i] if a and b and (a.Position - b.Position).Magnitude < 4 and ctx.speed > 0.4 then local up = V(0, 0.42 - c * 0.13 + sin(self.t * 6 - i * 0.6) * 0.03 * i, 0) local x, y = a.Position + up, b.Position + up local d = (x - y).Magnitude if d > 0.01 then p.Size = V(0.02, 0.13, d + 0.03) p.CFrame = CFrame.lookAt((x + y) / 2, y) end else p.CFrame = CFrame.new(0, -500, 0) end end end
end }
D.trail_gold = { stride = 1.05, step = function(self, foot) local at = print_(self, foot, { colours = { rgb(255, 206, 80) }, mat = N, life = 3.6 }) if rnd() < 0.8 then local lit = rnd() < 0.6 flower(self, at * CFrame.new((rnd() - 0.5) * 0.9, 0, (rnd() - 0.5) * 0.6), lit and rgb(255, 214, 110) or rgb(255, 190, 60), rgb(255, 250, 210), lit and N or M.Metal) end end, every = 0.14, tick = function(self, foot) toss(self, foot, { shapes = { "star", "gem" }, colours = { rgb(255, 226, 130), rgb(255, 190, 60) }, size = 0.17, mat = N, up = 4, high = 2.4, gravity = -1, drag = 1.4, spin = 9, life = 1.4 }) end }
D.trail_lightning = { stride = 0.9, step = function(self, foot) print_(self, foot, { colours = { rgb(130, 230, 255) }, mat = N, life = 1.6 }) end, every = 0.05, tick = function(self, foot)
	local a, parts, p = rnd() * 6.28, {}, foot.Position + V(0, 0.1, 0)
	local out = V(cos(a), 0, sin(a))
	for i = 1, 5 do local q = p + out * (0.26 + rnd() * 0.16) + V((rnd() - 0.5) * 0.4, i == 1 and 0.5 * rnd() or (rnd() - 0.6) * 0.3, (rnd() - 0.5) * 0.4) q = V(q.X, math.max(foot.Position.Y + 0.04, q.Y), q.Z) local b = new(self, "box", V(0.05, 0.05, (q - p).Magnitude), rnd() < 0.5 and rgb(130, 230, 255) or rgb(255, 255, 255), N) b.CFrame = CFrame.lookAt((p + q) / 2, q) parts[i] = b p = q end
	live(self, parts, 0.16, function(u) for _, b in parts do b.Transparency = u end end)
end }
D.trail_hands = { stride = 1.0, step = function(self, foot) -- they're reaching for you
	self.side = -(self.side or 1)
	local ink, glow = rgb(10, 6, 14), rgb(190, 20, 40)
	local pool, palm, wrist = new(self, "egg", V(0.9, 0.03, 0.9), ink, N, 0.1), new(self, "cushion", V(0.34, 0.36, 0.14), ink, N), new(self, "pill", V(0.17, 0.8, 0.17), ink, N)
	local parts = { pool, palm, wrist }
	for i = 1, 5 do parts[i + 3] = new(self, "drop", V(0.1, 0.42, 0.1), i == 5 and ink or ink, N) end
	local at, seed = foot * CFrame.new(self.side * 0.42, 0.02, 0.2) * A(0, rad(rnd(-60, 60)), 0), rnd() * 9
	local rim = new(self, "ring", V(0.94, 0.05, 0.94), glow, N) parts[9] = rim
	live(self, parts, 1.9, function(u)
		local k = smooth(u / 0.2) * (1 - smooth((u - 0.68) / 0.32))
		pool.Size, pool.CFrame = V(0.9 * k + 0.02, 0.03, 0.9 * k + 0.02), at
		rim.Size, rim.CFrame = V(0.94 * k + 0.02, 0.05, 0.94 * k + 0.02), at
		local base = at * CFrame.new(0, -0.9 + k * 1.15, 0) * A(rad(-14 + math.noise(self.t * 3, seed) * 40), 0, rad(math.noise(seed, self.t * 3) * 40))
		wrist.CFrame = base * CFrame.new(0, 0.1, 0) palm.CFrame = base * CFrame.new(0, 0.56, 0)
		local grab = smooth((u - 0.35) / 0.25) * 60
		for i = 1, 4 do parts[i + 3].CFrame = base * CFrame.new((i - 2.5) * 0.09, 0.7, 0) * A(rad(-grab), 0, rad((2.5 - i) * 9)) * CFrame.new(0, 0.17, 0) end
		parts[8].CFrame = base * CFrame.new(0.17, 0.52, 0) * A(rad(-grab * 0.6), 0, rad(-52)) * CFrame.new(0, 0.17, 0)
		for i = 1, 8 do if i ~= 1 then parts[i].Transparency = k < 0.03 and 1 or 0 end end
	end)
end }

function T.has(id) return D[id] ~= nil end
function T.make(id, parent)
	local d = D[id]
	if not d then return nil end
	local self = { id = id, bits = {}, t = 0, gone = 0, wait = 0, folder = Instance.new("Folder") }
	self.folder.Name, self.folder.Parent = "Trail_" .. id, parent
	function self.step(dt, t, ctx)
		self.t += dt
		local foot = ctx.foot
		if ctx.speed > 1.2 then
			self.gone += ctx.speed * dt
			if d.step and self.gone >= d.stride and self.t - (self.stepped or -9) > 0.13 then self.gone, self.stepped = 0, self.t d.step(self, foot, ctx) end
			self.wait -= dt
			if d.tick and self.wait <= 0 then self.wait = d.every d.tick(self, foot, ctx) end
		end
		if d.frame then d.frame(self, ctx) end
		for i = #self.bits, 1, -1 do
			local b = self.bits[i]
			local u = (self.t - b.born) / b.life
			if u >= 1 then for _, p in b.parts do p:Destroy() end table.remove(self.bits, i) else b.update(u, dt) end
		end
	end
	function self.destroy() self.folder:Destroy() table.clear(self.bits) end
	return self
end
-- the shapes of a body, for echoes
local PARTS = { { "Head", "egg" }, { "UpperTorso", "cushion" }, { "LowerTorso", "cushion" }, { "LeftUpperArm", "pill" }, { "RightUpperArm", "pill" }, { "LeftLowerArm", "pill" }, { "RightLowerArm", "pill" }, { "LeftUpperLeg", "pill" }, { "RightUpperLeg", "pill" }, { "LeftLowerLeg", "pill" }, { "RightLowerLeg", "pill" } }
function T.limbs(char) local l = {} for _, n in PARTS do local p = char:FindFirstChild(n[1]) if p then table.insert(l, { p.CFrame, p.Size, n[2] }) end end return l end
return T
