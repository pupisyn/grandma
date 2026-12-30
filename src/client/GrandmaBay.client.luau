-- GETTING ON THE BUS: step into a bay, the camera swings round to look at you all in a row, and up comes your ticket:
-- how hard it is, what you could win, how many of you, and when to go. The server keeps the list (bottom of GrandmaServer).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local Show = require(RS:WaitForChild("GrandmaShow"))
local remote, action = RS:WaitForChild("GrandmaEvent"), RS:WaitForChild("GrandmaAction")
local lobby = workspace:WaitForChild("GrandmaGame"):WaitForChild("Lobby")
local me = Players.LocalPlayer
local make, text, button, corner, state = Ui.make, Ui.text, Ui.button, Ui.corner, Ui.state
local V = Vector3.new
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local INK, PAPER, BROWN, WHITE = rgb(48, 26, 24), Ui.PAPER, Ui.BROWN, Color3.new(1, 1, 1)
local LEFT = Enum.TextXAlignment.Left
local MODES = {
	NORMAL = { colour = rgb(56, 124, 84), name = "NORMAL", line = "She's having one of her good days. Mostly.", speed = 2, ears = 2 },
	HARD = { colour = rgb(206, 116, 34), name = "HARD", line = "She's off her food, and her knitting's getting longer.", speed = 3, ears = 4, crate = "storm", prize = "Storm Crate" },
	NIGHTMARE = { colour = rgb(176, 26, 34), name = "NIGHTMARE", line = "That isn't Grandma.", speed = 4, ears = 5, crate = "nightmare", prize = "Nightmare Crate" },
	TORMENT = { colour = rgb(26, 14, 16), name = "TORMENT", line = "Three things wrong with each of you. Nobody has EVER come back.", speed = 5, ears = 5, crate = "nightmare", prize = "5 Nightmare Crates" },
}
local GREEN = rgb(64, 142, 78)

---------------------------------------------------------------- THE TICKET
local holder = make("Frame", { Name = "Bay", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 9, Visible = false }, Ui.gui)
local bars = {}
for i = 0, 1 do bars[i + 1] = make("Frame", { AnchorPoint = Vector2.new(0, i), Position = UDim2.fromScale(0, i), Size = UDim2.new(1, 0, 0, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, holder) end
local ticket = make("Frame", { Name = "Ticket", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 520, 0.5, 0), Size = UDim2.fromOffset(446, 716), BackgroundColor3 = PAPER, BorderSizePixel = 0 }, holder)
local scale = make("UIScale", {}, ticket)
corner(ticket, 14)
make("UIGradient", { Rotation = 70, Color = ColorSequence.new(WHITE, rgb(206, 190, 160)) }, ticket)
make("UIStroke", { Color = rgb(40, 22, 18), Thickness = 3 }, ticket)
for i = 0, 15 do corner(make("Frame", { Name = "Hole", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0, 24 + i * 44), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = rgb(40, 22, 18), BorderSizePixel = 0 }, ticket), UDim.new(1, 0)) end
local band = make("Frame", { Position = UDim2.fromOffset(18, 14), Size = UDim2.new(1, -32, 0, 92), BackgroundColor3 = INK, BorderSizePixel = 0 }, ticket)
corner(band, 9)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(WHITE, rgb(150, 140, 140)) }, band)
local function line(parent, props) local p = { TextColor3 = INK, TextStrokeTransparency = 1, TextXAlignment = LEFT } for k, v in props do p[k] = v end return text(p, parent) end
local bayNo = line(band, { Position = UDim2.fromOffset(16, 8), Size = UDim2.fromOffset(250, 20), TextSize = 16, TextColor3 = PAPER })
local title = line(band, { Position = UDim2.fromOffset(14, 26), Size = UDim2.fromOffset(300, 60), FontFace = Ui.TITLE, TextSize = 54, TextColor3 = WHITE })
local clock = make("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(72, 72), BackgroundColor3 = PAPER, BorderSizePixel = 0 }, band)
corner(clock, UDim.new(1, 0))
local ring = make("UIStroke", { Color = Ui.GOLD, Thickness = 5 }, clock)
local secs = line(clock, { Size = UDim2.new(1, 0, 0, 44), Position = UDim2.fromOffset(0, 8), FontFace = Ui.TITLE, TextSize = 36, TextXAlignment = Enum.TextXAlignment.Center })
local secsWord = line(clock, { Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 48), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center, Text = "seconds" })
local about = line(ticket, { Position = UDim2.fromOffset(26, 114), Size = UDim2.new(1, -44, 0, 44), TextSize = 19, TextWrapped = true })

