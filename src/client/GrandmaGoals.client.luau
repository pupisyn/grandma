-- OBJECTIVE GLOW: everything tagged GrandmaGoal gets a gold outline and a little bobbing marker.
-- Never through walls. Also stops button prompts working through walls (on this screen).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local CS = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local me = Players.LocalPlayer
local playerGui = me:WaitForChild("PlayerGui")
local make, state = Ui.make, Ui.state
local GOLD, INK, BONE = Color3.fromRGB(255, 204, 96), Ui.INK, Ui.BONE
local FAR, MOST = 70, 12

local glows = make("Folder", { Name = "GrandmaGoalGlows" }, workspace.CurrentCamera)
local marks = make("Folder", { Name = "GrandmaGoalMarks" }, playerGui)

---------------------------------------------------------------- THE DRAWN ICONS (in a 40x40 box)
local function bit(parent, x, y, w, h, rot, round, colour)
	local f = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Rotation = rot or 0, BackgroundColor3 = colour or GOLD, BorderSizePixel = 0 }, parent)
	if round then make("UICorner", { CornerRadius = UDim.new(0, round) }, f) end
	return f
end
local ICONS = {
	talk = function(p)
		bit(p, 22, 29, 9, 9, 45)
		bit(p, 20, 18, 32, 23, 0, 9)
		bit(p, 20, 14, 5, 11, 0, 2, INK)
		bit(p, 20, 24, 5, 5, 0, 3, INK)
	end,
	take = function(p)
		for i, h in { 17, 21, 20, 16 } do bit(p, 10 + (i - 1) * 6.4, 24 - h / 2, 5, h, 0, 3) end
		bit(p, 20, 27, 25, 16, 0, 8)
		bit(p, 7, 24, 6, 15, -38, 3)
	end,
	use = function(p) -- a gear
		for i = 0, 3 do bit(p, 20, 20, 7, 34, i * 45, 2) end
		bit(p, 20, 20, 24, 24, 0, 12)
		bit(p, 20, 20, 9, 9, 0, 5, INK)
	end,
	bring = function(p) -- down onto a tray
		bit(p, 20, 11, 8, 18, 0, 2)
		bit(p, 15, 19, 7, 15, -45, 3)
		bit(p, 25, 19, 7, 15, 45, 3)
		bit(p, 20, 33, 34, 5, 0, 2)
		bit(p, 4, 30, 5, 10, 0, 2)
		bit(p, 36, 30, 5, 10, 0, 2)
	end,
	go = function(p) -- two footsteps
		bit(p, 13, 14, 11, 17, -12, 6) bit(p, 15, 28, 8, 8, -12, 4)
		bit(p, 28, 20, 11, 17, 12, 6) bit(p, 26, 34, 8, 8, 12, 4)
	end,
}

---------------------------------------------------------------- ONE GOAL
local goals = {}
local function personOf(part)
	local model = part:FindFirstAncestorOfClass("Model")
	if model and model:FindFirstChildOfClass("Humanoid") then return model end
	return nil
end
local function add(part)
	if goals[part] or not part:IsA("BasePart") then return end
	goals[part] = { seen = 0, shown = 0, phase = math.random() * 6 }
end
local function drop(part)
	local g = goals[part]
	if not g then return end
	if g.glow then g.glow:Destroy() end
	if g.gui then g.gui:Destroy() end
	goals[part] = nil
