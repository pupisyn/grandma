-- PROPS A: chairs, tables, beds, cupboards, lamps, fireplaces, pictures, plants, rugs
return function(P)
local def, K, V, M, rgb, rad = P.def, P.K, Vector3.new, Enum.Material, Color3.fromRGB, math.rad
local A = CFrame.Angles
local function rnd(o) return Random.new(o.seed or 7) end

---------------------------------------------------------------- SITTING DOWN
def("chair", { 1.7, 1.8, 1.7 }, function(p, o)
	local w = o.wood or "walnut"
	for s = -1, 1, 2 do
		p:bar(s * 0.74, 0, -0.74, s * 0.68, 1.6, -0.66, 0.19, w)
		p:bar(s * 0.72, 0, 0.86, s * 0.68, 1.62, 0.68, 0.19, w)
		p:bar(s * 0.68, 1.58, 0.7, s * 0.62, 3.72, 1.04, 0.17, w)
	end
	p:b(0, 1.54, 0, 1.72, 0.16, 1.66, w)
	p:b(0, 1.69, -0.04, 1.5, 0.15, 1.4, o.pad or "oxblood")
	p:bar(-0.72, 3.68, 1.04, 0.72, 3.68, 1.04, 0.16, w, { w = 0.42 })
	p:bar(-0.62, 2.72, 0.88, 0.62, 2.72, 0.88, 0.12, w, { w = 0.3 })
	p:bar(-0.7, 0.7, -0.71, 0.7, 0.7, -0.71, 0.1, w)
	if o.seat ~= false then p:sit(0, 1.85, -0.05, 0, o.attr) end
end)
-- a tall carved Victorian dining chair
def("diningchair", { 1.8, 1.8, 1.8 }, function(p, o)
	local w = o.wood or "dark"
	local pad = o.pad or "velvet"
	for s = -1, 1, 2 do
		p:c(s * 0.76, 0, -0.76, 0.1, 1.5, w) p:s(s * 0.76, 0.5, -0.76, 0.3, w) p:s(s * 0.76, 1.1, -0.76, 0.26, w)
		p:bar(s * 0.76, 0, 0.9, s * 0.74, 1.6, 0.76, 0.2, w)
		p:bar(s * 0.74, 1.5, 0.78, s * 0.7, 5.1, 1.16, 0.2, w)
		p:s(s * 0.7, 5.25, 1.17, 0.32, w)
	end
	p:b(0, 1.44, 0, 1.86, 0.22, 1.84, w)
	p:b(0, 1.64, -0.05, 1.62, 0.2, 1.56, pad)
	p:raw("Part", nil, V(1.2, 2.3, 0.14), CFrame.new(0, 3.45, 0.93) * A(rad(6), 0, 0), pad)
	p:raw("Part", nil, V(1.34, 0.2, 0.2), CFrame.new(0, 2.24, 0.84), w)
	p:raw("Part", nil, V(1.4, 0.55, 0.22), CFrame.new(0, 4.9, 1.12) * A(rad(6), 0, 0), w)
	p:raw("Part", Enum.PartType.Cylinder, V(0.2, 0.7, 0.7), CFrame.new(0, 5.22, 1.15) * A(0, rad(90), 0), w)
	if o.seat ~= false then p:sit(0, 1.86, -0.05, 0, o.attr) end
end)
def("stool", { 1.2, 1.7, 1.2 }, function(p, o)
	local h = o.h or 1.7
	for i = 0, 3 do local a = rad(45 + i * 90) p:bar(math.cos(a) * 0.6, 0, math.sin(a) * 0.6, math.cos(a) * 0.4, h - 0.1, math.sin(a) * 0.4, 0.14, o.wood or "oak") end
	p:c(0, h - 0.18, 0, 0.66, 0.16, o.wood or "oak")
	p:c(0, h - 0.04, 0, 0.6, 0.12, o.pad or "oxblood")
	if o.seat ~= false then p:sit(0, h + 0.08, 0, 0, o.attr) end
end)
-- a wingback armchair with rounded arms and a cushion
def("armchair", { 3.1, 2, 2.9 }, function(p, o)
	local f, w = o.cloth or "oxblood", o.wood or "dark"
	for s = -1, 1, 2 do
		p:c(s * 1.2, 0, -1.15, 0.14, 0.5, w) p:c(s * 1.15, 0, 1.15, 0.12, 0.5, w)
		p:b(s * 1.28, 0.45, -0.1, 0.5, 1.75, 2.5, f)
		p:cz(s * 1.28, 2.3, -0.12, 0.34, 2.56, f)
		p:cz(s * 1.28, 2.3, -1.42, 0.2, 0.06, "brass")
		p:raw("Part", nil, V(0.36, 2.1, 1), CFrame.new(s * 1.3, 3.4, 0.86) * A(rad(6), rad(s * -8), 0), f) -- the wings
	end
	p:b(0, 0.45, -0.05, 2.1, 0.85, 2.5, f)
	p:b(0, 1.28, -0.22, 2.02, 0.46, 2.1, o.cushion or f) p:cx(0, 1.51, -1.27, 0.23, 2.02, o.cushion or f)
	p:raw("Part", nil, V(2.5, 3.6, 0.5), CFrame.new(0, 2.9, 1.18) * A(rad(9), 0, 0), f)
	p:raw("Part", Enum.PartType.Cylinder, V(2.5, 0.62, 0.62), CFrame.new(0, 4.68, 1.46), f)
	for i = -1, 1 do p:s(i * 0.62, 3.6, 1.06, 0.13, "brass") end
	if o.throw then p:raw("Part", nil, V(1.5, 0.12, 0.72), CFrame.new(-0.2, 5.0, 1.46), o.throw) p:raw("Part", nil, V(1.5, 1.7, 0.1), CFrame.new(-0.2, 4.1, 1.0) * A(rad(9), 0, 0), o.throw) end
	if o.seat ~= false then p:sit(0, 1.76, -0.1, 0, o.attr) end
end)
def("sofa", { 6.6, 2, 2.9 }, function(p, o)
	local f, w = o.cloth or "rose", o.wood or "dark"
	for s = -1, 1, 2 do
		for _, z in { -1.15, 1.15 } do p:c(s * 2.95, 0, z, 0.14, 0.5, w) end
		p:b(s * 3.05, 0.45, -0.1, 0.5, 1.6, 2.5, f) p:cz(s * 3.05, 2.15, -0.12, 0.36, 2.56, f)
		p:cz(s * 3.05, 2.15, -1.42, 0.2, 0.06, "brass")
		p:b(s * 1.38, 1.26, -0.2, 2.7, 0.48, 2.16, o.cushion or f) p:cx(s * 1.38, 1.5, -1.28, 0.24, 2.7, o.cushion or f)
		p:raw("Part", nil, V(2.7, 1.8, 0.4), CFrame.new(s * 1.38, 2.6, 0.82) * A(rad(10), 0, 0), o.cushion or f)
		p:raw("Part", nil, V(1.2, 1.2, 0.36), CFrame.new(s * 2.2, 2.4, 0.4) * A(rad(16), rad(s * 14), rad(s * 9)), s < 0 and "mustard" or "lace")
		p:sit(s * 1.5, 1.76, -0.15, 0, o.attr)
	end
	p:b(0, 0.45, -0.05, 5.7, 0.85, 2.5, f)
	p:raw("Part", nil, V(6, 2.7, 0.45), CFrame.new(0, 2.5, 1.18) * A(rad(8), 0, 0), f)
	p:raw("Part", Enum.PartType.Cylinder, V(6, 0.6, 0.6), CFrame.new(0, 3.86, 1.36), f)
	for i = -2, 2 do p:raw("Part", nil, V(0.8, 0.02, 1), CFrame.new(i * 1.15, 4.17, 1.36), "lace") end -- lace headrest covers
end)
def("rockingchair", { 2, 1.8, 2 }, function(p, o)
	local w = o.wood or "walnut"
	for s = -1, 1, 2 do
		p:bend({ { s * 0.95, 0.42, -1.9 }, { s * 0.95, 0.14, -1.1 }, { s * 0.95, 0.08, 0 }, { s * 0.95, 0.2, 1.1 }, { s * 0.95, 0.55, 2 } }, 0.1, w)
		p:bar(s * 0.92, 0.1, -0.85, s * 0.9, 2.7, -0.95, 0.16, w) p:bar(s * 0.92, 0.12, 0.85, s * 0.84, 1.75, 0.8, 0.16, w)
		p:bar(s * 0.84, 1.6, 0.8, s * 0.8, 4.9, 1.55, 0.17, w)
		p:bar(s * 0.98, 2.72, -1.2, s * 0.92, 2.72, 1.05, 0.2, w)
	end
	p:b(0, 1.55, -0.05, 1.9, 0.18, 1.9, w) p:b(0, 1.72, -0.05, 1.7, 0.22, 1.7, o.pad or "rose")
	for i = -2, 2 do p:bar(i * 0.3, 1.7, 0.84, i * 0.28, 4.7, 1.5, 0.1, w) end
	p:raw("Part", nil, V(1.9, 0.7, 0.18), CFrame.new(0, 4.85, 1.54) * A(rad(13), 0, 0), w)
	if o.shawl then p:raw("Part", nil, V(1.7, 1.5, 0.1), CFrame.new(0, 4.1, 1.24) * A(rad(13), 0, 0), o.shawl) p:raw("Part", nil, V(1.7, 0.1, 0.5), CFrame.new(0, 5.24, 1.62), o.shawl) end
	if o.seat ~= false then p:sit(0, 1.95, -0.05, 0, o.attr) end
end)
-- a long hall bench. o.w = how long
def("bench", nil, function(p, o)
	local L, w = o.w or 6, o.wood or "oak"
	for _, x in { -L / 2 + 0.4, L / 2 - 0.4 } do p:b(x, 0, 0, 0.3, 1.6, 1.4, w) p:bar(x, 1.5, 0.62, x, 3.4, 0.9, 0.24, w) end
	p:b(0, 1.58, 0, L, 0.2, 1.6, w)
	for i = 0, 1 do p:raw("Part", nil, V(L, 0.55, 0.14), CFrame.new(0, 2.35 + i * 0.75, 0.78 + i * 0.1) * A(rad(8), 0, 0), w) end
	p:b(0, 0.6, 0, L - 0.8, 0.2, 0.2, w)
	for i = 0, math.floor(L / 2.4) - 1 do p:sit((i - (math.floor(L / 2.4) - 1) / 2) * 2.3, 1.8, -0.1, 0, o.attr) end
	p.hitbox = { L, 1.8, 1.5 }
end)

