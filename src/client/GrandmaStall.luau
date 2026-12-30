-- THE LOST PROPERTY OFFICE, on screen: today's shelf, the cases, your wardrobe, and how you look.
-- The server decides everything (GrandmaShop). This only shows it. Opening a case is in GrandmaReel.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local Show = require(RS:WaitForChild("GrandmaShow"))
local C = Config.Cosmetics
local action = RS:WaitForChild("GrandmaAction")
local me = Players.LocalPlayer
local make, text, button, corner = Ui.make, Ui.text, Ui.button, Ui.corner
local BONE, GOLD, BLOOD, INK, KEY = Ui.BONE, Ui.GOLD, Ui.BLOOD, Ui.INK, Ui.KEY
local LEFT, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Right
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local BLACK, NIGHT = Color3.new(0, 0, 0), rgb(24, 19, 26)
local Stall = {}

local function owns(item)
	local p = Ui.profile
	if not p then return false end
	return item.from == "free" or item.from == "badge" and p.badges[item.badge] == true or p.owned[item.id] == true
end
Stall.owns = owns
local function wearing(item)
	local p = Ui.profile
	if not p then return false end
	local on = p.equipped[item.slot]
	local real = on and C.item(on)
	if not real or not owns(real) then on = C.FREE[item.slot] end
	return on == item.id
end
local function who() return { tone = me:GetAttribute("Tone"), hair = me:GetAttribute("Hair"), hairColour = me:GetAttribute("HairColour") } end
local function percent(n) return (n >= 10 and string.format("%.0f", n) or n >= 1 and string.format("%.1f", n):gsub("%.0$", "") or n >= 0.1 and string.format("%.2f", n) or string.format("%.3f", n)) .. "%" end
Stall.percent = percent

---------------------------------------------------------------- THE WINDOW, with its striped awning
local win = Ui.window("Shop", 1064, 668, "The Lost Property Office")
Stall.window = win
win.frame.Tab.Visible = false
local awning = make("Frame", { Name = "Awning", Size = UDim2.new(1, 28, 0, 60), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -48), BackgroundTransparency = 1, ZIndex = 4 }, win.frame)
for i = 0, 18 do
	local flap = make("Frame", { Size = UDim2.new(1 / 19, 1, 1, 0), Position = UDim2.fromScale(i / 19, 0), BackgroundColor3 = i % 2 == 0 and rgb(186, 46, 50) or rgb(240, 230, 206), BorderSizePixel = 0 }, awning)
	corner(flap, UDim.new(0, 20))
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(120, 110, 110)), ColorSequenceKeypoint.new(0.5, rgb(255, 255, 255)), ColorSequenceKeypoint.new(0.8, rgb(226, 220, 216)), ColorSequenceKeypoint.new(1, rgb(150, 138, 138)) }) }, flap)
end
local rail = make("Frame", { Size = UDim2.new(1, 8, 0, 20), Position = UDim2.fromOffset(-4, -4), BackgroundColor3 = rgb(38, 84, 82), BorderSizePixel = 0, ZIndex = 3 }, awning)
corner(rail, 6)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(120, 120, 120)) }, rail)
for i = 0, 26 do local b = make("Frame", { Name = "Bulb", Size = UDim2.fromOffset(7, 7), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new((i + 0.5) / 27, 0, 0.5, 0), BackgroundColor3 = i % 2 == 0 and rgb(255, 226, 150) or rgb(150, 96, 46), BorderSizePixel = 0 }, rail) corner(b, UDim.new(1, 0)) end
task.spawn(function() -- the bulbs chase each other
	local n = 0
	while true do
		task.wait(0.45)
		if win.frame.Visible then
			n += 1
			for i, b in rail:GetChildren() do if b.Name == "Bulb" then b.BackgroundColor3 = (i + n) % 2 == 0 and rgb(255, 226, 150) or rgb(150, 96, 46) end end
		end
	end
end)

local body = win.body
local purse = Ui.money(body, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0, 20) }, 27)
local pages, tabs, now = {}, {}, "today"
local function page(name) pages[name] = make("Frame", { Name = name, Position = UDim2.fromOffset(0, 54), Size = UDim2.new(1, 0, 1, -54), BackgroundTransparency = 1, Visible = false }, body) return pages[name] end
local chosen, inspect, drawAll = nil, nil, nil

---------------------------------------------------------------- A CARD: a picture of one thing, lit up in the colour of how rare it is
local hovered
local function rarityBack(frame, rarity, strong)
	frame.BackgroundColor3 = Color3.new(1, 1, 1)
	local low = rarity.colour:Lerp(BLACK, strong and 0.35 or 0.5)
	return make("UIGradient", { Name = "Glow", Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, NIGHT), ColorSequenceKeypoint.new(0.35, NIGHT:Lerp(rarity.colour, 0.14)), ColorSequenceKeypoint.new(1, low) }) }, frame)
