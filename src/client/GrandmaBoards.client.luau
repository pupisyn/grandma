-- BINGO: the big screen in the hall, Grandma calling the numbers, and the look of your own card
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local me = Players.LocalPlayer
local playerGui = me:WaitForChild("PlayerGui")
local map = workspace:WaitForChild("GrandmaGame")
local make, text, tween = Ui.make, Ui.text, Ui.tween
local CREAM, RED, GOLD = Color3.fromRGB(240, 230, 200), Color3.fromRGB(176, 30, 30), Color3.fromRGB(255, 200, 80)
local CALLS = { "Kelly's eye", "One little duck", "Cup of tea", "Knock at the door", "Man alive", "Half a dozen", "Lucky", "Garden gate", "Doctor's orders", "Mabel's den",
	"Legs eleven", "One dozen", "Unlucky for some", "Valentine's Day", "Young and keen", "Sweet sixteen", "Dancing queen", "Coming of age", "Goodbye teens", "One score",
	"Key of the door", "Two little ducks", "Thee and me", "Two dozen", "Duck and dive", "Pick and mix", "Gateway to heaven", "In a state", "Rise and shine", "Dirty Gertie", "Get up and run", "Buckle my shoe" }
local ONES = { "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen" }
local TENS = { [2] = "twenty", [3] = "thirty", [4] = "forty", [5] = "fifty", [6] = "sixty", [7] = "seventy", [8] = "eighty", [9] = "ninety" }
local function inWords(n)
	if n < 20 then return ONES[n] or tostring(n) end
	return (TENS[n // 10] or "") .. (n % 10 > 0 and "-" .. ONES[n % 10] or "")
end
local function calledSet()
	local set, list = {}, {}
	for n in tostring(map:GetAttribute("BingoCalled") or ""):gmatch("%d+") do set[tonumber(n)] = true table.insert(list, tonumber(n)) end
	return set, list
end
local function round(o, r) Ui.corner(o, r or UDim.new(1, 0)) return o end

---------------------------------------------------------------- THE BIG SCREEN
local screen -- the parts of it
local function build(part)
	local old = playerGui:FindFirstChild("GrandmaBingoScreen")
	if old then old:Destroy() end
	local sg = make("SurfaceGui", { Name = "GrandmaBingoScreen", Adornee = part, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(1020, 390), LightInfluence = 0, Brightness = 1.3, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
	local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(30, 12, 14), BorderSizePixel = 0 }, sg)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(130, 100, 100)) }, back)
	local bulbs = {}
	local function bulb(x, y) table.insert(bulbs, round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(13, 13), BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 4 }, back))) end
	for x = 14, 1006, 31 do bulb(x, 12) end
	for y = 43, 347, 31 do bulb(1008, y) end
	for x = 1006, 14, -31 do bulb(x, 378) end
	for y = 347, 43, -31 do bulb(12, y) end
	text({ Size = UDim2.fromOffset(360, 36), Position = UDim2.fromOffset(30, 24), FontFace = Ui.TITLE, TextSize = 34, TextColor3 = GOLD, Text = "EYES DOWN", ZIndex = 3 }, back)
	local ball = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(210, 192), Size = UDim2.fromOffset(250, 250), BackgroundColor3 = RED, BorderSizePixel = 0, ZIndex = 2 }, back))
	make("UIGradient", { Rotation = 55, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.45, Color3.fromRGB(215, 215, 215)), ColorSequenceKeypoint.new(1, Color3.fromRGB(90, 80, 80)) }) }, ball)
	local pop = make("UIScale", {}, ball)
	local face = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.7, 0.7), BackgroundColor3 = CREAM, BorderSizePixel = 0, ZIndex = 3 }, ball))
	local number = text({ Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), FontFace = Ui.TITLE, TextScaled = true, TextColor3 = Color3.fromRGB(50, 20, 16), TextStrokeTransparency = 1, ZIndex = 4 }, face)
	make("UITextSizeConstraint", { MaxTextSize = 120 }, number)
	local rhyme = text({ Size = UDim2.fromOffset(370, 46), Position = UDim2.fromOffset(25, 322), FontFace = Ui.TITLE, TextScaled = true, TextColor3 = CREAM, ZIndex = 3 }, back)
	make("UITextSizeConstraint", { MaxTextSize = 38 }, rhyme)
	local cells = {}
	for i = 1, 32 do
		local c = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(440 + (i - 1) % 8 * 74, 76 + (i - 1) // 8 * 80), Size = UDim2.fromOffset(66, 66), BackgroundColor3 = Color3.fromRGB(62, 34, 34), BorderSizePixel = 0, ZIndex = 2 }, back))
		local s = make("UIStroke", { Color = Color3.fromRGB(130, 90, 70), Thickness = 2 }, c)
		local n = text({ Size = UDim2.fromScale(1, 1), FontFace = Ui.TITLE, TextSize = 34, TextColor3 = Color3.fromRGB(170, 140, 120), TextStrokeTransparency = 1, Text = tostring(i), ZIndex = 3 }, c)
		cells[i] = { frame = c, label = n, stroke = s, pop = make("UIScale", {}, c), lit = false }
	end
	screen = { part = part, sg = sg, ball = ball, pop = pop, number = number, rhyme = rhyme, cells = cells, bulbs = bulbs, shown = nil, last = nil }
end
local function refresh()
	if not screen then return end
	local now = map:GetAttribute("BingoNow")
	local set, list = calledSet()
	local latest = list[#list]
	for i, c in screen.cells do
		local lit = set[i] == true
		if lit ~= c.lit or (lit and latest == i ~= c.latest) then
			local fresh = lit and not c.lit
			c.lit, c.latest = lit, latest == i
			c.frame.BackgroundColor3 = lit and (latest == i and RED or GOLD) or Color3.fromRGB(62, 34, 34)
			c.label.TextColor3 = lit and (latest == i and CREAM or Color3.fromRGB(50, 20, 16)) or Color3.fromRGB(170, 140, 120)
			c.stroke.Color = lit and CREAM or Color3.fromRGB(130, 90, 70)
			if fresh then c.pop.Scale = 1.7 tween(c.pop, 0.45, { Scale = 1 }, Enum.EasingStyle.Back) end
		end
	end
	local shown = tostring(now or "")
	if shown == screen.shown then return end
	screen.shown = shown
	local n = tonumber(shown)
	screen.number.Text = shown == "" and "BINGO" or shown
	screen.rhyme.Text = n and CALLS[n] or (shown == "" and "Tonight at seven" or "")
	screen.ball.Position, screen.ball.Rotation = UDim2.fromOffset(210, -150), -400
	tween(screen.ball, 0.7, { Position = UDim2.fromOffset(210, 192), Rotation = 0 }, Enum.EasingStyle.Bounce)
	screen.pop.Scale = 0.6
	tween(screen.pop, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
end
map:GetAttributeChangedSignal("BingoNow"):Connect(refresh)
map:GetAttributeChangedSignal("BingoCalled"):Connect(refresh)
task.spawn(function()
	local beat = 0
	while true do
		task.wait(0.18)
		local props = map:FindFirstChild("Hall") and map.Hall:FindFirstChild("Props")
		local part = props and props:FindFirstChild("BingoScreen")
		if part and (not screen or screen.part ~= part or not screen.sg.Parent) then build(part) refresh() end
		if screen and (workspace.CurrentCamera.CFrame.Position - screen.part.Position).Magnitude < 150 then
			beat += 1
			-- no power, no screen. Except now and then, when it wakes up by itself
			local dead = map:GetAttribute("Dark_house") == true
			if dead and not screen.awake and math.random() < 0.004 then
				screen.awake = beat + math.random(5, 9)
				screen.number.Text, screen.rhyme.Text = "32", "Buckle my shoe"
				Ui.oneShot(Config.Sounds.static, 0.25, 0.8, 1.2)
			elseif screen.awake and (beat > screen.awake or not dead) then
				screen.awake, screen.shown = nil, nil
				refresh()
			end
			local lit = not dead or screen.awake ~= nil
			screen.sg.Brightness, screen.sg.LightInfluence = lit and 1.3 or 0.5, lit and 0 or 1
			for i, b in screen.bulbs do b.BackgroundTransparency = lit and (i + beat) % 4 == 0 and 0 or (lit and 0.65 or 0.9) end
		end
	end
end)

---------------------------------------------------------------- YOUR OWN CARD (the card itself is in GrandmaTasks)
local mine = {} -- numbers called in this game
local function dress()
	local card = Ui.safe:FindFirstChild("Bingo")
	local t0 = os.clock()
	while not card and os.clock() - t0 < 30 do task.wait(0.3) card = Ui.safe:FindFirstChild("Bingo") end
	if not card then return end
	card.BackgroundColor3 = CREAM
	make("UIGradient", { Rotation = 80, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(214, 194, 156)) }, card)
	local edge = card:FindFirstChildOfClass("UIStroke")
	if edge then edge.Color, edge.Thickness = Color3.fromRGB(110, 26, 24), 6 end
	local corner = card:FindFirstChildOfClass("UICorner")
	if corner then corner.CornerRadius = UDim.new(0, 14) end
	local head = round(make("Frame", { Size = UDim2.new(1, -16, 0, 68), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = RED, BorderSizePixel = 0, ZIndex = 0 }, card), UDim.new(0, 10))
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 110, 110)) }, head)
	for _, d in card:GetChildren() do
		if d:IsA("TextLabel") then
			if d.Name == "Call" then d.TextColor3, d.Position = CREAM, UDim2.fromOffset(10, 45) else d.TextColor3 = CREAM end
		end
	end
	local grid = card:WaitForChild("Grid")
	local function cell(b)
		if not b:IsA("TextButton") then return end
		b.FontFace = Ui.TITLE
		b.TextSize = 48
		local c = b:FindFirstChildOfClass("UICorner")
		if c then c.CornerRadius = UDim.new(0, 16) end
		make("UIStroke", { Name = "Lit", Color = Color3.fromRGB(110, 70, 50), Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	end
	grid.ChildAdded:Connect(cell)
	for _, b in grid:GetChildren() do cell(b) end
	RunService.RenderStepped:Connect(function()
		if not card.Visible then return end
		local pulse = 0.5 + 0.5 * math.sin(os.clock() * 7)
		for _, b in grid:GetChildren() do
			local lit = b:IsA("TextButton") and b:FindFirstChild("Lit")
			if lit then
				local on = mine[tonumber(b.Text)] and not b:FindFirstChildOfClass("CanvasGroup") -- called, not dabbed yet
				lit.Color = on and Color3.fromRGB(255, 176, 30) or Color3.fromRGB(110, 70, 50)
				lit.Thickness = on and 4 + pulse * 3 or 2
				b.BackgroundColor3 = on and Color3.fromRGB(255, 232, 150):Lerp(Color3.fromRGB(255, 208, 90), pulse) or Color3.fromRGB(250, 243, 222)
			end
		end
	end)
end
task.spawn(dress)

RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind, a, b)
	if kind == "bingo" then
		table.clear(mine)
	elseif kind == "call" and tonumber(a) then
		local n = tonumber(a)
		mine[n] = true
		Ui.oneShot(Config.Sounds.bell, 0.25, 1.3, 1)
		task.delay(0.45, function()
			if Ui.speak then Ui.speak("Grandma (tannoy)", (b or CALLS[n] or "Number") .. ". " .. inWords(n):gsub("^%l", string.upper) .. "!") end
		end)
	end
end)