---------------------------------------------------------------- TABLES
-- o.w, o.d, o.h, o.wood, o.cloth (a tablecloth), o.trim
def("table", nil, function(p, o)
	local W, D, H, w = o.w or 5, o.d or 3, o.h or 3, o.wood or "oak"
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:leg(sx * (W / 2 - 0.35), sz * (D / 2 - 0.35), H - 0.2, 0.2, w) end end
	p:b(0, H - 0.62, D / 2 - 0.36, W - 0.9, 0.44, 0.14, w) p:b(0, H - 0.62, -D / 2 + 0.36, W - 0.9, 0.44, 0.14, w)
	p:b(-W / 2 + 0.36, H - 0.62, 0, 0.14, 0.44, D - 0.9, w) p:b(W / 2 - 0.36, H - 0.62, 0, 0.14, 0.44, D - 0.9, w)
	p:b(0, H - 0.2, 0, W, 0.2, D, w)
	if o.cloth then
		p:b(0, H, 0, W + 0.24, 0.05, D + 0.24, o.cloth)
		for s = -1, 1, 2 do
			p:b(0, H - 1.15, s * (D / 2 + 0.1), W + 0.22, 1.16, 0.06, o.cloth) p:b(s * (W / 2 + 0.1), H - 1.15, 0, 0.06, 1.16, D + 0.2, o.cloth)
			p:b(0, H - 1.25, s * (D / 2 + 0.11), W + 0.26, 0.16, 0.08, o.trim or "lace") p:b(s * (W / 2 + 0.11), H - 1.25, 0, 0.08, 0.16, D + 0.26, o.trim or "lace")
		end
	end
	p.hitbox = { W, 0.5, D, 0, H - 0.5, 0 }
end)
def("roundtable", nil, function(p, o)
	local R, H, w = o.r or 1.8, o.h or 3, o.wood or "mahog"
	p:c(0, 0.5, 0, 0.2, H - 0.6, w) p:s(0, 0.9, 0, 0.62, w) p:s(0, 1.9, 0, 0.46, w)
	for i = 0, 2 do local a = rad(90 + i * 120) p:bend({ { math.cos(a) * 0.1, 0.75, math.sin(a) * 0.1 }, { math.cos(a) * R * 0.45, 0.5, math.sin(a) * R * 0.45 }, { math.cos(a) * R * 0.75, 0.1, math.sin(a) * R * 0.75 } }, 0.11, w) end
	p:c(0, H - 0.18, 0, R, 0.18, w) p:c(0, H - 0.3, 0, R * 0.9, 0.14, w)
	if o.cloth then p:c(0, H, 0, R + 0.1, 0.05, o.cloth) p:c(0, H - 0.9, 0, R + 0.08, 0.92, o.cloth) p:c(0, H - 1, 0, R + 0.12, 0.14, o.trim or "lace") end
	p.hitbox = { R * 1.5, 0.6, R * 1.5, 0, H - 0.6, 0 }
end)
-- a bingo table: long cloth down to nearly the floor, cards, dabbers, tea and cake. o.style 1 to 4, o.seed
def("bingotable", { { 6, 0.5, 4, 0, 2.5, 0 } }, function(p, o)
	local r = rnd(o)
	local cloth = ({ "redcloth", "greencloth", "linen", "navy" })[o.style or 1]
	local run = ({ "lace", "lace", "redcloth", "mustard" })[o.style or 1]
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:bar(sx * 2.6, 0, sz * 1.6, sx * 2.5, 2.8, sz * 1.5, 0.24, "oak") end end
	p:b(0, 2.75, 0, 6, 0.2, 4, "oak")
	p:b(0, 2.95, 0, 6.24, 0.05, 4.24, cloth)
	for s = -1, 1, 2 do
		p:b(0, 1.55, s * 2.1, 6.2, 1.42, 0.06, cloth) p:b(s * 3.1, 1.55, 0, 0.06, 1.42, 4.2, cloth)
		p:b(0, 1.44, s * 2.11, 6.26, 0.16, 0.09, run) p:b(s * 3.11, 1.44, 0, 0.09, 0.16, 4.26, run)
	end
	p:b(0, 2.99, 0, 6.3, 0.03, 1.1, run)
	for i = 1, 4 do -- a place each: card, dabber, cup
		local sx, sz = i <= 2 and -1 or 1, i % 2 == 0 and 1 or -1
		local x, z = sx * 1.5, sz * 1.25
		local turn = A(0, rad((sz > 0 and 180 or 0) + r:NextNumber(-9, 9)), 0)
		local card = p:raw("Part", nil, V(1.35, 0.04, 0.95), CFrame.new(x, 3.03, z) * turn, "paper", { col = ({ rgb(240, 226, 190), rgb(196, 220, 196), rgb(236, 196, 190), rgb(190, 206, 226) })[r:NextInteger(1, 4)], n = "Card" })
		if (o.cards or 2) >= i then
			local nums = {}
			for row = 1, 3 do local t = {} for c = 1, 5 do t[c] = string.format("%2d", r:NextInteger(1, 32)) end nums[row] = table.concat(t, "  ") end
			P.words(card, Enum.NormalId.Top, table.concat(nums, "\n"), { px = 60, far = 28 })
		end
		p:c(x + sx * 0.95, 3.01, z - sz * 0.1, 0.13, 0.55, ({ "redplastic", "bluechina", "greenglass", "mustard" })[r:NextInteger(1, 4)], { shadow = false })
		if r:NextNumber() < 0.7 then
			p:c(x - sx * 0.95, 3.01, z - sz * 0.35, 0.34, 0.05, "china") p:c(x - sx * 0.95, 3.05, z - sz * 0.35, 0.19, 0.28, "china") p:c(x - sx * 0.95, 3.28, z - sz * 0.35, 0.16, 0.06, "walnut")
		end
	end
	local what = r:NextInteger(1, 4)
	if what == 1 then p:c(0, 3.02, 0, 0.62, 0.06, "china") p:c(0, 3.08, 0, 0.42, 0.34, "cake") p:c(0, 3.42, 0, 0.44, 0.08, "icing") p:s(0, 3.56, 0, 0.16, "jam")
	elseif what == 2 then p:c(0, 3.02, 0, 0.16, 0.5, "glass") for i = -1, 1 do p:rod(0, 3.4, 0, i * 0.2, 4.1, i * 0.12, 0.03, "leaf") p:s(i * 0.2, 4.15, i * 0.12, 0.3, i == 0 and "rose" or "mustard") end
	elseif what == 3 then p:c(0, 3.02, 0, 0.5, 0.1, "bluechina") for i = 0, 5 do p:s(math.cos(i) * 0.24, 3.2, math.sin(i) * 0.24, 0.2, ({ "jam", "amber", "greenglass" })[i % 3 + 1]) end
	else p:b(0, 3.02, 0.1, 0.9, 0.34, 0.5, "oxblood") p:bend({ { -0.3, 3.36, 0.1 }, { -0.2, 3.7, 0.1 }, { 0.2, 3.7, 0.1 }, { 0.3, 3.36, 0.1 } }, 0.04, "oxblood") end
end)

