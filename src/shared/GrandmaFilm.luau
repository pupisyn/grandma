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
-- an arm that reaches for something: local reach = F.arm(model, "Left"), and then in PreSimulation: reach(where the wrist goes, which way the elbow sticks out, how much 0 to 1, which way the fingers point)
local UP = Vector3.yAxis
local function turn(axis, ref, toAxis, toRef) -- the rotation that takes one direction (and roughly another) to two others
	local function basis(a, r)
		a = a.Unit
		local x = a:Cross(r)
		if x.Magnitude < 1e-3 then x = a:Cross(math.abs(a.Y) < 0.9 and UP or Vector3.xAxis) end
		x = x.Unit
		return CFrame.fromMatrix(Vector3.zero, x, a, x:Cross(a))
	end
	return basis(toAxis, toRef) * basis(axis, ref):Inverse()
end
local function jointOf(model, name)
	for _, d in model:GetDescendants() do
		if d.Name == name then
			if d:IsA("Motor6D") then return { j = d, a0 = d.C0, a1 = d.C1, on = d.Part0 } end
			if d:IsA("AnimationConstraint") and d.Attachment0 and d.Attachment1 then -- (hers are tucked away inside bones: go by the parts they're in)
				local p0, p1 = d.Attachment0:FindFirstAncestorWhichIsA("BasePart"), d.Attachment1:FindFirstAncestorWhichIsA("BasePart")
				if p0 and p1 then return { j = d, a0 = p0.CFrame:ToObjectSpace(d.Attachment0.WorldCFrame), a1 = p1.CFrame:ToObjectSpace(d.Attachment1.WorldCFrame), on = p0 } end
			end
		end
	end
	return nil
end
function F.arm(model, side)
	local up, mid, tip = jointOf(model, side .. "Shoulder"), jointOf(model, side .. "Elbow"), jointOf(model, side .. "Wrist")
	if not (up and mid and tip) then return function() end end
	local body = up.on
	local b1, b2 = mid.a0.Position - up.a1.Position, tip.a0.Position - mid.a1.Position
	local l1, l2 = b1.Magnitude, b2.Magnitude
	return function(target, pole, k, fingers)
		k = k or 1
		if k <= 0 or not body.Parent then return end
		local socket = body.CFrame * up.a0
		local a = socket.Position
		local d = target - a
		local len = math.clamp(d.Magnitude, math.abs(l1 - l2) + 0.05, (l1 + l2) * 0.997)
		local dir = d.Magnitude > 0.01 and d.Unit or -UP
		local out = pole - dir * pole:Dot(dir)
		out = out.Magnitude > 0.01 and out.Unit or dir:Cross(Vector3.xAxis).Unit
		local c = math.clamp((l1 * l1 + len * len - l2 * l2) / (2 * l1 * len), -1, 1)
		local elbow = a + (dir * c + out * math.sqrt(1 - c * c)) * l1
		local r1 = turn(b1, Vector3.zAxis, elbow - a, out)
		up.j.Transform = up.j.Transform:Lerp(socket.Rotation:Inverse() * r1 * up.a1.Rotation, k)
		local one = CFrame.new(a) * r1 * CFrame.new(-up.a1.Position)
		local r2 = turn(b2, Vector3.zAxis, a + dir * len - elbow, out)
		mid.j.Transform = mid.j.Transform:Lerp((one * mid.a0).Rotation:Inverse() * r2 * mid.a1.Rotation, k)
		if fingers then
			local two = CFrame.new((one * mid.a0).Position) * r2 * CFrame.new(-mid.a1.Position)
			local r3 = turn(-UP, Vector3.zAxis, fingers, out)
			tip.j.Transform = tip.j.Transform:Lerp((two * tip.a0).Rotation:Inverse() * r3 * tip.a1.Rotation, k)
		end
	end
end
function F.show(model, on) if model then for _, d in model:GetDescendants() do if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 0 or 1 end end end end

-- a stand-in for one of you, in whatever you're wearing: { model, step(t, dt, speed) }. Call step every frame
-- (want = { skin, tone, hair, hairColour, Head = a hat, Back = false } if it should be somebody else, or you in different clothes)
function F.kid(player, parent, want)
	local W, Look = require(RS:WaitForChild("GrandmaWearables")), require(RS:WaitForChild("GrandmaLook"))
	local like = player and Look.of(player) or {}
	for key, v in want or {} do like[key] = v end
	local ok, c, look = pcall(Look.kid, like)
	if not ok or not c then return nil end
	c.Name = "Kid"
	c.Parent = parent
	local head, torso, rigs = c:FindFirstChild("Head"), c:FindFirstChild("UpperTorso"), {}
	for _, slot in { "Head", "Back" } do
		local id = player and player:GetAttribute(slot)
		if want and want[slot] ~= nil then id = want[slot] end
		local good, rig = pcall(W.build, id or "")
		if good and rig then rig.model.Parent = parent table.insert(rigs, rig) end
	end
	local k = { model = c }
	function k.step(t, dt, speed)
		if not head or not torso or not head.Parent then return end
		for _, rig in rigs do pcall(W.pose, rig, { Head = head.CFrame, Torso = torso.CFrame, Floor = torso.Position.Y - 1.4, kT = 0.78 }, head.Size.Y / 1.2, t, { speed = speed or 0, dt = dt }) end
		if look and look.busy then pcall(look.step, t, { speed = speed or 0, dt = dt }) end
	end
	c.Destroying:Connect(function() for _, rig in rigs do rig.model:Destroy() end end)
	return k
end

---------------------------------------------------------------- THE BUS: it stands still and the road slides past
local SEATS = { V(2.25, 3.65, -8.2), V(-2.25, 3.65, -8.2), V(3.65, 3.65, -4.7), V(-3.65, 3.65, -4.7) }
function F.bus(list)
	local BASE = F.BUS
	local set = RS:WaitForChild("GrandmaRideSet"):Clone()
	local f = { set = set, kids = {}, driver = set:FindFirstChild("Driver"), back = set:FindFirstChild("Back"), turn = 0, signAt = -900, low = false }
	set.Parent = workspace
	if f.driver then F.sit(f.driver, BASE + V(2.2, 3.8, -13), V(0, 0, -1)) end
	if f.back then F.sit(f.back, BASE + V(-2.95, 3.65, 12.8), V(0, 0, -1)) end
	local wears, looks, W, Look = {}, {}, nil, nil
	pcall(function() W, Look = require(RS:WaitForChild("GrandmaWearables", 3)), require(RS:WaitForChild("GrandmaLook", 3)) end)
	for i, player in list or {} do -- you and your friends on the seats, in whatever you're wearing
		if typeof(player) == "Instance" and player:IsA("Player") and SEATS[i] and Look then
			local ok, c, look = pcall(Look.kid, Look.of(player))
			if ok and c then
				c.Name = "Kid" .. i
				c.Parent = set
				F.sit(c, BASE + SEATS[i], V(0, 0, -1))
				f.kids[i] = c
				if look and look.busy then table.insert(looks, look) end
				for _, slot in { "Head", "Back" } do
					local id = player:GetAttribute(slot)
					local good, rig = pcall(W.build, id or "")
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
			if head and torso then pcall(W.pose, w.rig, { Head = head.CFrame, Torso = torso.CFrame, Floor = torso.Position.Y - 1.4, kT = 0.78 }, head.Size.Y / 1.2, os.clock(), { speed = 0, dt = 1 / 60 }) end
		end
		for _, l in looks do pcall(l.step, os.clock(), { speed = 0, dt = 1 / 60 }) end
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
