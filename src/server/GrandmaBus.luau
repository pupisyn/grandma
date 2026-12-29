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
	Kit.on("reset", function() Kit.busHere(true) end)

	-- everybody watches the journey together. Carries on when they've all finished (or skipped it)
	function Kit.rideIn(m)
		local list, waiting = {}, {}
		for player in m.players do table.insert(list, player) waiting[player] = true end
		table.sort(list, function(a, b) return a.UserId < b.UserId end)
		ride:SetAttribute("Off", nil)
		local heard = ride.OnServerEvent:Connect(function(player, what) if what == "done" then waiting[player] = nil end end)
		for _, player in list do ride:FireClient(player, "play", list) end
		local began = os.clock()
		while os.clock() - began < 55 do
			task.wait(0.1)
			local left = false
			for player in waiting do if player.Parent and m.players[player] then left = true end end
			if not left then break end
		end
		heard:Disconnect()
		ride:SetAttribute("Off", true)
	end
end