end
Stall.rarityBack = rarityBack
local function card(parent, props, item, seen)
	local rarity = C.rarity(item)
	local b = make("TextButton", { Name = item.id, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, nil)
	for k, v in props do b[k] = v end
	corner(b, 8)
	rarityBack(b, rarity)
	local edge = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = rarity.colour, Transparency = 0.45, Thickness = 1.5 }, b)
	if item.rarity == "house" then -- gold and red, going round for ever
		edge.Color, edge.Transparency, edge.Thickness = Color3.new(1, 1, 1), 0, 2.5
		local g = make("UIGradient", { Name = "Spin", Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, rgb(255, 56, 88)), ColorSequenceKeypoint.new(0.25, rgb(255, 214, 110)), ColorSequenceKeypoint.new(0.5, rgb(255, 56, 88)), ColorSequenceKeypoint.new(0.75, rgb(255, 214, 110)), ColorSequenceKeypoint.new(1, rgb(255, 56, 88)) }) }, edge)
		g:AddTag("GrandmaSpin")
	end
	local strip = make("Frame", { Name = "Strip", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -5), Size = UDim2.new(1, -18, 0, 4), BackgroundColor3 = rarity.colour, BorderSizePixel = 0 }, b)
	corner(strip, 2)
	local view = Show.view({ Name = "View", Size = UDim2.new(1, -4, 1, -44), Position = UDim2.fromOffset(2, 2) }, b)
	local thumb = Show.thumb(view, function(s) s.item(item, who(), true) end, seen)
	local grow = make("UIScale", {}, b)
	local c = { button = b, item = item, view = view, thumb = thumb, edge = edge }
	local function enter() hovered = c Ui.tween(grow, 0.14, { Scale = 1.035 }, Enum.EasingStyle.Back) if item.rarity ~= "house" then edge.Transparency, edge.Thickness = 0, 2.5 end Ui.oneShot(Config.Sounds.tap, 0.07, 2.4, 0.2) end
	local function leave() if hovered == c then hovered = nil end Ui.tween(grow, 0.12, { Scale = 1 }) if item.rarity ~= "house" and not c.picked then edge.Transparency, edge.Thickness = 0.45, 1.5 end if thumb.stage and thumb.stage.home and not thumb.stage.trail then thumb.stage.orbit(thumb.stage.home) end end
	b.MouseEnter:Connect(enter) b.MouseLeave:Connect(leave) b.SelectionGained:Connect(enter) b.SelectionLost:Connect(leave)
	b.Activated:Connect(function() grow.Scale = 0.95 Ui.tween(grow, 0.2, { Scale = 1.035 }, Enum.EasingStyle.Back) Ui.oneShot(Config.Sounds.tap, 0.5, 0.7, 0.3) if c.click then c.click() end end)
	function c.pick(on) c.picked = on if item.rarity ~= "house" then edge.Transparency, edge.Thickness, edge.Color = on and 0 or 0.45, on and 3 or 1.5, on and rgb(255, 246, 220) or rarity.colour end end
	b.Parent = parent
	return c
end
Stall.card = card
local function visibleIn(name, frame, clip) -- is this bit of the shop on the screen?
	return function()
		if not win.frame.Visible or not pages[name].Visible or not frame().Visible then return false end
		if not clip then return true end
		local f, y, x = frame(), clip.AbsolutePosition, nil
		x = f.AbsolutePosition
		return x.Y < y.Y + clip.AbsoluteSize.Y + 60 and x.Y + f.AbsoluteSize.Y > y.Y - 60 and x.X < y.X + clip.AbsoluteSize.X + 60 and x.X + f.AbsoluteSize.X > y.X - 60
	end
end
local function stamp(parent, words, colour) -- a rubber stamp across the corner
	local s = text({ Name = "Stamp", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.42, 0), Size = UDim2.fromOffset(96, 26), Rotation = -14, FontFace = Ui.TITLE, TextSize = 21, TextColor3 = colour, Text = words, BackgroundColor3 = INK, BackgroundTransparency = 0.25, ZIndex = 4 }, parent)
	corner(s, 4)
	make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = colour, Thickness = 2 }, s)
	return s
end

---------------------------------------------------------------- THE LOOKING GLASS on the right: you, wearing it
local glass = make("Frame", { Name = "Glass", Position = UDim2.fromOffset(654, 54), Size = UDim2.new(1, -654, 1, -54), BackgroundColor3 = NIGHT, BorderSizePixel = 0, ClipsDescendants = true }, body)
corner(glass, 10)
local glassEdge = make("UIStroke", { Color = GOLD, Thickness = 2, Transparency = 0.2 }, glass)
local glassGlow = make("UIGradient", { Rotation = 90, Color = ColorSequence.new(NIGHT, NIGHT) }, glass)
glass.BackgroundColor3 = Color3.new(1, 1, 1)
local rays = make("Frame", { Name = "Rays", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(178, 170), Size = UDim2.fromOffset(2, 2), BackgroundTransparency = 1 }, glass)
for i = 1, 6 do
	local r = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(700, 34), Rotation = i * 30, BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.9, BorderSizePixel = 0 }, rays)
	make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, r)
end
local mirror = Show.view({ Name = "Mirror", Size = UDim2.new(1, 0, 0, 318), Position = UDim2.fromOffset(0, 6) }, glass)
local stage = Show.stage(mirror)
local grab = make("TextButton", { Name = "Turn", Text = "", BackgroundTransparency = 1, Size = mirror.Size, Position = mirror.Position, AutoButtonColor = false, Selectable = false }, glass)
local info = make("Frame", { Size = UDim2.new(1, 0, 1, -322), Position = UDim2.fromOffset(0, 322), BackgroundColor3 = INK, BackgroundTransparency = 0.45, BorderSizePixel = 0 }, glass)
local chip = text({ Name = "Rarity", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.fromOffset(130, 24), FontFace = Ui.TITLE, TextSize = 18, TextColor3 = INK, TextStrokeTransparency = 1, BackgroundTransparency = 0, BorderSizePixel = 0 }, info)
corner(chip, 12)
local nameOf = text({ Name = "NameOf", Position = UDim2.fromOffset(10, 16), Size = UDim2.new(1, -20, 0, 34), FontFace = Ui.TITLE, TextSize = 27, TextTruncate = Enum.TextTruncate.AtEnd }, info)
local noteOf = text({ Position = UDim2.fromOffset(16, 50), Size = UDim2.new(1, -32, 0, 58), TextSize = 16, TextWrapped = true, TextTransparency = 0.12, TextYAlignment = Enum.TextYAlignment.Top }, info)
local act = button({ Name = "Act", Look = "big", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.new(1, -32, 0, 58), FontFace = Ui.TITLE, TextSize = 27, BackgroundColor3 = BLOOD }, info)
local actMoney = Ui.money(act, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, 6, 0.46, 0) }, 25)
actMoney.frame.Visible = false
actMoney.label.TextColor3 = BONE

local turning, yaw, lastDrag = nil, 0, 0
grab.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then turning = i.Position.X end end)
UserInputService.InputChanged:Connect(function(i) if turning and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then yaw += (i.Position.X - turning) * 0.7 turning, lastDrag = i.Position.X, os.clock() end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then turning = nil end end)

