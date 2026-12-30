-- SAVING: Buttons, cosmetics, stats, badges, the ledger, settings and leaderboards
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local BadgeService = game:GetService("BadgeService")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local C = Config.Cosmetics
local Look = require(RS:WaitForChild("GrandmaLook"))

local Data = { profiles = {}, canSave = true }
Data.LOOKS = { tone = #Look.TONES, hair = #Look.STYLES, hairColour = #Look.HAIR } -- how many there are of each
local push = Instance.new("RemoteEvent")
push.Name = "GrandmaProfile"
push.Parent = RS

local store, boards = nil, {}
local ok = pcall(function()
	store = DataStoreService:GetDataStore("GrandmaPlayers_live1") -- "GrandmaPlayers_v1" only holds one old test save
	for _, name in { "Escapes", "Fastest", "Perfect", "Earned", "Endings" } do
		boards[name] = DataStoreService:GetOrderedDataStore("GrandmaBoard_" .. name .. "_v1")
	end
end)
if not ok then Data.canSave = false end
-- FOR TESTING IN STUDIO: add one of these as an attribute on Workspace, and nothing gets saved while it's there
--   GrandmaPractice = true   she can't take you
--   GrandmaAct = 2, 3 or 4   start from that act
--   GrandmaNoSave = true     play normally, just don't save
if RunService:IsStudio() and (workspace:GetAttribute("GrandmaPractice") or workspace:GetAttribute("GrandmaNoSave") or workspace:GetAttribute("GrandmaAct")) then Data.canSave = false end

local function blank()
	return {
		buttons = Config.StartingButtons,
		owned = {}, equipped = { torch = "torch_warm", skin = "skin_pyjamas" },
		look = { hair = 1, hairColour = 2 }, -- (tone is worked out from their own avatar the first time)
		crates = { storm = 0, nightmare = 0 }, luck = { pity = 0, crate = 0, opened = 0 }, freeTin = 0,
		upgrades = {}, bag = {}, -- (Config.Upgrades and Config.Bag)
		stats = { earned = 0, runs = 0, escapes = 0, deaths = 0, playtime = 0, best = 0, perfect = 0, tasks = 0, revives = 0, saves = 0 },
		badges = {}, endings = {}, ledger = {},
		settings = { sens = 1, bob = true, flashes = true },
	}
end
local function fill(data)
	for k, v in blank() do
		if data[k] == nil then data[k] = v
		elseif type(v) == "table" then for k2, v2 in v do if data[k][k2] == nil then data[k][k2] = v2 end end end
	end
	return data
end

function Data.get(player) return Data.profiles[player] end

-- what they've got on in one place (or the plain thing, if that isn't theirs any more)
local function wearing(player, p, slot)
	local item = p.equipped[slot] and C.item(p.equipped[slot])
	return item and item.slot == slot and Data.owns(player, item) and item.id or C.FREE[slot]
end
function Data.push(player)
	local p = Data.profiles[player]
	if not p then return end
	local on = {}
	for _, s in C.Slots do on[ s[1] ] = wearing(player, p, s[1]) end
	player:SetAttribute("Buttons", p.buttons)
	for slot, name in { torch = "Torch", skin = "Skin", back = "Back", pet = "Pet", trail = "Trail" } do player:SetAttribute(name, on[slot]) end
	local skin, head = C.item(on.skin), on.head and C.item(on.head)
	if skin and skin.full then head = nil end -- no room on top of a grandfather clock
	player:SetAttribute("Head", head and head.id or nil)
	player:SetAttribute("Cover", head and head.cover or nil)
	player:SetAttribute("Tone", p.look.tone)
	player:SetAttribute("Hair", p.look.hair)
	player:SetAttribute("HairColour", p.look.hairColour)
	push:FireClient(player, { upgrades = p.upgrades, bag = p.bag, buttons = p.buttons, owned = p.owned, equipped = p.equipped, stats = p.stats, badges = p.badges, endings = p.endings, ledger = p.ledger, settings = p.settings, look = p.look, crates = p.crates, luck = p.luck, freeTin = p.freeTin, saving = Data.canSave })
end
-- the nearest of our skin tones to the one on their own avatar
local function toneOf(player)
	local best, near = 3, nil
	pcall(function()
		local c = Players:GetHumanoidDescriptionFromUserId(math.max(1, player.UserId)).HeadColor
		for i, t in Look.TONES do
			local d = (c.R - t.R) ^ 2 + (c.G - t.G) ^ 2 + (c.B - t.B) ^ 2
			if not near or d < near then best, near = i, d end
		end
	end)
	return best
