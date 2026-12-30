-- WHO'S STANDING ABOUT IN THE VILLAGE, and the stall, ledger and stats boards
local Players = game:GetService("Players")
return function(Kit)
local remote, lobby, Data, newNPC = Kit.remote, Kit.lobby, Kit.Data, Kit.newNPC
	-- stand (or sit) where the lobby says, if it has a part for them
	local function mark(name, fallback) local p = lobby:FindFirstChild(name, true) return p and p:IsA("BasePart") and p or fallback end
	local folder = Instance.new("Folder")
	folder.Name = "LobbyPeople"
	folder.Parent = lobby
	local function talker(npc, name, lines)
		local prompt = Instance.new("ProximityPrompt")
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.ActionText, prompt.ObjectText, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = "Talk", name, 9, false
		local at = {}
		prompt.Triggered:Connect(function(player)
			if Kit.blocked and Kit.blocked(player, npc.root) then return end
			at[player] = (at[player] or 0) % #lines + 1
			if Kit.chat then Kit.chat(player, npc, name, { lines[at[player]] })
			else remote:FireClient(player, "say", name, lines[at[player]], 6) end
		end)
		Players.PlayerRemoving:Connect(function(player) at[player] = nil end)
		prompt.Parent = npc.root
	end
	local function opener(part, text, object, window, tab)
		if not part then return end
		local prompt = Instance.new("ProximityPrompt")
		prompt.Style = Enum.ProximityPromptStyle.Custom
		prompt.ActionText, prompt.ObjectText, prompt.MaxActivationDistance, prompt.RequiresLineOfSight = text, object, 11, false
		prompt.Triggered:Connect(function(player) remote:FireClient(player, "menu", window, tab) end)
		prompt.Parent = part
	end
	local w = newNPC("Whitlock", folder)
	w.put(Vector3.new(390, 6.1, 14), Vector3.new(400, 6, 34))
	w.play("elderIdle")
	talker(w, "Mr Whitlock", {
		"EVENING! Off to Mabel's bingo? Smashing! Hop on the bus, and keep your wits in your pocket!",
		"If a friend gets taken, they'll be in the cellar cage. Be quick about it.",
		"Crouch if you want to be quiet. She hears running a mile off.",
		"The Regulars don't move while you're looking at them. So don't blink.",
		"Look at her glasses, her brooch, how she takes her tea. You'll be asked later.",
	})
	local reg = newNPC("Reg", folder)
	local function seat(cf) -- somewhere to sit
		local s = Instance.new("Seat")
		s.Name, s.Size, s.CFrame, s.Transparency, s.Anchored, s.CanCollide, s.Disabled = "Sit", Vector3.new(1.6, 0.2, 1.4), cf, 1, true, false, true
		s.Parent = folder
		return s
	end
	reg.sit(seat(CFrame.lookAt(Vector3.new(386, 7.8, -20.1), Vector3.new(386, 7.8, 0)))) -- on the bench by the stone
	talker(reg, "Reg", { "TWO LITTLE DUCKS! Twenty-two! Ha! I never get tired of it!", "Is it my turn yet? I've been sat here since... what year is it?", "There's an empty chair downstairs, you know. She keeps it warm." })
	local brenda = newNPC("Brenda", folder)
	brenda.put(lobby.Garden.BrendaSpot.Position, lobby.Garden.ShopSpot.Position)
	brenda.play("elderIdle")
	opener(lobby.Garden.ShopSpot, "Look at today's shelf", "Lost Property", "shop", "today")
	opener(lobby.Garden:FindFirstChild("CaseSpot", true), "Open a case", "The cases", "shop", "cases")
	opener(lobby.Garden.LedgerBook, "Read", "The Ledger", "ledger")
	opener(lobby.Boards.MyStats.Face, "See more", "Your stats", "stats")
	local gran = newNPC("Grandma", folder)
	gran.play("elderIdle")
	gran.put(lobby.Cottage.GrandmaStand.Position, lobby.Cottage.GrandmaStand.Position - Vector3.xAxis * 10)
	gran.model:SetAttribute("HeadTrack", true)
	talker(gran, "Grandma", {
		"Hello, my dear! Are you coming to my bingo night? We've saved you a seat.",
		"Don't be shy. Everybody gets a number. Everybody gets a biscuit.",
		"You remind me of someone. She stayed as well.",
	})
	-- a few more of the village, minding their own business
	local vicar = newNPC("Vicar", folder)
	vicar.put(Vector3.new(357, 6.1, -8), Vector3.new(340, 6, -14))
	vicar.play("standIdle")
	talker(vicar, "The Vicar", { "Thirty-one stones. I did the services myself. There was nobody in any of them.", "I've dug a thirty-second. Just to be tidy." })
	local farmer = newNPC("Clive", folder)
	farmer.put(Vector3.new(393.5, 6.1, -12.5), Vector3.new(400, 6, 20)) -- (not in front of a bay: he'd be stood in the bus film)
	farmer.play("standIdle")
	talker(farmer, "Clive", { "Clive! I drive the bus! Best job in the world, apart from the sheep!", "I drop 'em at the hall every week. Funny... I never seem to pick many up." })
	local flowers = newNPC("V06", folder)
	flowers.sit(seat(CFrame.lookAt(Vector3.new(420, 7.8, 29.9), Vector3.new(420, 7.8, 0))))
	talker(flowers, "Ivy", { "Sweetpeas. She does love her sweetpeas. They grow lovely in the cellar.", "Don't let go of each other's hands in there, my loves." })
	while true do
		Data.refreshBoards(lobby.Boards)
		task.wait(120)
	end
end
