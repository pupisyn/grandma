-- ITEMS: real things you find, pick up, hold, drop and hand to a friend. Two each, one per hand
return function(Kit)
local Players, RunService, RS = game:GetService("Players"), game:GetService("RunService"), game:GetService("ReplicatedStorage")
local Config, rootOf, remote, rng = Kit.Config, Kit.rootOf, Kit.remote, Kit.rng
local I = require(RS:WaitForChild("GrandmaItemModels"))
local act = Kit.newRemote("RemoteEvent", "GrandmaItem")
local V = Vector3.new
Kit.place = Kit.Place

local TweenService = game:GetService("TweenService")
local BANGS = Config.Items.bangs
local items = {} -- every item in the match
local pockets = {} -- [player] = { item or nil, item or nil, up = 1 }
local function hands(p)
	pockets[p] = pockets[p] or { up = 1 }
	return pockets[p]
end
local function show(player)
	local h = hands(player)
	for s = 1, 2 do player:SetAttribute("Pocket" .. s, h[s] and h[s].kind or nil) end
	player:SetAttribute("Holding", h[h.up] and h[h.up].kind or nil)
	local lit = false
	for s = 1, 2 do local it = h[s] if it and it.kind == "torch" and it.on and it.charge > 0 then lit = true end end
	player:SetAttribute("TorchOn", lit or nil)
	local puffs, pips, bangs
	for s = 1, 2 do
		local it = h[s]
		if it and it.kind == "inhaler" then puffs = it.puffs
		elseif it and it.kind == "torch" then
			pips = it.charge <= 0 and 0 or math.clamp(math.ceil(it.charge / it.full * 4), 1, 4)
			bangs = #BANGS - it.bangs
		end
	end
	player:SetAttribute("Puffs", puffs)
	player:SetAttribute("Charge", pips) -- four little squares by its name
	player:SetAttribute("Bangs", bangs)
end
-- the switch on the side: everybody near you hears it, and your hand dips (GrandmaHands)
local function click(m, player, on, thump)
	player:SetAttribute("TorchClick", (player:GetAttribute("TorchClick") or 0) + 1)
	local r = rootOf(player)
	if not r then return end
	Kit.playAt(m, r.Position + V(0, 1, 0), thump and Config.Sounds.canister or Config.Sounds.switch, thump and 0.5 or 0.55, thump and 40 or 26, thump and { 0, 0.4 } or on and { 0, 0.32 } or { 0.42, 0.8 })
end
function Kit.itemModel(kind) return I.build(kind) end
local function label(kind) return string.lower(I.names[kind] or kind) end
Kit.itemName = label

local function setParts(model, anchored)
	for _, p in model:GetDescendants() do if p:IsA("BasePart") then p.Anchored = anchored end end
end
local function weld(model)
	local grip = model.PrimaryPart
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p ~= grip and not p:FindFirstChild("Stick") then
			local w = Instance.new("WeldConstraint")
			w.Name, w.Part0, w.Part1 = "Stick", grip, p
			w.Parent = p
		end
	end
end
local function bottomOf(model)
	local cf, size = model:GetBoundingBox()
	return model.PrimaryPart.Position.Y - (cf.Position.Y - size.Y / 2)
end
local function floorUnder(pos)
	local ignore = { Kit.match and Kit.match.junk }
	for _, p in Players:GetPlayers() do if p.Character then table.insert(ignore, p.Character) end end
	local ray = RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, ignore
	local hit = workspace:Raycast(pos + V(0, 0.5, 0), V(0, -14, 0), ray)
	return hit and hit.Position
end

local take, puff
local function lay(item, at, yaw) -- put it down in the world with a Take prompt
	item.holder = nil
	local model = item.model
	local j = model.PrimaryPart:FindFirstChild("Hold")
	if j then j:Destroy() end
	setParts(model, true)
	model:PivotTo(CFrame.new(at) * CFrame.Angles(0, yaw or rng:NextNumber(0, 6), 0))
	model.Parent = item.m.junk
	item.pos = at
	if item.prompt then item.prompt:Destroy() end
	item.prompt = Kit.newPrompt(item.m, model.PrimaryPart, "Take", item.name, item.opts.hold or 0, function(player) take(player, item) end, item.opts.reach or 6)
