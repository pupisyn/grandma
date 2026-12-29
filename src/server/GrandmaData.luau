-- SAVING: Buttons, cosmetics, stats, badges, the ledger, settings and leaderboards
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local BadgeService = game:GetService("BadgeService")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))

local Data = { profiles = {}, canSave = true }
local push = Instance.new("RemoteEvent")
push.Name = "GrandmaProfile"
push.Parent = RS

local store, boards = nil, {}
local ok = pcall(function()
	store = DataStoreService:GetDataStore("GrandmaPlayers_live1") -- "GrandmaPlayers_v1" only holds one old test save
	for _, name in { "Escapes", "Fastest", "Perfect", "Revives", "Survival" } do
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
		owned = { torch_warm = true }, equipped = { torch = "torch_warm" },
		stats = { runs = 0, escapes = 0, deaths = 0, playtime = 0, best = 0, perfect = 0, tasks = 0, revives = 0, saves = 0 },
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

function Data.push(player)
	local p = Data.profiles[player]
	if not p then return end
	player:SetAttribute("Buttons", p.buttons)
	player:SetAttribute("Torch", p.equipped.torch)
	player:SetAttribute("Hat", p.equipped.hat)
	push:FireClient(player, { buttons = p.buttons, owned = p.owned, equipped = p.equipped, stats = p.stats, badges = p.badges, endings = p.endings, ledger = p.ledger, settings = p.settings, saving = Data.canSave })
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
	local profile = fill(data or blank())
	profile.lock = nil
	profile.unsaved = data == nil -- never overwrite a save we couldn't read
	Data.profiles[player] = profile
	Data.push(player)
end

function Data.save(player, leaving)
	local p = Data.profiles[player]
	if not p or not Data.canSave or p.unsaved then return end
	local copy = {}
	for k, v in p do if k ~= "unsaved" then copy[k] = v end end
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
	Data.push(player)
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
	if item.unlock then return p.badges[item.unlock] == true end
	return item.price == 0 or p.owned[item.id] == true
end

---------------------------------------------------------------- LEADERBOARDS
function Data.score(player)
	local p = Data.profiles[player]
	if not p or not Data.canSave then return end
	local s, id = p.stats, tostring(player.UserId)
	local scores = { Escapes = s.escapes, Perfect = s.perfect, Revives = s.revives }
	if s.best > 0 then scores.Fastest = s.best end
	if s.runs >= 3 then scores.Survival = math.floor(s.escapes / s.runs * 100) end
	for name, value in scores do
		if value > 0 then pcall(function() boards[name]:SetAsync(id, math.floor(value), { player.UserId }) end) end
	end
end

local names = {}
local function nameOf(id)
	if not names[id] then
		local good, n = pcall(Players.GetNameFromUserIdAsync, Players, id)
		names[id] = good and n or "Someone"
	end
	return names[id]
end
local function show(name, value)
	if name == "Fastest" then return string.format("%d:%02d", value // 60, value % 60) end
	return name == "Survival" and value .. "%" or tostring(value)
end
function Data.refreshBoards(folder)
	if not Data.canSave then
		for name in boards do folder[name].Face.Gui.Rows.Text = "Scores show here\nonce saving is on." end
		return
	end
	for name, board in boards do
		local good, page = pcall(function() return board:GetSortedAsync(name == "Fastest", 8):GetCurrentPage() end)
		if good then
			local lines = {}
			for i, e in page do table.insert(lines, string.format('<font color="#c9a45c">%d.</font>  %s   %s', i, nameOf(tonumber(e.key)), show(name, e.value))) end
			folder[name].Face.Gui.Rows.Text = #lines > 0 and table.concat(lines, "\n") or "Nobody yet.\nBe the first."
		end
		task.wait(1)
	end
end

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
	while left > 0 and os.clock() - t < 20 do task.wait(0.1) end
end)
task.spawn(function()
	while true do
		task.wait(60)
		for player in Data.profiles do Data.stat(player, "playtime", 1) end
		if os.clock() % 120 < 60 then for player in table.clone(Data.profiles) do Data.save(player, false) end end
	end
end)

return Data
