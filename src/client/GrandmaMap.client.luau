-- THE MAP (on the board by the front door, and in your pocket once you've looked) and the room name, bottom right
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local me = Players.LocalPlayer
local playerGui = me:WaitForChild("PlayerGui")
local map = workspace:WaitForChild("GrandmaGame")
local make, text, tween, state = Ui.make, Ui.text, Ui.tween, Ui.state
local INK_ = Color3.fromRGB(72, 44, 28)
local RED = Color3.fromRGB(176, 30, 28)
local PAPER = Color3.fromRGB(222, 205, 164)

-- what each floor covers, in building numbers: x1, x2, z1, z2
local FLOORS = {
	ground = { x1 = -116, x2 = 116, z1 = -46, z2 = 140, areas = { house = true } },
	up = { x1 = -116, x2 = 116, z1 = -46, z2 = 72, areas = { attic = true } },
	down = { x1 = -116, x2 = 26, z1 = 2, z2 = 144, areas = { cellar = true, sub = true } },
}
local function aspect(f) return (f.x2 - f.x1) / (f.z2 - f.z1) end
-- on the page the front door is at the bottom, so your right hand (walking in) is the page's right
local function toPage(f, x, z) return (f.x2 - x) / (f.x2 - f.x1), (f.z2 - z) / (f.z2 - f.z1) end
local function onFloor(pos)
	local a = Place.areaAt(pos)
	for key, f in FLOORS do if f.areas[a] then return key end end
	return a == "yard" and "ground" or nil
end

local function plan(parent, floor, textSize, z)
	local f = FLOORS[floor]
	local page = make("Frame", { Name = "Plan_" .. floor, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = z }, parent)
	make("UIAspectRatioConstraint", { AspectRatio = aspect(f) }, page)
	for key, r in Place.ROOMS do
		if f.areas[r.area] and key ~= "US" and key ~= "TO" then
			local sx, sy = toPage(f, r.x2, r.z2)
			local w, h = (r.x2 - r.x1) / (f.x2 - f.x1), (r.z2 - r.z1) / (f.z2 - f.z1)
			local box = make("Frame", { Name = key, Position = UDim2.fromScale(sx, sy), Size = UDim2.fromScale(w, h), BackgroundColor3 = INK_, BackgroundTransparency = key == "GH" and 0.93 or (key == "WC" or key == "EC" or key == "BS") and 0.97 or 0.9, BorderSizePixel = 0, ZIndex = z }, page)
			make("UIStroke", { Color = INK_, Thickness = math.max(1.5, textSize / 8) }, box)
			local name = r.name:gsub("^the ", ""):gsub("(%a)([%w']*)", function(a, b) return a:upper() .. b end)
			local tall = (r.z2 - r.z1) > (r.x2 - r.x1) * 2.5
			local label = text({ Name = "Name", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(sx + w / 2, sy + h / 2), Size = UDim2.fromScale(w * 0.94, h * 0.9), TextColor3 = INK_, TextStrokeTransparency = 1, FontFace = Ui.TITLE, TextScaled = true, TextWrapped = true, Text = name, ZIndex = z + 2 }, page)
			if tall then -- write it up the corridor
				label.Rotation = -90
				local ratio = aspect(f)
				label.Size = UDim2.fromScale(h * 0.6 / ratio, w * 0.9 * ratio)
			end
			make("UITextSizeConstraint", { MaxTextSize = key == "GH" and textSize * 2 or textSize, MinTextSize = 6 }, label)
		end
	end
	-- doors are gaps in the ink
	local doors = map:FindFirstChild("Doors")
	for _, d in doors and doors:GetChildren() or {} do
		local c = d:GetAttribute("Centre")
		if typeof(c) ~= "Vector3" then continue end
		local q = c - Place.ORIGIN
		local r = Place.ROOMS[d:GetAttribute("RoomA")] or Place.ROOMS[d:GetAttribute("RoomB")]
		if r and f.areas[r.area] then
			local upright = math.abs(q.X - r.x1) < 2.5 or math.abs(q.X - r.x2) < 2.5
			local sx, sy = toPage(f, q.X, q.Z)
			local long = 6 / (upright and (f.z2 - f.z1) or (f.x2 - f.x1))
			local thick = math.max(5, textSize / 2)
			make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(sx, sy), Size = upright and UDim2.new(0, thick, long, 0) or UDim2.new(long, 0, 0, thick), BackgroundColor3 = PAPER, BorderSizePixel = 0, ZIndex = z + 1 }, page)
		end
	end
	return page
