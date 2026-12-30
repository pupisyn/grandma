-- THE FILMS FOR THE ENDINGS. One function each, made just like the ones in GrandmaFilms (f is explained at the top of that one).
-- What the endings are called and how you get them is in GrandmaConfig (Config.Endings). The server's half is Story.film in GrandmaStory.
-- a = { gran, thing, cage, holder = who held the lever, winner = who won, sitters = { who sat down } }
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local Place = require(RS:WaitForChild("GrandmaPlace"))
local Film = require(RS:WaitForChild("GrandmaFilm"))
local V, A, rad, sin, cos, noise, M, rgb = Vector3.new, CFrame.Angles, math.rad, math.sin, math.cos, math.noise, Enum.Material, Color3.fromRGB
local smooth, O, BUS, HOME = Film.smooth, Place.ORIGIN, Film.BUS, Film.PARLOUR
local map = workspace:WaitForChild("GrandmaGame")
local E = {}
local function make(class, props, parent) local o = Instance.new(class) for k, v in props do o[k] = v end o.Parent = parent return o end
local function P(x, y, z) return O + V(x, y, z) end
local function look(ax, ay, az, bx, by, bz) return CFrame.lookAt(P(ax, ay, az), P(bx, by, bz)) end
local function onBus(ax, ay, az, bx, by, bz) return CFrame.lookAt(BUS + V(ax, ay, az), BUS + V(bx, by, bz)) end
local CAGE, LEVER = V(-20, -44, 44), V(-38, -44, 44)
local FIRELIGHT, MOON, RED = rgb(255, 190, 146), rgb(150, 176, 240), rgb(255, 60, 50)

-- nobody's home: two white eyes
local function blank(model, colour)
	local head = model:FindFirstChild("Head")
	if not head then return end
	local k = head.Size.Y / 1.2
	for _, x in { -0.235, 0.235 } do
		local p = make("Part", { Name = "Blank", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.28 * k, Color = colour or rgb(240, 244, 255), Material = M.Neon, CanCollide = false, CanQuery = false, CanTouch = false, Massless = true }, model)
		make("Weld", { Part0 = head, Part1 = p, C0 = CFrame.new(x * k, 0.01, -0.55 * k) }, p)
	end
end
local function piece(f, size, cf, colour, mat, shape)
	local p = make("Part", { Size = size, CFrame = cf, Color = colour, Material = mat or M.SmoothPlastic, Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false }, f.folder)
	if shape then p.Shape = shape end
	return p
end
-- everybody on the bus, and the road going by
local function ride(f, speed)
	local r = { bus = Film.bus(f.list), speed = speed or 44 }
	f.tidy(r.bus.destroy)
	table.insert(f.every, function(_, dt) r.bus.slide(r.speed * math.min(dt, 0.1)) end)
	f.mood("ride", "lobby")
	r.engine = f.loop("engine", 0.4, 0.8)
	f.loop("windowRain", 0.35)
	r.bend = {}
	for i, kid in r.bus.kids do r.bend[i] = Film.bender(kid) end
	function r.driver(t, push) -- Clive, having a look round at you
		local head = r.bus.driver and r.bus.driver:FindFirstChild("Head")
		local h = head and head.Position or BUS + V(2.2, 7, -13)
		return CFrame.lookAt(h + V(-2.6 + (push or 0) * t, 0.25, -3.6), h + V(0.3, -0.1, 0.2))
	end
	function r.aisle(t) return onBus(0.5 - t * 0.05, 6.5, -12.2 + t * 0.12, -0.2, 5.3, 6) end
	return r
end
-- she's in the cage, going from one side of it to the other
local function caged(f, model)
	if not model then return nil end
	local a = f.actor(model)
	if not a then return nil end
	a.viaAt = true
	a.model:SetAttribute("Crawl", true)
	a.model:SetAttribute("LookAway", true)
	a.put(O + CAGE, P(-29, -44, 34))
	function a.thrash() a.model:SetAttribute("State", "run") a.model:SetAttribute("Hunting", true) a.more = function() local t = f.t() a.model:SetAttribute("At", CFrame.lookAt(O + CAGE + V(sin(t * 5.1) * 1.9, a.foot, cos(t * 6.7) * 1.7), O + CAGE + V(-9, a.foot, -10))) end end
	function a.still(state, x, z) a.model:SetAttribute("State", state) a.model:SetAttribute("Hunting", nil) a.more = function() a.model:SetAttribute("At", CFrame.lookAt(O + CAGE + V(x or -1.7, a.foot, z or -1.9), O + CAGE + V(-9, a.foot, -10.6))) end end
	return a
end
local function facing(a, back, up, side, fov, wobble)
	local to = V(-9, 0, -10.6).Unit
	return function(t)
		local h = a and a.model:FindFirstChild("Head")
		local p = h and h.Position or O + CAGE + V(-3, 2.6, -3)
		return CFrame.lookAt(p + to * (back - t * 0.12) + V(0, up, 0) + to:Cross(Vector3.yAxis) * side, p) * A(0, 0, noise(t * 13, 1) * (wobble or 0)), fov
	end
end
local function dust(f, at, wide, secs) -- the roof's coming in
	local p = make("Part", { Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Size = V(wide, 0.2, wide), CFrame = CFrame.new(at) }, f.folder)
	make("ParticleEmitter", { Texture = "rbxasset://textures/particles/smoke_main.dds", Color = ColorSequence.new(rgb(120, 106, 92)), Size = NumberSequence.new(0.5, 2.6), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) }), Rate = 26, Lifetime = NumberRange.new(1.4, 2.6), Speed = NumberRange.new(5, 11), EmissionDirection = Enum.NormalId.Bottom, Acceleration = V(0, -9, 0) }, p)
	if secs then task.delay(secs, p.Destroy, p) end
end

