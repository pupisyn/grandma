-- THE VILLAGE: who sits where on bingo night, what they've got in their hands, what they say, and how they all go home.
-- What you see them DO is drawn on each screen by GrandmaPeopleClient (attribute Act on each of them).
return function(Kit)
local CollectionService = game:GetService("CollectionService")
local Config, Place, map, hall, rng = Kit.Config, Kit.Place, Kit.map, Kit.hall, Kit.rng
local V, C = Vector3.new, Color3.fromRGB
local Folk = {}

---------------------------------------------------------------- WHAT THEY SAY
-- loud, warm, very British, and something not quite right underneath. {tea} and {cat} are this run's clues.
Folk.LINES = {
	door = {
		{ "OH! Look at you! Drowned rats, the lot of you!", "happy" },
		{ "Whitlock. Caretaker. Forty years, man and mop. Come IN before you dissolve!", "shout" },
		{ "Wipe your feet. She likes a clean floor. She's very... particular.", "whisper" },
	},
	maureen = {
		{ "Ooh, hello, hello, HELLO! I'm Maureen. I do the book. I LOVE doing the book!", "happy" },
		{ "Name in, neat as you like, and you're number {number}. Lucky you! Lucky, lucky you!", "happy" },
		{ "Funny thing, there's nowhere in the book for signing OUT.", "wrong" },
	},
	brenda = {
		{ "There they are! My little pickles! You want feeding up, you do!", "happy" },
		{ "I do the teas. Mabel has hers {tea}. {TEA}! Get it wrong and you'll hear about it.", "shout" },
		{ "Last lad got it wrong. Lovely lad. I still wash his mug.", "wrong" },
	},
	whitlock = {
		{ "Settling in? Grand! I've swept this floor fifteen thousand times and I'm not bored YET.", "happy" },
		{ "I've got keys for every door but one. Don't ask about the one.", "whisper" },
	},
	reg = {
		{ "Eh? Kids! At bingo! Well, knock me down with a dabber!", "shout" },
		{ "You want to know her cat? {cat}. {CAT}! Fat as a Sunday roast.", "happy" },
		{ "Same cat that scratched me when I was your age. Not a grey hair on it.", "wrong" },
	},
	dot = {
		{ "Sit by me! No, don't, I'm feeling LUCKY and it's not catching!", "happy" },
		{ "Thirty-one. Get up and run! That's my number, that is.", "shout" },
		{ "I dreamt I won, and went downstairs for my prize. Then I woke up all buttons.", "wrong" },
	},
	gran = {
		{ "Oh, you CLEVER things! A cup of tea, just how I like it!", "happy" },
		{ "{TEA}. {cat} used to knock it off the table, the little devil.", "happy" },
		{ "What a lovely bunch you are. I'm ever so hungry, you know.", "wrong" },
	},
}
-- six guests who call you over for a card
Folk.CARDS = {
	{ { "A card! You angel! I've been sat here with nothing to dab!", "happy" }, { "If I win I'm getting a hamster. If I lose... well. I won't lose.", "whisper" } },
	{ { "Ta, duck! Ooh, a nice crisp one. Straight off the pile!", "happy" }, { "Don't let her see you with a blank one. She fills them in herself.", "scared" } },
	{ { "LOVELY! You've got an honest face. Hasn't got long, has it, honest?", "happy" }, { "Joke! It's a joke! We have a laugh here!", "shout" } },
	{ { "My lucky card! I can tell! My knee's gone all tingly!", "shout" }, { "It went tingly the night Harold won, too. Never did get his coat back to him.", "wrong" } },
	{ { "Bless you. Have a mint. No, it's been in my pocket since Easter, have it anyway.", "happy" }, { "Keep your shoes on tonight, sweetheart. Just in case.", "whisper" } },
	{ { "Oh, smashing! Thirty years I've been coming. Thirty! Never won once.", "happy" }, { "Best thing that ever happened to me.", "wrong" } },
}
-- anybody else, if you stop for a natter
Folk.NATTER = {
	{ "Hello, duck! Sit down, you're making the place look untidy!", "I'm on my ninth cup of tea. I can see through time." },
	{ "I knitted this jumper myself! Took three winters and a small argument.", "She's knitting one for me next. Isn't that nice? She already knew my size." },
	{ "LEGS ELEVEN! Sorry. Practising.", "You've got to be quick here. Very quick." },
	{ "My Stanley won in nineteen eighty-two. Went for his prize.", "Lovely man. Took ages. Still is taking ages." },
	{ "Have you tried the sponge? Don't miss the sponge!", "Don't try the stew." },
	{ "I only come for the gossip. Ask me anything!", "Not about the cellar. Ask me anything else." },
	{ "Ooh, look at your little trainers! I had trainers once.", "Ran very nicely in them. Had to." },
	{ "Watch yourself, I'm one off every single week!", "It's a gift, being one off. Keeps you upstairs." },
	{ "She's ninety if she's a day, our Mabel.", "Mind you, she was ninety when I was at school." },
	{ "Beautiful night for it! Well. It's chucking it down, but BEAUTIFUL.", "Road floods, you know. Then nobody can leave. Cosy!" },
}
Folk.BYE = {
	"Mind how you go!", "Ta-ra, duck!", "Those poor mites...", "Should we take them? ...No. No.", "Lock your door, love. If you've got one.",
	"Don't let her tuck you in too tight.", "Night night! Keep your eyes open!", "I've left the cat out!", "Sorry, poppet. Sorry.",
}
local ACTS = { "dab", "dab", "dab", "tea", "tea", "knit", "paper", "laugh", "laugh", "doze", "card", "wave" }

