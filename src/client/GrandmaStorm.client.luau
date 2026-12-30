-- THE STORM: forked lightning you can really see, light thrown in through the windows, rain running past them,
-- and thunder that turns up when it should: straight away if it's close, a few seconds late if it's miles off.
-- The server says when (Kit.lightning adds one to the map's Lightning attribute, LightningKind = "near", "mid", "far" or nil for any).
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local shapes = RS:WaitForChild("GrandmaShapes")
local map = workspace:WaitForChild("GrandmaGame")
local make, tween, state, wire = Ui.make, Ui.tween, Ui.state, Ui.wire
local V, A, N = Vector3.new, CFrame.Angles, Enum.Material.Neon
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
while not Ui.eyeAt do task.wait() end -- (GrandmaAtmosphere)
local rng = Random.new()
local folder = make("Folder", { Name = "GrandmaStorm" }, workspace)
local flash = make("ColorCorrectionEffect", { Name = "GrandmaStormFlash" }, Lighting)
local function areaNow() return state.moodArea or Place.areaAt(Ui.eyeAt()) end
local OUTSIDE = { yard = true, lobby = true }

---------------------------------------------------------------- A BOLT, out of thin glowing parts
local pool, used = {}, 0
local function bit()
	used += 1
	local p = pool[used]
	if not p then
		p = make("Part", { Name = "Bolt", Shape = Enum.PartType.Cylinder, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = N, Transparency = 1, Size = Vector3.one }, folder)
		pool[used] = p
	end
	return p
end
local function crooked(a, b, rough, times) -- a straight line, bent in half again and again
	local pts = { a, b }
	for _ = 1, times do
		local new = { pts[1] }
		for k = 2, #pts do
			local p, q = pts[k - 1], pts[k]
			local d = q - p
			local side = d:Cross(V(rng:NextNumber(-1, 1), rng:NextNumber(-0.4, 0.4), rng:NextNumber(-1, 1)))
			side = side.Magnitude > 0.01 and side.Unit or Vector3.xAxis
			table.insert(new, (p + q) / 2 + side * d.Magnitude * rough * rng:NextNumber(-1, 1))
			table.insert(new, q)
		end
		pts = new
	end
	return pts
end
local showing = 0
local function bolt(top, foot, size)
	used = 0
	local parts = {} -- { part, how see-through at full strength, how far down (0 to 1) }
	local function run(pts, thick, from, to)
		for i = 2, #pts do
			local a, b = pts[i - 1], pts[i]
			local u = from + (to - from) * i / #pts
			local w = thick * (1 - 0.55 * i / #pts) * rng:NextNumber(0.8, 1.2)
			local cf = CFrame.lookAt((a + b) / 2, b) * A(0, math.pi / 2, 0)
			local p = bit()
			p.Size, p.CFrame, p.Color = V((b - a).Magnitude + w * 0.5, w, w), cf, rgb(206, 224, 255)
			table.insert(parts, { p, 0, u })
		end
	end
	local main = crooked(top, foot, 0.17, 5)
	run(main, size, 0, 1)
	for _ = 1, rng:NextInteger(3, 6) do -- the forks
		local i = rng:NextInteger(5, #main - 8)
		local a, u = main[i], i / #main
		local down = (foot - top) * rng:NextNumber(0.14, 0.4)
		local out = down + V(rng:NextNumber(-1, 1), 0, rng:NextNumber(-1, 1)).Unit * down.Magnitude * rng:NextNumber(0.5, 1.1)
		local arm = crooked(a, a + out, 0.2, 3)
		run(arm, size * 0.5, u, math.min(1, u + 0.3))
		if rng:NextNumber() < 0.6 then local k = arm[rng:NextInteger(3, 6)] run(crooked(k, k + out * 0.45 + V(rng:NextNumber(-9, 9), 0, rng:NextNumber(-9, 9)), 0.2, 2), size * 0.28, u + 0.15, math.min(1, u + 0.4)) end
	end
	for i = used + 1, #pool do pool[i].Transparency = 1 end
	-- it's so bright it bleeds into everything round it
	local bloom = Lighting:FindFirstChild("GrandmaBloom")
	if bloom then
		bloom.Intensity, bloom.Size, bloom.Threshold = 1.5, 46, 0.95
		task.delay(0.45, tween, bloom, 0.5, { Intensity = 0.2, Size = 18, Threshold = 1.6 })
	end
	showing += 1
	local mine, t0 = showing, os.clock()
	task.spawn(function()
		while mine == showing do
			local t = os.clock() - t0
			-- down it comes, dims, strikes again brighter, and dies away
			local power = t < 0.12 and 1 or t < 0.3 and 1 - (t - 0.12) * 4.4 or t < 0.38 and 0.25 + (t - 0.3) * 9.4 or math.max(0, 1 - (t - 0.38) / 0.42)
			local tip = t / 0.07
			for _, p in parts do p[1].Transparency = p[3] > tip and 1 or 1 - (1 - p[2]) * power end
			if t > 0.85 then break end
			task.wait()
		end
		if mine == showing then for _, p in pool do p.Transparency = 1 end end
	end)
end

---------------------------------------------------------------- THUNDER
local muffle = make("AudioFilter", { Name = "ThunderMuffle", FilterType = Enum.AudioFilterType.Lowpass24dB, Frequency = 20000 }, Ui.audio)
local room = make("AudioReverb", { Name = "ThunderRoom", DecayTime = 4.5, WetLevel = -10, DryLevel = 0 }, Ui.audio)
wire(muffle, room)
wire(room, Ui.bus.effects)
-- how it sounds from where you are: { how loud, the highest note that gets through }
local THROUGH = { lobby = { 0.7, 9000 }, yard = { 1, 20000 }, attic = { 0.95, 5200 }, house = { 0.85, 2600 }, cellar = { 0.6, 420 }, sub = { 0.4, 190 } }
local ready = {}
local function sound(id) -- kept ready, so it's never late
	local p = ready[id]
	if not p then p = make("AudioPlayer", { Name = "Thunder", Asset = Config.asset(id) }, Ui.audio) wire(p, muffle) ready[id] = p end
	return p
end
for _, list in Config.Thunder do for _, e in list do sound(e[1]) end end
local lastOne = {}
local function boom(kind, volume, speed)
	local list = {}
	for _, e in Config.Thunder[kind] do if sound(e[1]).IsReady and e ~= lastOne[kind] then table.insert(list, e) end end
	if #list == 0 then list = Config.Thunder[kind] end
	local e = list[rng:NextInteger(1, #list)]
	lastOne[kind] = e
	local p = sound(e[1])
	p.Volume, p.PlaybackSpeed, p.TimePosition = math.min(3, volume * (Config.Boost[e[1]] or 1)), speed, e[2]
	p:Play()
end
local function thunder(kind)
	local area = areaNow()
	local t = THROUGH[area] or THROUGH.house
	muffle.Frequency = kind == "far" and math.min(t[2], 700) or t[2]
	if kind == "near" then
		boom("crack", 1 * t[1], rng:NextNumber(0.9, 1.04))
		task.delay(rng:NextNumber(0.5, 0.9), boom, "roll", 0.75 * t[1], rng:NextNumber(0.8, 0.95))
		Ui.shake((area == "cellar" or area == "sub") and 0.25 or 0.85, 1.4)
		if not OUTSIDE[area] and area ~= "sub" then -- the whole house jumps
			for i = 1, 5 do task.delay(0.05 + i * rng:NextNumber(0.05, 0.11), Ui.oneShot, Config.Sounds.clink, rng:NextNumber(0.1, 0.24), rng:NextNumber(0.7, 1.3), 0.6) end
			task.delay(0.25, Ui.oneShot, Config.Sounds.house, 0.5, 0.9, 3)
		end
	elseif kind == "mid" then
		boom("roll", 0.9 * t[1], rng:NextNumber(0.86, 1.02))
		Ui.shake(0.3, 1.2)
	else boom("roll", 1 * t[1], rng:NextNumber(0.6, 0.74)) end
end

---------------------------------------------------------------- LIGHT THROUGH THE WINDOWS
-- every outside window has a pane called MoonGlass, and its model says which way is into the room (Inward)
local beams, steep = {}, {}
local function high(pane, inward) -- a long way up the wall? (the big hall's windows) Then the light comes down steeper
	if steep[pane] == nil then
		local hit = workspace:Raycast(pane.Position + inward * 7, V(0, -50, 0), Place.shell())
		steep[pane] = hit ~= nil and hit.Distance > 14
	end
	return steep[pane]
end
local function beamFor(pane, inward)
	local b = beams[pane]
	if not b then
		local up = high(pane, inward)
		local from = up and pane.Position - inward * 5 + V(0, 6.5, 0) or pane.Position - inward * 7 + V(0, 6, 0)
		local part = make("Part", { Name = "Sky", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = CFrame.lookAt(from, up and pane.Position + inward * 6 - V(0, 7.5, 0) or pane.Position + inward * 6 - V(0, 4.5, 0)) }, folder)
		b = make("SpotLight", { Face = Enum.NormalId.Front, Angle = 85, Range = 60, Brightness = 0, Color = rgb(198, 216, 255), Shadows = true }, part)
		beams[pane] = b
		pane.CastShadow = false
	end
	return b
end
local panes = {}
local function nearWindows(eye, most)
	local list = {}
	for _, w in panes do
		local far = (w.pane.Position - eye).Magnitude
		if w.pane.Parent and far < 110 then table.insert(list, { pane = w.pane, inward = w.inward, far = far }) end
	end
	table.sort(list, function(a, b) return a.far < b.far end)
	while #list > most do table.remove(list) end -- shadows cost: only the nearest
	return list
end
task.spawn(function() -- (the map streams in, so look again now and then)
	while true do
		local new, windows = {}, map:FindFirstChild("Windows")
		for _, p in windows and windows:GetDescendants() or {} do
			if p.Name == "MoonGlass" and p:IsA("BasePart") then
				local inward = p.Parent:GetAttribute("Inward") or p:GetAttribute("Inward")
				if inward then table.insert(new, { pane = p, inward = inward }) end
			end
		end
		panes = new
		task.wait(6)
	end
end)
local moon = {} -- [pane] = how much moonlight's coming in there when there isn't any lightning
local function strike(windows, power, secs)
	for _, w in windows do
		local beam, pane = beamFor(w.pane, w.inward), w.pane
		beam.Brightness, beam.Angle = power, 85
		tween(beam, secs, { Brightness = moon[pane] or 0 })
		if not pane:GetAttribute("Flashing") then
			pane:SetAttribute("Flashing", true)
			local col, see = pane.Color, pane.Transparency
			pane.Color, pane.Transparency = rgb(206, 222, 255), math.min(see, 0.62) -- lit up, but you can still see the bolt through it
			task.delay(0.5, function() pane.Color, pane.Transparency = col, see pane:SetAttribute("Flashing", nil) end)
		end
	end
end

---------------------------------------------------------------- MOONLIGHT. The nearest few windows always let a bit in: the shape of the window on the floor, and the light hanging in the air
local sheets = {}
for i = 1, 4 do
	local p = make("Part", { Name = "MoonSheet", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1 }, folder)
	local a, b = make("Attachment", {}, p), make("Attachment", {}, p)
	local layers = {} -- (one inside the other, so the edges are soft)
	for j = 1, 3 do layers[j] = make("Beam", { Attachment0 = a, Attachment1 = b, FaceCamera = true, Segments = 1, Color = ColorSequence.new(rgb(150, 178, 240)), LightEmission = 1, LightInfluence = 0, Enabled = false }, p) end
	sheets[i] = { part = p, b = b, layers = layers }
end
task.spawn(function()
	while true do
		task.wait(0.5)
		local area, night = areaNow(), map:GetAttribute("Night")
		local list = not OUTSIDE[area] and area ~= "sub" and area ~= "cellar" and not state.tasking and nearWindows(Ui.eyeAt(), 4) or {}
		local keep = {}
		for i, s in sheets do
			local w = list[i]
			local up = w and high(w.pane, w.inward)
			if w and w.far < 70 and not up then
				if i <= 3 then -- (shadows cost)
					local want = (night and 1.5 or map:GetAttribute("Dark_house") and 1.5 or 0.8)
					if beams[w.pane] and beams[w.pane].Brightness <= want + 0.01 then beams[w.pane].Angle = 60 end
					keep[w.pane] = true
					if moon[w.pane] ~= want then moon[w.pane] = want tween(beamFor(w.pane, w.inward), 1.2, { Brightness = want }) end
				end
				if s.pane ~= w.pane then
					s.pane = w.pane
					local wide = math.max(w.pane.Size.X, w.pane.Size.Z)
					s.part.CFrame = CFrame.new(w.pane.Position + w.inward * 0.2)
					s.b.WorldPosition = w.pane.Position + w.inward * 8 - V(0, 7, 0)
					for j, l in s.layers do local k = 1.05 - j * 0.2 l.Width0, l.Width1 = wide * k, wide * 1.7 * k end
				end
				local k = ((night or map:GetAttribute("Dark_house")) and 0.045 or 0.022) * math.clamp((70 - w.far) / 20, 0, 1)
				local see = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1 - k), NumberSequenceKeypoint.new(0.5, 1 - k * 0.6), NumberSequenceKeypoint.new(1, 1) })
				for _, l in s.layers do l.Transparency, l.Enabled = see, true end
			else for _, l in s.layers do l.Enabled = false end s.pane = nil end
		end
		for pane in moon do if not keep[pane] then moon[pane] = nil if beams[pane] then tween(beams[pane], 0.8, { Brightness = 0 }) end end end
	end
end)

-- the big hall's windows are too far up for a lamp outside to reach the floor. So a few of them have a pool of moonlight of their own: a lamp
-- halfway down, the shape of the window on the floorboards, and the light hanging in between
local pools = {} -- [pane] = one, or false if it hasn't got one
local function pool_(w)
	local dir = (w.inward * 11 - V(0, 14, 0)).Unit
	local from = w.pane.Position + w.inward * 0.4
	local hit = workspace:Raycast(w.pane.Position + w.inward * 1.5, dir * 90, Place.shell())
	if not hit then return false end
	local long = (hit.Position - from).Magnitude
	local lampAt = hit.Position - dir * math.min(23, long * 0.55)
	local part = make("Part", { Name = "MoonPool", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1, CFrame = CFrame.lookAlong(lampAt, dir) }, folder)
	local p = { light = make("SpotLight", { Face = Enum.NormalId.Front, Angle = 38, Range = 42, Brightness = 0, Color = rgb(150, 178, 240), Shadows = true, Enabled = false }, part), beams = {}, cells = {}, on = false }
	local a, b = make("Attachment", {}, part), make("Attachment", {}, part)
	a.WorldPosition, b.WorldPosition = from, hit.Position
	local wide, tall = math.max(w.pane.Size.X, w.pane.Size.Z), w.pane.Size.Y * 1.3
	for j = 1, 3 do
		local k = 1.05 - j * 0.2
		p.beams[j] = make("Beam", { Attachment0 = a, Attachment1 = b, Width0 = wide * k, Width1 = wide * 1.25 * k, FaceCamera = true, Segments = 1, Color = ColorSequence.new(rgb(150, 178, 240)), LightEmission = 1, LightInfluence = 0, Enabled = false, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.6, 0.94), NumberSequenceKeypoint.new(1, 0.975) }) }, part)
	end
	local across = w.inward:Cross(V(0, 1, 0))
	for i = -1, 1 do for j = -0.5, 0.5 do
		table.insert(p.cells, make("Part", { Name = "MoonCell", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = N, Color = rgb(84, 104, 158), Transparency = 1, Size = V(wide / 3 - 0.45, 0.03, tall / 2 - 0.5), CFrame = CFrame.lookAlong(hit.Position + V(0, 0.09, 0) + across * i * wide / 3 + w.inward * j * tall / 2 * 2 * 0.5, w.inward) }, folder))
	end end
	return p
