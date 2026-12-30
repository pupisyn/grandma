-- HOW IT ENDS: the picture gallery in the village garden. One picture for every way it can end (Config.Endings).
-- Found it? The dust sheet comes off, and the plate tells you what it's called and how you did it. Haven't? It's just ???
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local Show = require(RS:WaitForChild("GrandmaShow"))
local Items = require(RS:WaitForChild("GrandmaItemModels"))
local shapes = RS:WaitForChild("GrandmaShapes")
local me = Players.LocalPlayer
local make, text, state = Ui.make, Ui.text, Ui.state
local V, A, rgb, M, rad = Vector3.new, CFrame.Angles, Color3.fromRGB, Enum.Material, math.rad
local wall = workspace:WaitForChild("GrandmaGame"):WaitForChild("Lobby"):WaitForChild("EndingsWall", 60)
if not wall then return end
local base = wall:WaitForChild("Wall")

---------------------------------------------------------------- WHAT'S IN THE PICTURES
-- each one: sky = { top, bottom }, eye = { from, looking at, zoom }, draw(b, s). b(shape, size, where, colour, material, turn) puts a part in; s is a Show.stage
local function kid(s, want, at, turn, wear, head)
	local like = Look.of(me)
	for k, v in want or {} do like[k] = v end
	local ok, k = pcall(Look.kid, like)
	if not ok then return end
	k:PivotTo(CFrame.new(at + V(0, 1.9, 0)) * A(0, turn or 0, 0))
	k.Parent = s.world
	if wear then
		local W = require(RS:WaitForChild("GrandmaWearables"))
		local good, r = pcall(W.build, wear)
		if good and r then r.model.Parent = s.world pcall(W.pose, r, { Head = k.Head.CFrame, Torso = k.UpperTorso.CFrame, Floor = at.Y, kT = 0.78 }, k.Head.Size.Y / 1.2, 1, { speed = 0, dt = 0.05 }) end
	end
	return k
end
local function moon(b, x, y) b("ball", V(1.6, 1.6, 1.6), V(x, y, 9), rgb(250, 244, 214), M.Neon) end
local function bus(b, at, k, lit)
	local function q(x, y, z) return at + V(x, y, z) * k end
	b("box", V(5.2, 1.7, 2) * k, q(0, 1.3, 0), rgb(176, 32, 38)) b("box", V(5, 1, 1.9) * k, q(0, 2.55, 0), rgb(240, 234, 216)) b("box", V(5.1, 0.2, 2) * k, q(0, 3.1, 0), rgb(176, 32, 38))
	for i = -2, 2 do b("box", V(0.74, 0.7, 2.02) * k, q(i * 0.94, 2.55, 0), lit and rgb(255, 222, 140) or rgb(44, 52, 74), lit and M.Neon or M.Glass) end
	for _, x in { -1.6, 1.6 } do b("cyl", V(2.1, 0.9, 0.9) * k, q(x, 0.5, 0), rgb(26, 24, 26), M.Rubber, A(0, rad(90), 0)) end