local shown -- what the mirror is showing now
local function reflect(item)
	local want, wear = Show.wearing(me, item)
	local key = Look.key(want) .. tostring(wear.head) .. tostring(wear.back) .. tostring(wear.pet) .. tostring(wear.trail) .. (item and item.id or "")
	if key == shown then return end
	shown = key
	if item and item.slot == "torch" then stage.item(item) yaw = 62
	else
		stage.person(want, wear)
		local s = item and item.slot
		if s == "emote" then stage.emote(item.id) stage.aim(Vector3.new(0, 2, 0), item.id == "emote_ride" and 17 or 13, 1.9, 0)
		elseif s == "trail" then stage.aim(Vector3.new(0, 1.1, 0), 15, 8.4, 0) for _ = 1, 40 do stage.walk(0.05) end
		elseif s == "head" then stage.aim(Vector3.new(0, 2.7, 0), 9.4, 0.9, 0)
		else stage.aim(Vector3.new(0, 2.25, 0), 11, 1.1, 0) end
		yaw = s == "back" and 150 or s == "pet" and 40 or 14
	end
end
function inspect(item)
	chosen = item
	local p = Ui.profile
	if not p then return end
	reflect(item)
	local function say(words, colour, dim, price)
		act.Visible = words ~= nil
		if not words then return end
		act.Text, act.BackgroundColor3, act.TextTransparency = price and "" or words, colour, dim and 0.35 or 0
		act.TextSize = #words > 18 and 20 or #words > 13 and 23 or 27
		actMoney.frame.Visible = price ~= nil
		local buy = act:FindFirstChild("Word") or text({ Name = "Word", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, -8, 0.46, 0), Size = UDim2.fromOffset(120, 34), FontFace = Ui.TITLE, TextSize = 28, TextXAlignment = RIGHT }, act)
		buy.Visible = price ~= nil
		if price then buy.Text, buy.TextTransparency = words, dim and 0.35 or 0 actMoney.set(price) actMoney.label.TextTransparency = dim and 0.35 or 0 end
	end
	if not item then
		chip.Visible = false
		nameOf.Text, nameOf.TextColor3, noteOf.Text = me.DisplayName, GOLD, "Looking lovely. She'll be so pleased."
		say(nil)
		glassGlow.Color, glassEdge.Color = ColorSequence.new(NIGHT, rgb(58, 40, 48)), GOLD
		return
	end
	local r = C.rarity(item)
	chip.Visible, chip.Text, chip.BackgroundColor3 = true, r.name, r.colour
	glassGlow.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, NIGHT:Lerp(r.colour, 0.1)), ColorSequenceKeypoint.new(0.55, r.colour:Lerp(BLACK, 0.45)), ColorSequenceKeypoint.new(1, NIGHT) })
	glassEdge.Color = r.colour
	nameOf.Text, nameOf.TextColor3 = item.name, r.colour:Lerp(Color3.new(1, 1, 1), 0.35)
	noteOf.Text = item.note
	local e = C.onShelf(C.day(), item.id)
	if owns(item) and item.slot == "emote" then
		noteOf.Text = item.note .. "\nPress T to pick any you've got."
		say("DO IT", rgb(52, 116, 74))
	elseif owns(item) then
		if wearing(item) then say(item.slot == "torch" and "USING IT" or item.slot == "skin" and "WEARING IT" or "TAKE IT OFF", rgb(64, 104, 62)) else say(item.slot == "torch" and "USE IT" or "PUT IT ON", rgb(52, 116, 74)) end
	elseif e then say("BUY", p.buttons >= e.price and BLOOD or rgb(66, 50, 50), p.buttons < e.price, e.price)
	else
		noteOf.Text = item.note .. "\n" .. C.source(item, Config.Badges)
		if item.from == "badge" then say("LOCKED", rgb(66, 50, 50), true) else say("SEE THE CASES", rgb(120, 84, 40)) end
	end
end
act.Activated:Connect(function()
	local p, item = Ui.profile, chosen
	if not p or not item then return end
	local e = C.onShelf(C.day(), item.id)
	if owns(item) and item.slot == "emote" then win.hide() if Ui.emote then Ui.emote(item.id) end
	elseif owns(item) then action:FireServer("wear", item.id)
	elseif e then
		if p.buttons >= e.price then action:FireServer("buy", item.id) Ui.oneShot(Config.Sounds.bell, 0.6)
		else Ui.oneShot(Config.Sounds.tap, 0.4, 0.5) Ui.toast("Not enough Buttons", "You need " .. Ui.commas(e.price - p.buttons) .. " more. Play a round!") end
	elseif item.from ~= "badge" then Stall.go("cases") end
end)

---------------------------------------------------------------- TODAY
local today = page("today")
text({ Size = UDim2.fromOffset(300, 26), Position = UDim2.fromOffset(2, -4), FontFace = Ui.TITLE, TextSize = 24, TextColor3 = GOLD, TextXAlignment = LEFT, Text = "On the shelf today" }, today)
local timer = text({ Size = UDim2.fromOffset(330, 26), Position = UDim2.fromOffset(308, -4), TextSize = 17, TextXAlignment = RIGHT }, today)
local shelf = make("Frame", { Position = UDim2.fromOffset(0, 28), Size = UDim2.fromOffset(638, 486), BackgroundTransparency = 1 }, today)
make("UIGridLayout", { CellSize = UDim2.fromOffset(152, 238), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, shelf)
local shelfDay, shelfCards = nil, {}
local function stock() -- new things every midnight
	local day = C.day()
	if shelfDay == day then return end
	shelfDay = day
	for _, c in shelfCards do c.thumb.stop() c.button:Destroy() end
	shelfCards = {}
	for i, e in C.daily(day) do
		local c
		c = card(shelf, { LayoutOrder = i }, e.item, visibleIn("today", function() return c and c.button or shelf end))
		c.view.Size = UDim2.new(1, -4, 1, -88)
		text({ Size = UDim2.new(1, -12, 0, 40), Position = UDim2.new(0, 6, 1, -88), FontFace = Ui.TITLE, TextSize = 19, LineHeight = 0.9, TextWrapped = true, Text = e.item.name }, c.button)
		c.price = Ui.money(c.button, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(e.was and 0.62 or 0.5, 0, 1, -13) }, 20)
		c.price.set(e.price)
		if e.was then
			c.was = text({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.22, 0, 1, -15), Size = UDim2.fromOffset(50, 20), TextSize = 15, TextTransparency = 0.35, RichText = true, Text = "<s>" .. Ui.commas(e.was) .. "</s>" }, c.button)
			local tag = text({ Name = "Off", Size = UDim2.fromOffset(62, 26), Position = UDim2.fromOffset(-6, 8), Rotation = -8, FontFace = Ui.TITLE, TextSize = 20, TextColor3 = INK, TextStrokeTransparency = 1, BackgroundTransparency = 0, BackgroundColor3 = rgb(255, 206, 70), Text = "-" .. e.off .. "%", ZIndex = 3 }, c.button)
			corner(tag, 6)
		end
		c.stamp = stamp(c.button, "YOURS", rgb(140, 226, 140))
		c.stamp.Visible = false
		c.click = function() inspect(e.item) drawAll() end
		table.insert(shelfCards, c)
	end
