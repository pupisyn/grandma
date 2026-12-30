-- LITTLE STAGES: puts a kid, a hat, a ghost or a suitcase inside a ViewportFrame. The shop, the reel and the bus menu all use it.
-- s = Show.stage(viewportFrame);  s.item(item, want)  or  s.person(want, wear)  or  s.case(id);  s.step(dt) every frame to keep it moving
local RS = game:GetService("ReplicatedStorage")
local Look = require(RS:WaitForChild("GrandmaLook"))
local W = require(RS:WaitForChild("GrandmaWearables"))
local T = require(RS:WaitForChild("GrandmaTrails"))
local I = require(RS:WaitForChild("GrandmaItemModels"))
local C = require(RS:WaitForChild("GrandmaCosmetics"))
local Emotes = require(RS:WaitForChild("GrandmaEmotes"))
local RunService = game:GetService("RunService")
local V, A, rad, sin, cos = Vector3.new, CFrame.Angles, math.rad, math.sin, math.cos
local Show = {}
local STAND = CFrame.new(0, 1.9, 0) -- where a kid's middle is when it's standing on the floor
local ANIMS = { idle = 507766388, run = 913376220, wave = 507770239, cheer = 507770677, dance = 507771019 }
local function make(class, props, parent) local o = Instance.new(class) for k, v in props do o[k] = v end o.Parent = parent return o end
Show.LIGHT = { Ambient = Color3.fromRGB(150, 142, 156), LightColor = Color3.fromRGB(255, 240, 222), LightDirection = V(0.45, -0.75, 0.8) }