function Folk.fill(lines, clues, number)
	local function cap(s) return s:sub(1, 1):upper() .. s:sub(2) end
	local out = {}
	for i, l in lines do
		local s = l[1]:gsub("{tea}", clues.tea):gsub("{TEA}", cap(clues.tea)):gsub("{cat}", clues.cat):gsub("{CAT}", clues.cat:upper()):gsub("{number}", tostring(number or ""))
		out[i] = { s, l[2] }
	end
	return out
end

---------------------------------------------------------------- THINGS IN THEIR HANDS
local function piece(npc, limb, size, offset, colour, material, shape)
	local base = npc.model:FindFirstChild(limb)
	if not base then return end
	local p = Instance.new("Part")
	p.Name, p.Size, p.Color, p.Material = "Held", size, colour, material or Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, false, false, true, false
	p.CFrame = base.CFrame * offset
	local w = Instance.new("Weld")
	w.Part0, w.Part1, w.C0, w.Parent = base, p, offset, p
	p.Parent = npc.model
	return p
end
local UP = CFrame.Angles(0, 0, math.pi / 2)
local ALONG = CFrame.Angles(0, math.pi / 2, 0)
function Folk.hold(npc, what)
	if what == "tea" or what == "pour" then
		if what == "pour" then
			piece(npc, "RightHand", V(0.8, 0.75, 0.75), CFrame.new(0, -0.2, -0.45), C(150, 74, 60), nil, Enum.PartType.Ball)
			piece(npc, "RightHand", V(0.55, 0.14, 0.14), CFrame.new(0, -0.15, -0.95) * ALONG * CFrame.Angles(0, 0, 0.4), C(150, 74, 60), nil, Enum.PartType.Cylinder)
		else
			piece(npc, "RightHand", V(0.36, 0.34, 0.34), CFrame.new(0, -0.05, -0.25) * UP, C(236, 232, 220), nil, Enum.PartType.Cylinder)
			piece(npc, "RightHand", V(0.03, 0.28, 0.28), CFrame.new(0, 0.13, -0.25) * UP, C(150, 96, 52), nil, Enum.PartType.Cylinder)
		end
	elseif what == "knit" then
		for _, side in { "LeftHand", "RightHand" } do
			local s = side == "LeftHand" and -1 or 1
			piece(npc, side, V(0.05, 0.05, 0.95), CFrame.new(-s * 0.2, -0.05, -0.35) * CFrame.Angles(0, s * 0.5, 0), C(214, 190, 130), Enum.Material.Metal)
		end
		piece(npc, "LeftHand", V(0.55, 0.5, 0.08), CFrame.new(0.3, -0.4, -0.45), C(200, 60, 90), Enum.Material.Fabric)
		piece(npc, "LowerTorso", V(0.45, 0.45, 0.45), CFrame.new(0.55, -0.1, -0.8), C(200, 60, 90), Enum.Material.Fabric, Enum.PartType.Ball)
	elseif what == "paper" then
		for _, s in { -1, 1 } do
			local p = piece(npc, "UpperTorso", V(0.85, 1.15, 0.04), CFrame.new(s * 0.4, 0, -1.5) * CFrame.Angles(0.2, -s * 0.22, 0), C(226, 220, 204), Enum.Material.Cardboard)
			for i = 1, 5 do
				piece(npc, "UpperTorso", V(0.65, i == 1 and 0.14 or 0.05, 0.02), CFrame.new(s * 0.4, 0.55 - i * 0.18, -1.5) * CFrame.Angles(0.2, -s * 0.22, 0) * CFrame.new(0, 0, 0.035), C(60, 56, 52))
			end
		end
	elseif what == "dab" or what == "card" then
		piece(npc, "RightHand", V(0.55, 0.2, 0.2), CFrame.new(0, -0.25, -0.15) * UP, C(176, 30, 34), nil, Enum.PartType.Cylinder)
		piece(npc, "RightHand", V(0.14, 0.26, 0.26), CFrame.new(0, -0.55, -0.15) * UP, C(240, 232, 214), nil, Enum.PartType.Cylinder)
	elseif what == "sweep" then
		piece(npc, "RightHand", V(0.14, 4.2, 0.14), CFrame.new(0, -0.9, -0.5) * CFrame.Angles(0.3, 0, 0), C(120, 86, 52), Enum.Material.Wood)
		piece(npc, "RightHand", V(1.3, 0.55, 0.3), CFrame.new(0, -2.95, -1.15) * CFrame.Angles(0.3, 0, 0), C(196, 160, 96), Enum.Material.Fabric)
	elseif what == "book" then
		piece(npc, "RightHand", V(0.4, 0.55, 0.4), CFrame.new(0, -0.35, -0.2), C(90, 56, 36), Enum.Material.Wood)
	end
