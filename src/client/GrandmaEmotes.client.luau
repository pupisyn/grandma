-- EMOTES: the wheel (press T), and everybody doing theirs on your screen. What each one does is in ReplicatedStorage.GrandmaEmotes.
-- The server only says who's doing what, and since when (attributes Emote and EmoteAt). Moving stops it.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Show = require(RS:WaitForChild("GrandmaShow"))
local Emotes = require(RS:WaitForChild("GrandmaEmotes"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local C = Config.Cosmetics
local action = RS:WaitForChild("GrandmaAction")
local me = Players.LocalPlayer
local make, text, button, state = Ui.make, Ui.text, Ui.button, Ui.state
local folder = make("Folder", { Name = "GrandmaEmoting" }, workspace)

---------------------------------------------------------------- EVERYBODY'S
local active = {} -- [player] = { e, at }
local function near(name, volume, speed, secs, root) -- a noise from where they are
	local id = Config.Sounds[name]
	if not id or not root or not root.Parent then return end
	local p = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, Transparency = 1, Size = Vector3.one * 0.2, CFrame = root.CFrame }, folder)
	local sound = make("AudioPlayer", { Asset = Config.asset(id), Volume = volume, PlaybackSpeed = speed or 1 }, p)
	local ears = make("AudioEmitter", {}, p)
	ears:SetDistanceAttenuation({ [0] = 1, [12] = 0.8, [45] = 0.2, [75] = 0 })
	Ui.wireLoud(sound, ears, id)
	sound:Play()
	task.delay(secs or 3, p.Destroy, p)
end
local orbit
local function finish(player)
	local a = active[player]
	if not a then return end
	active[player] = nil
	a.e.stop()
	if player == me then
		state.emoting = nil
		if orbit then
			orbit = nil
			state.showMe = nil
			local camera = workspace.CurrentCamera
			if not state.cine and not state.tasking then camera.CameraType = Enum.CameraType.Custom end
		end
	end
end
local function changed(player)
	finish(player)
	local id, char = player:GetAttribute("Emote"), player.Character
	if not id or not char then return end
	local e = Emotes.start(char, id, folder, { noAnim = player ~= me, play = near })
	if not e then return end
	active[player] = { e = e, at = player:GetAttribute("EmoteAt") or workspace:GetServerTimeNow(), char = char }
	if player == me then
		state.emoting = true
		if state.inMatch then orbit = { from = os.clock() } state.showMe = true end
	end
end
local function watch(player) player:GetAttributeChangedSignal("Emote"):Connect(function() changed(player) end) if player:GetAttribute("Emote") then task.spawn(changed, player) end end
Players.PlayerAdded:Connect(watch)
for _, p in Players:GetPlayers() do watch(p) end
Players.PlayerRemoving:Connect(finish)
local function stopMine() if active[me] then finish(me) action:FireServer("emote") end end

RunService.PreSimulation:Connect(function(dt)
	local eye, now = workspace.CurrentCamera.CFrame.Position, workspace:GetServerTimeNow()
	for player, a in table.clone(active) do
		local root = a.char:FindFirstChild("HumanoidRootPart")
		if player.Character ~= a.char or not root then finish(player) continue end
		local t = math.max(0, now - a.at)
		if (root.Position - eye).Magnitude < 130 then a.e.step(t, dt) end
		if player == me then
			local hum = a.char:FindFirstChildOfClass("Humanoid")
			local moved = t > 0.35 and hum and (hum.MoveDirection.Magnitude > 0.1 or hum.Jump)
			if moved or a.e.secs and t > a.e.secs or state.cine or state.tasking or state.talking or state.bay or state.hunted and state.inMatch or me:GetAttribute("Captured") or me:GetAttribute("Hiding") then stopMine() end
		end
	end
end)
RunService:BindToRenderStep("GrandmaEmote", Enum.RenderPriority.Camera.Value + 3, function() -- in the game you're behind your own eyes: come out and have a look at yourself
	local a = active[me]
	local head = orbit and a and a.char:FindFirstChild("Head")
	if not head then return end
	local t = os.clock() - orbit.from
	local root = a.char.HumanoidRootPart
	local way = root.CFrame.Rotation * CFrame.Angles(0, math.pi + math.sin(t * 0.4) * 0.8, 0)
	local from = root.Position + Vector3.new(0, 0.9, 0)
	local to = from + way * Vector3.new(0, 1.3, 8.4 * math.min(1, 0.3 + t * 2))
	local shell = Place.shell()
	local hit = shell and workspace:Raycast(from, to - from, shell)
	if hit then to = hit.Position + (from - to).Unit * 0.5 end
	local camera = workspace.CurrentCamera
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, 60
	camera.CFrame, camera.Focus = CFrame.lookAt(to, from), CFrame.new(from)
	for _, d in a.char:GetChildren() do if d:IsA("BasePart") then d.LocalTransparencyModifier = 0 end end
end)

