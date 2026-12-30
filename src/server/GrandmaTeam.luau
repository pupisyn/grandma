-- TEAM: ONE job list and ONE notebook, owned by the server, the same on everybody's screen.
-- Who's on what, jobs for two pairs of hands (with a slower way alone), gathering, and freeing a friend.
return function(Kit)
local Config, Data, rng, remote = Kit.Config, Kit.Data, Kit.rng, Kit.remote
local rootOf, tell, anyoneLeft, roomName = Kit.rootOf, Kit.tell, Kit.anyoneLeft, Kit.roomName
local TEAM_COLOURS = { Color3.fromRGB(232, 92, 84), Color3.fromRGB(92, 160, 232), Color3.fromRGB(116, 196, 108), Color3.fromRGB(236, 190, 74) }

local function free(m)
	local list = {}
	for p, info in m.players do if rootOf(p) and not info.escaped then table.insert(list, p) end end
	return list
end
Kit.free = free
local function spotOf(m, name) return typeof(name) == "Instance" and name or m.spots[name] end
local function near(p, pos, d) local r = rootOf(p) return r ~= nil and (r.Position - pos).Magnitude < d end

---------------------------------------------------------------- NOTHING WORKS THROUGH WALLS
local Place, map, CollectionService = Kit.Place, Kit.map, game:GetService("CollectionService")
-- is there building between this player and that thing? (its own door doesn't count)
function Kit.blocked(player, thing)
	local char = player.Character
	local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
	local params = Place.shell()
	if not head or not thing or not params then return false end
	local pos = thing:IsA("BasePart") and thing.Position or thing:IsA("Attachment") and thing.WorldPosition or thing:IsA("Model") and thing:GetPivot().Position
	if not pos then return false end
	local own = thing.Parent
	for _, from in { head.Position, head.Position - Vector3.new(0, 1.6, 0) } do
		local d = pos - from
		if d.Magnitude < 1.2 then return false end
		local hit = workspace:Raycast(from, d.Unit * (d.Magnitude - 1.1), params)
		if not hit or (own and own:IsDescendantOf(map:FindFirstChild("Doors")) and hit.Instance:IsDescendantOf(own)) then return false end
	end
	return true
end

---------------------------------------------------------------- WHAT THE TEAM IS LOOKING FOR (SCREEN draws the glow)
function Kit.goal(part, goal, name)
	if not part or not part.Parent then return end
	part:SetAttribute("Goal", goal)
	part:SetAttribute("GoalName", name)
	CollectionService:AddTag(part, "GrandmaGoal")
end
function Kit.ungoal(part)
	if part then CollectionService:RemoveTag(part, "GrandmaGoal") end
end
Kit.on("finish", function() for _, p in CollectionService:GetTagged("GrandmaGoal") do Kit.ungoal(p) end end)

---------------------------------------------------------------- WHERE CAN YOU ACTUALLY WALK RIGHT NOW?
local function unlocked(...)
	for _, id in { ... } do
		local d = map.Doors:FindFirstChild(id)
		if d and not d:GetAttribute("Locked") then return true end
	end
	return false
end
local GATES = {
	GP = { "GrandmaDoor", "SewingDoor" }, GB = { "GrandmaDoor", "SewingDoor" }, SE = { "GrandmaDoor", "SewingDoor" },
	BX = { "AtticDoorBox", "AtticDoorWest" }, AW = { "AtticDoorBox", "AtticDoorWest" },
	CO = { "AtticDoorCostume", "AtticDoorEast" }, AE = { "AtticDoorCostume", "AtticDoorEast" },
}
function Kit.reachable(m, pos)
	local key, area = Place.roomAt(pos), Place.areaAt(pos)
	if GATES[key] then return unlocked(table.unpack(GATES[key])) end
	if area == "attic" then return unlocked("AtticDoorBox", "AtticDoorCostume", "AtticDoorWest", "AtticDoorEast") end
	if area == "cellar" then return unlocked("CellarDoor") end
	if area == "yard" then return unlocked("BackDoor", "FrontDoor") end
	if area == "sub" then return m.shelfOpen == true end
	return area == "house"
end

---------------------------------------------------------------- SAFETY NET: nothing a job needs can stay lost
-- thing = { name, found = f() -> bool, where = f() -> Vector3, move = f(cframe) }
function Kit.needed(m, thing)
	thing.since = os.clock()
	table.insert(m.needed, thing)
end
Kit.on("match", function(m)
	m.needed = {}
	task.spawn(function()
		while m.running do
			task.wait(2)
			for i = #m.needed, 1, -1 do
				local t = m.needed[i]
				if t.found() then table.remove(m.needed, i) continue end
				local age = os.clock() - t.since
				if age > 420 then
					table.remove(m.needed, i)
					t.move(m.spots.Desk.CFrame)
					Kit.goal(t.part and t.part() or nil, "take", t.name)
					tell(m, "say", "Mr Whitlock (radio)", "Found it! The " .. t.name:lower() .. ". I've left it on the reception desk for you.", 7)
				elseif age > 240 and not t.hinted then
					t.hinted = true
					local where = t.where()
					if where then tell(m, "say", "Mr Whitlock (radio)", "Still after the " .. t.name:lower() .. "? Have a proper look in " .. roomName(where) .. ".", 7) end
				end
			end
		end
	end)
end)

---------------------------------------------------------------- TALKING (the close-up is drawn on your screen)
local talkRemote = Kit.newRemote("RemoteEvent", "GrandmaTalk")
local waiting, talkId, together = {}, 0, {}
talkRemote.OnServerEvent:Connect(function(player, what, id, i)
	if waiting[player] ~= id then return end
	local g = together[id]
	if what == "done" then waiting[player] = nil
	elseif what == "next" and g and i == g.line then g.next[player] = true
	elseif what == "skip" and g then g.skip[player] = true end
end)
local function begin(m, player, npc, name, lines, opts)
	talkId += 1
	local id = talkId
	waiting[player] = id
	local info = m.players[player]
	if info then info.talking = true end
	if npc and npc.model.Parent then
		npc.model:SetAttribute("Talking", true)
		npc.model:SetAttribute("Speaker", name)
		npc.model:SetAttribute("LookAt", player.UserId)
		local root = rootOf(player)
		if root and not npc.seat and Kit.faceNPC then Kit.faceNPC(npc, root.Position) end
	end
	talkRemote:FireClient(player, "open", id, npc and npc.model, name, lines, opts or {})
	return id, os.clock() + #lines * 9 + 1
end
local function finish(m, player, npc, id)
	local info = m.players[player]
	if info then info.talking = nil info.safeUntil = math.max(info.safeUntil or 0, os.clock() + 3) end
	if waiting[player] == id then waiting[player] = nil talkRemote:FireClient(player, "close", id) end
	if npc and npc.model.Parent then
		npc.model:SetAttribute("Talking", nil)
		npc.model:SetAttribute("LookAt", nil)
	end
end
function Kit.talk(m, player, npc, name, lines, opts)
	local since = os.clock()
	while waiting[player] and os.clock() - since < 30 and m.players[player] and not m.over do task.wait(0.1) end -- (one at a time)
	if not m.players[player] then return end
	local id, ends = begin(m, player, npc, name, lines, opts)
	while waiting[player] == id and os.clock() < ends and m.players[player] and not m.over do task.wait(0.1) end
	finish(m, player, npc, id)
end
-- the big speeches: everybody has to be there, and everybody sees and hears the same thing at the same moment.
-- It moves on when you've ALL pressed (or when there's been time to read it), and it takes a vote to skip the lot.
function Kit.talkAll(m, npc, name, lines, opts)
	if npc and npc.root.Parent then Kit.waitFor(m, npc.root, "Everybody go to " .. name, 40) end
	local since = os.clock()
	while os.clock() - since < 25 and not m.over do -- somebody's in the middle of a natter: let them finish
		local busy = false
		for p in m.players do if waiting[p] then busy = true end end
		if not busy then break end
		task.wait(0.1)
	end
	local from, n = Vector3.zero, 0
	for player in m.players do local r = rootOf(player) if r then from += r.Position n += 1 end end
	if n == 0 then return end
	opts = table.clone(opts or {})
	opts.shared, opts.from = true, from / n
	local g, ids = { next = {}, skip = {}, line = 1 }, {}
	for player in m.players do ids[player] = begin(m, player, npc, name, lines, opts) together[ids[player]] = g end
	local skipped, told = false, nil
	for i, l in lines do
		g.line, g.next = i, {}
		if i > 1 then for player, id in ids do if waiting[player] == id then talkRemote:FireClient(player, "line", id, i) end end end
		local ends = os.clock() + 4 + #(type(l) == "table" and l[1] or l) / 11
		while os.clock() < ends and not m.over do
			local here, pressed, skip = 0, 0, 0
			for player, id in ids do
				if waiting[player] == id and m.players[player] then
					here += 1
					if g.next[player] then pressed += 1 end
					if g.skip[player] then skip += 1 end
				end
			end
			local need = math.floor(here / 2) + 1
			local key = i * 1000 + pressed * 100 + skip * 10 + here
			if key ~= told then
				told = key
				for player, id in ids do if waiting[player] == id then talkRemote:FireClient(player, "votes", id, pressed, here, skip, need) end end
			end
			if here == 0 or skip >= need then skipped = true end
			if skipped or pressed >= here then break end
			task.wait(0.05)
		end
		if skipped or m.over then break end
	end
	for player, id in ids do together[id] = nil finish(m, player, npc, id) end
