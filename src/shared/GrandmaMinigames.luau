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
					if current > n then s.busy = true if (show.pins or 0) > 0 then s.padlock() else s.send("done") end else aim() end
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
	-- THE PADLOCK. A needle goes round and round. Press when it's in the green. Miss, and it rattles, and she'll have heard that
	function s.padlock()
		local C, R = V(0, -0.5, 2.6), 1.75
		local BRASS, STEEL = rgb(176, 128, 56), rgb(120, 122, 128)
		local METAL = Enum.Material.Metal
		local function bit(shape, size, at, colour, material) return s.part({ Shape = shape, Size = size, CFrame = s.world(typeof(at) == "CFrame" and at or CFrame.new(at)), Color = colour, Material = material or METAL }) end
		local FLATON = CFrame.Angles(0, math.pi / 2, 0)
		local body = bit(Enum.PartType.Block, V(5.4, 5.6, 1.2), C + V(0, 0, -0.9), BRASS)
		for _, x in { -1.5, 1.5 } do bit(Enum.PartType.Block, V(0.6, 2.6, 0.6), C + V(x, 3.8, -0.9), STEEL) end
		bit(Enum.PartType.Block, V(3.6, 0.6, 0.6), C + V(0, 5.1, -0.9), STEEL)
		bit(Enum.PartType.Cylinder, V(0.2, R * 2 + 0.9, R * 2 + 0.9), CFrame.new(C + V(0, 0, -0.3)) * FLATON, STEEL)
		local face = bit(Enum.PartType.Cylinder, V(0.2, R * 2 + 0.5, R * 2 + 0.5), CFrame.new(C + V(0, 0, -0.2)) * FLATON, rgb(26, 22, 24), Enum.Material.SmoothPlastic)
		local gap = {}
		for i = 1, 7 do gap[i] = bit(Enum.PartType.Block, V(0.26, 0.55, 0.1), C, rgb(120, 230, 120), Enum.Material.Neon) end
		local needle = bit(Enum.PartType.Block, V(0.1, R + 0.1, 0.1), C, rgb(240, 80, 60), Enum.Material.Neon)
		bit(Enum.PartType.Cylinder, V(0.3, 0.6, 0.6), CFrame.new(C + V(0, 0, 0.05)) * FLATON, BRASS)
		local lamps = {}
		for i = 1, show.pins do lamps[i] = bit(Enum.PartType.Ball, V(0.42, 0.42, 0.42), C + V((i - (show.pins + 1) / 2) * 0.62, 2.32, -0.2), rgb(70, 40, 36), Enum.Material.SmoothPlastic) end
		local done, at, a0, way, t0, wide = 0, 0, 0, 1, os.clock(), show.wide or 34
		local speed = 175 * (show.speed or 1)
		local function where() return a0 + way * (os.clock() - t0) * speed end
		local function next_() a0, t0, way = where() % 360, os.clock(), -way at = (a0 + way * (110 + math.random() * 170)) % 360 end
		local function light() for i, l in lamps do local on = i <= done l.Color = on and rgb(120, 230, 120) or rgb(70, 40, 36) l.Material = on and Enum.Material.Neon or Enum.Material.SmoothPlastic end end
		next_()
		s.sound("ratchet", 0.7, 1, 0.8)
		s.caption("Now the padlock. Press when the needle's in the green!")
		s.oops = "It rattled. She'll have HEARD that."
		local function got()
			done += 1
			light()
			s.sound("clink", 0.7, 0.9 + done * 0.12)
			s.shake(0.06)
			speed *= 1.1
			wide = math.max(15, wide - 2.5)
			next_()
			if done >= show.pins then
				s.sound("ratchet", 1, 0.7, 1)
				s.ease(body, s.home(body) + V(0, -14, 0), 2)
			end
		end
		local function missed()
			done = math.max(0, done - 1)
			light()
			s.shake(0.5)
			s.sound("boards", 0.8, 1.3, 0.6)
			next_()
		end
		function s.key(k) if k == "1" then got() elseif k == "0" then missed() end end -- (a friend's press)
		local last = 0
		s.grab(face, { solo = true, enabled = function() return done < show.pins end, down = function()
			if os.clock() - last < 0.25 then return end
			last = os.clock()
			local off = math.abs(wrap(where() - at))
			if off < wide / 2 + 3 then s.tell("1") got() if done >= show.pins then task.wait(0.45) s.send("done") end
			else s.tell("0") missed() s.send("slip") end
		end })
		s.every(function()
			local a = math.rad(where())
			needle.CFrame = s.world(CFrame.new(C + V(0, 0, 0)) * CFrame.Angles(0, 0, -a) * CFrame.new(0, R / 2, 0))
			for i, g in gap do local b = math.rad(at + (i - 4) / 6 * wide) g.CFrame = s.world(CFrame.new(C + V(0, 0, -0.06)) * CFrame.Angles(0, 0, -b) * CFrame.new(0, R - 0.05, 0)) end
		end)
	end
	s.every(function(_, t)
		if s.busy then s.clock(1) s.show(arrow, false) for _, rod in tail do rod.Transparency = 1 end return end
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
-- That's YOU in the mirror, in whatever you're wearing, with your own hand on the brush. And that's the bathroom behind you.
-- There was nobody in it a minute ago.
function games.teeth(s, show)
	local set = s.set
	local Players, RS, RunService = game:GetService("Players"), game:GetService("ReplicatedStorage"), game:GetService("RunService")
	local Film = require(RS:WaitForChild("GrandmaFilm"))
	local me = Players.LocalPlayer
	local brush, sleeve = set.Brush, set.Sleeve
	local brushHome, sleeveHome = s.home(brush), s.home(sleeve)
	-- take the glass out: there's a whole room in there
	local tile, stuff = set.Wall.Color, set.Wall.Material
	local OUT = { Wall = 1, Glass = 1, Face = 1, EyeW = 1, Eye = 1, Hair = 1, HairBack = 1, Tuft = 1, Fringe = 1, Cowlick = 1, Brow = 1, Cheek = 1, Freckle = 1, Shine = 1, Nose = 1, Neck = 1, Pyjama = 1, Collar = 1, Ear = 1, EarIn = 1, Gran = 1 }
	for _, d in set:GetChildren() do if OUT[d.Name] or d.Name == "Grout" and math.abs(s.home(d).X) < 4.8 then d:Destroy() end end
	local function slab(size, at, colour, material) return s.part({ Size = size, CFrame = s.world(CFrame.new(at)), Color = colour or tile, Material = material or stuff }) end
	slab(V(12, 20, 0.4), V(-10.9, 0, -2)) slab(V(12, 20, 0.4), V(10.9, 0, -2)) slab(V(9.8, 6, 0.4), V(0, 7.6, -2)) slab(V(9.8, 6, 0.4), V(0, -6.6, -2))
	slab(V(9.8, 6, 0.4), V(0, -6.6, -0.35)) slab(V(9.8, 0.3, 1.9), V(0, -3.65, -1.1)) -- (the shelf under the mirror)
	local GREEN = rgb(96, 116, 104)
	slab(V(40, 30, 1), V(0, 2, -44), GREEN, Enum.Material.Marble) slab(V(1, 30, 44), V(-17, 2, -23), GREEN, Enum.Material.Marble) slab(V(1, 30, 44), V(17, 2, -23), GREEN, Enum.Material.Marble)
	slab(V(36, 1, 44), V(0, -12, -23), rgb(70, 64, 60), Enum.Material.Slate) slab(V(36, 1, 44), V(0, 15, -23), rgb(60, 62, 60), Enum.Material.SmoothPlastic)
	for i = 0, 3 do slab(V(6.4, 19, 0.5), V(11.6, -2, -12 - i * 8.4), rgb(74, 52, 42), Enum.Material.Wood) slab(V(0.5, 18, 6.6), V(8.6, -1.4, -16.2 - i * 8.4), i == 2 and rgb(20, 14, 14) or rgb(92, 62, 48), Enum.Material.Wood) end -- the cubicles
	slab(V(9.6, 21, 0.4), V(-6.4, -1.5, -43.4), rgb(10, 8, 9), Enum.Material.SmoothPlastic) -- the way out, and it's dark out there
	for _, x in { -11.5, -1.3 } do slab(V(0.7, 21.6, 0.9), V(x, -1.2, -43.2), rgb(64, 40, 32), Enum.Material.Wood) end
	local far = s.part({ Size = V(0.2, 0.2, 0.2), Transparency = 1, CFrame = s.world(CFrame.new(-3, 11, -24)) })
	local tube = Instance.new("PointLight") tube.Color, tube.Range, tube.Brightness, tube.Shadows, tube.Parent = rgb(206, 226, 206), 40, 0.75, false, far
	s.lights[tube] = 0.75
	slab(V(9, 0.4, 0.8), V(-3, 13.6, -24), rgb(226, 236, 226), Enum.Material.Neon)

	-- YOU
	local kid = Film.kid(me, set)
	local arm, head, frontZ = nil, nil, -0.95
	local base, tilt = nil, 0
	if kid then
		local m = kid.model
		m:ScaleTo(m:GetScale() * 5)
		local root, hum = m:FindFirstChild("HumanoidRootPart"), m:FindFirstChildOfClass("Humanoid")
		head = m:FindFirstChild("Head")
		root.Anchored, hum.EvaluateStateMachine = true, false
		for _, d in m:GetDescendants() do if d:IsA("Light") then d.Enabled = false elseif d.Name == "Look" and d:IsA("BasePart") then d.CastShadow = false end end
		local hang = root.CFrame:ToObjectSpace(head.CFrame)
		base = s.world(CFrame.new(0, 0.85, frontZ - head.Size.Z / 2) * CFrame.Angles(0, math.pi, 0)) * hang:Inverse()
		root.CFrame = base
		arm = Film.arm(m, "Left") -- (it's a mirror)
		for _, d in sleeve:GetDescendants() do -- and it's your own sleeve
			if d:IsA("BasePart") then
				local hand, lower = m:FindFirstChild("LeftHand"), m:FindFirstChild("LeftUpperArm")
				local skin = d.Color.R > 0.6 and d.Color.G > 0.5
				if skin and hand then d.Color = hand.Color elseif lower then d.Color = lower.Color:Lerp(Color3.new(0, 0, 0), 0.15) end
			end
		end
	end

	-- HER
	local gran, granHang, reachL, reachR
	local real
	local match = workspace:FindFirstChild("GrandmaGame") and workspace.GrandmaGame:FindFirstChild("MatchStuff")
	for _, c in match and match:GetChildren() or {} do if c:GetAttribute("Kind") == "Grandma" and c:FindFirstChild("Head") then real = c break end end
	if real then
		real.Archivable = true
		gran = real:Clone()
		for _, n in { "At", "LookAt", "LookAtPos", "Talking", "Speed", "State", "Hunting", "SitStyle" } do gran:SetAttribute(n, nil) end
		for _, d in gran:GetDescendants() do
			if d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.LocalTransparencyModifier = false, false, 0
			elseif d:IsA("ProximityPrompt") or d:IsA("AudioPlayer") or d:IsA("AudioEmitter") then d:Destroy() end
		end
		gran.HumanoidRootPart.Anchored = true
		gran.Parent = set
		gran:ScaleTo(gran:GetScale() * 3.4)
		granHang = gran.HumanoidRootPart.CFrame:ToObjectSpace(gran.Head.CFrame)
		local animator = gran:FindFirstChildOfClass("Humanoid"):FindFirstChildOfClass("Animator") or Instance.new("Animator", gran:FindFirstChildOfClass("Humanoid"))
		local idle = Instance.new("Animation") idle.AnimationId = require(RS:WaitForChild("GrandmaConfig")).anim("granIdle") idle.Parent = gran
		pcall(function() local t = animator:LoadAnimation(idle) t.Looped = true t:Play(0) end)
		reachL, reachR = Film.arm(gran, "Left"), Film.arm(gran, "Right")
	end
	local near = false
	local function her(x, y, z, face, lean) -- put her head there
		if not gran then return end
		gran:SetAttribute("Face", face)
		gran.HumanoidRootPart.CFrame = s.world(CFrame.new(x, y, z) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(lean or 0, 0, 0)) * granHang:Inverse()
	end
	her(0, -200, -20)

	local teeth, clean, left = {}, {}, 12
	local steam, wiped, cells = {}, {}, 20
	local phase = "brush"
	local last = os.clock()
	for i = 1, 12 do teeth[i], clean[i] = set["Tooth" .. i], 0 end
	for i = 1, 20 do steam[i] = set["Steam" .. i] end
	local foam = {}
	for i = 1, 22 do -- toothpaste
		local a_ = i / 22 * math.pi * 2 + (i % 3) * 0.12
		local size = 0.4 + (i * 7 % 5) * 0.13
		foam[i] = s.part({ Shape = Enum.PartType.Ball, Size = Vector3.one * size, Color = rgb(246, 250, 252), Material = Enum.Material.SmoothPlastic, Transparency = 1, CastShadow = false, CFrame = s.world(CFrame.new(math.cos(a_) * (2.15 + i % 2 * 0.2), -0.78 + math.sin(a_) * (1.1 + i % 2 * 0.15) - 0.1, -0.5)) })
	end
	local function closeTo(part, p, d)
		local q = s.home(part).Position
		return math.abs(q.X - p.X) < d and math.abs(q.Y - p.Y) < d
	end
	local function flick(secs) s.dim(secs) s.sound("zap", 0.25, 0.8, 0.3) end
	local function fog()
		phase = "fog"
		s.caption("The mirror's steaming up...")
		s.ease(brush, brushHome, 8)
		task.spawn(function()
			for k = 1, 12 do
				task.wait(0.09)
				if not s.alive then return end
				for _, c in steam do c.Transparency = 1 - k / 12 * 0.94 end
			end
			her(0, -200, -20)
			phase = "wipe"
			s.caption("Wipe it with your sleeve!")
		end)
	end
	local function boo()
		phase = "boo"
		s.caption("")
		task.spawn(function()
			task.wait(0.55)
			if not s.alive then return end
			flick(0.3)
			task.wait(0.2)
			near = true
			for _, n in { "Mouth", "Lip", "Lip2" } do if set:FindFirstChild(n) then set[n].Transparency = 1 end end
			for i = 1, 12 do teeth[i].Transparency = 1 end
			her(3.3, 2.9, -8.2, "wrong", -0.1)
			local lit = s.part({ Size = V(0.2, 0.2, 0.2), Transparency = 1, CFrame = s.world(CFrame.new(3.2, 4, -1.6)) })
			local glow = Instance.new("PointLight") glow.Color, glow.Range, glow.Brightness, glow.Shadows, glow.Parent = rgb(226, 236, 255), 12, 1.5, false, lit
			s.sound("static", 0.9, 0.7, 1.6)
			s.sound("stab", 0.9, 0.8)
			s.shake(1)
			s.speak("Grandma?", "Good. Nice. Clean. Teeth.")
			s.caption("\"Good. Nice. Clean. Teeth.\"")
			task.wait(2.6)
			if not s.alive then return end
			s.dim(1)
			task.wait(0.35)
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
				if clean[i] < 1 and closeTo(teeth[i], p, 0.55) then
					clean[i] += dt * 5
					teeth[i].Color = rgb(214, 180, 80):Lerp(rgb(252, 252, 250), math.min(1, clean[i]))
					if math.random() < dt * 9 then s.sound("tap", 0.2, 2.2, 0.15) end
					if clean[i] >= 1 then
						left -= 1
						teeth[i].Material = Enum.Material.Neon
						task.delay(0.25, function() if s.alive then teeth[i].Material = Enum.Material.SmoothPlastic end end)
						s.sound("clink", 0.3, 1.8)
						for n = 1, 22 do if n <= (12 - left) * 1.9 then foam[n].Transparency = 0.05 end end
						if left == 8 then flick(0.16) her(-6.2, 4.4, -42, "blank") -- somebody's in the doorway
						elseif left == 4 then flick(0.16) her(-3.9, 5, -25, "tight") s.sound("floorCreak", 0.5, 0.9, 1.4)
						elseif left == 1 then flick(0.2) her(0, -200, -20) end -- ...and now there isn't
						if left == 0 then fog() end
					end
				end
			end
		elseif phase == "wipe" then
			s.ease(sleeve, CFrame.new(p.X, p.Y, 0.6), 25)
			for i = 1, 20 do
				if not wiped[i] and closeTo(steam[i], p, 1.3) then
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

	-- your hand's on the brush, and your head goes with it
	local up, duck = 0, 0
	local posing
	posing = RunService.PreSimulation:Connect(function(dt)
		if not s.alive then posing:Disconnect() return end
		local q = s.home(brush).Position
		if arm and kid.model.Parent then
			up += ((phase == "brush" and 1 or 0) - up) * math.min(1, dt * 7)
			local out_ = s.world(CFrame.new()).Rotation
			arm(s.world(CFrame.new(q + V(1.75, -0.75, -0.55))).Position, out_ * V(1, -0.7, 0.4), up, out_ * V(-1, 0.42, 0.15))
		end
		if near and gran and gran.Parent and kid then -- a hand on each of your shoulders
			local body = kid.model:FindFirstChild("UpperTorso")
			if body then
				local r = s.world(CFrame.new()).Rotation
				reachL(body.Position + r * V(3.1, body.Size.Y * 0.62, 0.6), r * V(1, 0.4, -0.4), 1, r * V(-0.2, -0.75, 1))
				reachR(body.Position + r * V(-2.2, body.Size.Y * 0.62, 0.4), r * V(-1, 0.4, -0.4), 1, r * V(0.2, -0.75, 1))
			end
		end
	end)
	s.every(function(dt, t)
		if not kid or not base then return end
		local q = s.home(brush).Position
		local go = phase == "brush" and 1 or 0
		tilt += (go * math.clamp(q.X * 0.02, -0.06, 0.06) - tilt) * math.min(1, dt * 6)
		duck += ((near and 1 or 0) - duck) * math.min(1, dt * 9) -- (you've seen her too)
		kid.model.HumanoidRootPart.CFrame = base * CFrame.new(duck * 1.7 + (near and math.sin(t * 40) * 0.03 or 0), math.sin(t * 1.9) * 0.05 - duck * 1.5, 0) * CFrame.Angles(0, 0, tilt - duck * 0.1)
		if near then for i, f_ in foam do f_.CFrame = s.world(CFrame.new(0, 0, 0)) * CFrame.new(0, -60, 0) end end
		kid.step(os.clock(), dt, 0)
	end)
end

---------------------------------------------------------------- THE STOPPED CLOCK: drag the big hand round to the right time, then flick the pendulum
function games.clock(s, show)
	local set, C, P = s.set, V(0, 0.5, 0), V(0, 0.5, -0.62)
	local hour, minute, bob = s.home(set.HourHand), s.home(set.MinuteHand), s.home(set.Pendulum)
	local at, last, clicks, swing, beat, side = show.at, 0, 0, 0, 0, 1
	local going, mad = false, nil
	local function clockWords(m)
		m = math.floor(m + 0.5) % 720
		local h = math.floor(m / 60)
		return string.format("%d:%02d", h == 0 and 12 or h, m % 60)
	end
	local function turned(home, about, deg) return s.world(CFrame.new(about) * CFrame.Angles(0, 0, math.rad(-deg)) * CFrame.new(-about) * home) end
	s.grab("Hand", {
		at = V(0, 0.5, 0.5), normal = FACE, glow = set.MinuteHand,
		enabled = function() return not s.busy end,
		down = function(_, p) last = angleOf(p, C) end,
		move = function(_, p)
			local a = angleOf(p, C)
			at = (at + math.clamp(wrap(last - a), -60, 60) / 6) % 720
			last = a
			s.caption("It says " .. clockWords(at))
		end,
		up = function()
			at = math.floor(at + 0.5) % 720
			s.sound("clink", 0.3, 0.7)
			local right = math.abs((at - show.goal + 360) % 720 - 360) <= 1.6
			s.caption("It says " .. clockWords(at) .. (right and ".  That's it! Now flick the pendulum, underneath." or ".  It ought to say " .. clockWords(show.goal) .. "."))
		end,
	})
	s.grab("Pendulum", {
		glow = set.Pendulum,
		enabled = function() return not s.busy end,
		down = function()
			s.busy, swing = true, 1
			s.sound("creak", 0.25, 1.7)
			if math.abs((at - show.goal + 360) % 720 - 360) > 1.6 then -- it swings a couple of times, and gives up
				task.wait(1.5)
				going = false
				s.say("Tick... and it stops. Eyes down's at " .. clockWords(show.goal) .. ".")
				s.busy = false
				return
			end
			at, going = show.goal, true
			s.caption("Tick, tock. It's going!")
			task.wait(1.7)
			if show.mad and s.alive then -- this one won't stay put
				s.caption("...No. It's going BACKWARDS.")
				mad = at
				local target, t0 = show.mad - (show.mad > at and 720 or 0) - 720, os.clock()
				while s.alive and os.clock() - t0 < 2.6 do
					local k = math.clamp((os.clock() - t0) / 2.6, 0, 1)
					at = (mad + (target - mad) * k ^ 2) % 720
					s.shake(0.12 + k * 0.3)
					task.wait()
				end
				if not s.alive then return end
				at, going, swing = show.mad, false, 0
				for i = 1, 3 do
					s.sound("bell", 1, 0.42)
					s.shake(0.55)
					s.dim(0.35)
					s.caption(({ "ONE.", "TWO.", "THREE." })[i])
					task.wait(0.95)
				end
				s.caption("It won't stay on bingo time. It wants to be three in the morning.")
				task.wait(1.6)
			end
			if s.alive then s.send(show.goal) end
		end,
	})
	s.every(function(dt, t)
		if math.floor(at) ~= clicks then
			clicks = math.floor(at)
			s.sound("tap", mad and 0.1 or 0.14, 2 + (clicks % 5 == 0 and 0.5 or 0))
		end
		swing = going and math.min(1, swing + dt) or math.max(0, swing - dt * 0.5)
		beat += dt * math.pi / 0.62
		local a = math.sin(beat) * 9 * swing
		if swing > 0.15 and (a > 0) ~= (side > 0) then side = -side s.sound("tap", 0.4 * swing, side > 0 and 0.95 or 0.78) end
		local right = not s.busy and swing < 0.1 and math.abs((at - show.goal + 360) % 720 - 360) <= 1.6 -- (go on, give it a push)
		set.Pendulum:PivotTo(turned(bob, P, a + (right and math.max(0, math.sin(t * 5)) * 2.6 or 0)))
		set.MinuteHand:PivotTo(turned(minute, C, at % 60 * 6))
		set.HourHand:PivotTo(turned(hour, C, at / 2))
	end)
	s.caption("It stopped at " .. clockWords(at) .. ".")
end

---------------------------------------------------------------- THE WIRELESS: turn the knob through the hiss until you find the dance band
function games.radio(s, show)
	local set, C = s.set, V(4.1, -2.5, 0.9)
	local LONG, ROUND, NEAR = 5.2, 760, 0.062 -- how far the needle runs, how many degrees of knob that takes, and how close counts
	local rot, last, clicks = show.start * ROUND, 0, 0
	local needle, knob, push = s.home(set.Needle), s.home(set.Knob), s.home(set.Push)
	local hiss, band, hers = s.loop("static"), s.loop("band"), s.loop("musicbox")
	local lamp = set.Glow:FindFirstChildOfClass("Light")
	local onAir, since, heard, pressed = nil, 0, {}, 0
	band.PlaybackSpeed, hers.PlaybackSpeed = 1, 0.7
	local function silence()
		local was = onAir
		if was then onAir = nil s.caption("") if was.lines then s.hush() end end
	end
	local function tuneIn(o)
		onAir = o
		local lines = o.lines
		if o.kind == "band" then s.caption("A dance band! That's the one. Press the red button.")
		elseif o.kind == "her" then
			s.caption("Somebody's breathing. Very close to the microphone.")
			task.wait(1.9)
			if onAir == o and s.alive then s.dim(0.25) s.shake(0.3) s.caption("\"There you are, " .. show.name .. ".\"") s.sound("stab", 0.35, 0.6) end
		else
			if not heard[o] then s.speak(o.kind == "numbers" and "The numbers" or "The wireless", table.concat(lines, " ")) end
			for i, w in lines do
				if onAir ~= o or not s.alive then return end
				s.caption("\"" .. w .. "\"")
				if o.kind == "numbers" and i == #lines then s.dim(0.2) s.shake(0.25) end
				task.wait(1 + #w * 0.055)
			end
			if onAir == o and s.alive then s.caption("(That isn't music. Keep turning.)") end
		end
		heard[o] = true
	end
	s.grab("Knob", {
		at = V(4.1, -2.5, 1.6), normal = FACE, glow = set.Knob,
		enabled = function() return not s.busy end,
		down = function(_, p) last = angleOf(p, C) end,
		move = function(_, p)
			if ((p - C) * V(1, 1, 0)).Magnitude < 0.12 then return end
			local a = angleOf(p, C)
			rot = math.clamp(rot + math.clamp(wrap(last - a), -70, 70), 0, ROUND)
			last = a
		end,
		up = function() end,
	})
	s.grab("Push", {
		glow = set.Push,
		enabled = function() return not s.busy end,
		down = function()
			pressed = 1
			s.sound("tap", 0.7, 0.7)
			local o = onAir
			if not o then s.say("Nothing there but hiss.") return end
			if o.kind == "band" then
				s.busy = true
				s.caption("Lovely. Somebody in the hall starts to hum along.")
				task.wait(1.3)
				if s.alive then s.send("band") end
			elseif o.kind == "numbers" then
				s.dim(0.5) s.shake(0.8) s.sound("stab", 0.6)
				s.caption("\"NUMBER " .. show.number .. ". STAY WHERE YOU ARE.\"")
			else s.say("Not that one. Dot wants something to dance to.") end
		end,
	})
	s.every(function(dt, t)
		local f = rot / ROUND
		local best, d = nil, 1
		for _, o in show.stations do if math.abs(o.at - f) < d then best, d = o, math.abs(o.at - f) end end
		local clear = math.clamp(1.35 - d / NEAR, 0, 1)
		clear = clear * clear * (3 - 2 * clear)
		hiss.Volume = 0.75 * (1 - clear * 0.94) + math.noise(t * 6, 1) * 0.08 * (1 - clear)
		band.Volume = best.kind == "band" and clear * 0.75 or 0
		hers.Volume = best.kind == "her" and clear * 0.8 or 0
		if s.lights[lamp] then s.lights[lamp] = 0.4 + clear * 1.3 end
		set.Glass.Color = rgb(150, 108, 58):Lerp(rgb(255, 214, 130), 0.25 + clear * 0.75)
		if clear > 0.7 then
			since += dt
			if since > 0.3 and onAir ~= best and not s.busy then task.spawn(tuneIn, best) end
		else since = 0 if not s.busy then silence() end end
		if math.floor(rot / 16) ~= clicks then clicks = math.floor(rot / 16) s.sound("tap", 0.1, 2.4) end
		pressed = math.max(0, pressed - dt * 3.5)
		set.Needle:PivotTo(s.world(needle * CFrame.new(f * LONG, 0, 0)))
		set.Knob:PivotTo(s.world(knob * CFrame.Angles(0, 0, math.rad(-rot))))
		set.Push:PivotTo(s.world(push * CFrame.new(0, 0, -0.22 * pressed)))
	end)
end

---------------------------------------------------------------- THE PROJECTOR: pull the film round the rollers, onto the empty reel, and switch on
function games.projector(s, show)
	local set = s.set
	local MID = V(-0.9, -0.1, 1.2)
	local START, TAKE = V(-3.75, 3.7, 1.2), V(-7.4, -3.2, 1.2)
	local rolls, round = {}, {}
	for i = 1, 7 do
		local at = s.home(set["Roller" .. i]).Position
		at = V(at.X, at.Y, 1.2)
		rolls[i], round[i] = at, at + (at - MID).Unit * 0.5 -- the film goes round the outside
	end
	local tab, feed, take, lever = s.home(set.Tab), s.home(set.Feed), s.home(set.Take), s.home(set.Switch)
	local PLAIN, LIT = set.Roller1.Rim.Color, rgb(255, 214, 90)
	local done, held, hand, threaded, on = 0, false, START, false, 0
	local spun, spin = 0, 0
	local film = {}
	for i = 1, 9 do film[i] = s.part({ Size = V(0.62, 0.12, 1), Color = rgb(58, 38, 26), Material = Enum.Material.SmoothPlastic, Reflectance = 0.12, Transparency = 1 }) end
	local rattle
	local function rest() return done == 0 and START or round[done] + (round[done] - MID).Unit * 0.35 + V(0, -0.5, 0) end
	local function draw()
		local points = { START }
		for i = 1, done do table.insert(points, round[i]) end
		table.insert(points, threaded and TAKE + V(0.8, 0.9, 0) or hand)
		for i, p in film do
			local a, b = points[i], points[i + 1]
			local d = a and b and (b - a).Magnitude or 0
			p.Transparency = d > 0.05 and 0 or 1
			if d > 0.05 then
				p.Size = V(0.62, 0.12, d + 0.08)
				p.CFrame = s.world(CFrame.lookAt((a + b) / 2, b, V(0, 0, 1)) * CFrame.Angles(0, 0, math.rad(90)))
			end
		end
	end
	s.grab("Tab", {
		at = V(0, 0, 1.2), normal = FACE, glow = set.Tab, follow = set.Tab,
		enabled = function() return not threaded and not s.busy end,
		down = function() held = true end,
		move = function(_, p)
			if threaded then return end
			local was = hand
			hand = V(p.X, p.Y, 1.2)
			spin = math.min(9, spin + (hand - was).Magnitude * 0.7)
			local nextAt = rolls[done + 1]
			if nextAt and (hand - nextAt).Magnitude < 1.15 then
				done += 1
				s.sound("dial", 0.5, 1.5) s.sound("clink", 0.35, 1.3)
				s.puffAt("Dust", nextAt, 4)
				if done == 3 then s.say("Every picture on the film's the same. A girl, waving.")
				elseif done == 6 then s.say("In these ones she's closer. She isn't waving any more.")
				else s.say(done == 7 and "Now onto the empty reel." or "Round number " .. done .. ". Next is " .. (done + 1) .. ".") end
			elseif not nextAt and (hand - TAKE).Magnitude < 2.2 then
				threaded, held = true, false
				s.show(set.Tab, false)
				s.sound("clink", 0.6, 0.8) s.sound("tap", 0.6, 0.6)
				s.caption("It's threaded. Flick the red switch.")
			end
		end,
		up = function() held = false end,
	})
	s.grab("Switch", {
		glow = set.Switch,
		enabled = function() return not s.busy end,
		down = function()
			s.sound("tap", 0.9, 0.7)
			if not threaded then s.bump(set.Switch, CFrame.Angles(math.rad(-30), 0, 0)) s.say("The film isn't on yet. Pull the end of it round the rollers, 1 to 7.") return end
			s.busy, on = true, 1
			s.ease(set.Switch, lever * CFrame.new(0, 0.5, 0) * CFrame.Angles(math.rad(-70), 0, 0), 14)
			s.sound("zap", 0.3, 0.7)
			rattle = s.loop("tap")
			rattle.LoopRegion, rattle.PlaybackSpeed, rattle.Volume = NumberRange.new(0, 0.09), 1.2, 0.35
			s.caption("Clatter, clatter, clatter...")
			local lens, beam = set.Lens, set.Beam
			lens.Material, lens.Color = Enum.Material.Neon, rgb(255, 240, 200)
			for i = 1, 26 do
				if not s.alive then return end
				beam.Transparency = 0.8 + math.random() * 0.12
				task.wait(0.06)
			end
			s.send("lit")
		end,
	})
	s.every(function(dt, t)
		if not held and not threaded then hand = hand:Lerp(rest(), math.min(1, dt * 9)) end
		local wobble = held and V(0, 0, 0) or V(0, math.sin(t * 3) * 0.05, 0)
		if not threaded then set.Tab:PivotTo(s.world(CFrame.new(hand + wobble))) end
		draw()
		spin = on > 0 and math.min(7, spin + dt * 6) or math.max(0, spin - dt * 9)
		spun += spin * dt
		set.Feed:PivotTo(s.world(feed * CFrame.Angles(0, 0, -spun)))
		set.Take:PivotTo(s.world(take * CFrame.Angles(0, 0, -(on > 0 and spun or 0))))
		for i = 1, 7 do
			local rim = set["Roller" .. i].Rim
			local pulse = i == done + 1 and 0.55 + math.sin(t * 6) * 0.45 or 0
			rim.Color = i <= done and rgb(120, 200, 120):Lerp(PLAIN, 0.35) or PLAIN:Lerp(LIT, pulse)
			rim.Material = i == done + 1 and pulse > 0.6 and Enum.Material.Neon or Enum.Material.Metal
		end
	end)
	s.caption("Pull the end of the film round roller 1.")
end

---------------------------------------------------------------- THE DOLLS' HOUSE: every doll is where somebody really is
function games.dollhouse(s, show)
	local set, map = s.set, workspace:WaitForChild("GrandmaGame")
	local Players = game:GetService("Players")
	local SCALE, MID = 1 / 17, V(0, 0, 47)
	local floors = { Up = set.FloorUp, Down = set.FloorDown, Cellar = set.FloorCellar }
	local homes, tabs, showing, nerve, stared = {}, {}, nil, 0, false
	for n, f in floors do homes[n] = s.home(f) end
	for n in floors do tabs[n] = set["Tab" .. n].Paint end
	local function floorOf(p) return p.Y > 12 and "Up" or p.Y > -10 and "Down" or p.Y > -34 and "Cellar" or "Deep" end
	local function onBoard(p) return V(-(p.X - MID.X) * SCALE, 0.12, -(p.Z - MID.Z) * SCALE) end
	local function turnTo(n)
		if showing == n then return end
		showing = n
		s.sound("creak", 0.3, 1.6)
		for k, f in floors do s.easing[f] = nil f:PivotTo(s.world(homes[k] * CFrame.new(0, k == n and 0.7 or -60, 0))) end
		s.ease(floors[n], homes[n], 10)
	end
	local dolls, hop = {}, {}
	local function doll(o, key, at, dt, t, face)
		local d = dolls[key]
		local here = at ~= nil and floorOf(at) == showing
		if not d then d = { at = V(0, 0, 0), yaw = 0, on = nil } dolls[key] = d end
		if here ~= d.on then d.on = here s.show(o, here) if here then d.at = onBoard(at) end end
		if not here then return end
		local goal = onBoard(at)
		local step = (goal - d.at) * math.min(1, dt * 7)
		d.at += step
		local speed = step.Magnitude / math.max(dt, 1e-3)
		if speed > 0.05 and not face then d.yaw += wrap(math.deg(math.atan2(step.X, step.Z)) - d.yaw) * math.min(1, dt * 8) end
		if face then d.yaw += wrap(-d.yaw) * math.min(1, dt * 2.5) end
		local walk = math.clamp(speed * 1.6, 0, 1)
		o:PivotTo(s.world(CFrame.new(d.at + V(0, math.abs(math.sin(t * 9)) * 0.12 * walk, 0)) * CFrame.Angles(face and math.rad(-38 * face) or 0, math.rad(d.yaw), math.sin(t * 9) * 0.16 * walk)))
	end
	for n in floors do s.grab(n, { glow = set["Tab" .. n], down = function() turnTo(n) end }) end
	local kids = {}
	local slots = Players:GetPlayers()
	table.sort(slots, function(a, b) return a.UserId < b.UserId end)
	for i = 1, 4 do
		local o, player = set["DollKid" .. i], slots[i]
		s.show(o, false)
		if player then
			kids[i] = player
			for _, p in o:GetChildren() do if p:IsA("BasePart") and p.Material == Enum.Material.Fabric and p.Size.Y > 0.38 then p.Color = player:GetAttribute("TeamColour") or p.Color end end
		end
	end
	local own = map:GetAttribute("DollKid" .. Players.LocalPlayer.UserId)
	turnTo(own and floors[floorOf(own)] and floorOf(own) or "Up")
	s.every(function(dt, t)
		local gran = map:GetAttribute("DollGran")
		if show.night then
			nerve = math.min(1, nerve + dt / show.nerve)
			s.clock(1 - nerve)
			if nerve >= 1 and not stared then -- she's looked up
				stared = true
				s.sound("stab", 0.8) s.shake(0.7) s.dim(0.3)
				s.caption("She's looking at YOU.")
				s.send({ live = "seen" })
			end
		end
		doll(set.DollGran, "gran", gran, dt, t, nerve > 0.55 and math.clamp((nerve - 0.55) / 0.4, 0, 1) or nil)
		for i, player in kids do doll(set["DollKid" .. i], i, player.Parent and map:GetAttribute("DollKid" .. player.UserId) or nil, dt, t) end
		for n, paint in tabs do
			local hers = gran and floorOf(gran) == n
			paint.Color = hers and rgb(214, 96, 84):Lerp(rgb(240, 214, 190), 0.5 + math.sin(t * 5) * 0.4) or rgb(228, 218, 190)
		end
		if not stared and t > 0.8 then
			local f = gran and floorOf(gran)
			s.caption(not gran and "Her doll isn't in here." or f == "Deep" and "Her doll's gone. She's somewhere there isn't a floor for." or f == showing and "" or "She's " .. (f == "Up" and "upstairs" or f == "Down" and "downstairs" or "in the cellar") .. ".")
		end
	end)
end

return games