end
function Folk.coat(npc) -- coat on, torch out: they're off
	for _, d in npc.model:GetChildren() do if d.Name == "Held" then d:Destroy() end end
	local coat = ({ C(58, 62, 50), C(70, 46, 40), C(40, 48, 74), C(92, 86, 74), C(52, 40, 58) })[rng:NextInteger(1, 5)]
	local ut = npc.model:FindFirstChild("UpperTorso")
	if not ut then return end
	local s = ut.Size
	piece(npc, "UpperTorso", V(s.X * 1.12, s.Y * 1.05, s.Z * 1.25), CFrame.new(), coat, Enum.Material.Fabric)
	piece(npc, "LowerTorso", V(s.X * 1.14, s.Y * 0.9, s.Z * 1.3), CFrame.new(0, -0.45, 0), coat, Enum.Material.Fabric)
	piece(npc, "RightHand", V(0.8, 0.26, 0.26), CFrame.new(0, -0.1, -0.35) * ALONG, C(40, 40, 46), Enum.Material.Metal, Enum.PartType.Cylinder)
	local lens = piece(npc, "RightHand", V(0.1, 0.3, 0.3), CFrame.new(0, -0.1, -0.8), C(255, 240, 200), Enum.Material.Neon)
	if lens then
		local l = Instance.new("SpotLight")
		l.Face, l.Angle, l.Range, l.Brightness, l.Shadows, l.Color = Enum.NormalId.Front, 50, 30, 2.5, true, C(255, 236, 200)
		l.Parent = lens
	end
end

---------------------------------------------------------------- BINGO NIGHT
local function seatsByTable()
	local tables, named = {}, {}
	for _, seat in CollectionService:GetTagged("GrandmaSeat") do
		if seat:IsDescendantOf(hall) and not seat:GetAttribute("Taken") then
			local who, t = seat:GetAttribute("For"), seat:GetAttribute("Table")
			if who then named[who] = seat
			elseif t then tables[t] = tables[t] or {} table.insert(tables[t], seat) end
		end
	end
	return tables, named
