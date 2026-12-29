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
	Ui.wire(p, Ui.out)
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
	if amp <= 0.005 or Ui.settings.shakeOn == false or camera.CameraType == Enum.CameraType.Scriptable then return end
	local t = now * 11
	local n = math.noise
	camera.CFrame *= CFrame.new(n(t, 3.1) * 0.3 * amp, n(7.7, t) * 0.34 * amp, 0)
		* CFrame.Angles(n(t, 11.3) * 0.045 * amp, n(t, 23.9) * 0.035 * amp, n(31.7, t) * 0.05 * amp)
end)

---------------------------------------------------------------- BUTTONS: printed tickets on stamped tin
local function corner(o, r) return make("UICorner", { CornerRadius = typeof(r) == "UDim" and r or UDim.new(0, r) }, o) end
Ui.corner = corner
function Ui.hoverable(b)
	local grow = make("UIScale", {}, b)
	local line = make("Frame", { Name = "InkLine", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -4), Size = UDim2.new(0, 0, 0, 2), BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0 }, b)
	local over, rest = false, nil
	local function enter()
		if over or not b.Active or not b.Interactable then return end
		over, rest = true, b.Rotation
		Ui.tween(grow, 0.14, { Scale = 1.045 }, Enum.EasingStyle.Back)
		Ui.tween(b, 0.14, { Rotation = rest + (math.random() < 0.5 and -1.3 or 1.3) })
		Ui.tween(line, 0.22, { Size = UDim2.new(0.66, 0, 0, 2) })
		Ui.oneShot(Config.Sounds.tap, 0.09, 2.3, 0.2)
	end
	local function leave()
		if not over then return end
		over = false
		Ui.tween(grow, 0.12, { Scale = 1 })
		Ui.tween(b, 0.12, { Rotation = rest })
		Ui.tween(line, 0.14, { Size = UDim2.new(0, 0, 0, 2) })
	end
	b.MouseEnter:Connect(enter)
	b.MouseLeave:Connect(leave)
	b.SelectionGained:Connect(enter)
	b.SelectionLost:Connect(leave)
	b.Activated:Connect(function()
		grow.Scale = 0.9
		Ui.tween(grow, 0.22, { Scale = over and 1.045 or 1 }, Enum.EasingStyle.Back)
		local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 220, 130), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, b)
		corner(flash, 6)
		Ui.tween(flash, 0.3, { BackgroundTransparency = 1 })
		task.delay(0.32, flash.Destroy, flash)
		Ui.oneShot(Config.Sounds.tap, 0.55, 0.62, 0.35)
	end)
end
function Ui.button(props, parent, onClick)
	local p = { BackgroundColor3 = Ui.KEY, TextColor3 = Ui.BONE, FontFace = Ui.BODY, TextSize = 21, BorderSizePixel = 0, AutoButtonColor = true, Text = "" }
	for k, v in props do p[k] = v end
	local b = make("TextButton", p, parent)
	corner(b, 6)
	if b.AutoButtonColor and b.BackgroundTransparency < 1 then
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.5, Color3.fromRGB(228, 222, 214)), ColorSequenceKeypoint.new(1, Color3.fromRGB(176, 166, 156)) }) }, b)
		local inner = make("Frame", { Name = "Print", Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundTransparency = 1 }, b)
		corner(inner, 4)
		make("UIStroke", { Color = Ui.GOLD, Transparency = 0.45, Thickness = 1 }, inner)
		Ui.hoverable(b)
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
function Ui.toast(title, words)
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
	Ui.text({ Size = UDim2.fromOffset(80, 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = -90, FontFace = Ui.TITLE, TextSize = 20, TextColor3 = Color3.fromRGB(150, 36, 32), TextStrokeTransparency = 1, Text = string.format("No. %02d", toastN % 100) }, stub)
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
