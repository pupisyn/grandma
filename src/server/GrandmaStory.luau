-- THE STORY, act by act. Change what people say here, and change numbers in ReplicatedStorage.GrandmaConfig.
-- The machinery it uses (Grandma's brain, jobs, mini-tasks) is in GrandmaServer.
local RunService = game:GetService("RunService")

local COLOUR_NAMES = { "red", "blue", "green", "yellow" }
local TEAS = { "black, no sugar", "with plenty of milk", "with three sugars", "with a slice of lemon" }
local CATS = { "Biscuit", "Mister Tibbs", "Pickle", "Duchess" }
local WINNERS = { "Gertie", "Arthur", "Winnie", "Stan", "Elsie", "Percy", "Ivy", "Harold" }
local CALLS = {
	"Kelly's Eye", "One Little Duck", "Cup of Tea", "Knock at the Door", "Man Alive", "Half a Dozen", "Lucky", "Garden Gate",
	"Doctor's Orders", "Number Ten", "Legs Eleven", "One Dozen", "Unlucky for Some", "Valentine's Day", "Young and Keen", "Sweet as Sugar",
	"Dancing Queen", "Coming of Age", "Goodbye Teens", "One Score", "Key of the Door", "Two Little Ducks", "Thee and Me", "Two Dozen",
	"Duck and Dive", "Pick and Mix", "Gateway to Heaven", "In a State", "Rise and Shine", "Dirty Gertie", "Get Up and Run", "Buckle My Shoe",
}
local JARS = {
	{ "Sugar", "Looks like snow. Doesn't melt." },
	{ "Mints", "Cold on your tongue." },
	{ "Toffee", "Glues your teeth together." },
	{ "Liquorice", "Long, black and twisty." },
	{ "Sherbet", "It fizzes when you breathe on it." },
}
local LINES = { { 1, 2, 3 }, { 4, 5, 6 }, { 7, 8, 9 }, { 1, 4, 7 }, { 2, 5, 8 }, { 3, 6, 9 }, { 1, 5, 9 }, { 3, 5, 7 } }
local CENTRE -- under the great cage (the spot sub.Centre)
local FLAT = Vector3.new(1, 0, 1)

local ENDINGS = {} -- (what they're called and how you get them is in GrandmaConfig)
for _, e in require(game:GetService("ReplicatedStorage"):WaitForChild("GrandmaConfig")).Endings do ENDINGS[e.key] = e end
local LEVEL = { NORMAL = 1, HARD = 2, NIGHTMARE = 3, TORMENT = 4 }

return function(Kit)
	local Config, Data, map, hall, rng, remote = Kit.Config, Kit.Data, Kit.map, Kit.hall, Kit.rng, Kit.remote
	local tell, say, job, anyoneLeft, rootOf, playAt = Kit.tell, Kit.say, Kit.doJob, Kit.anyoneLeft, Kit.rootOf, Kit.playAt
	local sub, attic, cellar, yard = map.SubBasement, map.Attic, map.Cellar, map.Yard
	local CollectionService = game:GetService("CollectionService")

	------------------------------------------------------------ DOORS, BOARDS AND THE HIDDEN SHELF
	local function unlock(id, open) Kit.lockDoor(id, false) if open then Kit.openDoor(id) end end
	local function openAttic() for _, id in { "AtticDoorBox", "AtticDoorCostume", "AtticDoorWest", "AtticDoorEast" } do unlock(id) end end
	local function slideShelf(open)
		local shelf = cellar.Props:FindFirstChild("HidingShelf")
		local home = shelf and shelf:GetAttribute("Home")
		if not home then return end
		if not open then shelf:PivotTo(home) return end
		for i = 1, 40 do shelf:PivotTo(home + Vector3.new(9 * i / 40, 0, -0.6)) task.wait(0.05) end
	end
	local function loot(area, n) local t = {} for i = 1, n do table.insert(t, area .. "Loot" .. i) end return t end
	local Sounds = Config.Sounds
	local Story = {}

	------------------------------------------------------------ LITTLE HELPERS
	-- do several things at once, and wait until they're all finished
	local function together(m, list)
		local left = #list
		for _, f in list do
			task.spawn(function()
				local ok, err = pcall(f)
				if not ok then warn("Grandma story error:", err) end
				left -= 1
			end)
		end
		while left > 0 and anyoneLeft(m) do task.wait(0.1) end
		return anyoneLeft(m)
	end
	local function boardPart() local p = hall:FindFirstChild("Props") return p and p:FindFirstChild("BingoScreen") end
	local function board(text) local n = tonumber(text) map:SetAttribute("BingoNow", n or tostring(text)) end
	local function boardAt(m) local b = boardPart() return b and b.Position or m.spots.GrandmaStart.Position end
	local function lightning() Kit.lightning("near") end
	local function range(a, b) local t = {} for i = a, b do table.insert(t, i) end return t end

	-- places to hide things. Each place is only used once per run, so it's different every time
	local function makePool()
		local pool = { house = loot("", 24), attic = loot("attic.", 8), yard = loot("yard.", 10), cellar = loot("cellar.", 8), sub = loot("sub.", 5) }
		for _, list in pool do rng:Shuffle(list) end
		return pool
	end
	-- anywhere = true is for the extras (diary pages and the like): those may wait behind a door that opens later.
	-- Everything a job needs comes through here WITHOUT it, and only ever lands somewhere open right now.
	local function take(m, area, n, anywhere)
		local got = {}
		for _ = 1, n do
			local name
			for _, from in { area, "house", "yard", "cellar", "attic" } do
				local list = m.pool[from]
				for i = #list, 1, -1 do
					local spot = m.spots[list[i]]
					if spot and (anywhere or Kit.reachable(m, spot.Position)) then name = table.remove(list, i) break end
				end
				if name then break end
			end
			table.insert(got, name or "Desk")
		end
		return got
	end

	local function moveEveryone(m, spotName, lookAt)
		for player, info in m.players do
			Kit.leaveCupboard(player, info)
			Kit.standUp(player)
			task.spawn(Kit.moveTo, player, m.spots[spotName].Position + Vector3.new(rng:NextNumber(-3, 3), 0.2, rng:NextNumber(-1.5, 1.5)), lookAt)
		end
	end

	------------------------------------------------------------ THE GUESTS
	local function hallSeats()
		local list, named = {}, {}
		for _, seat in CollectionService:GetTagged("GrandmaSeat") do
			if seat:IsDescendantOf(hall) and not seat:GetAttribute("Taken") then
				local who = seat:GetAttribute("For")
				if who then named[who] = seat elseif seat:GetAttribute("Table") then table.insert(list, seat) end
			end
		end
		rng:Shuffle(list)
		return list, named
	end
	local function addGuests(m)
		local used, numbers = { [31] = true }, {}
		for _, info in m.players do used[info.number] = true end
		for i = 1, 30 do if not used[i] then table.insert(numbers, i) end end
		rng:Shuffle(numbers)
		local seats, named = hallSeats()
		local function add(kind, number, seat)
			local npc = Kit.newNPC(kind, m.junk)
			if seat then npc.sit(seat) else npc.put(m.spots.GrandmaCorner.Position) end
			local guest = { npc = npc, number = number }
			table.insert(m.guests, guest)
			return guest
		end
		m.dot = add("OldLady", 31, named.Dot or table.remove(seats))
		m.reg = add("OldMan", table.remove(numbers), named.Reg or table.remove(seats))
		-- leave plenty of chairs for the kids
		for i = 1, math.min(13, #seats - 12) do add(Kit.KINDS[(i - 1) % #Kit.KINDS + 1], table.remove(numbers), table.remove(seats)) end
	end
	-- off the hall chairs, and into the family's
	local function takeGuest(guest)
		if guest.taken then return end
		guest.taken = true
		local chair = sub.Props:FindFirstChild("FamilyChair" .. guest.number)
		local seat = chair and (chair:IsA("Seat") and chair or chair:FindFirstChildWhichIsA("Seat", true))
		if seat then guest.npc.sit(seat) else guest.npc.model:Destroy() end
	end
	local function nextGuest(m)
		for _, guest in m.guests do if not guest.taken and guest ~= m.reg then return guest end end
		return m.reg and not m.reg.taken and m.reg or nil
	end

	------------------------------------------------------------ SECRETS (diary pages, call items, things for the endings)
	local function placeSecrets(m)
		local function found(what, words) tell(m, "toast", what, words) end
		Kit.placeItem(m, "matches", take(m, "house", 1, true)[1], { onFirst = function() m.items.matches = true found("Matches", "Something wants burning.") end })
		Kit.placeItem(m, "petrol", take(m, "yard", 1, true)[1], { onFirst = function() m.items.petrol = true found("Petrol can", "Half full. Smells awful.") end })
		Kit.placeItem(m, "padlock", take(m, "attic", 1, true)[1], { name = "Big padlock", onFirst = function() m.items.padlock = true found("Big padlock", "It would hold something shut.") end })

		local places = { "RoomPage", take(m, "attic", 1, true)[1], take(m, "yard", 1, true)[1], take(m, "cellar", 1, true)[1], take(m, "sub", 1, true)[1] }
		for i, place in places do
			Kit.pickup(m, "page", place, "Diary page", function(player)
				m.pages += 1
				if m.players[player] then m.players[player].pages += 1 end
				Kit.note(m, "Mabel's diary, page " .. i, Config.Pages[i], player)
				found("Diary page", m.pages .. " of 5")
				if m.pages == 5 then
					task.wait(6)
					tell(m, "say", "Mr Whitlock (radio)", "That's the whole diary? Then you know how it ends. You'll want a match, and that can from the front yard.", 6)
				end
			end)
		end

		-- three call items a run, starting with ones the players haven't got yet
		local missing, had = {}, {}
		for _, entry in Config.Ledger do
			local need = false
			for player in m.players do
				local p = Data.get(player)
				if p and not p.ledger["n" .. entry[1]] then need = true end
			end
			table.insert(need and missing or had, entry)
		end
		rng:Shuffle(missing)
		rng:Shuffle(had)
		for _, entry in had do table.insert(missing, entry) end
		local areas = Kit.pickFrom({ "house", "yard", "attic", "cellar" }, 3)
		for i, area in areas do
			local entry = missing[i]
			Kit.pickup(m, "callitem", take(m, area, 1, true)[1], "Something odd", function(player)
				local info = m.players[player]
				if info then info.found += 1 end
				Data.add(player, Config.Pay.callItem * m.rules.reward)
				for p in m.players do
					Data.ledger(p, entry[1])
					remote:FireClient(p, "read", entry[1] .. "  " .. entry[2], entry[3])
				end
			end)
		end
	end

	------------------------------------------------------------ MINI-TASKS
	local function jarsTask()
		local order = range(1, #JARS)
		rng:Shuffle(order)
		local jars, labels = {}, {}
		for i, k in order do jars[i] = { look = k, clue = JARS[k][2] } end
		for i, j in JARS do labels[i] = j[1] end
		return {
			show = { kind = "jars", title = "Label the jars", hint = "Drag each label onto its jar. Tap a jar to hear about it. Ring the bell when they're all on.", jars = jars, labels = labels },
			check = function(a)
				for i, k in order do if a[i] ~= k then return false end end
				return true
			end,
		}
	end
	-- how she takes it: sugar lumps, milk, lemon (the same order as TEAS)
	local TEA_NEEDS = { { 0, 0, 0 }, { 0, 1, 0 }, { 3, 0, 0 }, { 0, 0, 1 } }
	local function teaTask(m)
		local need = TEA_NEEDS[table.find(TEAS, m.clues.tea)]
		return {
			show = { kind = "tea", title = "Mabel's tea", hint = "Hold the kettle to pour, and let go at the gold line. Then make it how she likes it and ring the bell.", note = "MABEL'S TEA\n" .. m.clues.tea .. "\n(don't muck it up!)\nBrenda x" },
			check = function(a)
				if type(a.fill) ~= "number" or a.fill < 0.7 or a.fill > 0.98 then return false end
				return a.sugar == need[1] and (a.lemon == need[3]) and ((need[2] == 1 and a.milk > 0.6) or (need[2] == 0 and a.milk < 0.12))
			end,
		}
	end
	local function fuseTask(m)
		local hard = LEVEL[m.modeName] or 2
		return {
			show = { kind = "fusebox", title = "The fuse box", hint = "Fit the three fuses by size. Then drag the red switch down while the needle is in the green.", zone = ({ 36, 36, 18, 13 })[hard], speed = ({ 1.5, 2.1, 2.2, 2.9 })[hard] },
			check = function(a) return a == "on" end,
		}
	end
	local function valveTask(m)
		return {
			show = { kind = "valve", title = "Shut the gas off", hint = "Grab the wheel and haul it round and round, the way the arrows go. Don't let go!", turns = ({ 3, 4, 4, 6 })[LEVEL[m.modeName]] },
			check = function(a) return a == "done" end,
		}
	end
	local function wiresTask(m)
		local n = m.modeName == "NORMAL" and 4 or 5 -- (that's all the plugs there are)
		local left, right = range(1, n), range(1, n)
		rng:Shuffle(left)
		rng:Shuffle(right)
		return {
			show = { kind = "wires", title = "Cellar fuse board", hint = "Drag every plug across to its twin. The light down here isn't up to much.", left = left, right = right },
			check = function(a)
				if a.zap then return false end
				for i = 1, n do if right[a[i]] ~= left[i] then return false end end
				return true
			end,
		}
	end
	local function codeTask(m)
		return {
			show = { kind = "dial", title = "Grandma's door", hint = "Turn the calls into numbers (the chart is by the stage). Put your finger in a hole and drag it round until it stops.", digits = #m.code },
			check = function(a) return a == m.code end,
		}
	end
	local needleHome
	local function drawDial(m)
		local props = attic:FindFirstChild("Props")
		local needle = props and props:FindFirstChild("DialNeedle")
		if not needle then return end
		needleHome = needleHome or needle:GetPivot()
		needle:PivotTo(needleHome * CFrame.Angles(0, 0, math.rad((m.leverMap[m.lever] - 4) * -40)))
	end
	local function leverTask(m)
		return {
			show = { kind = "lever", title = "Steam lever", hint = m.startCount > 1 and "The marks have rubbed off. Heave the lever, ask whoever is at the attic dial what the needle says, and stop at the number in the old film. Then push the pin in." or "Heave it to the number in the old film, then push the brass pin in to lock it.", notches = 7, at = m.lever, jumbled = m.startCount > 1 },
			live = function(n)
				m.lever = math.clamp(math.floor(n), 1, 7)
				drawDial(m)
			end,
			check = function(n) return m.leverMap[n] == m.dialTarget end,
		}
	end
	local function cageTask(m)
		local shown, list = table.clone(m.balls), {}
		rng:Shuffle(shown)
		for i, b in shown do list[i] = { number = b.number, name = b.name, year = (LEVEL[m.modeName] < 3 or m.rightGrandma) and b.year or nil } end
		return {
			show = { kind = "cage", title = "Load the cage", hint = "Line the balls up on the rail, first winner on the left. Then wind the handle.", balls = list },
			check = function(a)
				if #a ~= #shown then return false end
				for i = 2, #shown do if shown[a[i - 1]].year >= shown[a[i]].year then return false end end
				return true
			end,
		}
	end

	local function pianoTask(m)
		local rounds, last = {}, 0
		for r, long in { 3, 4, 5 } do
			rounds[r] = {}
			for i = 1, long do
				local n
				repeat n = rng:NextInteger(1, 8) until n ~= last
				rounds[r][i], last = n, n
			end
		end
		return {
			show = { kind = "piano", title = "Dot's tune", hint = "Listen to Dot hum it, watch the keys light, then play it back. Three rounds, each one longer.", rounds = rounds },
			check = function(a) return a == "done" end,
		}
	end
	local function teethTask(m)
		return {
			show = { kind = "teeth", title = "Brush your teeth", hint = "Drag the brush over every tooth until it shines. When the mirror steams up, wipe it with your sleeve." },
			check = function(a) return a == "done" end,
		}
	end

	------------------------------------------------------------ BINGO, PLAYED PROPERLY
	local function hasLine(card, called)
		for _, l in LINES do if called[card[l[1]]] and called[card[l[2]]] and called[card[l[3]]] then return true end end
		return false
	end
	local function bingo(m)
		local cards = {}
		local spare = hallSeats()
		for player in m.players do
			cards[player] = Kit.pickFrom(range(1, 30), 9)
			if not Kit.seatOf(player) and #spare > 0 then Kit.sit(player, table.remove(spare)) end
			remote:FireClient(player, "bingo", cards[player])
		end
		-- somebody should get a line about two thirds of the way through
		local order
		for _ = 1, 400 do
			order = Kit.pickFrom(range(1, 30), 16) -- 31 is Dot's, and Grandma's saving it
			local called, first = {}, nil
			for i, number in order do
				called[number] = true
				if not first then for _, card in cards do if hasLine(card, called) then first = i end end end
			end
			if first and first >= 7 and first <= 12 then break end
		end
		local called, winner = {}, nil
		m.onBingo = function(player)
			if winner or not cards[player] then return end
			if hasLine(cards[player], called) then winner = player else remote:FireClient(player, "say", "Grandma", "Not yet, dear. Look again.", 2.5) end
		end
		for _, number in order do
			called[number] = true
			m.called_ = m.called_ or {}
			table.insert(m.called_, number)
			map:SetAttribute("BingoCalled", table.concat(m.called_, ","))
			board(number)
			tell(m, "call", number, CALLS[number])
			local t = os.clock()
			while os.clock() - t < 5.5 and not winner and anyoneLeft(m) do task.wait(0.1) end
			if winner or not anyoneLeft(m) then break end
		end
		m.onBingo = nil
		tell(m, "bingo", nil)
		for player in m.players do Kit.standUp(player) end
		task.wait(0.2)
		return winner
	end

	------------------------------------------------------------ CALLING NUMBERS
	local function callGuest(m)
		local guest = nextGuest(m)
		if not guest then return end
		board(guest.number)
		playAt(m, boardAt(m), Sounds.gavel, 1, 90)
		tell(m, "say", "Grandma?", CALLS[guest.number] .. ". Number " .. guest.number .. ".", 4)
		task.wait(3)
		Kit.setLights("house", false)
		task.wait(0.8)
		takeGuest(guest)
		if not m.blackout then Kit.setLights("house", true) end
		tell(m, "toast", "Number " .. guest.number, "Their chair is empty.")
	end
	local function callPlayer(m, player)
		local info = m.players[player]
		if not info then return end
		board(info.number)
		playAt(m, boardAt(m), Sounds.gavel, 1, 90)
		tell(m, "say", "Grandma?", CALLS[info.number] .. ". Number " .. info.number .. ".", 4)
		for other in m.players do
			if other == player then remote:FireClient(other, "called", info.number, m.rules.visit + 3.4)
			else remote:FireClient(other, "toast", "Number " .. info.number, "That's " .. player.DisplayName .. "!") end
		end
		task.wait(3.4) -- a head start. Not much of one
		local root = rootOf(player)
		if not root or m.players[player] ~= info or not m.calling then return end
		m.calledAt, m.calledUntil, m.called = root.Position, os.clock() + m.rules.visit, player
	end
	Kit.callPlayer = callPlayer
	local function caller(m)
		local last
		task.wait(20)
		while m.running and m.calling do
			if m.mode == "stroll" and not m.called then
				local list = {}
				for player, info in m.players do
					if player ~= last and not (info.role == "Favourite" and rng:NextNumber() < 0.6) then table.insert(list, player) end
					if info.debuffs and info.debuffs.Unlucky then table.insert(list, player) table.insert(list, player) end -- (it's always you)
				end
				if #list == 0 and last and m.players[last] and rng:NextNumber() < 0.7 then list = { last } end
				if #list > 0 then
					last = list[rng:NextInteger(1, #list)]
					callPlayer(m, last)
				end
			end
			task.wait(m.rules.callEvery * rng:NextNumber(0.8, 1.2))
		end
	end

	------------------------------------------------------------ ACT 1: BINGO NIGHT
	local Folk = require(script.Parent:WaitForChild("GrandmaFolk"))(Kit)
	local function everyone(m) local t = {} for p in m.players do table.insert(t, p) end return t end
	local function words(m, key, player)
		local info = player and m.players[player]
		return Folk.fill(Folk.LINES[key], m.clues, info and info.number)
	end

	local function cast(m)
		m.brenda = Folk.standing(m, "Brenda", m.spots.MabelStart.Position, m.spots.GrandmaStart.Position, "pour")
		m.whitlock = Folk.standing(m, "Whitlock", m.spots.Welcome.Position, m.spots.PlayerStart.Position, "sweep")
		local desk, sign = m.spots.Desk, m.spots.SignIn
		m.maureen = Folk.standing(m, "Maureen", desk.Position, sign.Position, "book")
		Folk.populate(m)
		Folk.dancers(m)
	end

	-- a follow spot on whoever's on the stage, from the projection window. (There's nobody up there.) Gives back what to call to turn it off
	local function limelight(m, who)
		local function spot(at)
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Position = "Limelight", true, false, false, false, 1, Vector3.one * 0.2, at
			p.Parent = m.junk
			return p
		end
		local lamp, from, to = spot(Kit.Place.ORIGIN + Vector3.new(0, 26, 72)), spot(Kit.Place.ORIGIN + Vector3.new(0, 20.8, 1)), spot(who.root.Position)
		local l = Instance.new("SpotLight")
		l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows, l.Parent = Enum.NormalId.Front, 19, 60, 2.6, Color3.fromRGB(255, 238, 210), true, lamp
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Parent, a1.Parent = from, to
		for i = 0, 4 do -- (five thin ones, so the edges are soft)
			local b = Instance.new("Beam")
			b.Attachment0, b.Attachment1, b.Width0, b.Width1, b.FaceCamera, b.Segments, b.LightEmission, b.LightInfluence = a0, a1, 0.5 * (1 - i * 0.18), 8 * (1 - i * 0.18), true, 1, 1, 0
			b.Color, b.Transparency, b.Parent = ColorSequence.new(Color3.fromRGB(255, 236, 205)), NumberSequence.new(0.955, 0.982), from
		end
		task.spawn(function()
			while lamp.Parent and who.model.Parent do
				local at = who.root.Position + Vector3.new(0, 1, 0)
				lamp.CFrame, to.Position = CFrame.lookAt(lamp.Position, at), at
				task.wait(0.1)
			end
		end)
		return function() lamp:Destroy() from:Destroy() to:Destroy() end
	end
	-- THE WAYS OUT NOBODY TELLS YOU ABOUT --------------------------------------
	local function endWith(m, key) -- that's that, then
		if m.ending or m.over then return end
		m.ending, m.quit = key, true
	end
	-- don't go in at all: everybody back on the bus, for thirty-one seconds
	local function changedYourMind(m)
		local bus = m.spots["yard.Bus"]
		local on, since, said = {}, nil, 0
		local prompt = Kit.newPrompt(m, bus, "Get back on", "The bus", 1, function(player)
			on[player] = true
			if #Kit.free(m) > 1 then Kit.did(m, player, "got back on the bus") end
		end, 11)
		task.spawn(function()
			while m.running and not m.knocked and not m.ending and anyoneLeft(m) do
				task.wait(0.3)
				local all = 0
				local list = Kit.free(m)
				for _, p in list do
					if on[p] and (rootOf(p).Position - bus.Position).Magnitude > 17 then on[p] = nil end
					if on[p] then all += 1 end
				end
				if all == 0 or all < #list then
					if since then tell(m, "say", "Clive", "Make your minds up!", 3) end
					since, said = nil, 0
					continue
				end
				since = since or os.clock()
				local t = os.clock() - since
				if said == 0 then said = 1 tell(m, "say", "Clive", "Changed your minds? Hang on, then. I'm just finishing my sandwich.", 5)
				elseif said == 1 and t > 15 then said = 2 tell(m, "say", "Clive", "You can still go in, you know. No? ...No. I wouldn't either.", 5)
				elseif t > 31 then endWith(m, "early") end
			end
			prompt:Destroy()
		end)
	end
	-- 3:07 in the morning. You COULD just do as you're told
	local function backToSleep(m)
		local bed, prompts, since = {}, {}, nil
		local ends = os.clock() + 80
		for i = 1, 4 do
			prompts[i] = Kit.newPrompt(m, m.spots["Bed" .. i], "Go back to sleep", "Bed", 1.5, function(player)
				local lie, r = m.spots["Lie" .. i], rootOf(player)
				if not r or bed[player] then return end
				for _, n in bed do if n == i then return end end
				bed[player] = i
				local look = lie.CFrame.LookVector * FLAT
				look = look.Unit
				r.Anchored = true
				player.Character:PivotTo(CFrame.fromMatrix(lie.Position + Vector3.new(0, 0.55, 0), look:Cross(Vector3.yAxis), -look, -Vector3.yAxis))
				m.players[player].safeUntil = os.clock() + 26
				remote:FireClient(player, "say", "", "You shut your eyes tight. Everybody else had better do the same.", 5)
				ends = math.max(ends, os.clock() + 24)
			end, 7)
		end
		task.spawn(function()
			while m.running and not m.ending and anyoneLeft(m) and os.clock() < ends do
				task.wait(0.25)
				local all, here = Kit.free(m), 0
				for _, p in all do if bed[p] then here += 1 end end
				since = #all > 0 and here >= #all and (since or os.clock()) or nil
				if since and os.clock() - since > 7 then endWith(m, "sleep") end
			end
			for _, p in prompts do p:Destroy() end
			if m.ending == "sleep" then return end
			for p, i in bed do
				local r = rootOf(p)
				if r and m.players[p] then r.Anchored = false Kit.moveTo(p, m.spots["Bed" .. i].Position) remote:FireClient(p, "say", "", "It's no good. You can't sleep with everybody creeping about.", 4) end
			end
		end)
	end
	-- somebody to press E at, wherever you like
	local function spotAt(m, x, y, z)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Position = "Here", true, false, false, false, 1, Vector3.one, Kit.Place.at(x, y, z)
		p.Parent = m.junk
		return p
	end
	-- her glasses, in two bits. Mend them, and she might see what she's done
	local function brokenGlasses(m)
		local got = 0
		local function found(player)
			got += 1
			remote:FireClient(player, "read", "Half of her glasses", got == 1 and "One lens, cracked right across.\n\nThe other half must have gone flying. There's a pot of glue in the sewing room." or "That's both halves.\n\nThere's a pot of glue in the sewing room.")
		end
		Kit.placeItem(m, "glassL", Kit.Place.at(-60.5, -40.1, 23.4), { onFirst = found })
		Kit.placeItem(m, "glassR", take(m, rng:NextNumber() < 0.5 and "cellar" or "attic", 1, true)[1], { onFirst = found })
		local pot, have = spotAt(m, 92, 3.6, 128.4), {}
		local put
		put = Kit.newPrompt(m, pot, "Use the glue", "Sewing table", 0.5, function(player)
			local used
			for _, kind in { "glassL", "glassR" } do if not have[kind] and Kit.hasItem(player, kind) then Kit.useUp(player, kind) have[kind], used = true, true end end
			if have.glassL and have.glassR then
				put:Destroy()
				local mend
				mend = Kit.newPrompt(m, pot, "Mend her glasses", "Sewing table", 5, function(who)
					mend:Destroy()
					Kit.giveItem(who, "glasses")
					Kit.countTask(m, who, true, { who })
					tell(m, "toast", "Good as new", who.DisplayName .. " has mended Grandma's glasses.")
					tell(m, "say", "Mr Whitlock (radio)", "You've WHAT? ...Then somebody's got to put them back on her. When she can't bite.", 6)
				end, 8)
			elseif used then remote:FireClient(player, "say", "", "That's one half stuck down. Now where's the other?", 4)
			else remote:FireClient(player, "say", "", "Pins, buttons and a pot of glue. You could mend something, if you had it.", 4) end
		end, 8)
	end
	-- whoever won the bingo has got a present waiting. (Don't)
	local function firstPrize(m)
		local who = m.bingoWinner
		if not who then return end
		local name = who.DisplayName
		local box = Instance.new("Model")
		box.Name = "FirstPrize"
		local base = CFrame.new(Kit.Place.at(3.4, -44, 22))
		local function bit(size, at, colour, material)
			local p = Instance.new("Part")
			p.Size, p.CFrame, p.Color, p.Material = size, base * at, colour, material or Enum.Material.SmoothPlastic
			p.Anchored, p.CanCollide, p.CanQuery = true, false, false
			p.Parent = box
			return p
		end
		local PINK, GOLD = Color3.fromRGB(206, 92, 128), Color3.fromRGB(226, 186, 88)
		local body = bit(Vector3.new(3, 2.2, 3), CFrame.new(0, 1.1, 0), PINK)
		bit(Vector3.new(3.2, 0.5, 3.2), CFrame.new(0, 2.35, 0), PINK:Lerp(Color3.new(1, 1, 1), 0.15))
		bit(Vector3.new(3.24, 2.64, 0.5), CFrame.new(0, 1.32, 0), GOLD, Enum.Material.Fabric)
		bit(Vector3.new(0.5, 2.64, 3.24), CFrame.new(0, 1.32, 0), GOLD, Enum.Material.Fabric)
		for _, s in { -1, 1 } do bit(Vector3.new(1.2, 0.3, 0.6), CFrame.new(s * 0.6, 2.9, 0) * CFrame.Angles(0, 0, s * 0.5), GOLD, Enum.Material.Fabric) end
		local lamp = Instance.new("PointLight")
		lamp.Color, lamp.Range, lamp.Brightness, lamp.Shadows, lamp.Parent = Color3.fromRGB(255, 190, 170), 7, 0.5, false, body
		box.Parent = m.junk
		Kit.newPrompt(m, body, "Read the tag", "A present", 0, function(player)
			if player ~= who then remote:FireClient(player, "read", "A present", "To " .. name .. ".\n\nCONGRATULATIONS! You won the bingo.\n\nCome and collect your prize.\n\n(It isn't yours. Leave it alone.)") return end
			remote:FireClient(player, "read", "A present", "To " .. name .. ".\n\nCONGRATULATIONS! You won the bingo.\n\nOpen it with everybody watching.\nLove, Grandma x")
		end, 8)
		local open = Kit.newPrompt(m, body, "Open your prize", "A present", 3, function(player)
			if player ~= who then remote:FireClient(player, "say", "", "It isn't yours.", 2.5) return end
			for _, p in Kit.free(m) do if (rootOf(p).Position - body.Position).Magnitude > 18 then remote:FireClient(player, "say", "", "Not yet. EVERYBODY has to be here to see.", 3.5) return end end
			m.prizeFor = player
			endWith(m, "winner")
		end, 8)
		open.KeyboardKeyCode, open.GamepadKeyCode, open.UIOffset = Enum.KeyCode.R, Enum.KeyCode.ButtonY, Vector2.new(0, 62)
	end

	local function act1(m)
		local g, clues = m.grandma, m.clues
		m.mode = "stare"
		cast(m)
		local brenda, whitlock, maureen = m.brenda, m.whitlock, m.maureen
		if Kit.rideIn and not workspace:GetAttribute("GrandmaNoRide") then Kit.rideIn(m) end
		Kit.time(18 * 60 + 31, 18 * 60 + 57, 11)
		tell(m, "act", 1, "Bingo Night")
		if not anyoneLeft(m) then return false end
		tell(m, "music", "hall")
		map:SetAttribute("Storm", true) -- it's chucking it down
		-- the front door is shut. Knock
		whitlock.put(m.spots.Welcome.Position, m.spots["yard.Knock"].Position)
		changedYourMind(m)
		if not job(m, { text = "Knock on the front door", names = { "yard.Knock" }, action = "Knock", object = "Front door", hold = 0.6, did = false, hint = "The front door is by" }) then return false end
		m.knocked = true
		for i = 1, 3 do playAt(m, m.spots["yard.Knock"].Position, Sounds.gavel, 0.9, 60) task.wait(0.35) end
		task.wait(1.2)
		unlock("FrontDoor", true)
		playAt(m, m.spots["yard.Knock"].Position, Sounds.creak, 1.2, 60)
		task.wait(0.8)
		Kit.talkAll(m, whitlock, "Mr Whitlock", words(m, "door"))
		if not Kit.gather(m, { text = "Get inside out of the rain", spot = "GatherFoyer", radius = 16 }) then return false end
		Kit.closeDoor("FrontDoor", true)
		Kit.lockDoor("FrontDoor", true)
		Kit.shakeAt(m, m.spots.WayOut.Position, 0.35, 40)
		task.delay(3, function() -- and off it goes, without you
			if not m.running or not Kit.busHere then return end
			playAt(m, m.spots["yard.Bus"].Position, Sounds.hiss, 1, 140)
			playAt(m, m.spots["yard.Bus"].Position, Sounds.engine, 1.6, 160)
			Kit.busHere(false)
			tell(m, "say", "", "Outside, the bus drives away.", 4)
		end)
		task.spawn(Kit.walkTo, whitlock, m.spots.GatherFoyer.Position + Vector3.new(9, 0, -6), 6, m.spots.PlayerStart.Position)
		if not job(m, { text = "Sign in with Maureen at the desk", names = { "SignIn" }, action = "Sign in", object = "Maureen", hold = 0.3, each = true, did = "signed in", goal = "talk",
			onDone = function(_, player) Kit.talk(m, player, maureen, "Maureen", words(m, "maureen", player)) end }) then return false end
		task.wait(1)
		Kit.talkAll(m, g, "Grandma", Folk.fill({ { "HELLO, my dears! Look how little you all are!", "happy" }, { "I'm Mabel, but everybody calls me Grandma. Make yourselves useful and you'll get a biscuit.", "happy" }, { "Have a good look at me. So you'll know me again.", "wrong" } }, clues))

		local who = { { brenda, "Brenda", "brenda" }, { nil, "Mr Whitlock", "whitlock" }, { m.reg.npc, "Reg", "reg" }, { m.dot.npc, "Dot", "dot" } }
		who[2][1] = whitlock
		if not together(m, {
			function()
				job(m, { text = "Say hello to everyone", names = { brenda.root, whitlock.root, m.reg.npc.root, m.dot.npc.root }, action = "Talk", objects = { "Brenda", "Mr Whitlock", "Reg", "Dot" }, reach = 9, noHint = true, did = false,
					onDone = function(_, player, i)
						Kit.talk(m, player, who[i][1], who[i][2], words(m, who[i][3], player))
						if i == 1 then Kit.note(m, "How Grandma takes her tea", "Brenda says: " .. clues.tea .. ".", player)
						elseif i == 3 then Kit.note(m, "Her cat", "Reg says it's called " .. clues.cat .. ".", player) end
					end })
			end,
			function()
				Kit.placeItem(m, "milk", "Milk", { required = true })
				Kit.placeItem(m, "sugar", "Sugar", { required = true })
				if not Kit.twoHands(m, { text = "Reach the biscuit tin", spot = "BiscuitShelf", action = "Give a leg-up", object = "Top shelf", hold = 3, solo = 9, soloText = "Drag the stool over", did = "got the biscuit tin down" }) then return end
				Kit.placeItem(m, "biscuits", m.spots.BiscuitShelf.Position + Vector3.new(0, 1, 0), { required = true })
				local wanted = { "milk", "sugar", "biscuits" }
				if not job(m, { text = "Bring milk, sugar and biscuits to the kettle", names = { "Kettle" }, times = 3, action = "Put down", object = "Kettle", noHint = true, did = false, goal = "bring",
					allowed = function(player)
						for i, kind in wanted do if Kit.hasItem(player, kind) then table.remove(wanted, i) Kit.useUp(player, kind) return true end end
						return false, "Bring the milk, the sugar or the biscuits here."
					end }) then return end
				if not job(m, { text = "Make Grandma's tea", names = { "Kettle" }, action = "Make tea", object = "Kettle", task = function() return teaTask(m) end,
					onDone = function(_, player) playAt(m, m.spots.Kettle.Position, Sounds.hiss, 0.5, 40) Kit.giveItem(player, "tea") end }) then return end
				local drinker
				if not job(m, { text = "Take Grandma her tea (walk, don't spill it)", names = { g.root }, action = "Give tea", object = "Grandma", hold = 0.4, reach = 9, need = "tea", noHint = true, onDone = function(_, player) drinker = player end }) then return end
				if drinker then Kit.talk(m, drinker, g, "Grandma", words(m, "gran")) end
			end,
			function()
				if not job(m, { text = "Label the jars in the kitchen", names = { "Jars" }, action = "Sort", object = "Sweet jars", task = jarsTask }) then return end
				tell(m, "say", "Brenda", "PERFECT! Leave the butterscotch. Nobody's allowed in the butterscotch!", 5)
			end,
			function() Kit.heavy(m, { kind = "cage", from = "HeavyStart", to = "HeavyGoal", text = "Carry the bingo cage to the stage (two of you)" }) end,
			function()
				-- six guests call you over for a card
				local list = {}
				for _, guest in m.guests do if guest ~= m.dot and guest ~= m.reg and guest.npc.seat and guest.npc.act ~= "doze" then table.insert(list, guest) end end
				list = Kit.pickFrom(list, 6)
				local names, people = {}, {}
				for i, guest in list do
					names[i], people[i] = guest.npc.root, "Card, please!"
					guest.npc.model:SetAttribute("Calling", true)
					if guest.natter then guest.natter.Enabled = false end
				end
				job(m, { text = "Hand out bingo cards to whoever's calling you", names = names, action = "Give a card", objects = people, hold = 0.3, reach = 7, did = false, noHint = true, goal = "bring",
					onDone = function(_, player, i)
						local guest = list[i]
						guest.npc.model:SetAttribute("Calling", nil)
						local seat = guest.npc.seat
						if seat then Kit.makeItem(m, "card", seat.Position + seat.CFrame.LookVector * 2.1 + Vector3.new(0, 1.35, 0)) end
						Kit.talk(m, player, guest.npc, "Guest", Folk.CARDS[i])
						if guest.natter then guest.natter.Enabled = true end
					end })
			end,
			function()
				if not job(m, { text = "Play Dot's tune on the piano", names = { "Piano" }, action = "Play", object = "Piano", task = function() return pianoTask(m) end, hint = "The piano is in" }) then return end
				tell(m, "say", "Dot", "OOH! That's it! That's the one they played the night I was born!", 5)
			end,
		}) then return false end

		-- there's still time before eyes down (GrandmaExplore)
		m.mode = "stroll"
		map:SetAttribute("Weird", 0.25) -- how wrong her smile can go: 0 to 1 (Client.GrandmaFaces)
		if not Kit.lookRound(m) then return false end
		map:SetAttribute("Weird", 0.45)
		if m.band then m.band:Destroy() m.band = nil end
		if not Kit.gather(m, { text = "Everybody sit down at a table", seated = function(_, seat) return seat:GetAttribute("Table") ~= nil end }) then return false end
		m.mode = "stare"
		Kit.grandmaGo(m, m.spots.CallerSpot.Position, m.spots.PlayerStart.Position, 9)
		tell(m, "music", "bingo")
		Kit.time(19 * 60, 20 * 60 + 55, 1.6) -- seven o'clock. Eyes down
		playAt(m, m.spots.CallerSpot.Position, Sounds.gavel, 0.5, 120)
		local lightsOff = limelight(m, g)
		m.called_ = {}
		map:SetAttribute("BingoCalled", "")
		board("EYES DOWN")
		say(m, "Grandma", "EYES DOWN, everybody! Click a number when I call it. Three in a row, shout BINGO!", 5.5)
		local winner = bingo(m)
		if not anyoneLeft(m) then return false end
		m.bingoWinner = winner
		if winner then
			Data.add(winner, Config.Pay.bingo * m.rules.reward)
			remote:FireClient(winner, "toast", "House!", "+" .. math.floor(Config.Pay.bingo * m.rules.reward) .. " Buttons")
			say(m, "Grandma", "HOUSE! Well done, " .. winner.DisplayName .. ". What nice sharp eyes you have.", 5)
		end
		say(m, "Grandma", "One more for luck. Get up and run. THIRTY-ONE!", 4.5)
		board(31)
		say(m, "Dot", "THAT'S ME! I've won! I TOLD you I would!", 3.5)
		say(m, "Grandma", "So you have, Dot. Come along with me. Your prize is downstairs.", 4.5)
		tell(m, "music", "none")
		lightsOff()
		map:SetAttribute("Weird", 0.7)
		if m.dot.natter then m.dot.natter:Destroy() end
		local dot = m.dot.npc
		if dot.seat then
			local seat = dot.seat
			local back = seat.Position - seat.CFrame.LookVector * 1.8
			dot.put(Vector3.new(back.X, Kit.Place.ORIGIN.Y, back.Z), m.spots.GrandmaCorner.Position)
		end
		task.spawn(Kit.walkTo, dot, m.spots.GrandmaCorner.Position, 5)
		task.spawn(Kit.grandmaGo, m, m.spots.GrandmaCorner.Position + Vector3.new(3, 0, 0), m.spots.PlayerStart.Position, 6)
		task.wait(4)
		say(m, "Reg", "They never come back up, you know. The winners.", 4.5)
		return anyoneLeft(m)
	end

	------------------------------------------------------------ THE NIGHT: everybody goes home, and you don't
	-- the old playground game. She turns her back and hums; creep up and touch her. Move while she's looking and back you go
	local function footsteps(m)
		local g = m.grandma
		local start, gran = m.spots.FootStart.Position, m.spots.FootGran.Position
		local away = gran + (gran - start)
		m.scripted, m.mode = true, "idle"
		Kit.stopWalking(g)
		local lamps = {}
		for _, at in { gran, start, (gran + start) / 2 } do
			local p = Instance.new("Part")
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency = true, false, false, false, 1
			p.Size, p.Position, p.Parent = Vector3.one, at + Vector3.new(0, 11, 0), m.junk
			local l = Instance.new("SpotLight")
			l.Face, l.Angle, l.Range, l.Brightness, l.Shadows, l.Color = Enum.NormalId.Bottom, 85, 22, 1.6, true, Color3.fromRGB(190, 205, 255)
			l.Parent = p
			table.insert(lamps, l)
		end
		local key = lamps[1].Parent:Clone() -- and one that shines on HER, wherever she's got to
		local keyLight = key:FindFirstChildOfClass("SpotLight")
		keyLight.Face, keyLight.Angle, keyLight.Range, keyLight.Brightness = Enum.NormalId.Front, 44, 30, 2.1
		table.insert(lamps, keyLight)
		key.Parent = m.junk
		local function lightHer() key.CFrame = CFrame.lookAt(gran + (start - gran).Unit * 8 + Vector3.new(0, 10, 0), gran + Vector3.new(0, 4.4, 0)) end
		lightHer()
		g.put(gran, start) -- facing you while she tells you the rules
		local function startSpot(i) return start + (gran - start).Unit:Cross(Vector3.yAxis) * (i - 2.5) * 2.6 end
		for i, player in everyone(m) do
			Kit.standUp(player)
			task.spawn(Kit.moveTo, player, startSpot(i), gran)
		end
		Kit.talkAll(m, g, "Grandma", {
			{ "Now then. Too dark for bingo... so we'll play a GAME! I love games.", "happy" },
			{ "Grandmother's Footsteps! I turn my back. You creep up and tap me on the shoulder.", "happy" },
			{ "If I see you move, back to the start. I see VERY well.", "wrong" },
		})
		if not anyoneLeft(m) then return false end
		g.put(gran, away)
		local line = Kit.addLine(m, "Grandmother's Footsteps: creep up and tap her shoulder. FREEZE when she turns!", 1)
		Kit.goal(g.root, "go", "Grandma")
		local began, turns, won = os.clock(), 0, nil
		local looking = false
		while anyoneLeft(m) and not won and os.clock() - began < 180 do
			-- back turned, humming
			looking = false
			tell(m, "say", "Grandma", "Hmm hm-hm... hmmm...", 2)
			local ends = os.clock() + rng:NextNumber(1.7, 4.8) - math.min(turns, 6) * 0.13
			local function reached()
				for player in m.players do
					local r = rootOf(player)
					if r and ((r.Position - g.root.Position) * FLAT).Magnitude < 4.5 then return player end
				end
				return nil
			end
			while os.clock() < ends and not won do won = reached() task.wait(0.1) end
			if won then break end
			turns += 1
			-- a breath of warning, and then she turns
			g.gasp:Play()
			tell(m, "shake", 0.15, 0.4)
			if turns > 2 and rng:NextNumber() < 0.28 then -- she only half turns. Then she hums again
				g.model:SetAttribute("LookAt", (next(m.players) or {}).UserId)
				task.wait(0.5)
				g.model:SetAttribute("LookAt", nil)
				tell(m, "say", "Grandma", "Hmm hm-hm... I heard a floorboard...", 1.8)
				task.wait(rng:NextNumber(0.7, 1.5))
				g.gasp:Play()
			end
			task.wait(turns >= 5 and 0.4 or turns >= 3 and 0.5 or 0.62)
			if turns == 3 then -- she's nearer than she was
				gran = gran + (start - gran).Unit * 7
				g.put(gran, away)
				lightHer()
				tell(m, "stinger")
			end
			local someone = next(m.players)
			if turns == 2 then -- only her head comes round
				g.model:SetAttribute("LookAt", someone and someone.UserId)
				task.wait(0.35)
			else
				g.put(gran, start)
				if turns >= 4 then g.model:SetAttribute("LookAt", someone and someone.UserId) g.neck(0.15, 22) end
			end
			g.model:SetAttribute("Face", turns >= 4 and "wrong" or "tight") -- (GrandmaFaces)
			playAt(m, gran, Sounds.creak, 1, 70)
			looking = true
			local was = {}
			for player in m.players do local r = rootOf(player) if r then was[player] = r.Position end end
			task.wait(0.25) -- time to stop
			for player in m.players do local r = rootOf(player) if r then was[player] = r.Position end end
			local till = os.clock() + rng:NextNumber(1.6, 3.2)
			while os.clock() < till and anyoneLeft(m) do
				task.wait(0.15)
				for i, player in everyone(m) do
					local r = rootOf(player)
					if r and was[player] then
						if ((r.Position - was[player]) * FLAT).Magnitude > 0.35 then
							remote:FireClient(player, "say", "Grandma", "I SAW you! Back you go!", 2.5)
							remote:FireClient(player, "shake", 0.5, 0.5)
							playAt(m, r.Position, Sounds.gavel, 0.8, 40)
							Kit.moveTo(player, startSpot(i), gran)
							task.wait()
							r = rootOf(player)
						end
						was[player] = r and r.Position
					end
				end
			end
			g.model:SetAttribute("LookAt", nil)
			g.model:SetAttribute("Face", nil)
			g.neck(0, 0)
			g.put(gran, away)
		end
		Kit.ungoal(g.root)
		Kit.dropLine(m, line)
		for _, l in lamps do l.Parent:Destroy() end
		if not anyoneLeft(m) then return false end
		g.put(gran, start)
		if won then
			say(m, "Grandma", "OH! You got me, " .. won.DisplayName .. "! What quick little feet you've got. I must remember that.", 4.5)
			Data.add(won, 25 * m.rules.reward)
		else
			say(m, "Grandma", "Oh, I'll let you win. Just this once. I've ALL night.", 4.5)
		end
		m.scripted = false
		return true
	end

	local function brushTeeth(m)
		Kit.time(22 * 60 + 40, 22 * 60 + 58)
		unlock("CloakToilets")
		Kit.setRoomLights("LO", true)
		Kit.setRoomLights("GE", true)
		say(m, "Grandma", "Now, teeth! Nobody sleeps under MY roof with sticky teeth. Ladies and gents, off you pop.", 5.5)
		m.scripted = true
		m.grandma.put(m.spots.Welcome.Position, m.spots.PlayerStart.Position)
		return job(m, { text = "Brush your teeth", names = { "Basin1", "Basin2", "Basin3", "Basin4" }, action = "Brush teeth", object = "Basin", each = true, did = "brushed their teeth", hint = "The basins are in",
			task = function() return teethTask(m) end, onDone = function(_, player)
				remote:FireClient(player, "say", "Grandma?", "Good. Nice. Clean. Teeth.", 3)
				if Kit.standBehind(m, m.grandma, player, 5) then Kit.frightRemote:FireClient(player, "behind", m.grandma.model, nil, true)
				else
					remote:FireClient(player, "shake", 0.7, 0.8)
					remote:FireClient(player, "stinger")
				end
			end })
	end

	-- the rocking chair in the nursery: theirs if the map has one, ours if it hasn't
	local function nightChair(m)
		local spot = m.spots.NightChair
		local shows = spot:FindFirstChild("Shows")
		local chair = shows and shows.Value
		if not chair then
			chair = Instance.new("Model")
			chair.Name = "RockingChair"
			local base = CFrame.lookAlong(spot.Position, spot.CFrame.LookVector)
			local function bit(size, cf, colour)
				local p = Instance.new("Part")
				p.Size, p.CFrame, p.Color, p.Material = size, base * cf, colour or Color3.fromRGB(86, 54, 36), Enum.Material.Wood
				p.Anchored, p.CanCollide, p.CanQuery = true, false, false
				p.Parent = chair
			end
			bit(Vector3.new(2.4, 0.3, 2.2), CFrame.new(0, 1.4, 0))
			bit(Vector3.new(2.4, 3, 0.3), CFrame.new(0, 3, 1.1) * CFrame.Angles(0.15, 0, 0))
			for _, x in { -1.1, 1.1 } do
				bit(Vector3.new(0.25, 1.3, 0.25), CFrame.new(x, 0.75, -0.9))
				bit(Vector3.new(0.25, 1.3, 0.25), CFrame.new(x, 0.75, 0.9))
				bit(Vector3.new(0.3, 0.25, 3.4), CFrame.new(x, 0.15, 0))
				bit(Vector3.new(0.3, 0.25, 2), CFrame.new(x, 2.3, 0.1))
			end
			bit(Vector3.new(2.1, 0.2, 1.9), CFrame.new(0, 1.65, 0), Color3.fromRGB(150, 50, 60))
			chair.Parent = m.junk
		end
		return chair
	end
	local function bedtime(m)
		m.scripted = true
		unlock("OfficeNursery", true)
		Kit.setRoomLights("NU", true)
		local g, chair = m.grandma, nightChair(m)
		local spot = m.spots.NightChair
		local seat = Instance.new("Seat")
		seat.Name, seat.Size, seat.Transparency, seat.Anchored, seat.CanCollide, seat.Disabled = "Sit", Vector3.new(1.6, 0.2, 1.4), 1, true, false, true
		seat.CFrame = CFrame.lookAlong(spot.Position + Vector3.new(0, 1.7, 0), spot.CFrame.LookVector)
		seat.Parent = m.junk
		g.sit(seat)
		-- a candle's worth of light on her face, so you can see her watching
		local function glow(offset, colour, bright, range)
			local p = Instance.new("Part")
			p.Name, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size = "Glow", true, false, false, false, 1, Vector3.one
			p.Position = spot.Position + spot.CFrame:VectorToWorldSpace(offset)
			local l = Instance.new("PointLight")
			l.Color, l.Brightness, l.Range, l.Shadows = colour, bright, range, false
			l.Parent, p.Parent = p, m.junk
			return p
		end
		local candle = glow(Vector3.new(1.6, 5.2, -3.4), Color3.fromRGB(255, 176, 104), 1.1, 9)
		say(m, "Grandma", "Bedtime, my lambs! Everybody pick a bed. I'll sit right here. ALL night.", 5)
		local inBed, prompts = {}, {}
		local line = Kit.addLine(m, "Get into bed", 1)
		for i = 1, 4 do
			local bed = m.spots["Bed" .. i]
			Kit.goal(bed, "use", "Bed")
			prompts[i] = Kit.newPrompt(m, bed, "Lie down", "Bed", 0.4, function(player)
				if inBed[player] or prompts[i]:GetAttribute("Taken") then return end
				local lie, r = m.spots["Lie" .. i], rootOf(player)
				if not r then return end
				prompts[i]:SetAttribute("Taken", true)
				prompts[i].Enabled = false
				Kit.ungoal(bed)
				inBed[player] = i
				Kit.standUp(player)
				local look = lie.CFrame.LookVector
				look = Vector3.new(look.X, 0, look.Z).Unit
				-- flat on your back, head on the pillow, looking at the ceiling
				local right = look:Cross(Vector3.yAxis)
				r.Anchored = true
				player.Character:PivotTo(CFrame.fromMatrix(lie.Position + Vector3.new(0, 0.55, 0), right, -look, -Vector3.yAxis))
				remote:FireClient(player, "face", m.spots.NightChair.Position) -- so you can see her sitting there
				remote:FireClient(player, "say", "", "The blankets are very heavy. They smell of lavender.", 4)
			end, 7)
		end
		local started = os.clock()
		while anyoneLeft(m) and os.clock() - started < 60 do
			local n, all = 0, 0
			for player in m.players do all += 1 if inBed[player] then n += 1 end end
			line.done, line.need = n, math.max(all, 1)
			Kit.showJobs(m)
			if all > 0 and n >= all then break end
			task.wait(0.3)
		end
		for i, p in prompts do p:Destroy() Kit.ungoal(m.spots["Bed" .. i]) end
		Kit.dropLine(m, line)
		if not anyoneLeft(m) then return false end
		tell(m, "music", "none")
		Kit.setRoomLights("NU", false)
		Kit.film(m, "bedtime", { gran = g.model, spot = spot }, 25)
		if not anyoneLeft(m) then return false end
		-- 3:07
		candle:Destroy()
		g.model:SetAttribute("Face", nil)
		g.model:SetAttribute("LookAt", nil)
		g.model:SetAttribute("FullTurn", nil)
		g.sit(nil)
		g.put(m.spots.Patrol7.Position)
		seat:Destroy()
		Kit.time(3 * 60 + 7, 3 * 60 + 29, 30)
		map:SetAttribute("Night", true)
		map:SetAttribute("Weird", 1)
		Kit.lockDoor("OfficeNursery", false)
		Kit.openDoor("OfficeNursery")
		for player, i in inBed do
			local r = rootOf(player)
			if r then r.Anchored = false Kit.moveTo(player, m.spots["Bed" .. i].Position, m.spots.NightChair.Position) end
		end
		tell(m, "card", "", "3:07 AM", "")
		task.wait(2.5)
		tell(m, "fade", false)
		-- her chair's empty. It's still rocking (Client.GrandmaAmbient does that, all night). A bit of moon so you can see it
		local moon = Instance.new("Part")
		moon.Anchored, moon.CanCollide, moon.CanQuery, moon.CanTouch, moon.Transparency, moon.Size = true, false, false, false, 1, Vector3.one
		moon.CFrame = CFrame.lookAt(spot.Position + spot.CFrame:VectorToWorldSpace(Vector3.new(1, 12, -4)), spot.Position + Vector3.new(0, 1, 0))
		glow(Vector3.new(0, 4, -3.6), Color3.fromRGB(120, 150, 230), 0.5, 9)
		local beam = Instance.new("SpotLight")
		beam.Face, beam.Angle, beam.Range, beam.Brightness, beam.Color, beam.Shadows = Enum.NormalId.Front, 46, 22, 2.6, Color3.fromRGB(150, 176, 240), true
		beam.Parent, moon.Parent = moon, m.junk
		playAt(m, spot.Position, Sounds.creak, 1.4, 60)
		task.wait(1.5)
		tell(m, "say", "", "Her chair is empty. It's still rocking.", 4)
		m.scripted = false
		return true
	end

	------------------------------------------------------------ THE LAST COACH: it's full
	local function lastCoach(m)
		tell(m, "fade", true)
		task.wait(0.7)
		local coach, g, w = Kit.coachHere(true), m.grandma, m.whitlock
		local runners = Folk.allAboard(m, coach)
		local clive = Folk.standing(m, "Clive", m.spots["yard.GoneHome"].Position, coach.DoorSpot.Position)
		clive.sit(coach.Driver)
		clive.model:SetAttribute("OnCoach", true)
		clive.model:SetAttribute("SitStyle", "paper")
		if w then w.put(m.spots["yard.Knock"].Position + Vector3.new(-40, 0, -30), coach.DoorSpot.Position) end
		Kit.stopWalking(g)
		g.put(m.spots.GrandmaCorner.Position)
		Kit.lockDoor("FrontDoor", false)
		Kit.openDoor("FrontDoor")
		Kit.ready(m, coach.DoorSpot.Position, 2.5)
		tell(m, "music", "none")
		Kit.film(m, "coach", { coach = coach, clive = clive.model, whitlock = w and w.model, gran = g.model, runners = runners }, 83, {
			{ 0.4, function() tell(m, "fade", false) end },
			{ 45, function() Kit.closeDoor("FrontDoor") g.put(m.spots.WayOut.Position + Vector3.new(0, 0, -3.4), m.spots["yard.GoneHome"].Position) end },
			{ 66.6, function() Kit.openDoor("FrontDoor") end }, -- (nobody's touched it)
		})
		tell(m, "fade", false)
		m.whitlock = nil
		if w then w.model:Destroy() end
		Folk.coachGone(m)
		Kit.coachHere(false)
		g.put(m.spots.FootGran.Position, m.spots.FootStart.Position)
		if not anyoneLeft(m) then return false end
		-- and you're inside, and it's shut behind you
		moveEveryone(m, "GatherFoyer", m.spots.PlayerStart.Position + Vector3.new(0, 0, 40))
		Kit.closeDoor("FrontDoor", true)
		Kit.lockDoor("FrontDoor", true)
		tell(m, "music", "uneasy")
		task.wait(1)
		return true
	end

	local function stayTheNight(m)
		tell(m, "music", "uneasy")
		m.mode = "stare"
		task.wait(2)
		lightning()
		tell(m, "shake", 0.9, 1.4)
		task.wait(0.5)
		map:SetAttribute("BingoNow", "")
		Kit.time(21 * 60 + 31, 21 * 60 + 50)
		Kit.setLights("house", false)
		tell(m, "stinger")
		for player in m.players do Kit.standUp(player) end
		tell(m, "say", "Brenda", "Ooh! That's the lights! Coats on, everybody. The coach is here. We're off HOME!", 4)
		if not lastCoach(m) then return false end
		map:SetAttribute("Weird", 0.9)
		Kit.shakeAt(m, m.spots.WayOut.Position, 0.7, 120)
		playAt(m, m.spots.WayOut.Position, Sounds.door, 2, 200)
		task.wait(1.5)
		Kit.grandmaGo(m, m.spots.FootGran.Position, m.spots.FootStart.Position, 8)
		if not footsteps(m) then return false end
		if not brushTeeth(m) then return false end
		return bedtime(m)
	end

	------------------------------------------------------------ ACT 2: THE NUMBERS MEAN SOMETHING
	local function openUp(m) -- wardrobes, torches and secrets, from here to the end
		if m.opened then return end
		m.opened = true
		for area in Kit.AREAS do Kit.addHidingSpots(m, area) end
		m.torches = true
		Kit.giveTorches(m)
		placeSecrets(m)
		local bits = take(m, "house", ({ 6, 5, 4, 2 })[LEVEL[m.modeName]], true)
		for _, area in { "attic", "yard" } do for _, at in take(m, area, 1, true) do table.insert(bits, at) end end
		Kit.scatter(m, bits)
		task.spawn(Kit.layTraps, m, { house = true, attic = true })
		Kit.newPrompt(m, m.spots.Chart, "Read", "Caller's chart", 0, function(player)
			local list = {}
			for i = 1, 9 do table.insert(list, i .. "   " .. CALLS[i]) end
			remote:FireClient(player, "read", "The caller's chart", table.concat(list, "\n"))
		end)
		Kit.newPrompt(m, m.spots.RoomBiscuits, "Eat one", "Plate of biscuits", 0.8, function(player)
			if m.players[player].biscuit then return end
			m.players[player].biscuit = true
			remote:FireClient(player, "say", "", "It crunches like a button. You feel very, very welcome here.", 5)
		end)
	end

	-- one of her inhalers is lying about after three in the morning
	local function placeInhaler(m)
		if m.inhaler then return end
		local spots = { "Inhaler1", "Inhaler2", "Inhaler3" }
		rng:Shuffle(spots)
		for _, name in spots do
			if m.spots[name] and Kit.reachable(m, m.spots[name].Position) then
				m.inhaler = Kit.placeItem(m, "inhaler", name, { onFirst = function(player)
					tell(m, "toast", "Grandma's inhaler", player.DisplayName .. " has it. Puff it at her (F) when she's close.")
				end })
				return
			end
		end
	end

	local function act2(m)
		local rules = m.rules
		if workspace:GetAttribute("GrandmaNight") then Kit.time(3 * 60 + 7, 3 * 60 + 29, 30) end
		tell(m, "act", 2, "Stay the Night")
		if not workspace:GetAttribute("GrandmaNight") then
			if not stayTheNight(m) then return false end
		end
		if not anyoneLeft(m) then return false end
		map:SetAttribute("Night", true)
		map:SetAttribute("Weird", 1)
		tell(m, "music", "uneasy")
		m.mode = "stare"
		m.blackout = true
		Kit.setLights("house", false)
		openUp(m)
		placeInhaler(m)
		if not workspace:GetAttribute("GrandmaNight") or not RunService:IsStudio() then backToSleep(m) end
		say(m, "Mr Whitlock (radio)", "Psst! It's Whitlock, on the radio. I never got past the gate. Listen. There are three spare fuses about.", 7)
		say(m, "Mr Whitlock (radio)", "Find a torch, get them in the fuse box in the store room. And stay OUT of her way.", 5.5)
		m.mode = "stroll"
		if m.grandma then m.grandma.put(m.spots.Patrol7.Position) end
		m.mode = "stroll"
		for _, at in take(m, "house", 3) do Kit.placeItem(m, "fuse", at, { name = "Spare fuse", required = true }) end
		if not job(m, { text = "Carry three fuses to the fuse box", names = { "FuseBox" }, times = 3, need = "fuse", action = "Put in fuse", object = "Fuse box", hint = "The fuse box is in" }) then return false end
		local fixer
		if not job(m, { text = "Fix the fuse box", names = { "FuseBox" }, action = "Fix", object = "Fuse box", task = function() return fuseTask(m) end, hint = "The fuse box is in", onDone = function(_, player) fixer = player end }) then return false end
		m.blackout = false
		-- the lights come on, and guess who's been standing there
		m.scripted = true
		Kit.stopWalking(m.grandma)
		task.wait(0.9)
		m.grandma.neck(0.1, 9)
		if fixer and Kit.standBehind(m, m.grandma, fixer, 5.6) then Kit.frightRemote:FireClient(fixer, "behind", m.grandma.model, nil, true) end
		Kit.setLights("house", true)
		playAt(m, m.spots.FuseBox.Position, Sounds.gavel, 1, 90)
		task.wait(1)
		say(m, "Grandma?", "There we are. Now, where did I get to? Oh yes. NUMBERS.", 4.5)
		m.scripted = false
		say(m, "Mr Whitlock (radio)", "Whitlock again. When she calls a number, that person goes missing.", 7)
		say(m, "Mr Whitlock (radio)", "So if she calls YOURS, get in a wardrobe and don't breathe.", 5)
		m.calling = true
		task.spawn(caller, m)
		unlock("CellarDoor")

		-- how the steam door is set: worked out now, because the number it needs is in the old film upstairs
		m.leverMap = range(1, 7)
		if m.startCount > 1 then rng:Shuffle(m.leverMap) end
		m.lever = rng:NextInteger(1, 7)
		repeat m.dialTarget = rng:NextInteger(1, 7) until m.dialTarget ~= m.leverMap[m.lever]
		drawDial(m)

		local places = { "1st", "2nd", "3rd", "4th" }
		if not together(m, {
			function() Kit.oldFilm(m) end, -- (GrandmaExplore)
			function() -- the notes, the code, and Grandma's room
				local digits, boxes = Kit.pickFrom(range(1, 9), rules.notes), {}
				m.code = table.concat(digits)
				for i = 1, #digits do boxes[i] = { places[i], "?" } end
				tell(m, "boxes", boxes)
				if not job(m, { text = "Find the torn notes", names = take(m, "house", rules.notes), action = "Read", object = "Torn note", hold = 0.3, item = "note", required = true, onDone = function(_, player, i)
					boxes[i] = { places[i], CALLS[digits[i]] }
					tell(m, "boxes", boxes)
					Kit.note(m, "Torn note: the " .. places[i], "For my door. The " .. places[i] .. " one is...  " .. CALLS[digits[i]], player)
				end }) then return end
				if not job(m, { text = "Work out the code for Grandma's door", names = { "GrandmaDoor" }, action = "Dial the code", object = "Grandma's room", task = function() return codeTask(m) end, hint = "The chart by the stage turns words into numbers. The door's in" }) then return end
				tell(m, "boxes", nil)
				unlock("GrandmaDoor", true)
				unlock("SewingDoor")
				playAt(m, m.spots.GrandmaDoor.Position, Sounds.door, 1.2, 80)
				job(m, { text = "Search Grandma's room", names = { "RoomWall", "RoomTrunk", "RoomJars" }, action = "Look at", objects = { "The photos", "Old trunk", "Jars" }, hold = 0.4, onDone = function(_, player, i)
					if i == 1 then remote:FireClient(player, "read", "The photos", "Thirty-two frames. Thirty-one faces.\n\nThe last frame says YOU.")
					elseif i == 3 then remote:FireClient(player, "read", "The jars", "Buttons. Hundreds of them.\n\nEvery jar has a name on it.")
					else
						openAttic()
						tell(m, "toast", "The attic key", "The attic doors are unlocked.")
					end
				end })
			end,
			function() -- the butterscotch, and the garden
				if not job(m, { text = "Look in the butterscotch jar", names = { "Butterscotch" }, action = "Open", object = "Butterscotch", hold = 1, onDone = function(_, player)
					remote:FireClient(player, "read", "The butterscotch jar", "They're not butterscotch.\n\nThey're buttons. One from every coat. And there's a key at the bottom.")
					Kit.giveItem(player, "backkey")
				end }) then return end
				tell(m, "toast", "The back door key", "The back door is at the end of the backstage corridor.")
				if not job(m, { text = "Unlock the back door", names = { "BackDoor" }, action = "Unlock", object = "Back door", hold = 1, need = "backkey" }) then return end
				unlock("BackDoor", true)
				m.open.yard = true
				playAt(m, m.spots.BackDoor.Position, Sounds.door, 1.2, 80)
				job(m, { text = "Look round the shed", names = { "yard.Lever" }, action = "Look at", object = "Steam lever", hold = 0.4, onDone = function(_, player)
					remote:FireClient(player, "read", "A label on the lever", "STEAM. Opens the lower door.\n\nMatch it to the dial in the attic, or it won't budge.")
				end })
			end,
			function() -- the cellar lights
				job(m, { text = "Fix the lights in the cellar", names = { "cellar.Wires" }, action = "Open", object = "Fuse board", task = function() return wiresTask(m) end, hint = "The cellar hatch is in the store room. The board is in" })
				if not anyoneLeft(m) then return end
				Kit.setLights("cellar", true)
				playAt(m, m.spots["cellar.Wires"].Position, Sounds.gavel, 1, 90)
				tell(m, "say", "Mr Whitlock (radio)", "See that far wall? There's a door in it. I've worked here forty years and I've never seen it open.", 6)
			end,
		}) then return false end

		-- one reads the dial, one works the lever
		Kit.goal(m.spots["attic.Dial"], "use", "Steam dial")
		local dial = Kit.newPrompt(m, m.spots["attic.Dial"], "Read", "Steam dial", 0, function(player)
			remote:FireClient(player, "say", "", "The needle says " .. m.leverMap[m.lever] .. ". The mark it should point at has worn away." .. (m.filmSeen and " (The film said " .. m.dialTarget .. ".)" or ""), 6)
		end, 9)
		tell(m, "say", "Mr Whitlock (radio)", "That door runs on steam. One of you read the dial in the attic. One of you work the lever in the shed.", 7)
		if not job(m, { text = "Set the shed lever to match the attic dial", names = { "yard.Lever" }, action = "Use", object = "Steam lever", task = function() return leverTask(m) end, hint = "Read the dial in the attic first. The lever's in" }) then return false end
		dial:Destroy()
		Kit.ungoal(m.spots["attic.Dial"])
		m.shelfOpen = true
		task.spawn(slideShelf, true)
		Kit.shakeAt(m, m.spots["cellar.Hidden"].Position, 0.8, 300)
		playAt(m, m.spots["cellar.Hidden"].Position, Sounds.door, 1.6, 200)
		tell(m, "say", "", "Something heavy slides open, far below.", 4)
		m.dumbwaiter = false
		if not Kit.gather(m, { text = "Everybody down to the dining room, through the hidden door", spot = "sub.Start", radius = 18, patience = 60 }) then return false end
		return true
	end

	------------------------------------------------------------ ACT 3: SWEETPEA STEW
	local function sitDown(m, player) -- the secret ending
		local info = m.players[player]
		if not info or m.trapped then return end
		if not info.biscuit then remote:FireClient(player, "say", "", "It isn't your chair yet. You haven't eaten anything of hers.", 4) return end
		m.players[player], m.family[player] = nil, info
		if next(m.players) == nil then m.hopeUntil = math.max(m.hopeUntil, os.clock() + 7) end -- let it sink in
		m.anger += 1
		player:SetAttribute("InMatch", nil)
		local root = rootOf(player)
		if root then
			player.Character:PivotTo(CFrame.lookAt(m.spots["sub.Chair32"].Position + Vector3.new(0, 1.4, 1), CENTRE + Vector3.new(0, 3, 0)))
			root.Anchored = true
		end
		tell(m, "say", "The Thing", "Thirty-two. " .. player.DisplayName .. " is family now.", 5)
		remote:FireClient(player, "spectate", true, "You're one of the family now")
		task.wait(2)
	end

	local function bringRegulars(m)
		if #m.regulars == 0 then Kit.spawnRegulars(m, "house", m.rules.regulars) end
		task.delay(9, function() if m.running and not m.trapped then m.regularsHunt = true end end)
	end

	-- the memory trick: one is Mabel, one is only wearing her
	local function twoGrandmas(m)
		local thing = m.grandma
		m.mode, m.regularsHunt = "idle", false
		tell(m, "hunting", nil)
		tell(m, "tasks", {})
		tell(m, "fade", true)
		task.wait(1)
		m.grandma = nil
		thing.put(CENTRE - Vector3.new(0, 300, 0))
		for _, r in m.regulars do r.put(CENTRE - Vector3.new(20, 300, 0)) end
		Kit.setLights("house", true)

		local clues, fake = m.clues, table.clone(m.clues)
		for _, k in Kit.pickFrom({ "glasses", "brooch", "tea", "cat" }, m.rules.wrongClues) do
			fake[k] = Kit.otherThan((k == "tea" and TEAS) or (k == "cat" and CATS) or COLOUR_NAMES, clues[k])
		end
		local order = rng:NextInteger(1, 2) == 1 and { clues, fake } or { fake, clues }
		local pair, prompts, votes, props = {}, {}, {}, {}
		for i, look in order do
			local who = Kit.newGrandma(m.junk, look)
			local pos = m.spots[i == 1 and "VoteB" or "VoteA"].Position -- (number 1 on the left, as you look at the stage)
			who.put(pos, pos - Vector3.zAxis) -- facing the hall
			local card = Instance.new("Part")
			card.Name, card.Anchored, card.CanCollide, card.CanQuery, card.Size, card.Material, card.Color = "VoteCard", true, false, false, Vector3.new(1.9, 1.9, 0.12), Enum.Material.Wood, Color3.fromRGB(236, 224, 190)
			card.CFrame = CFrame.lookAt(pos + Vector3.new(0, 1, -2.7), pos + Vector3.new(0, 2.4, -20))
			local sg, n = Instance.new("SurfaceGui"), Instance.new("TextLabel")
			sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 60, 0.3
			n.Size, n.BackgroundTransparency, n.Text, n.TextScaled, n.TextColor3, n.FontFace = UDim2.fromScale(1, 1), 1, tostring(i), true, Color3.fromRGB(150, 28, 26), Font.new("rbxasset://fonts/families/IMFellEnglishSC.json")
			n.Parent, sg.Parent, card.Parent = sg, card, m.junk
			local lamp, beam = Instance.new("Part"), Instance.new("SpotLight")
			lamp.Anchored, lamp.CanCollide, lamp.CanQuery, lamp.Transparency, lamp.Size = true, false, false, 1, Vector3.one
			lamp.CFrame = CFrame.lookAt(pos + Vector3.new(0, 12, -13), pos + Vector3.new(0, 4.6, 0))
			beam.Face, beam.Angle, beam.Range, beam.Brightness, beam.Color, beam.Shadows = Enum.NormalId.Front, 34, 32, 2, Color3.fromRGB(255, 226, 184), true
			beam.Parent, lamp.Parent = lamp, m.junk
			table.insert(props, card) table.insert(props, lamp)
			pair[i] = who
			local function ask(text, key, pad, y, words)
				local p = Kit.newPrompt(m, who.root, text, "Grandma " .. i, 0, function(player) remote:FireClient(player, "say", "Grandma", words, 4) end, 10)
				p.KeyboardKeyCode, p.GamepadKeyCode, p.UIOffset = key, pad, Vector2.new(90, y)
				table.insert(prompts, p)
			end
			ask("Ask about tea", Enum.KeyCode.Q, Enum.KeyCode.ButtonY, -28, "I have my tea " .. look.tea .. ", dear.")
			ask("Ask about her cat", Enum.KeyCode.R, Enum.KeyCode.ButtonB, -86, "My cat? " .. look.cat .. ", of course.")
			local vote = Kit.newPrompt(m, who.root, "She's the REAL one", "Vote for Grandma " .. i, 1.2, function(player)
				votes[player] = i
				remote:FireClient(player, "say", "", "You voted for Grandma " .. i .. ".", 3)
			end, 10)
			vote.UIOffset = Vector2.new(90, 30) -- beside her, so her glasses aren't covered
			table.insert(prompts, vote)
		end
		moveEveryone(m, "GrandmaStart", m.spots.CallerSpot.Position)
		tell(m, "music", "vote")
		task.wait(1)
		tell(m, "fade", false)
		task.wait(1)
		tell(m, "card", "", "Two Grandmas", "One of them is the real Mabel. Look, ask, then vote.")
		task.wait(4)
		say(m, "Grandma", "It's me, dears! The nice one. Don't listen to HER.", 4)
		local line = Kit.addLine(m, "Which Grandma is REAL?", 1)
		for t = m.rules.vote, 1, -1 do
			local cast, needed = 0, 0
			for player in m.players do needed += 1 if votes[player] then cast += 1 end end
			if needed == 0 or cast == needed then break end
			line.text, line.done, line.need = "Which Grandma is REAL?  " .. t .. "s", cast, needed
			Kit.showJobs(m)
			task.wait(1)
		end
		Kit.dropLine(m, line)
		for _, p in prompts do p:Destroy() end
		task.delay(12, function() for _, p in props do p:Destroy() end end)
		if not anyoneLeft(m) then return end
		local right, wrong = 0, 0
		for player in m.players do if votes[player] and order[votes[player]] == clues then right += 1 else wrong += 1 end end
		local real, liar = pair[order[1] == clues and 1 or 2], pair[order[1] == clues and 2 or 1]
		m.rightGrandma = right > wrong
		tell(m, "music", "none")
		if m.rightGrandma then
			liar.model:Destroy()
			say(m, "Grandma", "That's right, love. I'm what's left of Mabel. I called my own number, a long time ago.", 6.5)
			say(m, "Grandma", "Put those balls in the great cage, first winner first. Get her under it. I'll hold her as long as I can.", 7)
		else
			real.model:Destroy()
			m.anger += 2
			say(m, "Grandma", "Oh, you ARE sweet. Come and give your Grandma a hug.", 4)
		end
		Kit.setLights("house", false)
		tell(m, "stinger")
		task.wait(0.8)
		real.model:Destroy()
		liar.model:Destroy()
		thing.put(m.spots.GrandmaCorner.Position, m.spots.PlayerStart.Position)
		for i, r in m.regulars do r.put(m.spots["Patrol" .. (i + 4)].Position, m.spots.PlayerStart.Position) end
		m.grandma = thing
	end

	local function act3(m)
		local rules = m.rules
		m.calling, m.called = false, nil
		m.mode = "idle"
		tell(m, "hunting", nil)
		tell(m, "boxes", nil)
		tell(m, "fade", true)
		task.wait(1)
		for _, info in m.captured do if info.diesAt then info.diesAt += 30 end end -- friends in the cage don't lose time to the big scene
		m.shelfOpen = true
		Folk.downstairs(m, sub)
		m.grandma.put(m.spots["sub.GrandmaStart"].Position, m.spots["sub.Start"].Position)
		m.dumbwaiter = true
		moveEveryone(m, "sub.Start", CENTRE)
		tell(m, "music", "cellar")
		task.wait(1)
		Kit.time(3 * 60 + 31, 3 * 60 + 59, 24)
		tell(m, "act", 3, "Nobody Went Home")
		task.wait(1)
		-- THE FILM: there they all are... she stops pretending... and she breaks her own glasses (GrandmaFilms, "feast")
		local sweet = m.grandma
		local host = sweet.root.Position
		local thing = Kit.newGrandma(m.junk, m.clues, true)
		thing.model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
		thing.put(host - Vector3.new(0, 45, 0))
		Kit.ready(m, host, 2.5)
		local glasses = thing.model:FindFirstChild("Glasses")
		Kit.film(m, "feast", { gran = sweet.model, thing = thing.model, glasses = glasses and glasses.Color }, 52, { { 0.4, function() tell(m, "fade", false) end } })
		tell(m, "fade", false)
		sweet.model:Destroy()
		m.grandma = thing
		thing.put(m.spots["sub.Patrol3"].Position + Vector3.new(0, 0, -24), CENTRE)
		thing.blind()
		m.blind = true -- from now on she can only HEAR you (GrandmaBrain)
		if not anyoneLeft(m) then return false end
		task.spawn(Kit.layTraps, m, { sub = true, cellar = true }, 0.5)
		brokenGlasses(m)
		firstPrize(m)
		for area in Kit.AREAS do if area ~= "yard" then Kit.setLights(area, false) end end
		Kit.setBoards("FrontLock", true)
		tell(m, "music", "dark")
		for _, info in m.players do info.safeUntil = os.clock() + 9 end
		m.pauseUntil = os.clock() + 6
		m.mode = "chase"
		Kit.newPrompt(m, m.spots["sub.Chair32"], "Sit down", "The empty chair", 1.6, function(player) sitDown(m, player) end)
		bringRegulars(m)
		for _, i in Kit.pickFrom(range(1, 6), math.min(5, rules.regulars + 2)) do -- yarn on the floor, somewhere new each time
			local at = m.spots["sub.Patrol" .. i].Position
			task.spawn(Kit.layYarn, m, at + Vector3.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-2, 2)), 900)
		end
		task.delay(1.5, function() tell(m, "read", "SHE CAN'T SEE YOU", "She can HEAR you. Watch the needle.\n\nCrouch and she won't know you're there. Walk if you must. Run, and she'll come running.\n\nIf she's right on top of you: stand still.") end)
		task.delay(2, function()
			if not m.running or m.over then return end
			say(m, "Mr Whitlock (radio)", "She's smashed her own glasses! She can't see a thing! But she can hear a pin drop. Don't. Make. A SOUND.", 7)
			task.wait(2)
			if not m.running or m.over then return end
			say(m, "Mr Whitlock (radio)", "The front door's boarded up! Listen. That big cage came down on her once before.", 6)
			say(m, "Mr Whitlock (radio)", "It needs the winners' balls. And shut off the gas in the cellar, before that stew's ready!", 6.5)
		end)

		-- the winners: who won, and in what year
		local numbers, names, year = Kit.pickFrom(range(33, 89), rules.balls), Kit.pickFrom(WINNERS, rules.balls), 1931
		m.balls = {}
		for i = 1, rules.balls do
			m.balls[i] = { number = numbers[i], name = names[i], year = year }
			year += rng:NextInteger(6, 19)
		end
		rng:Shuffle(m.balls)
		local places = take(m, "house", math.max(1, rules.balls - 3))
		for _, area in { "attic", "yard", "cellar" } do table.insert(places, take(m, area, 1, true)[1]) end
		local boxes = {}
		for i = 1, rules.balls do boxes[i] = { "", "?" } end
		tell(m, "boxes", boxes)
		local racked = 0
		if not together(m, {
			function()
				for i, at in places do
					Kit.placeItem(m, "ball", at, { data = m.balls[i], required = true, name = "Winner's ball", onFirst = function(player)
						local b = m.balls[i]
						boxes[i] = { LEVEL[m.modeName] >= 3 and b.name or tostring(b.year), tostring(b.number) }
						tell(m, "boxes", boxes)
						Kit.note(m, "Winner's ball " .. b.number, "Scratched on it: " .. b.name .. ", " .. b.year .. ".", player)
					end })
				end
				job(m, { text = "Bring the winners' balls to the rack by the great cage", names = { "sub.BallRack" }, times = #places, action = "Put on the rack", object = "Ball rack", hint = "The rack is in",
					allowed = function(player)
						local ok, b = Kit.useUp(player, "ball")
						if not ok then return false, "You're not holding a winner's ball." end
						racked += 1
						local spot = m.spots["sub.BallRack"].Position + Vector3.new((racked - (#places + 1) / 2) * 1.15, 0.4, 0)
						local p = Instance.new("Part")
						p.Name, p.Shape, p.Anchored, p.CanCollide, p.CanQuery, p.Size, p.Position, p.Color, p.Material = "RackBall", Enum.PartType.Ball, true, false, false, Vector3.one, spot, Color3.fromRGB(236, 222, 180), Enum.Material.SmoothPlastic
						p.Parent = m.junk
						for _, face in { -1, 1 } do
							local c, sg, n = Instance.new("Part"), Instance.new("SurfaceGui"), Instance.new("TextLabel")
							c.Name, c.Anchored, c.CanCollide, c.CanQuery, c.Size, c.Color, c.Material = "RackCard", true, false, false, Vector3.new(0.95, 0.5, 0.05), Color3.fromRGB(240, 230, 204), Enum.Material.Cardboard
							c.CFrame = CFrame.lookAlong(spot + Vector3.new(0, -0.1, face * 0.8), Vector3.new(0, 0.4, face))
							sg.Face, sg.SizingMode, sg.PixelsPerStud, sg.LightInfluence = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 90, 0.4
							n.Size, n.BackgroundTransparency, n.Text, n.TextScaled, n.TextColor3, n.FontFace = UDim2.fromScale(1, 1), 1, (b.year and LEVEL[m.modeName] < 3) and tostring(b.year) or tostring(b.name), true, Color3.fromRGB(120, 26, 24), Font.fromEnum(Enum.Font.SpecialElite)
							n.Parent, sg.Parent, c.Parent = sg, c, m.junk
						end
						return true
					end })
			end,
			function()
				job(m, { text = "Shut off the four gas valves (split up)", names = { "cellar.Valve1", "cellar.Valve2", "cellar.Valve3", "cellar.Valve4" }, action = "Turn", object = "Red valve", task = function() return valveTask(m) end, small = true, onDone = function(name)
					local valve = cellar:FindFirstChild(name:sub(8))
					local light = valve and valve:FindFirstChild("ValveLight")
					if light then light.Color, light.PointLight.Color = Color3.fromRGB(80, 255, 110), Color3.fromRGB(80, 255, 110) end
					playAt(m, m.spots[name].Position, Sounds.hiss, 0.9, 60)
					Kit.noise(m, m.spots[name].Position, 80) -- valves are loud
				end })
				if anyoneLeft(m) then
					m.anger -= 1
					tell(m, "toast", "The stew's gone cold", "She's a little slower now.")
				end
			end,
		}) then return false end
		task.wait(1.5)
		twoGrandmas(m)
		return anyoneLeft(m)
	end

	------------------------------------------------------------ ACT 4: FINAL ROUND
	-- the gong that calls everybody to dinner. It calls HER, anyway
	local function dinnerGong(m)
		local stand = Instance.new("Model")
		stand.Name = "DinnerGong"
		local base = CFrame.lookAt(CENTRE + Vector3.new(0, 0, 9), CENTRE)
		local function bit(size, cf, colour, material, shape)
			local p = Instance.new("Part")
			p.Size, p.CFrame, p.Color, p.Material = size, base * cf, colour, material
			if shape then p.Shape = shape end
			p.Anchored, p.CanCollide, p.CanQuery = true, false, false
			p.Parent = stand
			return p
		end
		local WOOD, BRASS = Color3.fromRGB(62, 34, 24), Color3.fromRGB(176, 124, 52)
		for _, x in { -2.3, 2.3 } do
			bit(Vector3.new(0.4, 6.2, 0.4), CFrame.new(x, 3.1, 0), WOOD, Enum.Material.Wood)
			bit(Vector3.new(0.5, 0.35, 2.4), CFrame.new(x, 0.18, 0), WOOD, Enum.Material.Wood)
			bit(Vector3.new(0.06, 1, 0.06), CFrame.new(x * 0.42, 5.5, 0), Color3.fromRGB(150, 30, 34), Enum.Material.Fabric)
		end
		bit(Vector3.new(5.4, 0.45, 0.45), CFrame.new(0, 6.1, 0), WOOD, Enum.Material.Wood)
		local disc = bit(Vector3.new(0.22, 3.8, 3.8), CFrame.new(0, 3.5, 0) * CFrame.Angles(0, math.pi / 2, 0), BRASS, Enum.Material.Metal, Enum.PartType.Cylinder)
		local boss = bit(Vector3.new(0.5, 1.2, 1.2), CFrame.new(0, 3.5, 0) * CFrame.Angles(0, math.pi / 2, 0), BRASS:Lerp(Color3.new(1, 1, 1), 0.18), Enum.Material.Metal, Enum.PartType.Cylinder)
		stand.Parent = m.junk
		local homes = { [disc] = disc.CFrame, [boss] = boss.CFrame }
		return disc, function() -- (it swings)
			local top, t0 = base * CFrame.new(0, 6, 0), os.clock()
			while disc.Parent and os.clock() - t0 < 4 do
				local t = os.clock() - t0
				local swing = top * CFrame.Angles(math.sin(t * 6.5) * 0.24 * (1 - t / 4), 0, 0) * top:Inverse()
				for p, home in homes do p.CFrame = swing * home end
				task.wait(0.05)
			end
		end
	end
	local function act4(m)
		local rules = m.rules
		Kit.time(4 * 60, 4 * 60 + 30, 12)
		tell(m, "act", 4, "Final Round")
		tell(m, "music", "dark")
		for _, info in m.players do info.safeUntil = os.clock() + 7 end
		m.pauseUntil, m.mode = os.clock() + 5, "chase"
		bringRegulars(m)
		if not job(m, { text = "Load the great cage under the cellar", names = { "sub.Cage" }, action = "Load", object = "The great cage", task = function() return cageTask(m) end, reach = 9, hint = "The great cage is in" }) then return false end
		for i = 1, 5 do sub.Props["Socket" .. i].Color, sub.Props["Socket" .. i].Material = Color3.fromRGB(255, 200, 90), Enum.Material.Neon end
		m.reviveAt = "cellar.Start"
		tell(m, "boxes", nil)
		tell(m, "say", "", "The cage groans above you. It's ready.", 4)
		-- she can't see where the cage is... but nor can she see where YOU are. You'll have to call her
		m.eager = m.modeName == "TORMENT"
		local gong, swing = dinnerGong(m)
		local nextGong = 0
		Kit.goal(gong, "use", "Dinner gong")
		local banger = Kit.newPrompt(m, gong, "Bang the gong", "Dinner gong", 0.5, function(player)
			if os.clock() < nextGong or m.trapped then return end
			nextGong, m.gongUntil = os.clock() + 7, os.clock() + 14
			task.spawn(swing)
			playAt(m, gong.Position, Sounds.gong, 2, 400)
			tell(m, "shake", 0.3, 1)
			Kit.noise(m, CENTRE, 500, player)
			tell(m, "say", "", "SHE HEARD THAT. Get to the lever. Quietly!", 4)
		end, 8)

		local line = Kit.addLine(m, "Bang the dinner gong. When she's under the cage, pull the lever", 1)
		local lever = Kit.newPrompt(m, m.spots["sub.CageLever"], "Pull", "Cage lever", 0.25, function()
			if m.trapped then return end
			local at = m.grandma.root.Position
			if Kit.areaAt(at) == "sub" and ((at - CENTRE) * FLAT).Magnitude < (m.modeName == "TORMENT" and 7 or m.startCount == 1 and 13.5 or 10) then m.trapped = true -- (on your own it's a bit more forgiving)
			else
				playAt(m, m.spots["sub.CageLever"].Position, Sounds.gavel, 1.4, 120)
				tell(m, "say", "", "Not yet. She has to be right under it. Bang the gong!", 2.5)
				Kit.noise(m, m.spots["sub.CageLever"].Position, 60) -- (and that wasn't exactly quiet)
			end
		end, 9)
		while not m.trapped and anyoneLeft(m) do task.wait(0.1) end
		lever:Destroy()
		banger:Destroy()
		Kit.ungoal(gong)
		Kit.dropLine(m, line)
		if not anyoneLeft(m) then return false end

		-- got her
		local g = m.grandma
		m.mode, m.regularsHunt, m.noRevives = "idle", false, true
		tell(m, "hunting", nil)
		Kit.stopWalking(g)
		g.put(CENTRE, m.spots["sub.CageLever"].Position)
		local cage = sub.Props.GreatCage
		m.cageUp = cage:GetPivot()
		local down = cage:GetAttribute("Down") or m.cageUp
		g.model:SetAttribute("Ceil", nil)
		Kit.film(m, "caged", { thing = g.model, cage = cage, down = down }, 13)
		cage:PivotTo(down)
		g.put(CENTRE, m.spots["sub.CageLever"].Position)
		g.model:SetAttribute("State", "sniff")
		for _, info in m.players do info.safeUntil = os.clock() + 4 end
		for _, r in m.regulars do r.model:Destroy() end
		m.regulars = {}
		tell(m, "stinger")
		tell(m, "music", "chase")
		map:SetAttribute("Collapse", true)
		Kit.setBoards("FrontLock", false)
		task.spawn(function() -- the front door is barred: two kids lift it
			if Kit.twoHands(m, { text = "Lift the bar off the front door", spot = "FrontBar", action = "Lift", object = "The bar", hold = 2, solo = 5, did = "lifted the bar" }) then unlock("FrontDoor", true) end
		end)
		task.spawn(say, m, "Mr Whitlock (radio)", "The whole place is coming down! I've got the front door open. RUN!", 5)

		-- what will you do?
		local strength = rules.cage + (m.rightGrandma and 15 or 0)
		local hold = Kit.newPrompt(m, m.spots["sub.CageLever"], "Hold it shut and stay behind", "Cage lever", 1, function(player)
			if m.holder == player then
				m.holder = nil
				remote:FireClient(player, "say", "", "You let go.", 2)
			elseif not m.holder and not m.locked and not m.burned then
				m.holder = player
				tell(m, "say", "", player.DisplayName .. " is holding the cage shut. Go!", 4)
			end
		end, 9)
		if m.items.padlock then
			local lock = Kit.newPrompt(m, m.spots["sub.CageLever"], "Padlock it", "Cage lever", 1.2, function(_, prompt)
				if m.burned then return end
				m.locked, m.holder = true, nil
				prompt:Destroy()
				hold:Destroy()
				playAt(m, m.spots["sub.CageLever"].Position, Sounds.gavel, 1.4, 120)
				tell(m, "toast", "Locked", "She isn't getting out of that.")
			end, 9)
			lock.KeyboardKeyCode, lock.GamepadKeyCode, lock.UIOffset = Enum.KeyCode.R, Enum.KeyCode.ButtonY, Vector2.new(0, 62)
		end
		local bars = spotAt(m, -26, -41, 39)
		local give
		give = Kit.newPrompt(m, bars, "Put her glasses back on her", "Grandma", 2.5, function(player)
			if m.burned or m.mended then return end
			if not Kit.useUp(player, "glasses") then remote:FireClient(player, "say", "", "She's feeling about on the floor for something. She can't find it.", 4) return end
			m.mended, m.holder = true, nil
			give:Destroy()
			if hold.Parent then hold:Destroy() end
			tell(m, "stinger")
			local thing = m.grandma
			Kit.stopWalking(thing)
			local sweet = Kit.newGrandma(m.junk, m.clues)
			sweet.put(CENTRE, bars.Position)
			sweet.model:SetAttribute("Face", "kind")
			thing.model:Destroy()
			m.grandma = sweet
			tell(m, "music", "sad")
			tell(m, "say", "Grandma", "Oh... there you are. I can SEE you. Look at the state of you. What have I DONE?", 6)
			task.delay(6.5, function() if m.running and not m.over then tell(m, "say", "Grandma", "Go on. OUT, the lot of you. It's all coming down. I'll see to things here.", 5) end end)
		end, 9)
		if m.pages >= 5 and m.items.matches and m.items.petrol then
			Kit.newPrompt(m, m.spots["sub.Cage"], "Burn it", "The great cage", 2, function(_, prompt)
				m.burned, m.holder = true, nil
				prompt:Destroy()
				if hold.Parent then hold:Destroy() end
				for _ = 1, 9 do
					local p = Instance.new("Part")
					p.Anchored, p.CanCollide, p.CanQuery, p.Transparency, p.Size = true, false, false, 1, Vector3.one
					p.Position = CENTRE + Vector3.new(rng:NextNumber(-5, 5), rng:NextNumber(1, 8), rng:NextNumber(-4, 4))
					local fire = Instance.new("Fire")
					fire.Size, fire.Heat = 16, 14
					fire.Parent = p
					local light = Instance.new("PointLight")
					light.Color, light.Range, light.Brightness = Color3.fromRGB(255, 140, 50), 30, 1.5
					light.Parent = p
					p.Parent = m.junk
				end
				tell(m, "say", "Grandma", "Thank you, loves. Now go home.", 5)
			end, 9)
		end

		if Kit.busHere then Kit.busHere(true) end
		local clive = Kit.newNPC("Clive", m.junk)
		clive.put(m.spots["yard.Bus"].Position, m.spots.PlayerStart.Position)
		clive.play("standIdle")
		Kit.goal(m.spots["yard.Bus"], "go", "Clive's bus")
		local zone, ends, last, warned = yard.Props.ExitZone, os.clock() + rules.escape, os.clock(), false
		line = Kit.addLine(m, "GET OUT!", 1)
		while anyoneLeft(m) do
			local now = os.clock()
			local dt = now - last
			last = now
			local out, inside = 0, 0
			for player, info in m.players do
				local root = rootOf(player)
				local p = root and zone.CFrame:PointToObjectSpace(root.Position)
				if not info.escaped and p and math.abs(p.X) < zone.Size.X / 2 and math.abs(p.Z) < zone.Size.Z / 2 and math.abs(p.Y) < 12 then
					info.escaped = true
					remote:FireClient(player, "say", "Clive", "Couldn't sleep. Didn't like leaving you there. GET IN!", 4)
				end
				if info.escaped then out += 1 elseif player ~= m.holder then inside += 1 end
				if player == m.holder and (not root or (root.Position - m.spots["sub.CageLever"].Position).Magnitude > 13) then m.holder = nil end
			end
			local waiting = next(m.captured) ~= nil
			line.text, line.done, line.need = "GET OUT!  " .. math.max(0, math.ceil(ends - now)) .. "s", out, math.max(1, out + inside)
			Kit.showJobs(m)
			if now > ends or (inside == 0 and not waiting) or (inside == 0 and out == 0) then break end
			if not m.holder and not m.locked and not m.burned and not m.broke and not m.mended then
				strength -= dt
				if strength < 7 and not warned then
					warned = true
					playAt(m, CENTRE, Sounds.creak, 2, 200)
					tell(m, "toast", "The cage is bending!", "She's nearly out.")
				end
				if strength <= 0 then
					m.broke = true
					hold:Destroy()
					tell(m, "stinger")
					tell(m, "say", "The Thing", "NOBODY LEAVES BEFORE PUDDING.", 4)
					-- she's fast on the stairs: she comes up behind whoever's still running
					local burst, runner = CENTRE + Vector3.new(0, 0, 11), nil
					for player, info in m.players do if not info.escaped and rootOf(player) then runner = rootOf(player).Position end end
					local where = runner and Kit.areaAt(runner)
					local stairs = (where == "cellar" and m.spots["cellar.Start"]) or (where == "house" and m.spots.PlayerStart)
					if stairs and ((stairs.Position - runner) * FLAT).Magnitude > 16 then burst = stairs.Position end
					g.put(burst, runner)
				m.alert = runner
					playAt(m, burst, Sounds.door, 1.6, 120)
					g.roar:Play()
					m.anger += 1
					m.pauseUntil, m.mode = os.clock() + 1.3, "chase"
				end
			end
			task.wait(0.25)
		end
		m.mode = "idle"
		local out = 0
		for _, info in m.players do if info.escaped then out += 1 end end
		m.escaped = out
		if out > 0 then
			if m.modeName == "TORMENT" then m.ending = "house"
			elseif m.mended then m.ending = "mended"
			elseif m.burned then m.ending = "burn"
			elseif m.holder then m.ending = "sacrifice"
			elseif out == m.startCount and not m.heard and not m.taken then m.ending = "quiet"
			else m.ending = out == m.startCount and "clean" or "some" end
		end
		return true
	end

	------------------------------------------------------------ START TO FINISH
	function Story.run(m)
		local function pick(list) return list[rng:NextInteger(1, #list)] end
		m.clues = { glasses = pick(COLOUR_NAMES), brooch = pick(COLOUR_NAMES), tea = pick(TEAS), cat = pick(CATS) }
		m.pool = makePool()
		CENTRE = m.spots["sub.Centre"].Position
		slideShelf(false)
		for _, name in Kit.pickFrom({ "BlockA", "BlockB", "BlockC" }, LEVEL[m.modeName] >= 3 and 2 or 1) do Kit.setBoards(name, true) end -- a different doorway is boarded up each run
		Kit.setLights("cellar", false)
		m.grandma = Kit.newGrandma(m.junk, m.clues)
		m.grandma.put(m.spots.GrandmaStart.Position, m.spots.PlayerStart.Position)
		m.guests, m.shelfOpen = {}, false
		map:SetAttribute("Night", nil)
		map:SetAttribute("Weird", 0)
		map:SetAttribute("BingoNow", "")
		map:SetAttribute("BingoCalled", "")
		for i, player in everyone(m) do
			task.spawn(Kit.moveTo, player, m.spots["yard.Arrive" .. ((i - 1) % 4 + 1)].Position + Vector3.new(0, 0.2, 0), m.spots["yard.Knock"].Position)
		end
		m.open.yard = true
		Kit.dollhouse(m)

		local acts = { act1, act2, act3, act4 }
		local first = RunService:IsStudio() and workspace:GetAttribute("GrandmaAct") or 1 -- Studio only: start from a later act to test it
		if first > 1 then
			task.wait(1)
			local marker = m.spots.PlayerStart.Position
			for _, player in everyone(m) do task.spawn(Kit.moveTo, player, marker, m.spots.GrandmaStart.Position) end
			cast(m)
			for _, guest in m.guests do if guest == m.dot then guest.npc.model:Destroy() end end
			if first > 2 then
				openUp(m)
				map:SetAttribute("Night", true)
				map:SetAttribute("Weird", 1)
				m.gone, m.homers = true, m.guests
				for _, d in m.dancers do d.model:Destroy() end
				for _, n in { m.brenda, m.whitlock, m.maureen } do n.model:Destroy() end
			end
		end
		if first > 2 then
			m.open.yard = true
			unlock("GrandmaDoor", true)
			unlock("BackDoor", true)
			unlock("CellarDoor")
			openAttic()
			m.shelfOpen = true
			task.spawn(slideShelf, true)
		end
		if first > 3 then
			m.balls = {}
			for i = 1, m.rules.balls do m.balls[i] = { number = 30 + i, name = WINNERS[i], year = 1920 + i * 11 } end
			Kit.transform(m).blind()
			m.blind = true
			Kit.newPrompt(m, m.spots["sub.Chair32"], "Sit down", "The empty chair", 1.6, function(player) sitDown(m, player) end)
		end
		if first == 1 then Kit.lockDoor("FrontDoor", true) end
		for i = first, 4 do
			m.act = i
			if not acts[i](m) then break end
		end
		if not m.ending then m.ending = next(m.family) and "family" or "caught" end
	end

	-- the last film: one for each ending (ReplicatedStorage.GrandmaFilmsEnd)
	local HER = { early = "gran", sleep = "gran", mended = "gran", house = "both", winner = "thing", quiet = "thing", sacrifice = "thing", burn = "thing" }
	function Story.film(m)
		local e = ENDINGS[m.ending]
		if not e or not e.film then return end
		local g = m.grandma
		local a = { cage = sub.Props:FindFirstChild("GreatCage"), holder = m.holder, winner = m.prizeFor, sitters = {} }
		for p in m.family do table.insert(a.sitters, p) end
		local function her(like) -- whichever of her isn't about just now waits in the wings
			if g and g.model.Parent and (g.isTrue == true) == like then return g.model end
			local spare = Kit.newGrandma(m.junk, m.clues, like)
			spare.put(CENTRE - Vector3.new(0, like and 70 or 55, 0))
			if like then spare.blind() end
			return spare.model
		end
		local which = HER[m.ending]
		if which == "gran" or which == "both" then a.gran = her(false) end
		if which == "thing" or which == "both" then a.thing = her(true) end
		if a.thing and a.cage and m.ending ~= "winner" and m.ending ~= "house" then a.cage:PivotTo(a.cage:GetAttribute("Down") or a.cage:GetPivot()) end
		map:SetAttribute("Collapse", nil)
		tell(m, "tasks", {})
		tell(m, "boxes", nil)
		tell(m, "music", ({ burn = "sad", mended = "good", sacrifice = "sad" })[m.ending] or "none")
		local function door(open) return function() Kit.lockDoor("FrontDoor", false) if open then Kit.openDoor("FrontDoor") else Kit.closeDoor("FrontDoor") end end end
		Kit.film(m, m.ending, a, e.film, ({
			early = { { 4.5, door(true) } }, sleep = { { 0.5, door(false) }, { 15.4, door(true) } }, quiet = { { 0.5, door(false) }, { 20.9, door(true) } },
			burn = { { 8, door(true) } }, mended = { { 8, door(false) } },
		})[m.ending])
	end

	Kit.lastFilm = Story.film -- (GrandmaDev)

	-- pay, stats and badges, then the ending screen
	function Story.finish(m, secs)
		local e, special = ENDINGS[m.ending], m.ending ~= "some" and m.ending ~= "caught"
		local clock = string.format("%d:%02d", secs // 60, secs % 60)
		m.escaped = m.escaped or 0
		local riders = {} -- who's on the bus home
		if m.ending == "early" then m.escaped = 0 for _ in m.players do m.escaped += 1 end end
		for player, info in m.audience do if (info.escaped or m.ending == "early") and #riders < 4 then table.insert(riders, player) end end
		for player, info in m.audience do
			local profile = Data.get(player)
			if not profile or not player.Parent then continue end
			local reward, held, family = m.rules.reward, m.holder == player, m.family[player] ~= nil
			local rows, total = {}, 0
			local function pay(name, amount)
				amount = math.floor(amount * reward)
				if amount > 0 then table.insert(rows, { name, amount }) total += amount end
			end
			pay("Time survived", Config.Pay.minute * secs / 60)
			if info.escaped then pay("Escaped", Config.Pay.escape) end
			local got = info.escaped or held or family or e.together and m.players[player] ~= nil or m.ending == "caught" -- (this one's yours)
			local fresh = got and not profile.endings[m.ending]
			if special and got and m.ending ~= "early" then pay("Ending: " .. e.title, Config.Pay.ending) end
			if fresh then table.insert(rows, { "A new ending!", Config.Pay.newEnding }) total += Config.Pay.newEnding end
			local goal = info.goal
			local reached = (goal.key == "tasks" and info.tasks >= goal.need) or (goal.key == "nohide" and info.escaped and not info.hid)
				or (goal.key == "items" and info.found >= goal.need) or (goal.key == "rescue" and info.rescues >= goal.need) or (goal.key == "pages" and info.pages >= goal.need)
			if reached then pay("Secret goal", Config.Pay.secretGoal) end
			local more = math.floor(total * ((info.piggy or 1) - 1) + 0.5) -- (an upgrade)
			if more > 0 then table.insert(rows, { "Piggy bank", more }) total += more end
			Data.add(player, total)

			local badges = {}
			local function badge(key) local name = Data.badge(player, key) if name then table.insert(badges, name) end end
			if got then profile.endings[m.ending] = true end
			local found = 0
			for _, one in Config.Endings do if profile.endings[one.key] then found += 1 end end
			if found >= #Config.Endings then badge("AllEndings") end
			if info.escaped then
				profile.stats.escapes += 1
				if profile.stats.best == 0 or secs < profile.stats.best then profile.stats.best = secs end
				if m.ending == "clean" then badge("CleanGetaway") end
				if m.ending == "burn" then badge("CageBreaker") end
				if LEVEL[m.modeName] >= 3 then badge("Nightmare") end
				if m.modeName == "TORMENT" then badge("Torment") end
				if secs < Config.SpeedrunMinutes * 60 and not workspace:GetAttribute("GrandmaAct") then badge("Speedrunner") end
				if info.revives == 0 then badge("NoRevives") end
				if m.startCount == 1 then badge("LoneSurvivor") end
				if m.storm then badge("StormChaser") end
				if m.mistakes == 0 and info.tasks > 0 then badge("Perfectionist") end
			end
			-- got out the hard way? There's a crate with your name on it (the Hard and Nightmare things only come out of these)
			local crate = (info.escaped or (held and m.ending == "sacrifice")) and ({ HARD = "storm", NIGHTMARE = "nightmare", TORMENT = "nightmare" })[m.modeName] or nil
			local crates = crate and (m.modeName == "TORMENT" and 5 or 1) or 0
			for _ = 1, crates do Data.crate(player, crate) end
			if held and m.ending == "sacrifice" then badge("Martyr") end
			if family then badge("Family") end
			if m.ending == "caught" then badge("RedHanded") end

			remote:FireClient(player, "ending", {
				title = e.title, key = m.ending, riders = riders, good = e.good, rows = rows, total = total, clock = clock, mode = m.modeName, escaped = m.escaped, players = m.startCount,
				words = held and m.ending == "sacrifice" and "You held on until they were safe. They'll never forget it." or (family and m.ending ~= "family" and "You took the empty seat. It's very comfortable.") or e.words,
				tasks = info.tasks, mistakes = info.mistakes, goal = goal.text, reached = reached, badges = badges, crate = crate, crates = crates, fresh = fresh, found = found, all = #Config.Endings,
			})
		end
	end

	Kit.on("reset", function()
		slideShelf(false)
		local cage = sub.Props:FindFirstChild("GreatCage")
		local m = Kit.match
		if cage and m and m.cageUp then cage:PivotTo(m.cageUp) end
		for i = 1, 5 do local p = sub.Props:FindFirstChild("Socket" .. i) if p then p.Material = Enum.Material.Metal end end
		board("")
		map:SetAttribute("Night", nil)
		map:SetAttribute("Weird", 0)
		map:SetAttribute("Crowd", 0)
		map:SetAttribute("BingoCalled", "")
	end)

	return Story
end
