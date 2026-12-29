-- THE MINIGAMES. Each one gets a little 3D set (in ReplicatedStorage.GrandmaSets) and a "bench" called s to play it on.
-- The bench does the camera, the pointer and the grabbing, and lives in GrandmaTasks. The server decides if an answer is right.
local V = Vector3.new
local FLAT = V(1, 0, 1)
local FACE = V(0, 0, 1) -- a drag plane facing the camera
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end
local function wrap(d) return (d + 180) % 360 - 180 end
local function angleOf(p, c) return math.deg(math.atan2(p.Y - c.Y, p.X - c.X)) end
local function shuffled(n)
	local t = {}
	for i = 1, n do t[i] = i end
	for i = n, 2, -1 do local j = math.random(1, i) t[i], t[j] = t[j], t[i] end
	return t
end
local games = {}

---------------------------------------------------------------- TEA: pour to the gold line, put the right thing in, ring the bell
function games.tea(s, show)
	local C = V(0, 1.42, 0.8) -- the middle of the cup
	local TEA, MILKY = rgb(112, 58, 22), rgb(206, 164, 116)
	local tea, kettle, jug = s.set.Tea, s.set.Kettle, s.set.Jug
	local home = { [kettle] = s.home(kettle), [jug] = s.home(jug) }
	local pose = { [kettle] = CFrame.new(1.6, 4.3, 0.8) * CFrame.Angles(0, 0, math.rad(40)), [jug] = CFrame.new(-1.23, 3.3, 0.8) * CFrame.Angles(0, 0, math.rad(-55)) }
	local tip = { [kettle] = V(-1.57, 0.46, 0), [jug] = V(0.69, 0.9, 0) }
	local level, milk, sugar, lemon, pouring, rate = 0, 0, 0, 0, nil, 0
	s.words(s.set.Note, show.note)
	local stream = s.part({ Shape = Enum.PartType.Cylinder, Size = V(1, 0.16, 0.16), Transparency = 1, Material = Enum.Material.SmoothPlastic, Reflectance = 0.05 })
	local pour = s.loop("pour")
	local cubes, slices, floating = {}, {}, {}
	for i = 1, 6 do cubes[i] = s.set["Cube" .. i] end
	for i = 1, 3 do slices[i] = s.set["Lemon" .. i] end
	local homes = {}
	for _, l in { cubes, slices } do for _, o in l do homes[o] = s.home(o) end end

	local function surface(l)
		local y = -1.12 + l * 1.38
		return C.Y + y, 2 * math.sqrt(math.max(0.02, 1.18 ^ 2 - y ^ 2))
	end
	local function empty()
		level, milk, sugar, lemon = 0, 0, 0, 0
		floating = {}
		for o, cf in homes do s.show(o, true) s.ease(o, cf, 9) end
	end
	for name, thing in { Kettle = kettle, Jug = jug } do
		s.grab(name, {
			glow = thing,
			down = function() pouring, rate = thing, 0 s.ease(thing, pose[thing], 8) end,
			up = function() if pouring == thing then pouring = nil end s.ease(thing, home[thing], 7) if thing == kettle and level > 0.7 and level < 1 then s.sound("clink", 0.35, 1.2) end end,
		})
	end
	-- pick one up and drop it in the cup
	local function carry(name, pile, landed)
		local held
		s.grab(name, {
			at = V(0, 2.3, 0), normal = V(0, 1, 0),
			glow = function() for i = #pile, 1, -1 do if homes[pile[i]] and not floating[pile[i]] and s.shown(pile[i]) then return pile[i] end end end,
			down = function(_, p)
				held = nil
				for i = #pile, 1, -1 do if not floating[pile[i]] and s.shown(pile[i]) then held = pile[i] break end end
				if held then s.sound("tap", 0.3, 1.5) s.ease(held, CFrame.new(p), 16) end
			end,
			move = function(_, p) if held then s.ease(held, CFrame.new(p) * CFrame.Angles(0.3, 0.5, 0), 16) end end,
			up = function(_, p)
				if not held then return end
				if ((p - C) * FLAT).Magnitude < 1.9 then landed(held) else s.ease(held, homes[held], 9) end
				held = nil
			end,
		})
	end
	carry("Cubes", cubes, function(cube)
		sugar += 1
		floating[cube] = true
		s.ease(cube, CFrame.new(C.X, surface(level) - 0.3, C.Z), 14)
		task.delay(0.18, function() if s.alive then s.show(cube, false) s.puff("Splash", 14) s.sound("plop", 0.8) end end)
	end)
	carry("Lemons", slices, function(slice)
		lemon += 1
		floating[slice] = lemon
		s.puff("Splash", 8)
		s.sound("plop", 0.6, 1.2)
	end)
	s.grab("Bell", { glow = s.set.Bell, down = function()
		s.sound("bell", 0.7)
		s.bump(s.set.Bell, V(0, -0.16, 0))
		if level < 0.1 then s.say("There's nothing in the cup!") return end
		s.send({ fill = level, sugar = sugar, milk = milk, lemon = lemon })
	end })
	s.every(function(dt, t)
		local target = 0
		if pouring then
			local at = s.home(pouring)
			if (at.Position - pose[pouring].Position).Magnitude < 0.5 then
				rate = math.min(1, rate + dt * 2.5)
				target = 1
				if pouring == kettle then level += dt * 0.3 * rate else milk += dt * rate level += dt * 0.05 * rate end
				if level > 1.05 then
					pouring = nil
					s.ease(kettle, home[kettle], 7)
					s.puff("Splash", 50)
					s.shake(0.5)
					s.send({ fill = 2 })
				end
			end
			local from = at:PointToWorldSpace(tip[pouring or kettle])
			local bottom = surface(math.min(level, 1))
			local long = math.max(0.1, from.Y - bottom)
			local wide = 0.2 * rate * (1 + math.sin(t * 40) * 0.12)
			stream.Size = V(long, wide, wide)
			stream.CFrame = s.world(CFrame.new(from.X, bottom + long / 2, from.Z) * CFrame.Angles(0, 0, math.pi / 2))
			stream.Color = pouring == jug and rgb(250, 246, 236) or TEA
			if target > 0 and math.random() < dt * 25 then s.puff("Splash", 1) end
		end
		stream.Transparency = pouring and rate > 0.05 and 0.08 or 1
		pour.Volume += ((target * 0.9) - pour.Volume) * math.min(1, dt * 10)
		pour.PlaybackSpeed = 0.9 + level * 0.5
		local y, wide = surface(math.min(level, 1))
		tea.Transparency = level > 0.01 and 0 or 1
		tea.Color = TEA:Lerp(MILKY, math.clamp(milk / 1.1, 0, 1))
		tea.Size = V(0.05, wide, wide)
		tea.CFrame = s.world(CFrame.new(C.X, y, C.Z) * CFrame.Angles(0, 0, math.pi / 2))
		for o, n in floating do if type(n) == "number" then s.ease(o, CFrame.new(C.X - 0.35 + n * 0.3, y + 0.05, C.Z + 0.2 - n * 0.2) * CFrame.Angles(0.12 + math.sin(t * 2) * 0.05, n, 0), 9) end end
		s.set.CupSteam.ParticleEmitter.Rate = level > 0.1 and 5 or 0
		s.set.Steam.ParticleEmitter.Rate = pouring == kettle and 0 or 6
	end)
	s.wrong = function() s.sound("clink", 0.8, 0.7) task.wait(0.5) empty() end
	s.oops = "That's not how Mabel takes it... and it was LOUD."