end

---------------------------------------------------------------- CASES
local cases = page("cases")
local rows, caseNow, caseStage = {}, nil, nil
local reel -- GrandmaReel, once it's needed
local rowList = make("Frame", { Size = UDim2.new(0, 292, 1, 0), BackgroundTransparency = 1 }, cases)
local big = make("Frame", { Position = UDim2.fromOffset(306, 0), Size = UDim2.new(1, -306, 1, 0), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ClipsDescendants = true }, cases)
corner(big, 10)
local bigEdge = make("UIStroke", { Color = GOLD, Thickness = 2, Transparency = 0.2 }, big)
local bigGlow = make("UIGradient", { Rotation = 115, Color = ColorSequence.new(NIGHT, NIGHT) }, big)
local caseView = Show.view({ Position = UDim2.fromOffset(6, 4), Size = UDim2.fromOffset(300, 246) }, big)
local caseName = text({ Position = UDim2.fromOffset(312, 10), Size = UDim2.new(1, -324, 0, 38), FontFace = Ui.TITLE, TextSize = 33, TextColor3 = GOLD, TextXAlignment = LEFT }, big)
local caseNote = text({ Position = UDim2.fromOffset(312, 48), Size = UDim2.new(1, -324, 0, 42), TextSize = 16, TextWrapped = true, TextXAlignment = LEFT, TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 0.12 }, big)
local oddsBox = make("Frame", { Position = UDim2.fromOffset(312, 96), Size = UDim2.new(1, -324, 0, 112), BackgroundColor3 = INK, BackgroundTransparency = 0.5, BorderSizePixel = 0 }, big)
corner(oddsBox, 8)
local oddsRows = {}
for i, key in C.Order do
	local r = C.Rarity[key]
	local x, y = (i - 1) // 3 * 0.5, (i - 1) % 3 * 34 + 7
	local row = make("Frame", { Position = UDim2.new(x, 10, 0, y), Size = UDim2.new(0.5, -20, 0, 30), BackgroundTransparency = 1 }, oddsBox)
	corner(make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(14, 14), Rotation = 45, BackgroundColor3 = r.colour, BorderSizePixel = 0 }, row), 3)
	text({ Position = UDim2.fromOffset(24, 0), Size = UDim2.new(1, -24, 1, 0), FontFace = Ui.TITLE, TextSize = 20, TextColor3 = r.colour:Lerp(Color3.new(1, 1, 1), 0.25), TextXAlignment = LEFT, Text = r.name }, row)
	oddsRows[key] = text({ Size = UDim2.new(1, 0, 1, 0), TextSize = 17, TextXAlignment = RIGHT }, row)
end
local sureText = text({ Position = UDim2.fromOffset(312, 212), Size = UDim2.new(1, -324, 0, 36), TextSize = 15, TextWrapped = true, TextXAlignment = LEFT, TextColor3 = GOLD }, big)
text({ Position = UDim2.fromOffset(14, 250), Size = UDim2.fromOffset(400, 24), FontFace = Ui.TITLE, TextSize = 21, TextXAlignment = LEFT, Text = "What's inside, and the chance of each" }, big)
local inside = make("ScrollingFrame", { Position = UDim2.fromOffset(12, 276), Size = UDim2.new(1, -24, 0, 168), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = GOLD, ScrollingDirection = Enum.ScrollingDirection.X, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ElasticBehavior = Enum.ElasticBehavior.WhenScrollable }, big)
make("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, inside)
make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 4), PaddingRight = UDim.new(0, 4) }, inside)
local openB = button({ Name = "Open", Look = "big", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -12), Size = UDim2.fromOffset(430, 58), FontFace = Ui.TITLE, TextSize = 29, BackgroundColor3 = BLOOD }, big)
local openMoney = Ui.money(openB, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, 34, 0.46, 0) }, 26)
openMoney.label.TextColor3 = BONE
local openWord = text({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, 20, 0.46, 0), Size = UDim2.fromOffset(200, 34), FontFace = Ui.TITLE, TextSize = 29, TextXAlignment = RIGHT }, openB)

local insideCards = {}
local function freeToday() return Ui.profile ~= nil and Ui.profile.freeTin ~= C.day() end
local function have(case) return case.crate and Ui.profile and (Ui.profile.crates[case.crate] or 0) or 0 end
local function canOpen(case) if case.crate then return have(case) > 0 end return case.daily and freeToday() or Ui.profile.buttons >= case.price end
function Stall.waiting() -- anything to open for nothing?
	if not Ui.profile then return 0 end
	local n = freeToday() and 1 or 0
	for _, c in C.Cases do n += have(c) end
	return n