---------------------------------------------------------------- BEDS
def("bedkid", { 3.3, 2.2, 6.4 }, function(p, o) -- iron bedstead with a patchwork quilt. The pillow end is at the back (+Z)
	local m = o.metal or "blackpaint"
	for _, e in { { 3.1, 4.2 }, { -3.1, 3 } } do
		for s = -1, 1, 2 do p:c(s * 1.5, 0, e[1], 0.1, e[2], m) p:s(s * 1.5, e[2] + 0.1, e[1], 0.3, "brass") end
		p:cx(0, e[2] - 0.3, e[1], 0.07, 3, m) p:cx(0, 1.4, e[1], 0.07, 3, m)
		for i = -2, 2 do p:c(i * 0.5, 1.4, e[1], 0.045, e[2] - 1.7, m) end
	end
	for s = -1, 1, 2 do p:b(s * 1.45, 1.1, 0, 0.12, 0.3, 6.1, m) end
	p:b(0, 1.3, 0, 2.9, 0.75, 6, "sheet")
	local a, b = K[o.quilt or "navy"], K[o.quilt2 or "linen"]
	for i = 0, 3 do for j = 0, 2 do p:b(-1.0 + j * 1, 2.02 + ((i + j) % 2) * 0.012, -2.35 + i * 1.12, 1, 0.12, 1.12, (i + j) % 2 == 0 and a or b) end end
	for s = -1, 1, 2 do p:b(s * 1.53, 1.35, -0.67, 0.08, 0.75, 4.5, a) end
	p:b(0, 2.03, 1.75, 3.05, 0.14, 0.5, "sheet")
	p:e(0, 2.28, 2.45, 2.2, 0.55, 1.1, "sheet")
	if o.teddy then p:s(0.6, 2.5, 1.9, 0.6, "tan") p:s(0.6, 2.95, 1.95, 0.46, "tan") for s = -1, 1, 2 do p:s(0.6 + s * 0.17, 3.15, 1.98, 0.18, "tan") p:s(0.6 + s * 0.09, 2.98, 1.73, 0.06, "black") end end
end)
def("brassbed", { 6, 2.4, 7.6 }, function(p, o)
	for _, e in { { 3.7, 6 }, { -3.7, 3.8 } } do
		for s = -1, 1, 2 do p:c(s * 2.8, 0, e[1], 0.14, e[2], "brass") p:s(s * 2.8, e[2] + 0.15, e[1], 0.46, "brass") end
		p:cx(0, e[2] - 0.4, e[1], 0.1, 5.6, "brass") p:cx(0, 1.7, e[1], 0.08, 5.6, "brass")
		for i = -4, 4 do p:c(i * 0.58, 1.7, e[1], 0.05, e[2] - 2.1, "brass") end
		p:ring(0, (e[2] + 1.5) / 2 + 0.2, e[1], 0.55, 0.05, "brass", 12, true)
	end
	for s = -1, 1, 2 do p:b(s * 2.7, 1, 0, 0.16, 0.5, 7.3, "dark") end
	p:b(0, 1.35, 0, 5.3, 1, 7.2, "sheet")
	p:b(0, 2.32, -0.9, 5.6, 0.16, 5.2, o.quilt or "rose") for s = -1, 1, 2 do p:b(s * 2.82, 1.2, -0.9, 0.08, 1.2, 5.2, o.quilt or "rose") end
	p:b(0, 1.2, -3.55, 5.6, 1.2, 0.08, o.quilt or "rose")
	for i = -2, 2 do for j = 0, 3 do p:s(i * 1.05, 2.47, -3 + j * 1.35, 0.14, "lace", { shadow = false }) end end
	p:b(0, 2.34, 1.95, 5.5, 0.2, 0.7, "lace")
	for s = -1, 1, 2 do p:e(s * 1.3, 2.75, 2.9, 2.4, 0.7, 1.2, "lace") end
end)