---------------------------------------------------------------- NO, THANK YOU: straight back on the bus
function E.early(f, a)
	local gran = f.actor(a.gran)
	if gran then gran.model:SetAttribute("Face", "kind") gran.put(P(0, 0.15, -33), P(0, 0, -60)) end
	f.loop("windowRain", 0.3)
	f.loop("engine", 0.35, 0.9)
	f.black(false, 0.8)
	f.dolly(5, V(7, 3, -104), V(20, 5, -86), V(5.4, 3.5, -101), V(8, 5.6, -66), 52, 46)
	f.at(0.6) f.say("Clive", "Thirty-one seconds of common sense. That's all it takes. Hold tight!", 4.2, "happy")
	f.at(5)
	f.dolly(4.2, V(-3.4, 4.2, -62), V(0, 5, -44), V(-1.4, 4.6, -55.5), V(0, 5.6, -43), 48, 42)
	if gran then gran.go({ P(0, 0.15, -43.2) }, 5, 5.2) end
	f.at(5.4) f.say("Grandma", "Coo-ee! I've put the kettle on, dears! Come in, come...", 3.6, "happy", gran and gran.model)
	f.at(9.2)
	if gran then gran.model:SetAttribute("Face", "tight") end
	f.sound("horn", 0.5, 0.9)
	f.shot(function(t) return look(-0.7, 5.6, -49.4 + t * 0.3, 0, 6.2, -43.2), 34 end)
	f.say("Grandma?", "...Oh.", 1.8, "whisper", gran and gran.model)
	f.at(11.5)
	local r = ride(f)
	f.shot(function(t) return r.aisle(t), 50 end)
	f.at(11.9) f.say("You", "Is she... WAVING?", 2, "scared")
	-- out of the back window. The road goes by, and she doesn't get any smaller
	f.at(14.2)
	if gran then
		gran.put(BUS + V(-0.6, 0.1, 46), BUS)
		gran.model:SetAttribute("Face", "wrong")
		gran.pose(function(t) gran.bend("RightShoulder", A(2.75, 0, 0.35 + sin(t * 5) * 0.2)) gran.bend("RightElbow", A(0.35, 0, sin(t * 5) * 0.3)) gran.bend("Neck", A(0, 0, 0.3)) end)
	end
	f.lamp(BUS + V(0, 3.4, 18.5), BUS + V(-0.6, 3, 46), RED, 2.2, 46, 70)
	f.lamp(BUS + V(-7, 13, 36), BUS + V(-0.6, 4, 46), MOON, 1.4, 34, 60)
	f.shot(function(t) return onBus(0.3, 6.7, 12.6 + t * 0.16, -0.4, 5.2, 46), 40 - t * 2.4 end)
	f.at(14.6) f.say("", "The road's going by. She isn't getting any smaller.", 3.4)
	f.at(17.4) f.sound("stab", 0.4, 0.7)
	f.at(18.4)
	r.bus.turn = 1
	f.shot(function(t) return r.driver(t, 0.1), 46 end)
	f.at(18.6) f.say("Clive", "Don't wave back. She takes it as a booking.", 3.2, "whisper", r.bus.driver)
	f.at(22)
	-- there's something on the back seat
	piece(f, V(0.5, 1.5, 1.5), CFrame.new(BUS + V(-2.9, 3.95, 12.9)) * A(0, 0, rad(90)), rgb(36, 70, 60), M.Metal, Enum.PartType.Cylinder)
	piece(f, V(0.18, 1.56, 1.56), CFrame.new(BUS + V(-2.9, 4.24, 12.9)) * A(0, 0, rad(90)), rgb(186, 146, 74), M.Metal, Enum.PartType.Cylinder)
	f.lamp(BUS + V(-2.2, 7.4, 10.6), BUS + V(-2.9, 4, 12.9), FIRELIGHT, 2, 12, 60)
	f.shot(function(t) return onBus(-1.5 - t * 0.12, 6.2, 10.4 + t * 0.1, -2.9, 4.1, 12.9), 42 end)
	f.say("", "There's a biscuit tin on the back seat. It's still warm.", 3)
	f.at(25.2) f.black(true, 0.5)
	f.at(25.9)
end

