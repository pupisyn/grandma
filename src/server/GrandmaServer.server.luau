-- GRANDMA'S BEEN WEIRD LATELY (version 4): the middle of everything.
-- It runs the lobby portals, one match at a time, captures and revives, lights and storms, and joins the other scripts together:
--   GrandmaPeople  every person: Grandma, villagers, kid-sized players, animations
--   GrandmaBody    sitting, crawling, wardrobes, doors
--   GrandmaItems   things you can hold: torches, keys, tea
--   GrandmaBench   the shared minigames
--   GrandmaTeam    the team's jobs, and jobs for two
--   GrandmaBrain   how Grandma and the Regulars think
--   GrandmaStory   the four acts and the endings      GrandmaBus   the bus, and the film on the way in
--   GrandmaData    saving        GrandmaLobbyPeople   who's standing about in the village
-- Easy numbers are in ReplicatedStorage.GrandmaConfig. Rooms and areas are in ReplicatedStorage.GrandmaPlace.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local PhysicsService = game:GetService("PhysicsService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")

local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local map = workspace:WaitForChild("GrandmaGame")
local lobby = map:WaitForChild("Lobby")
local AREAS = {}
for area, folder in Place.AREA_FOLDERS do AREAS[area] = map:WaitForChild(folder) end
local rng = Random.new()

---------------------------------------------------------------- THE KIT: everything the other scripts can use
local Kit = {
	Config = Config, Place = Place, map = map, lobby = lobby, hall = AREAS.house, AREAS = AREAS, rng = rng, Tween = TweenService,
	match = nil, -- the match being played, or nil
	hooks = { match = {}, finish = {}, reset = {}, character = {}, leave = {} },
}
-- Kit.on("match", f(m))       a match has just been set up (before the story starts)
-- Kit.on("finish", f(m))      it's over: tidy up anything you made
-- Kit.on("reset", f())        put the building back how it was
-- Kit.on("character", f(player, char))   Kit.on("leave", f(player))
function Kit.on(what, f) table.insert(Kit.hooks[what], f) end
local function fire(what, ...)
	for _, f in Kit.hooks[what] do
		local ok, err = pcall(f, ...)
		if not ok then warn("Grandma", what, "error:", err) end
	end
end
function Kit.newRemote(class, name)
	local r = Instance.new(class)
	r.Name = name
	r.Parent = RS
	return r
end
local remote = Kit.newRemote("RemoteEvent", "GrandmaEvent") -- server tells players things
local action = Kit.newRemote("RemoteEvent", "GrandmaAction") -- menu buttons: buy, wear, settings, revive, bingo
local lookRemote = Kit.newRemote("UnreliableRemoteEvent", "GrandmaLook") -- where each player is looking
Kit.remote, Kit.action = remote, action
local Data = require(script.Parent:WaitForChild("GrandmaData"))
Kit.Data = Data

-- people are solid: you can't walk through villagers, Grandma or each other
PhysicsService:RegisterCollisionGroup("GrandmaNPC")
PhysicsService:RegisterCollisionGroup("GrandmaPlayers")
PhysicsService:CollisionGroupSetCollidable("GrandmaNPC", "GrandmaNPC", false)