-- how bad it is, in buttons
local gauges = {}
for i, g in { { "speed", "How fast she is" }, { "ears", "How well she hears" }, { "regulars", "Regulars about" } } do
	local y = 160 + (i - 1) * 31
	line(ticket, { Position = UDim2.fromOffset(26, y), Size = UDim2.fromOffset(210, 28), TextSize = 17, Text = g[2] })
	gauges[g[1]] = {}
	for k = 1, 5 do
		local spot = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(256 + k * 32, y + 14), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = rgb(150, 132, 106), BackgroundTransparency = 0.45, BorderSizePixel = 0 }, ticket)
		corner(spot, UDim.new(1, 0))
		gauges[g[1]][k] = { spot = spot, coin = Ui.coin(25, spot, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Colour = rgb(206, 60, 56), Thread = rgb(250, 236, 206) }) }
	end
end
local prizes = make("Frame", { Position = UDim2.fromOffset(18, 258), Size = UDim2.new(1, -32, 0, 82), BackgroundColor3 = rgb(74, 42, 34), BorderSizePixel = 0 }, ticket)
corner(prizes, 9)
local coin = Ui.coin(46, prizes, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 16, 0.5, 0) })
local pay = line(prizes, { Position = UDim2.fromOffset(74, 14), Size = UDim2.fromOffset(110, 32), FontFace = Ui.TITLE, TextSize = 32, TextColor3 = Ui.GOLD })
line(prizes, { Position = UDim2.fromOffset(74, 46), Size = UDim2.fromOffset(110, 20), TextSize = 15, TextColor3 = PAPER, Text = "Buttons" })
local crateView = Show.view({ Position = UDim2.fromOffset(178, -10), Size = UDim2.fromOffset(110, 96) }, prizes)
local crateStage = Show.stage(crateView)
local crateName = line(prizes, { Position = UDim2.fromOffset(286, 12), Size = UDim2.fromOffset(124, 38), FontFace = Ui.TITLE, TextSize = 19, LineHeight = 0.9, TextWrapped = true, TextColor3 = Ui.GOLD })
local crateHow = line(prizes, { Position = UDim2.fromOffset(286, 50), Size = UDim2.fromOffset(124, 20), TextSize = 14, TextColor3 = PAPER, Text = "if you escape" })

