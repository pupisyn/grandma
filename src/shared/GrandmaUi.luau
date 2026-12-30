-- Shared by all of Grandma's screens: the colours, fonts, buttons, windows and simple sounds
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))

local Ui = {
	state = { area = "lobby", inMatch = false, hunted = false, spectating = false, stamina = 1, tired = false, crouching = false, shake = 0 },
	settings = { sens = 1, bob = true, flashes = true, shakeOn = true, volMaster = 1, volMusic = 0.8, volVoices = 1, volEffects = 1 },
	profile = nil, -- your Buttons, stats and unlocks, once they've loaded
	TITLE = Font.new(Config.TitleFont), BODY = Font.new(Config.BodyFont),
	BONE = Color3.fromRGB(236, 224, 198), GOLD = Color3.fromRGB(201, 164, 92), BLOOD = Color3.fromRGB(196, 40, 42),
	INK = Color3.fromRGB(14, 11, 13), PAPER = Color3.fromRGB(226, 212, 176), BROWN = Color3.fromRGB(60, 34, 26), PANEL = Color3.fromRGB(32, 26, 28), KEY = Color3.fromRGB(66, 55, 52),
}
local me = Players.LocalPlayer
-- the title screen: when you join the village. Not in a match's own server, and not when you come back from one
local function wantsTitle()
	if workspace:GetAttribute("GrandmaNoRide") or workspace:GetAttribute("GrandmaNoTitle") then return false end
	local ok, data = pcall(function() return game:GetService("TeleportService"):GetLocalPlayerTeleportData() end)
	return not (ok and type(data) == "table" and (data.count or data.back))
end
Ui.state.title = wantsTitle() or nil
local playerGui = me:WaitForChild("PlayerGui")

function Ui.tween(o, secs, props, style)
	local t = TweenService:Create(o, TweenInfo.new(secs, style or Enum.EasingStyle.Sine, Enum.EasingDirection.Out), props)
	t:Play()
	return t
