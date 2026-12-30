-- THE AIR: everything that hangs in it, only on your screen.
-- Dust that shows up in your torch, mist along the ground, light hanging under the lamps, your breath when it's cold (or when she's near),
-- lamps and torches that go funny round her, and the dark closing in at the edges when you're frightened.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, tween, state = Ui.make, Ui.tween, Ui.state
local V, A = Vector3.new, CFrame.Angles
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
while not Ui.eyeAt do task.wait() end -- (GrandmaAtmosphere)
local SOFT = "rbxasset://textures/particles/smoke_main.dds"
local function seq(...) -- seq(0, 1, 0.5, 0.2, 1, 1): time, value, time, value
	local t, out = { ... }, {}
	for i = 1, #t, 2 do table.insert(out, NumberSequenceKeypoint.new(t[i], t[i + 1])) end
	return NumberSequence.new(out)
end
local folder = make("Folder", { Name = "GrandmaAir" }, workspace)
local function ghost(name, size) return make("Part", { Name = name, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = size }, folder) end

---------------------------------------------------------------- DUST. It only shows where there's light on it, so you see it in your torch
local dustPart = ghost("Dust", V(26, 11, 26))
local dust = make("ParticleEmitter", { Name = "Dust", Texture = SOFT, Color = ColorSequence.new(rgb(255, 240, 216)), Size = seq(0, 0.03, 0.5, 0.062, 1, 0.03), Transparency = seq(0, 1, 0.2, 0.2, 0.8, 0.2, 1, 1), Lifetime = NumberRange.new(5, 8), Rate = 0, Speed = NumberRange.new(0.08, 0.4), SpreadAngle = Vector2.new(180, 180), Acceleration = V(0.03, -0.03, 0.02), RotSpeed = NumberRange.new(-40, 40), Rotation = NumberRange.new(0, 360), LightInfluence = 1, LightEmission = 1, Brightness = 2.2 }, dustPart)
local DUSTY = { house = 46, attic = 80, cellar = 60, sub = 50 }

---------------------------------------------------------------- MIST, lying about on the ground
local mistPart = ghost("Mist", V(52, 0.6, 52))
local mist = make("ParticleEmitter", { Name = "Mist", Texture = SOFT, Size = seq(0, 3, 1, 5.5), Squash = NumberSequence.new(-1), Transparency = seq(0, 1, 0.3, 0.925, 0.7, 0.925, 1, 1), Lifetime = NumberRange.new(8, 13), Rate = 0, Speed = NumberRange.new(0.1, 0.4), SpreadAngle = Vector2.new(80, 80), Acceleration = V(0.16, 0.005, 0.1), LightInfluence = 1, LightEmission = 0.06, ZOffset = -1 }, mistPart)
local MISTY = { yard = { 8, rgb(150, 162, 190) }, cellar = { 6, rgb(130, 124, 116) }, sub = { 8, rgb(160, 108, 100) }, lobby = { 5, rgb(130, 142, 170) } }
local under = RaycastParams.new()
under.FilterType = Enum.RaycastFilterType.Exclude

---------------------------------------------------------------- YOUR BREATH
local mouth = ghost("Breath", V(0.1, 0.1, 0.1))
local puff = make("ParticleEmitter", { Name = "Breath", Texture = SOFT, Color = ColorSequence.new(rgb(214, 224, 240)), Size = seq(0, 0.12, 1, 1.5), Transparency = seq(0, 1, 0.12, 0.82, 0.5, 0.9, 1, 1), Lifetime = NumberRange.new(1, 1.5), Rate = 0, Speed = NumberRange.new(1.5, 2.3), SpreadAngle = Vector2.new(9, 9), Drag = 1.8, Acceleration = V(0, 0.3, 0), RotSpeed = NumberRange.new(-30, 30), Rotation = NumberRange.new(0, 360), EmissionDirection = Enum.NormalId.Front, LightInfluence = 0.75, LightEmission = 0.25 }, mouth)
local COLD = { yard = 0.7, cellar = 0.55, sub = 0.8 }
local nextPuff = 0