end

---------------------------------------------------------------- JARS: slap the right label on every jar
function games.jars(s, show)
	local on, homes, tags, names = {}, {}, {}, shuffled(5) -- on[jar] = tag
	local function jarAt(i) return V((i - 3) * 2.95, 0, -1.2) end
	for i, j in show.jars do
		s.set["Fill" .. j.look]:PivotTo(s.world(CFrame.new(jarAt(i) + V(0, 0.1, 0))))
		s.grab("Jar" .. i, {
			glow = s.set["Jar" .. i],
			hover = function(yes) s.caption(yes and j.clue or "") end,
			down = function() s.caption(j.clue) s.sound("clink", 0.3, 0.9 + i * 0.05) s.bump(s.set["Jar" .. i], V(0, 0.18, 0)) s.bump(s.set["Fill" .. j.look], V(0, 0.18, 0)) end,
		})
	end
	local secret = s.part({ Size = V(2.6, 4, 2.4), CFrame = s.world(CFrame.new(9.6, 2, -4.3)), Transparency = 1 })
	s.grab(secret, { glow = s.set.Butterscotch, hover = function(yes) s.caption(yes and "Nobody's allowed in the butterscotch." or "") end, down = function() s.sound("static", 0.4, 0.8, 0.5) s.bump(s.set.Butterscotch, V(0.12, 0, 0)) s.dim(0.7) end })
	local function where(k) for i, t in on do if t == k then return i end end end
	for k = 1, 5 do
		local tag, box = s.set["Tag" .. k], s.set.Grab_Tag:Clone()
		tags[k], homes[k] = tag, s.home(tag)
		s.words(tag, show.labels[names[k]])
		box.Parent = s.set
		s.grab(box, {
			glow = tag, follow = tag, at = V(0, 1.2, 0.7), normal = V(0, 0.38, 1),
			down = function()
				local i = where(k)
				if i then on[i] = nil end
				s.sound("rip", 0.25, 1.6)
			end,
			move = function(_, p) s.ease(tag, CFrame.new(p + V(0, 0, 0.3)) * CFrame.Angles(-0.25, 0, math.sin(os.clock() * 7) * 0.05), 18) end,
			up = function(_, p)
				local best, near
				for i in show.jars do local d = math.abs(p.X - jarAt(i).X) if d < 1.4 and p.Y > 0.1 and (not near or d < near) then best, near = i, d end end
				if not best then s.ease(tag, homes[k], 9) return end
				if on[best] then s.ease(tags[on[best]], homes[on[best]], 9) end
				on[best] = k
				s.ease(tag, CFrame.new(jarAt(best) + V(0, 1.4, 1.16)) * CFrame.Angles(0, 0, math.random(-6, 6) / 100), 24)
				s.sound("tap", 0.7, 0.8)
				s.bump(s.set["Jar" .. best], V(0, 0, -0.12))
			end,
		})
	end
	s.grab("Bell", { glow = s.set.Bell, down = function()
		s.sound("bell", 0.7)
		s.bump(s.set.Bell, V(0, -0.16, 0))
		local answer = {}
		for i in show.jars do
			if not on[i] then s.say("Every jar needs a label first.") return end
			answer[i] = names[on[i]]
		end
		s.send(answer)
	end })
	s.wrong = function() for i = 1, 5 do s.bump(s.set["Jar" .. i], V(0, 0.35, 0)) task.wait(0.05) end end
