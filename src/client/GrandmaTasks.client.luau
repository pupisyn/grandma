-- MINIGAMES AND BINGO. This is the "bench": the close-up camera, the pointer, grabbing and dragging.
-- What happens in each game is in ReplicatedStorage.GrandmaMinigames, and the server decides if an answer is right.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local PromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local games = require(RS:WaitForChild("GrandmaMinigames"))
local SETS = RS:WaitForChild("GrandmaSets")
local taskRemote = RS:WaitForChild("GrandmaTask")
local remote = RS:WaitForChild("GrandmaEvent")
local action = RS:WaitForChild("GrandmaAction")
local me = Players.LocalPlayer
local make, text, button, tween, state = Ui.make, Ui.text, Ui.button, Ui.tween, Ui.state
local GOLD, BLOOD, INK, PAPER, BROWN, BONE = Ui.GOLD, Ui.BLOOD, Ui.INK, Ui.PAPER, Ui.BROWN, Ui.BONE
local function click() Ui.oneShot(Config.Sounds.tap, 0.35, 1.5) end

local ORIGIN = CFrame.new(0, 200, 0) -- the sets are built in the sky right above you (any further and the lights take a second to catch up)
local V = Vector3.new

---------------------------------------------------------------- WHAT'S ON THE SCREEN
local layer = make("Frame", { Name = "Bench", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 3 }, Ui.gui)
local bars = {}
for i, y in { 0, 1 } do bars[i] = make("Frame", { Name = "Bar", Size = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, layer) end
local dark = make("Frame", { Name = "Dark", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, BackgroundTransparency = 1 }, layer)
local words = make("Frame", { Name = "BenchWords", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 9 }, Ui.safe)
local title = text({ Name = "Title", Size = UDim2.fromOffset(620, 50), Position = UDim2.fromOffset(34, 6), FontFace = Ui.TITLE, TextSize = 44, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left }, words)
local hint = text({ Name = "Hint", Size = UDim2.fromOffset(470, 60), Position = UDim2.fromOffset(36, 56), TextSize = 20, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, words)
local caption = text({ Name = "Caption", Size = UDim2.fromOffset(700, 34), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -58), TextSize = 25, TextColor3 = PAPER }, words)
local leave = button({ Name = "Leave", Size = UDim2.fromOffset(190, 46), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -30, 1, -24), BackgroundColor3 = INK, BackgroundTransparency = 0.2, TextSize = 20 }, words)
make("UIStroke", { Color = GOLD, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, leave)
local clockBack = make("Frame", { Name = "Clock", Size = UDim2.fromOffset(560, 12), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 22), BackgroundColor3 = INK, BorderSizePixel = 0, Visible = false }, words)
make("UIStroke", { Color = GOLD }, clockBack)
local clockFill = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLOOD, BorderSizePixel = 0 }, clockBack)
-- the pointer: a ring that tightens when you grab something
local ring = make("Frame", { Name = "Pointer", Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = GOLD, BackgroundTransparency = 1, Visible = false, ZIndex = 40 }, Ui.gui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
local ringLine = make("UIStroke", { Color = BONE, Thickness = 3 }, ring)
local dot = make("Frame", { Size = UDim2.fromOffset(5, 5), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = BONE, BorderSizePixel = 0 }, ring)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)

---------------------------------------------------------------- THE BENCH
local bench -- the minigame being played, or nil
local pointer, pressing, stick = Vector2.zero, false, Vector2.zero
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Include
local depth = Lighting:FindFirstChildOfClass("DepthOfFieldEffect")

local function parts(o)
	if o:IsA("BasePart") then return { o } end
	local list = {}
	for _, d in o:GetDescendants() do if d:IsA("BasePart") then table.insert(list, d) end end
	return list
end

