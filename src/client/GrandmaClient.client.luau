-- GRANDMA'S BEEN WEIRD LATELY (version 3): the main screen. Tasks, subtitles, voices, music, lights, storms and scares.
-- Moving about is in GrandmaMovement, puzzles are in GrandmaTasks, and the shop and settings are in GrandmaMenus.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local PromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")

local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local remote = RS:WaitForChild("GrandmaEvent")
local me = Players.LocalPlayer
local map = workspace:WaitForChild("GrandmaGame")
local camera = workspace.CurrentCamera
local make, text, tween, state, gui, safe, scale = Ui.make, Ui.text, Ui.tween, Ui.state, Ui.gui, Ui.safe, Ui.scale
local TITLE, BODY, BONE, GOLD, BLOOD, INK, PAPER, BROWN = Ui.TITLE, Ui.BODY, Ui.BONE, Ui.GOLD, Ui.BLOOD, Ui.INK, Ui.PAPER, Ui.BROWN
local oneShot, wire = Ui.oneShot, Ui.wire
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

---------------------------------------------------------------- THE SCREEN
-- dark edges round the screen, and a red version for danger
local function vignette(name, colour)
	local f = make("CanvasGroup", { Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 1 }, gui)
	for _, e in { { UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0), 90 }, { UDim2.fromScale(1, 0.3), UDim2.fromScale(0, 0.7), -90 }, { UDim2.fromScale(0.22, 1), UDim2.fromScale(0, 0), 0 }, { UDim2.fromScale(0.22, 1), UDim2.fromScale(0.78, 0), 180 } } do
		local s = make("Frame", { Size = e[1], Position = e[2], BackgroundColor3 = colour, BorderSizePixel = 0 }, f)
		make("UIGradient", { Rotation = e[3], Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 1) }) }, s)
	end
	return f
end
local edges = vignette("Edges", Color3.new(0, 0, 0))
local danger = vignette("Danger", rgb(120, 0, 0))
edges.GroupTransparency = 0.35

-- looking out through the wardrobe doors
local slats = make("Frame", { Name = "Slats", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 2 }, gui)
make("Frame", { Size = UDim2.fromScale(0.16, 1), BackgroundColor3 = rgb(12, 7, 5), BorderSizePixel = 0 }, slats)
make("Frame", { Size = UDim2.fromScale(0.16, 1), Position = UDim2.fromScale(0.84, 0), BackgroundColor3 = rgb(12, 7, 5), BorderSizePixel = 0 }, slats)
-- (the real wardrobe has real slats, so there are no drawn ones)

local function round(o, r) Ui.corner(o, r) return o end
local CIRCLE = UDim.new(1, 0)
local CREAM, REDINK = rgb(236, 225, 196), rgb(160, 34, 30)
local function paperShade(o, rot) make("UIGradient", { Rotation = rot or 70, Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(208, 192, 160)) }, o) end
local function ink(props, parent)
	props.TextStrokeTransparency = 1
	props.TextColor3 = props.TextColor3 or BROWN
	return text(props, parent)
end
-- a bingo ball: coloured shell, white face, a number
local function bingoBall(size, parent, colour)
	local b = round(make("Frame", { Size = UDim2.fromOffset(size, size), BackgroundColor3 = colour or REDINK, BorderSizePixel = 0 }, parent), CIRCLE)
	make("UIGradient", { Rotation = 55, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.45, rgb(215, 215, 215)), ColorSequenceKeypoint.new(1, rgb(100, 90, 90)) }) }, b)
	local face = round(make("Frame", { Name = "Face", Size = UDim2.fromScale(0.66, 0.66), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = CREAM, BorderSizePixel = 0 }, b), CIRCLE)
	local shine = round(make("Frame", { Size = UDim2.fromScale(0.2, 0.12), Position = UDim2.fromScale(0.2, 0.12), Rotation = -35, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.35, BorderSizePixel = 0, ZIndex = 3 }, b), CIRCLE)
	local n = ink({ Size = UDim2.fromScale(1, 1), FontFace = TITLE, TextSize = math.floor(size * 0.4), ZIndex = 2 }, face)
	return b, n, shine
end

