-- HIDING: the closet heartbeat, played when she watched you get in. Press on each beat, as the two marks meet.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local body = RS:WaitForChild("GrandmaBody")
local me = Players.LocalPlayer
local make = Ui.make

local panel = make("Frame", { Name = "Heartbeat", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 20 }, Ui.gui)
local hit = make("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.6, Text = "", AutoButtonColor = false, Modal = true, ZIndex = 20 }, panel)
local bar = make("Frame", { Size = UDim2.fromOffset(560, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.7), BackgroundColor3 = Ui.BONE, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 21 }, panel)
local heart = make("Frame", { Size = UDim2.fromOffset(64, 64), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.7), BackgroundColor3 = Ui.BLOOD, BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 22 }, panel)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, heart)
make("UIStroke", { Color = Ui.BONE, Thickness = 3 }, heart)
local words = Ui.text({ Size = UDim2.fromOffset(700, 40), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.7, -80), TextSize = 26, ZIndex = 22 }, panel)
local lives = Ui.text({ Size = UDim2.fromOffset(700, 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.7, 66), TextSize = 22, TextColor3 = Ui.GOLD, ZIndex = 22 }, panel)
local thump = make("AudioPlayer", { Asset = Config.asset(Config.Sounds.heartbeat), Volume = 1.4, PlaybackRegion = NumberRange.new(0, 0.7) }, Ui.audio)
Ui.wire(thump, Ui.out)

local game_
local function marks(beat)
	local list = {}
	for _, side in { -1, 1 } do
		table.insert(list, { side = side, f = make("Frame", { Size = UDim2.fromOffset(10, 46), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Ui.BONE, BorderSizePixel = 0, Visible = false, ZIndex = 23 }, panel) })
	end
	return { at = beat, list = list }
end
local function finish(safe)
	local g = game_
	if not g then return end
	game_, Ui.state.heartbeat = nil, nil
	for _, b in g.beats do for _, m in b.list do m.f:Destroy() end end
	if safe == nil then panel.Visible = false return end
	words.Text = safe and "...she's gone past." or "SHE HEARD YOU."
	lives.Text = ""
	task.delay(1.2, function() if not game_ then panel.Visible = false end end)
end
local function press()
	local g = game_
	if not g then return end
	local now = workspace:GetServerTimeNow()
	body:FireServer("beat", now)
	for _, b in g.beats do
		if not b.done and math.abs(now - g.start - b.at) <= g.window + 0.03 then
			b.done = true
			for _, m in b.list do m.f.Visible = false end
			heart.Size = UDim2.fromOffset(86, 86)
			return
		end
	end
	g.misses += 1
	heart.BackgroundColor3 = Color3.new(1, 1, 1)
end
body.OnClientEvent:Connect(function(kind, a, beats, window, allowed)
	if kind == "closetEnd" then finish(a) return end
	if kind ~= "closet" then return end
	finish()
	game_ = { start = a, window = window, allowed = allowed, misses = 0, beats = {} }
	for _, t in beats do table.insert(game_.beats, marks(t)) end
	panel.Visible, Ui.state.heartbeat = true, true
	words.Text = "She saw you. Keep your heart quiet: press on each beat."
end)
hit.MouseButton1Down:Connect(press)
UserInputService.InputBegan:Connect(function(input)
	local k = input.KeyCode
	if k == Enum.KeyCode.Space or k == Enum.KeyCode.E or k == Enum.KeyCode.ButtonA then press() end
end)

RunService.RenderStepped:Connect(function(dt)
	heart.Size = heart.Size:Lerp(UDim2.fromOffset(64, 64), math.min(1, dt * 8))
	heart.BackgroundColor3 = heart.BackgroundColor3:Lerp(Ui.BLOOD, math.min(1, dt * 6))
	local g = game_
	if not g then return end
	local now = workspace:GetServerTimeNow() - g.start
	local missed = g.misses
	for _, b in g.beats do
		local left = b.at - now
		if not b.done and left < -g.window then missed += 1 end
		for _, m in b.list do
			m.f.Visible = not b.done and left < 1.4 and left > -g.window
			m.f.Position = UDim2.new(0.5, m.side * math.clamp(left / 1.4, -0.2, 1) * 280, 0.7, 0)
		end
		if not b.thumped and left <= 0 then b.thumped = true thump.TimePosition = 0 thump:Play() end
	end
	lives.Text = string.rep("♥ ", math.max(0, g.allowed + 1 - missed))
end)