---------------------------------------------------------------- THE LAMPS: a soft cone of light under each one near you, and a bit of a glow round it
local known, lamps = {}, {}
local function drop(at) local hit = workspace:Raycast(at - V(0, 0.8, 0), V(0, -26, 0), Place.shell()) return hit and hit.Distance + 0.8 or 26 end
task.spawn(function() -- (the map streams in, so look again now and then)
	while true do
		local list = {}
		for _, name in { "Hall", "Attic", "Cellar", "SubBasement" } do
			local all = map:FindFirstChild(name) and map[name]:FindFirstChild("Lamps")
			for i, lamp in all and all:GetChildren() or {} do
				if i % 30 == 0 then task.wait() end
				for _, l in lamp:GetDescendants() do
					if l:IsA("PointLight") and l.Parent and l.Parent:IsA("BasePart") then
						local r = known[l]
						if not r then r = { light = l, part = l.Parent, steady = lamp:GetAttribute("Steady"), seed = (l.Parent.Position.X * 0.37 + l.Parent.Position.Z * 0.71) % 97, drop = drop(l.Parent.Position), big = l.Range > 30 } known[l] = r end
						table.insert(list, r)
					end
				end
			end
		end
		for l in known do if not l.Parent then known[l] = nil end end
		lamps = list
		task.wait(7)
	end
end)
local pool = {}
for i = 1, 9 do
	local p = ghost("Glow", V(0.1, 0.1, 0.1))
	local a, b, c, d = make("Attachment", {}, p), make("Attachment", {}, p), make("Attachment", {}, p), make("Attachment", {}, p)
	local cones = {} -- (four, one inside the other, so the edges are soft)
	for j = 1, 4 do cones[j] = make("Beam", { Name = "Cone", Attachment0 = a, Attachment1 = b, FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Enabled = false }, p) end
	pool[i] = { part = p, a = a, b = b, c = c, d = d, shown = -1, cones = cones,
		halo = make("Beam", { Name = "Halo", Attachment0 = c, Attachment1 = d, FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Texture = "rbxasset://textures/particles/sparkles_main.dds", TextureMode = Enum.TextureMode.Stretch, TextureLength = 1, TextureSpeed = 0, Enabled = false }, p) }
end
local function hunter() -- where she is, if she's out to get you
	local stuff = state.inMatch and map:FindFirstChild("MatchStuff")
	for _, c in stuff and stuff:GetChildren() or {} do if c:GetAttribute("Hunter") and c.PrimaryPart then return c.PrimaryPart.Position end end
	return nil
end
local function lampLight(eye, now)
	local near = {}
	if not state.tasking and state.area ~= "yard" and state.area ~= "lobby" then
		for _, r in lamps do
			local d = r.part.Position - eye
			if r.light.Parent and r.light.Enabled and d.Magnitude < 78 and math.abs(d.Y) < 17 then r.far = d.Magnitude table.insert(near, r) end
		end
	end
	table.sort(near, function(a, b) return a.far < b.far end)
	local her = hunter()
	for i, r in near do
		-- she's bad for the electrics
		if not r.mine or math.abs(r.light.Brightness - r.mine) > 1e-3 then r.base = r.light.Brightness end
		local k, close = 1, her and not r.steady and math.clamp(1 - ((her - r.part.Position).Magnitude - 9) / 18, 0, 1) or 0
		if close > 0 then k = 1 - close * (Ui.settings.flashes ~= false and math.clamp(0.42 + math.noise(now * 3.1, r.seed) * 1.7, 0, 0.94) or 0.5) end
		if k < 1 or r.mine then r.light.Brightness = r.base * k r.mine = k < 1 and r.base * k or nil end
		r.k = k
	end
	for i, g in pool do
		local r = near[i]
		local power = r and math.clamp(r.base / (r.big and 1.45 or 0.7), 0, 1.3) * r.k * math.clamp((78 - r.far) / 22, 0, 1) or 0
		if r and g.on ~= r then
			g.on = r
			g.part.CFrame = CFrame.new(r.part.Position)
			local long = math.min(r.drop - 0.5, r.big and 15 or 9)
			g.a.Position, g.b.Position = V(0, 0.3, 0), V(0, -long, 0)
			for j, cone in g.cones do local k = 1 - (j - 1) * 0.22 cone.Width0, cone.Width1 = (r.big and 7 or 1.1) * k, (r.big and 21 or long * 1.35) * k end
			local wide = r.big and 9 or 3.6
			g.c.Position, g.d.Position, g.halo.Width0, g.halo.Width1 = V(0, wide / 2, 0), V(0, -wide / 2, 0), wide, wide
			local col = ColorSequence.new(r.light.Color)
			g.halo.Color = col
			for _, cone in g.cones do cone.Color = col end
			g.shown = -1
		end
		if math.abs(power - g.shown) > 0.03 then
			g.shown = power
			g.halo.Enabled = power > 0.02
			local see = seq(0, 1 - 0.075 * power, 0.45, 1 - 0.032 * power, 1, 1)
			for _, cone in g.cones do cone.Enabled, cone.Transparency = power > 0.02 and r ~= nil and r.drop > 6, see end
			g.halo.Transparency = NumberSequence.new(1 - math.min(0.6, 0.45 * power))
		end
		if not r then g.on = nil end
	end
	-- and for torches
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local close = her and root and math.clamp(1 - ((her - root.Position).Magnitude - 8) / 22, 0, 1) or 0
	if state.blackout then state.flicker = 0
	elseif close > 0 and Ui.settings.flashes ~= false then state.flicker = 1 - close * math.clamp(0.1 + math.noise(now * 3.7, 41) * 1.8, 0, 0.8)
	else state.flicker = nil end
