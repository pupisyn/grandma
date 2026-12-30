-- MIRRORS. The one you're stood in front of really works: there's the room, and there's you, in whatever you're wearing.
-- Everything in it is a copy, the other way round, drawn on the glass with a ViewportFrame. Only one at a time, and only when you're near it.
-- In the small hours there's sometimes somebody behind you in it. Turn round, and there isn't. (The glass is tagged GrandmaMirror.)
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, state = Ui.make, Ui.state
local V, A, S, UP, FLAT = Vector3.new, CFrame.Angles, Config.Sounds, Vector3.yAxis, Vector3.new(1, 0, 1)
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local PHONE = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local FAR, DOTS = 15, PHONE and 56 or 100 -- how near you have to be, and how sharp it is

local pane = make("Part", { Name = "MirrorPane", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Transparency = 1, Size = V(1, 1, 0.02), CFrame = CFrame.new(0, -500, 0) }, workspace)
local gui = make("SurfaceGui", { Name = "GrandmaMirror", Adornee = pane, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = DOTS, LightInfluence = 0, ClipsDescendants = true, ResetOnSpawn = false, Enabled = false, Active = false }, me:WaitForChild("PlayerGui"))
local view = make("ViewportFrame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = rgb(10, 10, 13), BorderSizePixel = 0, LightDirection = V(-0.3, -1, -0.4) }, gui)
local lens = make("Camera", { FieldOfView = 70 }, view)
view.CurrentCamera = lens
local cracks = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, gui)
local shine = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(206, 222, 232), BorderSizePixel = 0, ZIndex = 4 }, gui)
local function k(t, v) return NumberSequenceKeypoint.new(t, v) end
make("UIGradient", { Rotation = 38, Transparency = NumberSequence.new({ k(0, 0.92), k(0.3, 0.97), k(0.33, 0.88), k(0.43, 0.9), k(0.46, 0.97), k(0.55, 0.97), k(0.57, 0.92), k(0.61, 0.93), k(0.64, 0.98), k(1, 0.9) }) }, shine)
local black = make("Frame", { Name = "MirrorBlack", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 29 }, Ui.gui)

---------------------------------------------------------------- THE OTHER WAY ROUND
local function flip(cf, s)
	local n, p = s.n, cf.Position
	local function r(v) return v - 2 * v:Dot(n) * n end
	return CFrame.fromMatrix(p - 2 * (p - s.at):Dot(n) * n, -r(cf.XVector), r(cf.YVector), r(cf.ZVector))
end
local KEEP = { Decal = true, Texture = true, SurfaceAppearance = true, FaceControls = true }
local function copy(p, parent)
	local c = p:Clone()
	if not c then return false end
	for _, d in c:GetChildren() do if not KEEP[d.ClassName] and not d:IsA("DataModelMesh") then d:Destroy() end end
	c.Anchored, c.CanCollide, c.CanQuery, c.CanTouch, c.LocalTransparencyModifier = true, false, false, false, 0
	c.Parent = parent
	return c
end
local function other(p) -- a left arm in a mirror is a right arm
	local name = p.Name
	local swap = name:sub(1, 4) == "Left" and "Right" .. name:sub(5) or name:sub(1, 5) == "Right" and "Left" .. name:sub(6)
	return swap and p.Parent and p.Parent:FindFirstChild(swap) or p
end
local function take(list, m) for _, d in m:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 0.98 and d.Name ~= "HumanoidRootPart" then table.insert(list, d) end end return list end

---------------------------------------------------------------- WHAT'S IN IT
local scene
local broken = {} -- [glass] = where she came through it
local function many() -- (not so much of it on phones and slow computers)
	local ok, level = pcall(function() return UserSettings():GetService("UserGameSettings").SavedQualityLevel.Value end)
	if ok and level > 0 and level < 4 then return 60 end
	return PHONE and 110 or 320