end
local function guest(m, kind, number, seat, act)
	local npc = Kit.newNPC(kind, m.junk)
	if seat then npc.sit(seat) else npc.put(m.spots.GrandmaCorner.Position) end
	if act then
		npc.model:SetAttribute("Act", act)
		npc.act = act
		Folk.hold(npc, act)
	end
	local g = { npc = npc, number = number, kind = kind }
	table.insert(m.guests, g)
	return g
end
function Folk.populate(m, quiet)
	local numbers, used = {}, {}
	for _, info in m.players do used[info.number] = true end
	for i = 1, 30 do if not used[i] then table.insert(numbers, i) end end
	rng:Shuffle(numbers)
	local tables, named = seatsByTable()
	local keys = {}
	for t in tables do table.insert(keys, t) end
	table.sort(keys)
	rng:Shuffle(keys)
	local function anySeat()
		for _, t in keys do if #tables[t] > 0 then return table.remove(tables[t]) end end
		return nil
	end
	m.dot = guest(m, "Dot", 31, named.Dot or anySeat(), "knit")
	m.reg = guest(m, "Reg", table.remove(numbers), named.Reg or anySeat(), "paper")
	-- the rest of the village, in twos and threes, with chairs left over for the kids
	local kinds = {}
	for i = 1, 28 do kinds[i] = string.format("V%02d", i) end
	rng:Shuffle(kinds)
	kinds[#kinds + 1] = "Vicar"
	local want, made = 44, 0
	for _, t in keys do
		if made >= want then break end
		local free = tables[t]
		rng:Shuffle(free)
		local n = math.min(rng:NextNumber() < 0.55 and 2 or 3, #free - (rng:NextNumber() < 0.7 and 2 or 1), want - made)
		local pair = n >= 2 and rng:NextNumber() < 0.35
		for i = 1, n do
			made += 1
			local act = (pair and i <= 2) and "laugh" or ACTS[rng:NextInteger(1, #ACTS)]
			local g = guest(m, kinds[(made - 1) % #kinds + 1], numbers[made], table.remove(free), act)
			g.number = g.number or (32 + made)
			if not quiet then
				local natter = Folk.NATTER[rng:NextInteger(1, #Folk.NATTER)]
				local name = g.kind == "Vicar" and "The Vicar" or "Guest"
				g.natter = Kit.newPrompt(m, g.npc.root, "Natter", name, 0, function(player)
					if g.npc.model:GetAttribute("Calling") then return end
					Kit.talk(m, player, g.npc, name, { { natter[1], "happy" }, { natter[2], "whisper" } })
				end, 5)
			end
		end
	end
	map:SetAttribute("Crowd", made + 2)
end

-- the ones on their feet
function Folk.standing(m, kind, spot, lookAt, act)
	local npc = Kit.newNPC(kind, m.junk)
	npc.put(spot, lookAt)
	npc.play("standIdle")
	if act then npc.model:SetAttribute("Act", act) Folk.hold(npc, act) end
	return npc
end

-- a couple dancing by the gramophone
function Folk.dancers(m)
	local gramophone = hall:FindFirstChild("Gramophone", true)
	local centre = gramophone and gramophone:GetPivot().Position + V(-5, 0, -2) or Place.at(38, 0, 88)
	centre = V(centre.X, Place.ORIGIN.Y, centre.Z)
	local a, b = Folk.standing(m, "V07", centre + V(1.1, 0, 0), centre), Folk.standing(m, "V27", centre - V(1.1, 0, 0), centre)
	a.model:SetAttribute("Act", "dance")
	b.model:SetAttribute("Act", "dance")
	m.dancers = { a, b }
	task.spawn(function()
		local angle = 0
		while m.running and a.model.Parent and b.model.Parent and not m.gone do
			angle += task.wait(0.066) * 0.9
			for i, npc in { a, b } do
				local at = centre + V(math.cos(angle + i * math.pi), 0, math.sin(angle + i * math.pi)) * (1.1 + math.sin(angle * 1.7) * 0.25)
				local cf = CFrame.lookAt(at, centre) + V(0, npc.foot + math.abs(math.sin(angle * 3.2)) * 0.14, 0)
				npc.root.CFrame = cf
				npc.model:SetAttribute("At", cf)
			end
		end
	end)
end

---------------------------------------------------------------- EVERYBODY GOES HOME, on the coach
-- The ones nearest the door put their coats on and walk out to it; the rest are already in their seats by the time you get there.
-- Returns straight away, with two functions: is anybody still on their way, and hurry them all up.
local RIDING = { "chat", "chat", "laugh", "laugh", "clap", "wave", "wave", "tea", "doze" }
function Folk.goHome(m, coach)
	m.gone, m.homers = true, {}
	local door = m.spots.WayOut.Position
	local seats = {}
	for _, d in coach:GetChildren() do if d.Name:match("^Rider%d") or d.Name:match("^Stand%d") then table.insert(seats, d) end end
	table.sort(seats, function(x, y) return x.Name < y.Name end)
	local function aboard(npc)
		if not npc.model.Parent then return end
		local seat = table.remove(seats, 1)
		if not seat then npc.model:Destroy() return end
		for _, d in npc.model:GetChildren() do if d.Name == "Held" and d:FindFirstChildOfClass("SpotLight") then d:Destroy() end end
		npc.aboard = true -- (and no more walking)
		Kit.stopWalking(npc)
		npc.act = RIDING[rng:NextInteger(1, #RIDING)]
		npc.model:SetAttribute("Act", nil)
		npc.model:SetAttribute("Bye", nil)
		if seat.Name:match("^Stand") then -- no seats left: holding on in the middle
			npc.put(seat.Position, seat.Position - coach:GetPivot().RightVector * 10)
			npc.play("standIdle", rng:NextNumber(0.8, 1.1))
			npc.model:SetAttribute("Speed", 0)
			npc.model:SetAttribute("SitStyle", "strap")
			npc.model:SetAttribute("Standing", true)
		else npc.sit(seat) end
		npc.model:SetAttribute("OnCoach", true)
	end
	local list = {}
	for _, g in m.guests do
		if g.natter then g.natter:Destroy() end
		if not g.taken and g ~= m.dot and g.npc.model.Parent then table.insert(list, g) end
		table.insert(m.homers, g)
	end
	for _, npc in m.dancers or {} do npc.model:Destroy() end
	table.sort(list, function(x, y) return (x.npc.root.Position - door).Magnitude < (y.npc.root.Position - door).Magnitude end)
	local walkers = {}
	for i, g in list do if i % 3 == 1 and #walkers < 7 then table.insert(walkers, g) end end
	for _, npc in { m.maureen, m.brenda } do table.insert(walkers, { npc = npc }) end
	Kit.lockDoor("FrontDoor", false)
	Kit.openDoor("FrontDoor")
	local step = coach.DoorSpot.Position
	local left = #walkers
	local function on(g) -- (once each)
		if g.aboard then return end
		g.aboard = true
		left -= 1
		aboard(g.npc)
	end
	for i, g in walkers do
		local npc = g.npc
		task.delay(0.3 + i * 0.6, function()
			if g.aboard then return end
			if npc.seat then
				local seat = npc.seat
				local back = seat.Position - seat.CFrame.LookVector * 1.8
				npc.put(V(back.X, Place.ORIGIN.Y, back.Z), door)
			end
			npc.model:SetAttribute("Act", nil)
			npc.model:SetAttribute("Bye", Folk.BYE[rng:NextInteger(1, #Folk.BYE)])
			Folk.coat(npc)
			if Kit.walkTo(npc, door, rng:NextNumber(9, 11)) and Kit.walkTo(npc, V(step.X, door.Y, step.Z + 34), 10) then Kit.walkTo(npc, V(step.X, door.Y, step.Z), 10) end
			on(g)
		end)
	end
	local n = 0
	for _, g in list do -- the others, a few at a time, in the dark
		if not table.find(walkers, g) then
			n += 1
			task.delay(0.8 + n * 0.12, function()
				if #seats <= #walkers then g.npc.model:Destroy() else Folk.coat(g.npc) aboard(g.npc) end
			end)
		end
	end
	task.delay(2, function() if m.dot and m.dot.npc.model.Parent then m.dot.npc.model:Destroy() end end)
	task.spawn(function() while m.running and left > 0 do map:SetAttribute("Crowd", left) task.wait(0.5) end map:SetAttribute("Crowd", 0) end)
	m.maureen, m.brenda = nil, nil
	-- boarding(), and hurry() for when you've waited long enough
	return function() return left > 0 end, function()
		for _, g in walkers do if not g.aboard then on(g) end end
	end
end
-- the film's version (GrandmaFilms): everybody's in their coats and in their seats before it starts. Gives back a dozen who'll be seen running for it
function Folk.allAboard(m, coach)
	m.gone, m.homers = true, {}
	local seats = {}
	for _, d in coach:GetChildren() do if d.Name:match("^Rider%d") or d.Name:match("^Stand%d") then table.insert(seats, d) end end
	table.sort(seats, function(x, y) return x.Name < y.Name end)
	local people = {}
	for _, g in m.guests do
		if g.natter then g.natter:Destroy() end
		if not g.taken and g ~= m.dot and g.npc.model.Parent then table.insert(people, g.npc) end
		table.insert(m.homers, g)
	end
	for _, npc in m.dancers or {} do npc.model:Destroy() end
	if m.dot and m.dot.npc.model.Parent then m.dot.npc.model:Destroy() end
	for i, npc in { m.maureen or false, m.brenda or false } do if npc then table.insert(people, i, npc) end end
	m.maureen, m.brenda = nil, nil
	local runners = {}
	for i, npc in people do
		local seat = table.remove(seats, 1)
		if not seat then npc.model:Destroy() continue end
		for _, a in { "Act", "Bye", "Calling" } do npc.model:SetAttribute(a, nil) end
		Kit.stopWalking(npc)
		Folk.coat(npc)
		for _, d in npc.model:GetDescendants() do if d:IsA("SpotLight") then d.Shadows, d.Brightness = false, 1.2 end end
		npc.act = RIDING[rng:NextInteger(1, #RIDING)]
		if seat.Name:match("^Stand") then -- no seats left: holding on in the middle
			npc.put(seat.Position, seat.Position - coach:GetPivot().RightVector * 10)
			npc.play("standIdle", rng:NextNumber(0.8, 1.1))
			npc.model:SetAttribute("Speed", 0)
			npc.model:SetAttribute("SitStyle", "strap")
			npc.model:SetAttribute("Standing", true)
		else npc.sit(seat) end
		npc.model:SetAttribute("OnCoach", true)
		if #runners < 11 and (i <= 2 or i % 2 == 0) then table.insert(runners, npc.model) end
	end
	map:SetAttribute("Crowd", 0)
	return runners
end
-- everybody on the coach, for the film. style = what they're doing, who = a player for them all to stare at
function Folk.riders(m, style, who)
	for _, c in m.junk:GetChildren() do
		if c:GetAttribute("OnCoach") then
			if not c:GetAttribute("Standing") then c:SetAttribute("SitStyle", style) end
			c:SetAttribute("LookAt", who and who.UserId)
			c:SetAttribute("FullTurn", who and true or nil)
		end
	end
end
function Folk.coachGone(m) for _, c in m.junk:GetChildren() do if c:GetAttribute("OnCoach") then c:Destroy() end end end

-- and they never got past the gate: there they all are, downstairs
function Folk.downstairs(m, sub)
	for _, g in m.homers or m.guests do
		local chair = sub.Props:FindFirstChild("FamilyChair" .. tostring(g.number))
		local seat = chair and (chair:IsA("Seat") and chair or chair:FindFirstChildWhichIsA("Seat", true))
		if seat and not seat:GetAttribute("Taken") then
			if g.npc.model.Parent then g.npc.model:Destroy() end
			g.npc = Kit.newNPC(g.kind, m.junk)
			g.npc.sit(seat)
			g.npc.model:SetAttribute("SitStyle", "doze")
			g.taken = true
		end
	end
end

return Folk
end
