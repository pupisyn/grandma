-- THE TITLE SCREEN: first a warning about flashing lights, then Grandma's parlour. She's in her chair with her back to you. Mostly.
-- Shown when you join the village (GrandmaUi decides: state.title). The room is ReplicatedStorage.GrandmaTitleSet; only you can see your copy.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local state = Ui.state
if not state.title then return end
local me = Players.LocalPlayer
local make, text, button, tween = Ui.make, Ui.text, Ui.button, Ui.tween
local action = RS:WaitForChild("GrandmaAction")
local rgb = Color3.fromRGB

local gui = make("ScreenGui", { Name = "GrandmaTitle", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 50, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))
local black = make("Frame", { Name = "Black", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 40 }, gui)
local page = make("Frame", { Name = "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 45 }, gui)
local scale = make("UIScale", {}, page)
local function rescale() local v = workspace.CurrentCamera.ViewportSize local s = math.clamp(math.min(v.X / 1300, v.Y / 760), 0.5, 1.3) scale.Scale = s page.Size = UDim2.fromScale(1 / s, 1 / s) end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)
rescale()
Ui.freeMouse("title", true)
task.spawn(function() -- your body waits in the village
	while state.title do
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		if root then root.Anchored = true end
		task.wait(0.3)
	end
end)
local function save(key, value) -- (your saved settings can arrive after you've clicked)
	Ui.settings[key] = value
	task.spawn(function()
		local t = os.clock()
		while not Ui.profile and os.clock() - t < 20 do task.wait(0.2) end
		Ui.settings[key] = value
		if Ui.applyVolumes then Ui.applyVolumes() end
		action:FireServer("set", key, value)
	end)
end

---------------------------------------------------------------- 1. THE WARNING
do
	local w = make("CanvasGroup", { Name = "Warning", Size = UDim2.fromOffset(820, 520), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, GroupTransparency = 1 }, page)
	text({ Size = UDim2.new(1, 0, 0, 64), Position = UDim2.fromOffset(0, 24), FontFace = Ui.TITLE, TextSize = 50, TextColor3 = Ui.GOLD, Text = "Before you come in" }, w)
	make("Frame", { Size = UDim2.fromOffset(420, 2), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 98), BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0 }, w)
	text({ Size = UDim2.new(1, -60, 0, 130), Position = UDim2.fromOffset(30, 118), TextSize = 24, TextWrapped = true, TextStrokeTransparency = 1, Text = "WARNING: this game has flashing lights, lightning and lamps that flicker. They can set off seizures in people with photosensitive epilepsy." }, w)
	text({ Size = UDim2.new(1, -60, 0, 96), Position = UDim2.fromOffset(30, 250), TextSize = 21, TextWrapped = true, TextStrokeTransparency = 1, TextColor3 = rgb(196, 184, 160), Text = "If that could be you or someone watching, turn the flashes off below. If you ever feel dizzy or unwell, stop playing. There are loud noises and sudden scares too." }, w)
	local picked
	local a = button({ Name = "Flashes", Size = UDim2.fromOffset(330, 62), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(0.5, -14, 0, 372), BackgroundColor3 = rgb(110, 30, 32), FontFace = Ui.TITLE, TextSize = 34, Text = "I'll be fine" }, w, function() picked = picked or "on" end)
	button({ Name = "NoFlashes", Size = UDim2.fromOffset(330, 62), Position = UDim2.new(0.5, 14, 0, 372), BackgroundColor3 = rgb(50, 66, 60), FontFace = Ui.TITLE, TextSize = 34, Text = "Turn flashes off" }, w, function() picked = picked or "off" end)
	text({ Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 452), TextSize = 17, TextStrokeTransparency = 1, TextColor3 = rgb(150, 138, 120), Text = "You can change this any time in Settings.   Best with headphones." }, w)
	tween(w, 1, { GroupTransparency = 0 })
	if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = a end
	while not picked do task.wait() end
	if picked == "off" then save("flashes", false) end
	tween(w, 0.6, { GroupTransparency = 1 })
	task.wait(0.7)
	w:Destroy()
end

---------------------------------------------------------------- 2. HER PARLOUR
local Film = require(RS:WaitForChild("GrandmaFilm"))
local room = Film.parlour()
local set, base = room.set, Film.PARLOUR
pcall(function() ContentProvider:PreloadAsync({ set }) end)
local camera = workspace.CurrentCamera
state.mood, state.moodArea = "title", "house"
if Ui.setMood then Ui.setMood(true) end
if Ui.fadeTo then Ui.fadeTo("Music", "title", 3) end
local function loop(id, volume, speed)
	local p = make("AudioPlayer", { Asset = Config.asset(id), Looping = true, Volume = 0, PlaybackSpeed = speed or 1 }, gui)
	Ui.wire(p, Ui.bus.ambience) p:Play() tween(p, 3, { Volume = volume })
	return p