end

local function paperSheet(parent, props)
	local p = make("Frame", props, parent)
	p.BackgroundColor3, p.BorderSizePixel = PAPER, 0
	make("UIGradient", { Rotation = 35, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(232, 224, 205)), ColorSequenceKeypoint.new(0.4, Color3.new(1, 1, 1)), ColorSequenceKeypoint.new(0.75, Color3.fromRGB(236, 226, 204)), ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 172, 138)) }) }, p)
	return p
end
local function redDot(page, f, pos, size, words, colour, z)
	local q = pos - Place.ORIGIN
	local sx, sy = toPage(f, q.X, q.Z)
	local d = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(math.clamp(sx, 0, 1), math.clamp(sy, 0, 1)), Size = UDim2.fromOffset(size, size), BackgroundColor3 = colour, BorderSizePixel = 0, ZIndex = z }, page)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, d)
	make("UIStroke", { Color = Color3.new(1, 1, 1), Thickness = 2 }, d)
	if words then text({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 1), Size = UDim2.fromOffset(180, size + 4), TextSize = size + 2, FontFace = Ui.TITLE, TextColor3 = colour, TextStrokeColor3 = PAPER, TextStrokeTransparency = 0, Text = words, ZIndex = z }, d) end
	return d
end

---------------------------------------------------------------- THE BOARD ON THE WALL
local function drawBoard(board)
	local old = playerGui:FindFirstChild("GrandmaMapBoard")
	if old then old:Destroy() end
	local sg = make("SurfaceGui", { Name = "GrandmaMapBoard", Adornee = board, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(880, 592), LightInfluence = 0.6, Brightness = 1.4, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, playerGui)
	local sheet = paperSheet(sg, { Size = UDim2.fromScale(1, 1) })
	make("UIStroke", { Color = INK_, Thickness = 3 }, make("Frame", { Size = UDim2.new(1, -16, 1, -16), Position = UDim2.fromOffset(8, 8), BackgroundTransparency = 1 }, sheet))
	local function write(props)
		props.TextColor3 = props.TextColor3 or INK_
		props.TextStrokeTransparency, props.FontFace, props.ZIndex = 1, props.FontFace or Ui.TITLE, 8
		return text(props, sheet)
	end
	write({ Size = UDim2.new(1, 0, 0, 40), Position = UDim2.fromOffset(0, 14), TextSize = 36, Text = "ST MORWEN'S VILLAGE HALL" })
	write({ Size = UDim2.fromOffset(580, 22), Position = UDim2.fromOffset(20, 52), TextSize = 20, Text = "~ Ground Floor ~" })
	local g = make("Frame", { Size = UDim2.fromOffset(580, 466), Position = UDim2.fromOffset(20, 80), BackgroundTransparency = 1 }, sheet)
	local page = plan(g, "ground", 17, 2)
	write({ Size = UDim2.fromOffset(250, 22), Position = UDim2.fromOffset(612, 92), TextSize = 20, Text = "~ Upstairs ~" })
	plan(make("Frame", { Size = UDim2.fromOffset(250, 128), Position = UDim2.fromOffset(612, 120), BackgroundTransparency = 1 }, sheet), "up", 11, 2)
	local cellar = make("Frame", { Size = UDim2.fromOffset(230, 110), Position = UDim2.fromOffset(622, 290), BackgroundTransparency = 1 }, sheet)
	make("UIStroke", { Color = INK_, Thickness = 2 }, cellar)
	write({ Size = UDim2.fromOffset(230, 40), Position = UDim2.fromOffset(622, 324), TextSize = 26, Text = "CELLAR: STAFF ONLY" })
	local r = Random.new(31)
	for i = 1, 11 do -- somebody has scribbled it out, hard
		make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(737 + r:NextNumber(-22, 22), 312 + i * 5.4), Size = UDim2.fromOffset(r:NextNumber(150, 228), 3), Rotation = r:NextNumber(-13, 13), BackgroundColor3 = INK_, BackgroundTransparency = 0.45, BorderSizePixel = 0, ZIndex = 9 }, sheet)
	end
	write({ Size = UDim2.fromOffset(240, 24), Position = UDim2.fromOffset(616, 410), TextSize = 19, TextColor3 = RED, Rotation = -4, Text = "Mabel says: stay out!" })
	write({ Size = UDim2.fromOffset(240, 90), Position = UDim2.fromOffset(618, 462), TextSize = 17, FontFace = Ui.BODY, TextWrapped = true, Text = "Bingo every night.\nEyes down at seven sharp.\nThere is no bus home." })
	local spot = map.Hall.Spots:FindFirstChild("MapSpot")
	redDot(page, FLOORS.ground, spot and spot.Position or board.Position, 18, "YOU ARE HERE", RED, 12)
