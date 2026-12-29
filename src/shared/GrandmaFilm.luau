-- FILM SETS, ready to point a camera at: the bus on its road, and Grandma's parlour. Each screen makes its own copy, so nobody else sees them.
-- The sets themselves are ReplicatedStorage.GrandmaRideSet and GrandmaTitleSet.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local V, A, rad, noise, sin = Vector3.new, CFrame.Angles, math.rad, math.noise, math.sin
local F = { BUS = V(3000, 500, 3000), PARLOUR = V(3000, 500, -3000) }
local LOOP = 480 -- how far the scenery goes before it comes round again

function F.smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function make(class, props, parent) local o = Instance.new(class) for k, v in props do o[k] = v end o.Parent = parent return o end

-- sit somebody down. at = the top of the seat
function F.sit(model, at, look)
	local root, hum = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChildOfClass("Humanoid")
	if not root or not hum then return end
	root.Anchored = true
	model:PivotTo(CFrame.lookAlong(at + V(0, root.Size.Y / 2 + 0.05, 0), look) * root.CFrame:Inverse() * model:GetPivot())
	local animator = hum:FindFirstChildOfClass("Animator") or make("Animator", {}, hum)
	local ok, track = pcall(animator.LoadAnimation, animator, make("Animation", { AnimationId = "rbxassetid://" .. tostring(Config.Anims.sit) }, model))
	if ok then track.Looped = true track:Play(0) end
end
-- bend somebody's joints on top of whatever animation they're doing (call it in PreSimulation)
function F.bender(model)
	local joints, last = {}, {}
	for _, d in model and model:GetDescendants() or {} do if d:IsA("AnimationConstraint") or d:IsA("Motor6D") then joints[d.Name] = d end end
	return function(name, cf)
		local j, l = joints[name], last[name]
		if not j then return end
		local now = j.Transform
		local from = l and l.out == now and l.from or now
		j.Transform = from * cf
		last[name] = { from = from, out = j.Transform }
	end
end
function F.show(model, on) if model then for _, d in model:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 0 or 1 end end end end