end
function Ui.make(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local make = Ui.make

Ui.gui = make("ScreenGui", { Name = "GrandmaGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 5, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
Ui.safe = make("Frame", { Name = "Safe", Size = UDim2.new(1, 0, 1, -58), Position = UDim2.fromOffset(0, 58), BackgroundTransparency = 1, ZIndex = 5 }, Ui.gui)
Ui.scale = make("UIScale", {}, Ui.safe)
local function rescale()
	local view = workspace.CurrentCamera.ViewportSize
	local s = math.clamp(math.min(view.X / 1300, view.Y / 760), 0.55, 1.25)
	Ui.scale.Scale = s
	Ui.safe.Size = UDim2.new(1 / s, 0, 1 / s, -58 / s)
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
rescale()

function Ui.text(props, parent)
	local p = { BackgroundTransparency = 1, TextColor3 = Ui.BONE, FontFace = Ui.BODY, TextSize = 20, Text = "", TextStrokeColor3 = Ui.INK, TextStrokeTransparency = 0.6 }
	for k, v in props do p[k] = v end
	return make("TextLabel", p, parent)
end
---------------------------------------------------------------- SOUND MIX
-- music, voices, effects and ambience each have a fader, all into a master fader into the speakers.
-- Ui.out IS the effects fader, so anything wired to Ui.out follows the "Sound effects" slider.
Ui.audio = make("Folder", { Name = "GrandmaAudio" }, SoundService)
local device = make("AudioDeviceOutput", {}, Ui.audio)
function Ui.wire(from, to) return make("Wire", { SourceInstance = from, TargetInstance = to }, to) end
-- some of the library's recordings are very quiet: this turns them up on the way (how much is in Config.Boost)
function Ui.wireLoud(from, to, id)
	local gain = Config.Boost[id] or 1
	while gain > 1.01 do
		local f = make("AudioFader", { Name = "Louder", Volume = math.min(3, gain) }, from)
		Ui.wire(from, f)
		from = f
		gain /= 3
	end
	return Ui.wire(from, to)
end
Ui.bus = { master = make("AudioFader", { Name = "Master" }, Ui.audio) }
Ui.wire(Ui.bus.master, device)
for _, name in { "music", "voices", "effects", "ambience" } do
	Ui.bus[name] = make("AudioFader", { Name = name }, Ui.audio)
	Ui.wire(Ui.bus[name], Ui.bus.master)
end
Ui.out = Ui.bus.effects
function Ui.applyVolumes()
	local s, b = Ui.settings, Ui.bus
	b.master.Volume = math.clamp(s.volMaster or 1, 0, 1)
	b.music.Volume = math.clamp(s.volMusic or 0.8, 0, 1)
	b.voices.Volume = math.clamp(s.volVoices or 1, 0, 1)
	b.effects.Volume = math.clamp(s.volEffects or 1, 0, 1)
	b.ambience.Volume = b.effects.Volume
end
Ui.applyVolumes()
-- 3D sounds in the world are heard by a listener on the camera. Ours goes through the effects slider,
-- so the engine's own one is unplugged.
task.spawn(function()
	local ears
	while true do
		local camera = workspace.CurrentCamera
		if not ears or ears.Parent ~= camera then
			if ears then ears:Destroy() end
			ears = make("AudioListener", { Name = "GrandmaEars" }, camera)
			Ui.wire(ears, Ui.bus.effects)
		end
		for _, root in { camera, SoundService, me.Character } do
			for _, d in root:GetDescendants() do
				if d:IsA("Wire") and d.SourceInstance and d.SourceInstance:IsA("AudioListener") and d.TargetInstance and d.TargetInstance:IsA("AudioDeviceOutput") then d:Destroy() end
			end
		end
		task.wait(3)
	end
end)
function Ui.oneShot(id, volume, speed, secs)
	local p = make("AudioPlayer", { Asset = Config.asset(id), Volume = volume or 1, PlaybackSpeed = speed or 1 }, Ui.audio)
	if secs then p.PlaybackRegion = NumberRange.new(0, secs) end
	Ui.wireLoud(p, Ui.out, id)
	p:Play()
	task.delay(secs and secs + 1 or 9, function() p:Destroy() end)
end

---------------------------------------------------------------- CAMERA SHAKE
-- power 0.2 is a nudge, 1 is big. Smooth noise, never more than a couple of degrees.
local shakes = {}
function Ui.shake(power, secs)
	if Ui.settings.shakeOn == false or not power or power <= 0 then return end
	table.insert(shakes, { p = math.min(power, 1.3), t = os.clock(), d = math.max(0.15, secs or 0.5) })
	if #shakes > 12 then table.remove(shakes, 1) end
end
RunService:BindToRenderStep("GrandmaShake", Enum.RenderPriority.Camera.Value + 2, function()
	local now, amp = os.clock(), 0
	for i = #shakes, 1, -1 do
		local s = shakes[i]
		local left = 1 - (now - s.t) / s.d
		if left <= 0 then table.remove(shakes, i) else amp = math.max(amp, s.p * left * math.min(1, (now - s.t) * 14 + 0.3)) end
	end
	local camera = workspace.CurrentCamera
	Ui.wobble = nil -- (the films, and the case show, add this to their own cameras)
	if amp <= 0.005 or Ui.settings.shakeOn == false then return end
	local t = now * 11
	local n = math.noise
	Ui.wobble = CFrame.new(n(t, 3.1) * 0.3 * amp, n(7.7, t) * 0.34 * amp, 0)
		* CFrame.Angles(n(t, 11.3) * 0.045 * amp, n(t, 23.9) * 0.035 * amp, n(31.7, t) * 0.05 * amp)
	if camera.CameraType ~= Enum.CameraType.Scriptable then camera.CFrame *= Ui.wobble end
end)

---------------------------------------------------------------- BUTTONS (the money): an old brass coat button, sewn on with red thread
local function corner(o, r) return make("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r) }, o) end
Ui.corner = corner
local ROUND = UDim.new(1, 0)
-- Ui.coin(size, parent, { any properties, Colour = , Thread = })
function Ui.coin(size, parent, props)
	props = props or {}
	local colour, thread = props.Colour or Color3.fromRGB(226, 182, 92), props.Thread or Color3.fromRGB(206, 44, 46)
	local dark = colour:Lerp(Color3.fromRGB(40, 18, 14), 0.72)
	local c = make("Frame", { Name = "Coin", Size = UDim2.fromOffset(size, size), BackgroundColor3 = colour, BorderSizePixel = 0 }, nil)
	for k, v in props do if k ~= "Colour" and k ~= "Thread" then c[k] = v end end
	corner(c, ROUND)
	make("UIGradient", { Rotation = 60, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(236, 226, 214)), ColorSequenceKeypoint.new(1, Color3.fromRGB(150, 128, 116)) }) }, c)
	make("UIStroke", { Color = dark, Thickness = math.max(1, size * 0.055) }, c)
	local function disc(parent, s, x, y, col, z)
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + x, 0.5 + y), Size = UDim2.fromScale(s, s), BackgroundColor3 = col, BorderSizePixel = 0, ZIndex = z or 1 }, parent)
		corner(f, ROUND)
		return f
	end
	local dish = disc(c, 0.7, 0, 0, colour:Lerp(Color3.fromRGB(96, 52, 26), 0.28))
	make("UIGradient", { Rotation = 60, Color = ColorSequence.new(Color3.fromRGB(176, 160, 150), Color3.fromRGB(255, 255, 255)) }, dish)
	for _, x in { -1, 1 } do for _, y in { -1, 1 } do disc(c, 0.15, x * 0.12, y * 0.12, dark, 2) end end
	for _, r in { 45, -45 } do
		local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.38, 0.085), Rotation = r, BackgroundColor3 = thread, BorderSizePixel = 0, ZIndex = 3 }, c)
		corner(f, ROUND)
	end
	c.Parent = parent
	return c
