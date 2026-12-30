-- FRIGHTS, on your screen: what happens when you see her. When and where is decided by the server (GrandmaScares).
-- The dolls that turn to look at you, and the hand that comes round the wardrobe door, are just for you.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local remote = RS:WaitForChild("GrandmaFright")
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, tween, state = Ui.make, Ui.tween, Ui.state
local V, A, S = Vector3.new, CFrame.Angles, Config.Sounds
local function cam() return workspace.CurrentCamera end
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local function wobble(t, n) return math.noise(t * 26, n) end
local function every(secs, f) -- f(t) each frame for that long
	local t0 = os.clock()
	while os.clock() - t0 < secs do f(os.clock() - t0) RunService.PreRender:Wait() end
end

local red = make("Frame", { Name = "FrightRed", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(110, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 14 }, Ui.gui)
local black = make("Frame", { Name = "FrightBlack", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 29 }, Ui.gui)
local function scream(power) for _, j in Config.Jump do Ui.oneShot(j[1], j[2] * power, j[3] or 1) end end
Ui.scream = scream
local lamp = make("Part", { Name = "FrightLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1 })
local bulb = make("PointLight", { Range = 8, Brightness = 1.3, Color = Color3.fromRGB(255, 214, 180), Shadows = false }, lamp)

---------------------------------------------------------------- SHE COMES RIGHT UP TO YOUR FACE
local busy = false
local function lunge(model, wait_)
	if busy then return end
	busy = true
	task.wait(wait_ or 0)
	local root, head = model:FindFirstChild("HumanoidRootPart"), model:FindFirstChild("Head")
	if not root or not head or (head.Position - cam().CFrame.Position).Magnitude > 40 or state.cine or state.talking or state.tasking or me:GetAttribute("Hiding") then busy = false return end
	remote:FireServer("seen")
	model:SetAttribute("Face", "scream") -- (GrandmaFaces)
	scream(1)
	Ui.shake(1.15, 1)
	if Ui.settings.flashes ~= false then red.BackgroundTransparency = 0.45 tween(red, 0.9, { BackgroundTransparency = 1 }) end
	lamp.Parent = cam()
	local from, hang = root.CFrame, root.CFrame:ToObjectSpace(head.CFrame)
	local far = head.Size.Y * 1.05 + 0.5
	every(0.66, function(t)
		if not root.Parent then return end
		local k = math.clamp(t / 0.24, 0, 1)
		k = k * k * k
		local c = cam().CFrame
		local close = c * CFrame.new(wobble(t, 1) * 0.12, 0.1 + wobble(t, 2) * 0.1, -far + math.max(0, t - 0.4) * 1.1) * A(0, math.pi, wobble(t, 3) * 0.25)
		root.CFrame = from:Lerp(close * hang:Inverse(), k)
		lamp.CFrame = c * CFrame.new(0.4, 0.6, 0)
	end)
	black.BackgroundTransparency = 0
	for _, d in model:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1 end end
	lamp.Parent = nil
	task.wait(0.12)
	tween(black, 0.5, { BackgroundTransparency = 1 })
	Ui.oneShot(S.heartbeat, 1.2, 1.1, 4)
	task.delay(1.6, function() model:SetAttribute("Face", nil) for _, d in model:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 0 end end end) -- (she's back under the ground by now)
	busy = false
end

local on = {}
local shapes = RS:WaitForChild("GrandmaShapes")
-- (furniture that jumps about must never shove anybody)
local function soft(model)
	local was = {}
	for _, d in model:GetDescendants() do if d:IsA("BasePart") and d.CanCollide then was[d] = true d.CanCollide = false end end
	return function() for d in was do if d.Parent then d.CanCollide = true end end end
end
function on.boo(model, after) if model then lunge(model, after) end end
-- she's standing behind you, and nothing happens until you turn round. soft = she's allowed to be there (the story), so she only gives you a start
function on.behind(model, words, soft)
	if not model then return end
	if words then task.delay(0.8, function() if Ui.speak then Ui.speak("Grandma?", words) end end) end
	local t0 = os.clock()
	while os.clock() - t0 < 10 do
		task.wait()
		local head = model:FindFirstChild("Head")
		local c = cam().CFrame
		local d = head and head.Position - c.Position
		if d and d.Magnitude < 26 and c.LookVector:Dot(d.Unit) > 0.66 and not Place.wallBetween(c.Position, head.Position, 0.5) then
			if soft then Ui.oneShot(Config.Stingers[2], 0.9) Ui.shake(0.7, 0.7) else lunge(model, 0.1) end
			return
		end
	end
end
-- SHE'S ONLY LOOKING. Fingers round the edge of the wall, then half a face. Look back at her, and she slides away
local function fingersOn(edge, out, dir, low)
	local m, parts = make("Model", { Name = "PeekHand" }, cam()), {}
	for i = 1, 4 do
		local f = {}
		for j = 1, 3 do
			local p = shapes[j == 3 and "drop" or "pill"]:Clone()
			p.UsePartColor, p.Color, p.Material = true, j == 3 and Color3.fromRGB(150, 122, 96) or Color3.fromRGB(196, 164, 150):Lerp(Color3.fromRGB(120, 84, 80), j == 2 and 0.18 or 0), Enum.Material.SmoothPlastic
			p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = true, false, false, false, false, m
			f[j] = p
		end
		f.long = ({ 0.9, 1.05, 1, 0.8 })[i]
		parts[i] = f
	end
	local up = V(0, 1, 0)
	local function bone(p, a, b, thick)
		local d = b - a
		if d.Magnitude < 0.02 then p.Transparency = 1 return end
		p.Transparency, p.Size = 0, V(thick, d.Magnitude + thick * 0.7, thick)
		p.CFrame = CFrame.fromMatrix((a + b) / 2, d.Unit:Cross(math.abs(d.Unit.Y) > 0.9 and V(1, 0, 0) or up).Unit, d.Unit)
	end
	return function(t, k) -- t = how long they've been there, k = 0 all gone, 1 all there
		if not t then m:Destroy() return end
		for i, f in parts do
			local come = smooth((t - i * 0.11) / 0.4) * k
			local h = edge + up * (low - (i - 2.5) * 0.23)
			local tap = t > 3 and math.max(0, math.sin(t * 7 - i * 0.7)) * 0.05 or 0
			local a, b = h + dir * 0.45 + out * 0.07, h - dir * (0.08 + tap) + out * 0.06
			local c = b - out * (0.52 * f.long * come + 0.02) - up * 0.05 * i * come - dir * tap
			bone(f[1], a, a:Lerp(b, come), 0.16)
			bone(f[2], b, c, come > 0.6 and 0.145 or 0.01)
			f[3].Transparency = come > 0.75 and 0 or 1
			f[3].Size = V(0.1, 0.26, 0.05)
			f[3].CFrame = CFrame.fromMatrix(c - dir * 0.05 - out * 0.06, up, -out)
		end
	end
end
Ui.peeks = {}
function on.gone(model) local p = model and Ui.peeks[model] if p then p.gone = p.gone or os.clock() end end
function on.peek(model, edge, out, side, id, dir)
	if not model or Ui.peeks[model] then return end
	local mine, head = id == me.UserId, model:FindFirstChild("Head")
	if not head then return end
	local floor = model:FindFirstChild("HumanoidRootPart") and model.HumanoidRootPart.Position.Y - 3.4 or edge.Y - 5.4
	edge = V(edge.X, floor, edge.Z)
	local p = { k = 0, side = side, tilt = 0 }
	Ui.peeks[model] = p
	model:SetAttribute("Face", "tight")
	local stick = {}
	for _, n in { "Stick", "StickHandle" } do local s = model:FindFirstChild(n) if s then stick[s] = true s.LocalTransparencyModifier = 1 end end
	local high, low = fingersOn(edge, out, dir, 5.05), fingersOn(edge, out, dir, 2.7)
	local t0, stare, near = os.clock(), 0, (edge - cam().CFrame.Position).Magnitude
	if mine then Ui.oneShot(S.floorCreak, math.clamp(0.5 - near / 90, 0.12, 0.4), 0.85, 1.2) end
	while model.Parent and Ui.peeks[model] == p do
		local dt = RunService.PreRender:Wait()
		local t, c = os.clock() - t0, cam().CFrame
		local d = head.Position - c.Position
		if t > 1.2 and c.LookVector:Dot(d.Unit) > 0.955 and not Place.wallBetween(c.Position, head.Position, 0.6) then stare += dt end
		if stare > 0.35 and not p.told and mine then p.told = true Ui.oneShot(S.heartbeat, 0.8, 1, 3) Ui.oneShot(S.breath, 0.35, 0.8, 2) end
		if not p.gone and (stare > 1.25 or t > 1.6 and d.Magnitude < 7.5 or t > 11 or state.cine or me:GetAttribute("Hiding")) then
			p.gone = os.clock()
			if mine then
				remote:FireServer("seen")
				if stare > 0.35 then task.delay(0.35, Ui.oneShot, S.floorCreak, 0.3, 1.15, 0.9) end
			end
		end
		local leave = p.gone and smooth((os.clock() - p.gone) / 0.55) or 0
		p.k = smooth((t - 0.75) / 1.7) * (1 - leave)
		p.tilt = 0.4 * smooth((t - 3) / 3.5)
		high(t, 1 - smooth(leave * 1.6 - 0.6))
		low(t - 0.35, 1 - smooth(leave * 1.6 - 0.6))
		if t > 14 or p.gone and os.clock() - p.gone > 0.75 then break end
	end
	high() low()
	for s in stick do s.LocalTransparencyModifier = 0 end
	Ui.peeks[model] = nil
	model:SetAttribute("Face", nil)
end
-- up from behind the table, as far as her glasses. And down again
function on.over(model, high, id)
	local head = model and model:FindFirstChild("Head")
	if not head or Ui.peeks[model] then return end
	local mine = id == me.UserId
	local up = math.max(0, 5.95 - (high + 0.35)) -- how far she's crouched when it's just her eyes
	local p = { k = 0, side = 1, tilt = 0, sink = up + 2 }
	Ui.peeks[model] = p
	model:SetAttribute("Face", "tight")
	local t0, stare = os.clock(), 0
	while model.Parent and Ui.peeks[model] == p do
		local dt = RunService.PreRender:Wait()
		local t, c = os.clock() - t0, cam().CFrame
		local d = head.Position - c.Position
		if t > 2 and c.LookVector:Dot(d.Unit) > 0.955 and not Place.wallBetween(c.Position, head.Position, 0.6) then stare += dt end
		if stare > 0.35 and not p.told and mine then p.told = true Ui.oneShot(S.heartbeat, 0.8, 1, 3) Ui.oneShot(S.breath, 0.35, 0.8, 2) end
		if not p.gone and (stare > 1.3 or t > 2.2 and d.Magnitude < 7 or t > 11 or state.cine or me:GetAttribute("Hiding")) then p.gone = os.clock() if mine then remote:FireServer("seen") end end
		local leave = p.gone and smooth((os.clock() - p.gone) / 0.6) or 0
		p.sink = up + 2 * (1 - smooth((t - 0.5) / 2.4)) + 2.2 * leave
		if t > 14 or p.gone and os.clock() - p.gone > 0.8 then break end
	end
	Ui.peeks[model] = nil
	model:SetAttribute("Face", nil)
end
-- she's just standing there, a long way off
function on.still(model)
	local head = model and model:FindFirstChild("Head")
	if not head then return end
	model:SetAttribute("Face", "slack")
	local t0, stare = os.clock(), 0
	while head.Parent and os.clock() - t0 < 11.5 do
		local dt = RunService.PreRender:Wait()
		local c = cam().CFrame
		local d = head.Position - c.Position
		if d.Magnitude < 90 and c.LookVector:Dot(d.Unit) > 0.96 and not Place.wallBetween(c.Position, head.Position, 0.6) then
			if stare == 0 then Ui.oneShot(S.heartbeat, 1, 0.9, 4) end
			stare += dt
		end
		if stare > 1.5 or stare > 0 and d.Magnitude < 15 then
			model:SetAttribute("Face", "wrong")
			task.wait(0.3)
			remote:FireServer("seen")
			on.blink()
			for _, p in model:GetDescendants() do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = 1 end end
			task.wait(1.6)
			for _, p in model:GetDescendants() do if p:IsA("BasePart") or p:IsA("Decal") then p.LocalTransparencyModifier = 0 end end
			break
		end
	end
	model:SetAttribute("Face", nil)
end
function on.glimpse() -- something went past
	Ui.oneShot(1843035239, 0.55)
	task.delay(0.35, Ui.oneShot, S.heartbeat, 1, 1.05, 4)
	Ui.shake(0.12, 0.5)
end
function on.blink() -- the lights go for a moment. Long enough
	black.BackgroundTransparency = 0
	Ui.oneShot(S.zap, 0.25, 0.8)
	task.wait(0.22)
	tween(black, 0.3, { BackgroundTransparency = 1 })
end
function on.hum() if Ui.speak then Ui.speak("Grandma?", "Hmm hm-hm... hmmm... hm...") end end
function on.window(at, model)
	local c = cam().CFrame
	local head = model and model:FindFirstChild("Head")
	if head and not lamp.Parent then -- the lightning's on her face
		lamp.CFrame = CFrame.new(head.Position:Lerp(at, 0.75) + V(0, 0.4, 0))
		bulb.Color, bulb.Range, lamp.Parent = Color3.fromRGB(200, 216, 255), 6, cam()
		task.spawn(function()
			every(1.6, function(t) bulb.Brightness = (Ui.settings.flashes == false or math.noise(t * 14, 3) > -0.25) and 2.6 * (1 - t / 1.6) or 0.2 end)
			lamp.Parent = nil
			bulb.Color, bulb.Range, bulb.Brightness = Color3.fromRGB(255, 214, 180), 8, 1.3
		end)
	end
	if typeof(at) == "Vector3" and c.LookVector:Dot((at - c.Position).Unit) > 0.5 then Ui.oneShot(S.stab, 0.8) Ui.shake(0.4, 0.5) end
end

---------------------------------------------------------------- THE FURNITURE
local away = {} -- [model] = where it belongs
local function home(model) away[model] = away[model] or model:GetPivot() return away[model] end
local function headOf(id) local p = id and Players:GetPlayerByUserId(id) local h = p and p.Character and p.Character:FindFirstChild("Head") return p == me and cam().CFrame.Position or h and h.Position or cam().CFrame.Position end
-- a head and two arms, pushing out through the cloth. Gives back go(k): 0 = still inside the furniture, 1 = all the way out
local function underSheet(model, at, dir)
	local cloth
	for _, d in model:GetDescendants() do if d:IsA("BasePart") and d.Material == Enum.Material.Fabric then cloth = d break end end
	local box, size = model:GetBoundingBox()
	local deep = math.abs(box.RightVector:Dot(dir)) * size.X / 2 + math.abs(box.LookVector:Dot(dir)) * size.Z / 2
	local face = at:ToObjectSpace(CFrame.lookAlong(at.Position + V(0, math.clamp(size.Y - 0.5, 2.5, 3.6), 0) + dir * (deep - 0.6), dir))
	local m, parts = make("Model", { Name = "UnderSheet" }, cam()), {}
	local function put(shape, s, cf, out, dark)
		local p = shapes[shape]:Clone()
		p.Size, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.UsePartColor = s, true, false, false, false, true
		p.Color, p.Material, p.CastShadow = dark and Color3.fromRGB(12, 9, 9) or cloth and cloth.Color or Color3.fromRGB(226, 224, 216), dark and Enum.Material.SmoothPlastic or Enum.Material.Fabric, false
		p.Parent = m
		table.insert(parts, { p, cf, out })
	end
	put("egg", V(2.2, 2.9, 2.2), CFrame.new(0, 0.2, 0), 1.7)
	put("cone", V(3.6, 3.4, 2.8), CFrame.new(0, -1.7, 0.7), 1.2) -- the cloth hanging off it
	for s = -1, 1, 2 do
		put("egg", V(0.62, 0.86, 0.5), CFrame.new(s * 0.47, 0.5, -0.9) * A(0, 0, s * 0.22), 1.7, true)
		put("pill", V(0.85, 2.9, 0.85), CFrame.new(s * 1.6, -0.75, -0.6) * A(-1.42, 0, s * 0.12), 2.5)
		local palm = CFrame.new(s * 1.45, -0.55, -2.2) * A(-0.5, s * 0.15, 0)
		put("egg", V(1, 1.1, 0.5), palm, 2.5)
		for i = -1.5, 1.5 do put("pill", V(0.24, 0.95, 0.24), palm * CFrame.new(i * 0.25, 0.72 - math.abs(i) * 0.08, -0.12) * A(-0.55, 0, i * -0.16), 2.5) end
	end
	put("egg", V(0.86, 1.5, 0.6), CFrame.new(0, -0.62, -0.84), 1.7, true) -- it's screaming
	return function(k)
		if not k then m:Destroy() return end
		local base = model:GetPivot() * face
		for _, p in parts do p[1].CFrame = base * CFrame.new(0, 0, 1.4 - (p[3] + 1.4) * k) * p[2] end
	end, deep
end
-- there's something under the dust sheet
function on.sheet(model, id)
	if not model or away[model] then return end
	local at = home(model)
	local d = (headOf(id) - at.Position) * V(1, 0, 1)
	local dir = d.Magnitude > 0.1 and d.Unit or at.LookVector
	local axis = dir:Cross(V(0, 1, 0))
	Ui.oneShot(S.floorCreak, 0.8)
	every(0.7, function(t) model:PivotTo(at * A(0, wobble(t, 5) * 0.09 * t, wobble(t, 6) * 0.05 * t)) end)
	local solid = soft(model)
	local mine = headOf(id) == cam().CFrame.Position
	if mine then scream(0.85) Ui.shake(1, 0.9) else Ui.oneShot(S.stab, 0.4) end
	local under, deep = underSheet(model, at, dir)
	local reach = math.clamp(d.Magnitude - deep - 5.9, 0, 5) -- (right up to you, not through you)
	if mine and not lamp.Parent then lamp.Parent = cam() end
	every(0.95, function(t)
		local k = 1 - (1 - math.clamp(t / 0.2, 0, 1)) ^ 3
		model:PivotTo(CFrame.fromAxisAngle(axis, -0.16 * k) * at.Rotation + at.Position + dir * reach * k + V(wobble(t, 1) * 0.2, 0.7 * k + wobble(t, 2) * 0.2, wobble(t, 3) * 0.2))
		under(math.clamp((t - 0.05) / 0.22, 0, 1) + (t > 0.27 and wobble(t, 4) * 0.12 or 0))
		if mine then lamp.CFrame = cam().CFrame * CFrame.new(0.5, 0.7, 0) end
	end)
	if mine then lamp.Parent = nil end
	local now = model:GetPivot()
	every(0.34, function(t) model:PivotTo(now:Lerp(at, (t / 0.34) ^ 2)) under(1 - t / 0.34) end)
	under()
	model:PivotTo(at)
	solid()
	Ui.oneShot(S.gavel, 0.8, 0.8)
	away[model] = nil
end
-- a picture slips off one nail, hangs there, and comes down. And she's not in it any more
local empty = {} -- [model] = what was in the picture
function on.picture(model)
	if not model or away[model] then return end
	local at = home(model)
	soft(model)
	local nail = CFrame.new(-1.5, 1.8, 0)
	Ui.oneShot(S.snap, 0.6)
	every(1.5, function(t) model:PivotTo(at * nail * A(0, 0, -(0.62 - 0.62 * math.exp(-t * 2.4) * math.cos(t * 8))) * nail:Inverse()) end)
	local from = model:GetPivot()
	local ray = RaycastParams.new()
	ray.FilterDescendantsInstances = { model }
	local hit = workspace:Raycast(at.Position + at.LookVector * 1.2, V(0, -20, 0), ray)
	local drop = hit and math.max(0, at.Position.Y - hit.Position.Y - 1.7) or 4
	local secs = math.sqrt(drop * 2 / 60)
	local rest = CFrame.new(0, -drop, 0) * at * A(0.24, 0, 0.12) + at.LookVector * 0.7
	every(secs, function(t) local k = (t / secs) ^ 2 model:PivotTo(from:Lerp(rest, k)) end)
	model:PivotTo(rest)
	Ui.oneShot(S.smash, 1)
	Ui.oneShot(S.stab, 0.5, 0.9)
	Ui.shake(0.55, 0.5)
	local gui = model:FindFirstChild("Portrait", true)
	if not gui then return end
	empty[model] = {}
	for i, o in gui:GetChildren() do if i > 1 and o:IsA("GuiObject") and o.Visible then o.Visible = false table.insert(empty[model], o) end end
	task.wait(1.8)
	if Ui.speak and (rest.Position - cam().CFrame.Position).Magnitude < 22 then Ui.speak("Grandma?", "Behind you, pet.") end
end
function on.horse(model) -- who's on it?
	if not model or away[model] then return end
	local at, last = home(model), 0
	local solid = soft(model)
	task.delay(9.3, solid)
	task.delay(3.2, Ui.oneShot, S.squeal, 0.3, 1.5, 1.2)
	every(9, function(t)
		local amount = smooth(t / 1.5) * smooth((9 - t) / 3)
		model:PivotTo(at * A(math.sin(t * 4.2) * 0.17 * amount, 0, 0))
		if t - last > 0.75 then last = t Ui.oneShot(S.chair, 0.5 * amount, 1.1, 0.7) end
	end)
	model:PivotTo(at)
	away[model] = nil
end
function on.telly(model) -- it isn't plugged in
	local screen = model and model:FindFirstChild("Screen")
	if not screen or screen:FindFirstChild("Snow") then return end
	local gui = make("SurfaceGui", { Name = "Snow", Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, Brightness = 1.6 }, screen)
	local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(30, 34, 40), BorderSizePixel = 0 }, gui)
	local snow = {}
	for i = 0, 13 do for j = 0, 11 do table.insert(snow, make("Frame", { Position = UDim2.fromScale(i / 14, j / 12), Size = UDim2.fromScale(1 / 14, 1 / 12), BorderSizePixel = 0 }, back)) end end
	local face = make("CanvasGroup", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 3 }, back)
	for _, x in { 0.32, 0.68 } do Ui.corner(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.36), Size = UDim2.fromScale(0.16, 0.26), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, face), UDim.new(1, 0)) end
	local grin = Ui.corner and make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.74), Size = UDim2.fromScale(0.72, 0.2), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, face)
	Ui.corner(grin, UDim.new(0.5, 0))
	for i = 0, 7 do make("Frame", { Position = UDim2.fromScale(0.06 + i * 0.112, 0.14), Size = UDim2.fromScale(0.094, 0.72), BackgroundColor3 = Color3.fromRGB(220, 220, 210), BorderSizePixel = 0 }, grin) end
	local light = make("PointLight", { Range = 13, Color = Color3.fromRGB(150, 180, 255), Brightness = 2 }, screen)
	local near = (screen.Position - cam().CFrame.Position).Magnitude
	local loud = math.clamp(1 - near / 45, 0.1, 1)
	Ui.oneShot(S.static, 0.8 * loud, 1, 6)
	local nextSnow, shown = 0, false
	every(6, function(t)
		if t > nextSnow then
			nextSnow = t + 0.06
			for _, s in snow do local g = math.random(20, t > 3.6 and 120 or 190) s.BackgroundColor3 = Color3.fromRGB(g, g, g + 8) end
			light.Brightness = 1.2 + math.random() * 1.6
		end
		if t > 3.4 and not shown then shown = true tween(face, 0.12, { GroupTransparency = 0 }) Ui.oneShot(S.stab, 0.9 * loud) if near < 24 then Ui.shake(0.5, 0.6) end end
		if shown then face.Position = UDim2.fromOffset(wobble(t, 8) * 5, wobble(t, 9) * 5) end
	end)
	gui:Destroy()
	light:Destroy()
