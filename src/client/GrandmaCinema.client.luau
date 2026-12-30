-- THE FILMS: the same one on everybody's screen, at the same moment.
-- Server.GrandmaCinema (Kit.film) says which and when. What happens in them is in ReplicatedStorage.GrandmaFilms, one function each.
-- Hold SPACE and that's your vote to skip it. More than half of you, and it stops for everybody.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Film = require(RS:WaitForChild("GrandmaFilm"))
local Films = require(RS:WaitForChild("GrandmaFilms"))
local remote = RS:WaitForChild("GrandmaCine")
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, text, tween, state = Ui.make, Ui.text, Ui.tween, Ui.state
local V, FLAT = Vector3.new, Vector3.new(1, 0, 1)

---------------------------------------------------------------- THE SCREEN
local gui = make("ScreenGui", { Name = "GrandmaCinema", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 42, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))
local black = make("Frame", { Name = "Black", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, gui)
local bars = {}
for i, y in { 0, 1 } do bars[i] = make("Frame", { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 }, gui) end
local who = text({ Size = UDim2.fromScale(0.86, 0.036), Position = UDim2.fromScale(0.07, 0.866), FontFace = Ui.TITLE, TextScaled = true, TextColor3 = Ui.GOLD, ZIndex = 4 }, gui)
make("UITextSizeConstraint", { MaxTextSize = 28 }, who)
local words = text({ Size = UDim2.fromScale(0.86, 0.068), Position = UDim2.fromScale(0.07, 0.906), TextScaled = true, TextWrapped = true, ZIndex = 4 }, gui)
make("UITextSizeConstraint", { MaxTextSize = 30 }, words)
local shout = make("TextLabel", { Name = "Word", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.82), Size = UDim2.fromScale(0.9, 0.2), BackgroundTransparency = 1, FontFace = Ui.TITLE, TextScaled = true, TextColor3 = Color3.fromRGB(232, 44, 40), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 1, TextTransparency = 1, Text = "", ZIndex = 3 }, gui)
make("UITextSizeConstraint", { MaxTextSize = 190 }, shout)