end
-- a natter in the village, where there's no match
function Kit.chat(player, npc, name, lines)
	if waiting[player] then return end
	talkId += 1
	local id = talkId
	waiting[player] = id
	npc.model:SetAttribute("Talking", true)
	npc.model:SetAttribute("LookAt", player.UserId)
	talkRemote:FireClient(player, "open", id, npc.model, name, lines, {})
	local ends = os.clock() + #lines * 9
	while waiting[player] == id and os.clock() < ends and player.Parent do task.wait(0.1) end
	if waiting[player] == id then waiting[player] = nil talkRemote:FireClient(player, "close", id) end
	npc.model:SetAttribute("Talking", nil)
	npc.model:SetAttribute("LookAt", nil)
end
function Kit.shakeAt(m, pos, power, radius) tell(m, "shake", power, 0.8, pos, radius or 40) end

---------------------------------------------------------------- PROMPTS AND THINGS
function Kit.newPrompt(m, parent, actionText, object, hold, callback, reach)
	local prompt = Instance.new("ProximityPrompt")
	prompt.Style = Enum.ProximityPromptStyle.Custom
	prompt.ActionText, prompt.ObjectText = actionText, object
	prompt.HoldDuration = hold or 0
	prompt.MaxActivationDistance = reach or 7.5
	prompt.RequiresLineOfSight = false
	prompt.Triggered:Connect(function(player)
		local info = m.players[player]
		if not info or info.cupboard or info.talking then return end
		if Kit.blocked(player, prompt.Parent) then remote:FireClient(player, "say", "", "There's a wall in the way.", 2) return end
		callback(player, prompt)
	end)
	prompt.Parent = parent
	table.insert(m.prompts, prompt)
	return prompt
