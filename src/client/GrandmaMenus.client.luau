-- MENUS: the shop, your stats, the ledger, settings, and the "you're out" window
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local remote = RS:WaitForChild("GrandmaEvent")
local action = RS:WaitForChild("GrandmaAction")
local profileRemote = RS:WaitForChild("GrandmaProfile")
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, text, button, state = Ui.make, Ui.text, Ui.button, Ui.state
local BONE, GOLD, BLOOD, INK, PAPER, BROWN, KEY = Ui.BONE, Ui.GOLD, Ui.BLOOD, Ui.INK, Ui.PAPER, Ui.BROWN, Ui.KEY
local LEFT = Enum.TextXAlignment.Left

local function count(t) local n = 0 for _ in t do n += 1 end return n end
local function clock(secs) return secs > 0 and string.format("%d:%02d", secs // 60, secs % 60) or "--" end
local function list(parent, size, position)
	local f = make("ScrollingFrame", { Size = size, Position = position or UDim2.new(), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = GOLD, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, parent)
	return f
end

---------------------------------------------------------------- SHOP: The Lost Property Office (all in GrandmaStall)
local Stall = require(script.Parent:WaitForChild("GrandmaStall"))
local shop = Stall.window

---------------------------------------------------------------- STATS, BADGES AND ENDINGS
local stats = Ui.window("Stats", 860, 600, "Your Stats")
local numbers = text({ Size = UDim2.new(0.42, 0, 1, 0), TextSize = 20, LineHeight = 1.35, RichText = true, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top }, stats.body)
local badgeList = list(stats.body, UDim2.new(0.56, 0, 1, 0), UDim2.fromScale(0.44, 0))
local badgeText = text({ Size = UDim2.new(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 18, LineHeight = 1.3, RichText = true, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top }, badgeList)
local boardLabel
local function gold(s) return '<font color="#c9a45c">' .. s .. "</font>" end
local function dim(s) return '<font transparency="0.5">' .. s .. "</font>" end
local function drawStats()
	local p = Ui.profile
	local s = p.stats
	local rows = {
		{ "Buttons", p.buttons }, { "Games played", s.runs }, { "Escapes", s.escapes }, { "Times taken", s.deaths },
		{ "Survival", s.runs > 0 and math.floor(s.escapes / s.runs * 100) .. "%" or "--" }, { "Fastest escape", clock(s.best) },
		{ "Tasks done", s.tasks }, { "Perfect tasks", s.perfect }, { "Friends freed", s.saves }, { "Revives used", s.revives }, { "Minutes played", s.playtime },
	}
	local lines, short = {}, {}
	for i, r in rows do
		table.insert(lines, r[1] .. "   " .. gold(r[2]))
		if i <= 7 then table.insert(short, r[1] .. "   " .. gold(r[2])) end
	end
	if not p.saving then table.insert(lines, "\n" .. dim("Saving is off right now, so these reset when you leave.")) end
	numbers.Text = table.concat(lines, "\n")
	local out, found = {}, 0
	for _, e in Config.Endings do
		local got = p.endings[e.key]
		if got then found += 1 end
		table.insert(out, got and e.title or dim("? ? ?"))
	end
	table.insert(out, 1, gold("ENDINGS  " .. found .. "/" .. #Config.Endings))
	table.insert(out, "\n" .. gold("BADGES  " .. count(p.badges) .. "/" .. #Config.Badges))
	for _, b in Config.Badges do table.insert(out, p.badges[b.key] and b.name or dim(b.name .. ": " .. b.how)) end
	badgeText.Text = table.concat(out, "\n")
	if boardLabel then boardLabel.Text = gold(me.DisplayName) .. "\n\n" .. table.concat(short, "\n") end
end
task.spawn(function() -- the board in the garden shows YOUR numbers to you
	local boards = map:WaitForChild("Lobby"):WaitForChild("Boards", 60)
	local face = boards and boards:WaitForChild("MyStats", 30) and boards.MyStats:WaitForChild("Face", 30)
	local escapes = boards and boards:FindFirstChild("Escapes")
	local other = escapes and escapes.Face:WaitForChild("Gui", 30)
	if not face or not other then return end
	local sg = other:Clone()
	sg.Title.Text, sg.Rows.Text = "Your Stats", ""
	sg.Adornee = face
	sg.Face = Enum.NormalId[face:GetAttribute("Side") or "Front"] -- the side people look at
	sg.Parent = me.PlayerGui
	boardLabel = sg.Rows
	if Ui.profile then drawStats() end
end)

---------------------------------------------------------------- THE LEDGER
local ledger = Ui.window("Ledger", 760, 600, "The Ledger")
local ledgerTop = text({ Size = UDim2.new(1, 0, 0, 26), TextSize = 18, TextColor3 = GOLD }, ledger.body)
local ledgerList = list(ledger.body, UDim2.new(1, 0, 1, -36), UDim2.fromOffset(0, 36))
local ledgerText = text({ Size = UDim2.new(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = 19, LineHeight = 1.25, RichText = true, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top }, ledgerList)
local function drawLedger()
	local p, out = Ui.profile, {}
	for _, e in Config.Ledger do
		local has = p.ledger["n" .. e[1]]
		table.insert(out, has and gold(e[1] .. "  " .. e[2]) .. "\n" .. e[3] or dim(e[1] .. "  ? ? ?"))
	end
	ledgerTop.Text = count(p.ledger) .. " of " .. #Config.Ledger .. " call items found. Three are hidden in every game."
	ledgerText.Text = table.concat(out, "\n\n")
end

---------------------------------------------------------------- SETTINGS
local settings = Ui.window("Settings", 640, 600, "Settings")
local sliders, toggles = {}, {}
local dragging
local function apply()
	UserInputService.MouseDeltaSensitivity = Ui.settings.sens
	Ui.applyVolumes()
end
local function drawSettings()
	for key, s in sliders do
		local v = Ui.settings[key]
		if type(v) ~= "number" then v = s.hi == 1 and 1 or 1 end
		local u = math.clamp((v - s.lo) / (s.hi - s.lo), 0, 1)
		s.knob.Position = UDim2.fromScale(u, 0.5)
		s.fill.Size = UDim2.fromScale(u, 1)
		s.value.Text = s.hi == 1 and math.floor(v * 100 + 0.5) .. "%" or string.format("%.2f", v)
	end
	for key, b in toggles do
		local on = Ui.settings[key] ~= false
		b.Text, b.BackgroundColor3 = on and "ON" or "OFF", on and GOLD or KEY
		b.TextColor3 = on and INK or BONE
	end
	apply()
end
local function setSlider(key, v)
	local s = sliders[key]
	Ui.settings[key] = math.clamp(math.floor(v * 20 + 0.5) / 20, s.lo, s.hi)
	drawSettings()
end
for i, d in { { "volMaster", "Master volume", 0, 1 }, { "volMusic", "Music", 0, 1 }, { "volVoices", "Voices", 0, 1 }, { "volEffects", "Sound effects", 0, 1 }, { "sens", "Mouse speed", 0.1, 3 } } do
	local key, y = d[1], (i - 1) * 54
	text({ Size = UDim2.fromOffset(190, 40), Position = UDim2.fromOffset(6, y), TextSize = 20, TextXAlignment = LEFT, Text = d[2] }, settings.body)
	button({ Name = key .. "Less", Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(196, y + 2), Text = "-", TextSize = 24 }, settings.body, function()
		setSlider(key, Ui.settings[key] - (d[4] - d[3]) / 10) action:FireServer("set", key, Ui.settings[key])
	end)
	local bar = button({ Name = key, Size = UDim2.fromOffset(230, 14), Position = UDim2.fromOffset(248, y + 13), BackgroundColor3 = INK, AutoButtonColor = false, Selectable = false }, settings.body)
	local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = BLOOD, BorderSizePixel = 0 }, bar)
	Ui.corner(fill, 6)
	local knob = make("Frame", { Name = "Knob", Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(236, 225, 196), BorderSizePixel = 0, ZIndex = 2 }, bar)
	Ui.corner(knob, UDim.new(1, 0))
	make("UIStroke", { Color = BLOOD, Thickness = 4 }, knob)
	button({ Name = key .. "More", Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(494, y + 2), Text = "+", TextSize = 24 }, settings.body, function()
		setSlider(key, Ui.settings[key] + (d[4] - d[3]) / 10) action:FireServer("set", key, Ui.settings[key])
	end)
	local value = text({ Size = UDim2.fromOffset(60, 40), Position = UDim2.fromOffset(532, y), TextSize = 18, TextColor3 = GOLD }, settings.body)
	sliders[key] = { bar = bar, knob = knob, fill = fill, value = value, lo = d[3], hi = d[4] }
	bar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = key
			setSlider(key, d[3] + (i.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X * (d[4] - d[3]))
		end
	end)
end
for i, t in { { "shakeOn", "Camera shake" }, { "flashes", "Lightning flashes" }, { "bob", "Camera bob" } } do
	local y = 280 + (i - 1) * 52
	text({ Size = UDim2.fromOffset(240, 40), Position = UDim2.fromOffset(6, y), TextSize = 20, TextXAlignment = LEFT, Text = t[2] }, settings.body)
	toggles[t[1]] = button({ Name = t[1], Size = UDim2.fromOffset(120, 40), Position = UDim2.fromOffset(248, y) }, settings.body, function()
		Ui.settings[t[1]] = Ui.settings[t[1]] == false
		action:FireServer("set", t[1], Ui.settings[t[1]])
		drawSettings()
		if t[1] == "shakeOn" then Ui.shake(0.5, 0.4) end
	end)
end
text({ Size = UDim2.new(1, 0, 0, 46), Position = UDim2.fromOffset(6, 440), TextSize = 15, TextWrapped = true, TextXAlignment = LEFT, TextTransparency = 0.3, Text = "Shift run   |   C crouch   |   E use   |   F hide   |   N notes   |   B map   |   M this menu" }, settings.body)
UserInputService.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local s = sliders[dragging]
		setSlider(dragging, s.lo + (i.Position.X - s.bar.AbsolutePosition.X) / s.bar.AbsoluteSize.X * (s.hi - s.lo))
	end
end)
UserInputService.InputEnded:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		action:FireServer("set", dragging, Ui.settings[dragging])
		dragging = nil
	end
end)
drawSettings()

---------------------------------------------------------------- THE LOBBY BUTTONS
local windows = { shop = shop, stats = stats, ledger = ledger, settings = settings }
local function open(name, tab)
	if not Ui.profile or state.title then return end
	for n, w in windows do if n ~= name then w.hide(true) end end
	local w = windows[name]
	if w.frame.Visible then w.hide() elseif name == "shop" then Stall.go(tab or "today") else w.show() end
end
local menu = make("Frame", { Name = "Menu", Size = UDim2.fromOffset(232, 330), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 22, 0.5, 0), BackgroundTransparency = 1 }, Ui.safe)
make("UIListLayout", { Padding = UDim.new(0, 11), SortOrder = Enum.SortOrder.LayoutOrder }, menu)
local plate = make("Frame", { Name = "Purse", LayoutOrder = 0, Size = UDim2.fromOffset(232, 50), BackgroundColor3 = INK, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, menu)
Ui.corner(plate, UDim.new(1, 0))
make("UIStroke", { Color = GOLD, Thickness = 2, Transparency = 0.25 }, plate)
local money = Ui.money(plate, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0) }, 32)
local lids = {}
for i, b in { { "shop", "Lost Property", Color3.fromRGB(150, 34, 38), 64 }, { "stats", "Stats", Color3.fromRGB(46, 78, 80), 50 }, { "ledger", "Ledger", Color3.fromRGB(96, 62, 38), 50 }, { "settings", "Settings", Color3.fromRGB(62, 54, 66), 50 } } do
	lids[b[1]] = button({ Name = b[1], Look = i == 1 and "big" or nil, LayoutOrder = i, Size = UDim2.fromOffset(232, b[4]), BackgroundColor3 = b[3], FontFace = Ui.TITLE, Text = b[2], TextSize = i == 1 and 25 or 26 }, menu, function() open(b[1]) end)
end
local gift = text({ Name = "Gift", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -8, 0, 2), Size = UDim2.fromOffset(92, 27), Rotation = 7, FontFace = Ui.TITLE, TextSize = 18, TextColor3 = INK, TextStrokeTransparency = 1, BackgroundTransparency = 0, BackgroundColor3 = Color3.fromRGB(150, 232, 130), Text = "FREE TIN!", ZIndex = 5, Visible = false }, lids.shop)
Ui.corner(gift, 8)
make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = INK, Thickness = 2 }, gift)
local function drawGift()
	local n = Stall.waiting()
	gift.Visible = n > 0
	gift.Text = n > 1 and n .. " TO OPEN" or "FREE TIN!"
