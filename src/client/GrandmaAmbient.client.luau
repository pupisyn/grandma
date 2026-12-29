-- LITTLE THINGS THAT MOVE: the swing in the yard, the statue that turns its head, hats in the shop window, chasing light bulbs, clocks, a goldfish.
-- Only on your screen, and only the ones near you.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Wearables = require(RS:WaitForChild("GrandmaWearables"))
local map = workspace:WaitForChild("GrandmaGame")
local A, rad, sin = CFrame.Angles, math.rad, math.sin
local function camera() return workspace.CurrentCamera end
local function tagged(tag, f) for _, o in CollectionService:GetTagged(tag) do task.spawn(f, o) end CollectionService:GetInstanceAddedSignal(tag):Connect(f) end

-- anything that sways: the swing (tag GrandmaSway, attributes Pivot = the point it hangs from, Swing = how far)
local sways = {}
tagged("GrandmaSway", function(m) if m:IsDescendantOf(workspace) and m:GetAttribute("Pivot") then sways[m] = { home = m:GetPivot(), at = CFrame.new(m:GetAttribute("Pivot")), far = m:GetAttribute("Swing") or 10 } end end)
CollectionService:GetInstanceRemovedSignal("GrandmaSway"):Connect(function(m) sways[m] = nil end)

-- the statue in the square. She turns to look at you, but never while you're watching
local heads = {}
tagged("GrandmaStatue", function(m) if m:IsDescendantOf(workspace) then heads[m] = { home = m:GetPivot(), yaw = 0 } end end)
CollectionService:GetInstanceRemovedSignal("GrandmaStatue"):Connect(function(m) heads[m] = nil end)

-- shop dummies wearing the real thing (tag GrandmaStandIn, attribute Hat)
local dummies = {}
tagged("GrandmaStandIn", function(m) if m:IsDescendantOf(workspace) then dummies[m] = {} end end)
CollectionService:GetInstanceRemovedSignal("GrandmaStandIn"):Connect(function(m) if dummies[m] and dummies[m].rig then dummies[m].rig.model:Destroy() end dummies[m] = nil end)

-- named parts: bulbs that chase each other, pendulums, a fish, empty rocking chairs. Looked for again now and then, because the map streams in
local bulbs, pendulums, fish, rockers, blinkers, flickers = {}, {}, {}, {}, {}, {}
local function look()
	bulbs, pendulums, fish, rockers = {}, pendulums, fish, rockers
	for i, d in map:GetDescendants() do
		if i % 4000 == 0 then task.wait() end
		if d.Name == "ChaseA" or d.Name == "ChaseB" then table.insert(bulbs, d)
		elseif d.Name == "Pendulum" and d:IsA("BasePart") then pendulums[d] = pendulums[d] or d.CFrame
		elseif d.Name == "Fish" and d:IsA("BasePart") then fish[d] = fish[d] or d.CFrame
		elseif d:IsA("Model") and (d.Name == "rockingchair" or d.Name == "GrandmaChair") then rockers[d] = rockers[d] or { home = d:GetPivot(), amount = 0 } end
	end
	blinkers, flickers = CollectionService:GetTagged("GrandmaBlink"), CollectionService:GetTagged("GrandmaFlicker")
end
task.spawn(function() while true do look() task.wait(25) end end)

