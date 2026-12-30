-- WHAT HAPPENS IN THE FILMS. One function each. Client.GrandmaCinema runs them, on everybody's screen at once, and gives them f:
--   f.at(t)     carry on when the film gets to t seconds        f.P(x, y, z)  a place, in building numbers
--   f.shot(function(t) return camera, zoom end)                 f.dolly(secs, from, looking, to, looking, zoom, zoom)
--   f.say(who, words, secs, mood, model)   f.word("NO.")        f.sound(name, volume, speed)  f.loop(...)  f.lamp(...)
--   f.actor(model)  f.kid(player)   somebody to act in it: put, go, play, face, pose          f.hide(model)  not on just now
-- Everybody and everything in here is on your own screen only. The server puts the real ones where they belong afterwards.
-- (The films for the endings are in GrandmaFilmsEnd.)
local RS = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Film = require(RS:WaitForChild("GrandmaFilm"))
local V, A, rad, sin, cos, noise = Vector3.new, CFrame.Angles, math.rad, math.sin, math.cos, math.noise
local smooth = Film.smooth
local O = Place.ORIGIN
local map = workspace:WaitForChild("GrandmaGame")
local Films = {}
local function make(class, props, parent) local o = Instance.new(class) for k, v in props do o[k] = v end o.Parent = parent return o end
local function bubble(a, words) local head = a.model:FindFirstChild("Head") if head then pcall(TextChatService.DisplayBubble, TextChatService, head, words) end end
local function look(ax, ay, az, bx, by, bz) return CFrame.lookAt(O + V(ax, ay, az), O + V(bx, by, bz)) end
local SIDES = { Left = 1, Right = -1 }

---------------------------------------------------------------- THE GATES (the shut ones are swapped for a pair that swing) AND THE ROAD
local function gates(f)
	local gate = map.Yard:FindFirstChild("GateShut", true)
	local g = { swing = function() end }
	if not gate then return g end
	local leaves, z = {}, gate:GetPivot().Position.Z
	for _, side in { -1, 1 } do
		local m = make("Model", { Name = "GateLeaf" }, nil)
		for _, p in gate:GetChildren() do
			if p:IsA("BasePart") and p.Name ~= "Hit" then
				local x = p.Position.X - O.X
				if p.Size.X > 12 then local c = p:Clone() c.Size = V(p.Size.X / 2, p.Size.Y, p.Size.Z) c.CFrame = p.CFrame * CFrame.new(side * p.Size.X / 4, 0, 0) c.Parent = m
				elseif x * side > 0.05 then p:Clone().Parent = m end
			end
		end
		m.WorldPivot = CFrame.new(O.X + side * 7.9, O.Y, z)
		m.Parent = f.folder
		leaves[side] = { m = m, home = m:GetPivot() }
	end
	Film.show(gate, false)
	f.tidy(function() Film.show(gate, true) end)
	function g.swing(open) for side, l in leaves do l.m:PivotTo(l.home * A(0, rad(side * 96) * open, 0)) end end
	local woods = map.Yard:FindFirstChild("Woods", true) -- (one tree grows a bit close to the road)
	for _, t in woods and woods:GetChildren() or {} do
		local p = t:IsA("Model") and t:GetPivot().Position - O
		if p and math.abs(p.X) < 13 and p.Z < -118 and p.Z > -200 then Film.show(t, false) f.tidy(function() Film.show(t, true) end) end
	end
	return g
end