end
task.spawn(function()
	while true do
		task.wait(0.7)
		local area, night = areaNow(), map:GetAttribute("Night") or map:GetAttribute("Dark_house")
		local eye = Ui.eyeAt()
		local want = night and (area == "house" or area == "attic") and not state.tasking
		for _, w in panes do
			if pools[w.pane] == nil then
				-- every third one, all down the hall
				local at = w.pane.Position - Place.ORIGIN
				local yes = Place.shell() and w.pane.Parent and high(w.pane, w.inward) and at.Y > 30 and math.abs(w.inward.X) > 0.5 and (math.floor(at.Z / 16) + (at.X > 0 and 1 or 0)) % 2 == 0
				if Place.shell() then pools[w.pane] = yes and pool_(w) or false end
			end
			local p = pools[w.pane]
			if p then
				local on = want and (w.pane.Position - eye).Magnitude < 105
				if on ~= p.on then
					p.on = on
					p.light.Enabled = true
					tween(p.light, 1.5, { Brightness = on and 7 or 0 })
					if not on then task.delay(1.6, function() if not p.on then p.light.Enabled = false end end) end
					for _, b in p.beams do b.Enabled = on end
					for _, c in p.cells do tween(c, 1.5, { Transparency = on and 0.8 or 1 }) end
				end
			end
		end
	end
end)