end

---------------------------------------------------------------- VERSION 7: BREATHING, THE LAMPS, HANDS ON THE GLASS, SOMEBODY'S SHADOW, AND SOMEBODY WHO LOOKS LIKE YOU
local Film = require(RS:WaitForChild("GrandmaFilm"))
local function from(id, at, volume, speed, secs) -- a noise that comes from somewhere
	local p = make("Part", { Name = "FrightNoise", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2, Position = at }, cam())
	local player = make("AudioPlayer", { Asset = Config.asset(id), Volume = math.min(3, volume * (Config.Boost[id] or 1)), PlaybackSpeed = speed or 1 }, p)
	local e = make("AudioEmitter", {}, p)
	e:SetDistanceAttenuation({ [0] = 1, [6] = 0.9, [30] = 0.35, [70] = 0 })
	Ui.wire(player, e)
	player:Play()
	task.delay(secs or 4, p.Destroy, p)
	return p, player
end
-- somebody's breathing in your ear. Turn round, and they aren't
function on.breathe()
	local side = math.random() < 0.5 and -1 or 1
	local p, player = from(S.breath, cam().CFrame.Position, 0, 0.82, 9)
	player.Looping = true
	local was, t0, turned = cam().CFrame.LookVector, os.clock(), false
	while os.clock() - t0 < 7 and p.Parent do
		RunService.PreRender:Wait()
		local c, t = cam().CFrame, os.clock() - t0
		p.CFrame = c * CFrame.new(side * 1.2, -0.2, 1.3)
		player.Volume = 1.7 * smooth(t / 1.4) * smooth((7 - t) / 1)
		if t > 1.3 and c.LookVector:Dot(was) < 0.15 then turned = true break end
	end
	p:Destroy()
	if turned then task.wait(0.7) if Ui.speak then Ui.speak("Grandma?", ({ "Hm-hm-hm.", "Too slow, pet.", "Not there either, dear." })[math.random(1, 3)]) end end