end
function Ui.commas(n)
	local s = tostring(math.floor(n + 0.5))
	while true do local new, k = s:gsub("^(-?%d+)(%d%d%d)", "%1,%2") s = new if k == 0 then return s end end
end
-- a price or a purse: a coat button and a number. set(n, true) counts up to it
function Ui.money(parent, props, size)
	size = size or 24
	local row = make("Frame", { Name = "Money", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, size * 1.3), AutomaticSize = Enum.AutomaticSize.X }, nil)
	for k, v in props or {} do row[k] = v end
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, size * 0.32) }, row)
	local coin = Ui.coin(size, row, { LayoutOrder = 1 })
	local label = Ui.text({ Name = "Number", LayoutOrder = 2, Size = UDim2.fromOffset(0, size * 1.3), AutomaticSize = Enum.AutomaticSize.X, FontFace = Ui.TITLE, TextSize = size * 1.12, TextColor3 = Ui.GOLD, Text = "0" }, row)
	row.Parent = parent
	local m = { frame = row, coin = coin, label = label, value = 0 }
	local turn = 0
	function m.set(n, slowly)
		turn += 1
		local mine, from = turn, m.value
		m.value = n
		if not slowly or from == n then label.Text = Ui.commas(n) return end
		task.spawn(function()
			local t0 = os.clock()
			Ui.tween(coin, 0.5, { Rotation = coin.Rotation + (n > from and 360 or -180) }, Enum.EasingStyle.Back)
			while mine == turn do
				local u = math.min(1, (os.clock() - t0) / 0.7)
				label.Text = Ui.commas(from + (n - from) * (1 - (1 - u) ^ 3))
				if u >= 1 then return end
				task.wait()
			end
		end)
	end
	return m
end

---------------------------------------------------------------- BUTTONS: squares of quilt, sewn down with thread. The ones that matter have real buttons on
-- the thread goes in and out of the cloth. One frame has the stitches along the top and bottom, another has the ones down the sides
local function stitches(n) local k = {} for i = 0, n * 2 do k[i + 1] = NumberSequenceKeypoint.new(i / (n * 2), i % 2 == 0 and 1 or 0) end return NumberSequence.new(k) end
function Ui.stitch(parent, size, position, radius, colour, tall)
	local out = {}
	for i, n in { 9, math.clamp(math.floor(tall / 17 + 0.5), 1, 9) } do
		local f = make("Frame", { Name = "Print", Size = size, Position = position, BackgroundTransparency = 1 }, parent)
		corner(f, radius)
		local s = make("UIStroke", { Name = "Thread", Color = colour or Ui.GOLD, Thickness = 1.7 }, f)
		out[i] = { g = make("UIGradient", { Rotation = i == 1 and 0 or 90, Transparency = stitches(n) }, s), by = i == 1 and Vector2.new(1 / n, 0) or Vector2.new(0, 1 / n) }
	end
	return out