end
task.spawn(function() while true do task.wait(1.1) if gift.Visible and menu.Visible then Ui.tween(gift, 0.5, { Rotation = gift.Rotation > 0 and -5 or 7 }, Enum.EasingStyle.Back) end if Ui.profile then drawGift() end end end)
local function showMenu() menu.Visible = not state.title and not state.cine and me:GetAttribute("InMatch") == nil and me:GetAttribute("Captured") == nil and not state.spectating and not state.ending end
me:GetAttributeChangedSignal("InMatch"):Connect(function()
	showMenu()
	for _, w in windows do w.hide(true) end
end)
task.spawn(function() while true do showMenu() task.wait(0.5) end end)
UserInputService.InputBegan:Connect(function(i, typing)
	if not typing and i.KeyCode == Enum.KeyCode.M or i.KeyCode == Enum.KeyCode.ButtonSelect then open("settings") end
end)

---------------------------------------------------------------- YOU'RE OUT
local dead = Ui.window("Dead", 560, 330, "She Got You")
local deadWords = text({ Size = UDim2.new(1, 0, 0, 80), TextSize = 21, TextWrapped = true }, dead.body)
local back = button({ Name = "Revive", Look = "big", Size = UDim2.fromOffset(430, 60), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 92), BackgroundColor3 = GOLD, TextColor3 = INK }, dead.body, function()
	action:FireServer("revive")
	dead.hide(true)
