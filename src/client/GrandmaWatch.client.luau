-- WATCHING YOUR FRIENDS: you're out of the game, or you're tied up in the cage with nothing better to do. See what they're up to.
-- Q and E: somebody else.  V: through their eyes.  X: back to your cage.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local remote, action = RS:WaitForChild("GrandmaEvent"), RS:WaitForChild("GrandmaAction")
local me = Players.LocalPlayer
local make, text, button, state = Ui.make, Ui.text, Ui.button, Ui.state
local UP = Vector3.yAxis
local on, who, eyes = nil, nil, false -- on = "out" or "cage". who = whoever's being watched
local look, was

---------------------------------------------------------------- THE BAR
local bar = make("Frame", { Name = "Watching", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -18), Size = UDim2.fromOffset(500, 96), BackgroundTransparency = 1, Visible = false, ZIndex = 8 }, Ui.safe)
local plate = make("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.fromOffset(356, 62), BackgroundColor3 = Color3.fromRGB(28, 20, 20), BackgroundTransparency = 0.12, BorderSizePixel = 0 }, bar)
Ui.corner(plate, 12)
local edge = make("UIStroke", { Color = Ui.GOLD, Thickness = 2, Transparency = 0.2 }, plate)
local ball = make("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.fromRGB(238, 226, 196), BorderSizePixel = 0 }, plate)
Ui.corner(ball, UDim.new(1, 0))
local rim = make("UIStroke", { Color = Ui.BLOOD, Thickness = 5 }, ball)
local number = text({ Size = UDim2.fromScale(1, 1), FontFace = Ui.TITLE, TextSize = 24, TextColor3 = Ui.INK, TextStrokeTransparency = 1 }, ball)
local top = text({ Position = UDim2.fromOffset(68, 5), Size = UDim2.new(1, -80, 0, 16), TextSize = 13, TextColor3 = Ui.GOLD, TextXAlignment = Enum.TextXAlignment.Left, Text = "WATCHING" }, plate)
local name = text({ Position = UDim2.fromOffset(68, 18), Size = UDim2.new(1, -80, 0, 26), FontFace = Ui.TITLE, TextSize = 25, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, plate)
local doing = text({ Position = UDim2.fromOffset(68, 42), Size = UDim2.new(1, -80, 0, 16), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTransparency = 0.25 }, plate)
local foot = text({ AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(1, 0, 0, 26), TextSize = 15 }, bar)

local function friends()
	local list = {}
	for _, p in Players:GetPlayers() do
		if (p ~= me or RunService:IsStudio() and workspace:GetAttribute("GrandmaWatchMe")) and p:GetAttribute("InMatch") and not p:GetAttribute("Captured") and p.Character and p.Character:FindFirstChild("Head") then table.insert(list, p) end
	end
	table.sort(list, function(a, b) return a.UserId < b.UserId end)
	return list
end
local function seen(player, yes) -- behind their eyes, you don't want the back of their head in the way
	if not player then return end
	state.unseen = state.unseen or {}
	state.unseen[player] = not yes and true or nil
	for _, d in player.Character and player.Character:GetDescendants() or {} do if d:IsA("BasePart") then d.LocalTransparencyModifier = yes and 0 or 1 end end
end
local function choose(p)
	if who == p then return end
	seen(who, true)
	who, look = p, nil
	action:FireServer("watching", p and p.UserId or 0)
	bar.Visible = p ~= nil
	if not p then return end
	Ui.oneShot(Config.Sounds.switch, 0.5, 1.1, 0.3)
	name.Text, number.Text = p.DisplayName, tostring(p:GetAttribute("Number") or "?")
	rim.Color = p:GetAttribute("TeamColour") or Ui.BLOOD
end
local function turn(by)
	local list = friends()
	if #list == 0 then choose(nil) return end
	local i = table.find(list, who) or (by > 0 and 0 or 1)
	choose(list[(i - 1 + by) % #list + 1])
end
local function stop(quiet)
	if not on then return end
	seen(who, true)
	on, who, look = nil, nil, nil
	state.spectating = false
	bar.Visible = false
	RunService:UnbindFromRenderStep("GrandmaWatch")
	if not quiet then action:FireServer("watching", 0) end
	if not state.cine then
		local camera, hum = workspace.CurrentCamera, me.Character and me.Character:FindFirstChildOfClass("Humanoid")
		camera.CameraType, camera.FieldOfView = Enum.CameraType.Custom, 70
		if hum then camera.CameraSubject = hum end
	end
end
local function step(dt)
	if not on or state.cine or state.ending then return end
	local pockets = Ui.safe:FindFirstChild("Pockets")
	if pockets then pockets.Visible = false end
	if not who or not who.Parent or not who:GetAttribute("InMatch") or who:GetAttribute("Captured") then
		local list = friends()
		choose(list[1])
		if not who then
			if on == "cage" then stop() end
			return
		end
	end
	local char = who.Character
	local head, root = char and char:FindFirstChild("Head"), char and char:FindFirstChild("HumanoidRootPart")
	if not head or not root then return end
	local camera = workspace.CurrentCamera
	local aim = who:GetAttribute("Aim") or root.CFrame.LookVector
	look = look and look:Lerp(aim, 1 - math.exp(-dt * 7)) or aim
	if look.Magnitude < 0.05 then look = aim end
	look = look.Unit
	local want
	if eyes then
		seen(who, false)
		want = CFrame.lookAlong(head.Position + look * 0.25 + UP * 0.1, look)
	else
		local side = look:Cross(UP)
		side = side.Magnitude > 0.05 and side.Unit or Vector3.xAxis
		local from = head.Position + UP * 0.35
		local to = from - look * 6 + UP * 1.1 + side * 1.4
		local shell = Place.shell()
		local hit = shell and workspace:Raycast(from, to - from, shell)
		if hit then to = hit.Position + (from - to).Unit * 0.5 end
		want = CFrame.lookAt(to, head.Position + look * 9)
	end
	camera.CameraType, camera.FieldOfView = Enum.CameraType.Scriptable, 70
	if not was or was ~= who or (camera.CFrame.Position - want.Position).Magnitude > 14 then camera.CFrame = want else camera.CFrame = camera.CFrame:Lerp(want, 1 - math.exp(-dt * 16)) end
	was = who
	local kind = who:GetAttribute("Hiding") and "hiding!" or who:GetAttribute("Holding") and "holding: " .. tostring(who:GetAttribute("Holding")) or ""
	doing.Text = kind
	edge.Color = who:GetAttribute("Hiding") and Color3.fromRGB(150, 232, 130) or Ui.GOLD
end
local function begin(kind)
	if on == kind and who then return end
	local list = friends()
	if #list == 0 then return end
	if not on then RunService:BindToRenderStep("GrandmaWatch", Enum.RenderPriority.Camera.Value + 2, step) end
	on = kind
	state.spectating = true
	choose(table.find(list, who) and who or list[1])
	local pad, touch = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad, UserInputService.PreferredInput == Enum.PreferredInput.Touch
	foot.Text = touch and "" or (pad and "D-pad: somebody else    (Y): through their eyes" or "Q  E: somebody else    V: through their eyes") .. (kind == "cage" and (pad and "    (B): your cage" or "    X: back to your cage") or "")
end
local function toggleEyes() eyes = not eyes if not eyes then seen(who, true) end top.Text = eyes and "THROUGH THE EYES OF" or "WATCHING" end
button({ Name = "Before", Position = UDim2.fromOffset(0, 5), Size = UDim2.fromOffset(60, 52), FontFace = Ui.TITLE, TextSize = 30, Text = "<" }, bar, function() turn(-1) end)
button({ Name = "After", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 5), Size = UDim2.fromOffset(60, 52), FontFace = Ui.TITLE, TextSize = 30, Text = ">" }, bar, function() turn(1) end)
make("TextButton", { Name = "Eyes", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "" }, plate).Activated:Connect(toggleEyes)

-- in the cage: a pill to press, till you do
local pill = button({ Name = "WatchThem", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.fromOffset(330, 46), TextSize = 20, Text = "Watch your friends  [Q]", Visible = false, ZIndex = 8 }, Ui.safe, function() begin("cage") end)
local function cageChanged()
	if not me:GetAttribute("Captured") then
		pill.Visible = false
		if on == "cage" then stop() end
		return
	end
	task.wait(2.6) -- (the cage first. Have a look at it)
	pill.Visible = me:GetAttribute("Captured") ~= nil and on == nil and #friends() > 0
end
me:GetAttributeChangedSignal("Captured"):Connect(cageChanged)

UserInputService.InputBegan:Connect(function(i, typing)
	if typing then return end
	local k = i.KeyCode
	if me:GetAttribute("Captured") and not on and (k == Enum.KeyCode.Q or k == Enum.KeyCode.E or k == Enum.KeyCode.DPadLeft or k == Enum.KeyCode.DPadRight) then
		begin("cage")
		pill.Visible = on == nil
		return
	end
	if not on or state.cine then return end
	if k == Enum.KeyCode.Q or k == Enum.KeyCode.DPadLeft then turn(-1)
	elseif k == Enum.KeyCode.E or k == Enum.KeyCode.DPadRight then turn(1)
	elseif k == Enum.KeyCode.V or k == Enum.KeyCode.ButtonY then toggleEyes()
	elseif (k == Enum.KeyCode.X or k == Enum.KeyCode.ButtonB) and on == "cage" then stop() pill.Visible = true end
end)
-- Ui.watch(true) when you're out for good, Ui.watch(false) when you aren't
function Ui.watch(yes)
	if not yes then if on == "out" then stop() end return end
	pill.Visible = false
	if on then stop(true) end
	task.spawn(function()
		while state.spectating or on == "out" do -- (nobody to watch yet? Somebody might come back)
			if not on and #friends() > 0 then begin("out") end
			if on == "out" then return end
			task.wait(0.5)
		end
	end)
end
remote.OnClientEvent:Connect(function(kind) if kind == "clear" or kind == "ending" or kind == "revived" or kind == "start" then pill.Visible = false stop(true) end end)
