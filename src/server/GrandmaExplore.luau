-- HAVE A LOOK ROUND. Before bingo: photos for Grandma's album, the stopped clocks, the wireless, and her cat.
-- And the two things upstairs that matter: the dolls' house (it shows where everybody is) and the old film (the number for the steam door is in it).
-- What it looks like on your screen is in Client.GrandmaPhotos and Client.GrandmaPictures. The minigames are in Shared.GrandmaMinigames.
local CollectionService = game:GetService("CollectionService")
return function(Kit)
	local Config, Place, Data, map, rng, remote = Kit.Config, Kit.Place, Kit.Data, Kit.map, Kit.rng, Kit.remote
	local tell, say, job, anyoneLeft, playAt = Kit.tell, Kit.say, Kit.doJob, Kit.anyoneLeft, Kit.playAt
	local V, O, S = Vector3.new, Place.ORIGIN, Config.Sounds
	local event = Kit.newRemote("RemoteEvent", "GrandmaExploring") -- the meows, and the film
	local function toAll(m, ...) for player in m.players do event:FireClient(player, ...) end end
	local function marker(m, name, at) -- somewhere to press E
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Position = name, true, false, false, false, 1, Vector3.one, O + at
		p.Parent = m.junk
		return p
	end
	local function rootOf(player) return player.Character and player.Character:FindFirstChild("HumanoidRootPart") end
	local function shuffled(list) list = table.clone(list) rng:Shuffle(list) return list end

	------------------------------------------------------------ PHOTOS FOR THE ALBUM
	-- Her old camera's on a tripod, pointing the right way. { what it's a picture of, where the tripod stands, what it's pointing at, where she's standing in the picture }
	local PHOTOS = {
		{ { "The library fire", V(95.2, 0, 21.5), V(95.2, 4.7, 40), V(102, 0, 36.6) }, { "The rocking horse", V(94, 0, -16.5), V(97, 3, -6), V(94.4, 0, -2.6) } },
		{ { "The clean washing", V(-92, 0, 107.5), V(-92, 5.6, 121), V(-97, 0, 126.5) }, { "The dressing room mirrors", V(-51, 0, 114.5), V(-51, 5.4, 101), V(-51, 0, 105.4) } },
		{ { "The stage, all ready", V(0, 0, 38), V(0, 9, 100), V(0, 4, 104) }, { "The old projector", V(-9, 17, -14), V(0, 20.6, -4), V(2.8, 17, 1.5) } },
	}
	local function tripod(m, at, look)
		local model = Instance.new("Model")
		model.Name = "Tripod"
		local floor = O + at
		local base = CFrame.lookAt(floor + V(0, 3.35, 0), V((O + look).X, floor.Y + 3.35, (O + look).Z))
		local function bit(size, cf, colour, material, shape)
			local p = Instance.new("Part")
			p.Size, p.CFrame, p.Color, p.Material = size, base * cf, colour, material or Enum.Material.Wood
			if shape then p.Shape = shape end
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
			p.Parent = model
			return p
		end
		local WOOD, BLACK, BRASS = Color3.fromRGB(92, 58, 38), Color3.fromRGB(26, 22, 22), Color3.fromRGB(190, 146, 70)
		for i = 0, 2 do -- three legs
			local foot = V(math.sin(i * math.pi * 2 / 3) * 1.05, -3.35, math.cos(i * math.pi * 2 / 3) * 1.05)
			local top = V(0, -0.4, 0)
			bit(V(0.13, (top - foot).Magnitude, 0.13), CFrame.lookAt((top + foot) / 2, foot) * CFrame.Angles(math.pi / 2, 0, 0), WOOD)
		end
		local box = bit(V(1, 0.85, 0.6), CFrame.new(0, 0, 0.1), BLACK, Enum.Material.Leather)
		bit(V(0.8, 0.7, 0.5), CFrame.new(0, 0, -0.4), Color3.fromRGB(66, 24, 22), Enum.Material.Fabric)
		bit(V(0.3, 0.52, 0.52), CFrame.new(0, 0, -0.75) * CFrame.Angles(0, math.pi / 2, 0), BRASS, Enum.Material.Metal, Enum.PartType.Cylinder)
		bit(V(0.05, 0.38, 0.38), CFrame.new(0, 0, -0.91) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(60, 80, 110), Enum.Material.Glass, Enum.PartType.Cylinder)
		bit(V(0.12, 0.9, 0.9), CFrame.new(0.72, 0.42, -0.1) * CFrame.Angles(0, math.pi / 2, 0), Color3.fromRGB(200, 200, 206), Enum.Material.Metal, Enum.PartType.Cylinder)
		bit(V(0.24, 0.24, 0.24), CFrame.new(0.72, 0.42, -0.24), Color3.fromRGB(250, 246, 226), Enum.Material.Glass, Enum.PartType.Ball)
		model.Parent = m.junk
		return box
	end
	local function photos(m)
		local list = {}
		for _, two in PHOTOS do table.insert(list, two[rng:NextInteger(1, 2)]) end
		rng:Shuffle(list)
		local names, what, taken = {}, {}, 0
		for i, p in list do names[i], what[i] = tripod(m, p[2], p[3]), p[1] end
		job(m, { text = "Take photos for Grandma's album", names = names, action = "Take a photo", objects = what, reach = 8, did = false, hint = "There's a photo to take in",
			task = function(_, _, i)
				local step = math.min(taken + 1, #list)
				return {
					show = { kind = "photo", title = "Grandma's album", what = what[i], look = O + list[i][3], her = O + list[i][4], stand = O + list[i][2], tripod = names[i].Parent, step = ({ "far", "near", "you" })[step], left = #list - taken, gran = m.grandma and m.grandma.model },
					check = function(a) return a == "snap" end,
				}
			end,
			onDone = function() taken += 1 end })
		for _, p in names do p.Parent:Destroy() end
		if anyoneLeft(m) then tell(m, "say", "Grandma", "Ooh, are those for my album? I do take a lovely picture. I'm in all of them, you know.", 6) end
	end

	------------------------------------------------------------ THE STOPPED CLOCKS
	local GOAL, THREE = 7 * 60, 3 * 60 + 7 -- (eyes down's at seven)
	local function realClock(at) -- the clock that's really standing there (Client.GrandmaClocks moves the hands)
		local best, near = nil, 7
		for _, area in { map.Hall, map.Attic } do
			for _, d in area.Rooms:GetDescendants() do
				if d.Name == "clocktall" and d:IsA("Model") then
					local far = ((d:GetPivot().Position - O - at) * V(1, 0.4, 1)).Magnitude
					if far < near then best, near = d, far end
				end
			end
		end
		return best
	end
	local CLOCKS = { { "Foyer clock", V(23.2, 3.6, -3.7) }, { "Library clock", V(110, 3.6, 20) }, { "Corridor clock", V(68.2, 3.6, 97) }, { "Upstairs clock", V(27, 20.6, -40.2) } }
	local function clocks(m)
		local some = { CLOCKS[4] } -- (always the one upstairs, and some of the others)
		local others = shuffled({ CLOCKS[1], CLOCKS[2], CLOCKS[3] })
		for i = 1, math.clamp(m.startCount, 1, 3) do table.insert(some, others[i]) end
		local names, what, stopped, set = {}, {}, {}, 0
		for i, c in some do names[i], what[i], stopped[i] = marker(m, "Clock" .. i, c[2]), c[1], GOAL + (rng:NextInteger(0, 1) * 2 - 1) * rng:NextInteger(24, 70) end -- (never more than about once round)
		local real = {}
		for i, c in some do real[i] = realClock(c[2]) if real[i] then real[i]:SetAttribute("Stopped", stopped[i]) end end
		job(m, { text = "Set the stopped clocks to 7 o'clock", names = names, action = "Set the time", objects = what, reach = 8, did = false, hint = "There's a stopped clock in",
			task = function(_, _, i)
				return {
					show = { kind = "clock", title = "The " .. what[i]:lower(), hint = "Eyes down's at seven, so that's what it should say. Drag the big hand round, then flick the pendulum.", at = stopped[i], goal = GOAL, mad = set == #some - 1 and THREE or nil },
					check = function(a) return a == GOAL end,
				}
			end,
			onDone = function(_, _, i)
				set += 1
				if real[i] then real[i]:SetAttribute("Stopped", nil) end
				if set < #some then playAt(m, names[i].Position, S.bell, 0.9, 90) return end
				for _ = 1, 3 do -- all of them at once, all over the building
					for _, c in CLOCKS do playAt(m, O + c[2], S.bell, 1, 120) end
					task.wait(1.1)
				end
				for _, c in real do c:SetAttribute("Stopped", THREE) end
				tell(m, "say", "Mr Whitlock", "They've all stopped at three again. They always do that. Don't ask me what happens at three.", 6)
			end })
		task.delay(8, function() for _, p in names do p:Destroy() end end)
	end

	------------------------------------------------------------ THE WIRELESS
	local function wireless(m)
		local function task_(player)
			local at = {}
			for i, x in { 0.16, 0.4, 0.64, 0.88 } do at[i] = x + rng:NextNumber(-0.05, 0.05) end
			local kinds = shuffled({ "news", "numbers", "her" })
			table.insert(kinds, rng:NextInteger(3, 4), "band") -- you'll hear a couple of the others on the way
			local number = m.players[player] and m.players[player].number or 31
			local stations = {}
			for i, k in kinds do
				stations[i] = { at = at[i], kind = k, lines = k == "news" and { "This is the flood warning.", "The river is over the road at Saint Morwen.", "There are no more buses. Stay where you are." }
					or k == "numbers" and { "Dancing queen.", "Cup of tea.", "Legs eleven.", "And you, number " .. number .. ". I can see you." } or nil }
			end
			return {
				show = { kind = "radio", title = "The wireless", hint = "Dot wants something to dance to. Turn the big knob slowly through the hiss until you find a dance band, then press the red button.", stations = stations, start = 0.02, number = number, name = player.DisplayName },
				check = function(a) return a == "band" end,
			}
		end
		if not job(m, { text = "Find a dance band on the wireless", names = { "Radio" }, action = "Tune", object = "Wireless", task = task_, did = false, hint = "The wireless is on the desk in" }) then return end
		m.band = Kit.sound3D(m.spots.Radio, 1840740814, 0.5, 60)
		m.band:Play()
		tell(m, "say", "Dot", "Oh, I know this one! They played this the night the hall opened. I was only little.", 5.5)
	end

	------------------------------------------------------------ THE CAT
	local CATS_AT = { V(-93, 0, 31), V(-64, 0, 30), V(100, 0, -29), V(78, 0, 33), V(62, 0, -8), V(22, 0, 133), V(-50, 0, 118), V(-62, 0, -22), V(90, 0, 10) }
	local UP_AT = { V(-34, 17, -36), V(33, 17, -20), V(40, 17, 6) }
	local function findCat(m)
		local name = m.clues.cat
		local source = game:GetService("ServerStorage").GrandmaV4.Characters:FindFirstChild("Cat") -- (Tools.GrandmaBenchBuild made her)
		if not source then return end
		local line = Kit.addLine(m, "Find " .. name .. ", Grandma's cat (follow the meow)", 1)
		tell(m, "say", "Reg", "While you're up, find her cat. " .. name .. ". Funny thing. I've never once seen it move.", 6)
		local places = {}
		for _, at in shuffled(CATS_AT) do if #places < 2 and (#places == 0 or (at - places[1]).Magnitude > 60) then table.insert(places, at) end end
		table.insert(places, UP_AT[rng:NextInteger(1, #UP_AT)])
		local cat = source:Clone()
		cat.Name = "TheCat"
		local function put(at, facing)
			local p = O + at + V(0, 0.02, 0)
			cat:PivotTo(facing and (facing - p).Magnitude > 1 and CFrame.lookAt(p, V(facing.X, p.Y, facing.Z)) or CFrame.new(p) * CFrame.Angles(0, rng:NextNumber(0, 6), 0))
		end
		cat.Parent = m.junk
		local function nearest(at, far)
			local best, bd
			for player in m.players do
				local r = rootOf(player)
				local d = r and (r.Position - at).Magnitude
				if d and d < (bd or far) and not Place.wallBetween(r.Position, at + V(0, 1, 0), 0) then best, bd = player, d end
			end
			return best
		end
		local function meow(at) toAll(m, "meow", at) end
		local finder
		for i, at in places do
			local pos = O + at + V(0, 1.2, 0)
			put(at)
			line.left = { cat = cat.PrimaryPart }
			local nextMeow = os.clock() + 1
			local hinted = os.clock() + 40
			while anyoneLeft(m) and not m.over and not finder and not line.skip do
				task.wait(0.15)
				if os.clock() > nextMeow then nextMeow = os.clock() + rng:NextNumber(4.5, 6.5) meow(pos) end
				if os.clock() > hinted then
					hinted = os.clock() + 45
					local key = Place.roomAt(pos)
					if key then tell(m, "say", "Mr Whitlock", "I can hear that cat. It's in " .. Place.ROOMS[key][1] .. ", or near it.", 5) end
				end
				if i < #places then -- you get close, the lights dip, and it isn't there any more
					local who = nearest(pos, 9)
					if who then
						cat:PivotTo(CFrame.lookAt(cat:GetPivot().Position, V(rootOf(who).Position.X, cat:GetPivot().Position.Y, rootOf(who).Position.Z)))
						task.wait(0.7)
						for player in m.players do local r = rootOf(player) if r and (r.Position - pos).Magnitude < 40 then Kit.frightRemote:FireClient(player, "blink") end end
						task.wait(0.16)
						playAt(m, pos, S.tap, 0.5, 40)
						remote:FireClient(who, "say", "", i == 1 and "It was RIGHT THERE." or "Gone again. It never moves while you're looking.", 4)
						break
					end
				elseif not line.prompt then
					local spot = marker(m, "CatSpot", at + V(0, 1.6, 0))
					Kit.goal(spot, "use", name)
					line.left = { cat = spot }
					line.prompt = Kit.newPrompt(m, spot, "Stroke", name, 0.6, function(player) finder = player end, 7)
				end
			end
		end
		if line.prompt then Kit.ungoal(line.prompt.Parent) line.prompt:Destroy() end
		if line.skip then cat:Destroy() end -- (GrandmaDev)
		if finder and anyoneLeft(m) then
			line.done = 1
			Kit.showJobs(m, true)
			remote:FireClient(finder, "read", name, "Stiff as a board. Stuffed with sawdust.\n\nThere's a tag on the collar: " .. name:upper() .. ". GOOD GIRL. 1931.\n\nSo what's been meowing?")
			Kit.note(m, name .. "'s collar", name .. " is stuffed, and has been since 1931. Somebody else was doing the meowing.", finder)
			Kit.countTask(m, finder, true, { finder })
			-- somebody very close behind you says it again
			local g = m.grandma
			m.scripted = true
			Kit.stopWalking(g)
			local there = Kit.standBehind(m, g, finder, 5.2)
			event:FireClient(finder, "hers")
			if there then Kit.frightRemote:FireClient(finder, "behind", g.model, nil, true) end
			task.wait(3.2)
			tell(m, "say", "Grandma", "Meow! Ha ha ha! Did I get you? She's been gone for years, dear. I like to do the voice.", 6)
			task.wait(3)
			m.scripted = false
		end
		task.delay(1.5, Kit.dropLine, m, line)
		task.delay(25, function() cat:Destroy() end)
	end

	------------------------------------------------------------ ALL TOGETHER, BEFORE BINGO
	function Kit.lookRound(m)
		say(m, "Grandma", "Finished already? Eyes down's not till seven. Go and have a good look round, my dears. Upstairs as well.", 6)
		local rest = shuffled({ clocks, wireless, findCat })
		local list = { photos, rest[1], rest[2] }
		if m.startCount > 1 then table.insert(list, rest[3]) end
		local left = #list
		for _, f in list do
			task.spawn(function()
				local ok, err = pcall(f, m)
				if not ok then warn("Grandma explore error:", err) end
				left -= 1
			end)
		end
		while left > 0 and anyoneLeft(m) and not m.over do task.wait(0.1) end
		return anyoneLeft(m)
	end
	Kit.exploring = { photos = photos, clocks = clocks, wireless = wireless, cat = findCat } -- (GrandmaDev can start them one at a time)

	------------------------------------------------------------ THE DOLLS' HOUSE
	function Kit.dollhouse(m)
		local spot = m.spots["attic.DollHouse"]
		if not spot then return end
		Kit.newPrompt(m, spot, "Look inside", "The dolls' house", 0, function(player)
			if m.blackout then remote:FireClient(player, "say", "", "It's too dark to see in. The power's off.", 3) return end
			local night = map:GetAttribute("Night") == true
			Kit.openTask(m, player, {
				id = night and "dollhouseN" or "dollhouse", at = spot.Position, fresh = true,
				show = { kind = "dollhouse", title = "The dolls' house", night = night, nerve = m.modeName == "NORMAL" and 14 or m.modeName == "HARD" and 11 or 8,
					hint = night and "Every doll is where somebody really is. Don't stare for too long, or she'll feel you looking." or "Every doll is where somebody really is. Tap a floor to look at it." },
				check = function() return false end,
				live = function(what)
					if what ~= "seen" or not night then return end
					Kit.noise(m, spot.Position, 400) -- she's coming to see who it is
					tell(m, "say", "Grandma?", "Somebody's playing with my dolls' house.", 4)
				end,
			}, function() end)
		end, 9)
		task.spawn(function()
			local looking = false
			while m.running do
				local now = #Kit.atBench("dollhouse") + #Kit.atBench("dollhouseN") > 0
				if now then
					local g = m.grandma
					map:SetAttribute("DollGran", g and g.model.Parent and g.root.Position.Y > O.Y - 200 and g.root.Position - O or nil)
					for player in m.players do local r = rootOf(player) map:SetAttribute("DollKid" .. player.UserId, r and r.Position - O or nil) end
				elseif looking then
					for name in map:GetAttributes() do if name:sub(1, 4) == "Doll" then map:SetAttribute(name, nil) end end
				end
				looking = now
				task.wait(now and 0.18 or 0.4)
			end
		end)
	end

	------------------------------------------------------------ THE OLD FILM
	local REELS = { V(-40, 0, -42), V(20, 0, -42), V(20.4, 0, -5.6), V(-16, 0, -2), V(31, 0, -8) }
	local GALLERY = { V(-28, 0, 4), V(24, 0, 4), V(-46, 0, 8), V(44, 0, 6) }
	local function onTop(at) -- what it's lying on
		local hit = workspace:Raycast(O + V(at.X, 22.6, at.Z), V(0, -7, 0))
		return (hit and hit.Position or O + V(at.X, 17, at.Z)) + V(0, 0.2, 0)
	end
	local SCREEN = O + V(0, 31, 99)
	local function audience(m) -- the chairs in the hall fill up. Nobody comes in
		local seats, crowd = {}, {}
		for _, seat in CollectionService:GetTagged("GrandmaSeat") do
			if seat:IsDescendantOf(map.Hall) and seat:GetAttribute("Table") and not seat:GetAttribute("Taken") and seat.CFrame.LookVector.Z > -0.2 then
				local at = seat.Position - O
				if math.abs(at.X) < 34 and at.Z > 34 then table.insert(seats, { seat = seat, far = math.abs(at.X) + math.abs(at.Z - 58) * 0.5 + rng:NextNumber(0, 6) }) end
			end
		end
		table.sort(seats, function(a, b) return a.far < b.far end)
		local kinds = shuffled(Kit.KINDS)
		for i = 1, math.min(14, #seats, #kinds) do
			if not m.running then break end
			local npc = Kit.newNPC(kinds[i], m.junk)
			npc.act = "still"
			npc.sit(seats[i].seat)
			npc.model.Name = "Audience"
			npc.model:SetAttribute("LookAtPos", SCREEN)
			crowd[i] = npc
			task.wait(0.12)
		end
		return crowd
	end
	local FILM = 27
	function Kit.playFilm(m, who, crowd)
		local wait_ = os.clock() + 25
		while m.called and os.clock() < wait_ and anyoneLeft(m) do task.wait(0.3) end -- not while she's after somebody
		if not anyoneLeft(m) then return end
		local mode = m.mode
		m.mode, m.scripted = "idle", true
		Kit.stopWalking(m.grandma)
		if Kit.scarePause then Kit.scarePause(m, FILM + 12) end
		for player, info in m.players do Kit.closeTask(player) if info.cupboard then Kit.leaveCupboard(player, info) end end
		Kit.setRoomLights("GH", false)
		Kit.setRoomLights("UL", false)
		local models = {}
		for i, npc in crowd do models[i] = npc.model end
		local over = Kit.keepLoaded(m, O + V(0, 12, 48))
		Kit.ready(m, O + V(0, 16, 84), 3)
		toAll(m, "film", m.dialTarget, models)
		task.wait(FILM - 3.4)
		for _, model in models do model:SetAttribute("LookAtPos", O + V(0, 10.5, 90)) end -- and now they're all looking at you
		task.wait(3.4)
		for _, npc in crowd do npc.sit(nil) npc.model:Destroy() end
		over()
		Kit.setLights("house", true)
		Kit.setRoomLights("UL", true)
		m.filmSeen, m.scripted, m.mode = true, false, mode
		if not anyoneLeft(m) then return end
		for player in m.players do Kit.note(m, "The old film", "To open the lower door: STEAM AT " .. m.dialTarget .. ".", player) break end
		if who and m.players[who] and Kit.ambush then Kit.ambush(m, who, 6) end
		task.delay(4, function() if m.running then tell(m, "say", "Mr Whitlock (radio)", "Steam at " .. m.dialTarget .. ". Got that? ...Who was that in the seats? There's nobody in the building but you.", 7) end end)
	end
	function Kit.testFilm(m) local crowd = audience(m) Kit.playFilm(m, (next(m.players)), crowd) end -- (GrandmaDev)
	function Kit.oldFilm(m)
		local spot = marker(m, "Projector", V(0, 20.4, -7.4))
		tell(m, "say", "Mr Whitlock (radio)", "There's an old film upstairs of how that steam door works. It's in two reels. Put them on the projector.", 7)
		for _, list in { REELS, GALLERY } do Kit.placeItem(m, "reel", onTop(list[rng:NextInteger(1, #list)]), { required = true }) end
		if not job(m, { text = "Carry the two film reels to the projector upstairs", names = { spot }, times = 2, need = "reel", action = "Put on the reel", object = "Projector", hint = "The projector's in", goal = "bring" }) then return end
		local crowd
		task.spawn(function() crowd = audience(m) end)
		local who
		if not job(m, { text = "Get the old film going", names = { spot }, action = "Thread the film", object = "Projector", hint = "The projector's in",
			task = function() return {
				show = { kind = "projector", title = "The projector", hint = "Take the end of the film and pull it round the rollers, 1 to 7, then onto the empty reel. Then flick the red switch." },
				check = function(a) return a == "lit" end,
			} end, onDone = function(_, player) who = player end }) then return end
		while not crowd do task.wait(0.1) end
		Kit.playFilm(m, who, crowd)
		spot:Destroy()
	end
end
