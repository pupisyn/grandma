-- THE ENDING: a last bit of film, and a slip of paper that says what you've earned.
-- Got out? You're on the bus home (is anybody sat behind you?). Didn't? There's a new picture on Grandma's wall.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Film = require(RS:WaitForChild("GrandmaFilm"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local me = Players.LocalPlayer
local make, text, tween, state = Ui.make, Ui.text, Ui.tween, Ui.state
local V, A, noise, smooth, rgb = Vector3.new, CFrame.Angles, math.noise, Film.smooth, Color3.fromRGB
local CREAM, INKY, RED = rgb(240, 230, 204), rgb(62, 38, 30), rgb(168, 34, 30)
local now -- the ending on screen: { gui, stop }

local function finish()
	local n = now
	if not n then return end
	now = nil
	RunService:UnbindFromRenderStep("GrandmaEnding")
	if n.stop then pcall(n.stop) end
	n.gui:Destroy()
	state.cine, state.mood, state.moodArea = nil, nil, nil
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
	if Ui.setMood then Ui.setMood(true) end
end
local function shoot(n, f) -- f(t) gives the camera and its zoom
	local t0 = os.clock()
	local before = t0
	RunService:BindToRenderStep("GrandmaEnding", Enum.RenderPriority.Camera.Value + 7, function()
		if now ~= n then return end
		local camera, t = workspace.CurrentCamera, os.clock()
		local cf, fov = f(t - t0, math.min(t - before, 0.1))
		before = t
		camera.CameraType, camera.FieldOfView, camera.CFrame = Enum.CameraType.Scriptable, fov, cf
	end)
end

---------------------------------------------------------------- THE BUS HOME
local function busHome(n, e)
	local BASE = Film.BUS
	state.mood, state.moodArea = "ride", "lobby"
	local bus = Film.bus(e.riders)
	n.stop = bus.destroy
	local function loop(id, volume, speed) local p = make("AudioPlayer", { Asset = Config.asset(id), Looping = true, Volume = 0, PlaybackSpeed = speed }, n.gui) Ui.wire(p, Ui.bus.ambience) p:Play() tween(p, 1.2, { Volume = volume }) end
	loop(Config.Sounds.engine, 0.4, 0.8) loop(Config.Sounds.windowRain, 0.4, 1)
	shoot(n, function(t, dt)
		bus.slide(44 * dt)
		if t < 6.2 then
			local x = smooth(t / 6.2)
			return CFrame.lookAt(BASE + V(7.4 + x * 1.6, 4.2 + x * 1.6, 25 + x * 13), BASE + V(-0.6, 5.2, 6)) * A(0, 0, noise(t * 3) * 0.004), 48
		end
		local x = smooth((t - 6.2) / 7)
		return CFrame.lookAt(BASE + V(0.5 - x * 0.3, 6.6 - x * 0.1, -12.2 + x * 1.5), BASE + V(-0.2 - x * 0.5, 5.4 + x * 0.1, 6)) * A(noise(t * 6, 1) * 0.004, 0, noise(t * 5, 3) * 0.006), 54 - x * 10
	end)
	task.spawn(function() -- did anybody check the back seat?
		if e.key == "burn" or e.key == "early" or e.key == "mended" or e.key == "house" then return end
		task.wait(9.6)
		if now ~= n then return end
		bus.lights(false)
		Ui.oneShot(Config.Sounds.zap, 0.5)
		task.wait(0.7)
		if now ~= n then return end
		Film.show(bus.back, true)
		bus.lights(true)
		Ui.oneShot(Config.Sounds.stab, 0.45)
	end)
end

---------------------------------------------------------------- A NEW PICTURE ON THE WALL
local function newPicture(n)
	local base = Film.PARLOUR
	state.mood, state.moodArea = "title", "house"
	local room = Film.parlour()
	n.stop = room.destroy
	local frame, best -- the one to the right of the fire
	for _, m in room.set:GetChildren() do
		if m.Name == "portrait" then
			local d = (m:GetPivot().Position - (base + V(8.2, 8.8, -11.96))).Magnitude
			if not best or d < best then frame, best = m, d end
		end
	end
	local at = frame and frame:GetPivot().Position or base + V(8.2, 8.8, -11.96)
	local sg = frame and frame:FindFirstChildWhichIsA("SurfaceGui", true)
	if sg then -- (people only show up in a picture if it belongs to your screen, so this one's hung in front of the old one)
		local old = sg
		old.Enabled = false
		sg = make("SurfaceGui", { Name = "GrandmaNewPicture", Adornee = old.Adornee or old.Parent, Face = old.Face, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(400, 500), LightInfluence = 0.25, Brightness = 1.1, ResetOnSpawn = false }, me.PlayerGui)
		n.stop = function() room.destroy() sg:Destroy() end
		local back = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(74, 58, 44), BorderSizePixel = 0 }, sg)
		make("UIGradient", { Rotation = 90, Color = ColorSequence.new(rgb(255, 255, 255), rgb(120, 104, 90)) }, back)
		local face = make("ViewportFrame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ImageColor3 = rgb(236, 206, 160), Ambient = rgb(120, 104, 92), LightColor = rgb(255, 226, 180), LightDirection = V(-0.6, -0.7, 0.8) }, back)
		pcall(function()
			local kid = Look.kid(Look.of(me))
			kid:PivotTo(CFrame.new(0, 1.9, 0))
			kid.Parent = make("WorldModel", {}, face)
			face.CurrentCamera = make("Camera", { FieldOfView = 30, CFrame = CFrame.lookAt(V(0.7, 3.1, -4.6), V(0, 2.72, 0)) }, face)
		end)
	end
	local function loop(id, volume) local p = make("AudioPlayer", { Asset = Config.asset(id), Looping = true, Volume = 0 }, n.gui) Ui.wire(p, Ui.bus.ambience) p:Play() tween(p, 1.2, { Volume = volume }) end
	loop(Config.Sounds.fire, 0.5) loop(Config.Sounds.windowRain, 0.3)
	shoot(n, function(t)
		room.rock = 1 - smooth((t - 1.6) / 1.4)
		room.look = smooth((t - 3) / 1.9)
		if t < 6 then
			local x = smooth(t / 6)
			return CFrame.lookAt(base + V(-2.6 + x * 1.2, 5.6, 8.4 - x * 4.6), base + V(0.6, 5 + x * 0.2, -3.4)), 52 - x * 8
		end
		local x = smooth((t - 6) / 7)
		return CFrame.lookAt(base + V(4.4 + x * 2, 7.2 + x * 0.9, -2.2 - x * 3.2), at + V(0, -0.1, 0)), 46 - x * 8
	end)
	task.delay(5, function() if now == n then Ui.oneShot(Config.Sounds.creak, 0.5, 0.7, 2) end end)
	task.delay(6.1, function() if now == n then Ui.oneShot(Config.Sounds.stab, 0.4) end end)
end

---------------------------------------------------------------- THE WORDS AND THE SLIP
function Ui.showEnding(e)
	finish()
	state.cine = true
	local gui = make("ScreenGui", { Name = "GrandmaEnding", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 45, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me.PlayerGui)
	local n = { gui = gui }
	now = n
	local black = make("Frame", { Name = "Black", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 1 }, gui)
	tween(black, 0.7, { BackgroundTransparency = 0 })
	task.wait(0.8)
	if now ~= n then return end
	local ok, err = pcall(e.good and busHome or newPicture, n, e)
	if not ok then warn("Grandma ending:", err) end
	if Ui.setMood then Ui.setMood(true) end
	for _, q in { { 90, UDim2.fromScale(0, 0.45), UDim2.fromScale(1, 0.55), true }, { 0, UDim2.fromScale(0.55, 0), UDim2.fromScale(0.45, 1), true } } do -- darker where the words are
		local f = make("Frame", { Position = q[2], Size = q[3], BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 }, gui)
		make("UIGradient", { Rotation = q[1], Transparency = NumberSequence.new(1, 0.25) }, f)
	end
	for _, y in { 0, 1 } do make("Frame", { AnchorPoint = Vector2.new(0, y), Position = UDim2.fromScale(0, y), Size = UDim2.fromScale(1, 0.07), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 }, gui) end
	local page = make("Frame", { Name = "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 5 }, gui)
	local v = workspace.CurrentCamera.ViewportSize
	local k = math.clamp(math.min(v.X / 1300, v.Y / 760), 0.5, 1.3)
	make("UIScale", { Scale = k }, page)
	page.Size = UDim2.fromScale(1 / k, 1 / k)
	local narrow = v.X / k < 1150

	-- how it ended
	local box = make("Frame", { Size = UDim2.fromOffset(narrow and 560 or 720, 240), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 56, 1, -84), BackgroundTransparency = 1 }, page)
	local top = text({ Size = UDim2.new(1, 0, 0, 34), FontFace = Ui.TITLE, TextSize = 30, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 1, Text = "The end" }, box)
	local title = text({ Size = UDim2.new(1, 0, 0, 112), Position = UDim2.fromOffset(0, 34), FontFace = Ui.TITLE, TextScaled = true, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = e.good and Ui.BONE or Ui.BLOOD, Text = e.title }, box)
	make("UITextSizeConstraint", { MaxTextSize = 100 }, title)
	local words = text({ Size = UDim2.new(1, 0, 0, 80), Position = UDim2.fromOffset(4, 152), TextSize = 24, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 1, Text = e.words }, box)
	title.MaxVisibleGraphemes = 0
	tween(black, 1.4, { BackgroundTransparency = 1 })
	task.delay(0.8, function()
		tween(top, 0.8, { TextTransparency = 0 })
		for i = 1, 60 do title.MaxVisibleGraphemes = i task.wait(0.05) end
	end)
	task.delay(2.2, tween, words, 1, { TextTransparency = 0 })

	-- a paying-out slip, printed a line at a time
	local slip = make("Frame", { Name = "Slip", Size = UDim2.fromOffset(350, 0), AutomaticSize = Enum.AutomaticSize.Y, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -54, 0, -500), Rotation = 1.6, BackgroundColor3 = CREAM, BorderSizePixel = 0 }, page)
	make("UIGradient", { Rotation = 80, Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(214, 198, 166)) }, slip)
	make("UIStroke", { Color = rgb(120, 96, 70), Thickness = 1.5, Transparency = 0.4 }, slip)
	make("UIPadding", { PaddingLeft = UDim.new(0, 24), PaddingRight = UDim.new(0, 24), PaddingTop = UDim.new(0, 20), PaddingBottom = UDim.new(0, 22) }, slip)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 5) }, slip)
	local order, lines = 0, {}
	local function put(props) -- one line of the slip, hidden until it's printed
		order += 1
		local base = { LayoutOrder = order, Visible = false, TextStrokeTransparency = 1, TextColor3 = INKY, TextSize = 18 }
		for key, val in props do base[key] = val end
		local l = text(base, slip)
		table.insert(lines, l)
		return l
	end
	local function row(left, right, colour, size)
		local l = put({ Size = UDim2.new(1, 0, 0, (size or 18) + 6), Text = left, TextSize = size or 18, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = colour or INKY })
		text({ Size = UDim2.fromScale(1, 1), Text = right, TextSize = size or 18, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = colour or INKY, TextStrokeTransparency = 1 }, l)
		return l
	end
	local function rule() put({ Size = UDim2.new(1, 0, 0, 12), Text = string.rep("- ", 22), TextSize = 14, TextTransparency = 0.4, ClipsDescendants = true }) end
	put({ Size = UDim2.new(1, 0, 0, 40), Text = "Mabel's Bingo", FontFace = Ui.TITLE, TextSize = 36, TextColor3 = RED })
	put({ Size = UDim2.new(1, 0, 0, 20), Text = "St Morwen. Paying out since 1931", TextSize = 15 })
	rule()
	row(e.mode:sub(1, 1) .. e.mode:sub(2):lower() .. " game", e.clock)
	row("Got out", e.escaped .. " of " .. e.players)
	row("Your jobs", tostring(e.tasks))
	row("Mistakes", tostring(e.mistakes))
	rule()
	for _, r in e.rows do row(r[1], "+" .. r[2]) end
	if not e.reached then put({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextSize = 15, TextTransparency = 0.35, TextXAlignment = Enum.TextXAlignment.Left, Text = "Secret goal missed: " .. e.goal }) end
	local total = row("Buttons", "+" .. e.total, RED, 28)
	local prize -- won a crate (Hard and Nightmare)
	if e.crate then
		local case = Config.Cosmetics.case(e.crate)
		prize = put({ Size = UDim2.new(1, 0, 0, 58), Text = "", BackgroundTransparency = 0, BackgroundColor3 = case.colour:Lerp(Color3.new(0, 0, 0), 0.45), BorderSizePixel = 0 })
		Ui.corner(prize, 6)
		make("UIStroke", { Color = case.colour, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, prize)
		text({ Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 4), FontFace = Ui.TITLE, TextSize = 25, TextColor3 = rgb(255, 236, 200), Text = (e.crates or 1) > 1 and "You won " .. e.crates .. " " .. case.name .. "s!" or "You won a " .. case.name .. "!" }, prize)
		text({ Size = UDim2.new(1, -20, 0, 20), Position = UDim2.fromOffset(10, 32), TextSize = 14, TextColor3 = case.colour:Lerp(Color3.new(1, 1, 1), 0.55), Text = "Open it at Lost Property" }, prize)
	end
	row(e.fresh and "NEW ending found" or "Endings found", (e.found or 0) .. " of " .. (e.all or 0), e.fresh and RED or INKY, e.fresh and 20 or 16)
	for i, b in e.badges do if i <= 5 then row("New badge", b, rgb(128, 92, 24), 16) end end
	if #e.badges > 5 then row("", "and " .. #e.badges - 5 .. " more", rgb(128, 92, 24), 16) end
	put({ Size = UDim2.new(1, 0, 0, 24), Text = "Come again.", FontFace = Ui.TITLE, TextSize = 22 })
	task.wait(1.6)
	if now ~= n then return end
	tween(slip, 0.6, { Position = UDim2.new(1, -54, 0, 84) }, Enum.EasingStyle.Quad)
	for _, l in lines do
		if now ~= n then return end
		l.Visible = true
		local big = l == total or l == prize
		Ui.oneShot(big and Config.Sounds.gavel or Config.Sounds.tap, big and 0.6 or 0.25, big and 1 or 1.7, 0.4)
		if l == prize then Ui.oneShot(Config.Sounds.bell, 0.6, 1.2, 1) end
		task.wait(big and 0.7 or 0.26)
	end
end
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind) if kind == "clear" and now then finish() end end)
