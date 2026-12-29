-- CHECKS over the map. Edit only.
--   local C = require(game.ServerStorage.GrandmaV4.Tools.GrandmaChecks:Clone())
--   C.flicker(folder, fix)   surfaces in exactly the same place (z-fighting). fix = nudge them apart
local C = {}
local MAP = workspace:WaitForChild("GrandmaGame")
local V = Vector3.new
local Block, Cyl = Enum.PartType.Block, Enum.PartType.Cylinder

local function faces(p)
	if p.Transparency > 0.93 then return nil end
	local s, cf = p.Size / 2, p.CFrame
	local x, y, z, at = cf.XVector, cf.YVector, cf.ZVector, cf.Position
	if p:IsA("WedgePart") then
		return { { -y, at - y * s.Y, x, z, s.X, s.Z }, { z, at + z * s.Z, x, y, s.X, s.Y } }
	end
	if not p:IsA("Part") then return nil end
	if p:FindFirstChildOfClass("SpecialMesh") or p.Shape == Enum.PartType.Ball then return nil end
	if p.Shape == Cyl then
		local r = math.min(s.Y, s.Z)
		return { { x, at + x * s.X, y, z, r, r, true }, { -x, at - x * s.X, y, z, r, r, true } }
	end
	return {
		{ x, at + x * s.X, y, z, s.Y, s.Z }, { -x, at - x * s.X, y, z, s.Y, s.Z },
		{ y, at + y * s.Y, x, z, s.X, s.Z }, { -y, at - y * s.Y, x, z, s.X, s.Z },
		{ z, at + z * s.Z, x, y, s.X, s.Y }, { -z, at - z * s.Z, x, y, s.X, s.Y },
	}
end
local function inside(f, q)
	local d = q - f[2]
	local a, b = d:Dot(f[3]), d:Dot(f[4])
	if f[7] then return a * a + b * b < f[5] * f[5] end
	return math.abs(a) < f[5] and math.abs(b) < f[6]
end
-- how much of the smaller face lies on the bigger one, and a point where they overlap
local function overlap(f, g)
	if f[5] * f[6] > g[5] * g[6] then f, g = g, f end
	local n, hit = 0, nil
	for i = -2, 2 do
		for j = -2, 2 do
			local u, v = f[3] * (f[5] * i * 0.38), f[4] * (f[6] * j * 0.38)
			local q = f[2] + u + v
			if (not f[7] or (i * i + j * j) < 5) and inside(g, q) then n += 1 hit = hit or q if i == 0 and j == 0 then hit = q end end
		end
	end
	return n / 25 * f[5] * f[6] * 4, hit
end
C.pairs = {}
function C.flicker(folder, fix, near)
	near = near or 0.011
	local over = OverlapParams.new()
	over.FilterType, over.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { MAP }
	over.MaxParts = 60
	local list, index = {}, {}
	for i, d in folder:GetDescendants() do if d:IsA("BasePart") then table.insert(list, d) index[d] = #list end if i % 20000 == 0 then task.wait() end end
	local found, by, fixed = 0, {}, 0
	local clock = os.clock()
	local moved = {}
	for i, a in list do
		if os.clock() - clock > 0.25 then task.wait() clock = os.clock() end
		local fa = faces(a)
		if not fa then continue end
		local size = a.Size
		if size.X * size.Y * size.Z < 0.0006 then continue end
		for _, b in workspace:GetPartBoundsInBox(a.CFrame, size + V(0.03, 0.03, 0.03), over) do
			if b == a or (index[b] and index[b] < i) then continue end
			if a.Color == b.Color and a.Material == b.Material then continue end
			local fb = faces(b)
			if not fb then continue end
			for _, f in fa do
				for _, g in fb do
					if f[1]:Dot(g[1]) > 0.9998 and math.abs((f[2] - g[2]):Dot(f[1])) < near then
						local area, at = overlap(f, g)
						if area > 0.05 and at then
							-- is it buried in something else?
							local hidden = false
							for _, c in workspace:GetPartBoundsInBox(CFrame.new(at + f[1] * 0.05), V(0.01, 0.01, 0.01), over) do
								if c ~= a and c ~= b and c.Transparency < 0.5 and c:IsA("Part") and c.Shape == Block and not c:FindFirstChildOfClass("SpecialMesh") then hidden = true break end
							end
							if not hidden then
								found += 1
								local ma, mb = a:FindFirstAncestorOfClass("Model") or a.Parent, b:FindFirstAncestorOfClass("Model") or b.Parent
								local key = ma.Name .. "/" .. a.Name .. " | " .. mb.Name .. "/" .. b.Name
								by[key] = by[key] or { 0, 0, at }
								by[key][1] += 1
								by[key][2] += area
								if fix then
									local small, big, n = a, b, f[1]
									if f[5] * f[6] > g[5] * g[6] then small, big = b, a end
									if (moved[small] or 0) < 4 then
										local gap = (big.Position - small.Position):Dot(n)
										if math.abs(gap) < 0.03 then -- flush on both sides: make it a touch thinner instead
										local l = small.CFrame:VectorToObjectSpace(n)
										local axis = math.abs(l.X) > 0.9 and "X" or math.abs(l.Y) > 0.9 and "Y" or "Z"
										local z = small.Size
										local w = math.max(0.02, z[axis] - 0.035)
										small.Size = axis == "X" and V(w, z.Y, z.Z) or axis == "Y" and V(z.X, w, z.Z) or V(z.X, z.Y, w)
									else small.CFrame += n * 0.022 end
										moved[small] = (moved[small] or 0) + 1
										fixed += 1
									end
								end
							end
						end
					end
				end
			end
		end
	end
	local rows = {}
	for k, v in by do table.insert(rows, { k, v[1], v[2], v[3] }) end
	table.sort(rows, function(x, y) return x[3] > y[3] end)
	return found, rows, fixed, #list