end
task.spawn(function()
	local board = map:WaitForChild("Hall"):WaitForChild("Props"):WaitForChild("MapBoard", 60)
	if not board then return end
	task.wait(2) -- the doors need to have arrived
	drawBoard(board)
end)

---------------------------------------------------------------- THE POCKET MAP
local seen, visitedDown = false, false
local window = Ui.window("PocketMap", 900, 660, "The Hall Map")
local sheet = paperSheet(window.body, { Size = UDim2.new(1, 0, 1, -52), Position = UDim2.fromOffset(0, 52) })
Ui.corner(sheet, 6)
local holder = make("Frame", { Size = UDim2.new(1, -28, 1, -28), Position = UDim2.fromOffset(14, 14), BackgroundTransparency = 1 }, sheet)
make("UIListLayout", { HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center }, holder)
local pages, tabs, current = {}, {}, "ground"
local dots = {}
local function show(floor)
	if floor == "down" and not visitedDown then return end
	current = floor
	for key, p in pages do p.Visible = key == floor end
	for key, b in tabs do
		b.BackgroundColor3 = key == floor and Ui.GOLD or Ui.KEY
		b.TextColor3 = key == floor and Ui.INK or Ui.BONE
	end
end
for i, t in { { "ground", "Ground floor" }, { "up", "Upstairs" }, { "down", "Downstairs" } } do
	tabs[t[1]] = Ui.button({ Name = t[1], Size = UDim2.fromOffset(230, 42), Position = UDim2.new(0.5, (i - 2) * 244 - 115, 0, 0), Text = t[2], TextSize = 20 }, window.body, function() show(t[1]) end)
end
local function friends()
	local list = { me }
	for _, p in Players:GetPlayers() do if p ~= me and p:GetAttribute("InMatch") then table.insert(list, p) end end
	return list
end
local COLOURS = { Color3.fromRGB(40, 90, 190), Color3.fromRGB(40, 130, 60), Color3.fromRGB(130, 50, 150) }
local function drawDots()
	for _, d in dots do d:Destroy() end
	table.clear(dots)
	local page = pages[current]
	if not page then return end
	local n = 0
	for _, p in friends() do
		local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
		local mine = p == me
		if not mine then n += 1 end
		if root and onFloor(root.Position) == current then
			local dot = redDot(page, FLOORS[current], root.Position, mine and 18 or 14, mine and "you" or p.DisplayName, mine and RED or COLOURS[(n - 1) % 3 + 1], mine and 22 or 20)
			if mine then
				dot.Size = UDim2.fromOffset(18, 18)
				local look = workspace.CurrentCamera.CFrame.LookVector
				local dir = Vector2.new(-look.X, -look.Z).Unit
				make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, dir.X * 15, 0.5, dir.Y * 15), Size = UDim2.fromOffset(14, 5), Rotation = math.deg(math.atan2(dir.Y, dir.X)), BackgroundColor3 = RED, BorderSizePixel = 0, ZIndex = 22 }, dot)
			end
			table.insert(dots, dot)
		end
	end
end
local function open()
	if window.frame.Visible then window.hide() return end
	if not next(pages) then
		for _, key in { "ground", "up", "down" } do pages[key] = plan(holder, key, 19, 14) end
	end
	seen = true
	window.show()
	tabs.down.Text = visitedDown and "Downstairs" or "???"
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	show(root and onFloor(root.Position) or "ground")
	task.spawn(function()
		while window.frame.Visible do drawDots() task.wait(0.15) end
	end)
end

local pocket = Ui.button({ Name = "MapButton", Size = UDim2.fromOffset(108, 40), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 236), Text = "MAP [B]", TextSize = 16, Visible = false }, Ui.safe, function() open() end)
UserInputService.InputBegan:Connect(function(i, typing)
	if typing or not state.inMatch or state.tasking or state.talking then return end
	if (i.KeyCode == Enum.KeyCode.B or i.KeyCode == Enum.KeyCode.DPadLeft) and seen then open() end
end)

