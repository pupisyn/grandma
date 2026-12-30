-- WALKER: moves people like puppets on a rail. Their roots are anchored, so they CAN'T trip, be shoved or fall over.
-- NOBODY GOES THROUGH A WALL: paths are checked for her width, and every single step is checked against the building
-- (Place.shell(): walls, floors, shut doors, windows) before it's taken.
-- In the building she finds her way with GrandmaNav (her own map of every bit of floor). Out in the village it's Roblox's path finder.
return function(Kit)
local Nav = require(script.Parent:WaitForChild("GrandmaNav"))(Kit)
Kit.Nav = Nav
if not Kit.noHeartbeat then task.spawn(Nav.start) end
local Pathfinding, RunService, Players = game:GetService("PathfindingService"), game:GetService("RunService"), game:GetService("Players")
local Place = Kit.Place
local walkers = {} -- [npc] = state
local UP = Vector3.yAxis
local function flat(v) return Vector3.new(v.X, 0, v.Z) end

local ray = RaycastParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
local function ignore()
	local list = {}
	local junk = Kit.match and Kit.match.junk
	if junk then table.insert(list, junk) end
	local doors = Kit.map:FindFirstChild("Doors")
	if doors then for _, d in doors:GetChildren() do if not d:GetAttribute("Locked") then table.insert(list, d) end end end
	local people = Kit.lobby:FindFirstChild("LobbyPeople")
	if people then table.insert(list, people) end
	for _, p in Players:GetPlayers() do if p.Character then table.insert(list, p.Character) end end
	ray.FilterDescendantsInstances = list
	return ray
end
-- the floor under a point (stairs included)
local function floorAt(p)
	local hit = workspace:Raycast(p + Vector3.new(0, 2.5, 0), Vector3.new(0, -6, 0), ignore())
	return hit and hit.Position.Y or p.Y
end
local doorsFolder = Kit.map:FindFirstChild("Doors")
local function doorOf(part)
	if not doorsFolder or not part:IsDescendantOf(doorsFolder) then return nil end
	local p = part
	while p.Parent ~= doorsFolder do p = p.Parent end
	return p
end
local HEIGHTS = { 1.7, 4.4 }
-- is there building between two floor points, for somebody `half` studs either side of the middle?
-- doorsOpen: unlocked doors don't count (they'll be opened on the way)
local function wallInWay(from, to, half, doorsOpen)
	local params = Place.shell()
	local d = to - from
	if not params or d.Magnitude < 0.01 then return nil end
	local side = flat(d).Magnitude > 0.01 and flat(d).Unit:Cross(UP) or Vector3.xAxis
	for _, h in HEIGHTS do
		for _, s in (half > 0 and { 0, half, -half } or { 0 }) do
			local origin = from + UP * h + side * s
			local left, o = d, origin
			for _ = 1, 4 do
				local hit = workspace:Raycast(o, left, params)
				if not hit then break end
				local door = doorOf(hit.Instance)
				if not (doorsOpen and door and not door:GetAttribute("Locked")) then return hit, door end
				local gone = (hit.Position - o).Magnitude + 1.2
				if gone >= left.Magnitude then break end
				o, left = o + left.Unit * gone, left.Unit * (left.Magnitude - gone)
			end
		end
	end
	return nil
end
local function nearDoor(p)
	for _, d in doorsFolder and doorsFolder:GetChildren() or {} do
		local c = d:GetAttribute("Centre") or d:GetPivot().Position
		if flat(c - p).Magnitude < 5.5 and math.abs(c.Y - p.Y) < 8 then return true end
	end
	return false
end

-- can she just walk straight there? (same height, room for her width all the way, floor all along)
local function clearWalk(from, to)
	if math.abs(from.Y - to.Y) > 1.5 then return false end
	local d = to - from
	if d.Magnitude < 0.5 then return true end
	if wallInWay(from, to, 1.6) then return false end
	if workspace:Spherecast(from + Vector3.new(0, 2.6, 0), 1.4, d, ignore()) then return false end
	for i = 1, math.floor(d.Magnitude / 3) do
		local p = from + d * (i * 3 / d.Magnitude)
		if math.abs(floorAt(p) - p.Y) > 1.6 then return false end
	end
	return true