-- JOBS: a page out of the caller's notepad, clipped to the corner
local jobs = make("Frame", { Name = "Jobs", Size = UDim2.fromOffset(372, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(18, 30), BackgroundColor3 = CREAM, BorderSizePixel = 0, Visible = false }, safe)
round(jobs, 4)
paperShade(jobs, 80)
make("UIStroke", { Color = rgb(70, 50, 36), Thickness = 1.5, Transparency = 0.3 }, jobs)
local jobsIn = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, jobs)
make("UIPadding", { PaddingLeft = UDim.new(0, 44), PaddingRight = UDim.new(0, 14), PaddingTop = UDim.new(0, 16), PaddingBottom = UDim.new(0, 16) }, jobsIn)
make("UIListLayout", { Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder }, jobsIn)
make("Frame", { Name = "Margin", Size = UDim2.new(0, 2, 1, 0), Position = UDim2.fromOffset(34, 0), BackgroundColor3 = REDINK, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, jobs)
for i = 0, 5 do -- punched holes down the side
	round(make("Frame", { Size = UDim2.fromOffset(9, 9), Position = UDim2.fromOffset(12, 30 + i * 22), BackgroundColor3 = rgb(40, 28, 24), BorderSizePixel = 0 }, jobs), CIRCLE)
end
local clip = round(make("Frame", { Name = "Clip", Size = UDim2.fromOffset(96, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, -1), Rotation = -2, BackgroundColor3 = rgb(196, 168, 108), BorderSizePixel = 0, ZIndex = 3 }, jobs), 6)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(120, 96, 56)) }, clip)
round(make("Frame", { Size = UDim2.fromOffset(40, 6), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = rgb(70, 54, 32), BorderSizePixel = 0 }, clip), 3)
local actLine = ink({ Name = "ActLine", Size = UDim2.new(1, 0, 0, 28), FontFace = TITLE, TextSize = 25, TextColor3 = REDINK, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 0 }, jobsIn)
local rows = {}
local function row(i)
	if rows[i] then return rows[i] end
	local f = make("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = i }, jobsIn)
	local box = round(make("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(0, 3), BackgroundTransparency = 1 }, f), 2)
	make("UIStroke", { Color = BROWN, Thickness = 1.5 }, box)
	local tick = ink({ Size = UDim2.fromOffset(30, 30), Position = UDim2.fromOffset(-5, -11), FontFace = TITLE, TextSize = 30, TextColor3 = REDINK, Text = "", Rotation = -10 }, box)
	local label = ink({ Name = "Text", Size = UDim2.new(1, -70, 0, 0), Position = UDim2.fromOffset(22, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 18, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, RichText = true }, f)
	local count = ink({ Name = "Count", Size = UDim2.fromOffset(46, 20), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), TextSize = 18, TextColor3 = REDINK, TextXAlignment = Enum.TextXAlignment.Right }, f)
	local strikes = make("Frame", { Size = UDim2.new(1, -70, 1, 0), Position = UDim2.fromOffset(22, 0), BackgroundTransparency = 1 }, f)
	local back = make("Frame", { Size = UDim2.new(1, -22, 0, 3), Position = UDim2.new(0, 22, 1, 3), BackgroundColor3 = BROWN, BackgroundTransparency = 0.8, BorderSizePixel = 0 }, f)
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = REDINK, BorderSizePixel = 0 }, back)
	rows[i] = { frame = f, label = label, count = count, fill = fill, back = back, tick = tick, strikes = strikes, words = nil, done = false }
	return rows[i]
end
local function writeIn(r)
	r.label.MaxVisibleGraphemes = 0
	r.writing = (r.writing or 0) + 1
	local n = r.writing
	task.spawn(function()
		for i = 1, 90, 2 do
			if r.writing ~= n then return end
			r.label.MaxVisibleGraphemes = i
			task.wait(0.025)
		end
		r.label.MaxVisibleGraphemes = -1
	end)
end
local function strikeOut(r) -- red pencil, a line at a time
	r.strikes:ClearAllChildren()
	task.defer(function()
		local lines = math.max(1, math.floor(r.label.TextBounds.Y / scale.Scale / 18 + 0.3))
		local wide = math.min(1, r.label.TextBounds.X / math.max(1, r.label.AbsoluteSize.X))
		for i = 1, math.min(lines, 4) do
			if not r.done then return end
			local l = make("Frame", { Size = UDim2.new(0, 0, 0, 3), Position = UDim2.fromOffset(-3, (i - 1) * 19 + 9), Rotation = math.random(-12, 12) / 10, BackgroundColor3 = REDINK, BackgroundTransparency = 0.15, BorderSizePixel = 0 }, r.strikes)
			tween(l, 0.3, { Size = UDim2.new(wide, 8, 0, 3) })
			oneShot(Config.Sounds.tap, 0.2, 1.8, 0.3)
			task.wait(0.22)
		end
	end)
end

-- subtitles
local speech = make("CanvasGroup", { Name = "Speech", Size = UDim2.new(0, 820, 0, 112), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -100), BackgroundTransparency = 1, GroupTransparency = 1 }, safe)
local speechBack = round(make("Frame", { Size = UDim2.new(1, -8, 1, -20), Position = UDim2.fromOffset(4, 16), BackgroundColor3 = INK, BackgroundTransparency = 0.18, BorderSizePixel = 0 }, speech), 10)
make("UIStroke", { Color = GOLD, Transparency = 0.5, Thickness = 1.5 }, speechBack)
local nameTag = round(make("Frame", { Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 0), BackgroundColor3 = CREAM, BorderSizePixel = 0 }, speech), 6)
make("UIPadding", { PaddingLeft = UDim.new(0, 18), PaddingRight = UDim.new(0, 18) }, nameTag)
local speaker = ink({ Name = "Speaker", Size = UDim2.fromOffset(0, 32), AutomaticSize = Enum.AutomaticSize.X, FontFace = TITLE, TextSize = 25, TextColor3 = REDINK }, nameTag)
local line = text({ Name = "Line", Size = UDim2.new(1, -80, 1, -46), Position = UDim2.fromOffset(40, 40), TextSize = 22, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top }, speech)

-- your number (a bingo ball), role and stamina, bottom left
local vitals = make("Frame", { Name = "Vitals", Size = UDim2.fromOffset(340, 96), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 26, 1, -22), BackgroundTransparency = 1, Visible = false }, safe)
local plate = round(make("Frame", { Size = UDim2.fromOffset(270, 64), Position = UDim2.fromOffset(46, 16), BackgroundColor3 = INK, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, vitals), 10)
make("UIStroke", { Color = GOLD, Transparency = 0.55 }, plate)
local ball, ballNumber = bingoBall(90, vitals)
ball.Name, ball.Position = "Ball", UDim2.fromOffset(0, 3)
local ballRing = make("UIStroke", { Color = GOLD, Thickness = 3 }, ball)
local roleLine = text({ Name = "Role", Size = UDim2.fromOffset(204, 22), Position = UDim2.fromOffset(106, 24), FontFace = TITLE, TextSize = 21, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Left }, vitals)
local staminaBack = round(make("Frame", { Name = "Stamina", Size = UDim2.fromOffset(196, 10), Position = UDim2.fromOffset(106, 52), BackgroundColor3 = rgb(10, 8, 8), BorderSizePixel = 0 }, vitals), CIRCLE)
make("UIStroke", { Color = GOLD, Transparency = 0.45, Thickness = 1.5 }, staminaBack)
local staminaFill = round(make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BONE, BorderSizePixel = 0 }, staminaBack), CIRCLE)
local feeling = text({ Name = "Feeling", Size = UDim2.fromOffset(204, 18), Position = UDim2.fromOffset(106, 63), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }, vitals)
local breath = text({ Name = "Breath", Size = UDim2.fromOffset(620, 40), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.62), TextSize = 26, Visible = false }, safe)

