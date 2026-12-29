-- BRAIN: how Grandma and the Regulars think, and her powers. GrandmaWalker does the moving.
-- What you should see: she notices you (head first), walks at you, gathers herself, runs, and if she loses you
-- she searches where she last saw or heard you. One clear thing at a time.
return function(Kit)
local Players, RunService, TweenService = game:GetService("Players"), game:GetService("RunService"), game:GetService("TweenService")
local Config, map, AREAS, rng, remote = Kit.Config, Kit.map, Kit.AREAS, Kit.rng, Kit.remote
local rootOf, areaAt, tell, playAt, pickFrom = Kit.rootOf, Kit.areaAt, Kit.tell, Kit.playAt, Kit.pickFrom
local W = require(script.Parent:WaitForChild("GrandmaWalker"))(Kit)
local B = Config.Brain
local UP = Vector3.yAxis
local FLOOR = { house = 60, attic = 77, cellar = 40, sub = 16, yard = 60 }
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

---------------------------------------------------------------- SEEING
local sight = RaycastParams.new()
sight.FilterType = Enum.RaycastFilterType.Exclude
local function canSee(m, from, to)
	if Kit.Place.wallBetween(from, to, 0.7) then return false end
	local ignore = {}
	if m and m.junk then table.insert(ignore, m.junk) end
	for _, p in Players:GetPlayers() do if p.Character then table.insert(ignore, p.Character) end end
	for _ = 1, 4 do -- look through glass and invisible things
		sight.FilterDescendantsInstances = ignore
		local hit = workspace:Raycast(from, to - from, sight)
		if not hit then return true end
		if hit.Instance.Transparency < 0.5 then return false end
		table.insert(ignore, hit.Instance)
	end
	return false
end

-- can she see (or hear running) this kid right now?
local function notices(m, g, player, info)
	local root = rootOf(player)
	if not root or info.escaped or (info.cupboard and not info.seen) then return nil end
	if info.cupboard then return nil end
	local pos = g.root.Position
	local d = root.Position - pos
	if math.abs(d.Y) > 14 then return nil end
	local dist = d.Magnitude
	local v = flat(root.AssemblyLinearVelocity).Magnitude
	local quiet = v < Config.CrouchSpeed + 1
	local sneaky = (info.role == "Mouse" and 0.65 or 1) * (quiet and 0.6 or 1) * (player:GetAttribute("TorchOn") and 1.2 or 1)
	local ahead = flat(d).Magnitude < 1 or g.root.CFrame.LookVector:Dot(flat(d).Unit) > (player == m.target and -0.3 or 0.3)
	local heard = v > Config.WalkSpeed + 3 and dist < m.rules.hear
	local eyes = pos + Vector3.new(0, g.height * 0.88 - g.foot, 0)
	if (dist < B.touch * sneaky or (ahead and dist < m.rules.see * sneaky) or heard)
		and (canSee(m, eyes, root.Position + Vector3.new(0, 1, 0)) or canSee(m, eyes, root.Position - Vector3.new(0, 0.6, 0))) then return dist end
	if heard and dist < m.rules.hear * 0.6 then return dist end
	return nil
end
function Kit.sawYou(m, player)
	local info = m.players[player]
	return info ~= nil and info.sawAt ~= nil and os.clock() - info.sawAt < 1.5
end
function Kit.noise(m, pos, loudness)
	local g = m.grandma
	if not g or m.mode == "idle" or m.mode == "stare" then return end
	local d = flat(pos - g.root.Position).Magnitude + math.abs(pos.Y - g.root.Position.Y) * 2
	local scale = m.modeName == "NORMAL" and 0.85 or m.modeName == "NIGHTMARE" and 1.25 or 1
	if d < loudness * scale and (not m.heard or loudness >= m.heard.loud or os.clock() > m.heard.till) then
		m.heard = { pos = pos, loud = loudness, till = os.clock() + 12 }
	end
end