end
-- makes anything clickable feel alive. o = { shade, lip, stitch, knobs }
function Ui.hoverable(b, o)
	o = o or {}
	local grow = make("UIScale", {}, b)
	local over, rest, running = false, nil, {}
	local function enter()
		if over or not b.Active or not b.Interactable then return end
		over, rest = true, b.Rotation
		Ui.tween(grow, 0.14, { Scale = o.grow or 1.045 }, Enum.EasingStyle.Back)
		if not o.steady then Ui.tween(b, 0.14, { Rotation = rest + (math.random() < 0.5 and -1.2 or 1.2) }) end
		for i, s in o.stitch or {} do -- the thread runs through and through
			s.g.Offset = Vector2.zero
			running[i] = TweenService:Create(s.g, TweenInfo.new(0.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Offset = s.by })
			running[i]:Play()
		end
		for i, k in o.knobs or {} do Ui.tween(k, 0.35, { Rotation = i == 1 and -90 or 90 }, Enum.EasingStyle.Back) end
		Ui.oneShot(Config.Sounds.tap, 0.09, 2.3, 0.2)
	end
	local function leave()
		if not over then return end
		over = false
		Ui.tween(grow, 0.12, { Scale = 1 })
		if not o.steady then Ui.tween(b, 0.12, { Rotation = rest }) end
		for i, s in o.stitch or {} do if running[i] then running[i]:Cancel() running[i] = nil end s.g.Offset = Vector2.zero end
		for _, k in o.knobs or {} do Ui.tween(k, 0.35, { Rotation = 0 }, Enum.EasingStyle.Back) end
	end
	b.MouseEnter:Connect(enter)
	b.MouseLeave:Connect(leave)
	b.SelectionGained:Connect(enter)
	b.SelectionLost:Connect(leave)
	-- it's a real button: it goes down, then it comes up again
	b.MouseButton1Down:Connect(function() if o.shade then Ui.tween(o.shade, 0.06, { Offset = Vector2.new(0, o.lip) }) end Ui.tween(grow, 0.06, { Scale = 0.96 }) end)
	b.MouseButton1Up:Connect(function() if o.shade then Ui.tween(o.shade, 0.16, { Offset = Vector2.zero }, Enum.EasingStyle.Back) end end)
	b.Activated:Connect(function()
		if o.shade then o.shade.Offset = Vector2.new(0, o.lip) Ui.tween(o.shade, 0.2, { Offset = Vector2.zero }, Enum.EasingStyle.Back) end
		grow.Scale = 0.94
		Ui.tween(grow, 0.24, { Scale = over and (o.grow or 1.045) or 1 }, Enum.EasingStyle.Back)
		Ui.oneShot(Config.Sounds.tap, 0.55, 0.62, 0.35)
	end)
end
-- props can also have Look = "big" (with sewing buttons on), "plain" (no stitches: cards and swatches) or nil
function Ui.button(props, parent, onClick)
	local p, look = { BackgroundColor3 = Ui.KEY, TextColor3 = Ui.BONE, FontFace = Ui.BODY, TextSize = 21, BorderSizePixel = 0, AutoButtonColor = true, Text = "" }, props.Look
	for k, v in props do if k ~= "Look" then p[k] = v end end
	local b = make("TextButton", p, parent)
	local tall = math.max(22, b.Size.Y.Offset)
	corner(b, math.clamp(tall * 0.2, 6, 11))
	if b.AutoButtonColor and b.BackgroundTransparency < 1 then
		b.AutoButtonColor = false
		local o = { lip = math.clamp(5.5 / tall, 0.05, 0.16) }
		local K, grey = ColorSequenceKeypoint.new, function(n, m) return Color3.fromRGB(n, m or n, m or n) end
		o.shade = make("UIGradient", { Name = "Shade", Rotation = 90, Color = ColorSequence.new({ K(0, grey(255)), K(0.45, grey(238, 232)), K(1 - o.lip - 0.01, grey(206, 196)), K(1 - o.lip, grey(110, 92)), K(1, grey(92, 78)) }) }, b)
		make("UIStroke", { Name = "Edge", ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = Color3.fromRGB(20, 11, 12), Thickness = 2 }, b)
		if look ~= "plain" and tall >= 26 then
			o.stitch = Ui.stitch(b, UDim2.new(1, -11, 1 - o.lip, -10), UDim2.fromOffset(5, 5), math.clamp(tall * 0.14, 4, 8), props.TextColor3 == Ui.INK and Color3.fromRGB(110, 70, 34) or Color3.fromRGB(226, 194, 130), tall)
		end
		if look == "big" then
			local s = math.clamp(tall * 0.4, 16, 30)
			o.knobs = {}
			for i, x in { 0, 1 } do o.knobs[i] = Ui.coin(s, b, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(x, x == 0 and s * 0.98 or -s * 0.98, 0.5 - o.lip / 2, 0), Colour = Color3.fromRGB(232, 218, 190) }) end
		end
		Ui.hoverable(b, o)
	end
	if onClick then b.Activated:Connect(onClick) end
	return b
