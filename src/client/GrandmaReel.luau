-- OPENING A CASE: a show all of its own. Down it comes onto the stage at St Morwen's, and something inside wants to get out.
-- The server has already decided what you've got (GrandmaShop), and the odds are on the front of every case. This is only the show.
-- Every jump lights it up one colour better, and it stops at yours. Then it depends what you got:
--   Common pops open.  Rare goes off like a rocket.  Epic gets struck by lightning.  Legendary goes up in gold.  FULL HOUSE... you'll see.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Show = require(RS:WaitForChild("GrandmaShow"))
local C = Config.Cosmetics
local S = Config.Sounds
local shapes = RS:WaitForChild("GrandmaShapes")
local openRemote, action = RS:WaitForChild("GrandmaOpen"), RS:WaitForChild("GrandmaAction")
local me = Players.LocalPlayer
local make, text, button, corner, state = Ui.make, Ui.text, Ui.button, Ui.corner, Ui.state
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local BLACK, WHITE = Color3.new(0, 0, 0), Color3.new(1, 1, 1)
local MID = Vector2.new(0.5, 0.5)
local V, A, M = Vector3.new, CFrame.Angles, Enum.Material
local sin, cos, rad, pi, noise = math.sin, math.cos, math.rad, math.pi, math.noise
local rng = Random.new()
local Reel = {}
local Stall

---------------------------------------------------------------- THE SCREEN
local gui = make("ScreenGui", { Name = "GrandmaReel", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 30, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))
local over = make("TextButton", { Name = "Reel", Text = "", AutoButtonColor = false, Modal = true, Selectable = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 1, BorderSizePixel = 0 }, gui)
local inner = make("Frame", { AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(1300, 760), BackgroundTransparency = 1, ZIndex = 3 }, over)
local fit = make("UIScale", {}, inner)
local halo = {} -- a soft light behind the prize
for i = 1, 5 do local h = make("Frame", { AnchorPoint = MID, Position = UDim2.fromOffset(650, 300), Size = UDim2.fromOffset(150 + i * 90, 150 + i * 90), BackgroundColor3 = WHITE, BackgroundTransparency = 0.92, BorderSizePixel = 0, Visible = false }, inner) corner(h, UDim.new(1, 0)) halo[i] = h end
local prize = Show.view({ AnchorPoint = MID, Position = UDim2.fromOffset(650, 296), Size = UDim2.fromOffset(700, 500), ZIndex = 4, Visible = false }, inner)
local prizeStage = Show.stage(prize)
local prizeGrow = make("UIScale", {}, prize)
local shout = text({ AnchorPoint = MID, Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromOffset(620, 110), FontFace = Ui.TITLE, TextScaled = true, TextColor3 = Ui.GOLD, TextTransparency = 1, TextStrokeTransparency = 1, ZIndex = 12 }, over)
local shoutGrow = make("UIScale", {}, shout)
local hint = text({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -34), Size = UDim2.fromOffset(500, 30), TextSize = 20, TextTransparency = 1, ZIndex = 12, Text = "click to hurry it along" }, over)
local flash = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20 }, over)
local dark = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = BLACK, BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 21 }, over)

local shade = make("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0.46), BackgroundColor3 = BLACK, BorderSizePixel = 0, ZIndex = 1, Visible = false }, over)
make("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.45, 0.42), NumberSequenceKeypoint.new(1, 0.1) }) }, shade)

-- what you got
local words = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(650, 520), Size = UDim2.fromOffset(900, 230), BackgroundTransparency = 1, ZIndex = 9, Visible = false }, inner)
local chip = text({ AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(200, 32), FontFace = Ui.TITLE, TextSize = 24, TextColor3 = Ui.INK, TextStrokeTransparency = 1, BackgroundTransparency = 0, BorderSizePixel = 0 }, words)
corner(chip, 16)
local new = text({ AnchorPoint = MID, Position = UDim2.new(0.5, 142, 0, 10), Size = UDim2.fromOffset(84, 34), Rotation = 12, FontFace = Ui.TITLE, TextSize = 24, TextColor3 = WHITE, BackgroundColor3 = Ui.BLOOD, BackgroundTransparency = 0, BorderSizePixel = 0, Text = "NEW!", ZIndex = 3 }, words)
corner(new, 9)
local newGrow = make("UIScale", {}, new)
local called = text({ Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 0, 58), FontFace = Ui.TITLE, TextSize = 52 }, words)
local calledGrow = make("UIScale", {}, called)
local note = text({ Position = UDim2.fromOffset(0, 94), Size = UDim2.new(1, 0, 0, 28), TextSize = 20, TextTransparency = 0.1 }, words)
local B = {}
local picked
for i, b in { { "wear", "PUT IT ON", rgb(52, 116, 74), 250 }, { "more", "", Ui.BLOOD, 330 }, { "done", "DONE", Ui.KEY, 190 } } do
	B[b[1]] = button({ Name = b[1], Look = "big", Position = UDim2.fromOffset(({ 55, 320, 665 })[i], 140), Size = UDim2.fromOffset(b[4], 60), FontFace = Ui.TITLE, TextSize = 26, Text = b[2], BackgroundColor3 = b[3] }, words, function() picked = b[1] end)
end
local moreWord = text({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0.5, 34, 0.46, 0), Size = UDim2.fromOffset(180, 34), FontFace = Ui.TITLE, TextSize = 26, TextXAlignment = Enum.TextXAlignment.Right, Text = "ANOTHER" }, B.more)
local moreMoney = Ui.money(B.more, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0.5, 46, 0.46, 0) }, 24)
moreMoney.label.TextColor3 = Ui.BONE

---------------------------------------------------------------- THE STAGE: a little theatre, a long way from anywhere. Only on your screen
local T = CFrame.new(-3000, 500, 3000)
local set
local function part(props, parent)
	local p = { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Material = M.SmoothPlastic, CastShadow = false }
	for k, v in props do p[k] = v end
	return make("Part", p, parent or set.folder)