---------------------------------------------------------------- PLACES
local function patrols(area)
	local list = {}
	for _, s in AREAS[area].Spots:GetChildren() do
		if s.Name:match("^Patrol%d+$") then table.insert(list, s.Position) end
	end
	return list
end
-- could any player see somebody standing here? (never vanish or appear in front of them)
local function inView(m, pos)
	for player in m.players do
		local root = rootOf(player)
		if root then
			local eye = root.Position + Vector3.new(0, 1.4, 0)
			local to = pos + Vector3.new(0, 2, 0) - eye
			local info = m.players[player]
			local look = info.look or root.CFrame.LookVector
			if to.Magnitude < 14 or (to.Magnitude < 110 and look:Dot(to.Unit) > 0.35 and not Kit.Place.wallBetween(eye, eye + to, 0.7)) then
				if not Kit.Place.wallBetween(eye, eye + to, 0.7) then return true end
			end
		end
	end
	return false
end
Kit.inView = inView
local function farSpot(m, from)
	local best, bestDist
	for _, p in patrols(areaAt(from)) do
		local d = (p - from).Magnitude
		if not bestDist or d > bestDist then best, bestDist = p, d end
	end
	return best or from
end
local function onFloor(pos) -- the floor under somebody
	local ignore = {}
	for _, p in Players:GetPlayers() do if p.Character then table.insert(ignore, p.Character) end end
	if Kit.match then table.insert(ignore, Kit.match.junk) end
	sight.FilterDescendantsInstances = ignore
	local hit = workspace:Raycast(pos, Vector3.new(0, -12, 0), sight)
	return hit and hit.Position or pos - Vector3.new(0, 2, 0)
end

---------------------------------------------------------------- WALKING SOMEBODY SOMEWHERE (story and lobby)
function Kit.walkTo(npc, pos, speed, lookAt)
	if npc.seat then npc.put(W.feet(npc), pos) end
	local started, limit = os.clock(), (pos - npc.root.Position).Magnitude / math.max(speed or 6, 1) * 2 + 8
	while npc.model.Parent and os.clock() - started < limit do
		W.go(npc, pos, speed or 6)
		task.wait(0.15)
		if flat(W.feet(npc) - pos).Magnitude < 1.2 and math.abs(W.feet(npc).Y - pos.Y) < 4 then
			if lookAt then W.face(npc, lookAt) else W.stop(npc) end
			return true
		end
		if W.failed(npc) then break end
	end
	W.stop(npc)
	return false
end
function Kit.stopWalking(npc) W.stop(npc) end
function Kit.faceNPC(npc, at) W.face(npc, at) end
-- the inhaler: she doubles over, coughing, and can't move or catch anybody
function Kit.stun(m, secs)
	local g = m.grandma
	if not g or not g.model.Parent then return end
	m.stunUntil = os.clock() + secs
	W.stop(g)
	g.model:SetAttribute("State", "stunned")
	g.model:SetAttribute("Stunned", true)
	g.model:SetAttribute("LookAt", nil)
	Kit.shakeAt(m, g.root.Position, 0.4, 30)
	task.spawn(function()
		while os.clock() < m.stunUntil and g.model.Parent do
			Kit.playAt(m, g.root.Position, Config.Sounds.static, 0.5, 50)
			g.gasp:Play()
			task.wait(1.4)
		end
		if g.model.Parent then
			g.model:SetAttribute("Stunned", nil)
			if m.grandma == g and m.mode ~= "idle" then
				Kit.tell(m, "say", g.isTrue and "The Thing" or "Grandma?", g.isTrue and "THAT. WAS. MINE." or "Oh, you little monkey. That's on prescription!", 3.5)
				m.anger += 0.5
			end
		end
	end)