end

---------------------------------------------------------------- FUSE BOX: fit the fuses by size, then throw the switch while the needle's in the green
function games.fusebox(s, show)
	local set = s.set
	local spots, homes, where, filled = {}, {}, {}, {}
	local order = shuffled(3)
	local x, LEN = -5.4, { 3.4, 2.5, 1.7 }
	for _, i in order do -- jumble them in the tray
		homes[i] = CFrame.new(x + LEN[i] / 2, -3.2, 0.75)
		x += LEN[i] + 0.35
	end
	local function ready() return filled[1] and filled[2] and filled[3] end
	local function lamp(i, lit)
		local l = set["Clip" .. i].Lamp
		l.Material, l.Color = lit and Enum.Material.Neon or Enum.Material.Glass, lit and rgb(255, 170, 60) or rgb(70, 24, 20)
	end
	for i = 1, 3 do
		local fuse = set["Fuse" .. i]
		spots[i] = s.home(set["Spot" .. i]).Position
		fuse:PivotTo(s.world(homes[i]))
		s.grab("Fuse" .. i, {
			glow = fuse, follow = fuse, at = V(0, 0, 1.3), normal = FACE,
			enabled = function() return not s.busy end,
			down = function() if filled[i] then filled[i] = nil lamp(i, false) end s.sound("clink", 0.3, 1.3) end,
			move = function(_, p) s.ease(fuse, CFrame.new(p) * CFrame.Angles(0, 0, 0.06), 18) end,
			up = function(_, p)
				local best, near
				for j = 1, 3 do local d = (p - spots[j]) * V(1, 1, 0) if d.Magnitude < 1.5 and (not near or d.Magnitude < near) then best, near = j, d.Magnitude end end
				if best == i then
					filled[i] = true
					s.ease(fuse, CFrame.new(spots[i]), 26)
					lamp(i, true)
					s.spark(spots[i] + V(LEN[i] / 2, 0, 0.4), 8)
					s.sound("tap", 0.9, 0.7)
					if ready() then s.say("Now throw the switch while the needle's in the green.") s.sound("static", 0.3, 0.6, 1) end
				else
					if best then s.say(LEN[i] > LEN[best] and "Too long for that one." or "It just falls through that one.") s.sound("clink", 0.5, 0.7) end
					s.ease(fuse, homes[i], 9)
				end
			end,
		})
	end
	-- a smaller green patch on the harder portals
	local G = V(3.4, 1.55, 0)
	for _, p in set:GetChildren() do
		if p.Name == "GreenMark" then
			local at = s.home(p).Position
			if math.abs(wrap(angleOf(at, G) - 90)) > show.zone + 1 then p.Transparency = 1 end
		end
	end
	local needle, hub = set.Needle, s.home(set.Needle)
	local swing, power = 0, 0
	local arm, armHome, down, pulled = set.Switch, s.home(set.Switch), 0, 0
	local thrown = false
	s.grab("Switch", {
		glow = arm, at = V(0, 0, 1.2), normal = FACE,
		enabled = function() return not thrown end,
		move = function(_, p) down = math.clamp((-0.5 - p.Y) / 2.4, 0, 1) end,
		up = function() if not thrown then down = 0 end end,
	})
	s.every(function(dt, t)
		power += ((ready() and 1 or 0) - power) * math.min(1, dt * 2)
		swing = math.sin(t * show.speed) * 108
		needle:PivotTo(s.world(hub * CFrame.Angles(0, 0, math.rad(-(swing * power - 108 * (1 - power))))))
		pulled += (down - pulled) * math.min(1, dt * 22)
		arm:PivotTo(s.world(armHome * CFrame.Angles(math.rad(pulled * 165), 0, 0)))
		if not thrown and pulled > 0.95 then
			thrown = true
			s.sound("gavel", 1, 1.3)
			s.shake(0.35)
			if not ready() then
				s.say("Nothing. It needs all three fuses first.")
				task.delay(0.35, function() thrown, down = false, 0 end)
			elseif math.abs(swing) <= show.zone + 9 then
				s.busy = true
				s.surge()
				s.send("on")
			else
				s.zap(V(-3, 1, 1.5))
				s.send("miss")
			end
		end
	end)
	s.oops = "BANG! Wait for the green... and that was LOUD."
	s.wrong = function()
		s.busy = false
		local i = math.random(1, 3) -- one of them jumps out
		filled[i] = nil
		lamp(i, false)
		s.ease(set["Fuse" .. i], homes[i], 7)
		task.wait(0.4)
		thrown, down = false, 0
	end
end