end
local UPRIGHT = A(0, 0, rad(90))
local function emitter(props, parent) return make("ParticleEmitter", props, parent) end
local function lamp(at, to, angle, bright, colour) -- a spotlight you can see the beam of
	local p = part({ Transparency = 1, Size = Vector3.one * 0.3, CFrame = CFrame.lookAt((T * CFrame.new(at)).Position, (T * CFrame.new(to)).Position) })
	local l = make("SpotLight", { Face = Enum.NormalId.Front, Angle = angle, Range = 46, Brightness = bright, Color = colour, Shadows = false }, p)
	local a0, a1 = make("Attachment", {}, p), make("Attachment", { Position = V(0, 0, -(to - at).Magnitude) }, p)
	local wide = math.tan(rad(angle / 2)) * (to - at).Magnitude * 1.7
	local beam = make("Beam", { Attachment0 = a0, Attachment1 = a1, Width0 = 0.7, Width1 = wide, FaceCamera = true, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(colour), Transparency = NumberSequence.new(0.78, 0.97), Segments = 1 }, p)
	local out = { p = p, l = l, beam = beam, full = bright, from = at }
	function out.set(c, k) if c then l.Color, beam.Color = c, ColorSequence.new(c) end if k then l.Brightness = bright * k beam.Transparency = NumberSequence.new(1 - 0.22 * math.min(k, 1.6), 1 - 0.03 * math.min(k, 1.6)) beam.Enabled = k > 0.02 end end
	function out.aim(at_) p.CFrame = CFrame.lookAt((T * CFrame.new(at)).Position, (T * CFrame.new(at_)).Position) end
	return out
end
local function theatre()
	if set and set.folder.Parent then return end
	set = { folder = make("Folder", { Name = "GrandmaTheatre" }, nil), bulbs = {}, drapes = {} }
	local function p(shape, size, cf, colour, mat) return part({ Shape = shape, Size = size, CFrame = T * cf, Color = colour, Material = mat or M.SmoothPlastic }) end
	local CYL, BALL, BOX = Enum.PartType.Cylinder, Enum.PartType.Ball, Enum.PartType.Block
	for _, q in { { V(140, 140, 1), CFrame.new(0, 0, -60) }, { V(140, 140, 1), CFrame.new(0, 0, 60) }, { V(1, 140, 140), CFrame.new(-60, 0, 0) }, { V(1, 140, 140), CFrame.new(60, 0, 0) }, { V(140, 1, 140), CFrame.new(0, 52, 0) }, { V(140, 1, 140), CFrame.new(0, -30, 0) } } do p(BOX, q[1], q[2], rgb(6, 4, 7)) end
	p(CYL, V(0.7, 36, 36), CFrame.new(0, -1.62, 0) * UPRIGHT, rgb(150, 108, 52), M.Metal)
	p(CYL, V(0.7, 35, 35), CFrame.new(0, -1.5, 0) * UPRIGHT, rgb(78, 46, 34), M.WoodPlanks)
	p(CYL, V(1.1, 7.4, 7.4), CFrame.new(0, -0.62, 0) * UPRIGHT, rgb(116, 20, 30), M.Fabric)
	p(CYL, V(0.26, 7.9, 7.9), CFrame.new(0, -0.16, 0) * UPRIGHT, rgb(206, 160, 78), M.Metal)
	p(CYL, V(0.3, 8.2, 8.2), CFrame.new(0, -1.1, 0) * UPRIGHT, rgb(206, 160, 78), M.Metal)
	for i = 0, 35 do local a = i / 36 * pi * 2 set.bulbs[i + 1] = p(BALL, Vector3.one * 0.55, CFrame.new(sin(a) * 17.7, -1.1, cos(a) * 17.7), rgb(255, 214, 140), M.Neon) end
	for i = -15, 15 do -- the curtains
		local a = rad(i * 7.4)
		local r = 15.6 + (i % 2) * 0.95
		table.insert(set.drapes, p(CYL, V(25, 2.7, 2.7), CFrame.new(sin(a) * r, 10.8, -cos(a) * r) * UPRIGHT, i % 2 == 0 and rgb(132, 16, 26) or rgb(104, 10, 20), M.Fabric))
	end
	for i = -5, 5 do -- and the swags along the top
		local a = rad(i * 20)
		local cf = CFrame.new(sin(a) * 14.4, 19.4, -cos(a) * 14.4) * A(0, -a, 0)
		p(BALL, Vector3.one, cf, BLACK).Transparency = 1
		local s = shapes.crescent:Clone() s.UsePartColor, s.Color, s.Material, s.Anchored, s.CanCollide, s.CanQuery, s.CastShadow = true, rgb(196, 150, 70), M.Fabric, true, false, false, false
		s.Size, s.CFrame, s.Parent = V(5.4, 2.6, 0.8), T * cf * A(0, 0, pi), set.folder
	end
	set.top = lamp(V(0, 24, 7), V(0, 0, 0), 38, 3, rgb(255, 236, 206))
	set.left, set.right = lamp(V(-15, 17, 9), V(0, 1, 0), 24, 3, WHITE), lamp(V(15, 17, 9), V(0, 1, 0), 24, 3, WHITE)
	set.wash = part({ Transparency = 1, Size = Vector3.one, CFrame = T * CFrame.new(0, 9, -9) })
	set.washLight = make("PointLight", { Color = rgb(255, 150, 120), Range = 30, Brightness = 0.7, Shadows = false }, set.wash)
	set.well = part({ Transparency = 1, Size = V(2, 0.4, 2), CFrame = T * CFrame.new(0, 2.2, 0) })
	set.glow = make("PointLight", { Color = WHITE, Range = 22, Brightness = 0, Shadows = false }, set.well)
	set.spark = emitter({ Rate = 0, LightEmission = 1, LightInfluence = 0, Brightness = 3, Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 0) }), Lifetime = NumberRange.new(0.6, 1.7), Speed = NumberRange.new(7, 24), SpreadAngle = Vector2.new(180, 180), Drag = 2.4, Acceleration = V(0, -7, 0) }, set.well)
	set.rise = emitter({ Rate = 0, LightEmission = 1, LightInfluence = 0, Brightness = 3, Size = NumberSequence.new(0.34, 0), Lifetime = NumberRange.new(1, 2.2), Speed = NumberRange.new(5, 13), SpreadAngle = Vector2.new(16, 16), Acceleration = V(0, 3, 0) }, set.well)
	set.smoke = emitter({ Rate = 0, Texture = "rbxasset://textures/particles/smoke_main.dds", LightInfluence = 1, Size = NumberSequence.new(1.6, 6), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 1) }), Lifetime = NumberRange.new(0.9, 2), Speed = NumberRange.new(6, 14), SpreadAngle = Vector2.new(90, 20), Drag = 3, Rotation = NumberRange.new(0, 360), RotSpeed = NumberRange.new(-60, 60), Color = ColorSequence.new(rgb(196, 180, 166)) }, set.well)
	local air = part({ Transparency = 1, Size = V(24, 16, 16), CFrame = T * CFrame.new(0, 8, 2) })
	emitter({ Rate = 16, LightEmission = 0.6, Size = NumberSequence.new(0.07), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.5), NumberSequenceKeypoint.new(1, 1) }), Lifetime = NumberRange.new(4, 8), Speed = NumberRange.new(0.1, 0.5), SpreadAngle = Vector2.new(180, 180), Color = ColorSequence.new(rgb(255, 230, 196)) }, air)