local function newBench(id, show)
	local s = { id = id, alive = true, set = SETS:WaitForChild(show.kind):Clone(), lamp = 1, flashes = Ui.settings.flashes, grabs = {}, easing = {}, bumps = {}, frame = {}, loops = {}, looks = {}, off = {}, started = os.clock(), jolt = 0, darkUntil = 0, boost = 0 }
	local set = s.set
	set:PivotTo(ORIGIN)
	set.Parent = workspace
	s.glowing = make("Highlight", { Name = "Glow", FillTransparency = 1, OutlineColor = Color3.fromRGB(255, 214, 130), OutlineTransparency = 0.1, DepthMode = Enum.HighlightDepthMode.Occluded, Enabled = false }, set)

	-- places: every game works in studs from the middle of its set
	function s.world(at) return ORIGIN * at end
	function s.home(o) return ORIGIN:ToObjectSpace(o:GetPivot()) end
	-- moving things smoothly
	function s.ease(o, goal, speed) s.easing[o] = { goal = goal, speed = speed or 12 } end
	function s.bump(o, by) if not s.bumps[o] and not s.easing[o] then s.bumps[o] = { home = s.home(o), by = by, t = 0 } end end
	function s.every(f) table.insert(s.frame, f) end
	function s.part(props)
		local p = make("Part", { Anchored = true, CanCollide = false, CanTouch = false, CanQuery = false, TopSurface = Enum.SurfaceType.Smooth, BottomSurface = Enum.SurfaceType.Smooth }, nil)
		for k, v in props do p[k] = v end
		p.Parent = set
		return p
	end
	-- hiding and fading
	function s.fade(o, amount)
		for _, p in parts(o) do
			if s.looks[p] == nil then s.looks[p] = p.Transparency end
			p.Transparency = s.looks[p] + (1 - s.looks[p]) * amount
		end
	end
	function s.show(o, on)
		s.fade(o, on and 0 or 1)
		s.off[o] = not on
		for _, d in o:GetDescendants() do if d:IsA("SurfaceGui") then d.Enabled = on end end
	end
	function s.shown(o) return not s.off[o] end
	function s.words(part, words_, colour)
		local l = part:FindFirstChildWhichIsA("SurfaceGui").Label
		l.Text = words_
		if colour then l.TextColor3 = colour end
	end
	function s.tag(part, words_, by)
		local at = s.part({ Size = V(0.1, 0.1, 0.1), Transparency = 1, Position = part.Position + by })
		local g = make("BillboardGui", { Size = UDim2.fromScale(0.8, 0.8), LightInfluence = 1 }, at)
		text({ Size = UDim2.fromScale(1, 1), TextScaled = true, Text = words_, TextStrokeTransparency = 0.3 }, g)
	end
	-- noises
	function s.sound(name, volume, speed, secs) Ui.oneShot(Config.Sounds[name], volume, speed, secs) end
	function s.loop(name)
		local p = make("AudioPlayer", { Asset = Config.asset(Config.Sounds[name]), Looping = true, Volume = 0 }, Ui.audio)
		Ui.wire(p, Ui.out)
		p:Play()
		table.insert(s.loops, p)
		return p
	end
	-- bangs and flashes
	function s.shake(amount) s.jolt = math.max(s.jolt, amount) end
	function s.dim(secs) if s.flashes then s.darkUntil = os.clock() + secs end end
	function s.surge() s.boost = s.flashes and 1 or 0.3 end
	function s.puff(name, n) set[name].ParticleEmitter:Emit(n) end
	function s.puffAt(name, at, n) set[name].CFrame = s.world(CFrame.new(at)) s.puff(name, n) end
	function s.spark(at, n) s.puffAt("Sparks", at, n) end
	function s.zap(at)
		s.spark(at, 45)
		s.sound("zap", 0.8)
		s.shake(0.6)
		local l = set:FindFirstChild("Zap")
		if l and s.flashes then
			l.CFrame = s.world(CFrame.new(at + V(0, 0, 1)))
			l.PointLight.Brightness = 7
			tween(l.PointLight, 0.45, { Brightness = 0 })
		end
	end
	-- words
	function s.caption(w) caption.Text = w end
	function s.say(w)
		local mine = {}
		s.saying = mine
		caption.Text = w
		task.delay(2.6, function() if s.saying == mine and s.alive then caption.Text = "" end end)
	end
	function s.clock(k)
		clockBack.Visible = true
		clockFill.Size = UDim2.fromScale(k, 1)
	end
	function s.send(answer) taskRemote:FireServer(id, answer) end
	function s.speak(who, w) if Ui.speak then Ui.speak(who, w) end end
	function s.hush() if Ui.hush then Ui.hush() end end

	-- a droopy cable made of little rods
	function s.cable(n, thick, colour, material)
		local c = {}
		for i = 1, n do c[i] = s.part({ Shape = Enum.PartType.Cylinder, Size = V(1, thick, thick), Color = colour, Material = material }) end
		return c
	end
	function s.drawCable(c, a, pullA, b, pullB, droop, colour)
		local p1, p2 = a + pullA - V(0, droop, 0), b + pullB - V(0, droop, 0)
		local last = a
		for i, rod in c do
			local t = i / #c
			local u = 1 - t
			local at = a * u ^ 3 + p1 * 3 * u * u * t + p2 * 3 * u * t * t + b * t ^ 3
			local d = at - last
			if d.Magnitude > 0.01 then
				rod.Size = V(d.Magnitude * 1.12 + 0.02, rod.Size.Y, rod.Size.Z)
				rod.CFrame = s.world(CFrame.lookAt((at + last) / 2, at, math.abs(d.Unit.Y) > 0.98 and V(1, 0, 0) or V(0, 1, 0)) * CFrame.Angles(0, math.pi / 2, 0))
			end
			if colour then rod.Color = colour end
			last = at
		end
	end

	-- things you can grab. o: at + normal (the flat sheet you drag along), down, move, up, hover, glow, follow, enabled
	function s.grab(what, o)
		local part = type(what) == "string" and set["Grab_" .. what] or what
		part.CanQuery = true
		o.part = part
		table.insert(s.grabs, o)
		return o
	end

	-- her shadow falls across the table when she's close
	local shade = make("Model", { Name = "Shade" }, set)
	s.shade = {}
	for _, d in { { V(0.55, 0.75, 0.25), V(0, 0, 0) }, { V(0.34, 0.42, 0.3), V(0, 0.6, 0) }, { V(0.1, 1.1, 0.1), V(0.4, 0.15, 0) }, { V(0.1, 1.1, 0.1), V(-0.42, 0.1, 0) }, { V(0.4, 0.9, 0.2), V(0, -0.7, 0) } } do
		local p = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Size = d[1], Color = Color3.new(0, 0, 0), CFrame = CFrame.new(0, 9e3, 0) }, shade)
		table.insert(s.shade, { p, d[2] })
	end
	s.nextShade = os.clock() + 1.5
	local key = set:FindFirstChild("Key")
	s.key3 = key and key:FindFirstChildOfClass("SpotLight")
	s.lights = {}
	for _, d in set:GetDescendants() do if d:IsA("Light") and d.Parent.Name ~= "Zap" then s.lights[d] = d.Brightness end end
	return s
