-- BENCHES: the minigames, shared by the team. The same id is the same bench: the same puzzle, everybody's hands on it,
-- and it's solved for everybody at once. The server still decides whether an answer is right.
return function(Kit)
local Config, Data, rng, remote = Kit.Config, Kit.Data, Kit.rng, Kit.remote
local rootOf = Kit.rootOf
local taskRemote = Kit.newRemote("RemoteEvent", "GrandmaTask")
Kit.taskRemote = taskRemote

local benches = {} -- [id] = bench
local at = {} -- [player] = { bench, at, last, lastEvent }
local number = 0

local function sendTo(b, except, ...)
	for player, seat in at do if seat.bench == b and player ~= except then taskRemote:FireClient(player, ...) end end
end
function Kit.atBench(id)
	local list = {}
	for player, seat in at do if seat.bench.id == id then table.insert(list, player) end end
	return list
end
function Kit.benchOf(player) return at[player] and at[player].bench.id end
function Kit.closeTask(player)
	local seat = at[player]
	at[player] = nil
	player:SetAttribute("Bench", nil)
	taskRemote:FireClient(player, "close")
	if seat then sendTo(seat.bench, player, "gone", player.UserId) end
end
local function leaveBench(player, solved)
	local seat = at[player]
	if not seat then return end
	at[player] = nil
	player:SetAttribute("Bench", nil)
	taskRemote:FireClient(player, "close", solved)
	sendTo(seat.bench, player, "gone", player.UserId)
end
function Kit.clearBench(id)
	local b = benches[id]
	if not b then return end
	for player, seat in table.clone(at) do if seat.bench == b then leaveBench(player) end end
	benches[id] = nil
end

function Kit.openTask(m, player, def, done)
	local root = rootOf(player)
	local info = m.players[player]
	if not root or not info then return end
	if at[player] then leaveBench(player) end
	number += 1
	local id = def.id or ("solo:" .. number)
	local b = benches[id]
	if b and def.fresh and #Kit.atBench(id) == 0 then b = nil end -- (one you come back to: it starts again each time)
	if not b or b.solved or b.m ~= m then
		b = { id = id, def = def, m = m, number = number, seed = rng:NextInteger(1, 1e6), log = {}, helpers = {}, clean = true }
		benches[id] = b
	end
	b.done = done
	at[player] = { bench = b, at = def.at or root.Position, last = 0 }
	player:SetAttribute("Bench", b.def.show.title)
	taskRemote:FireClient(player, "open", b.number, b.def.show, b.seed, b.log)
end

function Kit.countTask(m, player, clean, helpers)
	for _, p in helpers or { player } do
		local info = m.players[p]
		if not info then continue end
		info.tasks += 1
		Data.stat(p, "tasks", 1)
		if clean then Data.stat(p, "perfect", 1) end
		local pay = (Config.Pay.task + (clean and Config.Pay.perfectTask or 0)) * m.rules.reward
		Data.add(p, pay)
		remote:FireClient(p, "toast", clean and "Perfect!" or "Task done", "+" .. math.floor(pay) .. " Buttons")
	end
end

local EVENTS = { down = true, move = true, up = true, key = true, hand = true }
taskRemote.OnServerEvent:Connect(function(player, id, answer)
	local seat = at[player]
	if not seat or seat.bench.number ~= id then return end
	local b = seat.bench
	if answer == "close" then leaveBench(player) return end
	local info, root = b.m.players[player], rootOf(player)
	if not info or not root or (root.Position - seat.at).Magnitude > 14 then leaveBench(player) return end

	if type(answer) == "table" and answer.ev ~= nil then -- what their hands are doing, shown to the others
		local ev, i, point = answer.ev, answer.i, answer.p
		if not EVENTS[ev] then return end
		if point ~= nil and (typeof(point) ~= "Vector3" or point ~= point or point.Magnitude > 40) then return end
		if ev == "key" then if type(i) ~= "string" or #i > 2 then return end
		elseif ev ~= "hand" and (type(i) ~= "number" or i ~= math.floor(i) or i < 1 or i > 80) then return end
		if ev == "move" or ev == "hand" then
			local now = os.clock()
			if now - (seat[ev] or 0) < 0.07 then return end
			seat[ev] = now
		end
		if ev ~= "hand" then
			b.actor, b.helpers[player] = player, true
			local last = b.log[#b.log]
			if ev == "move" and last and last[1] == "move" and last[2] == i then last[3] = point
			elseif #b.log < 500 then table.insert(b.log, { ev, i, point }) end
		end
		sendTo(b, player, "ev", player.UserId, ev, i, point)
		return
	end
	-- everybody's screen plays the same moves, so only the hand that made the last one gets to answer
	if b.actor and b.actor ~= player and at[b.actor] and at[b.actor].bench == b then return end
	b.helpers[player] = true
	if type(answer) == "table" and answer.live ~= nil then
		if b.def.live and os.clock() - (b.lastLive or 0) > 0.08 then
			b.lastLive = os.clock()
			pcall(b.def.live, answer.live)
		end
		return
	end
	if os.clock() - seat.last < 0.4 then return end
	seat.last = os.clock()
	local ok, right = pcall(b.def.check, answer)
	if ok and right then
		b.solved = true
		local helpers = { player }
		for p in b.helpers do if p ~= player and b.m.players[p] then table.insert(helpers, p) end end
		for p, s in table.clone(at) do if s.bench == b then leaveBench(p, true) end end
		if benches[b.id] == b then benches[b.id] = nil end
		task.delay(1, b.done, player, b.clean, helpers)
	else
		b.clean = false
		info.mistakes += 1
		b.m.mistakes += 1
		taskRemote:FireClient(player, "wrong")
		sendTo(b, player, "wrong")
		if info.role ~= "Handyman" then -- mistakes are loud
			if Kit.noise then Kit.noise(b.m, root.Position, 60 * (info.nimble or 1), player) end
		end
	end
end)

Kit.on("finish", function()
	for player in table.clone(at) do Kit.closeTask(player) end
	table.clear(benches)
end)
Kit.on("leave", function(player) at[player] = nil end)
end