end
local function drawCase()
	local p, case = Ui.profile, caseNow
	if not p or not case then return end
	for _, r in rows do
		local on = r.case == case
		r.edge.Thickness, r.edge.Color = on and 3 or 1.5, on and rgb(255, 246, 220) or r.case.colour
		r.edge.Transparency = on and 0 or 0.35
		local n = have(r.case)
		r.free.Visible = r.case.daily and freeToday() or n > 0
		r.free.Text = n > 0 and "x" .. n or "FREE"
		if r.money then r.money.frame.Visible = not (r.case.daily and freeToday()) end
		r.sub.Visible = r.money == nil or (r.case.daily and freeToday())
		r.sub.Text = r.case.crate and (n > 0 and "You've got " .. n or r.case.short) or "One free every day"
	end
	caseName.Text, caseNote.Text = case.name, case.note .. (case.crate and "  " .. case.how .. "." or "")
	for key, label in oddsRows do label.Text = case.odds[key] and percent(case.odds[key]) or "-" label.TextTransparency = case.odds[key] and 0 or 0.6 end
	local left = case.crate and C.CRATE_PITY - (p.luck.crate or 0) or C.PITY - (p.luck.pity or 0)
	sureText.Text = left <= 1 and "The next one is Legendary or better. Guaranteed!" or "No luck? You're certain of a Legendary or better within " .. left .. " more " .. (case.crate and "crates." or "cases.")
	local can, free = canOpen(case), case.daily and freeToday()
	openB.BackgroundColor3 = can and (free and rgb(52, 116, 74) or BLOOD) or rgb(66, 50, 50)
	local plain = case.crate or free
	openMoney.frame.Visible, openWord.Visible = not plain, not plain
	openB.Text = free and "OPEN TODAY'S FREE TIN" or case.crate and (can and "OPEN IT" or string.upper(case.how)) or ""
	openB.TextSize = case.crate and not can and 21 or 27
	openB.TextTransparency = can and 0 or 0.3
	if not plain then openWord.Text = "OPEN FOR" openMoney.set(case.price) openWord.TextTransparency, openMoney.label.TextTransparency = can and 0 or 0.35, can and 0 or 0.35 end
	for _, c in insideCards do c.tick.Visible = owns(c.item) end
end
local function chooseCase(case)
	if caseNow ~= case then
		caseNow = case
		caseStage = caseStage or Show.stage(caseView)
		caseStage.case(case.id)
		bigGlow.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, case.colour:Lerp(BLACK, 0.42)), ColorSequenceKeypoint.new(0.6, NIGHT:Lerp(case.colour, 0.12)), ColorSequenceKeypoint.new(1, NIGHT) })
		bigEdge.Color = case.colour
		for _, c in insideCards do c.thumb.stop() c.button:Destroy() end
		insideCards = {}
		inside.CanvasPosition = Vector2.zero
		local pool, n = C.inside(case), 0
		for i = #C.Order, 1, -1 do
			local key = C.Order[i]
			for _, item in pool[key] or {} do
				n += 1
				local c
				c = card(inside, { LayoutOrder = n, Size = UDim2.fromOffset(108, 150) }, item, visibleIn("cases", function() return c and c.button or inside end, inside))
				c.view.Size = UDim2.new(1, -4, 1, -58)
				text({ Position = UDim2.new(0, 4, 1, -57), Size = UDim2.new(1, -8, 0, 28), FontFace = Ui.TITLE, TextSize = 15, LineHeight = 0.86, TextWrapped = true, Text = item.name }, c.button)
				text({ Position = UDim2.new(0, 4, 1, -27), Size = UDim2.new(1, -8, 0, 16), TextSize = 13, TextColor3 = C.rarity(item).colour:Lerp(Color3.new(1, 1, 1), 0.3), Text = percent(case.odds[key] / #pool[key]) }, c.button)
				c.tick = text({ Position = UDim2.new(1, -26, 0, 4), Size = UDim2.fromOffset(22, 22), TextSize = 14, TextColor3 = INK, TextStrokeTransparency = 1, BackgroundTransparency = 0, BackgroundColor3 = rgb(140, 226, 140), FontFace = Ui.TITLE, Text = "V", ZIndex = 3 }, c.button)
				corner(c.tick, UDim.new(1, 0))
				c.click = function() Stall.go("wardrobe", item) end
				table.insert(insideCards, c)
			end
		end
	end
	drawCase()
end
for i, case in C.Cases do
	local b = make("TextButton", { Name = case.id, Text = "", AutoButtonColor = false, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 78), Position = UDim2.fromOffset(0, (i - 1) * 87), BackgroundColor3 = Color3.new(1, 1, 1) }, rowList)
	corner(b, 9)
	make("UIGradient", { Color = ColorSequence.new(case.colour:Lerp(BLACK, 0.35), NIGHT) }, b)
	local edge = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = case.colour, Thickness = 1.5, Transparency = 0.35 }, b)
	local v = Show.view({ Size = UDim2.fromOffset(92, 74), Position = UDim2.fromOffset(2, 2) }, b)
	Show.thumb(v, function(s) s.case(case.id) end, visibleIn("cases", function() return b end))
	text({ Position = UDim2.fromOffset(98, 10), Size = UDim2.new(1, -104, 0, 30), FontFace = Ui.TITLE, TextSize = 22, TextXAlignment = LEFT, Text = case.name }, b)
	local sub = text({ Position = UDim2.fromOffset(98, 42), Size = UDim2.new(1, -104, 0, 22), TextSize = 14, TextXAlignment = LEFT, TextTransparency = 0.15 }, b)
	local money = case.price and Ui.money(b, { Position = UDim2.fromOffset(98, 40) }, 19) or nil
	if money then money.set(case.price) end
	local free = text({ Name = "Free", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 6, 0, -7), Size = UDim2.fromOffset(54, 25), Rotation = 6, FontFace = Ui.TITLE, TextSize = 18, TextColor3 = INK, TextStrokeTransparency = 1, BackgroundTransparency = 0, BackgroundColor3 = rgb(150, 232, 130), ZIndex = 3, Visible = false }, b)
	corner(free, 7)
	local grow = make("UIScale", {}, b)
	b.MouseEnter:Connect(function() Ui.tween(grow, 0.14, { Scale = 1.03 }, Enum.EasingStyle.Back) Ui.oneShot(Config.Sounds.tap, 0.07, 2.4, 0.2) end)
	b.MouseLeave:Connect(function() Ui.tween(grow, 0.12, { Scale = 1 }) end)
	b.Activated:Connect(function() Ui.oneShot(Config.Sounds.tap, 0.5, 0.7, 0.3) chooseCase(case) end)
	rows[i] = { case = case, edge = edge, sub = sub, money = money, free = free }
end
function Stall.open(case) -- let's have it open, then
	if not Ui.profile then return end
	if not canOpen(case) then
		Ui.oneShot(Config.Sounds.tap, 0.4, 0.5)
		if case.price then Ui.toast("Not enough Buttons", "You need " .. Ui.commas(case.price - Ui.profile.buttons) .. " more. Play a round!") end
		return
	end
	if not reel then reel = require(script.Parent:WaitForChild("GrandmaReel")) reel.setup(Stall) end
	reel.run(case)
