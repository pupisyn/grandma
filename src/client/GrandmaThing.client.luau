-- THE THING, on your screen. She's gone down on all fours, and then some: eight long legs, and every one of them is placed.
-- Nothing here is a recorded animation. Each foot stays exactly where it's put until her body has moved too far from it, and then
-- it steps. If there's a wall in the way it steps on the wall. Along the ceiling she's upside down. The hair hangs down, whichever way up she is.
-- The server only says where she is and what she's up to (attributes At, State, Ceil, Crawl on her model).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local shapes = RS:WaitForChild("GrandmaShapes")
local map = workspace:WaitForChild("GrandmaGame")
local V, A, C = Vector3.new, CFrame.Angles, Color3.fromRGB
local UP, FLAT = Vector3.yAxis, V(1, 0, 1)
local state = Ui.state
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function towards(a, b, rate, dt) return a + (b - a) * (1 - math.exp(-dt * rate)) end
Ui.crawlers = Ui.crawlers or {}
local rigs = {}

-- her own arms and legs, and four she's grown. rest = where the foot likes to be: right, forward. (Left ones first)
local LIMBS = {
	{ name = "LeftHand", arm = "Left", kind = "arm", rest = V(-3.5, 0, -3.3), team = 1, wall = 1.9 },
	{ name = "RightHand", arm = "Right", kind = "arm", rest = V(3.5, 0, -3.3), team = 2, wall = 1.9 },
	{ name = "LeftFoot", arm = "Left", kind = "leg", rest = V(-2.6, 0, 3.1), team = 2, wall = 1 },
	{ name = "RightFoot", arm = "Right", kind = "leg", rest = V(2.6, 0, 3.1), team = 1, wall = 1 },
	{ name = "ExtraL1", kind = "extra", from = V(-0.55, 0.35, -0.5), rest = V(-4.7, 0, -0.7), team = 2, wall = 2.8, up = 3.5, down = 4.2 },
	{ name = "ExtraR1", kind = "extra", from = V(0.55, 0.35, -0.5), rest = V(4.7, 0, -0.7), team = 1, wall = 2.8, up = 3.5, down = 4.2 },
	{ name = "ExtraL2", kind = "extra", from = V(-0.5, 0.4, 0.7), rest = V(-4.3, 0, 3), team = 1, wall = 2.2, up = 3.9, down = 4.6 },
	{ name = "ExtraR2", kind = "extra", from = V(0.5, 0.4, 0.7), rest = V(4.3, 0, 3), team = 2, wall = 2.2, up = 3.9, down = 4.6 },
}
local LEG, DARK = C(104, 84, 82), C(30, 20, 21)

local function jointOf(model, name)
	for _, d in model:GetDescendants() do
		if d.Name == name and (d:IsA("AnimationConstraint") or d:IsA("Motor6D")) then
			if d:IsA("Motor6D") then return { j = d, a0 = d.C0, a1 = d.C1, p0 = d.Part0, p1 = d.Part1 } end
			if d.Attachment0 and d.Attachment1 then return { j = d, a0 = d.Attachment0.CFrame, a1 = d.Attachment1.CFrame, p0 = d.Attachment0.Parent, p1 = d.Attachment1.Parent } end
		end
	end
	return nil
end
local function piece(shape, colour, parent, mat)
	local p = shapes[shape]:Clone()
	p.UsePartColor, p.Color, p.Material = true, colour, mat or Enum.Material.SmoothPlastic
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, shape == "pill"
	p.Parent = parent
	return p
end
-- a rotation that turns one direction (and roughly another) on the part into two directions in the world
local function turn(axis, ref, toAxis, toRef)
	local function basis(a, r)
		a = a.Unit
		local x = a:Cross(r)
		if x.Magnitude < 1e-3 then x = a:Cross(math.abs(a.Y) < 0.9 and UP or Vector3.xAxis) end
		x = x.Unit
		return CFrame.fromMatrix(Vector3.zero, x, a, x:Cross(a))
	end
	return basis(toAxis, toRef) * basis(axis, ref):Inverse()
