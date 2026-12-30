-- WHAT EVERYBODY'S WEARING, on this screen: skins, heads, backs, followers and trails. Puts them on and keeps them moving.
-- It goes by each player's attributes (Skin, Head, Back, Pet, Trail, Tone, Hair, HairColour, Cover), which the server sets.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local W = require(RS:WaitForChild("GrandmaWearables"))
local T = require(RS:WaitForChild("GrandmaTrails"))
local me = Players.LocalPlayer
local state = Ui.state
local FLAT = Vector3.new(1, 0, 1)
local SLOTS = { { "head", "Head" }, { "back", "Back" }, { "pet", "Pet" } }
W.KID = 0.78 -- how big things on the chest are, next to things on the head

local kits = {} -- [player] = { char, look, dirty, rigs, trail }
state.kits = kits -- (GrandmaMirrors)
local folder
local function drop(k, slot) if k.rigs[slot] then k.rigs[slot].model:Destroy() k.rigs[slot] = nil end end
local function clear(player)
	local k = kits[player]
	if not k then return end
	for _, s in SLOTS do drop(k, s[1]) end
	if k.trail then k.trail.destroy() end
	if k.look then k.look.destroy() end
	kits[player] = nil
end
local LOOKS = { Skin = true, Tone = true, Hair = true, HairColour = true, Cover = true }
local function watch(player) player.AttributeChanged:Connect(function(name) if LOOKS[name] and kits[player] then kits[player].dirty = true end end) end
Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do watch(p) end
Players.PlayerRemoving:Connect(clear)

-- nothing anybody's wearing lights up the room: that's what torches are for. (It can still glow by itself.)
local function unlit(model)
	for _, d in model:GetDescendants() do if d:IsA("Light") then d.Parent = nil end end
end
local function hide(r, on)
	if r.hidden == on then return end
	r.hidden = on
	for _, d in r.model:GetDescendants() do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 1 or 0
		elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("SurfaceGui") then d.Enabled = not on end
	end
end

RunService:BindToRenderStep("GrandmaWear", Enum.RenderPriority.Last.Value - 1, function(dt)
	local camera = workspace.CurrentCamera
	if not folder or folder.Parent ~= workspace then
		folder = Instance.new("Folder")
		folder.Name, folder.Parent = "GrandmaWearing", workspace
		for p in table.clone(kits) do clear(p) end
	end
	local eye, t, built = camera.CFrame.Position, os.clock(), 0
	for _, player in Players:GetPlayers() do
		local char = player.Character
		local k = kits[player]
		if not char or not char.Parent then if k then clear(player) end continue end
		if not k or k.char ~= char then clear(player) k = { char = char, rigs = {}, dirty = true } kits[player] = k end
		local head, torso = char:FindFirstChild("Head"), char:FindFirstChild("UpperTorso")
		local root, hum = char:FindFirstChild("HumanoidRootPart"), char:FindFirstChildOfClass("Humanoid")
		if not (head and torso and root and hum) then continue end
		local far = (head.Position - eye).Magnitude

		-- the skin, the face and the hair (one kid a frame, so a full lobby doesn't stutter)
		if k.dirty and built == 0 and far < 280 and player:GetAttribute("Skin") then
			built = 1
			local look = Look.apply(char, Look.of(player))
			if look then k.look, k.dirty = look, false unlit(look.model) end
		end
		-- never in your own face
		local mine = player == me and not state.showMe and (far < 2.2 or state.talking)
		local hidden = mine or player:GetAttribute("Hiding") ~= nil or state.offstage or (state.unseen and state.unseen[player]) -- (in a film, your stand-in's got it on)
		local v = (root.AssemblyLinearVelocity * FLAT)
		local speed = math.min(v.Magnitude, 24)
		local ctx = { speed = speed, dt = dt }
		if k.look then
			k.look.ghost(player:GetAttribute("Weak") == true)
			k.look.show(not hidden)
			if k.look.busy and far < 90 and (not hidden or player == me and state.mirror) then k.look.step(t, ctx) end
		end

		local floor = root.Position.Y - root.Size.Y / 2 - hum.HipHeight
		for _, s in SLOTS do
			local slot, id = s[1], player:GetAttribute(s[2])
			local r = k.rigs[slot]
			if not id or far > 160 or not W.has(id) then if r then drop(k, slot) end continue end
			if r and r.id ~= id then drop(k, slot) r = nil end
			if not r then
				if built > 1 then continue end
				built += 1
				r = W.build(id)
				k.rigs[slot] = r
				unlit(r.model)
				r.model.Parent = folder
			end
			hide(r, hidden)
			if not hidden or slot == "pet" or player == me and state.mirror then W.pose(r, { Head = head.CFrame, Torso = torso.CFrame, Floor = floor, kT = W.KID }, head.Size.Y / 1.2, t, ctx) end
		end

		local id = player:GetAttribute("Trail")
		if k.trail and (k.trail.id ~= id or far > 110) then k.trail.destroy() k.trail = nil end
		if id and far < 100 and T.has(id) then
			if not k.trail then k.trail = T.make(id, folder) end
			local dir = speed > 0.6 and v.Unit or root.CFrame.LookVector * FLAT
			if dir.Magnitude < 0.05 then dir = Vector3.zAxis end
			local still = root.Anchored or hum.FloorMaterial == Enum.Material.Air or player:GetAttribute("Hiding") ~= nil or player:GetAttribute("Seated") ~= nil
			k.trail.step(math.min(dt, 0.1), t, { foot = CFrame.lookAlong(Vector3.new(root.Position.X, floor, root.Position.Z), dir), speed = still and 0 or speed, limbs = id == "trail_echo" and speed > 1 and not mine and T.limbs(char) or nil })
		end
	end
end)

-- somebody's just had the luck of the devil
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind, name, id)
	if kind ~= "drop" then return end
	local C = require(RS:WaitForChild("GrandmaCosmetics"))
	local item = C.item(id)
	if item then Ui.toast(name .. " just got", item.name .. "  (" .. C.rarity(item).name .. ")", C.rarity(item).colour) end
end)
