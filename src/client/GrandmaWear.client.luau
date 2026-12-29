-- puts everybody's accessory on, on this screen, and keeps it moving
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local W = require(RS:WaitForChild("GrandmaWearables"))
local me = Players.LocalPlayer

local folder
local worn = {} -- player -> rig
local function take(player)
	local r = worn[player]
	if r then r.model:Destroy() worn[player] = nil end
end
local function hide(r, on)
	if r.hidden == on then return end
	r.hidden = on
	for _, d in r.model:GetDescendants() do
		if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 1 or 0
		elseif d:IsA("Light") or d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("SurfaceGui") then d.Enabled = not on end
	end
end
Players.PlayerRemoving:Connect(take)

RunService:BindToRenderStep("GrandmaWear", Enum.RenderPriority.Last.Value - 1, function(dt)
	local camera = workspace.CurrentCamera
	if not folder or folder.Parent ~= camera then
		folder = Instance.new("Folder")
		folder.Name, folder.Parent = "GrandmaWearing", camera
		for p in worn do take(p) end
	end
	local t = os.clock()
	for _, player in Players:GetPlayers() do
		local id = player:GetAttribute("Hat")
		local char = player.Character
		local head = char and char:FindFirstChild("Head")
		local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local r = worn[player]
		if not id or not W.has(id) or not (head and torso and root and hum) or (head.Position - camera.CFrame.Position).Magnitude > 160 then
			take(player)
			continue
		end
		if r and (r.id ~= id or r.char ~= char) then take(player) r = nil end
		if not r then
			r = W.build(id)
			r.char, worn[player] = char, r
			r.model.Parent = folder
		end
		local k = math.clamp(head.Size.Y / 1.2, 0.5, 1.4)
		local speed = (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude
		W.pose(r, { Head = head.CFrame, Torso = torso.CFrame, Floor = root.Position.Y - root.Size.Y / 2 - hum.HipHeight }, k, t, { speed = math.min(speed, 22), dt = dt })
		-- never in your own face
		local mine = player == me and (head.Position - camera.CFrame.Position).Magnitude < 2.4
		hide(r, mine or head.Transparency >= 0.99 or player:GetAttribute("Hiding") ~= nil)
	end
end)