local folder
local beat = 0
RunService.RenderStepped:Connect(function(dt)
	local cam = camera()
	local eye, t = cam.CFrame.Position, os.clock()
	for m, s in sways do
		if (s.home.Position - eye).Magnitude < 130 then
			local gust = 0.55 + 0.45 * math.noise(t * 0.13, 4)
			m:PivotTo(s.at * A(rad(sin(t * 1.9) * s.far * gust), 0, rad(sin(t * 1.1) * 1.5)) * s.at:Inverse() * s.home)
		end
	end
	for m, h in heads do
		local at = h.home.Position
		local d = eye - at
		if d.Magnitude < 110 and d.Magnitude > 3 then
			local _, seen = cam:WorldToViewportPoint(at + Vector3.new(0, 1, 0))
			if not seen or cam.CFrame.LookVector:Dot((at - eye).Unit) < 0.55 then
				local p = h.home:PointToObjectSpace(eye)
				local want = math.clamp(math.atan2(-p.X, -p.Z), -2.7, 2.7)
				if math.abs(want - h.yaw) > 0.05 then h.yaw = want m:PivotTo(h.home * A(0, want, 0) * A(rad(-9), 0, 0)) end
			end
		end
	end
	if not folder or folder.Parent ~= cam then folder = Instance.new("Folder") folder.Name = "GrandmaShopHats" folder.Parent = cam for _, d in dummies do d.rig = nil end end
	for m, d in dummies do
		local head, torso = m:FindFirstChild("Head"), m:FindFirstChild("Torso")
		if head and torso then
			local near = (head.Position - eye).Magnitude < 95
			if near and not d.rig and Wearables.has(m:GetAttribute("Hat") or "") then d.rig = Wearables.build(m:GetAttribute("Hat")) d.rig.model.Parent = folder end
			if not near and d.rig then d.rig.model:Destroy() d.rig = nil end
			if d.rig then Wearables.pose(d.rig, { Head = head.CFrame, Torso = torso.CFrame, Floor = torso.Position.Y - 1.8 }, math.clamp(head.Size.Y / 1.2, 0.5, 1.4), t, { speed = 0, dt = dt }) end
		end
	end
	for p, home in pendulums do if p.Parent and (home.Position - eye).Magnitude < 60 then local top = CFrame.new(home.Position + Vector3.new(0, 2.7, 0)) p.CFrame = top * CFrame.fromAxisAngle(home.LookVector, 0) * CFrame.fromAxisAngle(home.RightVector, sin(t * 3.1 + home.Position.X) * 0.13) * top:Inverse() * home end end
	for p, home in fish do if p.Parent and (home.Position - eye).Magnitude < 60 then local x = sin(t * 0.5) p.CFrame = home * CFrame.new(x * 0.9, sin(t * 0.9) * 0.3, 0) end end
	-- chairs with nobody in them, once it's night
	local night = map:GetAttribute("Night") == true
	for m, r in rockers do
		if m.Parent and (r.home.Position - eye).Magnitude < 70 then
			local seat = m:FindFirstChild("Sit")
			local want = night and not (seat and seat:GetAttribute("Taken")) and 1 or 0
			r.amount += (want - r.amount) * math.min(1, dt * 0.6)
			if r.amount > 0.01 then m:PivotTo(r.home * A(rad(sin(t * 1.6 + r.home.Position.Z) * 4 * r.amount), 0, 0)) r.moved = true elseif r.moved then m:PivotTo(r.home) r.moved = false end
		end
	end
	if t - beat > 0.42 then
		beat = t
		local step = math.floor(t / 0.42) % 2 == 0
		local power = not map:GetAttribute("Dark_house")
		for _, b in bulbs do if b.Parent and (b.Position - eye).Magnitude < 170 then local on = (b.Name == "ChaseA") == step and (power or b.Position.Z < 1200) b.Material = on and Enum.Material.Neon or Enum.Material.Glass b.Color = on and Color3.fromRGB(255, 206, 128) or Color3.fromRGB(150, 104, 58) end end
		local lit = math.floor(t) % 2 == 0
		for _, b in blinkers do if b:IsA("BasePart") then b.Material = lit and Enum.Material.Neon or Enum.Material.Glass end end
		if Ui.settings.flashes ~= false then
			for _, m in flickers do
				local dark = math.random() < 0.16
				for _, d in m:GetDescendants() do if d.Name == "CabinLight" then d.Material = dark and Enum.Material.Glass or Enum.Material.Neon local l = d:FindFirstChildOfClass("PointLight") if l then l.Enabled = not dark end end end
			end
		end
	end
end)
