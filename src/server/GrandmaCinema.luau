-- FILMS: one for everybody. Kit.film(m, name, args, secs, cues) shows it to the whole team at once and waits for it.
-- (What's in them is in ReplicatedStorage.GrandmaFilms. Client.GrandmaCinema points the camera.)
-- Anybody can vote to skip. More than half of you, and it stops for everybody.
return function(Kit)
	local cine = Kit.newRemote("RemoteEvent", "GrandmaCine")
	local rootOf, anyoneLeft = Kit.rootOf, Kit.anyoneLeft
	local on -- what's showing
	local ids = 0
	local function send(f, ...) for p in f.who do if p.Parent then cine:FireClient(p, ...) end end end
	local function count(f)
		local n, all = 0, 0
		for p in f.who do if p.Parent then all += 1 if f.votes[p] then n += 1 end end end
		return n, math.floor(all / 2) + 1
	end
	-- something to vote on: { id, who, votes, skipped }
	function Kit.showing(who)
		ids += 1
		on = { id = ids, who = who, votes = {}, done = {} }
		return on
	end
	function Kit.sendVotes(f) send(f, "votes", f.id, count(f)) end
	cine.OnServerEvent:Connect(function(player, what, id)
		local f = on
		if not f or f.id ~= id or not f.who[player] then return end
		if what == "skip" then
			f.votes[player] = true
			local n, need = count(f)
			if n >= need then f.skipped = true end
			Kit.sendVotes(f)
		elseif what == "done" then f.done[player] = true end
	end)

	-- everybody has to be there before it starts. If somebody won't come, the others can go and fetch them
	function Kit.waitFor(m, at, words, radius)
		local pos = typeof(at) == "Vector3" and at or at.Position
		local far = false
		for _, p in Kit.free(m) do if (rootOf(p).Position - pos).Magnitude > (radius or 34) then far = true end end
		if not far then return anyoneLeft(m) end
		return Kit.gather(m, { text = words or "Wait for everybody", at = at, radius = radius or 34, patience = 40, fetch = true })
	end

	-- cues = { { seconds, function } }: things the server does while it's on. Returns true if they skipped it
	function Kit.film(m, name, args, secs, cues)
		if not anyoneLeft(m) and next(m.audience) == nil then return true end
		local who, list, held = {}, {}, {}
		for p in m.audience do if p.Parent then who[p] = true end end
		for p in m.players do who[p] = true table.insert(list, p) end
		for p in m.captured do if p.Parent then table.insert(list, p) end end
		table.sort(list, function(a, b) return a.UserId < b.UserId end)
		local f = Kit.showing(who)
		m.filming = f
		local was = m.scripted
		m.scripted = true
		Kit.tell(m, "hunting", nil)
		for p, info in m.players do -- nobody goes anywhere
			info.safeUntil = os.clock() + (secs or 60) + 8
			Kit.leaveCupboard(p, info)
			Kit.closeTask(p)
			local r = rootOf(p)
			if r and not r.Anchored then r.Anchored = true held[p] = r end
		end
		local starts = workspace:GetServerTimeNow() + 0.45
		if game:GetService("RunService"):IsStudio() then starts -= workspace:GetAttribute("GrandmaFilmFrom") or 0 end -- Studio only: start part of the way through
		send(f, "play", f.id, name, starts, args or {}, list)
		Kit.sendVotes(f)
		if workspace:GetAttribute("GrandmaNoFilms") and game:GetService("RunService"):IsStudio() then task.wait(0.8) f.skipped = true end
		cues = cues or {}
		local next_ = 1
		while not f.skipped and workspace:GetServerTimeNow() - starts < (secs or 60) + 5 do
			local t = workspace:GetServerTimeNow() - starts
			while cues[next_] and t >= cues[next_][1] do task.spawn(cues[next_][2]) next_ += 1 end
			local left = false
			for p in who do if p.Parent and not f.done[p] then left = true end end
			if not left then break end
			task.wait(0.05)
		end
		send(f, "stop", f.id)
		for p, r in held do if r.Parent then r.Anchored = false end end
		for p, info in m.players do info.safeUntil = os.clock() + 4 end
		if on == f then on = nil end
		m.filming, m.scripted = nil, was
		return f.skipped == true
	end
end