end
openB.Activated:Connect(function() if caseNow then Stall.open(caseNow) end end)
function Stall.canOpen(case) return Ui.profile ~= nil and canOpen(case) end
function Stall.isFree(case) return case.daily == true and freeToday() end
function Stall.have(case) return have(case) end

---------------------------------------------------------------- WARDROBE
local ward = page("wardrobe")
local slotNow, slotTabs, racks = "skin", {}, {}
local function rack(slot) -- everything there is for one place, made the first time you look
	if racks[slot] then return racks[slot] end
	local f = make("ScrollingFrame", { Name = slot, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(0, 642, 1, -42), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = GOLD, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false }, ward)
	make("UIGridLayout", { CellSize = UDim2.fromOffset(148, 164), CellPadding = UDim2.fromOffset(9, 9), SortOrder = Enum.SortOrder.LayoutOrder }, f)
	make("UIPadding", { PaddingLeft = UDim.new(0, 4), PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 8) }, f)
	local r = { frame = f, cards = {} }
	for _, item in C.Items do
		if item.slot == slot then
			local c
			c = card(f, {}, item, visibleIn("wardrobe", function() return f.Visible and (c and c.button or f) or f end, f))
			text({ Name = "NameOf", Position = UDim2.new(0, 5, 1, -43), Size = UDim2.new(1, -10, 0, 32), TextSize = 14, LineHeight = 0.9, TextWrapped = true, Text = item.name }, c.button)
			c.stamp = stamp(c.button, "ON", rgb(140, 226, 140))
			c.stamp.Size, c.stamp.Position = UDim2.fromOffset(44, 24), UDim2.new(1, -26, 0, 18)
			c.stamp.Rotation = 8
			c.click = function() inspect(item) drawAll() end
			r.cards[item.id] = c
		end
	end
	racks[slot] = r
	return r
end
local function drawWard()
	for _, s in C.Slots do
		local got, all = 0, 0
		for _, item in C.Items do if item.slot == s[1] then all += 1 if owns(item) then got += 1 end end end
		local b = slotTabs[s[1]]
		b.Text = s[2] .. " " .. got .. "/" .. all
		b.BackgroundColor3, b.TextColor3 = s[1] == slotNow and GOLD or KEY, s[1] == slotNow and INK or BONE
	end
	local r = rack(slotNow)
	for k, x in racks do x.frame.Visible = k == slotNow end
	for id, c in r.cards do
		local mine = owns(c.item)
		c.button.LayoutOrder = (mine and 0 or 1000) + C.rarity(c.item).order * 100
		c.view.ImageColor3 = mine and Color3.new(1, 1, 1) or rgb(118, 112, 130)
		c.button.NameOf.TextTransparency = mine and 0 or 0.4
		c.stamp.Visible = wearing(c.item)
		c.pick(chosen == c.item)
	end
end
for i, s in C.Slots do
	slotTabs[s[1]] = button({ Name = s[1], Size = UDim2.fromOffset(88, 34), Position = UDim2.fromOffset((i - 1) * 91.6, 0), FontFace = Ui.TITLE, TextSize = 13, Text = s[2] }, ward, function()
		slotNow = s[1]
		local on
		for _, item in C.Items do if item.slot == slotNow and wearing(item) then on = item end end
		inspect(on)
		drawAll()
	end)
end

---------------------------------------------------------------- YOU: skin, hair and hair colour
local you = page("you")
local swatches = {}
local function dots(y, title, key, colours)
	text({ Position = UDim2.fromOffset(4, y), Size = UDim2.fromOffset(300, 28), FontFace = Ui.TITLE, TextSize = 24, TextColor3 = GOLD, TextXAlignment = LEFT, Text = title }, you)
	for i, c in colours do
		local b = make("TextButton", { Name = key .. i, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(50, 50), Position = UDim2.fromOffset(6 + (i - 1) * 63, y + 36), BackgroundColor3 = c, BorderSizePixel = 0 }, you)
		corner(b, UDim.new(1, 0))
		make("UIGradient", { Rotation = 60, Color = ColorSequence.new(rgb(255, 255, 255), rgb(178, 168, 172)) }, b)
		local ring = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = INK, Thickness = 2 }, b)
		Ui.hoverable(b, { grow = 1.12, steady = true })
		b.Activated:Connect(function() action:FireServer("look", key, i) end)
		table.insert(swatches, { key = key, i = i, ring = ring })
	end
end
dots(0, "Skin", "tone", Look.TONES)
dots(408, "Hair colour", "hairColour", Look.HAIR)
text({ Position = UDim2.fromOffset(4, 102), Size = UDim2.fromOffset(300, 28), FontFace = Ui.TITLE, TextSize = 24, TextColor3 = GOLD, TextXAlignment = LEFT, Text = "Hair" }, you)
local hairs = {}
for i, name in Look.STYLES do
	local b = make("TextButton", { Name = "hair" .. i, Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(120, 126), Position = UDim2.fromOffset(4 + (i - 1) % 5 * 128, 138 + (i - 1) // 5 * 134), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, you)
	corner(b, 9)
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(NIGHT, rgb(84, 62, 70)) }, b)
	local ring = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = KEY, Thickness = 2 }, b)
	local v = Show.view({ Size = UDim2.new(1, -4, 1, -26), Position = UDim2.fromOffset(2, 2) }, b)
	text({ Position = UDim2.new(0, 4, 1, -25), Size = UDim2.new(1, -8, 0, 20), TextSize = 15, Text = name }, b)
	local t = Show.thumb(v, function(s)
		local w = who()
		w.hair, w.skin = i, "skin_pyjamas"
		s.person(w, nil, true)
		s.aim(Vector3.new(0, 3.15, 0), 4.9, 0.5, 26)
	end, visibleIn("you", function() return b end))
	Ui.hoverable(b, { grow = 1.04, steady = true })
	b.Activated:Connect(function() action:FireServer("look", "hair", i) end)
	table.insert(swatches, { key = "hair", i = i, ring = ring })
	table.insert(hairs, t)