end
local function furnish(s)
	local _, room = Place.roomAt(s.at + s.n)
	local cf, size = CFrame.new(s.at + s.n * 9), V(24, 18, 24)
	if room then
		cf = CFrame.new(Place.ORIGIN + V((room.x1 + room.x2) / 2, room.y + room.h / 2, (room.z1 + room.z2) / 2))
		size = V(room.x2 - room.x1 + 1, room.h + 1, room.z2 - room.z1 + 1)
		local area = map:FindFirstChild(Place.AREA_FOLDERS[room.area])
		for _, d in area and area:FindFirstChild("Lamps") and area.Lamps:GetDescendants() or {} do -- the lamps in this room, and how much each of them does here
			if d:IsA("Light") then
				local at = d.Parent:IsA("Attachment") and d.Parent.WorldPosition or d.Parent:IsA("BasePart") and d.Parent.Position
				local reach = at and 1 - (at - s.at - s.n * 3).Magnitude / (d.Range * 1.3) or 0
				if reach > 0 and Place.roomAt(at) == room.key then table.insert(s.lights, { d, reach }) end
			end
		end
	end
	local params, skip = OverlapParams.new(), { map:FindFirstChild("MatchStuff"), workspace:FindFirstChild("GrandmaWearing"), workspace.CurrentCamera }
	for _, p in Players:GetPlayers() do table.insert(skip, p.Character) end
	params.FilterDescendantsInstances = skip
	local list = {}
	for _, p in workspace:GetPartBoundsInBox(cf, size, params) do
		if p.Transparency < 0.9 and p ~= s.part and p ~= pane then
			local c, z = p.CFrame, p.Size
			local out = (c.Position - s.at):Dot(s.n) + (math.abs(c.XVector:Dot(s.n)) * z.X + math.abs(c.YVector:Dot(s.n)) * z.Y + math.abs(c.ZVector:Dot(s.n)) * z.Z) / 2
			if out > 0.4 then table.insert(list, { p = p, worth = z.Magnitude / (5 + (c.Position - s.at).Magnitude) }) end -- (not the wall it's hanging on)
		end
	end
	table.sort(list, function(a, b) return a.worth > b.worth end)
	for i = 1, math.min(#list, many()) do
		if i % 45 == 0 then task.wait() end
		if scene ~= s then return end
		local c = list[i].p.Parent and copy(list[i].p, s.world)
		if c then c.CFrame = flip(list[i].p.CFrame, s) end
	end
end
local function grandma() -- the real one, if she's about
	for _, m in map:FindFirstChild("MatchStuff") and map.MatchStuff:GetChildren() or {} do if m:GetAttribute("Kind") == "Grandma" and m:FindFirstChild("Head") then return m end end
end
local function refresh(s) -- who's in front of it?
	local want = {}
	local function look(key, m)
		local root = m and m:FindFirstChild("HumanoidRootPart")
		local d = root and root.Position - s.at
		if not d or d.Magnitude > 26 or d:Dot(s.n) < -0.5 then return nil end
		want[key] = take({}, m)
		return want[key]
	end
	for _, player in Players:GetPlayers() do
		local list = not player:GetAttribute("Hiding") and look(player, player.Character)
		local kit = state.kits and state.kits[player]
		if list and kit then for _, r in kit.rigs do take(list, r.model) end end
	end
	look("her", grandma())
	for key, e in s.people do
		local list = want[key]
		if not list or #list ~= #e.from or list[1] ~= e.from[1] or list[#list] ~= e.from[#e.from] then e.model:Destroy() s.people[key] = nil end
	end
	for key, list in want do
		if not s.people[key] and #list > 0 then
			local e = { model = make("Model", {}, s.world), from = list, to = {} }
			for i, p in list do e.to[i] = copy(other(p), e.model) end
			s.people[key] = e
		end
	end
	s.lit, s.tint = 0, Color3.new(1, 1, 1)
	for _, l in s.lights do
		local lamp = l[1]
		if lamp.Enabled and lamp.Parent then s.lit += lamp.Brightness * l[2] s.tint = s.tint:Lerp(lamp.Color, 0.3) end
	end
	s.lit = s.lit > 0 and math.min(1, 0.55 + s.lit * 0.5) or 0
end

---------------------------------------------------------------- THE GLASS
local function line(x, y, dx, dy, thick)
	local long = math.sqrt(dx * dx + dy * dy)
	make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x + dx / 2, y + dy / 2), Size = UDim2.fromOffset(long + 1, math.max(1, thick * DOTS / 60)), Rotation = math.deg(math.atan2(dy, dx)), BackgroundColor3 = rgb(226, 236, 240), BackgroundTransparency = 0.25, BorderSizePixel = 0 }, cracks)