end

---------------------------------------------------------------- FROM OUTSIDE: warm light in the windows. And once in a while there's somebody standing in one, looking at you
local shapes = RS:WaitForChild("GrandmaShapes")
local panes, was, watcher, nextWatcher = {}, {}, nil, os.clock() + 4
task.spawn(function()
	while true do
		local list, windows = {}, map:FindFirstChild("Windows")
		for _, p in windows and windows:GetDescendants() or {} do if p.Name == "MoonGlass" and p:IsA("BasePart") then table.insert(list, p) end end
		panes = list
		task.wait(9)
	end
end)
local function stand(pane) -- a shawl, a head on one side, and a bun, up against the light
	local inward = pane.Parent:GetAttribute("Inward") or pane:GetAttribute("Inward")
	if not inward then return nil end
	local m = make("Model", { Name = "Watcher" }, folder)
	local at = CFrame.lookAlong(V(pane.Position.X, pane.Position.Y - pane.Size.Y / 2 + 1.1, pane.Position.Z) + inward * 0.9, -inward)
	make("Part", { Name = "Light", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Size = pane.Size + V(math.abs(inward.Z), 1, math.abs(inward.X)) * 1.5, CFrame = pane.CFrame + inward * 2.3, Color = rgb(156, 92, 32), Material = Enum.Material.Neon }, m)
	local head = {}
	local function p(shape, size, cf, ofHead)
		local o = shapes[shape]:Clone()
		o.UsePartColor, o.Size, o.CFrame, o.Color, o.Material = true, size, at * cf, rgb(5, 4, 6), Enum.Material.SmoothPlastic
		o.Anchored, o.CanCollide, o.CanQuery, o.CanTouch, o.CastShadow, o.Parent = true, false, false, false, false, m
		if ofHead then table.insert(head, { o, cf }) end
	end
	p("egg", V(3.2, 3.8, 1.5), CFrame.new(0, 0.6, 0)) p("egg", V(2.5, 1.6, 1.4), CFrame.new(0, 1.9, 0))
	p("egg", V(1.5, 1.75, 1.5), CFrame.new(0, 3.35, 0), true) p("egg", V(0.95, 0.85, 0.95), CFrame.new(0, 4.4, 0.3), true)
	return { pane = pane, model = m, at = at, head = head, since = os.clock(), stare = 0 }
