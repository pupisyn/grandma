-- ATMOSPHERE: music, voices, the light in each place, storms, and how scared you should be
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local me = Players.LocalPlayer
local map = workspace:WaitForChild("GrandmaGame")
local camera = workspace.CurrentCamera
local make, tween, state, gui = Ui.make, Ui.tween, Ui.state, Ui.gui
local oneShot, wire = Ui.oneShot, Ui.wire
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
while not Ui.edges do task.wait() end -- made by GrandmaClient
local edges, danger = Ui.edges, Ui.danger

---------------------------------------------------------------- MUSIC AND VOICES
local cache = {} -- id+speed -> { player, fader, volume }
local function track(t, lobby)
	local key = tostring(t[1]) .. ":" .. tostring(t[3] or 1) .. (t[4] and "r" or "")
	if cache[key] then cache[key].volume = t[2] return cache[key] end
	local player = make("AudioPlayer", { Name = "Tune" .. key, Asset = Config.asset(t[1]), Looping = true, PlaybackSpeed = t[3] or 1 }, Ui.audio)
	local fader = make("AudioFader", { Volume = 0 }, Ui.audio)
	if t[4] then -- sounds like it's coming out of an old speaker
		local f = make("AudioFilter", { FilterType = Enum.AudioFilterType.Bandpass, Frequency = 1500, Q = 0.7 }, Ui.audio)
		wire(player, f)
		wire(f, fader)
	else wire(player, fader) end
	wire(fader, Ui.bus.music)
	if lobby then
		task.spawn(function() -- and out of the gramophone on the bandstand
			local folder = map:WaitForChild("Lobby", 20)
			local gram = folder and folder:FindFirstChild("LobbyGramophone", true)
			local part = gram and (gram:IsA("BasePart") and gram or gram:FindFirstChildWhichIsA("BasePart", true))
			if part then
				local e = make("AudioEmitter", { Name = "Tune" .. key }, part)
				e:SetDistanceAttenuation({ [0] = 1, [10] = 0.8, [45] = 0 })
				wire(player, e)
			end
		end)
	end
	cache[key] = { player = player, fader = fader, volume = t[2] }
	return cache[key]
end
local function fadeOut(t, secs)
	if not t then return end
	tween(t.fader, secs, { Volume = 0 })
	t.dying = (t.dying or 0) + 1
	local n = t.dying
	task.delay(secs, function() if t.dying == n and not t.wanted then t.player:Stop() end end)
end
local function fadeIn(t, secs, volume)
	t.wanted, t.dying = true, (t.dying or 0) + 1
	if not t.player.IsPlaying then t.player:Play() end
	tween(t.fader, secs, { Volume = volume or t.volume })
end
local playing = {} -- kind -> name
local now_ = {} -- kind -> the track that's on
local lastPick = {}
local moveOnAt = math.huge
local function poolFor(kind, name)
	if kind == "Music" then
		if map:GetAttribute("Night") and (name == "hall" or name == "uneasy") then name = "night" end
		local p = Config.Tracks[name]
		if p then return p, name end
	end
	local c = Config[kind][name]
	return c and { { c.id, c.volume, c.speed, c.oldRadio } }, name
