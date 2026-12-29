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
local RunService = game:GetService("RunService")
local W = require(RS:WaitForChild("GrandmaWearables"))
local me = Players.LocalPlayer
local make, text, button, state = Ui.make, Ui.text, Ui.button, Ui.state
local BONE, GOLD, BLOOD, INK, PAPER, BROWN, KEY = Ui.BONE, Ui.GOLD, Ui.BLOOD, Ui.INK, Ui.PAPER, Ui.BROWN, Ui.KEY
local LEFT = Enum.TextXAlignment.Left
local ENDINGS = { { "clean", "Clean Escape" }, { "sacrifice", "The Sacrifice" }, { "family", "Join the Family" }, { "burn", "Burn It Down" }, { "caught", "Caught" } }

local function badge(key) for _, b in Config.Badges do if b.key == key then return b end end end
local function owns(item)
	local p = Ui.profile
	if not p then return false end
	if item.unlock then return p.badges[item.unlock] == true end
	return item.price == 0 or p.owned[item.id] == true
end
local function count(t) local n = 0 for _ in t do n += 1 end return n end
local function clock(secs) return secs > 0 and string.format("%d:%02d", secs // 60, secs % 60) or "--" end
local function list(parent, size, position)
	local f = make("ScrollingFrame", { Size = size, Position = position or UDim2.new(), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6, ScrollBarImageColor3 = GOLD, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, parent)
	return f
end

---------------------------------------------------------------- SHOP: The Lost Property Office
local shop = Ui.window("Shop", 920, 620, "The Lost Property Office")
text({ Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, -2), TextSize = 15, TextTransparency = 0.25, Text = "Things children left behind. One careful owner." }, shop.body)
local purse = text({ Name = "Purse", Size = UDim2.fromOffset(300, 24), Position = UDim2.new(1, -300, 0, 26), TextSize = 19, TextColor3 = GOLD, TextXAlignment = Enum.TextXAlignment.Right }, shop.body)
local shelf = list(shop.body, UDim2.new(0, 500, 1, -72), UDim2.fromOffset(0, 72))
make("UIGridLayout", { CellSize = UDim2.fromOffset(156, 78), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, shelf)
make("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingTop = UDim.new(0, 3) }, shelf)

-- the window display: a dummy child, turning slowly, wearing it
local stage = make("Frame", { Position = UDim2.fromOffset(512, 58), Size = UDim2.new(1, -512, 1, -58), BackgroundColor3 = Color3.fromRGB(20, 12, 14), BorderSizePixel = 0 }, shop.body)
Ui.corner(stage, 10)
make("UIStroke", { Color = GOLD, Thickness = 2, Transparency = 0.3 }, stage)
local view = make("ViewportFrame", { Size = UDim2.new(1, 0, 1, -150), BackgroundTransparency = 1, Ambient = Color3.fromRGB(150, 130, 130), LightColor = Color3.fromRGB(255, 232, 200), LightDirection = Vector3.new(-0.5, -0.7, 0.6) }, stage)
local world = make("WorldModel", {}, view)
local eye = make("Camera", { FieldOfView = 32 }, view)
view.CurrentCamera = eye
local nameOf = text({ Size = UDim2.new(1, -16, 0, 30), Position = UDim2.new(0, 8, 1, -148), FontFace = Ui.TITLE, TextSize = 27, TextColor3 = GOLD, TextScaled = false, TextTruncate = Enum.TextTruncate.AtEnd }, stage)
local noteOf = text({ Size = UDim2.new(1, -28, 0, 40), Position = UDim2.new(0, 14, 1, -116), TextSize = 15, TextWrapped = true, TextTransparency = 0.2 }, stage)
local chosen
local buy = button({ Name = "Buy", Size = UDim2.new(1, -28, 0, 60), Position = UDim2.new(0, 14, 1, -72), FontFace = Ui.TITLE, TextSize = 30, BackgroundColor3 = BLOOD }, stage, function()
	if not chosen or not Ui.profile then return end
	if owns(chosen) then action:FireServer("wear", chosen.id)
	elseif chosen.price and Ui.profile.buttons >= chosen.price then
		action:FireServer("buy", chosen.id)
		Ui.oneShot(Config.Sounds.bell, 0.6)
	else Ui.oneShot(Config.Sounds.tap, 0.4, 0.5) end
end)

local function block(size, cf, colour, mat, round)
	local p = make("Part", { Anchored = true, Size = size, CFrame = cf, Color = colour, Material = mat or Enum.Material.SmoothPlastic }, world)
	if round then make("SpecialMesh", { MeshType = Enum.MeshType.Sphere }, p) end
	return p
end
local rigNow, dummyHead, dummyTorso
local skin, jumper, dark = Color3.fromRGB(222, 178, 146), Color3.fromRGB(86, 112, 130), Color3.fromRGB(52, 44, 48)
local function dress(item)
	world:ClearAllChildren()
	rigNow = nil
	if item.kind == "torch" then
		local c = Color3.fromRGB(table.unpack(item.colour))
		local lie = CFrame.Angles(0, math.rad(90), 0)
		local function cyl(len, d, z, colour, mat) local p = block(Vector3.new(len, d, d), CFrame.new(0, 0, z) * lie, colour, mat) p.Shape = Enum.PartType.Cylinder return p end
		cyl(2.4, 0.8, 0.5, c:Lerp(Color3.new(0, 0, 0), 0.6), Enum.Material.Metal)
		cyl(0.3, 0.95, 1.8, Color3.fromRGB(196, 160, 84), Enum.Material.Metal)
		cyl(0.8, 1.35, -1.0, c:Lerp(Color3.new(0, 0, 0), 0.45), Enum.Material.Metal)
		cyl(0.2, 1.45, -1.45, Color3.fromRGB(196, 160, 84), Enum.Material.Metal)
		cyl(0.1, 1.2, -1.56, c, Enum.Material.Neon)
		for i = 0, 4 do cyl(0.12, 0.86, -0.1 + i * 0.28, c, Enum.Material.SmoothPlastic) end
		for i = 1, 3 do local p = cyl(0.5, 1.2 + i * 0.55, -1.7 - i * 0.55, c, Enum.Material.Neon) p.Transparency = 0.78 + i * 0.05 end
		return
	end
	dummyTorso = CFrame.new(0, 0, 0)
	dummyHead = CFrame.new(0, 1.4, 0)
	block(Vector3.new(1.5, 1.55, 0.85), dummyTorso, jumper, Enum.Material.Fabric)
	block(Vector3.new(1.2, 1.2, 1.2), dummyHead, skin, nil, true)
	block(Vector3.new(1.26, 0.7, 1.26), dummyHead * CFrame.new(0, 0.3, 0.07), Color3.fromRGB(92, 60, 40), Enum.Material.Fabric, true)
	for _, x in { -1, 1 } do
		block(Vector3.new(0.13, 0.17, 0.08), dummyHead * CFrame.new(x * 0.2, 0.04, -0.58), Color3.fromRGB(26, 20, 22), nil, true)
		block(Vector3.new(0.45, 1.4, 0.5), CFrame.new(x * 1.0, -0.02, 0) * CFrame.Angles(0, 0, x * 0.1), jumper, Enum.Material.Fabric)
		block(Vector3.new(0.36, 0.36, 0.36), CFrame.new(x * 1.07, -0.82, 0), skin, nil, true)
		block(Vector3.new(0.58, 1.4, 0.62), CFrame.new(x * 0.36, -1.47, 0), dark)
		block(Vector3.new(0.62, 0.3, 0.85), CFrame.new(x * 0.36, -2.3, -0.1), Color3.fromRGB(40, 24, 20))
	end
	block(Vector3.new(0.3, 0.07, 0.07), dummyHead * CFrame.new(0, -0.24, -0.57), Color3.fromRGB(150, 70, 66))
	rigNow = W.build(item.id)
	if rigNow then rigNow.model.Parent = world end
end
RunService.RenderStepped:Connect(function(dt)
	if not shop.frame.Visible or not chosen then return end
	local t = os.clock()
	if rigNow then
		W.pose(rigNow, { Head = dummyHead, Torso = dummyTorso, Floor = -2.45 }, 1, t, { speed = 3, dt = dt, world = world })
		local a = t * 0.6
		eye.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * 8.6, 1.4, math.cos(a) * -8.6), Vector3.new(0, 0.3, 0))
	else
		local a = math.sin(t * 0.5) * 1.2 + 1.9
		eye.CFrame = CFrame.lookAt(Vector3.new(math.sin(a) * 11, 3, math.cos(a) * -11), Vector3.new(0, 0, -0.4))
	end
end)

local cards, shelfNow = {}, "head"
local SHELVES = { { "head", "Heads" }, { "back", "Backs" }, { "pet", "Followers" }, { "torch", "Torches" } }
local tabs = {}
local function shelfOf(item) return item.kind == "torch" and "torch" or item.shelf or "head" end
local function drawShop()
	local p = Ui.profile
	if not p then return end
	purse.Text = p.buttons .. " Buttons"
	for _, item in Config.Shop do
		local c, mine = cards[item.id], owns(item)
		local on = p.equipped[item.kind] == item.id
		c.button.Visible = shelfOf(item) == shelfNow
		c.price.Text = on and "WEARING" or mine and "yours" or (item.price and item.price .. " B" or "badge")
		c.price.TextColor3 = on and INK or mine and Color3.fromRGB(160, 230, 150) or GOLD
		c.button.BackgroundColor3 = on and GOLD or (chosen == item and Color3.fromRGB(110, 46, 40) or KEY)
		c.name.TextColor3 = on and INK or BONE
	end
	for key, b in tabs do
		b.BackgroundColor3 = key == shelfNow and GOLD or KEY
		b.TextColor3 = key == shelfNow and INK or BONE
	end
	if chosen then
		local mine, on = owns(chosen), p.equipped[chosen.kind] == chosen.id
		nameOf.Text = chosen.name
		noteOf.Text = chosen.unlock and not mine and ("Badge: " .. badge(chosen.unlock).how) or chosen.note or ""
		local can = mine or (chosen.price and p.buttons >= chosen.price)
		buy.Text = mine and (on and (chosen.kind == "hat" and "WEARING - take off" or "WEARING") or "WEAR IT") or (chosen.price and "BUY  " .. chosen.price or "LOCKED")
		buy.TextSize = #buy.Text > 12 and 22 or 30
		buy.BackgroundColor3 = on and Color3.fromRGB(70, 100, 60) or can and BLOOD or Color3.fromRGB(50, 42, 42)
		buy.TextTransparency = can and 0 or 0.4
	end
end
local function choose(item)
	chosen = item
	dress(item)
	drawShop()
end
for i, item in Config.Shop do
	local b = button({ Name = item.id, LayoutOrder = i }, shelf, function() choose(item) end)
	local nameLabel = text({ Size = UDim2.new(1, -16, 0, 40), Position = UDim2.fromOffset(8, 8), TextSize = 16, TextWrapped = true, Text = item.name }, b)
	local price = text({ Size = UDim2.new(1, -16, 0, 20), Position = UDim2.new(0, 8, 1, -28), TextSize = 15, TextStrokeTransparency = 1 }, b)
	if item.colour then
		local dot = make("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 10, 1, -25), BackgroundColor3 = Color3.fromRGB(table.unpack(item.colour)), BorderSizePixel = 0 }, b)
		Ui.corner(dot, UDim.new(1, 0))
	end
	cards[item.id] = { button = b, name = nameLabel, price = price }
end
for i, s in SHELVES do
	tabs[s[1]] = button({ Name = "Shelf" .. s[1], Size = UDim2.fromOffset(118, 36), Position = UDim2.fromOffset((i - 1) * 124, 26), Text = s[2], TextSize = 18 }, shop.body, function()
		shelfNow = s[1]
		for _, item in Config.Shop do if shelfOf(item) == shelfNow then choose(item) break end end
	end)
end
for _, item in Config.Shop do if item.id == "hat_party" then choose(item) end end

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
	local out = { gold("ENDINGS  " .. count(p.endings) .. "/5") }
	for _, e in ENDINGS do table.insert(out, p.endings[e[1]] and e[2] or dim("? ? ?")) end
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
local function open(name)
	if not Ui.profile or state.title then return end
	for n, w in windows do if n ~= name then w.hide(true) end end
	local w = windows[name]
	if w.frame.Visible then w.hide() else w.show() end
end
local menu = make("Frame", { Name = "Menu", Size = UDim2.fromOffset(190, 270), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 22, 0.52, 0), BackgroundTransparency = 1 }, Ui.safe)
make("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, menu)
local money = text({ Name = "Money", Size = UDim2.new(1.4, 0, 0, 34), FontFace = Ui.TITLE, TextSize = 28, TextColor3 = GOLD, TextXAlignment = LEFT }, menu)
for i, b in { { "shop", "Lost Property" }, { "stats", "Stats" }, { "ledger", "Ledger" }, { "settings", "Settings" } } do
	button({ Name = b[1], LayoutOrder = i, Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = i == 1 and Color3.fromRGB(128, 30, 30) or Color3.fromRGB(60, 40, 36), FontFace = Ui.TITLE, Text = b[2], TextSize = 26 }, menu, function() open(b[1]) end)
end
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
local back = button({ Name = "Revive", Size = UDim2.fromOffset(420, 54), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 96), BackgroundColor3 = GOLD, TextColor3 = INK, TextSize = 22 }, dead.body, function()
	action:FireServer("revive")
	dead.hide(true)
end)
button({ Name = "Watch", Size = UDim2.fromOffset(420, 46), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 164), Text = "Stay out" }, dead.body, function() dead.hide() end)

local deadId = 0
dead.onClose = function() action:FireServer("giveup") end

remote.OnClientEvent:Connect(function(kind, a, b, c, secs)
	if kind == "menu" then
		if windows[a] and not windows[a].frame.Visible then open(a) end
	elseif kind == "died" then
		back.Visible = b
		back.Text = "Come back once for " .. a .. " Buttons"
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
	money.Text = p.buttons .. " Buttons"
	drawShop()
	drawStats()
	drawLedger()
end)
action:FireServer("ready")