end
local function lookUp(cam, now)
	local out = state.inMatch and state.area == "yard" and not state.cine
	local night, dark = map:GetAttribute("Night") == true, map:GetAttribute("Dark_house") == true
	local eye = cam.CFrame.Position
	if watcher then
		local w = watcher
		local d = w.pane.Position - eye
		if d.Unit:Dot(cam.CFrame.LookVector) > 0.985 then w.stare += 0.2 end
		local want = w.at:PointToObjectSpace(eye) -- (her head comes round after you)
		local yaw = math.clamp(math.atan2(-want.X, -want.Z), -0.9, 0.9)
		w.yaw = (w.yaw or 0) + (yaw - (w.yaw or 0)) * 0.25
		for _, h in w.head do h[1].CFrame = w.at * CFrame.new(0, 2.6, 0) * A(0, 0, 0.26) * A(0, w.yaw, 0) * CFrame.new(0, -2.6, 0) * h[2] end
		if not out or dark or w.stare > 1.9 or d.Magnitude < 30 or now - w.since > 45 then
			w.model:Destroy()
			if w.stare > 0.3 and out then Ui.oneShot(Config.Sounds.relay, 0.35, 0.8) task.delay(0.5, Ui.oneShot, Config.Sounds.heartbeat, 0.8, 0.95, 3) end
			watcher, nextWatcher = nil, now + math.random(30, 60)
		end
	elseif out and not dark and now > nextWatcher then
		local list = {}
		for _, p in panes do
			local at = p.Position - Place.ORIGIN
			local d = p.Position - eye
			if at.Y > 17 and at.Y < 30 and p.Size.Y > 3 and d.Magnitude > 38 and d.Magnitude < 105 and not was[p] then
				local inward = p.Parent:GetAttribute("Inward") or p:GetAttribute("Inward")
				if inward and inward:Dot(d.Unit) > 0.35 then table.insert(list, p) end -- (one that's on this side of the house)
			end
		end
		if #list > 0 then watcher = stand(list[math.random(1, #list)]) else nextWatcher = now + 5 end
	end
	for _, p in panes do
		local at = p.Position - Place.ORIGIN
		local on = out and not dark and p.Parent ~= nil and (watcher and watcher.pane == p or not night and at.Y < 14)
		local rec = was[p]
		if on and not rec and not p:GetAttribute("Flashing") then
			was[p] = { p.Color, p.Material, p.Transparency }
			if watcher and watcher.pane == p then p.Transparency = 0.9 else p.Color, p.Material, p.Transparency = rgb(150, 92, 34), Enum.Material.Neon, 0.6 end
		elseif rec and not on then
			was[p] = nil
			if p.Parent then p.Color, p.Material, p.Transparency = rec[1], rec[2], rec[3] end
		end
	end
end

---------------------------------------------------------------- THE DARK CLOSES IN
local walls = Ui.edges:Clone()
walls.Name, walls.GroupTransparency, walls.Parent = "Frightened", 1, Ui.gui

local nextLook, nextLamp, hum_ = 0, 0, 0
RunService.Heartbeat:Connect(function()
	local cam, now = workspace.CurrentCamera, os.clock()
	local eye, area = cam.CFrame.Position, state.area
	if now > nextLook then
		nextLook = now + 0.2
		local on = (state.inMatch or state.cine or state.title) and not state.tasking
		dust.Rate = on and DUSTY[area] or 0
		dustPart.CFrame = CFrame.new(eye + cam.CFrame.LookVector * 10)
		local m = not state.tasking and MISTY[area]
		mist.Rate = m and m[1] * (map:GetAttribute("Storm") and area == "yard" and 1.5 or 1) or 0
		if m then
			mist.Color = ColorSequence.new(m[2])
			under.FilterDescendantsInstances = { me.Character, folder }
			local hit = workspace:Raycast(eye, V(0, -30, 0), under)
			if hit then mistPart.CFrame = CFrame.new(eye.X, hit.Position.Y + 0.9, eye.Z) + cam.CFrame.LookVector * V(1, 0, 1) * 14 end
		end
		lookUp(cam, now)
	end
	if now > nextLamp then nextLamp = now + 0.1 lampLight(eye, now) end
	-- breathing. You can see it in the cold, and it's always cold where she is
	local fear = state.fear or 0
	local cold = state.inMatch and not state.cine and not state.tasking and not state.spectating and not me:GetAttribute("Hiding") and math.max(COLD[area] or 0, fear > 0.22 and 1 or 0) or 0
	mouth.CFrame = cam.CFrame * CFrame.new(0, -0.62, -0.75) * A(-0.35, 0, 0)
	if cold > 0 and now > nextPuff then
		nextPuff = now + (state.tired and 1.2 or 3.2 - fear * 1.4)
		for i = 0, 4 do task.delay(i * 0.09, puff.Emit, puff, 1) end
	end
	if fear > 0.02 then
		hum_ += (1.1 + fear * 1.3) * math.pi * 2 / 60
		walls.GroupTransparency = 1 - math.clamp(fear * 0.72 + math.max(0, math.sin(hum_)) * 0.16 * fear, 0, 0.9)
	elseif walls.GroupTransparency < 1 then walls.GroupTransparency = 1 end
end)