end
function Kit.grandmaGo(m, pos, lookAt, speed)
	local g = m.grandma
	if not g then return false end
	m.scripted = true
	g.keys = true -- a story moment: she has her keys
	local ok = Kit.walkTo(g, pos, speed or m.rules.stroll, lookAt)
	if not ok and g.model.Parent then ok = Kit.walkTo(g, pos, speed or m.rules.stroll, lookAt) end
	if not ok and g.model.Parent then g.put(pos, lookAt) end
	g.keys = false
	m.scripted = false
	return ok
end

---------------------------------------------------------------- HER POWERS
local function aimAt(root, from, speed)
	return root.Position + flat(root.AssemblyLinearVelocity) * ((root.Position - from).Magnitude / speed) * 0.8
end
local function handOf(g)
	local hand = g.model:FindFirstChild("RightHand")
	return hand and hand.Position or g.root.Position + UP * 2
end
local function throwBall(m, g, player)
	g.busyUntil = os.clock() + 1.1
	g.once("throw", 3, 1.2, 1.1)
	remote:FireClient(player, "warn")
	task.wait(0.6)
	local root = rootOf(player)
	if not root or not g.model.Parent then return end
	local pos = handOf(g)
	local ball = Instance.new("Part")
	ball.Shape, ball.Size, ball.Color, ball.Material = Enum.PartType.Ball, Vector3.one * 1.5, Color3.fromRGB(214, 172, 80), Enum.Material.Metal
	ball.Anchored, ball.CanCollide, ball.CanQuery, ball.CanTouch = true, false, false, false
	ball.Position, ball.Parent = pos, m.junk
	local velocity = (aimAt(root, pos, 58) - pos).Unit * 58
	local t0 = os.clock()
	while os.clock() - t0 < 1.6 and m.running do
		local step = velocity * RunService.Heartbeat:Wait()
		if not canSee(m, pos, pos + step * 1.5) then break end
		pos += step
		ball.CFrame = CFrame.new(pos) * CFrame.Angles(os.clock() * 14, 0, 0)
		for p, info in m.players do
			local r = rootOf(p)
			if r and not info.cupboard and (r.Position - pos).Magnitude < 2.4 then
				p:SetAttribute("StaggeredUntil", workspace:GetServerTimeNow() + m.rules.stagger)
				remote:FireClient(p, "hit")
				t0 = 0
			end
		end
	end
	playAt(m, pos, Config.Sounds.gavel, 1.1, 80)
	ball:Destroy()
end
local function layYarn(m, floor, life)
	local web = Instance.new("Model")
	web.Name = "YarnSnare"
	for i = 0, 6 do
		local strand = Instance.new("Part")
		strand.Anchored, strand.CanCollide, strand.CanQuery, strand.CanTouch = true, false, false, false
		strand.Size, strand.Color, strand.Material = Vector3.new(0.12, 0.12, 6), Color3.fromRGB(205, 40, 80), Enum.Material.Fabric
		strand.CFrame = CFrame.new(floor + Vector3.new(0, 0.1, 0)) * CFrame.Angles(0, i / 7 * math.pi, 0) * CFrame.new(rng:NextNumber(-0.7, 0.7), 0, 0)
		strand.Parent = web
	end
	web.Parent = m.junk
	local ends = os.clock() + life
	task.wait(0.4)
	while os.clock() < ends and m.running do
		task.wait(0.1)
		for p, info in m.players do
			local r = rootOf(p)
			if r and not info.cupboard and flat(r.Position - floor).Magnitude < 2.8 and math.abs(r.Position.Y - floor.Y) < 4 and not Kit.Place.wallBetween(floor + UP, r.Position, 0.3) then
				p:SetAttribute("SnaredUntil", workspace:GetServerTimeNow() + 2.6)
				remote:FireClient(p, "snared")
				m.alert = r.Position
				ends = 0
			end
		end
	end
	web:Destroy()
