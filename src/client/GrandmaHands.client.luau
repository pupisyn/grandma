-- HANDS: your two pockets, what you're holding in front of you, everybody's torch beams, and the item buttons
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local I = require(RS:WaitForChild("GrandmaItemModels"))
local act = RS:WaitForChild("GrandmaItem")
local Place = require(RS:WaitForChild("GrandmaPlace"))
local me = Players.LocalPlayer
local make, state = Ui.make, Ui.state

local bar = make("Frame", { Name = "Pockets", Size = UDim2.fromOffset(250, 58), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), BackgroundTransparency = 1, Visible = false }, Ui.safe)
local function send(...) if me:GetAttribute("InMatch") and not state.tasking then act:FireServer(...) end end
local slots = {}
for i = 1, 2 do
	slots[i] = Ui.button({ Name = "Slot" .. i, Size = UDim2.fromOffset(120, 52), Position = UDim2.fromOffset((i - 1) * 130, 0), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.3, TextSize = 16, TextWrapped = true }, bar, function() send("pick", i) end)
	make("UIStroke", { Color = Ui.GOLD, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Enabled = false }, slots[i])
end
local useButton = Ui.button({ Name = "Use", Size = UDim2.fromOffset(84, 52), Position = UDim2.fromOffset(260, 0), Text = "USE", Visible = false }, bar, function() send("use") end)
local dropButton = Ui.button({ Name = "Drop", Size = UDim2.fromOffset(84, 52), Position = UDim2.fromOffset(-94, 0), Text = "DROP", Visible = false }, bar, function() send("drop") end)
-- what you packed at the bus, still in your bag
local bagButton = Ui.button({ Name = "Bag", Size = UDim2.fromOffset(250, 34), Position = UDim2.fromOffset(0, -56), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.35, TextSize = 15, TextWrapped = true, Visible = false }, bar, function() send("bag") end)
make("UIStroke", { Color = Ui.GOLD, Transparency = 0.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, bagButton)
local help = Ui.text({ Size = UDim2.fromOffset(420, 18), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -2), TextSize = 14, TextTransparency = 0.3 }, bar)

local function refresh()
	local holding = me:GetAttribute("Holding")
	local up = holding and me:GetAttribute("Pocket1") == holding and 1 or 2
	if not holding then up = 0 end
	for i, b in slots do
		local kind = me:GetAttribute("Pocket" .. i)
		local charge = me:GetAttribute("Charge") or 0
		b.Text = i .. "  " .. (kind == "inhaler" and ("Inhaler  " .. string.rep("\u{25CF}", me:GetAttribute("Puffs") or 0))
			or kind == "torch" and ("Torch  " .. (charge > 0 and string.rep("\u{25CF}", charge) .. string.rep("\u{25CB}", 4 - charge) or (me:GetAttribute("Bangs") or 0) > 0 and "bang it!" or "DEAD")) or kind and I.names[kind] or "-")
		b.TextColor3 = kind == "torch" and charge <= 1 and Color3.fromRGB(255, 140, 110) or Ui.BONE
		b.UIStroke.Enabled = i == up
	end
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	useButton.Visible, dropButton.Visible = touch and holding ~= nil, touch and (holding ~= nil or me:GetAttribute("Carrying") ~= nil)
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	help.Text = me:GetAttribute("Carrying") and (pad and "D-pad down: let go" or "G: let go") or (not touch and holding) and (pad and "LB/RB swap   D-pad up: use   D-pad down: drop or give" or "F: use   G: drop or give") or ""
	local bag, names = me:GetAttribute("Bag"), {}
	for _, k in bag and bag:split(",") or {} do table.insert(names, I.names[k] or k) end
	bagButton.Visible = bag ~= nil
	bagButton.Text = "In your bag:  " .. table.concat(names, ", ") .. (touch and "" or pad and "   (D-pad left)" or "   (B)")
	bar.Visible = me:GetAttribute("InMatch") == true and not state.tasking
end
for _, a in { "Pocket1", "Pocket2", "Holding", "Carrying", "InMatch", "Puffs", "Charge", "Bangs", "Bag" } do me:GetAttributeChangedSignal(a):Connect(refresh) end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)