end
local cam = {}
local loose = {} -- bits that are flying about
local quick, busy = 1, false
local function during(secs, f)
	local t = 0
	repeat
		local dt = RunService.RenderStepped:Wait()
		t += dt * quick
		if f then f(math.min(1, t / secs), dt * quick) end
	until t >= secs or not busy
end
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function back(u) local c = 1.70158 return 1 + (c + 1) * (u - 1) ^ 3 + c * (u - 1) ^ 2 end
local function pop(power, secs, colour) if Ui.settings.flashes == false then power *= 0.25 end flash.BackgroundColor3, flash.BackgroundTransparency = colour or WHITE, 1 - power Ui.tween(flash, secs, { BackgroundTransparency = 1 }) end
local function say(what, colour, secs) -- SLAM
	shout.Text, shout.TextColor3, shout.TextTransparency, shout.TextStrokeTransparency, shoutGrow.Scale = what, colour, 0, 0, 5
	shout.TextStrokeColor3 = rgb(30, 4, 8)
	Ui.tween(shoutGrow, 0.16, { Scale = 2.1 * Ui.scale.Scale }, Enum.EasingStyle.Quad)
	task.delay(secs or 1.2, function() Ui.tween(shout, 0.35, { TextTransparency = 1, TextStrokeTransparency = 1 }) end)
end
local function colours(c, k, secs) -- every light on the stage turns that colour
	set.glow.Color = c
	Ui.tween(set.glow, secs or 0.1, { Brightness = 1.7 * k })
	set.left.set(c, k) set.right.set(c, k)
	Ui.tween(set.washLight, 0.2, { Color = c, Brightness = 0.7 + k * 0.9 })
end
local function ring(c, size, secs, high) -- a wave of light, going outwards
	local r = shapes.ring:Clone()
	r.UsePartColor, r.Color, r.Material, r.Anchored, r.CanCollide, r.CanQuery, r.CastShadow = true, c, M.Neon, true, false, false, false
	r.Size, r.CFrame, r.Parent = V(1, 0.4, 1), T * CFrame.new(0, high or 0.1, 0), set.folder
	Ui.tween(r, secs, { Size = V(size, 0.5, size), Transparency = 1 }, Enum.EasingStyle.Quad)
	task.delay(secs + 0.05, r.Destroy, r)