---------------------------------------------------------------- CUPBOARDS AND SHELVES
def("drawers", { 3.4, 3.4, 1.7 }, function(p, o)
	local w, n = o.wood or "mahog", o.n or 4
	p:b(0, 0.25, 0, 3.3, 3, 1.6, w) p:b(0, 3.22, 0, 3.6, 0.16, 1.85, w) p:b(0, 0, 0.05, 3.4, 0.3, 1.6, w)
	local h = 2.7 / n
	for i = 0, n - 1 do
		p:b(0, 0.42 + i * h, -0.82, 2.98, h - 0.1, 0.1, w, { col = K[w][2]:Lerp(rgb(255, 220, 170), 0.08) })
		for s = -1, 1, 2 do p:s(s * 0.85, 0.42 + i * h + h / 2 - 0.05, -0.93, 0.17, "brass", { shadow = false }) end
	end
	if o.open then p:b(0, 0.42 + (n - 1) * h, -1.15, 2.9, h - 0.12, 0.7, w) end
end)
def("wardrobebig", { 5, 8, 2.4 }, function(p, o)
	local w = o.wood or "walnut"
	p:b(0, 0.3, 0, 4.8, 7.4, 2.2, w) p:b(0, 0, 0, 5.1, 0.4, 2.4, w) p:b(0, 7.65, -0.02, 5.2, 0.35, 2.5, w)
	p:w(0, 8, 0.3, 5, 0.7, 1.7, w)
	for s = -1, 1, 2 do
		p:b(s * 1.18, 0.9, -1.13, 2.2, 6.4, 0.12, w, { col = K[w][2]:Lerp(rgb(255, 220, 170), 0.1) })
		p:b(s * 1.18, 4.2, -1.21, 1.5, 2.6, 0.06, o.mirror and "mirror" or w) p:b(s * 1.18, 1.3, -1.21, 1.5, 2.2, 0.06, w)
		p:s(s * 0.22, 4, -1.28, 0.2, "brass")
	end
end)
def("sideboard", { 6.4, 3.4, 2 }, function(p, o)
	local w = o.wood or "mahog"
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:c(sx * 2.9, 0, sz * 0.75, 0.15, 0.6, w) end end
	p:b(0, 0.55, 0, 6.2, 2.5, 1.8, w) p:b(0, 3.02, 0, 6.5, 0.2, 2.1, w)
	for i = -1, 1 do
		p:b(i * 2.04, 0.75, -0.93, 1.86, 1.35, 0.1, w, { col = K[w][2]:Lerp(rgb(255, 210, 160), 0.1) }) p:s(i * 2.04 + (i == 0 and 0.7 or -i * 0.7), 1.5, -1.03, 0.16, "brass")
		p:b(i * 2.04, 2.25, -0.93, 1.86, 0.6, 0.1, w, { col = K[w][2]:Lerp(rgb(255, 210, 160), 0.14) }) p:cx(i * 2.04, 2.55, -1.02, 0.06, 0.6, "brass")
	end
	if o.runner ~= false then p:b(0, 3.21, 0, 2.4, 0.04, 2.2, "lace") p:b(0, 2.8, -1.09, 2.4, 0.42, 0.03, "lace") end
end)
-- a dresser full of plates
def("dresser", { 6.2, 3.3, 2 }, function(p, o)
	local w = o.wood or "sage"
	local r = rnd(o)
	p:b(0, 0.2, 0, 6, 2.9, 1.9, w) p:b(0, 3.1, 0, 6.3, 0.2, 2.15, "oak") p:b(0, 0, 0, 5.8, 0.25, 1.7, w)
	for i = -1, 1 do p:b(i * 1.95, 0.4, -0.98, 1.8, 1.6, 0.1, w, { col = K[w][2]:Lerp(rgb(255, 255, 255), 0.12) }) p:b(i * 1.95, 2.2, -0.98, 1.8, 0.7, 0.1, w, { col = K[w][2]:Lerp(rgb(255, 255, 255), 0.12) }) p:s(i * 1.95, 2.55, -1.08, 0.17, "brass") p:s(i * 1.95 + 0.6, 1.3, -1.08, 0.17, "brass") end
	p:b(0, 3.3, 0.85, 6, 4.6, 0.12, w) for s = -1, 1, 2 do p:b(s * 2.95, 3.3, 0.45, 0.14, 4.6, 0.95, w) end p:b(0, 7.85, 0.35, 6.4, 0.25, 1.3, w)
	for i = 0, 2 do
		local y = 3.3 + i * 1.5
		if i > 0 then p:b(0, y, 0.45, 5.8, 0.12, 0.9, w) end
		for j = -2, 2 do
			if r:NextNumber() < 0.86 then
				if i < 2 then p:raw("Part", Enum.PartType.Cylinder, V(0.08, 0.95, 0.95), CFrame.new(j * 1.1, y + 0.62, 0.62) * A(rad(-10), rad(90), 0), j % 2 == 0 and "china" or "bluechina") p:raw("Part", Enum.PartType.Cylinder, V(0.1, 0.5, 0.5), CFrame.new(j * 1.1, y + 0.62, 0.58) * A(rad(-10), rad(90), 0), j % 2 == 0 and "bluechina" or "china")
				else p:c(j * 1.1, y + 0.12, 0.45, 0.28, 0.5, ({ "china", "clay", "bluechina" })[r:NextInteger(1, 3)]) end
			end
		end
		if i < 2 then for j = -2, 1 do p:c(j * 1.1 + 0.55, y + 1.02, 0.25, 0.15, 0.26, "china") end end -- cups on hooks
	end
end)
-- o.w, o.h, o.d; full of books
def("bookcase", nil, function(p, o)
	local W, H, D, w = o.w or 4, o.h or 8, o.d or 1.3, o.wood or "dark"
	local r = rnd(o)
	p:b(0, 0, D / 2 - 0.06, W, H, 0.12, w)
	for s = -1, 1, 2 do p:b(s * (W / 2 - 0.09), 0, 0, 0.18, H, D, w) end
	p:b(0, H, 0, W + 0.3, 0.25, D + 0.25, w) p:b(0, 0, 0, W - 0.3, 0.35, D - 0.1, w)
	local n = o.shelves or math.floor(H / 1.55)
	local gap = (H - 0.35) / n
	local spines = { rgb(104, 34, 32), rgb(44, 62, 48), rgb(48, 50, 76), rgb(120, 86, 48), rgb(70, 48, 40), rgb(150, 128, 92), rgb(34, 32, 36), rgb(90, 74, 100) }
	for i = 0, n - 1 do
		local y = 0.35 + i * gap
		if i > 0 then p:b(0, y - 0.06, 0, W - 0.3, 0.12, D - 0.14, w) end
		local x = -W / 2 + 0.24
		while x < W / 2 - 0.42 do
			local t = r:NextNumber(0.16, 0.42)
			if r:NextNumber() < (o.gaps or 0.1) then x += r:NextNumber(0.3, 0.8)
			else
				local h = math.min(gap - 0.24, r:NextNumber(0.86, 1.22))
				local lean = r:NextNumber() < 0.08 and 11 or 0
				p:b(x + t / 2 + (lean > 0 and 0.12 or 0), y + 0.05, 0.02, t, h, D - 0.45, "paper", { col = spines[r:NextInteger(1, #spines)], r = lean > 0 and A(0, 0, rad(lean)) or nil, shadow = false })
				x += t + (lean > 0 and 0.3 or 0.02)
			end
		end
	end
	p.hitbox = { W, H, D }
end)
-- plain wooden shelves. o.stuff = "jars" | "tins" | "boxes" | "pots" | "linen" | "props" | "mix"
def("shelves", nil, function(p, o)
	local W, H, D, w = o.w or 5, o.h or 7, o.d or 1.5, o.wood or "oldplanks"
	local r, n = rnd(o), o.shelves or 4
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:b(sx * (W / 2 - 0.1), 0, sz * (D / 2 - 0.1), 0.2, H, 0.2, w) end end
	local gap = (H - 0.6) / (n - 1)
	for i = 0, n - 1 do
		local y = 0.4 + i * gap
		p:b(0, y - 0.14, 0, W, 0.14, D, w)
		if i < n - 1 or o.top then
			local x = -W / 2 + 0.45
			while x < W / 2 - 0.35 do
				local kind = o.stuff or "mix"
				if kind == "mix" then kind = ({ "jars", "tins", "boxes", "pots" })[r:NextInteger(1, 4)] end
				local z, step = r:NextNumber(-D / 6, D / 6), 0.7
				if r:NextNumber() < (o.gaps or 0.15) then step = 0.6
				elseif kind == "jars" then
					local h = math.min(gap - 0.35, r:NextNumber(0.6, 0.95))
					p:c(x, y, z, 0.26, h, "glass", { shadow = false }) p:c(x, y + 0.03, z, 0.21, h * r:NextNumber(0.5, 0.85), o.fill or ({ "jam", "amber", "greenglass", "bread", "bone" })[r:NextInteger(1, 4)], { shadow = false }) p:c(x, y + h, z, 0.24, 0.12, o.lid or "brass", { shadow = false })
					step = 0.62
				elseif kind == "buttons" then -- jars of buttons, and every jar has a name on it
					local NAMES = { "Mabel", "Arthur", "Edie", "Wilf", "Nora", "Tom", "Ivy", "Stanley", "Hilda", "Percy", "Gertie", "Sue", "Harold", "Vera", "Cyril", "Winnie", "Bert", "Elsie", "Joan", "Reg" }
					p.jarNo = (p.jarNo or 0) + 1
					local last = i == 2 and x + 1.6 > W / 2 - 0.35
					local h = math.min(gap - 0.4, 0.98)
					p:c(x + 0.1, y, 0, 0.38, h, "glass", { shadow = false }) p:c(x + 0.1, y + h, 0, 0.35, 0.12, "brass", { shadow = false })
					if not last then for k = 0, r:NextInteger(4, 6) do p:c(x + 0.1 + r:NextNumber(-0.03, 0.03), y + 0.03 + k * 0.105, r:NextNumber(-0.03, 0.03), 0.31, 0.1, "cream", { shadow = false, col = ({ rgb(190, 60, 60), rgb(230, 214, 170), rgb(70, 96, 150), rgb(90, 140, 96), rgb(214, 160, 70), rgb(120, 70, 120), rgb(60, 50, 46), rgb(226, 150, 160) })[r:NextInteger(1, 8)] }) end end
					local tag = p:b(x + 0.1, y + 0.3, -0.39, 0.56, 0.34, 0.03, "paper", { shadow = false }) P.words(tag, nil, last and "YOU" or NAMES[(p.jarNo - 1) % #NAMES + 1], { px = 100, font = P.HAND, col = last and rgb(160, 24, 24) or rgb(50, 34, 28), far = 26 })
					step = 0.95
				elseif kind == "tins" then
					local h = r:NextNumber(0.45, 0.8)
					p:c(x, y, z, 0.27, h, "steel", { col = ({ rgb(150, 44, 40), rgb(60, 96, 72), rgb(204, 170, 96), rgb(70, 92, 130), rgb(210, 200, 176) })[r:NextInteger(1, 5)], shadow = false })
					if r:NextNumber() < 0.4 then p:c(x, y + h, z, 0.27, h, "steel", { col = rgb(196, 160, 92), shadow = false }) end
					step = 0.62
				elseif kind == "boxes" then
					local bw, bh = r:NextNumber(0.8, 1.5), math.min(gap - 0.25, r:NextNumber(0.6, 1.1))
					p:b(x + bw / 2 - 0.3, y, 0, bw, bh, D - 0.35, r:NextNumber() < 0.5 and "card" or "parcel", { r = A(0, rad(r:NextNumber(-4, 4)), 0) }) p:b(x + bw / 2 - 0.3, y + bh - 0.1, 0, bw * 0.24, 0.12, D - 0.33, "paper")
					step = bw + 0.15
				elseif kind == "pots" then p:c(x, y, z, 0.3, 0.36, ({ "clay", "china", "copper" })[r:NextInteger(1, 3)]) p:c(x, y + 0.36, z, 0.22, 0.18, "clay") step = 0.75
				elseif kind == "linen" then for j = 0, r:NextInteger(1, 3) do p:b(x + 0.35, y + j * 0.24, 0, 1.2, 0.22, D - 0.4, ({ "sheet", "linen", "rose", "duckegg" })[r:NextInteger(1, 4)], { r = A(0, rad(r:NextNumber(-3, 3)), 0) }) end step = 1.4 end
				x += step
			end
		end
	end
	p.hitbox = { W, H, D }
end)
K.bone = { M.SmoothPlastic, rgb(226, 214, 186), 0, 0 }
def("glasscabinet", { 5, 7.6, 1.8 }, function(p, o)
	local w = o.wood or "mahog"
	local r = rnd(o)
	p:b(0, 0, 0, 5, 1.4, 1.8, w) p:b(0, 7.2, 0, 5.2, 0.4, 2, w) p:b(0, 1.4, 0.82, 4.9, 5.8, 0.12, "velvet")
	for sx = -1, 1, 2 do for _, z in { -0.8, 0.75 } do p:b(sx * 2.4, 1.4, z, 0.18, 5.8, 0.18, w) end p:b(sx * 2.42, 1.4, 0, 0.05, 5.8, 1.4, "glass") end
	p:b(0, 1.4, -0.84, 0.16, 5.8, 0.14, w) for s = -1, 1, 2 do p:b(s * 1.2, 1.4, -0.86, 2.2, 5.8, 0.05, "glass") p:b(s * 1.2, 0.25, -0.94, 2, 0.9, 0.08, w) p:s(s * 0.2, 4, -0.98, 0.15, "brass") end
	for i = 0, 2 do
		local y = 1.42 + i * 1.9
		if i > 0 then p:b(0, y - 0.05, 0, 4.7, 0.08, 1.5, "glass", { t = 0.35 }) end
		for j = -1.5, 1.5, 1 do
			local x, z = j * 1.1, r:NextNumber(-0.2, 0.3)
			if o.stuff == "china" then p:c(x, y, z, 0.3, 0.06, "china") p:c(x, y + 0.06, z, 0.17, 0.3, "china") p:c(x, y + 0.5 > 0 and y + 0.36 or y, z, 0.08, 0.1, "bluechina")
			else -- cups and shields
				local s, m = r:NextNumber(0.8, 1.15), r:NextNumber() < 0.5 and "silver" or "brass"
				p:b(x, y, z, 0.42 * s, 0.24, 0.42 * s, "blackpaint") p:c(x, y + 0.24, z, 0.06, 0.4 * s, m) p:c(x, y + 0.24 + 0.4 * s, z, 0.24 * s, 0.46 * s, m)
				for q = -1, 1, 2 do p:bend({ { x + q * 0.24 * s, y + 0.3 + 0.75 * s, z }, { x + q * 0.42 * s, y + 0.2 + 0.7 * s, z }, { x + q * 0.24 * s, y + 0.26 + 0.45 * s, z } }, 0.035, m, { shadow = false }) end
			end
		end
	end
end)
def("desk", { 6, 3.2, 3 }, function(p, o)
	local w = o.wood or "mahog"
	for s = -1, 1, 2 do
		p:b(s * 2.15, 0.15, 0, 1.6, 2.7, 2.7, w)
		for i = 0, 2 do p:b(s * 2.15, 0.35 + i * 0.84, 1.38, 1.36, 0.72, 0.1, w, { col = K[w][2]:Lerp(rgb(255, 210, 160), 0.12) }) p:cx(s * 2.15, 0.75 + i * 0.84, 1.47, 0.05, 0.45, "brass") end
	end
	p:b(0, 0.6, -1.2, 2.8, 2.2, 0.14, w)
	p:b(0, 2.82, 0, 6.2, 0.24, 3.1, w) p:b(0, 3.05, 0.1, 4.4, 0.03, 2.2, "bottle")
end) -- the person sits at the back (+Z)
def("swivelchair", { 1.8, 1.9, 1.8 }, function(p, o)
	for i = 0, 4 do local a = rad(i * 72) p:bar(0, 0.45, 0, math.cos(a) * 0.95, 0.16, math.sin(a) * 0.95, 0.14, "iron") p:s(math.cos(a) * 0.95, 0.1, math.sin(a) * 0.95, 0.2, "rubber") end
	p:c(0, 0.4, 0, 0.12, 1.1, "iron") p:b(0, 1.5, 0, 1.8, 0.28, 1.7, "bottle") p:raw("Part", nil, V(1.6, 1.8, 0.26), CFrame.new(0, 2.95, 0.86) * A(rad(8), 0, 0), "bottle") p:bar(0, 1.5, 0.7, 0, 2.4, 0.95, 0.16, "iron")
	for s = -1, 1, 2 do p:bend({ { s * 0.85, 1.6, 0.4 }, { s * 1.02, 2.4, 0.4 }, { s * 1.02, 2.4, -0.5 } }, 0.07, "iron") end
	if o.seat ~= false then p:sit(0, 1.8, 0, 0, o.attr) end
end)
def("filing", { 1.8, 4.6, 2.1 }, function(p, o)
	p:b(0, 0, 0, 1.7, 4.6, 2, "greenmetal")
	local open = o.open
	for i = 0, 3 do
		local z = open == i and -1.75 or -1.03
		p:b(0, 0.16 + i * 1.1, z, 1.5, 1, 0.08, "greenmetal", { col = rgb(74, 98, 82) }) p:cx(0, 0.86 + i * 1.1, z - 0.1, 0.05, 0.5, "steel")
		local l = p:b(0, 0.42 + i * 1.1, z - 0.05, 0.7, 0.26, 0.03, "paper") if o.labels then P.words(l, nil, o.labels[i + 1] or "", { px = 90, far = 30 }) end
		if open == i then p:b(0, 0.2 + i * 1.1, -1.35, 1.4, 0.7, 0.8, "card") end
	end
end)
def("safe", { 2.4, 3, 2.2 }, function(p)
	p:b(0, 0.2, 0, 2.4, 2.8, 2.2, "greenmetal", { col = rgb(44, 56, 50) }) for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:c(sx * 0.9, 0, sz * 0.8, 0.18, 0.25, "iron") end end
	p:b(0, 0.45, -1.13, 2, 2.3, 0.12, "greenmetal", { col = rgb(56, 70, 62) }) p:cz(0.2, 1.7, -1.24, 0.3, 0.12, "brass") p:cz(-0.5, 1.7, -1.26, 0.09, 0.2, "brass")
	for i = 0, 2 do local a = rad(i * 60) p:rod(-0.5 - math.cos(a) * 0.35, 1.7 - math.sin(a) * 0.35, -1.36, -0.5 + math.cos(a) * 0.35, 1.7 + math.sin(a) * 0.35, -1.36, 0.045, "brass") end
	for s = -1, 1, 2 do p:c(1.05, s < 0 and 0.7 or 2.1, -1.14, 0.08, 0.4, "brass") end
end)

---------------------------------------------------------------- RUGS, CURTAINS AND PICTURES
def("rug", false, function(p, o)
	local W, D = o.w or 8, o.d or 6
	p:b(0, 0.01, 0, W, 0.05, D, o.a or "rugred", { shadow = false }) p:b(0, 0.02, 0, W - 0.8, 0.06, D - 0.8, o.b or "ruggold", { shadow = false }) p:b(0, 0.03, 0, W - 1.2, 0.07, D - 1.2, o.a or "rugred", { shadow = false })
	if o.plain then return end
	p:b(0, 0.04, 0, W * 0.34, 0.07, W * 0.34, o.b or "ruggold", { r = A(0, rad(45), 0), shadow = false }) p:b(0, 0.05, 0, W * 0.26, 0.07, W * 0.26, o.c or "rugblue", { r = A(0, rad(45), 0), shadow = false }) p:b(0, 0.06, 0, W * 0.1, 0.07, W * 0.1, o.b or "ruggold", { r = A(0, rad(45), 0), shadow = false })
	for s = -1, 1, 2 do for q = -1, 1, 2 do p:b(s * (W / 2 - 1.3), 0.04, q * (D / 2 - 1.3), 0.7, 0.07, 0.7, o.b or "ruggold", { r = A(0, rad(45), 0), shadow = false }) end end
	for s = -1, 1, 2 do for i = 0, math.floor(D / 0.7) - 1 do p:b(s * (W / 2 + 0.14), 0.01, -D / 2 + 0.35 + i * 0.7, 0.3, 0.03, 0.1, "linen", { shadow = false }) end end
end)
def("runner", false, function(p, o) -- a long carpet, o.w wide and o.len long, along Z
	local W, L = o.w or 4, o.len or 20
	p:b(0, 0.01, 0, W, 0.05, L, o.a or "rugred", { shadow = false }) for s = -1, 1, 2 do p:b(s * (W / 2 - 0.45), 0.02, 0, 0.25, 0.06, L, o.b or "ruggold", { shadow = false }) end
end)
-- heavy curtains either side of a window (or a stage). o.w = whole width, o.h, o.open = how much of it each side covers (0 to 0.5)
def("curtains", false, function(p, o)
	local W, H, cover, c = o.w or 9, o.h or 10, o.open or 0.2, o.cloth or "velvet"
	p:cx(0, H + 0.1, 0, 0.1, W + 1, "brass") for s = -1, 1, 2 do p:s(s * (W / 2 + 0.6), H + 0.1, 0, 0.4, "brass") end
	local each = W * cover
	local n = math.max(2, math.floor(each / (o.fold or 0.55)))
	for s = -1, 1, 2 do
		for i = 0, n - 1 do
			local x = s * (W / 2 - (i + 0.5) * each / n)
			p:c(x, 0.1, (i % 2) * 0.16, each / n * 0.62, H - 0.05, c, { col = K[c][2]:Lerp(rgb(0, 0, 0), (i % 2) * 0.22) })
		end
		if o.tie ~= false then p:cx(s * (W / 2 - each / 2), H * 0.4, 0.05, 0.42, each + 0.2, "brass", { col = rgb(196, 156, 84) }) end
	end
	if o.pelmet then for i = 0, math.floor(W / 1.6) do p:e(-W / 2 + i * 1.6, H - 0.25, -0.15, 1.9, 1.7, 0.5, c) end p:b(0, H - 0.1, -0.12, W + 1, 0.6, 0.5, c) end
end)
def("portrait", false, function(p, o) -- hangs on a wall: y in the CFrame is its middle, its back at z = 0
	local W, H = o.w or 2.6, o.h or 3.4
	for s = -1, 1, 2 do p:b(s * W / 2, -H / 2 - 0.18, -0.14, 0.36, H + 0.36, 0.26, o.frame or "brass") p:b(0, s * H / 2 - 0.18, -0.15, W + 0.3, 0.36, 0.27, o.frame or "brass") for q = -1, 1, 2 do p:s(s * W / 2, q * H / 2, -0.24, 0.34, o.frame or "brass", { shadow = false }) end end
	local canvas = p:b(0, -H / 2, -0.07, W, H, 0.08, "paper", { col = rgb(60, 46, 34), n = "Canvas" })
	P.portrait(canvas, o.seed or 1, o)
	if o.plate then local l = p:b(0, -H / 2 - 0.62, -0.12, 1.5, 0.32, 0.08, "brass") P.words(l, nil, o.plate, { px = 80, far = 26 }) end
end)
def("mirror", false, function(p, o)
	local W, H = o.w or 2.4, o.h or 3.2
	p:b(0, -H / 2, -0.06, W, H, 0.08, "mirror") for s = -1, 1, 2 do p:b(s * W / 2, -H / 2 - 0.12, -0.12, 0.26, H + 0.24, 0.2, o.frame or "brass") p:b(0, s * H / 2 - 0.13, -0.13, W + 0.24, 0.26, 0.21, o.frame or "brass") end
end)
def("notice", false, function(p, o) -- a cork board with bits of paper. o.notes = { words, ... }
	local W, H = o.w or 5, o.h or 3.4
	p:b(0, -H / 2, -0.08, W, H, 0.12, "card", { col = rgb(168, 122, 80) }) for s = -1, 1, 2 do p:b(s * W / 2, -H / 2 - 0.12, -0.12, 0.24, H + 0.24, 0.22, "dark") p:b(0, s * H / 2 - 0.12, -0.13, W + 0.24, 0.24, 0.23, "dark") end
	local r, notes = rnd(o), o.notes or {}
	local cols = math.ceil(#notes / 2)
	for i, words in notes do
		local c, row = math.floor((i - 1) / 2), (i - 1) % 2
		local w = (W - 0.6) / cols
		local x, y = -W / 2 + 0.3 + w * (c + 0.5), row == 0 and H * 0.24 or -H * 0.24
		local q = p:raw("Part", nil, V(w - 0.22, H * 0.42, 0.03), CFrame.new(-x, y, -0.17 - i * 0.004) * A(0, 0, rad(r:NextNumber(-5, 5))), "paper", { col = ({ rgb(236, 226, 196), rgb(240, 214, 150), rgb(226, 190, 184), rgb(200, 218, 206) })[r:NextInteger(1, 4)] })
		P.words(q, nil, words, { px = 60, far = 40 }) p:s(-x, y + H * 0.17, -0.2, 0.12, "redplastic", { shadow = false })
	end
end)
def("clockwall", false, function(p, o)
	local R = o.r or 1.2
	p:cz(0, 0, -0.1, R, 0.2, "dark") local f = p:cz(0, 0, -0.18, R * 0.86, 0.1, "china") f.Name = "Face"
	for i = 0, 11 do local a = rad(i * 30) p:raw("Part", nil, V(0.06, i % 3 == 0 and 0.26 or 0.14, 0.03), CFrame.new(math.sin(a) * R * 0.7, math.cos(a) * R * 0.7, -0.24) * A(0, 0, -a), "black", { shadow = false }) end
	local h, m = o.hour or 3, o.min or 7
	local ha, ma = rad((h % 12 + m / 60) * 30), rad(m * 6)
	p:rod(0, 0, -0.26, -math.sin(ha) * R * 0.42, math.cos(ha) * R * 0.42, -0.26, 0.05, "black", { n = "HourHand" }) p:rod(0, 0, -0.28, -math.sin(ma) * R * 0.64, math.cos(ma) * R * 0.64, -0.28, 0.035, "black", { n = "MinuteHand" }) p:s(0, 0, -0.28, 0.14, "brass", { shadow = false })
end)
def("clocktall", { 2.2, 8.4, 1.7 }, function(p, o)
	local w = o.wood or "mahog"
	p:b(0, 0, 0, 2.3, 0.35, 1.7, w) p:b(0, 0.35, 0, 2.1, 1.7, 1.5, w) p:b(0, 2.05, 0, 2.3, 0.2, 1.7, w)
	p:b(0, 2.25, 0.5, 1.6, 3.6, 0.12, w) for s = -1, 1, 2 do p:b(s * 0.76, 2.25, 0, 0.14, 3.6, 1.1, w) end p:b(0, 2.25, -0.55, 1.4, 3.6, 0.05, "glass")
	p:c(0, 3, 0, 0.03, 2.8, "brass") p:cz(0, 3, 0, 0.36, 0.08, "brass", { n = "Pendulum" }) for s = -1, 1, 2 do p:c(s * 0.4, 3.9, 0.15, 0.12, 0.8, "brass") end
	p:b(0, 5.85, 0, 2.3, 0.2, 1.7, w) p:b(0, 6.05, 0, 2, 2, 1.45, w)
	p:cz(0, 7.05, -0.74, 0.8, 0.08, "china") for i = 0, 11 do local a = rad(i * 30) p:raw("Part", nil, V(0.05, 0.16, 0.03), CFrame.new(math.sin(a) * 0.65, 7.05 + math.cos(a) * 0.65, -0.8) * A(0, 0, -a), "black", { shadow = false }) end
	p:rod(0, 7.05, -0.82, -0.34, 7.05, -0.82, 0.04, "black") p:rod(0, 7.05, -0.83, -0.36, 7.4, -0.83, 0.03, "black")
	for s = -1, 1, 2 do p:c(s * 0.95, 6.05, -0.7, 0.09, 2, "brass") p:raw("WedgePart", nil, V(1.4, 0.6, 1.1), CFrame.new(s * 0.58, 8.35, 0) * A(0, rad(s * 90), 0), w) end
	p:b(0, 8.02, 0, 2.3, 0.14, 1.6, w) p:s(0, 8.75, 0, 0.36, "brass")
end)

---------------------------------------------------------------- KEEPING WARM
def("radiator", nil, function(p, o) -- cast iron, backs onto a wall at +Z
	local n, H = o.n or 9, o.h or 2.5
	local col = o.look or "cream"
	for i = 0, n - 1 do
		local x = (i - (n - 1) / 2) * 0.36
		p:b(x, 0.3, 0, 0.26, H - 0.45, 0.66, col, { shadow = i % 3 == 0 }) p:cz(x, H - 0.13, 0, 0.14, 0.66, col, { shadow = false })
	end
	p:cx(0, 0.5, 0, 0.09, n * 0.36, col) p:cx(0, H - 0.4, 0, 0.09, n * 0.36, col)
	for s = -1, 1, 2 do p:b(s * (n - 1) * 0.18, 0, 0, 0.3, 0.32, 0.6, col) end
	p:c(n * 0.18 + 0.12, 0, 0, 0.07, 0.62, "copper") p:c(n * 0.18 + 0.12, 0.6, 0, 0.14, 0.24, "brass")
	p.hitbox = { n * 0.36, H, 0.8 }
end)
-- a small tiled fireplace. Backs onto a wall at +Z
def("fireplace", { 7, 5, 1.6 }, function(p, o)
	local w = o.wood or "mahog"
	p:b(0, 0, -0.9, 7, 0.16, 2.6, "slate") -- hearth
	for s = -1, 1, 2 do
		p:b(s * 2.95, 0, 0, 1, 4.6, 1.3, w) p:b(s * 2.95, 0, -0.1, 1.2, 0.6, 1.5, w) p:b(s * 2.95, 4.1, -0.1, 1.2, 0.4, 1.5, w)
		p:b(s * 2.95, 0.9, -0.68, 0.6, 2.9, 0.08, w, { col = K[w][2]:Lerp(rgb(255, 200, 150), 0.12) })
		p:b(s * 2.05, 0.1, -0.35, 0.85, 3.8, 0.3, "greentile") p:b(s * 1.68, 0.1, 0.2, 0.2, 3, 1, "iron")
	end
	p:b(0, 3.05, -0.32, 3.4, 0.9, 0.3, "greentile") p:b(0, 3.95, -0.05, 5, 0.65, 1.3, w) p:b(0, 4.6, -0.25, 7.6, 0.24, 1.9, w) p:b(0, 4.42, -0.15, 7.2, 0.2, 1.7, w)
	p:b(0, 0.1, 0.55, 3.3, 3, 0.1, "sootbrick") p:b(0, 0.14, 0.1, 3.2, 0.1, 1, "ash")
	for i = -3, 3 do p:b(i * 0.42, 0.25, -0.35, 0.08, 0.75, 0.08, "iron", { shadow = false }) end p:cx(0, 1, -0.35, 0.06, 3, "iron")
	local r = rnd(o) for i = 1, 9 do p:b(r:NextNumber(-1.1, 1.1), 0.25 + r:NextNumber(0, 0.3), r:NextNumber(-0.1, 0.3), 0.42, 0.34, 0.4, i % 3 == 0 and o.lit ~= false and "ember" or "coal", { r = A(r:NextNumber(0, 3), r:NextNumber(0, 3), 0), shadow = false }) end
	p:cx(0, 0.55, -2.05, 0.08, 6.4, "brass") for s = -1, 1, 2 do p:c(s * 3.2, 0.1, -2.05, 0.09, 0.6, "brass") p:s(s * 3.2, 0.8, -2.05, 0.28, "brass") end
	if o.lit ~= false then
		local f = p:b(0, 0.8, 0.05, 0.4, 0.4, 0.4, "flame", { t = 1, n = "Bulb" })
		p:light(f, rgb(255, 146, 66), 1.1, 20, true)
		local fire = Instance.new("Fire") fire.Size, fire.Heat, fire.Color, fire.SecondaryColor = 3, 5, rgb(255, 150, 60), rgb(160, 50, 20) fire.Parent = f
	end
end)

---------------------------------------------------------------- PLANTS
def("fern", { 1.2, 2, 1.2 }, function(p, o)
	local r, pot = rnd(o), o.pot or "clay"
	p:c(0, 0, 0, 0.5, 0.9, pot) p:c(0, 0.85, 0, 0.62, 0.22, pot) p:c(0, 1, 0, 0.52, 0.1, "soil")
	local leaf = o.dead and "deadleaf" or "leaf"
	for i = 1, o.n or 14 do
		local a, len, up = r:NextNumber(0, 6.28), r:NextNumber(1, 1.9) * (o.big or 1), r:NextNumber(0.5, 1.5) * (o.big or 1)
		local x, z = math.cos(a), math.sin(a)
		p:raw("Part", nil, V(0.26, 0.05, len * 0.7), CFrame.lookAt(V(x * len * 0.25, 1.1 + up * 0.6, z * len * 0.25), V(x * len * 0.7, 1.1 + up * 1.3, z * len * 0.7)), leaf, { shadow = false })
		p:raw("Part", nil, V(0.2, 0.05, len * 0.6), CFrame.lookAt(V(x * len * 0.72, 1.1 + up * (o.dead and 0.7 or 1.08), z * len * 0.72), V(x * len * 1.3, 1.1 + up * (o.dead and -0.2 or 0.6), z * len * 1.3)), leaf, { shadow = false, col = K[leaf][2]:Lerp(rgb(20, 40, 20), 0.2) })
	end
end)
def("palm", { 1.4, 3, 1.4 }, function(p, o) -- a tall half-dead potted palm
	p:c(0, 0, 0, 0.7, 1.1, "brass") p:c(0, 1.05, 0, 0.8, 0.2, "brass") p:c(0, 1.12, 0, 0.66, 0.1, "soil")
	p:bend({ { 0, 1.1, 0 }, { 0.1, 2.6, 0.05 }, { -0.05, 4.2, 0 } }, 0.14, "tweed")
	local r = rnd(o) for i = 0, 8 do local a = i / 9 * 6.28 + r:NextNumber(-0.2, 0.2) local x, z = math.cos(a), math.sin(a) p:raw("Part", nil, V(0.34, 0.05, 1.5), CFrame.lookAt(V(x * 0.6, 4.6, z * 0.6), V(x * 1.3, 5, z * 1.3)), "deadleaf") p:raw("Part", nil, V(0.26, 0.05, 1.5), CFrame.lookAt(V(x * 1.8, 4.7, z * 1.8), V(x * 2.4, 3.8, z * 2.4)), "deadleaf") end
end)
def("vase", false, function(p, o) -- sweetpeas in a vase
	p:c(0, 0, 0, 0.2, 0.2, o.pot or "bluechina") p:s(0, 0.36, 0, 0.52, o.pot or "bluechina") p:c(0, 0.5, 0, 0.14, 0.3, o.pot or "bluechina")
	local r = rnd(o) for i = 1, 7 do local x, z, h = r:NextNumber(-0.42, 0.42), r:NextNumber(-0.42, 0.42), r:NextNumber(1.1, 1.7) p:rod(0, 0.75, 0, x, h, z, 0.025, "leaf", { shadow = false }) p:s(x, h, z, 0.26, "rose", { col = ({ rgb(226, 132, 178), rgb(180, 120, 200), rgb(240, 196, 214), rgb(200, 70, 110) })[r:NextInteger(1, 4)], shadow = false }) end
end)
end