line(ticket, { Position = UDim2.fromOffset(26, 350), Size = UDim2.fromOffset(200, 26), FontFace = Ui.TITLE, TextSize = 23, Text = "Who's coming?" })
local count = line(ticket, { Position = UDim2.fromOffset(300, 350), Size = UDim2.fromOffset(124, 26), FontFace = Ui.TITLE, TextSize = 23, TextXAlignment = Enum.TextXAlignment.Right })
local seats = {}
for i = 1, 4 do
	local f = make("Frame", { Position = UDim2.fromOffset(24 + (i - 1) * 101, 380), Size = UDim2.fromOffset(94, 112), BackgroundColor3 = rgb(74, 42, 34), BorderSizePixel = 0 }, ticket)
	corner(f, 9)
	local edge = make("UIStroke", { Color = BROWN, Thickness = 2 }, f)
	local v = Show.view({ Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 1, -26) }, f)
	local name = line(f, { Position = UDim2.new(0, 3, 1, -23), Size = UDim2.new(1, -6, 0, 20), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = PAPER })
	local empty = line(f, { Size = UDim2.new(1, 0, 1, -24), FontFace = Ui.TITLE, TextSize = 46, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = rgb(140, 100, 80), Text = "?" })
	local set = make("Frame", { Name = "Ready", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.new(1, -12, 0, 20), BackgroundColor3 = GREEN, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, f)
	corner(set, 5)
	line(set, { Size = UDim2.fromScale(1, 1), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = WHITE, Text = "READY", ZIndex = 5 })
	seats[i] = { frame = f, edge = edge, view = v, name = name, empty = empty, grow = make("UIScale", {}, f), stage = nil, who = nil, set = set }
end
local roomFor = line(ticket, { Position = UDim2.fromOffset(26, 504), Size = UDim2.fromOffset(150, 40), TextSize = 18, Text = "Room for" })
local sizes = {}
for n = 1, 4 do sizes[n] = button({ Name = "Size" .. n, Position = UDim2.fromOffset(122 + (n - 1) * 77, 502), Size = UDim2.fromOffset(69, 44), FontFace = Ui.TITLE, TextSize = 25, Text = tostring(n) }, ticket, function() action:FireServer("bay", "size", n) end) end
local packer = button({ Name = "Bag", Position = UDim2.fromOffset(22, 556), Size = UDim2.fromOffset(406, 44), FontFace = Ui.TITLE, TextSize = 23, BackgroundColor3 = rgb(112, 66, 40), Text = "PACK YOUR BAG" }, ticket)
local go = button({ Name = "Go", Look = "big", Position = UDim2.fromOffset(22, 614), Size = UDim2.fromOffset(262, 74), FontFace = Ui.TITLE, TextSize = 30, BackgroundColor3 = Ui.BLOOD, Text = "I'M READY" }, ticket, function() action:FireServer("bay", "ready") end)
local off = button({ Name = "Off", Position = UDim2.fromOffset(296, 614), Size = UDim2.fromOffset(132, 74), FontFace = Ui.TITLE, TextSize = 23, BackgroundColor3 = rgb(74, 62, 66), Text = "GET OFF" }, ticket, function() action:FireServer("bay", "off") end)

---------------------------------------------------------------- PACK YOUR BAG: spend a few Buttons and take something with you (Config.Bag)
local case = make("Frame", { Name = "BagPanel", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -490, 0.5, 0), Size = UDim2.fromOffset(500, 596), BackgroundColor3 = rgb(104, 60, 38), BorderSizePixel = 0, Visible = false }, holder)
local caseScale = make("UIScale", {}, case)
corner(case, 22)
make("UIGradient", { Rotation = 80, Color = ColorSequence.new(WHITE, rgb(150, 130, 120)) }, case)
make("UIStroke", { Color = rgb(40, 22, 18), Thickness = 4 }, case)
local handle = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(120, 26), BackgroundTransparency = 1 }, case)
corner(handle, 12)
make("UIStroke", { Color = rgb(60, 34, 24), Thickness = 8 }, handle)
for _, x in { 0.2, 0.8 } do make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(x, 0), Size = UDim2.new(0, 26, 1, 0), BackgroundColor3 = rgb(70, 38, 26), BackgroundTransparency = 0.35, BorderSizePixel = 0 }, case) end -- the straps
local inside = make("Frame", { Position = UDim2.fromOffset(14, 14), Size = UDim2.new(1, -28, 1, -28), BackgroundColor3 = rgb(44, 26, 26), BorderSizePixel = 0 }, case)
corner(inside, 14)
line(inside, { Position = UDim2.fromOffset(16, 8), Size = UDim2.new(1, -150, 0, 34), FontFace = Ui.TITLE, TextSize = 30, TextColor3 = Ui.GOLD, Text = "Pack your bag" })
line(inside, { Position = UDim2.fromOffset(16, 40), Size = UDim2.new(1, -32, 0, 20), TextSize = 14, TextColor3 = PAPER, Text = "Take two things. Changed your mind? You get your Buttons back." })
local purse = Ui.money(inside, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8) }, 24)
local packs = {}
local function drawBag()
	local p = Ui.profile
	if not p then return end
	local n = p.bag and #p.bag or 0
	packer.Text = "PACK YOUR BAG   " .. n .. "/" .. Config.BagSize
	purse.set(p.buttons)
	for _, c in packs do
		local on = p.bag and table.find(p.bag, c.kind) ~= nil
		c.edge.Color, c.edge.Thickness = on and Ui.GOLD or rgb(96, 62, 50), on and 4 or 2
		c.stamp.Visible = on
		c.price.frame.Visible = not on
		local can = on or n < Config.BagSize and p.buttons >= c.cost
		c.name.TextTransparency, c.about.TextTransparency, c.view.ImageTransparency = can and 0 or 0.5, can and 0 or 0.6, can and 0 or 0.55
	end