local KEYS = {
	[Enum.KeyCode.One] = { "pick", 1 }, [Enum.KeyCode.Two] = { "pick", 2 }, [Enum.KeyCode.ButtonL1] = { "pick", 1 }, [Enum.KeyCode.ButtonR1] = { "pick", 2 },
	[Enum.KeyCode.G] = { "drop" }, [Enum.KeyCode.DPadDown] = { "drop" }, [Enum.KeyCode.F] = { "use" }, [Enum.KeyCode.DPadUp] = { "use" }, [Enum.KeyCode.B] = { "bag" }, [Enum.KeyCode.DPadLeft] = { "bag" },
}
UserInputService.InputBegan:Connect(function(input, taken)
	local k = KEYS[input.KeyCode]
	-- F is also "get out" while you're hiding
	if k and not taken and not Ui.anyOpen() and not (k[1] == "use" and me:GetAttribute("Hiding")) then send(k[1], k[2]) end
end)

---------------------------------------------------------------- TORCH BEAMS, for everybody
-- what colour somebody's torch is right now (some of them do things)
local function torchColour(player, t)
	local item = Config.item(player:GetAttribute("Torch") or "")
	local c = item and item.colour and Color3.fromRGB(table.unpack(item.colour)) or Color3.fromRGB(255, 236, 200)
	local e, k = item and item.effect, 1
	if e == "party" then c = Color3.fromHSV(t * 0.1 % 1, 0.55, 1)
	elseif e == "wish" then c = c:Lerp(Color3.fromRGB(226, 236, 255), 0.5 + 0.5 * math.sin(t * 1.3))
	elseif e and Ui.settings.flashes ~= false then
		if e == "fire" then k = 0.9 + math.noise(t * 6, 3) * 0.24
		elseif e == "storm" then k = math.noise(math.floor(t * 8), 5) > 0.42 and 1.22 or 0.96
		elseif e == "heart" then local b = t * 1.1 % 1 k = 0.86 + math.max(0, 1 - math.abs(b - 0.12) * 9, 0.7 - math.abs(b - 0.34) * 8) * 0.3 end
	end
	return c, k
end
local beams = {}
local function beam(player)
	local b = beams[player]
	if not b then
		local p = make("Part", { Name = "TorchBeam", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2 }, workspace)
		-- shadows ON for everybody's torch, or the light goes straight through walls
		local l = make("SpotLight", { Angle = 64, Range = 56, Brightness = 5, Shadows = true, Face = Enum.NormalId.Front, Color = Color3.fromRGB(255, 236, 200) }, p)
		local glow = make("PointLight", { Range = 7, Brightness = 0.45, Shadows = true, Color = Color3.fromRGB(255, 226, 186) }, p) -- the spill round your feet
		-- you can see the light itself, from the side: a faint cone hanging in the dust
		local a0, a1 = make("Attachment", { CFrame = CFrame.Angles(0, math.pi / 2, 0) }, p), make("Attachment", { CFrame = CFrame.new(0, 0, -19) * CFrame.Angles(0, math.pi / 2, 0) }, p)
		local cones = {}
		for i = 1, 3 do
			cones[i] = make("Beam", { Attachment0 = a0, Attachment1 = a1, Width0 = 0.36 / i, Width1 = 15 / i, FaceCamera = true, Segments = 1, LightEmission = 1, LightInfluence = 0, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.25, 0.955), NumberSequenceKeypoint.new(1, 1) }) }, p)
		end
		b = { part = p, light = l, glow = glow, cones = cones, clicked = -9, clicks = player:GetAttribute("TorchClick") }
		beams[player] = b
	end
	return b
end
Players.PlayerRemoving:Connect(function(p) if beams[p] then beams[p].part:Destroy() beams[p] = nil end end)

-- the lamp must be on your side of the wall: never start the beam inside or past one
local function inFront(head, want, aim)
	local params = Place.shell()
	if not params then return want end
	local d = want - head
	if d.Magnitude > 0.01 then
		local hit = workspace:Raycast(head, d + d.Unit * 0.5, params)
		if hit then want = head + d.Unit * math.max(0, (hit.Position - head).Magnitude - 0.5) end
	end
	local nose = workspace:Raycast(want, aim * 0.8, params)
	if nose then want -= aim * (0.8 - (nose.Position - want).Magnitude) end
	return want
end