end
local function yarnSnare(m, g, player)
	g.busyUntil = os.clock() + 0.9
	g.once("throw", 3.2, 1.2, 0.9)
	task.wait(0.45)
	local root = rootOf(player)
	if not root or not g.model.Parent then return end
	local floor = onFloor(aimAt(root, g.root.Position, 28))
	local ball = Instance.new("Part")
	ball.Shape, ball.Size, ball.Color, ball.Material = Enum.PartType.Ball, Vector3.one * 1.2, Color3.fromRGB(205, 40, 80), Enum.Material.Fabric
	ball.Anchored, ball.CanCollide, ball.CanQuery = true, false, false
	ball.Position, ball.Parent = handOf(g), m.junk
	TweenService:Create(ball, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = floor }):Play()
	task.wait(0.5)
	ball:Destroy()
	playAt(m, floor, Config.Sounds.boards, 0.9, 50)
	layYarn(m, floor, 13)
end

-- sweet old lady to... not that. She flickers between the two
local function transform(m)
	local sweet = m.grandma
	W.stop(sweet)
	local feet, look = W.feet(sweet), sweet.root.CFrame.LookVector
	sweet.busyUntil = os.clock() + 9
	local thing = Kit.newGrandma(m.junk, m.clues, true)
	local ahead = feet + look * 10
	local away = feet - Vector3.new(0, 300, 0)
	thing.put(away)
	sweet.once("transform", 1.5, 0.4)
	task.wait(1.2)
	for i = 1, 6 do
		local show = i % 2 == 1
		thing.put(show and feet + Vector3.new(rng:NextNumber(-0.4, 0.4), 0, rng:NextNumber(-0.4, 0.4)) or away, show and ahead or nil)
		sweet.put(show and away or feet, not show and ahead or nil)
		if show then thing.once("transform", 2, 0.5 + i * 0.4) playAt(m, feet, Config.Sounds.static, 1, 80) end
		task.wait(0.42 - i * 0.03)
	end
	sweet.model:Destroy()
	thing.put(feet, ahead)
	thing.roar:Play()
	m.grandma = thing
	return thing
end

-- she's got you: she turns, reaches down and roars
function Kit.grabScene(m, player)
	local g, root = m.grandma, rootOf(player)
	if not g or not g.model.Parent or not root then return end
	g.busyUntil = os.clock() + 3
	g.model:SetAttribute("State", "catch")
	g.model:SetAttribute("LookAt", player.UserId)
	W.face(g, root.Position)
	g.once(g.isTrue and "thingReach" or "granReach", 1.4)
	g.roar:Play()
	remote:FireClient(player, "jumpscare", g.model)
end