end
local function crack(s)
	cracks:ClearAllChildren()
	local seed = broken[s.part]
	if not seed then return end
	local r = Random.new(seed)
	local cx, cy = s.w * DOTS * r:NextNumber(0.4, 0.6), s.h * DOTS * r:NextNumber(0.35, 0.5)
	local ring = {}
	for i = 1, 13 do
		local a, x, y = (i + r:NextNumber(-0.3, 0.3)) / 13 * math.pi * 2, cx, cy
		for j = 1, 4 do
			a += r:NextNumber(-0.22, 0.22)
			local l = s.h * DOTS * r:NextNumber(0.1, 0.2)
			line(x, y, math.cos(a) * l, math.sin(a) * l, j < 3 and 2 or 1)
			x, y = x + math.cos(a) * l, y + math.sin(a) * l
			if j == 1 then ring[i] = { x, y } end
		end
	end
	for i, p in ring do local q = ring[i % 13 + 1] if r:NextNumber() < 0.75 then line(p[1], p[2], q[1] - p[1], q[2] - p[2], 1) end end
end
local function off()
	local s = scene
	if not s then return end
	scene, state.mirror, gui.Enabled = nil, nil, false
	s.world:Destroy()
end
local function start(part, n)
	off()
	local s = { part = part, n = n, at = part.Position + n * (part.Size.Z / 2), w = part.Size.X, h = part.Size.Y, right = UP:Cross(n), people = {}, lights = {}, born = os.clock(), glow = nil }
	s.world = make("WorldModel", {}, view)
	pane.Size = V(s.w, s.h, 0.02)
	pane.CFrame = CFrame.lookAlong(s.at + n * 0.03, n)
	scene, state.mirror = s, true
	crack(s)
	view.ImageTransparency, view.BackgroundTransparency, view.ImageColor3 = 1, 1, Color3.new(1, 1, 1)
	refresh(s)
	task.spawn(function()
		furnish(s)
		if scene ~= s then return end
		refresh(s)
		Ui.tween(view, 0.3, { ImageTransparency = 0, BackgroundTransparency = 0 })
	end)
	return s
end

local DARK, LIT, TORCH = { rgb(15, 17, 25) }, { rgb(168, 154, 140), rgb(236, 208, 176) }, { rgb(52, 48, 42), rgb(96, 88, 74) }
local function sum(a, b, x) return Color3.new(math.min(1, a.R + b.R * x), math.min(1, a.G + b.G * x), math.min(1, a.B + b.B * x)) end
RunService:BindToRenderStep("GrandmaMirrors", Enum.RenderPriority.Last.Value, function(dt)
	local s = scene
	if not s then return end
	local eye = workspace.CurrentCamera.CFrame.Position
	local d = eye - s.at
	local far = d:Dot(s.n)
	gui.Enabled = far > 0.2
	if far <= 0.2 then return end
	-- your eye, looking straight at the glass: the middle of the picture is the spot right in front of you, and it's cut off at the edges of the mirror
	local x, y = d:Dot(s.right), d.Y
	local half = math.clamp(math.max(math.abs(x) + s.w / 2, math.abs(y) + s.h / 2), 0.5, math.min(far * 1.7, PHONE and 9 or 7.5))
	view.Size = UDim2.fromOffset(half * 2 * DOTS, half * 2 * DOTS)
	view.Position = UDim2.fromOffset((s.w / 2 + x) * DOTS, (s.h / 2 - y) * DOTS)
	lens.CFrame = CFrame.lookAlong(eye, -s.n)
	lens.FieldOfView = math.deg(math.atan(half / far)) * 2
	local torch, tint, lit = me:GetAttribute("TorchOn") and 1 or 0, s.tint, s.lit
	local function by(c) return DARK[1]:Lerp(Color3.new(c.R * tint.R, c.G * tint.G, c.B * tint.B), lit) end
	local a, l = sum(by(LIT[1]), TORCH[1], torch), sum(by(LIT[2]), TORCH[2], torch)
	s.glow = s.glow and { s.glow[1]:Lerp(a, math.min(1, dt * 9)), s.glow[2]:Lerp(l, math.min(1, dt * 9)) } or { a, l }
	view.Ambient, view.LightColor = s.glow[1], s.glow[2]
	view.LightDirection = (s.n * -0.8 - UP * 0.7).Unit
	for key, e in s.people do
		if key == me and s.still then continue end
		for i, p in e.from do if e.to[i] then e.to[i].CFrame = flip(p.CFrame, s) end end
	end
	local g = s.ghost
	if g and g.root.Parent then
		local back = g.root.CFrame:Inverse()
		local head = g.at * CFrame.new(0, g.neck, 0) * A(0, 0, g.tilt) * CFrame.new(0, -g.neck, 0)
		for i, p in g.from do if g.to[i] then local o = back * p.CFrame g.to[i].CFrame = flip((g.top[i] and head or g.at) * o, s) end end
	end
end)