end
-- a different one each time
local function pick(pool, name)
	local i = math.random(1, #pool)
	if #pool > 1 and i == lastPick[name] then i = i % #pool + 1 end
	lastPick[name] = i
	return pool[i]
end
-- the quieter tracks that play underneath the main tune
local layers = {}
local function layer(tune, secs)
	local want = {}
	for _, l in Config.Layers[tune or ""] or {} do want[l[1]] = l end
	for _, name in { "musicbox", "drone" } do
		local l = layers[name]
		if want[name] then
			if not l then
				local c = Config.Music[name]
				local player = make("AudioPlayer", { Name = "Layer" .. name, Asset = Config.asset(c.id), Looping = true }, Ui.audio)
				local fader = make("AudioFader", { Volume = 0 }, Ui.audio)
				wire(player, fader)
				wire(fader, Ui.bus.music)
				l = { player = player, fader = fader, volume = c.volume }
				layers[name] = l
			end
			l.player.PlaybackSpeed = want[name][3]
			if not l.player.IsPlaying then l.player:Play() end
			tween(l.fader, secs, { Volume = l.volume * want[name][2] * 0.7 })
		elseif l then tween(l.fader, secs, { Volume = 0 }) end
	end
end
local function start(kind, name, secs)
	local old = now_[kind]
	local t
	if name then
		local pool, mood = poolFor(kind, name)
		if pool then
			local one = pick(pool, mood)
			t = kind == "Music" and track(one, mood == "lobby") or track({ one[1], one[2], one[3] })
			if kind == "Ambience" and not t.routed then
				t.routed = true
				for _, w in t.fader:GetChildren() do if w:IsA("Wire") then w:Destroy() end end
				for _, d in Ui.audio:GetChildren() do if d:IsA("Wire") and d.SourceInstance == t.fader then d:Destroy() end end
				wire(t.fader, Ui.bus.ambience)
			end
		end
	end
	now_[kind] = t
	if old and old ~= t then old.wanted = false fadeOut(old, secs) end
	if t then fadeIn(t, secs) end
	if kind == "Music" then moveOnAt = os.clock() + Config.MoodSeconds end
end
local function fadeTo(kind, name, secs)
	secs = secs or 2
	if playing[kind] == name then return end
	playing[kind] = name
	if kind == "Music" then layer(name, secs) end
	start(kind, name, secs)
end
map:GetAttributeChangedSignal("Night"):Connect(function()
	if playing.Music == "hall" or playing.Music == "uneasy" then start("Music", playing.Music, 4) end
end)
task.spawn(function() -- on to another tune after a couple of minutes
	while true do
		task.wait(2)
		if playing.Music and os.clock() > moveOnAt then start("Music", playing.Music, 5) end
	end
end)

local heart = make("AudioPlayer", { Name = "Heart", Asset = Config.asset(Config.Sounds.heartbeat), Looping = true, Volume = 0 }, Ui.audio)
wire(heart, Ui.out)
heart:Play()
local chaseTrack -- the tune under a hunt

-- the warm noise of a full room: the map says how many villagers are in the hall
local chatter = {}
for i, c in Config.Chatter do
	local player = make("AudioPlayer", { Name = "Chatter" .. i, Asset = Config.asset(c[1]), Looping = true }, Ui.audio)
	local fader = make("AudioFader", { Volume = 0 }, Ui.audio)
	wire(player, fader)
	wire(fader, Ui.bus.ambience)
	chatter[i] = { player = player, fader = fader, volume = c[2] }
end
local function crowd(area)
	local n = map:GetAttribute("Crowd") or 0
	local loud = math.clamp(n / 18, 0, 1)
	if area ~= "house" or map:GetAttribute("Night") then loud = area == "attic" and not map:GetAttribute("Night") and loud * 0.2 or 0 end
	for _, c in chatter do
		if loud > 0 and not c.player.IsPlaying then c.player:Play() end
		tween(c.fader, 1.2, { Volume = loud * c.volume * (state.talking and 0.35 or 1) })
	end
end

-- voices: Roblox turns the words into speech. If it's busy, you still get the subtitles
local talking
local function speak(who, words)
	if not who or who == "" then return end
	local v = Config.Voices[who] or { voice = (#who % 2 == 0) and "1" or "2", pitch = (#who % 5) - 2, speed = 1 }
	if talking then talking:Destroy() talking = nil end
	local holder = make("Folder", { Name = "Voice" }, Ui.audio)
	talking = holder
	local tts = make("AudioTextToSpeech", { Text = words, VoiceId = v.voice, Pitch = v.pitch, Speed = v.speed, Volume = 1.6 }, holder)
	local last = tts
	if v.radio then
		local f = make("AudioFilter", { FilterType = Enum.AudioFilterType.Bandpass, Frequency = 1800, Q = 1.2 }, holder)
		wire(last, f)
		last = f
		local r = make("AudioReverb", { DecayTime = 1.6, WetLevel = -12, DryLevel = 0 }, holder)
		wire(last, r)
		last = r
	elseif v.creepy then
		local r = make("AudioReverb", { DecayTime = 3.2, WetLevel = -9, DryLevel = 0 }, holder)
		wire(tts, r)
		if v.layered then -- several voices at once: hers, one far too deep, and one far too high
			for _, pitch in { 0.55, 1.5 } do
				local shift = make("AudioPitchShifter", { Pitch = pitch }, holder)
				local fade = make("AudioFader", { Volume = pitch < 1 and 1 or 0.35 }, holder)
				wire(tts, shift)
				wire(shift, fade)
				wire(fade, r)
			end
		end
		last = r
	end
	wire(last, Ui.bus.voices)
	task.spawn(function()
		local ok, status = pcall(tts.LoadAsync, tts)
		if ok and status == Enum.AssetFetchStatus.Success and holder.Parent then tts:Play() end
		gui:SetAttribute("LastVoice", ok and tostring(status) or "error")
	end)
	task.delay(20, function() holder:Destroy() end)
end
function Ui.hush() if talking then talking:Destroy() talking = nil end end

---------------------------------------------------------------- LIGHT IN EACH PLACE (only for this player)
local grade = make("ColorCorrectionEffect", { Name = "GrandmaGrade", Saturation = -0.08, Contrast = 0.06 }, Lighting)
local flash = make("ColorCorrectionEffect", { Name = "GrandmaFlash" }, Lighting)
local air = Lighting:FindFirstChildOfClass("Atmosphere")
make("BloomEffect", { Name = "GrandmaBloom", Intensity = 0.2, Size = 18, Threshold = 1.6 }, Lighting)
local home = { Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient, Brightness = Lighting.Brightness, ExposureCompensation = Lighting.ExposureCompensation, EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale }
local homeDensity = air and air.Density or 0
local function look(r, g, b, exposure, contrast, saturation, tint)
	local a = rgb(r, g, b)
	return { { Ambient = a, OutdoorAmbient = a, Brightness = 0, ExposureCompensation = exposure, EnvironmentDiffuseScale = 0 }, contrast, saturation, tint }
end
local MOODS = {
	lobby = { { Ambient = home.Ambient, OutdoorAmbient = home.OutdoorAmbient, Brightness = home.Brightness, ExposureCompensation = home.ExposureCompensation - 0.55, EnvironmentDiffuseScale = home.EnvironmentDiffuseScale }, 0.1, -0.12, rgb(255, 255, 255) },
	house = look(62, 54, 56, 0.3, 0.08, -0.02, rgb(255, 242, 226)), houseDark = look(54, 62, 92, 0.55, 0.1, -0.3, rgb(222, 230, 255)),
	yard = look(86, 98, 136, 0.5, 0.04, -0.22, rgb(222, 232, 255)), yardDark = look(86, 98, 136, 0.5, 0.04, -0.22, rgb(222, 232, 255)),
	attic = look(52, 46, 48, 0.28, 0.1, -0.12, rgb(255, 244, 230)), atticDark = look(46, 52, 78, 0.5, 0.12, -0.3, rgb(224, 232, 255)),
	cellar = look(40, 35, 36, 0.35, 0.12, -0.22, rgb(255, 238, 222)), cellarDark = look(34, 36, 50, 0.45, 0.14, -0.3, rgb(228, 232, 255)),
	sub = look(66, 44, 46, 0.55, 0.12, -0.1, rgb(255, 226, 214)), subDark = look(66, 44, 50, 0.65, 0.14, -0.1, rgb(255, 214, 206)),
}
MOODS.houseNight = look(46, 55, 88, 0.6, 0.14, -0.38, rgb(212, 224, 255))
MOODS.atticNight = look(46, 53, 80, 0.58, 0.14, -0.4, rgb(212, 224, 255))
MOODS.bench = look(17, 15, 17, 0.15, 0.1, -0.04, rgb(255, 248, 238)) -- minigames bring their own lamps
for _, key in { "yard", "yardDark" } do MOODS[key][1].Brightness, MOODS[key][1].EnvironmentDiffuseScale = 1.1, 0.35 end -- moonlight
local AMBIENCE = { lobby = "lobby", house = "house", yard = "yard", attic = "yard", cellar = "cellar", sub = "cellar" }
local function eyeAt() return state.eye or camera.CFrame.Position end -- in a minigame the camera is somewhere else, but you aren't
local function whereAmI() return Place.areaAt(eyeAt()) end
local moodNow
MOODS.title = look(40, 34, 38, 0.42, 0.14, -0.06, rgb(255, 236, 214)) -- Grandma's parlour, behind the title
MOODS.ride = MOODS.yard
local function setMood(instant)
	local area = state.moodArea or whereAmI() -- (the title and the bus film say where they are)
	local key = state.mood or state.tasking and "bench" or (map:GetAttribute("Night") and (area == "house" or area == "attic") and area .. "Night") or (map:GetAttribute("Dark_" .. area) and area ~= "lobby" and area .. "Dark") or area
	if key == moodNow then return end
	moodNow, state.area = key, area
	local mood, secs = MOODS[key], instant and 0 or 0.6
	tween(Lighting, secs, mood[1])
	tween(grade, secs, { Contrast = mood[2], Saturation = mood[3], TintColor = mood[4] })
	if air then air.Density = (area == "lobby" or area == "yard") and homeDensity or 0.12 end
	tween(edges, 0.8, { GroupTransparency = key == "lobby" and 0.45 or (key == "house" and 0.3 or 0.2) })
	fadeTo("Ambience", AMBIENCE[area], 1.5)
end

---------------------------------------------------------------- STORMS
-- every outside window has a pane called MoonGlass, and its model says which way is into the room (Inward)
local stormFolder = make("Folder", { Name = "GrandmaStormLights" }, workspace)
local beams = {}
local function beamFor(pane, inward)
	local b = beams[pane]
	if not b then
		local from = pane.Position - inward * 7 + Vector3.new(0, 3, 0)
		local part = make("Part", { Name = "Sky", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one, CFrame = CFrame.lookAt(from, pane.Position + inward * 6 - Vector3.new(0, 1.5, 0)) }, stormFolder)
		b = make("SpotLight", { Face = Enum.NormalId.Front, Angle = 85, Range = 60, Brightness = 0, Color = rgb(198, 216, 255), Shadows = true }, part)
		beams[pane] = b
		pane.CastShadow = false
	end
	return b
end
local function nearWindows(eye)
	local list = {}
	local folder = map:FindFirstChild("Windows")
	for _, p in folder and folder:GetDescendants() or {} do
		if p.Name == "MoonGlass" and p:IsA("BasePart") then
			local inward = p.Parent:GetAttribute("Inward") or p:GetAttribute("Inward")
			local far = (p.Position - eye).Magnitude
			if inward and far < 110 then table.insert(list, { pane = p, inward = inward, far = far }) end
		end
	end
	table.sort(list, function(a, b) return a.far < b.far end)
	while #list > 10 do table.remove(list) end -- shadows cost: only the nearest
	return list
end
local function strike(windows, power)
	for _, w in windows do
		local beam, pane = beamFor(w.pane, w.inward), w.pane
		beam.Brightness = power
		if not pane:GetAttribute("Flashing") then
			pane:SetAttribute("Flashing", true)
			local mat, col, see = pane.Material, pane.Color, pane.Transparency
			pane.Material, pane.Color, pane.Transparency = Enum.Material.Neon, rgb(206, 222, 255), 0.25
			task.delay(0.45, function()
				pane.Material, pane.Color, pane.Transparency = mat, col, see
				pane:SetAttribute("Flashing", nil)
			end)
		end
		tween(beam, 0.5, { Brightness = 0 })
	end
end
map:GetAttributeChangedSignal("Lightning"):Connect(function()
	local area = whereAmI()
	if area == "lobby" then return end
	local deep = area == "cellar" or area == "sub"
	if Ui.settings.flashes and not deep then -- two soft pulses, never strobing
		local windows = nearWindows(eyeAt())
		strike(windows, 9)
		tween(flash, 0.08, { Brightness = area == "yard" and 0.22 or 0.04 })
		task.delay(0.1, tween, flash, 0.3, { Brightness = 0 })
		task.delay(0.55, function()
			strike(windows, 14)
			tween(flash, 0.08, { Brightness = area == "yard" and 0.3 or 0.07 })
			task.delay(0.12, tween, flash, 1.1, { Brightness = 0 })
		end)
	end
	local late = math.random(5, 20) / 10
	task.wait(late)
	if late < 1.1 and not deep then Ui.shake(area == "yard" and 0.55 or 0.3, 1.1) end
	oneShot(Config.Sounds.thunder, (deep and 0.15 or area == "yard" and 0.9 or 0.65) * (map:GetAttribute("Storm") and 1 or 0.6))
end)

local rainPart = make("Part", { Name = "GrandmaRain", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(54, 1, 54) }, workspace)
local drops = {}
for i = 1, 2 do
	drops[i] = make("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(176, 194, 226)), Size = NumberSequence.new(0.22), Squash = NumberSequence.new(-2.6), Transparency = NumberSequence.new(0.45), Lifetime = NumberRange.new(0.42, 0.5), Rate = 0, Speed = NumberRange.new(58, 66), EmissionDirection = Enum.NormalId.Bottom, Orientation = Enum.ParticleOrientation.VelocityParallel, SpreadAngle = Vector2.new(3, 3), LightEmission = 0.25, LightInfluence = 0.4 }, rainPart)
end
local splashPart = make("Part", { Name = "GrandmaSplash", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.new(40, 0.1, 40) }, workspace)
local splash = make("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(rgb(176, 194, 226)), Size = NumberSequence.new(0.08, 0.3), Transparency = NumberSequence.new(0.5, 1), Lifetime = NumberRange.new(0.12, 0.2), Rate = 0, Speed = NumberRange.new(1, 3), EmissionDirection = Enum.NormalId.Top, LightEmission = 0.2, LightInfluence = 0.4 }, splashPart)
local roof = RaycastParams.new()
roof.FilterType = Enum.RaycastFilterType.Exclude

-- the house creaks now and then
task.spawn(function()
	local S = Config.Sounds
	while true do
		task.wait(math.random(14, 34))
		if state.inMatch and state.area ~= "yard" and state.area ~= "lobby" then
			local pick = ({ S.boards, S.floorCreak, S.creak, S.chair, S.house })[math.random(1, 5)]
			oneShot(pick, math.random(10, 26) / 100, math.random(85, 105) / 100, 3)
		end
	end
end)

---------------------------------------------------------------- EVERY FRAME
local function hunter()
	local stuff = map:FindFirstChild("MatchStuff")
	if not stuff then return nil end
	for _, c in stuff:GetChildren() do if c:GetAttribute("Hunter") then return c end end
	return nil
end
local fear, nextCheck = 0, 0
local lastAt, walked = nil, 0
RunService.Heartbeat:Connect(function(dt)
	camera = workspace.CurrentCamera
	local now = os.clock()
	if now > nextCheck then
		nextCheck = now + 0.2
		setMood()
		local eye = eyeAt()
		-- rain, unless there's a roof over you
		local wet = 0
		if state.area == "yard" then
			roof.FilterDescendantsInstances = { me.Character, rainPart, splashPart }
			if not workspace:Raycast(eye, Vector3.new(0, 26, 0), roof) then wet = map:GetAttribute("Storm") and 1 or 0.35 end
			rainPart.CFrame = CFrame.new(eye + Vector3.new(0, 20, 0))
			local ground = workspace:Raycast(eye, Vector3.new(0, -20, 0), roof)
			if ground then splashPart.CFrame = CFrame.new(eye.X, ground.Position.Y + 0.1, eye.Z) end
		end
		for _, d in drops do d.Rate = 420 * wet end
		splash.Rate = 380 * wet
		crowd(state.area)
		if map:GetAttribute("Collapse") and state.inMatch then Ui.shake(0.45, 0.5) end
	end

	-- how close is she? heartbeat, red edges, chase music
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local h, want = hunter(), 0
	if h and root and state.inMatch and h.PrimaryPart then want = math.clamp(1 - ((h.PrimaryPart.Position - root.Position).Magnitude - 8) / 42, 0, 1) end
	if state.hunted then want = math.max(want, 0.3) end
	fear += (want - fear) * math.min(1, dt * 2.5)
	state.fear = fear
	heart.Volume = fear * 1.3
	danger.GroupTransparency = 1 - fear * 0.42
	if playing.Music ~= "chase" then
		local v = state.hunted and fear > 0.1 and math.clamp(fear + 0.3, 0, 1) or 0
		if v > 0 and not chaseTrack then
			chaseTrack = track(pick(Config.Tracks.chase, "chase"))
			chaseTrack.wanted, chaseTrack.dying = true, (chaseTrack.dying or 0) + 1
			if not chaseTrack.player.IsPlaying then chaseTrack.player:Play() end
		end
		if chaseTrack and chaseTrack ~= now_.Music then
			if v > 0 and not chaseTrack.player.IsPlaying then chaseTrack.player:Play() end
			chaseTrack.fader.Volume += (v * chaseTrack.volume - chaseTrack.fader.Volume) * math.min(1, dt * 1.5)
			if v == 0 and chaseTrack.fader.Volume < 0.01 then chaseTrack.wanted = false chaseTrack.player:Stop() chaseTrack = nil end
		end
	end

	-- her footsteps, felt through the floor
	local body = h and h.PrimaryPart
	if body and root and state.inMatch then
		local moved = lastAt and ((body.Position - lastAt) * Vector3.new(1, 0, 1)).Magnitude or 0
		lastAt = body.Position
		if moved < 4 then walked += moved end
		if walked > 4.6 then
			walked = 0
			local far = (body.Position - root.Position).Magnitude
			local big = h:GetExtentsSize().Y > 8.3
			local reach = big and 55 or 30
			if far < reach then
				local near = 1 - far / reach
				Ui.shake(near * (big and 0.75 or 0.28), big and 0.35 or 0.22)
				oneShot(Config.Sounds.tap, near * (big and 2.2 or 0.9), big and 0.34 or 0.55, 0.6)
			end
		end
	else lastAt = nil end
end)

task.spawn(function() -- frights sent by GrandmaScares
	RS:WaitForChild("GrandmaFright").OnClientEvent:Connect(function(kind, words)
		if kind == "whisper" then
			speak("Grandma", words)
			oneShot(Config.Sounds.static, 0.15, 0.6, 2)
		elseif kind == "dip" and Ui.settings.flashes then
			tween(flash, 0.25, { Brightness = -0.25 })
			task.delay(0.9, tween, flash, 0.8, { Brightness = 0 })
		end
	end)
end)

Ui.fadeTo, Ui.speak, Ui.setMood, Ui.eyeAt = fadeTo, speak, setMood, eyeAt
setMood(true)