end
local function burst(n, c, power) set.spark.Color = ColorSequence.new(c) set.spark.Speed = NumberRange.new(6 * power, 22 * power) set.spark:Emit(n) end
local function throw(n, cols, up, wide, from) -- buttons and bits of paper
	for i = 1, n do
		local coin = i % 3 == 0
		local s = rng:NextNumber(0.22, 0.46)
		local p = part({ Shape = coin and Enum.PartType.Cylinder or Enum.PartType.Block, Size = coin and V(0.08, s * 1.3, s * 1.3) or V(s, 0.03, s * 0.6), Color = coin and rgb(255, 206, 92) or cols[i % #cols + 1], Material = coin and M.Metal or M.SmoothPlastic, Anchored = false, Massless = true })
		p.CFrame = T * CFrame.new(from or V(0, 2.2, 0)) * A(i, i * 2, i * 3)
		p.AssemblyLinearVelocity = V(rng:NextNumber(-wide, wide), rng:NextNumber(up * 0.55, up), rng:NextNumber(-wide * 0.6, wide))
		p.AssemblyAngularVelocity = V(rng:NextNumber(-14, 14), rng:NextNumber(-14, 14), rng:NextNumber(-14, 14))
		table.insert(loose, { p = p, till = os.clock() + 4.5, paper = not coin })
	end
end
local function bolt(c, wide) -- lightning, right on top of it
	local a, b = V(rng:NextNumber(-5, 5), 26, rng:NextNumber(-4, 0)), V(0, 1.6, 0)
	local last, bitsOf = a, {}
	for i = 1, 11 do
		local u = i / 11
		local q = a:Lerp(b, u) + (i < 11 and V(rng:NextNumber(-1.6, 1.6), 0, rng:NextNumber(-0.8, 0.8)) or Vector3.zero)
		local d = q - last
		for n, w in { wide, wide * 2.6 } do table.insert(bitsOf, part({ Size = V(w, w, d.Magnitude + 0.1), CFrame = T * CFrame.lookAt((last + q) / 2, q), Color = n == 1 and WHITE or c, Material = M.Neon, Transparency = n == 1 and 0 or 0.65 })) end
		last = q
	end
	Ui.oneShot(9116282875, 0.9, 1.1, 2.5)
	pop(0.7, 0.3, c:Lerp(WHITE, 0.6))
	Ui.shake(1.1, 0.5)
	task.spawn(function() for i = 1, 3 do task.wait(0.05) for _, p in bitsOf do p.Transparency = i % 2 == 1 and 1 or 0.2 end end for _, p in bitsOf do p:Destroy() end end)
end
local function firework(c)
	local at = V(rng:NextNumber(-11, 11), rng:NextNumber(9, 16), rng:NextNumber(-8, -3))
	local p = part({ Transparency = 1, Size = Vector3.one * 0.2, CFrame = T * CFrame.new(at) })
	local e = set.spark:Clone()
	e.Color, e.Speed, e.Lifetime, e.Parent = ColorSequence.new(c), NumberRange.new(13, 20), NumberRange.new(0.7, 1.4), p
	e:Emit(90)
	local l = make("PointLight", { Color = c, Range = 30, Brightness = 4, Shadows = false }, p)
	Ui.tween(l, 0.9, { Brightness = 0 })
	Ui.oneShot(S.gavel, 0.55, rng:NextNumber(1.3, 1.7), 0.5)
	task.delay(2, p.Destroy, p)
end
local function step(dt)
	local camera, t = workspace.CurrentCamera, os.clock()
	cam.turn += (cam.wantTurn - cam.turn) * math.min(1, dt * 3)
	cam.far += (cam.wantFar - cam.far) * math.min(1, dt * (cam.snap or 4))
	local eye = T * V(sin(cam.turn) * cam.far, cam.high + sin(t * 0.5) * 0.14, cos(cam.turn) * cam.far)
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, cam.fov
	camera.CFrame = CFrame.lookAt(eye, T * V(0, cam.aim, 0)) * A(0, 0, cam.roll or 0) * (Ui.wobble or CFrame.identity)
	for i, b in set.bulbs do -- they chase each other round
		local on = (i + math.floor(t * cam.chase)) % 3 == 0
		b.Color = cam.out and rgb(24, 18, 16) or on and (cam.bulb or rgb(255, 226, 160)) or rgb(110, 74, 40)
	end
	for i = #loose, 1, -1 do
		local q = loose[i]
		if os.clock() > q.till or not q.p.Parent then q.p:Destroy() table.remove(loose, i)
		elseif q.paper then local v = q.p.AssemblyLinearVelocity if v.Y < -9 then q.p.AssemblyLinearVelocity = V(v.X * 0.97 + sin(t * 3 + i) * 0.4, -9, v.Z * 0.97) end end
	end
end

---------------------------------------------------------------- THE CASE
local box -- { m, place(cf, open), gone() }
local function bring(id)
	local m = RS:WaitForChild("GrandmaCases"):FindFirstChild(id):Clone()
	m:ScaleTo(1.4)
	m.Parent = set.folder
	local body, lid = m.Body, m.Lid
	local hinge = body:GetPivot():ToObjectSpace(lid:GetPivot())
	local spins, tall = m:GetAttribute("Open") == "spin", (m:GetAttribute("Tall") or 2) * 1.4
	local b = { m = m, tall = tall, spin = 0, body = body, lid = lid }
	local glow = body:FindFirstChild("Glow") or lid:FindFirstChild("Glow")
	function b.place(cf, open)
		b.at, b.open = cf, open or b.open or 0
		local at = T * cf * A(0, pi - 0.36, 0)
		body:PivotTo(at)
		if spins then lid:PivotTo(at * hinge * A(b.spin, 0, 0)) else lid:PivotTo(at * hinge * A(rad(112) * b.open, 0, 0)) end
	end
	function b.tint(c) if glow then glow.Color = c end end
	function b.gone() m:Destroy() end
	return b
end
local RAR = {}
for i, key in C.Order do RAR[i] = C.Rarity[key] end

-- one jump: up it goes, and it comes down a better colour
local function jump(n, c, long)
	local power = 0.5 + n * 0.32
	box.tint(c)
	colours(c, 0.35 + n * 0.17)
	if n >= 2 then for i, d in set.drapes do Ui.tween(d, 0.3, { Color = c:Lerp(BLACK, i % 2 == 0 and 0.58 or 0.7) }) end end -- (the whole place changes colour)
	Ui.oneShot(S.gavel, 0.45 + n * 0.07, 0.62 + n * 0.13, 0.5)
	Ui.oneShot(S.bell, 0.22 + n * 0.05, 0.75 + n * 0.16, 0.9)
	Ui.shake(0.22 + n * 0.14, 0.3)
	ring(c, 9 + n * 4, 0.55)
	burst(8 + n * 9, c, 0.5 + n * 0.09)
	cam.wantFar -= 0.42
	during(long, function(u)
		local y = sin(math.min(1, u * 1.5) * pi) * power
		local k = (1 - u) * (0.08 + n * 0.035)
		local t = os.clock()
		box.spin += 0.05 + n * 0.02
		box.place(CFrame.new(sin(t * 57) * k, y, 0) * A(sin(t * 41) * k, sin(t * 33) * k * 1.6, sin(t * 49) * k), math.max(0, sin(u * pi)) * 0.05 * n)
	end)
end
local function flip(secs, over_) -- the lid comes up
	during(secs or 0.34, function(u) box.spin += 0.5 box.place(CFrame.new(0, sin(u * pi) * (over_ or 0.5), 0), back(u)) end)
end
local function pillar(c, wide, secs) -- a great column of light
	for i, w in { wide, wide * 0.5 } do
		local p = part({ Shape = Enum.PartType.Cylinder, Size = V(40, 0.2, 0.2), CFrame = T * CFrame.new(0, 20, 0) * UPRIGHT, Color = i == 1 and c or WHITE, Material = M.Neon, Transparency = i == 1 and 0.6 or 0.25 })
		Ui.tween(p, 0.16, { Size = V(40, w, w) })
		task.delay(0.2, Ui.tween, p, secs, { Size = V(40, 0.05, 0.05), Transparency = 1 })
		task.delay(secs + 0.3, p.Destroy, p)
	end
end

local BURST = {}
function BURST.common(c)
	Ui.oneShot(S.clink, 0.9, 0.9, 1.5)
	set.smoke:Emit(8) burst(24, c, 0.8) throw(14, { rgb(240, 230, 206), rgb(206, 44, 46) }, 38, 9)
	flip(0.34)
end
function BURST.uncommon(c)
	Ui.oneShot(S.bell, 0.7, 1.1, 1.4)
	set.smoke:Emit(8) burst(50, c, 1) throw(34, { c, c:Lerp(WHITE, 0.5), Ui.GOLD }, 48, 14) ring(c, 26, 0.6)
	flip(0.36, 0.8)
end
function BURST.rare(c) -- round and round and off like a rocket
	Ui.oneShot(S.zap, 0.7, 0.8, 1.4)
	set.rise.Color, set.rise.Rate = ColorSequence.new(c), 60
	during(0.75, function(u) box.spin += 0.6 box.place(CFrame.new(0, u * u * 2.6, 0) * A(0, u * u * pi * 7, 0), 0) cam.wantFar = 13 end)
	Ui.oneShot(S.stinger, 0.5, 1.35, 1.5) pop(0.5, 0.4, c:Lerp(WHITE, 0.5)) Ui.shake(0.8, 0.5)
	pillar(c, 3.4, 0.9) ring(c, 40, 0.7) task.delay(0.12, ring, WHITE, 30, 0.7, 3)
	burst(130, c, 1.4) throw(50, { c, WHITE, c:Lerp(BLACK, 0.2) }, 56, 18)
	during(0.4, function(u) box.place(CFrame.new(0, 2.6 * (1 - u * u), 0), back(math.min(1, u * 1.4))) end)
	set.rise.Rate = 14
end
function BURST.epic(c) -- the lights go, and the sky comes in
	cam.out = true
	set.top.set(nil, 0) colours(c, 0.12, 0.2)
	Ui.oneShot(9120016021, 0.9, 1, 3)
	during(0.75, function(u) local k = u * 0.12 local t = os.clock() box.place(CFrame.new(sin(t * 70) * k, 0, 0) * A(0, 0, sin(t * 60) * k), 0) cam.wantFar = 11.5 end)
	bolt(c, 0.16) colours(c, 1.4) during(0.26)
	colours(c, 0.2) bolt(c, 0.2) colours(c, 1.6) during(0.3)
	bolt(c, 0.34) ring(c, 46, 0.8) ring(WHITE, 34, 0.6, 2.4)
	burst(200, c, 1.7) set.smoke.Color = ColorSequence.new(c:Lerp(BLACK, 0.4)) set.smoke:Emit(26)
	throw(60, { c, rgb(255, 220, 255), rgb(60, 20, 90) }, 60, 22)
	local lid, from = box.lid, box.lid:GetPivot()
	task.spawn(function() -- the lid goes straight past your ear
		local t0 = os.clock()
		while os.clock() - t0 < 0.9 and lid.Parent do local u = (os.clock() - t0) / 0.9 lid:PivotTo(CFrame.new(V(5 * u, 4 * u - u * u * 2, 17 * u)) * from * A(u * 9, u * 3, u * 6)) task.wait() end
		if lid.Parent then lid:Destroy() end
	end)
	box.place = function() end
	box.body:Destroy()
	cam.wantFar, cam.out = 14.5, nil
	during(0.75)
	set.top.set(nil, 0.7)
	set.rise.Color, set.rise.Rate = ColorSequence.new(c), 34
end
function BURST.legendary(c) -- a drum roll. Then everything's gold
	set.top.set(nil, 0.25)
	local n = 0
	cam.bulb, cam.chase = c, 24
	during(2.1, function(u, dt)
		n -= dt
		if n <= 0 then n = 0.085 - u * 0.045 Ui.oneShot(S.tap, 0.24 + u * 0.4, 0.55 + u * 0.4, 0.12) end
		local t = os.clock()
		set.left.aim(V(sin(t * 5) * 8, 2, cos(t * 3) * 6)) set.right.aim(V(-sin(t * 5) * 8, 2, -cos(t * 3) * 6))
		cam.wantTurn = u * 0.9 cam.wantFar = 14 - u * 4.4
		local k = 0.03 + u * 0.13
		box.spin += 0.3
		box.place(CFrame.new(sin(t * 64) * k, smooth(u) * 3.2, 0) * A(sin(t * 47) * k, u * u * 5, sin(t * 53) * k), 0.04 + 0.05 * math.abs(sin(t * 38)))
		set.glow.Brightness = 1.4 + u * 4
	end)
	box.gone()
	set.left.aim(V(0, 1, 0)) set.right.aim(V(0, 1, 0))
	pop(1, 0.9, rgb(255, 240, 196)) Ui.shake(1.3, 1)
	Ui.oneShot(1839982934, 0.8) Ui.oneShot(S.gong, 0.6, 1.2, 4) Ui.oneShot(S.stinger, 0.4, 1.5, 1.5)
	set.top.set(rgb(255, 224, 150), 0.9) colours(c, 0.6)
	pillar(c, 6, 1.6) for i = 0, 2 do task.delay(i * 0.14, ring, i % 2 == 0 and c or WHITE, 50 - i * 8, 0.9, i * 1.6) end
	burst(300, c, 1.9) throw(130, { c, rgb(255, 240, 190), rgb(255, 214, 90), WHITE }, 70, 24, V(0, 4, 0))
	for i, d in set.drapes do Ui.tween(d, 0.9, { Color = i % 2 == 0 and rgb(146, 96, 24) or rgb(108, 66, 14) }) end
	cam.wantTurn, cam.wantFar = 0, 15
	for i = 1, 5 do task.delay(0.5 + i * 0.42, function() if busy and set.rise.Rate > 0 then firework(i % 2 == 0 and c or rgb(255, 120, 60)) end end) end
	set.rise.Color, set.rise.Rate = ColorSequence.new(c), 60
	say("LEGENDARY", c, 1.1)
	during(1.35)
end
local LETTERS = { { "H", rgb(226, 44, 52) }, { "O", rgb(255, 150, 40) }, { "U", rgb(250, 210, 60) }, { "S", rgb(70, 190, 100) }, { "E", rgb(80, 130, 250) } }
function BURST.house(c) -- once in a blue moon
	-- the lights go out, one after another. That's it, then. Nothing in it
	hint.TextTransparency = 1
	Ui.oneShot(S.switch, 0.8, 0.7, 0.5)
	cam.out = true
	set.top.set(nil, 0) colours(rgb(150, 20, 30), 0, 0.5)
	set.washLight.Brightness = 0
	local tune = make("AudioPlayer", { Asset = Config.asset(S.musicbox), Volume = 0, PlaybackSpeed = 0.72 }, set.folder)
	Ui.wire(tune, Ui.bus.effects) tune:Play() Ui.tween(tune, 1.5, { Volume = 0.6 })
	cam.wantFar, cam.snap = 9.4, 0.9
	during(1.7)
	-- it opens by itself. Only a crack
	box.tint(rgb(16, 2, 4))
	Ui.oneShot(S.creak, 0.8, 0.6, 3)
	colours(rgb(190, 20, 34), 0.3, 0.8)
	local eyes = {}
	for i, x in { -0.3, 0.3 } do eyes[i] = part({ Shape = Enum.PartType.Ball, Size = Vector3.one * 0.26, Color = rgb(255, 255, 255), Material = M.Neon, CFrame = T * CFrame.new(x, box.tall * 0.62, 0.9), Transparency = 1 }) end
	local bones = {}
	for i = 1, 4 do
		for n = 1, 2 do
			local b = shapes.pill:Clone()
			b.UsePartColor, b.Color, b.Material, b.Anchored, b.CanCollide, b.CanQuery = true, rgb(206, 188, 160), M.SmoothPlastic, true, false, false
			b.Size, b.Parent = V(0.2, 1, 0.2), set.folder
			table.insert(bones, { b, i, n })
		end
	end
	local function fingers(u) for _, q in bones do local x, y, tap = (q[2] - 2.5) * 0.36 + 0.7, box.tall * 0.72, math.max(0, sin(os.clock() * 9 + q[2])) * 0.12 * u q[1].Transparency = u <= 0 and 1 or 0 q[1].CFrame = T * CFrame.new(x, y - 1.3 * (1 - u) + (q[3] == 1 and 0.1 or -0.2 + tap), q[3] == 1 and 1.05 or 1.5) * A(q[3] == 1 and 1.1 or 0.2, 0, 0) end end
	during(1.9, function(u)
		box.place(CFrame.new(0, 0, 0), smooth(u * 1.6) * 0.16)
		for _, e in eyes do e.Transparency = u > 0.4 and 0 or 1 e.Size = V(0.26, (u > 0.66 and u < 0.72) and 0.03 or 0.26, 0.26) end
		fingers(smooth((u - 0.45) / 0.4))
	end)
	Ui.oneShot(S.heartbeat, 1.1, 0.9, 2)
	during(0.7, function() fingers(1) end)
	-- BANG. Five balls
	for _, e in eyes do e:Destroy() end for _, q in bones do q[1]:Destroy() end
	Ui.tween(tune, 0.1, { Volume = 0 })
	Ui.oneShot(S.stinger, 1) pop(0.9, 0.5, c) Ui.shake(1.3, 0.8)
	cam.snap, cam.wantFar, cam.aim = 5, 19, 4.6
	flip(0.2, 1)
	local balls = {}
	for i, l in LETTERS do
		local ball = part({ Shape = Enum.PartType.Ball, Size = Vector3.one * 2.5, Color = rgb(246, 238, 216), CFrame = T * CFrame.new(0, 2, 0) })
		local band = part({ Shape = Enum.PartType.Cylinder, Size = V(0.12, 2, 2), Color = l[2] })
		local face = part({ Shape = Enum.PartType.Cylinder, Size = V(0.13, 1.56, 1.56), Color = rgb(250, 246, 232) })
		local plate = part({ Size = V(1.4, 1.4, 0.04), Transparency = 1 })
		local sg = make("SurfaceGui", { Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(120, 120), LightInfluence = 0, Brightness = 1.4 }, plate)
		make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = l[1], TextSize = 100, FontFace = Ui.TITLE, TextColor3 = l[2]:Lerp(BLACK, 0.45) }, sg)
		balls[i] = { ball, band, face, plate, home = V((i - 3) * 3.3, 7.4 - math.abs(i - 3) * 0.5, 1) }
	end
	local function put(b, cf) b[1].CFrame = T * cf b[2].CFrame = T * cf * CFrame.new(0, 0, 1.16) * A(0, rad(90), 0) b[3].CFrame = T * cf * CFrame.new(0, 0, 1.18) * A(0, rad(90), 0) b[4].CFrame = T * cf * CFrame.new(0, 0, 1.28) end
	for i, b in balls do
		during(0.3, function(u) for n, o in balls do if n < i then put(o, CFrame.new(o.home + V(0, sin(os.clock() * 3 + n) * 0.12, 0))) elseif n == i then put(o, CFrame.new(V(0, 2, 0):Lerp(o.home, smooth(u)) + V(0, sin(u * pi) * 2.4, 0)) * A(-(1 - u) * 7, 0, 0)) end end end)
		Ui.oneShot(S.gong, 0.75, 0.75 + i * 0.13, 2.5) Ui.shake(0.4 + i * 0.1, 0.3) pop(0.3, 0.25, LETTERS[i][2])
		set.left.set(LETTERS[i][2], 1.3) set.right.set(LETTERS[i][2], 1.3)
		during(0.14)
	end
	during(0.5, function() for n, o in balls do put(o, CFrame.new(o.home + V(0, sin(os.clock() * 3 + n) * 0.12, 0)) * A(0, 0, sin(os.clock() * 40 + n) * 0.05)) end end)
	-- HOUSE!
	cam.out, cam.bulb, cam.chase = nil, c, 30
	say("HOUSE!", c, 1.9)
	pop(1, 1) Ui.shake(1.3, 1.3)
	Ui.oneShot(1839982934, 0.95) for i = 0, 3 do task.delay(i * 0.5, Ui.oneShot, S.bell, 0.9, 1 + i * 0.12, 2) end
	for i, b in balls do for _, p in b do if typeof(p) == "Instance" then p:Destroy() end end burst(60, LETTERS[i][2], 1.8) end
	box.gone()
	set.top.set(rgb(255, 230, 190), 0.9) pillar(c, 9, 2.4)
	throw(170, { c, Ui.GOLD, WHITE, rgb(80, 130, 250), rgb(70, 190, 100) }, 78, 30, V(0, 5, 0))
	for i, d in set.drapes do Ui.tween(d, 0.6, { Color = i % 2 == 0 and rgb(170, 26, 48) or rgb(170, 116, 36) }) end
	cam.rainbow, cam.aim, cam.wantFar = true, 3, 15
	for i = 0, 11 do task.delay(i * 0.33, function() if busy and set.rise.Rate > 0 then firework(LETTERS[i % 5 + 1][2]) ring(LETTERS[i % 5 + 1][2], 44, 0.8, 0.2 + i % 3) end end) end
	set.rise.Color, set.rise.Rate = ColorSequence.new(c, Ui.GOLD), 90
	during(1.9)
	tune:Destroy()
end

---------------------------------------------------------------- FROM THE TOP
local bloom, before
local function curtainUp()
	theatre()
	set.folder.Parent = workspace
	busy, Stall.busy = true, true
	Ui.freeMouse("reel", true)
	before = { gui = Ui.gui.Enabled, type = workspace.CurrentCamera.CameraType, fov = workspace.CurrentCamera.FieldOfView }
	Ui.gui.Enabled, gui.Enabled = false, true
	fit.Scale = Ui.scale.Scale
	state.mood, state.moodArea, state.reel = "bench", "house", true
	if Ui.setMood then Ui.setMood(true) end
	bloom = make("BloomEffect", { Name = "GrandmaReelBloom", Intensity = 0.5, Size = 26, Threshold = 1.3 }, Lighting)
	RunService:BindToRenderStep("GrandmaReel", Enum.RenderPriority.Camera.Value + 6, step)
end
function Reel.close()
	if not busy then return end
	busy = false
	RunService:UnbindFromRenderStep("GrandmaReel")
	Stall.busy = false
	Ui.freeMouse("reel", false)
	if box then box.gone() box = nil end
	for _, q in loose do q.p:Destroy() end
	loose = {}
	if set then set.folder:Destroy() set = nil end
	if bloom then bloom:Destroy() bloom = nil end
	prizeStage.clear()
	gui.Enabled, Ui.gui.Enabled = false, true
	state.reel = nil
	if not state.cine then
		state.mood, state.moodArea = nil, nil
		local camera, hum = workspace.CurrentCamera, me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
		if hum then camera.CameraSubject = hum end
	end
	if Ui.setMood then Ui.setMood(true) end
	Stall.draw()
end
local function reset(id)
	cam = { turn = -0.5, wantTurn = 0, far = 20, wantFar = 15, high = 4.9, aim = 3, fov = 48, chase = 5 }
	quick = 1
	if box then box.gone() end
	box = bring(id)
	for i, d in set.drapes do d.Color = i % 2 == 0 and rgb(132, 16, 26) or rgb(104, 10, 20) end
	set.rise.Rate = 0
	set.smoke.Color = ColorSequence.new(rgb(196, 180, 166))
	set.top.set(rgb(255, 236, 206), 1)
	set.left.set(WHITE, 0.25) set.right.set(WHITE, 0.25)
	set.glow.Brightness, set.washLight.Color, set.washLight.Brightness = 0, rgb(255, 150, 120), 0.7
	prize.Visible, words.Visible, shade.Visible = false, false, false
	for _, h in halo do h.Visible = false end
	box.place(CFrame.new(0, 26, 0), 0)
end
over.Activated:Connect(function() quick = 4 end) -- can't wait? click

local function once(case)
	local p = Ui.profile
	local free = Stall.isFree(case)
	local answer, heard = nil, false
	task.spawn(function()
		local ok, r = pcall(function() return openRemote:InvokeServer(case.id) end)
		answer, heard = ok and r or nil, true
	end)
	if case.crate then p.crates[case.crate] -= 1 elseif free then p.freeTin = C.day() else p.buttons -= case.price end

	-- 1. down it comes
	reset(case.id)
	Ui.tween(dark, 0.35, { BackgroundTransparency = 1 })
	hint.TextTransparency = 1
	Ui.oneShot(S.ratchet, 0.4, 1.2, 0.6)
	during(0.5, function(u) box.place(CFrame.new(0, 26 * (1 - u * u), 0) * A(0, (1 - u) * 2, 0), 0) end)
	Ui.oneShot(S.door, 0.9, 0.7, 1) Ui.oneShot(S.boards, 0.6, 0.8, 1) Ui.shake(0.7, 0.4)
	set.smoke:Emit(16) ring(rgb(255, 236, 206), 16, 0.5)
	during(0.35, function(u) box.place(CFrame.new(0, math.abs(sin(u * pi * 2)) * 0.5 * (1 - u), 0) * A(0, 0, sin(u * 18) * 0.05 * (1 - u)), 0) end)
	Ui.tween(hint, 0.5, { TextTransparency = 0.45 })
	local waited = 0
	while not heard and busy do during(0.2, function(_, dt) waited += dt local k = 0.02 + math.min(waited, 3) * 0.02 local t = os.clock() box.place(CFrame.new(sin(t * 61) * k, 0, 0) * A(0, sin(t * 31) * k, sin(t * 51) * k), 0) end) end
	if not busy then return nil end
	if not answer then
		Reel.close()
		Ui.toast("It's stuck", "Try again in a moment.")
		return nil
	end
	local item = C.item(answer.item)
	local r = C.rarity(item)

	-- 2. better... better... BETTER...
	local lowest = 1
	for i, q in RAR do if case.odds[q.key] then lowest = i break end end
	local top = math.min(r.order, 5) -- (it never gives away a FULL HOUSE)
	for i = lowest, top do
		jump(i, RAR[i].colour, i == top and 0.62 or 0.5 - i * 0.025)
		if not busy then return nil end
	end
	if r.order >= 3 then local k = quick quick = math.min(k, 2) during(0.16 + r.order * 0.04) quick = k end -- (wait for it)

	-- 3. and it goes off
	if r.order >= 5 then quick = 1 end
	BURST[r.key](r.colour)
	if not busy then return nil end
	if r.order < 5 then colours(r.colour, 0.5 + r.order * 0.16) end

	-- 4. what is it?
	quick = 1
	Ui.tween(hint, 0.2, { TextTransparency = 1 })
	if r.order < 4 then -- the case sinks into the floor. It's done its bit
		local b, open = box, box.open
		task.spawn(function() local t0 = os.clock() while os.clock() - t0 < 0.6 and b == box and b.m.Parent do local u = (os.clock() - t0) / 0.6 b.place(CFrame.new(0, -5 * u * u, 0), open) task.wait() end end)
	end
	for _, h in halo do h.Visible, h.BackgroundColor3 = true, r.colour end
	prize.Visible = true
	prize.LightColor = WHITE:Lerp(r.colour, 0.16)
	prizeStage.item(item, { tone = me:GetAttribute("Tone"), hair = me:GetAttribute("Hair"), hairColour = me:GetAttribute("HairColour") })
	if item.slot == "skin" then prizeStage.play(r.order >= 5 and "dance" or "cheer", true) end
	prizeGrow.Scale = 0.12
	prize.Position = UDim2.fromOffset(650, 470)
	Ui.tween(prizeGrow, 0.5, { Scale = 1 }, Enum.EasingStyle.Back)
	Ui.tween(prize, 0.45, { Position = UDim2.fromOffset(650, 296) }, Enum.EasingStyle.Quad)
	local yaw, t0, spin = prizeStage.yaw, os.clock(), r.order >= 3 and 900 or 420
	local function look(dt)
		local t = os.clock() - t0
		prizeStage.step(dt)
		spin *= math.exp(-dt * 2.6) -- it comes out spinning
		if not prizeStage.trail then prizeStage.orbit(yaw + sin(t * 0.9) * 30 * math.min(1, t) + spin * 0.4) end
		for i, h in halo do local z = 150 + i * 90 + sin(t * 2 + i) * 12 h.Size = UDim2.fromOffset(z, z) end
		if cam.rainbow then local c = Color3.fromHSV(t * 0.25 % 1, 0.7, 1) set.left.set(c) set.right.set(c) set.washLight.Color = c for _, h in halo do h.BackgroundColor3 = c end end
		cam.wantTurn = sin(t * 0.35) * 0.16
	end
	Ui.oneShot(r.order >= 4 and 9041915227 or S.bell, r.order >= 4 and 0.6 or 0.45, r.order >= 4 and 1 or 0.9 + r.order * 0.12)
	during(0.42, function(_, dt) look(dt) end)
	-- its name
	words.Visible, shade.Visible = true, true
	chip.Text, chip.BackgroundColor3 = r.name, r.colour
	called.Text, called.TextColor3 = item.name, r.colour:Lerp(WHITE, 0.45)
	calledGrow.Scale = 1.5
	Ui.tween(calledGrow, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)
	new.Visible = not answer.again
	if new.Visible then newGrow.Scale = 0 task.delay(0.35, function() Ui.tween(newGrow, 0.3, { Scale = 1 }, Enum.EasingStyle.Back) Ui.oneShot(S.tap, 0.6, 1.4, 0.3) end) end
	note.Text = answer.again and "You've already got this one, so here's " .. Ui.commas(answer.back) .. " Buttons back." or item.note
	note.TextColor3 = answer.again and Ui.GOLD or Ui.BONE
	if answer.again then p.buttons += answer.back else p.owned[item.id] = true end
	B.wear.Visible, B.wear.Text = not answer.again, item.slot == "torch" and "USE IT" or item.slot == "emote" and "TRY IT" or "PUT IT ON"
	local can = Stall.canOpen(case)
	local plain = case.crate or Stall.isFree(case)
	B.more.BackgroundColor3 = can and Ui.BLOOD or rgb(66, 50, 50)
	moreWord.Visible, moreMoney.frame.Visible = not plain, not plain
	B.more.Text = plain and (can and "ANOTHER  (" .. Stall.have(case) .. " left)" or "NONE LEFT") or ""
	if not plain then moreMoney.set(case.price) end
	picked = nil
	while not picked and busy do look(RunService.RenderStepped:Wait()) end
	set.rise.Rate = 0
	return picked, item
end
function Reel.run(case)
	if busy then return end
	dark.BackgroundTransparency = 0
	curtainUp()
	task.spawn(function()
		while busy do
			local did, item = once(case)
			if did == "wear" and item.slot ~= "emote" then action:FireServer("wear", item.id) elseif did == "wear" and Ui.emote then Reel.close() if Stall.window then Stall.window.hide(true) end Ui.emote(item.id) end
			if did ~= "more" or not busy or not Stall.canOpen(case) then break end
			dark.BackgroundTransparency = 1
			Ui.tween(dark, 0.14, { BackgroundTransparency = 0 })
			task.wait(0.16)
		end
		if busy then Reel.close() end
	end)
end
function Reel.setup(stall)
	Stall = stall
	me:GetAttributeChangedSignal("InMatch"):Connect(function() if busy then picked = "done" Reel.close() end end) -- the bus is off!
end
return Reel
