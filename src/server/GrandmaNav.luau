--!native
--!optimize 2
-- NAV: Grandma's own map of the building, in her head. Once, when the server starts, we feel out every bit of floor she can
-- stand on (a grid, 2 studs apart) and which bits join up. After that, finding a way is instant and she can't get lost:
-- if you're somewhere she can't stand, she comes to the nearest place she can.
return function(Kit)
local Place, map, AREAS = Kit.Place, Kit.map, Kit.AREAS
local Nav = { ready = false, rooms = {} }
local O = Place.ORIGIN
local STEP = 2
local X1, X2, Z1, Z2 = -58, 58, -62, 131 -- (in steps)
local UP = Vector3.yAxis
local floor, sqrt, abs = math.floor, math.sqrt, math.abs

local P, LINKS, COST, GATE, EDGE = {}, {}, {}, {}, {} -- [id] = where it is, who it joins, how tight it is, the door it's in, steps from the nearest wall
local cols = {} -- [column] = ids, top to bottom
local REGION, DOORWAYS = {}, {} -- which side of the doors it's on, and [door] = the regions it joins
local LAND = {} -- a few far corners of the building, and how far everywhere is from each (that's how she knows which stairs to take)
local gates = {} -- things that open and shut: { shut = f(keys) }
local function key(ix, iz) return (ix + 200) * 1000 + iz + 300 end
local function cell(v, o) return floor((v - o) / STEP + 0.5) end

local ray, over = RaycastParams.new(), OverlapParams.new()
ray.FilterType, ray.RespectCanCollide = Enum.RaycastFilterType.Exclude, true
over.FilterType, over.RespectCanCollide, over.MaxParts = Enum.RaycastFilterType.Exclude, true, 1
local shelf = AREAS.cellar.Props:FindFirstChild("HidingShelf")

---------------------------------------------------------------- FEELING OUT THE FLOOR
local function scan(ix, iz)
	local x, z, y, low = O.X + ix * STEP, O.Z + iz * STEP, O.Y + 36, O.Y - 47
	for _ = 1, 16 do
		local hit = workspace:Raycast(Vector3.new(x, y, z), Vector3.new(0, low - y, 0), ray)
		if not hit then return end
		local at = hit.Position
		y = at.Y - 0.3
		if hit.Normal.Y > 0.6 and at.Y < O.Y + 19.6 and not workspace:Raycast(at + UP * 0.4, UP * 4.9, ray)
			and #workspace:GetPartBoundsInBox(CFrame.new(at + UP * 3.35), Vector3.new(1.5, 4, 1.5), over) == 0 then
			local id = #P + 1
			P[id], LINKS[id] = at, {}
			local k = key(ix, iz)
			local c = cols[k]
			if c then c[#c + 1] = id else cols[k] = { id } end
		end
	end
end
local function joined(a, b)
	local d = b - a
	local rise = abs(d.Y)
	if rise > 2.4 or workspace:Raycast(a + UP * 2.6, d, ray) then return false end
	if rise > 0.95 then -- stairs, yes. The edge of a table, no
		local mid = workspace:Raycast((a + b) / 2 + UP * 2.4, UP * -5, ray)
		if not mid or abs(mid.Position.Y - (a.Y + b.Y) / 2) > 0.62 then return false end
	end
	return true
end
local function join(a, b) LINKS[a][#LINKS[a] + 1] = b LINKS[b][#LINKS[b] + 1] = a end
local HALF = { { 1, 0 }, { 0, 1 }, { 1, 1 }, { 1, -1 } }

local heap, val, size = {}, {}, 0
local function push(id, f)
	size += 1
	local i = size
	while i > 1 do
		local p = i // 2
		if val[p] <= f then break end
		heap[i], val[i] = heap[p], val[p]
		i = p
	end
	heap[i], val[i] = id, f
end
local function pop()
	local top, id, f = heap[1], heap[size], val[size]
	size -= 1
	local i = 1
	while true do
		local c = i * 2
		if c > size then break end
		if c < size and val[c + 1] < val[c] then c += 1 end
		if val[c] >= f then break end
		heap[i], val[i] = heap[c], val[c]
		i = c
	end
	if size > 0 then heap[i], val[i] = id, f end
	return top
end
local function build(budget)
	local skip = { map.Doors, map.Lobby }
	local stuff = map:FindFirstChild("MatchStuff")
	if stuff then table.insert(skip, stuff) end
	for _, n in { "BlockA", "BlockB", "BlockC", "FrontLock" } do table.insert(skip, AREAS.house[n]) end
	if shelf then table.insert(skip, shelf) end
	for _, p in game:GetService("Players"):GetPlayers() do if p.Character then table.insert(skip, p.Character) end end
	ray.FilterDescendantsInstances, over.FilterDescendantsInstances = skip, skip
	local t0 = os.clock()
	local function breathe() if os.clock() - t0 > budget then task.wait() t0 = os.clock() end end
	for ix = X1, X2 do for iz = Z1, Z2 do scan(ix, iz) breathe() end end
	-- who joins who
	for ix = X1, X2 do
		for iz = Z1, Z2 do
			local here = cols[key(ix, iz)]
			if here then
				for _, h in HALF do
					local there = cols[key(ix + h[1], iz + h[2])]
					if there then
						for _, a in here do
							for _, b in there do if abs(P[a].Y - P[b].Y) < 2.5 and joined(P[a], P[b]) then join(a, b) end end
						end
					end
				end
				breathe()
			end
		end
	end
	-- doors: one more spot, right in the middle of each, so she always goes through square on
	for _, d in map.Doors:GetChildren() do
		local slab, wide = nil, 0
		for _, l in d:GetChildren() do local q = l:FindFirstChild("Slab") if q then slab = slab or q wide += math.max(q.Size.X, q.Size.Z) end end
		if not slab then continue end
		local c = d:GetAttribute("Centre") or d:GetPivot().Position
		local closed = slab.Parent:GetAttribute("Closed")
		local cf = closed and closed * slab.Parent:GetPivot():Inverse() * slab.CFrame or slab.CFrame
		local n = (slab.Size.X < slab.Size.Z and cf.XVector or cf.ZVector) * Vector3.new(1, 0, 1)
		if n.Magnitude < 0.5 then continue end
		n = n.Unit
		local g = #gates + 1
		gates[g] = { door = d, c = c, n = n, half = wide / 2, shut = function(keys) return not keys and d:GetAttribute("Locked") == true end }
		local side = n:Cross(UP)
		local down = workspace:Raycast(c + UP * 0.5, UP * -9, ray)
		local mid
		if down then
			mid = #P + 1
			P[mid], LINKS[mid], GATE[mid] = down.Position, {}, g
			local k = key(cell(c.X, O.X), cell(c.Z, O.Z))
			cols[k] = cols[k] or {}
			table.insert(cols[k], mid)
		end
		local cx, cz = cell(c.X, O.X), cell(c.Z, O.Z)
		for ix = cx - 5, cx + 5 do
			for iz = cz - 5, cz + 5 do
				for _, id in cols[key(ix, iz)] or {} do
					local q = P[id] - c
					if id ~= mid and down and abs(P[id].Y - down.Position.Y) < 2.5 then
						local through, along = abs(q:Dot(n)), abs(q:Dot(side))
						if through < 1.7 and along < wide / 2 + 0.6 then GATE[id] = g end
						if through < 4 and along < 2.4 and not workspace:Raycast(P[id] + UP * 2.6, down.Position - P[id], ray) then join(id, mid) end
					end
				end
			end
		end
	end
	local function box(name, cf, size, shut) -- something else that can be in the way
		local g = #gates + 1
		gates[g] = { name = name, shut = shut }
		for id, p in P do
			local q = cf:PointToObjectSpace(p + UP * 3)
			if abs(q.X) < size.X / 2 + 1.6 and abs(q.Y) < size.Y / 2 + 3 and abs(q.Z) < size.Z / 2 + 1.6 then GATE[id] = g end
		end
	end
	for _, n in { "BlockA", "BlockB", "BlockC", "FrontLock" } do
		local b = AREAS.house[n]
		local cf, size = b:GetBoundingBox()
		local one = b:FindFirstChildWhichIsA("BasePart")
		box(n, cf, size, function() return one.CanCollide end)
	end
	if shelf then
		local cf, size = shelf:GetBoundingBox()
		local home = shelf:GetAttribute("Home")
		if home then cf = home * shelf:GetPivot():ToObjectSpace(cf) end
		box("shelf", cf, size, function() return not (Kit.match and Kit.match.shelfOpen) end)
	end
	breathe()
	-- which bits can you actually get to? (not the tops of wardrobes)
	local start = map.Hall.Spots.PlayerStart.Position
	local first, best
	for id, p in P do local d = (p - start).Magnitude if not best or d < best then first, best = id, d end end
	local main, list = { [first] = true }, { first }
	local i = 1
	while list[i] do
		for _, n in LINKS[list[i]] do if not main[n] then main[n] = true list[#list + 1] = n end end
		i += 1
	end
	Nav.main, Nav.count, Nav.all = main, #list, #P
	-- how close to the furniture? (she likes the middle)
	local ring = {}
	for _, id in list do if #LINKS[id] < 8 then EDGE[id] = 0 ring[#ring + 1] = id end end
	i = 1
	while ring[i] do
		local e = EDGE[ring[i]]
		if e < 4 then for _, n in LINKS[ring[i]] do if not EDGE[n] then EDGE[n] = e + 1 ring[#ring + 1] = n end end end
		i += 1
	end
	for _, id in list do local e = EDGE[id] or 5 COST[id] = GATE[id] and 1 or e == 0 and 1.9 or e == 1 and 1.35 or e == 2 and 1.1 or 1 end
	-- which side of the doors
	local regions = 0
	for _, id in list do
		if not REGION[id] and not GATE[id] then
			regions += 1
			local q, n = { id }, 1
			REGION[id] = regions
			while q[n] do
				for _, k in LINKS[q[n]] do if not REGION[k] and not GATE[k] then REGION[k] = regions q[#q + 1] = k end end
				n += 1
			end
			breathe()
		end
	end
	for _, id in list do
		local g = GATE[id]
		if g then
			DOORWAYS[g] = DOORWAYS[g] or {}
			for _, k in LINKS[id] do
				if REGION[k] then DOORWAYS[g][REGION[k]] = true
				elseif GATE[k] ~= g then DOORWAYS[g][-GATE[k]] = true end -- (one straight into another)
			end
		end
	end
	Nav.regions = regions
	-- far corners
	local nearestCorner = {}
	for l = 1, 7 do
		local from, far = first, -1
		for _, id in list do local d = nearestCorner[id] or (P[id] - P[first]).Magnitude if d > far then from, far = id, d end end
		local D, done = { [from] = 0 }, {}
		size = 0
		push(from, 0)
		local n = 0
		while size > 0 do
			local id = pop()
			if done[id] then continue end
			done[id] = true
			n += 1
			if n % 300 == 0 then breathe() end
			local d, p = D[id], P[id]
			for _, k in LINKS[id] do
				if not done[k] then
					local t = d + (P[k] - p).Magnitude * COST[k]
					if not D[k] or t < D[k] then D[k] = t push(k, t) end
				end
			end
		end
		LAND[l] = D
		for id, d in D do if not nearestCorner[id] or d < nearestCorner[id] then nearestCorner[id] = d end end
	end
	-- a few good places to stand in every room
	for k, r in Place.ROOMS do
		local inside = {}
		for _, id in list do
			local q = P[id] - O
			if q.X > r.x1 + 1 and q.X < r.x2 - 1 and q.Z > r.z1 + 1 and q.Z < r.z2 - 1 and abs(q.Y - r.y) < 1.6 and not GATE[id] then inside[#inside + 1] = id end
		end
		local got = {}
		if #inside > 0 then
			local want = math.clamp(floor(#inside / 90) + 1, 1, 6)
			for n = 1, want do
				local pick, score
				for _, id in inside do
					local s = (EDGE[id] or 5) * 2.5
					if n == 1 then s -= (P[id] - r.centre).Magnitude * 0.3
					else
						local near = math.huge
						for _, g in got do near = math.min(near, (P[id] - g).Magnitude) end
						s += near
					end
					if not score or s > score then pick, score = id, s end
				end
				got[n] = P[pick]
			end
		end
		Nav.rooms[k] = got
		breathe()
	end
	Nav.list = list
	Nav.ready = true
end
-- a random bit of floor in one of these areas (clear = steps away from the nearest wall or chair)
function Nav.random(rng, areas, clear)
	for _ = 1, 60 do
		local id = Nav.list[rng:NextInteger(1, #Nav.list)]
		if (EDGE[id] or 5) >= clear and not GATE[id] and areas[Place.areaAt(P[id])] and Place.roomAt(P[id]) then return P[id] end
	end
	return nil
end

---------------------------------------------------------------- ASKING IT THINGS
local blocked, blockedUntil = {}, {} -- places she got stuck: keep away for a bit
local shut = {}
local function look(keys) for g, gate in gates do shut[g] = gate.shut(keys) end end
local function wall(a, b) return Place.wallBetween(a + UP * 2.4, b + UP * 2.4, 0) end
-- the nearest bit of floor she can stand on (feet = where somebody's feet are, more or less)
local function nearest(feet, far)
	local cx, cz = cell(feet.X, O.X), cell(feet.Z, O.Z)
	local main, found = Nav.main, {}
	for ring = 0, far or 4 do
		for ix = cx - ring, cx + ring do
			local rim = ix == cx - ring or ix == cx + ring
			for iz = cz - ring, cz + ring, (rim or ring == 0) and 1 or ring * 2 do
				local c = cols[key(ix, iz)]
				if c then
					for _, id in c do
						local p = P[id]
						local dy = feet.Y - p.Y
						if main[id] and dy > -2.4 and dy < 5.5 then
							local dx, dz = feet.X - p.X, feet.Z - p.Z
							found[#found + 1] = { id, dx * dx + dz * dz + dy * dy * 0.5 }
						end
					end
				end
			end
		end
		if #found >= 4 then break end
	end
	if #found == 0 then return nil end
	table.sort(found, function(a, b) return a[2] < b[2] end)
	for i = 1, math.min(#found, 7) do if not wall(P[ found[i][1] ], Vector3.new(feet.X, math.max(feet.Y, P[ found[i][1] ].Y), feet.Z)) then return found[i][1], sqrt(found[i][2]) end end
	return found[1][1], sqrt(found[1][2])
end
function Nav.spot(pos, far)
	if not Nav.ready then return nil end
	local id, d = nearest(pos, far)
	return id and P[id] or nil, d
end
local function on(x, z, y) -- the bit of floor at this very place
	local c = cols[key(cell(x, O.X), cell(z, O.Z))]
	if not c then return nil end
	for _, id in c do if abs(P[id].Y - y) < 1.7 and Nav.main[id] and COST[id] then return id end end
	return nil
end
-- can she walk straight there? (floor all the way, nothing in the way, no doors)
local function straight(a, b, slackA, slackB)
	local dx, dz = b.X - a.X, b.Z - a.Z
	local len = sqrt(dx * dx + dz * dz)
	if len < 0.6 then return abs(b.Y - a.Y) < 3 end
	local ux, uz, y = dx / len, dz / len, a.Y
	local s = 0
	while s < len do
		s = math.min(s + 0.9, len)
		local id = on(a.X + ux * s, a.Z + uz * s, y)
		if id then
			if GATE[id] then return false end
			y = P[id].Y
		elseif s > slackA and s < len - slackB then return false end
	end
	return abs(y - b.Y) < 3.5
end
function Nav.clear(a, b)
	return Nav.ready and straight(a, b, 1.2, 1.8) and not wall(a, Vector3.new(b.X, math.max(a.Y, math.min(b.Y, a.Y + 1)), b.Z))
end
function Nav.avoid(pos, secs) -- she got stuck here. Try round the other way
	local id = Nav.ready and nearest(pos, 2)
	if not id then return end
	local till = os.clock() + (secs or 6)
	blocked[id], blockedUntil[id] = 6, till
	for _, n in LINKS[id] do blocked[n], blockedUntil[n] = 4, till end
end

-- with the doors as they are now, can you get from here to there at all?
local function joinedUp(a, b)
	local seen, list, want = {}, {}, {}
	local function add(set, id) if REGION[id] then set[REGION[id]] = true elseif GATE[id] and not shut[GATE[id]] then for r in DOORWAYS[GATE[id]] or {} do set[r] = true end end end
	add(seen, a)
	add(want, b)
	if GATE[a] and not next(seen) then for r in DOORWAYS[GATE[a]] or {} do seen[r] = true end end -- (standing in a shut doorway: out she comes)
	for r in seen do list[#list + 1] = r end
	local i = 1
	while list[i] do
		if want[list[i]] then return true end
		for g, sides in DOORWAYS do
			if not shut[g] and (sides[list[i]] or list[i] == -g) then
				if not seen[-g] then seen[-g] = true list[#list + 1] = -g end
				for r in sides do if not seen[r] and (r > 0 or not shut[-r]) then seen[r] = true list[#list + 1] = r end end
			end
		end
		i += 1
	end
	return false
end
function Nav.reach(from, to, keys)
	if not Nav.ready then return true end
	local a, b = nearest(from, 5), nearest(to, 6)
	if not a or not b then return false end
	look(keys)
	return joinedUp(a, b)
end
local G, FROM, MARK, DONE, run = {}, {}, {}, {}, 0
-- the way from one pair of feet to another. Returns the corners to walk to, how long it is, and whether it gets all the way there
function Nav.path(from, to, keys, limit)
	if not Nav.ready then return nil end
	local a, b = nearest(from, 5), nearest(to, 6)
	if not a or not b then return nil end
	look(keys)
	local now = os.clock()
	run += 1
	size = 0
	local goal = P[b]
	if not joinedUp(a, b) then limit = 900 end -- (as near as she can get, then)
	local l1, l2, l3, l4, l5, l6, l7 = LAND[1], LAND[2], LAND[3], LAND[4], LAND[5], LAND[6], LAND[7]
	local g1, g2, g3, g4, g5, g6, g7 = l1[b], l2[b], l3[b], l4[b], l5[b], l6[b], l7[b]
	local best, bestH = a, (P[a] - goal).Magnitude
	G[a], FROM[a], MARK[a] = 0, nil, run
	push(a, bestH)
	local n, reached = 0, false
	while size > 0 do
		local id = pop()
		if DONE[id] == run then continue end
		DONE[id] = run
		if id == b then reached = true break end
		n += 1
		if n > (limit or 14000) then break end
		local p, g = P[id], G[id]
		for _, k in LINKS[id] do
			if DONE[k] == run then continue end
			local gate = GATE[k]
			if gate and shut[gate] then continue end
			local q = P[k]
			local cost = COST[k] or 1
			local bad = blocked[k]
			if bad then if blockedUntil[k] > now then cost += bad else blocked[k] = nil end end
			local t = g + (q - p).Magnitude * cost
			if MARK[k] ~= run or t < G[k] then
				MARK[k], G[k], FROM[k] = run, t, id
				local h = (q - goal).Magnitude
				if h < bestH then best, bestH = k, h end
				h = math.max(h, abs(l1[k] - g1), abs(l2[k] - g2), abs(l3[k] - g3), abs(l4[k] - g4), abs(l5[k] - g5), abs(l6[k] - g6), abs(l7[k] - g7))
				push(k, t + h * 1.04)
			end
		end
	end
	if not reached then b = best end
	local ids, id = {}, b
	while id do ids[#ids + 1] = id id = FROM[id] end
	-- (it's back to front) straighten it out: from each corner, as far as she can see to walk
	local out, i, length = { from }, #ids, 0
	local at = from
	while i >= 1 do
		local far = i
		for j = math.max(1, i - 26), i - 1 do
			if straight(at, P[ ids[j] ], 1.2, 0) then far = j break end
		end
		-- doors: always stop in the middle of one
		for j = i, far + 1, -1 do if GATE[ ids[j] ] and gates[ GATE[ ids[j] ] ].door then far = j break end end
		local p = P[ ids[far] ]
		if (p - at).Magnitude > 0.8 or far == 1 then length += (p - at).Magnitude out[#out + 1] = p at = p end
		i = far - 1
	end
	if reached and straight(at, to, 1.2, 1.8) and not wall(at, Vector3.new(to.X, math.max(at.Y, math.min(to.Y, at.Y + 1)), to.Z)) then
		length += (to - at).Magnitude
		out[#out + 1] = Vector3.new(to.X, at.Y, to.Z)
	end
	return out, length, reached, n
end
-- how far is it on foot? (for hearing: sound goes round corners, not through walls)
function Nav.far(from, to, limit)
	local _, length, reached = Nav.path(from, to, true, limit or 2500)
	return reached and length or nil
end
function Nav.start(budget) -- (runs in the background)
	local t = os.clock()
	build(budget or 0.006)
	Nav.took = os.clock() - t
end
Nav.P, Nav.LINKS, Nav.GATE, Nav.gates, Nav.COST = P, LINKS, GATE, gates, COST
return Nav
end