end
local function intoHand(player, item, slot)
	local char = player.Character
	local hand = char and char:FindFirstChild(slot == 1 and "RightHand" or "LeftHand")
	local h = hands(player)
	h[slot] = item
	item.holder = player
	if item.prompt then item.prompt:Destroy() item.prompt = nil end
	if hand then
		local model = item.model
		model:PivotTo(hand.CFrame * CFrame.new(0, -0.2, -0.1))
		weld(model)
		setParts(model, false)
		local w = Instance.new("WeldConstraint")
		w.Name, w.Part0, w.Part1 = "Hold", hand, model.PrimaryPart
		w.Parent = model.PrimaryPart
		model.Parent = char
	end
	show(player)
end
local function freeSlot(player)
	local h = hands(player)
	if not h[h.up] then return h.up end
	if not h[3 - h.up] then return 3 - h.up end
	return nil
end
function take(player, item)
	if item.gone or item.holder or not rootOf(player) or player:GetAttribute("Carrying") then return end
	if item.opts.allowed and item.opts.allowed(player, item) == false then return end
	if Kit.blocked(player, item.model.PrimaryPart) then return end
	local slot = freeSlot(player)
	if not slot then remote:FireClient(player, "say", "", "Your hands are full. Drop something first (G).", 3) return end
	Kit.ungoal(item.model.PrimaryPart)
	hands(player).up = slot
	intoHand(player, item, slot)
	remote:FireClient(player, "tick")
	if item.opts.onTake then task.spawn(item.opts.onTake, player, item) end
	if item.opts.onFirst and not item.taken then task.spawn(item.opts.onFirst, player, item) end
	item.taken = true
end
local function new(m, kind, opts)
	opts = opts or {}
	local model = I.build(kind)
	local item = { m = m, kind = kind, model = model, name = opts.name or I.names[kind] or kind, data = opts.data or {}, opts = opts }
	if kind == "torch" then item.charge, item.full, item.on, item.bangs = Config.Items.torchSeconds, Config.Items.torchSeconds, false, 0 end
	if kind == "marbles" then item.uses = 2 end
	if kind == "tea" then item.level = 1 end
	if kind == "inhaler" then item.puffs = (m.modeName == "NIGHTMARE" or m.modeName == "TORMENT") and 1 or 2 end
	table.insert(items, item)
	return item
end
function Kit.placeItem(m, kind, where, opts)
	local item = new(m, kind, opts)
	local cf = typeof(where) == "CFrame" and where or CFrame.new(typeof(where) == "Vector3" and where or m.spots[where].Position)
	local at = cf.Position
	local floor = floorUnder(at)
	if floor and at.Y - floor.Y < 0.7 then at = floor + V(0, bottomOf(item.model) + 0.05, 0) end
	item.home = item.opts.home or at
	lay(item, at, item.opts.yaw)
	if item.opts.required then
		Kit.goal(item.model.PrimaryPart, "take", item.name)
		Kit.needed(m, {
			name = item.name,
			found = function() return item.taken or item.gone end,
			where = function() return item.pos end,
			part = function() return item.model.PrimaryPart end,
			move = function(desk) if not item.holder and not item.gone then lay(item, desk.Position + V(rng:NextNumber(-1.2, 1.2), bottomOf(item.model) + 0.05, 0)) item.home = item.pos end end,
		})
	end
	return item
end
function Kit.giveItem(player, kind, data, opts)
	local m = Kit.match
	if not m or not rootOf(player) then return nil end
	opts = table.clone(opts or {})
	opts.data = data
	local item = new(m, kind, opts)
	item.home = rootOf(player).Position - V(0, 1.2, 0)
	if kind == "torch" and opts.lit then item.on = true end
	local slot = freeSlot(player)
	if slot then hands(player).up = slot intoHand(player, item, slot) else lay(item, floorUnder(item.home) or item.home) end
	return item