end

---------------------------------------------------------------- THE OTHERS AT YOUR BENCH
-- their moves are played on your copy of the game, so the progress is the same, and you see their hands
local hands = {}
local lastSent, lastHand = 0, 0
local function tellOthers(ev, i, p) if bench then taskRemote:FireServer(bench.id, { ev = ev, i = i, p = p }) end end
local function handOf(userId)
	local h = hands[userId]
	if h and h.Parent then return h end
	local player = Players:GetPlayerByUserId(userId)
	h = bench.part({ Name = "FriendHand", Shape = Enum.PartType.Ball, Size = V(0.42, 0.42, 0.42), Color = player and player:GetAttribute("TeamColour") or Color3.fromRGB(215, 80, 80), Material = Enum.Material.Fabric, Transparency = 0.15 })
	local g = make("BillboardGui", { Size = UDim2.fromOffset(140, 22), StudsOffset = V(0, 0.45, 0), AlwaysOnTop = true }, h)
	text({ Size = UDim2.fromScale(1, 1), TextSize = 16, Text = player and player.DisplayName or "", TextStrokeTransparency = 0.3 }, g)
	hands[userId] = h
	return h
end
local function theirMove(userId, ev, i, p)
	local s = bench
	if not s then return end
	if p then handOf(userId).CFrame = s.world(CFrame.new(p + V(0, 0, 0.25))) end
	if ev == "key" then
		if s.key then pcall(s.key, i) end
		return
	end
	if ev == "hand" then return end
	local o = s.grabs[i]
	if not o or not p then return end
	if ev == "down" and o.down then task.spawn(o.down, o, p)
	elseif ev == "move" and o.move then task.spawn(o.move, o, p)
	elseif ev == "up" and o.up then task.spawn(o.up, o, p) end
end