end
local function build(part, g)
	local kind = part:GetAttribute("Goal") or "use"
	local person = personOf(part)
	local shows = part:FindFirstChild("Shows")
	local target = person
	if not target then
		if part.Transparency < 0.95 then target = part
		elseif shows and shows:IsA("ObjectValue") and shows.Value then target = shows.Value
		elseif part.Parent:IsA("Model") and part.Parent.PrimaryPart == part then target = part.Parent end
	end
	g.target, g.person, g.kind = target, person, kind
	g.name = part:GetAttribute("GoalName") or ""
	local top = 1.3
	if person then
		local head = person:FindFirstChild("Head")
		top = head and (head.Position.Y - part.Position.Y) + head.Size.Y / 2 + 0.55 or 3.5
	elseif target then
		local cf, size
		if target:IsA("Model") then cf, size = target:GetBoundingBox() else cf, size = target.CFrame, target.Size end
		local ext = math.abs(cf.XVector.Y) * size.X + math.abs(cf.YVector.Y) * size.Y + math.abs(cf.ZVector.Y) * size.Z
		top = math.clamp(cf.Position.Y + ext / 2 - part.Position.Y + 0.4, 0.6, 7)
	end
	g.top = top
	if target then
		g.glow = make("Highlight", { Name = "Goal", Adornee = target, DepthMode = Enum.HighlightDepthMode.Occluded, FillColor = GOLD, OutlineColor = GOLD, FillTransparency = 1, OutlineTransparency = 1, Enabled = false }, glows)
	end
	g.gui = make("BillboardGui", { Name = "Goal", Adornee = part, AlwaysOnTop = true, LightInfluence = 0, Size = UDim2.fromOffset(170, 96), SizeOffset = Vector2.new(0, 0.5), StudsOffsetWorldSpace = Vector3.new(0, top, 0), Enabled = false, ResetOnSpawn = false }, marks)
	local all = make("Frame", { Name = "All", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, g.gui) -- (a CanvasGroup draws nothing in a BillboardGui)
	g.all = all
	g.size = make("UIScale", {}, all)
	local disc = make("Frame", { Size = UDim2.fromOffset(52, 52), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), BackgroundColor3 = INK, BackgroundTransparency = 0.12, BorderSizePixel = 0 }, all)
	make("UICorner", { CornerRadius = UDim.new(1, 0) }, disc)
	make("UIStroke", { Color = GOLD, Thickness = 2.5 }, disc)
	bit(all, 85, 60, 9, 9, 45) -- the point under the disc
	local icon = make("Frame", { Size = UDim2.fromOffset(40, 40), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1 }, disc)
	make("UIScale", { Scale = 0.86 }, icon)
	;(ICONS[kind] or ICONS.use)(icon)
	if kind == "talk" or person then
		Ui.text({ Size = UDim2.new(1, 0, 0, 24), Position = UDim2.fromOffset(0, 68), FontFace = Ui.TITLE, TextSize = 21, TextColor3 = BONE, TextStrokeTransparency = 0.1, Text = g.name }, all)
	end
	-- remember how see-through everything is meant to be, for fading
	g.fades, g.faded = {}, nil
	for _, d in all:GetDescendants() do
		if d:IsA("UIStroke") then table.insert(g.fades, { d, "Transparency", d.Transparency })
		elseif d:IsA("TextLabel") then table.insert(g.fades, { d, "TextTransparency", d.TextTransparency }) table.insert(g.fades, { d, "TextStrokeTransparency", d.TextStrokeTransparency })
		elseif d:IsA("Frame") then table.insert(g.fades, { d, "BackgroundTransparency", d.BackgroundTransparency }) end
	end
end
for _, p in CS:GetTagged("GrandmaGoal") do add(p) end
CS:GetInstanceAddedSignal("GrandmaGoal"):Connect(add)
CS:GetInstanceRemovedSignal("GrandmaGoal"):Connect(drop)

local function allowed()
	return state.inMatch and not state.tasking and not state.talking and not state.cine and not state.title and not Ui.anyOpen() and not me:GetAttribute("Hiding")