---------------------------------------------------------------- WIRES: drag every plug to its twin. The light keeps going
local WIRES = { { "R", rgb(214, 48, 48) }, { "B", rgb(50, 104, 235) }, { "Y", rgb(240, 206, 60) }, { "G", rgb(50, 180, 86) }, { "W", rgb(236, 236, 236) } }
function games.wires(s, show)
	local set, n = s.set, #show.left
	local joined, taken, plugs = {}, {}, {}
	local function y(i) return (n == 5 and 2.35 or 1.9) - (i - 1) * (n == 5 and 1.35 or 1.5) end
	for side, list in { L = show.left, R = show.right } do
		for i = 1, 5 do
			local m, box = set[side .. i], set["Grab_" .. side .. i]
			if i > n then m:Destroy() box:Destroy() continue end
			local kind = WIRES[list[i]]
			m:PivotTo(s.world(CFrame.new(side == "L" and -4.7 or 4.7, y(i), 0.2)) * m:GetPivot().Rotation)
			m.Band.Color = kind[2]
			s.tag(m.Seat, kind[1], V(side == "L" and -1.35 or 1.75, 0, 0.6))
		end
	end
	for i = 1, n do
		local colour = WIRES[show.left[i]][2]
		local plug = set.Plug:Clone()
		plug.PlugBody.Color = colour
		plug.Parent = set
		local rest = CFrame.new(-2.3, y(i) - 0.15, 1.1) * CFrame.Angles(0, 0, -0.12)
		plug:PivotTo(s.world(rest))
		local cable = s.cable(16, 0.3, colour, Enum.Material.Rubber)
		plugs[i] = { plug = plug, rest = rest, cable = cable, colour = colour, glow = 0 }
		local box = s.part({ Size = V(2.4, 1.2, 1.6), Transparency = 1 })
		s.grab(box, {
			glow = plug, follow = plug, at = V(0, 0, 1.6), normal = FACE,
			enabled = function() return not joined[i] and not s.busy end,
			down = function() s.sound("tap", 0.4, 1.4) end,
			move = function(_, p)
				local turn = math.clamp((p.X - 2.4) / 1.8, 0, 1) * math.pi / 2 -- turns to face the socket as it gets there
				s.ease(plug, CFrame.new(p) * CFrame.Angles(0, turn, 0), 20)
			end,
			up = function(_, p)
				local best
				for j = 1, n do if not taken[j] and math.abs(p.Y - y(j)) < 0.72 and p.X > 2.9 then best = j end end
				if not best then s.ease(plug, rest, 9) return end
				local socket = V(4.7, y(best), 1.25)
				if show.right[best] == show.left[i] then
					joined[i], taken[best] = best, true
					s.ease(plug, CFrame.new(socket) * CFrame.Angles(0, math.pi / 2, 0), 26)
					s.spark(socket, 10)
					s.sound("zap", 0.25, 1.5)
					s.sound("tap", 0.9, 0.7)
					plugs[i].glow = 1
					local bulb = set["R" .. best].Bulb
					bulb.Material, bulb.Color = Enum.Material.Neon, rgb(255, 196, 90)
					local count = 0
					for _ in joined do count += 1 end
					if count == n then
						s.busy = true
						s.surge()
						task.wait(0.45)
						s.send(joined)
					end
				else
					s.zap(socket)
					s.ease(plug, rest, 6)
					s.send({ zap = true })
				end
			end,
		})
	end
	set.Plug:Destroy()
	local nextDark, dark = 3.5, 0
	s.every(function(dt, t)
		for i, w in plugs do
			local tail = s.home(w.plug)
			w.glow *= math.exp(-dt * 2.2)
			s.drawCable(w.cable, V(-4.7, y(i), 0.45), V(0, 0, 1.6), tail:PointToWorldSpace(V(-0.8, 0, 0)), tail:VectorToWorldSpace(V(-1.4, 0, 0)), 0.55, w.colour:Lerp(rgb(255, 250, 220), w.glow))
		end
		-- the bulb down here isn't up to much
		if t > nextDark then nextDark, dark = t + math.random(32, 60) / 10, math.random(5, 9) / 10 end
		dark = math.max(0, dark - dt)
		s.lamp = dark > 0 and s.flashes and not s.busy and 0.04 or 1
	end)
	s.oops = "ZAP! Wrong socket... and that was LOUD."
end

---------------------------------------------------------------- THE ROTARY LOCK: put a finger in the hole and drag it round to the stop
function games.dial(s, show)
	local set, n, C = s.set, show.digits, V(0, -0.6, 0)
	local rotor, home = set.Rotor, s.home(set.Rotor)
	local typed, rot, held, last, back, auto, clicks = "", 0, nil, 0, false, nil, 0
	local function stopAt(i) return 72 + 28 * (i - 1) end -- how far round each hole has to go
	local function draw(colour)
		for i = 1, 4 do
			local p = set["Slot" .. i]
			s.show(p, i <= n)
			p.CFrame = s.world(CFrame.new((i - (n + 1) / 2) * 1.7, 5.65, -0.2))
			local d = typed:sub(i, i)
			s.words(p, d ~= "" and d or "-", colour or (d ~= "" and rgb(255, 96, 70) or rgb(110, 40, 34)))
		end
	end
	local function register(i)
		held, auto, back = nil, nil, true
		s.sound("dial", 0.8, 1.1)
		s.sound("tap", 0.8, 0.6)
		if #typed >= n then return end
		typed ..= tostring(i % 10)
		draw()
		if #typed == n then
			s.busy = true
			task.wait(0.6)
			s.send(typed)
		end
	end
	s.grab("Rotor", {
		at = V(0, 0, 0.6), normal = FACE,
		enabled = function() return not back and not auto and not s.busy end,
		down = function(_, p)
			local r = ((p - C) * V(1, 1, 0)).Magnitude
			if r < 1.8 or r > 3.8 then return end
			local a = angleOf(p, C)
			for i = 1, 10 do if math.abs(wrap(a - (40 + (i - 1) * 28 - rot))) < 14 then held, last = i, a s.sound("tap", 0.35, 1.6) end end
		end,
		move = function(_, p)
			if not held then return end
			local a = angleOf(p, C)
			rot = math.clamp(rot + math.clamp(wrap(last - a), -40, 40), 0, stopAt(held))
			last = a
			if rot > stopAt(held) - 5 then rot = stopAt(held) register(held) end
		end,
		up = function() if held then held, back = nil, true s.say("All the way round, until it stops.") end end,
	})
	s.key = function(k)
		if s.busy or back or auto or held then return end
		if k == "C" then typed = typed:sub(1, -2) draw() else auto = k == "0" and 10 or tonumber(k) end
	end
	s.every(function(dt)
		if back then
			rot = math.max(0, rot - dt * 430)
			if rot == 0 then back = false end
		elseif auto then
			rot = math.min(stopAt(auto), rot + dt * 520)
			if rot == stopAt(auto) then task.spawn(register, auto) end
		end
		if math.floor(rot / 14) ~= clicks then clicks = math.floor(rot / 14) s.sound("tap", 0.16, 2.2) end
		rotor:PivotTo(s.world(CFrame.new(C) * CFrame.Angles(0, 0, math.rad(-rot)) * CFrame.new(C):Inverse() * home))
	end)
	s.oops = "Something knocks back."
	s.wrong = function()
		draw(rgb(255, 30, 30))
		for _ = 1, 3 do -- from the other side of the door
			s.sound("gavel", 1.1, 0.5)
			s.shake(0.5)
			s.puff("Dust", 24)
			s.dim(0.25)
			task.wait(0.42)
		end
		typed, s.busy = "", false
		if s.alive then draw() end
	end
	draw()