---------------------------------------------------------------- POINTING AND GRABBING
task.spawn(function() game:GetService("ContentProvider"):PreloadAsync(SETS:GetChildren()) end) -- so nothing pops in half painted
local camera = workspace.CurrentCamera
local function viewOf(o) return camera:WorldToViewportPoint(o.part.Position) end
local function hit()
	local list, from = {}, {}
	for _, o in bench.grabs do
		if o.part.Parent and (not o.enabled or o.enabled()) then table.insert(list, o.part) from[o.part] = o end
	end
	rayParams.FilterDescendantsInstances = list
	local r = camera:ViewportPointToRay(pointer.X, pointer.Y)
	local found = workspace:Raycast(r.Origin, r.Direction * 60, rayParams)
	if found then return from[found.Instance] end
	-- near enough will do, for fingers
	local best, near = nil, 34 * Ui.scale.Scale
	for part, o in from do
		if part.Size.X < 4 then
			local v = viewOf(o)
			local d = (Vector2.new(v.X, v.Y) - pointer).Magnitude
			if d < near then best, near = o, d end
		end
	end
	return best
end
local function spot(o) -- where the pointer is on the sheet this thing slides along
	local r = camera:ViewportPointToRay(pointer.X, pointer.Y)
	local n = o.normal and ORIGIN:VectorToWorldSpace(o.normal.Unit) or -camera.CFrame.LookVector
	local at = o.at and ORIGIN * o.at or o.part.Position
	local across = r.Direction:Dot(n)
	if math.abs(across) < 0.01 then return ORIGIN:PointToObjectSpace(at) end
	return ORIGIN:PointToObjectSpace(r.Origin + r.Direction * ((at - r.Origin):Dot(n) / across))
end
local function press()
	if not bench or pressing or bench.closing then return end
	pressing = true
	local o = hit()
	if o then
		bench.held = o
		local p = spot(o)
		if not o.solo then tellOthers("down", table.find(bench.grabs, o), p) end
		if o.down then task.spawn(o.down, o, p) end
	end
end
local function release()
	pressing = false
	local o = bench and bench.held
	if o then
		bench.held = nil
		local p = spot(o)
		if not o.solo then tellOthers("up", table.find(bench.grabs, o), p) end
		if o.up then task.spawn(o.up, o, p) end
	end
end