---------------------------------------------------------------- WHO'S THAT?
local busy, nextHaunt, nextOdd, wanted = false, 0, 0, false
local function aim(s) local c = workspace.CurrentCamera.CFrame return c.LookVector:Dot((s.at - c.Position).Unit) end
local function dim(secs)
	view.ImageColor3 = rgb(8, 8, 10)
	Ui.oneShot(S.zap, 0.18, 0.8, 0.5)
	task.wait(secs or 0.12)
	Ui.tween(view, 0.1, { ImageColor3 = Color3.new(1, 1, 1) })
end
local function haunt(s)
	local source
	for _, m in map:FindFirstChild("MatchStuff") and map.MatchStuff:GetChildren() or {} do if m:GetAttribute("Kind") == "Spare" and m:FindFirstChild("Head") then source = m end end
	source = source or grandma()
	local mine, root, hum = me.Character and me.Character:FindFirstChild("HumanoidRootPart"), source and source:FindFirstChild("HumanoidRootPart"), source and source:FindFirstChildOfClass("Humanoid")
	if not mine or not root or not hum then return end
	busy = true
	local floor = mine.Position.Y - mine.Size.Y / 2 - me.Character:FindFirstChildOfClass("Humanoid").HipHeight
	local stand = root.Size.Y / 2 + hum.HipHeight
	local function behind(far, side) -- on the other side of you from the glass
		local away = ((mine.Position - s.at) * FLAT).Unit
		local hit = workspace:Raycast(mine.Position, away * (far + 1.2), Place.shell())
		local at = mine.Position + away * (hit and math.max(1, hit.Distance - 1.2) or far) + away:Cross(UP) * side
		return CFrame.lookAlong(V(at.X, floor + stand, at.Z), -away)
	end
	local g = { root = root, from = take({}, source), to = {}, top = {}, tilt = 0.26, neck = root.CFrame:PointToObjectSpace(source.Head.Position).Y - source.Head.Size.Y * 0.45, at = behind(6, 1.3), model = make("Model", {}, s.world) }
	for i, p in g.from do g.to[i] = copy(other(p), g.model) g.top[i] = root.CFrame:PointToObjectSpace(p.Position).Y > g.neck and (p.Position - source.Head.Position).Magnitude < 2 end
	if Ui.pullFace then Ui.pullFace(g.model, "wrong") end
	local function gone() s.ghost = nil g.model:Destroy() busy = false end
	local function stop() return scene ~= s or not me:GetAttribute("InMatch") or me:GetAttribute("Hiding") or state.cine or state.scaring end
	local side = math.random() < 0.5 and 1 or -1
	task.spawn(dim)
	task.wait(0.05)
	s.ghost, g.at = g, behind(6, 1.3 * side)
	Ui.oneShot(S.floorCreak, 0.7)
	Ui.oneShot(S.heartbeat, 0.9, 1, 3)
	local t0, turned = os.clock(), false
	while os.clock() - t0 < 2.8 do
		if stop() then gone() return end
		if aim(s) < 0.4 then turned = true break end
		task.wait()
	end
	if turned then -- there's nobody there. Is there?
		t0 = os.clock()
		while aim(s) < 0.75 do
			if stop() or os.clock() - t0 > 7 or (mine.Position - s.at).Magnitude > 12 then gone() return end
			g.at = behind(1.9, 0.8 * side)
			task.wait()
		end
		task.wait(0.3)
	else
		for i, far in { 3.9, 2 } do
			task.spawn(dim, 0.16)
			task.wait(0.05)
			g.at, g.tilt = behind(far, (1.2 - i * 0.2) * side), 0.26 + i * 0.12
			Ui.oneShot(S.heartbeat, 1, 1.1, 2)
			task.wait(0.75)
			if stop() then gone() return end
		end
	end
	-- she comes out of it
	if Ui.pullFace then Ui.pullFace(g.model, "scream") end
	local tall = root.CFrame:PointToObjectSpace(source.Head.Position).Y
	local from, to = g.at, CFrame.lookAlong(V(s.at.X, s.at.Y - tall, s.at.Z) + s.n * 1.15, -s.n)
	if Ui.scream then Ui.scream(1) end
	Ui.shake(1.15, 1)
	t0 = os.clock()
	while os.clock() - t0 < 0.62 do
		local u = math.clamp((os.clock() - t0) / 0.2, 0, 1)
		local t = os.clock() - t0
		g.at = from:Lerp(to, u * u * u) * CFrame.new(math.noise(t * 26, 1) * 0.3 * u, math.noise(t * 26, 2) * 0.25 * u, 0)
		g.tilt = 0.3 + math.noise(t * 22, 3) * 0.5
		if u >= 1 and not broken[s.part] then
			broken[s.part] = math.random(1, 9999)
			crack(s)
			Ui.oneShot(S.smash, 1)
		end
		task.wait()
	end
	black.BackgroundTransparency = 0
	gone()
	task.wait(0.14)
	Ui.tween(black, 0.5, { BackgroundTransparency = 1 })
	Ui.oneShot(S.heartbeat, 1.2, 1.1, 4)
