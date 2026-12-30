-- BRAIN: how Grandma and the Regulars think, and her powers. GrandmaWalker does the moving.
-- What you should see: she notices you (head first) and comes for you, and she doesn't stop. She heads for where you're GOING,
-- and she remembers you for a couple of seconds after you've gone round the corner. If you haven't seen her yet she creeps up
-- on you instead. Lose her and she carries on the way you were running, then looks in the likely places nearby.
-- Pottering about, she has errands: she goes from room to room, and it's never the one she's just been in.
-- THE THING has broken her glasses. She can't see a thing. She LISTENS (see "BLIND").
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
	if not root or info.escaped or info.cupboard then return nil end
	local pos = g.root.Position
	local d = root.Position - pos
	if math.abs(d.Y) > 14 then return nil end
	local dist = d.Magnitude
	local eyes = pos + Vector3.new(0, g.height * 0.88 - g.foot, 0)
	if player == m.target and os.clock() - (info.sawAt or 0) < 4 then -- she's after you already: a table won't hide you, only a wall
		if dist < m.rules.see * 1.3 and (not Kit.Place.wallBetween(eyes, root.Position + UP, 0.5) or not Kit.Place.wallBetween(eyes, root.Position - UP * 0.6, 0.5)) then return dist end
	end
	local v = flat(root.AssemblyLinearVelocity).Magnitude
	local quiet = v < Config.CrouchSpeed + 1
	local sneaky = (info.role == "Mouse" and 0.65 or 1) * (quiet and 0.6 or 1) * (player:GetAttribute("TorchOn") and 1.2 or 1) * (info.soft or 1)
	local ahead = flat(d).Magnitude < 1 or g.root.CFrame.LookVector:Dot(flat(d).Unit) > 0.3
	local heard = v > Config.WalkSpeed + 3 and dist < m.rules.hear * (info.soft or 1)
	if (dist < B.touch * sneaky or (ahead and dist < m.rules.see * sneaky) or heard)
		and (canSee(m, eyes, root.Position + UP) or canSee(m, eyes, root.Position - UP * 0.6)) then return dist end
	if heard and dist < m.rules.hear * 0.6 then return dist end
	return nil
end
function Kit.sawYou(m, player) -- (or heard you)
	local info = m.players[player]
	return info ~= nil and info.sawAt ~= nil and os.clock() - info.sawAt < (m.blind and 3 or 1.8)
end
-- something made a noise. loudness = how many studs away you'd hear it. who = whose fault it was (their noise meter jumps)
function Kit.noise(m, pos, loudness, who)
	local g = m.grandma
	if who and who.Parent then remote:FireClient(who, "noise", math.clamp(loudness / 70, 0.15, 1)) end
	if not g or m.mode == "idle" or m.mode == "stare" then return end
	if m.blind then table.insert(m.sounds, { pos, loudness, who }) return end
	local d = flat(pos - g.root.Position).Magnitude + math.abs(pos.Y - g.root.Position.Y) * 2
	local scale = m.rules.ears or 1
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
	while npc.model.Parent and not npc.aboard and os.clock() - started < limit do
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
	g.slowUntil = os.clock() + 0.9 -- (she throws it on the run)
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
	g.slowUntil = os.clock() + 0.8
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

-- is this kid (or any of them) looking at that spot?
local function watchedBy(m, player, pos)
	local info, root = m.players[player], rootOf(player)
	if not info or not root or info.cupboard then return false end
	local eye = root.Position + Vector3.new(0, 1.2, 0)
	local to = pos - eye
	local look = info.look or root.CFrame.LookVector
	return to.Magnitude < 75 and look:Dot(to.Unit) > 0.5 and canSee(m, eye, pos)
end
local function isWatched(m, pos)
	for player in m.players do if watchedBy(m, player, pos) then return true end end
	return false
end
local function nearest(m, pos)
	local best, bestDist
	for player, info in m.players do
		local r = rootOf(player)
		local d = r and not info.escaped and (r.Position - pos).Magnitude
		if d and (not bestDist or d < bestDist) then best, bestDist = player, d end
	end
	return best, bestDist or math.huge
end
-- she's lost you. Where might you have gone? The way you were running first, then the nearest hiding places and corners
local function hunches(m, from, heading)
	local all, picked = {}, {}
	local dir = heading and heading.Magnitude > 2 and heading.Unit
	local function add(p, closet)
		local d = flat(p - from)
		if math.abs(p.Y - from.Y) > 7 or d.Magnitude < 7 or d.Magnitude > 46 then return end
		local ahead = dir and dir:Dot(d.Unit) or 0
		table.insert(all, { p = p, closet = closet, score = d.Magnitude * (1 - ahead * 0.65) - (closet and 7 or 0) + rng:NextNumber(0, 9) })
	end
	local area = areaAt(from)
	for _, p in patrols(area) do add(p) end
	local spots = AREAS[area] and AREAS[area]:FindFirstChild("HidingSpots")
	for _, c in spots and spots:GetChildren() or {} do
		local stand = c:GetAttribute("Stand")
		if stand then add(stand, c) end
	end
	table.sort(all, function(a, b) return a.score < b.score end)
	for _, a in all do
		local apart = true
		for _, b in picked do if (a.p - b.p).Magnitude < 9 then apart = false end end
		if apart then table.insert(picked, a) end
		if #picked >= 6 then break end
	end
	return picked