end
--   C.floating()    things that aren't touching anything
function C.floating()
	local over = OverlapParams.new()
	over.FilterType, over.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { MAP }
	over.MaxParts = 400
	local out, seen, clock, count = {}, {}, os.clock(), 0
	for _, d in MAP:GetDescendants() do
		local thing
		if d:IsA("Model") and d:GetAttribute("Prop") then thing = d
		elseif d:IsA("BasePart") and d.Transparency < 0.9 and not d:FindFirstAncestorOfClass("Model") then thing = d end
		if not thing or seen[thing] then continue end
		seen[thing] = true
		count += 1
		if os.clock() - clock > 0.25 then task.wait() clock = os.clock() end
		local touching, low, lowAt = false, math.huge, nil
		local parts = thing:IsA("BasePart") and { thing } or thing:GetDescendants()
		for _, p in parts do
			if not p:IsA("BasePart") or p.Transparency > 0.95 then continue end
			local half = p.CFrame.XVector * p.Size.X / 2
			local y = p.Position.Y - (math.abs(p.CFrame.XVector.Y) * p.Size.X + math.abs(p.CFrame.YVector.Y) * p.Size.Y + math.abs(p.CFrame.ZVector.Y) * p.Size.Z) / 2
			if y < low then low, lowAt = y, p.Position end
			if not touching then
				for _, o in workspace:GetPartBoundsInBox(p.CFrame, p.Size + V(0.24, 0.24, 0.24), over) do
					if o ~= p and not o:IsDescendantOf(thing) and o.Transparency < 0.9 then touching = true break end
				end
			end
		end
		if not touching and lowAt then
			local ray = RaycastParams.new()
			ray.FilterType, ray.FilterDescendantsInstances = Enum.RaycastFilterType.Exclude, { thing }
			local hit = workspace:Raycast(V(lowAt.X, low + 0.05, lowAt.Z), V(0, -60, 0), ray)
			table.insert(out, { thing, low, hit and low - hit.Position.Y or 99, lowAt })
		end
	end
	return out, count
end
--   C.doors()    things in the way of a door or a crawl hole
function C.doors(reach)
	reach = reach or 4.2
	local over = OverlapParams.new()
	over.FilterType, over.FilterDescendantsInstances = Enum.RaycastFilterType.Include, { MAP }
	local out = {}
	for _, d in MAP.Doors:GetChildren() do
		local leaf = d:FindFirstChildWhichIsA("Model")
		local slab = leaf and leaf:FindFirstChild("Slab")
		local at = d:GetAttribute("Centre") or d:GetPivot().Position
		if not slab then continue end
		local cf = (leaf:GetAttribute("Closed") or leaf:GetPivot())
		local n = slab.Size.X < slab.Size.Z and slab.CFrame.XVector or slab.CFrame.ZVector -- the thin way through
		n = V(n.X, 0, n.Z).Unit
		local wide = 0
		for _, l in d:GetChildren() do local q = l:FindFirstChild("Slab") if q then wide += math.max(q.Size.X, q.Size.Z) end end
		local floor = slab.Position.Y - slab.Size.Y / 2
		local mid = V(at.X, floor, at.Z)
		local bad = {}
		for _, side in { -1, 1 } do
			local box = CFrame.lookAlong(mid + n * side * (reach / 2 + 0.6) + V(0, 3.2, 0), n)
			for _, o in workspace:GetPartBoundsInBox(box, V(math.max(1.5, wide - 0.6), 5.4, reach), over) do
				local top = o.Position.Y + (math.abs(o.CFrame.XVector.Y) * o.Size.X + math.abs(o.CFrame.YVector.Y) * o.Size.Y + math.abs(o.CFrame.ZVector.Y) * o.Size.Z) / 2
				if (o.CanCollide or o.Name == "Hit") and not o:IsDescendantOf(d) and top > floor + 0.7 and not o:FindFirstAncestor("Shell") and not o:FindFirstAncestor("Structure") and not o:FindFirstAncestor("Frames") and not o:FindFirstAncestor("HidingSpots") then
					local mm = o:FindFirstAncestorOfClass("Model")
					bad[(mm and mm.Name or o.Name) .. (side > 0 and "+" or "-")] = true
				elseif o:IsDescendantOf(MAP) and o:FindFirstAncestor("HidingSpots") then bad["HIDE " .. o.Name] = true end
			end
		end
		local t = {}
		for k in bad do table.insert(t, k) end
		if #t > 0 then table.insert(out, d.Name .. ": " .. table.concat(t, ", ")) end
	end
	return out
end
return C