end
function Kit.removeItem(item)
	if item.gone then return end
	item.gone = true
	if item.prompt then item.prompt:Destroy() end
	if item.holder then
		local p = item.holder
		local h = hands(p)
		for s = 1, 2 do if h[s] == item then h[s] = nil end end
		item.holder = nil
		show(p)
	end
	item.model:Destroy()
	local i = table.find(items, item)
	if i then table.remove(items, i) end
end
function Kit.hasItem(player, kind)
	local h = hands(player)
	for _, s in { h.up, 3 - h.up } do if h[s] and h[s].kind == kind then return true, h[s] end end
	return false
end
function Kit.useUp(player, kind)
	local ok, item = Kit.hasItem(player, kind)
	if not ok then return false end
	local data = item.data
	Kit.removeItem(item)
	return true, data
end
local function drop(player, slot, at)
	local h = hands(player)
	local item = h[slot]
	if not item then return end
	h[slot] = nil
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local want = at or (root and root.Position + root.CFrame.LookVector * 1.6) or item.home
	local floor = floorUnder(want) or (root and floorUnder(root.Position))
	lay(item, floor and floor + V(0, bottomOf(item.model) + 0.05, 0) or item.home)
	show(player)
	if Kit.noise and item.m.running then Kit.noise(item.m, item.pos, 22, player) end
end
function Kit.dropOne(player) -- butterfingers
	local h = hands(player)
	if h[h.up] then drop(player, h.up) return true end
	return false
end
function Kit.dropAll(player)
	if not pockets[player] then return end
	drop(player, 1)
	drop(player, 2)
	player:SetAttribute("Carrying", nil)
end
function Kit.whoHas(m, kind)
	for _, it in items do if it.kind == kind and it.holder and m.players[it.holder] then return it.holder, it end end
	return nil
end
function Kit.whereIs(m, kind)
	local p = Kit.whoHas(m, kind)
	if p then return p.DisplayName .. " has one" end
	for _, it in items do if it.kind == kind and it.pos then return "one's in " .. Kit.roomName(it.pos) end end
	return nil
end
function Kit.itemsLeft(m, kind)
	local n = 0
	for _, it in items do if it.kind == kind then n += 1 end end
	return n
end
-- the blackout: torches and batteries lying about, and there's always a spare somewhere
function Kit.giveTorches(m)
	for i = 1, 6 do
		Kit.placeItem(m, "torch", "Torch" .. i, { onTake = function(p, item) item.on = true show(p) end })
		Kit.placeItem(m, "battery", "Battery" .. i)
	end
	task.spawn(function()
		while m.running do
			task.wait(20)
			local loose = false
			for _, it in items do if it.kind == "torch" and not it.holder and it.charge > 20 then loose = true end end
			if not loose and m.running then Kit.placeItem(m, "torch", "Torch" .. rng:NextInteger(1, 6)) end
		end
	end)
end