---------------------------------------------------------------- SMALL HELPERS
function Kit.otherThan(list, value)
	local pick
	repeat pick = list[rng:NextInteger(1, #list)] until pick ~= value
	return pick
end
function Kit.pickFrom(list, n)
	local all = table.clone(list)
	rng:Shuffle(all)
	while #all > n do table.remove(all) end
	return all
end
local function rootOf(player)
	local char = player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health > 0 then return char:FindFirstChild("HumanoidRootPart") end
	return nil
end
Kit.rootOf = rootOf
Kit.areaAt, Kit.roomAt, Kit.roomName = Place.areaAt, Place.roomAt, Place.roomName

-- put a player somewhere. pos = where their feet go
local function moveTo(player, pos, lookAt)
	pcall(function() player:RequestStreamAroundAsync(pos, 5) end)
	local root = rootOf(player)
	if not root then return end
	if Kit.standUp then Kit.standUp(player) end
	root.Anchored = false
	local hum = player.Character:FindFirstChildOfClass("Humanoid")
	local at = pos + Vector3.new(0, (hum and hum.HipHeight or 2) + root.Size.Y / 2 + 0.1, 0)
	local flat = lookAt and Vector3.new(lookAt.X, at.Y, lookAt.Z)
	player.Character:PivotTo(flat and (flat - at).Magnitude > 0.1 and CFrame.lookAt(at, flat) or CFrame.new(at))
	root.AssemblyLinearVelocity = Vector3.zero
	remote:FireClient(player, "face", flat)
end
Kit.moveTo = moveTo

local PLAYER_ATTRIBUTES = { "InMatch", "Hiding", "Captured", "Weak", "Number", "Role", "GrabbedUntil", "SnaredUntil", "StaggeredUntil", "Seated", "Holding", "Carrying" }
local function toLobby(player)
	for _, a in PLAYER_ATTRIBUTES do player:SetAttribute(a, nil) end
	player.CameraMode = Enum.CameraMode.Classic
	player.CameraMaxZoomDistance = 30
	remote:FireClient(player, "clear")
	local spawn = lobby.LobbySpawn
	moveTo(player, spawn.Position + Vector3.new(rng:NextNumber(-4, 4), 0.2, rng:NextNumber(-3, 3)), spawn.Position + spawn.CFrame.LookVector * 40)
end
Kit.toLobby = toLobby

-- a sound that comes from somewhere. far = how many studs away you can still hear it
function Kit.sound3D(parent, id, volume, far)
	local player = Instance.new("AudioPlayer")
	player.Asset = Config.asset(id)
	player.Volume = volume
	local emitter = Instance.new("AudioEmitter")
	emitter:SetDistanceAttenuation({ [0] = 1, [8] = 1, [far * 0.5] = 0.35, [far] = 0 })
	local wire = Instance.new("Wire")
	wire.SourceInstance, wire.TargetInstance = player, emitter
	emitter.Parent, wire.Parent, player.Parent = parent, player, parent
	return player
end
function Kit.playAt(m, pos, id, volume, far)
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
	p.Size, p.Position = Vector3.one, pos
	p.Parent = m and m.junk or workspace
	Kit.sound3D(p, id, volume, far):Play()
	task.delay(8, function() p:Destroy() end)
end

---------------------------------------------------------------- TALKING TO PLAYERS
function Kit.tell(m, ...) for player in m.audience do remote:FireClient(player, ...) end end
function Kit.say(m, who, text, secs)
	if m.over then return end
	Kit.tell(m, "say", who, text, secs or 4)
	task.wait(secs or 4)
end
-- someone can still play on (or is deciding whether to buy a revive)
function Kit.anyoneLeft(m) return next(m.players) ~= nil or os.clock() < m.hopeUntil end
local tell, anyoneLeft = Kit.tell, Kit.anyoneLeft

---------------------------------------------------------------- LIGHTS
-- every lamp is a Model in <area>.Lamps with parts called Bulb. Lamps with the attribute Steady (candles, fires) don't need the power
local function switch(lamp, on)
	if lamp:GetAttribute("Steady") then return end
	for _, d in lamp:GetDescendants() do
		if d:IsA("Light") or d:IsA("Beam") then d.Enabled = on
		elseif d:IsA("BasePart") and d.Name == "Bulb" then d.Material = on and Enum.Material.Neon or Enum.Material.Glass end
	end
end
function Kit.setLights(area, on)
	for _, lamp in AREAS[area].Lamps:GetChildren() do switch(lamp, on) end
	map:SetAttribute("Dark_" .. area, not on)
end
function Kit.setRoomLights(room, on) -- just one room, like "KI"
	local r = Place.ROOMS[room]
	for _, lamp in AREAS[r.area].Lamps:GetChildren() do if lamp:GetAttribute("Room") == room then switch(lamp, on) end end
end
function Kit.flicker(area)
	for _ = 1, 2 do
		Kit.setLights(area, false)
		task.wait(0.4)
		Kit.setLights(area, true)
		task.wait(0.5)
	end
end
function Kit.lightning() map:SetAttribute("Lightning", (map:GetAttribute("Lightning") or 0) + 1) end
-- planks nailed over a doorway: BlockA, BlockB, BlockC, FrontLock
function Kit.setBoards(name, up)
	for _, p in AREAS.house[name]:GetChildren() do p.Transparency, p.CanCollide, p.CanQuery = up and 0 or 1, up, up end
end

---------------------------------------------------------------- THE OTHER SCRIPTS
for _, name in { "GrandmaPeople", "GrandmaBody", "GrandmaItems", "GrandmaBench", "GrandmaTeam", "GrandmaBrain", "GrandmaScares", "GrandmaBus" } do require(script.Parent:WaitForChild(name))(Kit) end
local Story = require(script.Parent:WaitForChild("GrandmaStory"))(Kit)

---------------------------------------------------------------- CAUGHT, FREED, GONE FOR GOOD
local function dieForGood(m, player, info)
	m.captured[player], m.players[player] = nil, nil
	m.dead[player] = info
	player:SetAttribute("Captured", nil)
	player:SetAttribute("InMatch", nil)
	if not info.died then info.died = true Data.stat(player, "deaths", 1) end
	player.CameraMode = Enum.CameraMode.Classic
	Kit.closeTask(player)
	Kit.dropAll(player)
	tell(m, "say", "", player.DisplayName .. " is one of the Regulars now.", 4)
	local profile = Data.get(player)
	local can = not m.noRevives and info.revives < Config.RevivesPerRun and profile ~= nil and profile.buttons >= Config.ReviveCost
	info.canRevive = can
	local alone = next(m.players) == nil -- then the game waits for you to decide
	if can and alone then m.hopeUntil = math.max(m.hopeUntil, os.clock() + 17) end
	remote:FireClient(player, "died", Config.ReviveCost, can, profile and profile.buttons or 0, alone and 14 or nil)
	task.spawn(function()
		moveTo(player, lobby.LobbySpawn.Position)
		if m.dead[player] then remote:FireClient(player, "spectate", true) end
	end)
end

-- came back once already? you look a bit see-through
local function ghostly(char, on)
	if not char then return end
	for _, d in char:GetDescendants() do
		if d:IsA("BasePart") and d.Name ~= "HumanoidRootPart" and d.Name ~= "GrandmaHat" then
			local was = d:GetAttribute("Was")
			if on and not was and d.Transparency < 0.5 then
				d:SetAttribute("Was", d.Transparency)
				d.Transparency = 0.5
			elseif not on and was then
				d.Transparency = was
				d:SetAttribute("Was", nil)
			end
		end
	end
end
local function revive(m, player)
	local info = m.dead[player]
	if not info or m.noRevives or info.revives >= Config.RevivesPerRun or not Data.spend(player, Config.ReviveCost) then return end
	info.revives += 1
	info.weak = true
	info.safeUntil = os.clock() + 9
	m.dead[player], m.players[player] = nil, info
	Data.stat(player, "revives", 1)
	player:SetAttribute("InMatch", true)
	player:SetAttribute("Weak", true)
	player.CameraMode = Enum.CameraMode.LockFirstPerson
	player.ReplicationFocus = nil
	ghostly(player.Character, true)
	remote:FireClient(player, "revived")
	local back = m.spots[m.reviveAt or "PlayerStart"] moveTo(player, back.Position, back.Position + back.CFrame.LookVector * 10)
	tell(m, "say", "", player.DisplayName .. " is back... sort of.", 4)
end

local function removePlayer(m, player)
	local info = m.players[player]
	if info then info.cupboard = nil end
	m.players[player], m.captured[player], m.dead[player], m.audience[player] = nil, nil, nil, nil
end

-- Grandma's got you. The Brain calls this once she has hold of somebody
function Kit.caught(m, player)
	local info = m.players[player]
	if not info then return end
	if RunService:IsStudio() and workspace:GetAttribute("GrandmaPractice") then -- Studio only: she can't take you
		info.safeUntil = os.clock() + 8
		m.junk:SetAttribute("PracticeCatches", (m.junk:GetAttribute("PracticeCatches") or 0) + 1)
		return
	end
	Kit.leaveCupboard(player, info)
	Kit.closeTask(player)
	Kit.dropAll(player)
	m.pauseUntil = os.clock() + 4.5
	if Kit.grabScene then task.spawn(Kit.grabScene, m, player) end -- her side of it: the lunge, the roar, the jump scare
	m.players[player] = nil
	m.captured[player] = info
	if m.called == player then m.called = nil end
	if next(m.players) == nil then
		-- nobody left to come and get you (but let the scare finish first)
		m.hopeUntil = math.max(m.hopeUntil, os.clock() + 5)
		task.wait(1.5)
		for p, i in table.clone(m.captured) do dieForGood(m, p, i) end
		return
	end
	info.diesAt = os.clock() + m.rules.capture
	player:SetAttribute("Captured", m.rules.capture)
	tell(m, "say", "", player.DisplayName .. " is tied up in the cellar cage. " .. m.rules.capture .. " seconds to free them!", 6)
	Kit.rescuePrompt(m)
	task.delay(1.5, function()
		if m.captured[player] then moveTo(player, m.spots["cellar.CageInside"].Position, m.spots["cellar.CageLock"].Position) end
	end)
end

---------------------------------------------------------------- ONE WHOLE GAME
local function resetWorld()
	for area in AREAS do Kit.setLights(area, true) end
	for _, name in { "BlockA", "BlockB", "BlockC", "FrontLock" } do Kit.setBoards(name, false) end
	for _, a in { "Storm", "Collapse" } do map:SetAttribute(a, nil) end
	fire("reset")
end

local function runMatch(list, modeName)
	modeName = Config.Modes[modeName] and modeName or "HARD"
	local m = {
		players = {}, captured = {}, dead = {}, audience = {}, prompts = {}, regulars = {}, guests = {}, open = {}, results = {}, items = {},
		jobs = {}, family = {}, mode = "idle", running = true, startCount = #list, anger = 0, mistakes = 0, pauseUntil = 0, hopeUntil = 0, pages = 0,
		modeName = modeName, rules = Config.Modes[modeName], started = os.clock(), storm = rng:NextNumber() < 0.65,
	}
	m.spots = setmetatable({}, { __index = function(_, key) -- m.spots.Kettle, or m.spots["cellar.Wires"]
		local area, name = key:match("^(%w+)%.(.+)$")
		local s = (area and AREAS[area] or AREAS.house).Spots:FindFirstChild(name or key)
		if not s then warn("Grandma: there's no spot called", key) end
		return s
	end })
	Kit.match = m
	m.junk = Instance.new("Folder")
	m.junk.Name = "MatchStuff"
	m.junk.Parent = map
	resetWorld()
	local numbers = {}
	for i = 1, 30 do numbers[i] = i end -- 31 is Dot, 32 is... well
	rng:Shuffle(numbers)
	for i, player in list do
		local goals = {}
		for _, g in Config.Goals do if not g.team or #list > 1 then table.insert(goals, g) end end
		local role, goal = Config.Roles[rng:NextInteger(1, #Config.Roles)], goals[rng:NextInteger(1, #goals)]
		m.players[player] = { safeUntil = 0, revives = 0, mistakes = 0, tasks = 0, rescues = 0, found = 0, pages = 0, number = numbers[i], role = role.key, goal = goal }
		m.audience[player] = m.players[player]
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		player:SetAttribute("InMatch", true)
		player:SetAttribute("Number", numbers[i])
		player:SetAttribute("Role", role.key)
		Data.stat(player, "runs", 1)
		remote:FireClient(player, "start", modeName, numbers[i], role.text, goal.text)
	end
	m.numbers = numbers
	fire("match", m)
	task.spawn(function() -- storms
		map:SetAttribute("Storm", m.storm)
		while m.running do
			task.wait(m.storm and rng:NextNumber(9, 22) or rng:NextNumber(40, 70))
			if m.running then Kit.lightning() end
		end
	end)
	task.spawn(function() -- tied up friends run out of time; people who are out watch the rest
		while m.running do
			task.wait(0.5)
			for player, info in table.clone(m.captured) do
				if info.diesAt and os.clock() > info.diesAt then dieForGood(m, player, info) end
			end
			local someone = next(m.players)
			for player in m.dead do if player.Parent then player.ReplicationFocus = someone and rootOf(someone) end end
		end
	end)
	local ok, err = pcall(Story.run, m)
	if not ok then warn("Grandma story error:", err) end
	m.ending = m.ending or "caught"
	m.mode, m.regularsHunt, m.over = "idle", false, true
	Story.finish(m, math.floor(os.clock() - m.started))
	task.wait(15) -- (the ending film)
	m.running = false
	for _, prompt in m.prompts do prompt:Destroy() end
	for player in m.audience do
		if m.players[player] then Kit.leaveCupboard(player, m.players[player]) end
		Kit.closeTask(player)
		if player.Parent then
			player.ReplicationFocus = nil
			ghostly(player.Character, false)
			task.spawn(toLobby, player)
			task.spawn(Data.score, player)
		end
	end
	fire("finish", m)
	m.junk:Destroy()
	resetWorld()
	Kit.match = nil
end

---------------------------------------------------------------- MESSAGES FROM PLAYERS
action.OnServerEvent:Connect(function(player, kind, a, b)
	local profile, m = Data.get(player), Kit.match
	if not profile then return end
	if kind == "ready" then Data.push(player) return end
	if kind == "buy" and type(a) == "string" then
		local item = Config.item(a)
		if item and item.price and not Data.owns(player, item) and Data.spend(player, item.price) then profile.owned[item.id] = true Data.push(player) end
	elseif kind == "wear" and type(a) == "string" then
		local item = Config.item(a)
		if item and Data.owns(player, item) then
			if item.kind == "hat" and profile.equipped.hat == a then profile.equipped.hat = nil else profile.equipped[item.kind] = a end
			Data.push(player)
			Kit.wearHat(player)
		end
	elseif kind == "set" then
		if a == "sens" and type(b) == "number" and b == b then profile.settings.sens = math.clamp(b, 0.1, 3)
		elseif (a == "bob" or a == "flashes") and type(b) == "boolean" then profile.settings[a] = b end
	elseif kind == "revive" and m then revive(m, player)
	elseif kind == "getout" and m and m.players[player] then Kit.leaveCupboard(player, m.players[player])
	elseif kind == "giveup" and m and m.dead[player] then
		m.dead[player].canRevive = false
		local waiting = next(m.players) ~= nil
		for _, info in m.dead do if info.canRevive then waiting = true end end
		if not waiting then m.hopeUntil = 0 end
	elseif kind == "bingo" and m and m.onBingo then m.onBingo(player) end
end)
lookRemote.OnServerEvent:Connect(function(player, look)
	local m = Kit.match
	local info = m and m.players[player]
	if info and typeof(look) == "Vector3" and look.Magnitude > 0.9 and look.Magnitude < 1.1 then info.look = look end
end)

---------------------------------------------------------------- PLAYERS JOINING
local function onCharacter(player, char)
	for _, d in char:GetDescendants() do if d:IsA("BasePart") then d.CollisionGroup = "GrandmaPlayers" end end
	char.DescendantAdded:Connect(function(d) if d:IsA("BasePart") then d.CollisionGroup = "GrandmaPlayers" end end)
	if not player:HasAppearanceLoaded() then local t = os.clock() repeat task.wait(0.1) until player:HasAppearanceLoaded() or os.clock() - t > 5 end
	if char.Parent == nil then return end
	Kit.makeKid(player, char)
	Kit.wearHat(player)
	fire("character", player, char)
	local m = Kit.match
	if m and m.players[player] then
		m.players[player].cupboard = nil
		local back = m.spots[m.reviveAt or "PlayerStart"] moveTo(player, back.Position, back.Position + back.CFrame.LookVector * 10)
	elseif m and m.captured[player] then moveTo(player, m.spots["cellar.CageInside"].Position)
	elseif not (m and m.dead[player]) then toLobby(player) end
end
local function onPlayer(player)
	player.CharacterAdded:Connect(function(char) onCharacter(player, char) end)
	player:GetAttributeChangedSignal("Hat"):Connect(function() Kit.wearHat(player) end)
	if player.Character then onCharacter(player, player.Character) end
end
Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do task.spawn(onPlayer, player) end
Players.PlayerRemoving:Connect(function(player)
	Kit.closeTask(player)
	fire("leave", player)
	if Kit.match then removePlayer(Kit.match, player) end
end)
local function ready(player) return player.Presence == Enum.PlayerPresence.Connected end

resetWorld()
task.spawn(function() require(script.Parent:WaitForChild("GrandmaLobbyPeople"))(Kit) end)

---------------------------------------------------------------- PRIVATE MATCH SERVER (published game)
if game.PrivateServerId ~= "" and game.PrivateServerOwnerId == 0 then
	local deadline
	while true do
		task.wait(0.5)
		local here, expected, mode = {}, 1, "HARD"
		for _, player in Players:GetPlayers() do
			if ready(player) and rootOf(player) and Data.get(player) then table.insert(here, player) end
			local data = player:GetJoinData().TeleportData
			if type(data) == "table" then
				if type(data.count) == "number" then expected = math.clamp(data.count, 1, Config.MaxPlayers) end
				if type(data.mode) == "string" then mode = data.mode end
			end
		end
		if #here > 0 then
			deadline = deadline or os.clock() + 30
			if #here >= expected or os.clock() > deadline then
				runMatch(here, mode)
				break
			end
		end
	end
	local home = Instance.new("TeleportOptions")
	home:SetTeleportData({ back = true }) -- (so they don't get the title screen again)
	while true do -- send everyone back to the main lobby
		local all = Players:GetPlayers()
		if #all > 0 then pcall(TeleportService.TeleportAsync, TeleportService, game.PlaceId, all, home) end
		task.wait(10)
	end
end

---------------------------------------------------------------- LOBBY PORTALS
local portals = {}
for _, model in lobby.Portals:GetChildren() do
	table.insert(portals, { zone = model.Zone, label = model.Sign.SurfaceGui.Label, mode = model:GetAttribute("Mode"), inside = {}, startAt = nil, coolUntil = 0 })
end
local function inZone(zone, player)
	local root = rootOf(player)
	if not root then return false end
	local p, s = zone.CFrame:PointToObjectSpace(root.Position), zone.Size / 2
	return math.abs(p.X) <= s.X and math.abs(p.Y) <= s.Y and math.abs(p.Z) <= s.Z
end
local function launch(portal)
	local list = portal.inside
	portal.inside, portal.startAt = {}, nil
	if not RunService:IsStudio() then
		-- published game: every group gets its own private server
		portal.coolUntil = os.clock() + 15
		local options = Instance.new("TeleportOptions")
		options.ShouldReserveServer = true
		options:SetTeleportData({ count = #list, mode = portal.mode })
		local ok, err = pcall(TeleportService.TeleportAsync, TeleportService, game.PlaceId, list, options)
		if ok then return end
		warn("Portal teleport failed:", err)
	end
	if not Kit.match then task.spawn(runMatch, list, portal.mode) end
end

while true do
	task.wait(0.25)
	local now = os.clock()
	for _, portal in portals do
		local busy = RunService:IsStudio() and Kit.match ~= nil
		if busy or now < portal.coolUntil then
			portal.inside, portal.startAt = {}, nil
			portal.label.Text = busy and "In use" or "Off you go"
			continue
		end
		for i = #portal.inside, 1, -1 do
			local p = portal.inside[i]
			if not p.Parent or not inZone(portal.zone, p) then table.remove(portal.inside, i) end
		end
		for _, p in Players:GetPlayers() do
			if #portal.inside < Config.MaxPlayers and ready(p) and Data.get(p) and not table.find(portal.inside, p) and inZone(portal.zone, p) then
				table.insert(portal.inside, p)
			end
		end
		local n = #portal.inside
		if n == 0 then
			portal.startAt = nil
			portal.label.Text = "0/" .. Config.MaxPlayers
		else
			portal.startAt = portal.startAt or now + Config.Countdown
			if n == Config.MaxPlayers then portal.startAt = math.min(portal.startAt, now + Config.FullCountdown) end
			local left = math.ceil(portal.startAt - now)
			portal.label.Text = string.format("%d/%d   %ds", n, Config.MaxPlayers, math.max(left, 0))
			if left <= 0 then launch(portal) end
		end
	end
end