end
local SCENES = {
	clean = { sky = { rgb(38, 46, 86), rgb(214, 128, 92) }, eye = { V(0.6, 2.6, -12), V(0.4, 2.1, 0), 34 }, draw = function(b)
		moon(b, -4.4, 5.6)
		b("ball", V(22, 8, 14), V(3, -3.7, 4), rgb(48, 74, 52), M.Grass)
		bus(b, V(0.4, 0.2, 0), 1, true)
		for i, x in { -5, 5.4 } do b("cone", V(2, 4.6, 2), V(x, 2.2, 3 + i), rgb(28, 48, 40), M.Grass) end
	end },
	some = { sky = { rgb(26, 30, 44), rgb(74, 82, 104) }, eye = { V(1.4, 3, -8), V(0, 1.5, 0), 34 }, draw = function(b, s)
		b("box", V(12, 0.2, 8), V(0, 0, 1), rgb(48, 42, 44), M.WoodPlanks)
		for _, x in { -1.7, 1.3 } do -- a bus seat with nobody on it, and one with only a teddy
			b("box", V(2.4, 0.5, 1.7), V(x, 1, 0), rgb(120, 30, 36), M.Fabric) b("box", V(2.4, 2.4, 0.5), V(x, 2.2, 0.8), rgb(120, 30, 36), M.Fabric) b("box", V(2.5, 0.2, 0.6), V(x, 3.4, 0.8), rgb(190, 180, 170), M.Metal)
		end
		b("ball", V(0.8, 0.9, 0.7), V(1.3, 1.65, 0), rgb(168, 116, 70), M.Fabric) b("ball", V(0.72, 0.66, 0.62), V(1.3, 2.3, 0), rgb(168, 116, 70), M.Fabric)
		for _, x in { -0.27, 0.27 } do b("ball", V(0.26, 0.26, 0.2), V(1.3 + x, 2.62, 0), rgb(140, 92, 56), M.Fabric) b("ball", V(0.09, 0.09, 0.09), V(1.3 + x * 0.5, 2.36, -0.3), rgb(20, 16, 16)) end
	end },
	caught = { sky = { rgb(40, 8, 12), rgb(104, 22, 24) }, eye = { V(0.8, 2.5, -8.6), V(0, 2.1, 0), 34 }, draw = function(b, s)
		b("box", V(14, 0.2, 9), V(0, -0.1, 1), rgb(52, 34, 30), M.WoodPlanks)
		kid(s, nil, V(0, 0, 0), 0.12)
		for i = 0, 11 do local a = i / 12 * math.pi * 2 b("cyl", V(4.8, 0.16, 0.16), V(math.sin(a) * 1.9, 2.4, math.cos(a) * 1.9), rgb(150, 106, 60), M.CorrodedMetal, A(0, 0, rad(90))) end
		b("ball", V(4, 1, 4), V(0, 4.8, 0), rgb(130, 90, 52), M.CorrodedMetal)
	end },
	sacrifice = { sky = { rgb(26, 14, 20), rgb(120, 46, 36) }, eye = { V(-1.6, 2.6, -7.6), V(0.4, 2.1, 0), 36 }, draw = function(b, s)
		b("box", V(14, 0.2, 9), V(0, -0.1, 1), rgb(46, 32, 30), M.WoodPlanks)
		local k = kid(s, nil, V(-0.7, 0, 0), 0.5)
		b("box", V(1.5, 1.3, 1), V(1.5, 0.65, 0), rgb(40, 34, 36), M.Metal) b("cyl", V(3.4, 0.24, 0.24), V(1, 2.4, 0), rgb(30, 28, 30), M.Metal, A(0, 0, rad(115))) b("ball", V(0.7, 0.7, 0.7), V(0.28, 3.96, 0), rgb(226, 34, 34), M.SmoothPlastic)
		for i = 1, 9 do b("ball", Vector3.one * (0.1 + i % 3 * 0.09), V(-4 + i * 0.95, 1.4 + (i * 37 % 30) / 8, 2 + i % 3), rgb(150, 126, 106), M.Slate) end
	end },
	burn = { sky = { rgb(70, 16, 8), rgb(255, 120, 30) }, eye = { V(0, 2.8, -10), V(0, 2.6, 0), 36 }, draw = function(b)
		for i, q in { { -2.3, 2.8 }, { -1, 4.6 }, { 0.6, 5.4 }, { 2, 3.6 }, { 0, 3 } } do
			b("drop", V(1.9, q[2], 1.6), V(q[1], q[2] / 2, 1 + i * 0.1), rgb(255, 92, 20), M.Neon) b("drop", V(1.1, q[2] * 0.62, 1.2), V(q[1], q[2] * 0.3, 0.2 + i * 0.1), rgb(255, 206, 80), M.Neon)
		end
		for i = 0, 9 do local a = i / 10 * math.pi * 2 b("cyl", V(4, 0.15, 0.15), V(math.sin(a) * 1.8, 2.2, math.cos(a) * 1.4), rgb(22, 14, 14), M.Metal, A(0, 0, rad(90))) end
		b("cyl", V(0.24, 3.9, 3.9), V(0, 4.2, 0), rgb(22, 14, 14), M.Metal, A(0, 0, rad(90)))
	end },
	family = { sky = { rgb(34, 10, 14), rgb(92, 26, 28) }, eye = { V(0, 3.4, -9), V(0, 2.2, 0), 34 }, draw = function(b, s)
		b("box", V(1.6, 0.3, 1.5), V(0, 1.1, 0.9), rgb(70, 40, 26), M.Wood) b("box", V(2, 4.6, 0.24), V(0, 2.7, 1.7), rgb(84, 48, 30), M.Wood) b("box", V(1.5, 3.2, 0.1), V(0, 2.9, 1.54), rgb(150, 24, 30), M.Fabric)
		local k = kid(s, nil, V(0, 0.2, 0.7), 0)
		if k then for _, x in { -0.235, 0.235 } do b("ball", Vector3.one * 0.3, (k.Head.CFrame * CFrame.new(x, 0.01, -0.55)).Position, rgb(255, 255, 255), M.Neon) end end
		b("box", V(9, 0.3, 2.6), V(0, 1.7, -1.6), rgb(226, 214, 186), M.Fabric) b("box", V(9, 1.4, 0.1), V(0, 1, -2.86), rgb(206, 192, 164), M.Fabric)
		for _, x in { -2.6, 2.6 } do b("cyl", V(1.3, 0.26, 0.26), V(x, 2.5, -1.4), rgb(240, 232, 210), M.SmoothPlastic, A(0, 0, rad(90))) b("drop", V(0.2, 0.44, 0.2), V(x, 3.4, -1.4), rgb(255, 196, 80), M.Neon) end
	end },
	early = { sky = { rgb(28, 40, 84), rgb(108, 132, 190) }, eye = { V(2.4, 3.4, -9), V(0, 1.7, 0), 34 }, draw = function(b)
		moon(b, -3.4, 5)
		b("box", V(9, 0.7, 3), V(0, 0.3, 0.6), rgb(48, 84, 62), M.Fabric) b("box", V(9, 3.4, 0.7), V(0, 1.9, 2.2), rgb(48, 84, 62), M.Fabric)
		b("cyl", V(1.3, 2.8, 2.8), V(0, 1.35, 0.3), rgb(30, 74, 62), M.Metal, A(0, 0, rad(90))) b("cyl", V(0.4, 3, 3), V(0, 2.2, 0.3), rgb(214, 172, 88), M.Metal, A(0, 0, rad(90))) b("ball", V(0.5, 0.4, 0.5), V(0, 2.5, 0.3), rgb(236, 196, 110), M.Metal)
		for i, x in { -0.5, 0.1, 0.7 } do b("pill", V(0.16, 1.1, 0.16), V(x, 3.4 + i % 2 * 0.2, 0.5), rgb(226, 230, 240), M.SmoothPlastic, A(0, 0, 0.3 * (i % 2 * 2 - 1))) end
	end },
	sleep = { sky = { rgb(14, 18, 36), rgb(52, 60, 96) }, eye = { V(3.2, 5.2, -7.6), V(0, 1.5, 0.4), 36 }, draw = function(b, s)
		b("box", V(3.4, 0.9, 5.6), V(0, 0.6, 0.6), rgb(84, 56, 40), M.Wood) b("box", V(3.6, 3, 0.3), V(0, 1.7, 3.4), rgb(84, 56, 40), M.Wood)
		b("cushion", V(2.6, 0.8, 1.5), V(0, 1.45, 2.4), rgb(236, 232, 222), M.Fabric)
		local k = kid(s, nil, V(0, 0, 0), 0)
		if k then k:PivotTo(CFrame.new(0, 1.7, 1.1) * A(rad(90), 0, 0) * A(0, math.pi, 0)) end
		b("box", V(3.7, 1.2, 3.6), V(0, 1.5, -0.6), rgb(150, 60, 74), M.Fabric) b("box", V(3.74, 0.5, 0.5), V(0, 2, 1.1), rgb(240, 234, 222), M.Fabric)
		b("pill", V(1.6, 7, 0.1), V(-3.4, 3, 4.4), rgb(8, 8, 14)) b("ball", V(1.5, 1.6, 0.1), V(-3.2, 6.6, 4.4), rgb(8, 8, 14)) -- somebody's at the end of the bed
	end },
	winner = { sky = { rgb(74, 20, 24), rgb(226, 120, 70) }, eye = { V(0.7, 3, -6.6), V(0, 2.6, 0), 34 }, draw = function(b, s)
		for _, x in { -1.1, 1.1 } do b("cyl", V(4.6, 0.24, 0.24), V(x, 2.6, 0.9), rgb(100, 56, 34), M.Wood, A(0, 0, rad(90))) end
		for i = 0, 4 do b("box", V(2.2, 0.3, 0.14), V(0, 1.6 + i * 0.75, 0.9), rgb(120, 68, 40), M.Wood) end
		kid(s, { skin = "skin_mabel", cover = "hat" }, V(0, 0.2, 0), 0.1, "hat_bun")
		for i, x in { -0.4, 0.4 } do b("cyl", V(1.9, 0.09, 0.09), V(x, 1.9, -1.1), rgb(226, 190, 110), M.Metal, A(0, 0, rad(i == 1 and 118 or 62))) end
	end },
	quiet = { sky = { rgb(16, 18, 30), rgb(60, 56, 74) }, eye = { V(0, 3, -10.4), V(0, 2.7, 0), 36 }, draw = function(b, s)
		b("box", V(16, 0.2, 10), V(0, -0.1, 1), rgb(58, 42, 36), M.WoodPlanks)
		kid(s, nil, V(-0.4, 0.1, -1.6), 0.4)
		for i = 0, 7 do -- and right behind you
			local side, n = i % 2 * 2 - 1, i // 2
			b("pill", V(0.26, 4.6, 0.26), V(side * (2 + n * 0.62), 3.4 + n * 0.3, 2.4), rgb(16, 12, 18), nil, A(0, 0, side * (0.75 + n * 0.12))) b("cone", V(0.24, 4.4, 0.24), V(side * (3.9 + n * 0.62), 2.6 + n * 0.4, 2.2), rgb(16, 12, 18), nil, A(math.pi, 0, side * 0.2))
		end
		b("ball", V(2.6, 2.2, 1), V(0, 5, 2.6), rgb(16, 12, 18)) for _, x in { -0.45, 0.45 } do b("ball", V(0.34, 0.34, 0.2), V(x, 5.1, 2), rgb(232, 238, 232), M.Neon) end
	end },
	mended = { sky = { rgb(250, 190, 120), rgb(255, 236, 190) }, eye = { V(1.2, 1.9, -5.6), V(0, 0.8, 0), 34 }, draw = function(b, s)
		for i = 0, 8 do b("box", V(0.34, 9, 0.1), V(0, 1.6, 5), rgb(255, 224, 150), M.Neon, A(0, 0, i / 9 * math.pi)) end
		b("cushion", V(4, 1.1, 2.8), V(0, 0, 0), rgb(150, 34, 46), M.Fabric)
		local g = Items.build("glasses") g:ScaleTo(1.9) g:PivotTo(CFrame.new(0, 0.95, 0) * A(-0.1, 0.12, 0)) g.Parent = s.world
	end },
	house = { sky = { rgb(120, 20, 40), rgb(255, 190, 70) }, eye = { V(0.5, 2.6, -7.4), V(0, 2.3, 0), 36 }, draw = function(b)
		for i = 0, 9 do b("box", V(0.5, 14, 0.1), V(0, 2.3, 5), rgb(255, 210, 100), M.Neon, A(0, 0, i / 10 * math.pi)) end
		b("box", V(4, 3.4, 0.16), V(0, 2.2, 0), rgb(246, 238, 216), M.Cardboard, A(0, 0, 0.06)) b("box", V(4, 0.6, 0.2), V(-0.1, 3.7, -0.02), rgb(190, 30, 38), M.Cardboard, A(0, 0, 0.06))
		for i = 0, 14 do local x, y = i % 5, i // 5 b("cyl", V(0.12, 0.58, 0.58), (A(0, 0, 0.06) * CFrame.new(-1.5 + x * 0.75, 2.85 - y * 0.85, -0.1)).Position, rgb(220, 34, 44), nil, A(0, rad(90), 0)) end
		b("star", V(1.6, 1.6, 0.4), V(1.9, 0.9, -0.6), rgb(255, 208, 70), M.Metal, A(0, 0, 0.2))
		for i = 1, 22 do b("box", V(0.2, 0.3, 0.04), V(math.sin(i * 5) * 4, 0.4 + (i * 53 % 50) / 10, -0.6 + math.cos(i * 3)), Color3.fromHSV(i * 0.137 % 1, 0.75, 1), nil, A(i, i, i)) end
	end },
}