end
local function drawYou()
	local p = Ui.profile
	for _, s in swatches do
		local on = (p.look[s.key] or 1) == s.i
		s.ring.Color, s.ring.Thickness = on and rgb(255, 226, 150) or INK, on and 4 or 2
	end
	local key = tostring(p.look.tone) .. "|" .. tostring(p.look.hairColour)
	if Stall.hairKey ~= key then Stall.hairKey = key for _, t in hairs do t.redo() end end
end

---------------------------------------------------------------- UPGRADES: bought once, yours for good (Config.Upgrades)
local ups = page("upgrades")
local upCards = {}
local shapes = RS:WaitForChild("GrandmaShapes")
local V3, CA = Vector3.new, CFrame.Angles
local PICTURES = { -- { shape, size, where, colour, turn, material }
	lungs = { { "drop", V3(0.9, 1.5, 0.7), V3(-0.5, 0, 0), rgb(236, 130, 140), CA(0, 0, 0.16) }, { "drop", V3(0.9, 1.5, 0.7), V3(0.5, 0, 0), rgb(236, 130, 140), CA(0, 0, -0.16) }, { "pill", V3(0.24, 1, 0.24), V3(0, 0.75, 0), rgb(246, 196, 190) } },
	legs = { { "shoe", V3(0.95, 0.95, 1.8), V3(0.1, -0.25, 0), rgb(214, 48, 52), CA(0, 1.15, 0) }, { "bolt", V3(0.7, 1.1, 0.2), V3(-0.9, 0.5, 0.3), rgb(255, 214, 80), CA(0, 0.3, 0.2), Enum.Material.Neon } },
	heart = { { "heart", V3(1.6, 1.5, 0.7), V3(0, 0, 0), rgb(226, 40, 62), CA(0, 0.25, 0.08) }, { "egg", V3(0.24, 0.4, 0.1), V3(0.42, 0.3, -0.36), rgb(255, 200, 206), CA(0, 0, -0.5) } },
	breath = { { "ball", V3(1.1, 1.1, 1.1), V3(-0.2, -0.1, 0), rgb(150, 214, 250), nil, Enum.Material.Glass }, { "ball", V3(0.6, 0.6, 0.6), V3(0.6, 0.55, 0), rgb(170, 226, 255), nil, Enum.Material.Glass }, { "ball", V3(0.34, 0.34, 0.34), V3(0.1, 0.95, 0), rgb(190, 236, 255), nil, Enum.Material.Glass } },
	piggy = { { "egg", V3(1.3, 1.2, 1.7), V3(0, 0, 0), rgb(244, 160, 176), CA(0, -0.9, 0) }, { "ball", V3(0.55, 0.45, 0.4), V3(-0.62, 0, -0.52), rgb(226, 128, 150), CA(0, -0.9, 0) }, { "cone", V3(0.34, 0.4, 0.3), V3(-0.55, 0.56, -0.1), rgb(226, 128, 150) }, { "cone", V3(0.34, 0.4, 0.3), V3(-0.12, 0.6, -0.5), rgb(226, 128, 150) }, { "ball", V3(0.13, 0.13, 0.13), V3(-0.62, 0.3, -0.3), INK }, { "ball", V3(0.13, 0.13, 0.13), V3(-0.36, 0.3, -0.58), INK }, { "button", V3(0.7, 0.7, 0.16), V3(0.16, 0.95, 0), rgb(255, 208, 92), CA(0, -0.5, 0) } },
}
local THINGS = { soles = "slippers", battery = "battery", fingers = "hairpin" }
local function picture(key, parent)
	local props = { Position = UDim2.fromOffset(8, 10), Size = UDim2.fromOffset(98, 98) }
	if THINGS[key] then return Show.itemIcon(THINGS[key], props, parent) end
	local v = Show.view(props, parent)
	for _, q in PICTURES[key] or PICTURES.piggy do
		local p
		if q[1] == "ball" then p = make("Part", { Shape = Enum.PartType.Ball }, nil) else p = shapes[q[1]]:Clone() p.UsePartColor = true end
		p.Size, p.Color, p.Material, p.CFrame, p.Anchored = q[2], q[4], q[6] or Enum.Material.SmoothPlastic, CFrame.new(q[3]) * (q[5] or CFrame.identity), true
		if q[6] == Enum.Material.Glass then p.Transparency = 0.35 end
		p.Parent = v
	end
	v.CurrentCamera = make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(V3(0.6, 0.9, -5.4), V3(0, 0.15, 0)) }, v)
	return v
