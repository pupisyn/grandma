-- SCARES that the whole team sees or hears at the same time, and the director that times them
return function(Kit)
	local Config, Place, map, rng = Kit.Config, Kit.Place, Kit.map, Kit.rng
	local remote = Kit.newRemote("RemoteEvent", "GrandmaFright")
	Kit.frightRemote = remote
	local S = Config.Sounds
	local quietUntil = 0

	local function somebody(m)
		local list = {}
		for player in m.players do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root then table.insert(list, { player = player, root = root }) end
		end
		if #list > 0 then return list[rng:NextInteger(1, #list)] end
		return nil
	end
	local function toAll(m, kind, words) for player in m.players do remote:FireClient(player, kind, words) end end
	local function near(pos, dist)
		local a = rng:NextNumber(0, math.pi * 2)
		return pos + Vector3.new(math.cos(a) * dist, 0, math.sin(a) * dist)
	end

	-- each one gets (m, who) and returns false if it can't happen here
	local frights = {
		lightsOut = function(m, who)
			local key = Place.roomAt(who.root.Position)
			if not key or map:GetAttribute("Dark_" .. Place.ROOMS[key].area) then return false end
			toAll(m, "dip")
			Kit.setRoomLights(key, false)
			Kit.playAt(m, who.root.Position, S.zap, 0.7, 60)
			task.delay(rng:NextNumber(2.5, 4), function()
				if not map:GetAttribute("Dark_" .. Place.ROOMS[key].area) then Kit.setRoomLights(key, true) end
			end)
			return true
		end,
		knocking = function(m, who)
			local from = near(who.root.Position, 18)
			task.spawn(function()
				Kit.playAt(m, from, ({ S.knock, S.knock2, S.knock3 })[rng:NextInteger(1, 3)], 0.7, 60) -- (a real knock. Once)
			end)
			return true
		end,
		stepsAbove = function(m, who)
			local from = near(who.root.Position, 14) + Vector3.new(0, 14, 0)
			local step = (who.root.Position - from) * Vector3.new(1, 0, 1) / 4
			task.spawn(function()
				for i = 0, 7 do
					Kit.playAt(m, from + step * i, S.floorCreak, 0.9, 50)
					task.wait(0.6)
				end
			end)
			return true
		end,
		doorOpens = function(m, who)
			local id = Kit.doorNear and Kit.doorNear(who.root.Position, 30)
			local door = id and map.Doors:FindFirstChild(id)
			if not door or door:GetAttribute("Locked") then return false end
			Kit.openDoor(id)
			task.delay(2.2, function() if not m.over and Kit.closeDoor then Kit.closeDoor(id, true) end end)
			return true
		end,
		whisper = function(_, who)
			local lines = { "I can see you, %s.", "Eyes down, %s.", "%s. That's a lovely number.", "Come and sit with me, %s." }
			remote:FireClient(who.player, "whisper", string.format(lines[rng:NextInteger(1, #lines)], who.player.DisplayName))
			return true
		end,
		giggle = function(m, who)
			local from = near(who.root.Position, 16)
			Kit.playAt(m, from, S.squeal, 0.5, 50)
			Kit.playAt(m, from, S.chair, 0.7, 50)
			return true
		end,
		musicBox = function(m, who)
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
			p.Size, p.Position, p.Parent = Vector3.one, near(who.root.Position, 20), m.junk
			Kit.sound3D(p, Config.Music.musicbox.id, 0.8, 55):Play()
			task.delay(9, function() p:Destroy() end)
			return true
		end,
	}

	-- these only happen in the small hours, in the empty house
	local function ghostPart(m, size, pos, colour, material)
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Size, p.Position = true, false, false, false, size, pos
		p.Color, p.Material, p.Parent = colour, material or Enum.Material.SmoothPlastic, m.junk
		return p
	end
	local function floorAt(pos)
		local hit = workspace:Raycast(pos + Vector3.new(0, 1, 0), Vector3.new(0, -12, 0), Place.shell())
		return hit and hit.Position or pos - Vector3.new(0, 2.4, 0)
	end
	local function ahead(who, far) -- in front of them, but not through a wall
		local from, dir = who.root.Position, who.root.CFrame.LookVector
		local hit = workspace:Raycast(from, dir * far, Place.shell())
		return from + dir * (hit and math.max(0, (hit.Position - from).Magnitude - 1.5) or far)
	end
	local night = { doorSlam = true, rollingBall = true, phone = true, footprints = true, teacup = true, button = true }
	frights.doorSlam = function(m, who)
		local id = Kit.doorNear and Kit.doorNear(who.root.Position, 26)
		local door = id and map.Doors:FindFirstChild(id)
		if not door or door:GetAttribute("Locked") then return false end
		Kit.openDoor(id)
		task.delay(1.4, function()
			if m.over then return end
			Kit.closeDoor(id, true)
			Kit.shakeAt(m, who.root.Position, 0.6, 20)
		end)
		return true
	end
	frights.rollingBall = function(m, who) -- a bingo ball rolls up to your feet and stops
		local from, to = floorAt(ahead(who, 16)), floorAt(who.root.Position + who.root.CFrame.LookVector * 2.5)
		if (from - to).Magnitude < 7 then return false end
		local ball = ghostPart(m, Vector3.one * 0.9, from + Vector3.new(0, 0.45, 0), Color3.fromRGB(230, 70, 70))
		ball.Shape = Enum.PartType.Ball
		Kit.playAt(m, from, S.floorCreak, 0.8, 40)
		game:GetService("TweenService"):Create(ball, TweenInfo.new(2.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = to + Vector3.new(0, 0.45, 0), Orientation = Vector3.new(900, 0, 0) }):Play()
		task.delay(3.4, function() remote:FireClient(who.player, "whisper", "Thirty-one...") end)
		task.delay(6, function() ball:Destroy() end)
		return true
	end
	frights.footprints = function(m, who) -- little wet slipper prints walk up behind you
		local back = -who.root.CFrame.LookVector
		local start = floorAt(who.root.Position + back * 12)
		if Place.wallBetween(who.root.Position, start + Vector3.new(0, 2, 0), 0.5) then return false end
		task.spawn(function()
			for i = 0, 8 do
				local at = start - back * i * 1.1 + back:Cross(Vector3.yAxis) * (i % 2 == 0 and 0.5 or -0.5)
				local p = ghostPart(m, Vector3.new(0.55, 0.04, 1.1), at + Vector3.new(0, 0.04, 0), Color3.fromRGB(30, 40, 46))
				p.CFrame = CFrame.lookAlong(p.Position, -back)
				p.Reflectance = 0.25
				Kit.playAt(m, at, S.floorCreak, 0.7, 30)
				task.delay(12, function() p:Destroy() end)
				task.wait(0.42)
			end
		end)
		return true
	end
	frights.teacup = function(m, who) -- something smashes just in front of you
		local at = floorAt(ahead(who, 8))
		local cup = ghostPart(m, Vector3.new(0.5, 0.5, 0.5), at + Vector3.new(0, 5, 0), Color3.fromRGB(236, 232, 220))
		game:GetService("TweenService"):Create(cup, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = at + Vector3.new(0, 0.25, 0), Orientation = Vector3.new(160, 40, 0) }):Play()
		task.delay(0.46, function()
			cup:Destroy()
			Kit.playAt(m, at, S.crunch, 1.6, 60)
			Kit.shakeAt(m, at, 0.5, 18)
			for _ = 1, 9 do
				local bit = ghostPart(m, Vector3.new(rng:NextNumber(0.1, 0.3), 0.05, rng:NextNumber(0.1, 0.3)), at + Vector3.new(rng:NextNumber(-1.2, 1.2), 0.05, rng:NextNumber(-1.2, 1.2)), Color3.fromRGB(236, 232, 220))
				bit.Orientation = Vector3.new(0, rng:NextNumber(0, 360), 0)
				task.delay(15, function() bit:Destroy() end)
			end
		end)
		return true
	end
	frights.button = function(m, who) -- buttons patter down from the ceiling
		local over = who.root.Position + who.root.CFrame.LookVector * 3
		if Place.wallBetween(who.root.Position, over, 0.2) then return false end
		local floor = floorAt(over)
		task.spawn(function()
			for i = 1, 14 do
				local at = floor + Vector3.new(rng:NextNumber(-1.5, 1.5), 0.06, rng:NextNumber(-1.5, 1.5))
				local b = ghostPart(m, Vector3.new(0.1, 0.4, 0.4), at + Vector3.new(0, 6, 0), Color3.fromHSV(rng:NextNumber(), 0.6, 0.7))
				b.Shape, b.Orientation = Enum.PartType.Cylinder, Vector3.new(0, 0, 90)
				game:GetService("TweenService"):Create(b, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Position = at }):Play()
				if i % 3 == 0 then Kit.playAt(m, at, S.tap, 0.7, 30) end
				task.delay(10, function() b:Destroy() end)
				task.wait(0.09)
			end
		end)
		return true
	end

	---------------------------------------------------------------- HER, WHERE SHE SHOULDN'T BE
	-- There's one spare Grandma per match, kept under the ground. She's put somewhere for a moment, and then she's gone.
	-- What happens on your screen when you see her is in Client.GrandmaFrights.
	local V, UP, FLAT = Vector3.new, Vector3.yAxis, Vector3.new(1, 0, 1)
	local function spare(m)
		local g = m.spare
		if not g or not g.model.Parent then
			g = Kit.newGrandma(m.junk, m.clues or { glasses = "red", brooch = "red" })
			g.model.Name = "Spare"
			g.model:SetAttribute("Kind", "Spare")
			g.model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- always on your computer, so she's never late
			g.solid(false)
			m.spare = g
			g.put(Place.ORIGIN - V(0, 320, 0))
		end
		return g
	end
	local function hide(m)
		local g = m.spare
		if not g or not g.model.Parent then return end
		m.spareBusy = nil
		g.model:SetAttribute("LookAt", nil)
		g.neck(0, 0)
		g.put(Place.ORIGIN - V(0, 320, 0))
	end
	-- is it a good moment? Not if the real one's about, or you're busy, or it's only just happened
	local function free(m, who)
		local info = m.players[who.player]
		if not info or info.cupboard or info.talking or who.player:GetAttribute("Seated") or m.spareBusy or m.scripted then return false end
		if Kit.benchOf and Kit.benchOf(who.player) then return false end
		local g = m.grandma
		if g and g.model.Parent then
			if (g.root.Position - who.root.Position).Magnitude < 38 or Kit.watchedBy(m, who.player, g.root.Position + V(0, 2, 0)) then return false end
		end
		return true
	end
	local function lookOf(m, who)
		local l = (m.players[who.player].look or who.root.CFrame.LookVector) * FLAT
		return l.Magnitude > 0.1 and l.Unit or who.root.CFrame.LookVector
	end
	-- room for somebody to stand there? (no furniture, same floor as you, no wall between)
	local solid = OverlapParams.new()
	solid.FilterType = Enum.RaycastFilterType.Exclude
	local function room(m, who, at)
		local floor = floorAt(at)
		local mine = floorAt(who.root.Position)
		if math.abs(floor.Y - mine.Y) > 1.2 or Place.wallBetween(who.root.Position + V(0, 1, 0), floor + V(0, 3, 0), 0) then return nil end
		local skip = { m.junk }
		for player in m.players do if player.Character then table.insert(skip, player.Character) end end
		solid.FilterDescendantsInstances = skip
		for _, p in workspace:GetPartBoundsInBox(CFrame.new(floor + V(0, 3.8, 0)), V(1.7, 5.6, 1.7), solid) do if p.CanCollide and p.Transparency < 1 then return nil end end
		return floor
	end
	local function done(m, secs) -- and she's gone
		local g = m.spareBusy
		task.delay(secs, function() if m.spareBusy == g then hide(m) end end)
	end

	---------------------------------------------------------------- SHE ONLY LOOKS
	-- find a corner you can see (a door frame, the end of a wall) with room behind it for her. She stands there out of sight,
	-- and leans out just far enough to watch you (the leaning is drawn on each screen: GrandmaFrights)
	local everything = RaycastParams.new() -- (walls, and anything else you could hide behind)
	everything.FilterType, everything.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
	local function nobody(m)
		local skip = { m.junk }
		for player in m.players do if player.Character then table.insert(skip, player.Character) end end
		everything.FilterDescendantsInstances = skip
		return skip
	end
	local function corner(m, who, from, to, params)
		local look, mine = lookOf(m, who), floorAt(who.root.Position)
		local eye = V(who.root.Position.X, mine.Y + 5.4, who.root.Position.Z)
		local function far(a)
			local dir = CFrame.Angles(0, math.rad(a), 0):VectorToWorldSpace(look)
			local hit = workspace:Raycast(eye, dir * 64, params)
			return hit and hit.Distance or 64, dir
		end
		local found, last = {}, nil
		for a = -62, 62, 2 do
			local d = far(a)
			if last and math.abs(d - last) > 4.5 then
				-- the nearer one's the wall. Which side of it is the gap? (turning left as a goes up)
				local nearA, farA = d > last and a - 2 or a, d > last and a or a - 2
				for _ = 1, 5 do -- exactly where does the wall stop?
					local mid = (nearA + farA) / 2
					if math.abs(far(mid) - math.min(d, last)) < 2 then nearA = mid else farA = mid end
				end
				local near, dir = far(nearA)
				local more = d > last and -1 or 1 -- it has to be wide enough to hide all of her
				local wide = math.deg(2.7 / math.max(near, 1))
				if near > from and near < to and far(nearA + more * wide * 0.5) < near + 2.5 and far(nearA + more * wide) < near + 3.5 then
					local left = UP:Cross(dir)
					local out = d > last and left or -left
					local edge = eye + dir * near
					local side = d > last and 1 or -1 -- (she's facing you: your left is her right)
					for _, try in { { 1.5, 1.55 }, { 2.2, 1.7 }, { 1.3, 1.2 } } do
						local spot = floorAt(edge + dir * try[1] - out * try[2])
						local head = spot + out * 2.4 + V(0, 5.7, 0)
						if math.abs(spot.Y - mine.Y) < 1 and not Kit.canSee(m, eye, spot + V(0, 4.6, 0)) and Kit.canSee(m, eye, head) then
							local skip = { m.junk }
							for player in m.players do if player.Character then table.insert(skip, player.Character) end end
							solid.FilterDescendantsInstances = skip
							local clear = true
							for _, p in workspace:GetPartBoundsInBox(CFrame.lookAlong(spot + V(0, 3.8, 0), dir), V(1.7, 5.4, 1.2), solid) do if p.CanCollide and p.Transparency < 1 then clear = false break end end
							if clear then table.insert(found, { spot = spot, edge = edge, out = out, side = side, dir = dir, far = near }) break end
						end
					end
				end
			end
			last = d
		end
		return #found > 0 and found[rng:NextInteger(1, #found)] or nil
	end
	-- or behind something low: a table, a counter, the back of a settee. Up she comes, as far as her glasses
	local function low(m, who)
		local look, mine = lookOf(m, who), floorAt(who.root.Position)
		local skip = nobody(m)
		local eye, found = mine + V(0, 3.4, 0), {}
		for a = -48, 48, 8 do
			local dir = CFrame.Angles(0, math.rad(a), 0):VectorToWorldSpace(look)
			local hit = workspace:Raycast(mine + V(0, 2, 0), dir * 34, everything)
			if not hit or hit.Distance < 8 or Place.shell() and workspace:Raycast(mine + V(0, 2, 0), dir * (hit.Distance + 3), Place.shell()) then continue end
			local back = workspace:Raycast(hit.Position + dir * 7, -dir * 7, everything)
			if not back then continue end
			local top = workspace:Raycast((hit.Position + back.Position) / 2 + V(0, 5, 0), V(0, -8, 0), everything)
			local high = top and top.Position.Y - mine.Y or 0
			if high < 2.5 or high > 4.7 then continue end
			local spot = floorAt(back.Position + dir * 1.25)
			if math.abs(spot.Y - mine.Y) > 0.8 or not Kit.canSee(m, eye, spot + V(0, high + 0.7, 0)) or Kit.canSee(m, eye, spot + V(0, high - 0.9, 0)) then continue end
			solid.FilterDescendantsInstances = skip
			local clear = true
			for _, p in workspace:GetPartBoundsInBox(CFrame.new(spot + V(0, 3.4, 0)), V(1.2, 4, 1.2), solid) do if p.CanCollide and p.Transparency < 1 then clear = false break end end
			if clear then table.insert(found, { spot = spot, high = high }) end
		end
		return #found > 0 and found[rng:NextInteger(1, #found)] or nil
	end
	local function peek(m, who, from, to)
		nobody(m)
		local under = to > 30 and rng:NextNumber() < 0.4 and low(m, who)
		local c = not under and (corner(m, who, from, to, Place.shell()) or corner(m, who, from, to, everything))
		if not c and not under and to > 30 then under = low(m, who) end
		if under then
			local g = spare(m)
			m.spareBusy = g
			g.put(under.spot, V(who.root.Position.X, under.spot.Y, who.root.Position.Z))
			g.model:SetAttribute("LookAt", who.player.UserId)
			for player in m.players do remote:FireClient(player, "over", g.model, under.high, who.player.UserId) end
			done(m, 13)
			return true
		end
		if not c then return false end
		local g = spare(m)
		m.spareBusy = g
		g.put(c.spot, V(who.root.Position.X, c.spot.Y, who.root.Position.Z))
		g.model:SetAttribute("LookAt", who.player.UserId)
		for player in m.players do remote:FireClient(player, "peek", g.model, c.edge, c.out, c.side, who.player.UserId, c.dir) end
		done(m, 13)
		return true
	end
	frights.peek = function(m, who) return free(m, who) and peek(m, who, 9, 40) end
	frights.peekAgain = frights.peek
	-- standing at the far end, in the dark. Not doing anything. Look at her for too long and she isn't there
	frights.still = function(m, who)
		if not free(m, who) then return false end
		local look, spot = lookOf(m, who), nil
		for _, far in { 44, 36, 29, 23 } do
			for _, turn in { 0, 9, -9, 18, -18, 28, -28 } do
				spot = spot or room(m, who, who.root.Position + CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look) * far)
				if spot and not Kit.canSee(m, who.root.Position + V(0, 1.3, 0), spot + V(0, 5, 0)) then spot = nil end
			end
		end
		if not spot then return false end
		local g = spare(m)
		m.spareBusy = g
		local away = rng:NextNumber() < 0.4 -- (sometimes with her back to you)
		g.put(spot, away and spot * 2 - who.root.Position or who.root.Position)
		g.neck(0.1, away and 0 or 14)
		g.model:SetAttribute("LookAt", not away and who.player.UserId or nil)
		remote:FireClient(who.player, "still", g.model)
		done(m, 12)
		return true
	end
	-- somebody runs across the end of the corridor: a gap you can see, with somewhere to go out of sight on both sides of it
	local function gap(m, who)
		local eye, look = who.root.Position + V(0, 1.3, 0), lookOf(m, who)
		local mine = floorAt(who.root.Position)
		for _, turn in { 0, 10, -10, 20, -20, 30, -30 } do
			local dir = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look)
			local hit = workspace:Raycast(eye, dir * 64, Place.shell())
			for d = 12, (hit and hit.Distance or 64) - 1.5, 3 do
				local at = floorAt(eye + dir * d)
				if math.abs(at.Y - mine.Y) > 1.2 then break end
				local side, ends = dir:Cross(UP), {}
				for _, s in { 1, -1 } do
					for x = 3, 17, 1.4 do
						local p = at + side * s * x
						if Place.wallBetween(at + V(0, 2.5, 0), p + V(0, 2.5, 0) + side * s * 1.4, 0) then break end
						if Place.wallBetween(eye, p + V(0, 5.6, 0), 0.4) and Place.wallBetween(eye, p + V(0, 1.6, 0), 0.4) then ends[s] = p break end
					end
				end
				if ends[1] and ends[-1] then
					local ray = RaycastParams.new()
					ray.FilterDescendantsInstances, ray.RespectCanCollide = { m.junk }, true
					local way = ends[-1] - ends[1]
					if way.Magnitude > 6 and not workspace:Raycast(ends[1] + V(0, 2.2, 0), way, ray) and math.abs(floorAt(ends[1]).Y - at.Y) < 1 and math.abs(floorAt(ends[-1]).Y - at.Y) < 1 then return ends[1], ends[-1] end
				end
			end
		end
		return nil
	end
	local function glide(m, g, from, to, speed, roll) -- (not walked: she does as she likes)
		local way = to - from
		local secs, t0 = way.Magnitude / speed, os.clock()
		while os.clock() - t0 < secs and g.model.Parent and m.spareBusy == g do
			local at = from:Lerp(to, (os.clock() - t0) / secs)
			local cf = CFrame.lookAlong(at + V(0, roll and -g.foot or g.foot, 0), way.Unit) * (roll and CFrame.Angles(0, 0, math.pi) or CFrame.identity)
			g.root.CFrame = cf
			g.model:SetAttribute("At", cf)
			g.move(speed)
			task.wait()
		end
	end
	frights.runPast = function(m, who)
		if not free(m, who) then return false end
		local a, b = gap(m, who)
		if not a then return false end
		if rng:NextNumber() < 0.5 then a, b = b, a end
		local g = spare(m)
		m.spareBusy = g
		g.put(a, b)
		task.spawn(function()
			task.wait(0.25)
			remote:FireClient(who.player, "glimpse", g.model)
			for i = 0, 3 do task.delay(i * 0.13, Kit.playAt, m, a:Lerp(b, i / 3), S.floorCreak, 1, 70) end
			glide(m, g, a, b, 27)
			hide(m)
		end)
		return true
	end
	-- a creak behind you. Go on, turn round
	frights.behindYou = function(m, who)
		if not free(m, who) then return false end
		local look, spot = lookOf(m, who), nil
		for _, turn in { 0, 25, -25, 50, -50 } do
			spot = spot or room(m, who, who.root.Position + CFrame.Angles(0, math.rad(180 + turn), 0):VectorToWorldSpace(look) * 6.8)
		end
		if not spot then return false end
		local g = spare(m)
		m.spareBusy = g
		g.put(spot, who.root.Position)
		g.neck(0.3, 20)
		g.model:SetAttribute("LookAt", who.player.UserId)
		Kit.playAt(m, spot, S.floorCreak, 1.3, 40)
		remote:FireClient(who.player, "behind", g.model, ({ "Behind you, pet.", "Turn round, dear.", "Don't look now.", "Boo." })[rng:NextInteger(1, 4)])
		task.spawn(function() -- walk off without looking and she's not there any more
			local t0 = os.clock()
			while m.spareBusy == g and os.clock() - t0 < 10 and (who.root.Position - spot).Magnitude < 24 do task.wait(0.2) end
			if m.spareBusy == g and not m.spareSeen then hide(m) end
		end)
		return true
	end
	-- the lights go out. The lights come back on
	frights.lightsFace = function(m, who)
		if not free(m, who) then return false end
		local key = Place.roomAt(who.root.Position)
		if not key then return false end
		local dark = map:GetAttribute("Dark_" .. Place.ROOMS[key].area)
		toAll(m, "dip")
		if not dark then Kit.setRoomLights(key, false) end
		Kit.playAt(m, who.root.Position, S.zap, 0.9, 60)
		task.delay(rng:NextNumber(1.5, 2.6), function()
			if not dark then Kit.setRoomLights(key, true) end
			local info = m.players[who.player]
			if not info or m.over or info.cupboard or m.spareBusy then return end
			local look = lookOf(m, who)
			local spot = room(m, who, who.root.Position + look * 7.5) or room(m, who, who.root.Position + look * 5.5)
			if not spot then return end
			local g = spare(m)
			m.spareBusy = g
			g.put(spot, who.root.Position)
			g.neck(0.2, -16)
			g.model:SetAttribute("LookAt", who.player.UserId)
			remote:FireClient(who.player, "boo", g.model, 0.5)
			done(m, 1.5)
		end)
		return true
	end
	-- she's walking about on the ceiling. She doesn't seem to have noticed
	frights.ceiling = function(m, who)
		if not free(m, who) then return false end
		local look = lookOf(m, who)
		local from, to = floorAt(ahead(who, 30)), floorAt(ahead(who, 13))
		if (from - to).Magnitude < 9 or math.abs(from.Y - to.Y) > 1 then return false end
		local up1, up2 = workspace:Raycast(from + V(0, 3, 0), UP * 30, Place.shell()), workspace:Raycast(to + V(0, 3, 0), UP * 30, Place.shell())
		if not up1 or not up2 or math.abs(up1.Position.Y - up2.Position.Y) > 0.6 or up1.Position.Y - from.Y > 17 or up1.Position.Y - from.Y < 10 then return false end
		local g = spare(m)
		m.spareBusy = g
		g.model:SetAttribute("LookAt", who.player.UserId)
		g.model:SetAttribute("FullTurn", true)
		task.spawn(function()
			remote:FireClient(who.player, "hum")
			glide(m, g, up1.Position, up2.Position, 4.4, true)
			toAll(m, "dip")
			Kit.playAt(m, up2.Position, S.zap, 0.7, 50)
			task.wait(0.3)
			g.model:SetAttribute("FullTurn", nil)
			hide(m)
		end)
		return true
	end
	-- at the window, when the lightning comes. It doesn't matter which floor you're on
	frights.windowFace = function(m, who)
		if not free(m, who) then return false end
		local best, score, inward = nil, 46, nil
		local look = lookOf(m, who)
		for _, p in map.Windows:GetDescendants() do
			if p.Name == "MoonGlass" then
				local d = p.Position - who.root.Position
				local dir = p.Parent:GetAttribute("Inward") or p:GetAttribute("Inward")
				if dir and d.Magnitude < 46 and math.abs(d.Y) < 9 then
					local s = d.Magnitude * (1.4 - look:Dot((d * FLAT).Unit)) -- one you're facing, if there is one
					if s < score and not Place.wallBetween(who.root.Position + V(0, 1.4, 0), p.Position + dir, 0.4) then best, score, inward = p, s, dir end
				end
			end
		end
		if not best then return false end
		local g = spare(m)
		m.spareBusy = g
		local at = best.Position - inward * 1.3
		g.put(V(at.X, best.Position.Y + 0.7 - g.height * 0.9, at.Z), best.Position + inward * 9)
		g.model:SetAttribute("LookAt", who.player.UserId)
		g.neck(0.15, 14)
		task.delay(0.5, function()
			Kit.lightning("near")
			remote:FireClient(who.player, "window", best.Position, g.model)
		end)
		done(m, 2.3)
		return true
	end
	---------------------------------------------------------------- VERSION 7: FIVE MORE (what they look like is in Client.GrandmaFrights)
	-- breathing, right in your ear
	frights.breath = function(_, who) remote:FireClient(who.player, "breathe") return true end
	-- the lamps go out one after the other, and it's coming your way
	local LAMPS = { house = "Hall", attic = "Attic", cellar = "Cellar", sub = "SubBasement" }
	frights.blackout = function(m, who)
		local key = Place.roomAt(who.root.Position)
		local area = key and Place.ROOMS[key].area
		local folder = area and LAMPS[area] and map:FindFirstChild(LAMPS[area])
		if not folder or map:GetAttribute("Dark_" .. area) then return false end
		local n = 0
		for _, lamp in folder.Lamps:GetChildren() do
			local bulb = not lamp:GetAttribute("Steady") and lamp:FindFirstChild("Bulb", true)
			local d = bulb and bulb.Material == Enum.Material.Neon and bulb.Position - who.root.Position
			if d and d.Magnitude < 62 and math.abs(d.Y) < 14 then n += 1 end
		end
		if n < 3 then return false end
		for player in m.players do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - who.root.Position).Magnitude < 60 then remote:FireClient(player, "blackout", who.root.Position, player == who.player) end
		end
		return true
	end
	-- hands, all over the outside of the window
	frights.prints = function(m, who)
		local look, best, score, inward = lookOf(m, who), nil, 30, nil
		for _, p in map.Windows:GetDescendants() do
			if p.Name == "MoonGlass" then
				local d, dir = p.Position - who.root.Position, p.Parent:GetAttribute("Inward") or p:GetAttribute("Inward")
				if dir and d.Magnitude < 27 and math.abs(d.Y) < 8 and p.Size.Y > 2.5 and look:Dot((d * FLAT).Unit) > 0.35 then
					local s = d.Magnitude * (1.5 - look:Dot((d * FLAT).Unit))
					if s < score and not Place.wallBetween(who.root.Position + V(0, 1.4, 0), p.Position + dir, 0.4) then best, score, inward = p, s, dir end
				end
			end
		end
		if not best then return false end
		remote:FireClient(who.player, "prints", best.Position, best.Size, inward)
		task.delay(4.6, function() if not m.over then Kit.lightning("near") end end)
		return true
	end
	-- a light comes on behind you, and there's a shadow on the wall. It isn't yours
	frights.shadow = function(m, who)
		if not free(m, who) then return false end
		local look, mine = lookOf(m, who), floorAt(who.root.Position)
		local eye, wall = mine + V(0, 3.6, 0), nil
		for _, turn in { 0, 12, -12, 24, -24 } do
			local dir = CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look)
			local hit = workspace:Raycast(eye, dir * 30, Place.shell())
			if hit and hit.Distance > 7 and math.abs(hit.Normal.Y) < 0.1 and hit.Normal:Dot(-dir) > 0.84 then -- a wall, more or less square on
				local back = workspace:Raycast(eye, -dir * 24, Place.shell())
				local space = back and back.Distance or 24
				if space > 10 then wall = { at = hit.Position, dir = dir, space = space } break end -- and some room behind you, for her and for the light
			end
		end
		if not wall then return false end
		local dir = wall.dir
		local side = dir:Cross(UP) * (rng:NextNumber() < 0.5 and 1 or -1)
		local stop = floorAt(who.root.Position - dir * math.min(6.5, wall.space * 0.42))
		if math.abs(stop.Y - mine.Y) > 1 then return false end
		local start = stop + side * 5.5
		local g = spare(m)
		m.spareBusy = g
		g.put(start, start + dir)
		g.neck(0, 0)
		local key = Place.roomAt(who.root.Position)
		local dark = not key or map:GetAttribute("Dark_" .. Place.ROOMS[key].area)
		if not dark then Kit.setRoomLights(key, false) end -- (everything else goes out first)
		remote:FireClient(who.player, "shadow", g.model, eye - dir * math.min(wall.space - 1, 19), wall.at, start, stop)
		task.delay(7.6, function() if not dark and not map:GetAttribute("Dark_" .. Place.ROOMS[key].area) then Kit.setRoomLights(key, true) end end)
		done(m, 8.8)
		return true
	end
	-- one of your friends, at the far end, with their back to you. (On your own, it's you.) It isn't, though
	frights.double = function(m, who)
		local info = m.players[who.player]
		if not info or info.cupboard or info.talking or who.player:GetAttribute("Seated") or m.scripted or Kit.benchOf and Kit.benchOf(who.player) then return false end
		local look, spot = lookOf(m, who), nil
		for _, far in { 32, 26, 21, 17 } do
			for _, turn in { 0, 9, -9, 18, -18, 28, -28 } do
				spot = spot or room(m, who, who.root.Position + CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(look) * far)
				if spot and not Kit.canSee(m, who.root.Position + V(0, 1.3, 0), spot + V(0, 3, 0)) then spot = nil end
			end
		end
		if not spot then return false end
		local like, far = who.player, 45 -- whoever's furthest off: they can't be here as well
		for player in m.players do
			local root = player ~= who.player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			local d = root and (root.Position - who.root.Position).Magnitude or 0
			if d > far then like, far = player, d end
		end
		remote:FireClient(who.player, "double", spot, like.UserId, rng:NextNumber() < 0.3)
		return true
	end
	-- open a door at night, and once in a while...
	function Kit.onDoor(m, player, centre)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		local who = { player = player, root = root }
		if not root or not map:GetAttribute("Night") or m.over or os.clock() < (m.nextDoor or 0) then return end
		if (rng:NextNumber() > Config.Scares.door and not m.doorSoon) or not free(m, who) then return end
		local soon = m.doorSoon
		m.doorSoon = nil
		-- nearly always she's just round the side of the frame, looking in at you
		if soon ~= "lunge" and rng:NextNumber() > Config.Scares.lunge then
			m.nextDoor = os.clock() + 45
			task.delay(0.65, function()
				if m.over or not free(m, who) then return end
				who.look = m.players[player].look
				if peek(m, who, 2.2, 22) then Kit.scarePause(m, 16) end
			end)
			return
		end
		local through = (centre - root.Position) * FLAT
		if through.Magnitude < 0.5 then return end
		local g = spare(m)
		local at = floorAt(V(centre.X, root.Position.Y, centre.Z) + through.Unit * 2.7)
		if math.abs(at.Y - floorAt(root.Position).Y) > 1 then return end
		m.nextDoor = os.clock() + 75
		Kit.scarePause(m, 30)
		m.spareBusy = g
		g.put(at, root.Position)
		g.neck(0.1, 12)
		g.model:SetAttribute("LookAt", player.UserId)
		remote:FireClient(player, "boo", g.model, 0.42)
		done(m, 1.5)
	end
	-- the lights come up, and she's been standing there the whole time (GrandmaStory uses this)
	function Kit.standBehind(m, g, player, far)
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if not root or not g then return false end
		local who = { player = player, root = root }
		if not m.players[player] then return false end
		for _, turn in { 180, 150, -150, 120, -120, 90, -90 } do
			local spot = room(m, who, root.Position + CFrame.Angles(0, math.rad(turn), 0):VectorToWorldSpace(lookOf(m, who)) * (far or 6))
			if spot then g.put(spot, root.Position) g.model:SetAttribute("LookAt", player.UserId) return true end
		end
		return false
	end

	-- the spare one is right behind you. She goes for your face when you turn round
	function Kit.ambush(m, player, far)
		local g = spare(m)
		m.spareBusy = g
		if not Kit.standBehind(m, g, player, far or 6) then m.spareBusy = nil return false end
		remote:FireClient(player, "behind", g.model)
		done(m, 10)
		return true
	end

	---------------------------------------------------------------- THE FURNITURE'S IN ON IT
	local function prop(who, name, far, seen) -- the nearest one. seen = it has to be in front of you: 0.45 is anywhere on the screen, 0.8 is right in the middle
		local best, bestFar = nil, far
		for _, folder in { "Hall", "Attic", "Cellar", "SubBasement" } do
			local rooms = map[folder]:FindFirstChild("Rooms")
			local _, r = Place.roomAt(who.root.Position)
			for _, room_ in rooms and rooms:GetChildren() or {} do
				if not r or Place.ROOMS[room_.Name] == r or not seen then
					for _, p in room_:FindFirstChild("Furniture") and room_.Furniture:GetChildren() or {} do
						if p.Name == name then
							local d = p:GetPivot().Position - who.root.Position
							if d.Magnitude < bestFar and math.abs(d.Y) < 12 and (not seen or (((who.look or who.root.CFrame.LookVector) * FLAT).Unit:Dot((d * FLAT).Unit) > seen and not Place.wallBetween(who.root.Position + V(0, 1.3, 0), p:GetPivot().Position + V(0, 1.6, 0), 1.6))) then best, bestFar = p, d.Magnitude end
						end
					end
				end
			end
		end
		return best
	end
	local function show(m, who, kind, model) -- everybody nearby sees it
		for player in m.players do
			local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
			if root and (root.Position - who.root.Position).Magnitude < 70 then remote:FireClient(player, kind, model, who.player.UserId) end
		end
		return true
	end
	frights.sheet = function(m, who) local p = prop(who, "sheeted", 15, 0.8) return p ~= nil and show(m, who, "sheet", p) end
	frights.picture = function(m, who) local p = prop(who, "portrait", 24, 0.6) return p ~= nil and show(m, who, "picture", p) end
	frights.horse = function(m, who) local p = prop(who, "rockinghorse", 34) return p ~= nil and show(m, who, "horse", p) end
	frights.telly = function(m, who) local p = prop(who, "tv", 40) return p ~= nil and show(m, who, "telly", p) end
	frights.phone = function(m, who)
		local real = prop(who, "telephone", 60)
		local from = real and real:GetPivot().Position + V(0, 1, 0) or near(who.root.Position, 14)
		task.spawn(function()
			for _ = 1, 3 do
				for _ = 1, 8 do Kit.playAt(m, from, S.bell, 0.5, 70) task.wait(0.08) end
				task.wait(1)
			end
			if m.over then return end
			Kit.playAt(m, from, S.static, 0.8, 40)
			remote:FireClient(who.player, "whisper", "Is that you, pet? Go back to bed.")
		end)
		return true
	end
	-- the big clock in the hall strikes thirteen
	frights.thirteen = function(m, who)
		local clock = prop(who, "clocktall", 70)
		if not clock then return false end
		task.spawn(function()
			for i = 1, 13 do
				if m.over then return end
				Kit.playAt(m, clock:GetPivot().Position + V(0, 5, 0), S.gavel, 0.8, 95)
				Kit.playAt(m, clock:GetPivot().Position + V(0, 5, 0), S.bell, 0.35, 95)
				task.wait(i == 12 and 2.4 or 1.15)
			end
			Kit.setRoomLights(Place.roomAt(who.root.Position) or "GH", false)
			task.wait(1)
			if not map:GetAttribute("Dark_house") then Kit.setRoomLights(Place.roomAt(who.root.Position) or "GH", true) end
		end)
		return true
	end
	for _, name in { "runPast", "behindYou", "lightsFace", "ceiling", "sheet", "horse", "telly", "thirteen", "picture", "peek", "peekAgain", "still", "breath", "shadow", "double" } do night[name] = true end

	remote.OnServerEvent:Connect(function(player, what)
		local m = Kit.match
		if what ~= "seen" or not m or not m.players[player] or not m.spareBusy then return end
		m.spareSeen = true
		local g = m.spareBusy
		for other in m.players do if other ~= player then remote:FireClient(other, "gone", g.model) end end
		task.delay(1.1, function() m.spareSeen = nil if m.spareBusy == g then hide(m) end end)
	end)

	function Kit.scare(m, name)
		local f = frights[name]
		if not f or not m or m.over then return false end
		local who = somebody(m)
		if who then who.look = m.players[who.player].look end -- (which way their eyes are pointing)
		return who ~= nil and f(m, who) == true
	end
	function Kit.scarePause(_, secs) quietUntil = math.max(quietUntil, os.clock() + secs) end
	function Kit.scareHeat(m) Kit.scarePause(m, 15) end

	Kit.on("match", function(m)
		task.spawn(function()
			local names = {}
			for name in frights do table.insert(names, name) end
			table.sort(names)
			local gentle = { knocking = true, stepsAbove = true, giggle = true, windowFace = true, picture = true }
			local loud = { behindYou = true, lightsFace = true, sheet = true, windowFace = true, runPast = true, ceiling = true, telly = true, blackout = true, double = true } -- the ones that make you jump: not two in a row
			local nextAt, used, last = os.clock() + Config.Scares.first, {}, false
			while not m.over and Kit.match == m do
				task.wait(1)
				-- (once she's chasing you there's enough going on)
				if os.clock() >= math.max(nextAt, quietUntil) and m.mode ~= "chase" then
					local dark = map:GetAttribute("Night") == true
					local fresh = {}
					for _, n in names do if not used[n] and (dark or (not night[n] and ((m.act or 1) > 1 or gentle[n]))) then table.insert(fresh, n) end end
					if #fresh == 0 then table.clear(used) continue end
					-- in the small hours, every other one is a proper fright
					if dark then
						local pick = {}
						for _, n in fresh do if (loud[n] == true) == not last then table.insert(pick, n) end end
						if #pick > 0 then fresh = pick end
					end
					local name = fresh[rng:NextInteger(1, #fresh)]
					used[name] = true
					if not m.scripted and Kit.scare(m, name) then
						last = loud[name] == true
						local e = Config.Scares.every
						nextAt = os.clock() + rng:NextNumber(e[1], e[2]) / (1 + 0.15 * ((m.act or 1) - 1))
					end
				end
			end
		end)
	end)
end