end

---------------------------------------------------------------- WINDOWS: a folder slapped down on the table
local openWindows = {}
local free = make("TextButton", { Name = "MouseFree", Modal = true, Size = UDim2.fromOffset(1, 1), BackgroundTransparency = 1, Text = "", Visible = false }, Ui.gui) -- lets the mouse move in first person
function Ui.anyOpen() return next(openWindows) ~= nil end
function Ui.freeMouse(key, on)
	openWindows[key] = on and true or nil
	free.Visible = Ui.anyOpen()
end
function Ui.window(name, width, height, title)
	local w = {}
	local HOME = UDim2.fromScale(0.5, 0.49)
	w.frame = make("Frame", { Name = name, Size = UDim2.fromOffset(width, height), AnchorPoint = Vector2.new(0.5, 0.5), Position = HOME, BackgroundColor3 = Color3.fromRGB(58, 30, 28), BorderSizePixel = 0, Visible = false, ZIndex = 12, Active = true }, Ui.safe)
	corner(w.frame, 10)
	make("UIStroke", { Color = Color3.fromRGB(22, 12, 10), Thickness = 4 }, w.frame)
	local tab = make("Frame", { Name = "Tab", Size = UDim2.fromOffset(210, 34), Position = UDim2.fromOffset(28, -26), BackgroundColor3 = Color3.fromRGB(58, 30, 28), BorderSizePixel = 0, ZIndex = 0 }, w.frame)
	corner(tab, 10)
	Ui.text({ Size = UDim2.new(1, 0, 0, 26), TextSize = 15, TextColor3 = Ui.GOLD, Text = "ST MORWEN'S HALL" }, tab)
	local sheet = make("Frame", { Name = "Sheet", Size = UDim2.new(1, -18, 1, -18), Position = UDim2.fromOffset(9, 9), BackgroundColor3 = Ui.PANEL, BorderSizePixel = 0 }, w.frame)
	corner(sheet, 6)
	make("UIGradient", { Rotation = 62, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(168, 156, 150)) }, sheet)
	make("UIStroke", { Color = Ui.GOLD, Transparency = 0.25, Thickness = 1.5 }, sheet)
	for _, c in { Vector2.new(0, 0), Vector2.new(1, 0), Vector2.new(0, 1), Vector2.new(1, 1) } do -- brass corners
		local brass = make("Frame", { Size = UDim2.fromOffset(34, 34), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(c.X, c.X == 0 and 6 or -6, c.Y, c.Y == 0 and 6 or -6), Rotation = 45, BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0 }, w.frame)
		make("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(110, 90, 60)) }, brass)
		make("Frame", { Size = UDim2.fromOffset(6, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Ui.BROWN, BorderSizePixel = 0 }, brass)
	end
	w.pop = make("UIScale", {}, w.frame)
	w.title = Ui.text({ Name = "Title", Size = UDim2.new(1, -140, 0, 46), Position = UDim2.fromOffset(70, 14), FontFace = Ui.TITLE, TextSize = 36, TextColor3 = Ui.GOLD, Text = title or "" }, w.frame)
	local rule = make("Frame", { Size = UDim2.new(0.6, 0, 0, 2), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 60), BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0 }, w.frame)
	make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, rule)
	w.body = make("Frame", { Name = "Body", Size = UDim2.new(1, -48, 1, -94), Position = UDim2.fromOffset(24, 72), BackgroundTransparency = 1 }, w.frame)
	function w.show()
		-- never bigger than the screen
		local view = Ui.safe.AbsoluteSize / Ui.scale.Scale
		local fit = math.min(1, view.X / (width + 30), view.Y / (height + 70))
		w.frame.Visible = true
		w.pop.Scale, w.frame.Rotation, w.frame.Position = fit * 1.14, -3.5, HOME - UDim2.fromOffset(0, 40)
		Ui.tween(w.pop, 0.2, { Scale = fit }, Enum.EasingStyle.Quad)
		Ui.tween(w.frame, 0.24, { Rotation = 0, Position = HOME }, Enum.EasingStyle.Back)
		Ui.oneShot(Config.Sounds.tap, 0.6, 0.5, 0.4)
		Ui.freeMouse(w, true)
		if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService:Select(w.frame) end
	end
	function w.hide(quiet)
		if not w.frame.Visible then return end
		w.frame.Visible = false
		Ui.freeMouse(w, false)
		GuiService.SelectedObject = nil
		if w.onClose and not quiet then w.onClose() end
	end
	w.close = Ui.button({ Name = "Close", Size = UDim2.fromOffset(42, 42), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 16), BackgroundColor3 = Ui.BLOOD, Text = "X", TextSize = 22 }, w.frame, function() w.hide() end)
	return w
