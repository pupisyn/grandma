-- TALKING CLOSE-UPS: the camera glides to their face like a cutscene, black bars, their name, the words typed out
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local remote = RS:WaitForChild("GrandmaTalk")
local me = Players.LocalPlayer
local make, text, tween, state = Ui.make, Ui.text, Ui.tween, Ui.state

local gui = make("ScreenGui", { Name = "GrandmaTalkGui", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 8, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, me:WaitForChild("PlayerGui"))
local function bar(anchor)
	return make("Frame", { AnchorPoint = Vector2.new(0, anchor), Position = UDim2.fromScale(0, anchor), Size = UDim2.fromScale(1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0 }, gui)
end
local top, bottom = bar(0), bar(1)
local catch = make("TextButton", { Name = "Catch", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", Modal = true }, gui)
local panel = make("CanvasGroup", { Name = "Words", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(940, 196), BackgroundTransparency = 1 }, gui)
local scale = make("UIScale", {}, panel)
local sheet = make("Frame", { Size = UDim2.new(1, -8, 1, -30), Position = UDim2.fromOffset(4, 26), BackgroundColor3 = Color3.fromRGB(20, 14, 15), BackgroundTransparency = 0.08, BorderSizePixel = 0 }, panel)
Ui.corner(sheet, 12)
make("UIStroke", { Color = Ui.GOLD, Thickness = 2, Transparency = 0.2 }, sheet)
local tag = make("Frame", { Name = "NameTag", Position = UDim2.fromOffset(34, 2), Size = UDim2.fromOffset(0, 46), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = Color3.fromRGB(236, 225, 196), Rotation = -1.5, BorderSizePixel = 0, ZIndex = 3 }, panel)
Ui.corner(tag, 6)
make("UIStroke", { Color = Color3.fromRGB(120, 30, 28), Thickness = 2 }, tag)
make("UIPadding", { PaddingLeft = UDim.new(0, 22), PaddingRight = UDim.new(0, 22) }, tag)
local who = text({ Size = UDim2.fromOffset(0, 46), AutomaticSize = Enum.AutomaticSize.X, FontFace = Ui.TITLE, TextSize = 34, TextColor3 = Color3.fromRGB(138, 28, 26), TextStrokeTransparency = 1, ZIndex = 4 }, tag)
local words = text({ Size = UDim2.new(1, -150, 1, -72), Position = UDim2.fromOffset(40, 60), TextSize = 27, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, panel)
local nextBall = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -62, 1, -58), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = Color3.fromRGB(236, 225, 196), BorderSizePixel = 0, ZIndex = 3 }, panel)
Ui.corner(nextBall, UDim.new(1, 0))
local ringStroke = make("UIStroke", { Color = Color3.fromRGB(160, 34, 30), Thickness = 4 }, nextBall)
local key = text({ Size = UDim2.fromScale(1, 1), TextSize = 22, TextColor3 = Ui.BROWN, TextStrokeTransparency = 1, Text = "E", ZIndex = 4 }, nextBall)
local skipLine = text({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -110, 1, -30), Size = UDim2.fromOffset(300, 20), TextSize = 13, TextTransparency = 0.45, TextXAlignment = Enum.TextXAlignment.Right, Text = "hold to skip" }, panel)
local dof = make("DepthOfFieldEffect", { Name = "GrandmaTalkBlur", Enabled = false, FarIntensity = 0.28, NearIntensity = 0, InFocusRadius = 4, FocusDistance = 5 }, game:GetService("Lighting"))

local key_ = make("Part", { Name = "GrandmaTalkLamp", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2 })
make("PointLight", { Range = 9, Brightness = 0.8, Color = Color3.fromRGB(255, 224, 190), Shadows = false }, key_)
local now -- the conversation on screen
local returning = 0

local function hideMe(on)
	local char = me.Character
	for _, d in char and char:GetDescendants() or {} do
		if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier = on and 1 or 0 end
	end
end

local function finish(tellServer, hard)
	local c = now
	if not c then return end
	now = nil
	state.talker, state.talkName, state.talkMood = nil, nil, nil
	for p in state.unseen or {} do for _, q in p.Character and p.Character:GetDescendants() or {} do if q:IsA("BasePart") or q:IsA("Decal") then q.LocalTransparencyModifier = 0 end end end
	state.unseen = nil
	key_.Parent = nil
	RunService:UnbindFromRenderStep("GrandmaTalkCamera")
	if tellServer then remote:FireServer("done", c.id) end
	Ui.hush()
	tween(top, 0.35, { Size = UDim2.fromScale(1, 0) })
	tween(bottom, 0.35, { Size = UDim2.fromScale(1, 0) })
	tween(panel, 0.2, { GroupTransparency = 1 })
	catch.Visible = false
	if hard then -- something else wants the camera right now
		returning += 1
		workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
		workspace.CurrentCamera.FieldOfView = 70
		hideMe(false)
		state.talking = false
		Ui.safe.Visible = true
		dof.Enabled = false
		gui.Enabled = false
		return
	end
	-- glide back out
	returning += 1
	local n = returning
	local camera = workspace.CurrentCamera
	local from, t0 = camera.CFrame, os.clock()
	local fov = camera.FieldOfView
	RunService:BindToRenderStep("GrandmaTalkBack", Enum.RenderPriority.Camera.Value + 1, function()
		local a = math.min(1, (os.clock() - t0) / 0.4)
		if n ~= returning or a >= 1 or now then
			RunService:UnbindFromRenderStep("GrandmaTalkBack")
			if not now and n == returning then
				camera.CameraType = Enum.CameraType.Custom
				camera.CFrame = c.home
				camera.FieldOfView = 70
				hideMe(false)
				state.talking = false
				Ui.safe.Visible = true
				dof.Enabled = false
				gui.Enabled = false
			end
			return
		end
		local e = a * a * (3 - 2 * a)
		camera.CameraType = Enum.CameraType.Scriptable
		camera.CFrame = from:Lerp(c.home, e)
		camera.FieldOfView = fov + (70 - fov) * e
	end)
end

local function showLine(c)
	local l = c.lines[c.i]
	local said, mood = l, nil
	if type(l) == "table" then said, mood = l[1] or l.text or "", l[2] or l.mood end
	c.said, c.mood, c.typed, c.startedAt, c.full = tostring(said), mood, 0, os.clock(), utf8.len(tostring(said)) or #tostring(said)
	words.Text, words.MaxVisibleGraphemes = c.said, 0
	words.TextSize = mood == "shout" and 33 or mood == "whisper" and 22 or 27
	words.TextColor3 = mood == "wrong" and Color3.fromRGB(255, 130, 120) or Ui.BONE
	words.TextTransparency = mood == "whisper" and 0.15 or 0
	if mood == "shout" then Ui.shake(0.2, 0.4) end
	state.talker, state.talkName, state.talkMood = c.model, c.name, mood -- (GrandmaFaces)
	if Ui.speak then Ui.speak(c.name, c.said) end
	tag.Rotation = -6
	tween(tag, 0.3, { Rotation = -1.5 }, Enum.EasingStyle.Back)
end

local function advance()
	local c = now
	if not c or os.clock() - c.opened < 0.35 then return end
	if c.typed < c.full then
		c.typed = c.full
		words.MaxVisibleGraphemes = -1
		return
	end
	if c.shared then -- (everybody has to press. The server says when it's time for the next one)
		if not c.pressed then c.pressed = true remote:FireServer("next", c.id, c.i) Ui.oneShot(Config.Sounds.tap, 0.25, 1.2, 0.2) end
		return
	end
	c.i += 1
	if c.lines[c.i] then showLine(c) Ui.oneShot(Config.Sounds.tap, 0.25, 1.2, 0.2) else finish(true) end
end

local held -- when the button went down
local function press() if now then held = os.clock() end end
local function release()
	if not held then return end
	local long = os.clock() - held > 0.5
	held = nil
	if not long then advance() end
end
catch.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then press() end end)
catch.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then release() end end)
local KEYS = { [Enum.KeyCode.E] = true, [Enum.KeyCode.Space] = true, [Enum.KeyCode.Return] = true, [Enum.KeyCode.ButtonA] = true }
UserInputService.InputBegan:Connect(function(i) if KEYS[i.KeyCode] then press() end end)
UserInputService.InputEnded:Connect(function(i) if KEYS[i.KeyCode] then release() end end)