end
for i, u in Config.Upgrades do
	local f = make("Frame", { Name = u.key, Position = UDim2.fromOffset(4 + (i - 1) % 2 * 508, 4 + (i - 1) // 2 * 128), Size = UDim2.fromOffset(500, 120), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, ups)
	corner(f, 10)
	make("UIGradient", { Rotation = 20, Color = ColorSequence.new(rgb(84, 50, 44), rgb(44, 28, 32)) }, f)
	local ring = make("UIStroke", { Color = rgb(110, 76, 50), Thickness = 2 }, f)
	picture(u.key, f)
	text({ Position = UDim2.fromOffset(114, 8), Size = UDim2.fromOffset(240, 30), FontFace = Ui.TITLE, TextSize = 26, TextColor3 = GOLD, TextXAlignment = LEFT, Text = u.name }, f)
	text({ Position = UDim2.fromOffset(114, 38), Size = UDim2.fromOffset(250, 20), TextSize = 16, TextXAlignment = LEFT, Text = u.text }, f)
	text({ Position = UDim2.fromOffset(114, 58), Size = UDim2.fromOffset(250, 18), TextSize = 14, TextXAlignment = LEFT, TextTransparency = 0.3, Text = u.each }, f)
	local pips = {}
	for n = 1, #u.cost do
		pips[n] = make("Frame", { Position = UDim2.fromOffset(114 + (n - 1) * 44, 88), Size = UDim2.fromOffset(38, 14), BackgroundColor3 = rgb(30, 20, 24), BorderSizePixel = 0 }, f)
		corner(pips[n], 5)
		make("UIStroke", { Color = rgb(110, 76, 50), Thickness = 1.5 }, pips[n])
	end
	local buy = button({ Name = "Buy", Position = UDim2.new(1, -132, 0, 26), Size = UDim2.fromOffset(120, 66), BackgroundColor3 = BLOOD, FontFace = Ui.TITLE, TextSize = 24 }, f, function() action:FireServer("upgrade", u.key) end)
	local price = Ui.money(buy, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, -3) }, 24)
	upCards[i] = { u = u, pips = pips, buy = buy, price = price, ring = ring, frame = f, grow = make("UIScale", {}, f) }
end
local function drawUps()
	local p = Ui.profile
	for _, c in upCards do
		local level = p.upgrades and p.upgrades[c.u.key] or 0
		local cost = c.u.cost[level + 1]
		for n, pip in c.pips do pip.BackgroundColor3 = n <= level and GOLD or rgb(30, 20, 24) end
		c.price.frame.Visible = cost ~= nil
		if cost then c.price.set(cost) c.price.label.TextColor3 = p.buttons >= cost and rgb(255, 236, 200) or rgb(230, 130, 120) end
		c.buy.Text = cost and "" or "ALL DONE"
		c.buy.TextSize = 20
		c.buy.BackgroundColor3 = not cost and rgb(64, 122, 78) or p.buttons >= cost and BLOOD or rgb(84, 62, 62)
		c.ring.Color = level > 0 and GOLD or rgb(110, 76, 50)
		if c.level and level > c.level then -- got it!
			Ui.oneShot(Config.Sounds.bell, 0.6, 1 + level * 0.09, 1)
			c.grow.Scale = 1.06
			Ui.tween(c.grow, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
			c.pips[level].BackgroundColor3 = Color3.new(1, 1, 1)
			Ui.tween(c.pips[level], 0.6, { BackgroundColor3 = GOLD })
		end
		c.level = level
	end
end

---------------------------------------------------------------- TURNING THE PAGES
function drawAll()
	local p = Ui.profile
	if not p then return end
	stock()
	purse.set(p.buttons, win.frame.Visible)
	for key, b in tabs do b.BackgroundColor3, b.TextColor3 = key == now and GOLD or KEY, key == now and INK or BONE end
	tabs.cases.Dot.Visible = Stall.waiting() > 0
	tabs.cases.Dot.Text = tostring(Stall.waiting())
	if not win.frame.Visible then return end
	for name, f in pages do f.Visible = name == now end
	glass.Visible = now ~= "cases" and now ~= "upgrades"
	if now == "today" then
		for _, c in shelfCards do
			local mine = owns(c.item)
			c.stamp.Visible = mine
			c.price.frame.Visible = not mine
			if c.was then c.was.Visible = not mine end
			c.view.ImageTransparency = mine and 0.45 or 0
			c.price.label.TextColor3 = p.buttons >= C.onShelf(shelfDay, c.item.id).price and GOLD or rgb(216, 96, 88)
			c.pick(chosen == c.item)
		end
	elseif now == "cases" then chooseCase(caseNow or C.Cases[1])
	elseif now == "wardrobe" then drawWard()
	elseif now == "upgrades" then drawUps()
	elseif now == "you" then drawYou() end
	if glass.Visible then inspect(now ~= "you" and chosen or nil) end
end
function Stall.go(name, item)
	now = name
	if item then chosen = item end
	if name == "today" then stock() local on = chosen and C.onShelf(C.day(), chosen.id) if not on then chosen = shelfCards[1] and shelfCards[1].item end
	elseif name == "wardrobe" then
		if item then slotNow = item.slot end
		if not chosen or chosen.slot ~= slotNow then chosen = nil for _, i in C.Items do if i.slot == slotNow and wearing(i) then chosen = i end end end
	end
	if not win.frame.Visible then win.show() end
	drawAll()
end
for i, t in { { "today", "Today" }, { "cases", "Cases" }, { "wardrobe", "Wardrobe" }, { "upgrades", "Upgrades" }, { "you", "You" } } do
	tabs[t[1]] = button({ Name = t[1], Size = UDim2.fromOffset(148, 42), Position = UDim2.fromOffset((i - 1) * 157, 0), FontFace = Ui.TITLE, TextSize = 25, Text = t[2] }, body, function() Stall.go(t[1]) end)
	if t[1] == "cases" then corner(text({ Name = "Dot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -5, 0, 3), Size = UDim2.fromOffset(25, 25), FontFace = Ui.TITLE, TextSize = 18, TextColor3 = INK, TextStrokeTransparency = 1, BackgroundTransparency = 0, BackgroundColor3 = rgb(150, 232, 130), Visible = false, ZIndex = 4 }, tabs.cases), UDim.new(1, 0)) end
end
Stall.draw = function() drawAll() end
local show = win.show
function win.show() show() drawAll() end

RunService.RenderStepped:Connect(function(dt)
	if not win.frame.Visible or Stall.busy then return end
	local t = os.clock()
	rays.Rotation = t * 7 % 360
	for _, g in game:GetService("CollectionService"):GetTagged("GrandmaSpin") do g.Rotation = t * 90 % 360 end
	if glass.Visible then
		if not turning and os.clock() - lastDrag > 2.5 then yaw += dt * 16 end
		stage.step(dt)
		if not stage.trail then stage.orbit(yaw) end
	end
	if now == "cases" and caseStage and caseNow then -- it wants to be opened
		local b = t % 3.4
		local hop = b < 0.5 and math.sin(b / 0.5 * math.pi) or 0
		local wob = b < 0.9 and math.sin(b * 34) * 0.05 * (1 - b / 0.9) or 0
		caseStage.turn += dt * (b < 0.9 and 7 or 0.8)
		caseStage.setCase(CFrame.new(0, hop * 0.24, 0) * CFrame.Angles(0, math.sin(t * 0.7) * 0.22, wob), hop * 0.16)
	end
	if hovered and hovered.thumb.stage and hovered.button:IsDescendantOf(win.frame) then -- the one under the mouse has a look round
		local s = hovered.thumb.stage
		s.home = s.home or s.yaw
		s.step(dt)
		if not s.trail then s.orbit(s.home + math.sin(t * 1.6) * 32) end
	end
end)
task.spawn(function() -- the clock over the shelf
	while true do
		if win.frame.Visible then
			local left = C.untilNext()
			timer.Text = string.format("New things in %02d:%02d:%02d", left // 3600, left % 3600 // 60, left % 60)
			if shelfDay and shelfDay ~= C.day() then drawAll() end
		end
		task.wait(0.5)
	end
end)
return Stall