---------------------------------------------------------------- SLEEP TIGHT: you did as you were told
function E.sleep(f, a)
	for _, p in f.list do f.hide(p.Character, false) end -- (that's really you, in the beds)
	local gran = f.actor(a.gran)
	if gran then gran.model:SetAttribute("Face", "kind") gran.put(P(93, 0, -31), P(93, 0, 0)) end
	f.mood("houseNight")
	f.lamp(P(93, 12, -40), P(93, 0, -20), MOON, 1.6, 46, 80)
	local candle = f.lamp(P(93, 5, -22), nil, FIRELIGHT, 0.8, 18)
	f.loop("windowRain", 0.16)
	f.black(false, 1)
	f.dolly(5.6, V(88.6, 6.6, -14), V(80, 2.6, -33.4), V(91, 6.2, -16.4), V(82, 3, -32), 54, 48)
	if gran then gran.go({ P(90.6, 0, -24), P(86, 0, -28.6) }, 2.6, 0.6) gran.arrive = function() gran.face(P(78, 0, -33.4)) end end
	f.at(0.8) f.say("Grandma", "There we are. All tucked up. Good as gold.", 4.4, "whisper", gran and gran.model)
	f.at(5.8)
	f.shot(function(t) return look(79.4, 3.3, -31 + t * 0.05, 86, 6.6, -28.6), 46 - t end) -- from the pillow
	f.lamp(P(80.4, 3.2, -30.6), P(86, 6.7, -28.6), FIRELIGHT, 1, 13, 70)
	f.at(6) f.say("Grandma", "Twenty-nine... thirty... thirty-one...", 4, "whisper", gran and gran.model)
	f.at(10.2)
	if gran then gran.model:SetAttribute("Face", "wrong") gran.model:SetAttribute("NeckUp", 0.35) gran.model:SetAttribute("NeckTilt", 18) end
	f.shot(function(t) return look(81.4 + t * 0.4, 4.6, -30.6, 86, 6.9, -28.6), 34 end)
	f.sound("stab", 0.35, 0.6)
	f.at(10.4) f.say("Grandma?", "...and thirty-TWO.", 2, "wrong", gran and gran.model)
	f.at(12.5) candle.Enabled = false f.black(true, 0.1) f.sound("hiss", 0.5, 1.6, 0.4)
	f.at(13.6) f.word("NEXT FRIDAY", 2.1) f.sound("gong", 0.5, 0.8, 4)

	-- the front door opens, and somebody's there to say hello
	f.at(15.8)
	local n = #f.list
	for i, p in f.list do
		if i > 4 then break end
		f.hide(p.Character)
		local k = f.kid(p, { skin = "skin_mabel", Head = false, Back = false })
		if not k then continue end
		k.put(P((i - (n + 1) / 2) * 2.3, 0.15, -42.6), P((i - (n + 1) / 2) * 2.3, 0, -60))
		blank(k.model)
		k.pose(function(t) k.bend("Neck", A(0.04, 0, 0.34 * smooth((t - 18.6 - i * 0.14) / 0.5))) k.bend("RightShoulder", A(0.62, 0, -0.42)) k.bend("LeftShoulder", A(0.62, 0, 0.42)) k.bend("RightElbow", A(0.9, 0, 0)) k.bend("LeftElbow", A(0.9, 0, 0)) end)
	end
	if gran then
		gran.put(P(0, 0.15, -39.4), P(0, 0, -60))
		gran.model:SetAttribute("Face", "tight") gran.model:SetAttribute("NeckUp", 0) gran.model:SetAttribute("NeckTilt", 0)
	end
	f.mood("yardDark")
	f.lamp(P(-4, 2, -54), P(0, 3.4, -42), MOON, 0.3, 24, 60)
	f.lamp(P(0, 9.4, -37), P(0, 2, -42), FIRELIGHT, 0.35, 18, 90)
	f.black(false, 0.5)
	f.sound("creak", 0.8, 0.7, 3)
	f.dolly(8.6, V(0.4, 3, -60), V(0, 3.4, -43), V(-0.2, 3.1, -50.5), V(0, 3.6, -42), 46, 42)
	f.at(17) f.say("You", "Good evening. Welcome to Mabel's.", 3.2, "wrong")
	f.at(20.4) f.say("Grandma", "Don't they look LOVELY in their cardigans? Come in, dears. Plenty of room.", 4, "happy", gran and gran.model)
	f.at(24.5) f.black(true, 0.05) f.sound("door", 1.2, 0.7)
	f.at(25.6)
end

---------------------------------------------------------------- FIRST PRIZE: it fits perfectly
function E.winner(f, a)
	local X, Y, Z = 3.4, -44, 22
	local present = map:FindFirstChild("MatchStuff") and map.MatchStuff:FindFirstChild("FirstPrize")
	f.hide(present)
	f.mood("feast")
	local PINK, GOLD = rgb(206, 92, 128), rgb(226, 186, 88)
	piece(f, V(3, 2.2, 3), CFrame.new(P(X, Y + 1.1, Z)), PINK) piece(f, V(3.24, 2.2, 0.5), CFrame.new(P(X, Y + 1.1, Z)), GOLD, M.Fabric) piece(f, V(0.5, 2.2, 3.24), CFrame.new(P(X, Y + 1.1, Z)), GOLD, M.Fabric)
	local glow = piece(f, V(2.6, 0.06, 2.6), CFrame.new(P(X, Y + 2.16, Z)), rgb(255, 226, 150), M.Neon)
	local gold = make("PointLight", { Color = rgb(255, 214, 130), Range = 13, Brightness = 0, Shadows = false }, glow)
	local lid = {}
	for _, q in { { V(3.2, 0.5, 3.2), V(0, 0, 0), PINK:Lerp(Color3.new(1, 1, 1), 0.15) }, { V(3.24, 0.54, 0.5), V(0, 0, 0), GOLD }, { V(0.5, 0.54, 3.24), V(0, 0, 0), GOLD }, { V(1.2, 0.3, 0.6), V(0.6, 0.45, 0), GOLD, 0.5 }, { V(1.2, 0.3, 0.6), V(-0.6, 0.45, 0), GOLD, -0.5 } } do table.insert(lid, { piece(f, q[1], CFrame.new(), q[3]), CFrame.new(q[2]) * A(0, 0, q[4] or 0) }) end
	table.insert(f.every, function(t)
		local u = smooth((t - 3.3) / 0.9)
		local cf = CFrame.new(P(X - 1.6, Y + 2.35, Z)) * A(0, 0, rad(118) * u) * CFrame.new(1.6, 0, 0)
		for _, l in lid do l[1].CFrame = cf * l[2] end
		gold.Brightness = 2.4 * u
	end)
	local k = f.kid(a.winner or f.list[1])
	if k then
		k.put(P(X + 2.7, Y, Z), P(X - 4, Y, Z))
		k.pose(function(t)
			local u = smooth((t - 2.6) / 0.6) * (1 - smooth((t - 5) / 0.8))
			k.bend("RightShoulder", A(1.2 * u, 0, 0)) k.bend("LeftShoulder", A(1.2 * u, 0, 0)) k.bend("Neck", A(-0.32 * smooth((t - 3.6) / 0.8), 0, 0))
		end)
	end
	for _, c in map.MatchStuff:GetChildren() do if c:GetAttribute("SitStyle") and not c:GetAttribute("OnCoach") then c:SetAttribute("SitStyle", "clap") c:SetAttribute("LookAtPos", P(X, Y + 4, Z)) end end
	f.lamp(P(X + 6, Y + 10, Z - 8), P(X + 1, Y + 2, Z), FIRELIGHT, 1.2, 30, 60)
	f.black(false, 0.8)
	f.dolly(4.7, V(X - 10.5, Y + 6.4, Z - 5.4), V(X + 1, Y + 2.4, Z), V(X - 7, Y + 5.2, Z - 3.6), V(X + 1.4, Y + 2.6, Z), 52, 48)
	f.at(0.5) f.say("Everybody on the coach", "Oooooooh.", 2.4)
	f.at(4.8)
	f.shot(function(t) return look(X - 1.9, Y + 3.9, Z - 1.4, X + 2.7, Y + 3, Z), 38 - t end)
	f.at(5) f.say("You", "It's... a CARDIGAN?", 2.4)
	-- and somebody's behind you
	local thing = a.thing and f.actor(a.thing)
	f.at(7.8)
	if thing and k then
		thing.model:SetAttribute("Crawl", nil) thing.model:SetAttribute("Ceil", nil)
		thing.put(P(X + 6.4, Y, Z), P(X, Y, Z))
		thing.play("thingIdle")
		local reach = { Left = Film.arm(thing.model, "Left"), Right = Film.arm(thing.model, "Right") }
		thing.pose(function(t)
			local u = smooth((t - 8.2) / 1.6)
			thing.bend("Waist", A(-0.5 * u, 0, 0)) thing.bend("Neck", A(-0.1, 0, 0.42 * u))
			for side, m in { Left = 1, Right = -1 } do reach[side](P(X + 3 + (1 - u) * 1.4, Y + 3.1 + (1 - u) * 2.4, Z - m * 0.75), V(0.5, 0.4, -m), smooth((t - 7.9) / 0.6), V(-1, -0.5, m * 0.3)) end
		end)
	end
	f.sound("breath", 0.9, 0.7, 3)
	f.shot(function(t) return look(X - 0.2, Y + 4.2, Z - 7.6 + t * 0.2, X + 3.9, Y + 3.9, Z), 55 - t * 1.4 end)
	f.at(8.6) f.say("The Thing", "Try it ON, dear.", 3, "whisper", thing and thing.model)
	f.at(11.8) f.black(true, 0.08) f.sound("snap", 1, 0.7)
	f.at(12.4) f.sound("flutter", 0.7) f.at(12.9) f.sound("bones", 0.7, 0.9)

	-- somebody has to call the numbers
	f.at(13.8)
	if thing then thing.gone() end
	f.mood("title", "house")
	local room = Film.parlour()
	f.tidy(room.destroy)
	local old = room.set.Gran
	local home = old:GetPivot()
	Film.show(old, false)
	local who = f.kid(a.winner or f.list[1], { skin = "skin_mabel", Head = "hat_bun", Back = false, cover = "hat" })
	if who then
		who.play(nil)
		Film.sit(who.model, HOME + V(0, 2.75, -3.1), V(0, 0, -1))
		local mine = who.model:GetPivot()
		local needles = {}
		for i = 1, 2 do needles[i] = piece(f, V(0.07, 1.7, 0.07), CFrame.new(), rgb(206, 170, 90), M.Metal) end
		table.insert(f.every, function(t)
			Film.show(old, false)
			who.model:PivotTo(old:GetPivot() * home:Inverse() * mine)
			local at = who.root.CFrame
			for i, p in needles do p.CFrame = at * CFrame.new((i * 2 - 3) * 0.16, 0.5, -1.15) * A(rad(-34), 0, rad((i * 2 - 3) * (34 + sin(t * 7) * 6))) end
		end)
		who.pose(function(t)
			local s = sin(t * 7) * 0.08
			who.bend("RightShoulder", A(0.7 + s, 0, -0.2)) who.bend("LeftShoulder", A(0.7 - s, 0, 0.2)) who.bend("RightElbow", A(0.9, 0, 0)) who.bend("LeftElbow", A(0.9, 0, 0))
			who.bend("Neck", A(-0.12 + 0.2 * smooth((t - 22) / 0.7), 0, 0.22 * smooth((t - 22) / 0.7)))
		end)
	end
	f.loop("fire", 0.45)
	f.black(false, 1.2)
	for i = 0, 26 do task.delay(i * 0.45, function() if f.folder.Parent then f.sound("tap", 0.22, 2.1 + (i % 2) * 0.2, 0.15) end end) end
	f.shot(function(t) -- round the chair, slowly
		local u = smooth(t / 8.6)
		local a_ = rad(26 + 150 * u)
		local d = 8.4 - u * 4.4
		return CFrame.lookAt(HOME + V(sin(a_) * d, 5.4 - u * 0.5, -3.2 + cos(a_) * d), HOME + V(0, 4.3 + u * 0.5, -3.3)), 50 - u * 8
	end)
	f.at(15) f.say("Grandma (tannoy)", "And here's tonight's caller... our lucky, LUCKY winner!", 4.4)
	f.at(22.4) f.sound("stab", 0.4, 0.8)
	f.say("You", "Eyes down, dears.", 2.6, "wrong")
	f.at(25.4) f.black(true, 0.1)
	f.at(26.2)
end
---------------------------------------------------------------- QUIET AS MICE: she never heard a thing
function E.quiet(f, a)
	local X, Y, Z = -20, -44, 44
	local thing = caged(f, a.thing)
	local her = thing and thing.model
	if thing then thing.still("hark") end
	f.mood("subDark")
	f.lamp(P(X - 8, Y + 9, Z - 8), P(X, Y, Z), FIRELIGHT, 0.9, 30, 60)
	f.black(false, 1)
	f.dolly(4.8, V(X - 13, Y + 5.4, Z - 14), V(X, Y + 3.4, Z), V(X - 9, Y + 4, Z - 10), V(X - 1, Y + 2.8, Z - 1), 48, 42)
	f.at(0.9) f.say("The Thing", "...Dears? Are you still there?", 3.2, "whisper", her)
	-- upstairs, on the very tips of your toes
	f.at(4.8)
	f.mood("houseNight")
	f.lamp(P(-14, 11, -41), P(0, 1, -30), MOON, 2, 34, 70)
	f.lamp(P(12, 11, -41), P(0, 1, -27), MOON, 1.4, 34, 70)
	local kids, oops = {}, 9.7
	for i, p in f.list do
		if i > 4 then break end
		local k = f.kid(p)
		if not k then continue end
		table.insert(kids, k)
		local x = (i % 2) * 2 - 1
		k.put(P(x, 0, -20 + i * 2), P(x, 0, -44))
		k.go({ P(x, 0, -32.6 + i * 2) }, 2.6, 4.8)
		local reach, head = { Film.arm(k.model, "Right"), Film.arm(k.model, "Left") }, k.model:FindFirstChild("Head")
		k.pose(function(t)
			if t > 21 then return end
			local walking = t < oops
			local s = walking and sin(t * 5.2 + i) or 0
			local shock = smooth((t - oops) / 0.15)
			k.bend("Waist", A(-0.3 + shock * 0.2, 0, s * 0.06))
			k.bend("RightShoulder", A(0.5, 0, 0.9 + s * 0.2)) k.bend("LeftShoulder", A(0.5, 0, -0.9 + s * 0.2)) -- arms out...
			k.bend("RightHip", A(walking and math.max(0, s) * 0.45 or 0, 0, 0)) k.bend("LeftHip", A(walking and math.max(0, -s) * 0.45 or 0, 0, 0))
			k.bend("RightKnee", A(walking and -math.max(0, s) * 0.6 or 0, 0, 0)) k.bend("LeftKnee", A(walking and -math.max(0, -s) * 0.6 or 0, 0, 0))
			k.bend("Neck", A(0.12, not walking and sin(t * 1.4 + i) * 0.3 or 0, 0))
			if shock > 0 and head then for n, m in { 1, -1 } do reach[n](head.CFrame:PointToWorldSpace(V(m * 0.34, -0.42, -0.74) * head.Size.Y / 1.2), V(m, -0.8, 0), shock, head.CFrame:VectorToWorldSpace(V(-m, 0.25, 0))) end end -- ...then both hands over your mouth
		end)
	end
	f.dolly(5, V(-5.4, 1.5, -37.5), V(0, 2.2, -24), V(-4.6, 1.8, -39.5), V(0, 2.4, -29.4), 52, 46)
	f.at(5.6) f.say("You", "Shhhhhh!", 1.8, "whisper")
	f.at(oops) f.sound("floorCreak", 1.5) f.sound("floorCreak", 1.2, 0.7)
	f.at(10.5)
	f.mood("subDark")
	if thing then thing.still("run", -2.2, -2.6) end
	f.sound("stab", 0.7)
	f.shot(facing(thing, 5, 0.5, 0.6, 40, 0.06))
	f.say("The Thing", "WHO'S THAT?!", 1.9, "shout", her)
	f.at(12.6)
	f.mood("houseNight")
	local beat = f.loop("heartbeat", 0.9, 1.1)
	f.shot(function(t) return look(-1.4 + t * 0.08, 2.7, -37.4 + t * 0.12, 0.4, 2.7, -30), 40 - t end)
	f.at(15.4) f.say("You", "...Miaow?", 1.8, "whisper")
	f.at(17.4)
	f.mood("subDark")
	if thing then thing.still("hark", -2.2, -2.6) end
	f.quiet(beat, 1)
	f.shot(facing(thing, 6, 0.8, -1.2, 42))
	f.at(18.8) f.say("The Thing", "Oh. It's only Tibbles.", 2.6, "whisper", her)
	-- and OUT
	f.at(21.4)
	f.mood("yardDark")
	for i, k in kids do
		local x = (i % 2) * 2 - 1
		k.pose(nil)
		k.put(P(x, 0.15, -38 + i * 1.8), P(x, 0, -60))
		k.go({ P(x, 0.15, -48), P(6, 0, -64), P(16.4, 0, -84) }, 17, 21.4)
	end
	f.loop("engine", 0.4, 1)
	f.dolly(3.8, V(8.5, 2.2, -72), V(0, 3, -46), V(9.5, 2.6, -76), V(7, 2.4, -62), 56, 52)
	f.at(21.6) f.say("You", "GO! GO GO GO GO!", 2.6, "shout")
	f.at(24.8) f.sound("horn", 0.5, 0.95) f.black(true, 0.5)
	f.at(25.6)
end

---------------------------------------------------------------- GOOD AS NEW: she can see again
function E.mended(f, a)
	local X, Y, Z = -71.4, -44, 22
	local function q(x, y, z) return V(X + x, Y + y, Z + z) end
	local gran = f.actor(a.gran)
	local g = gran and gran.model
	if gran then g:SetAttribute("Face", "kind") gran.put(P(X, Y, Z), P(0, Y, Z)) end
	f.mood("feast")
	local folk = {}
	for _, c in map.MatchStuff:GetChildren() do if c:GetAttribute("SitStyle") and not c:GetAttribute("OnCoach") and c:FindFirstChild("HumanoidRootPart") and c.HumanoidRootPart.Position.Y < O.Y - 30 then table.insert(folk, c) c:SetAttribute("SitStyle", "still") c:SetAttribute("LookAtPos", P(X, Y + 6, Z)) end end
	f.lamp(P(X + 10, Y + 9.5, Z + 4), P(X, Y + 5, Z), rgb(255, 214, 170), 1.4, 28, 60)
	f.black(false, 1.2)
	f.dolly(5.8, q(34, 7.6, 1), q(4, 5, 0), q(16, 6.4, 0.6), q(0, 5.6, 0), 48, 44)
	f.at(1) f.say("Grandma", "Oh. Oh, LOOK at you all. You're still in your coats.", 4.6, nil, g)
	f.at(5.9)
	f.shot(function(t) return CFrame.lookAt(P(X + 5.4 - t * 0.16, Y + 5.9, Z + 1.2), P(X, Y + 6.2, Z)), 34 end)
	f.at(6) f.say("Grandma", "I only wanted somebody to stay for one more game. And I couldn't see. I couldn't SEE what I'd done.", 6.2, "scared", g)
	-- one last number
	f.at(12.4)
	local ball = piece(f, Vector3.one * 0.62, CFrame.new(P(X + 1.95, Y + 5.1, Z - 0.7)), rgb(238, 226, 190), M.SmoothPlastic, Enum.PartType.Ball)
	for _, face in { Enum.NormalId.Right, Enum.NormalId.Front } do
		local sg = make("SurfaceGui", { Face = face, SizingMode = Enum.SurfaceGuiSizingMode.FixedSize, CanvasSize = Vector2.new(100, 100), LightInfluence = 0.6 }, ball)
		make("TextLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "32", TextScaled = true, TextColor3 = rgb(150, 30, 30), FontFace = Font.new("rbxasset://fonts/families/RomanAntique.json") }, sg)
	end
	if gran then
		local arm = Film.arm(g, "Left")
		gran.pose(function(t) if t < 21 then arm(P(X + 1.7, Y + 4.75 + sin(t) * 0.05, Z - 0.75), V(0, -0.6, -1), smooth((t - 12.2) / 0.6), V(1, 0.3, 0)) end end)
	end
	f.dolly(4.4, q(7.4, 5, -2.6), q(1, 5, 0), q(5.8, 5.2, -1.8), q(1, 5.3, 0), 40, 36)
	f.at(12.6) f.say("Grandma", "Eyes down, my loves. Last number of the night.", 3.8, nil, g)
	f.at(16.8)
	f.shot(function(t) return CFrame.lookAt(P(X + 5, Y + 5.4, Z - 1.2), P(X + 0.8, Y + 5.6, Z)), 30 end)
	f.at(17) f.say("Grandma", "Thirty-two. That's me.", 3, "whisper", g)
	-- they all get to go home
	f.at(20.4)
	ball:Destroy()
	f.dolly(6.6, q(4, 7.4, 0), q(40, 3.6, 0), q(1.5, 8.2, 0), q(40, 4, 0), 58, 52)
	f.say("Everybody on the coach", "HOUSE.", 2)
	f.sound("bell", 0.7, 0.8, 3)
	local lit = {}
	for i, c in folk do
		local root = c.HumanoidRootPart
		local mote = make("Part", { Name = "Soul", Shape = Enum.PartType.Ball, Size = Vector3.one * 0.5, Color = rgb(255, 232, 180), Material = M.Neon, Anchored = true, CanCollide = false, CanQuery = false, Transparency = 1, Position = root.Position }, f.folder)
		local l = make("PointLight", { Color = rgb(255, 222, 160), Range = 9, Brightness = 0, Shadows = false }, mote)
		lit[i] = { c = c, mote = mote, l = l, at = root.Position, t0 = 21.6 + (i % 9) * 0.45 }
	end
	table.insert(f.every, function(t)
		for i, s in lit do
			local u = math.clamp((t - s.t0) / 1.3, 0, 1)
			if u <= 0 then continue end
			if u < 1 or not s.done then s.done = u >= 1 for _, p in s.c:GetDescendants() do if p:IsA("BasePart") then p.LocalTransparencyModifier = u end end end
			local up = math.max(0, t - s.t0 - 0.4)
			s.mote.Transparency = 1 - math.min(1, up * 2) + math.clamp((up - 3) / 2, 0, 1)
			s.mote.Position = s.at + V(sin(t * 1.3 + i) * 0.5, 0.8 + up * 1.9, cos(t * 1.1 + i) * 0.5)
			s.l.Brightness = math.min(1, up * 2) * 1.1
		end
	end)
	f.at(23) f.say("Grandma", "Go on, then. Home time.", 3, nil, g)
	f.at(27) f.black(true, 0.6)
	-- morning
	f.at(28)
	local was = Lighting.ClockTime
	f.tidy(function() Lighting.ClockTime = was end)
	Lighting.ClockTime = 6.4
	f.mood("dawn", "yard")
	for i, p in f.list do
		if i > 4 then break end
		local k = f.kid(p)
		if k then k.put(P(-3.4 + i * 1.9, 0, -84 + (i % 2)), P(0, 0, -44)) if i == 1 then k.pose(function(t) if t > 32 then k.bend("RightShoulder", A(2.7, 0, 0.3 + sin(t * 6) * 0.25)) end end) end end
	end
	if gran then
		gran.pose(nil)
		gran.put(P(0, 17, -41.6), P(0, 17, -60))
		gran.pose(function(t) if t > 32.6 then gran.bend("LeftShoulder", A(2.6, 0, -0.2 + sin(t * 4.4) * 0.22)) gran.bend("LeftElbow", A(0.4, 0, 0)) end end)
	end
	f.lamp(P(-3, 27, -48), P(0, 22.6, -41.6), rgb(255, 226, 190), 1.6, 20, 60)
	f.black(false, 1.4)
	f.dolly(5, V(1.6, 3, -95), V(0, 8, -44), V(1, 3.6, -91), V(0, 12, -44), 52, 44)
	f.at(28.8) f.say("You", "Is that... the SUN?", 2.6)
	f.at(33)
	f.shot(function(t) return look(0, 18.6 + t * 0.15, -62 + t * 0.6, 0, 22.6, -44), 32 - t end) -- the window over the front door
	f.at(33.2) f.say("Grandma", "Night night, loves.", 2.8, "whisper", g)
	f.at(36.2) f.black(true, 0.9)
	f.at(37.2)
end
---------------------------------------------------------------- HOUSE! (you beat TORMENT)
function E.house(f, a)
	local r = ride(f, 54)
	r.engine.PlaybackSpeed = 1.15
	f.black(false, 0.6)
	local thing = a.thing and f.actor(a.thing)
	local her = thing and thing.model
	if thing then
		thing.viaAt = true
		her:SetAttribute("Crawl", true) her:SetAttribute("Ceil", nil) her:SetAttribute("LookAway", true)
		thing.put(BUS + V(1, 0, 104), BUS)
		her:SetAttribute("State", "run") her:SetAttribute("Hunting", true)
	end
	f.shot(function(t) return onBus(8.4 - t * 0.3, 3.4, 27 + t * 1.6, -0.4, 5, 3), 52 end)
	f.at(0.5) f.say("Clive", "Seatbelts! What do you MEAN there aren't any?!", 2.8, "shout")
	-- something's on the road behind you
	f.at(3.5)
	f.sound("scream", 0.7)
	f.lamp(BUS + V(0, 5, 19), BUS + V(0, 1, 52), RED, 3, 60, 90)
	f.lamp(BUS + V(-10, 16, 40), BUS + V(1, 2, 44), MOON, 1.6, 60, 90)
	if thing then thing.go({ BUS + V(0.4, 0, 27) }, 19, 3.2) end
	f.shot(function(t) return onBus(-3.4, 3.4 + noise(t * 9) * 0.1, 18.6, 0.6, 2.8, 58 - t * 7) * A(0, 0, noise(t * 6, 4) * 0.04), 54 end)
	f.at(4) f.say("You", "SHE'S ON THE ROAD! SHE'S ON THE ROAD!", 2.8, "shout")
	f.at(7.3)
	if thing then thing.gone() end
	f.sound("door", 1.5, 0.6) f.sound("gavel", 1.2, 0.5) f.shake(1.3, 0.7)
	f.shot(function(t) return onBus(0.3, 6.1, -11.6 + t * 0.2, -0.2, 6.4, 6) * A(0, 0, noise(t * 7, 2) * 0.03), 54 end)
	table.insert(f.bends, function(t) if t > 7.3 and t < 14.4 then for i, bend in r.bend do bend("Neck", A(0.6 * smooth((t - 7.4) / 0.3), sin(t * 2 + i) * 0.2, 0)) end end end)
	for i = 0, 3 do task.delay(0.8 + i * 0.75, function() if f.folder.Parent then f.sound("gavel", 1, 0.45 + i * 0.03) f.sound("bones", 0.6, 1.1, 0.4) f.shake(0.7, 0.35) r.bus.lights(false) task.wait(0.09) r.bus.lights(true) end end) end
	f.at(8.2) f.say("Clive", "...That's not luggage.", 2.4, "scared")
	-- down over the windscreen, upside down
	f.at(11.2)
	local face = a.thing and f.actor(a.thing)
	if face then
		face.model:SetAttribute("Crawl", nil) face.model:SetAttribute("Ceil", nil) face.model:SetAttribute("LookAway", nil)
		face.play("thingIdle")
		table.insert(f.every, function(t)
			local down = smooth((t - 11.2) / 0.35) - smooth((t - 25) / 1.2)
			face.root.CFrame = CFrame.lookAlong(BUS + V(-1.9 + noise(t * 0.8) * 0.3, 12.4 - 4.9 * down, -18.9), V(0.05, 0, 1)) * A(0, 0, math.pi + noise(t * 1.1, 5) * 0.12)
		end)
		face.pose(function(t) face.bend("RightShoulder", A(1.9, 0, 0.5)) face.bend("LeftShoulder", A(1.9, 0, -0.5)) face.bend("Neck", A(0.1, 0, sin(t * 0.9) * 0.25)) end)
	end
	f.lamp(BUS + V(-1.4, 7.6, -13.6), BUS + V(-1.9, 6.4, -19.4), rgb(255, 220, 190), 1.6, 14, 80)
	f.sound("stinger", 0.9)
	f.shot(function(t) return onBus(-1.2, 6.4, -9 - t * 0.5, -1.9, 6.3, -19), 48 - t * 2 end)
	f.at(12.2) f.say("The Thing", "Tickets, please.", 2.4, "whisper", face and face.model)
	-- hang on
	f.at(15)
	local kid = r.bus.kids[1]
	local card = piece(f, V(0.9, 1.1, 0.05), CFrame.new(BUS), rgb(244, 236, 214), M.Cardboard)
	for i = 0, 14 do local x, y = i % 5, i // 5 local sq = piece(f, V(0.12, 0.16, 0.02), CFrame.new(BUS), i % 2 == 0 and rgb(200, 40, 46) or rgb(210, 196, 160)) sq.Name = "S" .. (x * 0.16 - 0.32) .. "," .. (0.24 - y * 0.24) end
	table.insert(f.bends, function(t) if t > 15 and t < 25 and r.bend[1] then local u = smooth((t - 15.4) / 0.6) + smooth((t - 18.7) / 0.2) r.bend[1]("RightShoulder", A(0.9 * u + 0.5, 0, 0.1)) r.bend[1]("RightElbow", A(1.2 - u * 0.4, 0, 0)) r.bend[1]("Neck", A(-0.2 + 0.25 * smooth((t - 18.7) / 0.2), 0, 0)) end end)
	table.insert(f.every, function(t)
		local hand = kid and kid:FindFirstChild("RightHand")
		if not hand then return end
		local cf = CFrame.lookAlong(hand.Position + V(-0.1, 0.5, -0.1), V(-0.4, 0.1, -1))
		card.CFrame = cf
		for _, p in f.folder:GetChildren() do local x, y = p.Name:match("^S(%-?[%d%.]+),(%-?[%d%.]+)") if x then p.CFrame = cf * CFrame.new(-tonumber(x), tonumber(y), -0.03) end end
	end)
	f.shot(function(t) return onBus(0.5, 6.1, -12.4 + t * 0.12, 2.2, 5.8, -8.2), 44 - t end)
	f.at(15.2) f.say("You", "Hang on. Thirty-two. I've GOT thirty-two! That's a full... That's...", 3.4)
	f.at(18.8)
	f.word("HOUSE!", 2.6) f.say("You", "HOUSE!", 2, "shout")
	f.sound("bell", 1, 1, 3) f.sound("gong", 0.6, 1.3, 3) f.shake(0.8, 0.6) f.flash(1)
	for i = 1, 60 do
		local c = piece(f, V(0.12, 0.02, 0.2), CFrame.new(BUS + V(sin(i * 7) * 3, 8, -9 + cos(i * 5) * 3)) * A(i, i * 2, i), Color3.fromHSV(i * 0.137 % 1, 0.7, 1))
		c.Anchored = false c.AssemblyLinearVelocity = V(sin(i * 3) * 4, 2 + i % 4, cos(i * 4) * 4) c.AssemblyAngularVelocity = V(i % 7 * 3, i % 5 * 4, 3)
	end
	-- you could hear a pin drop
	f.at(21.6)
	f.sound("squeal", 0.6, 0.7, 1.5)
	table.insert(f.every, function(_, dt) r.speed = math.max(0, r.speed - 34 * dt) end)
	f.quiet(r.engine, 2)
	f.shot(function(t) return onBus(-1.6, 6.4, -12.4 - t * 0.15, -1.9, 6.4, -19), 42 end)
	f.at(22.4) f.say("The Thing", "...What did you say?", 2.4, "whisper", face and face.model)
	f.at(26.4)
	if face then face.gone() end
	local gran = a.gran and f.actor(a.gran)
	if gran then
		gran.model:SetAttribute("Face", "kind")
		gran.put(BUS + V(-0.8, 0.1, -33), BUS)
		gran.play("granIdle")
		gran.pose(function(t) local c = 0.5 + 0.5 * math.abs(sin(t * 7)) gran.bend("RightShoulder", A(1, 0, -0.1 - c * 0.25)) gran.bend("LeftShoulder", A(1, 0, 0.1 + c * 0.25)) gran.bend("RightElbow", A(0.7, 0, 0)) gran.bend("LeftElbow", A(0.7, 0, 0)) end)
	end
	f.lamp(BUS + V(-2.9, 3, -17.6), BUS + V(-1, 3.6, -33), rgb(255, 240, 206), 1.1, 34, 60) f.lamp(BUS + V(2.9, 3, -17.6), BUS + V(-1, 3.6, -33), rgb(255, 240, 206), 1.1, 34, 60)
	f.shot(function(t) return onBus(3.4 - t * 0.2, 4.6, -22.4 - t * 0.2, -0.9, 5.2, -33), 44 - t end)
	f.at(26.6) f.say("Grandma", "Well PLAYED, dear! Oh, well played! Nobody's EVER...", 4.2, "happy", gran and gran.model)
	f.at(31)
	if gran then gran.pose(nil) gran.go({ BUS + V(-14, 0, -40) }, 6.5, 31.6) end
	f.at(31.1) f.say("Grandma", "I'd better go and count the balls.", 2.8, nil, gran and gran.model)
	f.at(34)
	r.bus.turn = 1
	f.shot(function(t) return r.driver(t, 0.1), 44 end)
	f.at(34.1) f.say("Clive", "...Same time next Friday?", 1.9, nil, r.bus.driver)
	f.at(36.1) f.shot(function(t) return r.aisle(t), 46 end)
	f.say("You", "NO!", 1.4, "shout")
	f.at(37.5) f.black(true, 0.25)
	f.at(38)
end

---------------------------------------------------------------- THE SACRIFICE
function E.sacrifice(f, a)
	local k = a.holder and f.kid(a.holder)
	if k then
		k.put(P(LEVER.X + 1.9, LEVER.Y, LEVER.Z), P(0, LEVER.Y, LEVER.Z))
		local reach = { Film.arm(k.model, "Right"), Film.arm(k.model, "Left") }
		k.pose(function(t)
			local s = sin(t * 31) * 0.03
			local calm = smooth((t - 13.6) / 0.4)
			k.bend("Waist", A(-0.3 + s, 0, 0)) k.bend("Neck", A(0.1 + calm * 0.16, (1 - calm) * sin(t * 2.2) * 0.25, s))
			for n, m in { 1, -1 } do reach[n](P(LEVER.X + 0.5, LEVER.Y + 3.7 + s, LEVER.Z + m * 0.35), V(0.4, -0.5, m), 1, V(-1, 0.4, 0)) end
		end)
	end
	local thing = caged(f, a.thing)
	if thing then thing.thrash() end
	f.mood("subDark")
	f.lamp(P(-29, -37, 39), P(-36.5, -42, 44), FIRELIGHT, 1.3, 20, 70) f.lamp(P(-28, -35, 36), O + CAGE, FIRELIGHT, 0.9, 30, 60)
	dust(f, P(-30, -31, 42), 24, 12)
	f.black(false, 0.4)
	for i = 0, 7 do task.delay(i * 0.7, function() if f.folder.Parent and f.t() < 10 then f.sound("gavel", 0.6, 0.5) f.shake(0.4, 0.4) end end) end
	f.shot(function(t) return look(-30.4 - t * 0.14, -41.5, 40.8, -36.4, -41.4, 44), 46 - t * 0.6 end)
	f.at(0.5) f.say("Mr Whitlock (radio)", "LET GO! You can still make it!", 2.5, "shout")
	f.at(3.3) f.say("You", "If I let go, she's OUT!", 2.3, "shout")
	-- the ones who got away
	f.at(6)
	f.mood("yardDark")
	local n = 0
	for _, p in f.list do
		if p == a.holder or n >= 3 then continue end
		n += 1
		local o = f.kid(p)
		if o then o.put(P(14 - n * 2.1, 0, -85 + (n % 2) * 1.4), P(0, 0, -44)) o.pose(function(t) o.bend("Neck", A(0.12, 0, sin(t + n) * 0.08)) end) end
	end
	f.lamp(P(8, 9, -96), P(11, 2, -84), MOON, 1.3, 26, 60)
	f.shot(function(t) return look(14.5 - t * 0.2, 3, -92.5, 9, 4.4, -70), 50 end)
	f.at(6.2) f.say("Clive", "That's your mate holding the door for YOU. Don't you dare waste it.", 3.6, "scared")
	-- she's stopped shouting
	f.at(10)
	f.mood("subDark")
	if thing then thing.still("sniff", -2.4, -0.6) end
	f.shot(facing(thing, 5.4, 0.5, 0.8, 40))
	f.at(10.2) f.say("The Thing", "You're a brave one, dear. The brave ones... keep for longer.", 3.4, "whisper", thing and thing.model)
	f.at(13.8)
	f.shot(function(t) return look(-32.6 - t * 0.1, -41.1, 42.6, -36.1, -41.1, 44), 34 end)
	f.at(14) f.say("You", "Eyes down, Grandma.", 1.8)
	f.at(16)
	f.sound("door", 1.6, 0.5) f.sound("thunder", 1) f.sound("splinter", 1, 0.6) f.shake(1.6, 0.8)
	f.black(true, 0.05)
	f.at(17.6)
end

---------------------------------------------------------------- BURN IT DOWN
function E.burn(f, a)
	local thing = caged(f, a.thing)
	if thing then thing.thrash() end
	f.mood("subDark")
	for i = 0, 5 do -- (behind her, and a little one at each side)
		local way = rad(49.6 + (i - 2.5) * 38)
		local at = O + CAGE + V(sin(way) * 5.4, 0.4, cos(way) * 5.4)
		local p = piece(f, Vector3.one, CFrame.new(at), rgb(0, 0, 0)) p.Transparency = 1
		make("Fire", { Size = (i == 0 or i == 5) and 5 or 11, Heat = 10 }, p)
	end
	local blaze = f.lamp(O + CAGE + V(-3, 2, -7), nil, rgb(255, 140, 50), 3, 34)
	table.insert(f.every, function(t) blaze.Brightness = 2.6 + noise(t * 9) * 1.6 end)
	f.loop("fire", 1.2, 0.9)
	dust(f, P(-20, -28, 40), 22, 9)
	f.black(false, 0.4)
	f.shot(function(t) return look(-32.4 + t * 0.4, -39.8, 31.4 + t * 0.3, -20, -39.6, 44) * A(0, 0, noise(t * 7) * 0.03), 48 end)
	f.at(0.3) f.sound("scream", 0.8)
	f.at(1) f.say("The Thing", "NO! I haven't FINISHED! It's not HOUSE yet!", 3.2, "shout", thing and thing.model)
	-- and then she stops, and it isn't her any more. It's a girl of nineteen
	f.at(4.6)
	local girl = f.kid(nil, { skin = "skin_jam", hair = 2, hairColour = 3, tone = 2, Head = "head_daisy", Back = false })
	if girl then
		girl.model:ScaleTo(1.42)
		girl.foot *= 1.42
		girl.pose(function(t) girl.bend("Neck", A(0.1, sin(t * 0.7) * 0.1, 0)) if t > 14.6 then girl.bend("RightShoulder", A(2.7, 0, 0.3 + sin(t * 5) * 0.25)) end end)
	end
	if thing then thing.still("sniff", -1.4, -1.6) end
	for i = 1, 5 do
		local on = i % 2 == 1
		if girl then girl.put(on and O + CAGE + V(-1.4, 0, -1.6) or P(-20, -120, 44), P(-32, -44, 32)) end
		if thing then f.hide(thing.model, not on and false or nil) end
		f.sound("static", 0.4, 1.4, 0.15)
		f.wait(0.24)
	end
	if thing then thing.gone() thing = nil end
	f.lamp(P(-27, -39, 37), P(-21.4, -41, 42.4), rgb(255, 196, 140), 0.8, 14, 60)
	f.dolly(4, V(-28.4, -40.6, 35.6), V(-21.4, -40.6, 42.4), V(-26.4, -40.5, 37.6), V(-21.4, -40.4, 42.4), 40, 34)
	f.at(6) f.say("Grandma", "Oh... it's WARM. Thank you, loves.", 3.4, "whisper", nil)
	f.at(9.6) f.black(true, 0.3)
	-- outside
	f.at(10.2)
	f.mood("yardDark")
	for i, x in { -36, -18, 0, 18, 36 } do
		local l = f.lamp(P(x, 24, -47), nil, rgb(255, 130, 40), 3, 22)
		piece(f, V(5.6, 6.6, 0.2), CFrame.new(P(x, 24.3, -44.75)), rgb(255, 74, 10), M.Neon).Transparency = 0.2
		table.insert(f.every, function(t) l.Brightness = 2.4 + noise(t * 8, i) * 2 end)
	end
	for _, x in { -26, -14, 14, 26 } do piece(f, V(5.2, 6.4, 0.2), CFrame.new(P(x, 7.6, -44.75)), rgb(255, 84, 14), M.Neon).Transparency = 0.5 end
	for i, x in { -7, 0.5, 8 } do local p = piece(f, Vector3.one, CFrame.new(P(x, 0.4, -27 - i)), rgb(0, 0, 0)) p.Transparency = 1 make("Fire", { Size = 14, Heat = 12 }, p) end
	local embers = piece(f, V(80, 1, 6), CFrame.new(P(0, 30, -46)), rgb(0, 0, 0)) embers.Transparency = 1
	make("ParticleEmitter", { Color = ColorSequence.new(rgb(255, 170, 60), rgb(255, 60, 20)), LightEmission = 1, Size = NumberSequence.new(0.28, 0), Lifetime = NumberRange.new(2, 4.5), Rate = 130, Speed = NumberRange.new(6, 15), SpreadAngle = Vector2.new(30, 30), Acceleration = V(2, 3, -2) }, embers)
	f.lamp(P(0, 20, -56), P(0, 0, -90), rgb(255, 150, 70), 2, 70, 90)
	for i, p in f.list do
		if i > 4 then break end
		local k = f.kid(p)
		if k then k.put(P(-3.4 + i * 1.9, 0, -88 + (i % 2)), P(0, 0, -44)) k.pose(function(t) k.bend("LeftShoulder", A(0.1, 0, -0.35)) k.bend("RightShoulder", A(0.1, 0, 0.35)) k.bend("Neck", A(0.14, 0, sin(t + i) * 0.06)) end) end
	end
	if girl then girl.put(P(0, 0.15, -47), P(0, 0, -88)) end
	f.lamp(P(-2, 2, -55), P(0, 3, -47), rgb(255, 206, 150), 0.35, 14, 60)
	f.black(false, 0.6)
	f.dolly(4.4, V(0.8, 3, -99), V(0, 10, -44), V(0.6, 3.2, -96), V(0, 9, -44), 56, 52)
	f.at(10.8) f.say("Mr Whitlock (radio)", "It's all going up. Ninety-odd years of it.", 3.2, "whisper")
	f.at(14.6)
	f.shot(function(t) return look(1.4, 3.4, -58 + t * 0.5, 0, 3.5, -47), 38 - t end)
	f.at(15) f.say("Grandma", "Night night.", 2, "whisper", nil)
	f.at(17)
	if girl then -- she goes up with the sparks
		local at = piece(f, V(1.6, 4, 1.6), CFrame.new(P(0, 2.4, -47)), rgb(0, 0, 0)) at.Transparency = 1
		make("ParticleEmitter", { Color = ColorSequence.new(rgb(255, 224, 150)), LightEmission = 1, Brightness = 4, Size = NumberSequence.new(0.34, 0), Lifetime = NumberRange.new(1, 2.4), Rate = 0, Speed = NumberRange.new(3, 9), SpreadAngle = Vector2.new(60, 60), Acceleration = V(0, 5, 0) }, at):Emit(260)
		girl.gone()
	end
	f.at(18.8) f.black(true, 0.8)
	f.at(19.8)
end

---------------------------------------------------------------- JOIN THE FAMILY
function E.family(f, a)
	local X, Y, Z = -7.9, -44, 22
	f.mood("feast")
	for _, c in map.MatchStuff:GetChildren() do if c:GetAttribute("SitStyle") and not c:GetAttribute("OnCoach") then c:SetAttribute("SitStyle", "still") c:SetAttribute("LookAtPos", P(X, Y + 4, Z)) end end
	local sitters = {}
	for i, p in a.sitters or {} do
		if i > 4 then break end
		f.hide(p.Character)
		local k = f.kid(p)
		if not k then continue end
		sitters[i] = k
		k.play(nil)
		if i == 1 then Film.sit(k.model, P(X, Y + 1.86, Z), V(-1, 0, 0)) else k.put(P(X + 2.6, Y, Z + (i - 3) * 2.4), P(X - 10, Y, Z)) k.play(507766388) end
		k.pose(function(t)
			local up = smooth((t - 9.6) / 0.5)
			k.bend("Neck", A(-0.55 + up * 0.62, 0, up * 0.26 * (i % 2 * 2 - 1)))
			if i == 1 then k.bend("RightShoulder", A(0.75, 0, -0.2)) k.bend("LeftShoulder", A(0.75, 0, 0.2)) k.bend("RightElbow", A(0.7, 0, 0)) k.bend("LeftElbow", A(0.7, 0, 0)) end
		end)
	end
	f.lamp(P(X - 9, Y + 9, Z - 5), P(X, Y + 3, Z), FIRELIGHT, 1.4, 26, 60)
	f.black(false, 1)
	f.dolly(5, V(X - 30, Y + 7.6, Z), V(X, Y + 3.4, Z), V(X - 13, Y + 6, Z), V(X, Y + 3.6, Z), 46, 44)
	f.at(0.8) f.say("The Thing", "There. That's EVERYBODY.", 3.2, "whisper")
	f.at(5)
	f.shot(function(t) return look(X - 4.6 + t * 0.12, Y + 4.4, Z - 1.6, X, Y + 4.1, Z), 38 - t * 0.6 end)
	f.at(5.2) f.say("The Thing", "Aren't you going to say hello to your cousins?", 3.6, "whisper")
	f.at(9.4)
	for _, k in sitters do blank(k.model) end
	f.sound("stab", 0.5, 0.7)
	f.at(10.2) f.say("You", "Eyes down.", 2.2, "wrong")
	f.at(12.4)
	for _, c in map.MatchStuff:GetChildren() do if c:GetAttribute("SitStyle") and not c:GetAttribute("OnCoach") then c:SetAttribute("SitStyle", "clap") c:SetAttribute("LookAtPos", nil) end end
	f.dolly(4.6, V(X - 16, Y + 7, Z), V(X, Y + 3.8, Z), V(X - 46, Y + 9.4, Z), V(X, Y + 3, Z), 46, 56)
	f.say("Everybody on the coach", "HOUSE!", 2.4)
	f.sound("gong", 0.7, 0.7, 4)
	f.at(16.6) f.black(true, 0.1) f.sound("snap", 0.8, 0.6)
	f.at(17.6)
end
return E