end
for i, b in Config.Bag do
	local card = button({ Name = b.kind, Look = "plain", Position = UDim2.fromOffset(12 + (i - 1) % 2 * 228, 68 + (i - 1) // 2 * 98), Size = UDim2.fromOffset(220, 92), BackgroundColor3 = rgb(74, 44, 38) }, inside, function() action:FireServer("pack", b.kind) end)
	local edge = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = BROWN, Thickness = 2 }, card)
	local v = Show.itemIcon(b.kind, { Position = UDim2.fromOffset(4, 6), Size = UDim2.fromOffset(66, 66) }, card)
	local name = line(card, { Position = UDim2.fromOffset(74, 5), Size = UDim2.new(1, -78, 0, 20), FontFace = Ui.TITLE, TextSize = 18, TextColor3 = Ui.GOLD, Text = b.name })
	local words = line(card, { Position = UDim2.fromOffset(74, 26), Size = UDim2.new(1, -80, 0, 58), TextSize = 12, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = PAPER, Text = b.text })
	local price = Ui.money(card, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0, 37, 1, -5) }, 15)
	price.set(b.price)
	local stamp = line(card, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0, 37, 1, -4), Size = UDim2.fromOffset(66, 18), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = rgb(150, 232, 130), Text = "PACKED", Visible = false })
	table.insert(packs, { kind = b.kind, cost = b.price, edge = edge, view = v, name = name, about = words, price = price, stamp = stamp })
end
packer.Activated:Connect(function() case.Visible = not case.Visible drawBag() if case.Visible then case.Rotation = -4 Ui.tween(case, 0.3, { Rotation = 0 }, Enum.EasingStyle.Back) end end)
RS:WaitForChild("GrandmaProfile").OnClientEvent:Connect(function() task.defer(drawBag) end)

---------------------------------------------------------------- FILLING IT IN
local now, ends, seen = nil, 0, {}
local function fill(info)
	local mode, rules = MODES[info.mode] or MODES.HARD, Config.Modes[info.mode] or Config.Modes.HARD
	bayNo.Text = "BAY " .. info.bay .. "   -   THE " .. ((info.mode == "NIGHTMARE" or info.mode == "TORMENT") and "32" or "31") .. " TO GRANDMA'S"
	title.Text, title.TextSize = mode.name, #mode.name > 6 and 42 or 54
	band.BackgroundColor3 = mode.colour
	about.Text = mode.line
	local levels = { speed = mode.speed, ears = mode.ears, regulars = rules.regulars }
	for key, spots in gauges do for k, s in spots do s.coin.Visible = k <= levels[key] end end
	pay.Text = "x" .. rules.reward
	crateView.Visible = mode.crate ~= nil
	crateName.Text, crateHow.Visible = mode.prize or "", mode.crate ~= nil
	if mode.crate and crateStage.id ~= mode.crate then crateStage.case(mode.crate) crateStage.id = mode.crate end
	count.Text = #info.riders .. " / " .. info.size
	local host = info.riders[1] == me.UserId
	for i, s in seats do
		local id = info.riders[i]
		local player = id and Players:GetPlayerByUserId(id)
		local open = i <= info.size
		s.frame.BackgroundTransparency = open and 0 or 0.6
		s.empty.Visible, s.empty.Text = player == nil, open and "?" or "x"
		s.name.Text = player and player.DisplayName or open and "empty" or ""
		local set = player ~= nil and info.ready ~= nil and info.ready[i] == true
		s.edge.Color, s.edge.Thickness = set and GREEN or i == 1 and player and Ui.GOLD or BROWN, (set or i == 1 and player) and 4 or 2
		if set and not s.set.Visible and id ~= me.UserId then Ui.oneShot(Config.Sounds.tap, 0.6, 1.5, 0.3) end
		s.set.Visible = set
		if s.who ~= id then
			s.who = id
			if s.stage then s.stage.clear() end
			if player then
				s.stage = s.stage or Show.stage(s.view)
				local want, wear = Show.wearing(player)
				s.stage.person(want, { head = wear.head, back = wear.back })
				s.stage.aim(V(0, 3.05, 0), 6.2, 0.5, 14)
				s.grow.Scale = 0.6
				Ui.tween(s.grow, 0.35, { Scale = 1 }, Enum.EasingStyle.Back)
				if id ~= me.UserId then Ui.oneShot(Config.Sounds.bell, 0.5, 1.15) end
			end
		end
	end
	local first = Players:GetPlayerByUserId(info.riders[1] or 0)
	roomFor.Text = host and "Room for" or (first and first.DisplayName or "Somebody") .. " is choosing. Room for " .. info.size
	roomFor.Size = host and UDim2.fromOffset(96, 40) or UDim2.fromOffset(396, 40)
	for n, b in sizes do
		b.Visible = host
		local can = n >= #info.riders
		b.BackgroundColor3 = n == info.size and Ui.GOLD or rgb(96, 62, 50)
		b.TextColor3 = n == info.size and Ui.INK or Ui.BONE
		b.TextTransparency = can and 0 or 0.7
	end
	local mine, set = false, 0
	for i, id in info.riders do if info.ready and info.ready[i] then set += 1 if id == me.UserId then mine = true end end end
	info.set = set
	go.Text = info.leaving and "HOLD TIGHT!" or info.left and "HERE WE GO!" or mine and "WAITING FOR " .. #info.riders - set or "I'M READY"
	go.TextSize = mine and not info.left and not info.leaving and 24 or 30
	go.BackgroundColor3 = info.leaving and rgb(96, 62, 50) or mine and GREEN or Ui.BLOOD
	off.Visible = not info.leaving
	packer.Visible = not info.leaving
	if info.leaving then case.Visible = false end
	drawBag()