function Show.view(props, parent)
	local v = make("ViewportFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Ambient = Show.LIGHT.Ambient, LightColor = Show.LIGHT.LightColor, LightDirection = Show.LIGHT.LightDirection }, nil)
	for k, x in props do v[k] = x end
	v.Parent = parent
	return v
end
-- a little picture of anything you can carry
function Show.itemIcon(kind, props, parent)
	local v = Show.view(props, parent)
	local m = I.build(kind)
	m.Parent = v
	local cf, size = m:GetBoundingBox()
	local eye = make("Camera", { FieldOfView = 28 }, v)
	eye.CFrame = CFrame.lookAt(cf.Position + V(0.75, 0.6, -1).Unit * (size.Magnitude / 2 / math.tan(rad(14)) * 0.98), cf.Position)
	v.CurrentCamera = eye
	return v
end
-- everything a player has on (or what they'd have on with one thing changed)
function Show.wearing(player, item)
	local want, wear = Look.of(player), { head = player:GetAttribute("Head"), back = player:GetAttribute("Back"), pet = player:GetAttribute("Pet") }
	if item then
		if item.slot == "skin" then want.skin = item.id if item.full then wear.head, want.cover = nil, nil end
		elseif item.slot == "head" then
			local skin = C.item(want.skin)
			if skin and skin.full then want.skin = "skin_pyjamas" end -- a hat can't go on a grandfather clock
			wear.head, want.cover = item.id, item.cover
		elseif item.slot ~= "torch" then wear[item.slot] = item.id end
	end
	return want, wear
end

function Show.stage(view)
	local s = { view = view, rigs = {}, t = os.clock() % 100, yaw = 0, focus = V(0, 2, 0), far = 9, high = 0.6 }
	s.world = make("WorldModel", {}, view)
	s.world.DescendantAdded:Connect(function(d) if d:IsA("BasePart") and d.Reflectance > 0.05 then d.Reflectance = 0.05 end end) -- (there's no sky in here, so shiny things come out white)
	s.eye = make("Camera", { FieldOfView = 30 }, view)
	view.CurrentCamera = s.eye
	function s.clear()
		if s.link then s.link:Disconnect() s.link = nil end
		if s.doing then s.doing.stop() s.doing = nil end
		s.world:ClearAllChildren()
		s.rigs, s.kid, s.look, s.trail, s.body, s.lid, s.track, s.stand = {}, nil, nil, nil, nil, nil, nil, nil
	end
	function s.play(name, loop)
		if not s.kid then return end
		if s.track then s.track:Stop(0.2) end
		local a = make("Animation", { AnimationId = "rbxassetid://" .. ANIMS[name] }, nil)
		local ok, track = pcall(function() return s.kid.Humanoid.Animator:LoadAnimation(a) end)
		if ok then s.track = track track.Looped = loop ~= false track:Play(0.2) end
	end
	-- point the camera: at what, how far off, how high up, which way round (0 = the front)
	function s.aim(focus, far, high, yaw)
		s.focus, s.far, s.high, s.yaw = focus, far, high or 0, yaw or 0
		s.eye.CFrame = CFrame.lookAt(focus + A(0, rad(s.yaw), 0) * V(0, s.high, -far), focus)
	end
	-- fit it all in
	function s.fit(cf, size, high, yaw, room)
		local r = size.Magnitude / 2 * (room or 1)
		local d = r / math.tan(rad(s.eye.FieldOfView / 2))
		s.aim(cf.Position, d * 0.95, d * (high or 0.25), yaw)
	end
	local function anchors() local k = s.kid return { Head = k.Head.CFrame, Torso = k.UpperTorso.CFrame, Floor = 0, kT = 0.78 } end
	function s.pose(dt)
		local ctx = { speed = s.speed or 0, dt = dt, world = s.world }
		if s.look and s.look.busy then s.look.step(s.t, ctx) end
		for _, r in s.rigs do
			local at = s.kid and anchors() or { Head = CFrame.new(0, 3.04, 0), Torso = CFrame.new(0, 2.1, 0), Floor = 0, kT = 0.78 }
			W.pose(r, at, s.kid and s.kid.Head.Size.Y / 1.2 or 1.03, s.t, ctx)
		end
	end
	function s.person(want, wear, still)
		s.clear()
		s.kid, s.look = Look.kid(want)
		s.kid:PivotTo(STAND)
		s.kid.Parent = s.world
		for _, slot in { "head", "back", "pet" } do
			local id = wear and wear[slot]
			if id and W.has(id) then local r = W.build(id) r.model.Parent = s.world table.insert(s.rigs, r) end
		end
		s.speed = 0
		if wear and wear.trail and T.has(wear.trail) and not still then s.trail, s.speed, s.round = T.make(wear.trail, s.world), 6, 0 end
		if not still then s.play(s.trail and "run" or "idle") end
		s.pose(0.05)
		s.aim(V(0, 2.05, 0), 9.4, 0.9, 0)
	end
	-- do an emote, over and over (only while there's anybody looking)
	function s.emote(id)
		if not s.kid then return end
		if s.link then s.link:Disconnect() s.link = nil end
		if s.doing then s.doing.stop() end
		if s.track then s.track:Stop(0) s.track = nil end
		local t = 0
		s.doing = Emotes.start(s.kid, id, s.world, {})
		if not s.doing then return end
		s.link = RunService.PreSimulation:Connect(function(dt)
			if not view:IsDescendantOf(game) then s.link:Disconnect() s.link = nil return end
			local p = view
			while p and p:IsA("GuiObject") do if not p.Visible then return end p = p.Parent end
			t += math.min(dt, 0.1)
			if s.doing.secs and t > s.doing.secs + 0.9 then
				t = 0
				s.doing.stop()
				s.doing = Emotes.start(s.kid, id, s.world, {})
				if not s.doing then return end
			end
			s.doing.step(t, dt)
		end)
	end
	-- one thing on its own, set out so you can see it best. want = whose face and hair to use
	function s.item(item, want, still)
		local plain = { skin = "skin_pyjamas", tone = want and want.tone, hair = want and want.hair, hairColour = want and want.hairColour, cover = item.cover }
		if item.slot == "skin" then
			plain.skin, plain.cover = item.id, nil
			s.person(plain, nil, still)
			s.aim(V(0, 2.3, 0), 10, 0.8, 14)
		elseif item.slot == "head" then
			s.person(plain, { head = item.id }, still)
			s.aim(V(0, 3.5, 0), 6.4, 0.7, 16)
		elseif item.slot == "back" then
			s.person(plain, { back = item.id }, still)
			s.aim(V(0, 2.5, 0.2), 8.4, 1.6, 146)
		elseif item.slot == "pet" then
			s.clear()
			local r = W.build(item.id)
			r.model.Parent = s.world
			s.rigs = { r }
			for _ = 1, 8 do s.pose(0.05) end
			local cf, size = r.model:GetBoundingBox()
			s.fit(CFrame.new(cf.Position), V(size.X, size.Y, math.min(size.Z, 2.4)), 0.22, 24, item.id == "hat_yarnball" and 0.7 or 0.92)
		elseif item.slot == "emote" then
			s.person(plain, nil, true)
			s.emote(item.id)
			local far = ({ emote_ride = 17, emote_fireworks = 14, emote_torment = 14.5, emote_thing = 12.5, emote_hands = 12 })[item.id] or 11.4
			s.aim(V(0, item.id == "emote_ride" and 1.4 or 2.1, 0), far, 1.8, 22)
		elseif item.slot == "trail" then
			s.clear()
			local echo = item.id == "trail_echo"
			if echo or not still then s.kid, s.look = Look.kid(plain) s.kid:PivotTo(STAND) s.kid.Parent = s.world end
			s.trail, s.speed, s.round = T.make(item.id, s.world), 6, 0
			if not still then s.play("run") for _ = 1, 40 do s.walk(0.05) end s.aim(V(0, 0.9, 0), 13.5, 7.6, 0)
			else
				for i = 0, 44 do -- a few steps in a line, frozen
					local at = CFrame.new(2.6 - i * 0.118, 0, 0) * A(0, rad(90), 0)
					if s.kid then s.kid:PivotTo(at * STAND) end
					s.trail.step(0.045, i * 0.045, { foot = at, speed = 6, limbs = echo and T.limbs(s.kid) or nil })
				end
				if echo then s.aim(V(-0.6, 1.9, 0), 9.6, 2, -24) else s.aim(V(-0.1, 0.35, 0), 6.4, 3.4, -18) end
			end
		else
			s.clear()
			local c = Color3.fromRGB(table.unpack(item.colour))
			local m = I.build("torch")
			I.tint(m, c)
			s.stand = m
			m.Parent = s.world
			for i = 1, 5 do -- the beam
				local d = 0.5 + i * 0.26
				local p = make("Part", { Name = "Beam", Anchored = true, Shape = Enum.PartType.Cylinder, Size = V(0.34, d, d), CFrame = CFrame.new(0, 0, -0.62 - i * 0.33) * A(0, rad(90), 0), Color = c, Material = Enum.Material.Neon, Transparency = 0.62 + i * 0.07 }, m)
			end
			s.torch = item
			s.aim(V(0, 0, -0.55), 6.3, 1.7, 62)
		end
	end
	function s.case(id)
		s.clear()
		local m = RS:WaitForChild("GrandmaCases"):FindFirstChild(id):Clone()
		m.Parent = s.world
		s.box, s.body, s.lid, s.hinge = m, m.Body, m.Lid, m.Lid:GetPivot()
		s.spins, s.tall = m:GetAttribute("Open") == "spin", m:GetAttribute("Tall")
		s.open, s.turn = 0, 0
		s.glow = m.Body:FindFirstChild("Glow") or m.Lid:FindFirstChild("Glow")
		s.aim(V(0, math.min(1.5, s.tall * 0.48), 0), 6.6 + s.tall * 0.9, 1.9, 22)
	end
	-- at = where the whole case is (for shaking and jumping). open = 0 shut, 1 wide open
	function s.setCase(at, open)
		if not s.box then return end
		s.open = open or s.open
		s.body:PivotTo(at)
		if s.spins then s.lid:PivotTo(at * s.hinge * A(s.turn, 0, 0)) else s.lid:PivotTo(at * s.hinge * A(rad(-112) * s.open * -1, 0, 0)) end
	end
	function s.walk(dt) -- round and round in a circle, so you can see what it leaves behind
		s.round += dt * s.speed / 2.9
		local a = s.round
		local at, dir = V(cos(a) * 2.9, 0, sin(a) * 2.9), V(-sin(a), 0, cos(a))
		if s.kid then s.kid:PivotTo(CFrame.lookAlong(at, dir) * STAND) end
		s.trail.step(dt, s.t, { foot = CFrame.lookAlong(at, dir), speed = s.speed, limbs = s.trail.id == "trail_echo" and s.kid and T.limbs(s.kid) or nil })
	end
	function s.step(dt)
		s.t += dt
		if s.trail then s.walk(math.min(dt, 0.1)) end
		if s.kid or #s.rigs > 0 then s.pose(dt) end
		if s.stand and s.torch then
			local e, c = s.torch.effect, Color3.fromRGB(table.unpack(s.torch.colour))
			if e == "party" then c = Color3.fromHSV(s.t * 0.12 % 1, 0.6, 1) elseif e == "wish" then c = c:Lerp(Color3.fromRGB(226, 236, 255), 0.5 + 0.5 * sin(s.t * 1.3)) end
			if e == "party" or e == "wish" then I.tint(s.stand, c) for _, p in s.stand:GetChildren() do if p.Name == "Beam" then p.Color = c end end end
		end
	end
	-- turn the camera round what it's looking at
	function s.orbit(yaw) s.yaw = yaw s.eye.CFrame = CFrame.lookAt(s.focus + A(0, rad(yaw), 0) * V(0, s.high, -s.far), s.focus) end
	return s
end

---------------------------------------------------------------- THUMBNAILS: still pictures, only made while you can see them (one a frame), thrown away again when there are too many
local thumbs, made = {}, 0
local MOST = 46
-- view = an empty ViewportFrame, fill = f(stage), seen = f() -> is it on the screen?
function Show.thumb(view, fill, seen)
	local t = { view = view, fill = fill, seen = seen, last = 0 }
	table.insert(thumbs, t)
	function t.redo() if t.stage then t.stage.clear() t.stage = nil view:ClearAllChildren() made -= 1 end end
	function t.stop() t.redo() local i = table.find(thumbs, t) if i then table.remove(thumbs, i) end end
	return t
end
task.spawn(function()
	if not game:GetService("RunService"):IsClient() then return end
	while true do
		local now, built = os.clock(), 0
		for i = #thumbs, 1, -1 do
			local t = thumbs[i]
			if not t.view:IsDescendantOf(game) then t.stop() continue end
			if t.seen() then
				t.last = now
				if not t.stage and built < 2 then
					built += 1
					t.stage = Show.stage(t.view)
					local ok, err = pcall(t.fill, t.stage)
					if not ok then warn("Grandma picture", err) end
					made += 1
				end
			elseif t.stage and made > MOST and now - t.last > 1.5 then t.redo() end
		end
		task.wait(built > 0 and 0 or 0.08)
	end
end)
return Show