-- the big warning when your number is called
local called = make("CanvasGroup", { Name = "Called", Size = UDim2.fromOffset(700, 108), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 13 }, safe) -- on top of everything, even puzzles
local calledBack = round(make("Frame", { Size = UDim2.new(1, -60, 0, 88), Position = UDim2.fromOffset(52, 10), BackgroundColor3 = rgb(70, 10, 12), BorderSizePixel = 0 }, called), 10)
make("UIStroke", { Color = rgb(240, 90, 70), Thickness = 2 }, calledBack)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(110, 90, 90)) }, calledBack)
local calledBall, calledNumber = bingoBall(100, called)
calledBall.Position = UDim2.fromOffset(8, 4)
local calledTop = text({ Size = UDim2.new(1, -120, 0, 48), Position = UDim2.fromOffset(112, 12), FontFace = TITLE, TextSize = 42, TextColor3 = rgb(255, 206, 190) }, called)
local calledLow = text({ Size = UDim2.new(1, -120, 0, 28), Position = UDim2.fromOffset(112, 62), TextSize = 21 }, called)

-- friends, top right
local friends = make("Frame", { Name = "Friends", Size = UDim2.fromOffset(300, 200), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 18), BackgroundTransparency = 1 }, safe)
make("UIListLayout", { Padding = UDim.new(0, 5), HorizontalAlignment = Enum.HorizontalAlignment.Right }, friends)
local function friendTag(number, name, taken)
	local f = round(make("Frame", { Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = taken and rgb(80, 14, 14) or INK, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, friends), 14)
	make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 12) }, f)
	make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 8) }, f)
	local _, n = bingoBall(23, f, taken and BLOOD or rgb(190, 150, 70))
	n.Text, n.TextSize = tostring(number), 11
	text({ Size = UDim2.fromOffset(0, 28), AutomaticSize = Enum.AutomaticSize.X, TextSize = 17, Text = name }, f)
end

-- clue boxes, top middle
local boxBar = make("Frame", { Name = "Boxes", Size = UDim2.fromOffset(640, 74), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), BackgroundTransparency = 1, Visible = false }, safe)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), HorizontalAlignment = Enum.HorizontalAlignment.Center }, boxBar)

-- a scrap of paper you're reading (it puts itself away, so it never gets you caught)
local paper = make("CanvasGroup", { Name = "Paper", Size = UDim2.fromOffset(380, 340), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 36, 0.56, 0), Rotation = -2, BackgroundColor3 = PAPER, GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 9 }, safe)
round(paper, 4)
paperShade(paper)
for i = 0, 8 do make("Frame", { Size = UDim2.new(1, -40, 0, 1), Position = UDim2.fromOffset(20, 92 + i * 26), BackgroundColor3 = rgb(96, 110, 140), BackgroundTransparency = 0.7, BorderSizePixel = 0 }, paper) end
local tape = make("Frame", { Size = UDim2.fromOffset(110, 26), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -6), Rotation = 3, BackgroundColor3 = rgb(230, 214, 150), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, paper)
local paperTitle = ink({ Size = UDim2.new(1, -50, 0, 40), Position = UDim2.fromOffset(25, 22), FontFace = TITLE, TextSize = 28, TextColor3 = REDINK, TextXAlignment = Enum.TextXAlignment.Left }, paper)
local paperWords = ink({ Size = UDim2.new(1, -50, 1, -84), Position = UDim2.fromOffset(25, 70), TextSize = 20, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, paper)

-- act cards: a bingo ball rolls in and the words come up behind it
local card = make("CanvasGroup", { Name = "Card", Size = UDim2.new(0, 1040, 0, 320), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), BackgroundTransparency = 1, GroupTransparency = 1 }, safe)
local band = make("Frame", { Size = UDim2.new(1, 0, 0, 176), Position = UDim2.fromOffset(0, 112), BackgroundColor3 = INK, BackgroundTransparency = 0.2, BorderSizePixel = 0 }, card)
make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.25, 0), NumberSequenceKeypoint.new(0.75, 0), NumberSequenceKeypoint.new(1, 1) }) }, band)
local cardBall, cardBallText = bingoBall(112, card)
cardBall.AnchorPoint = Vector2.new(0.5, 0.5)
local cardTop = text({ Name = "Top", Size = UDim2.new(1, 0, 0, 34), Position = UDim2.fromOffset(0, 126), TextSize = 23, TextColor3 = GOLD }, card)
local cardTitle = text({ Name = "Title", Size = UDim2.new(1, -40, 0, 82), Position = UDim2.fromOffset(20, 160), FontFace = TITLE, TextScaled = true }, card)
make("UITextSizeConstraint", { MaxTextSize = 70 }, cardTitle)
local cardSub = text({ Name = "Sub", Size = UDim2.new(1, 0, 0, 30), Position = UDim2.fromOffset(0, 248), TextSize = 20 }, card)
local cardId = 0
local showCard
function Ui.card(...) return showCard(...) end
function showCard(top, title, sub, secs)
	cardId += 1
	local id = cardId
	cardTop.Text, cardTitle.Text, cardSub.Text = top, title, sub or ""
	cardBallText.Text = tostring(({ ONE = 1, TWO = 2, THREE = 3, FOUR = 4 })[top:match("ACT (%u+)")] or "?")
	cardBall.Position, cardBall.Rotation = UDim2.new(0.5, -700, 0, 60), -540
	cardTitle.MaxVisibleGraphemes = 0
	tween(card, 0.5, { GroupTransparency = 0 })
	tween(cardBall, 0.9, { Position = UDim2.new(0.5, 0, 0, 60), Rotation = 0 }, Enum.EasingStyle.Back)
	oneShot(Config.Sounds.dial, 0.4, 0.7, 0.9)
	task.spawn(function()
		task.wait(0.55)
		for i = 1, 60 do
			if id ~= cardId then return end
			cardTitle.MaxVisibleGraphemes = i
			task.wait(0.03)
		end
	end)
	task.delay(secs + 0.6, function() if id == cardId then tween(card, 1, { GroupTransparency = 1 }) end end)