---------------------------------------------------------------- THE LAST COACH
-- a = { coach, clive, whitlock, gran, runners = { the ones you see running for it } }   (they're all really in their seats already)
local SHOUTS = { "Mind my hip!", "Shift UP!", "Is that MY coat?", "I'm not sitting by Reg!", "RUN, Gladys!", "My TEETH! Leave them!", "Don't look back!", "Every Friday! EVERY Friday!", "Budge up!", "Where's my handbag?!", "Not the back seat!" }
function Films.coach(f, a)
	local P, coach = f.P, a.coach
	f.loop("windowRain", 0.3)
	local engine = f.loop("engine", 0.3, 0.92)
	local gate = gates(f)
	gate.swing(1)
	local clive, whitlock = f.actor(a.clive), f.actor(a.whitlock)
	if whitlock then whitlock.put(P(-60, 0, -80), P(0, 0, -80)) end
	if clive then clive.put(P(2.6, 2.2, -92.4), P(-10, 0, -92.9)) end
	local riders = {}
	for _, m in map.MatchStuff:GetChildren() do if m:GetAttribute("OnCoach") and m:FindFirstChild("HumanoidRootPart") then table.insert(riders, m) end end
	-- it's a squeeze in there: an elbow that would come out through the side isn't drawn
	local tucked = 0
	table.insert(f.every, function(t)
		if t - tucked < 0.12 then return end
		tucked = t
		local at = coach:GetPivot()
		for _, m in riders do
			if f.hidden[m] then continue end
			for _, p in m:GetDescendants() do
				if p:IsA("BasePart") and (p.Name:find("Arm") or p.Name:find("Hand") or p.Name == "Held") then
					local q, s = at:ToObjectSpace(p.CFrame), p.Size / 2
					local half = math.abs(q.RightVector.X) * s.X + math.abs(q.UpVector.X) * s.Y + math.abs(q.LookVector.X) * s.Z
					local long = math.abs(q.RightVector.Z) * s.X + math.abs(q.UpVector.Z) * s.Y + math.abs(q.LookVector.Z) * s.Z
					p.LocalTransparencyModifier = (math.abs(q.X) + half > 4.36 or q.Z + long > 16.6) and 1 or 0
				end
			end
		end
	end)

	-- 1. the doors burst open, and out they all come
	for i, who in a.runners or {} do
		local r = f.actor(who)
		if not r then continue end
		local side, speed, starts = (i % 3 - 1) * 1.1, 11.5 + (i * 7 % 5) * 0.75, 0.35 + i * 0.4
		r.put(P(side, 0.15, -38 + (i % 2)), P(side, 0, -60))
		r.pose(function(t) -- arms over their heads: it's chucking it down
			if t < starts then return end
			if i % 3 == 0 then r.bend("LeftShoulder", A(2.5, 0, 0.35)) r.bend("LeftElbow", A(0.8, 0, 0))
			elseif i % 3 == 1 then r.bend("RightShoulder", A(1.1 + sin(t * 9 + i) * 0.4, 0, 0)) end
			r.bend("Waist", A(-0.24, sin(t * 8 + i) * 0.12, 0))
		end)
		r.go({ P(side, 0.15, -48), P(-2.6 + side, 0.1, -55), P(-6.5 + side * 0.5, 0, -62), P(-6.3 + side * 0.4, 0, -88), P(-5.4, 0, -92.4), P(-3.6, 1.2, -92.9), P(-1.4, 2.3, -92.9) }, speed, starts)
		r.arrive = function() r.gone() f.hide(who, false) end
		if i % 2 == 1 then task.delay(starts + 1.2 + (i % 4) * 0.3, function() if not r.dead then bubble(r, SHOUTS[(i * 5) % #SHOUTS + 1]) end end) end
	end
	f.black(false, 0.7)
	f.sound("horn", 0.4, 0.9)
	f.dolly(5.4, V(-14.5, 2.3, -101), V(-3.6, 4.6, -62), V(-12, 2.7, -97.5), V(-3.4, 4.2, -58), 50, 44)
	f.at(0.8) f.sound("door", 0.7, 1.1)
	f.at(1.2) f.say("Maureen", "RUN! Run, before she starts another game!", 3.4, "shout")
	f.at(4.6) f.flash(1) f.at(5.2) f.sound("thunder", 0.5)
	-- 2. all trying to get through one little door
	f.at(5.4)
	f.dolly(4.4, V(-14.2, 4.5, -98.6), V(-4.6, 4, -91.4), V(-11.6, 4.1, -97.4), V(-4.4, 4.3, -92), 48, 44)
	f.at(5.8) f.say("Brenda", "Room for one more! That's ME! I'm the one more!", 3.8, "shout")

	-- 3. and then you
	local kids = {}
	local STAND = { V(-8.9, 0, -91.4), V(-8.7, 0, -94.4), V(-11.4, 0, -90.4), V(-11.2, 0, -93.8) }
	for i, player in f.list do
		if i > 4 then break end
		local k = f.kid(player)
		if not k then continue end
		kids[i] = k
		k.put(P((i % 2) * 2 - 1, 0.15, -34 - i), P(0, 0, -60))
		k.go({ P((i % 2) * 1.6 - 0.8, 0.15, -48), P(-3 + (i % 2), 0.1, -55), P(-6.8 - (i % 2), 0, -62), P(-7.6 - (i % 2) * 1.4, 0, -84), P(STAND[i].X, 0, STAND[i].Z) }, 14.6 - i * 0.35, 10 + i * 0.32)
		k.arrive = function() k.face(P(-5, 0, -93.4)) end
	end
	f.at(9.8)
	f.dolly(2.9, V(-6.6, 1.5, -64), V(-0.4, 2.9, -46), V(-7.4, 1.8, -66.5), V(-1.6, 2.3, -52), 50, 50)
	f.at(10.4) f.say("You", "WAIT! WAIT FOR US!", 2.6, "shout")
	f.at(12.7)
	f.shot(function(t) -- alongside, and all the windows go by
		local z = kids[1] and kids[1].at_.Z - O.Z or -63 - t * 9
		return look(-17, 3, z - 3.4, -5, 3.9, z - 1.2), 50
	end)
	-- 4. Clive
	if clive then clive.go({ P(-1.2, 2.2, -92.9), P(-3.4, 1.2, -92.9), P(-5.5, 0, -94.6) }, 6, 14.2) clive.arrive = function() clive.face(P(-9, 0, -92.6)) end end
	local driver = clive and clive.model
	f.at(15.4)
	f.shot(function(t) return look(-14.8 + t * 0.18, 5.2, -87.2 - t * 0.12, -5.6, 5, -94.6), 47 end)
	f.at(15.6) f.say("Clive", "Whoa, whoa, WHOA! Hold your horses, you lot! Where are you off to?", 4.4, "shout", driver)
	f.at(20.1)
	f.shot(function(t) local k = smooth(t / 9) return look(-10.1 + k * 0.8, 5.3, -90.4 - k * 0.7, -5.5, 5.5, -94.7), 38 end)
	f.at(20.2) f.say("Clive", "FULL UP! Every seat's taken. There's not even room on the roof!", 4.6, "happy", driver)
	-- 5. your faces
	for i, k in kids do
		k.pose(function(t) -- hands together. PLEASE
			local s = sin(t * 7 + i)
			k.bend("RightShoulder", A(1.25, 0, -0.1)) k.bend("LeftShoulder", A(1.25, 0, 0.1))
			k.bend("RightElbow", A(1.35 + s * 0.12, 0, 0)) k.bend("LeftElbow", A(1.35 + s * 0.12, 0, 0))
			k.bend("Neck", A(0.3, 0, sin(t * 1.3 + i) * 0.1))
		end)
	end
	f.at(25)
	if clive then Film.show(clive.model, false) end -- (his elbow's in the way)
	local mid, many = V(0, 0, 0), 0
	for _, k in kids do mid += k.at_ many += 1 end
	mid = many > 0 and mid / many + V(0, 2.7, 0) or P(-10.4, 2.6, -92.4)
	f.shot(function(t) return CFrame.lookAt(P(-4.4 - many * 0.1, 3.5, -93) + V(-0.12 * t, 0, 0), mid), 44 + many * 3 - t end)
	f.at(25.2) f.say("You", "Please? PLEASE? We're only small!", 2.5)
	f.at(27.8) f.say("Clive", "I could ask them to budge up, I suppose...", 3, "whisper", driver)
	f.at(29)
	if clive then Film.show(clive.model, true) end
	f.shot(function() return look(-12.2, 5.6, -87.4, -5.4, 5.6, -93.4), 40 end)
	-- 6. and every one of them turns round
	f.at(31)
	for _, m in riders do if not m:GetAttribute("Standing") then m:SetAttribute("SitStyle", "still") end m:SetAttribute("LookAt", nil) m:SetAttribute("FullTurn", true) end
	table.insert(f.every, function() local eye = workspace.CurrentCamera.CFrame.Position for _, m in riders do m:SetAttribute("LookAtPos", eye) end end)
	local lamps = {}
	for _, d in coach:GetDescendants() do if d:IsA("PointLight") and d.Parent.Name == "Glow" then lamps[d] = { d.Brightness, d.Color } end end
	f.tidy(function() for l, b in lamps do l.Brightness, l.Color = b[1], b[2] end end)
	f.sound("stab", 0.5, 0.7)
	engine.PlaybackSpeed = 0.7
	f.shot(function(t) local z = -66 - smooth(t / 5.4) * 17 return look(-10.6 + smooth(t / 5) * 1.4, 6.6, z, -2.4, 6.5, z - 2.2), 50 end)
	f.at(31.8)
	for l in lamps do l.Color = Color3.fromRGB(176, 200, 255) l.Brightness *= 0.7 end -- the warmth goes out of it
	f.at(33.6)
	f.word("NO.", 1.7)
	f.say("Everybody on the coach", "NO.", 1.8)
	f.shake(0.8, 0.8)
	f.sound("stinger", 0.9, 0.85)
	local blind = coach:FindFirstChild("Blind") -- and it says so on the front
	for _, d in blind and blind:GetDescendants() or {} do if d:IsA("TextLabel") then d.Text = "FULL" end end
	-- 7. sorry, kids
	f.at(36.2)
	for _, k in kids do
		k.pose(function(t) k.bend("Neck", A(-0.35, sin(t * 0.7) * 0.12, 0)) k.bend("Waist", A(-0.12, 0, 0)) end)
	end
	f.shot(function(t) local k = smooth(t / 7) return look(-10.4 + k, 5.2, -91.8 - k * 0.4, -5.5, 5.5, -94.7), 38 - k * 4 end)
	f.at(36.4) f.say("Clive", "Well. You heard. Sorry, kids. I just drive it.", 3.3, "scared", driver)
	f.at(39.8) f.say("Clive", "There's always room at Mabel's. Night night.", 3.4, "wrong", driver)

	-- 8. off it goes. Past you, through the gates and away
	f.at(43.2)
	f.sound("hiss", 0.6, 1.1, 1.6)
	if clive then clive.gone() end
	if a.clive then f.hide(a.clive, false) end -- (he's really in his seat)
	local drive = f.t() + 0.7
	local home, seats, wheels = coach:GetPivot(), {}, {}
	local function seat(m) local root = m and m:FindFirstChild("HumanoidRootPart") if root then m:SetAttribute("At", nil) table.insert(seats, { root = root, home = root.CFrame }) end end
	for _, m in riders do seat(m) end
	seat(a.clive)
	for _, p in coach:GetDescendants() do
		if p:IsA("BasePart") and p.Size.Magnitude < 5 then
			local q = home:ToObjectSpace(p.CFrame)
			for _, z in { -10.4, 10 } do if math.abs(q.X) > 3.2 and Vector2.new(q.Y - 1.55, q.Z - z).Magnitude < 1.2 then table.insert(wheels, { p, CFrame.new(0, 1.55, z), CFrame.new(0, 1.55, z):ToObjectSpace(q) }) end end
		end
	end
	local gone = 0
	table.insert(f.every, function(now)
		local t = math.max(0, now - drive)
		if t > 13 then return end
		gone = 0.5 * 5.4 * t * t
		local bump = V(sin(t * 9) * 0.02, math.abs(sin(t * 13)) * 0.05 * math.min(1, t), -gone)
		coach:PivotTo(home + bump)
		for _, w in wheels do w[1].CFrame = (home + bump) * w[2] * A(-gone / 1.55, 0, 0) * w[3] end
		for _, r in seats do if r.root.Parent then r.root.CFrame = r.home + bump end end
	end)
	f.tidy(function() coach:PivotTo(home) end)
	engine.PlaybackSpeed = 1.05
	f.sound("horn", 0.45, 0.86)
	for i, k in kids do k.pose(nil) k.put(P(({ 0.9, -1.9, 3.7, -4.6 })[i], 0.12, -80 + (i % 2) * 0.8), P(0, 0, -118)) end -- (out into the road, to watch it go)
	f.shot(function(t) -- down by the gatepost, watching the windows go by. All of them watching you
		local z = math.clamp(-95 - gone + 5 + math.max(0, t - 1.4) * 6.5, -130, -84)
		return CFrame.lookAt(P(-7.4, 4.2, -108.5), P(-2.6, 6.2, z)), 58
	end)
	f.at(47.7)
	local shutAt, bang = 49.4, false
	f.shot(function(t) -- behind you, in the middle of the road: two red lights, getting smaller
		local s = f.t() - shutAt
		if s > 0 then
			local k = math.clamp(s / 0.75, 0, 1)
			gate.swing(1 - k * k)
			if k >= 1 and not bang then bang = true f.sound("door", 1, 0.7) f.sound("gavel", 0.9, 0.6) f.shake(0.9, 0.7) end
		end
		return look(0.6, 4.7, -69.5 - math.min(t, 6) * 0.6, 0.2, 4.4, -118), 46 - math.min(t, 6)
	end)
	f.quiet(engine, 4)
	f.at(51.6) f.flash(1.3) f.at(52.4) f.sound("thunder", 0.8)

	-- 9. Whitlock can't help you either
	f.at(53)
	local w = whitlock and whitlock.model
	if whitlock then
		whitlock.put(P(-20, 0, -90), P(-3, 0, -84))
		whitlock.go({ P(-5.4, 0, -84.6) }, 9)
		whitlock.arrive = function() whitlock.face(P(0, 0, -80)) end
		for _, k in kids do k.face(P(-5.4, 0, -84.6)) end
	end
	f.dolly(4.4, V(2.6, 3.2, -74), V(-4.6, 4.2, -84), V(1.8, 3.4, -75), V(-4.8, 4.4, -84.4), 50, 46)
	f.at(54.2) f.say("Mr Whitlock", "That was the last one till morning, troopers. Road's flooding.", 4, "scared", w)
	f.at(58.4)
	f.dolly(8, V(1.4, 4, -79.4), V(-5.4, 4.7, -84.7), V(0.2, 4.2, -80.4), V(-5.4, 4.8, -84.7), 40, 36)
	f.at(58.5) f.say("Mr Whitlock", "I'd take you home myself, only... I'm not ALLOWED.", 3.6, "whisper", w)
	f.at(62.3) f.say("Mr Whitlock", "Keep your heads down. And don't win ANYTHING.", 3.3, "scared", w)

	-- 10. and behind you, the front door opens. Nobody's touched it
	f.at(65.6)
	if whitlock then whitlock.go({ P(-30, 0, -96) }, 13) end
	for _, k in kids do k.face(P(0, 0, -44)) end
	local porch = {}
	for _, area in { "Yard", "Hall" } do
		local set = map[area]:FindFirstChild("Lamps")
		for _, d in set and set:GetDescendants() or {} do if d:IsA("Light") and d.Parent:IsA("BasePart") and (d.Parent.Position - P(0, 8, -47)).Magnitude < 10 then porch[d] = d.Brightness end end
	end
	f.tidy(function() for l, b in porch do l.Brightness = b end end)
	f.mood("houseNight") -- (as dark as it gets, till the lightning)
	local face = f.lamp(P(-3, 1.6, -52), P(0, 5, -41.4), Color3.fromRGB(176, 200, 255), 0.35, 24, 50)
	local gran = a.gran
	gran:SetAttribute("Face", "tight")
	f.dolly(5, V(-1.4, 3.6, -80), V(0, 5, -44), V(-0.7, 3.8, -65), V(0, 5.2, -42), 48, 42)
	for l, b in porch do l.Brightness = b * 0.35 end
	f.at(66.6) f.sound("creak", 0.9, 0.7, 3)
	for l, b in porch do l.Brightness = b * 0.06 end
	f.at(68) f.sound("stinger", 0.9) f.flash(1.6, 0.9) f.at(68.5) f.sound("thunder", 1)
	f.at(70.4)
	f.shot(function(t) local k = smooth(t / 9.6) return CFrame.lookAt(P(-0.7, 4.4, -52 + k * 4.6), P(0, 6.1 + k * 0.1, -41.4)), 42 - k * 6 end)
	f.at(70.6) f.say("Grandma", "Well! Just us, then.", 2.4, "happy", gran)
	f.at(73.2) f.say("Grandma", "Look at you, you're SOAKING. You'll be stopping the night at Grandma's.", 4.6, "happy", gran)
	f.at(77.9)
	gran:SetAttribute("Face", "wrong") gran:SetAttribute("NeckTilt", 24) gran:SetAttribute("NeckUp", 0.25)
	f.tidy(function() gran:SetAttribute("NeckTilt", 0) gran:SetAttribute("NeckUp", 0) gran:SetAttribute("Face", nil) end)
	face.Brightness = 0.6
	f.say("Grandma?", "Won't that be NICE?", 2.6, "wrong", gran)
	f.at(80) f.black(true, 0.6)
	f.at(80.9)
end

---------------------------------------------------------------- BEDTIME.  a = { gran, spot = the rocking chair }
function Films.bedtime(f, a)
	for _, p in f.list do f.hide(p.Character, false) end -- (that's really you, in the beds)
	local at, ahead = a.spot.Position, a.spot.CFrame.LookVector
	local right = ahead:Cross(Vector3.yAxis)
	local function s(r, y, fwd) return at + right * r + V(0, y, 0) + ahead * fwd end
	local gran = a.gran
	f.tidy(function() gran:SetAttribute("Face", nil) end)
	local candle = f.lamp(s(1.7, 4.6, 3), nil, Color3.fromRGB(255, 170, 96), 0.9, 10)
	f.lamp(s(-7, 9, 9), s(0, 2, 0), Color3.fromRGB(140, 168, 240), 0.7, 34, 60)
	f.loop("windowRain", 0.22)
	f.black(false, 0.8)
	f.at(0.2) f.sound("creak", 0.5, 0.8, 3)
	f.shot(function(t) local k = smooth(t / 7) return CFrame.lookAt(s(-6.5 + k * 2.5, 7.4 - k * 2, 13 - k * 3.4), s(0, 3.4, 0)), 58 - k * 8 end)
	f.at(0.8) f.say("Grandma", "Hmm hm-hm... one for sorrow... two for tea...", 5, "whisper", gran)
	f.at(4.2) f.sound("creak", 0.5, 0.75, 3)
	f.at(7)
	gran:SetAttribute("Face", "tight")
	f.shot(function(t) return CFrame.lookAt(s(-3.6, 2.6 + sin(t * 0.9) * 0.03, 8.4), s(0, 4.6, 0)), 40 - math.min(t, 5) end) -- from somebody's pillow
	f.at(7.4) f.say("Grandma", "Three for a girl... four for a boy. And five... six... seven...", 4.6, "whisper", gran)
	f.at(12.2)
	gran:SetAttribute("Face", "wrong")
	f.sound("stab", 0.35, 0.6)
	f.shot(function(t) local k = smooth(t / 5) return CFrame.lookAt(s(-0.8, 4.9, 5.4 - k * 2.1), s(0, 4.75, 0)), 42 - k * 6 end)
	f.at(12.6) f.say("Grandma?", "...thirty for supper. And thirty-one... for me.", 4.6, "wrong", gran)
	f.at(17.2) f.sound("hiss", 0.5, 1.6, 0.4) candle.Enabled = false
	f.black(true, 0.12)
	for i = 0, 2 do f.at(18.4 + i * 1.4) f.sound("gong", 0.5, 0.8, 4) end
	f.at(21.4) f.word("3:07 AM", 2)
	f.at(23.6)
end

---------------------------------------------------------------- THE FEAST. She stops pretending, she loses her temper, and she breaks her own glasses
-- a = { gran, thing, glasses = colour }
function Films.feast(f, a)
	local P = f.P
	local X, Y, Z = -71.4, -44, 22
	local function q(x, y, z) return V(X + x, Y + y, Z + z) end
	f.mood("feast")
	local gran = f.actor(a.gran)
	gran.put(P(X, Y, Z), P(0, Y, Z))
	local thing = f.actor(a.thing)
	thing.put(P(X, Y - 60, Z), P(0, Y - 60, Z))
	for _, c in map.MatchStuff:GetChildren() do if c:GetAttribute("SitStyle") and not c:GetAttribute("OnCoach") then c:SetAttribute("SitStyle", "still") c:SetAttribute("LookAtPos", P(X + 26, Y + 6, Z)) end end -- and every one of them's looking at you
	f.black(false, 1)
	-- everybody who ever got on that coach
	f.dolly(5.8, q(48, 8.2, 0), q(0, 5.4, 0), q(21, 7, 0), q(0, 5.6, 0), 50, 48)
	f.at(0.4) f.say("Grandma", "There you all are! Look who couldn't get past the gate! They're ALL stopping for stew.", 5.2, "happy", gran.model)
	f.at(5.8)
	f.dolly(5.6, q(10, 5, 2.6), q(0, 5.6, 0), q(7, 5.4, 1.6), q(0, 5.7, 0), 40, 38)
	f.at(5.9) f.say("Grandma?", "Thirty-one chairs. Thirty-one lovely guests. And one still empty.", 5.2, nil, gran.model)
	f.at(11.4)
	gran.model:SetAttribute("NeckUp", 0.3) gran.model:SetAttribute("NeckTilt", 16) gran.model:SetAttribute("Face", "wrong")
	f.dolly(4.6, q(5.6, 5.5, -1), q(0, 5.9, 0), q(3.7, 5.8, -0.5), q(0, 6.1, 0), 34, 32)
	f.at(11.6) f.say("Grandma?", "I've been so HUNGRY, dears. Since nineteen thirty-one.", 4.2, "wrong", gran.model)

	-- she takes the old lady off
	f.at(16)
	f.dolly(6.4, q(21, 7, 0), q(0, 4.4, 0), q(13, 5, 0), q(0, 5.6, 0), 46, 44)
	f.lamp(P(X + 10, Y + 9.5, Z + 4), P(X, Y + 5, Z), Color3.fromRGB(255, 190, 146), 1.2, 28, 60) -- (the fire's behind her)
	f.sound("bones", 1, 0.9)
	gran.play("transform", 1.6)
	f.at(17)
	for i = 1, 6 do -- one, and then the other
		local on = i % 2 == 1
		thing.put(on and P(X + noise(i, 1) * 0.6, Y, Z + noise(1, i) * 0.6) or P(X, Y - 60, Z), P(0, Y, Z))
		gran.put(on and P(X, Y - 60, Z) or P(X, Y, Z), P(0, Y, Z))
		if on then thing.play("transform", 2) f.sound("static", 0.8, 1, 0.4) else f.sound("bones2", 0.8, 1.1, 0.5) end
		f.wait(0.36 - i * 0.025)
	end
	gran.gone()
	thing.put(P(X, Y, Z), P(0, Y, Z))
	thing.play("thingIdle")
	f.sound("roar", 1.1) f.sound("stinger", 0.9) f.shake(1, 1.4) f.flash(1.2)
	f.mood("subDark")
	f.at(19) f.say("The Thing", "EYES DOWN.", 2.4, nil, thing.model)

	-- she counts them. She always counts them
	f.at(22.2)
	f.dolly(4.6, q(8.4, 4.1, -5.2), q(0, 6.9, 0), q(6.8, 4.4, -3.8), q(0, 7.2, 0), 46, 42)
	f.say("The Thing", "Twenty-nine... thirty... thirty-ONE...", 3.6, "whisper", thing.model)
	f.at(26.2) f.say("The Thing", "WHERE is my THIRTY-TWO?! I have WAITED! I have COOKED!", 4.4, "shout", thing.model)
	local reach = { Left = Film.arm(thing.model, "Left"), Right = Film.arm(thing.model, "Right") }
	thing.pose(function(t) -- both fists on the table: up... and DOWN
		local u = ((t - 26.55) / 1.21 + 1) % 1
		local high = u < 0.16 and 1 - math.clamp(u * -1 + 0.16, 0, 1) * 6 or math.clamp((u - 0.3) * 2.2, 0, 1)
		if t < 26.3 then high = 0.4 end
		for side, m in SIDES do reach[side](P(X + 2.2 + high * 0.2, Y + 4.4 + high * 4.6, Z - m * 1.5), V(-0.5, 0.1, -m), 1, V(1, high * 1.4 - 0.5, 0)) end
		thing.bend("Waist", A(-0.12 - (1 - high) * 0.22, 0, 0)) thing.bend("Neck", A(0.1, sin(t * 17) * 0.06, sin(t * 13) * 0.09))
	end)
	local plates = {}
	for i = 1, 16 do -- the best china
		plates[i] = make("Part", { Name = "Plate", Shape = Enum.PartType.Cylinder, Size = V(0.14, 1.2 - (i % 3) * 0.25, 1.2 - (i % 3) * 0.25), Color = Color3.fromRGB(232, 226, 214), Material = Enum.Material.SmoothPlastic, Anchored = true, CanQuery = false, CFrame = CFrame.new(P(X + 3.4 + i * 0.7, Y + 3.7, Z + (i % 2 == 0 and 1.2 or -1.2))) * A(0, 0, rad(90)) }, f.folder)
	end
	for i = 0, 2 do
		f.at(26.55 + i * 1.21)
		f.sound("gavel", 1, 0.55) f.sound("glassCrack", 0.5, 1.2 + i * 0.1) f.shake(0.9, 0.5)
		for n = i * 5 + 1, math.min(16, i * 5 + 6) do local p = plates[n] p.Anchored = false p.AssemblyLinearVelocity = V(8 + n % 4 * 3, 20 + n % 5 * 3, (n % 2 * 2 - 1) * 7) p.AssemblyAngularVelocity = V(n % 7 * 4, 9, n % 5 * 5) end
	end

	-- and then her own face
	f.at(30.6)
	local head = thing.model:WaitForChild("Head", 1) or thing.root
	f.shot(function(t) local k = smooth(t / 2.4) return CFrame.lookAt(head.Position + V(6.4 - k * 1.6, -0.3, -0.9 + k * 0.5), head.Position + V(0, -0.2, 0)) * A(0, 0, noise(t * 9, 2) * 0.05), 42 - k * 6 end)
	f.sound("scream", 0.9)
	thing.pose(function(t)
		local g, shiver = smooth((t - 30.6) / 0.5), sin(t * 41) * 0.03
		local k = head.Size.Y / 1.22
		local squash = smooth((t - 33.05) / 0.25)
		for side, m in SIDES do
			local wrist = head.CFrame:PointToWorldSpace(V(-m * (0.98 - squash * 0.2) * k + shiver, (-0.62 - math.max(0, t - 33.8) * 0.5) * k, -0.62 * k))
			local eye = head.CFrame:PointToWorldSpace(V(-m * (0.36 - squash * 0.2) * k, 0.16 * k, -0.82 * k))
			reach[side](wrist, V(-0.15, -0.8, -m), g, eye - wrist)
		end
		thing.bend("Waist", A(-0.16 * g, 0, 0)) thing.bend("Neck", A(-0.12 * g + shiver, sin(t * 23) * 0.1 * g, sin(t * 19) * 0.08))
	end)
	f.at(31) f.say("The Thing", "These... STUPID... old... EYES!", 2.4, "shout", thing.model)
	f.at(33.3)
	f.sound("glassCrack", 1.3) f.sound("splinter", 1, 1.2) f.sound("bones2", 0.8, 0.7)
	f.flash(1.4, 0.3) f.shake(1.2, 0.5)
	for _, p in thing.model:GetChildren() do
		if p.Name == "Glasses" or p.Name == "Lens" or p.Name == "GlassesRivet" then p.Transparency = 1
		elseif p.Name == "ThingIris" then p.Color = Color3.fromRGB(196, 202, 196)
		elseif p.Name == "ThingPupil" then p.Color, p.Material = Color3.fromRGB(226, 232, 226), Enum.Material.Neon end
	end
	for i = 1, 26 do
		local glass = i % 3 ~= 0
		local s = make("WedgePart", { Name = "Shard", Size = V(0.05, 0.1 + i % 4 * 0.07, 0.1 + i % 5 * 0.05), Color = glass and Color3.fromRGB(214, 236, 246) or a.glasses or Color3.fromRGB(215, 35, 35), Material = glass and Enum.Material.Glass or Enum.Material.SmoothPlastic, Transparency = glass and 0.25 or 0, CanQuery = false, CFrame = head.CFrame * CFrame.new((i % 2 * 2 - 1) * 0.3, 0.1, -0.9) * A(i, i * 2, i * 3) }, f.folder)
		s.AssemblyLinearVelocity = head.CFrame:VectorToWorldSpace(V((i % 7 - 3) * 3.2, 5 + i % 5 * 2.4, -9 - i % 4 * 4))
		s.AssemblyAngularVelocity = V(i % 5 * 9, i % 3 * 11, i % 7 * 7)
	end
	f.at(34.1) f.sound("glassCrack", 0.25, 1.8) f.at(34.6) f.sound("glassCrack", 0.12, 2.2) -- (the last bits, on the floor)

	-- nothing. She can't see a thing
	f.at(35)
	f.dolly(4.6, q(8.2, 5.6, 3), q(0, 6.4, 0), q(6.8, 6, 2.2), q(0, 6.9, 0), 44, 42)
	thing.pose(function(t) -- feeling the air
		for side, m in SIDES do
			reach[side](P(X + 3.2 + sin(t * 1.3 + m) * 0.6, Y + 5.6 + sin(t * 0.9 + m * 2) * 0.8, Z - m * 1.5 + sin(t * 0.7 + m) * 0.8), V(-0.2, -1, -m * 0.6), smooth((t - 35) / 0.7), V(1, 0.35 + sin(t * 2.1 + m) * 0.35, sin(t * 1.1 + m) * 0.3))
		end
		thing.bend("Neck", A(0.12, sin(t * 0.8) * 0.5, 0.12))
	end)
	f.at(35.4) f.say("The Thing", "...I can't SEE you.", 2.8, "whisper", thing.model)
	f.at(39.6)
	f.shot(function(t) local k = smooth(t / 3.2) return CFrame.lookAt(head.Position + V(5.2 - k * 2, -0.2, 0.5), head.Position), 36 - k * 5 end)
	thing.pose(function(t) thing.bend("Neck", A(0.05, 0.1, 0.62 * smooth((t - 39.6) / 1.2))) end) -- quite still. Head on one side
	f.at(40.2) f.say("The Thing", "But I can HEAR you.", 2.8, "whisper", thing.model)

	-- and down she goes
	f.at(43.2)
	thing.pose(nil)
	thing.viaAt = true
	local her = thing.model
	her:SetAttribute("LookAway", true)
	thing.put(P(X + 4.6, Y + 3.7, Z), P(0, Y, Z)) -- (up on the table)
	her:SetAttribute("State", "hark")
	her:SetAttribute("Crawl", true)
	for i = 0, 4 do task.delay(i * 0.16, f.sound, i % 2 == 0 and "bones" or "bones2", 0.9, 0.8 + i * 0.1, 0.7) end
	f.shake(0.6, 0.8)
	f.dolly(2.4, q(15.5, 9, -3.4), q(4.6, 5, 0), q(13.4, 7, -2.2), q(4.6, 5.4, 0), 54, 50)
	-- along the table
	f.at(45.6)
	her:SetAttribute("State", "run")
	her:SetAttribute("Hunting", true)
	thing.put(P(X + 3, Y + 3.7, Z), P(0, Y, Z))
	thing.go({ P(X + 58, Y + 3.7, Z) }, 25)
	f.sound("scream", 1)
	f.shot(function(t) return CFrame.lookAt(P(X + 60, Y + 5.6 + noise(t * 12, 1) * 0.12, Z + 0.4), P(X + 20, Y + 5.2, Z)) * A(0, 0, noise(t * 6, 5) * 0.05), 46 + t * 7 end)
	for i = 1, 9 do task.delay(i * 0.2, function() if f.folder.Parent then f.sound("tap", 1.2, 0.7 + i * 0.04, 0.2) f.shake(0.1 + i * 0.06, 0.2) end end) end
	f.at(47.75)
	f.black(true, 0.04)
	f.sound("snap", 1.1, 0.7) f.sound("heartbeat", 1.2, 0.9, 4)
	f.at(50.2)
end

---------------------------------------------------------------- GOT HER. a = { thing, cage, down = where the cage lands }
function Films.caged(f, a)
	local P = f.P
	local X, Y, Z = -20, -44, 44
	local C = P(X, Y, Z)
	f.mood("subDark")
	local thing = f.actor(a.thing)
	local her = thing.model
	her:SetAttribute("Crawl", true)
	her:SetAttribute("LookAway", true)
	thing.viaAt = true
	thing.put(P(X + 13, Y, Z - 4), C)
	her:SetAttribute("State", "creep")
	thing.go({ C }, 11, 0)
	local home = a.cage:GetPivot()
	f.black(false, 0.3)
	f.lamp(P(X - 8, Y + 9, Z - 8), C, Color3.fromRGB(255, 206, 160), 0.9, 30, 60)
	f.dolly(2.4, V(X - 12, Y + 3, Z - 9), V(X + 2, Y + 4, Z), V(X - 11.4, Y + 3.4, Z - 9.6), V(X, Y + 5, Z), 54, 52)
	f.at(1.4) her:SetAttribute("State", "hark") f.say("The Thing", "...Dinner?", 1.4, "whisper", her)
	f.at(2.6) f.sound("ratchet", 1, 0.8) f.sound("creak", 0.8, 0.6, 1)
	f.dolly(0.9, V(X - 9, Y + 1.6, Z - 11), V(X, Y + 13, Z), V(X - 9.4, Y + 1.8, Z - 11), V(X, Y + 8, Z), 62, 62, "out")
	f.at(3)
	table.insert(f.every, function(t)
		local u = math.clamp((t - 3) / 0.32, 0, 1)
		local b = u >= 1 and math.max(0, 1 - (t - 3.32) * 4) * math.abs(sin((t - 3) * 30)) * 0.5 or 0
		a.cage:PivotTo(home:Lerp(a.down, u * u) + V(0, b, 0))
	end)
	f.tidy(function() a.cage:PivotTo(a.down) end)
	f.at(3.32)
	f.sound("door", 1.4, 0.6) f.sound("gavel", 1.5, 0.5) f.sound("gong", 0.7, 0.6, 5) f.shake(1.4, 0.9)
	for i = 1, 14 do local d = make("Part", { Name = "Dust", Size = Vector3.one * (0.2 + i % 4 * 0.16), Color = Color3.fromRGB(110, 98, 88), Material = Enum.Material.Slate, CanQuery = false, CFrame = CFrame.new(P(X + (i % 5 - 2) * 3, Y + 16.5, Z + (i % 7 - 3) * 2.4)) * A(i, i, 0) }, f.folder) d.AssemblyLinearVelocity = V(0, -20, 0) end
	f.at(3.7)
	her:SetAttribute("State", "run") her:SetAttribute("Hunting", true)
	f.sound("roar", 1.2)
	thing.more = function() -- from one side of it to the other
		local t = f.t()
		her:SetAttribute("At", CFrame.lookAt(C + V(sin(t * 5.1) * 1.9, thing.foot, cos(t * 6.7) * 1.7), C + V(-9, thing.foot, -10)))
	end
	f.shot(function(t) return CFrame.lookAt(P(X - 11.6 + t * 0.4, Y + 4.4, Z - 12.4 + t * 0.4), P(X, Y + 4.6, Z)) * A(0, 0, noise(t * 8, 1) * 0.04), 50 end)
	for i = 0, 4 do task.delay(i * 0.62, function() if f.folder.Parent then f.sound("gavel", 0.9, 0.5 + i * 0.03) f.shake(0.55, 0.3) end end) end
	f.at(4.2) f.say("The Thing", "LET ME OUT! I haven't called HOUSE!", 3, "shout", her)
	f.at(7.2)
	thing.more = function() her:SetAttribute("At", CFrame.lookAt(C + V(-1.7, thing.foot, -1.9), C + V(-9, thing.foot, -10.6))) end
	her:SetAttribute("State", "hark")
	her:SetAttribute("LookAway", nil)
	f.lamp(P(X - 7, Y + 5, Z - 8), P(X - 1.4, Y + 2.4, Z - 1.6), Color3.fromRGB(255, 206, 160), 1.4, 18, 60)
	f.shot(function(t) -- right in front of her face, wherever it's got to
		local h = her:FindFirstChild("Head")
		local p = h and h.Position or P(X - 2, Y + 2.6, Z - 2)
		return CFrame.lookAt(p + V(-3.6 + t * 0.14, 0.5, -4.2 + t * 0.16), p) * A(0, 0, noise(t * 12, 1) * 0.05), 42
	end)
	f.at(7.3) f.say("The Thing", "I know what your footsteps sound like now. EVERY one of you.", 3.6, "whisper", her)
	f.at(11.1) f.black(true, 0.25)
	f.at(11.5)
end

local ok, more = pcall(function() return require(RS:WaitForChild("GrandmaFilmsEnd", 5)) end)
if ok and more then for name, fn in more do Films[name] = fn end end
return Films