end

---------------------------------------------------------------- STEAM LEVER: heave it to a notch, then push the pin in
function games.lever(s, show)
	local set, P, H = s.set, V(0, -3.2, 0), V(0, -4.65, 0.3)
	local arm, armHome = set.Arm, s.home(set.Arm)
	local function angle(i) return (4 - i) * 22 end
	local at, goal, now, speed, sent = show.at, angle(show.at), angle(show.at), 0, show.at
	for i = 1, 7 do s.words(set["Mark" .. i], show.jumbled and "?" or tostring(i)) end
	local box = set.Grab_Arm
	local boxHome = s.home(box)
	local pin, pinHome, locked = set.Pin, s.home(set.Pin), false
	s.grab("Arm", {
		glow = arm, at = V(0, 0, 0.9), normal = FACE,
		enabled = function() return not locked end,
		down = function() s.sound("squeal", 0.25, 0.8, 0.6) end,
		move = function(_, p) goal = math.clamp(wrap(angleOf(p, P) - 90), -68, 68) end,
		up = function() goal = angle(at) end,
	})
	s.grab("Pin", {
		glow = pin, follow = pin, at = V(0, 0, 1.4), normal = FACE,
		enabled = function() return not locked end,
		down = function() s.sound("clink", 0.3, 0.8) end,
		move = function(_, p) s.ease(pin, CFrame.new(p), 18) end,
		up = function(_, p)
			if ((p - H) * V(1, 1, 0)).Magnitude > 1.5 then s.ease(pin, pinHome, 8) return end
			locked, goal = true, angle(at)
			s.ease(pin, CFrame.new(H + V(0, 0, 0.55)), 24)
			s.sound("gavel", 0.9, 1.4)
			s.shake(0.25)
			task.wait(0.45)
			s.send(at)
		end,
	})
	local chain = s.cable(12, 0.16, rgb(90, 88, 86), Enum.Material.Metal)
	s.every(function(dt, t)
		speed += (goal - now) * dt * 70
		speed *= math.exp(-dt * 11)
		now += speed * dt
		local spin = CFrame.new(P) * CFrame.Angles(0, 0, math.rad(now)) * CFrame.new(P):Inverse()
		arm:PivotTo(s.world(spin * armHome))
		box.CFrame = s.world(spin * boxHome)
		local i = math.clamp(math.floor(4 - now / 22 + 0.5), 1, 7)
		if i ~= at then
			at = i
			s.sound("tap", 0.9, 0.55)
			s.shake(0.08)
			s.puff("Steam" .. (i % 2 + 1), 5)
		end
		if sent ~= at and t - (s.lastLive or 0) > 0.15 then s.lastLive, sent = t, at s.send({ live = at }) end
		local pc = s.home(pin)
		s.drawCable(chain, V(5.2, -2.6, 0), V(0, -0.8, 0.3), pc.Position + V(0, 0, 0.8), V(0, 0.8, 0.4), 0.4)
		for e = 1, 2 do set["Steam" .. e].ParticleEmitter.Rate = 7 + math.abs(speed) * 0.2 end
	end)
	s.oops = "The pin shoots back out... and that was LOUD."
	s.wrong = function()
		s.ease(pin, pinHome, 7)
		for e = 1, 2 do s.puff("Steam" .. e, 40) end
		s.sound("hiss", 0.8, 1, 1.5)
		locked = false
	end
end