---------------------------------------------------------------- THE WHEEL
local wheel = make("Frame", { Name = "EmoteWheel", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(620, 620), BackgroundTransparency = 1, Visible = false, ZIndex = 11 }, Ui.safe)
local grow = make("UIScale", {}, wheel)
local plate = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.94, 0.94), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.25, BorderSizePixel = 0 }, wheel)
Ui.corner(plate, UDim.new(1, 0))
make("UIStroke", { Color = Ui.GOLD, Thickness = 3, Transparency = 0.3 }, plate)
local hub = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(190, 190), BackgroundColor3 = Color3.fromRGB(58, 30, 28), BorderSizePixel = 0 }, wheel)
Ui.corner(hub, UDim.new(1, 0))
make("UIStroke", { Color = Ui.GOLD, Thickness = 2 }, hub)
local called = text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.36), Size = UDim2.fromScale(0.9, 0.34), FontFace = Ui.TITLE, TextSize = 27, TextWrapped = true, TextColor3 = Ui.GOLD, Text = "Emotes" }, hub)
local sub = text({ AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.58), Size = UDim2.fromScale(0.9, 0.14), TextSize = 14 }, hub)
local page, EACH = 1, 8
local spots = {}
local function owned()
	local p, list = Ui.profile, {}
	for _, item in C.Items do
		if item.slot == "emote" and p and (item.from == "free" or item.from == "badge" and p.badges[item.badge] or p.owned[item.id]) then table.insert(list, item) end
	end
	table.sort(list, function(a, b) local x, y = C.rarity(a).order, C.rarity(b).order if x ~= y then return x > y end return a.name < b.name end)
	return list
end
local function close()
	if not wheel.Visible then return end
	wheel.Visible = false
	Ui.freeMouse("emotes", false)
	for _, s in spots do s.stage.clear() s.item = nil end
end
function Ui.emote(id) close() if active[me] then finish(me) end action:FireServer("emote", id) end
for i = 1, EACH do
	local a = (i - 1) / EACH * math.pi * 2
	local b = make("TextButton", { Name = "Spot" .. i, Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, math.sin(a) * 206, 0.5, -math.cos(a) * 206), Size = UDim2.fromOffset(138, 138), BackgroundColor3 = Color3.fromRGB(40, 26, 30), BorderSizePixel = 0 }, wheel)
	Ui.corner(b, UDim.new(1, 0))
	local edge = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Thickness = 3, Color = Ui.BROWN }, b)
	local v = Show.view({ Size = UDim2.new(1, -8, 1, -26), Position = UDim2.fromOffset(4, 2) }, b)
	local name = text({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(0.94, 0, 0, 20), FontFace = Ui.TITLE, TextSize = 16 }, b)
	local s = { b = b, edge = edge, stage = Show.stage(v), name = name }
	Ui.hoverable(b, { grow = 1.08, steady = true })
	b.MouseEnter:Connect(function() if s.item then called.Text, called.TextColor3 = s.item.name, C.rarity(s.item).colour:Lerp(Color3.new(1, 1, 1), 0.3) end end)
	b.Activated:Connect(function() if s.item then Ui.emote(s.item.id) end end)
	spots[i] = s
end
local function draw()
	local list = owned()
	local pages = math.max(1, math.ceil(#list / EACH))
	page = (page - 1) % pages + 1
	called.Text, called.TextColor3 = "Emotes", Ui.GOLD
	sub.Text = pages > 1 and "page " .. page .. " of " .. pages or #list .. " of yours"
	for i, s in spots do
		local item = list[(page - 1) * EACH + i]
		s.b.Visible = item ~= nil
		if item ~= s.item then
			s.item = item
			s.stage.clear()
			if item then
				s.edge.Color, s.name.Text = C.rarity(item).colour, item.name
				s.stage.item(item, { tone = me:GetAttribute("Tone"), hair = me:GetAttribute("Hair"), hairColour = me:GetAttribute("HairColour") })
			end
		end
	end
end
button({ Name = "Next", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.8), Size = UDim2.fromOffset(90, 32), FontFace = Ui.TITLE, TextSize = 18, Text = "more" }, hub, function() page += 1 draw() end)
local function open()
	if wheel.Visible then close() return end
	if state.cine or state.title or state.tasking or state.talking or state.bay or state.reel or state.spectating or Ui.anyOpen() or me:GetAttribute("Captured") or me:GetAttribute("Hiding") then return end
	wheel.Visible = true
	Ui.freeMouse("emotes", true)
	draw()
	local view = Ui.safe.AbsoluteSize / Ui.scale.Scale
	local fit = math.min(1, view.X / 640, view.Y / 640)
	grow.Scale = fit * 0.7
	Ui.tween(grow, 0.22, { Scale = fit }, Enum.EasingStyle.Back)
	Ui.oneShot(Config.Sounds.tap, 0.5, 0.9, 0.3)
end
local pill = button({ Name = "Emotes", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -24, 0, 238), Size = UDim2.fromOffset(108, 36), TextSize = 15, Text = "EMOTES [T]" }, Ui.safe, open)
local KEYS = { Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four, Enum.KeyCode.Five, Enum.KeyCode.Six, Enum.KeyCode.Seven, Enum.KeyCode.Eight }
UserInputService.InputBegan:Connect(function(i, typing)
	if typing then return end
	if i.KeyCode == Enum.KeyCode.T then open()
	elseif wheel.Visible then local n = table.find(KEYS, i.KeyCode) if n and spots[n].item then Ui.emote(spots[n].item.id) elseif i.KeyCode == Enum.KeyCode.ButtonB then close() end end
end)
task.spawn(function()
	while true do
		task.wait(0.4)
		pill.Visible = not state.title and not state.cine and not state.spectating and not me:GetAttribute("Captured") and not state.tasking
		if wheel.Visible and (state.cine or state.tasking or state.talking or state.hunted or state.bay) then close() end
	end
end)