---------------------------------------------------------------- EVERY FRAME
local function frame(dt)
	local s = bench
	if not s then return end
	camera = workspace.CurrentCamera
	local now = os.clock()
	local t = now - s.started
	if stick.Magnitude > 0.15 then pointer += Vector2.new(stick.X, -stick.Y) * dt * camera.ViewportSize.Y * 0.95 end
	pointer = Vector2.new(math.clamp(pointer.X, 0, camera.ViewportSize.X), math.clamp(pointer.Y, 0, camera.ViewportSize.Y))

	-- the camera leans in, breathes a little and follows your hand
	local view = camera.ViewportSize
	local lean = 1 - (1 - math.clamp(t / 0.75, 0, 1)) ^ 3
	if s.closing then lean -= math.clamp((now - s.closing) / 0.5, 0, 1) * 0.4 end
	local from, at = s.set:GetAttribute("Cam"), s.set:GetAttribute("Look")
	local mx, my = pointer.X / view.X - 0.5, pointer.Y / view.Y - 0.5
	s.mx = (s.mx or 0) + (mx - (s.mx or 0)) * math.min(1, dt * 4)
	s.my = (s.my or 0) + (my - (s.my or 0)) * math.min(1, dt * 4)
	s.jolt = math.max(0, s.jolt - dt * 1.5)
	local eye = at + (from - at) * (1.35 - lean * 0.35) + V(s.mx * 1.5 + math.noise(t * 0.4, 1) * 0.12, -s.my * 0.9 + math.noise(1, t * 0.4) * 0.12, 0)
	local j = s.jolt ^ 2 * 0.9
	camera.CameraType = Enum.CameraType.Scriptable
	camera.CFrame = ORIGIN * CFrame.lookAt(eye, at) * CFrame.Angles(math.noise(now * 17, 3) * j * 0.12, math.noise(5, now * 17) * j * 0.12, math.noise(now * 15, 9) * j * 0.1)
	local fov = math.rad(s.set:GetAttribute("Fov"))
	camera.FieldOfView = math.deg(2 * math.atan(math.tan(fov / 2) * math.max(1, 1.72 / (view.X / view.Y)))) -- narrow screens see just as much

	for i, b in bars do b.Size = UDim2.fromScale(1, 0.045 * lean) end

	for o, e in s.easing do
		local cf = s.home(o)
		local k = 1 - math.exp(-dt * e.speed)
		local new = cf:Lerp(e.goal, k)
		if (new.Position - e.goal.Position).Magnitude < 0.004 then new = e.goal s.easing[o] = nil end
		o:PivotTo(ORIGIN * new)
	end
	for o, b in s.bumps do
		b.t += dt / 0.28
		o:PivotTo(ORIGIN * (b.home + b.by * math.sin(math.min(b.t, 1) * math.pi)))
		if b.t >= 1 then s.bumps[o] = nil end
	end
	if s.held and s.held.move then
		local p = spot(s.held)
		s.held:move(p)
		if now - lastSent > 0.09 then lastSent = now tellOthers("move", table.find(s.grabs, s.held), p) end
	elseif now - lastHand > 0.12 then -- where your hand is, for the others
		lastHand = now
		local r = camera:ViewportPointToRay(pointer.X, pointer.Y)
		local n = ORIGIN:VectorToWorldSpace(Vector3.new(0, 0, 1))
		local across = r.Direction:Dot(n)
		if math.abs(across) > 0.05 then
			local p = ORIGIN:PointToObjectSpace(r.Origin + r.Direction * ((ORIGIN.Position - r.Origin):Dot(n) / across))
			if p.Magnitude < 40 then tellOthers("hand", 0, p) end
		end
	end
	for _, f in s.frame do f(dt, t) end
	for _, o in s.grabs do if o.follow and o.part.Parent then o.part.CFrame = o.follow:GetPivot() end end

	-- lights: the lamp struggles when she's near
	local fear = state.fear or 0
	s.boost = math.max(0, s.boost - dt * 1.6)
	local worry = s.flashes and fear > 0.25 and math.noise(now * 9, 2) * fear * 1.1 or 0
	local k = (now < s.darkUntil and 0.05 or s.lamp) * math.clamp(1 + worry, 0.15, 1.3) + s.boost * 1.5
	for l, b in s.lights do l.Brightness += (b * k - l.Brightness) * math.min(1, dt * 22) end
	if s.key3 then
		if fear > 0.3 and now > s.nextShade + 3.2 then s.nextShade = now + math.random(10, 35) / 10 end
		local sweep = (now - s.nextShade) / 3.2
		local lampAt = s.key3.Parent.CFrame
		for _, d in s.shade do
			local on = sweep > 0 and sweep < 1 and fear > 0.2
			d[1].CFrame = on and lampAt * CFrame.new((sweep - 0.5) * 3.6, -0.15 + math.sin(now * 5) * 0.04, -2) * CFrame.new(d[2]) or CFrame.new(0, 9e3, 0)
		end
	end

	-- what's under the pointer?
	local over = s.held or (not s.closing and hit()) or nil
	if over ~= s.over then
		if s.over and s.over.hover then s.over.hover(false) end
		s.over = over
		if over and over.hover then over.hover(true) end
	end
	local glow = over and over.glow
	if type(glow) == "function" then glow = glow() end
	s.glowing.Adornee, s.glowing.Enabled = glow, glow ~= nil
	ring.Position = UDim2.fromOffset(pointer.X, pointer.Y)
	local size = s.held and 18 or (over and 40 or 26)
	ring.Size = ring.Size:Lerp(UDim2.fromOffset(size, size), math.min(1, dt * 18))
	ring.BackgroundTransparency = s.held and 0.35 or 1
	ringLine.Color = over and GOLD or BONE
end

---------------------------------------------------------------- OPENING AND CLOSING
local wasDepth
local function shut()
	local s = bench
	if not s then return end
	bench, pressing, stick = nil, false, Vector2.zero
	s.alive = false
	RunService:UnbindFromRenderStep("GrandmaBench")
	for _, p in s.loops do p:Destroy() end
	s.set:Destroy()
	state.tasking, state.eye = false, nil
	layer.Visible, words.Visible, ring.Visible, clockBack.Visible = false, false, false, false
	UserInputService.MouseIconEnabled = true
	PromptService.Enabled = true
	GuiService.TouchControlsEnabled = true
	if s.ears then s.ears:Destroy() end
	Ui.freeMouse("bench", false)
	if depth and wasDepth then for k, v in wasDepth do depth[k] = v end end
	if not state.scaring then
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		workspace.CurrentCamera.FieldOfView = 70
	end
	if Ui.onBench then Ui.onBench(false) end