---------------------------------------------------------------- SOMEBODY AT THE WINDOW. Only while it's lit up
local function somebody(w, secs)
	local m = make("Model", { Name = "Somebody" }, nil)
	local ink = rgb(6, 6, 9)
	local floor = w.pane.Position.Y - w.pane.Size.Y / 2
	local at = CFrame.lookAlong(V(w.pane.Position.X, floor, w.pane.Position.Z) - w.inward * 1.5, w.inward)
	local function p(shape, size, cf, colour, mat)
		local o = shapes[shape]:Clone()
		o.Size, o.CFrame, o.Color, o.Material, o.CastShadow = size, at * cf, colour or ink, mat or Enum.Material.SmoothPlastic, false
		o.Parent = m
	end
	p("egg", V(3.4, 3.8, 1.8), CFrame.new(0, 0.7, 0)) -- a shawl, a head on one side, and a bun
	local head = CFrame.new(0.1, 3.5, -0.1) * A(0, 0, math.rad(17))
	p("egg", V(1.5, 1.75, 1.5), head) p("egg", V(0.95, 0.85, 0.95), head * CFrame.new(0, 1.05, 0.3))
	for _, s in { -1, 1 } do p("button", V(0.5, 0.5, 0.1), head * CFrame.new(s * 0.32, 0.12, -0.74), rgb(232, 240, 255), N) end
	p("egg", V(0.62, 1, 0.3), CFrame.new(-1.45, 2.1, -0.7) * A(0, 0, 0.2)) -- one hand, flat on the glass
	for i = -2, 2 do p("pill", V(0.13, 0.62, 0.13), CFrame.new(-1.45 + i * 0.15, 2.72 - math.abs(i) * 0.08, -0.72) * A(0, 0, i * -0.22)) end
	m.Parent = folder
	task.delay(secs, m.Destroy, m)
