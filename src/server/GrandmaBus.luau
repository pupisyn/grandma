-- THE BUS: the film on the way in (Client.GrandmaRide shows it), and whether the bus is standing outside the hall.
local ServerStorage = game:GetService("ServerStorage")
return function(Kit)
	local ride = Kit.newRemote("RemoteEvent", "GrandmaRide")
	local yard = Kit.AREAS.yard
	local bus = yard.Props:FindFirstChild("Bus")

	-- Kit.busHere(false) while nobody can see it, and there's no way home
	function Kit.busHere(here)
		if bus then bus.Parent = here and yard.Props or ServerStorage end
	end
	-- the coach that takes everybody home (Tools.GrandmaCoachBuild). Only there for the one scene
	local coach = yard.Props:FindFirstChild("Coach")
	function Kit.coachHere(here)
		if coach then coach.Parent = here and yard.Props or ServerStorage end
		return coach
	end
	Kit.on("reset", function() Kit.busHere(true) Kit.coachHere(false) end)
	Kit.coachHere(false)

	-- everybody watches the journey together. Carries on when they've all finished (or skipped it)
	function Kit.rideIn(m)
		local list, waiting, who = {}, {}, {}
		for player in m.players do table.insert(list, player) waiting[player], who[player] = true, true end
		local vote = Kit.showing(who) -- (GrandmaCinema counts who wants to skip it)
		table.sort(list, function(a, b) return a.UserId < b.UserId end)
		ride:SetAttribute("Off", nil)
		local heard = ride.OnServerEvent:Connect(function(player, what) if what == "done" then waiting[player] = nil end end)
		for _, player in list do ride:FireClient(player, "play", list, vote.id) end
		Kit.sendVotes(vote)
		local began, stopped = os.clock(), false
		while os.clock() - began < 55 do
			task.wait(0.1)
			if vote.skipped and not stopped then stopped = true for player in waiting do if player.Parent then ride:FireClient(player, "skip") end end end
			local left = false
			for player in waiting do if player.Parent and m.players[player] then left = true end end
			if not left then break end
		end
		heard:Disconnect()
		ride:SetAttribute("Off", true)
	end
end