end
local nextCheck = 0
RunService.RenderStepped:Connect(function(dt)
	local now = os.clock()
	local camera = workspace.CurrentCamera
	if glows.Parent ~= camera then
		glows = make("Folder", { Name = "GrandmaGoalGlows" }, camera)
		for _, g in goals do if g.glow then g.glow.Parent = glows end end
	end
	if now > nextCheck then
		nextCheck = now + 0.15
		local ok, eye, list = allowed(), camera.CFrame.Position, {}
		for part, g in goals do
			if not part.Parent then drop(part) continue end
			local kind = part:GetAttribute("Goal") or "use"
			if g.gui and (kind ~= g.kind or (part:GetAttribute("GoalName") or "") ~= g.name) then
				g.gui:Destroy() g.gui = nil
				if g.glow then g.glow:Destroy() g.glow = nil end
			end
			if not g.gui then build(part, g) end
			local at = part.Position
			g.dist = (at - eye).Magnitude
			g.want = false
			if ok and g.dist < FAR and part:IsDescendantOf(workspace) then
				local high = g.person and g.person:FindFirstChild("Head")
				g.want = not Place.wallBetween(eye, at + Vector3.new(0, 0.3, 0), 1.6) or (high ~= nil and not Place.wallBetween(eye, high.Position, 1))
				if g.want then table.insert(list, g) end
			end
		end
		table.sort(list, function(a, b) return a.dist < b.dist end)
		for i = MOST + 1, #list do list[i].want = false end
	end
	local pulse = 0.5 + 0.5 * math.sin(now * 2.6)
	for part, g in goals do
		if not g.gui then continue end
		g.shown = math.clamp(g.shown + (g.want and dt * 5 or -dt * 7), 0, 1)
		local on = g.shown > 0.01
		g.gui.Enabled = on
		if g.glow then
			g.glow.Enabled = on
			g.glow.OutlineTransparency = 1 - g.shown * (0.7 + 0.3 * pulse)
			g.glow.FillTransparency = 1 - g.shown * (0.06 + 0.1 * pulse)
		end
		if on then
			if g.faded ~= g.shown then
				g.faded = g.shown
				for _, f in g.fades do f[1][f[2]] = 1 - (1 - f[3]) * g.shown end
			end
			g.gui.StudsOffsetWorldSpace = Vector3.new(0, g.top + math.sin(now * 3 + g.phase) * 0.18, 0)
			local far = math.clamp(1.1 - (g.dist or 20) / 120, 0.6, 1)
			g.size.Scale = far * math.clamp(Ui.scale.Scale + 0.1, 0.75, 1.15)
		end
	end
end)

---------------------------------------------------------------- NO PROMPTS THROUGH WALLS
local prompts = {}
local function watch(d) if d:IsA("ProximityPrompt") then prompts[d] = prompts[d] or {} end end
for _, d in workspace:GetDescendants() do watch(d) end
workspace.DescendantAdded:Connect(watch)
workspace.DescendantRemoving:Connect(function(d)
	local r = prompts[d]
	if r then
		if r.reach then d.MaxActivationDistance = r.reach end
		prompts[d] = nil
	end
end)
-- and sitting down or having a natter never gets in the way of something you need (they all use the same button)
local LOW = { Sit = true, Natter = true }
task.spawn(function()
	while true do
		task.wait(1 / 6)
		local view = workspace.CurrentCamera.CFrame
		local eye, ahead = view.Position, view.LookVector
		local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
		local body = root and root.Position or eye
		local low, best = {}, nil -- best = how far off the middle of your view the nearest thing that matters is
		for p, r in prompts do
			local at = p.Parent
			local pos = at and (at:IsA("BasePart") and at.Position or at:IsA("Attachment") and at.WorldPosition or at:IsA("Model") and at:GetPivot().Position)
			local reach = r.reach or p.MaxActivationDistance
			r.blocked = false
			if pos and (pos - eye).Magnitude < math.max(14, reach + 4) then
				r.blocked = Place.wallBetween(eye, pos, 1.3)
				if not r.blocked and p.Enabled and (pos - body).Magnitude < reach + 0.6 then
					local angle = math.deg(math.acos(math.clamp((pos - eye).Unit:Dot(ahead), -1, 1)))
					if LOW[p.ActionText] then low[p] = angle elseif angle < 75 and (not best or angle < best) then best = angle end
				end
			end
		end
		for p, angle in low do if best and best < angle + 14 then prompts[p].blocked = true end end
		for p, r in prompts do
			local blocked = r.blocked
			if blocked then
				if p.MaxActivationDistance > 0 then r.reach = p.MaxActivationDistance p.MaxActivationDistance = 0 end
			elseif r.reach then
				if p.MaxActivationDistance == 0 then p.MaxActivationDistance = r.reach end
				r.reach = nil
			end
		end
	end
end)
