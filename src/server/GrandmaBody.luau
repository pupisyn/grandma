-- BODY: hiding places (and the closet heartbeat), sitting down, crouching, doors and the kids' shortcuts
return function(Kit)
local Players, TweenService, CollectionService = game:GetService("Players"), game:GetService("TweenService"), game:GetService("CollectionService")
local Config, rootOf, remote, AREAS, map, rng = Kit.Config, Kit.rootOf, Kit.remote, Kit.AREAS, Kit.map, Kit.rng
local body = Kit.newRemote("RemoteEvent", "GrandmaBody") -- crouching, standing up, heartbeat presses
local V, C = Vector3.new, Color3.fromRGB

local function prompt(parent, action, object, reach, hold, f)
	local p = Instance.new("ProximityPrompt")
	p.ActionText, p.ObjectText, p.MaxActivationDistance, p.HoldDuration = action, object, reach, hold or 0
	p.RequiresLineOfSight = false
	p.Style = Enum.ProximityPromptStyle.Custom
	p.Triggered:Connect(function(player)
		if Kit.blocked and Kit.blocked(player, p.Parent) then return end
		f(player)
	end)
	p.Parent = parent
	return p
end
local function flatDist(a, b) return V(a.X - b.X, 0, a.Z - b.Z).Magnitude end