end
local function build(model)
	local r = { model = model, feet = {}, hair = {}, vel = Vector3.zero, k = model:GetAttribute("Ceil") and 1 or 0, twitch = 0, roll = 0, born = os.clock(), low = 0, voice = 0 }
	for _, n in { "Root", "Waist", "Neck", "LeftShoulder", "LeftElbow", "LeftWrist", "RightShoulder", "RightElbow", "RightWrist", "LeftHip", "LeftKnee", "LeftAnkle", "RightHip", "RightKnee", "RightAnkle" } do
		r[n] = jointOf(model, n)
		if not r[n] then return nil end
	end
	r.root, r.head = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChild("Head")
	if not r.root or not r.head then return nil end
	r.size = r.head.Size.Y / 1.22 -- how big she's been made
	local folder = Instance.new("Model")
	folder.Name, folder.Parent = "ThingLegs", workspace
	r.folder = folder
	for i, l in LIMBS do
		local f = { l = l, at = nil, moving = false }
		if l.kind == "extra" then
			f.a, f.b, f.knee = piece("pill", LEG, folder, Enum.Material.Leather), piece("cone", LEG:Lerp(DARK, 0.5), folder, Enum.Material.Leather), piece("egg", LEG:Lerp(DARK, 0.25), folder, Enum.Material.Leather)
			f.spurs = {}
			for n = 1, 5 do f.spurs[n] = piece("cone", DARK, folder) end -- (hairs, if you like)
			f.claws = {}
			for c = 1, 3 do f.claws[c] = piece("cone", DARK, folder) end
		else
			local up, mid, tip = r[l.arm .. (l.kind == "arm" and "Shoulder" or "Hip")], r[l.arm .. (l.kind == "arm" and "Elbow" or "Knee")], r[l.arm .. (l.kind == "arm" and "Wrist" or "Ankle")]
			f.up, f.mid, f.tip = up, mid, tip
			f.bone1, f.bone2 = mid.a0.Position - up.a1.Position, tip.a0.Position - mid.a1.Position
			f.ref = l.kind == "arm" and Vector3.zAxis or -Vector3.zAxis -- (elbows point back, knees point forward)
		end
		r.feet[i] = f
	end
	-- hair: thin, wet and hanging. Two lengths to a strand, so it bends
	local rng = Random.new(5)
	for i = 1, 20 do
		local a = (i - 1) / 19 * math.pi * 1.5 - math.pi * 0.75 -- round the sides and the front of her head, not over the face
		local side = math.sin(a)
		local s = { at = V(side * 0.33, 0.34 - math.abs(math.cos(a)) * 0.05, -math.cos(a) * 0.3 + 0.02), long = rng:NextNumber(0.55, 1.05), drift = rng:NextNumber(0, 9), dir = -UP, dir2 = -UP }
		if math.abs(side) < 0.4 and math.cos(a) > 0 then s.long *= 0.75 end
		s.a, s.b = piece("pill", C(62, 60, 66), folder), piece("pill", C(50, 48, 54), folder)
		s.a.CastShadow, s.b.CastShadow = false, false
		r.hair[i] = s
	end
	-- the sound of her feet, wherever each one lands
	r.taps = {}
	for i = 1, 4 do
		local p = Instance.new("Part")
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Transparency, p.Size, p.Parent = true, false, false, false, 1, Vector3.one * 0.2, folder
		local sound = Instance.new("AudioPlayer")
		sound.Asset = Config.asset(i % 2 == 0 and Config.Sounds.tap or Config.Sounds.relay)
		sound.Volume, sound.Parent = i % 2 == 0 and 1.2 or 0.5, p
		if i % 2 == 1 then sound.PlaybackRegion = NumberRange.new(0, 0.16) end
		local e = Instance.new("AudioEmitter")
		e:SetDistanceAttenuation({ [0] = 1, [10] = 0.9, [45] = 0.25, [80] = 0 })
		local w = Instance.new("Wire")
		w.SourceInstance, w.TargetInstance, e.Parent, w.Parent = sound, e, p, p
		r.taps[i] = { part = p, sound = sound, base = sound.Volume }
	end
	r.nextTap = 1
	return r
end
local function clear(model)
	local r = rigs[model]
	rigs[model], Ui.crawlers[model] = nil, nil
	if r then r.folder:Destroy() end