---------------------------------------------------------------- THE BUS: it stands still and the road slides past
local SEATS = { V(2.25, 3.65, -8.2), V(-2.25, 3.65, -8.2), V(3.65, 3.65, -4.7), V(-3.65, 3.65, -4.7) }
function F.bus(list)
	local BASE = F.BUS
	local set = RS:WaitForChild("GrandmaRideSet"):Clone()
	local f = { set = set, kids = {}, driver = set:FindFirstChild("Driver"), back = set:FindFirstChild("Back"), turn = 0, signAt = -900, low = false }
	set.Parent = workspace
	if f.driver then F.sit(f.driver, BASE + V(2.2, 3.8, -13), V(0, 0, -1)) end
	if f.back then F.sit(f.back, BASE + V(-2.95, 3.65, 12.8), V(0, 0, -1)) end
	local wears, W = {}, nil
	pcall(function() W = require(RS:WaitForChild("GrandmaWearables", 3)) end)
	for i, player in list or {} do -- your own faces on the seats
		local char = typeof(player) == "Instance" and player:IsA("Player") and player.Character
		if char and SEATS[i] then
			local was = char.Archivable
			char.Archivable = true
			local ok, c = pcall(char.Clone, char)
			char.Archivable = was
			if ok and c then
				for _, d in c:GetDescendants() do
					if d:IsA("BaseScript") or d:IsA("ProximityPrompt") or d:IsA("Highlight") or d.Name == "Hold" then d:Destroy()
					elseif d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch, d.LocalTransparencyModifier = false, false, false, 0
						if d.Name ~= "HumanoidRootPart" then d.Anchored = false end end
				end
				for _, d in c:GetChildren() do if d:IsA("Model") then d:Destroy() end end -- (whatever they were carrying)
				c.Name = "Kid" .. i
				c.Parent = set
				F.sit(c, BASE + SEATS[i], V(0, 0, -1))
				f.kids[i] = c
				local hat = player:GetAttribute("Hat")
				if W and hat and W.has and W.has(hat) then
					local good, rig = pcall(W.build, hat)
					if good and rig then rig.model.Parent = set table.insert(wears, { rig = rig, kid = c }) end
				end
			end
		end
	end
	F.show(f.back, false)

	-- the scenery: remember where each part belongs, then slide the lot along together
	local parts, home, zs, hedge = {}, {}, {}, {}
	for _, thing in set.Moving:GetChildren() do
		local z = (thing:IsA("Model") and thing.WorldPivot.Position.Z or thing.Position.Z) - BASE.Z
		for _, p in thing:IsA("BasePart") and { thing } or thing:GetDescendants() do
			if p:IsA("BasePart") then
				table.insert(parts, p) table.insert(home, p.CFrame) table.insert(zs, z)
				if p.Name == "Hedge" and p.Position.X < BASE.X then hedge[#parts] = true end
			end
		end
	end
	local signParts, signHome = {}, {}
	for _, p in set.Sign:GetDescendants() do if p:IsA("BasePart") then table.insert(signParts, p) table.insert(signHome, p.CFrame) end end
	local cfs, gone = table.create(#parts), 0
	function f.slide(step)
		gone += step
		for i = 1, #parts do
			local z = (zs[i] + gone + LOOP / 2) % LOOP - LOOP / 2
			cfs[i] = home[i] + V(0, f.low and hedge[i] and -2.8 or 0, z - zs[i]) -- (low hedges by the sign)
		end
		workspace:BulkMoveTo(parts, cfs, Enum.BulkMoveMode.FireCFrameChanged)
		local s = {}
		for i = 1, #signParts do s[i] = signHome[i] + V(0, 0, f.signAt) end
		workspace:BulkMoveTo(signParts, s, Enum.BulkMoveMode.FireCFrameChanged)
		for _, w in wears do
			local head, torso = w.kid:FindFirstChild("Head"), w.kid:FindFirstChild("UpperTorso")
			if head and torso then pcall(W.pose, w.rig, { Head = head.CFrame, Torso = torso.CFrame, Floor = torso.Position.Y - 1.4 }, math.clamp(head.Size.Y / 1.2, 0.4, 1.4), os.clock(), { speed = 0, dt = 1 / 60 }) end
		end
	end
	local cabin = {}
	for _, d in set.Bus:GetDescendants() do if d.Name == "CabinLight" then table.insert(cabin, d) end end
	function f.lights(on) for _, d in cabin do d.Material = on and Enum.Material.Neon or Enum.Material.Glass local l = d:FindFirstChildOfClass("PointLight") if l then l.Enabled = on end end end
	-- the weather
	f.sky = make("Part", { Name = "Rain", Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = V(70, 1, 90), CFrame = CFrame.new(BASE + V(6, 26, -14)) }, set)
	make("ParticleEmitter", { Texture = "rbxasset://textures/particles/sparkles_main.dds", Color = ColorSequence.new(Color3.fromRGB(176, 194, 226)), Size = NumberSequence.new(0.2), Squash = NumberSequence.new(-2.6), Transparency = NumberSequence.new(0.5), Lifetime = NumberRange.new(0.5, 0.6), Rate = 700, Speed = NumberRange.new(56, 64), Acceleration = V(0, 0, 60), EmissionDirection = Enum.NormalId.Bottom, Orientation = Enum.ParticleOrientation.VelocityParallel, SpreadAngle = Vector2.new(3, 3), LightEmission = 0.25, LightInfluence = 0.4 }, f.sky)
	-- hands on the wheel, and a look round at you when he's talking (f.turn, 0 to 1)
	local bend = F.bender(f.driver)
	local posing = RunService.PreSimulation:Connect(function()
		local t = os.clock()
		local steer = noise(t * 0.9, 2) * 0.22
		bend("RightShoulder", A(rad(34) + steer, rad(14), 0)) bend("LeftShoulder", A(rad(34) - steer, rad(-14), 0))
		bend("RightElbow", A(rad(24), 0, 0)) bend("LeftElbow", A(rad(24), 0, 0))
		bend("Neck", A(0, rad(62) * f.turn, 0)) bend("Waist", A(0, rad(12) * f.turn, 0))
	end)
	function f.destroy() posing:Disconnect() set:Destroy() end
	return f
end

---------------------------------------------------------------- THE PARLOUR: she's in her rocking chair, knitting, with her back to you
-- f.look: how far round her head has gone, 0 to 1.  f.rock: how much she's rocking.  f.dim: the lights
function F.parlour()
	local base = F.PARLOUR
	local set = RS:WaitForChild("GrandmaTitleSet"):Clone()
	set.Parent = workspace
	local f = { set = set, look = 0, rock = 1, dim = 1 }
	local gran, chair = set:WaitForChild("Gran"), set:WaitForChild("Rocker")
	F.sit(gran, base + V(0, 2.3, -3.25), V(0, 0, -1))
	local chairHome, granHome = chair:GetPivot(), gran:GetPivot()
	local clock = set:FindFirstChild("Clock")
	local pendulum = clock and clock:FindFirstChild("Pendulum")
	local pendulumHome = pendulum and pendulum.CFrame
	local lamps = {}
	for _, l in set:GetDescendants() do if l:IsA("Light") and l.Name ~= "Lightning" then table.insert(lamps, { l = l, b = l.Brightness, fire = l:IsA("PointLight") and l.Color.R > 0.95 and l.Color.B < 0.4 }) end end
	local bend = F.bender(gran)
	local start, phase = os.clock(), 0
	local c1 = RunService.PreSimulation:Connect(function()
		local t = os.clock() - start
		local k = sin(t * 7) * f.rock -- clack, clack
		bend("RightShoulder", A(rad(20 + k * 2), 0, rad(-10))) bend("LeftShoulder", A(rad(20 - k * 2), 0, rad(10)))
		bend("RightElbow", A(rad(46 + k * 9), 0, 0)) bend("LeftElbow", A(rad(46 - k * 9), 0, 0))
		local s = F.smooth(f.look)
		bend("Waist", A(0, rad(34) * s, 0))
		bend("Neck", A(rad(8) * (1 - s), rad(136) * s, 0) * A(0, 0, rad(12) * s))
	end)
	local c2 = RunService.RenderStepped:Connect(function(dt)
		local t = os.clock() - start
		phase += dt * 1.7 * f.rock
		local foot = CFrame.new(base + V(0, 0, -3.2))
		local move = foot * A(rad(sin(phase) * 4.4 * (0.25 + f.rock * 0.75)), 0, 0) * foot:Inverse()
		chair:PivotTo(move * chairHome) gran:PivotTo(move * granHome)
		if pendulum then local top = (pendulumHome * CFrame.new(0, 2.6, 0)).Position pendulum.CFrame = CFrame.new(top) * A(0, 0, sin(t * 3.1) * 0.14) * CFrame.new(-top) * pendulumHome end
		for i, l in lamps do l.l.Brightness = l.b * f.dim * (l.fire and 0.86 + noise(t * 6, i) * 0.4 or 1) end
	end)
	function f.destroy() c1:Disconnect() c2:Disconnect() set:Destroy() end
	return f
end
return F
