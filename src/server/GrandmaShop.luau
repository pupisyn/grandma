-- THE LOST PROPERTY OFFICE: buying from today's shelf, opening cases, and what everybody's wearing.
-- Everything is decided here on the server. The screens only play the show (Client.GrandmaStall).
local Players = game:GetService("Players")
return function(Kit)
local Config, Data, rng = Kit.Config, Kit.Data, Random.new()
local C = Config.Cosmetics
local openRemote = Kit.newRemote("RemoteFunction", "GrandmaOpen")
local last, dirty = {}, {}
local STUDIO = game:GetService("RunService"):IsStudio()

local function saveSoon(player) -- a case has just been opened: don't lose it
	if dirty[player] then return end
	dirty[player] = true
	task.delay(12, function()
		dirty[player] = nil
		if player.Parent then Data.save(player, false) end
	end)
end

---------------------------------------------------------------- OPENING A CASE
openRemote.OnServerInvoke = function(player, caseId)
	local p, case = Data.get(player), type(caseId) == "string" and C.case(caseId) or nil
	if not p or not case then return nil end
	if last[player] and os.clock() - last[player] < 1 then return nil end
	last[player] = os.clock()
	local day = C.day()
	local free = case.daily == true and p.freeTin ~= day
	if case.crate then
		if (p.crates[case.crate] or 0) < 1 then return nil end
		p.crates[case.crate] -= 1
	elseif free then p.freeTin = day
	elseif not Data.spend(player, case.price) then return nil end

	local key, limit = case.crate and "crate" or "pity", case.crate and C.CRATE_PITY or C.PITY
	p.luck[key] = (p.luck[key] or 0) + 1
	local item = C.roll(case, rng, p.luck[key] >= limit)
	if STUDIO and workspace:GetAttribute("GrandmaDrop") then item = C.item(workspace:GetAttribute("GrandmaDrop")) or item end -- (testing: always this one)
	local rarity = C.rarity(item)
	if rarity.order >= 5 then p.luck[key] = 0 end
	p.luck.opened = (p.luck.opened or 0) + 1
	local again = Data.owns(player, item)
	if again then p.buttons += rarity.back else p.owned[item.id] = true end
	saveSoon(player)
	task.delay(7.4, function() -- the money and the wardrobe catch up once the reel has stopped
		if not player.Parent then return end
		Data.push(player)
		if rarity.order >= 5 then
			for _, other in Players:GetPlayers() do if other ~= player and not (Kit.match and Kit.match.audience[other]) then Kit.remote:FireClient(other, "drop", player.DisplayName, item.id) end end
		end
	end)
	return { item = item.id, again = again, back = again and rarity.back or 0, free = free }
end

---------------------------------------------------------------- BUYING, WEARING AND CHOOSING
Kit.action.OnServerEvent:Connect(function(player, kind, a, b)
	local p = Data.get(player)
	if not p then return end
	if kind == "buy" and type(a) == "string" then
		local e = C.onShelf(C.day(), a)
		if e and not Data.owns(player, e.item) and Data.spend(player, e.price) then
			p.owned[e.item.id] = true
			if e.item.slot ~= "emote" then p.equipped[e.item.slot] = e.item.id end -- on it goes
			Data.push(player)
			saveSoon(player)
		end
	elseif kind == "pack" and type(a) == "string" then
		if not (Kit.match and Kit.match.audience[player]) then Data.pack(player, a) end
	elseif kind == "upgrade" and type(a) == "string" then
		Data.upgrade(player, a)
		saveSoon(player)
	elseif kind == "wear" and type(a) == "string" then
		local item = C.item(a)
		if not item or item.slot == "emote" or not Data.owns(player, item) then return end
		if p.equipped[item.slot] == a then p.equipped[item.slot] = C.FREE[item.slot] else p.equipped[item.slot] = a end
		Data.push(player)
	elseif kind == "emote" then -- (everybody's screen acts it out: Client.GrandmaEmotes)
		local item = type(a) == "string" and C.item(a) or nil
		if not a then player:SetAttribute("Emote", nil) return end
		if not item or item.slot ~= "emote" or not Data.owns(player, item) then return end
		if player:GetAttribute("Captured") or player:GetAttribute("Hiding") or player:GetAttribute("Carrying") then return end
		player:SetAttribute("EmoteAt", workspace:GetServerTimeNow())
		player:SetAttribute("Emote", a)
		local m, root = Kit.match, Kit.rootOf(player)
		if m and m.players[player] and root and Kit.noise then Kit.noise(m, root.Position, a == "emote_house" and 60 or 14, player) end -- (it isn't exactly quiet)
	elseif kind == "look" and (a == "tone" or a == "hair" or a == "hairColour") and type(b) == "number" and b == math.floor(b) and b >= 1 and b <= Data.LOOKS[a] then
		p.look[a] = b
		Data.push(player)
	end
end)
Players.PlayerRemoving:Connect(function(player) last[player], dirty[player] = nil, nil end)
end