end
local function open(id, show, seed, log)
	shut()
	hands = {}
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if show.kind == "photo" and root and Ui.takePhoto then Ui.takePhoto(show, function(answer) taskRemote:FireServer(id, answer) end) return end -- (GrandmaPhotos)
	if not games[show.kind] or not root then return end
	ORIGIN = CFrame.new(root.Position.X, math.max(root.Position.Y, 0) + 170, root.Position.Z)
	state.tasking, state.eye = true, root.Position + V(0, 1.6, 0) -- the rest of the game still thinks you're standing where you are
	bench = newBench(id, show)
	bench.tell = function(k) tellOthers("key", k) end
	title.Text, hint.Text, hint.TextColor3, caption.Text = show.title, show.hint or "", BONE, ""
	local screen = workspace.CurrentCamera.ViewportSize
	local low = screen.X / screen.Y < 1.6 and 76 or 0 -- on narrow screens the words go under the notes and the clock
	title.Position, hint.Position = UDim2.fromOffset(34, 6 + low), UDim2.fromOffset(36, 56 + low)
	local input = UserInputService.PreferredInput
	leave.Text = input == Enum.PreferredInput.Touch and "STEP BACK" or (input == Enum.PreferredInput.Gamepad and "STEP BACK   [B]" or "STEP BACK   [Q]")
	pointer = workspace.CurrentCamera.ViewportSize / 2
	if input == Enum.PreferredInput.KeyboardAndMouse then pointer = UserInputService:GetMouseLocation() end
	layer.Visible, words.Visible, ring.Visible = true, true, input ~= Enum.PreferredInput.Touch
	Ui.freeMouse("bench", true)
	UserInputService.MouseIconEnabled = false
	PromptService.Enabled = false
	GuiService.TouchControlsEnabled = false
	bench.ears = make("AudioListener", {}, root) -- your ears stay where you are, so you still hear her coming
	Ui.wire(bench.ears, Ui.out)
	if depth then
		wasDepth = wasDepth or { FocusDistance = depth.FocusDistance, InFocusRadius = depth.InFocusRadius, FarIntensity = depth.FarIntensity, NearIntensity = depth.NearIntensity, Enabled = depth.Enabled }
		local far = (bench.set:GetAttribute("Cam") - bench.set:GetAttribute("Look")).Magnitude
		depth.Enabled, depth.FocusDistance, depth.InFocusRadius, depth.FarIntensity, depth.NearIntensity = true, far, 5.5, 0.35, 0.15
	end
	if Ui.onBench then Ui.onBench(true) end
	Ui.oneShot(Config.Sounds.crunch, 0.25, 0.7, 0.4)
	if seed then math.randomseed(seed) end -- everybody at the bench gets the same shuffle
	local ok, err = pcall(games[show.kind], bench, show)
	if not ok then warn("Minigame error:", show.kind, err) taskRemote:FireServer(id, "close") shut() return end
	dark.BackgroundTransparency = 0
	tween(dark, 0.55, { BackgroundTransparency = 1 })
	RunService:BindToRenderStep("GrandmaBench", Enum.RenderPriority.Camera.Value + 5, frame)
	local mine = bench
	task.spawn(function() -- catch up with what's been done already
		for _, e in log or {} do
			if bench ~= mine then return end
			theirMove(0, e[1], e[2], e[3])
			task.wait(0.03)
		end
		if hands[0] then hands[0]:Destroy() hands[0] = nil end
	end)
end
local function stepBack()
	if not bench or bench.closing then return end
	bench.send("close")
	shut()
end
leave.Activated:Connect(stepBack)

taskRemote.OnClientEvent:Connect(function(kind, a, b, c, d, e)
	if kind == "open" then open(a, b, c, d)
	elseif kind == "ev" then theirMove(a, b, c, d)
	elseif kind == "gone" then
		if hands[a] then hands[a]:Destroy() hands[a] = nil end
	elseif kind == "close" then
		local s = bench
		if a and s then -- well done: a moment to enjoy it, then back to the dark
			s.closing = os.clock()
			s.held = nil
			s.surge()
			s.lamp = 1
			Ui.oneShot(Config.Sounds.bell, 0.5, 0.8)
			hint.Text, hint.TextColor3, caption.Text = "Done!", GOLD, ""
			task.wait(0.55)
			if bench == s then shut() end
		else shut() end
	elseif kind == "wrong" and bench then
		local s = bench
		Ui.oneShot(Config.Sounds.stab, 0.7)
		hint.Text, hint.TextColor3 = s.oops or "That's not right... and it was LOUD.", BLOOD
		s.shake(0.7)
		if s.wrong then task.spawn(s.wrong) end
	end
end)
Ui.gui:GetAttributeChangedSignal("Scare"):Connect(shut)