local prompt
local function makePrompt()
	local hall = map:FindFirstChild("Hall")
	local spot = hall and hall:FindFirstChild("Spots") and hall.Spots:FindFirstChild("MapSpot")
	if not spot or (prompt and prompt.Parent == spot) then return end
	prompt = make("ProximityPrompt", { Name = "LookAtMap", ActionText = "Look at the map", ObjectText = "Village hall", Style = Enum.ProximityPromptStyle.Custom, MaxActivationDistance = 9, RequiresLineOfSight = false, KeyboardKeyCode = Enum.KeyCode.E, Exclusivity = Enum.ProximityPromptExclusivity.OnePerButton }, spot)
	prompt.Triggered:Connect(function()
		if not window.frame.Visible then
			if not seen then Ui.toast("The map", UserInputService.PreferredInput == Enum.PreferredInput.Touch and "It's in your pocket now. Tap MAP." or "It's in your pocket now. Press B any time.") end
			open()
		end
	end)
end

---------------------------------------------------------------- WHICH ROOM YOU'RE IN
local box = make("CanvasGroup", { Name = "RoomName", Size = UDim2.fromOffset(440, 86), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -14, 1, -12), BackgroundTransparency = 1, GroupTransparency = 1 }, Ui.safe)
local shrink = make("UIScale", {}, box)
local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, box)
make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.1), NumberSequenceKeypoint.new(1, 0) }) }, back)
local nameLabel = text({ Name = "Room", Size = UDim2.new(1, -20, 0, 42), Position = UDim2.fromOffset(0, 8), FontFace = Ui.TITLE, TextSize = 36, TextColor3 = Ui.BONE, TextXAlignment = Enum.TextXAlignment.Right }, box)
local underline = make("Frame", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, 52), Size = UDim2.fromOffset(0, 2), BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0 }, box)
make("UIGradient", { Transparency = NumberSequence.new(1, 0) }, underline)
local floorLabel = text({ Name = "Floor", Size = UDim2.new(1, -20, 0, 22), Position = UDim2.fromOffset(0, 58), TextSize = 17, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Right }, box)
local FLOORWORD = { house = "ground floor", attic = "upstairs", cellar = "downstairs", sub = "a long way down", yard = "outside" }
local at, writing = nil, 0
task.spawn(function() -- (the time goes by while you stand there)
	while true do
		task.wait(1)
		local rest = floorLabel.Text:match("   %-   (.+)$")
		if rest and Ui.clockWords then floorLabel.Text = Ui.clockWords() .. "   -   " .. rest end
	end
end)
local function announce(name, floor)
	writing += 1
	local n = writing
	name = name:gsub("^%l", string.upper)
	nameLabel.Text, floorLabel.Text = name, (Ui.clockWords and Ui.clockWords() .. "   -   " or "") .. floor
	nameLabel.MaxVisibleGraphemes, underline.Size = 0, UDim2.fromOffset(0, 2)
	shrink.Scale = 1
	tween(box, 0.2, { GroupTransparency = 0 })
	task.spawn(function()
		for i = 1, #name do
			if n ~= writing then return end
			nameLabel.MaxVisibleGraphemes = i
			task.wait(0.035)
		end
		tween(underline, 0.4, { Size = UDim2.fromOffset(math.min(nameLabel.TextBounds.X / Ui.scale.Scale + 40, 420), 2) })
		task.wait(2.6)
		if n ~= writing then return end
		tween(shrink, 0.5, { Scale = 0.62 })
		tween(box, 0.5, { GroupTransparency = 0.28 })
	end)
end
task.spawn(function()
	local nextPrompt = 0
	while true do
		task.wait(0.25)
		if os.clock() > nextPrompt then nextPrompt = os.clock() + 2 makePrompt() end
		if prompt then prompt.Enabled = state.inMatch end
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local on = state.inMatch and root ~= nil
		pocket.Visible = on and seen
		if not on then
			box.Visible, at = false, nil
			if not state.spectating and window.frame.Visible then window.hide(true) end
			if not state.inMatch then seen, visitedDown = false, false end
			continue
		end
		box.Visible = not state.talking and not state.tasking
		box.Position = UserInputService.PreferredInput == Enum.PreferredInput.Touch and UDim2.new(1, -14, 1, -236) or UDim2.new(1, -14, 1, -12)
		local area = Place.areaAt(root.Position)
		if area == "cellar" or area == "sub" then visitedDown = true end
		local name = Place.roomName(root.Position)
		if name and name ~= at then
			at = name
			announce(name, name == "the balcony" and "upstairs" or FLOORWORD[area] or "")
		end
	end
end)
