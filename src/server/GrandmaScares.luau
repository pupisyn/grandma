-- SCARES that the whole team sees or hears at the same time, and the director that times them
return function(Kit)
	local Config, Place, map, rng = Kit.Config, Kit.Place, Kit.map, Kit.rng
	local remote = Kit.newRemote("RemoteEvent", "GrandmaFright")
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
				for _ = 1, 3 do
					Kit.playAt(m, from, S.door, 0.8, 55)
					task.wait(0.55)
				end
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
		windowFigure = function(m, who)
			-- a tall dark shape standing outside the nearest window, lit by lightning
			local best, bestFar, inward = nil, 45, nil
			for _, p in map.Windows:GetDescendants() do
				if p.Name == "MoonGlass" then
					local far = (p.Position - who.root.Position).Magnitude
					local dir = p.Parent:GetAttribute("Inward") or p:GetAttribute("Inward")
					if dir and far < bestFar and math.abs(p.Position.Y - who.root.Position.Y) < 9 then best, bestFar, inward = p, far, dir end
				end
			end
			if not best then return false end
			local from = best.Position - inward * 2.2
			local figure = Instance.new("Model")
			figure.Name = "WindowFigure"
			local function piece(size, offset, round)
				local p = Instance.new("Part")
				p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
				p.Material, p.Color = Enum.Material.SmoothPlastic, Color3.new(0, 0, 0)
				if round then p.Shape = Enum.PartType.Ball end
				p.Size, p.Position, p.Parent = size, from + offset, figure
			end
			piece(Vector3.new(1.6, 4.5, 1.6), Vector3.new(0, -2, 0))
			piece(Vector3.new(1.7, 1.7, 1.7), Vector3.new(0, 1.1, 0), true)
			piece(Vector3.new(0.8, 0.8, 0.8), Vector3.new(0, 2.1, 0), true)
			figure.Parent = m.junk
			task.delay(0.3, Kit.lightning)
			task.delay(1.9, function() figure:Destroy() end)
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
	frights.phone = function(m, who)
		local from = near(who.root.Position, 14)
		task.spawn(function()
			for _ = 1, 3 do
				for _ = 1, 8 do Kit.playAt(m, from, S.bell, 0.5, 60) task.wait(0.08) end
				task.wait(1)
			end
			if m.over then return end
			Kit.playAt(m, from, S.static, 0.8, 40)
			remote:FireClient(who.player, "whisper", "Is that you, pet? Go back to bed.")
		end)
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

	function Kit.scare(m, name)
		local f = frights[name]
		if not f or not m or m.over then return false end
		local who = somebody(m)
		return who ~= nil and f(m, who) == true
	end
	function Kit.scarePause(_, secs) quietUntil = math.max(quietUntil, os.clock() + secs) end
	function Kit.scareHeat(m) Kit.scarePause(m, 15) end

	Kit.on("match", function(m)
		task.spawn(function()
			local names = {}
			for name in frights do table.insert(names, name) end
			table.sort(names)
			local gentle = { knocking = true, stepsAbove = true, giggle = true, windowFigure = true }
			local nextAt, used = os.clock() + Config.Scares.first, {}
			while not m.over and Kit.match == m do
				task.wait(2)
				if os.clock() >= math.max(nextAt, quietUntil) and m.mode ~= "chase" then
					local dark = map:GetAttribute("Night") == true
					local fresh = {}
					for _, n in names do if not used[n] and (dark or (not night[n] and ((m.act or 1) > 1 or gentle[n]))) then table.insert(fresh, n) end end
					if #fresh == 0 then table.clear(used) continue end
					local name = fresh[rng:NextInteger(1, #fresh)]
					used[name] = true
					if not m.scripted and Kit.scare(m, name) then
						local e = Config.Scares.every
						nextAt = os.clock() + rng:NextNumber(e[1], e[2]) / (1 + 0.15 * ((m.act or 1) - 1))
					end
				end
			end
		end)
	end)
end
