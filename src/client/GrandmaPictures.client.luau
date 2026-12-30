-- THE OLD FILM on the big screen in the hall, and the meow you follow round the building. When they happen is up to the server (GrandmaExplore).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local event = RS:WaitForChild("GrandmaExploring")
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, tween, state = Ui.make, Ui.tween, Ui.state
local V, A, rad, S, O = Vector3.new, CFrame.Angles, math.rad, Config.Sounds, Place.ORIGIN
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function smooth(x) x = math.clamp(x, 0, 1) return x * x * (3 - 2 * x) end
local on = {}

---------------------------------------------------------------- MEOW
local voice, mouth
local function throat()
	if voice then return end
	mouth = make("Part", { Name = "Meow", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one }, workspace)
	voice = make("AudioTextToSpeech", { Text = "Meow!", VoiceId = Config.Voices["The cat"].voice, Pitch = Config.Voices["The cat"].pitch, Speed = Config.Voices["The cat"].speed, Volume = 2.6 }, mouth)
	local out = make("AudioEmitter", {}, mouth)
	out:SetDistanceAttenuation({ [0] = 1, [12] = 0.85, [40] = 0.4, [80] = 0.12, [130] = 0 })
	Ui.wire(voice, out)
end
function on.meow(at)
	throat()
	if not voice.IsLoaded then
		local ok, status = pcall(voice.LoadAsync, voice)
		if not ok or status ~= Enum.AssetFetchStatus.Success then voice = nil mouth:Destroy() Ui.oneShot(S.squeal, 0.12, 1.9, 0.5) return end
	end
	mouth.Position = at
	voice.PlaybackSpeed = math.random(94, 108) / 100
	voice.TimePosition = 0
	voice:Play()
end
function on.hers() -- the same meow, right behind you
	local c = workspace.CurrentCamera.CFrame
	if Ui.speak then Ui.speak("Grandma?", "Meow.") else on.meow(c.Position - c.LookVector * 3) end
end

---------------------------------------------------------------- THE FILM ITSELF: a black and white picture show, drawn on the big screen
local INK, PALE = rgb(16, 14, 12), rgb(232, 224, 204)
local W, H = 940, 510 -- the picture, in the middle of the screen
local function grey(model) -- no colours in 1931
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then local c = d.Color local l = math.clamp((c.R * 0.3 + c.G * 0.59 + c.B * 0.11) * 1.05 + 0.03, 0, 1) d.Color = Color3.new(l, l, l)
		elseif d:IsA("ParticleEmitter") or d:IsA("Light") then d:Destroy() end
	end
end
local function words(parent, y, h, what, font, colour)
	local l = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, y), Size = UDim2.fromScale(0.84, h), BackgroundTransparency = 1, FontFace = font or Ui.TITLE, TextScaled = true, TextWrapped = true, TextColor3 = colour or PALE, Text = what }, parent)
	return l
