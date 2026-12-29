-- PROPS B: front desk, cloakroom, kitchen, tea bar, toilets, laundry, office, things that stand on tables
return function(P)
local def, K, V, M, rgb, rad = P.def, P.K, Vector3.new, Enum.Material, Color3.fromRGB, math.rad
local A = CFrame.Angles
local function rnd(o) return Random.new(o.seed or 7) end
local function lighter(look, t) return { col = K[look][2]:Lerp(rgb(255, 222, 176), t or 0.12) } end

---------------------------------------------------------------- THE FRONT DESK
-- 13 wide, front looks along -Z, the person stands behind it at about z = +4.4
def("frontdesk", { { 13, 3.3, 2.6, 0, 0, 0 }, { 1.2, 3.3, 3, -5.9, 0, 2.6 }, { 1.2, 3.3, 3, 5.9, 0, 2.6 } }, function(p, o)
	local w = o.wood or "mahog"
	p:b(0, 0.25, 0.1, 12.6, 2.9, 2.2, w) p:b(0, 0, 0.1, 13, 0.3, 2.5, "blackpaint")
	p:b(0, 3.12, 0, 13.4, 0.22, 2.9, w) p:b(0, 3.0, -0.05, 13.1, 0.14, 2.7, w, lighter(w))
	for i = -2, 2 do -- panels with a carved bingo ball in each
		p:b(i * 2.5, 0.55, -1.03, 2.15, 2.3, 0.12, w, lighter(w, 0.14)) p:b(i * 2.5, 0.75, -1.1, 1.75, 1.9, 0.1, w)
		p:cz(i * 2.5, 1.7, -1.17, 0.58, 0.1, "brass") local ball = p:cz(i * 2.5, 1.7, -1.23, 0.48, 0.08, "bone")
		local plate = p:b(i * 2.5, 1.38, -1.3, 0.64, 0.64, 0.03, "bone") P.words(plate, nil, tostring(({ 31, 7, 19, 22, 88 })[i + 3]), { px = 70, font = P.TITLE, col = rgb(120, 24, 26), far = 50 })
	end
	for i = 0, 5 do p:c(-6.25 + i * 2.5, 0.3, -1.12, 0.14, 2.75, w) end
	p:cx(0, 0.62, -1.5, 0.08, 12.4, "brass") for i = -2, 2 do p:bar(i * 2.9, 0.62, -1.5, i * 2.9, 0.62, -1.05, 0.1, "brass") end
	for s = -1, 1, 2 do p:b(s * 5.9, 0, 2.6, 1.1, 3.1, 3, w) p:b(s * 5.9, 3.12, 2.6, 1.4, 0.22, 3.2, w) end
	p:b(0, 2.5, 0.6, 11, 0.1, 1.6, w) -- the shelf behind
end)
-- pigeonholes with keys, for the wall behind the desk. Hangs: y = bottom
def("keyrack", false, function(p, o)
	local w, r = o.wood or "mahog", rnd(o)
	local W, H, nx, ny = o.w or 9, o.h or 4.4, o.nx or 8, o.ny or 4
	p:b(0, 0, -0.06, W, H, 0.1, "dark")
	for i = 0, nx do p:b(-W / 2 + i * W / nx, 0, -0.45, 0.12, H, 0.8, w) end for j = 0, ny do p:b(0, j * H / ny - 0.06, -0.45, W + 0.12, 0.12, 0.82, w) end
	p:b(0, H + 0.04, -0.5, W + 0.6, 0.22, 1.1, w)
	local n = 0
	for j = ny - 1, 0, -1 do for i = 0, nx - 1 do
		n += 1
		local x, y = W / 2 - (i + 0.5) * W / nx, j * H / ny
		local tag = p:b(x, y + 0.03, -0.88, 0.44, 0.26, 0.03, "brass") P.words(tag, nil, tostring(n), { px = 80, far = 22 })
		if r:NextNumber() < 0.45 then p:b(x + 0.1, y + 0.06, -0.4, 0.6, 0.5, 0.08, "paper", { r = A(0, 0, rad(r:NextNumber(-20, 20))) }) end
		if r:NextNumber() < 0.6 then p:s(x, y + H / ny - 0.3, -0.84, 0.1, "brass", { shadow = false }) p:b(x, y + H / ny - 0.72, -0.86, 0.07, 0.4, 0.03, "brass") p:ring(x, y + H / ny - 0.78, -0.86, 0.1, 0.02, "brass", 6, true) end
	end end
end)
def("deskbell", false, function(p) p:c(0, 0, 0, 0.34, 0.1, "blackpaint") p:e(0, 0.14, 0, 0.6, 0.52, 0.6, "brass") p:c(0, 0.36, 0, 0.05, 0.14, "brass") p:s(0, 0.52, 0, 0.11, "brass") end)
def("openbook", false, function(p, o)
	p:b(0, 0, 0, 2.1, 0.08, 1.4, o.cover or "oxblood")
	for s = -1, 1, 2 do p:b(s * 0.5, 0.06, 0, 0.98, 0.12, 1.28, "paper", { r = A(0, 0, rad(s * 4)) }) end
	local l = p:b(0.5, 0.17, 0, 0.9, 0.02, 1.2, "paper", { r = A(0, 0, rad(4)) }) P.words(l, Enum.NormalId.Top, o.text or "Vera Pike ~ 11\nTom Sayle ~ 24\nEdie Marsh ~ 3\nPhyllis ~ 17\nyou ~", { px = 70, font = P.HAND, far = 24 })
	p:rod(0.95, 0.3, 0.5, 0.35, 0.24, -0.1, 0.03, "blackpaint") p:c(1.3, 0, 0.4, 0.16, 0.24, "greenglass")
end)
def("telephone", false, function(p)
	p:b(0, 0, 0, 0.95, 0.3, 0.8, "bakelite") p:w(0, 0.3, 0.02, 0.8, 0.3, 0.6, "bakelite")
	p:raw("Part", Enum.PartType.Cylinder, V(0.08, 0.5, 0.5), CFrame.new(0, 0.48, -0.12) * A(rad(-26), 0, 0) * A(0, 0, rad(90)), "brass") p:raw("Part", Enum.PartType.Cylinder, V(0.1, 0.24, 0.24), CFrame.new(0, 0.5, -0.13) * A(rad(-26), 0, 0) * A(0, 0, rad(90)), "china")
	p:cx(0, 0.8, 0.22, 0.09, 1.1, "bakelite") for s = -1, 1, 2 do p:s(s * 0.55, 0.74, 0.18, 0.32, "bakelite") p:b(s * 0.28, 0.55, 0.22, 0.1, 0.22, 0.16, "brass") end
	p:bend({ { 0.45, 0.1, 0.3 }, { 0.8, 0.05, 0.5 }, { 0.9, 0.05, 0.1 }, { 0.6, 0.6, 0.1 } }, 0.035, "black")
end)
def("wireless", false, function(p, o) -- an old valve radio with a glowing dial
	p:b(0, 0, 0, 2, 1.25, 0.9, "walnut") p:raw("Part", Enum.PartType.Cylinder, V(2, 0.5, 0.88), CFrame.new(0, 1.24, 0), "walnut")
	p:b(-0.42, 0.28, -0.46, 0.95, 0.82, 0.05, "tweed") for i = -2, 2 do p:b(-0.42 + i * 0.18, 0.28, -0.5, 0.05, 0.82, 0.04, "walnut") end
	local d = p:b(0.52, 0.66, -0.47, 0.7, 0.42, 0.05, "amber", { n = "Dial" }) d.Material = M.Neon d.Color = rgb(224, 160, 74) p:light(d, rgb(255, 178, 90), 0.4, 6)
	for s = -1, 1, 2 do p:cz(0.52 + s * 0.22, 0.38, -0.5, 0.11, 0.12, "brass") end
end)
def("bankerlamp", false, function(p, o)
	p:c(0, 0, 0, 0.36, 0.1, "brass") p:c(0, 0.1, 0, 0.05, 0.9, "brass") p:raw("Part", Enum.PartType.Cylinder, V(1.1, 0.42, 0.42), CFrame.new(0, 1.12, -0.05), o.shade or "greenglass", { t = 0.1 })
	local b = p:cx(0, 1.0, -0.05, 0.08, 0.8, "bulb", { n = "Bulb" }) if o.lit ~= false then p:light(b, rgb(255, 210, 140), 0.6, 9) end
end)
def("tablelamp", false, function(p, o)
	p:c(0, 0, 0, 0.34, 0.1, "brass") p:s(0, 0.42, 0, 0.6, o.base or "bluechina") p:c(0, 0.6, 0, 0.06, 0.5, "brass")
	p:c(0, 1, 0, 0.62, 0.36, o.shade or "rose") p:c(0, 1.34, 0, 0.46, 0.34, o.shade or "rose") p:c(0, 0.95, 0, 0.66, 0.07, "lace")
	local b = p:s(0, 1.1, 0, 0.3, "bulb", { n = "Bulb" }) if o.lit ~= false then p:light(b, rgb(255, 196, 128), 0.6, 11) end
end)
def("floorlamp", { 0.9, 5.5, 0.9 }, function(p, o)
	p:c(0, 0, 0, 0.66, 0.14, "dark") p:c(0, 0.14, 0, 0.08, 5, "dark") p:s(0, 1.4, 0, 0.3, "dark") p:s(0, 3.2, 0, 0.26, "dark")
	p:c(0, 5, 0, 1, 0.5, o.shade or "mustard") p:c(0, 5.5, 0, 0.8, 0.45, o.shade or "mustard") p:c(0, 5.9, 0, 0.56, 0.3, o.shade or "mustard") p:c(0, 4.92, 0, 1.04, 0.1, "lace")
	for i = 0, 11 do local a = i / 12 * 6.28 p:b(math.cos(a), 4.66, math.sin(a), 0.05, 0.28, 0.05, "lace", { shadow = false }) end
	local b = p:s(0, 5.1, 0, 0.4, "bulb", { n = "Bulb" }) if o.lit ~= false then p:light(b, rgb(255, 196, 128), 0.8, 15) end
end)
-- one coat hanging up. y in the CFrame is the hook
def("coat", false, function(p, o)
	local c = o.cloth or "tweed"
	local L = o.len or 3
	p:s(0, 0, -0.2, 0.12, "brass", { shadow = false })
	p:raw("Part", nil, V(0.75, 0.3, 0.5), CFrame.new(0, -0.24, -0.34), c) -- collar
	p:raw("Part", nil, V(1.35, 0.9, 0.52), CFrame.new(0, -0.72, -0.34), c) p:raw("Part", nil, V(1.5, L - 0.9, 0.6), CFrame.new(0, -1.1 - (L - 0.9) / 2, -0.36), c, { col = K[c][2]:Lerp(rgb(0, 0, 0), 0.1) })
	for s = -1, 1, 2 do p:rod(s * 0.62, -0.45, -0.34, s * 0.86, -1.5, -0.38, 0.2, c) p:rod(s * 0.86, -1.5, -0.38, s * 0.8, -2.35, -0.46, 0.17, c) end
	p:b(0, -1.1 - (L - 0.9), -0.67, 0.08, L - 0.5, 0.03, "black") for i = 0, 3 do p:s(0.14, -0.9 - i * 0.5, -0.68, 0.11, o.button or "brass", { shadow = false }) end
	if o.scarf then p:rod(-0.3, -0.12, -0.5, 0.32, -0.2, -0.62, 0.14, o.scarf) p:raw("Part", nil, V(0.3, 1.5, 0.1), CFrame.new(0.3, -0.95, -0.72), o.scarf) end
end)
-- a hat. y = where it sits
def("hat", false, function(p, o)
	local c, s = o.cloth or "tweed", o.style or 1
	if s == 1 then p:e(0, 0.12, 0, 1.15, 0.5, 1.25, c) p:raw("Part", Enum.PartType.Cylinder, V(0.05, 0.9, 0.9), CFrame.new(0, 0.07, -0.3) * A(0, 0, rad(90)), c) -- flat cap
	elseif s == 2 then p:c(0, 0, 0, 0.82, 0.07, c) p:c(0, 0.05, 0, 0.46, 0.5, c) p:c(0, 0.1, 0, 0.48, 0.12, "black") -- trilby
	else p:c(0, 0, 0, 0.86, 0.08, c) p:e(0, 0.24, 0, 0.94, 0.6, 0.94, c) p:c(0, 0.08, 0, 0.5, 0.12, o.band or "lace") p:s(0.42, 0.3, -0.2, 0.24, o.flower or "rose") p:s(0.3, 0.26, -0.38, 0.2, "mustard") end -- Sunday best
end)
-- a rail of coats. o.w, o.n, o.seed, o.empty (share of empty hooks). free-standing unless o.wall
def("coatrail", nil, function(p, o)
	local W, r, H = o.w or 6, rnd(o), o.h or 5.4
	if o.wall then p:b(0, H, -0.08, W, 0.5, 0.14, "dark") p:b(0, H + 0.7, -0.55, W, 0.12, 1.1, "dark") for s = -1, 1, 2 do p:b(s * (W / 2 - 0.15), H + 0.1, -0.5, 0.12, 0.6, 1, "dark") end
	else for s = -1, 1, 2 do p:c(s * W / 2, 0, 0, 0.09, H + 0.1, "iron") p:bar(s * W / 2, 0.1, -0.9, s * W / 2, 0.1, 0.9, 0.14, "iron") p:s(s * W / 2, 0.08, -0.9, 0.18, "rubber") p:s(s * W / 2, 0.08, 0.9, 0.18, "rubber") end p:cx(0, H + 0.1, 0, 0.09, W, "iron") p:cx(0, 0.9, 0, 0.06, W, "iron") end
	local n = o.n or math.floor(W / (o.wall and 1.5 or 0.72))
	local cloths = o.cloths or { "tweed", "navy", "oxblood", "bottle", "greycloth", "mustard", "rose", "blackcloth" }
	for i = 0, n - 1 do
		local x = -W / 2 + (i + 0.5) * W / n
		if r:NextNumber() > (o.empty or 0.1) then
			local cloth, L = cloths[r:NextInteger(1, #cloths)], r:NextNumber(2.4, 3.6)
			local turn = o.wall and A(0, rad(r:NextNumber(-6, 6)), 0) or A(0, rad(90 + r:NextNumber(-8, 8)), 0)
			local sub = P.pen("x", p.cf * CFrame.new(x, H + (o.wall and 0.18 or 0), o.wall and 0 or 0) * turn * CFrame.new(0, 0, o.wall and 0 or 0.35))
			P.defs.coat.f(sub, { cloth = cloth, len = L, scarf = r:NextNumber() < 0.25 and ({ "redcloth", "lace", "mustard" })[r:NextInteger(1, 3)] or nil })
			for _, q in sub.m:GetChildren() do q.Parent = p.m end
		end
		if o.wall then
			local tag = p:b(x, H + 0.28, -0.17, 0.3, 0.22, 0.03, "brass") P.words(tag, nil, tostring((o.from or 1) + i), { px = 90, far = 18 })
			if r:NextNumber() < (o.hats or 0.55) then local sub = P.pen("x", p.cf * CFrame.new(x, H + 0.82, -0.6) * A(0, rad(r:NextNumber(-40, 40)), 0)) P.defs.hat.f(sub, { style = r:NextInteger(1, 3), cloth = cloths[r:NextInteger(1, #cloths)] }) for _, q in sub.m:GetChildren() do q.Parent = p.m end end
		end
	end
	if not o.wall then p.hitbox = { W, H, 1.8 } end
end)
def("umbrellas", { 1.1, 2, 1.1 }, function(p, o)
	p:c(0, 0, 0, 0.55, 0.12, "iron") p:ring(0, 1.9, 0, 0.55, 0.05, "brass", 10) p:ring(0, 0.9, 0, 0.55, 0.035, "iron", 10) for i = 0, 4 do local a = i / 5 * 6.28 p:c(math.cos(a) * 0.55, 0.1, math.sin(a) * 0.55, 0.04, 1.8, "iron") end
	for i, c in { "blackcloth", "navy", "redcloth", "bottle" } do local a = i * 1.7 local x, z = math.cos(a) * 0.24, math.sin(a) * 0.24 p:rod(x * 0.4, 0.15, z * 0.4, x * 1.5, 2.9, z * 1.5, 0.15, c) p:rod(x * 1.5, 2.9, z * 1.5, x * 1.7, 3.5, z * 1.7, 0.04, "walnut") p:bend({ { x * 1.7, 3.5, z * 1.7 }, { x * 1.7 + 0.12, 3.72, z * 1.7 }, { x * 1.7 + 0.3, 3.6, z * 1.7 } }, 0.05, "walnut") end
end)
def("hatstand", { 0.9, 6, 0.9 }, function(p, o)
	p:c(0, 0.3, 0, 0.09, 5.6, "dark") for i = 0, 3 do local a = i / 4 * 6.28 + 0.4 p:bend({ { math.cos(a) * 0.1, 0.8, math.sin(a) * 0.1 }, { math.cos(a) * 0.6, 0.3, math.sin(a) * 0.6 }, { math.cos(a) * 0.9, 0.06, math.sin(a) * 0.9 } }, 0.07, "dark") p:bend({ { 0, 5.2, 0 }, { math.cos(a) * 0.5, 5.1, math.sin(a) * 0.5 }, { math.cos(a) * 0.75, 5.6, math.sin(a) * 0.75 } }, 0.05, "dark") end p:s(0, 6, 0, 0.24, "dark")
	if o.full ~= false then local sub = P.pen("x", p.cf * CFrame.new(0, 5.4, -0.45)) P.defs.coat.f(sub, { cloth = o.cloth or "bottle", len = 3.2 }) P.defs.hat.f(setmetatable({ m = sub.m, cf = p.cf * CFrame.new(0.6, 5.55, 0.4), n = 0 }, getmetatable(sub)), { style = 2 }) for _, q in sub.m:GetChildren() do q.Parent = p.m end end
end)
def("leaflets", { 2.4, 5, 1.2 }, function(p, o)
	p:b(0, 0, 0.3, 2.4, 5, 0.12, "oak") for i = 0, 3 do p:b(0, 0.7 + i * 1.05, -0.02 + i * 0.05, 2.4, 0.5, 0.08, "oak") for j = -1, 1 do p:raw("Part", nil, V(0.62, 0.9, 0.05), CFrame.new(j * 0.75, 1.2 + i * 1.05, 0.12) * A(rad(-8), 0, 0), "paper", { col = ({ rgb(222, 120, 92), rgb(120, 170, 160), rgb(236, 210, 130), rgb(150, 140, 190), rgb(226, 226, 210) })[(i * 3 + j + 1) % 5 + 1] }) end end
	p:b(0, 0, 0, 2.4, 0.3, 1, "oak") local s = p:b(0, 5.02, 0.28, 2.4, 0.5, 0.1, "cream") P.words(s, nil, "THINGS TO DO IN ST MORWEN", { px = 60, font = P.TITLE, far = 40 })
end)
def("sweetjar", false, function(p, o) p:c(0, 0, 0, 0.36, 0.8, "glass") local r = rnd(o) for i = 1, 12 do p:s(r:NextNumber(-0.2, 0.2), 0.12 + math.floor(i / 4) * 0.17, r:NextNumber(-0.2, 0.2), 0.2, ({ "jam", "amber", "greenglass", "icing" })[i % 4 + 1], { shadow = false }) end p:c(0, 0.8, 0, 0.3, 0.14, "brass") p:s(0, 1, 0, 0.16, "brass") end)
def("raffle", nil, function(p, o) -- the prize table
	P.defs.table.f(p, { w = 8, d = 3, h = 2.9, cloth = "redcloth", trim = "lace" })
	p:b(-2.8, 2.98, 0, 1.6, 0.8, 1.1, "parcel") for i = -1, 1 do p:c(-2.8 + i * 0.4, 3.4, 0, 0.14, 1.2, i == 0 and "greenglass" or "amber") end p:e(-2.3, 3.9, -0.2, 0.6, 0.4, 0.4, "bread") -- hamper
	p:s(-0.7, 3.5, 0, 1, "tan") p:s(-0.7, 4.3, 0, 0.75, "tan") for s = -1, 1, 2 do p:s(-0.7 + s * 0.28, 4.65, 0, 0.28, "tan") p:s(-0.7 + s * 0.14, 4.36, -0.36, 0.09, "black") p:e(-0.7 + s * 0.5, 3.55, -0.2, 0.34, 0.7, 0.34, "tan") p:e(-0.7 + s * 0.3, 3.1, -0.45, 0.36, 0.3, 0.6, "tan") end p:s(-0.7, 4.22, -0.38, 0.14, "black") p:b(-0.7, 3.86, -0.42, 0.5, 0.2, 0.1, "redcloth")
	p:c(1, 2.98, 0, 0.6, 0.8, "glass") for i = 0, 9 do p:b(1 + math.cos(i) * 0.3, 3.02 + i * 0.06, math.sin(i * 2) * 0.3, 0.3, 0.05, 0.16, "paper", { col = ({ rgb(226, 120, 130), rgb(240, 220, 120), rgb(130, 190, 220) })[i % 3 + 1], r = A(0, i, 0), shadow = false }) end -- raffle tickets
	p:b(2.8, 2.98, 0.1, 1.5, 1, 0.9, "duckegg") p:b(2.8, 2.98, 0.1, 0.2, 1.02, 0.94, "redcloth") p:b(2.8, 3.4, 0.1, 1.54, 0.2, 0.94, "redcloth") p:s(2.65, 4.1, 0.1, 0.3, "redcloth") p:s(2.95, 4.1, 0.1, 0.3, "redcloth")
	local s = p:b(0, 1.75, -1.72, 4.6, 0.9, 0.06, "cream") P.words(s, nil, "GRAND RAFFLE\nfirst prize: a night with Grandma", { px = 50, font = P.TITLE, col = rgb(120, 24, 26), far = 50 })
	p.hitbox = { 8, 3, 3 }
end)
def("fishtank", { 4, 5, 1.8 }, function(p, o)
	p:b(0, 0, 0, 4, 2.4, 1.7, "dark") for s = -1, 1, 2 do p:b(s, 0.3, -0.88, 1.8, 1.8, 0.06, "dark", lighter("dark")) end
	p:b(0, 2.4, 0, 3.8, 0.2, 1.6, "stone", { col = rgb(196, 160, 104) }) p:b(0, 2.42, 0, 3.86, 2.3, 1.66, "glass", { t = 0.72, col = rgb(140, 200, 196) }) for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:b(sx * 1.92, 2.4, sz * 0.82, 0.1, 2.4, 0.1, "brass") end end p:b(0, 4.74, 0, 4, 0.22, 1.8, "brass")
	for i = 0, 6 do p:bend({ { -1.5 + i * 0.5, 2.6, 0.4 - (i % 3) * 0.3 }, { -1.4 + i * 0.5, 3.2, 0.4 - (i % 3) * 0.3 }, { -1.6 + i * 0.5, 3.6 + (i % 2) * 0.5, 0.4 - (i % 3) * 0.3 } }, 0.05, "leaf", { shadow = false }) end
	p:b(0.9, 2.6, 0.2, 0.7, 0.8, 0.5, "stone") p:b(0.9, 2.6, -0.1, 0.3, 0.45, 0.2, "black") p:raw("WedgePart", nil, V(0.5, 0.4, 0.8), CFrame.new(0.9, 3.6, 0.2) * A(0, rad(90), 0), "redtile")
	local l = p:b(0, 4.66, 0, 3.4, 0.08, 0.3, "moon", { n = "Bulb" }) p:light(l, rgb(150, 220, 215), 0.7, 9)
	p:e(-0.6, 3.6, -0.1, 0.6, 0.36, 0.2, "amber", { col = rgb(240, 130, 40), t = 0, n = "Fish" }) p:w(-1.0, 3.45, -0.1, 0.08, 0.34, 0.3, "amber", 90, { col = rgb(240, 130, 40), t = 0 })
end)
def("mat", false, function(p, o) local m = p:b(0, 0.01, 0, o.w or 7, 0.07, o.d or 3.4, "tweed", { shadow = false }) p:b(0, 0.02, 0, (o.w or 7) - 0.5, 0.08, (o.d or 3.4) - 0.5, "deadleaf", { shadow = false, n = "Words" }) P.words(p.m.Words, Enum.NormalId.Top, o.text or "WIPE YOUR FEET", { px = 40, font = P.TITLE, col = rgb(40, 24, 18), far = 50 }) end)

---------------------------------------------------------------- KITCHEN
def("range", { 7, 4, 2.8 }, function(p, o) -- a big black iron cooker. Backs onto a wall at +Z
	p:b(0, 0.3, 0, 6.8, 3, 2.6, "iron") p:b(0, 0, 0.1, 6.4, 0.35, 2.3, "blackpaint") p:b(0, 3.28, -0.05, 7, 0.18, 2.8, "blackpaint")
	for i = -1, 1 do p:b(i * 2.2, 0.75, -1.33, 2, 2.1, 0.12, "greenmetal", { col = rgb(46, 78, 70) }) p:b(i * 2.2, 0.95, -1.4, 1.6, 1.7, 0.06, "greenmetal", { col = rgb(58, 94, 84) }) p:cx(i * 2.2, 2.5, -1.52, 0.06, 1.3, "brass") p:s(i * 2.2 + 0.8, 1.7, -1.46, 0.14, "brass") end
	for i = -1, 1, 2 do p:c(i * 1.7, 3.46, -0.1, 0.95, 0.08, "steel") p:c(i * 1.7, 3.5, -0.1, 0.85, 0.08, "iron") end
	local g = p:b(0, 1.2, -1.46, 0.9, 0.5, 0.05, "ember", { n = "Bulb" }) p:light(g, rgb(255, 120, 50), 0.8, 11) for i = -2, 2 do p:b(i * 0.18, 1.15, -1.5, 0.05, 0.6, 0.05, "iron", { shadow = false }) end
	p:cx(0, 3.15, -1.75, 0.07, 6.6, "brass") for s = -1, 1, 2 do p:bar(s * 3.1, 3.15, -1.75, s * 3.1, 3.2, -1.3, 0.09, "brass") end
	p:b(0, 3.46, 1.2, 6.8, 1.5, 0.2, "greentile", { col = rgb(188, 196, 176) }) p:c(2.6, 3.4, 0.7, 0.42, o.flue or 9, "iron") p:c(2.6, 4.6, 0.7, 0.5, 0.2, "brass")
	if o.towel ~= false then p:b(-1.9, 1.7, -1.86, 1, 1.5, 0.06, "sheet") p:b(-1.9, 1.95, -1.9, 1, 0.16, 0.04, "bluepaint") end
	if o.pot ~= false then p:c(-1.7, 3.56, -0.1, 0.72, 1, "copper") p:c(-1.7, 4.56, -0.1, 0.76, 0.1, "copper") p:s(-1.7, 4.74, -0.1, 0.2, "brass") for s = -1, 1, 2 do p:bend({ { -1.7 + s * 0.7, 4.3, -0.1 }, { -1.7 + s * 0.95, 4.25, -0.1 }, { -1.7 + s * 0.7, 4.05, -0.1 } }, 0.05, "brass") end end
end)
def("kettle", false, function(p, o) p:e(0, 0.45, 0, 1.1, 0.9, 1.1, o.look or "copper") p:c(0, 0, 0, 0.5, 0.4, o.look or "copper") p:c(0, 0.82, 0, 0.26, 0.1, "brass") p:s(0, 0.96, 0, 0.16, "bakelite") p:bend({ { -0.45, 0.35, 0 }, { -0.8, 0.6, 0 }, { -0.95, 0.92, 0 } }, 0.1, o.look or "copper") p:bend({ { 0.4, 0.8, 0 }, { 0.35, 1.3, 0 }, { -0.35, 1.3, 0 }, { -0.4, 0.8, 0 } }, 0.055, "bakelite") end)
-- units along a wall. o.w long, o.look, o.top
def("counter", nil, function(p, o)
	local W, H, D, look = o.w or 6, o.h or 3.1, o.d or 2.2, o.look or "sage"
	p:b(0, 0.3, 0.05, W, H - 0.5, D - 0.2, look) p:b(0, 0, 0.2, W - 0.2, 0.32, D - 0.5, "blackpaint") p:b(0, H - 0.2, 0, W + 0.1, 0.2, D, o.top or "oak")
	local n = math.max(1, math.floor(W / 2 + 0.5))
	for i = 0, n - 1 do
		local x, w = -W / 2 + (i + 0.5) * W / n, W / n - 0.12
		if o.drawers and i % 2 == 0 then for j = 0, 2 do p:b(x, 0.45 + j * 0.76, -D / 2 + 0.12, w, 0.68, 0.1, look, { col = K[look][2]:Lerp(rgb(255, 255, 255), 0.14) }) p:cx(x, 0.95 + j * 0.76, -D / 2 + 0.02, 0.05, 0.5, "brass") end
		else p:b(x, 0.45, -D / 2 + 0.12, w, H - 0.85, 0.1, look, { col = K[look][2]:Lerp(rgb(255, 255, 255), 0.14) }) p:b(x, 0.65, -D / 2 + 0.05, w - 0.4, H - 1.25, 0.06, look) p:s(x + (i % 2 == 0 and 1 or -1) * (w / 2 - 0.2), H * 0.6, -D / 2 - 0.02, 0.14, "brass", { shadow = false }) end
	end
	p.hitbox = { W, H, D }
end)
def("wallunit", false, function(p, o) -- cupboards on a wall. y = bottom, back at z = 0
	local W, H, look = o.w or 4, o.h or 2.6, o.look or "sage"
	p:b(0, 0, -0.6, W, H, 1.2, look) p:b(0, H, -0.65, W + 0.2, 0.14, 1.35, look)
	local n = math.max(1, math.floor(W / 2 + 0.5)) for i = 0, n - 1 do local x, w = -W / 2 + (i + 0.5) * W / n, W / n - 0.1 p:b(x, 0.1, -1.24, w, H - 0.2, 0.1, look, { col = K[look][2]:Lerp(rgb(255, 255, 255), 0.14) }) p:b(x, 0.3, -1.3, w - 0.4, H - 0.6, 0.05, look) p:s(x + (i % 2 == 0 and 1 or -1) * (w / 2 - 0.18), 0.4, -1.34, 0.12, "brass", { shadow = false }) end
end)
def("sink", { 5, 3.4, 2.3 }, function(p, o)
	p:b(0, 0.3, 0.05, 5, 1.9, 2, o.look or "sage") for i = -1, 1, 2 do p:b(i * 1.2, 0.45, -1, 2.2, 1.6, 0.1, o.look or "sage", { col = K[o.look or "sage"][2]:Lerp(rgb(255, 255, 255), 0.14) }) p:s(i * 0.25, 1.4, -1.08, 0.14, "brass") end p:b(0, 0, 0.2, 4.8, 0.32, 1.7, "blackpaint")
	p:b(0, 2.2, -0.95, 2.9, 1.05, 0.25, "enamel") p:b(0, 2.2, 0.75, 2.9, 1.05, 0.25, "enamel") for s = -1, 1, 2 do p:b(s * 1.35, 2.2, -0.1, 0.22, 1.05, 1.9, "enamel") p:b(s * 2, 2.95, 0, 1.1, 0.24, 2.2, "oak") p:b(s * 2, 2.2, 0.05, 1, 0.75, 2, o.look or "sage") end p:b(0, 2.2, -0.1, 2.6, 0.2, 1.8, "enamel") p:b(0, 2.75, -0.1, 2.5, 0.06, 1.6, "glass", { col = rgb(150, 170, 160), t = 0.4 })
	p:b(0, 3.2, 1, 5, 1.2, 0.12, "tile") for s = -1, 1, 2 do p:bend({ { s * 0.45, 3.75, 0.9 }, { s * 0.45, 3.75, 0.5 }, { s * 0.32, 3.4, 0.36 } }, 0.07, "brass") p:cx(s * 0.45, 3.95, 0.7, 0.05, 0.4, "brass") end
	if o.dishes ~= false then for i = 0, 4 do p:raw("Part", Enum.PartType.Cylinder, V(0.07, 0.95, 0.95), CFrame.new(1.7 + i * 0.16, 3.65, 0) * A(0, 0, rad(8)), i % 2 == 0 and "china" or "bluechina") end p:c(-1.9, 3.2, 0.2, 0.2, 0.34, "china") p:c(-2.2, 3.2, -0.3, 0.2, 0.34, "china") end
end)
def("fridge", { 2.8, 5.8, 2.6 }, function(p, o)
	local look = o.look or "enamel"
	p:b(0, 0.3, 0, 2.7, 5, 2.3, look) p:cx(0, 5.3, 0, 0.42, 2.7, look) p:b(0, 5.2, 0, 2.7, 0.5, 1.6, look) p:b(0, 0, 0.1, 2.4, 0.35, 2, "blackpaint")
	p:b(0, 0.6, -1.22, 2.5, 3.2, 0.2, look, { col = rgb(216, 226, 212) }) p:b(0, 3.95, -1.22, 2.5, 1.3, 0.2, look, { col = rgb(216, 226, 212) }) p:bar(-1, 2.8, -1.42, -1, 3.5, -1.42, 0.14, "silver") p:bar(-1, 4.1, -1.42, -1, 4.6, -1.42, 0.14, "silver") p:b(0.4, 4.7, -1.34, 1, 0.16, 0.04, "silver")
	p:raw("Part", nil, V(0.75, 0.55, 0.03), CFrame.new(0.4, 2.7, -1.34) * A(0, 0, rad(5)), "paper", { n = "Note" }) P.words(p.m.Note, nil, o.note or "MILK\nBREAD\nKIDS", { px = 60, font = P.HAND, far = 24 }) p:s(0.4, 2.95, -1.36, 0.1, "redplastic")
end)
-- hanging rack of pans. y = the ceiling, o.drop = how far down it hangs
def("potrack", false, function(p, o)
	local W, D, y = o.w or 6, o.d or 2.4, -(o.drop or 5)
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:rod(sx * W / 2, y, sz * D / 2, sx * W / 4, 0, 0, 0.035, "iron", { shadow = false }) end p:bar(sx * W / 2, y, -D / 2, sx * W / 2, y, D / 2, 0.12, "iron") end
	for i = 0, 2 do p:bar(-W / 2, y, -D / 2 + i * D / 2, W / 2, y, -D / 2 + i * D / 2, 0.1, "iron") end
	local r = rnd(o)
	for i = 0, (o.n or 9) - 1 do
		local x, z, s = -W / 2 + 0.5 + i * (W - 1) / ((o.n or 9) - 1), ({ -D / 2, D / 2, 0 })[i % 3 + 1], r:NextNumber(0.42, 0.68)
		p:rod(x, y, z, x, y - 0.35, z, 0.025, "iron", { shadow = false })
		if i % 4 == 3 then p:b(x, y - 1.5, z, 0.1, 1.2, 0.04, "steel") p:e(x, y - 1.55, z, 0.42, 0.55, 0.16, "steel") else p:b(x, y - 1.25, z, 0.12, 0.95, 0.06, "iron") p:raw("Part", Enum.PartType.Cylinder, V(0.3, s * 2, s * 2), CFrame.new(x, y - 1.2 - s, z) * A(0, rad(90 + r:NextNumber(-20, 20)), 0), i % 2 == 0 and "copper" or "iron") end
	end
end)
def("mixingbowl", false, function(p) p:c(0, 0, 0, 0.4, 0.1, "china") p:c(0, 0.08, 0, 0.6, 0.24, "china") p:c(0, 0.3, 0, 0.78, 0.36, "china") p:c(0, 0.45, 0, 0.8, 0.1, "bluechina") p:c(0, 0.52, 0, 0.68, 0.16, "cake") p:rod(0.2, 0.6, 0.1, 0.8, 1.5, 0.5, 0.06, "pine") end)
def("choppingboard", false, function(p, o) p:b(0, 0, 0, 1.8, 0.12, 1.1, "pine") for i = 0, 3 do p:raw("Part", Enum.PartType.Cylinder, V(0.09, 0.3, 0.3), CFrame.new(-0.5 + i * 0.16, 0.24, -0.1) * A(0, 0, rad(i * 12)), "amber", { t = 0, col = rgb(226, 120, 40) }) end p:raw("Part", nil, V(1.1, 0.03, 0.26), CFrame.new(0.3, 0.16, 0.3) * A(0, rad(12), 0), "silver") p:raw("Part", nil, V(0.5, 0.1, 0.16), CFrame.new(1.05, 0.18, 0.14) * A(0, rad(12), 0), "bakelite") end)
def("breadbin", false, function(p) p:b(0, 0, 0, 2, 0.8, 1.2, "cream") p:raw("Part", Enum.PartType.Cylinder, V(2, 1.18, 1.18), CFrame.new(0, 0.78, 0), "cream") local l = p:b(0, 0.35, -0.62, 1.2, 0.4, 0.04, "cream") P.words(l, nil, "BREAD", { px = 60, font = P.TITLE, far = 30 }) p:s(0, 1.0, -0.6, 0.14, "brass") end)
def("cakedome", false, function(p, o) p:c(0, 0, 0, 0.36, 0.12, "china") p:c(0, 0.1, 0, 0.12, 0.5, "china") p:c(0, 0.6, 0, 0.9, 0.08, "china") p:c(0, 0.68, 0, 0.6, 0.5, o.cake or "cake") p:c(0, 0.86, 0, 0.61, 0.1, "jam") p:c(0, 1.18, 0, 0.62, 0.1, "icing") for i = 0, 5 do p:s(math.cos(i * 1.05) * 0.42, 1.34, math.sin(i * 1.05) * 0.42, 0.15, "jam", { shadow = false }) end if o.dome ~= false then p:c(0, 0.68, 0, 0.82, 0.8, "glass", { t = 0.78 }) p:e(0, 1.48, 0, 1.62, 0.7, 1.62, "glass", { t = 0.78 }) p:s(0, 1.88, 0, 0.18, "glass") end end)
def("buns", false, function(p, o) p:c(0, 0, 0, 0.75, 0.08, o.plate or "china") local r = rnd(o) for i = 0, 6 do local a = i * 1.05 local R = i == 6 and 0 or 0.45 p:e(math.cos(a) * R, 0.24 + (i == 6 and 0.22 or 0), math.sin(a) * R, 0.46, 0.34, 0.46, "bread") p:s(math.cos(a) * R, 0.42 + (i == 6 and 0.22 or 0), math.sin(a) * R, 0.1, "jam", { shadow = false }) end end)
def("sandwiches", false, function(p, o) p:b(0, 0, 0, 2.2, 0.08, 1.3, "silver") for i = 0, 4 do for s = -1, 1, 2 do p:raw("WedgePart", nil, V(0.32, 0.5, 0.5), CFrame.new(-0.8 + i * 0.4, 0.33, s * 0.3) * A(0, rad(90 + s * 90), 0), "bread", { col = rgb(236, 222, 190) }) end end end)
def("urn", false, function(p, o) p:c(0, 0, 0, 0.8, 0.2, "bakelite") p:c(0, 0.2, 0, 0.72, 1.9, "silver") p:c(0, 0.5, 0, 0.75, 0.1, "brass") p:c(0, 1.8, 0, 0.75, 0.1, "brass") p:e(0, 2.12, 0, 1.44, 0.5, 1.44, "silver") p:s(0, 2.44, 0, 0.2, "bakelite") p:cz(0, 0.55, -0.85, 0.08, 0.4, "brass") p:c(0, 0.3, -1.02, 0.06, 0.3, "brass") p:cx(0, 0.72, -0.98, 0.05, 0.36, "bakelite") for s = -1, 1, 2 do p:bend({ { s * 0.7, 1.7, 0 }, { s * 1, 1.6, 0 }, { s * 0.7, 1.3, 0 } }, 0.05, "brass") end end)
def("cups", false, function(p, o) for i = 0, (o.n or 6) - 1 do local x, z = (i % 3) * 0.62 - 0.62, math.floor(i / 3) * 0.62 - 0.3 p:c(x, 0, z, 0.28, 0.05, "china") for j = 0, 1 do p:c(x, 0.05 + j * 0.24, z, 0.18, 0.26, j == 0 and "china" or "bluechina") end end end)
def("teapot", false, function(p, o) p:e(0, 0.45, 0, 0.95, 0.85, 0.95, o.look or "bluechina") p:c(0, 0, 0, 0.3, 0.12, o.look or "bluechina") p:c(0, 0.82, 0, 0.22, 0.08, "china") p:s(0, 0.96, 0, 0.14, "china") p:bend({ { -0.4, 0.35, 0 }, { -0.68, 0.5, 0 }, { -0.8, 0.8, 0 } }, 0.08, o.look or "bluechina") p:bend({ { 0.4, 0.68, 0 }, { 0.75, 0.68, 0 }, { 0.72, 0.35, 0 }, { 0.42, 0.25, 0 } }, 0.05, o.look or "bluechina") end)
-- the tea bar: a long counter, front looks along -Z. o.w
def("teabar", nil, function(p, o)
	local W = o.w or 24
	p:b(0, 0.25, 0.1, W, 2.9, 2.2, "cream") p:b(0, 0, 0.1, W, 0.3, 2.4, "dark") p:b(0, 3.12, 0, W + 0.4, 0.24, 2.8, "oak")
	local n = math.floor(W / 1.5) for i = 0, n - 1 do local x = -W / 2 + (i + 0.5) * W / n p:b(x, 0.35, -1.05, W / n - 0.14, 2.6, 0.1, i % 2 == 0 and "teal" or "cream") end
	for i = 0, n do p:s(-W / 2 + i * W / n, 2.86, -1.1, 0.2, "brass", { shadow = false }) end
	p.hitbox = { W, 3.3, 2.6 }
end)
def("blackboard", false, function(p, o) -- on a wall, y = middle
	local W, H = o.w or 5, o.h or 3.6
	p:b(0, -H / 2, -0.08, W, H, 0.12, "black", { col = rgb(32, 40, 38), n = "Board" }) for s = -1, 1, 2 do p:b(s * W / 2, -H / 2 - 0.12, -0.12, 0.24, H + 0.24, 0.2, "oak") p:b(0, s * H / 2 - 0.12, -0.13, W + 0.24, 0.24, 0.21, "oak") end
	P.words(p.m.Board, nil, o.text or "TEAS", { px = 50, font = P.HAND, col = rgb(232, 230, 216), far = 60, w = 0.94, h = 0.92 })
end)
def("dumbwaiter", { 3.6, 7, 1.4 }, function(p, o)
	p:b(-1.6, 0, 0, 0.4, 7, 1.4, "dark") p:b(1.6, 0, 0, 0.4, 7, 1.4, "dark") p:b(0, 6.4, 0, 3.6, 0.7, 1.4, "dark") p:b(0, 0, 0, 2.9, 1, 1.4, "dark") p:b(0, 1, 0.6, 2.9, 5.4, 0.1, "black") p:b(0, 1, 0, 2.8, 0.12, 1.2, "oldplanks") p:b(0, 4.6, 0, 2.8, 0.12, 1.2, "oldplanks") p:rod(0, 4.7, 0, 0, 6.4, 0, 0.06, "tweed") p:b(1.6, 3, -0.74, 0.3, 0.8, 0.08, "brass") p:s(1.6, 3.55, -0.8, 0.14, "redplastic") p:s(1.6, 3.25, -0.8, 0.14, "greenglass")
	local s = p:b(0, 6.5, -0.73, 2.4, 0.5, 0.05, "cream") P.words(s, nil, "DUMB WAITER", { px = 60, font = P.TITLE, far = 40 })
end)
def("sack", { 1.6, 1.6, 1.4 }, function(p, o) local c = o.look or "linen" p:e(0, 0.85, 0, 1.7, 1.9, 1.4, c) p:b(0, 0, 0, 1.5, 0.7, 1.2, c) p:e(0, 1.78, 0, 0.8, 0.4, 0.7, c) p:c(0, 1.62, 0, 0.32, 0.12, "tweed") if o.text then p:b(0, 0.6, -0.72, 0.9, 0.5, 0.04, c, { n = "Words" }) P.words(p.m.Words, nil, o.text, { px = 60, font = P.TITLE, far = 30 }) end end)
def("crate", nil, function(p, o)
	local W, H, D, w = o.w or 2, o.h or 1.6, o.d or 1.6, o.wood or "pine"
	for i = 0, 2 do for s = -1, 1, 2 do p:b(0, 0.05 + i * H / 3, s * (D / 2 - 0.05), W, H / 3 - 0.1, 0.1, w) p:b(s * (W / 2 - 0.05), 0.06 + i * H / 3, 0, 0.1, H / 3 - 0.1, D - 0.2, w) end end p:b(0, 0, 0, W - 0.1, 0.1, D - 0.1, w)
	for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:b(sx * (W / 2 - 0.16), 0, sz * (D / 2 - 0.16), 0.16, H, 0.16, w) end end
	if o.lid then p:b(0, H - 0.05, 0, W + 0.04, 0.1, D + 0.04, w)
	elseif o.of then local r = rnd(o) for i = 1, o.n or 14 do local d = r:NextNumber(0.36, 0.5) p:s(r:NextNumber(-W / 2 + 0.35, W / 2 - 0.35), H - 0.2 + r:NextNumber(-0.05, 0.25), r:NextNumber(-D / 2 + 0.35, D / 2 - 0.35), d, o.of, { col = o.ofcol, shadow = false }) end p:b(0, 0.1, 0, W - 0.2, H - 0.35, D - 0.2, o.of, { col = o.ofcol }) end
	p.hitbox = { W, H, D }
end)
def("barrel", nil, function(p, o) local s = o.s or 1 p:c(0, 0, 0, 0.78 * s, 0.6 * s, "oak") p:c(0, 0.5 * s, 0, 0.92 * s, 1.6 * s, "oak") p:c(0, 2 * s, 0, 0.8 * s, 0.6 * s, "oak") p:c(0, 0.42 * s, 0, 0.9 * s, 0.14 * s, "iron") p:c(0, 2.05 * s, 0, 0.9 * s, 0.14 * s, "iron") p:c(0, 1.2 * s, 0, 0.945 * s, 0.14 * s, "iron") p:c(0, 2.5 * s, 0, 0.7 * s, 0.04, "pine") if o.tap then p:cz(0, 0.6 * s, -0.98 * s, 0.07, 0.4, "brass") p:b(0, 0.55 * s, -1.12 * s, 0.05, 0.4, 0.1, "brass") end p.hitbox = { 1.7 * s, 2.6 * s, 1.7 * s } end)
def("churn", { 1.3, 2.9, 1.3 }, function(p) p:c(0, 0, 0, 0.66, 1.7, "steel") p:c(0, 1.65, 0, 0.54, 0.3, "steel") p:c(0, 1.9, 0, 0.4, 0.5, "steel") p:c(0, 2.35, 0, 0.5, 0.2, "steel") p:c(0, 0.2, 0, 0.69, 0.1, "lead") p:c(0, 1.4, 0, 0.69, 0.1, "lead") for s = -1, 1, 2 do p:bend({ { s * 0.55, 2, 0 }, { s * 0.82, 1.9, 0 }, { s * 0.66, 1.5, 0 } }, 0.05, "lead") end end)
-- things hanging from a beam. y = the beam; o.of = "hams" | "herbs" | "sausages"
def("hanging", false, function(p, o)
	local W, r = o.w or 6, rnd(o)
	p:cx(0, 0, 0, 0.1, W, "iron") for s = -1, 1, 2 do p:rod(s * W / 2 * 0.9, 0, 0, s * W / 2 * 0.9, o.up or 2, 0, 0.04, "iron") end
	for i = 0, (o.n or 5) - 1 do
		local x, L = -W / 2 + 0.6 + i * (W - 1.2) / math.max(1, (o.n or 5) - 1), r:NextNumber(0.4, 0.9)
		p:rod(x, 0, 0, x, -L, 0, 0.03, "tweed", { shadow = false })
		if o.of == "hams" then p:e(x, -L - 0.8, 0, 0.95, 1.5, 0.8, "rose", { col = rgb(150, 74, 62) }) p:c(x, -L - 0.2, 0, 0.12, 0.3, "bone") p:e(x, -L - 1, 0, 0.98, 0.9, 0.84, "lace", { t = 0.35 })
		elseif o.of == "sausages" then for j = 0, 3 do p:e(x + (j % 2 - 0.5) * 0.26, -L - 0.3 - j * 0.42, 0, 0.26, 0.56, 0.26, "rose", { col = rgb(164, 86, 70), r = A(0, 0, rad(j % 2 == 0 and 24 or -24)) }) end
		else for j = 0, 5 do local a = j * 1.05 p:rod(x, -L, 0, x + math.cos(a) * 0.32, -L - 1.1, math.sin(a) * 0.32, 0.07, i % 2 == 0 and "leaf" or "deadleaf", { shadow = false }) end p:c(x, -L - 0.2, 0, 0.12, 0.12, "linen") end
	end
end)

---------------------------------------------------------------- TOILETS
def("toilet", { 1.6, 1.7, 2.3 }, function(p, o)
	p:c(0, 0, -0.1, 0.42, 0.9, "china") p:e(0, 1.1, -0.2, 1.4, 1, 1.7, "china") p:c(0, 1.45, -0.2, 0.7, 0.1, "oak") p:c(0, 1.5, -0.2, 0.42, 0.08, "darkglass") p:b(0, 0, 0.55, 0.7, 1.3, 0.6, "china")
	if o.lid ~= false then p:raw("Part", Enum.PartType.Cylinder, V(0.1, 1.4, 1.4), CFrame.new(0, 2.2, 0.62) * A(0, rad(90), 0) * A(0, 0, rad(-8)), "oak") end
	p:c(0, 1.4, 0.95, 0.09, 3.7, "brass") p:b(0, 5, 0.75, 1.7, 1, 0.7, "china") p:b(0, 6, 0.75, 1.8, 0.12, 0.8, "china") p:rod(0.7, 5.2, 0.45, 0.7, 3.4, 0.45, 0.02, "brass", { shadow = false }) p:e(0.7, 3.25, 0.45, 0.16, 0.34, 0.16, "china")
end)
-- one cubicle: opening looks along -Z. o.w wide, o.d deep, o.open = degrees the door is open, o.last = add the far side too
def("cubicle", nil, function(p, o)
	local W, D, H, look = o.w or 5, o.d or 6, o.h or 7, o.look or "teal"
	p:b(-W / 2, 0.5, 0, 0.18, H, D, look) if o.last then p:b(W / 2, 0.5, 0, 0.18, H, D, look) end
	for s = -1, 1, 2 do p:b(s * (W / 2 - 0.55), 0.5, -D / 2 + 0.1, 1.1, H, 0.18, look) p:c(s * (W / 2 - 0.3), 0, -D / 2 + 0.1, 0.07, 0.6, "steel") end
	p:b(0, H + 0.2, -D / 2 + 0.1, W, 0.3, 0.2, look)
	local dw = W - 2.3
	local hinge = CFrame.new(-dw / 2, 0, -D / 2 + 0.1) * A(0, rad(o.open or 18), 0)
	p:raw("Part", nil, V(dw, H - 0.5, 0.14), hinge * CFrame.new(dw / 2, H / 2 + 0.4, 0), look, { col = K[look][2]:Lerp(rgb(255, 255, 255), 0.12) }) p:raw("Part", Enum.PartType.Ball, V(0.2, 0.2, 0.2), hinge * CFrame.new(dw - 0.3, H / 2, -0.12), "brass") p:raw("Part", nil, V(0.44, 0.2, 0.05), hinge * CFrame.new(dw - 0.4, H / 2 + 0.6, -0.1), "redplastic", { col = o.busy and rgb(172, 38, 36) or rgb(60, 130, 80) })
	local sub = P.pen("x", p.cf * CFrame.new(0, 0, D / 2 - 1.15)) P.defs.toilet.f(sub, o) for _, q in sub.m:GetChildren() do q.Parent = p.m end
	p:cx(-W / 2 + 0.3, 2.1, 0.6, 0.2, 0.4, "sheet") p:b(-W / 2 + 0.16, 2, 0.6, 0.1, 0.5, 0.5, "brass")
	if o.words then local q = p:raw("Part", nil, V(1.8, 1.2, 0.02), CFrame.new(-W / 2 + 0.11, 3.6, -0.6) * A(0, rad(-90), 0), look) P.words(q, Enum.NormalId.Front, o.words, { px = 70, font = P.HAND, col = rgb(226, 214, 190), far = 14 }) end
	p.hitbox = { { 0.2, H, D, -W / 2, 0, 0 }, { 1.1, H, 0.2, -W / 2 + 0.55, 0, -D / 2 + 0.1 }, { 1.1, H, 0.2, W / 2 - 0.55, 0, -D / 2 + 0.1 }, { 1.5, 1.6, 2.2, 0, 0, D / 2 - 1.2 } } if o.last then table.insert(p.hitbox, { 0.2, H, D, W / 2, 0, 0 }) end
end)
def("urinal", { 1.8, 4, 1 }, function(p) p:b(0, 0.8, 0.3, 1.7, 3.6, 0.3, "china") p:b(0, 0.7, -0.15, 1.5, 0.8, 0.9, "china") for s = -1, 1, 2 do p:b(s * 0.8, 0.9, -0.05, 0.14, 3.2, 0.7, "china") end p:cx(0, 4.3, 0.2, 0.3, 1.5, "china") p:c(0, 4.4, 0.35, 0.06, 1.8, "copper") p:c(0, 0, 0.2, 0.08, 0.8, "copper") p:b(0, 1.42, -0.12, 1.2, 0.05, 0.6, "darkglass") end)
-- basin on a pedestal with a mirror above. Backs onto a wall at +Z (z = 0 is the wall side of the basin's middle)
def("basin", { 2.4, 3.2, 1.7 }, function(p, o)
	p:c(0, 0, 0.3, 0.42, 0.3, "china") p:c(0, 0.2, 0.3, 0.3, 2, "china") p:b(0, 2.2, 0.1, 2.3, 0.75, 1.6, "china") p:e(0, 2.35, 0, 2, 0.9, 1.3, "china") p:c(0, 2.88, -0.05, 0.62, 0.1, "darkglass", { col = rgb(150, 164, 164), t = 0 }) p:b(0, 2.9, 0.8, 2.3, 0.5, 0.14, "china")
	for s = -1, 1, 2 do p:bend({ { s * 0.5, 2.95, 0.6 }, { s * 0.5, 3.2, 0.55 }, { s * 0.42, 3.15, 0.3 } }, 0.06, "brass") p:cx(s * 0.5, 3.3, 0.58, 0.05, 0.3, "brass") end p:b(-0.85, 2.95, 0.3, 0.36, 0.12, 0.24, "icing")
	if o.mirror ~= false then local sub = P.pen("x", p.cf * CFrame.new(0, 5.3, 0.86)) P.defs.mirror.f(sub, { w = 2.2, h = 2.8, frame = o.frame or "silver" }) for _, q in sub.m:GetChildren() do q.Parent = p.m end end
end)
def("rollertowel", false, function(p) p:b(0, 0, -0.35, 1.5, 1, 0.7, "enamel") p:b(0, -1.7, -0.4, 1.1, 1.8, 0.06, "sheet") p:b(0, -1.75, -0.4, 1.12, 0.12, 0.08, "bluepaint") p:b(0, 0.5, -0.72, 0.5, 0.16, 0.03, "silver") end)
def("bin", { 1.2, 1.7, 1.2 }, function(p, o) p:c(0, 0, 0, 0.5, 1.6, o.look or "steel") p:c(0, 1.55, 0, 0.56, 0.1, o.look or "steel") p:c(0, 1.6, 0, 0.44, 0.06, "black") if o.full then for i = 0, 4 do p:raw("Part", Enum.PartType.Ball, V(0.35, 0.35, 0.35), CFrame.new(math.cos(i * 1.3) * 0.22, 1.7, math.sin(i * 1.3) * 0.22), "paper") end end end)

---------------------------------------------------------------- LAUNDRY AND CLEANING
def("mangle", { 3, 4.4, 2 }, function(p)
	for s = -1, 1, 2 do p:bar(s * 1.4, 0, -0.9, s * 1.3, 2.4, -0.1, 0.22, "greenmetal") p:bar(s * 1.4, 0, 0.9, s * 1.3, 2.4, 0.1, 0.22, "greenmetal") p:b(s * 1.3, 2.3, 0, 0.3, 2.2, 0.5, "greenmetal") p:s(s * 1.3, 4.6, 0, 0.3, "brass") end
	p:cx(0, 2.7, 0, 0.34, 2.4, "pine") p:cx(0, 3.4, 0, 0.34, 2.4, "pine") p:cx(0, 4.2, 0, 0.09, 2.6, "iron") p:b(0, 1.9, -0.7, 2.3, 0.1, 1.1, "pine")
	p:ring(1.75, 2.9, 0, 0, 0.01, "iron", 3) for i = 0, 11 do local a, b = i / 12 * 6.28, (i + 1) / 12 * 6.28 p:rod(1.7, 2.9 + math.cos(a) * 1.1, math.sin(a) * 1.1, 1.7, 2.9 + math.cos(b) * 1.1, math.sin(b) * 1.1, 0.07, "redpaint") if i % 3 == 0 then p:rod(1.7, 2.9, 0, 1.7, 2.9 + math.cos(a) * 1.1, math.sin(a) * 1.1, 0.05, "redpaint") end end p:cx(1.95, 3.9, 0, 0.08, 0.5, "pine")
	p:b(0, 2.0, 0.35, 2, 1.1, 0.06, "sheet", { r = A(rad(20), 0, 0) })
end)
def("copper", { 2.8, 3.4, 2.8 }, function(p, o) p:c(0, 0, 0, 1.3, 1.7, "brick") p:c(0, 1.65, 0, 1.4, 0.2, "stone") p:c(0, 1.8, 0, 1.1, 1.2, "copper") p:c(0, 2.95, 0, 1.2, 0.14, "copper") p:c(0, 3.02, 0, 1.05, 0.1, "sheet", { t = 0.1 }) p:b(0, 0.3, -1.22, 0.9, 0.8, 0.2, "iron") local g = p:b(0, 0.45, -1.34, 0.6, 0.4, 0.05, "ember", { n = "Bulb" }) p:light(g, rgb(255, 120, 50), 0.5, 8) p:rod(0.3, 3, 0.2, 0.9, 4.6, 0.6, 0.08, "pine") end)
def("twintub", { 3.4, 3.2, 2.2 }, function(p, o) p:b(0, 0.2, 0, 3.3, 2.8, 2.1, "enamel") p:b(0, 2.95, 0, 3.36, 0.14, 2.16, "duckegg") p:b(0, 0, 0.1, 3, 0.25, 1.8, "blackpaint") p:b(0, 3.05, 0.95, 3.3, 0.55, 0.24, "duckegg") for i = -1, 1 do p:cz(i * 0.9, 3.35, 0.8, 0.16, 0.1, "silver") end p:cz(-0.6, 1.7, -1.08, 0.9, 0.12, "silver") p:cz(-0.6, 1.7, -1.13, 0.74, 0.1, "darkglass") p:b(1.05, 2.3, -1.08, 0.8, 0.3, 0.06, "silver") end)
def("ironing", { 5, 3, 1.4 }, function(p, o) p:b(0, 2.9, 0, 4.2, 0.18, 1.3, "sheet") p:c(2.1, 2.9, 0, 0.65, 0.18, "sheet") p:b(0, 2.82, 0, 4.2, 0.1, 1.1, "steel") for s = -1, 1, 2 do p:bar(-1.4 * s, 0, 0.5 * s, 1.3 * s, 2.85, 0.3 * s, 0.12, "steel") end p:cz(-1.4, 0.08, 0, 0.06, 1.3, "steel") p:cz(1.4, 0.08, 0, 0.06, 1.3, "steel") p:w(-0.9, 3.08, 0, 0.6, 0.35, 1, "iron", 90) p:cx(-0.95, 3.6, 0, 0.08, 0.6, "bakelite") p:b(0.9, 3.08, 0, 1.4, 0.08, 1.1, o.cloth or "duckegg") end)
-- a washing line. o.w long, y = the line; o.n sheets
def("washing", false, function(p, o)
	local W, n, r = o.w or 16, o.n or 4, rnd(o)
	p:cx(0, 0, 0, 0.035, W, "linen", { shadow = false })
	for i = 0, n - 1 do
		local w, h = (W / n) * r:NextNumber(0.6, 0.84), r:NextNumber(o.low or 4, o.high or 5.4)
		local x, c = -W / 2 + (i + 0.5) * W / n, ({ "sheet", "sheet", "lace", "duckegg", "rose" })[r:NextInteger(1, 5)]
		local k = math.max(3, math.floor(w / 1.1)) for j = 0, k - 1 do p:b(x - w / 2 + (j + 0.5) * w / k, -h, (j % 2) * 0.14 - 0.07, w / k + 0.14, h, 0.09, c, { r = A(0, rad(j % 2 == 0 and 8 or -8), 0) }) end
		for s = -1, 1, 2 do p:b(x + s * w * 0.4, -0.16, 0, 0.1, 0.4, 0.22, "pine", { shadow = false }) end
	end
end)
def("clotheshorse", { 3, 3.6, 1.6 }, function(p, o) for q = -1, 1, 2 do for s = -1, 1, 2 do p:bar(s * 1.5, 0, q * 0.8, s * 1.5, 3.7, q * 0.1, 0.1, "pine") end for i = 1, 3 do p:cx(0, i * 1.15, q * (0.85 - i * 0.21), 0.05, 3, "pine") end end p:b(-0.5, 1.7, -0.44, 1.3, 1.7, 0.06, "sheet") p:b(0.8, 2.2, 0.44, 0.9, 1.3, 0.06, "rose") p:b(0.7, 0.9, -0.66, 0.4, 1.3, 0.1, "wool") end)
def("basket", { 2.2, 1.5, 1.7 }, function(p, o) for i = 0, 4 do p:b(0, i * 0.28, 0, 2 + i * 0.05, 0.24, 1.4 + i * 0.05, "tweed", { col = i % 2 == 0 and rgb(176, 136, 86) or rgb(156, 116, 72) }) end p:b(0, 1.36, 0, 2.3, 0.12, 1.7, "tan") for s = -1, 1, 2 do p:bend({ { s * 1.1, 1.3, -0.3 }, { s * 1.35, 1.5, 0 }, { s * 1.1, 1.3, 0.3 } }, 0.06, "tan") end if o.full ~= false then local r = rnd(o) for i = 1, 6 do p:e(r:NextNumber(-0.7, 0.7), 1.5 + r:NextNumber(0, 0.2), r:NextNumber(-0.4, 0.4), r:NextNumber(0.7, 1.2), 0.5, r:NextNumber(0.6, 0.9), ({ "sheet", "rose", "duckegg", "lace", "mustard" })[r:NextInteger(1, 5)]) end end end)
def("mopbucket", { 1.4, 1.4, 1.4 }, function(p, o) p:c(0, 0, 0, 0.55, 1.1, "steel") p:c(0, 1.05, 0, 0.6, 0.1, "steel") p:c(0, 0.9, 0, 0.5, 0.06, "darkglass") p:rod(0.2, 0.5, 0, 0.9, 5, 0.9, 0.07, "pine") for i = 0, 6 do p:rod(0.2, 0.9, 0, 0.2 + math.cos(i) * 0.4, 0.4, math.sin(i) * 0.4, 0.06, "wool", { shadow = false }) end p:bend({ { -0.55, 1.1, 0 }, { -0.3, 1.6, -0.3 }, { 0.3, 1.6, -0.3 }, { 0.55, 1.1, 0 } }, 0.03, "iron") end)
def("broom", false, function(p, o) p:raw("Part", Enum.PartType.Cylinder, V(5, 0.14, 0.14), CFrame.new(0, 3, 0.35) * A(rad(-8), 0, 0) * A(0, 0, rad(90)), "pine") p:raw("Part", nil, V(1.5, 0.3, 0.35), CFrame.new(0, 0.62, 0.02), "oak") for i = -4, 4 do p:b(i * 0.16, 0, -0.03, 0.14, 0.52, 0.26, "tweed", { shadow = false }) end end)
def("ladder", false, function(p, o) local H = o.h or 8 for s = -1, 1, 2 do p:raw("Part", nil, V(0.16, H, 0.3), CFrame.new(s * 0.75, H / 2 * 0.98, 0) * A(rad(o.lean or -12), 0, 0), "pine") end for i = 1, math.floor(H) - 1 do local y = i * 0.98 p:raw("Part", nil, V(1.5, 0.12, 0.24), CFrame.new(0, H / 2 * 0.98, 0) * A(rad(o.lean or -12), 0, 0) * CFrame.new(0, y - H / 2, 0), "pine") end end)
def("stepladder", { 1.8, 5, 3 }, function(p, o) for q = -1, 1, 2 do for s = -1, 1, 2 do p:bar(s * 0.85, 0, q * 1.4, s * 0.6, 5, q * 0.12, 0.16, o.wood or "yellowpaint") end end for i = 1, 4 do p:b(0, i * 1.02, -1.4 + i * 0.26, 1.7 - i * 0.08, 0.12, 0.5, o.wood or "yellowpaint") p:b(0, i * 1.02, 1.4 - i * 0.26, 1.7 - i * 0.08, 0.1, 0.12, o.wood or "yellowpaint") end p:b(0, 5, 0, 1.4, 0.14, 0.9, o.wood or "yellowpaint") end)
def("paint", { 1, 1, 1 }, function(p, o) p:c(0, 0, 0, 0.42, 0.9, "steel") p:c(0, 0.88, 0, 0.45, 0.07, "steel") p:c(0, 0.9, 0, 0.36, 0.07, o.look or "redpaint") p:b(0.38, 0.1, -0.1, 0.05, 0.75, 0.2, o.look or "redpaint") end)

---------------------------------------------------------------- OFFICE
def("typewriter", false, function(p, o) p:b(0, 0, 0, 1.5, 0.3, 1.3, "bakelite") p:b(0, 0.28, 0.35, 1.5, 0.4, 0.6, "bakelite") p:cx(0, 0.82, 0.4, 0.16, 1.9, "rubber") for s = -1, 1, 2 do p:cx(s * 1, 0.82, 0.4, 0.2, 0.1, "steel") end for j = 0, 2 do for i = -3, 3 do p:c(i * 0.19 + j * 0.05, 0.3 + j * 0.06, -0.5 + j * 0.2, 0.07, 0.08, "bone", { shadow = false }) end end local q = p:raw("Part", nil, V(1, 1.2, 0.03), CFrame.new(0, 1.4, 0.5) * A(rad(-10), 0, 0), "paper") P.words(q, nil, o.text or "Dear Parents,\n\nYour child is having\na lovely time.\nThey want to stay.", { px = 70, far = 20 }) end)
def("papers", false, function(p, o) local r = rnd(o) for i = 0, (o.n or 6) - 1 do p:b(r:NextNumber(-0.3, 0.3), i * 0.035, r:NextNumber(-0.2, 0.2), 0.9, 0.04, 1.2, "paper", { r = A(0, rad(r:NextNumber(-25, 25)), 0), shadow = false, col = rgb(226, 214, 184):Lerp(rgb(196, 176, 140), r:NextNumber()) }) end end)
def("globe", { 1.8, 3.4, 1.8 }, function(p, o) for i = 0, 2 do local a = i * 2.09 p:bar(math.cos(a) * 0.8, 0, math.sin(a) * 0.8, math.cos(a) * 0.3, 1.8, math.sin(a) * 0.3, 0.14, "dark") end p:ring(0, 2.4, 0, 1.05, 0.06, "dark", 14) p:s(0, 2.45, 0, 1.8, "duckegg", { col = rgb(92, 130, 140) }) local r = rnd(o) for i = 1, 9 do local d = r:NextUnitVector() p:e(d.X * 0.62, 2.45 + d.Y * 0.62, d.Z * 0.62, r:NextNumber(0.5, 0.95), r:NextNumber(0.5, 0.95), r:NextNumber(0.5, 0.95), "mustard", { shadow = false }) end p:c(0, 3.3, 0, 0.06, 0.24, "brass") p:rod(0, 1.4, 0, 0, 3.5, 0, 0.04, "brass") end)
end
