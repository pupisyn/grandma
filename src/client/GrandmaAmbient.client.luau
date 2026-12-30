-- LITTLE THINGS THAT MOVE: the swing in the yard, the statue that turns its head, hats in the shop window, chasing light bulbs, clocks, a goldfish.
-- Only on your screen, and only the ones near you.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Ui = require(RS:WaitForChild("GrandmaUi"))
local W = require(RS:WaitForChild("GrandmaWearables"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local C = require(RS:WaitForChild("GrandmaCosmetics"))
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

-- the podiums outside the Lost Property Office: kids wearing the best of today's shelf, turning slowly (tag GrandmaStandIn, attribute Slot)
local dummies = {}
local function undress(d) if d.kid then d.kid:Destroy() end for _, r in d.rigs or {} do r.model:Destroy() end if d.sign then d.sign:Destroy() end d.kid, d.look, d.rigs, d.sign = nil, nil, nil, nil end
tagged("GrandmaStandIn", function(m) if m:IsDescendantOf(workspace) then dummies[m] = {} end end)
CollectionService:GetInstanceRemovedSignal("GrandmaStandIn"):Connect(function(m) if dummies[m] then undress(dummies[m]) end dummies[m] = nil end)
local function dress(m, d, folder)
	local day, list = C.day(), {}
	d.day = day
	for _, e in C.daily(day) do if e.item.slot ~= "trail" and e.item.slot ~= "torch" then table.insert(list, e) end end
	local slot = m:GetAttribute("Slot") or 1
	local e = list[slot]
	if not e then return end
	local want, item = { skin = "skin_pyjamas", tone = (day + slot * 2) % #Look.TONES + 1, hair = (day + slot * 3) % #Look.STYLES + 1, hairColour = (day + slot) % #Look.HAIR + 1 }, e.item
	if item.slot == "skin" then want.skin = item.id elseif item.slot == "head" then want.cover = item.cover end
	d.kid, d.look = Look.kid(want)
	d.kid.Parent = folder
	d.rigs = {}
	if item.slot ~= "skin" then local r = W.build(item.id) if r then r.model.Parent = folder table.insert(d.rigs, r) end end
	local plate, near = nil, 9
	for _, p in m.Parent:GetChildren() do if p.Name == "Plate" and (p.Position - m.Position).Magnitude < near then plate, near = p, (p.Position - m.Position).Magnitude end end
	if plate then -- what it is, and how much
		local rarity = C.rarity(item)
		d.sign = Ui.make("SurfaceGui", { Name = "PodiumSign", Adornee = plate, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 90, LightInfluence = 0.12, MaxDistance = 90 }, folder)
		local card = Ui.make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(240, 230, 204), BorderSizePixel = 0 }, d.sign)
		Ui.make("Frame", { Size = UDim2.new(1, 0, 0, 7), BackgroundColor3 = rarity.colour, BorderSizePixel = 0 }, card)
		Ui.make("UIStroke", { Color = Color3.fromRGB(96, 66, 34), Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderStrokePosition = Enum.BorderStrokePosition.Inner }, card)
		Ui.text({ Size = UDim2.new(1, -16, 0.52, -6), Position = UDim2.new(0, 8, 0, 7), FontFace = Ui.TITLE, TextScaled = true, TextColor3 = Color3.fromRGB(58, 34, 26), TextStrokeTransparency = 1, Text = item.name }, card)
		local cost = Ui.money(card, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -2) }, 19)
		cost.set(e.price)
		cost.label.TextColor3, cost.label.TextStrokeTransparency = Color3.fromRGB(120, 40, 30), 1
	end
end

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
	if not folder or folder.Parent ~= cam then folder = Instance.new("Folder") folder.Name = "GrandmaShopKids" folder.Parent = cam for _, d in dummies do undress(d) d.day = nil end end
	local dressed = false
	for m, d in dummies do
		local far = (m.Position - eye).Magnitude
		if d.kid and (far > 125 or d.day ~= C.day()) then undress(d) d.day = nil end
		if far < 110 and not d.day and not dressed then dressed = true dress(m, d, folder) end
		if d.kid and far < 90 then
			local floor = m.Position.Y - m.Size.Y / 2
			d.kid:PivotTo(CFrame.new(m.Position.X, floor + 1.9, m.Position.Z) * A(0, t * 0.55 + (m:GetAttribute("Slot") or 0) * 1.4, 0))
			local ctx = { speed = 0, dt = dt }
			if d.look and d.look.busy then d.look.step(t, ctx) end
			for _, r in d.rigs do W.pose(r, { Head = d.kid.Head.CFrame, Torso = d.kid.UpperTorso.CFrame, Floor = floor, kT = 0.78 }, d.kid.Head.Size.Y / 1.2, t, ctx) end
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