end
local function round(o) make("UICorner", { CornerRadius = UDim.new(1, 0) }, o) return o end
local function reel(screen, number)
	local f = {}
	local gui = make("SurfaceGui", { Name = "GrandmaOldFilm", Adornee = screen, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(1360, 520), LightInfluence = 0, Brightness = 1.9, ZOffset = 3, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me.PlayerGui)
	make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(10, 9, 9), BorderSizePixel = 0 }, gui)
	local pic = make("CanvasGroup", { Name = "Picture", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(W, H), BackgroundColor3 = INK, BorderSizePixel = 0, GroupColor3 = rgb(255, 229, 184), ZIndex = 2 }, gui)
	make("UICorner", { CornerRadius = UDim.new(0, 26) }, pic)
	local function card() return make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = INK, BorderSizePixel = 0, Visible = false }, pic) end
	f.cards = {}
	-- 3, 2, 1
	local lead = card() f.cards.lead = lead
	lead.BackgroundColor3 = rgb(196, 190, 174)
	for _, d in { { 0.5, 0.5, 1, 0.006 }, { 0.5, 0.5, 0.006, 1.4 } } do make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(d[1], d[2]), Size = UDim2.fromScale(d[3], d[4]), BackgroundColor3 = INK, BorderSizePixel = 0 }, lead) end
	for _, r in { 420, 370 } do make("UIStroke", { Color = INK, Thickness = 5 }, round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(r, r), BackgroundTransparency = 1 }, lead))) end
	local sweep = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(10, 900), BackgroundTransparency = 1 }, lead)
	make("Frame", { Size = UDim2.fromScale(1, 0.5), BackgroundColor3 = INK, BorderSizePixel = 0 }, sweep)
	local count = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(120, 110), BackgroundTransparency = 1, FontFace = Ui.TITLE, TextSize = 100, TextColor3 = INK, Text = "3", ZIndex = 5 }, lead)
	make("UIScale", { Scale = 3.4 }, count) -- (letters stop at 100, so it's blown up)
	-- the title
	local title = card() f.cards.title = title
	local border = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.92, 0.9), BackgroundTransparency = 1 }, title)
	make("UIStroke", { Color = PALE, Thickness = 4 }, border) make("UICorner", { CornerRadius = UDim.new(0, 18) }, border)
	words(title, 0.14, 0.12, "St Morwen Village Hall") words(title, 0.3, 0.26, "THE GRAND OPENING") words(title, 0.6, 0.18, "1931") words(title, 0.81, 0.07, "A Sweetpea Picture", Ui.BODY)
	-- the girl on the stage
	local girl = card() f.cards.girl = girl
	local shot = make("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(70, 70, 70), BorderSizePixel = 0, Ambient = rgb(190, 190, 190), LightColor = rgb(255, 255, 255), LightDirection = V(-0.5, -0.7, -1) }, girl)
	local world = make("WorldModel", {}, shot)
	local lens = make("Camera", { FieldOfView = 36 }, shot)
	shot.CurrentCamera = lens
	local function box(x, y, z, w, h, d, l, shape) return make("Part", { Anchored = true, Size = V(w, h, d), CFrame = CFrame.new(x, y, z), Color = Color3.new(l, l, l), Material = Enum.Material.SmoothPlastic, Shape = shape or Enum.PartType.Block }, world) end
	box(0, -0.25, 0, 40, 0.5, 14, 0.5)
	for i = -9, 9 do local c = box(i * 1.05, 5, 4 + math.abs(i % 2) * 0.3, 11, 1.25, 1.25, i % 2 == 0 and 0.3 or 0.42, Enum.PartType.Cylinder) c.CFrame *= A(0, 0, rad(90)) end -- the curtain
	local stand = box(2.6, 0.9, 0.4, 1.8, 0.2, 1.8, 0.16, Enum.PartType.Cylinder) stand.CFrame *= A(0, 0, rad(90))
	local rings = RS:FindFirstChild("GrandmaShapes") and RS.GrandmaShapes:FindFirstChild("tube")
	for i = -1, 1 do -- the cage
		if rings then local r = rings:Clone() r.Anchored, r.UsePartColor, r.Size, r.CFrame, r.Color, r.Material, r.Parent = true, true, V(2, 0.1, 2), CFrame.new(2.6 + i * 0.75, 2.7, 0.4) * A(0, 0, rad(90)), Color3.new(0.8, 0.8, 0.8), Enum.Material.SmoothPlastic, world end
	end
	for i = 0, 11 do local a = i / 12 * math.pi * 2 box(2.6, 2.7 + math.sin(a) * 0.96, 0.4 + math.cos(a) * 0.96, 1.5, 0.05, 0.05, 0.75) end
	for s = -1, 1, 2 do box(2.6 + s * 0.95, 1.9, 0.4, 0.12, 1.8, 0.16, 0.28) end
	for i = 1, 9 do box(2.6 + (i % 3 - 1) * 0.42, 2.05 + (i % 2) * 0.2, 0.4 + (i % 4 - 1.5) * 0.26, 0.4, 0.4, 0.4, 0.9, Enum.PartType.Ball) end
	local ok, kid = pcall(Look.kid, { skin = "skin_doll", tone = 1, hair = 2, hairColour = 1 })
	local arm
	if ok and kid then
		kid.HumanoidRootPart.CFrame = CFrame.new(0, 2, 0)
		kid.Parent = world
		grey(kid)
		local low = math.huge
		for _, d in kid:GetDescendants() do if d:IsA("BasePart") and d.Transparency < 1 then low = math.min(low, d.Position.Y - d.Size.Y / 2) end end
		kid.HumanoidRootPart.CFrame *= CFrame.new(0, -low, 0)
		local hum = kid:FindFirstChildOfClass("Humanoid")
		local animator = hum:FindFirstChildOfClass("Animator") or make("Animator", {}, hum)
		pcall(function() arm = animator:LoadAnimation(make("Animation", { AnimationId = "rbxassetid://507770239" }, kid)) arm.Looped = true end) -- Roblox's own wave
		f.kid = kid
	end
	local under = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.96), Size = UDim2.fromScale(0.86, 0.13), BackgroundColor3 = INK, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, girl)
	local subtitle = make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, FontFace = Ui.TITLE, TextScaled = true, TextColor3 = PALE, Text = "Miss Mabel Sweetpea, aged 19" }, under)
	-- how the steam door works. This is the bit you came for
	local dial = card() f.cards.dial = dial
	dial.BackgroundColor3 = rgb(44, 40, 36)
	words(dial, 0.03, 0.1, "TO OPEN THE LOWER DOOR")
	local face = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.49), Size = UDim2.fromOffset(340, 340), BackgroundColor3 = PALE, BorderSizePixel = 0 }, dial))
	make("UIStroke", { Color = rgb(120, 112, 98), Thickness = 12 }, face)
	for n = 1, 7 do
		local a = rad((n - 4) * 40)
		local l = make("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(a) * 128, 0.5, -math.cos(a) * 128), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1, FontFace = Ui.TITLE, TextScaled = true, TextColor3 = INK, Text = tostring(n), ZIndex = 3 }, face)
		if n == number then f.target = l end
	end
	local needle = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 196), BackgroundTransparency = 1, ZIndex = 4 }, face)
	make("Frame", { Size = UDim2.fromScale(1, 0.62), BackgroundColor3 = INK, BorderSizePixel = 0 }, needle)
	round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(38, 38), BackgroundColor3 = INK, BorderSizePixel = 0, ZIndex = 5 }, face))
	local halo = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = f.target and f.target.Position or UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(78, 78), BackgroundTransparency = 1, ZIndex = 5, Visible = false }, face))
	make("UIStroke", { Color = INK, Thickness = 6 }, halo)
	local order = words(dial, 0.85, 0.13, "")
	-- one line on black
	local line = card() f.cards.line = line
	words(line, 0.36, 0.24, "She came back up again.")

	-- scratches, dust and flicker
	local scratch, dust = {}, {}
	for i = 1, 4 do scratch[i] = make("Frame", { Size = UDim2.new(0, i % 2 + 1, 1, 0), BackgroundColor3 = PALE, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 20 }, pic) end
	for i = 1, 12 do dust[i] = round(make("Frame", { BackgroundColor3 = i % 3 == 0 and PALE or INK, BackgroundTransparency = 0.25, BorderSizePixel = 0, ZIndex = 20 }, pic)) end
	local veil = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 21 }, pic)
	local burns = {}
	local lobes = {} -- the hole in the film as it melts: a ragged edge, made of lots of overlapping rounds
	for k = 1, 13 do lobes[k] = { a = k / 13 * math.pi * 2 + math.random() * 0.3, far = 0.2 + math.random() * 0.17, big = 0.42 + math.random() * 0.3 } end
	for i, c in { rgb(30, 14, 6), rgb(96, 42, 12), rgb(214, 112, 34), rgb(255, 214, 130), rgb(255, 250, 236) } do
		for k = 0, #lobes do table.insert(burns, { f = round(make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(0, 0), BackgroundColor3 = c, BorderSizePixel = 0, ZIndex = 21 + i }, pic)), i = i, lobe = lobes[k] }) end
	end
	local nextTick = 0
	local steady = Ui.settings.flashes == false
	f.gui, f.glow = gui, 1
	function f.draw(name, t, u) -- which card, seconds since it came on, and how far through it is
		for n, c in f.cards do c.Visible = n == name end
		local now = os.clock()
		if now > nextTick then
			nextTick = now + 1 / 14
			local jump = math.random() < 0.04 and 22 or 0
			pic.Position = UDim2.new(0.5, math.random(-2, 2), 0.5, math.random(-2, 2) + jump)
			for _, s in scratch do s.Position = UDim2.fromScale(math.random(), 0) s.Visible = math.random() < 0.55 end
			for _, d in dust do local z = math.random(3, 11) d.Size, d.Position, d.Visible = UDim2.fromOffset(z, z + math.random(0, 6)), UDim2.fromScale(math.random(), math.random()), math.random() < 0.35 end
			local k = steady and 0.05 or math.random() * 0.24
			veil.BackgroundTransparency = 1 - k
			f.glow = 1 - k * 1.4
		end
		if name == "lead" then
			count.Text = tostring(math.max(1, 3 - math.floor(t / 1.15)))
			sweep.Rotation = (t / 1.15 % 1) * 360
		elseif name == "girl" and f.kid then
			if arm and not arm.IsPlaying and not f.staring then arm:Play(0) end
			if f.staring then if arm and arm.IsPlaying then arm:AdjustSpeed(0) end end
			subtitle.Text = f.staring and "" or "Miss Mabel Sweetpea, aged 19"
			under.Visible = not f.staring
			local near = f.staring or 0
			lens.CFrame = CFrame.lookAt(V(0.2, 3 + near * 0.3, -11 + near * 8.1), V(0.7 * (1 - near), 2.4 + near * 0.75, 0)) * A(0, 0, near * 0.12)
		elseif name == "dial" then
			local k = smooth((t - 0.7) / 1.7)
			needle.Rotation = -140 + ((number - 4) * 40 + 140) * k + math.sin(t * 21) * 5 * math.max(0, 1 - k)
			local there = t > 2.45
			halo.Visible = there and (steady or t % 0.5 < 0.36)
			order.Text = there and "STEAM AT " .. number or ""
		end
	end
	function f.burn(k)
		for _, b in burns do
			local z = math.max(0, k * 1.5 - ({ 0, 0.045, 0.085, 0.13, 0.17 })[b.i]) * 900
			local l = b.lobe
			local wob = l and 1 + math.sin(k * 9 + l.a * 5) * 0.08 or 1
			b.f.Position = UDim2.new(0.54, l and math.cos(l.a) * l.far * z * 1.15 * wob or 0, 0.44, l and math.sin(l.a) * l.far * z * wob or 0)
			b.f.Size = l and UDim2.fromOffset(z * l.big * 1.1, z * l.big) or UDim2.fromOffset(z * 0.82, z * 0.74)
		end
	end
	function f.white() pic.BackgroundColor3 = rgb(255, 250, 232) for _, c in f.cards do c.Visible = false end for _, b in burns do b.f.Visible = false end end
	function f.destroy() gui:Destroy() if f.kid then f.kid:Destroy() end end
	return f