---------------------------------------------------------------- PUTTING THEM UP
local list, spots = Config.Endings, {}
local function font(l, size) l.TextScaled = false l.TextSize = size return l end
for i, e in list do
	local canvas, plate = wall:WaitForChild("Canvas" .. i, 10), wall:WaitForChild("Plate" .. i, 10)
	if not canvas or not plate then continue end
	local sheet = {}
	for _, p in wall:GetChildren() do if p.Name == "Sheet" .. i or p.Name == "Fold" .. i then table.insert(sheet, { p, p.CFrame }) end end
	local gui = make("SurfaceGui", { Name = "Plate" .. i, Adornee = plate, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(495, 168), LightInfluence = 0.35, Brightness = 1.1, MaxDistance = 90, ResetOnSpawn = false }, me:WaitForChild("PlayerGui"))
	local title = text({ Position = UDim2.fromOffset(8, 2), Size = UDim2.new(1, -16, 0, 62), FontFace = Ui.TITLE, TextSize = 54, TextColor3 = Ui.GOLD, Text = "???" }, gui)
	local how = text({ Position = UDim2.fromOffset(12, 62), Size = UDim2.new(1, -24, 1, -68), TextScaled = true, TextWrapped = true, TextColor3 = Ui.BONE, Text = "How to get it: ???" }, gui)
	make("UITextSizeConstraint", { MaxTextSize = 29, MinTextSize = 12 }, how)
	spots[i] = { e = e, i = i, canvas = canvas, sheet = sheet, title = title, how = how, open = false }