---------------------------------------------------------------- GRANDMA'S MIND
-- modes: idle, stare, stroll (sweet, harmless unless your number is called), chase (true form)
local function grandmaBrain(m)
	local current
	local state, since = "wander", os.clock()
	local known, goal, lookUntil, patrol
	local nextTap, nextPower, lastSeen, calmUntil, nextCheck = 0, os.clock() + 14, os.clock(), 0, 0
	local function set(g, s)
		if state ~= s then state, since = s, os.clock() end
		g.model:SetAttribute("State", s)
	end
	local function watch(g, player, pos)
		g.model:SetAttribute("LookAt", player and player.UserId or nil)
		g.model:SetAttribute("LookAtPos", not player and pos or nil)
	end
	local function choosePatrol(g, pos, away)
		local here = areaAt(pos)
		local choices = patrols(here)
		if here == "house" and m.open.yard then for _, p in patrols("yard") do table.insert(choices, p) end end
		local someone
		for p, info in m.players do local r = rootOf(p) if r and not info.escaped then someone = r.Position if rng:NextNumber() < 0.5 then break end end end
		for i = #choices, 1, -1 do if flat(choices[i] - pos).Magnitude < 14 then table.remove(choices, i) end end
		if #choices == 0 then return nil end
		if not someone then return choices[rng:NextInteger(1, #choices)] end
		-- nobody here for a while: take the stairs
		if not away and areaAt(someone) ~= here and os.clock() - lastSeen > (m.mode == "chase" and 8 or 30) then
			local there = patrols(areaAt(someone))
			if #there > 0 then lastSeen = os.clock() return there[rng:NextInteger(1, #there)] end
		end
		table.sort(choices, function(a, b)
			local da, db = (a - someone).Magnitude, (b - someone).Magnitude
			if away then return da > db end
			return da < db
		end)
		return choices[rng:NextInteger(1, math.min(5, #choices))]
	end
	-- she saw you get in: she walks up to it and listens. Hold your nerve
	local function openCloset(g, player, info)
		local spot = info.cupboard
		local stand = spot:GetAttribute("Stand") or (spot:GetPivot().Position + spot:GetPivot().LookVector * 3.6)
		set(g, "stalk")
		watch(g, nil, spot:GetPivot().Position)
		Kit.walkTo(g, onFloor(stand + UP), m.rules.chase, spot:GetPivot().Position)
		if info.cupboard ~= spot or not m.players[player] or not g.model.Parent then return end
		set(g, "peek")
		g.once("granPeek", 1)
		local safe = true
		if Kit.checkCloset then safe = Kit.checkCloset(m, player, B.closetSeconds[m.modeName] or 7) end
		if not g.model.Parent or not m.players[player] then return end
		if safe then
			info.seen, info.sawAt = false, nil
			calmUntil = os.clock() + m.rules.breather
			patrol = choosePatrol(g, g.root.Position, true)
			set(g, "leave")
			if m.called == player then m.calledUntil = os.clock() end
		else
			Kit.leaveCupboard(player, info)
			Kit.caught(m, player)
		end
		known, goal = nil, nil
	end

	while m.running do
		task.wait(0.08)
		local g, now = m.grandma, os.clock()
		for player, info in m.players do -- nobody can hold their breath forever
			if info.cupboard and info.hideUntil and now > info.hideUntil and not info.checking then
				Kit.leaveCupboard(player, info)
				remote:FireClient(player, "say", "", "You had to come up for air!", 2.5)
				local r = rootOf(player)
				if r then Kit.noise(m, r.Position, 40) end
			end
		end
		if not g or not g.model.Parent then continue end
		if g ~= current then current, known, goal, patrol, state = g, nil, nil, nil, "wander" end
		if m.scripted then continue end
		if m.mode == "idle" then watch(g) set(g, "idle") W.stop(g) continue end
		if now < m.pauseUntil or now < g.busyUntil then W.stop(g) continue end
		if now < (m.stunUntil or 0) then W.stop(g) continue end
		local pos = g.root.Position
		local feet = W.feet(g)

		if m.mode == "stare" then
			local best, bd
			for player in m.players do local r = rootOf(player) if r then local d = (r.Position - pos).Magnitude if not bd or d < bd then best, bd = player, d end end end
			set(g, "stare")
			watch(g, best)
			if best then W.face(g, rootOf(best).Position) end
			continue
		end

		-- who is she after, and can she see them?
		local hunting = m.mode == "chase"
		local c = m.called
		if not hunting and c then
			if not m.players[c] or now > (m.calledUntil or 0) then
				if m.players[c] then
					remote:FireClient(c, "safe")
					remote:FireClient(c, "say", "", "She's lost interest. For now.", 3)
				end
				m.called, c, m.target, known = nil, nil, nil, nil
				tell(m, "hunting", nil)
			else
				hunting = true
				if m.calledAt then known, m.calledAt = m.calledAt, nil end
			end
		end
		local target, dist
		for player, info in m.players do
			if not hunting or (m.mode ~= "chase" and player ~= c) then continue end
			local d = notices(m, g, player, info)
			if d then
				info.sawAt = now
				if player == m.target then d *= 0.6 end -- she sticks with who she's after
				if not dist or d < dist then target, dist = player, d end
			end
		end
		local r = target and rootOf(target)

		-- somebody she watched get into a hiding place
		if hunting and not r then
			for player, info in m.players do
				if info.cupboard and info.seen and not info.checking then info.checking = true openCloset(g, player, info) info.checking = false break end
			end
			if not g.model.Parent then continue end
		end

		local speed, chase = 0, m.rules.chase + m.anger * 0.4
		if m.alert then Kit.noise(m, m.alert, 90) m.alert = nil end

		if r then
			dist = (r.Position - pos).Magnitude
			if m.target ~= target then
				-- noticed! Head first, a sharp breath, then she comes
				m.target = target
				tell(m, "hunting", target)
				if now - lastSeen > 3 then
					set(g, "notice")
					watch(g, target)
					g.once("granNotice", 1, nil, 0.8)
					g.gasp:Play()
					g.busyUntil = now + B.notice
					W.face(g, r.Position)
					lastSeen = now
					continue
				end
				set(g, "stalk")
			end
			lastSeen, known, calmUntil = now, onFloor(r.Position), 0
			watch(g, target)
			goal = known
			-- walk at you... gather herself... RUN
			if state == "run" then
				speed = m.rules.rush
				if now - since > B.runFor then set(g, "stalk") end
			elseif state == "gasp" then
				speed = 0
				if now - since > B.gasp then set(g, "run") g.roar:Play() end
			else
				if state ~= "stalk" then set(g, "stalk") end
				speed = chase * (m.mode == "chase" and 1 or 0.86)
				if m.mode == "chase" and now - since > B.stalkFor and dist > 10 then set(g, "gasp") g.gasp:Play() end
			end
			local info = m.players[target]
			if now > (info.safeUntil or 0) then
				if not info.talking and dist < (g.isTrue and 5.4 or 4.6) and math.abs(r.Position.Y - (feet.Y + 2)) < 5 and canSee(m, pos, r.Position) and not Kit.Place.wallBetween(pos, r.Position, 0.3) then
					W.stop(g)
					Kit.caught(m, target)
					continue
				end
				if m.mode == "chase" and now > nextPower and dist > 14 and dist < 46 and canSee(m, pos + UP * 2, r.Position) then
					nextPower = now + m.rules.ability + rng:NextNumber(0, 5)
					task.spawn(rng:NextNumber() < 0.55 and throwBall or yarnSnare, m, g, target)
					continue
				end
			elseif dist < 7 then speed = 0 end
		else
			if m.target and now - lastSeen > 2 then m.target = nil tell(m, "hunting", nil) end
			if m.heard and hunting and now < m.heard.till and m.heard.loud > 0 then
				known, goal = onFloor(m.heard.pos + UP), nil
				m.heard = nil
				if state ~= "search" then calmUntil = 0 end
			end
			if state == "run" or state == "stalk" or state == "gasp" then set(g, "search") lookUntil = nil end
			-- the finale: she comes to you, wherever you are
			if m.eager and not known and now > calmUntil then
				for p, info in m.players do local pr = rootOf(p) if pr and not info.escaped and p ~= m.holder then known = onFloor(pr.Position) end end
			end
			if known and hunting then
				goal = known
				watch(g, nil, known + UP * 2)
				if state ~= "search" then set(g, "search") lookUntil = nil end
				speed = lookUntil and 0 or chase
				if not lookUntil and (flat(known - feet).Magnitude < 3.5 and math.abs(known.Y - feet.Y) < 5 or W.failed(g)) then
					lookUntil = now + B.search
					g.once(g.isTrue and "thingSearch" or "granLook", 1)
				end
				if lookUntil then
					speed = 0
					-- look one way, then the other
					local a = math.floor((lookUntil - now) / 1.3) * 2.2
					local at = known + Vector3.new(math.cos(a) * 8, 2, math.sin(a) * 8)
					watch(g, nil, at)
					W.face(g, at)
					if now > lookUntil then known, lookUntil, goal = nil, nil, nil calmUntil = now + m.rules.breather * (m.eager and 0.4 or 1) patrol = nil set(g, "leave") end
					continue
				end
			else
				-- pottering about
				lookUntil = nil
				if patrol and (flat(patrol - feet).Magnitude < 3 or W.failed(g)) then patrol, nextCheck = nil, now + rng:NextNumber(1.5, 3.5) end
				if now < nextCheck then
					set(g, "potter")
					watch(g)
					W.stop(g)
					continue
				end
				patrol = patrol or choosePatrol(g, pos, now < calmUntil)
				goal = patrol
				watch(g)
				set(g, now < calmUntil and "leave" or "wander")
				speed = m.rules.stroll * (m.mode == "chase" and 1 or 0.85)
				if not goal then W.stop(g) continue end
			end
		end

		g.model:SetAttribute("Hunting", target ~= nil)
		if speed <= 0 then
			if goal then W.face(g, goal) else W.stop(g) end
		elseif goal then
			W.go(g, goal, speed)
			if W.fails(g) >= 6 then -- properly walled in: she turns up somewhere sensible
				-- properly walled in: she only turns up somewhere else if nobody can see either end
				local there = farSpot(m, pos)
				W.stop(g)
				if not inView(m, pos) and not inView(m, there) then g.put(there) end
				W.reset(g)
				known, patrol = nil, nil
			end
		end
		if speed > 0 and now > nextTap then
			nextTap = now + math.clamp(7 / speed, 0.32, 1.1)
			g.tap.TimePosition = 0
			g.tap:Play()
		end
	end
end

---------------------------------------------------------------- THE REGULARS (only move when nobody is looking)
local function isWatched(m, pos)
	for player, info in m.players do
		local root = rootOf(player)
		if root and not info.cupboard then
			local eye = root.Position + Vector3.new(0, 1.2, 0)
			local to = pos - eye
			local look = info.look or root.CFrame.LookVector
			if to.Magnitude < 75 and look:Dot(to.Unit) > 0.5 and canSee(m, eye, pos) then return true end
		end
	end
	return false
end
local function regularsBrain(m)
	while m.running do
		task.wait(0.12)
		local now = os.clock()
		for _, r in m.regulars do
			if not r.model.Parent then continue end
			local pos = r.root.Position
			if not m.regularsHunt or now < (r.coolUntil or 0) or now < m.pauseUntil or isWatched(m, pos) then
				W.stop(r)
				continue
			end
			local target, dist
			for p, info in m.players do
				local root = rootOf(p)
				if root and not info.cupboard and areaAt(root.Position) == areaAt(pos) then
					local d = (root.Position - pos).Magnitude
					if not dist or d < dist then target, dist = p, d end
				end
			end
			if not target then W.stop(r) continue end
			local root = rootOf(target)
			if dist < 4 then
				-- a cold hand on your shoulder: slowed, and Grandma hears it
				r.coolUntil = now + m.rules.grab
				local info = m.players[target]
				if now > (info.grabSafe or 0) then
					info.grabSafe = now + m.rules.grab / 2
					Kit.noise(m, root.Position, 120)
					target:SetAttribute("GrabbedUntil", workspace:GetServerTimeNow() + 3)
					remote:FireClient(target, "grabbed")
				end
				W.stop(r)
				local there = farSpot(m, pos)
				if not inView(m, there) then r.put(there, root.Position) end
				continue
			end
			W.go(r, onFloor(root.Position), 9)
		end
	end
end
local function spawnRegulars(m, area, n)
	local all = patrols(area)
	for i, p in pickFrom(all, n) do
		local r = Kit.newNPC("V" .. string.format("%02d", rng:NextInteger(1, 28)), m.junk)
		r.put(p, all[#all] + Vector3.xAxis)
		r.play("regularStill", 0.3)
		table.insert(m.regulars, r)
	end
end

Kit.canSee, Kit.layYarn, Kit.transform, Kit.spawnRegulars, Kit.farSpot = canSee, layYarn, transform, spawnRegulars, farSpot
Kit.on("match", function(m)
	task.spawn(grandmaBrain, m)
	task.spawn(regularsBrain, m)
end)
end