---------------------------------------------------------------- TWO KIDS, ONE BIG THING
local heavy
function Kit.heavy(m, o)
	local from = typeof(o.from) == "CFrame" and o.from or m.spots[o.from].CFrame
	local to = typeof(o.to) == "CFrame" and o.to.Position or m.spots[o.to].Position
	local model = I.build(o.kind or "cage")
	local lift = V(0, bottomOf(model), 0)
	local pos = from.Position
	model:PivotTo(CFrame.new(pos + lift))
	model.Parent = m.junk
	local line = Kit.addLine(m, o.text or "Carry it together", 1)
	local who, prompts = {}, {}
	heavy = { who = who }
	for s = 1, 2 do
		local handle = Instance.new("Part")
		handle.Name, handle.Size, handle.Transparency, handle.Anchored, handle.CanCollide, handle.CanQuery = "Handle", V(0.5, 0.5, 0.5), 1, true, false, false
		handle.CFrame = model.PrimaryPart.CFrame * CFrame.new((s * 2 - 3) * 3, -1, 0)
		handle.Parent = model
		prompts[s] = Kit.newPrompt(m, handle, "Lift this end", "Bingo cage", 0.3, function(player)
			if who[1] == player or who[2] == player or who[s] then return end
			local h = hands(player)
			if h[1] or h[2] then Kit.dropAll(player) end
			who[s] = player
			player:SetAttribute("Carrying", o.kind or "cage")
		end, 6)
	end
	local creak, began, moaned = 0, os.clock(), 0
	while Kit.anyoneLeft(m) and not m.over do
		local dt = RunService.Heartbeat:Wait()
		local sum, n = V(0, 0, 0), 0
		for s = 1, 2 do
			local p = who[s]
			local r = p and rootOf(p)
			if p and (not r or not p:GetAttribute("Carrying") or not m.players[p] or (r.Position - pos).Magnitude > 13) then
				who[s] = nil
				p:SetAttribute("Carrying", nil)
			elseif p then sum += r.Position n += 1 end
			prompts[s].Enabled = who[s] == nil
		end
		-- it takes TWO of you. (All on your own in the whole match? Then you can drag it, slowly. And if nobody's helped for four minutes, so can you.)
		local two = #Kit.free(m) >= 2 and os.clock() - began < 240
		if n == 1 and two then
			local p = who[1] or who[2]
			local r = rootOf(p)
			if r and (r.Position - pos).Magnitude > 7 then who[1], who[2] = nil, nil p:SetAttribute("Carrying", nil)
			elseif os.clock() - moaned > 5 then
				moaned = os.clock()
				remote:FireClient(p, "say", "", "It won't budge! You need somebody on the other end.", 3.5)
				Kit.playAt(m, pos, Kit.Config.Sounds.creak, 0.5, 30)
				for q in m.players do if q ~= p then remote:FireClient(q, "toast", p.DisplayName .. " needs a hand", "The bingo cage takes two of you.") end end
			end
			continue
		end
		if n > 0 then
			local mid = sum / n
			if n == 1 then mid += (pos - mid) * V(1, 0, 1) * 0.4 end
			local goal = floorUnder(V(mid.X, mid.Y, mid.Z)) or pos
			local step = goal - pos
			local speed = n >= 2 and 11 or 7
			if step.Magnitude > 0.2 then
				pos += step.Unit * math.min(step.Magnitude, speed * dt)
				creak += dt
				if creak > 3 then creak = 0 if Kit.noise then Kit.noise(m, pos, n >= 2 and 25 or 45) end end
			end
			local look = CFrame.new(pos + lift + V(0, 0.7, 0))
			if who[1] and who[2] then
				local d = (rootOf(who[2]).Position - rootOf(who[1]).Position) * V(1, 0, 1)
				if d.Magnitude > 1 then look = CFrame.fromMatrix(look.Position, d.Unit, Vector3.yAxis) end
			end
			model:PivotTo(look)
		else model:PivotTo(CFrame.new(pos + lift) * model:GetPivot().Rotation) end
		if ((pos - to) * V(1, 0, 1)).Magnitude < 6 and math.abs(pos.Y - to.Y) < 4 or line.skip then
			model:PivotTo(CFrame.new(to + lift))
			line.done = 1
			break
		end
	end
	heavy = nil
	for s = 1, 2 do if who[s] then who[s]:SetAttribute("Carrying", nil) end prompts[s]:Destroy() end
	Kit.showJobs(m)
	task.delay(1.5, Kit.dropLine, m, line)
	return Kit.anyoneLeft(m)
end

---------------------------------------------------------------- GRANDMA'S INHALER: a puff in her direction and she's no use to anybody for 10 seconds
function Kit.puffsOf(kindItem) return kindItem and kindItem.puffs or 0 end
local function mist(m, from, to)
	for i = 1, 16 do
		local p = Instance.new("Part")
		p.Shape, p.Material, p.Color, p.Transparency = Enum.PartType.Ball, Enum.Material.Neon, Color3.fromRGB(200, 232, 255), 0.55
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Size, p.Position, p.Parent = Vector3.one * 0.3, from, m.junk
		local spread = V(rng:NextNumber(-1.6, 1.6), rng:NextNumber(-1.2, 1.6), rng:NextNumber(-1.6, 1.6))
		game:GetService("TweenService"):Create(p, TweenInfo.new(rng:NextNumber(0.5, 1.1), Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = from:Lerp(to, rng:NextNumber(0.6, 1)) + spread, Size = Vector3.one * rng:NextNumber(1, 2.2), Transparency = 1 }):Play()
		task.delay(1.2, function() p:Destroy() end)
	end
end
function puff(m, player, info, item)
	local g, root = m.grandma, rootOf(player)
	if item.puffs <= 0 then remote:FireClient(player, "say", "", "It's empty.", 2) return end
	if not g or not g.model.Parent then remote:FireClient(player, "say", "", "Save it. You'll want it.", 2) return end
	local eye = root.Position + V(0, 1.4, 0)
	local target = g.root.Position + V(0, 1.5, 0)
	local d = target - eye
	local look = player:GetAttribute("Aim") or root.CFrame.LookVector
	if d.Magnitude > Config.Items.inhalerReach or look:Dot(d.Unit) < 0.7 or Kit.place.wallBetween(eye, target, 1) then
		remote:FireClient(player, "say", "", "Get closer, and look straight at her.", 2)
		return
	end
	if os.clock() < (m.stunUntil or 0) then return end
	item.puffs -= 1
	player:SetAttribute("Puffs", item.puffs)
	Kit.stun(m, Config.Items.stunSeconds)
	mist(m, eye + look * 1.2, target)
	Kit.playAt(m, root.Position, Config.Sounds.hiss, 1.6, 70)
	remote:FireClient(player, "say", "", item.puffs > 0 and "PSSHT! One puff left." or "PSSHT! That was the last puff.", 3)
end

---------------------------------------------------------------- THINGS THAT DO SOMETHING. Each gets (match, player, their info, the item)
local function say(player, words, secs) remote:FireClient(player, "say", "", words, secs or 3) end
local USE = {}
USE.inhaler = puff
function USE.toffee(m, player, info, item)
	Kit.removeItem(item)
	player:SetAttribute("SugarUntil", workspace:GetServerTimeNow() + 9)
	say(player, "Your teeth are stuck together and your legs won't stop. RUN!")
end
function USE.slippers(m, player, info, item)
	if player:GetAttribute("Slippers") then say(player, "You've got a pair on already.", 2) return end
	Kit.removeItem(item)
	info.soft = (info.soft or 1) * 0.5
	player:SetAttribute("Slippers", true)
	player:SetAttribute("Soft", info.soft)
	say(player, "Oooh. Cosy. You can hardly hear yourself.")
end
function USE.popper(m, player, info, item)
	local r, g = rootOf(player), m.grandma
	Kit.removeItem(item)
	local look = player:GetAttribute("Aim") or r.CFrame.LookVector
	local from = r.Position + V(0, 1.2, 0) + look
	Kit.playAt(m, from, Config.Sounds.snap, 1.6, 90)
	Kit.noise(m, from, 130, player)
	for i = 1, 26 do
		local p = Instance.new("Part")
		p.Size, p.Color, p.Material, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = V(0.16, 0.02, 0.3), Color3.fromHSV(rng:NextNumber(), 0.7, 0.95), Enum.Material.SmoothPlastic, true, false, false, false, false
		p.CFrame, p.Parent = CFrame.new(from), m.junk
		local to = from + look * rng:NextNumber(4, 11) + V(rng:NextNumber(-3, 3), rng:NextNumber(-1, 3), rng:NextNumber(-3, 3))
		TweenService:Create(p, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { CFrame = CFrame.new(to) * CFrame.Angles(rng:NextNumber(0, 6), rng:NextNumber(0, 6), 0) }):Play()
		task.delay(0.5, function() local f = floorUnder(to) if f and p.Parent then TweenService:Create(p, TweenInfo.new(rng:NextNumber(1, 2)), { CFrame = CFrame.new(f + V(0, 0.03, 0)) * CFrame.Angles(0, rng:NextNumber(0, 6), 0) }):Play() end end)
		task.delay(14, p.Destroy, p)
	end
	local d = g and g.model.Parent and g.root.Position - r.Position
	if d and d.Magnitude < 16 and look:Dot(d.Unit) > 0.4 and not Kit.place.wallBetween(from, g.root.Position + V(0, 1.5, 0), 1) then Kit.stun(m, 2.6) say(player, "BANG! Right in the face!") else say(player, "BANG! Well, SOMEBODY heard that.") end
end
-- throw a handful of marbles where you're looking. If she treads on them, over she goes
function USE.marbles(m, player, info, item)
	local r = rootOf(player)
	item.uses -= 1
	local left = item.uses
	if left <= 0 then Kit.removeItem(item) end
	local look = player:GetAttribute("Aim") or r.CFrame.LookVector
	local from = r.Position + V(0, 1.3, 0)
	local hit = workspace:Raycast(from, look * 26, Kit.place.shell())
	local far = hit and from + look * math.max(1, hit.Distance - 1.2) or from + look * 26
	local at = floorUnder(far) or floorUnder(r.Position + look * 6) or r.Position
	task.spawn(function()
		local list = {}
		for i = 1, 10 do
			local p = Instance.new("Part")
			p.Shape, p.Size, p.Color, p.Material, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = Enum.PartType.Ball, Vector3.one * 0.32, Color3.fromHSV(rng:NextNumber(), 0.6, 0.9), Enum.Material.Glass, true, false, false, false
			p.Position, p.Parent = from, m.junk
			local spot = at + V(rng:NextNumber(-0.5, 0.5), 0.16, rng:NextNumber(-0.5, 0.5))
			TweenService:Create(p, TweenInfo.new(0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.In), { Position = spot }):Play()
			table.insert(list, p)
		end
		task.wait(0.42)
		if not m.running then return end
		Kit.playAt(m, at, Config.Sounds.clink, 1.4, 90)
		Kit.playAt(m, at, Config.Sounds.canister, 0.7, 90)
		Kit.noise(m, at, 85) -- (over THERE, not over here)
		for i, p in list do
			local a = i / #list * math.pi * 2
			local to = at + V(math.cos(a), 0, math.sin(a)) * rng:NextNumber(1.4, 4.6)
			if Kit.place.wallBetween(at + V(0, 0.6, 0), to + V(0, 0.6, 0), 0) then to = at end
			TweenService:Create(p, TweenInfo.new(rng:NextNumber(0.7, 1.5), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = V(to.X, at.Y + 0.16, to.Z) }):Play()
		end
		local ends = os.clock() + 16
		while os.clock() < ends and m.running do
			task.wait(0.1)
			local g = m.grandma
			if g and g.model.Parent and not g.model:GetAttribute("Ceil") and m.mode ~= "idle" and os.clock() > (m.stunUntil or 0) and ((g.root.Position - at) * V(1, 0, 1)).Magnitude < 3.8 and math.abs(g.root.Position.Y - at.Y) < 7 then
				Kit.playAt(m, at, Config.Sounds.gavel, 1.4, 90)
				Kit.stun(m, 3.6)
				break
			end
		end
		for _, p in list do TweenService:Create(p, TweenInfo.new(0.6), { Transparency = 1 }):Play() task.delay(0.7, p.Destroy, p) end
	end)
	show(player)
	say(player, left > 0 and "One more handful left." or "That's the last of them.", 2)
end
-- wind it up, put it down, and be somewhere else in four seconds
function USE.alarm(m, player, info, item)
	Kit.removeItem(item)
	local r = rootOf(player)
	local at = floorUnder(r.Position + r.CFrame.LookVector * 1.8) or r.Position
	local model = I.build("alarm")
	setParts(model, true)
	local home = CFrame.new(at + V(0, bottomOf(model) + 0.02, 0)) * r.CFrame.Rotation
	model:PivotTo(home)
	model.Parent = m.junk
	Kit.playAt(m, at, Config.Sounds.ratchet, 0.5, 30, { 0.5, 1.7 })
	say(player, "Tick. Tick. Tick. Go!")
	task.spawn(function()
		for i = 1, 8 do task.wait(0.5) if not m.running then return end Kit.playAt(m, at, Config.Sounds.tap, 0.5, 30) end
		local t0 = os.clock()
		while os.clock() - t0 < 10 and m.running do
			Kit.playAt(m, at, Config.Sounds.bell, 0.7, 150)
			Kit.noise(m, at, 190)
			for i = 1, 4 do model:PivotTo(home * CFrame.new(rng:NextNumber(-0.05, 0.05), 0.04, 0) * CFrame.Angles(0, 0, i % 2 == 0 and 0.09 or -0.09)) task.wait(0.09) end
			local g = m.grandma -- she's found it
			if g and g.model.Parent and (g.root.Position - at).Magnitude < 6 and os.clock() - t0 > 2 then Kit.playAt(m, at, Config.Sounds.smash, 1.2, 100) break end
		end
		model:Destroy()
	end)
end
-- a new battery: charged right up, and it's forgotten about all that banging
local function newBattery(player, battery, torch)
	torch.full = Config.Items.torchSeconds
	torch.charge, torch.on, torch.bangs = torch.full, true, 0
	Kit.removeItem(battery)
	click(torch.m, player, true)
end
function USE.battery(m, player, info, item)
	local h = hands(player)
	local other = h[3 - h.up]
	if not other or other.kind ~= "torch" then say(player, "Hold a torch in your other hand.", 2) return end
	newBattery(player, item, other)
	h.up = 3 - h.up
	show(player)
end
function USE.torch(m, player, info, torch)
	if torch.charge > 0 then
		torch.on = not torch.on
		click(m, player, torch.on)
	elseif torch.bangs < #BANGS then -- bang it for a few more seconds
		torch.bangs += 1
		torch.charge, torch.on = BANGS[torch.bangs], true
		Kit.noise(m, rootOf(player).Position, 26, player)
		click(m, player, true, true)
		local left = #BANGS - torch.bangs
		say(player, left > 0 and "Thump. That'll do for a moment. (" .. left .. " more in it, if you're lucky.)" or "THUMP. Something rattled. I don't think it'll take another one.", 3)
	else
		click(m, player, false)
		say(player, "It's dead. You need a battery.", 2.5)
	end
	show(player)
end

---------------------------------------------------------------- YOUR BAG: what you packed at the bus
local function showBag(player, info) player:SetAttribute("Bag", info.bag and #info.bag > 0 and table.concat(info.bag, ",") or nil) end
function Kit.packed(m, player, info, list)
	info.bag = table.clone(list or {})
	showBag(player, info)
end
local function outOfBag(player, info)
	if not info.bag or #info.bag == 0 then return end
	if not freeSlot(player) then say(player, "Your hands are full. Drop something first (G).", 2.5) return end
	Kit.giveItem(player, table.remove(info.bag, 1), nil, { lit = true })
	remote:FireClient(player, "tick")
	showBag(player, info)
end
-- things lying about, once the lights are off. They're not on any list. More of them when it's easier
function Kit.scatter(m, places)
	local pool = { "alarm", "marbles", "marbles", "popper", "toffee", "toffee", "slippers", "cardigan", "hairpin", "battery", "alarm", "popper" }
	rng:Shuffle(pool)
	for i, at in places do if pool[i] then Kit.placeItem(m, pool[i], at) end end
end

---------------------------------------------------------------- WHAT PLAYERS DO
local last = {}
act.OnServerEvent:Connect(function(player, kind, value)
	if kind == "aim" then
		if typeof(value) == "Vector3" and value.Magnitude > 0.9 and value.Magnitude < 1.1 then player:SetAttribute("Aim", value) end
		return
	end
	local m = Kit.match
	local info = m and m.players[player]
	if not info or not rootOf(player) or os.clock() - (last[player] or 0) < 0.2 then return end
	last[player] = os.clock()
	if player:GetAttribute("Carrying") then
		if kind == "drop" then player:SetAttribute("Carrying", nil) end
		return
	end
	if kind == "bag" then if not info.cupboard then outOfBag(player, info) end return end
	local h = hands(player)
	local item = h[h.up]
	if kind == "pick" and (value == 1 or value == 2) then h.up = value show(player)
	elseif kind == "drop" and item and not info.cupboard then
		local root = rootOf(player)
		for friend in m.players do -- near a friend with a free hand? Give it to them
			local r = friend ~= player and rootOf(friend)
			local slot = r and (r.Position - root.Position).Magnitude < 5 and root.CFrame.LookVector:Dot((r.Position - root.Position).Unit) > 0.2 and freeSlot(friend)
			if slot then
				h[h.up] = nil
				item.model.PrimaryPart.Hold:Destroy()
				hands(friend).up = slot
				intoHand(friend, item, slot)
				show(player)
				remote:FireClient(friend, "toast", player.DisplayName .. " gave you something", item.name)
				return
			end
		end
		drop(player, h.up)
	elseif kind == "use" and item then
		if USE[item.kind] then USE[item.kind](m, player, info, item)
		else -- (holding something else: F still works the torch in your other hand)
			local other = h[3 - h.up]
			if other and other.kind == "torch" then USE.torch(m, player, info, other) end
		end
	end
end)

Kit.on("match", function(m)
	task.spawn(function()
		while m.running do
			local dt = task.wait(0.25)
			for p, h in pockets do
				for s = 1, 2 do
					local it = h[s]
					if not it then continue end
					if it.kind == "torch" and it.on and it.charge > 0 then
						local was = math.ceil(it.charge / it.full * 4)
						it.charge -= dt / ((m.players[p] and m.players[p].longLife) or 1)
						if it.charge <= 0 then
							it.on = false
							show(p)
							remote:FireClient(p, "say", "", it.bangs < #BANGS and "Your torch died. Find a battery, or bang it (F)." or "Dead. No amount of banging's going to fix that. Find a battery.", 4)
						elseif math.ceil(it.charge / it.full * 4) ~= was then show(p) end
					elseif it.kind == "tea" then -- running slops it
						local r = rootOf(p)
						if r and (r.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude > Config.WalkSpeed + 3 then
							it.level -= dt * 0.45
							local liquid = it.model:FindFirstChild("Liquid")
							if liquid then liquid.Transparency = 1 - math.max(it.level, 0) end
							if it.level <= 0 then
								local data, opts, home = it.data, it.opts, it.home
								Kit.removeItem(it)
								opts = table.clone(opts) opts.data = data
								Kit.placeItem(m, "tea", home, opts)
								remote:FireClient(p, "say", "", "All over your socks. There's a fresh cup where you poured it.", 4)
							end
						end
					end
				end
			end
			for i = #items, 1, -1 do -- nothing that matters can be lost
				local it = items[i]
				if it.holder and (not it.holder.Parent or not it.model.Parent) or (not it.holder and it.model.PrimaryPart.Position.Y < it.home.Y - 60) then
					local h = it.holder and pockets[it.holder]
					if h then for s = 1, 2 do if h[s] == it then h[s] = nil end end end
					local model = I.build(it.kind)
					it.model:Destroy()
					it.model = model
					lay(it, it.home)
					if it.opts.onLost then it.opts.onLost(it) end
				end
			end
		end
	end)
end)
Kit.on("finish", function()
	for _, it in table.clone(items) do Kit.removeItem(it) end
	table.clear(pockets)
	for _, p in Players:GetPlayers() do for _, a in { "Pocket1", "Pocket2", "Holding", "TorchOn", "Carrying", "Puffs", "Charge", "Bangs", "Bag", "Slippers", "SugarUntil", "TorchClick" } do p:SetAttribute(a, nil) end end
end)
Kit.on("leave", function(player) if pockets[player] then drop(player, 1) drop(player, 2) pockets[player] = nil end end)
Kit.on("character", function(player) -- a new body: the things went with the old one
	local h = pockets[player]
	if not h then return end
	for s = 1, 2 do local it = h[s] if it then h[s] = nil it.model:Destroy() it.model = I.build(it.kind) lay(it, it.home) end end
	show(player)
end)
end
