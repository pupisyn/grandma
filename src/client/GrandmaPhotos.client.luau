-- PHOTOS FOR GRANDMA'S ALBUM. You look through her old camera, line it up and hold still. FLASH! Then you watch the photo develop...
-- It's a real photo of your own screen (CaptureService). She's only in front of you behind the flash, so you only ever see her in the picture.
-- What there is to photograph is in Server.GrandmaExplore.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local CaptureService = game:GetService("CaptureService")
local PromptService = game:GetService("ProximityPromptService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Look = require(RS:WaitForChild("GrandmaLook"))
local Film = require(RS:WaitForChild("GrandmaFilm"))
local me = Players.LocalPlayer
local map = workspace:WaitForChild("GrandmaGame")
local make, text, tween, state = Ui.make, Ui.text, Ui.tween, Ui.state
local V, A, rad, S = Vector3.new, CFrame.Angles, math.rad, Config.Sounds
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local FOV, SQUARE = 58, 0.76 -- how far the camera zooms, and how much of the screen's height ends up in the photo
local HAND = Font.new("rbxasset://fonts/families/IndieFlower.json", Enum.FontWeight.Bold)
local function sideOf() local v = workspace.CurrentCamera.ViewportSize return math.floor(math.min(v.Y * SQUARE, v.X * 0.92)) end

---------------------------------------------------------------- LOOKING THROUGH IT
local finder = make("Frame", { Name = "Viewfinder", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 4 }, Ui.gui)
local masks = {}
for i = 1, 4 do masks[i] = make("Frame", { Name = "Mask", BackgroundColor3 = rgb(8, 6, 6), BackgroundTransparency = 0.04, BorderSizePixel = 0 }, finder) end
local window = make("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }, finder)
make("UIStroke", { Color = rgb(52, 38, 30), Thickness = 9 }, window)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, window)
for _, c in { { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } } do -- the corners of the frame
	local at = UDim2.new(0.06 + c[1] * 0.88, 0, 0.06 + c[2] * 0.88, 0)
	for _, d in { { 34, 3 }, { 3, 34 } } do make("Frame", { AnchorPoint = Vector2.new(c[1], c[2]), Position = at, Size = UDim2.fromOffset(d[1], d[2]), BackgroundColor3 = Ui.BONE, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, window) end
end
local ring = make("Frame", { Name = "Ring", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.3, 0.3), BackgroundTransparency = 1 }, window)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, ring)
local ringLine = make("UIStroke", { Color = Ui.BONE, Thickness = 3 }, ring)
local dot = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(6, 6), BackgroundColor3 = Ui.BONE, BorderSizePixel = 0 }, window)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
local what = text({ Name = "What", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.985), Size = UDim2.fromScale(0.9, 0.075), FontFace = Ui.TITLE, TextScaled = true, TextColor3 = Ui.GOLD }, window)
local help = text({ Name = "Help", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.02), Size = UDim2.fromScale(0.86, 0.05), TextScaled = true, TextColor3 = Ui.BONE }, window)
local track = make("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.89), Size = UDim2.new(0.4, 0, 0, 7), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, window)
local fill = make("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0 }, track)
local away = Ui.button({ Name = "PutDown", Size = UDim2.fromOffset(230, 46), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -30, 1, -24), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.2, TextSize = 20, Text = "PUT IT DOWN", Visible = false, ZIndex = 9 }, Ui.safe)
local flash = make("Frame", { Name = "Flash", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 33 }, Ui.gui)
local gloom = make("Frame", { Name = "PhotoGloom", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 30 }, Ui.gui)
local blur = make("BlurEffect", { Name = "GrandmaFocus", Size = 0, Enabled = false }, Lighting)

---------------------------------------------------------------- WHO ELSE IS IN THE PICTURE
local function copyOf(source) -- a copy of her, kept under the ground until the flash
	if not source or not source.Parent then return nil end
	local g = source:Clone()
	if not g then return nil end
	for _, d in g:GetDescendants() do
		if d:IsA("BaseScript") or d:IsA("ProximityPrompt") or d:IsA("AudioPlayer") or d:IsA("AudioEmitter") or d:IsA("BillboardGui") or d:IsA("Highlight") then d:Destroy()
		elseif d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch, d.LocalTransparencyModifier = false, false, false, 0 end
	end
	for _, n in { "At", "LookAt", "LookAtPos", "HeadTrack", "Speed", "Talking", "Hunter" } do g:SetAttribute(n, nil) end
	local root, hum = g:FindFirstChild("HumanoidRootPart"), g:FindFirstChildOfClass("Humanoid")
	if not root or not hum or not g:FindFirstChild("Head") then g:Destroy() return nil end
	g.Name = "InThePhoto"
	root.Anchored = true
	root.CFrame = CFrame.new(Place.ORIGIN - V(0, 420, 0))
	g.Parent = workspace
	if Ui.pullFace then Ui.pullFace(g, "wrong") end -- (GrandmaFaces)
	local animator = hum:FindFirstChildOfClass("Animator") or make("Animator", {}, hum)
	pcall(function()
		local t = animator:LoadAnimation(make("Animation", { AnimationId = Config.anim("granIdle") }, g))
		t.Looped = true
		t:Play(0)
	end)
	return { model = g, root = root, head = g.Head, bend = Film.bender(g) }
end
local function you(at) -- and you, in whatever you're wearing
	local ok, kid = pcall(Look.kid, Look.of(me))
	if not ok or not kid then return nil end
	local bits = { kid }
	kid.HumanoidRootPart.CFrame = at
	kid.Parent = workspace
	pcall(function()
		local W = require(RS:WaitForChild("GrandmaWearables", 2))
		task.wait()
		for _, slot in { "Head", "Back" } do
			local rig = W.build(me:GetAttribute(slot) or "")
			if rig then
				rig.model.Parent = workspace
				table.insert(bits, rig.model)
				W.pose(rig, { Head = kid.Head.CFrame, Torso = kid.UpperTorso.CFrame, Floor = kid.UpperTorso.Position.Y - 1.4, kT = 0.78 }, kid.Head.Size.Y / 1.2, os.clock(), { speed = 0, dt = 1 / 60 })
			end
		end
	end)
	return bits, kid
end
local function clear(a, b) return not Place.wallBetween(a, b, 0) end
local function inTheWay(from, to) -- furniture counts too
	local p = RaycastParams.new()
	p.FilterDescendantsInstances = { me.Character }
	p.FilterType = Enum.RaycastFilterType.Exclude
	local hit = workspace:Raycast(from, to - from, p)
	return hit and (hit.Position - from).Magnitude or nil
end

---------------------------------------------------------------- TAKING IT
local shot -- the photo being taken
local tripodShown
local function shut()
	local s = shot
	if not s then return end
	shot = nil
	tripodShown(s, true)
	RunService:UnbindFromRenderStep("GrandmaPhoto")
	finder.Visible, away.Visible, blur.Enabled = false, false, false
	state.tasking, state.photo = false, nil
	PromptService.Enabled = true
	if s.ghost then s.ghost.model:Destroy() end
	if Ui.onBench then Ui.onBench(false) end
end
tripodShown = function(s, on) -- (you're looking through it, so you can't see it)
	for _, d in s.show.tripod and s.show.tripod:GetDescendants() or {} do if d:IsA("BasePart") then d.LocalTransparencyModifier = on and 0 or 1 end end
end
local function putDown()
	local s = shot
	if not s or s.snapped then return end
	s.send("close")
	shut()
end
away.Activated:Connect(putDown)
function Ui.photoOff() if shot and not shot.snapped then shut() end end

local WORDS = { far = "Hang on. Who's THAT?", near = "She wasn't there.", you = "That's you. That's NOW." }
local function develop(picture, u, v, s)
	local view = workspace.CurrentCamera.ViewportSize
	local w = math.floor(math.min(view.Y * 0.62, view.X * 0.8))
	local card = make("Frame", { Name = "Polaroid", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 1.6), Size = UDim2.fromOffset(w, w * 1.2), BackgroundColor3 = rgb(236, 231, 218), BorderSizePixel = 0, Rotation = 9, ZIndex = 32 }, Ui.gui)
	make("UICorner", { CornerRadius = UDim.new(0, 5) }, card)
	make("UIGradient", { Rotation = 80, Color = ColorSequence.new(Color3.new(1, 1, 1), rgb(214, 206, 190)) }, card)
	make("UIStroke", { Color = rgb(40, 30, 26), Thickness = 2, Transparency = 0.4 }, card)
	local hole = make("CanvasGroup", { Name = "Hole", Position = UDim2.fromScale(0.07, 0.06), Size = UDim2.fromOffset(w * 0.86, w * 0.86), BackgroundColor3 = rgb(20, 22, 26), BorderSizePixel = 0 }, card)
	local BASE = view.Y / sideOf() -- the photo is what was in the little window
	local pic = make("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(BASE, BASE), ScaleType = Enum.ScaleType.Crop, BackgroundTransparency = 1, ImageColor3 = rgb(255, 245, 226) }, hole)
	if typeof(picture) == "string" then pic.Image = picture
	elseif picture then local ok = pcall(function() pic.ImageContent = Content.fromObject(picture) end) if not ok then picture = nil end end
	if not picture then -- it hasn't come out: just black, and something shining
		u, v = 0.6, 0.42
		for _, x in { -0.045, 0.045 } do
			local eye = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5 + (0.1 + x) / BASE, 0.5 - 0.08 / BASE), Size = UDim2.fromScale(0.05, 0.05), BackgroundTransparency = 1, ZIndex = 2 }, pic)
			make("UICorner", { CornerRadius = UDim.new(1, 0) }, eye) make("UIStroke", { Color = rgb(220, 226, 230), Thickness = 3 }, eye)
		end
	end
	local edge = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 3 }, hole)
	make("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 26, Transparency = 0.72 }, edge)
	local fog = make("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(46, 52, 50), BorderSizePixel = 0, ZIndex = 4 }, hole)
	make("UIGradient", { Rotation = 60, Color = ColorSequence.new(rgb(255, 250, 230), rgb(120, 130, 140)) }, fog)
	local note = text({ Position = UDim2.fromScale(0.06, 0.8), Size = UDim2.fromScale(0.88, 0.16), FontFace = HAND, TextScaled = true, TextColor3 = rgb(38, 34, 66), TextStrokeTransparency = 1, Text = s.show.what }, card)
	make("UITextSizeConstraint", { MaxTextSize = math.floor(w * 0.085) }, note)

	Ui.oneShot(S.polaroid, 0.9)
	tween(gloom, 0.4, { BackgroundTransparency = 0.35 })
	tween(card, 0.7, { Position = UDim2.fromScale(0.5, 0.5), Rotation = -3 }, Enum.EasingStyle.Back)
	task.wait(0.75)
	tween(fog, 2.2, { BackgroundTransparency = 1 })
	tween(card, 2.6, { Rotation = -1 }, Enum.EasingStyle.Sine)
	task.wait(2.75)
	-- hang on
	local near = s.step ~= "far"
	local zoom = s.step == "far" and (s.zoom or 3.4) or s.step == "near" and 1.6 or 1.28
	Ui.oneShot(S.heartbeat, 1, 1, 1)
	task.wait(0.4)
	tween(pic, 0.3, { Size = UDim2.fromScale(BASE * zoom, BASE * zoom), Position = UDim2.fromScale(0.5 - (u - 0.5) * zoom, 0.5 - (v - 0.5) * zoom) }, Enum.EasingStyle.Quint)
	Ui.oneShot(near and Config.Stingers[1] or S.stab, near and 0.8 or 0.6)
	Ui.shake(near and 0.7 or 0.35, 0.6)
	note.Text, note.TextColor3 = WORDS[s.step], rgb(150, 20, 24)
	local t0 = os.clock()
	while os.clock() - t0 < (s.step == "you" and 2.5 or 1.9) do
		local j = math.max(0, 1 - (os.clock() - t0) * 1.6) * 7
		card.Position = UDim2.new(0.5, math.random(-1, 1) * j, 0.5, math.random(-1, 1) * j)
		task.wait(0.03)
	end
	tween(gloom, 0.5, { BackgroundTransparency = 1 })
	tween(card, 0.5, { Position = UDim2.fromScale(0.62, 1.7), Rotation = 24 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.6, function() card:Destroy() end)
	task.wait(0.25)
end

local function snap(s)
	s.snapped = true
	RunService:UnbindFromRenderStep("GrandmaPhoto")
	finder.Visible, away.Visible, blur.Enabled = false, false, false
	local camera = workspace.CurrentCamera
	local was = camera.CFrame
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	local ghost, bits, view = s.ghost, {}, was
	local posing
	if ghost and root then
		local hang = ghost.root.CFrame:ToObjectSpace(ghost.head.CFrame)
		local function headAt(at, toward) local flat = V(toward.X, at.Y, toward.Z) ghost.root.CFrame = CFrame.lookAt(at, flat) * CFrame.new(hang.Position):Inverse() end
		local function inFront() -- right in front of the camera, a bit to one side
			local far = math.clamp((inTheWay(was.Position, was.Position + was.LookVector * 7) or 9) - 0.9, 2.7, 4.9)
			headAt((was * CFrame.new(far * 0.2, far * 0.07, -far)).Position, was.Position)
			posing = RunService.PreSimulation:Connect(function() ghost.bend("Neck", A(0, 0, rad(-16))) ghost.bend("LeftShoulder", A(rad(62), 0, 0)) end)
		end
		if s.step == "far" then
			local spot
			local wide, tall, half = math.tan(rad(FOV / 2)) * SQUARE, V(1.7, 5.2, 1.7), 0.9
			local solid = OverlapParams.new()
			solid.FilterDescendantsInstances = { me.Character }
			local function fits(at) -- she's in the picture, nothing's in front of her face, and there's room for her
				local eyes = at + V(0, 6.1, 0)
				local p = was:PointToObjectSpace(eyes)
				if p.Z > -4 or math.abs(p.X / p.Z) > wide * half or math.abs(p.Y / p.Z) > wide * half or inTheWay(was.Position, eyes) then return false end
				for _, q in workspace:GetPartBoundsInBox(CFrame.new(at + V(0, 3.7, 0)), tall, solid) do if q.CanCollide and q.Transparency < 1 then return false end end
				return true
			end
			if fits(s.show.her) then spot = s.show.her else -- somewhere at the back of the picture, then
				local under = RaycastParams.new()
				under.FilterDescendantsInstances = { me.Character }
				under.RespectCanCollide = true
				local flat = CFrame.lookAlong(was.Position, was.LookVector * V(1, 0, 1))
				for _, far in { 30, 25, 21, 18, 15.5, 13.5, 11.5, 10 } do
					for _, turn in { 8, -8, 12, -12, 16, -16, 4, -4, 20, -20 } do
						local at = (flat * A(0, rad(turn), 0) * CFrame.new(0, 2.4, -far)).Position
						local floor = workspace:Raycast(at, V(0, -9, 0), under)
						if floor and fits(floor.Position) then spot = floor.Position break end
					end
					if spot then break end
				end
			end
			if spot then
				s.zoom = math.clamp((spot - was.Position).Magnitude / 6.5, 1.8, 4.6)
				local stand = ghost.root.Size.Y / 2 + ghost.model:FindFirstChildOfClass("Humanoid").HipHeight
				ghost.root.CFrame = CFrame.lookAt(spot + V(0, stand, 0), V(was.Position.X, spot.Y + stand, was.Position.Z))
			else inFront() s.step = "near" end
		elseif s.step == "near" then inFront()
		else
			-- a photo of YOU, from the front
			local head = root.Position + V(0, 1.2, 0)
			local dir = was.LookVector * V(1, 0, 1)
			dir = dir.Magnitude > 0.05 and dir.Unit or V(0, 0, -1)
			for _, turn in { 0, 40, -40, 80, -80, 130, -130, 180 } do
				local d = CFrame.Angles(0, rad(turn), 0):VectorToWorldSpace(dir)
				if not inTheWay(head, head + d * 7) and clear(head, head - d * 2.4) then dir = d break end
			end
			local far = math.min(inTheWay(head, head + dir * 7.4) or 9, 7.4) - 0.6
			view = CFrame.lookAt(head + dir * far + V(0, 1.1, 0), head + V(0, 0.95, 0)) * A(0, 0, rad(3))
			bits = you(CFrame.lookAlong(root.Position, dir)) or {}
			local stand = ghost.root.Size.Y / 2 + ghost.model:FindFirstChildOfClass("Humanoid").HipHeight
			local hum = me.Character:FindFirstChildOfClass("Humanoid")
			local floor = root.Position.Y - root.Size.Y / 2 - (hum and hum.HipHeight or 1)
			ghost.root.CFrame = CFrame.lookAlong(V(root.Position.X, floor + stand, root.Position.Z) - dir * 2.1, dir)
			posing = RunService.PreSimulation:Connect(function() -- a hand on each of your shoulders
				ghost.bend("Waist", A(rad(-36), 0, 0)) ghost.bend("Neck", A(rad(26), 0, rad(14)))
				ghost.bend("LeftShoulder", A(rad(52), 0, 0)) ghost.bend("RightShoulder", A(rad(52), 0, 0))
				ghost.bend("LeftElbow", A(rad(6), 0, 0)) ghost.bend("RightElbow", A(rad(6), 0, 0))
			end)
		end
	end
	-- the flash covers everything. The photo's taken underneath it
	local bright = Ui.settings.flashes ~= false
	-- a quick pop of the bulb, and then the shutter's shut while it takes the picture
	Ui.oneShot(S.camera, 1)
	if bright then
		flash.BackgroundColor3, flash.BackgroundTransparency = rgb(255, 246, 226), 0.62
		task.wait(0.05)
	end
	flash.BackgroundColor3, flash.BackgroundTransparency = rgb(6, 5, 5), 0
	local bulb = make("Part", { Name = "FlashBulb", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.1, CFrame = view * CFrame.new(0.8, 0.9, 0) }, workspace)
	make("PointLight", { Range = s.step == "far" and 46 or 18, Brightness = s.step == "far" and 0.75 or 0.4, Color = rgb(255, 240, 222), Shadows = true }, bulb)
	RunService:BindToRenderStep("GrandmaPhotoHold", Enum.RenderPriority.Last.Value + 10, function() camera.CFrame, camera.FieldOfView = view, FOV end)
	for _ = 1, 7 do RunService.PreRender:Wait() end -- (her joints and the light need a moment to catch up)
	local picture, got = nil, false
	local asked = pcall(function()
		CaptureService:TakeScreenshotCaptureAsync(function(result, capture)
			if result == Enum.ScreenshotCaptureResult.Success then picture = capture end
			got = true
		end, { UICaptureMode = Enum.UICaptureMode.None })
	end)
	local t0 = os.clock()
	while asked and not got and os.clock() - t0 < 2 do task.wait() end
	local u, v = 0.5, 0.5
	if ghost then
		local p, size = camera:WorldToViewportPoint(ghost.head.Position), camera.ViewportSize
		u, v = 0.5 + (p.X - size.X / 2) / sideOf(), 0.5 + (p.Y - size.Y / 2) / sideOf()
		if s.step == "you" then u, v = (u + 0.5) / 2, (v + 0.55) / 2 end -- (both of you)
	end
	RunService:UnbindFromRenderStep("GrandmaPhotoHold")
	camera.CFrame, camera.FieldOfView = was, 70
	if posing then posing:Disconnect() end
	bulb:Destroy()
	for _, b in bits do b:Destroy() end
	if ghost then ghost.model:Destroy() s.ghost = nil end
	state.photo = { fov = 70 }
	tween(flash, 0.22, { BackgroundTransparency = 1 })
	tripodShown(s, true)
	s.picture = picture
	local ok, err = pcall(develop, picture, math.clamp(u, 0.1, 0.9), math.clamp(v, 0.1, 0.9), s)
	if not ok then warn("Photo error:", err) end
	s.send("snap")
	shut()
end

local function frame(dt)
	local s = shot
	if not s then return end
	local camera = workspace.CurrentCamera
	local view, side = camera.ViewportSize, sideOf()
	window.Size = UDim2.fromOffset(side, side)
	local x, y = math.ceil((view.X - side) / 2), math.ceil((view.Y - side) / 2)
	masks[1].Size, masks[1].Position = UDim2.new(0, x, 1, 0), UDim2.fromOffset(0, 0)
	masks[2].Size, masks[2].Position = UDim2.new(0, x, 1, 0), UDim2.new(1, -x, 0, 0)
	masks[3].Size, masks[3].Position = UDim2.fromOffset(side, y), UDim2.fromOffset(x, 0)
	masks[4].Size, masks[4].Position = UDim2.fromOffset(side, y), UDim2.new(0, x, 1, -y)

	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root or not state.inMatch or state.scaring or state.cine then putDown() return end
	if (root.Position - s.from).Magnitude > 9 then Ui.toast("Too far away", "Go back to take the photo.") putDown() return end
	local c = camera.CFrame
	local d = s.show.look - c.Position
	local off = math.deg(math.acos(math.clamp(c.LookVector:Dot(d.Unit), -1, 1)))
	local turning = math.deg(math.acos(math.clamp(c.LookVector:Dot(s.last or c.LookVector), -1, 1))) / math.max(dt, 1e-3)
	s.last = c.LookVector
	s.turning = (s.turning or 0) + (turning - (s.turning or 0)) * math.min(1, dt * 8)
	local lined, still = off < 10.5, s.turning < 42
	s.focus = math.clamp(s.focus + (lined and still and dt / 0.95 or -dt * 0.7), 0, 1)
	local f = s.focus
	blur.Size = math.clamp((off - 9) / 22, 0, 1) * 8 + (1 - f) * 2
	local r = 0.34 - 0.2 * f + math.sin(os.clock() * 5) * 0.006
	ring.Size = UDim2.fromScale(r, r)
	ringLine.Color = lined and Ui.GOLD or Ui.BONE
	fill.Size = UDim2.fromScale(f, 1)
	local rel = c:PointToObjectSpace(s.show.look)
	help.Text = not lined and (off > 22 and (rel.Z > 0 and "Turn round" or math.abs(rel.X) > math.abs(rel.Y) and (rel.X > 0 and "Look right  >" or "<  Look left") or (rel.Y > 0 and "Look up" or "Look down")) or "Nearly. Put it in the ring") or not still and "Hold STILL" or "Hold still..."
	if math.floor(f * 6) > (s.beep or 0) then s.beep = math.floor(f * 6) Ui.oneShot(S.tap, 0.25, 1.8) elseif f < 0.05 then s.beep = 0 end
	if f >= 1 then task.spawn(snap, s) end
end

function Ui.takePhoto(show, send)
	if shot then return end
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then send("close") return end
	local s = { show = show, send = send, focus = 0, from = root.Position, step = show.step }
	shot = s
	-- up to the camera, and it's already pointing (nearly) the right way
	if show.stand then
		local at = Vector3.new(show.stand.X, root.Position.Y, show.stand.Z)
		if (at - root.Position).Magnitude < 10 then
			root.AssemblyLinearVelocity = Vector3.zero
			root.CFrame = CFrame.lookAt(at, Vector3.new(show.look.X, at.Y, show.look.Z))
			s.from = at
			local rng = Random.new()
			local side = rng:NextInteger(0, 1) * 2 - 1
			task.delay(0.05, function()
				local eye = workspace.CurrentCamera.CFrame.Position
				workspace.CurrentCamera.CFrame = CFrame.lookAt(eye, show.look) * A(rad(rng:NextNumber(-7, 5)), rad(side * rng:NextNumber(14, 22)), 0)
			end)
		end
	end
	tripodShown(s, false)
	state.tasking, state.photo = true, { fov = FOV, slow = 0 }
	PromptService.Enabled = false
	what.Text = show.what
	local pad, touch = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad, UserInputService.PreferredInput == Enum.PreferredInput.Touch
	away.Text = touch and "PUT IT DOWN" or pad and "PUT IT DOWN   [B]" or "PUT IT DOWN   [Q]"
	finder.Visible, away.Visible, blur.Enabled = true, true, true
	if Ui.onBench then Ui.onBench(true) end
	Ui.oneShot(S.motor, 0.5, 1.2, 1)
	RunService:BindToRenderStep("GrandmaPhoto", Enum.RenderPriority.Camera.Value + 6, frame)
	local ghost = copyOf(show.gran)
	if shot == s then s.ghost = ghost elseif ghost then ghost.model:Destroy() end
end

UserInputService.InputBegan:Connect(function(i)
	if shot and (i.KeyCode == Enum.KeyCode.Q or i.KeyCode == Enum.KeyCode.ButtonB) then putDown() end
end)
RS:WaitForChild("GrandmaTask").OnClientEvent:Connect(function(kind) if kind == "close" then Ui.photoOff() end end)
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind) if kind == "clear" or kind == "ending" then Ui.photoOff() end end)