end

local function bone(p, a, b, thick)
	local d = b - a
	local len = math.max(d.Magnitude, 0.05)
	p.Size = V(thick, len + thick * 0.6, thick)
	p.CFrame = CFrame.new((a + b) / 2) * turn(UP, Vector3.xAxis, d / len, Vector3.xAxis)
end
-- where's the knee, for a leg from a to b? pole = the way it should stick out
local function knee(a, b, l1, l2, pole)
	local d = b - a
	local len = math.clamp(d.Magnitude, math.abs(l1 - l2) + 0.05, (l1 + l2) * 0.997)
	local dir = d.Magnitude > 0.01 and d.Unit or -UP
	local out = pole - dir * pole:Dot(dir)
	out = out.Magnitude > 0.01 and out.Unit or dir:Cross(Vector3.xAxis).Unit
	local c = math.clamp((l1 * l1 + len * len - l2 * l2) / (2 * l1 * len), -1, 1)
	return a + (dir * c + out * math.sqrt(1 - c * c)) * l1, a + dir * len
end

local function step(r, dt, t)
	local model, root, z = r.model, r.root, r.size
	local at = model:GetAttribute("At")
	if not at then
		if not r.mine or (root.CFrame.Position - r.mine.Position).Magnitude > 0.05 then r.at = root.CFrame end
		at = r.at
	end
	r.at = at
	local doing = model:GetAttribute("State")
	-- glide between the places the server says
	if not r.shown or (r.shown.Position - at.Position).Magnitude > 9 then r.shown, r.fresh = at, true end
	local before = r.shown.Position
	r.shown = r.shown:Lerp(at, 1 - math.exp(-dt * 13))
	local v = (r.shown.Position - before) * FLAT / math.max(dt, 1e-3)
	r.vel = r.vel:Lerp(v.Magnitude < 70 and v or Vector3.zero, 1 - math.exp(-dt * 10))
	local speed = r.vel.Magnitude
	local fwd = (r.shown.LookVector * FLAT)
	fwd = fwd.Magnitude > 0.01 and fwd.Unit or -Vector3.zAxis
	local hum = r.hum or model:FindFirstChildOfClass("Humanoid")
	r.hum = hum
	local floor = r.shown.Position - UP * ((hum and hum.HipHeight or 4.8) + root.Size.Y / 2)

	-- floor or ceiling? k = 0 floor, 1 ceiling. She turns over in the air on the way
	local want = model:GetAttribute("Ceil") and 1 or 0
	if want ~= r.want then r.want, r.flipAt, r.flipFrom = want, t, r.k end
	if r.flipAt then
		local secs = want == 1 and 0.62 or 0.36
		local x = math.clamp((t - r.flipAt) / secs, 0, 1)
		r.k = r.flipFrom + (want - r.flipFrom) * (want == 1 and smooth(x) or x * x)
		if x >= 1 then r.flipAt = nil end
	end
	local k = r.k
	if k > 0.01 then
		local hit = workspace:Raycast(floor + UP * 3, UP * 22, Place.shell())
		r.roof = towards(r.roof or (hit and hit.Distance + 3 or 12), hit and hit.Distance + 3 or r.roof or 12, 9, dt)
	end
	local ground = floor + UP * ((r.roof or 12) * k)
	local up = k <= 0.01 and UP or k >= 0.99 and -UP or (CFrame.fromAxisAngle(fwd, math.pi * k):VectorToWorldSpace(UP))
	local flying = r.flipAt ~= nil
	local right = fwd:Cross(up).Unit
	local base = CFrame.fromMatrix(ground, right, up, -fwd) -- her own floor: X right, Y away from it, Z behind her

	-- how she's holding herself
	local sniffing, hark, run = doing == "sniff" or doing == "search", doing == "hark" or doing == "listen", doing == "run"
	r.low = towards(r.low, sniffing and 1 or 0, 4, dt)
	r.high = towards(r.high or 0, run and 1 or 0, 5, dt)
	local tick = t * (2 + speed * 0.42)
	local bob = math.sin(tick * 2) * 0.1 * math.clamp(speed / 8, 0.15, 1.2) + math.sin(t * 1.7) * 0.05
	local tall = (2.35 - r.low * 0.6 + r.high * 0.5 + bob) * z / 1.5
	r.lean = towards(r.lean or 0, math.clamp(r.shown.LookVector:Cross(r.lastLook or r.shown.LookVector).Y / math.max(dt, 1e-3), -3, 3) * 0.08, 5, dt)
	r.lastLook = r.shown.LookVector
	local tilt = A(-0.1 - r.high * 0.12 + r.low * 0.2 + math.noise(t * 1.3, 2) * 0.05, math.noise(t * 0.9, 5) * 0.08, math.sin(tick) * 0.07 * math.clamp(speed / 6, 0.2, 1) + r.lean)
	local hips = base * CFrame.new(0, tall, 1.25 * z / 1.5) * tilt
	-- (spine along the floor, chest down)
	local lower = CFrame.fromMatrix(hips.Position, hips.RightVector, hips.LookVector, hips.UpVector)
	local function joined(j, from, transform) return from * j.a0 * transform * j.a1:Inverse() end
	local function set(j, transform) j.j.Transform = transform end
	root.CFrame = CFrame.lookAlong(ground + up * tall, fwd)
	r.mine = root.CFrame
	set(r.Root, (root.CFrame * r.Root.a0):Inverse() * lower * r.Root.a1)
	local arch = A(-0.34 + r.low * 0.3 + math.sin(t * 2.1) * 0.04 + math.sin(tick * 2 + 1) * 0.05, math.sin(tick) * 0.1, 0)
	set(r.Waist, arch)
	local upper = joined(r.Waist, lower, arch)

	-- her head: bent right back so she's facing the way she's going. It never sits straight, and it snaps about
	local neck = upper * r.Neck.a0
	local look = model:GetAttribute("LookAtPos")
	local id = model:GetAttribute("LookAt")
	if id then
		local who = Players:GetPlayerByUserId(id)
		local h = who and who.Character and who.Character:FindFirstChild("Head")
		look = h and (who == Players.LocalPlayer and (state.eye or workspace.CurrentCamera.CFrame.Position) or h.Position) or look
	end
	if state.cine and not model:GetAttribute("LookAway") then look = workspace.CurrentCamera.CFrame.Position end
	local aim = look and (look - neck.Position).Magnitude > 0.5 and (look - neck.Position).Unit or (fwd - up * 0.12).Unit
	if aim:Dot(fwd) < -0.35 then aim = (aim - fwd * (aim:Dot(fwd) + 0.35)).Unit end
	if not look and sniffing then aim = (fwd - up * 0.7 + right * math.sin(t * 2.6) * 0.9).Unit end
	r.aim = r.aim and r.aim:Lerp(aim, 1 - math.exp(-dt * (hark and 26 or 7))) or aim
	if math.random() < dt * (hark and 2.4 or run and 1.4 or 0.7) then r.twitch = (math.random() - 0.5) * (hark and 1.5 or 1.1) end
	r.twitch *= math.exp(-dt * 5)
	r.roll = towards(r.roll, hark and 1.25 or math.noise(t * 0.33, 9) * 1.7, hark and 9 or 2, dt)
	local face = CFrame.lookAlong(Vector3.zero, r.aim, math.abs(r.aim:Dot(up)) > 0.98 and fwd or up) * A(math.noise(t * 6, 3) * 0.05, 0, r.roll + r.twitch)
	set(r.Neck, (neck.Rotation:Inverse() * face * r.Neck.a1.Rotation))
	local head = joined(r.Neck, upper, neck.Rotation:Inverse() * face * r.Neck.a1.Rotation)

	-- FEET. Which ones have been left behind?
	local shell, chest = Place.shell(), base * V(0, 1.7, 0)
	local reach = (1.5 + math.min(speed, 26) * 0.055) * z / 1.5
	local airborne = { 0, 0 }
	for _, f in r.feet do if f.moving then airborne[f.l.team] += 1 end end
	for i, f in r.feet do
		local l = f.l
		local spot = base * (l.rest * (z / 1.5)) + r.vel * 0.13
		if flying then
			-- legs out, grabbing at the air
			local free = base * (l.rest * (z / 1.5) * V(0.8, 1, 0.8) + V(0, 1.1 + math.sin(t * 17 + i) * 0.35, 0))
			f.at, f.normal, f.moving, f.lost = f.at and f.at:Lerp(free, 1 - math.exp(-dt * 16)) or free, up, false, true
			continue
		end
		if not f.at or r.fresh then f.at, f.normal, f.moving = spot, up, false f.lost = true end
		local gone = ((f.at - spot) - up * (f.at - spot):Dot(up)).Magnitude
		local idle = speed < 0.7 and t > (f.fidget or 0) -- (standing still, one of them always wants to move)
		if not f.moving and (gone > reach or f.lost or idle and gone > 0.35) and (airborne[3 - l.team] == 0 or gone > reach * 1.9 or f.lost) then
			local to, normal = spot + r.vel * 0.07, up
			local side = to - chest
			local out = side - up * side:Dot(up)
			local hit = shell and out.Magnitude > 0.1 and workspace:Raycast(chest, out, shell)
			if hit then -- a wall: up the wall, then
				to, normal = hit.Position + up * (l.wall - 1.7 + math.random() * 0.8) * z / 1.5 + hit.Normal * 0.06, hit.Normal
			else
				local down = shell and workspace:Raycast(to + up * 2.6, up * -5.5, shell)
				if down then to, normal = down.Position, down.Normal else to = to - up * (to - ground):Dot(up) end
			end
			f.from, f.to, f.fromN, f.toN, f.t0 = f.at, to, f.normal or up, normal, t
			f.secs = f.lost and 0.12 or math.clamp(0.24 - speed * 0.0055, 0.085, 0.24)
			f.moving, f.lost, f.fidget = true, false, t + math.random() * 2.2 + 0.5
			airborne[l.team] += 1
		end
		if f.moving then
			local x = math.clamp((t - f.t0) / f.secs, 0, 1)
			f.at = f.from:Lerp(f.to, smooth(x)) + up * math.sin(x * math.pi) * (0.55 + math.min(speed, 20) * 0.03) * z / 1.5
			f.normal = f.fromN:Lerp(f.toN, x)
			if x >= 1 then
				f.moving, f.at = false, f.to
				local p = r.taps[r.nextTap]
				r.nextTap = r.nextTap % #r.taps + 1
				p.part.Position = f.to
				p.sound.Volume = p.base * math.clamp(0.25 + speed / 16, 0.25, 1.15) * ((Players.LocalPlayer:GetAttribute("Debuffs") or ""):find("CottonWool") and 0.12 or 1) -- (cotton wool in your ears)
				p.sound.PlaybackSpeed, p.sound.TimePosition = 0.8 + math.random() * 0.5, 0
				p.sound:Play()
			end
		end
	end
	r.fresh = false

	-- LEGS: a knee between each hip and its foot, up in the air like a spider's
	for _, f in r.feet do
		local l, foot = f.l, f.at
		local out = right * (l.rest.X < 0 and -1 or 1)
		if l.kind == "extra" then
			local from = upper * (V(l.from.X, -l.from.Z, l.from.Y) * z)
			local bend, tip = knee(from, foot + f.normal * 0.16, l.up * z / 1.5, l.down * z / 1.5, up * 1.5 + out * 0.6)
			bone(f.a, from, bend, 0.27 * z / 1.5)
			bone(f.b, bend, tip - (tip - bend).Unit * 0.1, 0.27 * z / 1.5)
			f.knee.Size, f.knee.CFrame = V(0.33, 0.52, 0.33) * z / 1.5, CFrame.new(bend) * turn(UP, Vector3.xAxis, (bend - from).Unit, right)
			for n, spur in f.spurs do
				local on = n <= 2 and from:Lerp(bend, 0.35 + n * 0.25) or bend:Lerp(tip, (n - 2) * 0.24)
				local way = (up * (n % 2 == 0 and 0.4 or 0.9) + out * (n % 2 == 0 and 0.8 or -0.2) - fwd * 0.5).Unit
				spur.Size, spur.CFrame = V(0.045, 0.5, 0.045) * z / 1.5, CFrame.new(on + way * 0.24) * turn(UP, Vector3.xAxis, way, right)
			end
			local along = (tip - bend).Unit
			local flat_ = along - f.normal * along:Dot(f.normal)
			flat_ = flat_.Magnitude > 0.05 and flat_.Unit or fwd
			for c, claw in f.claws do
				local d = (CFrame.fromAxisAngle(f.normal, (c - 2) * 0.62):VectorToWorldSpace(flat_) - f.normal * 0.16).Unit
				claw.Size = V(0.13, 0.78, 0.13) * z / 1.5
				claw.CFrame = CFrame.new(tip + d * 0.36 * z / 1.5) * turn(UP, Vector3.xAxis, d, right)
			end
		else
			local parent = l.kind == "arm" and upper or lower
			local socket = parent * f.up.a0
			local from = socket.Position
			local bend, tip = knee(from, foot + f.normal * (l.kind == "arm" and 0.34 or 0.3) * z / 1.5, f.bone1.Magnitude, f.bone2.Magnitude, up * 1.3 + out * 0.75 + fwd * (l.kind == "arm" and -0.25 or 0.35))
			local pole = bend - (from + tip) / 2
			pole = pole.Magnitude > 0.05 and pole or up
			local r1 = turn(f.bone1, f.ref, bend - from, pole)
			set(f.up, socket.Rotation:Inverse() * r1 * f.up.a1.Rotation)
			local one = CFrame.new(from) * r1 * CFrame.new(-f.up.a1.Position)
			local r2 = turn(f.bone2, f.ref, tip - bend, pole)
			local elbow = one * f.mid.a0
			set(f.mid, elbow.Rotation:Inverse() * r2 * f.mid.a1.Rotation)
			local two = CFrame.new(elbow.Position) * r2 * CFrame.new(-f.mid.a1.Position)
			local wrist = two * f.tip.a0
			-- the hand flat on whatever it's on, fingers the way she's going
			local ahead = fwd * 0.9 + out * 0.55
			ahead -= f.normal * ahead:Dot(f.normal)
			ahead = ahead.Magnitude > 0.05 and ahead.Unit or up
			local r3
			if l.kind == "arm" then r3 = turn(-UP, l.arm == "Left" and Vector3.xAxis or -Vector3.xAxis, (ahead - f.normal * 0.22).Unit, -f.normal) -- (palms face in, at rest)
			else r3 = turn(-Vector3.zAxis, UP, ahead, f.normal) end
			set(f.tip, wrist.Rotation:Inverse() * r3 * f.tip.a1.Rotation)
		end
	end

	-- HAIR
	local wind = r.vel * -0.035
	for i, s in r.hair do
		local from = head * (s.at * z)
		local down = (-UP + wind + V(math.noise(t * 0.8, s.drift) * 0.22, 0, math.noise(s.drift, t * 0.8) * 0.22)).Unit
		s.dir = s.dir:Lerp(down, 1 - math.exp(-dt * 11))
		s.dir2 = s.dir2:Lerp(down, 1 - math.exp(-dt * 6))
		local a = from + (s.dir + (from - head.Position).Unit * 0.35).Unit * s.long * 0.45 * z
		bone(s.a, from, a, 0.05 * z)
		bone(s.b, a, a + s.dir2.Unit * s.long * 0.55 * z, 0.034 * z)
	end
end

RunService.PreSimulation:Connect(function(dt)
	local stuff = map:FindFirstChild("MatchStuff")
	local eye, t = workspace.CurrentCamera.CFrame.Position, os.clock()
	for model in rigs do if not model.Parent or not model:GetAttribute("Crawl") then clear(model) end end
	for _, model in stuff and stuff:GetChildren() or {} do
		if not model:GetAttribute("Crawl") then continue end
		local root = model:FindFirstChild("HumanoidRootPart")
		if not root or root.Position.Y < -150 then if rigs[model] then clear(model) end continue end -- (put away under the ground)
		if not rigs[model] then
			local r = build(model)
			if not r then continue end
			rigs[model], Ui.crawlers[model] = r, true
		end
		if (root.Position - eye).Magnitude > 170 then rigs[model].shown = nil continue end
		step(rigs[model], math.clamp(dt, 0.001, 0.1), t)
	end
end)
