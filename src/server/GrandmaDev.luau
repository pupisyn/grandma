-- STUDIO ONLY: for trying things out while you're making the game. It does nothing in the published game.
-- While you're playing in Studio, select Workspace (on the Server) and set the attribute GrandmaDo to one of these:
--   scare runPast      any scare from GrandmaScares, on whoever's nearest (or fingers, if you're hiding, or door: she's behind the next one you open, or mirror: look in one)
--   call               Grandma calls your number
--   give marbles       any item, straight into your hand      traps   lay some
--   blind              (once she's the Thing) no more glasses
--   mode stroll        or chase, stare, idle: what Grandma's up to
--   thing              she turns into the other one
--   night / day        the small hours, or not
--   gran 0 0 40        put Grandma there (building numbers)
--   explore photos     or clocks, wireless, cat, film: start one of the exploring jobs
--   skip               finish the jobs on the list
--   end clean          stop here, with that ending (any key from Config.Endings: clean, some, caught, sacrifice, burn, family, early, sleep, winner, quiet, mended, house)
--   lastfilm quiet     only show that ending's film, then carry on
--   buttons 500        pocket money
--   state              writes what she's thinking into the attribute GrandmaState
return function(Kit)
	if not game:GetService("RunService"):IsStudio() then return end
	local HttpService = game:GetService("HttpService")
	local DO = {}
	function DO.scare(m, name)
		if name == "door" or name == "lunge" then m.doorSoon, m.nextDoor = name, 0 return "the next one" end
		if name == "fingers" or name == "mirror" then Kit.frightRemote:FireAllClients(name) return "true" end
		return tostring(Kit.scare(m, name))
	end
	function DO.traps(m) Kit.layTraps(m, { house = true, attic = true, cellar = true, sub = true }) return #m.traps end
	function DO.give(m, kind) for p in m.players do Kit.giveItem(p, kind, nil, { lit = true }) end end
	function DO.blind(m) if m.grandma.isTrue then m.grandma.blind() m.blind = true end end
	function DO.call(m) m.calling = true task.spawn(Kit.callPlayer, m, (next(m.players))) end
	function DO.mode(m, mode) m.mode, m.scripted = mode, false end
	function DO.thing(m) task.spawn(Kit.transform, m) end
	function DO.bench(m, kind, n)
		local p = next(m.players)
		local shows = {
			teeth = { kind = "teeth", title = "Brush your teeth", hint = "Drag the brush over every tooth until it shines. When the mirror steams up, wipe it with your sleeve." },
			clock = { kind = "clock", title = "The foyer clock", hint = "Eyes down's at seven, so that's what it should say. Drag the big hand round, then flick the pendulum.", at = tonumber(n) or 7 * 60 + 25, goal = 7 * 60 },
			knots = { kind = "knots", title = "Get them out!", hint = "Yank each loose end the way the arrow points.", n = tonumber(n) or 5, time = 60, pins = 4, speed = 1.25, wide = 34 },
		}
		Kit.openTask(m, p, { show = shows[kind], check = function(a) return a == "done" or a == 7 * 60 end }, function() end)
	end
	function DO.night() Kit.map:SetAttribute("Night", true) end
	function DO.day() Kit.map:SetAttribute("Night", nil) end
	function DO.gran(m, x, y, z) m.grandma.put(Kit.Place.at(tonumber(x), tonumber(y), tonumber(z))) end
	function DO.explore(m, name)
		if name == "film" then m.dialTarget = m.dialTarget or 5 task.spawn(Kit.oldFilm, m) return end
		if name == "watch" then m.dialTarget = m.dialTarget or 5 task.spawn(Kit.testFilm, m) return end
		task.spawn(Kit.exploring[name], m)
	end
	function DO.skip(m) for _, j in m.jobs do j.each, j.skip = nil, true j.done = j.need end end
	function DO.lastfilm(m, key) -- only its film
		local first = next(m.players)
		local was = m.holder
		m.ending = key
		if key == "sacrifice" then m.holder = first elseif key == "winner" then m.prizeFor = first elseif key == "family" then m.family[first] = m.players[first] end
		task.spawn(function()
			Kit.lastFilm(m)
			m.ending, m.holder, m.prizeFor, m.family = nil, was, nil, {}
		end)
	end
	DO["end"] = function(m, how)
		local e
		for _, one in Kit.Config.Endings do if one.key == how then e = one end end
		local good = e and e.good and how ~= "early"
		local first = next(m.players)
		if how == "sacrifice" then m.holder = first elseif how == "winner" then m.prizeFor = first elseif how == "family" then m.family[first] = m.players[first] end
		for p, info in m.players do info.escaped = good and p ~= m.holder end
		m.escaped, m.ending, m.quit = good and m.startCount or 0, how or "caught", true
	end
	function DO.buttons(m, n) for p in m.players do Kit.Data.add(p, tonumber(n) or 100) end end
	function DO.state(m)
		local g = m.grandma
		local at = g and g.root.Position - Kit.Place.ORIGIN
		local jobs = {}
		for _, j in m.jobs do table.insert(jobs, j.text .. " " .. j.done .. "/" .. j.need) end
		return HttpService:JSONEncode({
			act = m.act, mode = m.mode, scripted = m.scripted, state = g and g.model:GetAttribute("State"), at = at and string.format("%.1f %.1f %.1f", at.X, at.Y, at.Z), speed = g and g.model:GetAttribute("Speed"),
			target = m.target and m.target.Name, called = m.called and m.called.Name, left = m.calledUntil and math.floor(m.calledUntil - os.clock()), jobs = jobs, catches = m.junk:GetAttribute("PracticeCatches"),
		})
	end
	workspace:GetAttributeChangedSignal("GrandmaDo"):Connect(function()
		local line = workspace:GetAttribute("GrandmaDo")
		if type(line) ~= "string" or line == "" then return end
		workspace:SetAttribute("GrandmaDo", nil)
		local words = line:split(" ")
		local f, m = DO[table.remove(words, 1)], Kit.match
		if not f or not m then workspace:SetAttribute("GrandmaState", f and "no match on" or "what?") return end
		local ok, said = pcall(f, m, table.unpack(words))
		workspace:SetAttribute("GrandmaState", tostring(said))
		if not ok then warn("GrandmaDo:", said) end
	end)
end
