-- FACES. Everybody blinks, their eyes move about, and their mouths move when they talk.
-- And Grandma's smile isn't always quite right. It's all drawn on your own computer, nearest faces first.
-- To make somebody pull a face: set the attribute Face on their model to one of the LOOKS (nil puts them back to normal).
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Ui = require(RS:WaitForChild("GrandmaUi"))
local map = workspace:WaitForChild("GrandmaGame")
local me, state = Players.LocalPlayer, Ui.state
local rng = Random.new()
local function mix(a, b, k) return a + (b - a) * k end

-- our short names for the bits of a face, and Roblox's names for them
local BOTH = { Smile = "LipCornerPuller", Frown = "LipCornerDown", Wide = "LipStretcher", Teeth = "UpperLipRaiser", Gums = "LowerLipDepressor", Eyes = "EyeUpperLidRaiser", Shut = "EyeClosed", Brows = "InnerBrowRaiser", Arch = "OuterBrowRaiser", Cross = "BrowLowerer", Cheeks = "CheekRaiser", Nose = "NoseWrinkler" }
local ONE = { Jaw = "JawDrop", Pout = "Pucker", Round = "Funneler", Left = "EyesLookLeft", Right = "EyesLookRight", Up = "EyesLookUp", Down = "EyesLookDown" }
local PARTS = {}
for name, prop in BOTH do PARTS[name] = { "Left" .. prop, "Right" .. prop } end
for name, prop in ONE do PARTS[name] = { prop } end
local EYES = { Left = true, Right = true, Up = true, Down = true }

local LOOKS = {
	kind = { Smile = 0.22, Cheeks = 0.1 },
	tired = { Shut = 0.22, Frown = 0.15 },
	cheery = { Smile = 0.6, Cheeks = 0.45, Arch = 0.2 },
	blank = { Eyes = 0.25, still = true },
	sweet = { Smile = 0.5, Cheeks = 0.35, Brows = 0.12 },
	happy = { Smile = 0.9, Cheeks = 0.6, Arch = 0.45, Teeth = 0.2 },
	laugh = { Smile = 1, Cheeks = 0.8, Jaw = 0.5, Teeth = 0.5, Shut = 0.4 },
	shout = { Jaw = 0.2, Wide = 0.35, Teeth = 0.4, Gums = 0.3, Arch = 0.7, Eyes = 0.5 },
	whisper = { Round = 0.2, Brows = 0.6, Shut = 0.12 },
	scared = { Brows = 1, Eyes = 0.9, Wide = 0.5, Frown = 0.6, Jaw = 0.1 },
	-- hers
	wrong = { Smile = 1, Eyes = 1, Teeth = 1, Gums = 1, Wide = 1, Arch = 0.8, Jaw = 0.2, still = true },
	tight = { Smile = 1, Eyes = 1, Teeth = 0.2, Wide = 0.6, Arch = 1, still = true },
	listen = { Round = 0.7, Jaw = 0.4, Eyes = 1, Brows = 0.8, Arch = 1, still = true },
	hunt = { Smile = 1, Eyes = 1, Teeth = 1, Gums = 1, Wide = 1, Arch = 1, Jaw = 0.6, still = true }, -- she's so pleased to see you
	slack = { Jaw = 0.3, Eyes = 0.8, Brows = 0.5, Frown = 0.4, still = true },
	scream = { Jaw = 1, Eyes = 1, Teeth = 1, Gums = 1, Wide = 1, Cross = 1, Nose = 1, still = true, fast = true },
	cough = { Shut = 0.9, Jaw = 0.5, Cross = 0.6, Wide = 0.4 },
	doze = { Shut = 1, Jaw = 0.14, still = true },
	whistle = { Pout = 0.9, Arch = 0.3 },
}
local NATURES = { "kind", "kind", "cheery", "tired", "kind" }
-- whose mouth it is when a voice is heard
local WHO = { Grandma = { Grandma = true, Gran = true }, ["Grandma?"] = { Grandma = true, Spare = true }, ["The Thing"] = { TrueForm = true }, ["Mr Whitlock"] = { Whitlock = true }, ["The vicar"] = { Vicar = true } }
local HERS = { Grandma = true, Spare = true, TrueForm = true, Gran = true, Back = true }