end
local sounds = { loop(Config.Sounds.fire, 0.5), loop(Config.Sounds.windowRain, 0.35) }
local lightning = set:FindFirstChild("Storm") and set.Storm:FindFirstChild("Lightning")
local eyes = {}
for _, m in set:GetDescendants() do if m.Name == "Pupil" and m:IsA("GuiObject") then table.insert(eyes, m) end end
local stare = 0 -- the camera's nerve
local start = os.clock()
local A = CFrame.Angles
local running = true
local steps = {}
RunService:BindToRenderStep("GrandmaTitle", Enum.RenderPriority.Camera.Value + 5, function()
	if not running then return end
	local t = os.clock() - start
	-- the camera drifts, and leans the way your mouse goes
	local v = camera.ViewportSize
	local m = UserInputService:GetMouseLocation()
	local mx, my = math.clamp(m.X / math.max(v.X, 1) - 0.5, -0.5, 0.5), math.clamp(m.Y / math.max(v.Y, 1) - 0.5, -0.5, 0.5)
	local narrow = v.X < v.Y and 4 or 0
	local eye = base + Vector3.new(-3.4 + math.sin(t * 0.21) * 0.7 + mx * 1.1, 5.6 + math.sin(t * 0.33) * 0.16 - my * 0.7, 9.2 + math.cos(t * 0.17) * 0.5 - stare * 3 + narrow)
	local at = base + Vector3.new(1.4 + mx * 0.8 - (narrow > 0 and 1.6 or 0), 4.2 - my * 0.5, -6)
	at = at:Lerp(base + Vector3.new(0, 5.2, -3), stare * 0.6)
	camera.CameraType = Enum.CameraType.Scriptable
	camera.FieldOfView = 58 - stare * 12
	camera.CFrame = CFrame.lookAt(eye, at) * A(0, 0, math.sin(t * 0.5) * 0.004)
	for _, p in eyes do p.Position = UDim2.fromScale(0.5 + mx * 0.5, 0.5 + my * 0.36) end
end)
local function storm(power)
	if not lightning then return end
	if Ui.settings.flashes ~= false then
		lightning.Brightness = power
		tween(lightning, 0.5, { Brightness = 0 })
		task.delay(0.55, function() if lightning.Parent then lightning.Brightness = power * 1.5 tween(lightning, 1.1, { Brightness = 0 }) end end)
	end
	task.delay(math.random(6, 16) / 10, function() if running then Ui.oneShot(Config.Sounds.thunder, 0.5) end end)
end
local looking = false
local function goLook(quick) -- she turns round
	if looking then return end
	looking = true
	local a, b = make("NumberValue", { Value = room.rock }, gui), make("NumberValue", {}, gui)
	a.Changed:Connect(function(x) room.rock = x end) b.Changed:Connect(function(x) room.look = x stare = x * (quick and 1 or 0.45) end)
	tween(a, quick and 0.5 or 2, { Value = 0 }) -- the rocking stops first
	task.wait(quick and 0.4 or 2.6)
	Ui.oneShot(Config.Sounds.creak, 0.5, 0.7, 2.4)
	tween(b, quick and 1.1 or 3.4, { Value = 1 })
	task.wait(quick and 1 or 3.2)
	storm(9)
	if quick then return end
	task.wait(1.9)
	b.Value = 0 -- and then she never moved at all
	Ui.oneShot(Config.Sounds.tap, 0.4, 0.5, 0.3)
	task.wait(1.4)
	tween(a, 3, { Value = 1 })
	task.wait(3)
	a:Destroy() b:Destroy()
	looking = false
end
task.spawn(function()
	task.wait(9)
	while running do
		if math.random() < 0.6 then goLook() else storm(7) end
		task.wait(math.random(9, 17))
	end
end)

---------------------------------------------------------------- 3. THE WORDS AND THE BUTTONS
local shade = make("Frame", { Name = "Shade", Size = UDim2.fromScale(0.62, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 }, gui)
make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.12), NumberSequenceKeypoint.new(0.6, 0.6), NumberSequenceKeypoint.new(1, 1) }) }, shade)
page.ZIndex = 5
local box = make("Frame", { Name = "Title", Size = UDim2.fromOffset(620, 640), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 64, 0.5, 0), BackgroundTransparency = 1 }, page)
local letters = {}
for row, line in { { "GRANDMA'S", 74, 0, Ui.BONE }, { "BEEN", 50, 80, rgb(206, 190, 156) }, { "WEIRD", 122, 116, Ui.BLOOD }, { "LATELY", 74, 232, Ui.BONE } } do
	local holder = make("Frame", { Size = UDim2.new(1, 0, 0, line[2] * 1.1), Position = UDim2.fromOffset(0, line[3]), BackgroundTransparency = 1 }, box)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, row == 3 and 5 or 2) }, holder)
	for i, ch in line[1]:split("") do
		local cell = make("Frame", { AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 1, LayoutOrder = i }, holder)
		local l = text({ AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.new(0, 0, 1, 0), FontFace = Ui.TITLE, TextSize = line[2], TextColor3 = line[4], Text = ch, TextTransparency = 1, TextStrokeTransparency = 1 }, cell)
		table.insert(letters, { l = l, row = row, i = i, colour = line[4] })
	end