end
local function paint(spot) -- the picture itself, made the first time it's needed
	if spot.made then return end
	spot.made = true
	local scene = SCENES[spot.e.key]
	local gui = make("SurfaceGui", { Name = "Picture" .. spot.i, Adornee = spot.canvas, Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(435, 375), LightInfluence = 0.15, Brightness = 1.15, MaxDistance = 90, ResetOnSpawn = false }, me.PlayerGui)
	local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, gui)
	if not scene then return end
	make("UIGradient", { Rotation = 90, Color = ColorSequence.new(scene.sky[1], scene.sky[2]) }, back)
	local v = Show.view({ Size = UDim2.fromScale(1, 1) }, back)
	local s = Show.stage(v)
	local function b(shape, size, at, colour, mat, turn)
		local p
		if shape == "box" then p = make("Part", {}, nil) elseif shape == "ball" then p = shapes.egg:Clone() p.UsePartColor = true elseif shape == "cyl" then p = make("Part", { Shape = Enum.PartType.Cylinder }, nil)
		else p = shapes[shape]:Clone() p.UsePartColor = true end
		p.Size, p.Color, p.Material, p.Anchored, p.CFrame = size, colour, mat or M.SmoothPlastic, true, CFrame.new(at) * (turn or CFrame.identity)
		p.Parent = s.world
		return p
	end
	local ok, err = pcall(scene.draw, b, s)
	if not ok then warn("Grandma gallery (" .. spot.e.key .. "):", err) end
	s.eye.FieldOfView, s.eye.CFrame = scene.eye[3], CFrame.lookAt(scene.eye[1], scene.eye[2])
	make("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 10, Transparency = 0.6 }, back)
end
local function words(spot)
	spot.title.Text, spot.how.Text = spot.e.title, spot.e.how
	spot.title.TextSize = #spot.e.title > 16 and 40 or 54
end
local function unveil(spot, slowly)
	if spot.open then return end
	spot.open = true
	paint(spot)
	if not slowly then for _, q in spot.sheet do q[1].LocalTransparencyModifier = 1 end words(spot) return end
	task.spawn(function() -- whoosh
		Ui.oneShot(Config.Sounds.flutter, 0.9, 0.7, 1.4)
		local t0 = os.clock()
		while os.clock() - t0 < 1.1 do
			local u = (os.clock() - t0) / 1.1
			for n, q in spot.sheet do
				q[1].CFrame = CFrame.new(math.sin(u * 5 + n * 0.6) * 0.3 * u, -7 * u * u, -1.6 * u) * q[2] * A(u * 1.1, 0, math.sin(n) * u * 0.5)
				q[1].LocalTransparencyModifier = math.clamp((u - 0.55) / 0.45, 0, 1)
			end
			task.wait()
		end
		for _, q in spot.sheet do q[1].LocalTransparencyModifier = 1 q[1].CFrame = q[2] end
		Ui.oneShot(Config.Sounds.bell, 0.7, 1.1, 1.5)
		words(spot)
	end)
end

---------------------------------------------------------------- READ THEM ALL (easier on a phone)
local win = Ui.window("Endings", 900, 640, "How It Ends")
local count = text({ Size = UDim2.new(1, 0, 0, 26), FontFace = Ui.TITLE, TextSize = 24, TextColor3 = Ui.GOLD }, win.body)
local page = make("ScrollingFrame", { Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -32), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = Ui.GOLD, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y }, win.body)
make("UIGridLayout", { CellSize = UDim2.fromOffset(412, 118), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder }, page)
local cards = {}
for i, e in list do
	local f = make("Frame", { LayoutOrder = i, BackgroundColor3 = rgb(62, 36, 34), BorderSizePixel = 0 }, page)
	Ui.corner(f, 9)
	local ring = make("UIStroke", { Color = rgb(110, 76, 50), Thickness = 2 }, f)
	local t = text({ Position = UDim2.fromOffset(14, 6), Size = UDim2.new(1, -28, 0, 30), FontFace = Ui.TITLE, TextSize = 26, TextXAlignment = Enum.TextXAlignment.Left }, f)
	local w = text({ Position = UDim2.fromOffset(14, 36), Size = UDim2.new(1, -28, 0, 34), TextSize = 14, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, f)
	local h = text({ Position = UDim2.fromOffset(14, 72), Size = UDim2.new(1, -28, 0, 42), TextSize = 14, TextWrapped = true, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, f)
	cards[i] = { e = e, ring = ring, t = t, w = w, h = h }
end
local function fill()
	local got = Ui.profile and Ui.profile.endings or {}
	local n = 0
	for _, c in cards do
		local on = got[c.e.key] == true
		if on then n += 1 end
		c.ring.Color = on and Ui.GOLD or rgb(84, 58, 48)
		c.t.Text, c.w.Text, c.h.Text = on and c.e.title or "???", on and c.e.words or "???", "How to get it: " .. (on and c.e.how or "???")
		c.t.TextColor3 = on and (c.e.good and rgb(170, 232, 150) or rgb(255, 120, 100)) or rgb(170, 150, 140)
		c.w.TextTransparency, c.h.TextTransparency = on and 0 or 0.5, on and 0 or 0.5
	end
	count.Text = n .. " of " .. #cards .. " found" .. (n >= #cards and ". That's all, folks!" or "")
end
local prompt = make("ProximityPrompt", { Name = "ReadThem", ActionText = "Read them all", ObjectText = "How it ends", HoldDuration = 0, MaxActivationDistance = 13, RequiresLineOfSight = false }, make("Attachment", { Position = V(0, -3, -2) }, base))
prompt.Triggered:Connect(function() fill() win.show() end)

---------------------------------------------------------------- WHICH ONES HAVE YOU GOT?
local first = true
local waiting = {}
local function near() local r = me.Character and me.Character:FindFirstChild("HumanoidRootPart") return r and (r.Position - base.Position).Magnitude or math.huge end
while true do
	task.wait(0.6)
	local p = Ui.profile
	if not p or state.inMatch then continue end
	for _, spot in spots do
		if p.endings[spot.e.key] and not spot.open and not waiting[spot] then
			if first then if near() < 160 then unveil(spot) else waiting[spot] = "quiet" end else waiting[spot] = "new" end
		end
	end
	first = false
	for spot, how in waiting do -- a new one? The sheet comes off when you're stood there to see it
		if how == "quiet" and near() < 160 then waiting[spot] = nil unveil(spot)
		elseif how == "new" and near() < 34 and not state.cine then waiting[spot] = nil unveil(spot, true) task.wait(0.8) end
	end
end