---------------------------------------------------------------- GAS VALVE: haul the wheel round and round
function games.valve(s, show)
	local set, C = s.set, V(0, -0.4, 2.4)
	local wheel, wheelHome = set.Wheel, s.home(set.Wheel)
	local needle, hub = set.Needle, s.home(set.Needle)
	local need, turned, last, held, pace, done, shownTurn = show.turns * 360, 0, nil, false, 0, false, 0
	local hiss, squeal = s.loop("hiss"), s.loop("squeal")
	s.grab("Wheel", {
		glow = wheel, at = V(0, 0, 2.4), normal = FACE,
		enabled = function() return not done end,
		down = function(_, p) held, last = true, angleOf(p, C) end,
		move = function(_, p)
			if ((p - C) * V(1, 1, 0)).Magnitude < 0.5 then return end
			local a = angleOf(p, C)
			local d = math.clamp(wrap(last - a), -45, 45)
			last = a
			turned = math.clamp(turned + d, 0, need)
			pace += math.abs(d)
			if turned >= need and not done then
				done = true
				s.sound("gavel", 0.9, 0.8)
				s.shake(0.4)
				s.send("done")
			end
		end,
		up = function() held = false end,
	})
	s.every(function(dt, t)
		if not held and not done then turned = math.max(0, turned - dt * 30) end -- the gas pushes back
		shownTurn += (turned - shownTurn) * math.min(1, dt * 16)
		local k = shownTurn / need
		local rattle = (1 - k) * math.sin(t * 55) * 0.4
		wheel.CFrame = s.world(wheelHome * CFrame.Angles(0, 0, math.rad(rattle - shownTurn)))
		needle:PivotTo(s.world(hub * CFrame.Angles(0, 0, math.rad(-105 + k * 210 + rattle * 6))))
		for i = 1, 2 do set["Leak" .. i].ParticleEmitter.Rate = (1 - k) * 55 end
		pace *= math.exp(-dt * 9)
		squeal.Volume = math.clamp(pace / 60, 0, 1) * 0.35
		hiss.Volume = (1 - k) * 0.4
		for i = 1, 3 do for _, p in set:GetChildren() do if p.Name == "Arrow" .. i then p.Transparency = k > 0.3 and 1 or ((t * 2.4 - i * 0.33) % 1 < 0.45 and 0 or 0.75) end end end
	end)
end

---------------------------------------------------------------- THE GREAT CAGE: line the balls up, oldest winner first, then crank it
function games.cage(s, show)
	local set, n = s.set, #show.balls
	local balls, homes, slots, rail = {}, {}, {}, {} -- rail[slot] = ball
	for i = 1, 5 do
		if i > n then set["Slot" .. i]:Destroy() set["Grab_Slot" .. i]:Destroy() continue end
		local x = (i - (n + 1) / 2) * 2.3
		slots[i] = V(x, 1.75, 1.4)
		set["Slot" .. i]:PivotTo(s.world(CFrame.new(slots[i])))
	end
	local COLOURS = { rgb(190, 40, 40), rgb(44, 90, 180), rgb(40, 140, 70), rgb(200, 150, 40), rgb(130, 60, 150) }
	local function railSlot(k) for i, b in rail do if b == k then return i end end end
	local turning = false
	for k, b in show.balls do
		local ball = set.Ball:Clone()
		ball.Band.Color = COLOURS[k]
		s.words(ball.Num, tostring(b.number))
		s.words(ball.Card, b.name .. (b.year and "\n" .. b.year or ""))
		homes[k] = CFrame.new((k - (n + 1) / 2) * 2.4, 0.86, 4.4)
		ball.Parent = set
		ball:PivotTo(s.world(homes[k] + V(0, 3 + k, 0)))
		task.delay(0.25 + k * 0.09, function() if s.alive then s.ease(ball, homes[k], 12) s.sound("tap", 0.4, 0.9 + k * 0.08) end end)
		balls[k] = ball
		local box, from = set.Grab_Ball:Clone(), nil
		box.Parent = set
		s.grab(box, {
			glow = ball, follow = ball, at = V(0, 1.8, 2.7), normal = V(0, 0.42, 1),
			enabled = function() return not turning end,
			down = function() from = railSlot(k) if from then rail[from] = nil end s.sound("tap", 0.4, 1.3) end,
			move = function(_, p) s.ease(ball, CFrame.new(p + V(0, 0.2, 0.2)), 18) end,
			up = function(_, p)
				local best, near
				for i, at in slots do local d = math.abs(p.X - at.X) if d < 1.5 and p.Y > 1.05 and (not near or d < near) then best, near = i, d end end
				if not best then s.ease(ball, homes[k], 10) return end
				local other = rail[best]
				if other then -- swap places
					if from then rail[from] = other s.ease(balls[other], CFrame.new(slots[from]), 14) else s.ease(balls[other], homes[other], 10) end
				end
				rail[best] = k
				s.ease(ball, CFrame.new(slots[best]), 20)
				s.sound("clink", 0.5, 0.8 + best * 0.08)
				local count = 0
				for _ in rail do count += 1 end
				if count == n then s.say("Now wind the handle.") end
			end,
		})
	end
	set.Ball:Destroy()
	local P = V(4.2, 3.1, -1.6)
	local crank, crankHome, big, bigHome = set.Crank, s.home(set.Crank), set.BigCage, s.home(set.BigCage)
	local turned, shownTurn, last, clicks = 0, 0, nil, 0
	local function full() for i = 1, n do if not rail[i] then return false end end return true end
	s.grab("Crank", {
		glow = crank, at = P + V(0, 0, 0.9), normal = FACE,
		enabled = function() return not turning end,
		down = function(_, p) last = angleOf(p, P) if not full() then s.say("It won't budge until every ball is on the rail.") s.sound("gavel", 0.4, 1.5) s.shake(0.1) end end,
		move = function(_, p)
			if not full() then return end
			local a = angleOf(p, P)
			turned = math.max(0, turned + math.clamp(wrap(last - a), -50, 50))
			last = a
			if turned >= 500 and not turning then
				turning = true
				for i = 1, n do -- in they go
					task.delay(i * 0.09, function() if s.alive then s.ease(balls[rail[i]], CFrame.new(-2.9, 4.2, -2.6) * CFrame.Angles(i, i, 0), 9) s.sound("clink", 0.5, 0.7 + i * 0.1) end end)
				end
				task.wait(0.75)
				s.puff("Sparks", 20)
				s.send(rail)
			end
		end,
	})
	s.every(function(dt, t)
		shownTurn += (turned - shownTurn) * math.min(1, dt * 14)
		crank:PivotTo(s.world(CFrame.new(P) * CFrame.Angles(0, 0, math.rad(-shownTurn)) * CFrame.new(P):Inverse() * crankHome))
		big.CFrame = s.world(bigHome * CFrame.Angles(0, math.rad(shownTurn * 0.6), math.sin(t * 18) * math.clamp((turned - shownTurn) / 600, 0, 0.05)))
		if math.floor(shownTurn / 40) ~= clicks then clicks = math.floor(shownTurn / 40) s.sound("tap", 0.35, 0.8) end
	end)
	s.oops = "The cage spits them back out... and that was LOUD."
	s.wrong = function()
		s.puff("Sparks", 40)
		s.shake(0.8)
		for k, ball in balls do s.ease(ball, homes[k], 5) end
		rail, turned = {}, 0
		task.wait(0.5)
		turning = false
	end