local function open(id, model, name, lines, opts)
	if type(lines) ~= "table" or #lines == 0 then remote:FireServer("done", id) return end
	local camera = workspace.CurrentCamera
	local char = me.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if typeof(model) ~= "Instance" or not root then
		model = nil
	end
	local head = model and (model:FindFirstChild("Head") or model:FindFirstChildWhichIsA("BasePart"))
	local before = now
	local home = before and before.home or (camera.CameraType ~= Enum.CameraType.Scriptable and camera.CFrame or nil) or CFrame.new(root and root.Position + Vector3.new(0, 1.5, 0) or camera.CFrame.Position)
	returning += 1
	local c = { id = id, model = model, lines = lines, name = name, i = 1, opened = os.clock(), home = home, from = camera.CFrame, fov = camera.FieldOfView, blip = 0, shared = opts and opts.shared }
	now = c
	state.talking = true
	gui.Enabled, catch.Visible, held = true, true, nil
	Ui.safe.Visible = false
	local view = camera.ViewportSize
	scale.Scale = math.clamp(math.min(view.X / 1100, view.Y / 640), 0.45, 1.15)
	local touch, pad = UserInputService.PreferredInput == Enum.PreferredInput.Touch, UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	key.Text = touch and "TAP" or pad and "A" or "E"
	key.TextSize = touch and 16 or 22
	c.key, c.keySize = key.Text, key.TextSize
	who.Text = tostring(name or "")
	tween(top, 0.45, { Size = UDim2.fromScale(1, 0.11) }, Enum.EasingStyle.Quad)
	tween(bottom, 0.45, { Size = UDim2.fromScale(1, 0.11) }, Enum.EasingStyle.Quad)
	panel.GroupTransparency, panel.Position = 1, UDim2.new(0.5, 0, 1, 40)
	tween(panel, 0.4, { GroupTransparency = 0, Position = UDim2.new(0.5, 0, 1, -18) }, Enum.EasingStyle.Quad)
	showLine(c)

	-- where the camera goes: in front of their face, from a kid's height, not inside anything
	local dir = Vector3.new(0, 0, -1)
	if head then
		local d = (((c.shared and opts.from or root.Position) - head.Position) * Vector3.new(1, 0, 1)) -- (all of you see the same picture)
		if d.Magnitude < 0.5 then d = head.CFrame.LookVector * Vector3.new(1, 0, 1) end
		dir = d.Unit
		if not me:GetAttribute("Seated") and not root.Anchored then
			root.CFrame = CFrame.lookAt(root.Position, root.Position - Vector3.new(dir.X, 0, dir.Z))
		end
	end
	-- try straight on, then round to either side and higher up, until nothing is between the lens and their face
	local best, dist, lift = dir, 5, -0.9
	if head then
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		local skip = { char, model }
		for _, p in Players:GetPlayers() do if p.Character then table.insert(skip, p.Character) end end
		local function clear(from, to)
			local ignore = table.clone(skip)
			for _ = 1, 6 do
				params.FilterDescendantsInstances = ignore
				local hit = workspace:Raycast(from, to - from, params)
				if not hit then return true end
				if hit.Instance.Transparency < 0.6 then return false end
				table.insert(ignore, hit.Instance) -- can't see it, so it isn't in the way
			end
			return true
		end
		local score = -1
		local big = math.clamp(head.Size.Y / 1.2, 1, 1.6) -- grown-ups have big heads: stand back a bit
		for _, try in { { 0, 5, -0.9 }, { 0, 4.2, -0.2 }, { 24, 5, -0.7 }, { -24, 5, -0.7 }, { 0, 4, 0.7 }, { 45, 4.6, -0.3 }, { -45, 4.6, -0.3 }, { 24, 3.4, 0.5 }, { -24, 3.4, 0.5 }, { 70, 4, 0.2 }, { -70, 4, 0.2 }, { 0, 2.8, 0 } } do
			local d = CFrame.Angles(0, math.rad(try[1]), 0):VectorToWorldSpace(dir)
			local eye = head.Position + d * try[2] * big + Vector3.new(0, try[3] * big, 0)
			local side = d:Cross(Vector3.yAxis)
			local n = 0
			for _, off in { Vector3.zero, side * 0.55, -side * 0.55, Vector3.new(0, 0.45, 0), Vector3.new(0, -0.9, 0) } do
				if clear(eye, head.Position + off) then n += 1 end
			end
			-- and the lens itself mustn't be right up against anything
			local near = (head.Position - eye).Unit
			for _, off in { side * 0.8, -side * 0.8, Vector3.new(0, -0.5, 0) } do
				if clear(eye, eye + near * 1.2 + off) then n += 0.3 end
			end
			if not Place.wallBetween(head.Position, eye, 0.2) and n > score + 0.25 then best, dist, lift, score = d, try[2] * big, try[3] * big, n end
			if score >= 5.8 then break end
		end
	end
	hideMe(true)
	key_:FindFirstChildOfClass("PointLight").Brightness = state.area == "yard" and 0.15 or 0.8 -- (there's plenty of light outside)
	RunService:UnbindFromRenderStep("GrandmaTalkBack")
	RunService:BindToRenderStep("GrandmaTalkCamera", Enum.RenderPriority.Camera.Value + 1, function(dt)
		local t = os.clock()
		if model and (not model.Parent or not head.Parent) then finish(true) return end
		if head then
			local push = math.min(1, (t - c.opened) / 14) * 0.7
			local d = math.max(2.2, dist - push * math.min(1, dist / 5))
			local at = head.Position
			local eye = at + best * d + Vector3.new(0, lift, 0) + Vector3.new(math.sin(t * 0.7) * 0.04, math.sin(t * 1.1) * 0.03, 0)
			local goal = CFrame.lookAt(eye, at + Vector3.new(0, -0.45, 0))
			local a = math.min(1, (t - c.opened) / 0.75)
			local e = a * a * (3 - 2 * a)
			camera.CameraType = Enum.CameraType.Scriptable
			camera.CFrame = c.from:Lerp(goal, e)
			camera.FieldOfView = c.fov + (44 - c.fov) * e
			dof.Enabled, dof.FocusDistance = true, d
			key_.Parent = camera
			key_.CFrame = goal * CFrame.new(1.6, 1.2, 0.8)
			-- a friend who's stood right in front of the lens isn't drawn
			local unseen = {}
			for _, p in Players:GetPlayers() do
				local r = p ~= me and p.Character and p.Character:FindFirstChild("HumanoidRootPart")
				if r then
					local along = math.clamp((r.Position - eye):Dot((at - eye).Unit), 0, (at - eye).Magnitude)
					if (r.Position - (eye + (at - eye).Unit * along)).Magnitude < 2.6 then unseen[p] = true end
					for _, q in p.Character:GetDescendants() do if q:IsA("BasePart") or q:IsA("Decal") then q.LocalTransparencyModifier = unseen[p] and 1 or 0 end end
				end
			end
			state.unseen = unseen
		end
		hideMe(true)
		if workspace:GetAttribute("GrandmaFastTalk") and RunService:IsStudio() and t - c.opened > 1 then finish(true) return end -- Studio only, for testing
		-- type the words
		if c.typed < c.full then
			c.typed = math.min(c.full, c.typed + dt * (c.mood == "whisper" and 28 or c.mood == "shout" and 60 or 44))
			words.MaxVisibleGraphemes = math.floor(c.typed)
			if c.typed - c.blip > 3 or c.typed < c.blip then
				c.blip = c.typed
				local v = Config.Voices[c.name]
				Ui.oneShot(Config.Sounds.tap, 0.07, 1.6 + (v and v.pitch or 0) * 0.08 + math.random() * 0.15, 0.1)
			end
			c.doneAt = nil
		else
			c.doneAt = c.doneAt or t
			if not c.shared and t - c.doneAt > 6 and t - c.startedAt > 7.5 then advance() end -- nobody pressing: carry on before the game gives up
		end
		words.Position = c.mood == "scared" and UDim2.fromOffset(40 + math.noise(t * 22, 0) * 3, 60 + math.noise(0, t * 22) * 3) or UDim2.fromOffset(40, 60)
		nextBall.Size = c.typed >= c.full and UDim2.fromOffset(52 + math.sin(t * 6) * 3, 52 + math.sin(t * 6) * 3) or UDim2.fromOffset(46, 46)
		if held then
			local p = math.clamp((t - held) / 1, 0, 1)
			ringStroke.Thickness = 4 + p * 8
			skipLine.Text = "skipping" .. string.rep(".", math.floor(p * 4))
			if p >= 1 then
				held = nil
				if c.shared then c.voted = true remote:FireServer("skip", c.id) else finish(true) end
			end
		else
			ringStroke.Thickness = 4
			local v = c.votes
			skipLine.Text = v and v[3] > 0 and "skip? " .. v[3] .. " of " .. v[4] or c.voted and "you want to skip" or "hold to skip"
			if v and v[2] > 1 then key.Text, key.TextSize = c.pressed and v[1] .. "/" .. v[2] or c.key, c.pressed and 19 or c.keySize end
		end
	end)
end

remote.OnClientEvent:Connect(function(kind, id, model, name, lines, opts)
	if kind == "open" then
		open(id, model, name, lines, opts)
	elseif kind == "line" and now and now.id == id then -- (model = which line)
		now.i, now.pressed = model, false
		if now.lines[model] then showLine(now) end
	elseif kind == "votes" and now and now.id == id then now.votes = { model, name, lines, opts }
	elseif kind == "close" and now and (id == nil or now.id == id) then
		finish(false)
	end
end)
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind, at)
	if kind == "face" and now and typeof(at) == "Vector3" then -- you've been moved while you were talking: come back to where you are now
		local c = now
		task.wait(0.12)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local eye = root and root.Position + Vector3.new(0, 1.2, 0)
		if eye and (Vector3.new(at.X, eye.Y, at.Z) - eye).Magnitude > 0.2 then c.home = CFrame.lookAt(eye, Vector3.new(at.X, eye.Y, at.Z)) end
		return
	end
	if kind == "clear" or kind == "ending" or kind == "jumpscare" or kind == "died" then finish(true, true) end
end)
me.CharacterAdded:Connect(function() finish(true) end)