end

---------------------------------------------------------------- ONE FLASH
local base -- what the light was before
local function skyFlash(power, secs)
	base = base or { Lighting.Brightness, Lighting.OutdoorAmbient, Lighting.Ambient }
	local b = base
	Lighting.Brightness = b[1] + 5.5 * power
	Lighting.OutdoorAmbient = b[2]:Lerp(rgb(176, 198, 255), 0.75 * power)
	Lighting.Ambient = b[3]:Lerp(rgb(150, 172, 232), 0.5 * power)
	tween(Lighting, secs, { Brightness = b[1], OutdoorAmbient = b[2], Ambient = b[3] })
end
local busy = 0
local function lightning(kind)
	local area, eye = areaNow(), Ui.eyeAt()
	local deep, out = area == "cellar" or area == "sub", OUTSIDE[area]
	if not kind then local r = rng:NextNumber() kind = r < 0.3 and "near" or r < 0.75 and "mid" or "far" end
	local wait_ = kind == "near" and rng:NextNumber(0.12, 0.35) or kind == "mid" and rng:NextNumber(0.9, 1.9) or rng:NextNumber(2.4, 4.2)
	if Ui.settings.flashes and not deep then
		local windows = not out and nearWindows(eye, 10) or {}
		local look = workspace.CurrentCamera.CFrame.LookVector
		local dir
		if out then -- somewhere you're likely to be looking
			local a = math.atan2(look.X, look.Z) + rng:NextNumber(-0.6, 0.6)
			dir = V(math.sin(a), 0, math.cos(a))
		else -- outside the window you can see best
			local best = -1
			for _, w in windows do
				local to = w.pane.Position - eye
				local score = to.Unit:Dot(look) - w.far / 200
				if score > best then best = score dir = V(to.X, 0, to.Z).Unit end
			end
			dir = dir or V(look.X, 0, look.Z).Unit
		end
		local far = kind == "near" and rng:NextNumber(120, 170) or kind == "mid" and rng:NextNumber(230, 330) or rng:NextNumber(430, 560)
		local ground = area == "lobby" and 6 or 60
		local foot = V(eye.X, ground, eye.Z) + dir * far
		local high = ({ near = 150, mid = 190, far = 210 })[kind]
		bolt(foot + V(rng:NextNumber(-50, 50), high, rng:NextNumber(-50, 50)), foot, ({ near = 1.3, mid = 1.7, far = 1.5 })[kind])
		local power = ({ near = 1, mid = 0.62, far = 0.26 })[kind]
		busy += 1
		-- two soft pulses, never a strobe
		strike(windows, 6 * power, 0.32)
		if out then skyFlash(0.7 * power, 0.26) end
		tween(flash, 0.05, { Brightness = (out and 0.12 or 0.04) * power })
		task.delay(0.06, tween, flash, 0.22, { Brightness = 0 })
		if kind == "near" and not out and #windows > 0 and map:GetAttribute("Night") and rng:NextNumber() < 0.3 then
			for _, w in windows do
				if w.far > 9 and w.far < 48 and (w.pane.Position - eye).Unit:Dot(look) > 0.55 and w.pane.Size.Y > 3 then somebody(w, 0.95) break end
			end
		end
		task.delay(0.34, function()
			strike(windows, 10 * power, 0.75)
			if out then skyFlash(power, 0.85) end
			tween(flash, 0.05, { Brightness = (out and 0.24 or 0.08) * power })
			task.delay(0.08, tween, flash, 0.8, { Brightness = 0 })
			task.delay(0.95, function() busy -= 1 if busy == 0 then base = nil Ui.setMood(true, true) end end)
		end)
	end
	task.wait(wait_)
	thunder(kind)
	if kind == "near" and not out and Ui.settings.flashes then -- and the lights think about it
		tween(flash, 0.12, { Brightness = -0.16 })
		task.delay(0.3, tween, flash, 0.5, { Brightness = 0 })
	end