end

---------------------------------------------------------------- THE CAMERA
local began, fromCF, fromFov, short, zone, bus = 0, CFrame.new(), 70, false, nil, nil
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * x * (x * (x * 6 - 15) + 10) end
local function shots(t)
	local z = zone.Position
	local floor = z.Y - zone.Size.Y / 2
	local a = CFrame.lookAt(V(z.X - 13.4, floor + 7.4, z.Z + 15.5), V(z.X - 7, floor + 4.4, z.Z - 6)) -- the bus, from low down in front of it
	local sway = V(math.sin(t * 0.33) * 0.4, math.sin(t * 0.47) * 0.16, math.cos(t * 0.29) * 0.24)
	local up = now and now.bay == 4 and 1.7 or 0 -- (from out in the long grass)
	local b = CFrame.lookAt(V(z.X + 1.5, floor + 3 + up, z.Z + 13) + sway, V(z.X + 2.7, floor + 3.8 - up * 0.3, z.Z - 1.4)) -- all of you in a row
	return a, b
end
local function step()
	if not now or not zone then return end
	local camera = workspace.CurrentCamera
	camera.CameraType = Enum.CameraType.Scriptable
	local t = os.clock() - began
	local a, b = shots(t)
	local view = camera.ViewportSize
	local fov = math.clamp(50 + (1.6 - view.X / view.Y) * 22, 46, 66)
	if short then
		local u = smooth(t / 0.95)
		camera.CFrame, camera.FieldOfView = fromCF:Lerp(b, u), fromFov + (fov - fromFov) * u
	elseif t < 1.1 then local u = smooth(t / 1.1) camera.CFrame, camera.FieldOfView = fromCF:Lerp(a, u), fromFov + (56 - fromFov) * u
	elseif t < 1.9 then camera.CFrame = a * CFrame.new(0, 0, -(t - 1.1) * 0.7) camera.FieldOfView = 56
	else local u = smooth((t - 1.9) / 1.25) camera.CFrame, camera.FieldOfView = (a * CFrame.new(0, 0, -0.56)):Lerp(b, u), 56 + (fov - 56) * u end

	local left = math.max(0, math.ceil(ends - os.clock()))
	local going = now.left ~= nil or now.leaving
	secs.Text = now.leaving and "0" or going and tostring(left) or (now.set or 0) .. "/" .. #now.riders
	secsWord.Text = going and "seconds" or "ready"
	ring.Color = going and Ui.BLOOD or Ui.GOLD
	if going and left <= 5 and left ~= now.beep and not now.leaving then now.beep = left Ui.oneShot(Config.Sounds.tap, 0.5, 1.2, 0.2) end
	local dt = 1 / 60
	for _, s in seats do if s.stage and s.who then s.stage.step(dt) end end
	if crateView.Visible and crateStage.id then crateStage.turn = os.clock() crateStage.setCase(CFrame.Angles(0, math.sin(os.clock() * 0.9) * 0.4, math.sin(os.clock() * 13) * math.max(0, math.sin(os.clock() * 1.1) - 0.86) * 0.5), 0) end
	coin.Rotation = os.clock() * 40 % 360