---------------------------------------------------------------- VOTING TO SKIP: Ui.skipper(parent, send) -> { votes(n, need), close() }
function Ui.skipper(parent, send)
	local s = {}
	local pill = make("TextButton", { Name = "Skip", Size = UDim2.fromOffset(238, 44), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 12), BackgroundColor3 = Color3.fromRGB(28, 20, 20), BackgroundTransparency = 0.15, AutoButtonColor = false, Text = "", BorderSizePixel = 0, ZIndex = 9 }, parent)
	Ui.corner(pill, 22)
	make("UIStroke", { Color = Ui.GOLD, Thickness = 1.5, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pill)
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Color3.fromRGB(150, 34, 32), BorderSizePixel = 0, ZIndex = 9 }, pill)
	Ui.corner(fill, 22)
	local label = text({ Size = UDim2.new(1, -60, 1, 0), Position = UDim2.fromOffset(18, 0), TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 10 }, pill)
	local count = text({ Size = UDim2.new(0, 44, 1, 0), Position = UDim2.new(1, -58, 0, 0), FontFace = Ui.TITLE, TextSize = 22, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 10 }, pill)
	local input = UserInputService.PreferredInput
	local how = input == Enum.PreferredInput.Touch and "HOLD TO SKIP" or input == Enum.PreferredInput.Gamepad and "HOLD (A) TO SKIP" or "HOLD SPACE TO SKIP"
	label.Text = how
	local held, voted, links = nil, false, {}
	local function down() if not voted and not held then held = os.clock() end end
	table.insert(links, UserInputService.InputBegan:Connect(function(i) if i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA then down() end end))
	table.insert(links, UserInputService.InputEnded:Connect(function(i) if i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA or i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then held = nil end end))
	pill.MouseButton1Down:Connect(down)
	table.insert(links, RunService.RenderStepped:Connect(function()
		local k = voted and 1 or held and math.clamp((os.clock() - held) / 0.6, 0, 1) or 0
		fill.Size, fill.Visible = UDim2.fromScale(k, 1), k > 0.1
		if k >= 1 and not voted then
			voted, held = true, nil
			label.Text = "You want to skip"
			Ui.oneShot(Config.Sounds.tap, 0.5, 0.8, 0.3)
			send()
		end
	end))
	-- (how many want to, and how many it takes. On your own there's nobody to count)
	function s.votes(n, need)
		count.Text = need > 1 and n .. "/" .. need or ""
		if n > 0 and not voted then label.Text = "Somebody wants to skip" label.TextSize = 13 end
	end
	function s.close() for _, l in links do l:Disconnect() end pill:Destroy() end
	return s
end

---------------------------------------------------------------- A FILM
local lens = make("DepthOfFieldEffect", { Name = "GrandmaLens", Enabled = false, FarIntensity = 0, NearIntensity = 0 }, Lighting)
local now -- the one that's on
local function P(x, y, z) return Place.ORIGIN + V(x, y, z) end
local function stop()
	local f = now
	if not f then return end
	now = nil
	if f.thread and f.thread ~= coroutine.running() and coroutine.status(f.thread) ~= "dead" then pcall(task.cancel, f.thread) end
	RunService:UnbindFromRenderStep("GrandmaCinema")
	for i = #f.clean, 1, -1 do local ok, err = pcall(f.clean[i]) if not ok then warn("Grandma film tidy:", err) end end
	if f.skipper then f.skipper.close() end
	if Ui.hush then Ui.hush() end
	state.talker, state.talkName, state.talkMood = nil, nil, nil
	state.cine, state.offstage, state.mood, state.moodArea, state.eye = nil, nil, nil, nil, nil
	Ui.freeMouse("film", false)
	for model in f.hidden do if model.Parent then Film.show(model, true) end end
	who.Text, words.Text, shout.TextTransparency, shout.TextStrokeTransparency = "", "", 1, 1
	lens.Enabled = false
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
	if Ui.setMood then Ui.setMood(true) end
	for _, b in bars do tween(b, 0.6, { Size = UDim2.fromScale(1, 0) }) end
	black.BackgroundTransparency = 0 -- (you're being put where you need to be)
	task.delay(0.8, function()
		if now then return end
		tween(black, 0.9, { BackgroundTransparency = 1 })
		task.wait(1)
		if not now then gui.Enabled = false end
	end)
end

local WIPE = { "At", "Talking", "Speaker", "LookAt", "LookAtPos", "Bye", "Calling", "SitStyle", "Act", "Speed", "OnCoach", "Standing", "FullTurn", "State", "Face", "Hunting", "Posed" }
local function play(id, name, starts, args, list)
	stop()
	local story = Films[name]
	if not story then remote:FireServer("done", id) return end
	local f = { id = id, name = name, args = args, list = list, clean = {}, hidden = {}, acts = {}, mark = 0, every = {}, bends = {}, P = P }
	now = f
	state.cine, state.offstage = true, true
	gui.Enabled = true
	Ui.freeMouse("film", true)
	for _, b in bars do tween(b, 0.5, { Size = UDim2.fromScale(1, b.AnchorPoint.Y == 0 and 0.115 or 0.15) }) end
	black.BackgroundTransparency = 0
	f.skipper = Ui.skipper(gui, function() remote:FireServer("skip", id) end)
	local stuff = map:FindFirstChild("MatchStuff") or workspace
	local folder = make("Folder", { Name = "GrandmaFilmStuff" }, workspace)
	f.folder = folder
	table.insert(f.clean, function() folder:Destroy() end)

	-- time: everybody's film started at the same moment on the server's clock
	function f.t() return workspace:GetServerTimeNow() - starts end
	function f.at(t) f.mark = t while f.t() < t do task.wait() end end
	function f.wait(dt) f.at(f.mark + dt) end
	function f.tidy(fn) table.insert(f.clean, fn) end
	-- the camera
	function f.cut() if black.BackgroundTransparency > 0.5 then black.BackgroundTransparency = 0.3 tween(black, 0.2, { BackgroundTransparency = 1 }) end end
	function f.shot(fn, soft)
		f.view, f.viewAt = fn, math.max(f.mark, f.t() - 0.2)
		if not soft then f.cut() end
	end
	-- the usual shot: from here, looking there, to here, looking there (building numbers), over so many seconds
	function f.dolly(secs, a, la, b, lb, fov, fov2, how)
		b, lb = b or a, lb or la
		a, la, b, lb = P(a.X, a.Y, a.Z), P(la.X, la.Y, la.Z), P(b.X, b.Y, b.Z), P(lb.X, lb.Y, lb.Z)
		f.shot(function(t)
			local u = math.clamp(t / secs, 0, 1)
			u = how == "out" and 1 - (1 - u) ^ 2 or how == "even" and u or Film.smooth(u)
			return CFrame.lookAt(a:Lerp(b, u), la:Lerp(lb, u)), fov + ((fov2 or fov) - fov) * u
		end)
	end
	function f.black(on, secs) tween(black, secs or 1, { BackgroundTransparency = on and 0 or 1 }) end
	function f.mood(name_, area) state.mood, state.moodArea = name_, area if Ui.setMood then Ui.setMood(true) end end
	-- words and noises
	local lines = 0
	function f.say(name_, what, secs, mood, model)
		lines += 1
		local mine = lines
		who.Text, words.Text, words.MaxVisibleGraphemes = name_, what, 0
		who.TextColor3 = (name_ == "The Thing" or name_ == "Grandma?") and Ui.BLOOD or Ui.GOLD
		words.TextColor3 = mood == "wrong" and Color3.fromRGB(255, 140, 128) or Ui.BONE
		local n = utf8.len(what) or #what
		tween(words, math.min((secs or 4) * 0.7, n * 0.036), { MaxVisibleGraphemes = n }, Enum.EasingStyle.Linear)
		state.talker, state.talkName, state.talkMood = model, name_, mood
		if Ui.speak and name_ ~= "" then Ui.speak(name_, what) end
		task.delay(secs or 4, function()
			if lines ~= mine or now ~= f then return end
			who.Text, words.Text = "", ""
			state.talker, state.talkName, state.talkMood = nil, nil, nil
		end)
	end
	function f.word(what, secs)
		shout.Text, shout.TextTransparency, shout.TextStrokeTransparency, shout.Size = what, 0, 0.2, UDim2.fromScale(1.3, 0.3)
		tween(shout, 0.18, { Size = UDim2.fromScale(0.9, 0.2) })
		task.delay(secs or 1.6, function() tween(shout, 0.5, { TextTransparency = 1, TextStrokeTransparency = 1 }) end)
	end
	function f.sound(name_, volume, speed, secs)
		if now ~= f then return end
		if name_ == "scream" then if Ui.scream then Ui.scream(volume or 1) end return end
		local id_ = Config.Sounds[name_]
		if id_ then Ui.oneShot(id_, volume or 0.8, speed or 1, secs) end
	end
	function f.loop(name_, volume, speed)
		local p = make("AudioPlayer", { Asset = Config.asset(Config.Sounds[name_]), Looping = true, Volume = 0, PlaybackSpeed = speed or 1 }, folder)
		Ui.wire(p, Ui.bus.effects)
		p:Play()
		tween(p, 0.8, { Volume = volume or 0.5 })
		return p
	end
	function f.quiet(p, secs) tween(p, secs or 1, { Volume = 0 }) end
	function f.flash(power, secs) -- lightning, for the picture only
		if Ui.settings.flashes == false then return end
		local cc = make("ColorCorrectionEffect", { Name = "GrandmaFlash", Brightness = 0.2 * (power or 1), Contrast = 0.25, TintColor = Color3.fromRGB(206, 220, 255) }, Lighting)
		tween(cc, secs or 0.55, { Brightness = 0, Contrast = 0, TintColor = Color3.new(1, 1, 1) })
		task.delay((secs or 0.55) + 0.1, cc.Destroy, cc)
	end
	function f.shake(power, secs) Ui.shake(power, secs or 0.6) end
	-- a lamp that's only in the film
	function f.lamp(at, look, colour, bright, range, angle)
		local p = make("Part", { Name = "FilmLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2, CFrame = look and CFrame.lookAt(at, look) or CFrame.new(at) }, folder)
		local l = make(look and "SpotLight" or "PointLight", { Color = colour or Color3.fromRGB(255, 214, 170), Brightness = bright or 1, Range = range or 16, Shadows = false }, p)
		if look then l.Angle, l.Face = angle or 60, Enum.NormalId.Front end
		return l, p
	end

	-- somebody who isn't on just now
	function f.hide(model, on)
		if not model then return end
		if on == false then f.hidden[model] = nil Film.show(model, true) else f.hidden[model] = true end
	end
	for _, p in Players:GetPlayers() do if p.Character then f.hide(p.Character) end end -- (your stand-ins do the acting)

	-- ACTORS. a.put(floor, towards)  a.go({ places }, speed, when)  a.play(animation, speed)  a.face(place)  a.pose(function(t) a.bend(joint, cframe) end)
	local function actor(model, gait)
		local a = { model = model, root = model:FindFirstChild("HumanoidRootPart"), hum = model:FindFirstChildOfClass("Humanoid"), tracks = {}, look = V(0, 0, -1) }
		if not a.root or not a.hum then model:Destroy() return nil end
		a.root.Anchored = true
		a.hum.EvaluateStateMachine = false
		a.foot = a.hum.HipHeight + a.root.Size.Y / 2
		a.at_ = a.root.Position - V(0, a.foot, 0)
		local animator = a.hum:FindFirstChildOfClass("Animator") or make("Animator", {}, a.hum)
		function a.play(name_, speed, fade)
			if a.doing == name_ then if a.track then a.track:AdjustSpeed(speed or 1) end return end
			if a.track then a.track:Stop(fade or 0.25) end
			a.doing, a.track = name_, nil
			local id_ = type(name_) == "number" and Config.asset(name_) or name_ and Config.anim(name_)
			if not id_ then return end
			if not a.tracks[name_] then
				local ok, track = pcall(animator.LoadAnimation, animator, make("Animation", { AnimationId = id_ }, folder))
				if not ok then return end
				track.Looped, track.Priority = true, Enum.AnimationPriority.Movement
				a.tracks[name_] = track
			end
			a.track = a.tracks[name_]
			a.track:Play(fade or 0.25, 1, speed or 1)
		end
		local function set() -- standing on this bit of floor
			local cf = CFrame.lookAlong(a.at_ + V(0, a.foot, 0), a.look)
			if a.viaAt then -- (GrandmaThing walks the crawling one, as long as she isn't miles away)
				model:SetAttribute("At", cf)
				if (a.root.Position - cf.Position).Magnitude > 60 then a.root.CFrame = cf end
			else a.root.CFrame = cf end
		end
		function a.put(at, to)
			a.path, a.at_ = nil, at
			local d = to and (to - at) * FLAT or a.look
			if d.Magnitude > 0.05 then a.look = d.Unit end
			a.want = a.look
			set()
		end
		function a.face(to) local d = (to - a.at_) * FLAT if d.Magnitude > 0.05 then a.want = d.Unit end end
		function a.go(points, speed, from)
			local list_, long = { a.at_ }, { 0 }
			for _, q in points do table.insert(list_, q) long[#list_] = long[#list_ - 1] + (q - list_[#list_ - 1]).Magnitude end
			a.path = { list = list_, long = long, speed = speed, t0 = from or f.mark }
			return long[#long] / speed -- how long it'll take
		end
		a.bend = Film.bender(model)
		function a.pose(fn) a.poser = fn model:SetAttribute("Posed", fn and true or nil) end
		function a.step(dt)
			local p = a.path
			if p then
				local gone, n = (f.t() - p.t0) * p.speed, #p.list
				if gone > 0 and not p.on then p.on = true gait(a, p.speed) end
				gone = math.max(0, gone)
				if gone >= p.long[n] then
					a.at_, a.path = p.list[n], nil
					gait(a, 0)
					set()
					if a.arrive then local g = a.arrive a.arrive = nil task.spawn(g, a) end
				else
					local i = 1
					while p.long[i + 1] <= gone do i += 1 end
					a.at_ = p.list[i]:Lerp(p.list[i + 1], (gone - p.long[i]) / math.max(0.001, p.long[i + 1] - p.long[i]))
					local d = (p.list[i + 1] - p.list[i]) * FLAT
					if d.Magnitude > 0.05 then a.want = d.Unit end
				end
			end
			if a.dead then return end
			local turning = a.want and a.want:Dot(a.look) < 0.9998
			if turning then
				local w = a.look:Lerp(a.want, 1 - math.exp(-dt * 9)) * FLAT
				a.look = w.Magnitude > 0.05 and w.Unit or a.want
			end
			if p or turning then set() end
			if a.more then a.more(dt) end
		end
		function a.gone() a.dead = true model:Destroy() end
		gait(a, 0)
		table.insert(f.acts, a)
		return a
	end
	-- a copy of somebody who's already in the game (and the real one waits in the wings)
	local function walks(a, speed)
		local kind = a.model:GetAttribute("Kind")
		a.model:SetAttribute("Speed", speed)
		if a.viaAt then return end
		local set = kind == "TrueForm" and { "thingIdle", "thingWalk", "thingRun", 10, 18 } or kind == "Grandma" and { "granIdle", "granWalk", "granRun", 7, 16 } or { "standIdle", "elderWalk", "elderRun", 6, 13 }
		if speed < 0.5 then a.play(set[1], 1) elseif speed < 8 then a.play(set[2], speed / set[4]) else a.play(set[3], speed / set[5]) end
	end
	function f.actor(source, keep)
		if not source then return nil end
		source.Archivable = true
		local c = source:Clone()
		if not c then return nil end
		for _, n in WIPE do c:SetAttribute(n, nil) end
		c:SetAttribute("Speed", 0)
		c:SetAttribute("NeckUp", source:GetAttribute("Kind") == "TrueForm" and 0.35 or 0)
		c:SetAttribute("NeckTilt", 0)
		for _, d in c:GetDescendants() do
			if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 d.CanCollide = false
			elseif d:IsA("ProximityPrompt") or d:IsA("AudioPlayer") or d:IsA("AudioEmitter") or d:IsA("Highlight") then d:Destroy() end
		end
		if not keep then f.hide(source) end
		c.Parent = stuff -- (so that GrandmaPeopleClient and GrandmaFaces bring them to life)
		f.tidy(function() c:Destroy() end)
		return actor(c, walks)
	end
	-- one of you, in whatever you're wearing
	local RUN, WALK, STAND = 913376220, 913402848, 507766388
	function f.kid(player, want) -- want = different clothes
		local k = Film.kid(player, folder, want)
		if not k then return nil end
		local a = actor(k.model, function(a, speed) if speed < 0.5 then a.play(STAND, 1) elseif speed > 9 then a.play(RUN, speed / 13) else a.play(WALK, speed / 7) end end)
		if not a then return nil end
		a.isKid = true
		a.more = function(dt) k.step(os.clock(), dt, a.path and a.path.speed or 0) end
		return a
	end

	RunService:BindToRenderStep("GrandmaCinema", Enum.RenderPriority.Camera.Value + 4, function(dt)
		if now ~= f then return end
		for i = #f.acts, 1, -1 do local a = f.acts[i] if a.dead or not a.model.Parent then table.remove(f.acts, i) else a.step(dt) end end
		for _, g in f.every do g(f.t(), dt) end
		for model in f.hidden do if model.Parent then Film.show(model, false) end end
		if f.view then
			local cf, fov = f.view(math.max(0, f.t() - f.viewAt))
			local camera, t = workspace.CurrentCamera, os.clock()
			camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, fov or 52
			camera.CFrame = cf * CFrame.Angles(math.noise(t * 0.5, 3) * 0.006, math.noise(4, t * 0.45) * 0.006, 0) * (Ui.wobble or CFrame.identity) -- (somebody's holding it)
			-- in focus: whoever's nearest the middle of the picture. Everything behind them goes soft
			local best, far = 0.93, nil
			for _, a in f.acts do
				local head = not a.dead and a.model:FindFirstChild("Head")
				local d = head and head.Position - camera.CFrame.Position
				local dot = d and d.Magnitude > 1 and d.Unit:Dot(camera.CFrame.LookVector) or 0
				if dot > best then best, far = dot, d.Magnitude end
			end
			f.focus = far and (f.focus and math.abs(far - f.focus) < 12 and f.focus + (far - f.focus) * math.min(1, dt * 7) or far) or f.focus or 30
			lens.Enabled, lens.FocusDistance, lens.InFocusRadius = true, f.focus, 3 + f.focus * 0.5
			lens.FarIntensity, lens.NearIntensity = far and 0.36 or 0.12, far and 0.2 or 0
		end
		local blur = Lighting:FindFirstChild("GrandmaTalkBlur")
		if blur then blur.Enabled = false end
	end)
	local bending = RunService.PreSimulation:Connect(function()
		for _, a in f.acts do if a.poser and not a.dead and a.model.Parent then a.poser(f.t()) end end
		for _, g in f.bends do g(f.t()) end
	end)
	f.tidy(function() bending:Disconnect() end)
	f.thread = task.spawn(function()
		local ok, err = pcall(function() f.at(0) story(f, args) end)
		if now ~= f then return end
		if not ok then warn("Grandma film (" .. name .. "):", err) end
		remote:FireServer("done", id)
	end)
end

remote.OnClientEvent:Connect(function(kind, id, ...)
	if kind == "play" then play(id, ...)
	elseif kind == "stop" then if now and now.id == id then stop() end
	elseif kind == "votes" then
		if now and now.id == id then now.skipper.votes(...) elseif Ui.rideVotes then Ui.rideVotes(id, ...) end
	end
end)
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind) if kind == "clear" or kind == "ending" then stop() end end)
