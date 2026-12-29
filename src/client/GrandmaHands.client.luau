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
local help = Ui.text({ Size = UDim2.fromOffset(420, 18), AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 0, -2), TextSize = 14, TextTransparency = 0.3 }, bar)

local function refresh()
	local holding = me:GetAttribute("Holding")
	local up = holding and me:GetAttribute("Pocket1") == holding and 1 or 2
	if not holding then up = 0 end
	for i, b in slots do
		local kind = me:GetAttribute("Pocket" .. i)
		b.Text = i .. "  " .. (kind == "inhaler" and ("Inhaler  " .. string.rep("\u{25CF}", me:GetAttribute("Puffs") or 0)) or kind and I.names[kind] or "-")
		b.UIStroke.Enabled = i == up
	end
	local touch = UserInputService.PreferredInput == Enum.PreferredInput.Touch
	useButton.Visible, dropButton.Visible = touch and holding ~= nil, touch and (holding ~= nil or me:GetAttribute("Carrying") ~= nil)
	local pad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	help.Text = me:GetAttribute("Carrying") and (pad and "D-pad down: let go" or "G: let go") or (not touch and holding) and (pad and "LB/RB swap   D-pad up: use   D-pad down: drop or give" or "F: use   G: drop or give") or ""
	bar.Visible = me:GetAttribute("InMatch") == true and not state.tasking
end
for _, a in { "Pocket1", "Pocket2", "Holding", "Carrying", "InMatch", "Puffs" } do me:GetAttributeChangedSignal(a):Connect(refresh) end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(refresh)

local KEYS = {
	[Enum.KeyCode.One] = { "pick", 1 }, [Enum.KeyCode.Two] = { "pick", 2 }, [Enum.KeyCode.ButtonL1] = { "pick", 1 }, [Enum.KeyCode.ButtonR1] = { "pick", 2 },
	[Enum.KeyCode.G] = { "drop" }, [Enum.KeyCode.DPadDown] = { "drop" }, [Enum.KeyCode.F] = { "use" }, [Enum.KeyCode.DPadUp] = { "use" },
}
UserInputService.InputBegan:Connect(function(input, taken)
	local k = KEYS[input.KeyCode]
	-- F is also "get out" while you're hiding
	if k and not taken and not Ui.anyOpen() and not (k[1] == "use" and me:GetAttribute("Hiding")) then send(k[1], k[2]) end
end)

---------------------------------------------------------------- TORCH BEAMS, for everybody
local beams = {}
local function beam(player)
	local b = beams[player]
	if not b then
		local p = make("Part", { Name = "TorchBeam", Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2 }, workspace)
		-- shadows ON for everybody's torch, or the light goes straight through walls
		local l = make("SpotLight", { Angle = 64, Range = 56, Brightness = 5, Shadows = true, Face = Enum.NormalId.Front, Color = Color3.fromRGB(255, 236, 200) }, p)
		local glow = make("PointLight", { Range = 7, Brightness = 0.45, Shadows = true, Color = Color3.fromRGB(255, 226, 186) }, p) -- the spill round your feet
		b = { part = p, light = l, glow = glow }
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
local view, viewKind
local lastAim = 0
RunService:BindToRenderStep("GrandmaHands", Enum.RenderPriority.Camera.Value + 2, function(dt)
	local camera = workspace.CurrentCamera
	local kind = me:GetAttribute("InMatch") and not state.tasking and not state.spectating and not me:GetAttribute("Hiding") and me:GetAttribute("Holding") or nil
	if kind ~= viewKind then
		if view then view:Destroy() view = nil end
		viewKind = kind
		if kind then
			view = I.build(kind)
			view:ScaleTo(0.55)
			for _, p in view:GetDescendants() do if p:IsA("BasePart") then p.CastShadow = false end end -- or it blocks its own beam
			view.Parent = camera
		end
	end
	if view then
		local t = os.clock()
		view:PivotTo(camera.CFrame * CFrame.new(viewKind == "inhaler" and 0.62 or 0.55, (viewKind == "inhaler" and -0.6 or -0.48) + math.sin(t * 2) * 0.012, viewKind == "inhaler" and -1.5 or -1.15) * CFrame.Angles(0.04, 0.08, 0))
	end
	for _, player in Players:GetPlayers() do
		local on = player:GetAttribute("TorchOn")
		local head = player.Character and player.Character:FindFirstChild("Head")
		if on and head then
			local b = beam(player)
			local aim = player == me and camera.CFrame.LookVector or player:GetAttribute("Aim") or head.CFrame.LookVector
			local from = player == me and camera.CFrame.Position + camera.CFrame.RightVector * 0.5 - Vector3.new(0, 0.4, 0) or head.Position + aim * 0.9
			from = inFront(head.Position, from, aim)
			b.part.CFrame = CFrame.lookAlong(from, aim)
			b.light.Enabled, b.glow.Enabled = true, true
			-- your eyes get used to it: softer on something right in front of you, full strength down a corridor
			local hit = workspace:Raycast(from + aim * 0.6, aim * 26)
			local want = 1.7 + 3.3 * (hit and math.clamp(hit.Distance / 24, 0, 1) or 1)
			b.power = (b.power or want) + (want - (b.power or want)) * math.min(1, dt * 5)
			b.light.Brightness = b.power * (state.flicker or 1)
		elseif beams[player] then beams[player].light.Enabled, beams[player].glow.Enabled = false, false end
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
