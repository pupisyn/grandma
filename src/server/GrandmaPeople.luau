-- PEOPLE: Grandma, the villagers, kid-sized players, hats, and how everybody moves their body.
-- Nobody here is a physics body: every NPC's root is anchored for life (so nobody can ever be knocked over),
-- and each has one smooth upright cylinder so you can't walk through them.
return function(Kit)
local Config, rng = Kit.Config, Kit.rng
local sound3D = Kit.sound3D
local characters = game:GetService("ServerStorage"):WaitForChild("GrandmaV4"):WaitForChild("Characters")
local COLOURS = {
	red = Color3.fromRGB(215, 35, 35), blue = Color3.fromRGB(50, 105, 255),
	green = Color3.fromRGB(35, 175, 75), yellow = Color3.fromRGB(250, 205, 40),
}
Kit.KINDS = {}
for i = 1, 28 do Kit.KINDS[i] = string.format("V%02d", i) end -- villagers to use as guests
local ALIAS = { TeaLady = "Brenda", Caretaker = "Whitlock", OldMan = "Reg", OldLady = "Dot", Farmer = "V03", FlowerLady = "V06" }
local SIT_STYLES = { "tea", "knit", "clap", "doze", "chat", "card", "wave" }

---------------------------------------------------------------- NPCS
local function newNPC(kind, parent)
	kind = ALIAS[kind] or kind
	local source = characters:FindFirstChild(kind) or characters.Whitlock
	local model = source:Clone()
	local hum = model:FindFirstChildOfClass("Humanoid")
	local root = model.HumanoidRootPart
	root.Anchored = true
	root.PivotOffset = CFrame.identity
	hum.EvaluateStateMachine = false
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	for _, d in model:GetDescendants() do
		if d:IsA("BasePart") then
			d.CollisionGroup = "GrandmaNPC"
			d.CanCollide = false
			if d ~= root then d.Anchored = false d.Massless = true end
		end
	end
	local S = Config.Size
	local height = kind == "Grandma" and S.grandma or kind == "TrueForm" and S.trueForm or S.villager * (source:GetAttribute("HeightScale") or 1) * rng:NextNumber(0.98, 1.02)
	local now = hum.HipHeight + root.Size.Y / 2 + (model.Head.Position.Y - root.Position.Y) + model.Head.Size.Y / 2
	model:ScaleTo(model:GetScale() * height / now)
	local foot = hum.HipHeight + root.Size.Y / 2
	-- the solid bit: taller than the person, so nobody can stand on their head.
	-- Not Grandma! She moves about like a train, and anything solid on rails THROWS people. Your own screen keeps you
	-- from walking through her instead (GrandmaMovement), gently.
	local her = kind == "Grandma" or kind == "TrueForm"
	local wide = her and 3 or 2.4
	local solid = Instance.new("Part")
	solid.Name, solid.Shape, solid.Transparency = "Solid", Enum.PartType.Cylinder, 1
	solid.Size = Vector3.new(height + 1.5, wide, wide)
	solid.Massless, solid.CanTouch, solid.CastShadow = true, false, false
	solid.CollisionGroup = "GrandmaNPC"
	solid.CanCollide = not her
	local weld = Instance.new("Weld")
	weld.Part0, weld.Part1 = root, solid
	local UP = CFrame.Angles(0, 0, math.pi / 2)
	weld.C0 = CFrame.new(0, (height + 1.5) / 2 - foot, 0) * UP
	solid.CFrame = root.CFrame * weld.C0
	weld.Parent, solid.Parent = solid, model
	model:SetAttribute("Kind", kind)
	model:SetAttribute("Breathe", rng:NextNumber(0, 6))
	model.Parent = parent

	local npc = { model = model, hum = hum, root = root, tracks = {}, foot = foot, kind = kind, height = height, gait = 0 }
	local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)
	local function track(name, looped, priority)
		if not npc.tracks[name] then
			local id = Config.anim(name)
			if not id then return nil end
			local a = Instance.new("Animation")
			a.AnimationId = id
			local ok, t = pcall(animator.LoadAnimation, animator, a)
			if not ok then return nil end
			t.Looped, t.Priority = looped, priority
			npc.tracks[name] = t
		end
		return npc.tracks[name]
	end
	local function stopAll(fade)
		for _, t in npc.tracks do t:Stop(fade or 0.35) end
		npc.now = nil
	end
	-- hold one pose or loop
	function npc.play(name, speed)
		if npc.now == name then return end
		stopAll()
		npc.now = name
		local t = track(name, true, Enum.AnimationPriority.Idle)
		if t then t:Play(0.35, 1, speed or 1) end
	end
	function npc.stop(name)
		local t = npc.tracks[name]
		if t then t:Stop(0.35) end
		if npc.now == name then npc.now = nil end
	end
	-- idle, walk and run all play at once and melt into each other as the speed changes, so nothing snaps
	local lastMove = 0
	function npc.move(speed)
		if npc.seat then npc.sit(nil) end
		local set = kind == "TrueForm" and { "thingIdle", "thingWalk", "thingRun" }
			or kind == "Grandma" and { "granIdle", "granWalk", "granRun" }
			or { "standIdle", "walkOld", "walkOld" }
		local walkFull, runFull = kind == "TrueForm" and 10 or 7, kind == "TrueForm" and 18 or 16
		local now = os.clock()
		local dt = math.clamp(now - lastMove, 0.02, 0.25)
		lastMove = now
		npc.gait += (speed - npc.gait) * (1 - math.exp(-dt * 6))
		if speed == 0 and npc.gait < 0.1 then npc.gait = 0 end
		local s = npc.gait
		local moving = math.clamp(s / 3, 0, 1)
		local run = math.clamp((s - walkFull) / (runFull - walkFull), 0, 1)
		local weights = { 1 - moving, moving * (1 - run), moving * run }
		if npc.now ~= "gait" then
			stopAll()
			npc.now = "gait"
			for i, n in set do
				local t = track(n, true, Enum.AnimationPriority.Movement)
				if t and not t.IsPlaying then t:Play(0.35, math.max(weights[i], 0.001), 1) end
			end
		end
		for i, n in set do
			local t = npc.tracks[n]
			if not t or (i == 3 and set[3] == set[2]) then continue end
			local w = (i == 2 and set[3] == set[2]) and moving or weights[i]
			t:AdjustWeight(math.max(w, 0.001), 0.15)
			if i == 2 then t:AdjustSpeed(math.clamp(s / walkFull, 0.5, 1.8)) elseif i == 3 then t:AdjustSpeed(math.clamp(s / runFull, 0.8, 1.6)) end
		end
		model:SetAttribute("Speed", math.floor(s * 2 + 0.5) / 2)
	end
	-- one-off action on top of whatever the legs are doing
	function npc.once(name, speed, from, length)
		local t = track(name, false, Enum.AnimationPriority.Action)
		if not t then return end
		t.Priority, t.Looped = Enum.AnimationPriority.Action, false
		t:Play(0.18, 1, speed or 1)
		if from then task.defer(function() t.TimePosition = from end) end
		task.delay(length or (string.find(name, "Idle") and 1.5 or 2.5), function() t:Stop(0.3) end)
	end
	local function stand()
		if not npc.seat then return end
		npc.seat:SetAttribute("Taken", nil)
		npc.seat = nil
		model:SetAttribute("SitStyle", nil)
		stopAll()
		weld.C0 = CFrame.new(0, (height + 1.5) / 2 - foot, 0) * UP
	end
	function npc.put(feet, lookAt)
		stand()
		local pos = feet + Vector3.new(0, npc.foot, 0)
		local flat = lookAt and Vector3.new(lookAt.X, pos.Y, lookAt.Z)
		model:SetAttribute("At", nil)
		root.CFrame = (flat and (flat - pos).Magnitude > 0.1) and CFrame.lookAt(pos, flat) or CFrame.new(pos)
	end
	-- sit on a Sit seat, facing its way. npc.sit(nil) gets up
	function npc.sit(seat)
		stand()
		if not seat then return end
		npc.seat = seat
		seat:SetAttribute("Taken", true)
		local top = seat.Position.Y + seat.Size.Y / 2
		local hips = Vector3.new(seat.Position.X, top + root.Size.Y / 2 + 0.05, seat.Position.Z)
		model:SetAttribute("At", nil)
		root.CFrame = CFrame.lookAlong(hips, Vector3.new(seat.CFrame.LookVector.X, 0, seat.CFrame.LookVector.Z).Unit)
		weld.C0 = CFrame.new(0, 0.3, 0) * UP
		model:SetAttribute("Speed", 0)
		model:SetAttribute("SitStyle", npc.act or SIT_STYLES[rng:NextInteger(1, #SIT_STYLES)])
		npc.play("sitIdle", rng:NextNumber(0.8, 1.1))
		if not npc.act then
			task.spawn(function() -- every so often they do something else
				while npc.seat == seat and model.Parent and not npc.act do
					task.wait(rng:NextNumber(6, 16))
					if npc.seat == seat and not npc.act then model:SetAttribute("SitStyle", SIT_STYLES[rng:NextInteger(1, #SIT_STYLES)]) end
				end
			end)
		end
	end
	function npc.neck(up, tilt) -- each player's game bends the neck smoothly
		model:SetAttribute("NeckUp", up)
		model:SetAttribute("NeckTilt", tilt)
	end
	function npc.solid(on) solid.CanCollide = on and not her end
	return npc
end

local function newGrandma(parent, look, true_)
	local g = newNPC(true_ and "TrueForm" or "Grandma", parent)
	g.model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent -- (every bit of her, always on everybody's computer: a film copies her, and a copy made too soon has no glasses)
	for _, p in g.model:GetChildren() do
		if p.Name == "Glasses" then p.Color = COLOURS[look.glasses]
		elseif p.Name == "Brooch" then p.Color = COLOURS[look.brooch] end
	end
	-- (THE THING) no glasses, no eyes: they go white. She doesn't need them any more
	function g.blind()
		for _, p in g.model:GetChildren() do
			if p.Name == "Glasses" or p.Name == "Lens" or p.Name == "GlassesRivet" then p:Destroy()
			elseif p.Name == "ThingIris" then p.Color = Color3.fromRGB(196, 202, 196)
			elseif p.Name == "ThingPupil" then p.Color, p.Material = Color3.fromRGB(226, 232, 226), Enum.Material.Neon end
		end
		g.model:SetAttribute("Blind", true)
		g.model:SetAttribute("Crawl", true) -- (and down she goes, on all eights: Client.GrandmaThing)
	end
	g.isTrue = true_
	g.busyUntil = 0
	g.model:SetAttribute("HeadTrack", true)
	if true_ then
		g.model:SetAttribute("Hunter", true)
		g.neck(0.35, -14)
	end
	g.tap = sound3D(g.root, Config.Sounds.tap, 1.6, 75)
	g.roar = sound3D(g.root, Config.Sounds.roar, 1.2, 130)
	g.gasp = sound3D(g.root, Config.Sounds.hiss, 0.7, 60)
	g.move(0)
	return g
end
Kit.newNPC, Kit.newGrandma = newNPC, newGrandma

-- players are all the same base kid (StarterPlayer.StarterCharacter, made by Tools.GrandmaKidBuild): 3.8 studs tall, eyes at Grandma's stomach.
-- Skins and everything else they wear are drawn on each screen by GrandmaWear
end