end

-- one server owns a save at a time, so hopping between lobby and match can't lose anything
function Data.load(player)
	local data
	if Data.canSave then
		for try = 1, 6 do
			local locked = false
			local good, result = pcall(function()
				return store:UpdateAsync("User_" .. player.UserId, function(old)
					old = old or blank()
					local l = old.lock
					if l and l.job ~= game.JobId and os.time() - l.time < 200 and try < 6 then locked = true return nil end
					old.lock = { job = game.JobId, time = os.time() }
					return old, { player.UserId }
				end)
			end)
			if good and not locked then data = result break end
			if not good and RunService:IsStudio() then Data.canSave = false break end
			task.wait(2)
		end
	end
	if not player.Parent then return end
	if data and data.stats and data.stats.earned == nil then data.stats.earned = math.max(0, (data.buttons or 0) - Config.StartingButtons) end -- (an old save: near enough)
	local profile = fill(data or blank())
	profile.lock = nil
	profile.unsaved = data == nil -- never overwrite a save we couldn't read
	local old = profile.equipped.hat and C.item(profile.equipped.hat) -- there used to be one place for everything: now there are five
	if old and not profile.equipped[old.slot] then profile.equipped[old.slot] = old.id end
	profile.equipped.hat = nil
	if game:GetService("RunService"):IsStudio() and workspace:GetAttribute("GrandmaRich") then profile.buttons = 99999 profile.crates = { storm = 5, nightmare = 5 } end -- (testing)
	if RunService:IsStudio() and not Data.canSave and workspace:GetAttribute("GrandmaEndings") then for i, e in Config.Endings do if i <= workspace:GetAttribute("GrandmaEndings") then profile.endings[e.key] = true end end end -- (testing the gallery)
	if not profile.look.tone then profile.look.tone = toneOf(player) end
	if not player.Parent then return end
	Data.profiles[player] = profile
	Data.push(player)
end

function Data.save(player, leaving)
	local p = Data.profiles[player]
	if not p or not Data.canSave or p.unsaved then return end
	local copy = {}
	for k, v in p do if k ~= "unsaved" and k ~= "sentScores" then copy[k] = v end end
	if not leaving then copy.lock = { job = game.JobId, time = os.time() } end
	pcall(function()
		store:UpdateAsync("User_" .. player.UserId, function(old)
			if old and old.lock and old.lock.job ~= game.JobId then return nil end
			return copy, { player.UserId }
		end)
	end)
end

function Data.add(player, amount)
	local p = Data.profiles[player]
	if not p then return end
	p.buttons = math.max(0, math.floor(p.buttons + amount + 0.5))
	if amount > 0 then p.stats.earned = (p.stats.earned or 0) + math.floor(amount + 0.5) end
	Data.push(player)
end
-- the bus: pack something for next time, or put it back (you get your Buttons back)
function Data.pack(player, kind)
	local p = Data.profiles[player]
	if not p then return end
	for _, b in Config.Bag do
		if b.kind == kind then
			local at = table.find(p.bag, kind)
			if at then
				table.remove(p.bag, at)
				p.buttons += b.price
				Data.push(player)
			elseif #p.bag < Config.BagSize and Data.spend(player, b.price) then
				table.insert(p.bag, kind)
				Data.push(player)
			end
			return
		end
	end
end
function Data.upgrade(player, key)
	local p = Data.profiles[player]
	if not p then return end
	for _, u in Config.Upgrades do
		if u.key == key then
			local level = p.upgrades[key] or 0
			local price = u.cost[level + 1]
			if price and Data.spend(player, price) then
				p.upgrades[key] = level + 1
				Data.push(player)
			end
			return
		end
	end
end
function Data.spend(player, amount)
	local p = Data.profiles[player]
	if not p or p.buttons < amount then return false end
	p.buttons -= amount
	Data.push(player)
	return true
end
function Data.stat(player, key, change)
	local p = Data.profiles[player]
	if p then p.stats[key] = (p.stats[key] or 0) + change end
end

function Data.badge(player, key)
	local p = Data.profiles[player]
	if not p or p.badges[key] then return nil end
	for _, b in Config.Badges do
		if b.key == key then
			p.badges[key] = true
			RS.GrandmaEvent:FireClient(player, "toast", "Badge: " .. b.name, b.how)
			if b.id ~= 0 then task.spawn(pcall, BadgeService.AwardBadgeAsync, BadgeService, player.UserId, b.id) end
			Data.push(player)
			return b.name -- only when it's new
		end
	end
	return nil