end
local newPrompt = Kit.newPrompt

local ITEM_LOOKS = {
	ball = { Vector3.new(1, 1, 1), Color3.fromRGB(214, 172, 80), Enum.Material.Metal, Enum.PartType.Ball },
	note = { Vector3.new(1, 1.3, 0.06), Color3.fromRGB(232, 220, 186), Enum.Material.Cardboard, Enum.PartType.Block },
	page = { Vector3.new(1.1, 1.4, 0.06), Color3.fromRGB(206, 170, 120), Enum.Material.Cardboard, Enum.PartType.Block },
	callitem = { Vector3.new(0.8, 0.8, 0.8), Color3.fromRGB(190, 120, 220), Enum.Material.Glass, Enum.PartType.Ball },
	card = { Vector3.new(1, 0.05, 1.3), Color3.fromRGB(240, 234, 214), Enum.Material.Cardboard, Enum.PartType.Block },
}
-- flat clues and keepsakes. Things you carry about are real items (GrandmaItems)
function Kit.makeItem(m, kind, pos)
	local look = ITEM_LOOKS[kind] or ITEM_LOOKS.note
	local p = Instance.new("Part")
	p.Name = "Item_" .. kind
	p.Size, p.Color, p.Material, p.Shape = look[1], look[2], look[3], look[4]
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.CFrame = CFrame.new(pos) * CFrame.Angles(0, rng:NextNumber(0, 6), (kind == "note" or kind == "page") and 0.12 or 0)
	local l = Instance.new("PointLight")
	l.Range, l.Brightness, l.Color, l.Shadows = 3, 0.5, look[2], true
	l.Parent = p
	p.Parent = m.junk
	return p