end
local function odd(s) -- your reflection's a bit behind
	busy, s.still = true, true
	task.wait(1.2)
	s.still, busy = nil, false
	Ui.oneShot(S.heartbeat, 0.7, 1, 2)
end

task.spawn(function()
	local seen = 0
	while true do
		task.wait(0.2)
		local c = workspace.CurrentCamera.CFrame
		if busy and scene and scene.part:IsDescendantOf(workspace) and me:GetAttribute("InMatch") and (scene.at - c.Position).Magnitude < 22 then refresh(scene) continue end
		local best, near, face
		if me:GetAttribute("InMatch") and not state.cine and not state.tasking and not me:GetAttribute("Hiding") and Ui.settings.mirrors ~= false then
			for _, p in CollectionService:GetTagged("GrandmaMirror") do
				if not p:IsDescendantOf(workspace) then continue end
				local d = c.Position - p.Position
				local far = d.Magnitude * (scene and scene.part == p and 0.8 or 1)
				if far < (near or FAR) and c.LookVector:Dot(-d.Unit) > 0.25 then
					local n = p.CFrame.LookVector
					if n:Dot(d) < 0 then n = -n end
					-- (the front's the side with some room in front of it, and nothing's between you and it)
					if n:Dot(d) > 0.4 and not Place.wallBetween(c.Position, p.Position + n * 0.2, 0.1) then best, near, face = p, far, n end
				end
			end
		end
		if not best then off() seen = 0
		elseif not scene or scene.part ~= best or scene.n:Dot(face) < 0.9 then start(best, face) seen = 0
		else
			refresh(scene)
			local now, night = os.clock(), map:GetAttribute("Night") == true
			local g = grandma()
			local quiet = not (g and g:FindFirstChild("Head") and (g.Head.Position - c.Position).Magnitude < 32)
			seen = aim(scene) > 0.86 and near < 9 and seen + 0.2 or 0
			if wanted and seen > 0.5 then wanted = false task.spawn(haunt, scene)
			elseif seen > 1.4 and quiet and not state.talking and not state.scaring then
				if night and now > nextHaunt then
					nextHaunt = now + math.random(150, 280)
					if math.random() < 0.7 then task.spawn(haunt, scene) end
				elseif not night and (map:GetAttribute("Weird") or 0) >= 0.4 and now > nextOdd then nextOdd = now + math.random(60, 140) task.spawn(odd, scene) end
			end
		end
	end
end)
RS:WaitForChild("GrandmaFright").OnClientEvent:Connect(function(kind) if kind == "mirror" then wanted = true end end) -- (GrandmaDev)
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind)
	if kind ~= "start" and kind ~= "clear" then return end
	table.clear(broken)
	nextHaunt, nextOdd = os.clock() + 40, os.clock() + 40
end)
