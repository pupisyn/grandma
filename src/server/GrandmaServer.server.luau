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
--   GrandmaShop    today's shelf, the cases, and what everybody's wearing
--   GrandmaDev     Studio only: try a scare, or skip a job, without playing the whole game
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
local lookRemote = Kit.newRemote("UnreliableRemoteEvent", "GrandmaGaze") -- where each player is looking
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
-- get the map round a place ready before a scene films there (a small phone throws away the rooms it's not near)
function Kit.ready(m, pos, secs)
	local left, till = 0, os.clock() + secs
	for player in m.players do
		left += 1
		task.spawn(function() pcall(player.RequestStreamAroundAsync, player, pos, secs) left -= 1 end)
	end
	while left > 0 and os.clock() < till do task.wait() end
end
-- and keep it there. Gives back what to call when the scene's over
function Kit.keepLoaded(m, pos)
	local part, who = Instance.new("Part"), {}
	part.Name, part.Anchored, part.CanCollide, part.CanQuery, part.CanTouch, part.Transparency, part.Size, part.Position = "Focus", true, false, false, false, 1, Vector3.one, pos
	part.Parent = m.junk
	for player in m.players do if pcall(player.AddReplicationFocus, player, part) then table.insert(who, player) end end
	return function()
		for _, player in who do if player.Parent then pcall(player.RemoveReplicationFocus, player, part) end end
		part:Destroy()
	end
end

local PLAYER_ATTRIBUTES = { "Emote", "Soft", "Hearts", "Lungs", "Legs", "Debuffs", "Sticky", "InMatch", "Hiding", "Captured", "Weak", "Number", "Role", "GrabbedUntil", "SnaredUntil", "StaggeredUntil", "Seated", "Holding", "Carrying" }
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
	local from, gain = player, Config.Boost[id] or 1 -- (quiet recordings are turned up)
	while gain > 1.01 do
		local louder, w = Instance.new("AudioFader"), Instance.new("Wire")
		louder.Volume = math.min(3, gain)
		w.SourceInstance, w.TargetInstance = from, louder
		louder.Parent, w.Parent = player, player
		from = louder
		gain /= 3
	end
	local wire = Instance.new("Wire")
	wire.SourceInstance, wire.TargetInstance = from, emitter
	emitter.Parent, wire.Parent, player.Parent = parent, player, parent
	return player
end
function Kit.playAt(m, pos, id, volume, far, region) -- region = { from, to } to only play a bit of it
	local p = Instance.new("Part")
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
	p.Size, p.Position = Vector3.one, pos
	p.Parent = m and m.junk or workspace
	local sound = Kit.sound3D(p, id, volume, far)
	if region then sound.PlaybackRegion, sound.TimePosition = NumberRange.new(region[1], region[2]), region[1] end
	sound:Play()
	task.delay(8, function() p:Destroy() end)
end

---------------------------------------------------------------- TALKING TO PLAYERS
function Kit.tell(m, ...)
	local kind, _, _, secs = ...
	if kind == "say" then m.quietAt = os.clock() + (tonumber(secs) or 4) + 1.5 end -- (so she doesn't talk over the story)
	for player in m.audience do remote:FireClient(player, ...) end
end
function Kit.say(m, who, text, secs)
	if m.over then return end
	Kit.tell(m, "say", who, text, secs or 4)
	task.wait(secs or 4)
end
-- someone can still play on (or is deciding whether to buy a revive)
function Kit.anyoneLeft(m) return not m.quit and (next(m.players) ~= nil or os.clock() < m.hopeUntil) end
local tell, anyoneLeft = Kit.tell, Kit.anyoneLeft

---------------------------------------------------------------- LIGHTS
-- every lamp is a Model in <area>.Lamps with parts called Bulb. Lamps with the attribute Steady (candles, fires) don't need the power
-- In the small hours only a few of them still work, and not very well: { one lamp in this many, how bright }
local TIRED = { house = { 4, 0.26 }, attic = { 3, 0.26 }, cellar = { 2, 0.4 } }
local function switch(lamp, on, dim)
	if lamp:GetAttribute("Steady") then return end
	for _, d in lamp:GetDescendants() do
		if d:IsA("Light") then
			local full = d:GetAttribute("Full") or d.Brightness
			if dim or d:GetAttribute("Full") then d:SetAttribute("Full", full) d.Brightness = full * (dim or 1) end
			d.Enabled = on
		elseif d:IsA("Beam") then d.Enabled = on and not dim
		elseif d:IsA("BasePart") and d.Name == "Bulb" then d.Material = on and Enum.Material.Neon or Enum.Material.Glass end
	end
end
function Kit.setLights(area, on)
	local tired = map:GetAttribute("Night") and TIRED[area]
	for i, lamp in AREAS[area].Lamps:GetChildren() do switch(lamp, on and (not tired or i % tired[1] == 1), tired and tired[2]) end
	map:SetAttribute("Dark_" .. area, not on)
end
function Kit.setRoomLights(room, on) -- just one room, like "KI"
	local r = Place.ROOMS[room]
	local tired, n = map:GetAttribute("Night") and TIRED[r.area], 0
	for _, lamp in AREAS[r.area].Lamps:GetChildren() do
		if lamp:GetAttribute("Room") == room then n += 1 switch(lamp, on and (not tired or n == 1), tired and tired[2]) end
	end
end
function Kit.flicker(area)
	for _ = 1, 2 do
		Kit.setLights(area, false)
		task.wait(0.4)
		Kit.setLights(area, true)
		task.wait(0.5)
	end
end
function Kit.lightning(kind) -- "near", "mid", "far", or nil for whatever comes
	map:SetAttribute("LightningKind", kind)
	map:SetAttribute("Lightning", (map:GetAttribute("Lightning") or 0) + 1)
end
-- planks nailed over a doorway: BlockA, BlockB, BlockC, FrontLock
function Kit.setBoards(name, up)
	for _, p in AREAS.house[name]:GetChildren() do p.Transparency, p.CanCollide, p.CanQuery = up and 0 or 1, up, up end
end

-- the time in the story: minutes after midnight, and it won't go past `till` until something happens. (Client.GrandmaClocks turns the hands)
function Kit.time(now, till, slow)
	map:SetAttribute("Clock", string.format("%.2f,%.2f,%.3f,%.2f", now, till or now + 30, slow or 9, workspace:GetServerTimeNow())) -- slow = real seconds to a minute
end
Kit.time(18 * 60 + 12, 18 * 60 + 30, 20)

---------------------------------------------------------------- THE OTHER SCRIPTS
for _, name in { "GrandmaPeople", "GrandmaBody", "GrandmaItems", "GrandmaBench", "GrandmaTeam", "GrandmaCinema", "GrandmaBrain", "GrandmaTraps", "GrandmaScares", "GrandmaExplore", "GrandmaBus", "GrandmaShop", "GrandmaDev" } do require(script.Parent:WaitForChild(name))(Kit) end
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

-- (came back once already? each screen draws you a bit see-through: attribute Weak, Client.GrandmaWear)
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
	remote:FireClient(player, "revived")
	local back = m.spots[m.reviveAt or "PlayerStart"] moveTo(player, back.Position, back.Position + back.CFrame.LookVector * 10)
	tell(m, "say", "", player.DisplayName .. " is back... sort of.", 4)
end

local function removePlayer(m, player)
	local info = m.players[player]
	if info then info.cupboard = nil end
	m.players[player], m.captured[player], m.dead[player], m.audience[player] = nil, nil, nil, nil
end

-- she had you, and you got away: a brave heart (an upgrade), or she's left holding your cardigan
local function wriggle(m, player, info, how)
	info.safeUntil = os.clock() + 5.5
	Kit.leaveCupboard(player, info)
	Kit.closeTask(player)
	Kit.stun(m, 2.1)
	remote:FireClient(player, "wriggle", how, info.hearts or 0)
	player:SetAttribute("Hearts", info.hearts or 0)
	tell(m, "toast", player.DisplayName .. " got away!", how == "cardigan" and "She's only got the cardigan." or "Wriggled right out of her hands.")
	if m.called == player then m.calledUntil = os.clock() + 2 end
end
-- Grandma's got you. The Brain calls this once she has hold of somebody
function Kit.caught(m, player)
	local info = m.players[player]
	if not info then return end
	if RunService:IsStudio() and workspace:GetAttribute("GrandmaPractice") then -- Studio only: she can't take you
		info.safeUntil = os.clock() + (workspace:GetAttribute("GrandmaPractice") == "short" and 3 or 8)
		m.junk:SetAttribute("PracticeCatches", (m.junk:GetAttribute("PracticeCatches") or 0) + 1)
		return
	end
	if Kit.useUp(player, "cardigan") then wriggle(m, player, info, "cardigan") return end
	if (info.hearts or 0) > 0 then info.hearts -= 1 wriggle(m, player, info, "heart") return end
	Kit.leaveCupboard(player, info)
	Kit.closeTask(player)
	Kit.dropAll(player)
	m.pauseUntil = os.clock() + 4.5
	m.taken = (m.taken or 0) + 1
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
	map:SetAttribute("Night", nil) -- (first: the lamps are only half alive at night)
	Kit.time(18 * 60 + 12, 18 * 60 + 30, 20)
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
		local cursed = m.rules.debuffs and Kit.pickFrom(Config.Debuffs, m.rules.debuffs)
		if cursed then -- (TORMENT) three things wrong with you instead of one thing right
			local words = {}
			for n, d in cursed do words[n] = d.text end
			role = { key = "Tormented", text = "Tormented: " .. table.concat(words, " ") }
		end
		m.players[player] = { safeUntil = 0, revives = 0, mistakes = 0, tasks = 0, rescues = 0, found = 0, pages = 0, number = numbers[i], role = role.key, goal = goal }
		m.audience[player] = m.players[player]
		player.CameraMode = Enum.CameraMode.LockFirstPerson
		player:SetAttribute("InMatch", true)
		player:SetAttribute("Number", numbers[i])
		player:SetAttribute("Role", role.key)
		-- what they've bought for themselves (Config.Upgrades), what's wrong with them (Config.Debuffs) and what's in their bag
		local info, profile = m.players[player], Data.get(player)
		local up = profile and profile.upgrades or {}
		local function level(key) return up[key] or 0 end
		info.soft, info.breath, info.longLife = 1 - 0.07 * level("soles"), 1 + 0.12 * level("breath"), 1 + 0.15 * level("battery")
		info.nimble, info.piggy, info.hearts = 1 - 0.15 * level("fingers"), 1 + 0.05 * level("piggy"), cursed and 0 or level("heart")
		player:SetAttribute("Lungs", level("lungs"))
		player:SetAttribute("Legs", level("legs"))
		player:SetAttribute("Hearts", info.hearts)
		info.debuffs = {}
		if cursed then
			local keys = {}
			for n, d in cursed do keys[n], info.debuffs[d.key] = d.key, true end
			player:SetAttribute("Debuffs", table.concat(keys, ","))
			if info.debuffs.HeavyFeet then info.soft *= 1.5 end
			if info.debuffs.WeakHeart then info.breath *= 0.55 end
		end
		player:SetAttribute("Soft", info.soft)
		if profile and profile.bag and #profile.bag > 0 then
			Kit.packed(m, player, info, profile.bag)
			profile.bag = {}
			Data.push(player)
		end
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
			for player, info in m.players do -- butterfingers
				if info.debuffs and info.debuffs.Butterfingers and os.clock() > (info.fumbleAt or os.clock() + 1) then
					info.fumbleAt = nil
					if not info.cupboard and Kit.dropOne(player) then remote:FireClient(player, "say", "", "Whoops. Butterfingers.", 2) end
				end
				info.fumbleAt = info.fumbleAt or os.clock() + rng:NextNumber(20, 42)
			end
			for player, info in table.clone(m.captured) do
				if info.diesAt and os.clock() > info.diesAt then dieForGood(m, player, info) end
			end
			for player, info in m.players do -- fell out of the world? (a very slow computer can.) Back to the last floor you stood on
				local root = rootOf(player)
				if root and not root.Anchored then
					if root.Position.Y < Place.ORIGIN.Y - 75 then
						root.Anchored = true
						task.spawn(moveTo, player, info.safe or m.spots[m.reviveAt or "PlayerStart"].Position)
					else
						local floor = workspace:Raycast(root.Position, Vector3.new(0, -4, 0), Place.shell())
						if floor then info.safe = floor.Position end
					end
				elseif not root and player.Character and player.Character.Parent and not player.Character:FindFirstChild("HumanoidRootPart") and os.clock() > (info.nextBody or 0) then
					info.nextBody = os.clock() + 10
					task.spawn(pcall, function() player:LoadCharacterAsync() end)
				end
			end
			-- (whoever you're watching, that's where the world has to be loaded)
			local someone = next(m.players)
			for player, info in m.dead do
				if player.Parent then
					local w = info.watching and m.players[info.watching] and info.watching or someone
					player.ReplicationFocus = w and rootOf(w) or nil
				end
			end
			for player, info in m.captured do if player.Parent then player.ReplicationFocus = info.watching and m.players[info.watching] and rootOf(info.watching) or nil end end
			for player, info in m.players do if info.watching then info.watching = nil player.ReplicationFocus = nil end end
		end
	end)
	local ok, err = pcall(Story.run, m)
	if not ok then warn("Grandma story error:", err) end
	m.ending = m.ending or "caught"
	m.mode, m.regularsHunt, m.over = "idle", false, true
	local took = math.floor(os.clock() - m.started)
	local shown, why = pcall(Story.film, m) -- (most endings have a film of their own)
	if not shown then warn("Grandma ending film:", why) end
	Story.finish(m, took)
	task.wait(15) -- (the ending film)
	m.running = false
	for _, prompt in m.prompts do prompt:Destroy() end
	for player in m.audience do Data.score(player) end -- (the boards in the village)
	for player in m.audience do
		if m.players[player] then Kit.leaveCupboard(player, m.players[player]) end
		Kit.closeTask(player)
		if player.Parent then
			player.ReplicationFocus = nil
			task.spawn(toLobby, player)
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
	if kind == "set" then
		if a == "sens" and type(b) == "number" and b == b then profile.settings.sens = math.clamp(b, 0.1, 3)
		elseif (a == "bob" or a == "flashes") and type(b) == "boolean" then profile.settings[a] = b end
	elseif kind == "watching" and m then
		local info = m.dead[player] or m.captured[player]
		local w = type(a) == "number" and Players:GetPlayerByUserId(a) or nil
		if info then info.watching = w and m.players[w] and w or nil end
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
	local t = os.clock()
	while not char:IsDescendantOf(workspace) and os.clock() - t < 5 do task.wait() end
	if char.Parent == nil then return end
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

---------------------------------------------------------------- THE BUS BAYS
-- step into a bay and you're on that bus: everyone aboard gets the ticket screen (Client.GrandmaBay).
-- It doesn't go until EVERYBODY on it has pressed READY. Whoever was first says how many it's for.
local STAND = { Vector3.new(-1.5, 0, 2.5), Vector3.new(1.35, 0, 2.3), Vector3.new(-0.35, 0, -0.5), Vector3.new(2.15, 0, -0.8) } -- where you stand for the picture
local bays, offUntilGone, told = {}, {}, {}
for _, model in lobby.Portals:GetChildren() do
	table.insert(bays, { bay = tonumber(model.Name:match("%d+")), zone = model.Zone, label = model.Sign.SurfaceGui.Label, mode = model:GetAttribute("Mode"), riders = {}, spot = {}, ready = {}, size = Config.MaxPlayers, startAt = nil, coolUntil = 0 })
end
Kit.on("leave", function(player) offUntilGone[player], told[player] = nil, nil end)
local function inZone(zone, player)
	local root = rootOf(player)
	if not root then return false end
	local p, s = zone.CFrame:PointToObjectSpace(root.Position), zone.Size / 2
	return math.abs(p.X) <= s.X and math.abs(p.Y) <= s.Y and math.abs(p.Z) <= s.Z
end
local function floorOf(b) return b.zone.Position - Vector3.new(0, b.zone.Size.Y / 2 - 0.68, 0) end
local function tellBay(b, leaving)
	local ids, set = {}, {}
	for i, p in b.riders do ids[i], set[i] = p.UserId, b.ready[p] == true end
	local info = { bay = b.bay, mode = b.mode, size = b.size, riders = ids, ready = set, left = b.startAt and math.max(0, b.startAt - os.clock()) or nil, leaving = leaving }
	for _, p in b.riders do remote:FireClient(p, "bay", info) end
end
-- everybody ready? Off we go, in a few seconds. Somebody's changed their mind? Then we wait
local function checkReady(b)
	local all = #b.riders > 0
	for _, p in b.riders do if not b.ready[p] then all = false end end
	if all then b.startAt = b.startAt or os.clock() + (#b.riders == 1 and 3 or Config.FullCountdown) else b.startAt = nil end
end
local function getOff(b, player, walk)
	local i = table.find(b.riders, player)
	if not i then return end
	table.remove(b.riders, i)
	b.spot[player], b.ready[player] = nil, nil
	if #b.riders == 0 then b.size = Config.MaxPlayers end
	checkReady(b)
	if player.Parent then
		remote:FireClient(player, "bay", nil)
		if walk then
			offUntilGone[player] = b
			local at = floorOf(b) + Vector3.new(0, -0.5, 9.5)
			moveTo(player, at, at + Vector3.zAxis * 10)
		end
	end
	tellBay(b)
end
local function getOn(b, player)
	table.insert(b.riders, player)
	local taken = {}
	for _, n in b.spot do taken[n] = true end
	for n = 1, #STAND do if not taken[n] then b.spot[player] = n break end end
	checkReady(b) -- (they're not ready yet, so it waits)
	local at = floorOf(b) + STAND[b.spot[player] or 1]
	moveTo(player, at, at + Vector3.zAxis * 10)
	tellBay(b)
end
local function launch(b)
	local list = b.riders
	tellBay(b, true)
	b.riders, b.spot, b.ready, b.startAt, b.size, b.since = {}, {}, {}, nil, Config.MaxPlayers, nil
	if not RunService:IsStudio() then
		-- published game: every group gets its own private server
		b.coolUntil = os.clock() + 15
		local options = Instance.new("TeleportOptions")
		options.ShouldReserveServer = true
		options:SetTeleportData({ count = #list, mode = b.mode })
		local ok, err = pcall(TeleportService.TeleportAsync, TeleportService, game.PlaceId, list, options)
		if ok then
			task.delay(14, function() for _, p in list do if p.Parent then remote:FireClient(p, "bay", nil) end end end) -- (still here? let them go)
			return
		end
		warn("Bus teleport failed:", err)
	end
	if not Kit.match then task.spawn(runMatch, list, b.mode) else for _, p in list do remote:FireClient(p, "bay", nil) end end
end
action.OnServerEvent:Connect(function(player, kind, what, n)
	if kind ~= "bay" then return end
	for _, b in bays do
		if table.find(b.riders, player) then
			local first = b.riders[1] == player
			if what == "off" then getOff(b, player, true)
			elseif what == "ready" or what == "go" then
				b.ready[player] = (what == "go" or not b.ready[player]) and true or nil
				checkReady(b)
				tellBay(b)
			elseif what == "size" and first and type(n) == "number" and n == math.floor(n) and n >= #b.riders and n <= Config.MaxPlayers and n ~= b.size then
				b.size = n
				tellBay(b)
			end
			return
		end
	end
end)

while true do
	task.wait(0.2)
	local now = os.clock()
	for _, b in bays do
		local busy = RunService:IsStudio() and Kit.match ~= nil
		if busy or now < b.coolUntil then
			for i = #b.riders, 1, -1 do getOff(b, b.riders[i]) end
			b.label.Text = busy and "In use" or "Off you go"
			continue
		end
		for i = #b.riders, 1, -1 do
			local p = b.riders[i]
			if not p.Parent or not inZone(b.zone, p) then getOff(b, p) end
		end
		for _, p in Players:GetPlayers() do
			local here = inZone(b.zone, p)
			if offUntilGone[p] == b and not here then offUntilGone[p] = nil end
			if here and offUntilGone[p] ~= b and ready(p) and Data.get(p) and not table.find(b.riders, p) then
				if #b.riders < b.size then getOn(b, p)
				elseif now - (told[p] or 0) > 6 then told[p] = now remote:FireClient(p, "toast", "Full up!", "Try one of the other buses.") end
			end
		end
		local n = #b.riders
		if n == 0 then b.label.Text = "0/" .. Config.MaxPlayers
		else
			local set = 0
			for _, p in b.riders do if b.ready[p] then set += 1 end end
			b.label.Text = b.startAt and string.format("%d/%d   %ds", n, b.size, math.max(math.ceil(b.startAt - now), 0)) or string.format("%d/%d   %d ready", n, b.size, set)
			-- one of you's wandered off and left it running? The rest shouldn't have to sit there all night
			b.since = set > 0 and set < n and (b.since or now) or nil
			if b.since and now - b.since > Config.ReadyPatience then
				b.since = nil
				for i = n, 1, -1 do local p = b.riders[i] if not b.ready[p] then getOff(b, p, true) remote:FireClient(p, "toast", "The bus couldn't wait", "Press READY next time.") end end
			end
			if b.startAt and now >= b.startAt then launch(b) end
		end
	end
end
