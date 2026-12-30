-- BUILDING SHAPES: rounded boxes, pills, cones, hearts, stars... all solid-modelled out of ordinary Roblox parts.
-- Run once in Studio: require(ServerStorage.GrandmaV4.Tools.GrandmaShapesBuild:Clone()).all()  -> ReplicatedStorage.GrandmaShapes
-- Every shape can be stretched by setting its Size. -Z is the front, +Y is up.
local B = {}
local RS = game:GetService("ReplicatedStorage")
local V, A, rad, cos, sin, pi = Vector3.new, CFrame.Angles, math.rad, math.cos, math.sin, math.pi
local at0 = CFrame.new(0, 400, 0)

local function part(shape, size, cf)
	local p = Instance.new(shape == "wedge" and "WedgePart" or "Part")
	p.Anchored, p.CanCollide, p.Size = true, false, size
	p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	if shape == "ball" then p.Shape = Enum.PartType.Ball elseif shape == "cyl" then p.Shape = Enum.PartType.Cylinder end
	p.CFrame = at0 * (cf or CFrame.new())
	p.Parent = workspace
	return p
end
local UP = A(0, 0, pi / 2) -- a cylinder standing up
local SIDE = A(0, pi / 2, 0) -- a cylinder facing you
local function join(list)
	local first = table.remove(list, 1)
	if #list == 0 then return first end
	local u = first:UnionAsync(list, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	u.Parent = workspace
	first:Destroy() for _, p in list do p:Destroy() end
	return u
end
local function cut(from, list)
	local u = from:SubtractAsync(list, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	u.Parent = workspace
	from:Destroy() for _, p in list do p:Destroy() end
	return u
end
local function both(a, b)
	local u = a:IntersectAsync({ b }, Enum.CollisionFidelity.Box, Enum.RenderFidelity.Precise)
	u.Parent = workspace
	a:Destroy() b:Destroy()
	return u
end
-- a many-sided cone or frustum: r0 at the bottom, r1 at the top
local function taper(r0, r1, h, n, cf)
	cf = cf or CFrame.new()
	local body = part("cyl", V(h, r0 * 2, r0 * 2), cf * UP)
	local cuts = {}
	for i = 1, n do
		local a = i / n * 2 * pi
		local dir = V(cos(a), 0, sin(a))
		local low, high = dir * r0 + V(0, -h / 2, 0), dir * r1 + V(0, h / 2, 0)
		local along = (high - low).Unit
		local side = V(-sin(a), 0, cos(a))
		local out = side:Cross(along)
		if out:Dot(dir) < 0 then out = -out end
		local big = math.max(h, r0) * 4
		local mid = (low + high) / 2 + out * big / 2
		table.insert(cuts, part("box", V(big, big, big), cf * CFrame.fromMatrix(mid, side, along, side:Cross(along))))
	end
	return cut(body, cuts)
end

local S = {}
local function rounded(w, h, d, r)
	local l = {}
	table.insert(l, part("box", V(w - 2 * r, h - 2 * r, d)))
	table.insert(l, part("box", V(w - 2 * r, h, d - 2 * r)))
	table.insert(l, part("box", V(w, h - 2 * r, d - 2 * r)))
	for _, a in { -1, 1 } do
		for _, b in { -1, 1 } do
			table.insert(l, part("cyl", V(w - 2 * r, 2 * r, 2 * r), CFrame.new(0, a * (h / 2 - r), b * (d / 2 - r))))
			table.insert(l, part("cyl", V(h - 2 * r, 2 * r, 2 * r), CFrame.new(a * (w / 2 - r), 0, b * (d / 2 - r)) * UP))
			table.insert(l, part("cyl", V(d - 2 * r, 2 * r, 2 * r), CFrame.new(a * (w / 2 - r), b * (h / 2 - r), 0) * SIDE))
			for _, c in { -1, 1 } do table.insert(l, part("ball", V(2 * r, 2 * r, 2 * r), CFrame.new(a * (w / 2 - r), b * (h / 2 - r), c * (d / 2 - r)))) end
		end
	end
	return join(l)
end
function S.soft() return rounded(4, 4, 4, 1) end -- a box with round edges
function S.cushion() return rounded(4, 4, 4, 1.6) end -- rounder still
function S.band() -- a slice of the soft box: rounded corners, flat top and bottom
	local l = { part("box", V(4, 2, 2)), part("box", V(2, 2, 4)) }
	for _, a in { -1, 1 } do for _, b in { -1, 1 } do table.insert(l, part("cyl", V(2, 2, 2), CFrame.new(a, 0, b) * UP)) end end
	return join(l)
end
function S.pill() return join({ part("cyl", V(2, 2, 2), UP), part("ball", V(2, 2, 2), CFrame.new(0, 1, 0)), part("ball", V(2, 2, 2), CFrame.new(0, -1, 0)) }) end
function S.egg() return join({ part("ball", V(4, 4, 4)), part("ball", V(1, 1, 1)) }) end
function S.dome() return cut(part("ball", V(4, 4, 4)), { part("box", V(6, 4, 6), CFrame.new(0, -2, 0)) }) end
function S.shell() return cut(part("ball", V(4, 4, 4)), { part("ball", V(3.5, 3.5, 3.5)), part("box", V(6, 4, 6), CFrame.new(0, -2, 0)) }) end
function S.hood() -- goes round a head: open at the face and underneath
	return cut(part("ball", V(4, 4, 4)), { part("ball", V(3.6, 3.6, 3.6)), part("box", V(6, 4, 6), CFrame.new(0, -3.3, 0)), part("cyl", V(3, 2.9, 2.9), CFrame.new(0, -0.25, -2) * SIDE), part("box", V(2.9, 3, 3), CFrame.new(0, -1.75, -2)) })
end
function S.tube() return cut(part("cyl", V(4, 4, 4), UP), { part("cyl", V(5, 3.3, 3.3), UP) }) end
function S.ring()
	local l, n, r = {}, 18, 2
	for i = 1, n do
		local a = i / n * 2 * pi
		table.insert(l, part("cyl", V(2 * r * math.tan(pi / n) + 0.09, 0.5, 0.5), CFrame.new(cos(a) * r, 0, sin(a) * r) * A(0, -a + pi / 2, 0)))
	end
	return join(l)
end
function S.cone() return taper(2, 0.02, 4, 18) end
function S.spike() return taper(2, 0.02, 4, 6) end
function S.frustum() return taper(2, 1.2, 3, 18) end
function S.skirt() -- a flared skirt with a wavy hem
	local body = taper(2.4, 1.25, 3, 18)
	local cuts = {}
	for i = 1, 9 do local a = i / 9 * 2 * pi table.insert(cuts, part("cyl", V(3, 0.95, 0.95), CFrame.new(cos(a) * 2.3, -1.62, sin(a) * 2.3) * A(0, -a, 0))) end
	return cut(body, cuts)
end
function S.cape() -- the back half of a hollow, flaring tube
	local outer = taper(2.6, 1.3, 4, 18)
	local inner = taper(2.35, 1.05, 4.1, 18)
	return cut(outer, { inner, part("box", V(8, 6, 4), CFrame.new(0, 0, -2.25)) })
end
function S.drop() return join({ part("ball", V(2, 2, 2)), taper(0.93, 0.02, 2.2, 16, CFrame.new(0, 1.45, 0)) }) end
function S.leaf() return both(part("cyl", V(0.5, 5, 5), CFrame.new(-1.6, 0, 0) * SIDE), part("cyl", V(0.6, 5, 5), CFrame.new(1.6, 0, 0) * SIDE)) end
function S.heart()
	return join({ part("box", V(2, 2, 0.8), A(0, 0, pi / 4)), part("cyl", V(0.8, 2, 2), CFrame.new(-0.707, 0.707, 0) * SIDE), part("cyl", V(0.8, 2, 2), CFrame.new(0.707, 0.707, 0) * SIDE) })
end
local function tri(a, b, c, thick) -- a flat triangle out of two wedges
	local ab, ac, bc = b - a, c - a, c - b
	local abd, acd, bcd = ab:Dot(ab), ac:Dot(ac), bc:Dot(bc)
	if abd > acd and abd > bcd then c, a = a, c elseif acd > bcd and acd > abd then a, b = b, a end
	ab, ac, bc = b - a, c - a, c - b
	local right = ac:Cross(ab).Unit
	local up = bc:Cross(right).Unit
	local back = bc.Unit
	local h = math.abs(ab:Dot(up))
	return part("wedge", V(thick, h, math.abs(ab:Dot(back))), CFrame.fromMatrix((a + b) / 2, right, up, back)), part("wedge", V(thick, h, math.abs(ac:Dot(back))), CFrame.fromMatrix((a + c) / 2, -right, up, -back))
end
function S.star()
	local l = {}
	for i = 0, 4 do
		local a = pi / 2 + i * 2 * pi / 5
		local tip = V(cos(a), sin(a), 0) * 2
		local p, q = V(cos(a - pi / 5), sin(a - pi / 5), 0) * 0.86, V(cos(a + pi / 5), sin(a + pi / 5), 0) * 0.86
		for _, t in { { tip, p, q }, { V(0, 0, 0), q + (q - p) * 0.02, p + (p - q) * 0.02 } } do local x, y = tri(t[1], t[2], t[3], 0.7) table.insert(l, x) table.insert(l, y) end
	end
	return join(l)
end
function S.bolt()
	local l = {}
	for _, t in { { V(0.3, 2.2, 0), V(-1.15, -0.25, 0), V(0.35, -0.25, 0) }, { V(0.3, 2.2, 0), V(1.0, 2.2, 0), V(0.35, -0.25, 0) }, { V(-0.35, 0.25, 0), V(1.15, 0.25, 0), V(-0.55, -2.2, 0) } } do
		local x, y = tri(t[1], t[2], t[3], 0.6)
		table.insert(l, x) table.insert(l, y)
	end
	return join(l)
end
function S.crescent() return cut(part("cyl", V(0.7, 4, 4), SIDE), { part("cyl", V(1, 3.3, 3.3), CFrame.new(0.95, 0.35, 0) * SIDE) }) end
function S.gear()
	local l = { part("cyl", V(0.8, 3.1, 3.1), SIDE) }
	for i = 1, 5 do table.insert(l, part("box", V(0.72, 4, 0.8), A(0, 0, i / 5 * pi))) end
	return cut(join(l), { part("cyl", V(1, 1.1, 1.1), SIDE) })
end
function S.button() -- a sewing button: a rim, a dip and four holes. The face is at the front
	local cuts = { part("cyl", V(0.5, 3, 3), CFrame.new(0, 0, -0.45) * SIDE) }
	for _, x in { -0.45, 0.45 } do for _, y in { -0.45, 0.45 } do table.insert(cuts, part("cyl", V(2, 0.52, 0.52), CFrame.new(x, y, 0) * SIDE)) end end
	return cut(part("cyl", V(0.8, 4, 4), SIDE), cuts)
end
function S.batwing() -- joined on at the left, scallops along the bottom
	local quarter = cut(part("cyl", V(0.3, 8, 8), SIDE), { part("box", V(6, 12, 2), CFrame.new(-3, 0, 0)), part("box", V(12, 6, 2), CFrame.new(0, -4.4, 0)) })
	return cut(quarter, { part("cyl", V(1, 1.7, 1.7), CFrame.new(0.72, -1.55, 0) * SIDE), part("cyl", V(1, 1.7, 1.7), CFrame.new(2.2, -1.35, 0) * SIDE), part("cyl", V(1, 1.8, 1.8), CFrame.new(3.6, -0.7, 0) * SIDE), part("cyl", V(1, 4.6, 4.6), CFrame.new(1.2, 4.6, 0) * SIDE), part("cyl", V(1, 2.6, 2.6), CFrame.new(3.9, 1.6, 0) * SIDE) })
end
function S.shoe() -- round toe at the front, flat underneath
	local l = { part("cyl", V(1.6, 2.2, 2.2), CFrame.new(0, 0.1, -1) * UP), part("cyl", V(1.6, 2, 2), CFrame.new(0, 0.1, 1.1) * UP), part("box", V(2.05, 1.6, 2.1), CFrame.new(0, 0.1, 0)), part("ball", V(2.2, 2.2, 2.2), CFrame.new(0, 0.55, -1)), part("ball", V(2, 2, 2), CFrame.new(0, 0.75, 1.1)), part("cyl", V(2.1, 1.9, 1.9), CFrame.new(0, 0.8, 0) * SIDE) }
	return cut(join(l), { part("box", V(6, 2, 8), CFrame.new(0, -1.7, 0)) })
end
function S.horn() -- a ridged horn, curling out to the right
	local l = {}
	for i = 0, 9 do
		local u = i / 9
		local a = u * 2.5
		local r = 1.5
		local p = V(r - cos(a) * r, sin(a) * r * 1.25, -u * 0.5)
		local size = 1.15 * (1 - u) + 0.2
		table.insert(l, part("ball", V(size, size, size), CFrame.new(p)))
	end
	return join(l)
end
function S.gem() return join({ taper(1.6, 0.02, 2.2, 7, CFrame.new(0, 1.1, 0)), taper(1.6, 0.02, 1.4, 7, CFrame.new(0, -0.7, 0) * A(pi, 0, 0)) }) end
function S.sheet() -- a bedsheet with somebody under it: round on top, wavy at the bottom
	local body = join({ part("ball", V(3, 3, 3), CFrame.new(0, 1.9, 0)), taper(2.3, 1.46, 4, 18, CFrame.new(0, 0, 0)) })
	local cuts = {}
	for i = 1, 8 do local a = i / 8 * 2 * pi table.insert(cuts, part("cyl", V(3, 1, 1), CFrame.new(cos(a) * 2.2, -2.12, sin(a) * 2.2) * A(0, -a, 0))) end
	return cut(body, cuts)
end
function S.cap() -- a flat cap or baseball cap: dome and peak
	local dome = cut(part("ball", V(4, 4, 4)), { part("box", V(6, 4, 6), CFrame.new(0, -2, 0)) })
	local peak = both(part("cyl", V(0.28, 3.6, 3.6), CFrame.new(0, 0.14, -1.7) * UP), part("box", V(3.4, 1, 4), CFrame.new(0, 0, -2.6)))
	return join({ dome, peak })
end
function S.bone() return join({ part("cyl", V(3, 0.7, 0.7), UP), part("ball", V(1, 1, 1), CFrame.new(0.38, 1.6, 0)), part("ball", V(1, 1, 1), CFrame.new(-0.38, 1.6, 0)), part("ball", V(1, 1, 1), CFrame.new(0.38, -1.6, 0)), part("ball", V(1, 1, 1), CFrame.new(-0.38, -1.6, 0)) }) end
function S.keyhead() return join({ cut(part("cyl", V(0.5, 2, 2), CFrame.new(-0.95, 0, 0) * SIDE), { part("cyl", V(1, 1, 1), CFrame.new(-0.95, 0, 0) * SIDE) }), cut(part("cyl", V(0.5, 2, 2), CFrame.new(0.95, 0, 0) * SIDE), { part("cyl", V(1, 1, 1), CFrame.new(0.95, 0, 0) * SIDE) }), part("box", V(0.7, 0.8, 0.5)) }) end

function S.smile() return cut(part("cyl", V(0.7, 4, 4), SIDE), { part("cyl", V(1, 3.1, 3.1), CFrame.new(0, 0.5, 0) * SIDE), part("box", V(6, 4, 2), CFrame.new(0, 1.7, 0)) }) end
function S.mouth() return cut(part("cyl", V(0.7, 4, 4), SIDE), { part("box", V(6, 4, 2), CFrame.new(0, -2, 0)) }) end -- half a disc, flat side down
local INSIDE = {
	smile = V(0, -1.5, 0), mouth = V(0, 1, 0),
	pill = V(0, 0, 0), tube = V(1.83, 0, 0), ring = V(2, 0, 0), cone = V(0, -1, 0), spike = V(0, -1, 0), frustum = V(0, 0, 0), skirt = V(0, 0, 0), cape = V(0, 0, 1.82), leaf = V(0, 0, 0),
	heart = V(0, 0, 0), star = V(0, 0, 0), bolt = V(0, 0.05, 0), crescent = V(-1.7, -0.2, 0), gear = V(1.2, 0, 0), button = V(0, 0, 0.1), batwing = V(0.3, 1, 0), shoe = V(0, 0.1, 0),
	gem = V(0, 0.2, 0), bone = V(0, 0, 0), keyhead = V(0, 0, 0),
}
B.list = S
function B.make(name)
	local folder = RS:FindFirstChild("GrandmaShapes") or Instance.new("Folder")
	folder.Name, folder.Parent = "GrandmaShapes", RS
	local ok, u = pcall(S[name])
	if not ok then return false, tostring(u) end
	local core = INSIDE[name] -- the finished shape takes its axes from a speck hidden inside it, so X, Y and Z are always the world's
	if core then u = join({ part("box", V(0.06, 0.06, 0.06), CFrame.new(core)), u }) end
	local was = folder:FindFirstChild(name)
	if was then was:Destroy() end
	u.Name, u.Anchored, u.CanCollide, u.CanQuery, u.CanTouch, u.Massless, u.CastShadow = name, true, false, false, false, true, false
	if u:IsA("PartOperation") then u.UsePartColor, u.SmoothingAngle, u.RenderFidelity, u.CollisionFidelity = true, 40, Enum.RenderFidelity.Precise, Enum.CollisionFidelity.Box end
	u.Color, u.Material = Color3.fromRGB(200, 200, 200), Enum.Material.SmoothPlastic
	u.PivotOffset = CFrame.new()
	u.CFrame = CFrame.new(0, 400, 0)
	u.Parent = folder
	return true, u
end
function B.all()
	local out = {}
	for name in S do
		local ok, u = B.make(name)
		table.insert(out, name .. "=" .. (ok and (u.ClassName:sub(1, 5) .. " " .. tostring(u.Size) .. (u:IsA("PartOperation") and " tris " .. u.TriangleCount or "")) or "FAILED " .. u))
		task.wait()
	end
	for _, p in workspace:GetChildren() do if p:IsA("BasePart") and p.Position.Y > 380 and p.Position.Y < 420 and math.abs(p.Position.X) < 20 and math.abs(p.Position.Z) < 20 then p:Destroy() end end
	return table.concat(out, "\n")
end
return B
