-- MOVING ABOUT: sprinting, getting tired, crouching, camera bob and footsteps
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")

local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local lookRemote = RS:WaitForChild("GrandmaGaze")
RS:WaitForChild("GrandmaAction")
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, state = Ui.make, Ui.state
local FLAT = Vector3.new(1, 0, 1)
local EYES = Vector3.new(0, -0.65, 0) -- the camera starts too high for somebody this small: down to the kid's own eyes

---------------------------------------------------------------- BUTTONS
local wantsSprint = false
local input = make("InputContext", { Name = "GrandmaInput", Enabled = true }, me:WaitForChild("PlayerGui"))
local function action(name, keys, button)
	local a = make("InputAction", { Name = name, Type = Enum.InputActionType.Bool }, input)
	for _, key in keys do make("InputBinding", { KeyCode = key }, a) end
	if button then make("InputBinding", { UIButton = button }, a) end
	return a
end
local function touchButton(words, x, y)
	local b = Ui.button({ Name = words, Size = UDim2.fromOffset(84, 84), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, x, 1, y), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.35, Text = words, TextSize = 19, Visible = false }, Ui.safe)
	b.UICorner.CornerRadius = UDim.new(1, 0)
	make("UIStroke", { Color = Ui.GOLD, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
	return b
end
local runButton, crouchButton, outButton = touchButton("RUN", -150, -26), touchButton("CROUCH", -150, -124), touchButton("GET OUT", -150, -26)
local body = RS:WaitForChild("GrandmaBody")
local function layout()
	local touch, hiding = UserInputService.PreferredInput == Enum.PreferredInput.Touch, me:GetAttribute("Hiding") ~= nil
	runButton.Visible, crouchButton.Visible, outButton.Visible = touch and not hiding and not state.talking, touch and state.inMatch and not hiding, touch and hiding
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(layout)
local sprint = action("Sprint", { Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3 }, runButton)
sprint.Pressed:Connect(function() wantsSprint = true state.crouching = false end)
sprint.Released:Connect(function() wantsSprint = false end)
local crouch = action("Crouch", { Enum.KeyCode.C, Enum.KeyCode.LeftControl, Enum.KeyCode.ButtonR3 }, crouchButton)
crouch.Pressed:Connect(function()
	if me:GetAttribute("Seated") then body:FireServer("stand") elseif state.inMatch then state.crouching = not state.crouching end
end)
local rise = action("StandUp", { Enum.KeyCode.Space, Enum.KeyCode.ButtonA })
rise.Pressed:Connect(function() if me:GetAttribute("Seated") then body:FireServer("stand") end end)

-- getting out of a wardrobe (you can't see its button from the inside)
local hidSince = 0
me:GetAttributeChangedSignal("Hiding"):Connect(function()
	hidSince = os.clock()
	layout()
end)
local getOut = action("GetOut", { Enum.KeyCode.F, Enum.KeyCode.ButtonB }, outButton)
getOut.Pressed:Connect(function()
	if me:GetAttribute("Hiding") and os.clock() - hidSince > 0.5 then RS.GrandmaAction:FireServer("getout") end
end)

---------------------------------------------------------------- THE DOT
-- in a match the mouse pointer is hidden and there's a small dot instead. The pointer comes back for menus and minigames
local dot = make("Frame", { Name = "Dot", Size = UDim2.fromOffset(5, 5), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundColor3 = Ui.BONE, BorderSizePixel = 0, Visible = false }, Ui.gui)
make("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
make("UIStroke", { Color = Ui.INK, Thickness = 1, Transparency = 0.35 }, dot)
RunService:BindToRenderStep("GrandmaDot", Enum.RenderPriority.Last.Value, function()
	local looking = state.inMatch and not state.tasking and not state.talking and not state.cine and not Ui.anyOpen() and not state.spectating and me.CameraMode == Enum.CameraMode.LockFirstPerson
	dot.Visible = looking
	UserInputService.MouseIconEnabled = not looking
end)

---------------------------------------------------------------- SITTING AND CROUCHING
local sitTrack
me:GetAttributeChangedSignal("Seated"):Connect(function()
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	local animator = hum and hum:FindFirstChildOfClass("Animator")
	if sitTrack then sitTrack:Stop(0.2) sitTrack = nil end
	if me:GetAttribute("Seated") and animator then
		state.crouching = false
		local a = Instance.new("Animation")
		a.AnimationId = Config.anim("kidSit")
		sitTrack = animator:LoadAnimation(a)
		sitTrack.Priority, sitTrack.Looped = Enum.AnimationPriority.Action, true
		sitTrack:Play(0.2)
	end
end)
-- crouched: the hips come down and the head and body stop bumping, so a kid fits through the little holes
local standHip, ducked, told = nil, false, false
local ceiling = RaycastParams.new()
ceiling.FilterType, ceiling.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local DUCK = { "Head", "UpperTorso", "LowerTorso" }
-- NOBODY FALLS OVER, and nothing can throw you
local function steady(char)
	local hum = char:WaitForChild("Humanoid", 10)
	if not hum then return end
	for _, s in { "FallingDown", "Ragdoll", "Physics" } do hum:SetStateEnabled(Enum.HumanoidStateType[s], false) end
end
me.CharacterAdded:Connect(function(char) standHip, ducked, state.crouching = nil, false, false task.spawn(steady, char) end)
if me.Character then task.spawn(steady, me.Character) end
local Place = require(RS:WaitForChild("GrandmaPlace"))
local hers = {} -- every Grandma there is
local function findHer()
	table.clear(hers)
	local stuff = map:FindFirstChild("MatchStuff")
	for _, c in stuff and stuff:GetChildren() or {} do local k = c:GetAttribute("Kind") if k == "Grandma" or k == "TrueForm" then table.insert(hers, c) end end
end
task.spawn(function() while true do findHer() task.wait(1) end end)
RunService.PreSimulation:Connect(function(dt)
	local char = me.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end
	if state.inMatch and not root.Anchored then
		local v = root.AssemblyLinearVelocity
		local along = v * FLAT
		if v.Y > 24 or along.Magnitude > 44 then -- something's trying to launch you. No
			if along.Magnitude > 44 then along = along.Unit * 20 end
			root.AssemblyLinearVelocity = along + Vector3.new(0, math.min(v.Y, 6), 0)
		end
		if root.AssemblyAngularVelocity.Magnitude > 14 then root.AssemblyAngularVelocity = Vector3.zero end
		for _, g in hers do -- you can't walk through her: you slide round
			local her = g:FindFirstChild("HumanoidRootPart")
			if not her then continue end
			local d = root.Position - her.Position
			local flat = d * FLAT
			if math.abs(d.Y) < 6 and flat.Magnitude < 2.7 and flat.Magnitude > 0.05 and not g:GetAttribute("Ceil") then
				local push = flat.Unit * (2.7 - flat.Magnitude) * math.min(1, dt * 11)
				if not Place.wallBetween(root.Position, root.Position + flat.Unit * 1.4, 0) then root.CFrame += push end
			end
		end
	end
	if ducked and not state.crouching then -- something over your head? stay down
		ceiling.FilterDescendantsInstances = { char }
		if workspace:Raycast(root.Position, Vector3.new(0, 2.6, 0), ceiling) then state.crouching = true end
	end
	if state.crouching then
		if not ducked then standHip, ducked = hum.HipHeight, true end
		hum.HipHeight = standHip * 0.45
		for _, n in DUCK do local p = char:FindFirstChild(n) if p then p.CanCollide = false end end
	elseif ducked then
		ducked, hum.HipHeight = false, standHip
		for _, n in DUCK do local p = char:FindFirstChild(n) if p and n ~= "LowerTorso" then p.CanCollide = true end end
	end
	if told ~= state.crouching then told = state.crouching body:FireServer("crouch", told) end
end)

---------------------------------------------------------------- FOOTSTEPS
local SOFT = { [Enum.Material.Grass] = true, [Enum.Material.LeafyGrass] = true, [Enum.Material.Ground] = true, [Enum.Material.Mud] = true, [Enum.Material.Pebble] = true, [Enum.Material.Cobblestone] = true }
local muffle = make("AudioFilter", { FilterType = Enum.AudioFilterType.Lowpass12dB, Frequency = 900 }, Ui.audio)
Ui.wire(muffle, Ui.out)
local hard = make("AudioPlayer", { Name = "StepHard", Asset = Config.asset(Config.Sounds.tap) }, Ui.audio)
Ui.wire(hard, muffle)
local soft = make("AudioPlayer", { Name = "StepSoft", Asset = Config.asset(Config.Sounds.crunch), PlaybackRegion = NumberRange.new(0, 0.45) }, Ui.audio)
Ui.wire(soft, Ui.out)
local steps = 0
local function footstep(material, loud)
	steps += 1
	local grass = SOFT[material]
	local p = grass and soft or hard
	p.Volume = loud * (grass and 0.5 or 1.5)
	p.PlaybackSpeed = math.random(82, 108) / 100
	p.TimePosition = 0
	p:Play()
	if not grass and material == Enum.Material.WoodPlanks and steps % math.random(14, 24) == 0 then Ui.oneShot(Config.Sounds.floorCreak, loud * 0.5, 1, 1.1) end
end

---------------------------------------------------------------- EVERY FRAME
local phase, lastStep, speed, low, tiredUntil, lastLook, roll = 0, 0, 16, 0, 0, 0, 0
local fast, sway, nod = 0, 0, 0
local function until_(name) return (me:GetAttribute(name) or 0) > workspace:GetServerTimeNow() end
local function cursed(name) local d = me:GetAttribute("Debuffs") return d ~= nil and d:find(name, 1, true) ~= nil end

RunService:BindToRenderStep("GrandmaMove", Enum.RenderPriority.Camera.Value - 1, function(dt)
	local char = me.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not root then return end
	local inMatch, weak = state.inMatch, me:GetAttribute("Weak")
	if not inMatch then state.crouching = false end

	-- stamina
	local moving = hum.MoveDirection.Magnitude > 0.1
	local running = wantsSprint and moving and not state.talking and not state.tired and not state.crouching
	if running and inMatch then
		local secs = Config.StaminaSeconds * (me:GetAttribute("Role") == "Runner" and 1.6 or 1) * (weak and 0.7 or 1) * (1 + 0.12 * (me:GetAttribute("Lungs") or 0)) * (cursed("Asthma") and 0.5 or 1)
		if not until_("SugarUntil") then state.stamina = math.max(0, state.stamina - dt / secs) end -- (treacle toffee: you don't get tired)
		if state.stamina == 0 then state.tired, tiredUntil = true, os.clock() + Config.TiredSeconds end
	else
		state.stamina = math.min(1, state.stamina + dt / Config.StaminaRefill)
		if state.tired and os.clock() > tiredUntil then state.tired = false end
	end

	-- speed builds up and dies away, so you feel your own weight
	local stuck = until_("SnaredUntil")
	local want = (until_("StaggeredUntil") and 4) or (until_("GrabbedUntil") and 5) or (state.crouching and Config.CrouchSpeed) or (running and Config.SprintSpeed)
		or (inMatch and state.tired and Config.TiredSpeed) or (inMatch and Config.WalkSpeed) or 16
	if weak then want *= 0.92 end
	if inMatch then
		want *= (1 + 0.015 * (me:GetAttribute("Legs") or 0)) * (cursed("OddSocks") and 0.9 or 1)
		if me:GetAttribute("Sticky") then want *= 0.42 end -- (treacle on the floor)
		if until_("SugarUntil") and running then want *= 1.08 end
	end
	speed += (want - speed) * math.min(1, dt * (want > speed and 4.5 or 9))
	hum.WalkSpeed = (stuck or (state.tasking and not state.photo) or state.talking or state.bay) and 0 or state.photo and math.min(speed, state.photo.slow or 0) or speed
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, not inMatch and not state.bay)

	-- bob and footsteps
	local v = (root.AssemblyLinearVelocity * FLAT).Magnitude
	local grounded = hum.FloorMaterial ~= Enum.Material.Air and not root.Anchored
	if inMatch and v > 1.5 and grounded then
		phase += dt * (2.2 + v * 0.42)
		if math.floor(phase / math.pi) ~= lastStep then
			lastStep = math.floor(phase / math.pi)
			footstep(hum.FloorMaterial, state.crouching and 0.08 or (running and 0.55 or 0.28))
		end
	end
	local default = root:FindFirstChild("Running")
	if default and default:IsA("Sound") then default.Volume = inMatch and 0 or 0.65 end
	local bobbing = Ui.settings.bob ~= false
	local amount = inMatch and grounded and bobbing and math.clamp(v / Config.WalkSpeed, 0, 1.25) or 0
	fast += ((running and v > 13 and 1 or 0) - fast) * math.min(1, dt * 5)
	sway += (amount - sway) * math.min(1, dt * 8)
	low += ((state.crouching and -0.5 or 0) - low) * math.min(1, dt * 9)
	if state.shake > 0 then Ui.shake(math.min(state.shake, 1.2), 0.3 + state.shake * 0.6) state.shake = 0 end
	local hideKind = me:GetAttribute("HideKind")
	-- each step drops you a bit and rolls you onto that foot. Running, you're thrown about
	local breath = inMatch and bobbing and math.sin(os.clock() * (state.tired and 4.4 or 1.5)) * (state.tired and 0.05 or 0.014) or 0
	hum.CameraOffset = EYES + (hideKind and Vector3.new(0, -0.2, -0.4) or Vector3.new(math.cos(phase) * (0.085 + 0.1 * fast) * sway, -math.abs(math.sin(phase)) ^ 1.3 * (0.17 + 0.17 * fast) * sway + low + breath, 0))
	if inMatch and cursed("Jitters") then -- your hands won't keep still, and nor will your head
		local j = os.clock() * 5
		hum.CameraOffset += Vector3.new(math.noise(j, 1) * 0.09, math.noise(j, 2) * 0.08, 0)
	end
	local side = root.CFrame.RightVector:Dot(hum.MoveDirection)
	roll += ((inMatch and bobbing and -side * 0.016 + math.cos(phase) * (0.007 + 0.012 * fast) * sway or 0) - roll) * math.min(1, dt * 14)
	nod += ((inMatch and bobbing and math.sin(phase * 2) * (0.004 + 0.009 * fast) * sway + breath * 0.12 or 0) - nod) * math.min(1, dt * 14)

	local camera = workspace.CurrentCamera
	if camera.CameraType ~= Enum.CameraType.Scriptable then
		local fov = state.photo and state.photo.fov or running and 80 or (state.tired and inMatch and 66 or 70)
		camera.FieldOfView += (fov - camera.FieldOfView) * math.min(1, dt * 6)
	end
	if inMatch and not state.tasking and os.clock() - lastLook > 0.15 then
		lastLook = os.clock()
		lookRemote:FireServer(camera.CFrame.LookVector)
	end
end)
RunService:BindToRenderStep("GrandmaRoll", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = workspace.CurrentCamera
	if camera.CameraType ~= Enum.CameraType.Scriptable and math.abs(roll) + math.abs(nod) > 0.0004 then camera.CFrame *= CFrame.Angles(nod, 0, roll) end
end)

---------------------------------------------------------------- GOING IN AND OUT OF A MATCH
local function matchChanged()
	state.inMatch = me:GetAttribute("InMatch") == true
	state.stamina, state.tired, state.crouching = 1, false, false
	layout()
	task.spawn(function() -- no resetting to dodge Grandma
		for _ = 1, 10 do
			if pcall(StarterGui.SetCore, StarterGui, "ResetButtonCallback", not state.inMatch) then break end
			task.wait(1)
		end
	end)
end
me:GetAttributeChangedSignal("InMatch"):Connect(matchChanged)
matchChanged()