end
function Kit.pickup(m, kind, spotName, object, onTake)
	local item = Kit.makeItem(m, kind, m.spots[spotName].Position)
	newPrompt(m, item, "Take", object, 0.4, function(player, prompt)
		if not item.Parent then return end
		prompt:Destroy()
		item:Destroy()
		remote:FireClient(player, "tick")
		onTake(player)
	end)
	return item
end

---------------------------------------------------------------- THE BOARD: the list everybody sees
local function whoIsOn(m, job)
	local names = {}
	for _, p in free(m) do
		local on = job.holding and job.holding[p]
		if not on and job.bench and Kit.benchOf then
			local b = Kit.benchOf(p)
			on = b ~= nil and string.sub(b, 1, #job.bench) == job.bench
		end
		if not on and job.left then for _, s in job.left do if near(p, s.Position, 9) then on = true break end end end
		if not on and job.need_ and Kit.hasItem then on = Kit.hasItem(p, job.need_) end
		if on then table.insert(names, { p.DisplayName, p:GetAttribute("TeamColour") }) end
	end
	return names
end
local function showJobs(m, force)
	local list, key = {}, ""
	for _, j in m.jobs do
		local who = whoIsOn(m, j)
		table.insert(list, { j.text, j.done, j.need, who, j.ends })
		key ..= j.text .. j.done .. "/" .. j.need .. tostring(j.ends)
		for _, w in who do key ..= w[1] end
	end
	if force or key ~= m.boardKey then
		m.boardKey = key
		tell(m, "tasks", list)
	end
end
Kit.showJobs = function(m) showJobs(m, true) end
function Kit.addLine(m, text, need)
	local line = { text = text, done = 0, need = need or 1 }
	table.insert(m.jobs, line)
	showJobs(m, true)
	return line
end
function Kit.dropLine(m, line)
	local i = table.find(m.jobs, line)
	if i then table.remove(m.jobs, i) end
	showJobs(m, true)
end
-- a clue for everybody's notebook
function Kit.note(m, title, words, player)
	for _, n in m.notes do if n[1] == title and n[2] == words then return end end
	table.insert(m.notes, { title, words })
	tell(m, "notes", m.notes)
	tell(m, "toast", player and (player.DisplayName .. " found a clue") or "New in the notebook", title)
	tell(m, "read", title, words)
end
function Kit.did(m, player, what) tell(m, "toast", "Team", player.DisplayName .. " " .. what) end

Kit.on("match", function(m)
	m.notes, m.nextJob = {}, 0
	local i = 0
	for p in m.players do i += 1 p:SetAttribute("TeamColour", TEAM_COLOURS[(i - 1) % 4 + 1]) end
	tell(m, "notes", m.notes)
	task.spawn(function()
		local resend = 0
		while m.running do
			task.wait(0.4)
			resend += 0.4
			showJobs(m, resend >= 4) -- and every few seconds anyway, so nobody can drift
			if resend >= 4 then resend = 0 tell(m, "notes", m.notes) end
		end
	end)
end)

---------------------------------------------------------------- JOBS
-- one job on the list. It waits until it's done, and several can run side by side so friends can split up.
-- Returns false if nobody is left. See notes: names, action, object(s), hold, need, keep, times, each, task, onDone, allowed, item
function Kit.doJob(m, job)
	m.nextJob += 1
	local times = job.times or 1
	job.done, job.need_ = 0, type(job.need) == "string" and job.need or nil
	job.bench, job.holding, job.left = "job" .. m.nextJob .. ":", {}, {}
	local want = job.need_
	job.need = job.each and math.max(#free(m), 1) or #job.names * times
	table.insert(m.jobs, job)
	local made, items, moved, signed, counts, targets = {}, {}, os.clock(), {}, {}, {}
	local function progressed(name, player, i, prompt, item, helpers)
		moved = os.clock()
		job.done += 1
		counts[i] = (counts[i] or 0) + 1
		if job.onDone then task.spawn(job.onDone, name, player, i, helpers) end
		if not job.each and counts[i] >= times then
			job.left[name] = nil
			Kit.ungoal(targets[i])
			prompt:Destroy()
			if item then item:Destroy() end
		end
		remote:FireClient(player, "tick")
		if job.did ~= false and player then
			local what = type(job.did) == "function" and job.did(player, i) or type(job.did) == "table" and job.did[i] or job.did
			if what then Kit.did(m, player, what) end
		end
		showJobs(m, true)
	end
	for i, name in job.names do
		local spotPart = spotOf(m, name)
		job.left[name] = spotPart
		local item = job.item and Kit.makeItem(m, job.item, spotPart.Position)
		if item then table.insert(items, item) end
		local target = item or spotPart
		local goalName = job.objects and job.objects[i] or job.object
		targets[i] = target
		if job.goal ~= false then Kit.goal(target, job.goal or (job.need_ and "bring") or (job.action == "Talk" and "talk") or (job.item and "take") or "use", goalName) end
		local prompt
		prompt = newPrompt(m, spotPart, job.action, job.objects and job.objects[i] or job.object, job.hold, function(player)
			if not prompt.Parent or (not job.each and (counts[i] or 0) >= times) then return end
			if job.each and signed[player] then return end
			if job.allowed then
				local ok, why = job.allowed(player, i)
				if not ok then if why then remote:FireClient(player, "say", "", why, 3) end return end
			end
			if want and Kit.hasItem and not Kit.hasItem(player, want) then
				local where = Kit.whereIs and Kit.whereIs(m, want)
				remote:FireClient(player, "say", "", "You need the " .. (Kit.itemName and Kit.itemName(want) or want) .. "." .. (where and (" (" .. where .. ")") or ""), 3)
				return
			end
			local function complete(who, helpers)
				if job.each then
					if signed[who] then return end
					signed[who] = true
				elseif (counts[i] or 0) >= times then return end
				if want and not job.keep and Kit.useUp then Kit.useUp(who, want) end
				progressed(name, who, i, prompt, item, helpers)
			end
			if job.task then
				local def = job.task(player, name, i)
				def.id = job.bench .. i .. (job.each and (":" .. player.UserId) or "") .. ":" .. (counts[i] or 0)
				def.at = spotPart.Position
				Kit.openTask(m, player, def, function(who, clean, helpers)
					if not job.small then Kit.countTask(m, who, clean, helpers) end
					complete(who, helpers)
				end)
			else complete(player) end
		end, job.reach)
		prompt.PromptButtonHoldBegan:Connect(function(p) job.holding[p] = true end)
		prompt.PromptButtonHoldEnded:Connect(function(p) job.holding[p] = nil end)
		table.insert(made, prompt)
		if job.required and item then
			Kit.needed(m, {
				name = goalName,
				found = function() return job.left == nil or (counts[i] or 0) >= times end,
				where = function() return item.Position end,
				part = function() return item end,
				move = function(cf)
					item.CFrame = cf * CFrame.new((i - 2) * 1.1, 0.05, 0)
					prompt.Parent = item
					job.left[name] = item
				end,
			})
		end
	end
	showJobs(m, true)
	while job.done < job.need and anyoneLeft(m) and not m.over do
		task.wait(0.15)
		if job.each then -- somebody left or got taken: don't wait for them
			local waiting = 0
			for _, p in free(m) do if not signed[p] then waiting += 1 end end
			job.need = math.max(job.done + waiting, 1)
		end
		-- stuck for a while? Whitlock gives a nudge
		if not job.noHint and os.clock() - moved > 80 and os.clock() > (m.nextHint or 0) then
			moved, m.nextHint = os.clock(), os.clock() + 15
			local _, where = next(job.left)
			if where then tell(m, "say", "Mr Whitlock (radio)", (job.hint or "Still looking? Try") .. " " .. roomName(where.Position) .. ".", 5) end
		end
	end
	for _, prompt in made do prompt:Destroy() end
	for _, t in targets do Kit.ungoal(t) end
	for _, item in items do item:Destroy() end
	job.left = nil
	showJobs(m, true)
	task.delay(1.5, Kit.dropLine, m, job)
	return anyoneLeft(m)
end

-- everybody gets to the same place (or sits down). After a while the ones who are there can start without the rest
function Kit.gather(m, o)
	local line = Kit.addLine(m, o.text, 1)
	local at = o.at or o.spot and m.spots[o.spot] -- (o.at = a part or a place, instead of a spot)
	if typeof(at) == "Vector3" then
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Position, p.Parent = "GatherHere", true, false, false, false, 1, Vector3.one, at, m.junk
		at = p
	end
	local pos = at and at.Position
	local radius, started = o.radius or 14, os.clock()
	local skip
	if at then Kit.goal(at, "go", o.text) end
	while anyoneLeft(m) and not m.over do
		task.wait(0.25)
		local here, all = 0, free(m)
		for _, p in all do
			local ok
			if o.seated then
				local seat = Kit.seatOf and Kit.seatOf(p)
				ok = seat ~= nil and (type(o.seated) ~= "function" or o.seated(p, seat))
			else ok = near(p, pos, radius) end
			if ok then here += 1 end
		end
		line.done, line.need = here, math.max(#all, 1)
		if (#all > 0 and here >= #all) or line.skip then break end
		if here > 0 and not skip and os.clock() - started > (o.patience or 45) then
			skip = newPrompt(m, at or m.spots.GatherFoyer, "Go and fetch the others", o.text, 1.5, function() skip:SetAttribute("Go", true) end, 14)
		end
		if skip and skip:GetAttribute("Go") then break end
	end
	if skip then skip:Destroy() end
	if pos and o.bring ~= false then
		for _, p in free(m) do if not near(p, pos, radius + 6) then task.spawn(Kit.moveTo, p, pos + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-3, 3))) end end
	end
	Kit.dropLine(m, line)
	if at then Kit.ungoal(at) end
	return anyoneLeft(m)
end

-- two kids hold at the same moment. One kid (or nobody coming to help) can do it the slow way
function Kit.twoHands(m, o)
	local spots = o.spots or { o.spot }
	local line = o.line or Kit.addLine(m, o.text, #spots)
	line.left = {}
	local holding, done, prompts, started = {}, {}, {}, os.clock()
	local alone = false
	local function finish(i, player)
		if done[i] then return end
		done[i] = true
		line.done += o.adds or 1
		for _, p in prompts[i] do p:Destroy() end
		Kit.ungoal(line.left[i])
		line.left[i] = nil
		if o.did and player then Kit.did(m, player, o.did) end
		showJobs(m, true)
	end
	for i, name in spots do
		local at = spotOf(m, name)
		line.left[i] = at
		holding[i], prompts[i] = {}, {}
		Kit.goal(at, "use", o.object)
		-- the quick prompt (hold together) and, when you're alone, a slower one in the same place
		local function make(slow)
			local p = newPrompt(m, at, slow and (o.soloText or (o.action .. " (on your own)")) or o.action, o.object, slow and (o.solo or 9) or (o.hold or 3), function(player)
				if slow or (#spots == 1 and (function() local n = 0 for _ in holding[i] do n += 1 end return n end)() >= 2) then finish(i, player) end
			end, 8)
			if not slow then
				p.PromptButtonHoldBegan:Connect(function(player) if m.players[player] then holding[i][player] = os.clock() end end)
				p.PromptButtonHoldEnded:Connect(function(player) task.delay(0.35, function() holding[i][player] = nil end) end)
			end
			table.insert(prompts[i], p)
			return p
		end
		prompts[i].quick = make(false)
	end
	local slows = {}
	while anyoneLeft(m) and not m.over do
		task.wait(0.1)
		-- which spots are being held right now, and by how many different kids?
		local hands, people, count = {}, {}, 0
		for i in spots do
			if done[i] then continue end
			local n = 0
			for p, since in holding[i] do
				if os.clock() - since >= (o.hold or 3) - 0.25 then n += 1 if not people[p] then people[p] = true count += 1 end end
			end
			hands[i] = n
		end
		if #spots == 1 then
			if not done[1] and hands[1] >= 2 then finish(1, next(people)) end
		else
			local all = true
			for i in spots do if not done[i] and hands[i] == 0 then all = false end end
			if all and count >= 2 then for i in spots do finish(i, next(people)) end end
		end
		if line.skip then for i in spots do finish(i) end end -- (GrandmaDev)
		local left = 0
		for i in spots do if not done[i] then left += 1 end end
		if left == 0 then break end
		local solo = #free(m) < 2 or os.clock() - started > 40
		if solo ~= alone then
			alone = solo
			for i, name in spots do
				if done[i] then continue end
				if solo and not slows[i] then
					local at = spotOf(m, name)
					slows[i] = newPrompt(m, at, o.soloText or "Do it on your own (slow)", o.object, o.solo or 9, function(player) finish(i, player) end, 8)
					slows[i].UIOffset = Vector2.new(0, -90)
					slows[i].KeyboardKeyCode, slows[i].GamepadKeyCode = Enum.KeyCode.R, Enum.KeyCode.ButtonY
					table.insert(prompts[i], slows[i])
				elseif not solo and slows[i] then slows[i]:Destroy() slows[i] = nil end
			end
		end
	end
	for i in spots do for _, p in prompts[i] do p:Destroy() end end
	for _, at in line.left do Kit.ungoal(at) end
	line.left = nil
	if not o.line then task.delay(1.5, Kit.dropLine, m, line) end
	return anyoneLeft(m)
end

-- somebody's tied up in the cellar. Getting them out takes three goes: the yarn, the padlock, and then the door has to be heaved up.
-- Every slip rattles the bars, and she knows that sound. { knots, pins in the lock, how fast the needle goes, how wide the gap is, seconds of heaving }
local CAGE = { NORMAL = { 5, 3, 1, 40, 2.5 }, HARD = { 6, 4, 1.25, 34, 3.5 }, NIGHTMARE = { 7, 5, 1.5, 30, 4.5 }, TORMENT = { 7, 7, 1.9, 24, 7 } }
function Kit.rescuePrompt(m)
	if m.rescue and m.rescue.Parent then return end
	local spot = m.spots["cellar.CageLock"]
	Kit.goal(spot, "use", "Get your friend out")
	local heaving = false
	local function setFree(who, helpers)
		m.rescues += 1
		Kit.ungoal(spot)
		local freed = 0
		for friend, info in m.captured do
			m.captured[friend], m.players[friend] = nil, info
			info.safeUntil = os.clock() + 9
			friend:SetAttribute("Captured", nil)
			freed += 1
			task.spawn(Kit.moveTo, friend, spot.Position + Vector3.new(freed * 2 - 4, 0, 4))
			tell(m, "say", "", who.DisplayName .. " freed " .. friend.DisplayName .. "!", 4)
		end
		if freed == 0 then return end
		for _, p in helpers do
			local i = m.players[p]
			if i then i.rescues += freed end
			Data.stat(p, "saves", freed)
			Data.add(p, Config.Pay.rescue * freed * m.rules.reward)
			Data.badge(p, "Hero")
		end
	end
	m.rescue = newPrompt(m, spot, "Pick at the yarn", "Cellar cage", 0, function(player)
		if next(m.captured) == nil or heaving then return end
		local c = CAGE[m.modeName] or CAGE.HARD
		local nurse = m.players[player].role == "Nurse"
		m.rescues = m.rescues or 0
		local id = "rescue" .. m.rescues
		local pins = nurse and math.max(2, c[2] - 1) or c[2]
		if #Kit.atBench(id) == 0 and Kit.useUp(player, "hairpin") then pins = 0 tell(m, "toast", "The hairpin", "That's the padlock seen to.") end -- (GrandmaItems)
		local n = nurse and c[1] - 2 or c[1]
		local show = { kind = "knots", title = "Get them out!", hint = "Yank each loose end the way the arrow points before it ties itself back up." .. (pins > 0 and " Then pick the padlock." or ""), n = n, time = n * 1.8, pins = pins, speed = c[3], wide = c[4] }
		Kit.openTask(m, player, { id = id, at = spot.Position, show = show, check = function(a) return a == "done" end }, function(who, _, helpers)
			if next(m.captured) == nil then return end
			-- and now the door
			heaving = true
			m.rescue.Enabled = false
			tell(m, "say", "", "The padlock's off. Heave the door up!", 3)
			local heave
			heave = newPrompt(m, spot, "HEAVE the door up", "Cellar cage", c[5], function(p)
				heave:Destroy()
				heaving = false
				if m.rescue then m.rescue.Enabled = true end
				Kit.playAt(m, spot.Position, Config.Sounds.door, 1, 60)
				if not table.find(helpers, p) then table.insert(helpers, p) end
				setFree(p, helpers)
			end, 9)
			heave.PromptButtonHoldBegan:Connect(function(p) Kit.playAt(m, spot.Position, Config.Sounds.creak, 1, 70) if Kit.noise then Kit.noise(m, spot.Position, 45, p) end end)
		end)
	end, 9)
end
end