end

function Data.ledger(player, number)
	local p = Data.profiles[player]
	if not p then return end
	local key = "n" .. number
	if not p.ledger[key] then
		p.ledger[key] = true
		local n = 0
		for _ in p.ledger do n += 1 end
		if n >= #Config.Ledger then Data.badge(player, "FullLedger") end
	end
	Data.push(player)
end

-- can they wear it?
function Data.owns(player, item)
	local p = Data.profiles[player]
	if not p or not item then return false end
	if item.from == "free" then return true end
	if item.from == "badge" and p.badges[item.badge] then return true end
	return p.owned[item.id] == true
end
-- won a crate: kind = "storm" (Hard) or "nightmare"
function Data.crate(player, kind)
	local p = Data.profiles[player]
	if not p then return end
	p.crates[kind] = (p.crates[kind] or 0) + 1
	Data.push(player)
end

---------------------------------------------------------------- LEADERBOARDS
-- Written the moment a game finishes (win or lose), and again whenever somebody leaves, so nobody's score can go missing.
-- Everybody who's ever finished a game is on at least one of these.
local function scores(p)
	local s, found = p.stats, 0
	for _ in p.endings do found += 1 end
	return { Escapes = s.escapes, Fastest = s.best, Perfect = s.perfect, Earned = s.earned or 0, Endings = found }
end
local writing = 0
function Data.score(player)
	local p = Data.profiles[player]
	if not p or not Data.canSave or p.unsaved then return end
	local id, sent = tostring(player.UserId), p.sentScores or {}
	p.sentScores = sent
	for name, value in scores(p) do
		value = math.floor(value)
		if value > 0 and sent[name] ~= value then
			writing += 1
			task.spawn(function()
				for try = 1, 3 do
					local good, err = pcall(function() boards[name]:SetAsync(id, value, { player.UserId }) end)
					if good then sent[name] = value break end
					if try == 3 then warn("Leaderboard", name, "didn't save:", err) end
					task.wait(2 * try)
				end
				writing -= 1
			end)
		end
	end
end

local names = {}
local function nameOf(id)
	if not names[id] then
		local good, n = pcall(Players.GetNameFromUserIdAsync, Players, id)
		if not good then return "Player " .. id end -- (ask again next time)
		names[id] = n
	end
	return names[id]