end

---------------------------------------------------------------- KNOTS: grab each loose end and yank it the way the arrow points
function games.knots(s, show)
	local set, n = s.set, show.n
	local pick, all, list = shuffled(7), {}, {}
	for i = 1, 7 do
		local k = pick[i]
		local m = set["Knot" .. k]
		if i > n then m:Destroy() set["Grab_Knot" .. k]:Destroy() continue end
		all[i] = { model = m, home = s.home(m), box = set["Grab_Knot" .. k] }
	end
	local arrow = set.Arrow
	local tail = s.cable(9, 0.2, rgb(236, 78, 112), Enum.Material.Fabric)
	local current, pull, held, ends, dir = 1, nil, false, os.clock() + show.time + 0.7, V(1, 0, 0)
	local function aim() -- pull towards the middle of the screen, roughly, so there's always room
		local at = all[current].home.Position
		local a = math.atan2(-at.Y, -at.X) + math.rad(math.random(-50, 50))
		dir = V(math.cos(a), math.sin(a), 0)
		pull = nil
	end
	aim()
	for i, k in all do
		s.grab(k.box, {
			glow = k.model, at = V(0, 0, 0.9), normal = FACE,
			enabled = function() return i == current and not s.busy end,
			down = function(_, p) held, pull = true, p s.sound("tap", 0.3, 1.2) end,
			move = function(_, p)
				if not held then return end
				pull = p
				local v = (p - k.home.Position) * V(1, 1, 0)
				if v.Magnitude < 2.7 then return end
				held = false
				if v.Unit:Dot(dir) > 0.6 then
					s.sound("rip", 0.7, 1.1)
					s.puffAt("Fluff", k.home.Position + V(0, 0, 0.8), 26)
					s.shake(0.12)
					s.ease(k.model, k.home * CFrame.Angles(0, 0, 2) + V(0, -13, 2), 3.5)
					current += 1
					if current > n then s.busy = true s.send("done") else aim() end
				else
					pull = nil
					ends -= 0.7
					s.say("Wrong way! It's pulled tighter.")
					s.sound("boards", 0.5, 1.4, 0.6)
					s.bump(k.model, V(0.25, 0, 0))
				end
			end,
			up = function() held, pull = false, nil end,
		})
	end
	s.every(function(_, t)
		local k = all[current]
		local left = ends - os.clock()
		s.clock(math.clamp(left / show.time, 0, 1))
		if left <= 0 and not s.busy then -- too slow: two of them tie themselves back up
			ends = os.clock() + show.time
			for i = math.max(1, current - 2), current - 1 do s.ease(all[i].model, all[i].home, 7) end
			current, held = math.max(1, current - 2), false
			aim()
			s.say("Too slow! The yarn knots itself again.")
			s.sound("boards", 0.6, 1.1, 0.8)
			s.shake(0.3)
			return
		end
		if not k then s.show(arrow, false) return end
		local at = k.home.Position
		local beat = (t * 1.8) % 1
		arrow:PivotTo(s.world(CFrame.new(at + dir * (2.5 + beat * 0.7) + V(0, 0, 1)) * CFrame.Angles(0, 0, math.atan2(dir.Y, dir.X)) * CFrame.new(0, 0.28, 0) * CFrame.Angles(0, 0, -0.75)))
		s.fade(arrow, 0.1 + beat * 0.7)
		local tip = pull and (at + ((pull - at) * V(1, 1, 0)) + V(0, 0, 0.9)) or at + dir * (1.7 + math.sin(t * 6) * 0.12) + V(0, -0.15, 0.7)
		s.drawCable(tail, at + V(0, 0, 0.5), dir * 0.8, tip, -dir * 0.5, pull and 0.05 or 0.35)
	end)