local function at(i) return Vector2.new(i.Position.X, i.Position.Y) + GuiService:GetGuiInset() end
UserInputService.InputBegan:Connect(function(i)
	if not bench then return end
	local n = i.KeyCode.Value
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then pointer = at(i) press()
	elseif i.KeyCode == Enum.KeyCode.ButtonA or i.KeyCode == Enum.KeyCode.ButtonR2 then press()
	elseif i.KeyCode == Enum.KeyCode.Q or i.KeyCode == Enum.KeyCode.ButtonB then stepBack()
	elseif bench.key then
		local k = (n >= 48 and n <= 57 and tostring(n - 48)) or (n >= 256 and n <= 265 and tostring(n - 256)) or (i.KeyCode == Enum.KeyCode.Backspace and "C")
		if k then tellOthers("key", k) bench.key(k) end
	end
end)
UserInputService.InputChanged:Connect(function(i)
	if not bench then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then pointer = at(i)
	elseif i.KeyCode == Enum.KeyCode.Thumbstick1 then stick = Vector2.new(i.Position.X, i.Position.Y) ring.Visible = true end
end)
UserInputService.InputEnded:Connect(function(i)
	if not bench then return end
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then pointer = at(i) release()
	elseif i.KeyCode == Enum.KeyCode.ButtonA or i.KeyCode == Enum.KeyCode.ButtonR2 then release()
	elseif i.KeyCode == Enum.KeyCode.Thumbstick1 then stick = Vector2.zero end
end)

---------------------------------------------------------------- THE BINGO CARD
local LINES = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }, { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }, { 1, 5, 9 }, { 3, 5, 7 } }
local bingo = make("Frame", { Name = "Bingo", Size = UDim2.fromOffset(330, 474), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -30, 0.5, 0), BackgroundColor3 = PAPER, BorderSizePixel = 0, Visible = false, ZIndex = 8 }, Ui.safe)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, bingo)
make("UIStroke", { Color = BLOOD, Thickness = 3 }, bingo)
text({ Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 8), FontFace = Ui.TITLE, TextSize = 34, TextColor3 = BLOOD, TextStrokeTransparency = 1, Text = "YOUR CARD" }, bingo)
local lastCall = text({ Name = "Call", Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 48), TextSize = 19, TextColor3 = BROWN, TextStrokeTransparency = 1 }, bingo)
local grid = make("Frame", { Name = "Grid", Size = UDim2.fromOffset(300, 300), Position = UDim2.fromOffset(15, 82), BackgroundTransparency = 1 }, bingo)
local shout = button({ Name = "Shout", Size = UDim2.fromOffset(300, 58), Position = UDim2.fromOffset(15, 400), BackgroundColor3 = BLOOD, FontFace = Ui.TITLE, TextSize = 36, Text = "BINGO!" }, bingo, function() action:FireServer("bingo") end)
local calledNumbers, marked, card = {}, {}, nil
-- a fat ink dabber that follows your mouse
local dabber = make("Frame", { Name = "Dabber", Size = UDim2.fromOffset(46, 118), AnchorPoint = Vector2.new(0.5, 1), BackgroundTransparency = 1, Rotation = 18, Visible = false, ZIndex = 45 }, Ui.gui)
local squash = make("UIScale", {}, dabber)
for _, d in { { 46, 74, 0, 0, Color3.fromRGB(176, 30, 34), 10 }, { 38, 12, 4, 72, Color3.fromRGB(240, 232, 214), 3 }, { 30, 26, 8, 82, Color3.fromRGB(150, 20, 26), 9 }, { 8, 58, 7, 8, Color3.fromRGB(226, 96, 92), 4 } } do
	local f = make("Frame", { Size = UDim2.fromOffset(d[1], d[2]), Position = UDim2.fromOffset(d[3], d[4]), BackgroundColor3 = d[5], BorderSizePixel = 0 }, dabber)
	make("UICorner", { CornerRadius = UDim.new(0, d[6]) }, f)