end
map:GetAttributeChangedSignal("Lightning"):Connect(function() if areaNow() ~= "lobby" then lightning(map:GetAttribute("LightningKind")) end end)
task.spawn(function() -- over the village it's still a long way off. But it's coming this way
	while true do
		task.wait(rng:NextNumber(24, 52))
		if areaNow() == "lobby" and not state.title and not state.cine then lightning("far") end
	end
end)
Ui.lightning = lightning

---------------------------------------------------------------- RAIN, seen from inside
local falls = {}
for i = 1, 6 do
	local p = make("Part", { Name = "WindowRain", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = V(6, 0.2, 1.4) }, folder)
	local e = make("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(176, 194, 226)), Size = NumberSequence.new(0.16), Squash = NumberSequence.new(-2.4), Transparency = NumberSequence.new(0.5), Lifetime = NumberRange.new(0.3, 0.36), Rate = 0, Speed = NumberRange.new(42, 50), EmissionDirection = Enum.NormalId.Bottom, Orientation = Enum.ParticleOrientation.VelocityParallel, SpreadAngle = Vector2.new(2, 2), LightEmission = 0.3, LightInfluence = 0.5 }, p)
	falls[i] = { part = p, emitter = e }
end
task.spawn(function()
	while true do
		task.wait(0.6)
		local area = areaNow()
		local list = not OUTSIDE[area] and area ~= "sub" and nearWindows(Ui.eyeAt(), #falls) or {}
		local storm = map:GetAttribute("Storm")
		for i, f in falls do
			local w = list[i]
			if w and w.far < 60 then
				local wide = math.max(w.pane.Size.X, w.pane.Size.Z)
				f.part.Size = V(wide + 1, 0.2, 1.2)
				f.part.CFrame = CFrame.lookAlong(w.pane.Position - w.inward * 1.6 + V(0, w.pane.Size.Y / 2 + 1.5, 0), w.inward)
				f.emitter.Lifetime = NumberRange.new((w.pane.Size.Y + 3) / 46)
				f.emitter.Rate = (storm and 90 or 40) * wide / 6
			else f.emitter.Rate = 0 end
		end
	end
end)