---------------------------------------------------------------- WHAT'S IN YOUR HAND, in first person
-- your own hand and sleeve, in whatever skin you've got on
local shapes = RS:WaitForChild("GrandmaShapes")
local function arm(model, kind)
	local char = me.Character
	local hand, sleeve = char and char:FindFirstChild("RightHand"), char and char:FindFirstChild("RightLowerArm")
	if not hand or not sleeve then return end
	local at = model:GetPivot() * CFrame.new(0, 0, 0.02)
	local V, A = Vector3.new, CFrame.Angles
	local function put(shape, size, cf, like, dark)
		local p = shapes[shape]:Clone()
		p.Name, p.Size, p.CFrame, p.Material, p.Reflectance = "Hand", size, at * cf, like.Material, like.Reflectance
		p.Color = dark and like.Color:Lerp(Color3.new(0, 0, 0), dark) or like.Color
		p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow, p.Anchored = false, false, false, false, true
		p.Parent = model
	end
	local w = kind == "torch" and 0.09 or 0.13 -- how fat the thing is that you're holding
	put("cushion", V(0.15, 0.24, 0.27), CFrame.new(w + 0.03, -0.02, 0.05) * A(0, 0, -0.1), hand)
	for i = 0, 3 do put("pill", V(0.075, 0.19, 0.075), CFrame.new(-0.005, -w - 0.015, -0.06 + i * 0.068) * A(0, 0, 1.35), hand, i % 2 * 0.05) end
	put("pill", V(0.08, 0.2, 0.08), CFrame.new(0.05, w + 0.025, -0.02) * A(0.35, 0.3, 1.2), hand)
	local back = CFrame.new(w + 0.1, -0.12, 0.24) * CFrame.lookAt(Vector3.zero, V(0.42, -0.4, 1)) * A(-math.pi / 2, 0, 0)
	put("tube", V(0.27, 0.08, 0.27), back * CFrame.new(0, -0.02, 0), sleeve, 0.18)
	put("pill", V(0.23, 0.95, 0.23), back * CFrame.new(0, 0.42, 0), sleeve)
end
local view, viewKind
local lastAim, lastCine, nextHide = 0, false, 0
local dips = {} -- [player] = when they last pressed the switch
local function dipOf(player) local x = (os.clock() - (dips[player] or -9)) / 0.24 return x > 0 and x < 1 and math.sin(x * math.pi) or 0 end
local function watchClicks(player) player:GetAttributeChangedSignal("TorchClick"):Connect(function() if player:GetAttribute("TorchClick") then dips[player] = os.clock() end end) end
Players.PlayerAdded:Connect(watchClicks)
for _, p in Players:GetPlayers() do watchClicks(p) end
-- nobody's holding anything in a film
local function emptyHands(on)
	for _, player in Players:GetPlayers() do
		for _, item in player.Character and player.Character:GetChildren() or {} do
			if item:IsA("Model") and item.Name:sub(1, 5) == "Item_" then for _, p in item:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = on and 1 or 0 end end end
		end
	end