end
local function hide(on) -- the pole with the bay number on it would be right in front of your faces
	local pole = zone and zone.Parent:FindFirstChild("baysign")
	for _, d in pole and pole:GetDescendants() or {} do if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 1 or 0 elseif d:IsA("SurfaceGui") then d.Enabled = not on end end
	for _, name in { "LobbyPeople", "Graveyard", "Square" } do -- and anybody who'd be stood in the shot, and the railings and benches it has to look through
		local area = lobby:FindFirstChild(name)
		for _, m in area and zone and area:GetChildren() or {} do
			if m:IsA("Model") and (name == "LobbyPeople" or m.Name == "ironfence" or m.Name == "gardenbench") and (m:GetPivot().Position - zone.Position).Magnitude < 28 then
				for _, d in m:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = on and 1 or 0 end end
			end
		end
	end
end
local function wakeUp(b) -- the bus wakes up: engine, lights, doors
	task.spawn(function()
		Ui.oneShot(Config.Sounds.engine, 0.5, 0.92, 4.5)
		task.wait(0.75)
		local lamps = {}
		for _, d in b:GetDescendants() do if d.Name == "Headlight" and d:IsA("BasePart") then for _, l in d:GetDescendants() do if l:IsA("Light") then table.insert(lamps, { l, l.Brightness }) end end end end
		if Ui.settings.flashes ~= false then for _ = 1, 2 do for _, l in lamps do l[1].Brightness = l[2] * 4 end task.wait(0.13) for _, l in lamps do l[1].Brightness = l[2] * 0.2 end task.wait(0.11) end end
		for _, l in lamps do l[1].Brightness = l[2] end
		Ui.oneShot(Config.Sounds.hiss, 0.4, 1.1, 1.2)
	end)
end

local shownIn
local function out(quick)
	if not now then return end
	now = nil
	state.bay = nil
	Ui.freeMouse("bay", false)
	RunService:UnbindFromRenderStep("GrandmaBay")
	hide(false)
	Ui.tween(ticket, 0.3, { Position = UDim2.new(1, 520, 0.5, 0) }, Enum.EasingStyle.Quad)
	case.Visible = false
	for _, b in bars do Ui.tween(b, 0.3, { Size = UDim2.new(1, 0, 0, 0) }) end
	for _, s in seats do s.who = nil if s.stage then s.stage.clear() end end
	local token = {}
	shownIn = token
	task.delay(quick and 0 or 0.35, function() if shownIn == token then holder.Visible = false end end)
	local camera = workspace.CurrentCamera
	if not state.cine then camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70 end
end
local function into(info)
	local portal = lobby.Portals:FindFirstChild("Portal" .. info.bay)
	zone = portal and portal:FindFirstChild("Zone")
	if not zone then return end
	local camera = workspace.CurrentCamera
	began, fromCF, fromFov, short = os.clock(), camera.CFrame, camera.FieldOfView, seen[info.mode] == true
	seen[info.mode] = true
	shownIn = nil
	state.bay = true
	Ui.freeMouse("bay", true)
	holder.Visible = true
	hide(true)
	scale.Scale = math.min(Ui.scale.Scale, (camera.ViewportSize.Y - 40) / 742)
	caseScale.Scale = math.min(scale.Scale, (camera.ViewportSize.X - 60 - 446 * scale.Scale) / 520)
	case.Position = UDim2.new(1, -46 - 446 * scale.Scale, 0.5, 0)
	for _, b in bars do Ui.tween(b, 0.5, { Size = UDim2.new(1, 0, 0.065, 0) }) end
	ticket.Position = UDim2.new(1, 520, 0.5, 0)
	task.delay(short and 0.45 or 2.3, function()
		if now then Ui.oneShot(Config.Sounds.rip, 0.4, 1.2, 0.5) ticket.Rotation = 5 Ui.tween(ticket, 0.5, { Position = UDim2.new(1, -26, 0.5, 0), Rotation = 0 }, Enum.EasingStyle.Back) end
	end)
	local b = portal:FindFirstChild("Bus")
	if b and not short then wakeUp(b) end
	RunService:BindToRenderStep("GrandmaBay", Enum.RenderPriority.Camera.Value + 3, step)
end
remote.OnClientEvent:Connect(function(kind, info)
	if kind == "start" or kind == "clear" then out(true) return end
	if kind ~= "bay" then return end
	if not info then out() return end
	local fresh = now == nil or now.bay ~= info.bay
	if fresh and now then out(true) end
	info.beep = now and now.beep
	now = info
	if info.left then ends = os.clock() + info.left end
	if fresh then into(info) end
	fill(info)
end)