end
---------------------------------------------------------------- DOT'S TUNE: listen, then play it back on the keys
function games.piano(s, show)
	local SCALE = { 0, 2, 4, 5, 7, 9, 11, 12 }
	local WHITE, LIT = rgb(238, 232, 218), rgb(255, 196, 70)
	local round, at, listening = 1, 1, true
	local token = 0
	local keys = {}
	local function play(i, colour)
		local k = keys[i]
		s.sound("bell", 0.6, 0.75 * 2 ^ (SCALE[i] / 12), 0.8)
		s.bump(k, V(0, -0.18, 0))
		k.Color = colour or LIT
		task.delay(0.32, function() if s.alive then k.Color = WHITE end end)
	end
	local function hum(wait)
		token += 1
		local mine = token
		listening, at = true, 1
		task.spawn(function()
			task.wait(wait)
			if not s.alive or mine ~= token then return end
			s.caption("Listen...  (" .. round .. " of " .. #show.rounds .. ")")
			for _, n in show.rounds[round] do
				task.wait(0.55)
				if not s.alive or mine ~= token then return end
				play(n)
			end
			task.wait(0.4)
			if s.alive and mine == token then listening = false s.caption("Your turn!") end
		end)
	end
	for i = 1, 8 do
		keys[i] = s.set["Grab_Key" .. i]
		s.grab("Key" .. i, { glow = keys[i], down = function()
			if listening or round > #show.rounds then return end
			local want = show.rounds[round][at]
			if i ~= want then
				play(i, rgb(200, 60, 60))
				s.caption("Oops! Listen again.")
				s.shake(0.4)
				hum(1.2)
				return
			end
			play(i, rgb(120, 220, 120))
			at += 1
			if at > #show.rounds[round] then
				round += 1
				listening = true
				if round > #show.rounds then s.caption("Lovely!") s.send("done")
				else s.caption("Lovely! Here's a longer one.") hum(1) end
			end
		end })
	end
	s.wrong = function() round = 1 hum(1) end
	hum(1.1)
end

---------------------------------------------------------------- TEETH: brush till they shine, wipe the steam... and look who's there
function games.teeth(s, show)
	local set = s.set
	local brush, sleeve, gran = set.Brush, set.Sleeve, set.Gran
	local brushHome, sleeveHome = s.home(brush), s.home(sleeve)
	local teeth, clean, left = {}, {}, 12
	local steam, wiped, cells = {}, {}, 20
	local phase = "brush"
	local last = os.clock()
	for i = 1, 12 do teeth[i], clean[i] = set["Tooth" .. i], 0 end
	for i = 1, 20 do steam[i] = set["Steam" .. i] end
	s.show(gran, false)
	local function near(part, p, d)
		local q = s.home(part).Position
		return math.abs(q.X - p.X) < d and math.abs(q.Y - p.Y) < d
	end
	local function fog()
		phase = "fog"
		s.caption("The mirror's steaming up...")
		s.ease(brush, brushHome, 8)
		task.spawn(function()
			for k = 1, 12 do
				task.wait(0.09)
				if not s.alive then return end
				for _, c in steam do c.Transparency = 1 - k / 12 * 0.86 end
			end
			phase = "wipe"
			s.caption("Wipe it with your sleeve!")
		end)
	end
	local function boo()
		phase = "boo"
		s.caption("")
		task.spawn(function()
			task.wait(0.7)
			if not s.alive then return end
			s.show(gran, true)
			s.sound("static", 0.9, 0.7, 1.6)
			s.sound("squeal", 0.5, 0.6, 1)
			s.shake(1)
			s.dim(0.25)
			task.wait(1.5)
			if s.alive then s.send("done") end
		end)
	end
	local function touch(p)
		local now = os.clock()
		local dt = math.clamp(now - last, 0, 0.1)
		last = now
		if phase == "brush" then
			s.ease(brush, CFrame.new(p.X, p.Y, 0.05), 25)
			for i = 1, 12 do
				if clean[i] < 1 and near(teeth[i], p, 0.55) then
					clean[i] += dt * 5
					teeth[i].Color = rgb(214, 180, 80):Lerp(rgb(252, 252, 250), math.min(1, clean[i]))
					if math.random() < dt * 9 then s.sound("tap", 0.2, 2.2, 0.15) end
					if clean[i] >= 1 then
						left -= 1
						teeth[i].Material = Enum.Material.Neon
						task.delay(0.25, function() if s.alive then teeth[i].Material = Enum.Material.SmoothPlastic end end)
						s.sound("clink", 0.3, 1.8)
						if left == 0 then fog() end
					end
				end
			end
		elseif phase == "wipe" then
			s.ease(sleeve, CFrame.new(p.X, p.Y, 0.6), 25)
			for i = 1, 20 do
				if not wiped[i] and near(steam[i], p, 1.3) then
					wiped[i] = true
					steam[i].Transparency = 1
					cells -= 1
					if math.random() < 0.3 then s.sound("chair", 0.15, 2, 0.2) end
					if cells <= 3 then
						for j = 1, 20 do steam[j].Transparency = 1 end
						s.ease(sleeve, sleeveHome, 8)
						boo()
						return
					end
				end
			end
		end
	end
	s.grab("Sheet", { at = V(0, 0, 0.6), normal = V(0, 0, 1), down = function(_, p) last = os.clock() - 0.03 touch(p) end, move = function(_, p) touch(p) end })
	s.caption("Hold and scrub every tooth")
end

return games