end
-- round off the corners, but only where the rounded pieces are clear of the walls
local function rounded(points)
	for _ = 1, 2 do
		local out = { points[1] }
		for i = 2, #points - 1 do
			local a, b, c = points[i - 1], points[i], points[i + 1]
			local d1, d2 = (a - b).Magnitude, (c - b).Magnitude
			local p, q = b:Lerp(a, math.min(0.25, 1.5 / math.max(d1, 0.01))), b:Lerp(c, math.min(0.25, 1.5 / math.max(d2, 0.01)))
			if d1 > 0.6 and d2 > 0.6 and not wallInWay(p, q, 1.3, true) then
				table.insert(out, p)
				table.insert(out, q)
			else table.insert(out, b) end
		end
		table.insert(out, points[#points])
		points = out
	end
	return points
end
local function walkable(points, half)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		if wallInWay(a, b, (half > 0 and not nearDoor(a) and not nearDoor(b)) and half or 0, true) then return false end
	end
	return true
end
-- the finder sometimes cuts straight through a thin pillar: go round it instead
local function mend(points, half)
	local out, i = { points[1] }, 2
	while i <= #points do
		local a, b = out[#out], points[i]
		local wide = (half > 0 and not nearDoor(a) and not nearDoor(b)) and half or 0
		local hit, door = wallInWay(a, b, wide, true)
		if hit then
			local p = hit.Instance
			if door or not p:IsA("BasePart") or math.max(p.Size.X, p.Size.Z) > 4 then return nil end
			local mid = Vector3.new(p.Position.X, a.Y, p.Position.Z)
			while #out > 1 and flat(out[#out] - mid).Magnitude < 3.6 do table.remove(out) end
			while i < #points and flat(points[i] - mid).Magnitude < 3.6 do i += 1 end
			a, b = out[#out], points[i]
			local way, done = flat(b - a), false
			if way.Magnitude < 0.1 then return nil end
			local side = way.Unit:Cross(UP)
			for _, far in { 2.6, 3.6 } do
				for _, s in { 1, -1 } do
					local q = mid + side * s * far
					if not done and not wallInWay(a, q, 0.7, true) and not wallInWay(q, b, 0.7, true) then done = true table.insert(out, q) end
				end
			end
			if not done then return nil end
		end
		table.insert(out, b)
		i += 1
	end
	return out
end
-- where the doorways are: middle, the way through, half the width
local gates = {}
for _, d in doorsFolder and doorsFolder:GetChildren() or {} do
	local slab, wide = nil, 0
	for _, l in d:GetChildren() do
		local q = l:FindFirstChild("Slab")
		if q then slab = slab or q wide += math.max(q.Size.X, q.Size.Z) end
	end
	if slab then
		local c = d:GetAttribute("Centre") or d:GetPivot().Position
		local leaf = slab.Parent
		local closed = leaf:GetAttribute("Closed")
		local turnBack = closed and closed * leaf:GetPivot():Inverse() * slab.CFrame or slab.CFrame
		local n = flat(slab.Size.X < slab.Size.Z and turnBack.XVector or turnBack.ZVector)
		if n.Magnitude > 0.5 then table.insert(gates, { c = c, n = n.Unit, half = wide / 2 }) end
	end
end
-- go through the MIDDLE of every doorway, square on, so nobody clips the frame
local function throughDoors(points)
	local out, skip = { points[1] }, nil
	for i = 2, #points do
		local a, b = points[i - 1], points[i]
		for _, g in gates do
			if math.abs(g.c.Y - a.Y) > 7 then continue end
			local da, db = flat(a - g.c):Dot(g.n), flat(b - g.c):Dot(g.n)
			if da * db > 0 or math.abs(da - db) < 0.05 then continue end
			local at = a:Lerp(b, da / (da - db))
			if math.abs(flat(at - g.c):Dot(g.n:Cross(UP))) > g.half + 0.9 then continue end
			local s = da > 0 and 1 or -1
			if da == 0 then s = db < 0 and 1 or -1 end
			local mid = Vector3.new(g.c.X, at.Y, g.c.Z)
			while #out > 1 and flat(out[#out] - mid).Magnitude < 3.2 do table.remove(out) end
			if flat(out[#out] - mid).Magnitude > 3 then table.insert(out, mid + g.n * s * 2.8) end
			table.insert(out, mid)
			table.insert(out, mid - g.n * s * 2.8)
			skip = mid
		end
		if i == #points or not skip or flat(b - skip).Magnitude >= 3.2 then table.insert(out, b) end
	end
	return walkable(out, 0.5) and out or points
end
local OFFS = { Vector3.zero, Vector3.new(3, 0, 0), Vector3.new(-3, 0, 0), Vector3.new(0, 0, 3), Vector3.new(0, 0, -3), Vector3.new(5, 0, 5), Vector3.new(-5, 0, -5) }
local function compute(npc, from, to)
	local height = math.min(npc.height + 0.5, 8)
	-- roomy first; only squeeze if there's no other way
	for _, try in { { 2.2, height, 1.2, 1 }, { 1.8, height, 1, 1 }, { 1.8, 5, 0.9, #OFFS }, { 1.3, 5, 0.6, #OFFS }, { 1, 5, 0, #OFFS } } do
		for i = 1, try[4] do
			local path = Pathfinding:CreatePath({ AgentRadius = try[1], AgentHeight = try[2], AgentCanJump = false, WaypointSpacing = 4 })
			local ok = pcall(path.ComputeAsync, path, from, to + OFFS[i])
			if ok and path.Status == Enum.PathStatus.Success then
				local points = {}
				for _, wp in path:GetWaypoints() do table.insert(points, wp.Position) end
				local good = #points > 1 and mend(points, try[3])
				if good then return throughDoors(good) end
				break
			end
		end
	end
	return nil
end
local function state(npc)
	local s = walkers[npc]
	if not s then
		local look = npc.root.CFrame.LookVector
		s = { feet = npc.root.Position - UP * npc.foot, yaw = math.atan2(-look.X, -look.Z), speed = 0, want = 0, wrote = npc.root.CFrame, lastPath = 0, fails = 0, lastMove = 0, lastAt = 0, door = 0 }
		walkers[npc] = s
	end
	return s
end

local W = {}
local function indoors(p) return Nav.ready and p.Z > 1200 end
-- in the building: straight at it if there's nothing in the way, and round the corners if there is
local function goInside(npc, s, goal, now)
	if s.busy then s.busy, s.token = false, nil end
	if now >= (s.nextLook or 0) then
		s.nextLook = now + 0.09
		if Nav.clear(s.feet, goal) then
			s.goal, s.points, s.i, s.direct, s.fails, s.detours = goal, { goal }, 1, true, 0, 0
			return
		end
	elseif s.direct and s.points then return end
	local fresh = not s.direct and s.points and s.goal
	if fresh and (s.goal - goal).Magnitude < 1.6 then return end
	if now - s.lastPath < (fresh and (s.long and 0.8 or 0.24) or 0.06) or now - (s.bad or -9) < 0.12 then return end
	s.lastPath, s.direct = now, false
	local points, length, reached = Nav.path(s.feet, goal, npc.keys)
	if not points or #points < 2 then
		s.fails += 1
		s.points, s.goal, s.bad = nil, nil, now
		return
	end
	s.long, s.partial = length > 85, not reached
	if not reached and length < 2 then -- as near as she can get
		s.fails += 1
		s.points, s.goal, s.bad, s.done = nil, nil, now, true
		return
	end
	s.fails = 0
	s.goal, s.points, s.i, s.detours = goal, rounded(throughDoors(points)), 2, 0
end
-- head for a place. Call it as often as you like
function W.go(npc, goal, speed)
	local s = state(npc)
	s.want, s.face, s.done = speed, nil, false
	local now = os.clock()
	if indoors(s.feet) and indoors(goal) then return goInside(npc, s, goal, now) end
	if s.goal and (s.goal - goal).Magnitude < 2.5 and (s.points or s.busy) then return end
	if s.busy or now - s.lastPath < 0.35 or now - (s.bad or -9) < 0.5 then return end
	s.lastPath = now
	if clearWalk(s.feet, goal) then
		s.goal, s.points, s.i, s.fails = goal, { goal }, 1, 0
		return
	end
	s.busy, s.goal = true, goal
	local token = {}
	s.token = token
	task.spawn(function()
		local points = compute(npc, s.feet + UP * 0.3, goal)
		if s.token ~= token then return end
		s.busy = false
		if not points then
			s.fails += 1
			s.points, s.goal = nil, nil
			return
		end
		s.fails = 0
		-- she has moved on while the path was being worked out: skip what's behind her
		local from = 1
		for i = 2, math.min(#points, 4) do
			if flat(points[i] - s.feet).Magnitude < flat(points[i] - points[i - 1]).Magnitude then from = i end
		end
		local trimmed = { s.feet }
		for i = math.max(from, 2), #points do table.insert(trimmed, points[i]) end
		s.points, s.i, s.detours = rounded(trimmed), 2, 0
	end)
end
function W.stop(npc)
	local s = walkers[npc]
	if s then s.points, s.goal, s.want, s.token, s.busy, s.direct, s.nextLook = nil, nil, 0, nil, false, false, 0 end
end
function W.partial(npc) local s = walkers[npc] return s ~= nil and s.partial == true end -- she can't get right up to it
-- stand still and turn towards something
function W.face(npc, at)
	W.stop(npc)
	state(npc).face = at
end
function W.reset(npc) local s = walkers[npc] if s then s.fails = 0 end end
-- walk a route that's already been worked out
function W.follow(npc, points, speed)
	local s = state(npc)
	s.detours = 0
	s.points, s.i, s.want, s.goal, s.token, s.busy, s.done, s.face = rounded(points), 2, speed, points[#points], nil, false, false, nil
end
function W.arrived(npc) local s = walkers[npc] return s ~= nil and s.done == true end
function W.failed(npc) local s = walkers[npc] return s ~= nil and s.fails >= 2 end
function W.fails(npc) local s = walkers[npc] return s and s.fails or 0 end
function W.feet(npc) local s = walkers[npc] return s and s.feet or npc.root.Position - UP * npc.foot end
function W.speed(npc) local s = walkers[npc] return s and s.speed or 0 end

local function turn(s, dir, dt, rate)
	local want = math.atan2(-dir.X, -dir.Z)
	local d = (want - s.yaw + math.pi) % (math.pi * 2) - math.pi
	local step = math.clamp(d, -rate * dt, rate * dt)
	s.yaw += step
	return math.abs(d)
end

local function swungOpen(door)
	for _, leaf in door:GetChildren() do
		local closed = leaf:GetAttribute("Closed")
		if closed and leaf:GetPivot().Rotation:ToObjectSpace(closed.Rotation).LookVector.Z > -0.3 then return true end
	end
	return false
end
local function openFor(npc, door, s, now)
	if door:GetAttribute("Locked") and not npc.keys then return false end
	if Kit.openDoor then Kit.openDoor(door.Name, 7, s.speed > 14) end
	local c = door:GetAttribute("Centre")
	if not c or flat(c - s.feet).Magnitude < 2.6 then s.wait = now + (s.speed > 13 and 0.1 or 0.3) end -- (at a run she barges straight through)
	return true
end
-- one step, never through anything. Returns the new feet, or nil to stay put
local function safeStep(npc, s, to, now)
	local d = to - s.feet
	local along = flat(d).Magnitude
	if along < 0.01 then return to end
	local dir = d.Unit
	local hit, door = wallInWay(s.feet, to + dir * 0.8, 0.7)
	if not hit then return to end
	if door and not swungOpen(door) then -- shut, or still swinging: wait for it
		if not openFor(npc, door, s, now) then s.stuck = true end
		return nil
	end
	if door then return to end -- it's open: she pushes past it
	-- something in the way (a corner): head for a later bit of the route, or step round it
	s.detours = s.detours or 0
	if s.points and s.detours < 8 then
		for k = math.min(#s.points, s.i + 3), s.i + 1, -1 do
			if not wallInWay(s.feet, s.points[k], 0.7) then s.i, s.detours = k, s.detours + 1 return nil end
		end
		local aim = s.points[math.min(#s.points, s.i + 1)]
		local fwd = flat(aim - s.feet).Magnitude > 0.1 and flat(aim - s.feet).Unit or flat(dir).Unit
		local side = fwd:Cross(UP)
		for _, far in { 1.5, 2.5, 3.5, 4.5 } do
			for _, way in { 1, -1 } do
				local q = s.feet + side * far * way
				if not wallInWay(s.feet, q, 0.4) and not wallInWay(q, q + fwd * 3, 0.5) then
					table.insert(s.points, s.i, q)
					table.insert(s.points, s.i + 1, q + fwd * 3)
					s.detours += 1
					return nil
				end
			end
		end
	end
	-- slide along it instead
	local n = flat(hit.Normal)
	if n.Magnitude > 0.1 then
		n = n.Unit
		local slide = flat(d) - n * flat(d):Dot(n) + n * along * 0.35
		if slide.Magnitude > 0.02 then
			local next = s.feet + slide.Unit * along
			if not wallInWay(s.feet, next + slide.Unit * 0.5, 0) then return next end
		end
	end
	-- a near miss with the side of her: the middle is clear, so carry on
	if not wallInWay(s.feet, to + dir * 0.6, 0) then return to end
	s.stuck = true
	return nil
end

function W.tick(dt, now)
	for npc, s in walkers do
		if not npc.model.Parent then walkers[npc] = nil continue end
		if npc.seat then s.points, s.goal = nil, nil continue end
		-- somebody else moved them (npc.put): carry on from there
		if (npc.root.Position - s.wrote.Position).Magnitude > 0.3 then
			local look = npc.root.CFrame.LookVector
			s.feet, s.yaw, s.wrote = npc.root.Position - UP * npc.foot, math.atan2(-look.X, -look.Z), npc.root.CFrame
			s.points, s.goal, s.token, s.busy, s.speed = nil, nil, nil, false, 0
		end
		if s.points and not s.points[s.i] then s.points, s.done = nil, true end -- a route with nowhere left to go: she's there
		local turning = 0
		local point = s.points and s.points[s.i]
		if point and now < (s.wait or 0) then
			s.speed = s.want > 13 and s.speed * math.max(0, 1 - 3 * dt) or 0 -- waiting for a door to swing
		elseif point then
			local off = turn(s, flat(point - s.feet).Magnitude > 0.05 and flat(point - s.feet) or Vector3.new(-math.sin(s.yaw), 0, -math.cos(s.yaw)), dt, s.want > 14 and 9 or 6.5)
			-- slow down for sharp corners, speed up gently (not so gently when she's after somebody)
			local target = s.want * math.clamp(1.3 - off * 0.5, s.want > 11 and 0.42 or 0.25, 1)
			s.speed += math.clamp(target - s.speed, -40 * dt, (s.want > 11 and 34 or 16) * dt)
			local step = s.speed * dt
			-- a shut door just ahead: open it before she gets there
			if doorsFolder and now > s.door then
				local way = flat(point - s.feet)
				local hit, door
				if way.Magnitude > 0.05 then hit, door = wallInWay(s.feet, s.feet + way.Unit * (3 + s.speed * 0.28), 0) end
				if hit and door and not swungOpen(door) then s.door = now + 0.25 openFor(npc, door, s, now) end
			end
			while point and step > 0 do
				-- only distance along the ground counts: a rug or a step can sit higher than the route says
				local d = point - s.feet
				local along = flat(d).Magnitude
				local to, used
				if along <= step then
					to = Vector3.new(point.X, math.abs(d.Y) > 1.5 and point.Y or s.feet.Y, point.Z)
					used = along
				else
					to = s.feet + d * (step / along)
					used = step
				end
				local got = safeStep(npc, s, to, now)
				if not got then s.speed = 0 point = s.points[s.i] break end
				s.feet = got
				step -= math.max(used, 0.001)
				if along <= used + 0.001 and got == to then
					s.i += 1
					point = s.points[s.i]
				end
			end
			-- shuffling about on one spot: think again
			if not s.markAt or now - s.markAt > 1.1 then
				if s.mark and s.markAt and now - s.markAt < 1.6 and flat(s.feet - s.mark).Magnitude < 0.9 and s.want > 3 and now > (s.wait or 0) + 0.3 then s.stuck = true end
				s.mark, s.markAt = s.feet, now
			end
			if s.stuck then -- walls win: forget this route, and remember not to come this way for a bit
				s.stuck = false
				local ahead = point or s.points[#s.points]
				if indoors(s.feet) and ahead and flat(ahead - s.feet).Magnitude > 0.3 then Nav.avoid(s.feet + flat(ahead - s.feet).Unit * math.min(3, flat(ahead - s.feet).Magnitude), 6) end
				s.points, s.goal, s.speed, point, s.direct = nil, nil, 0, nil, false
				s.nextLook = now + 0.6
				s.stuckCount = (s.stuckCount or 0) + 1
				s.fails += 1
				s.bad = now
			elseif not point then s.points, s.done = nil, true end
		else
			s.speed = math.max(0, s.speed - 30 * dt)
			if s.face then
				local d = flat(s.face - s.feet)
				if d.Magnitude > 0.5 and turn(s, d, dt, 4) > 0.15 then turning = 2 end
			end
		end
		if point or s.speed > 0 or turning > 0 or s.settle then
			s.settle = point ~= nil or turning > 0
			local y = floorAt(s.feet)
			if math.abs(y - s.feet.Y) < 2.5 then s.feet = Vector3.new(s.feet.X, s.feet.Y + (y - s.feet.Y) * math.min(1, dt * 14), s.feet.Z) end
			local cf = CFrame.new(s.feet + UP * npc.foot) * CFrame.Angles(0, s.yaw, 0)
			npc.root.CFrame = cf
			s.wrote = npc.root.CFrame
			if now - s.lastAt > 0.045 then s.lastAt = now npc.model:SetAttribute("At", cf) end
		end
		if now - s.lastMove > 0.066 and (point or s.speed > 0 or turning > 0 or s.moving) then
			s.lastMove = now
			local v = s.speed > 0.3 and s.speed or turning
			s.moving = v > 0 or npc.gait > 0 -- keep going until her legs have really stopped
			npc.move(v)
		end
	end
end
if not Kit.noHeartbeat then
	RunService.Heartbeat:Connect(function(dt) W.tick(math.min(dt, 0.1), os.clock()) end)
end
W.wallInWay, W.compute, W.Nav = wallInWay, compute, Nav
W.walkers = walkers
return W
end