end
local function show(name, value)
	if name == "Fastest" then return string.format("%d:%02d", value // 60, value % 60) end
	local s = tostring(value)
	while true do local t, n = s:gsub("^(%d+)(%d%d%d)", "%1,%2") s = t if n == 0 then return s end end
end
local MEDALS = { Color3.fromRGB(255, 208, 92), Color3.fromRGB(206, 214, 224), Color3.fromRGB(214, 140, 84) }
local function label(parent, props)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency, l.FontFace, l.TextColor3, l.TextTruncate = 1, Font.new(Config.BodyFont), Color3.fromRGB(238, 226, 200), Enum.TextTruncate.AtEnd
	for k, v in props do l[k] = v end
	l.Parent = parent
	return l
end
-- one line on a board: medal, face, name, score
local function row(gui, n)
	local f = gui:FindFirstChild("Row" .. n)
	if f then return f end
	f = Instance.new("Frame")
	f.Name, f.BackgroundColor3, f.BackgroundTransparency, f.BorderSizePixel = "Row" .. n, Color3.fromRGB(255, 226, 170), n % 2 == 0 and 0.94 or 1, 0
	f.Size, f.Position = UDim2.new(1, -40, 0.098, 0), UDim2.new(0, 20, 0.17 + (n - 1) * 0.1, 0)
	label(f, { Name = "Place", Size = UDim2.fromScale(0.1, 1), Text = tostring(n), TextSize = n <= 3 and 46 or 34, FontFace = Font.new(Config.TitleFont), TextColor3 = MEDALS[n] or Color3.fromRGB(150, 128, 92) })
	local face = Instance.new("ImageLabel")
	face.Name, face.Size, face.Position, face.BackgroundColor3, face.BorderSizePixel = "Face", UDim2.new(0, 46, 0, 46), UDim2.new(0.11, 0, 0.5, -23), Color3.fromRGB(60, 40, 30), 0
	local c = Instance.new("UICorner") c.CornerRadius, c.Parent = UDim.new(1, 0), face
	local st = Instance.new("UIStroke") st.Color, st.Thickness, st.Parent = MEDALS[n] or Color3.fromRGB(110, 86, 56), 2, face
	face.Parent = f
	label(f, { Name = "Who", Size = UDim2.fromScale(0.53, 1), Position = UDim2.fromScale(0.2, 0), TextSize = 34, TextXAlignment = Enum.TextXAlignment.Left })
	label(f, { Name = "Score", Size = UDim2.fromScale(0.25, 1), Position = UDim2.fromScale(0.74, 0), TextSize = 36, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = MEDALS[n] or Color3.fromRGB(226, 190, 120) })
	f.Parent = gui
	return f
end
-- name = which list, title = what's painted at the top
local TITLES = { Escapes = "Most Escapes", Fastest = "Fastest Escape", Perfect = "Perfect Tasks", Earned = "Most Buttons Earned", Endings = "Endings Found" }
local function put(board, name, list, note)
	local gui = board.Face.Gui
	gui.Title.Text, gui.Title.Size, gui.Title.TextSize = TITLES[name], UDim2.new(1, 0, 0.15, 0), 74
	gui.Rows.Visible = note ~= nil
	gui.Rows.Text = note or ""
	for n = 1, 8 do
		local f, e = row(gui, n), list and list[n]
		f.Visible = e ~= nil
		if e then
			f.Who.Text, f.Score.Text = nameOf(e.id), show(name, e.value)
			f.Face.Image = "rbxthumb://type=AvatarHeadShot&id=" .. math.max(1, e.id) .. "&w=100&h=100"
		end
	end
end
function Data.refreshBoards(folder)
	local where = { Escapes = "Escapes", Fastest = "Fastest", Perfect = "Perfect", Earned = "Revives", Endings = "Survival" } -- (which stand each one's painted on)
	for name, stand in where do
		local board = folder:FindFirstChild(stand)
		if not board then continue end
		if not Data.canSave then put(board, name, nil, "Scores show here in the\npublished game.\n(Not while you're testing.)") continue end
		local good, page = pcall(function() return boards[name]:GetSortedAsync(name == "Fastest", 8):GetCurrentPage() end)
		if good then
			local list = {}
			for _, e in page do table.insert(list, { id = tonumber(e.key) or 1, value = e.value }) end
			put(board, name, #list > 0 and list or nil, #list == 0 and "Nobody yet.\nFinish a game and you're first." or nil)
		else
			warn("Leaderboard", name, "couldn't be read:", page)
			if not board:GetAttribute("Read") then put(board, name, nil, "Whitlock's still painting this one.\nBack in a minute.") end
		end
		if good then board:SetAttribute("Read", true) end
		task.wait(0.6)
	end
end
function Data.stillWriting() return writing > 0 end

---------------------------------------------------------------- EVERY SETTING the menus send (volume sliders, camera shake and so on)
task.spawn(function()
	local action = RS:WaitForChild("GrandmaAction")
	action.OnServerEvent:Connect(function(player, kind, key, value)
		local p = Data.profiles[player]
		if kind ~= "set" or not p or type(key) ~= "string" or not key:match("^%a[%w_]*$") or #key > 20 then return end
		if type(value) == "number" and value == value then value = math.clamp(value, 0, 3)
		elseif type(value) ~= "boolean" then return end
		if key == "sens" then value = math.max(value, 0.1) end
		if p.settings[key] == nil then
			local n = 0
			for _ in p.settings do n += 1 end
			if n >= 24 then return end
		end
		p.settings[key] = value
	end)
end)

---------------------------------------------------------------- COMING AND GOING
Players.PlayerAdded:Connect(Data.load)
for _, player in Players:GetPlayers() do task.spawn(Data.load, player) end
Players.PlayerRemoving:Connect(function(player)
	Data.score(player)
	Data.save(player, true)
	Data.profiles[player] = nil
end)
game:BindToClose(function()
	local left = 0
	for _, player in Players:GetPlayers() do
		left += 1
		task.spawn(function() Data.save(player, true) left -= 1 end)
	end
	local t = os.clock()
	while (left > 0 or Data.stillWriting()) and os.clock() - t < 20 do task.wait(0.1) end
end)
task.spawn(function()
	while true do
		task.wait(60)
		for player in Data.profiles do Data.stat(player, "playtime", 1) end
		if os.clock() % 120 < 60 then for player in table.clone(Data.profiles) do Data.save(player, false) end end
	end
end)

return Data