---------------------------------------------------------------- DOORS
local doors = {}
-- (once, and not too loud. If the same door's only just creaked, it keeps quiet)
local function doorSound(d, id, volume)
	local loud = volume > 0.5
	if os.clock() - (d.creaked or -9) < (loud and 0.6 or 2.6) then return end
	d.creaked = os.clock()
	local s = d.sounds[id]
	if not s then
		local a = Instance.new("Attachment")
		a.WorldPosition = d.centre
		a.Parent = workspace.Terrain
		s = Kit.sound3D(a, Config.Sounds[id], volume, 46)
		d.sounds[id] = s
	end
	s.Volume, s.TimePosition = volume, 0
	s:Play()
end
local function swing(d, open, secs)
	d.open = open
	for _, leaf in d.leaves do
		local closed = leaf:GetAttribute("Closed")
		local goal = open and closed * CFrame.Angles(0, math.rad(100) * leaf:GetAttribute("Side"), 0) or closed
		local value = d.values[leaf]
		if not value then
			value = Instance.new("CFrameValue")
			value.Value = closed
			value.Changed:Connect(function(cf) leaf:PivotTo(cf) end)
			d.values[leaf] = value
		end
		TweenService:Create(value, TweenInfo.new(secs, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = goal }):Play()
	end
	for _, p in d.prompts do p.ActionText = open and "Close" or "Open" end
end
function Kit.openDoor(id, secs, slam)
	local d = doors[id]
	if not d then return end
	d.ticket += 1
	local ticket = d.ticket
	if not d.open then
		swing(d, true, slam and 0.18 or 0.55)
		doorSound(d, "door", slam and 0.6 or 0.2)
	end
	if secs then task.delay(secs, function() if d.ticket == ticket then Kit.closeDoor(id) end end) end
end
function Kit.closeDoor(id, slam)
	local d = doors[id]
	if not d or not d.open then return end
	d.ticket += 1
	swing(d, false, slam and 0.15 or 0.6)
	doorSound(d, "door", slam and 0.75 or 0.12)
end
function Kit.lockDoor(id, locked)
	local d = doors[id]
	if not d then return end
	if locked then Kit.closeDoor(id) end
	d.model:SetAttribute("Locked", locked)
	for _, m in d.mods do m.PassThrough = not locked end
end
function Kit.doorNear(pos, radius)
	local best, bestDist
	for id, d in doors do
		local dist = flatDist(pos, d.centre)
		if dist < radius and math.abs(pos.Y - d.centre.Y) < 7 and (not bestDist or dist < bestDist) then best, bestDist = id, dist end
	end
	return best
end
for _, model in map.Doors:GetChildren() do
	local id = model.Name
	local d = { model = model, leaves = {}, values = {}, prompts = {}, mods = {}, sounds = {}, ticket = 0, centre = model:GetAttribute("Centre") or model:GetPivot().Position }
	doors[id] = d
	for _, leaf in model:GetChildren() do
		if not leaf:GetAttribute("Closed") then continue end
		table.insert(d.leaves, leaf)
		local slab = leaf:FindFirstChild("Slab")
		if not slab then continue end
		local mod = slab:FindFirstChildOfClass("PathfindingModifier")
		if mod then table.insert(d.mods, mod) end
		table.insert(d.prompts, prompt(slab, "Open", "Door", 6.5, 0, function(player)
			if not rootOf(player) then return end
			if model:GetAttribute("Locked") then
				remote:FireClient(player, "say", "", "It's locked.", 2)
				doorSound(d, "creak", 0.22)
			elseif d.open then Kit.closeDoor(id)
			else
				Kit.openDoor(id, 25)
				local m = Kit.match
				local info = m and m.players[player]
				if info and Kit.noise then Kit.noise(m, d.centre, info.crouching and 12 or 28, player) end -- doors creak. (Crouch, and you ease it open)
				if info and Kit.onDoor then Kit.onDoor(m, player, d.centre, id) end -- (GrandmaScares: is there anybody behind it?)
			end
		end))
	end
end
local function resetDoors()
	for id in doors do
		Kit.closeDoor(id)
		Kit.lockDoor(id, doors[id].model:GetAttribute("StartsLocked") == true)
	end
end

---------------------------------------------------------------- HIDING PLACES
local WOOD, DARK, CLOTH, BRASS = C(104, 66, 42), C(62, 40, 30), C(116, 34, 38), C(186, 148, 78)
local M = Enum.Material
local EYE = { Wardrobe = 3.1, Locker = 3.1, Curtain = 3.1, Cupboard = 2.4, Basket = 1.9, UnderBed = 1, Outhouse = 3.1 }
local NAMES = { Wardrobe = "Wardrobe", Locker = "Locker", Curtain = "Curtain", Cupboard = "Cupboard", Basket = "Laundry basket", UnderBed = "Under the bed", Outhouse = "Outside toilet" }
local function furnish(marker)
	local kind = marker:GetAttribute("Kind") or "Wardrobe"
	if not EYE[kind] then kind = "Wardrobe" end
	local model = Instance.new("Model")
	model.Name = marker.Name
	local eye = EYE[kind]
	local pick = (tonumber(marker.Name:match("%d+")) or 1)
	local floor = marker.CFrame * CFrame.new(0, -marker.Size.Y / 2, 0) -- looking out of the front (-Z)
	local function box(name, size, at, colour, material, collide, turn)
		local p = Instance.new("Part")
		p.Name, p.Anchored, p.Size, p.CFrame, p.Color, p.Material = name, true, size, floor * CFrame.new(at) * (turn or CFrame.identity), colour, material or M.Wood
		p.CanCollide, p.CanTouch = collide ~= false, false
		p.Parent = model
		return p
	end
	local function round(name, long, wide, at, colour, material, turn) -- a cylinder lying along x
		local p = box(name, V(long, wide, wide), at, colour, material, false, turn)
		p.Shape = Enum.PartType.Cylinder
		return p
	end
	local UP, OUT = CFrame.Angles(0, 0, math.pi / 2), CFrame.Angles(0, math.pi / 2, 0) -- standing up, or facing out of the front
	local function ball(size, at, colour, material) local p = box("Knob", V(size, size, size), at, colour, material or M.Metal, false) p.Shape = Enum.PartType.Ball return p end
	local function words(part, text, size, colour)
		local g = Instance.new("SurfaceGui")
		g.Face, g.SizingMode, g.PixelsPerStud, g.MaxDistance = Enum.NormalId.Front, Enum.SurfaceGuiSizingMode.PixelsPerStud, 50, 40
		local l = Instance.new("TextLabel")
		l.Size, l.BackgroundTransparency, l.Text, l.TextSize, l.TextColor3, l.FontFace = UDim2.fromScale(1, 1), 1, text, size, colour, Font.fromEnum(Enum.Font.SpecialElite)
		l.Parent, g.Parent = g, part
	end
	-- upright ones: a case with two doors that have a slot to peep through at a kid's eye height
	local function case(w, h, d, colour, material, trim)
		trim = trim or DARK
		box("Back", V(w, h, 0.2), V(0, h / 2, d / 2 - 0.1), colour, material)
		for _, x in { -1, 1 } do
			box("Side", V(0.2, h, d), V(x * (w / 2 - 0.1), h / 2, 0), colour, material)
			box("Post", V(0.26, h, 0.26), V(x * (w / 2 - 0.05), h / 2, -d / 2 + 0.05), trim, material, false)
		end
		box("Plinth", V(w + 0.24, 0.36, d + 0.2), V(0, 0.18, 0), trim, material, false)
		box("Top", V(w + 0.3, 0.22, d + 0.3), V(0, h + 0.11, 0), trim, material)
		local low, high = eye - 0.45, h - eye - 0.2
		for _, x in { -1, 1 } do
			local dw, cx, z = w / 2 - 0.2, x * (w / 4 - 0.03), -d / 2 + 0.1
			box("Door", V(dw, low, 0.16), V(cx, low / 2, z), colour, material)
			box("Door", V(dw, high, 0.16), V(cx, eye + 0.2 + high / 2, z), colour, material)
			for i = 0, 2 do box("Slat", V(dw, 0.07, 0.1), V(cx, eye - 0.34 + i * 0.22, z), trim, material) end
			-- raised panels
			for _, q in { { 0.5, low - 0.16 }, { eye + 0.36, h - 0.16 } } do
				local ph = q[2] - q[1]
				if ph > 0.7 then
					local shade = colour:Lerp(Color3.new(0, 0, 0), 0.14)
					box("Panel", V(dw - 0.5, ph - 0.3, 0.06), V(cx, (q[1] + q[2]) / 2, z - 0.09), shade, material, false)
					for _, e in { -1, 1 } do
						box("Bead", V(dw - 0.36, 0.08, 0.1), V(cx, (q[1] + q[2]) / 2 + e * (ph / 2 - 0.1), z - 0.09), trim, material, false)
						box("Bead", V(0.08, ph - 0.28, 0.1), V(cx + e * (dw / 2 - 0.2), (q[1] + q[2]) / 2, z - 0.09), trim, material, false)
					end
				end
			end
			ball(0.2, V(x * 0.24, eye - 0.85, z - 0.2), BRASS)
			round("Plate", 0.04, 0.3, V(x * 0.24, eye - 0.85, z - 0.1), BRASS, M.Metal, OUT)
		end
	end
	if kind == "Wardrobe" then
		local colour = ({ WOOD, C(126, 82, 50), C(84, 50, 40), C(112, 92, 66) })[pick % 4 + 1]
		case(3.8, 7.3, 2.8, colour)
		box("Cornice", V(4.3, 0.2, 3.3), V(0, 7.62, 0), DARK, nil, false)
		box("Cornice", V(4.1, 0.16, 3.2), V(0, 7.8, 0), colour, nil, false)
		for i = 0, 6 do ball(0.18, V(-1.8 + i * 0.6, 7.42, -1.58), BRASS:Lerp(DARK, 0.4), M.Wood) end
		if pick % 3 == 0 then -- luggage on top
			box("Case", V(2.2, 0.7, 1.4), V(-0.4, 8.23, 0.1), C(120, 56, 44), M.Leather, false, CFrame.Angles(0, 0.2, 0))
			for _, x in { -1, 1 } do box("Strap", V(0.16, 0.74, 1.44), V(-0.4 + x * 0.6, 8.23, 0.1 - x * 0.12), C(70, 46, 34), M.Leather, false, CFrame.Angles(0, 0.2, 0)) end
		elseif pick % 3 == 1 then -- a hat box
			round("HatBox", 0.8, 1.7, V(0.5, 8.28, 0.1), C(196, 160, 150), M.Fabric, UP)
			round("HatLid", 0.22, 1.84, V(0.5, 8.74, 0.1), C(150, 84, 90), M.Fabric, UP)
		end
	elseif kind == "Locker" then
		local colour = ({ C(92, 112, 104), C(108, 116, 128), C(120, 104, 84) })[pick % 3 + 1]
		case(2.8, 6.4, 2.4, colour, M.CorrodedMetal, colour:Lerp(C(40, 40, 40), 0.35))
		for _, x in { -1, 1 } do for i = 0, 3 do box("Vent", V(0.7, 0.06, 0.05), V(x * 0.67, 5.95 - i * 0.18, -1.22), C(20, 22, 22), M.Metal, false) end end
		words(box("Number", V(0.6, 0.42, 0.05), V(-0.67, 4.2, -1.25), C(226, 214, 180), M.SmoothPlastic, false), tostring(pick + 4), 20, C(40, 24, 20))
		words(box("Name", V(0.8, 0.42, 0.05), V(0.67, 4.2, -1.25), C(226, 214, 180), M.SmoothPlastic, false), ({ "NORA", "TOM", "EDIE", "WILF", "SUE" })[pick % 5 + 1], 15, C(120, 26, 24))
	elseif kind == "Cupboard" then
		local colour = ({ C(196, 182, 148), C(140, 160, 142), C(170, 130, 96) })[pick % 3 + 1]
		case(3.8, 3.9, 2.8, colour)
		box("Worktop", V(4.2, 0.2, 3.1), V(0, 4.2, 0), C(120, 80, 52), nil, false)
		round("Tin", 0.9, 0.8, V(-1.2, 4.75, 0.5), C(150, 44, 40), M.Metal, UP)
		round("TinLid", 0.12, 0.86, V(-1.2, 5.24, 0.5), BRASS, M.Metal, UP)
		box("Books", V(0.9, 0.24, 1.1), V(1, 4.42, 0.3), C(70, 84, 110), M.Fabric, false, CFrame.Angles(0, 0.3, 0))
		box("Books", V(0.8, 0.2, 1), V(1.05, 4.64, 0.3), C(120, 60, 50), M.Fabric, false, CFrame.Angles(0, -0.1, 0))
	elseif kind == "Curtain" then
		round("Rail", 4.8, 0.18, V(0, 7.8, -1.2), BRASS, M.Metal)
		for _, x in { -1, 1 } do ball(0.36, V(x * 2.45, 7.8, -1.2), BRASS) end
		box("Pelmet", V(4.7, 0.9, 0.3), V(0, 8.1, -1.34), CLOTH:Lerp(DARK, 0.2), M.Fabric, false)
		box("Trim", V(4.74, 0.1, 0.34), V(0, 7.64, -1.34), BRASS, M.Fabric, false)
		for i = -8, 8 do
			local x, z = i * 0.27, -1.2 + (i % 2) * 0.2
			local shade = CLOTH:Lerp(DARK, (i % 3) * 0.14)
			if math.abs(i) <= 1 then
				box("Fold", V(0.3, eye - 0.4, 0.2), V(x, (eye - 0.4) / 2, z), shade, M.Fabric, false)
				box("Fold", V(0.3, 7.4 - eye, 0.2), V(x, eye + 0.35 + (7.4 - eye) / 2, z), shade, M.Fabric, false)
			else
				box("Fold", V(0.3, 7.75, 0.24), V(x, 3.9, z), shade, M.Fabric, false)
			end
			box("Hem", V(0.3, 0.12, 0.28), V(x, 0.2, z), BRASS, M.Fabric, false)
		end
	elseif kind == "Basket" then
		local weave = C(162, 122, 74)
		for i = 0, 5 do -- woven a row at a time
			local y, shade = 0.22 + i * 0.43, weave:Lerp(C(104, 72, 42), (i % 2) * 0.35)
			for _, x in { -1, 1 } do box("Side", V(0.24 + (i % 2) * 0.06, 0.4, 2.8), V(x * 1.6, y, 0), shade, M.WoodPlanks) end
			box("Back", V(3.4, 0.4, 0.24 + (i % 2) * 0.06), V(0, y, 1.4), shade, M.WoodPlanks)
			if i < 4 then box("Front", V(3.4, 0.4, 0.24 + (i % 2) * 0.06), V(0, y, -1.4), shade, M.WoodPlanks) end
		end
		for _, x in { -1, 1 } do for _, z in { -1, 1 } do box("Post", V(0.3, 2.7, 0.3), V(x * 1.62, 1.35, z * 1.42), C(104, 72, 42), nil, false) end end
		box("Lid", V(3.7, 0.24, 3.2), V(0, 2.8, 0), weave, M.WoodPlanks)
		box("Washing", V(2.2, 0.3, 1.2), V(0.3, 3.05, 0.4), C(214, 206, 190), M.Fabric, false, CFrame.Angles(0, 0.2, 0.04))
		box("Washing", V(1.4, 0.26, 1), V(-0.4, 3.26, 0.2), C(120, 144, 170), M.Fabric, false, CFrame.Angles(0, -0.3, 0))
		box("Sock", V(0.34, 1, 0.12), V(-1, 2.4, -1.6), C(170, 60, 56), M.Fabric, false)
	elseif kind == "Outhouse" then -- at the bottom of the garden
		local plank = C(120, 98, 72)
		case(3.9, 7.5, 3, plank, M.WoodPlanks, C(84, 66, 48))
		box("Roof", V(4.8, 0.3, 4.1), V(0, 8.05, 0), C(70, 78, 76), M.CorrodedMetal, true, CFrame.Angles(0.13, 0, 0))
		box("Wedge", V(3.8, 0.5, 0.2), V(0, 7.85, -1.3), plank, M.WoodPlanks, false)
		round("Moon", 0.05, 0.8, V(-0.9, 6.3, -1.6), C(244, 226, 170), M.SmoothPlastic, OUT)
		round("Shade", 0.06, 0.7, V(-0.7, 6.4, -1.61), plank:Lerp(Color3.new(0, 0, 0), 0.14), M.WoodPlanks, OUT)
		words(box("Sign", V(1.5, 0.42, 0.06), V(0.85, 6.3, -1.6), C(214, 198, 160), nil, false), "ENGAGED", 17, C(130, 30, 28))
	else -- under a bed
		for _, sx in { -1, 1 } do for _, sz in { -1, 1 } do box("Leg", V(0.3, 1.8, 0.3), V(sx * 2.1, 0.9, sz * 1.5), DARK) end end
		box("Frame", V(4.6, 0.3, 3.4), V(0, 1.75, 0), DARK)
		box("Mattress", V(4.4, 0.6, 3.2), V(0, 2.2, 0), C(188, 176, 150), M.Fabric)
		box("Blanket", V(4.5, 0.2, 2.4), V(0, 2.55, 0.3), CLOTH, M.Fabric, false)
		box("Valance", V(4.5, 0.4, 0.08), V(0, 1.5, -1.7), CLOTH, M.Fabric, false)
	end
	local body_ = box("Body", V(2, 2, 1), V(0, eye, 0), WOOD, nil, false)
	body_.Transparency, body_.CanQuery = 1, false
	model.PrimaryPart = body_
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Room", marker:GetAttribute("Room"))
	model:SetAttribute("Stand", (floor * CFrame.new(0, 0, -3.8)).Position)
	model.Parent = marker.Parent
	marker:Destroy()
	return model
end
for _, folder in AREAS do
	local list = folder:FindFirstChild("HidingSpots")
	if list then for _, marker in list:GetChildren() do if marker:IsA("BasePart") then furnish(marker) end end end
end

local function leaveCupboard(player, info)
	local cupboard = info.cupboard
	if not cupboard then return end
	info.cupboard, info.seen = nil, false
	cupboard:SetAttribute("Busy", nil)
	player:SetAttribute("Hiding", nil)
	player:SetAttribute("HideKind", nil)
	body:FireClient(player, "closetEnd")
	local root = rootOf(player)
	if root then
		local stand = cupboard:GetAttribute("Stand")
		root.Anchored = false
		Kit.moveTo(player, stand, stand + cupboard.PrimaryPart.CFrame.LookVector * 10)
	end
end
local function addHidingSpots(m, area)
	local list = AREAS[area]:FindFirstChild("HidingSpots")
	if not list then return end
	for _, cupboard in list:GetChildren() do
		local part = cupboard.PrimaryPart
		if not part or part:FindFirstChildOfClass("ProximityPrompt") then continue end
		cupboard:SetAttribute("Busy", nil)
		local p = prompt(part, "Hide", NAMES[cupboard:GetAttribute("Kind")], 6.5, 0, function(player)
			local info, root = m.players[player], rootOf(player)
			if not info or not root or info.cupboard or cupboard:GetAttribute("Busy") then return end
			Kit.standUp(player)
			cupboard:SetAttribute("Busy", true)
			-- did she watch you get in?
			local g = m.grandma
			info.seen = (m.mode == "chase" or m.called == player) and g ~= nil and Kit.sawYou ~= nil and Kit.sawYou(m, player) and (g.root.Position - root.Position).Magnitude < 34
			info.cupboard, info.hid = cupboard, true
			local secs = m.rules.hide * (info.breath or 1)
			info.hideUntil = os.clock() + secs
			root.Anchored = true
			local at = part.Position
			player.Character:PivotTo(CFrame.lookAlong(at - V(0, 0.9, 0), part.CFrame.LookVector))
			player:SetAttribute("HideKind", cupboard:GetAttribute("Kind"))
			player:SetAttribute("Hiding", secs)
			remote:FireClient(player, "face", at + part.CFrame.LookVector * 20)
		end)
		table.insert(m.prompts, p)
	end
end
Kit.leaveCupboard, Kit.addHidingSpots = leaveCupboard, addHidingSpots
Kit.on("match", function(m) for area in AREAS do addHidingSpots(m, area) end end)

---------------------------------------------------------------- THE CLOSET HEARTBEAT (she saw you get in)
local games = {}
function Kit.checkCloset(m, player, secs)
	local info = m.players[player]
	if not info or not info.cupboard then return true end
	local hard = m.modeName == "TORMENT" and 4 or m.modeName == "NIGHTMARE" and 3 or m.modeName == "HARD" and 2 or 1
	local beats, t = {}, 1.6 -- a second and a half to get ready
	while t < secs + 1.6 do
		table.insert(beats, t)
		t += rng:NextNumber(0.85, 1.15) - hard * 0.1
	end
	local window, allowed = 0.27 - hard * 0.03, math.max(1, 4 - hard)
	local game_ = { start = workspace:GetServerTimeNow(), beats = beats, window = window, hit = {}, misses = 0, allowed = allowed }
	games[player] = game_
	body:FireClient(player, "closet", game_.start, beats, window, allowed)
	local cupboard, safe = info.cupboard, true
	info.hideUntil = os.clock() + secs + 20
	while true do
		task.wait(0.1)
		if not m.running or m.players[player] ~= info or info.cupboard ~= cupboard then safe = false break end
		local now = workspace:GetServerTimeNow() - game_.start
		local missed = game_.misses
		for i, beat in beats do if not game_.hit[i] and now > beat + window + 0.45 then missed += 1 end end
		if missed > allowed then safe = false break end
		if now > beats[#beats] + window + 0.5 then break end
	end
	games[player] = nil
	info.hideUntil = os.clock() + m.rules.hide * (info.breath or 1)
	body:FireClient(player, "closetEnd", safe)
	return safe
end

---------------------------------------------------------------- SITTING
local taken = {} -- [player] = seat
function Kit.seatOf(player) return taken[player] end
function Kit.standUp(player)
	local seat = taken[player]
	if not seat then return end
	taken[player] = nil
	seat:SetAttribute("Taken", nil)
	player:SetAttribute("Seated", nil)
	local root = rootOf(player)
	if root then
		root.Anchored = false
		player.Character:PivotTo(CFrame.lookAlong(seat.Position + V(0, 2.4, 0), seat.CFrame.LookVector))
	end
end
function Kit.sit(player, seat)
	local root = rootOf(player)
	local info = Kit.match and Kit.match.players[player]
	if not root or not seat or seat:GetAttribute("Taken") or (info and info.cupboard) or player:GetAttribute("Captured") then return false end
	Kit.standUp(player)
	taken[player] = seat
	seat:SetAttribute("Taken", true)
	root.Anchored = true
	local at = seat.Position + V(0, seat.Size.Y / 2 + root.Size.Y / 2 + 0.05, 0)
	player.Character:PivotTo(CFrame.lookAlong(at, V(seat.CFrame.LookVector.X, 0, seat.CFrame.LookVector.Z).Unit))
	player:SetAttribute("Seated", true)
	remote:FireClient(player, "face", at + V(seat.CFrame.LookVector.X, 0, seat.CFrame.LookVector.Z).Unit * 20) -- look at the table, not the chair
	return true
end
local function seatPrompt(seat)
	if not seat:IsDescendantOf(map) or seat:FindFirstChildOfClass("ProximityPrompt") then return end
	local p = prompt(seat, "Sit", "Seat", 5, 0, function(player) Kit.sit(player, seat) end)
	seat:GetAttributeChangedSignal("Taken"):Connect(function() p.Enabled = not seat:GetAttribute("Taken") end)
end
for _, seat in CollectionService:GetTagged("GrandmaSeat") do seatPrompt(seat) end
CollectionService:GetInstanceAddedSignal("GrandmaSeat"):Connect(seatPrompt)

---------------------------------------------------------------- KIDS' SHORTCUTS: the laundry chute and the dumbwaiter
local function spot(area, name)
	local f = AREAS[area] and AREAS[area]:FindFirstChild("Spots")
	return f and f:FindFirstChild(name)
end
local function shortcut(fromArea, from, toArea, to, action, object, allowed, sound)
	local a, b = spot(fromArea, from), spot(toArea, to)
	if not (a and b) then return end
	prompt(a, action, object, 6, 1, function(player)
		local m = Kit.match
		if not (m and m.players[player] and rootOf(player)) or (allowed and not allowed(m)) then
			remote:FireClient(player, "say", "", "Not now.", 2)
			return
		end
		Kit.playAt(m, a.Position, sound, 1, 60)
		Kit.playAt(m, b.Position, sound, 1, 60)
		remote:FireClient(player, "fade", true)
		task.wait(0.6)
		if rootOf(player) and m.players[player] then
			Kit.moveTo(player, b.Position)
							if Kit.noise then Kit.noise(m, b.Position, 45, player) end
		end
		task.wait(0.2)
		remote:FireClient(player, "fade", false)
	end)
end
shortcut("house", "LaundryChute", "cellar", "ChuteEnd", "Slide down", "Laundry chute", nil, "creak")
local later = function(m) return m.dumbwaiter == true end
shortcut("sub", "Dumbwaiter", "house", "KitchenDumbwaiter", "Ride up", "Dumbwaiter", later, "boards")
shortcut("house", "KitchenDumbwaiter", "sub", "Dumbwaiter", "Ride down", "Dumbwaiter", later, "boards")

---------------------------------------------------------------- WHAT PLAYERS SEND
local lastSend = {}
body.OnServerEvent:Connect(function(player, kind, value)
	if kind == "crouch" then
		if type(value) ~= "boolean" then return end
		player:SetAttribute("Crouching", value or nil)
		local info = Kit.match and Kit.match.players[player]
		if info then info.crouching = value end
	elseif kind == "stand" then
		Kit.standUp(player)
	elseif kind == "beat" then
		local g = games[player]
		if not g or type(value) ~= "number" or value ~= value then return end
		if os.clock() - (lastSend[player] or 0) < 0.12 then g.misses += 1 return end -- mashing doesn't work
		lastSend[player] = os.clock()
		local at = value - g.start
		if math.abs(workspace:GetServerTimeNow() - value) > 0.8 then return end
		for i, beat in g.beats do
			if not g.hit[i] and math.abs(at - beat) <= g.window + 0.03 then g.hit[i] = true return end
		end
		g.misses += 1
	end
end)

Kit.on("finish", function()
	for player in table.clone(taken) do Kit.standUp(player) end
	for _, folder in AREAS do
		local list = folder:FindFirstChild("HidingSpots")
		if list then for _, c in list:GetChildren() do
			c:SetAttribute("Busy", nil)
			local p = c.PrimaryPart and c.PrimaryPart:FindFirstChildOfClass("ProximityPrompt")
			if p then p:Destroy() end
		end end
	end
end)
Kit.on("reset", resetDoors)
Kit.on("leave", function(player) Kit.standUp(player) games[player] = nil end)
Kit.on("character", function(player) if taken[player] then taken[player]:SetAttribute("Taken", nil) taken[player] = nil end player:SetAttribute("Seated", nil) end)
resetDoors()
end
