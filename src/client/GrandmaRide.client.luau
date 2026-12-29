-- THE LAST BUS: about half a minute of film at the start of a match. You and your friends are the passengers.
-- The server says "play" with a list of who's aboard; we say "done" when it's over or you've skipped it.
-- The bus stands still and the road slides past it (ReplicatedStorage.GrandmaRideSet, only on your screen).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Film = require(RS:WaitForChild("GrandmaFilm"))
local remote = RS:WaitForChild("GrandmaRide")
local me = Players.LocalPlayer
local make, text, tween = Ui.make, Ui.text, Ui.tween
local state = Ui.state
local V, A, rad, noise = Vector3.new, CFrame.Angles, math.rad, math.noise
local BASE = Film.BUS
local rgb = Color3.fromRGB

local smooth = Film.smooth

local function play(list)
	if state.cine then return end
	state.cine, state.mood, state.moodArea = true, "ride", "lobby" -- (no rain inside the bus until we say so)
	local camera = workspace.CurrentCamera
	local gui = make("ScreenGui", { Name = "GrandmaRide", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 40, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me.PlayerGui)
	local black = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 5 }, gui)
	local top = make("Frame", { Size = UDim2.fromScale(1, 0.115), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 6 }, gui)
	local bottom = make("Frame", { Size = UDim2.fromScale(1, 0.135), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 6 }, gui)
	local caption = text({ Size = UDim2.fromScale(0.6, 0.07), Position = UDim2.fromScale(0.05, 0.72), FontFace = Ui.TITLE, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, TextStrokeTransparency = 1, ZIndex = 7 }, gui)
	make("UITextSizeConstraint", { MaxTextSize = 46 }, caption)
	local who = text({ Size = UDim2.fromScale(0.8, 0.036), Position = UDim2.fromScale(0.1, 0.87), FontFace = Ui.TITLE, TextScaled = true, TextColor3 = Ui.GOLD, ZIndex = 8 }, gui)
	make("UITextSizeConstraint", { MaxTextSize = 26 }, who)
	local line = text({ Size = UDim2.fromScale(0.8, 0.06), Position = UDim2.fromScale(0.1, 0.91), TextScaled = true, TextWrapped = true, ZIndex = 8 }, gui)
	make("UITextSizeConstraint", { MaxTextSize = 28 }, line)
	local skipped, over = false, false
	local skip = Ui.button({ Name = "Skip", Size = UDim2.fromOffset(120, 42), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 14), BackgroundColor3 = rgb(50, 36, 34), Text = "Skip  >>", TextSize = 18, ZIndex = 9 }, gui, function() skipped = true end)
	Ui.freeMouse("ride", true)
	local keys = UserInputService.InputBegan:Connect(function(i, typing) if not typing and (i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA) then skipped = true end end)

	-- the set, and everybody on their seats
	local bus = Film.bus(list)
	local kids, back, shot = bus.kids, bus.back, 1
	local function show(model, on) Film.show(model, on) end
	local lights = bus.lights
	local function lookRound(secs) local v = make("NumberValue", {}, gui) v.Changed:Connect(function(x) bus.turn = x end) tween(v, 0.6, { Value = 1 }) task.wait(secs) tween(v, 0.7, { Value = 0 }) end

	local function loop(id, volume, speed) local p = make("AudioPlayer", { Asset = Config.asset(id), Looping = true, Volume = 0, PlaybackSpeed = speed or 1 }, gui) Ui.wire(p, Ui.bus.ambience) p:Play() tween(p, 1.2, { Volume = volume }) return p end
	local engine, wet = loop(Config.Sounds.engine, 0.5, 0.8), loop(Config.Sounds.windowRain, 0.5)
	if Ui.fadeTo then Ui.fadeTo("Music", "ride", 1.5) end
	if Ui.setMood then Ui.setMood(true) end
	local function flash(power)
		if Ui.settings.flashes == false then return end
		local l = make("PointLight", { Color = rgb(206, 220, 255), Brightness = power, Range = 60, Shadows = false }, bus.sky)
		tween(l, 0.7, { Brightness = 0 })
		task.delay(0.8, l.Destroy, l)
	end
	local function cap(words) caption.Text = words tween(caption, 0.9, { TextTransparency = 0, TextStrokeTransparency = 0.6 }) task.delay(3.6, function() tween(caption, 0.8, { TextTransparency = 1, TextStrokeTransparency = 1 }) end) end
	local function say(name, words) who.Text, line.Text = name, words line.MaxVisibleGraphemes = 0 tween(line, math.min(2.4, #words * 0.035), { MaxVisibleGraphemes = #words }, Enum.EasingStyle.Linear) if Ui.speak and name ~= "" then Ui.speak(name, words) end end

	local first = kids[1] and kids[1]:FindFirstChild("Head")
	local headAt = first and (first.Position - BASE) or V(2.25, 6, -8.2)
	-- when, what happens. Shots are functions of how far through they are (0 to 1) and give a camera
	local speed = 46
	local shots = {
		{ 6.4, function(x) return CFrame.lookAt(BASE + V(15 - x * 4, 2.4 + x * 0.8, -44 + x * 15), BASE + V(0.5, 4.6, -12)) end, fov = 46, rain = true },
		{ 6.6, function(x) return CFrame.lookAt(BASE + V(-0.5 + x * 0.5, 7 - x * 0.2, -2.4 - x * 1.2), BASE + V(1.4, 5.3 + x * 0.2, -17)) end, fov = 62 },
		{ 5.8, function(x) return CFrame.lookAt(BASE + V(headAt.X - 2.6 + x * 0.6, headAt.Y + 0.25, headAt.Z - 3.7 + x * 0.3), BASE + headAt + V(0.4 - x * 0.2, -0.1, 0.2)) end, fov = 48 },
		{ 5.6, function(x) return CFrame.lookAt(BASE + V(0.25, 6.4, -10.6 + x * 3.4), BASE + V(-0.9 * x, 5 - x * 0.1, 13)) end, fov = 58 - 0 },
		{ 4.4, nil, fov = 52, rain = true }, -- the sign: the camera stands by the road and the bus comes past
	}
	local cues = {
		{ 0.4, function() cap("Friday night. The last bus.") end },
		{ 3.2, function() flash(5) task.delay(1.3, Ui.oneShot, Config.Sounds.thunder, 0.45) end },
		{ 6.7, function() say("Clive", "Evening, little 'uns! Last bus to St Morwen. You're my only passengers!") lookRound(2.6) end },
		{ 13.1, function() say("Clive", "Mabel's bingo, is it? She's ever so keen on visitors.") end },
		{ 17.2, function() say("Clive", "Funny thing. I take 'em every week. I never bring anybody home.") end },
		{ 19.7, function() lights(false) Ui.oneShot(Config.Sounds.zap, 0.5) engine.PlaybackSpeed = 0.7 end },
		{ 20.4, function() if Ui.settings.flashes ~= false then lights(true) end end }, { 20.7, function() lights(false) end },
		{ 21.5, function() show(back, true) flash(9) Ui.oneShot(Config.Sounds.stab, 0.5) end }, -- who's that on the back seat?
		{ 22.5, function() show(back, false) end },
		{ 23.1, function() lights(true) engine.PlaybackSpeed = 0.8 end },
		{ 23.4, function() say("", "") Ui.oneShot(Config.Sounds.thunder, 0.6) end },
		{ 24.6, function() say("Clive", "Nearly there! Coats on!") end },
	}
	local from0 = RunService:IsStudio() and workspace:GetAttribute("GrandmaRideAt") or 0 -- Studio only: start part of the way through
	local t0, cue, shotStart = os.clock() - from0, 1, 0
	while cues[cue] and cues[cue][1] < from0 do cue += 1 end
	local total = 0 for _, s in shots do total += s[1] end
	tween(black, 1.2, { BackgroundTransparency = 1 })
	camera.CameraType = Enum.CameraType.Scriptable
	local before = os.clock()
	RunService:BindToRenderStep("GrandmaRide", Enum.RenderPriority.Camera.Value + 6, function()
		if over then return end
		local now = os.clock()
		local dt = math.min(now - before, 0.1)
		before = now
		local t = now - t0
		local step = (shot == 5 and 25 or speed) * dt -- (the sign says slow down)
		if t >= total then return end
		bus.low = shot == 5
		local s = shots[shot]
		while t > shotStart + s[1] and shots[shot + 1] do shotStart += s[1] shot += 1 s = shots[shot] end
		local x = math.clamp((t - shotStart) / s[1], 0, 1)
		local cf
		if s[2] then cf = s[2](smooth(x)) bus.signAt = -900
		else
			local z = -66 + (t - shotStart) * 25
			bus.signAt = z + 15
			cf = CFrame.lookAt(BASE + V(-8.3, 3.3, z), BASE + V(-10, 6.9, z + 15):Lerp(V(-0.5, 5.4, math.max(-10, z * 0.45)), smooth((t - shotStart - 1.1) / 1.5)))
		end
		local bump = s.rain and 0.02 or 0.05
		cf *= CFrame.new(noise(t * 7, 1) * bump, noise(t * 9, 5) * bump, 0) * A(noise(t * 6, 9) * bump * 0.12, 0, noise(t * 5, 3) * bump * 0.16)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.FieldOfView = s.fov
		camera.CFrame = cf
		bus.slide(step)
	end)
	while os.clock() - t0 < total and not skipped do
		while cues[cue] and os.clock() - t0 >= cues[cue][1] do task.spawn(cues[cue][2]) cue += 1 end
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root then root.Anchored = true end
		RunService.Heartbeat:Wait()
	end
	-- pulling up outside
	black.BackgroundTransparency = 0
	if Ui.hush then Ui.hush() end
	over = true
	RunService:UnbindFromRenderStep("GrandmaRide")
	bus.destroy()
	who.Text, line.Text, caption.TextTransparency, caption.TextStrokeTransparency = "", "", 1, 1
	state.mood, state.moodArea = nil, nil
	if not skipped then
		state.eye = Place.at(-6, 5, -100)
		if Ui.setMood then Ui.setMood(true) end
		tween(engine, 2.4, { Volume = 0, PlaybackSpeed = 0.4 })
		Ui.oneShot(Config.Sounds.hiss, 0.7, 0.8, 2)
		caption.ZIndex = 7
		cap("St Morwen's Village Hall") -- on black first, while the lamps outside warm up
		task.delay(2.2, tween, black, 1.3, { BackgroundTransparency = 1 })
		task.delay(3.4, say, "Clive", "Mind the step! There's no bus after this one!")
		local from = os.clock()
		while os.clock() - from < 7.6 and not skipped do
			local x = smooth((os.clock() - from - 1.6) / 6)
			camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, 60 - x * 6
			camera.CFrame = CFrame.lookAt(Place.at(-1 + x * 1.4, 4.2 + x * 1.4, -113 + x * 13), Place.at(0.4, 9 + x * 0.6, -52))
			RunService.RenderStepped:Wait()
		end
		tween(black, 0.35, { BackgroundTransparency = 0 })
		task.wait(0.4)
	end
	line.Text, who.Text = "", ""
	keys:Disconnect()
	if Ui.hush then Ui.hush() end
	state.eye = nil
	Ui.freeMouse("ride", false)
	camera.FieldOfView = 70
	camera.CameraType = Enum.CameraType.Custom
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if root then root.Anchored = false end
	remote:FireServer("done")
	who.Text = #list > 1 and "Waiting for the others to get off the bus..." or ""
	-- the server says when everybody's off
	local t = os.clock()
	while not remote:GetAttribute("Off") and os.clock() - t < 40 and #list > 1 do task.wait(0.1) end
	state.cine = nil
	if Ui.setMood then Ui.setMood(true) end
	for _, f in { top, bottom } do tween(f, 0.6, { BackgroundTransparency = 1 }) end
	skip.Visible = false who.Text, line.Text = "", ""
	tween(black, 0.9, { BackgroundTransparency = 1 })
	for _, p in { engine, wet } do tween(p, 0.8, { Volume = 0 }) end
	task.wait(1)
	gui:Destroy()
end
remote.OnClientEvent:Connect(function(kind, list)
	if kind == "play" then
		local ok, err = pcall(play, list)
		if not ok then -- never leave anybody stuck in a film
			warn("Grandma ride:", err)
			RunService:UnbindFromRenderStep("GrandmaRide")
			state.cine, state.mood, state.moodArea, state.eye = nil, nil, nil, nil
			Ui.freeMouse("ride", false)
			workspace.CurrentCamera.CameraType, workspace.CurrentCamera.FieldOfView = Enum.CameraType.Custom, 70
			local g = me.PlayerGui:FindFirstChild("GrandmaRide") if g then g:Destroy() end
			local s = workspace:FindFirstChild("GrandmaRideSet") if s then s:Destroy() end
			local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart") if root then root.Anchored = false end
			remote:FireServer("done")
		end
	end
end)