end

local promptLayer = make("Frame", { Name = "Prompts", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 4 }, gui)
local cover = make("Frame", { Name = "Cover", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, ZIndex = 30 }, gui)

---------------------------------------------------------------- BUTTON PROMPTS (press E, hold F ...)
-- the key is a bingo ball, and a ring fills round it while you hold
local function ring(parent)
	local function half(x, start)
		local window = make("Frame", { Size = UDim2.fromOffset(36, 72), Position = UDim2.fromOffset(x, 0), BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 3 }, parent)
		local c = round(make("Frame", { Size = UDim2.fromOffset(62, 62), Position = UDim2.fromOffset(5 - x, 5), BackgroundTransparency = 1 }, window), CIRCLE)
		local s = make("UIStroke", { Color = rgb(255, 206, 90), Thickness = 5 }, c)
		return make("UIGradient", { Rotation = start, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1) }) }, s)
	end
	local right, left = half(36, 0), half(0, 180)
	return function(p)
		right.Rotation = math.clamp(p * 360, 0, 180)
		left.Rotation = 180 + math.clamp(p * 360 - 180, 0, 180)
	end
end
PromptService.PromptShown:Connect(function(prompt, inputType)
	if prompt.Style ~= Enum.ProximityPromptStyle.Custom then return end
	-- drawn on the screen, over the thing you can use
	local group = make("Frame", { Name = "Prompt", Size = UDim2.fromOffset(330, 72), AnchorPoint = Vector2.new(0.1, 0.5), BackgroundTransparency = 1, Visible = false }, promptLayer)
	local grow = make("UIScale", { Scale = 0.6 * scale.Scale }, group)
	local ticket = round(make("Frame", { Size = UDim2.fromOffset(280, 56), Position = UDim2.fromOffset(46, 8), BackgroundColor3 = CREAM, BorderSizePixel = 0 }, group), 8)
	paperShade(ticket, 85)
	make("UIStroke", { Color = rgb(80, 40, 30), Thickness = 2 }, ticket)
	ink({ Size = UDim2.new(1, -44, 0, 18), Position = UDim2.fromOffset(36, 6), TextSize = 13, TextColor3 = REDINK, Text = prompt.ObjectText:upper(), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ticket)
	ink({ Size = UDim2.new(1, -42, 0, 26), Position = UDim2.fromOffset(36, prompt.ObjectText == "" and 15 or 24), TextSize = #prompt.ActionText > 22 and 15 or 20, Text = prompt.ActionText, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, ticket)
	local key = ""
	if inputType == Enum.ProximityPromptInputType.Touch then key = "TAP"
	elseif inputType == Enum.ProximityPromptInputType.Gamepad then key = prompt.GamepadKeyCode.Name:gsub("Button", "")
	else key = UserInputService:GetStringForKeyCode(prompt.KeyboardKeyCode) end
	if key == "" then key = prompt.KeyboardKeyCode.Name end
	local cap = make("TextButton", { Size = UDim2.fromOffset(72, 72), BackgroundTransparency = 1, AutoButtonColor = false, Text = "" }, group)
	local b, n = bingoBall(60, cap)
	b.Position = UDim2.fromOffset(6, 6)
	n.Text, n.TextSize = key, #key > 2 and 14 or 24
	local set = ring(cap)
	set(0)
	if inputType == Enum.ProximityPromptInputType.Touch or prompt.ClickablePrompt then
		cap.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then prompt:InputHoldBegin() end end)
		cap.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then prompt:InputHoldEnd() end end)
	end
	local holding
	local following = RunService.RenderStepped:Connect(function()
		set(holding and math.clamp((os.clock() - holding) / math.max(0.05, prompt.HoldDuration), 0, 1) or 0)
		local holder = prompt.Parent
		local pos = holder and (holder:IsA("BasePart") and holder.Position or holder:IsA("Attachment") and holder.WorldPosition)
		if not pos or Ui.anyOpen() or state.talking or state.cine or state.bay then group.Visible = false return end
		local v, onScreen = camera:WorldToViewportPoint(pos)
		group.Visible = onScreen and me:GetAttribute("Hiding") == nil
		local view = camera.ViewportSize
		-- keep it inside the screen and above the subtitles
		group.Position = UDim2.fromOffset(math.clamp(v.X + prompt.UIOffset.X * scale.Scale, 60, view.X - 300 * scale.Scale), math.clamp(v.Y, 190, view.Y * 0.72) + prompt.UIOffset.Y * scale.Scale)
	end)
	tween(grow, 0.18, { Scale = scale.Scale }, Enum.EasingStyle.Back)
	local c1 = prompt.PromptButtonHoldBegan:Connect(function() holding = os.clock() grow.Scale = scale.Scale * 0.94 end)
	local c2 = prompt.PromptButtonHoldEnded:Connect(function() holding = nil tween(grow, 0.15, { Scale = scale.Scale }) end)
	local c3 = prompt.Triggered:Connect(function() oneShot(Config.Sounds.tap, 0.5, 0.8, 0.3) end)
	prompt.PromptHidden:Wait()
	c1:Disconnect()
	c2:Disconnect()
	c3:Disconnect()
	following:Disconnect()
	group:Destroy()
end)

---------------------------------------------------------------- THINGS THE OTHER SCRIPTS DO
local function fadeTo(...) if Ui.fadeTo then Ui.fadeTo(...) end end -- music, in GrandmaAtmosphere
local function speak(...) if Ui.speak then Ui.speak(...) end end -- voices, in GrandmaAtmosphere
Ui.edges, Ui.danger, Ui.cover = edges, danger, cover
-- a minigame has opened or closed: clear the screen for it
function Ui.onBench(on)
	if Ui.setMood then Ui.setMood(true) end
	jobs.Position = UDim2.fromOffset(on and -900 or 18, 30)
	vitals.Position = UDim2.new(0, on and -900 or 26, 1, -22)
	friends.Position = UDim2.new(1, on and 900 or -24, 0, 18)
	tween(edges, 0.4, { GroupTransparency = on and 0.45 or 0.25 })
end

---------------------------------------------------------------- EVERY FRAME
local nextGlow = 0
RunService.Heartbeat:Connect(function()
	camera = workspace.CurrentCamera
	safe.Visible = not state.cine and not state.title and not state.talking and not state.bay -- nothing in the way of a film
	local now = os.clock()
	staminaFill.Size = UDim2.fromScale(state.stamina, 1)
	staminaFill.BackgroundColor3 = state.tired and BLOOD or BONE
	feeling.Text = (state.tired and "Out of breath") or (me:GetAttribute("Weak") and "You feel see-through") or (state.crouching and "Creeping") or ""
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")

	-- the Bookworm sees pages and odd things glow
	if now > nextGlow then
		nextGlow = now + 1
		local stuff = me:GetAttribute("Role") == "Bookworm" and map:FindFirstChild("MatchStuff")
		if stuff and root then
			for _, c in stuff:GetChildren() do
				if c.Name == "Item_page" or c.Name == "Item_callitem" then
					local glow = c:FindFirstChild("Glow") or make("Highlight", { Name = "Glow", FillColor = GOLD, OutlineColor = GOLD, FillTransparency = 0.6 }, c)
					glow.Enabled = (c.Position - root.Position).Magnitude < 45
				end
			end
		end
	end
end)

---------------------------------------------------------------- WHO'S LEFT
local function refreshFriends()
	for _, c in friends:GetChildren() do if c:IsA("Frame") then c:Destroy() end end
	if not state.inMatch and not state.spectating then return end
	for _, p in Players:GetPlayers() do
		local taken = p:GetAttribute("Captured")
		if p ~= me and (p:GetAttribute("InMatch") or taken) then
			local extra = taken and "  (in the cellar cage!)" or p:GetAttribute("Hiding") and "  (hiding)" or ""
			friendTag(p:GetAttribute("Number") or "", p.DisplayName .. extra, taken)
		end
	end
end
task.spawn(function() while true do refreshFriends() task.wait(1) end end)

local function countdown(name, words, low, after)
	local secs = me:GetAttribute(name)
	if not secs then return end
	local ends = os.clock() + secs
	breath.Visible = true
	while me:GetAttribute(name) and os.clock() < ends do
		breath.Visible = not state.talking and not state.heartbeat
		breath.Text = words .. math.ceil(ends - os.clock()) .. (after or "")
		breath.TextColor3 = ends - os.clock() < low and BLOOD or BONE
		task.wait(0.2)
	end
	if not me:GetAttribute("Hiding") and not me:GetAttribute("Captured") then breath.Visible = false end
end
me:GetAttributeChangedSignal("Hiding"):Connect(function()
	slats.Visible = me:GetAttribute("Hiding") ~= nil
	local input = UserInputService.PreferredInput
	countdown("Hiding", "Holding your breath... ", 5, input == Enum.PreferredInput.Touch and "" or (input == Enum.PreferredInput.Gamepad and "     B to get out" or "     F to get out"))
	if state.heartbeat then breath.Visible = false end
end)
me:GetAttributeChangedSignal("Captured"):Connect(function() countdown("Captured", "Tied up in yarn. Someone has to come and get you... ", 20) end)

---------------------------------------------------------------- MESSAGES FROM THE GAME
local ACTS = { "ONE", "TWO", "THREE", "FOUR" }
local speechId, paperId, calledId = 0, 0, 0
local on = {}

function on.start(mode, number, role, goal)
	state.inMatch, state.hunted, state.spectating = true, false, false
	vitals.Visible = true
	ballNumber.Text, roleLine.Text = tostring(number), role:match("^[^:]+")
	calledNumber.Text = tostring(number)
	task.delay(3, function() while state.cine do task.wait(0.2) end task.wait(6) if state.inMatch then Ui.toast("Your secret role", "") on.read(role:match("^[^:]+"), role:match(": (.+)$") .. "\n\nYour secret goal: " .. goal .. ".\n\nYour bingo number is " .. number .. ". Remember it.") end end)
end
function on.music(name) fadeTo("Music", name ~= "none" and name or nil, 2.5) end
function on.fade(isBlack) tween(cover, isBlack and 0.7 or 1, { BackgroundTransparency = isBlack and 0 or 1 }) end
function on.act(n, title)
	on.safe()
	actLine.Text = "Act " .. n .. ":  " .. title
	oneShot(Config.Sounds.stab, 0.5)
	showCard("ACT " .. ACTS[n], title, "", 3)
end
function on.card(top, title, sub) showCard(top, title, sub, 3.5) end
local shownJobs = {}
local function jobText(job)
	local words = job[1]:gsub("&", "&amp;"):gsub("<", "&lt;")
	local ends = job[5]
	if ends then words ..= "  (" .. math.max(0, math.ceil(ends - workspace:GetServerTimeNow())) .. "s)" end
	local who = {}
	for _, w in job[4] or {} do
		local c = (w[2] or GOLD):Lerp(Color3.new(0, 0, 0), 0.5)
		table.insert(who, string.format('<font color="#%s">%s</font>', c:ToHex(), (w[1]:gsub("<", "&lt;"))))
	end
	if #who > 0 and job[2] < job[3] then words ..= '\n<font size="14">on it: ' .. table.concat(who, ", ") .. "</font>" end
	return words
end
task.spawn(function() -- clocks on the list count down by themselves
	while true do
		task.wait(0.5)
		for i, job in shownJobs do if job[5] and rows[i] then rows[i].label.Text = jobText(job) end end
	end
end)
-- the one list, sent whole by the server, so everybody sees the same thing
function on.tasks(list)
	shownJobs = list
	jobs.Visible = #list > 0 and (state.inMatch or state.spectating)
	for i = 1, math.max(#rows, #list) do
		local r, job = row(i), list[i]
		r.frame.Visible = job ~= nil
		if job then
			local done = job[2] >= job[3]
			local fresh = r.words ~= job[1]
			r.words = job[1]
			r.label.Text = jobText(job)
			if fresh then r.done = false r.strikes:ClearAllChildren() writeIn(r) end
			r.label.TextTransparency = done and 0.35 or 0
			r.tick.Text = done and "X" or ""
			r.count.Text = not done and job[3] > 1 and job[2] .. "/" .. job[3] or ""
			r.back.Visible = job[3] > 1 and not done
			tween(r.fill, 0.3, { Size = UDim2.fromScale(math.clamp(job[2] / job[3], 0, 1), 1) })
			if done and not r.done then r.done = true strikeOut(r) elseif not done and r.done then r.done = false r.strikes:ClearAllChildren() end
		else r.words, r.done = nil, false end
	end
end

-- THE NOTEBOOK: every clue anybody has found (N, D-pad right, or the book button)
local book = Ui.window("Notebook", 620, 470, "The Team Notebook")
local pages = make("ScrollingFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), ScrollBarThickness = 8, Selectable = true }, book.body)
local noteList = text({ Size = UDim2.new(1, -16, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 19, TextWrapped = true, RichText = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Text = "Nothing written down yet." }, pages)
function on.notes(notes)
	local out = {}
	for i, n in notes do out[i] = '<font color="#c9a45c">' .. n[1]:gsub("<", "&lt;") .. "</font>\n" .. n[2]:gsub("<", "&lt;") end
	noteList.Text = #out > 0 and table.concat(out, "\n\n") or "Nothing written down yet."
end
local bookButton = Ui.button({ Name = "Book", Size = UDim2.fromOffset(108, 40), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 190), Text = "NOTES [N]", TextSize = 16, Visible = false }, safe)
local function toggleBook()
	if book.frame.Visible then book.hide() elseif state.inMatch and not state.tasking then book.show() end
end
bookButton.Activated:Connect(toggleBook)
game:GetService("UserInputService").InputBegan:Connect(function(input, taken)
	if not taken and (input.KeyCode == Enum.KeyCode.N or input.KeyCode == Enum.KeyCode.DPadRight) then toggleBook() end
end)
me:GetAttributeChangedSignal("InMatch"):Connect(function()
	bookButton.Visible = me:GetAttribute("InMatch") == true
	if not bookButton.Visible then book.hide() end
end)
function on.face(at) -- turn the camera the same way as the character
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not at or not root then return end
	task.wait(0.1)
	if me.CameraMode == Enum.CameraMode.LockFirstPerson then
		local eye = camera.CFrame.Position
		camera.CFrame = CFrame.lookAt(eye, Vector3.new(at.X, eye.Y, at.Z))
	else camera.CFrame = CFrame.lookAt(root.Position + (root.Position - at).Unit * 9 + Vector3.new(0, 3.5, 0), at) end
end
function on.tick() oneShot(Config.Sounds.tap, 0.5) end
on.toast = Ui.toast
function on.say(who, words, secs, silent)
	speechId += 1
	local id = speechId
	speaker.Text = who:gsub("%?", "")
	speaker.TextColor3 = (who == "The Thing" or who == "Grandma?") and BLOOD or REDINK
	nameTag.Visible = who ~= ""
	line.Text, line.MaxVisibleGraphemes = words, 0
	tween(speech, 0.2, { GroupTransparency = 0 })
	if not silent then speak(who, words) end
	task.spawn(function()
		for i = 1, utf8.len(words) or #words do
			if id ~= speechId then return end
			line.MaxVisibleGraphemes = i
			task.wait(0.022)
		end
	end)
	task.delay(secs, function() if id == speechId then tween(speech, 0.4, { GroupTransparency = 1 }) end end)
end
function on.read(title, words)
	paperId += 1
	local id = paperId
	paperTitle.Text, paperWords.Text = title, words
	local meter = safe:FindFirstChild("NoiseMeter") -- (over on the other side, if the noise meter's there)
	local right = meter and meter:IsA("CanvasGroup") and meter.GroupTransparency < 0.9
	paper.Position, paper.Rotation = right and UDim2.new(1, -416, 0.525, 0) or UDim2.new(0, 36, 0.56, 0), right and 2 or -2
	tween(paper, 0.25, { GroupTransparency = 0 })
	oneShot(Config.Sounds.tap, 0.3, 1.6)
	task.delay(4 + #words / 22, function() if id == paperId then tween(paper, 0.5, { GroupTransparency = 1 }) end end)
end
function on.boxes(list)
	for _, c in boxBar:GetChildren() do if c:IsA("Frame") then c:Destroy() end end
	boxBar.Visible = list ~= nil
	for _, b in list or {} do
		local long = #b[2] > 3
		local f = make("Frame", { Size = UDim2.fromOffset(long and 148 or 78, 70), BackgroundColor3 = PAPER, BorderSizePixel = 0 }, boxBar)
		paperShade(f)
		make("UIStroke", { Color = REDINK, Thickness = 2 }, f)
		make("UICorner", { CornerRadius = UDim.new(0, 4) }, f)
		text({ Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 4), TextSize = 15, TextColor3 = rgb(140, 60, 44), TextStrokeTransparency = 1, Text = b[1] }, f)
		text({ Size = UDim2.new(1, -10, 0, 42), Position = UDim2.fromOffset(5, 23), TextSize = long and 17 or 34, TextWrapped = true, TextColor3 = BROWN, TextStrokeTransparency = 1, Text = b[2] }, f)
	end
end
function on.called(number, secs)
	calledId += 1
	local id, ends = calledId, os.clock() + secs
	calledTop.Text = "YOUR NUMBER'S UP"
	ballRing.Color = BLOOD
	oneShot(Config.Sounds.stab, 0.9)
	Ui.shake(0.7, 1)
	tween(called, 0.2, { GroupTransparency = 0 })
	while id == calledId and os.clock() < ends and state.inMatch do
		calledLow.Text = "She's coming for number " .. number .. ". HIDE!  " .. math.ceil(ends - os.clock())
		calledBack.BackgroundColor3 = (Ui.settings.flashes == false or math.floor(os.clock() * 2) % 2 == 0) and rgb(70, 10, 12) or rgb(104, 16, 16)
		task.wait(0.2)
	end
	if id == calledId then on.safe() end
end
function on.safe() -- she's stopped looking for your number
	calledId += 1
	tween(called, 0.5, { GroupTransparency = 1 })
	ballRing.Color = GOLD
end
function on.stinger()
	oneShot(Config.Stingers[math.random(1, #Config.Stingers)], 0.9)
	Ui.shake(0.85, 0.9)
	if Ui.settings.flashes == false then return end
	cover.BackgroundColor3 = rgb(40, 0, 0)
	cover.BackgroundTransparency = 0.35
	tween(cover, 1.4, { BackgroundTransparency = 1 })
	task.delay(1.5, function() cover.BackgroundColor3 = Color3.new(0, 0, 0) end)
end
function on.hunting(target)
	if target == me and not state.hunted and state.tasking then Ui.toast("She's seen you!", "Step back and run!") oneShot(Config.Sounds.stab, 0.6) end
	state.hunted = target == me
end
function on.grabbed()
	oneShot(Config.Sounds.stab, 1)
	Ui.shake(0.7, 0.8)
	on.say("", "One of the Regulars has hold of you!", 2.5)
end
function on.warn() oneShot(Config.Sounds.static, 0.8, 1, 0.7) end
function on.hit()
	oneShot(Config.Sounds.gavel, 1.2)
	Ui.shake(1.2, 0.8)
	on.say("", "A bingo ball hits you hard!", 1.8)
end
function on.snared()
	oneShot(Config.Sounds.boards, 0.9, 1, 1.5)
	Ui.shake(0.55, 0.7)
	on.say("", "You're tangled in her yarn!", 2.2)
end
function on.jumpscare(model)
	oneShot(Config.Sounds.stab, 1.1)
	Ui.shake(0.6, 0.6)
	state.scaring = true
	gui:SetAttribute("Scare", os.clock()) -- closes any puzzle
	local head = model and model:FindFirstChild("Head")
	if not head then state.scaring = false camera.CameraType = Enum.CameraType.Custom return end
	camera.CameraType = Enum.CameraType.Scriptable
	local hidden = {}
	if me.Character then
		for _, d in me.Character:GetDescendants() do if d:IsA("BasePart") then hidden[d] = true end end
	end
	local lampPart = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = Vector3.one * 0.1 }, workspace)
	make("PointLight", { Range = 7, Brightness = 1.6, Color = rgb(255, 214, 180) }, lampPart)
	local size, t0, from, bitten = head.Size.Y, os.clock(), camera.CFrame, false
	model:SetAttribute("Face", "wrong") -- (GrandmaFaces)
	while os.clock() - t0 < 1.75 and head.Parent do
		local t = os.clock() - t0
		local k = Ui.settings.shakeOn == false and 0 or (bitten and 0.3 or 0.07)
		local grab, bite = math.clamp(t / 0.22, 0, 1), math.clamp((t - 1.18) / 0.13, 0, 1) -- spun round to face her... a long look... and she goes for you
		grab, bite = 1 - (1 - grab) ^ 3, bite * bite
		if t > 1.18 and not bitten then
			bitten = true
			model:SetAttribute("Face", "scream")
			if Ui.scream then Ui.scream(1.15) end
			Ui.shake(1.3, 0.8)
			if Ui.settings.flashes ~= false then cover.BackgroundColor3, cover.BackgroundTransparency = rgb(90, 0, 0), 0.55 tween(cover, 0.3, { BackgroundTransparency = 1 }) end
		end
		local at = head.CFrame * CFrame.new(math.noise(t * 14, 0) * k, -0.25 + bite * 0.2 + math.noise(0, t * 14) * k, -(1.35 * size + 1.5) + t * 0.45 + bite * (0.62 * size + 0.55))
		camera.CFrame = from:Lerp(CFrame.lookAt(at.Position, head.Position) * CFrame.Angles(0, 0, math.noise(t * 5, 7) * 0.2 * (1 + bite * 2)), grab)
		lampPart.CFrame = camera.CFrame * CFrame.new(0.5, 0.9, 0.2)
		for d in hidden do d.LocalTransparencyModifier = 1 end
		camera.FieldOfView = 62 - math.min(t, 1.18) * 10 + bite * 34
		RunService.RenderStepped:Wait()
	end
	cover.BackgroundColor3, cover.BackgroundTransparency = Color3.new(0, 0, 0), 0
	model:SetAttribute("Face", nil)
	oneShot(Config.Sounds.snap, 1.2, 0.8)
	oneShot(Config.Sounds.heartbeat, 1.2, 0.9, 4)
	lampPart:Destroy()
	state.scaring = false
	camera.CameraType = Enum.CameraType.Custom
	task.wait(0.5)
	tween(cover, 0.8, { BackgroundTransparency = 1 })
end
function on.revived()
	state.spectating = false
	vitals.Visible = true
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if hum then camera.CameraSubject = hum end
	showCard("ONE LAST GO", "You're Back. Sort Of.", "You tire faster now. There's no second time.", 3.5)
end
function on.spectate(watching, title)
	state.spectating = watching
	vitals.Visible = false
	if not watching then if Ui.watch then Ui.watch(false) end return end
	if title then showCard("", title, "Watch your friends", 3) end
	if Ui.watch then Ui.watch(true) end -- (GrandmaWatch)
end
function on.ending(e) -- the film and the slip are in GrandmaEnding
	state.hunted, state.spectating, state.ending = false, false, true
	calledId += 1
	gui:SetAttribute("Scare", os.clock())
	vitals.Visible, jobs.Visible, boxBar.Visible, called.GroupTransparency = false, false, false, 1
	fadeTo("Music", e.good and "good" or (e.sad and "sad" or "bad"), 2)
	oneShot(e.good and Config.Sounds.gavel or Config.Sounds.stinger, 0.9)
	if Ui.showEnding then Ui.showEnding(e) end
end
-- the camera is taken for a moment, to show you something: two places for it to be, two places for it to look.
-- Send another one before it's finished and it cuts straight to that. mood = the light to see it in (GrandmaAtmosphere's MOODS)
local shots, bars = 0, {}
function on.watch(a, lookA, b, lookB, secs, fov, mood)
	if (state.cine and not state.watching) or state.title or state.scaring then return end
	shots += 1
	local mine, first = shots, not state.watching
	state.cine, state.watching = true, true
	state.mood = mood
	if Ui.setMood then Ui.setMood(true) end
	if first then
		for i, y in { 0, 1 } do
			local f = make("Frame", { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 16 }, gui)
			tween(f, 0.4, { Size = UDim2.fromScale(1, 0.12) })
			bars[i] = f
		end
	end
	local params = RaycastParams.new()
	local skip = { map:FindFirstChild("MatchStuff") }
	for _, p in Players:GetPlayers() do if p.Character then table.insert(skip, p.Character) end end
	params.FilterDescendantsInstances = skip
	local function clear(look, eye)
		local hit = workspace:Raycast(look, eye - look, params)
		return hit and hit.Position + (look - eye).Unit * 0.8 or eye
	end
	a, b = clear(lookA, a), clear(lookB, b)
	local from, t0, zoom = camera.CFrame, os.clock(), camera.FieldOfView
	RunService:UnbindFromRenderStep("GrandmaWatch")
	RunService:BindToRenderStep("GrandmaWatch", Enum.RenderPriority.Camera.Value + 4, function()
		local t = os.clock() - t0
		local x, k = math.clamp(t / secs, 0, 1), first and math.clamp(t / 0.5, 0, 1) or 1
		x, k = x * x * (3 - 2 * x), k * k * (3 - 2 * k)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = from:Lerp(CFrame.lookAt(a:Lerp(b, x), lookA:Lerp(lookB, x)), k)
		camera.FieldOfView = zoom + ((fov or 52) - zoom) * k
	end)
	while mine == shots and os.clock() - t0 < secs and not state.scaring and not state.ending do task.wait() end
	if mine ~= shots then return end -- (the next shot's got it)
	RunService:UnbindFromRenderStep("GrandmaWatch")
	state.watching, state.mood = nil, nil
	if Ui.setMood then Ui.setMood(true) end
	for _, f in bars do tween(f, 0.4, { Size = UDim2.fromScale(1, 0) }) task.delay(0.5, f.Destroy, f) end
	bars = {}
	if state.ending then return end
	state.cine = nil
	if state.scaring then return end
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
	local eye = camera.CFrame.Position
	if (Vector3.new(lookB.X, eye.Y, lookB.Z) - eye).Magnitude > 1 then camera.CFrame = CFrame.lookAt(eye, Vector3.new(lookB.X, eye.Y, lookB.Z)) end -- and you're facing it
end
function on.clear()
	state.hunted, state.spectating, state.ending = false, false, false
	jobs.Visible, vitals.Visible, boxBar.Visible, breath.Visible, slats.Visible = false, false, false, false, false
	camera.CameraType = Enum.CameraType.Custom
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if hum then camera.CameraSubject = hum end
	cover.BackgroundTransparency = 1
	if not state.title then fadeTo("Music", "lobby", 3) end
	if not state.title then showCard("GRANDMA'S BINGO NIGHT", "Grandma's Been Weird Lately", "Get on a bus to begin.  Shift to run, C to crouch.", 6) end
end

function on.shake(power, secs, pos, radius)
	if pos then
		local eye = camera.CFrame.Position
		power *= math.clamp(1 - (pos - eye).Magnitude / math.max(1, radius or 60), 0, 1)
	end
	Ui.shake(power, secs or 0.6)
end

remote.OnClientEvent:Connect(function(kind, ...)
	if on[kind] then on[kind](...) end
end)
task.spawn(function() -- the lobby's welcome, unless a match has already started
	while not Ui.fadeTo do task.wait() end
	if not state.inMatch then on.clear() end
end)