local faces = {} -- [FaceControls] = what we know about it
local function add(fc)
	local head = fc.Parent
	local model = head and head:IsA("BasePart") and head.Parent
	if faces[fc] or not model or Players:GetPlayerFromCharacter(model) then return end
	faces[fc] = {
		fc = fc, head = head, model = model, kind = model:GetAttribute("Kind") or model.Name, now = {}, set = {},
		nature = NATURES[#model.Name * 7 % #NATURES + 1], blinkAt = os.clock() + rng:NextNumber(1, 5), eyesAt = 0, ex = 0, ey = 0, grow = 0, slipAt = os.clock() + rng:NextNumber(9, 20), slipTill = 0, shapeAt = 0, shape = {}, last = 0, born = os.clock(),
	}
end
workspace.DescendantAdded:Connect(function(d) if d.ClassName == "FaceControls" then add(d) end end)
workspace.DescendantRemoving:Connect(function(d) if d.ClassName == "FaceControls" then faces[d] = nil end end)
for _, d in workspace:GetDescendants() do if d.ClassName == "FaceControls" then add(d) end end

local function put(f, name, v)
	local was = f.set[name] or 0
	if math.abs(was - v) < 0.01 and not (v == 0 and was ~= 0) then return end
	f.set[name] = v
	for _, prop in PARTS[name] do f.fc[prop] = v end
end
-- pull a face this instant (for photographs)
function Ui.pullFace(model, name)
	local head = model:FindFirstChild("Head")
	local fc = head and head:FindFirstChildOfClass("FaceControls")
	if not fc then return end
	model:SetAttribute("Face", name)
	for part, props in PARTS do if not EYES[part] then for _, prop in props do fc[prop] = LOOKS[name][part] or 0 end end end
end

-- what sort of face, and how much of a second one is mixed in
local function mood(f, t, far)
	local m, kind = f.model, f.kind
	local told = m:GetAttribute("Face")
	if told and LOOKS[told] then return LOOKS[told] end
	if state.talker == m and LOOKS[state.talkMood or ""] then return LOOKS[state.talkMood] end
	if m:GetAttribute("Stunned") then return LOOKS.cough end
	if HERS[kind] then
		local doing = m:GetAttribute("State")
		local hunting = m:GetAttribute("Hunting") or doing == "run"
		if kind == "TrueForm" then return hunting and LOOKS.hunt or LOOKS.slack end
		if hunting then return LOOKS.hunt end
		if doing == "stalk" or doing == "peek" or doing == "creep" then return LOOKS.tight end
		if doing == "gasp" or doing == "notice" then return LOOKS.listen end
		if kind == "Spare" or kind == "Back" or doing == "catch" then return LOOKS.wrong end
		if doing == "listen" and (map:GetAttribute("Weird") or 0) >= 0.9 then return LOOKS.listen end
		if t < f.slipTill then return LOOKS.wrong end -- just for a moment, it slips
		-- the longer you look at her, the wider it gets. Look away, and it's gone
		local weird = kind == "Gran" and 0.8 or map:GetAttribute("Night") and 1 or map:GetAttribute("Weird") or 0
		return LOOKS.sweet, LOOKS.wrong, weird >= 1 and 0.4 + 0.6 * f.grow or weird * f.grow
	end
	if kind == "Driver" then return LOOKS.whistle end
	local style = m:GetAttribute("SitStyle") or m:GetAttribute("Act")
	local k = t + (m:GetAttribute("Breathe") or 0) * 3 -- (the same beat as their arms: GrandmaPeopleClient)
	if style == "doze" then return LOOKS.doze
	elseif style == "still" or style == "strap" and m:GetAttribute("LookAt") then return LOOKS.blank
	elseif style == "laugh" then return LOOKS.cheery, LOOKS.laugh, math.clamp(math.sin(k * 0.55) * 2.5 - 0.8, 0, 1)
	elseif style == "tea" then return LOOKS[f.nature], LOOKS.whistle, math.clamp(math.sin(k * 0.8) * 3 - 2, 0, 1) end
	return LOOKS[f.nature]
end

-- is this the one who's talking? Gives back the voice, and how it's being said (their hands go with it: GrandmaPeopleClient)
local function toneOf(who, words)
	if who == "Grandma?" or who == "The Thing" then return "wrong" end
	if words:find("...", 1, true) then return "whisper" end
	local loud = 0
	for w in words:gmatch("%a+") do if #w > 2 and w == w:upper() then loud += 1 end end
	return (loud >= 2 or loud >= 1 and words:sub(-1) == "!") and "shout" or "happy"
end
function Ui.isSaying(model, kind, t)
	local v = Ui.voice
	if not v or t - v.at > 20 then return nil end
	local mine
	if state.talker and v.who == state.talkName then mine = state.talker == model
	else mine = (WHO[v.who] and WHO[v.who][kind]) or v.who == kind end
	if not mine or not ((v.tts.Parent and v.tts.IsPlaying) or t - v.at < 0.5 + (v.heard and 0 or #v.words * 0.065)) then return nil end
	return v, state.talker == model and state.talkMood or toneOf(v.who, v.words)
end
-- are they the one talking? How loud, 0 to 1
local function voice(f, t)
	local v = Ui.voice
	if v and t - v.at < 20 then
		local mine
		if state.talker and v.who == state.talkName then mine = state.talker == f.model
		elseif v.who == "Everybody on the coach" then mine = f.model:GetAttribute("OnCoach")
		else mine = (WHO[v.who] and WHO[v.who][f.kind]) or v.who == f.kind end
		if mine then
			if v.tts.Parent and v.tts.IsPlaying then
				local rms = v.meter.RmsLevel
				v.loud = math.max((v.loud or 0.12) * 0.998, rms) -- (some voices are quieter than others)
				return math.clamp((rms / v.loud * 2.1) ^ 0.62 - 0.08, 0, 1)
			elseif not v.heard and t - v.at > 0.9 and t - v.at < 0.9 + #v.words * 0.065 then -- no sound? They still say it
				return math.clamp(math.noise(t * 7, #v.words) * 1.6 + 0.35, 0, 1)
			end
		end
	end
	if (f.model:GetAttribute("SitStyle") or f.model:GetAttribute("Act")) == "chat" and math.sin((t + (f.model:GetAttribute("Breathe") or 0) * 3) * 0.5) > 0 then return math.clamp(math.noise(t * 6, f.blinkAt) * 1.5 + 0.2, 0, 0.8) end
	return nil
end

-- THE THING's mouth: the bottom of it drops away from the top. j = 0 is as shut as it goes, 1 is a scream
local HALVES = { ThingMaw = "stretch", ThingLip = "stretch", ThingSkin = "stretch", ThingJaw = "low", ThingTooth = "tooth" }
local function hinge(f)
	f.teeth = {}
	for _, p in f.model:GetChildren() do
		local how = HALVES[p.Name]
		local at = how and f.head.CFrame:ToObjectSpace(p.CFrame)
		if how == "tooth" and at.Y > -0.545 * f.head.Size.Y / 1.22 then how = nil end -- (the top row stays where it is)
		if how then
			for _, c in p:GetChildren() do if c:IsA("WeldConstraint") then c.Enabled = false end end
			local w = Instance.new("Weld")
			w.Part0, w.Part1, w.C0, w.Parent = f.head, p, at, p
			table.insert(f.teeth, { p = p, w = w, at = at, how = how, size = p.Size, flat = p.Name == "ThingLip" })
		end
	end
	f.jaw = 0
end
local function gape(f, j)
	if math.abs(f.jaw - j) < 0.012 then return end
	f.jaw = j
	local top, k = -0.265 * f.head.Size.Y / 1.22, 0.62 + 0.62 * j
	for _, t in f.teeth do
		local y = top - (top - t.at.Y) * k
		t.w.C0 = CFrame.new(t.at.X, y, t.at.Z) * t.at.Rotation
		if t.how == "stretch" then t.p.Size = t.flat and Vector3.new(t.size.X, t.size.Y, t.size.Z * k) or Vector3.new(t.size.X, t.size.Y * k, t.size.Z) end
	end
end

local SHAPES = { { Round = 0.75, j = 0.7 }, { Wide = 0.5, Teeth = 0.3, j = 0.75 }, { Pout = 0.55, j = 0.45 }, { j = 1 }, { Gums = 0.4, j = 0.9 } }
local goal = {}
local function draw(f, t, dt, eye, far)
	local look, other, k = mood(f, t, far)
	table.clear(goal)
	for name in PARTS do
		local v = look[name] or 0
		if other then v = mix(v, other[name] or 0, k) end
		goal[name] = v
	end
	local still = look.still or other and other.still and k > 0.5
	-- talking
	local loud = voice(f, t)
	if loud then
		if t > f.shapeAt then f.shapeAt = t + rng:NextNumber(0.08, 0.15) f.shape = SHAPES[rng:NextInteger(1, #SHAPES)] end
		goal.Jaw = math.max(goal.Jaw * 0.5, loud * 0.92 * f.shape.j * (state.talkMood == "whisper" and 0.6 or 1))
		for name, v in f.shape do if name ~= "j" then goal[name] = math.max(goal[name], v * loud) end end
		if goal.Pout > 0.2 or goal.Round > 0.2 then goal.Smile *= 0.55 end
	end
	-- blinking (she doesn't, when it's gone wrong)
	if t > f.blinkAt then
		if t > f.blinkAt + 0.13 then f.blinkAt = t + (rng:NextNumber() < 0.15 and 0.12 or rng:NextNumber(1.8, 5.5)) elseif not still then goal.Shut = 1 end
	end
	if goal.Shut > 0.5 then goal.Eyes = 0 end
	-- eyes: hers are on you, whichever way she's facing. Everybody else's wander
	local hers = HERS[f.kind]
	local at = hers and far < 60 or f.model:GetAttribute("LookAt") == me.UserId or look == LOOKS.blank or far < 9 and math.noise(t * 0.4, f.shapeAt) > -0.2
	local doing = f.model:GetAttribute("State")
	if hers and (doing == "search" or doing == "leave" or doing == "listen") and f.model:GetAttribute("Face") == nil then at = false end -- she doesn't know where you are
	if at then
		local d = f.head.CFrame:VectorToObjectSpace((eye - f.head.Position).Unit)
		if d.Z < 0.15 then f.ex, f.ey = math.clamp(math.atan2(d.X, -d.Z) / 0.62, -1, 1), math.clamp(math.asin(math.clamp(d.Y, -1, 1)) / 0.5, -1, 1) else f.ex, f.ey = 0, 0 end
	elseif t > f.eyesAt then
		f.eyesAt = t + rng:NextNumber(0.7, 3.2)
		f.ex, f.ey = rng:NextNumber(-0.5, 0.5), rng:NextNumber(-0.35, 0.2)
	end
	goal.Right, goal.Left, goal.Up, goal.Down = math.max(0, f.ex), math.max(0, -f.ex), math.max(0, f.ey), math.max(0, -f.ey)
	if f.kind == "TrueForm" and look == LOOKS.hunt then goal.Jaw = 0.25 + 0.75 * math.abs(math.sin(t * 2.7)) ^ 0.6 -- snap, snap
	elseif look == LOOKS.hunt or look == LOOKS.scream then goal.Jaw = math.clamp(goal.Jaw + math.noise(t * 11, 2) * 0.3, 0, 1) end -- it won't keep still

	local slow = look.fast and 45 or t < f.slipTill + 0.1 and 30 or 8
	for name, v in goal do
		local rate = (name == "Shut" or EYES[name]) and 32 or loud and (name == "Jaw" or name == "Pout" or name == "Round") and (v > (f.now[name] or 0) and 42 or 17) or slow
		local n = mix(f.now[name] or 0, v, 1 - math.exp(-dt * rate))
		if n < 0.004 then n = 0 end
		f.now[name] = n
		put(f, name, n)
	end
	if f.kind == "TrueForm" then
		if not f.teeth and t - f.born > 1 then hinge(f) end
		if f.teeth then gape(f, f.now.Jaw) end
	end
end

RunService.PreAnimation:Connect(function(dt)
	local camera, t = workspace.CurrentCamera, os.clock()
	local eye = camera.CFrame.Position
	for _, f in faces do
		local d = f.head.Position - eye
		local far = d.Magnitude
		local gap = (far < 16 or state.talker == f.model) and 0 or far < 32 and 0.045 or 0.12
		if far > 75 or t - f.last < gap then continue end
		local _, seen = camera:WorldToViewportPoint(f.head.Position)
		if HERS[f.kind] then
			local watching = seen and far < 36 and d.Unit:Dot(camera.CFrame.LookVector) > 0.8
			f.grow = math.clamp(f.grow + (watching and dt / 7 or -dt * 1.2) * (gap == 0 and 1 or 3), 0, 1)
			if watching and t > f.slipAt and not state.talking then
				local weird = map:GetAttribute("Weird") or 0
				f.slipAt = t + rng:NextNumber(12, 26) / (0.4 + weird)
				if weird > 0 then f.slipTill = t + rng:NextNumber(0.16, 0.5) end
			end
		end
		if not seen and far > 6 then continue end
		draw(f, t, math.min(0.2, t - f.last), eye, far)
		f.last = t
	end
end)