end
-- the lamps go out one after the other, and it's coming your way. Your torch as well
local LAMPS = { "Hall", "Attic", "Cellar", "SubBasement" }
function on.blackout(centre, mine)
	if state.blackout ~= nil then return end
	local list = {}
	for _, name in LAMPS do
		local all = map:FindFirstChild(name) and map[name]:FindFirstChild("Lamps")
		for _, lamp in all and all:GetChildren() or {} do
			local b = not lamp:GetAttribute("Steady") and lamp:FindFirstChild("Bulb", true)
			local d = b and b.Material == Enum.Material.Neon and b.Position - centre
			if d and d.Magnitude < 64 and math.abs(d.Y) < 14 then table.insert(list, { lamp = lamp, far = d.Magnitude, at = b.Position }) end
		end
	end
	if #list < 2 then return end
	table.sort(list, function(a, b) return a.far > b.far end)
	state.blackout = false
	local was, step = {}, math.clamp(4.2 / #list, 0.13, 0.75)
	for i, l in list do
		for _, d in l.lamp:GetDescendants() do
			if d:IsA("Light") and d.Enabled then was[d] = true d.Enabled = false
			elseif d:IsA("BasePart") and d.Name == "Bulb" and d.Material == Enum.Material.Neon then was[d] = true d.Material = Enum.Material.Glass end
		end
		from(S.relay, l.at, 1.5, 0.7 + i / #list * 0.15, 2)
		task.wait(step * (1.35 - 0.7 * i / #list))
	end
	state.blackout = true -- (GrandmaGraphics puts your torch out)
	Ui.oneShot(S.zap, 0.35, 0.6)
	task.wait(0.8)
	if mine then Ui.oneShot(S.breath, 0.9, 0.78, 2.6) end
	task.wait(mine and 1.9 or 2.2)
	if mine and Ui.speak and math.random() < 0.5 then Ui.speak("Grandma?", ({ "Found you.", "There you are.", "Lights out, pet." })[math.random(1, 3)]) task.wait(1) end
	state.blackout = nil
	for d in was do if d.Parent then if d:IsA("Light") then d.Enabled = true else d.Material = Enum.Material.Neon end end end
	Ui.oneShot(S.relay, 0.6, 0.9)
end
-- somebody's outside, putting their hands all over the glass
function on.prints(at, size, inward)
	local across, up = inward:Cross(V(0, 1, 0)).Unit, V(0, 1, 0)
	local wide, tall = math.max(0.4, math.max(size.X, size.Z) / 2 - 0.8), math.max(0.4, size.Y / 2 - 0.9)
	local m, bits = make("Model", { Name = "Handprints" }, cam()), {}
	local function print_(x, y, lean, big, left)
		local flat = CFrame.fromMatrix(at + inward * 0.07 + across * x + up * y, across, up) * A(0, 0, lean)
		local function put(shape, w, h, cf)
			local p = shapes[shape]:Clone()
			p.Size, p.CFrame, p.UsePartColor, p.Color, p.Material = V(w * big, h * big, 0.03), flat * CFrame.new(cf.X * big, cf.Y * big, 0) * cf.Rotation, true, Color3.fromRGB(150, 168, 196), Enum.Material.Neon
			p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = 0.5, true, false, false, false, false, m
			table.insert(bits, p)
		end
		put("egg", 0.5, 0.56, CFrame.new(0, 0, 0))
		for i = -1.5, 1.5 do put("pill", 0.12, 0.48 - math.abs(i) * 0.05, CFrame.new(i * 0.14, 0.48 - math.abs(i) * 0.05, 0) * A(0, 0, -i * 0.13)) end
		put("pill", 0.13, 0.4, CFrame.new(left and 0.33 or -0.33, 0.12, 0) * A(0, 0, left and -0.8 or 0.8))
	end
	local near = math.clamp(1.2 - (at - cam().CFrame.Position).Magnitude / 40, 0.35, 1)
	for i, wait_ in { 1.1, 0.8, 0.55, 0.4, 0.32, 0.25, 0.2, 0.7 } do
		local left = i % 2 == 0
		print_((left and -1 or 1) * wide * math.random(20, 95) / 100, -tall + tall * 1.8 * i / 8 + math.random(-20, 20) / 100, math.random(-30, 30) / 100, 1, left)
		from(S.tap, at, 2.6, math.random(42, 56) / 100, 1.5)
		from(S.clink, at, 0.8, 0.6, 1.5)
		Ui.shake(0.16 * near, 0.2)
		task.wait(wait_)
	end
	print_(0, 0, 0.12, 2.3, false) -- and one great big one
	from(S.tap, at, 3, 0.3, 2)
	from(S.house, at, 1.4, 0.8, 3)
	Ui.shake(0.6 * near, 0.6)
	task.wait(5)
	for i, p in bits do task.delay(i * 0.05, tween, p, 5, { Transparency = 1 }) end
	task.delay(10, m.Destroy, m)
end
-- a light comes on behind you, and there's a shadow on the wall. It isn't yours
function on.shadow(model, lampAt, wall, start, stop)
	local root = model and model:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local dir = ((wall - lampAt) * V(1, 0, 1)).Unit
	local lamp_ = make("Part", { Name = "ShadowLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1, CFrame = CFrame.lookAt(lampAt, wall) }, cam())
	local light = make("SpotLight", { Face = Enum.NormalId.Front, Angle = 58, Range = 58, Brightness = 0, Color = Color3.fromRGB(255, 200, 140), Shadows = true }, lamp_)
	state.blackout = true -- (your torch as well)
	Ui.oneShot(S.zap, 0.4, 0.7)
	task.wait(0.9)
	from(S.switch, lampAt, 1.2, 0.6, 2)
	local high, bend, up = root.Position.Y, Film.bender(model), 0
	model:SetAttribute("Posed", true)
	local link = RunService.PreSimulation:Connect(function()
		local t = os.clock()
		bend("RightShoulder", A(2.5 * up + math.sin(t * 2.1) * 0.05, 0, 0.42 * up)) bend("LeftShoulder", A(2.5 * up + math.sin(t * 1.7 + 1) * 0.05, 0, -0.42 * up))
		bend("RightElbow", A(0.55 * up, 0, 0)) bend("LeftElbow", A(0.55 * up, 0, 0))
		bend("Neck", A(0, 0, 0.5 * up))
	end)
	local t0, caught, seen = os.clock(), false, false
	while os.clock() - t0 < 6.6 and root.Parent do
		RunService.PreRender:Wait()
		local t, c = os.clock() - t0, cam().CFrame
		local k = smooth((t - 1) / 2.4)
		local here = start:Lerp(stop, k)
		root.CFrame = CFrame.lookAlong(V(here.X, high, here.Z), dir)
		up = smooth((t - 3) / 2)
		light.Brightness = 6 * smooth(t / 0.3) * (Ui.settings.flashes ~= false and 0.88 + math.noise(t * 5, 2) * 0.3 or 0.9)
		if not seen and k > 0.45 then seen = true Ui.oneShot(S.heartbeat, 1, 0.95, 4) end
		if t > 0.6 and c.LookVector:Dot(dir) < 0.35 or state.cine then caught = true break end -- you turned round. There's nobody there
	end
	light.Brightness, state.blackout = 0, nil
	for _, d in model:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 1 end end
	Ui.oneShot(S.zap, 0.4, 0.75)
	if caught then task.spawn(on.blink) end
	remote:FireServer("seen")
	task.wait(1.4)
	link:Disconnect()
	lamp_:Destroy()
	model:SetAttribute("Posed", nil)
	for _, d in model:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = 0 end end
end
-- one of your friends, standing at the far end with their back to you. Only it isn't. (On your own, it's you)
function on.double(at, id, runs)
	local k = Film.kid(Players:GetPlayerByUserId(id) or me, cam())
	local m = k and k.model
	local root, hum, head = m and m:FindFirstChild("HumanoidRootPart"), m and m:FindFirstChildOfClass("Humanoid"), m and m:FindFirstChild("Head")
	if not root or not hum or not head then if m then m:Destroy() end return end
	root.Anchored, hum.EvaluateStateMachine = true, false
	for _, d in m:GetDescendants() do if d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch = false, false, false end end
	local foot = hum.HipHeight + root.Size.Y / 2
	local spot, away = at + V(0, foot, 0), ((at - cam().CFrame.Position) * V(1, 0, 1)).Unit
	root.CFrame = CFrame.lookAlong(spot, away)
	local animator = hum:FindFirstChildOfClass("Animator") or make("Animator", {}, hum)
	local track
	local function play(anim, speed)
		local ok, new = pcall(animator.LoadAnimation, animator, make("Animation", { AnimationId = "rbxassetid://" .. anim }, m))
		if ok then if track then track:Stop(0.05) end track = new track.Looped = true track:Play(0.1, 1, speed or 1) end
	end
	play(507766388)
	local face = {}
	local function bit(shape, size, cf, colour, mat)
		local p = shapes[shape]:Clone()
		p.Size, p.UsePartColor, p.Color, p.Material, p.Transparency, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = size, true, colour, mat or Enum.Material.SmoothPlastic, 1, true, false, false, false, false, m
		table.insert(face, { p, cf })
		return p
	end
	local INK = Color3.fromRGB(4, 3, 5)
	for s = -1, 1, 2 do bit("egg", V(0.36, 0.5, 0.2), CFrame.new(s * 0.25, 0.04, -0.54), INK) bit("egg", V(0.06, 0.06, 0.05), CFrame.new(s * 0.24, 0.04, -0.645), Color3.new(1, 1, 1), Enum.Material.Neon) end
	local grin = bit("egg", V(0.62, 0.2, 0.2), CFrame.new(0, -0.3, -0.48), INK)
	local bend, turn_, gape, state_ = Film.bender(m), 0, 0, "still"
	local link = RunService.PreSimulation:Connect(function() -- (is it crying? Its shoulders are going)
		local t = os.clock()
		bend("Waist", A((-0.16 + math.sin(t * 11) * 0.02) * (1 - gape), 0, 0))
		bend("Neck", state_ == "run" and A(0.12, 0, 0.4) or A(-0.35 * (1 - turn_), math.pi * turn_, 0.3 * turn_))
		if state_ == "run" then bend("RightShoulder", A(1.5, 0, 0.1)) bend("LeftShoulder", A(1.5, 0, -0.1)) end -- (arms out)
	end)
	local sob = from(S.breath2, spot, 1.6, 1.5, 14)
	local t0, stare, since = os.clock(), 0, 0
	while m.Parent do
		local dt = RunService.PreRender:Wait()
		local c, t = cam().CFrame, os.clock() - t0
		k.step(os.clock(), dt, 0)
		for _, f in face do f[1].CFrame = head.CFrame * f[2] f[1].Transparency = (turn_ > 0.45 or state_ == "run") and 0 or 1 end
		grin.Size = V(0.62 - gape * 0.1, 0.2 + gape * 0.5, 0.22)
		local d = head.Position - c.Position
		if state_ == "still" then
			if c.LookVector:Dot(d.Unit) > 0.95 and not Place.wallBetween(c.Position, head.Position, 0.6) then stare += dt end
			if stare > 1.3 or stare > 0.2 and d.Magnitude < 13 then
				state_, since = "turn", os.clock()
				sob:Destroy()
				from(S.bones, head.Position, 2, 0.8, 3)
			elseif t > 13 or state.cine then break end
		elseif state_ == "turn" then
			local u = os.clock() - since
			turn_ = smooth(u / 1.5)
			if u > 1.2 and u - dt <= 1.2 then Ui.oneShot(S.heartbeat, 1.1, 1, 3) Ui.oneShot(S.stab, 0.35, 0.6) end
			gape = smooth((u - 1.7) / 0.7)
			if u > 2.6 then
				if not runs then break end
				state_, since = "run", os.clock()
				root.CFrame = CFrame.lookAlong(spot, -away)
				play(913376220, 2.4)
				Ui.oneShot(S.squeal, 0.6, 0.6, 1.5)
			end
		else
			local way = (c.Position - root.Position) * V(1, 0, 1)
			if way.Magnitude < 3.4 or os.clock() - since > 3 then break end
			root.CFrame = CFrame.lookAlong(root.Position + way.Unit * math.min(33 * dt, way.Magnitude), way.Unit)
		end
	end
	link:Disconnect()
	task.spawn(on.blink)
	if state_ == "run" then Ui.shake(0.9, 0.7) Ui.oneShot(S.stab, 0.8, 0.9) end
	task.wait(0.05)
	m:Destroy()
	if state_ ~= "still" then task.wait(1.1) Ui.oneShot(S.heartbeat, 1, 1.05, 4) end
end

remote.OnClientEvent:Connect(function(kind, ...) if on[kind] then on[kind](...) end end)
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind)
	if kind ~= "clear" then return end
	for m, at in away do if m.Parent then m:PivotTo(at) end away[m] = nil end
	for m, list in empty do for _, o in list do o.Visible = true end empty[m] = nil end
end)

---------------------------------------------------------------- THE DOLLS (tag GrandmaWatcher). Never while you're looking
local dolls = {}
local function add(m) if m:IsDescendantOf(workspace) then dolls[m] = { home = m:GetPivot(), yaw = 0 } end end
for _, m in CollectionService:GetTagged("GrandmaWatcher") do add(m) end
CollectionService:GetInstanceAddedSignal("GrandmaWatcher"):Connect(add)
CollectionService:GetInstanceRemovedSignal("GrandmaWatcher"):Connect(function(m) dolls[m] = nil end)
task.spawn(function()
	while true do
		task.wait(0.4)
		local night, c = map:GetAttribute("Night") == true and state.inMatch, cam()
		local eye = c.CFrame.Position
		for m, d in dolls do
			local at = d.home.Position
			if not m.Parent or not night and d.yaw == 0 then continue end
			local to = at + V(0, 1, 0) - eye
			if night and to.Magnitude > 44 then continue end
			local _, seen = c:WorldToViewportPoint(at + V(0, 1, 0))
			if seen and to.Magnitude < 60 and not Place.wallBetween(eye, at + V(0, 1, 0), 0.6) then continue end
			local p = d.home:PointToObjectSpace(eye)
			local want = night and math.atan2(-p.X, -p.Z) or 0
			if math.abs(want - d.yaw) > 0.16 or want == 0 then d.yaw = want m:PivotTo(d.home * A(0, want, 0)) end
		end
	end
end)

---------------------------------------------------------------- SOMEBODY ELSE'S FINGERS, while you're hiding. Then her eye
local SKIN, NAIL = Color3.fromRGB(176, 160, 140), Color3.fromRGB(92, 70, 40)
local turn = 0
-- the gap in the doors in front of you: a frame on its edge. X = along the edge, Y = away from the gap, across the door, Z = towards you. And how wide it is
local function findGap(face)
	local params = RaycastParams.new()
	params.FilterDescendantsInstances = { me.Character }
	local function far(x, y) local hit = workspace:Raycast((face * CFrame.new(x, y, 0)).Position, face.LookVector * 2.6, params) return hit and hit.Distance or 9 end
	local best
	local function scan(along, side, from, to) -- look for: door, gap, door
		local door, started
		for i = 0, math.floor((to - from) / 0.03) do
			local v = from + i * 0.03
			local d = along and far(v, side) or far(side, v)
			if d < 2.4 and (not door or math.abs(d - door) < 0.35) then
				if door and started then
					local wide = v - started
					if wide < 0.45 and (not best or wide > best.wide) then best = { along = along, at = v, first = started, side = side, wide = wide, d = d } end
				end
				door, started = d, nil
			elseif door and not started then started = v end
		end
	end
	scan(true, 0.75, -0.7, 0.7) -- between two doors
	if best then best.side = 0 else scan(false, 0, -0.8, 0.45) end -- or between the slats
	if not best then return nil end
	if best.along then return face * CFrame.fromMatrix(V(best.at, best.side, -best.d), V(0, -1, 0), V(1, 0, 0)), best.wide end
	return face * CFrame.fromMatrix(V(0, best.first, -best.d), V(-1, 0, 0), V(0, -1, 0)), best.wide
end
local function fingers()
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local face = CFrame.lookAlong(cam().CFrame.Position, V(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z).Unit) -- looking out of the doors
	local edge, wide = findGap(face)
	if not edge then return end
	local hand, parts = make("Model", { Name = "FrightHand" }), {}
	local function bit(shape, size, colour, mat)
		local p = shapes[shape]:Clone()
		p.Size, p.Color, p.Material, p.UsePartColor, p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Parent = size, colour, mat or Enum.Material.SmoothPlastic, true, true, false, false, false, false, hand
		return p
	end
	for i, long in { 0.94, 1.06, 1, 0.8 } do
		local f = { long = long, x = (i - 2.5) * 0.155 }
		for j, l in { 0.5, 0.36, 0.27 } do
			f[j] = { l = l * long, bone = bit("pill", V(0.124 - j * 0.012, l * long + 0.08, 0.124 - j * 0.012), SKIN:Lerp(Color3.fromRGB(96, 62, 58), j * 0.13)), knuckle = j < 3 and bit("egg", V(0.128, 0.17, 0.134) * (1 - j * 0.08), SKIN:Lerp(Color3.fromRGB(120, 70, 66), 0.45)) or nil }
		end
		f.nail = bit("drop", V(0.085, 0.27, 0.035), NAIL)
		table.insert(parts, f)
	end
	lamp.CFrame = face * CFrame.new(-0.25, 0.35, -0.2)
	bulb.Brightness, bulb.Range = 0.7, 3.2
	lamp.Parent, hand.Parent = cam(), cam()
	local mine = turn
	local function away_() hand:Destroy() lamp.Parent = nil bulb.Brightness, bulb.Range = 1.3, 8 end
	Ui.oneShot(S.creak, 0.5, 0.8, 2.4)
	local tapped = 0
	every(4.1, function(t)
		if mine ~= turn then return end
		for i, f in parts do
			local come = smooth((t - 0.15 - i * 0.2) / 0.5) * (1 - smooth((t - 3.85) / 0.2))
			local curl = smooth((t - 0.6 - i * 0.2) / 0.45) * (1 - smooth((t - 3.7) / 0.2))
			local tap = t > 2 and t < 3.5 and math.max(0, math.sin(t * 10 - i * 0.8)) or 0
			local at, a = V(f.x, -math.min(wide / 2, 0.07), -0.34 - (1 - come) * 1.1), 0
			for j, add in { 0.06 + 0.32 * curl, 0.1 + 1.12 * curl - tap * 0.22, 0.08 + 0.5 * curl - tap * 0.3 } do
				a += add
				local dir = V(0, math.sin(a), math.cos(a))
				local seg = f[j]
				seg.bone.CFrame = edge * CFrame.fromMatrix(at + dir * seg.l / 2, V(1, 0, 0), dir)
				at += dir * seg.l
				if seg.knuckle then seg.knuckle.CFrame = edge * CFrame.fromMatrix(at, V(1, 0, 0), dir) end
				if j == 3 then f.nail.CFrame = edge * CFrame.fromMatrix(at + dir * 0.07 + V(1, 0, 0):Cross(dir) * 0.035, V(1, 0, 0), dir) end
			end
		end
		local n = t > 2 and t < 3.5 and math.floor((t - 2) * 10 / math.pi / 2 * 4) or 0
		if n > tapped then tapped = n Ui.oneShot(S.tap, 0.12, 1.7, 0.2) end
	end)
	-- she has a look
	hand:ClearAllChildren()
	if mine == turn then task.wait(0.9) end
	if mine ~= turn or not me:GetAttribute("Hiding") then away_() return end
	local at = CFrame.lookAlong((edge * CFrame.new(0, -wide / 2, -0.4)).Position, -face.LookVector)
	local skin, white, iris, pupil = bit("egg", V(1.5, 1.7, 0.7), SKIN:Lerp(Color3.new(0, 0, 0), 0.35)), bit("egg", V(0.5, 0.46, 0.42), Color3.fromRGB(232, 222, 200)), bit("egg", V(0.25, 0.25, 0.12), Color3.fromRGB(150, 26, 20)), bit("egg", V(0.1, 0.12, 0.08), Color3.new(0, 0, 0))
	local lids = { bit("egg", V(0.62, 0.5, 0.5), SKIN:Lerp(Color3.fromRGB(70, 34, 34), 0.45)), bit("egg", V(0.62, 0.5, 0.5), SKIN:Lerp(Color3.fromRGB(70, 34, 34), 0.45)) }
	Ui.oneShot(S.stab, 0.3, 0.7) Ui.oneShot(S.heartbeat, 1.1, 1.1, 4) Ui.shake(0.2, 0.4)
	every(1.75, function(t)
		local slide = (1 - smooth(t / 0.16)) * 0.9 + smooth((t - 1.55) / 0.2) * 0.9
		local here = at * CFrame.new(slide, 0, 0)
		local look = t < 0.55 and V(0.12, 0.02, 0) or t < 0.85 and V(-0.11, -0.04, 0) or V(0, 0, 0) -- about, and then AT you
		local shut = (t > 0.98 and t < 1.1) and 1 or 0
		local open = t > 1.1 and 0.42 or 0.31
		skin.CFrame, white.CFrame = here * CFrame.new(0, 0, 0.42), here
		iris.CFrame, pupil.CFrame = here * CFrame.new(look.X, look.Y, -0.19 + look.Magnitude * 0.35), here * CFrame.new(look.X * 1.1, look.Y * 1.1, -0.24 + look.Magnitude * 0.4)
		for i, s in { 1, -1 } do lids[i].CFrame = here * CFrame.new(0, s * (shut == 1 and 0.17 or open), -0.03) end
	end)
	away_()
end
local OPEN = { Wardrobe = true, Locker = true, Outhouse = true }
me:GetAttributeChangedSignal("Hiding"):Connect(function()
	turn += 1
	local mine = turn
	if not me:GetAttribute("Hiding") or not OPEN[me:GetAttribute("HideKind") or ""] or not map:GetAttribute("Night") or math.random() > 0.4 then return end
	task.wait(math.random(30, 75) / 10)
	if mine ~= turn or state.heartbeat or busy then return end
	fingers()
end)
on.fingers = fingers