end

---------------------------------------------------------------- TICKET STUBS (little pop-ups on the right)
local toasts = make("Frame", { Name = "Toasts", Size = UDim2.fromOffset(340, 320), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.52, 0), BackgroundTransparency = 1, ZIndex = 14 }, Ui.safe)
make("UIListLayout", { Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Right, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, toasts)
local toastN = 0
-- colour: for something special (a rare drop). If it's about money, there's a button on the stub
function Ui.toast(title, words, colour)
	toastN += 1
	local holder = make("Frame", { Size = UDim2.fromOffset(340, 88), BackgroundTransparency = 1, LayoutOrder = toastN }, toasts)
	local card = make("Frame", { Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(380, 0), BackgroundTransparency = 1 }, holder)
	local function half(x, w)
		local f = make("Frame", { Size = UDim2.new(0, w, 1, 0), Position = UDim2.fromOffset(x, 0), BackgroundColor3 = Ui.PAPER, BorderSizePixel = 0 }, card)
		corner(f, 8)
		make("UIGradient", { Rotation = 75, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(206, 190, 158)) }, f)
		return f
	end
	local stub, main = half(0, 62), half(64, 276)
	for _, y in { 0, 1 } do -- the bites out of the ticket
		local bite = make("Frame", { Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 63, y, 0), BackgroundColor3 = Ui.INK, BorderSizePixel = 0, ZIndex = 3 }, card)
		corner(bite, UDim.new(1, 0))
	end
	for i = 0, 7 do make("Frame", { Size = UDim2.fromOffset(2, 6), Position = UDim2.fromOffset(62, 10 + i * 9), BackgroundColor3 = Ui.BROWN, BorderSizePixel = 0, ZIndex = 2 }, card) end
	if colour then stub.BackgroundColor3 = colour end
	if (words or ""):find("%d Buttons") then
		local coin = Ui.coin(40, stub, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Rotation = -200 })
		Ui.tween(coin, 0.9, { Rotation = 0 }, Enum.EasingStyle.Back)
	else
		Ui.text({ Size = UDim2.fromOffset(80, 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = -90, FontFace = Ui.TITLE, TextSize = 20, TextColor3 = colour and Ui.INK or Color3.fromRGB(150, 36, 32), TextStrokeTransparency = 1, Text = string.format("No. %02d", toastN % 100) }, stub)
	end
	Ui.text({ Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(12, 6), FontFace = Ui.TITLE, TextSize = 24, TextColor3 = Color3.fromRGB(138, 30, 28), TextStrokeTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = title }, main)
	Ui.text({ Size = UDim2.new(1, -20, 0, 48), Position = UDim2.fromOffset(12, 36), TextSize = 16, TextColor3 = Ui.BROWN, TextStrokeTransparency = 1, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = words or "" }, main)
	Ui.tween(card, 0.4, { Position = UDim2.new() }, Enum.EasingStyle.Back)
	Ui.oneShot(Config.Sounds.tap, 0.25, 1.4, 0.3)
	task.delay(4.5, function() -- tear off the stub, then the rest slides away
		Ui.oneShot(Config.Sounds.rip, 0.25, 1.3, 0.5)
		Ui.tween(stub, 0.45, { Position = UDim2.fromOffset(-24, 46), Rotation = -24 }, Enum.EasingStyle.Quad)
		task.wait(0.3)
		Ui.tween(card, 0.35, { Position = UDim2.fromOffset(400, 0) }, Enum.EasingStyle.Quad)
		task.wait(0.4)
		holder:Destroy()
	end)
end

return Ui