end
local tag = text({ Size = UDim2.fromOffset(560, 30), Position = UDim2.fromOffset(4, 326), TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = rgb(196, 176, 136), TextTransparency = 1, TextStrokeTransparency = 1, Text = "Bingo every Friday. Children eat free." }, box)
local buttons = make("CanvasGroup", { Name = "Buttons", Size = UDim2.fromOffset(420, 260), Position = UDim2.fromOffset(-10, 376), BackgroundTransparency = 1, GroupTransparency = 1 }, box)
local panel -- the little settings page
local chosen
local play = button({ Name = "Play", Size = UDim2.fromOffset(370, 74), Position = UDim2.fromOffset(12, 10), BackgroundColor3 = rgb(132, 30, 32), FontFace = Ui.TITLE, TextSize = 36, Text = "Catch the last bus" }, buttons, function() chosen = true end)
button({ Name = "Settings", Size = UDim2.fromOffset(250, 54), Position = UDim2.fromOffset(12, 100), BackgroundColor3 = rgb(60, 40, 36), FontFace = Ui.TITLE, TextSize = 26, Text = "Sound and lights" }, buttons, function() panel.Visible = not panel.Visible end)
-- a bingo ball rolls along under the title and stops on tonight's number
local ball = make("Frame", { Name = "Ball", Size = UDim2.fromOffset(64, 64), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(-160, 214), BackgroundColor3 = rgb(238, 228, 202), BorderSizePixel = 0 }, box)
Ui.corner(ball, UDim.new(1, 0)) make("UIStroke", { Color = Ui.BLOOD, Thickness = 6 }, ball) make("UIGradient", { Rotation = 60, Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(176, 160, 130)) }, ball)
local ballText = text({ Size = UDim2.fromScale(1, 1), FontFace = Ui.TITLE, TextSize = 32, TextColor3 = rgb(40, 20, 18), TextStrokeTransparency = 1, Text = "31" }, ball)

panel = make("Frame", { Name = "Panel", Size = UDim2.fromOffset(470, 330), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -60, 0.5, 0), BackgroundColor3 = Ui.PANEL, BorderSizePixel = 0, Visible = false }, page)
Ui.corner(panel, 10) make("UIStroke", { Color = Ui.GOLD, Thickness = 2, Transparency = 0.3 }, panel)
text({ Size = UDim2.new(1, 0, 0, 50), Position = UDim2.fromOffset(0, 12), FontFace = Ui.TITLE, TextSize = 32, TextColor3 = Ui.GOLD, Text = "Sound and lights" }, panel)
for i, q in { { "volMaster", "Volume" }, { "volMusic", "Music" }, { "volVoices", "Voices" } } do
	local y = 26 + i * 48
	text({ Size = UDim2.fromOffset(150, 40), Position = UDim2.fromOffset(28, y), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 21, Text = q[2] }, panel)
	local v = text({ Size = UDim2.fromOffset(80, 40), Position = UDim2.fromOffset(278, y), TextSize = 21, TextColor3 = Ui.GOLD }, panel)
	local function show() v.Text = math.floor((Ui.settings[q[1]] or 1) * 100 + 0.5) .. "%" end show()
	for _, d in { -1, 1 } do button({ Name = q[1] .. d, Size = UDim2.fromOffset(44, 40), Position = UDim2.fromOffset(d < 0 and 226 or 366, y), Text = d < 0 and "-" or "+", TextSize = 26 }, panel, function() save(q[1], math.clamp(math.floor(((Ui.settings[q[1]] or 1) + d * 0.1) * 10 + 0.5) / 10, 0, 1)) if Ui.applyVolumes then Ui.applyVolumes() end show() end) end
end
for i, q in { { "flashes", "Flashing lights" }, { "shakeOn", "Camera shake" } } do
	local y = 170 + i * 48
	text({ Size = UDim2.fromOffset(200, 40), Position = UDim2.fromOffset(28, y), TextXAlignment = Enum.TextXAlignment.Left, TextSize = 21, Text = q[2] }, panel)
	local b
	b = button({ Name = q[1], Size = UDim2.fromOffset(184, 40), Position = UDim2.fromOffset(226, y), Text = "" }, panel, function() save(q[1], Ui.settings[q[1]] == false) b.Text = Ui.settings[q[1]] == false and "Off" or "On" end)
	b.Text = Ui.settings[q[1]] == false and "Off" or "On"
	table.insert(steps, RunService.Heartbeat:Connect(function() b.Text = Ui.settings[q[1]] == false and "Off" or "On" end))