end
text({ Size = UDim2.fromOffset(74, 20), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(26, 38), Rotation = -90, TextSize = 17, FontFace = Ui.TITLE, TextStrokeTransparency = 1, Text = "MABEL'S" }, dabber)
RunService.RenderStepped:Connect(function()
	local on = card ~= nil and bingo.Visible and UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	if on then
		local p, a, b = UserInputService:GetMouseLocation(), bingo.AbsolutePosition + GuiService:GetGuiInset(), bingo.AbsoluteSize
		on = p.X > a.X - 60 and p.X < a.X + b.X + 40 and p.Y > a.Y - 40 and p.Y < a.Y + b.Y + 40
		dabber.Position = UDim2.fromOffset(p.X, p.Y + 6)
	end
	if dabber.Visible ~= on then dabber.Visible = on UserInputService.MouseIconEnabled = not on and not bench end
end)
local function splat(cell)
	local ink = make("CanvasGroup", { Size = UDim2.fromScale(1.2, 1.2), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, GroupTransparency = 0.3, Rotation = math.random(0, 360), ZIndex = 3 }, cell)
	local pop = make("UIScale", { Scale = 1.7 }, ink)
	local function blob(size, x, y) make("UICorner", { CornerRadius = UDim.new(1, 0) }, make("Frame", { Size = UDim2.fromScale(size, size), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, y), BackgroundColor3 = BLOOD, BorderSizePixel = 0 }, ink)) end
	blob(0.66, 0.5, 0.5)
	for i = 1, 7 do -- drips and splashes round the edge
		local a, r = i * 0.9 + math.random() * 0.5, 0.3 + math.random() * 0.12
		blob(0.06 + math.random() * 0.14, 0.5 + math.cos(a) * r, 0.5 + math.sin(a) * r)
	end
	tween(pop, 0.16, { Scale = 1 }, Enum.EasingStyle.Back)
	squash.Scale = 0.8
	tween(squash, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)
	Ui.oneShot(Config.Sounds.plop, 0.7, 0.7)
	local rest = UDim2.new(1, -30, 0.5, 0)
	bingo.Position = rest + UDim2.fromOffset(0, 7)
	tween(bingo, 0.2, { Position = rest }, Enum.EasingStyle.Back)
end
local struck = {}
local function strike(l) -- a line right through three in a row
	if struck[l] then return end
	struck[l] = true
	local a, b = grid["Cell" .. l[1]], grid["Cell" .. l[3]]
	local from, to = Vector2.new(a.Position.X.Offset + 47, a.Position.Y.Offset + 47), Vector2.new(b.Position.X.Offset + 47, b.Position.Y.Offset + 47)
	local d = (to - from)
	local bar = make("Frame", { Name = "Line", Size = UDim2.fromOffset(0, 8), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2), Rotation = math.deg(math.atan2(d.Y, d.X)), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 5 }, grid)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	tween(bar, 0.35, { Size = UDim2.fromOffset(d.Magnitude + 70, 8) }, Enum.EasingStyle.Back)
	Ui.oneShot(Config.Sounds.bell, 0.6)
end
local function drawShout()
	local ready = false
	for _, l in LINES do if marked[l[1]] and marked[l[2]] and marked[l[3]] then ready = true end end
	shout.BackgroundTransparency, shout.TextTransparency, shout.Active = ready and 0 or 0.7, ready and 0 or 0.6, ready
end
remote.OnClientEvent:Connect(function(kind, a, b)
	if kind == "bingo" then
		card, calledNumbers, marked, struck = a, {}, {}, {}
		bingo.Visible = a ~= nil
		Ui.freeMouse("bingo", a ~= nil)
		grid:ClearAllChildren()
		lastCall.Text = "Three in a row wins!"
		drawShout()
		for i, number in a or {} do
			local cell
			cell = button({ Name = "Cell" .. i, Size = UDim2.fromOffset(94, 94), Position = UDim2.fromOffset((i - 1) % 3 * 102, math.floor((i - 1) / 3) * 102), BackgroundColor3 = Color3.fromRGB(246, 238, 216), TextColor3 = BROWN, TextSize = 42, Text = tostring(number) }, grid, function()
				if marked[i] then return end
				if not calledNumbers[number] then Ui.oneShot(Config.Sounds.tap, 0.3, 0.7) return end
				marked[i] = true
				click()
				splat(cell)
				drawShout()
				for _, l in LINES do if marked[l[1]] and marked[l[2]] and marked[l[3]] then strike(l) end end
			end)
		end
	elseif kind == "call" and card then
		calledNumbers[a] = true
		lastCall.Text = b .. ".  " .. a .. "!"
	elseif kind == "clear" or kind == "ending" then
		bingo.Visible = false
		Ui.freeMouse("bingo", false)
		shut()
	end
end)