end
local BARKS = {
	day = { "Mind your step, poppet.", "Have you eaten? You look thin.", "Ooh, haven't you grown!", "Don't run, dear. You'll wear the floor out.", "Lovely to see little faces." },
	odd = { "I've kept a chair for you.", "What lovely little teeth.", "You smell just like your number.", "Stay where I can see you, dear.", "Not long now, my loves." },
	night = { "Cooee! Where are my little ones?", "I can hear you breathing, dear.", "Bedtime was HOURS ago, my loves.", "Somebody's out of bed...", "Don't make Grandma come and find you.", "I've warmed some milk. It's going cold." },
	thing = { "Little feet. Little feet. Little feet.", "Who's hiding from their supper?", "COME OUT. COME OUT.", "I can hear your little heart.", "One of you is very close." },
	blind = { "WHERE. ARE. YOU.", "I can't see you. I can't SEE you.", "I hear you swallowing.", "Shhh. Shhh. Let me listen.", "Tick. Tick. Tick. Is that your heart?" },
}
local FOUND = { "THERE you are!", "Found you, dear!", "Come to Grandma!" }

---------------------------------------------------------------- GRANDMA'S MIND
-- modes: idle, stare, stroll (sweet, harmless unless your number is called), chase
local function grandmaBrain(m)
	local current
	local state, since = "wander", os.clock()
	local known, goal, patrol, heading, plan -- where she last saw you, where she's off to, her errand, the way you were running, where she'll look next
	local lookUntil, nosy, potterAt
	local lastSeen, calmUntil, potterUntil, runUntil, nosyAt, reaches, nextReach = -99, 0, 0, 0, 0, 0, 0
	local nextTap, nextPower, nextListen, listenUntil, nextBark = 0, os.clock() + 14, os.clock() + 12, 0, os.clock() + 25
	local visited, greeted, ignore = {}, {}, {}
	local ear = { state = "prowl", since = 0, anger = 0, last = -99, nextHark = 0, harkFor = 0.6, nextSniff = 0, hint = 0, climbAt = os.clock() + 12 }
	m.sounds = {}
	local function set(g, s)
		if state ~= s then state, since = s, os.clock() end
		if g.model:GetAttribute("State") ~= s then g.model:SetAttribute("State", s) end
	end
	local function watch(g, player, pos)
		g.model:SetAttribute("LookAt", player and player.UserId or nil)
		g.model:SetAttribute("LookAtPos", not player and pos or nil)
	end
	local function bark(g, pos, list, who, far)
		local words = list[rng:NextInteger(1, #list)]
		for player, info in m.players do
			local r = rootOf(player)
			if r and not info.talking and (not who or player == who) and (r.Position - pos).Magnitude < (far or 60) then remote:FireClient(player, "say", g.isTrue and "The Thing" or map:GetAttribute("Night") and "Grandma?" or "Grandma", words, 3) end
		end
	end
	-- HER ERRANDS: which room next? Somewhere she hasn't been for a while, near where the kids are (or as far from them as she can get)
	local function errand(g, feet, away)
		local kids = {}
		for p, info in m.players do local r = rootOf(p) if r and not info.escaped then table.insert(kids, r.Position) end end
		local near = #kids > 0 and kids[rng:NextInteger(1, #kids)] or nil
		local here, night = Kit.roomAt(feet), map:GetAttribute("Night") or m.mode == "chase"
		local list = {}
		local function consider(key, at)
			local score = math.min(120, os.clock() - (visited[key] or -60)) * 0.45 + rng:NextNumber(0, 24)
			score -= ((at - feet).Magnitude + math.abs(at.Y - feet.Y) * 2) * 0.28
			if near then
				local d = (at - near).Magnitude + math.abs(at.Y - near.Y) * 2
				score += away and math.min(d, 90) * 0.5 or -math.min(d, 130) * 0.42
			end
			table.insert(list, { key = key, at = at, score = score })
		end
		for key, spots in W.Nav.rooms do
			local room = Kit.Place.ROOMS[key]
			if key ~= here and #spots > 0 and (room.area == "house" or night) then consider(key, spots[rng:NextInteger(1, #spots)]) end
		end
		if #list == 0 or m.open.yard then
			for i, at in patrols(#list == 0 and areaAt(feet) or "yard") do if flat(at - feet).Magnitude > 14 then consider("spot" .. i, at) end end
		end
		table.sort(list, function(a, b) return a.score > b.score end)
		for i = 1, math.min(#list, 8) do
			if W.Nav.reach(feet, list[i].at, g.keys) then visited[list[i].key] = os.clock() return list[i].at end
		end
		return list[1] and list[1].at
	end
	-- she saw you get in: she walks up to it and listens. Hold your nerve
	local function openCloset(g, player, info)
		local spot = info.cupboard
		local stand = spot:GetAttribute("Stand") or (spot:GetPivot().Position + spot:GetPivot().LookVector * 3.6)
		set(g, "stalk")
		watch(g, nil, spot:GetPivot().Position)
		Kit.walkTo(g, onFloor(stand + UP), m.rules.chase * 0.9, spot:GetPivot().Position)
		if info.cupboard ~= spot or not m.players[player] or not g.model.Parent then return end
		set(g, "peek")
		g.once("granPeek", 1)
		local safe = true
		if Kit.checkCloset then safe = Kit.checkCloset(m, player, B.closetSeconds[m.modeName] or 7) end
		if not g.model.Parent or not m.players[player] then return end
		if safe then
			info.seen, info.sawAt = false, nil
			calmUntil = os.clock() + m.rules.breather
			patrol = errand(g, W.feet(g), true)
			set(g, "leave")
			ear.state, ear.since, ear.anger = "leave", os.clock(), 0
			if m.called == player then m.calledUntil = os.clock() end
		else
			Kit.leaveCupboard(player, info)
			Kit.caught(m, player)
		end
		known, goal = nil, nil
	end
	-- right beside where you're hiding? She might just look inside
	local function sniff(g)
		for player, info in m.players do
			if info.cupboard and not info.seen and not info.checking and (m.mode == "chase" or player == m.called) and os.clock() > (info.sniffAt or 0) then
				local d = info.cupboard:GetPivot().Position - g.root.Position
				if flat(d).Magnitude < B.sniffReach and math.abs(d.Y) < 7 then
					info.sniffAt = os.clock() + 25
					if rng:NextNumber() < (B.sniff[m.modeName] or 0.4) then info.seen = true return end
				end
			end
		end
	end
	-- somebody she watched (or heard) get into a hiding place
	local function closets(g)
		for player, info in m.players do
			if info.cupboard and info.seen and not info.checking then
				info.checking = true
				openCloset(g, player, info)
				info.checking = false
				return true
			end
		end
		return false
	end
	-- you're somewhere she doesn't fit (under the stage, behind the bar). An arm comes in after you
	local function reachIn(g, player, now)
		nextReach, reaches = now + 3.4, reaches + 1
		set(g, "peek")
		W.face(g, rootOf(player).Position)
		g.once(g.isTrue and "thingReach" or "granReach", 1.3)
		g.gasp:Play()
		g.busyUntil = now + 1.2
		remote:FireClient(player, "reach", g.root.Position)
		task.delay(0.65, function()
			local r, info = rootOf(player), m.players[player]
			if r and info and g.model.Parent and m.running and os.clock() > (info.safeUntil or 0) and (r.Position - g.root.Position).Magnitude < 7.6 and not Kit.Place.wallBetween(g.root.Position, r.Position, 0.3) then Kit.caught(m, player) end
		end)
		if reaches >= 3 then reaches, ignore[player], calmUntil, patrol, m.target = 0, now + 12, now + 9, nil, nil tell(m, "hunting", nil) end
	end
	local function step(g, speed, now)
		if now < (g.slowUntil or 0) then speed *= 0.6 end
		g.model:SetAttribute("Hunting", (m.target ~= nil and m.mode ~= "idle") or ear.state == "run")
		if speed <= 0 then
			if goal then W.face(g, goal) else W.stop(g) end
		elseif goal then
			W.go(g, goal, speed)
			if W.fails(g) >= 5 then -- properly walled in: she turns up somewhere sensible, if nobody can see either end
				local pos = g.root.Position
				local there = farSpot(m, pos)
				W.stop(g)
				if not inView(m, pos) and not inView(m, there) then g.put(there) end
				W.reset(g)
				known, patrol, ear.at = nil, nil, nil
			end
		end
		if speed > 0 and not g.isTrue and now > nextTap and state ~= "creep" then
			nextTap = now + math.clamp(7 / speed, 0.32, 1.1)
			g.tap.TimePosition = 0
			g.tap:Play()
		end
	end

	------------------------------------------------------------ BLIND
	-- She's all ears. Creeping about makes almost no noise, walking does, and running might as well be shouting. Every noise
	-- makes her crosser. Cross enough and she charges at it. Stand still and hold your breath, and she can be a foot away.
	-- states: prowl, hark (she's heard something), creep (going to see), run (she knows), sniff (you're here SOMEWHERE), leave
	local function roofOver(feet)
		local hit = workspace:Raycast(feet + UP * 3, UP * 20, Kit.Place.shell())
		local h = hit and hit.Position.Y - feet.Y
		return h and h > 8.6 and h < 19 and h or nil
	end
	local function drop(g, now) -- off the ceiling
		if not g.model:GetAttribute("Ceil") then return end
		g.model:SetAttribute("Ceil", nil)
		ear.climbAt = now + rng:NextNumber(16, 34)
		g.busyUntil = now + 0.55
		task.delay(0.34, function() if g.model.Parent then playAt(m, g.root.Position, Config.Sounds.gavel, 1.3, 90) Kit.shakeAt(m, g.root.Position, 0.6, 34) end end)
	end
	local function blind(g, now, dt, pos, feet)
		local rules, up = m.rules, g.model:GetAttribute("Ceil")
		local sharp = (rules.ears or 1) * ((ear.state == "hark" or ear.state == "sniff") and 1.25 or 1)
		if m.alert then table.insert(m.sounds, { m.alert, 240 }) m.alert = nil end
		-- what can she hear?
		local best
		local function hears(at, who, gain) if not best or gain > best.gain then best = { at = at, who = who, gain = gain } end end
		for player, info in m.players do
			info.loud = 0
			local r = rootOf(player)
			if not r or info.escaped or info.cupboard or now < (info.safeUntil or 0) then continue end
			local v = flat(r.AssemblyLinearVelocity).Magnitude
			local loud = v < 0.8 and (rules.heartbeat or 0) or v < Config.CrouchSpeed + 0.8 and 4.5 or v > Config.WalkSpeed + 3 and 54 or 22
			loud *= (info.soft or 1) * (info.role == "Mouse" and 0.7 or 1)
			if info.debuffs and info.debuffs.Wheeze then loud = math.max(loud, 9) end
			info.loud = v < 0.8 and 0 or loud
			if loud > 0 then
				local d = (r.Position - pos).Magnitude * (Kit.Place.wallBetween(pos + UP, r.Position + UP, 0.5) and 1.4 or 1) + math.abs(r.Position.Y - pos.Y)
				if d < loud * sharp then
					hears(r.Position, player, dt * (loud > 40 and 125 or loud > 8 and 48 or 12) * (1.4 - d / (loud * sharp)))
					info.sawAt = now
				end
			end
		end
		for _, n in m.sounds do
			if (n[1] - pos).Magnitude < n[2] * sharp * 1.1 then
				hears(n[1], n[3], n[2] >= 55 and 64 or n[2] >= 25 and 36 or 16)
				if n[3] and m.players[n[3]] then m.players[n[3]].sawAt = now end
			end
		end
		table.clear(m.sounds)
		if best then
			ear.anger = math.min(135, ear.anger + best.gain)
			ear.at, ear.who, ear.last = onFloor(best.at + UP), best.who, now
		elseif now - ear.last > 0.7 then ear.anger = math.max(0, ear.anger - dt * (ear.state == "run" and 8 or 12)) end
		local shown = math.floor(ear.anger / 5 + 0.5) / 20
		if shown ~= ear.shown then ear.shown = shown g.model:SetAttribute("Anger", shown) end
		if m.eager and now > ear.hint and (ear.state == "prowl" or ear.state == "leave") then -- the finale: she works out roughly where you are
			ear.hint = now + 11 / (rules.ears or 1)
			for p, info in m.players do
				local r = rootOf(p)
				if r and not info.escaped and p ~= m.holder then ear.at, ear.last = onFloor(r.Position + Vector3.new(rng:NextNumber(-7, 7), 1, rng:NextNumber(-7, 7))), now best = best or { gain = 5 } end
			end
		end
		local function go(s)
			ear.state, ear.since = s, now
			set(g, s)
			if s == "run" then
				if now > (m.gongUntil or 0) then m.heard = (m.heard or 0) + 1 end -- (you weren't quiet as mice, then)
				m.target = ear.who
				tell(m, "hunting", ear.who)
				g.roar.TimePosition = 0
				g.roar:Play()
			elseif s == "leave" or s == "prowl" or s == "sniff" then if m.target then m.target = nil tell(m, "hunting", nil) end end
		end
		local s, age, speed = ear.state, now - ear.since, 0
		if state ~= s then set(g, s) end
		if closets(g) then return end

		-- she bumps into somebody
		if not up then
			for player, info in m.players do
				local r = rootOf(player)
				if not r or info.escaped or info.cupboard or info.talking or now < (info.safeUntil or 0) then continue end
				local d = flat(r.Position - pos).Magnitude
				if d < 5.2 and math.abs(r.Position.Y - feet.Y - 2) < 5 and not Kit.Place.wallBetween(pos, r.Position, 0.3) then
					if (info.loud or 0) > 5 or (info.loud or 0) > 0 and d < 3.4 or s == "run" and d < 4.4 then
						W.stop(g)
						Kit.caught(m, player)
						ear.anger, ear.at = 0, nil
						go("leave")
						patrol = nil
						return
					elseif s ~= "sniff" and now > ear.nextSniff then -- something's there. She stops, with her face in yours
						ear.nextSniff, ear.at, ear.who = now + 9, onFloor(r.Position), player
						go("sniff")
						remote:FireClient(player, "sniffed", g.root.Position)
						return
					end
				end
			end
		end
		-- along the ceiling, when there is one
		if up and (not roofOver(feet) or ((s == "creep" or s == "run") and ear.at and flat(ear.at - feet).Magnitude < 24) or s == "sniff" or s == "leave" and age > 8 and now > ear.climbAt) then
			drop(g, now)
			W.stop(g)
			return
		elseif not up and s == "prowl" and now > ear.climbAt and age > 2 then
			ear.climbAt = now + 5
			if roofOver(feet) and rng:NextNumber() < 0.6 then g.model:SetAttribute("Ceil", true) ear.climbAt = now + rng:NextNumber(14, 26) g.busyUntil = now + 0.7 return end
		end

		goal = nil
		if s == "prowl" or s == "leave" then
			if best and (s == "prowl" or age > 1.5 or best.gain > 20) then
				ear.harkFor = ear.anger > 90 and 0.25 or 0.6
				go("hark")
				g.gasp:Play()
				watch(g, nil, ear.at and ear.at + UP * 2)
				W.stop(g)
				return
			end
			if patrol and (flat(patrol - feet).Magnitude < 3.2 or W.failed(g)) then patrol = nil end
			patrol = patrol or errand(g, feet, s == "leave")
			goal, speed = patrol, rules.stroll * (s == "leave" and 1.5 or 1.25)
			watch(g)
			if s == "leave" and age > rules.breather * 0.7 then go("prowl") end
			if now > ear.nextHark then
				ear.nextHark, ear.harkFor = now + rng:NextNumber(7, 13), rng:NextNumber(1.2, 2.1)
				go("hark")
				if now > (m.quietAt or 0) and rng:NextNumber() < 0.45 then bark(g, pos, BARKS.blind) end
			end
		elseif s == "hark" then
			W.stop(g)
			if ear.at and now - ear.last < 3 then watch(g, nil, ear.at + UP * 2) W.face(g, ear.at) end
			if age > ear.harkFor or ear.anger > 95 then go(ear.anger > 90 and "run" or ear.at and now - ear.last < 3.5 and "creep" or "prowl") end
			return
		elseif s == "creep" then
			goal, speed = ear.at, rules.chase * 0.95
			watch(g, nil, ear.at and ear.at + UP * 2)
			if ear.anger > 90 then go("run")
			elseif not goal or flat(goal - feet).Magnitude < 3.4 or W.failed(g) then go("sniff") end
		elseif s == "run" then
			goal, speed = ear.at, rules.rush * 1.06 + m.anger * 0.3
			local r = best and best.who and m.players[best.who] and rootOf(best.who)
			if r then -- she can hear which way you're going
				local v = flat(r.AssemblyLinearVelocity)
				local cut_ = ear.at + v * math.clamp((r.Position - pos).Magnitude / 30, 0, 0.9)
				if not Kit.Place.wallBetween(ear.at + UP * 2, cut_ + UP * 2, 0.8) then goal = cut_ end
			end
			watch(g, nil, ear.at and ear.at + UP * 2)
			if not goal or (flat(ear.at - feet).Magnitude < 3.4 or W.failed(g)) and now - ear.last > 0.45 or now - ear.last > 5 then go("sniff") end
			if now > nextPower and best and best.who and r and (r.Position - pos).Magnitude > 16 and canSee(m, pos + UP * 2, r.Position) then
				nextPower = now + rules.ability + rng:NextNumber(0, 5)
				task.spawn(rng:NextNumber() < 0.5 and throwBall or yarnSnare, m, g, best.who)
			end
		elseif s == "sniff" then
			if age < 0.15 then g.once("thingSearch", 1) sniff(g) end
			if best and age > 0.3 then
				if ear.anger > 55 or best.gain > 20 then ear.anger = math.max(ear.anger, 91) go("run") return end
			end
			-- she can smell you
			local who, far
			for player, info in m.players do
				local r = rootOf(player)
				if r and not info.escaped and not info.cupboard and math.abs(r.Position.Y - feet.Y - 2) < 5 then
					local d = flat(r.Position - pos).Magnitude
					if (not far or d < far) and not Kit.Place.wallBetween(pos + UP, r.Position, 0.3) then who, far = player, d end
				end
			end
			if who and far < 11 * (rules.ears or 1) then
				local r = rootOf(who)
				watch(g, who)
				if far > 4.6 then goal, speed = onFloor(r.Position), 3.4 else W.face(g, r.Position) end
				if now > (ear.nextBreath or 0) then ear.nextBreath = now + 1.1 remote:FireClient(who, "sniffed", g.root.Position) end
			else
				local a = math.floor(age / 0.9) * 2.4
				local at = feet + Vector3.new(math.cos(a) * 8, 2, math.sin(a) * 8)
				watch(g, nil, at)
				W.face(g, at)
			end
			if age > (rules.sniffFor or 4) then
				ear.anger, patrol = 0, errand(g, feet, true)
				ear.nextSniff = now + 6
				go("leave")
			end
			if not goal then g.model:SetAttribute("Hunting", false) return end
		end
		step(g, speed, now)
	end

	------------------------------------------------------------ EVERY MOMENT
	while m.running do
		local dt = task.wait(0.08)
		local g, now = m.grandma, os.clock()
		for player, info in m.players do -- nobody can hold their breath forever
			if info.cupboard and info.hideUntil and now > info.hideUntil and not info.checking then
				Kit.leaveCupboard(player, info)
				remote:FireClient(player, "say", "", "You had to come up for air!", 2.5)
				local r = rootOf(player)
				if r then Kit.noise(m, r.Position, 40, player) end
			end
		end
		if not g or not g.model.Parent then continue end
		if g ~= current then current, known, goal, patrol, state, plan, nosy, lookUntil = g, nil, nil, nil, "", nil, nil, nil set(g, "wander") end
		if m.scripted then continue end
		if m.mode == "idle" then watch(g) set(g, "idle") W.stop(g) continue end
		if now < m.pauseUntil or now < g.busyUntil or now < (m.stunUntil or 0) then W.stop(g) continue end
		local pos, feet = g.root.Position, W.feet(g)
		if m.mode == "stare" then
			local best = nearest(m, pos)
			set(g, "stare")
			watch(g, best)
			if best then W.face(g, rootOf(best).Position) end
			continue
		end
		if m.blind and g.isTrue then blind(g, now, math.min(dt, 0.25), pos, feet) continue end

		-- who is she after, and can she see them?
		local rules = m.rules
		local hunting, c = m.mode == "chase", m.called
		if not hunting and c then
			if not m.players[c] or now > (m.calledUntil or 0) then
				if m.players[c] then
					remote:FireClient(c, "safe")
					remote:FireClient(c, "say", "", "She's lost interest. For now.", 3)
				end
				m.called, c, m.target, known, plan = nil, nil, nil, nil, nil
				tell(m, "hunting", nil)
			else
				hunting = true
				if m.calledAt then known, m.calledAt, plan, heading, lookUntil, calmUntil = m.calledAt, nil, nil, nil, nil, 0 end
			end
		end
		local target, dist
		for player, info in m.players do
			if not hunting or (m.mode ~= "chase" and player ~= c) or now < (ignore[player] or 0) then continue end
			local d = notices(m, g, player, info)
			if d then info.sawAt = now
			elseif player == m.target and now - (info.sawAt or 0) < B.memory and not info.cupboard and not info.escaped and rootOf(player) then
				d = (rootOf(player).Position - pos).Magnitude -- just round the corner: she knows where you went
			end
			if d then
				if player == m.target then d *= 0.6 end -- she sticks with who she's after
				if not dist or d < dist then target, dist = player, d end
			end
		end
		local r = target and rootOf(target)
		if hunting and not r then
			if closets(g) then continue end
			if not g.model.Parent then continue end
		end
		local jog = rules.chase * (m.mode == "chase" and 1 or B.hunt) + m.anger * 0.4
		local rush = rules.rush * (m.mode == "chase" and 1 or 0.92) + m.anger * 0.3
		local runFor, jogFor = m.mode == "chase" and B.runFor or B.huntRun, m.mode == "chase" and B.stalkFor or B.huntStalk
		if m.alert then Kit.noise(m, m.alert, 90) m.alert = nil end
		local speed = 0

		if r then
			local at, info = r.Position, m.players[target]
			dist = (at - pos).Magnitude
			local v = flat(r.AssemblyLinearVelocity)
			if m.target ~= target then
				m.target, reaches = target, 0
				if m.mode == "chase" and dist > 20 and rng:NextNumber() < B.creep and not watchedBy(m, target, pos) then set(g, "creep") -- you haven't seen her. She doesn't say a word
				else
					tell(m, "hunting", target)
					if now - lastSeen > 5 then -- noticed! Head first, a sharp breath, then she comes
						lastSeen, known = now, onFloor(at)
						set(g, "notice")
						watch(g, target)
						g.once("granNotice", 1, nil, 0.8)
						g.gasp:Play()
						g.busyUntil = now + B.notice * (m.mode == "chase" and 1 or 0.6) * (dist < 14 and 0.6 or 1)
						runUntil = g.busyUntil + runFor
						W.face(g, at)
						continue
					end
					set(g, "run")
					runUntil = now + runFor
				end
			end
			lastSeen, known, calmUntil, plan, lookUntil = now, onFloor(at), 0, nil, nil
			if v.Magnitude > 3 then heading = v end
			watch(g, target)
			goal = known
			if v.Magnitude > 7 and dist > 9 and state ~= "creep" then -- head for where you're going, not where you are
				local cut_ = known + v * math.clamp(dist / 26, 0, 1)
				if not Kit.Place.wallBetween(known + UP * 2, cut_ + UP * 2, 0.8) then goal = cut_ end
			end
			local function off() -- here she comes
				set(g, "run")
				runUntil = now + runFor
				g.gasp:Play()
				if g.isTrue then g.roar:Play() elseif rng:NextNumber() < 0.6 then remote:FireClient(target, "say", "Grandma?", FOUND[rng:NextInteger(1, 3)], 2) end
			end
			if state == "creep" then
				speed = jog * 0.7
				if dist < 11 or now - since > 9 or watchedBy(m, target, pos) then tell(m, "hunting", target) off() end
			elseif state == "run" or state == "notice" then
				if state == "notice" then off() end
				speed = rush
				if now > runUntil then set(g, "stalk") end
			else
				if state ~= "stalk" then set(g, "stalk") end
				speed = jog -- getting her breath back. She doesn't stop
				if now - since > jogFor then off() end
			end
			if now > (info.safeUntil or 0) then
				if not info.talking and dist < (g.isTrue and 5.4 or 4.7) and math.abs(at.Y - (feet.Y + 2)) < 5 and not Kit.Place.wallBetween(pos, at, 0.3) then
					W.stop(g)
					Kit.caught(m, target)
					continue
				end
				if W.partial(g) and W.speed(g) < 1 and dist < 12 and now > nextReach then reachIn(g, target, now) continue end
				if m.mode == "chase" and now > nextPower and dist > 18 and dist < 46 and canSee(m, pos + UP * 2, at) then
					nextPower = now + rules.ability + rng:NextNumber(0, 5)
					task.spawn(rng:NextNumber() < 0.55 and throwBall or yarnSnare, m, g, target)
				end
			elseif dist < 10 then speed = 0 end -- (you've only just got away: a moment's grace)
		else
			if m.target and now - lastSeen > B.memory then m.target = nil tell(m, "hunting", nil) end
			if m.heard and hunting and now < m.heard.till then
				known, goal, plan, lookUntil = onFloor(m.heard.pos + UP), nil, nil, nil
				m.heard = nil
				if state ~= "search" then calmUntil = 0 end
			end
			if state == "run" or state == "stalk" or state == "creep" or state == "notice" then -- lost you! She carries on the way you were going
				set(g, "search")
				lookUntil, plan = nil, nil
				if known and heading and heading.Magnitude > 3 then
					local on = W.Nav.spot(known + heading.Unit * 13, 3)
					if on and math.abs(on.Y - known.Y) < 3 and not Kit.Place.wallBetween(known + UP * 2, on + UP * 2, 0.5) then known = on end
				end
			end
			if m.eager and not known and now > calmUntil then -- the finale: she comes to you, wherever you are
				for p, info in m.players do local pr = rootOf(p) if pr and not info.escaped and p ~= m.holder then known = onFloor(pr.Position) end end
			end
			if known and hunting then
				goal = known
				watch(g, nil, known + UP * 2)
				if state ~= "search" then set(g, "search") lookUntil = nil end
				speed = lookUntil and 0 or now - lastSeen < 5 and rush * 0.92 or jog * (plan and 1 or 1.1)
				if not lookUntil and (flat(known - feet).Magnitude < 3.5 and math.abs(known.Y - feet.Y) < 5 or W.failed(g)) then
					lookUntil = now + (plan and rng:NextNumber(1, 1.6) or 1.7)
					if plan and plan.closet and plan.closet.Parent then -- she looks in this one
						watch(g, nil, plan.closet:GetPivot().Position)
						g.once("granPeek", 1)
						playAt(m, known, Config.Sounds.creak, 0.35, 40)
					else g.once(g.isTrue and "thingSearch" or "granLook", 1) end
					sniff(g)
				end
				if lookUntil then
					local at
					if plan and plan.closet and plan.closet.Parent then at = plan.closet:GetPivot().Position
					else -- look one way, then the other
						local a = math.floor((lookUntil - now) / 0.8) * 2.2 + (heading and math.atan2(heading.Z, heading.X) or 0)
						at = known + Vector3.new(math.cos(a) * 8, 2, math.sin(a) * 8)
					end
					watch(g, nil, at)
					W.face(g, at)
					if now > lookUntil then
						if not plan then plan = hunches(m, known, heading) plan.left = B.hunches[m.modeName] or 3 end
						local try = plan.left > 0 and table.remove(plan, 1)
						if try then -- on to the next idea
							plan.left -= 1
							plan.closet = try.closet
							known, lookUntil, goal = onFloor(try.p + UP), nil, nil
							W.reset(g)
						elseif c and m.mode ~= "chase" and rootOf(c) then -- your number's still up: she works her way towards you
							local there = rootOf(c).Position
							local near = patrols(areaAt(there))
							table.sort(near, function(a, b) return (a - there).Magnitude < (b - there).Magnitude end)
							known, lookUntil, goal, plan, heading = near[rng:NextInteger(1, math.min(3, #near))] or onFloor(there), nil, nil, nil, nil
							W.reset(g)
						else
							known, lookUntil, goal, plan = nil, nil, nil, nil
							calmUntil = now + rules.breather * (m.eager and 0.4 or 1)
							patrol = nil
							set(g, "leave")
						end
					end
					continue
				end
			else
				-- pottering about
				lookUntil, plan = nil, nil
				local night = map:GetAttribute("Night")
				if m.heard and not hunting then -- what was that? She comes to see
					if m.heard.loud >= 26 and now > nosyAt and now > calmUntil and night then
						nosyAt, potterUntil, listenUntil = now + 24, 0, 0
						patrol = onFloor(m.heard.pos + UP)
						nosy = patrol
						W.reset(g)
					end
					m.heard = nil
				end
				local who, far = nearest(m, pos)
				if patrol and (flat(patrol - feet).Magnitude < 3 or W.failed(g)) then
					potterUntil = now + (nosy and rng:NextNumber(2.6, 4) or rng:NextNumber(2, 5))
					potterAt = feet + Vector3.new(rng:NextNumber(-8, 8), 2, rng:NextNumber(-8, 8))
					if nosy and who and far < 30 and now > (m.quietAt or 0) then remote:FireClient(who, "say", "Grandma?", ({ "What was that, dear?", "Something fell. Was it you?", "Careful, my love. I heard that." })[rng:NextInteger(1, 3)], 3) end
					patrol, nosy = nil, nil
					g.once(g.isTrue and "thingSearch" or "granLook", 1)
				end
				if now < potterUntil then
					set(g, "potter")
					if who and far < 16 and (map:GetAttribute("Weird") or 0) > 0.4 then watch(g, who) W.face(g, rootOf(who).Position) else watch(g, nil, potterAt) W.face(g, potterAt) end
					continue
				end
				-- now and then she stops dead, and her head comes round to where you are. Even through a wall
				if now > nextListen then
					nextListen = now + rng:NextNumber(12, 24)
					if who and far < 48 and not nosy and (map:GetAttribute("Weird") or 0) > 0.3 then
						listenUntil = now + rng:NextNumber(1.3, 2.5)
						if night then g.gasp:Play() end
					end
				end
				if now < listenUntil and who then
					set(g, "listen")
					watch(g, who)
					W.stop(g)
					continue
				end
				if now > nextBark and night and now > (m.quietAt or 0) then
					nextBark = now + rng:NextNumber(32, 58)
					bark(g, pos, g.isTrue and BARKS.thing or BARKS.night)
				end
				patrol = patrol or errand(g, feet, now < calmUntil)
				goal = patrol
				-- she's passing: a look, and a few words, but she's got things to do
				if who and far < 13 and not night then
					watch(g, who)
					if now > (greeted[who] or 0) and now > (m.quietAt or 0) and canSee(m, pos + UP * 2, rootOf(who).Position) then greeted[who] = now + 55 bark(g, pos, (map:GetAttribute("Weird") or 0) > 0.3 and BARKS.odd or BARKS.day, who) end
				else watch(g) end
				set(g, now < calmUntil and "leave" or "wander")
				speed = rules.stroll * (m.mode == "chase" and 1 or 0.85) * (nosy and 1.5 or 1)
				if not goal then W.stop(g) continue end
			end
		end
		step(g, speed, now)
	end
end

---------------------------------------------------------------- THE REGULARS (only move when nobody is looking)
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

Kit.canSee, Kit.layYarn, Kit.transform, Kit.spawnRegulars, Kit.farSpot, Kit.watchedBy, Kit.onFloor = canSee, layYarn, transform, spawnRegulars, farSpot, watchedBy, onFloor
Kit.on("match", function(m)
	task.spawn(grandmaBrain, m)
	task.spawn(regularsBrain, m)
end)
end