end

-- curtain up
task.wait(0.4)
tween(black, 2.4, { BackgroundTransparency = 1 })
task.wait(1.2)
for _, c in letters do
	task.delay(({ 0, 0.75, 1.1, 1.75 })[c.row] + c.i * 0.055, function() tween(c.l, 0.5, { TextTransparency = 0, TextStrokeTransparency = 0.55 }) end)
end
task.delay(2.2, function()
	tween(ball, 1.5, { Position = UDim2.fromOffset(446, 192), Rotation = 720 }, Enum.EasingStyle.Quad)
	Ui.oneShot(Config.Sounds.dial, 0.4, 0.7, 1.3)
	task.wait(1.5)
	Ui.oneShot(Config.Sounds.clink, 0.4)
	while running do task.wait(math.random(30, 70) / 10) for _ = 1, 9 do ballText.Text = tostring(math.random(1, 31)) task.wait(0.05) end ballText.Text = math.random() < 0.3 and "32" or "31" end
end)
task.delay(3, function() tween(tag, 1, { TextTransparency = 0 }) tween(buttons, 1, { GroupTransparency = 0 }) if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then GuiService.SelectedObject = play end end)
task.spawn(function() -- WEIRD won't sit still
	while running do
		task.wait(math.random(12, 40) / 10)
		local c = letters[math.random(1, #letters)]
		if c.row == 3 or math.random() < 0.3 then
			local r = math.random(-14, 14)
			tween(c.l, 0.09, { Rotation = r, Position = UDim2.fromOffset(0, math.random(-9, 9)) })
			task.wait(math.random(3, 9) / 10)
			tween(c.l, 0.5, { Rotation = 0, Position = UDim2.new() }, Enum.EasingStyle.Bounce)
		end
	end
end)

while not chosen do task.wait() end

---------------------------------------------------------------- 4. IN YOU GO
panel.Visible = false
buttons.Interactable = false
for _, c in letters do tween(c.l, 0.7, { TextTransparency = 1, TextStrokeTransparency = 1 }) end
tween(buttons, 0.5, { GroupTransparency = 1 }) tween(tag, 0.4, { TextTransparency = 1 }) tween(shade, 0.9, { BackgroundTransparency = 1 }) tween(ball, 0.6, { Position = UDim2.fromOffset(446, 900) }, Enum.EasingStyle.Quad)
looking = false
goLook(true)
task.wait(0.5)
Ui.oneShot(Config.Sounds.stinger, 0.5)
room.dim = 0
task.wait(0.12)
black.BackgroundTransparency = 0
page.Visible = false
task.wait(1)
running = false
RunService:UnbindFromRenderStep("GrandmaTitle")
for _, c in steps do c:Disconnect() end
for _, s in sounds do tween(s, 1, { Volume = 0 }) end
room.destroy()
state.mood, state.moodArea = nil, nil
if Ui.setMood then Ui.setMood(true) end
if Ui.fadeTo then Ui.fadeTo("Music", "lobby", 3) end
-- the village: down past the clock tower and in behind you
camera.FieldOfView = 70
camera.CameraType = Enum.CameraType.Scriptable
local a, b, c = CFrame.lookAt(Vector3.new(436, 50, 4), Vector3.new(400, 34, -62)), CFrame.lookAt(Vector3.new(420, 26, 30), Vector3.new(400, 14, -34)), nil
camera.CFrame = a
tween(black, 1.2, { BackgroundTransparency = 1 })
local from = os.clock()
local secs = 4.4
local skip = false
local press = UserInputService.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch or i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.ButtonA then skip = true end end)
while os.clock() - from < secs and not skip and me:GetAttribute("InMatch") == nil do
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	c = root and root.CFrame * CFrame.new(0, 4, 11) * A(math.rad(-10), 0, 0) or b
	local x = (os.clock() - from) / secs
	x = x * x * (3 - 2 * x)
	camera.CFrame = a:Lerp(b, x):Lerp(b:Lerp(c, x), x)
	RunService.RenderStepped:Wait()
end
press:Disconnect()
state.title = nil
Ui.freeMouse("title", false)
GuiService.SelectedObject = nil
if me:GetAttribute("InMatch") == nil and not state.cine then camera.CameraType = Enum.CameraType.Custom end
local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
if root then root.Anchored = false end
gui:Destroy()
if Ui.card then Ui.card("ST MORWEN", "Grandma's Been Weird Lately", "Get on a bus to begin.  Shift to run, C to crouch.", 5) end