end
RunService:BindToRenderStep("GrandmaHands", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local camera = workspace.CurrentCamera
	local cine = state.cine == true
	if cine and os.clock() > nextHide or cine ~= lastCine then lastCine, nextHide = cine, os.clock() + 0.3 emptyHands(cine) end
	local kind = me:GetAttribute("InMatch") and not state.emoting and not cine and not state.talking and not state.tasking and not state.spectating and not me:GetAttribute("Hiding") and me:GetAttribute("Holding") or nil
	if kind ~= viewKind then
		if view then view:Destroy() view = nil end
		viewKind = kind
		if kind then
			view = I.build(kind)
			view:ScaleTo(0.55)
			pcall(arm, view, kind)
			for _, p in view:GetDescendants() do if p:IsA("BasePart") then p.CastShadow = false end end -- or it blocks its own beam
			view.Parent = camera
		end
	end
	if view then
		local t = os.clock()
		-- it lags a bit behind where you look, swings as you walk, and dips when you press the switch
		local look = camera.CFrame.LookVector
		local d = camera.CFrame:VectorToObjectSpace(look - (state.lastLook or look))
		state.lastLook = look
		state.lagX = ((state.lagX or 0) + math.clamp(d.X, -0.2, 0.2) * 0.7) * math.exp(-dt * 9)
		state.lagY = ((state.lagY or 0) + math.clamp(d.Y, -0.2, 0.2) * 0.7) * math.exp(-dt * 9)
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local v = root and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude or 0
		state.swing = (state.swing or 0) + dt * (2.2 + v * 0.42)
		state.swingBy = (state.swingBy or 0) + (math.clamp(v / 16, 0, 1.2) - (state.swingBy or 0)) * math.min(1, dt * 7)
		local s, dip = state.swingBy, dipOf(me)
		view:PivotTo(camera.CFrame * CFrame.new((viewKind == "inhaler" and 0.62 or 0.55) - state.lagX * 0.5 + math.cos(state.swing) * 0.035 * s, (viewKind == "inhaler" and -0.6 or -0.48) + math.sin(t * 2) * 0.012 - state.lagY * 0.4 - math.abs(math.sin(state.swing)) * 0.05 * s - dip * 0.075, viewKind == "inhaler" and -1.5 or -1.15)
			* CFrame.Angles(0.04 - dip * 0.2 + state.lagY * 0.35, 0.08 + state.lagX * 0.5, math.cos(state.swing) * 0.03 * s))
	end
	if view and viewKind == "torch" then I.tint(view, (torchColour(me, os.clock()))) end
	for _, player in Players:GetPlayers() do
		local held = player.Character and player.Character:FindFirstChild("Item_torch")
		if held then I.tint(held, (torchColour(player, os.clock()))) end
		local on = player:GetAttribute("TorchOn")
		local head = player.Character and player.Character:FindFirstChild("Head")
		if on and head and not cine then
			local b = beam(player)
			local aim = player == me and camera.CFrame.LookVector or player:GetAttribute("Aim") or head.CFrame.LookVector
			local from = player == me and camera.CFrame.Position + camera.CFrame.RightVector * 0.5 - Vector3.new(0, 0.4, 0) or head.Position + aim * 0.9
			if player == me and view then from += aim * 1.75 end -- (out of the end of the torch, or it lights up your own hand)
			from = inFront(head.Position, from, aim)
			local dip = dipOf(player)
			if player == me then dip += math.abs(math.sin(state.swing or 0)) * 0.12 * (state.swingBy or 0) end
			b.part.CFrame = CFrame.lookAlong(from, aim) * CFrame.Angles(-dip * 0.16, player == me and (state.lagX or 0) * 0.35 or 0, 0)
			b.light.Enabled, b.glow.Enabled = true, true
			for _, c in b.cones do c.Enabled = player ~= me end
			-- your eyes get used to it: softer on something right in front of you, full strength down a corridor
			local hit = workspace:Raycast(from + aim * 0.6, aim * 26)
			local want = 1.7 + 3.3 * (hit and math.clamp(hit.Distance / 24, 0, 1) or 1)
			b.power = (b.power or want) + (want - (b.power or want)) * math.min(1, dt * 5)
			local colour, k = torchColour(player, os.clock())
			local low = player:GetAttribute("Charge")
			if low == 1 and math.noise(os.clock() * 9, player.UserId % 97) > 0.32 then k *= 0.35 end -- (on its last legs)
			if player == me and (me:GetAttribute("Debuffs") or ""):find("NightBlind") then k *= 0.5 end
			for _, c in b.cones do c.Color = ColorSequence.new(colour) end
			b.light.Color, b.glow.Color = colour:Lerp(Color3.new(1, 1, 1), 0.25), colour
			b.light.Brightness = b.power * k * (state.flicker or 1)
		elseif beams[player] then
			beams[player].light.Enabled, beams[player].glow.Enabled = false, false
			for _, c in beams[player].cones do c.Enabled = false end
		end
	end
	if me:GetAttribute("InMatch") and os.clock() - lastAim > 0.12 then
		lastAim = os.clock()
		act:FireServer("aim", camera.CFrame.LookVector)
	end
	bar.Visible = me:GetAttribute("InMatch") == true and not state.tasking
end)
RunService:BindToRenderStep("GrandmaCarry", Enum.RenderPriority.Camera.Value, function() -- heavy things slow you down
	local hum = me.Character and me.Character:FindFirstChildOfClass("Humanoid")
	if hum and me:GetAttribute("Carrying") then hum.WalkSpeed = math.min(hum.WalkSpeed, 9) end
end)
refresh()