end

---------------------------------------------------------------- WATCHING IT
local bars = {}
for i = 0, 1 do bars[i + 1] = make("Frame", { Name = "FilmBar", AnchorPoint = Vector2.new(0, i), Position = UDim2.fromScale(0, i), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 16 }, Ui.gui) end
local cover = make("Frame", { Name = "FilmCut", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 17 }, Ui.gui)
local function shot(ax, ay, az, bx, by, bz) return CFrame.lookAt(O + V(ax, ay, az), O + V(bx, by, bz)) end
local LENS = V(0, 20.7, -1.85)
-- { when, what's on the screen, camera from, camera to, how wide }
local SHOTS = {
	{ 0, "lead", shot(3.9, 23.6, -10.4, 0.4, 23.2, 14), shot(3.72, 24.35, -3.9, 0.4, 29.6, 99), 52 },
	{ 4.4, "title", shot(0, 9.6, 22, 0, 21, 99), shot(0, 9.2, 28, 0, 22, 99), 50 },
	{ 8.4, "girl", shot(-9, 14, 46, 0, 29, 99), shot(-6, 16, 54, 0, 30, 99), 40 },
	{ 13.4, "dial", shot(0, 25, 58, 0, 30.5, 99), shot(0, 26, 63, 0, 31, 99), 34 },
	{ 18.8, "line", shot(0, 26, 63, 0, 31, 99), shot(0, 26, 63.6, 0, 31, 99), 34 },
	{ 20.4, "girl", shot(0, 27, 64, 0, 32, 99), shot(0, 30, 82, 0, 33.4, 99), 34 },
	{ 23.8, nil, shot(0, 11.6, 92, 0, 4.4, 56), shot(0, 9.6, 84, 0, 4.8, 56), 40 },
}
local ALL = 27
function on.film(number, crowd)
	local screen = map.Hall:FindFirstChild("Props") and map.Hall.Props:FindFirstChild("BingoScreen")
	if not screen then pcall(function() me:RequestStreamAroundAsync(O + V(0, 20, 80), 5) end) screen = map.Hall:WaitForChild("Props"):WaitForChild("BingoScreen", 5) end
	if not screen then return end
	local f = reel(screen, number)
	state.cine = true
	if Ui.hush then Ui.hush() end
	for _, b in bars do tween(b, 0.4, { Size = UDim2.fromScale(1, 0.09) }) end
	cover.BackgroundTransparency = 0
	tween(cover, 0.8, { BackgroundTransparency = 1 })
	-- nothing hanging in front of the picture, and no glass in the projection room window (you can't see a screen through glass)
	local hidden = {}
	local function hide(o) for _, d in o:GetDescendants() do if d:IsA("BasePart") and d.LocalTransparencyModifier < 1 then d.LocalTransparencyModifier = 1 table.insert(hidden, d) end end end
	local flags = map.Hall.Rooms:FindFirstChild("GH") and map.Hall.Rooms.GH.Furniture:FindFirstChild("Bunting")
	if flags then hide(flags) end
	for _, l in map.Hall.Lamps:GetChildren() do local p = l:GetPivot().Position - O if l:GetAttribute("Room") == "GH" and p.Y > 26 then hide(l) end end
	for _, w in map.Windows:GetChildren() do
		local p = w:GetPivot().Position - O
		if math.abs(p.X) < 1 and math.abs(p.Z) < 1 and math.abs(p.Y - 22.8) < 2 then for _, d in w:GetChildren() do if d:IsA("BasePart") and d.Material == Enum.Material.Glass then d.LocalTransparencyModifier = 1 table.insert(hidden, d) end end end
	end
	-- the lamp, the beam, and the light that comes off the screen
	local lit = make("SurfaceLight", { Name = "FilmLight", Face = Enum.NormalId.Front, Angle = 130, Range = 60, Brightness = 2, Color = rgb(255, 238, 206), Shadows = false }, screen)
	local hold = make("Part", { Name = "FilmBeam", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1, CFrame = CFrame.new(O + LENS) }, workspace)
	local a0, a1 = make("Attachment", {}, hold), make("Attachment", { Position = screen.Position - V(0, 0, 0.6) - (O + LENS) }, hold)
	local beams = {}
	for i = 0, 4 do beams[i + 1] = make("Beam", { Attachment0 = a0, Attachment1 = a1, Width0 = 0.6 * (1 - i * 0.18), Width1 = 16 * (1 - i * 0.18), FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Color = ColorSequence.new(rgb(255, 238, 206)), Transparency = NumberSequence.new(0.96, 0.99) }, hold) end -- (soft edges)
	local lamp = make("PointLight", { Range = 12, Brightness = 1.4, Color = rgb(255, 226, 180), Shadows = false }, hold)
	local drain = make("ColorCorrectionEffect", { Name = "FilmGrade", Enabled = false, Saturation = -0.85, Contrast = 0.22, TintColor = rgb(236, 240, 232) }, game:GetService("Lighting"))
	local sounds = {}
	local function loop(id, volume, speed, region)
		local p = make("AudioPlayer", { Asset = Config.asset(id), Looping = true, Volume = volume, PlaybackSpeed = speed or 1 }, Ui.audio)
		if region then p.LoopRegion = NumberRange.new(0, region) end
		Ui.wire(p, Ui.out) p:Play() table.insert(sounds, p)
		return p
	end
	local clatter = loop(S.tap, 0.22, 1.15, 0.085)
	local hiss = loop(S.static, 0.1, 0.9)
	local waltz = loop(S.band, 0.45, 0.9)

	local t0, now_, stage = os.clock(), nil, 0
	local tints = {}
	for _, model in crowd or {} do -- they've been dead a long time
		for _, p in typeof(model) == "Instance" and model:GetDescendants() or {} do if p:IsA("BasePart") then p.Color = p.Color:Lerp(rgb(126, 132, 136), 0.62) end end
	end
	local said = {}
	local function once(name, at, t, what) if t > at and not said[name] then said[name] = true what() end end
	RunService:BindToRenderStep("GrandmaOldFilm", Enum.RenderPriority.Camera.Value + 7, function()
		local t = os.clock() - t0
		local i = 1
		for k, s in SHOTS do if t >= s[1] then i = k end end
		local s = SHOTS[i]
		local till = SHOTS[i + 1] and SHOTS[i + 1][1] or ALL
		local u = math.clamp((t - s[1]) / (till - s[1]), 0, 1)
		local camera = workspace.CurrentCamera
		local view = camera.ViewportSize
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = s[3]:Lerp(s[4], i == 6 and u * u or smooth(u))
		camera.FieldOfView = math.deg(2 * math.atan(math.tan(rad(s[5]) / 2) * math.max(1, 1.5 / (view.X / view.Y))))
		drain.Enabled = s[2] == nil -- no colour left in them
		if i ~= now_ then now_ = i Ui.oneShot(S.tap, 0.5, 0.8) end
		if i == 6 then -- she comes closer, a jump at a time
			local k = t - s[1]
			f.staring = k < 1 and 0.12 or k < 1.75 and 0.45 or k < 2.35 and 0.74 or 1
			if f.staring ~= stage then stage = f.staring Ui.oneShot(S.gavel, 0.5 + stage * 0.6, 0.6) Ui.shake(0.15 + stage * 0.4, 0.3) end
			f.burn(math.max(0, (k - 2.7) / 0.7))
		end
		if s[2] then f.draw(s[2], t - s[1], u) else f.white() f.glow = Ui.settings.flashes == false and 0.8 or 0.55 + math.random() * 0.5 end
		lit.Brightness, lamp.Brightness = (s[2] and 2.4 or 5.5) * f.glow, 1.4 * f.glow
		for _, b in beams do b.Transparency = NumberSequence.new(1 - 0.05 * f.glow, 1 - 0.014 * f.glow) end
		waltz.PlaybackSpeed = t < 18.4 and 0.9 or math.max(0.2, 0.9 - (t - 18.4) * 0.3)
		once("one", 4.7, t, function() if Ui.speak then Ui.speak("The newsreel", "Saint Morwen, nineteen thirty one. The village hall is open at last.") end end)
		once("two", 9.4, t, function() if Ui.speak then Ui.speak("The newsreel", "Miss Mabel Sweetpea calls the numbers. Isn't she a picture?") end end)
		once("three", 13.8, t, function() if Ui.speak then Ui.speak("The newsreel", "To open the lower door, turn the steam to " .. number .. ".") end end)
		once("four", 23.8, t, function() waltz.Volume, hiss.Volume = 0, 0.3 clatter.PlaybackSpeed = 1.9 Ui.oneShot(S.boards, 0.6, 0.7) end)
		once("grins", 24.4, t, function() for _, m in crowd or {} do if typeof(m) == "Instance" then m:SetAttribute("Face", "wrong") end end end)
		once("five", 24.6, t, function() Ui.oneShot(Config.Stingers[2], 0.7) Ui.oneShot(S.heartbeat, 1.2, 1, 3) end)
		once("six", 26.35, t, function() cover.BackgroundTransparency = 0 clatter.Volume, hiss.Volume = 0, 0 Ui.oneShot(S.gavel, 1, 0.5) end)
	end)
	while os.clock() - t0 < ALL and not state.ending and not state.scaring do task.wait() end
	RunService:UnbindFromRenderStep("GrandmaOldFilm")
	f.destroy() lit:Destroy() hold:Destroy() drain:Destroy()
	for _, d in hidden do d.LocalTransparencyModifier = 0 end
	for _, p in sounds do p:Destroy() end
	state.cine = nil
	for _, b in bars do tween(b, 0.4, { Size = UDim2.fromScale(1, 0) }) end
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
	cover.BackgroundTransparency = 0
	tween(cover, 0.9, { BackgroundTransparency = 1 })
end

event.OnClientEvent:Connect(function(kind, ...) if on[kind] then on[kind](...) end end)