end)
local backRow = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -3), Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1 }, back)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 14) }, backRow)
text({ LayoutOrder = 1, Size = UDim2.fromOffset(0, 40), AutomaticSize = Enum.AutomaticSize.X, FontFace = Ui.TITLE, TextSize = 28, TextColor3 = INK, TextStrokeTransparency = 1, Text = "Come back once" }, backRow)
local pill = make("Frame", { LayoutOrder = 2, Size = UDim2.fromOffset(0, 38), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = INK, BackgroundTransparency = 0.12, BorderSizePixel = 0 }, backRow)
Ui.corner(pill, UDim.new(1, 0))
make("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 15) }, pill)
local backPrice = Ui.money(pill, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5) }, 26)
button({ Name = "Watch", Size = UDim2.fromOffset(430, 46), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 168), Text = "Stay out" }, dead.body, function() dead.hide() end)

local deadId = 0
dead.onClose = function() action:FireServer("giveup") end

remote.OnClientEvent:Connect(function(kind, a, b, c, secs)
	if kind == "menu" then
		if windows[a] and not windows[a].frame.Visible then open(a, b) end
	elseif kind == "died" then
		back.Visible = b
		backPrice.set(a)
		deadWords.Text = b and "You have " .. c .. " Buttons. If you come back you'll be weaker, and there's no second time." or (c < a and "Coming back costs " .. a .. " Buttons and you have " .. c .. "." or "You've already come back once. That's your lot.")
		deadId += 1
		local id = deadId
		task.wait(1.8)
		if id ~= deadId then return end
		dead.title.Text = "She Got You"
		dead.show()
		for left = b and secs or 0, 1, -1 do -- playing alone? the game is waiting for you
			dead.title.Text = "She Got You  (" .. left .. ")"
			task.wait(1)
			if id ~= deadId or not dead.frame.Visible then return end
		end
		if b and secs then dead.hide() end
	elseif kind == "clear" or kind == "ending" or kind == "revived" then
		deadId += 1
		dead.hide(true)
	end
end)

---------------------------------------------------------------- YOUR SAVE ARRIVING
profileRemote.OnClientEvent:Connect(function(p)
	local first = Ui.profile == nil
	Ui.profile = p
	if first then for k, v in p.settings or {} do Ui.settings[k] = v end drawSettings() end
	money.set(p.buttons, not first)
	Stall.draw()
	drawGift()
	drawStats()
	drawLedger()
end)
action:FireServer("ready")
