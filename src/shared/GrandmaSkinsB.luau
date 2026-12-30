-- SKINS, part 2: Rare and Epic
return function(K)
local S = {}
local add, pair, twin, paint, move, rod, rope, cf, rgb, V, A, M = K.add, K.pair, K.twin, K.paint, K.move, K.rod, K.rope, K.cf, K.rgb, K.V, K.A, K.M
local rad, sin, cos, pi = K.rad, K.sin, K.cos, K.pi
local WHITE, BLACK, CREAM, BRASS, RED, WOOD, STEEL = rgb(250, 248, 242), rgb(28, 24, 30), rgb(240, 228, 198), rgb(206, 168, 88), rgb(196, 40, 48), rgb(120, 78, 48), rgb(190, 194, 204)
-- a ring of teeth round the face hole of a hood
local function teeth(n, size, from, to, colour, r)
	for i = 0, n - 1 do
		local a = rad(from + (to - from) * i / (n - 1))
		add("H", "cone", V(size, size * 1.35, size * 0.7), CFrame.new(cos(a) * (r or 0.55), -0.1 + sin(a) * (r or 0.55), -0.56) * A(0, 0, a + pi / 2) * CFrame.new(0, size * 0.3, 0), colour or WHITE)
	end
end

---------------------------------------------------------------- RARE
function S.skin_dino()
	local g, o = rgb(84, 160, 88), rgb(246, 150, 60)
	K.onesie(g, rgb(230, 236, 178)) teeth(9, 0.17, 20, 160)
	for _, x in { -0.42, 0.42 } do add("H", "ball", V(0.3, 0.3, 0.3), cf(x, 0.58, -0.36), WHITE) add("H", "egg", V(0.08, 0.2, 0.06), cf(x, 0.58, -0.5), BLACK) add("H", "egg", V(0.36, 0.1, 0.3), cf(x, 0.71, -0.36, 0, 0, x * -40), g:Lerp(BLACK, 0.2), M.Fabric) end
	twin("H", "egg", V(0.1, 0.08, 0.08), cf(0.12, 0.6, -0.62), g:Lerp(BLACK, 0.4))
	for i, p in { { "H", 0.82, 0.2, 0.36, -10 }, { "H", 0.62, 0.6, 0.4, -50 }, { "H", 0.2, 0.84, 0.36, -82 }, { "U", 0.3, 0.44, 0.36, -90 }, { "U", -0.06, 0.46, 0.4, -90 }, { "U", -0.4, 0.46, 0.34, -90 } } do add(p[1], "cone", V(0.09, p[4], p[4]), cf(0, p[2], p[3], -p[5], 0, 0), o, M.Fabric) end
	K.tail({ 0.62, 0.52, 0.42, 0.32, 0.22 }, g, M.Fabric, 16) move(cf(0, -0.06, 0.3), function(t, x) return A(rad(sin(t * 2) * 3), rad(sin(t * (2 + x.speed * 0.4)) * 16), 0) end, function() for i, s in { 0.3, 0.26, 0.2 } do add("P", "cone", V(0.08, s, s), cf(0, 0.36 - i * 0.05, 0.1 + i * 0.24), o, M.Fabric) end end)
	for _, x in { -0.14, 0, 0.14 } do pair("F", "cone", V(0.11, 0.18, 0.11), cf(x, -0.1, -0.4, -90, 0, 0), WHITE) end
	return { hair = false, face = "grin" }
end
function S.skin_shark()
	local g = rgb(92, 118, 150)
	K.onesie(g, rgb(236, 240, 244)) add("H", "ring", V(1.14, 0.2, 1.12), cf(0, -0.1, -0.52, 90, 0, 0), rgb(196, 60, 76)) teeth(13, 0.15, -30, 210, WHITE, 0.53) teeth(9, 0.13, 215, 325, WHITE, 0.52)
	add("H", "cone", V(1.0, 0.86, 0.9), cf(0, 0.6, -0.36, -52, 0, 0), g, M.Fabric) twin("H", "ball", V(0.17, 0.17, 0.17), cf(0.56, 0.42, -0.38), BLACK) twin("H", "ball", V(0.05, 0.05, 0.05), cf(0.62, 0.48, -0.43), WHITE, M.Neon)
	for i = 0, 2 do twin("H", "box", V(0.03, 0.36, 0.05), cf(0.78, -0.1, 0.06 + i * 0.13, 0, 0, 6), g:Lerp(BLACK, 0.4)) end
	add("U", "leaf", V(0.14, 1.1, 0.62), cf(0, 0.3, 0.56, 38, 0, 0) * A(0, pi / 2, 0) * CFrame.new(0, 0, 0), g, M.Fabric, { Size = V(0.62, 1.1, 0.14) })
	K.tail({ 0.5, 0.4, 0.3 }, g, M.Fabric, 22) move(cf(0, -0.06, 0.3), function(t, x) return A(0, rad(sin(t * (2 + x.speed * 0.4)) * 22), 0) end, function() for _, s in { 1, -1 } do add("P", "leaf", V(0.34, 0.8, 0.1), cf(0, s * 0.24 - 0.05, 0.62, s * 40, 0, 0) * A(0, pi / 2, 0), g, M.Fabric) end end)
	pair("LA", "leaf", V(0.5, 0.9, 0.12), cf(0.12, -0.12, 0, 0, 0, 14), g, M.Fabric)
	return { hair = false, face = "wow" }
end
function S.skin_scarecrow()
	local sack, straw, shirt = rgb(208, 172, 116), rgb(240, 204, 90), rgb(170, 52, 46)
	paint("head", sack) paint("top", shirt) paint("bottoms", rgb(82, 92, 116)) paint("feet", rgb(74, 50, 36), M.Leather) paint("hands", sack)
	for i = -1, 1 do add("U", "band", V(1.012, 0.07, 0.692), cf(0, i * 0.26, 0), rgb(60, 30, 34), M.Fabric) add("U", "box", V(0.07, 0.8, 0.688), cf(i * 0.27, 0, 0), rgb(60, 30, 34), M.Fabric) end
	pair("UA", "disc", V(0.352, 0.07, 0.372), cf(0, 0.06, 0), rgb(60, 30, 34), M.Fabric) pair("LA", "disc", V(0.332, 0.07, 0.352), cf(0, 0.04, 0), rgb(60, 30, 34), M.Fabric)
	local r = Random.new(9)
	for i = 1, 10 do local a = i / 10 * 2 * pi pair("LA", "cone", V(0.07, 0.3, 0.07), cf(cos(a) * 0.12, -0.3, sin(a) * 0.12, r:NextNumber(150, 210), 0, r:NextNumber(-30, 30)), straw, M.Grass) pair("LL", "cone", V(0.08, 0.3, 0.08), cf(cos(a) * 0.17, -0.26, sin(a) * 0.17, r:NextNumber(150, 200), 0, r:NextNumber(-24, 24)), straw, M.Grass) add("U", "cone", V(0.09, 0.4, 0.09), cf(cos(a) * 0.4, 0.46, sin(a) * 0.32, 0, 0, 0) * A(0, -a, 0) * A(0, 0, rad(r:NextNumber(-100, -60))), straw, M.Grass) end
	add("P", "ring", V(1.06, 0.12, 0.76), cf(0, 0.12, 0), rgb(190, 150, 90), M.Fabric) rod("P", V(0.1, 0.12, -0.38), V(0.16, -0.2, -0.42), 0.07, rgb(190, 150, 90), M.Fabric)
	pair("UL", "soft", V(0.24, 0.24, 0.05), cf(0.02, -0.06, -0.23, 0, 0, 12), rgb(226, 170, 80), M.Fabric) add("U", "soft", V(0.26, 0.26, 0.05), cf(-0.24, -0.2, -0.34, 0, 0, -10), rgb(90, 130, 90), M.Fabric)
	add("H", "cone", V(0.2, 0.34, 0.2), K.on(0, -0.1, 0.1) * A(-pi / 2, 0, 0), rgb(240, 130, 50)) for i = 1, 14 do local a = rad(-20 + i * 26) if sin(a) > -0.75 then add("H", "cone", V(0.1, 0.44, 0.1), CFrame.new(cos(a) * 0.55, 0.22, sin(a) * 0.55 + 0.05) * A(0, -a, 0) * A(0, 0, rad(-120)), straw, M.Grass) end end
	local hat = rgb(176, 132, 74) add("H", "egg", V(2.1, 0.14, 2.0), cf(0, 0.38, 0.02, -5, 0, 4), hat, M.Fabric) add("H", "frustum", V(1.16, 0.6, 1.16), cf(0.02, 0.66, 0.04, -5, 0, 4), hat, M.Fabric) add("H", "disc", V(1.13, 0.13, 1.13), cf(0.01, 0.48, 0.04, -5, 0, 4), rgb(110, 40, 40), M.Fabric) add("H", "soft", V(0.26, 0.24, 0.05), cf(0.2, 0.68, -0.47, -16, -20, 10), rgb(90, 130, 90), M.Fabric)
	-- and a crow who isn't scared at all
	add("U", "egg", V(0.26, 0.28, 0.44), cf(0.56, 0.66, 0.02, 20, 0, 0), BLACK, M.Fabric) move(cf(0.56, 0.86, -0.14), function(t) local s = math.floor(t / 1.4) return A(rad(math.noise(s * 2.3, 1) * 40), rad(math.noise(s * 3.7, 5) * 130), 0) end, function() add("U", "ball", V(0.22, 0.22, 0.22), cf(0, 0, 0), BLACK, M.Fabric) add("U", "cone", V(0.08, 0.2, 0.08), cf(0, -0.01, -0.17, -90, 0, 0), rgb(240, 180, 60)) twin("U", "ball", V(0.05, 0.05, 0.05), cf(0.08, 0.04, -0.07), WHITE, M.Neon) end)
	return { hair = false, ears = false, face = "buttons", faceWith = { colour = rgb(40, 34, 40) } }
end
function S.skin_skeleton()
	local bone, dark = rgb(224, 255, 244), rgb(20, 20, 28)
	paint("body", dark) paint("feet", dark) paint("hands", dark) paint("head", rgb(236, 240, 232), M.SmoothPlastic)
	local N = M.Neon
	add("U", "pill", V(0.13, 0.9, 0.08), cf(0, 0, -0.33), bone, N) for i = 0, 3 do for _, s in { -1, 1 } do add("U", "pill", V(0.09, 0.4 - i * 0.045, 0.07), cf(s * (0.22 - i * 0.02), 0.3 - i * 0.17, -0.335, 0, 0, s * 74), bone, N) end end
	add("U", "pill", V(0.12, 0.8, 0.08), cf(0, 0, 0.33), bone, N) for i = 0, 2 do add("U", "pill", V(0.08, 0.7 - i * 0.1, 0.07), cf(0, 0.26 - i * 0.18, 0.335, 0, 0, 90), bone, N) end twin("P", "egg", V(0.3, 0.28, 0.08), cf(0.17, 0, -0.32, 0, 0, 20), bone, N)
	pair("UA", "bone", V(0.16, 0.5, 0.1), cf(0, 0, -0.16), bone, N) pair("LA", "bone", V(0.15, 0.46, 0.1), cf(0, 0, -0.15), bone, N) pair("UL", "bone", V(0.2, 0.56, 0.1), cf(0, 0, -0.21), bone, N) pair("LL", "bone", V(0.18, 0.46, 0.1), cf(0, 0.02, -0.19), bone, N)
	for i = -1, 1 do pair("H", "pill", V(0.05, 0.2, 0.05), cf(i * 0.08, -0.05, -0.14, 0, 0, i * -10), bone, N) pair("F", "pill", V(0.07, 0.07, 0.3), cf(i * 0.11, 0.05, -0.32, 30, 0, 0), bone, N) end
	for _, x in { -0.24, 0.24 } do add("H", "egg", V(0.34, 0.38, 0.1), K.on(x, 0.02, 0), rgb(12, 10, 16)) add("H", "ball", V(0.09, 0.09, 0.09), K.on(x, 0.02, 0.05), rgb(120, 255, 210), N) end add("H", "drop", V(0.13, 0.17, 0.05), K.on(0, -0.14, 0.01), rgb(12, 10, 16))
	add("H", "soft", V(0.5, 0.17, 0.1), K.on(0, -0.31, -0.01), rgb(12, 10, 16)) for i = -3, 3 do add("H", "soft", V(0.06, 0.14, 0.06), K.on(i * 0.066, -0.31, 0.04), rgb(236, 240, 232)) end K.light(add("U", "ball", V(0.05, 0.05, 0.05), cf(0, 0, -0.5), bone, N, { Transparency = 1 }), rgb(140, 255, 220), 6, 0.6)
	return { hair = false, ears = false, face = false }
end
function S.skin_astronaut()
	local w, g, o = rgb(238, 240, 246), rgb(120, 126, 140), rgb(246, 130, 44)
	paint("body", w) paint("feet", g, M.SmoothPlastic) K.gloves(g, M.SmoothPlastic) add("U", "cushion", V(1.12, 1.06, 0.8), cf(0, 0, 0), w, M.Fabric)
	pair("UA", "pill", V(0.4, 0.62, 0.42), cf(0, 0, 0), w, M.Fabric) pair("UL", "pill", V(0.5, 0.74, 0.52), cf(0, 0, 0), w, M.Fabric) pair("UA", "disc", V(0.42, 0.08, 0.44), cf(0, -0.1, 0), o) pair("UL", "disc", V(0.52, 0.08, 0.54), cf(0, -0.14, 0), o) pair("LA", "disc", V(0.38, 0.12, 0.4), cf(0, -0.18, 0), g, M.Metal) pair("LL", "disc", V(0.46, 0.16, 0.48), cf(0, -0.14, 0), g, M.Metal)
	add("U", "disc", V(1.1, 0.18, 1.0), cf(0, 0.5, 0), STEEL, M.Metal) add("H", "ball", V(1.72, 1.72, 1.72), cf(0, 0.02, 0), rgb(190, 226, 255), M.Glass, { Transparency = 0.72, Reflectance = 0.1, CastShadow = false }) add("H", "hood", V(1.8, 1.48, 1.62), cf(0, 0.18, 0.1), w, nil) add("H", "ring", V(1.34, 0.14, 1.3), cf(0, -0.08, -0.62, 90, 0, 0), g, M.Metal) twin("H", "disc", V(0.4, 0.16, 0.4), cf(0.9, 0, 0.1, 0, 0, 90), o)
	add("U", "soft", V(0.6, 0.4, 0.16), cf(0, -0.04, -0.42), g) for i, c in { rgb(255, 70, 70), rgb(90, 255, 130), rgb(90, 180, 255), rgb(255, 220, 80) } do local b = add("U", "ball", V(0.09, 0.09, 0.09), cf(-0.24 + i * 0.1, 0.04, -0.5), c, M.Neon) K.every(function(t) b.Transparency = (math.floor(t * 2.3 + i * 1.7) % 3 == 0) and 0.7 or 0 end) end add("U", "box", V(0.4, 0.05, 0.02), cf(0, -0.12, -0.505), BLACK)
	add("U", "soft", V(0.9, 1.06, 0.44), cf(0, 0.04, 0.54), rgb(214, 218, 228)) add("U", "soft", V(0.62, 0.3, 0.1), cf(0, 0.28, 0.76), o) twin("U", "pill", V(0.2, 0.7, 0.2), cf(0.3, -0.14, 0.76), STEEL, M.Metal) for _, x in { -1, 1 } do rope("U", { V(x * 0.3, 0.44, 0.6), V(x * 0.5, 0.5, 0.3), V(x * 0.5, 0.3, -0.24), V(x * 0.26, 0.06, -0.44) }, 0.1, g) end add("LUA", "soft", V(0.05, 0.2, 0.26), cf(-0.2, 0.1, 0), rgb(40, 70, 170))
	return {}
end
function S.skin_knight()
	paint("top", rgb(120, 126, 140), M.DiamondPlate) paint("bottoms", rgb(120, 126, 140), M.DiamondPlate) paint("feet", STEEL, M.Metal) paint("hands", rgb(200, 60, 60))
	add("U", "soft", V(0.86, 0.84, 0.12), cf(0, 0.02, -0.38), STEEL, M.Metal) add("U", "soft", V(0.68, 0.66, 0.06), cf(0, 0.02, -0.43), rgb(214, 218, 226), M.Metal) add("U", "heart", V(0.32, 0.3, 0.06), cf(0, 0.04, -0.47), RED)
	for _, x in { -1, 1 } do rope("U", { V(x * 0.34, 0.38, -0.38), V(x * 0.36, 0.52, 0), V(x * 0.34, 0.36, 0.36) }, 0.08, WOOD, M.Leather) end pair("UA", "dome", V(0.56, 0.32, 0.56), cf(0.04, 0.26, 0, 0, 0, -24), STEEL, M.Metal)
	pair("LL", "egg", V(0.36, 0.34, 0.16), cf(0, 0.22, -0.16), STEEL, M.Metal) pair("H", "disc", V(0.36, 0.22, 0.38), cf(0, 0.12, 0), rgb(240, 220, 190), M.Fabric) K.belt(WOOD, BRASS)
	-- a colander for a helmet, a saucepan lid for a shield, and a wooden spoon
	K.hat(STEEL, M.Metal, 0.16, 0.72, 1.46, { Reflectance = 0.1 }) add("H", "disc", V(1.66, 0.08, 1.64), cf(0, 0.2, 0.02), STEEL, M.Metal) for i = 1, 26 do local y = 0.3 + (i % 4) * 0.13 local a = i * 2.4 local q = 0.735 * math.sqrt(math.max(0, 1 - ((y - 0.16) / 0.72) ^ 2)) add("H", "ball", V(0.09, 0.09, 0.09), cf(cos(a) * q, y, sin(a) * q + 0.02), rgb(50, 52, 60)) end twin("H", "ring", V(0.34, 0.06, 0.4), cf(0.92, 0.22, 0.02), STEEL, M.Metal)
	add("LLA", "disc", V(1.1, 0.07, 1.1), cf(-0.22, 0, 0, 0, 0, 90), STEEL, M.Metal, { Reflectance = 0.12 }) add("LLA", "disc", V(0.8, 0.09, 0.8), cf(-0.24, 0, 0, 0, 0, 90), rgb(150, 40, 44)) add("LLA", "ball", V(0.24, 0.24, 0.24), cf(-0.32, 0, 0), BLACK)
	rod("U", V(-0.5, -0.66, 0.46), V(0.4, 0.74, 0.46), 0.11, rgb(190, 140, 86), M.Wood) add("U", "egg", V(0.36, 0.56, 0.14), cf(0.52, 0.93, 0.46, 0, 0, -33), rgb(190, 140, 86), M.Wood) K.cape(rgb(236, 236, 240), rgb(200, 210, 230), 1.3)
	return { hair = 10, face = "cross" }
end
function S.skin_ninja()
	local b, r = rgb(34, 34, 44), rgb(190, 30, 44)
	paint("body", b) paint("feet", b) paint("hands", b)
	add("H", "egg", V(1.38, 1.32, 1.34), cf(0, 0, 0.02), b, M.Fabric) add("H", "egg", V(0.98, 0.36, 0.3), cf(0, 0.02, -0.55), K.tone()) for _, x in { -0.235, 0.235 } do add("H", "egg", V(0.15, 0.21, 0.06), cf(x, 0.0, -0.685, 0, -x * 40, 0), BLACK) add("H", "ball", V(0.05, 0.05, 0.05), cf(x + 0.03, 0.05, -0.72), WHITE, M.Neon) add("H", "egg", V(0.24, 0.07, 0.08), cf(x, 0.14, -0.68, 0, -x * 40, x < 0 and -20 or 20), K.hairColour():Lerp(BLACK, 0.4)) end
	add("H", "disc", V(1.4, 0.17, 1.36), cf(0, 0.28, 0.02), r, M.Fabric) add("H", "soft", V(0.44, 0.2, 0.07), cf(0, 0.28, -0.67), STEEL, M.Metal) add("H", "star", V(0.14, 0.14, 0.03), cf(0, 0.28, -0.715), BLACK) add("H", "ball", V(0.22, 0.22, 0.22), cf(0, 0.28, 0.7), r, M.Fabric)
	for i = 1, 2 do for j = 1, 4 do move(cf(i * 0.14 - 0.21, 0.28, 0.74), function(t, x) local lift = math.clamp(x.speed / 14, 0, 1) return A(rad(-(10 + lift * 62)), 0, rad(sin(t * 6 - j * 0.6 + i) * (4 + lift * 8))) * CFrame.new(0, -j * 0.22, sin(t * 7 - j) * 0.03 * j) end, function() add("H", "box", V(0.13, 0.24, 0.035), cf(0, 0, 0), r, M.Fabric) end) end end
	K.belt(r, nil, M.Fabric) for _, x in { -0.06, 0.08 } do rod("P", V(x, 0.1, -0.38), V(x * 2.4, -0.26, -0.44), 0.08, r, M.Fabric) end for i = 0, 2 do pair("LA", "disc", V(0.35, 0.06, 0.37), cf(0, -0.16 + i * 0.13, 0), rgb(70, 70, 84), M.Fabric) pair("LL", "disc", V(0.43, 0.06, 0.45), cf(0, -0.12 + i * 0.13, 0), rgb(70, 70, 84), M.Fabric) end
	rod("U", V(0.3, 0.46, -0.28), V(-0.46, -0.44, -0.33), 0.1, rgb(70, 70, 84), M.Leather)
	for _, s in { -1, 1 } do rod("U", V(-s * 0.42, -0.6, 0.44), V(s * 0.5, 0.86, 0.44), 0.08, rgb(220, 196, 140), M.Metal) add("U", "ball", V(0.2, 0.2, 0.2), cf(s * 0.52, 0.9, 0.44), r) end
	return { hair = false, ears = false, face = false }
end
function S.skin_vampire()
	local b, r = rgb(34, 28, 36), rgb(170, 22, 38)
	paint("vest", rgb(120, 22, 34)) paint("sleeves", b) paint("bottoms", b) paint("feet", BLACK, M.SmoothPlastic, { Reflectance = 0.08 }) paint("head", rgb(226, 222, 232), M.SmoothPlastic) paint("hands", rgb(226, 222, 232), M.SmoothPlastic)
	add("U", "wedge", V(0.05, 0.46, 0.22), cf(0.11, 0.24, -0.335, 0, 90, 180), WHITE) add("U", "wedge", V(0.05, 0.46, 0.22), cf(-0.11, 0.24, -0.335, 0, -90, 180), WHITE) K.buttons(3, BRASS, 0, 0.17) K.cuffs(WHITE)
	twin("U", "batwing", V(0.26, 0.2, 0.06), cf(0.13, 0.36, -0.38), BLACK) add("U", "gem", V(0.18, 0.26, 0.1), cf(0, 0.1, -0.4), r, M.Neon) rope("U", { V(-0.24, 0.44, -0.3), V(0, 0.22, -0.39), V(0.24, 0.44, -0.3) }, 0.04, BRASS, M.Metal)
	K.cape(b, r, 1.9) for _, x in { -1, 1 } do add("U", "leaf", V(0.8, 1.3, 0.1), cf(x * 0.5, 0.66, 0.26, 10, x * -46, x * -16), b, M.Fabric) add("U", "leaf", V(0.7, 1.16, 0.08), cf(x * 0.48, 0.65, 0.2, 10, x * -46, x * -16), r, M.Fabric) end
	K.hood(0.69, BLACK, nil, nil, 0.03, 0.03) add("H", "cone", V(0.42, 0.3, 0.14), K.on(0, 0.34, 0.04) * A(0, 0, pi), BLACK) add("H", "egg", V(1.22, 0.62, 1.2), cf(0, 0.42, 0.04), BLACK, nil, { Reflectance = 0.1 })
	twin("H", "cone", V(0.18, 0.34, 0.14), cf(0.68, 0.14, 0.04, 0, 0, -20), rgb(226, 222, 232)) for _, x in { -0.235, 0.235 } do add("H", "egg", V(0.17, 0.22, 0.09), K.on(x, 0, 0.005), rgb(30, 10, 16)) add("H", "egg", V(0.09, 0.13, 0.05), K.on(x, 0, 0.04), rgb(255, 50, 60), M.Neon) add("H", "egg", V(0.24, 0.06, 0.06), K.on(x, 0.19, 0.01) * A(0, 0, rad(x < 0 and 24 or -24)), BLACK) end
	add("H", "smile", V(0.34, 0.1, 0.05), K.on(0, -0.26, 0.01), rgb(120, 20, 34)) for _, x in { -0.09, 0.09 } do add("H", "cone", V(0.06, 0.12, 0.05), K.on(x, -0.32, 0.03) * A(0, 0, pi), WHITE) end
	return { hair = false, ears = false, face = false }
end
function S.skin_mummy()
	local w, d = rgb(232, 224, 202), rgb(196, 184, 156)
	paint("all", d, M.Fabric)
	local r = Random.new(4)
	for i = 0, 4 do add("U", "band", V(1.03, 0.17, 0.71), cf(0, 0.4 - i * 0.2, 0, r:NextNumber(-6, 6), 0, r:NextNumber(-7, 7)), w, M.Fabric) add("H", "tube", V(1.33 - math.abs(i - 2) * 0.1, 0.19, 1.29 - math.abs(i - 2) * 0.1), cf(0, 0.4 - i * 0.2, 0, r:NextNumber(-10, 10), 0, r:NextNumber(-12, 12)), w, M.Fabric) end add("H", "dome", V(1.12, 0.3, 1.1), cf(0, 0.5, 0, 0, 0, 5), w, M.Fabric)
	for i = 0, 2 do add("P", "band", V(0.99, 0.15, 0.69), cf(0, 0.17 - i * 0.17, 0, 0, 0, r:NextNumber(-6, 6)), w, M.Fabric) for _, s in { "L", "R" } do add(s .. "UA", "disc", V(0.36, 0.14, 0.38), cf(0, 0.17 - i * 0.17, 0, r:NextNumber(-12, 12), 0, r:NextNumber(-12, 12)), w, M.Fabric) add(s .. "LA", "disc", V(0.34, 0.14, 0.36), cf(0, 0.17 - i * 0.17, 0, r:NextNumber(-12, 12), 0, r:NextNumber(-12, 12)), w, M.Fabric) add(s .. "UL", "disc", V(0.47, 0.17, 0.49), cf(0, 0.21 - i * 0.21, 0, r:NextNumber(-10, 10), 0, r:NextNumber(-10, 10)), w, M.Fabric) add(s .. "LL", "disc", V(0.42, 0.15, 0.44), cf(0, 0.18 - i * 0.17, 0, r:NextNumber(-10, 10), 0, r:NextNumber(-10, 10)), w, M.Fabric) end end
	add("H", "egg", V(0.9, 0.26, 0.2), cf(0, 0.04, -0.56, 0, 0, -6), rgb(30, 24, 26)) local e = add("H", "egg", V(0.17, 0.2, 0.08), cf(-0.24, 0.06, -0.655), rgb(150, 255, 90), M.Neon) K.light(e, rgb(150, 255, 90), 6, 0.9) add("H", "egg", V(0.17, 0.05, 0.08), cf(0.24, 0.02, -0.655), rgb(150, 255, 90), M.Neon)
	for i, p in { { "RLA", 0.1, -0.1, 0.1 }, { "LLA", -0.1, 0, 0.12 }, { "H", 0.4, -0.3, 0.42 }, { "U", -0.2, -0.3, 0.36 } } do for j = 1, 4 do move(cf(p[2], p[3], p[4]), function(t, x) local lift = math.clamp(x.speed / 14, 0, 1) return A(rad(-(12 + lift * 60)), 0, rad(sin(t * 5 - j * 0.6 + i) * 10)) * CFrame.new(0, -j * 0.17, 0) end, function() add(p[1], "box", V(0.13, 0.19, 0.03), cf(0, 0, 0), w, M.Fabric) end) end end
	add("U", "tube", V(0.3, 0.36, 0.3), cf(0.36, 0.2, -0.46, 0, 0, 90), WHITE, M.Fabric) -- (it's loo roll)
	return { hair = false, ears = false, face = false }
end
function S.skin_bingo()
	local c = rgb(214, 40, 60)
	paint("sleeves", WHITE) paint("bottoms", WHITE) paint("feet", c, M.SmoothPlastic) paint("vest", c) K.gloves(WHITE, M.SmoothPlastic)
	local b = add("U", "ball", V(1.86, 1.86, 1.86), cf(0, -0.16, 0), c, nil, { Reflectance = 0.08 })
	for _, z in { -1, 1 } do add("U", "dome", V(1.2, 0.26, 1.2), cf(0, -0.16, z * 0.84, z * 90, 0, 0), WHITE) local p = add("U", "box", V(0.8, 0.8, 0.02), cf(0, -0.16, z * 0.985), WHITE, nil, { Transparency = 1 }) K.words(p, z < 0 and Enum.NormalId.Front or Enum.NormalId.Back, "88", rgb(40, 24, 24)) end
	K.hat(c, nil, 0.42, 0.36, 1.1) add("H", "egg", V(1.3, 0.08, 0.7), cf(0, 0.44, -0.42, 8, 0, 0), rgb(120, 220, 160), M.Glass, { Transparency = 0.2 }) add("H", "disc", V(1.12, 0.1, 1.1), cf(0, 0.45, 0.02), WHITE)
	pair("LL", "disc", V(0.42, 0.08, 0.44), cf(0, 0.12, 0), c, M.Fabric) pair("LL", "disc", V(0.42, 0.08, 0.44), cf(0, -0.04, 0), c, M.Fabric)
	return { face = "grin" }
end
function S.skin_red()
	local r, d = rgb(200, 28, 40), rgb(140, 16, 30)
	paint("top", WHITE) paint("hips", rgb(96, 60, 44)) paint("legs", WHITE) paint("feet", BLACK, M.SmoothPlastic)
	add("U", "soft", V(1.02, 0.5, 0.72), cf(0, -0.26, 0), rgb(96, 60, 44), M.Fabric) for i = 0, 2 do rope("U", { V(-0.14, -0.08 - i * 0.13, -0.37), V(0.14, -0.15 - i * 0.13, -0.37) }, 0.03, WHITE) rope("U", { V(0.14, -0.08 - i * 0.13, -0.37), V(-0.14, -0.15 - i * 0.13, -0.37) }, 0.03, WHITE) end K.skirt(rgb(96, 60, 44), 1.5, 0.72) add("P", "soft", V(0.66, 0.5, 0.08), cf(0, -0.18, -0.52, -16, 0, 0), WHITE, M.Fabric)
	K.hood(0.82, r, M.Fabric, nil, 0.02, 0.04) add("H", "cone", V(0.8, 0.6, 0.8), cf(0, 0.6, 0.5, 58, 0, 0), r, M.Fabric) add("H", "ring", V(1.26, 0.13, 1.22), cf(0, -0.09, -0.5, 90, 0, 0), d, M.Fabric) add("U", "disc", V(1.06, 0.3, 0.86), cf(0, 0.44, 0.02), r, M.Fabric) add("U", "cape", V(1.6, 0.9, 1.0), cf(0, 0.1, 0.1), r, M.Fabric) K.cape(r, d, 1.7)
	add("U", "ball", V(0.14, 0.14, 0.14), cf(0, 0.42, -0.46), BRASS, M.Metal) for _, x in { -1, 1 } do add("U", "drop", V(0.12, 0.3, 0.06), cf(x * 0.1, 0.26, -0.44, 0, 0, 180 + x * 20), d, M.Fabric) end
	-- a basket for Grandma
	add("LLA", "soft", V(0.62, 0.34, 0.5), cf(-0.16, -0.42, 0), rgb(176, 128, 74), M.WoodPlanks) add("LLA", "ring", V(0.6, 0.07, 0.62), cf(-0.16, -0.22, 0, 90, 0, 0), rgb(150, 104, 60), M.Wood) add("LLA", "soft", V(0.56, 0.1, 0.46), cf(-0.16, -0.25, 0, 6, 0, 4), WHITE, M.Fabric) add("LLA", "ball", V(0.22, 0.22, 0.22), cf(-0.26, -0.18, -0.06), RED) add("LLA", "pill", V(0.14, 0.5, 0.14), cf(-0.04, -0.12, 0.04, 50, 0, 20), rgb(210, 150, 80))
	return { hair = 7 }
end

---------------------------------------------------------------- EPIC
function S.skin_ghost()
	local w = rgb(244, 246, 252)
	K.hide("head") K.hide("top") K.hide("hands") paint("bottoms", rgb(70, 80, 110)) paint("feet", rgb(200, 60, 70))
	move(cf(0, 0.12, 0), function(t, x) return A(rad(-math.min(x.speed, 16) * 0.7 + sin(t * 3) * 1.2), 0, rad(sin(t * 2.2) * 1.6)) end, function()
		add("U", "sheet", V(1.9, 3.36, 1.8), cf(0, 0, 0), w, M.Fabric, { Transparency = 0.04 }) twin("U", "egg", V(0.66, 1.0, 0.7), cf(0.62, -0.24, -0.08, 0, 0, 14), w, M.Fabric)
		for _, x in { -0.25, 0.25 } do add("U", "egg", V(0.32, 0.46, 0.16), cf(x, 1.08, -0.6, 8, -x * 50, 0), rgb(10, 10, 18)) local e = add("U", "ball", V(0.1, 0.1, 0.1), cf(x, 1.08, -0.69), rgb(190, 226, 255), M.Neon) if x > 0 then K.light(e, rgb(170, 210, 255), 9, 0.9) end end
		add("U", "egg", V(0.2, 0.28, 0.12), cf(0, 0.68, -0.68, 6, 0, 0), rgb(10, 10, 18))
		add("U", "soft", V(0.34, 0.34, 0.06), cf(0.4, -0.2, -0.78, -6, -20, 8), rgb(120, 160, 220), M.Fabric) for _, q in { { -1, 0 }, { 1, 0 }, { 0, 1 }, { 0, -1 } } do add("U", "box", V(0.02, 0.09, 0.02), cf(0.4 + q[1] * 0.17, -0.2 + q[2] * 0.17, -0.83, -6, -20, q[1] ~= 0 and 90 or 0), BLACK) end
	end)
	K.fx(add("P", "ball", V(0.2, 0.2, 0.2), cf(0, -0.6, 0), w, nil, { Transparency = 1 }), "smoke", rgb(190, 210, 255), { Rate = 5 })
	return { hair = false, ears = false, face = false }
end
function S.skin_diver()
	local c = rgb(172, 146, 104)
	paint("body", c) paint("feet", rgb(92, 96, 108), M.Metal) K.gloves(rgb(96, 70, 48), M.Leather) add("U", "cushion", V(1.14, 1.08, 0.84), cf(0, -0.02, 0), c, M.Fabric)
	add("U", "disc", V(1.2, 0.2, 1.06), cf(0, 0.42, 0), BRASS, M.Metal, { Reflectance = 0.1 }) add("U", "egg", V(1.3, 0.5, 1.02), cf(0, 0.28, 0), BRASS, M.Metal) for i = 1, 8 do local a = i / 8 * 2 * pi add("U", "ball", V(0.12, 0.12, 0.12), cf(cos(a) * 0.56, 0.5, sin(a) * 0.48), rgb(150, 116, 60), M.Metal) end
	add("H", "ball", V(1.62, 1.62, 1.62), cf(0, 0.02, 0), BRASS, M.Metal, { Reflectance = 0.14 })
	for _, w in { { 0, 0, 0.86 }, { 90, 0, 0.62 }, { -90, 0, 0.62 }, { 0, 58, 0.46 } } do local at = CFrame.new(0, 0.02, 0) * A(0, rad(w[1]), 0) * A(rad(w[2]), 0, 0) add("H", "tube", V(w[3], 0.2, w[3]), at * CFrame.new(0, 0, -0.76) * A(pi / 2, 0, 0), BRASS, M.Metal, { Reflectance = 0.1 }) local g = add("H", "disc", V(w[3] * 0.84, 0.12, w[3] * 0.84), at * CFrame.new(0, 0, -0.77) * A(pi / 2, 0, 0), rgb(255, 206, 110), M.Neon, { Transparency = 0.12 }) if w[1] == 0 and w[2] == 0 then K.light(g, rgb(255, 200, 110), 11, 1.3) end for i = 1, 6 do local a = i / 6 * 2 * pi add("H", "ball", V(0.09, 0.09, 0.09), at * CFrame.new(cos(a) * w[3] * 0.46, sin(a) * w[3] * 0.46, -0.88), rgb(150, 116, 60), M.Metal) end end
	for _, x in { -0.17, 0.17 } do add("H", "egg", V(0.12, 0.2, 0.04), cf(x, 0.04, -0.84), rgb(60, 34, 14)) end add("H", "smile", V(0.2, 0.07, 0.04), cf(0, -0.14, -0.84), rgb(60, 34, 14)) for i = -1, 1 do rod("H", V(i * 0.22, 0.4, -0.86), V(i * 0.22, -0.36, -0.86), 0.05, BRASS, M.Metal) end
	rope("H", { V(0.3, 0.72, 0.4), V(0.4, 0.94, 0.72), V(0.3, 0.6, 1.02), V(0.1, -0.1, 0.98) }, 0.16, rgb(60, 54, 58), M.Rubber) twin("U", "pill", V(0.36, 1.0, 0.36), cf(0.22, 0.02, 0.6), rgb(140, 40, 40), M.Metal) K.belt(rgb(80, 56, 40)) for i = -1, 1 do add("P", "soft", V(0.24, 0.26, 0.16), cf(i * 0.32, 0.1, -0.4), rgb(92, 96, 108), M.Metal) end
	pair("LL", "disc", V(0.48, 0.12, 0.5), cf(0, 0, 0), rgb(96, 70, 48), M.Leather) pair("F", "soft", V(0.52, 0.16, 0.82), cf(0, -0.14, 0), rgb(70, 74, 84), M.Metal) local v = add("H", "ball", V(0.1, 0.1, 0.1), cf(0, 0.86, 0.1), BRASS) K.fx(v, "spark", rgb(190, 236, 255), { Acceleration = V(0, 3, 0), Rate = 7, Size = NumberSequence.new(0.16, 0.05), LightEmission = 0.4 })
	return { hair = false, ears = false, face = false }
end
function S.skin_tin()
	local r, b, y = rgb(208, 44, 48), rgb(50, 104, 190), rgb(244, 196, 60)
	local shiny = { Reflectance = 0.12 }
	paint("top", r, M.SmoothPlastic, shiny) paint("bottoms", b, M.SmoothPlastic, shiny) paint("feet", y, M.SmoothPlastic, shiny) paint("hands", y, M.SmoothPlastic, shiny) paint("head", rgb(255, 214, 180), M.SmoothPlastic, shiny)
	for _, y2 in { -0.42, 0.42 } do for i = -2, 2 do for _, z in { -1, 1 } do add("U", "ball", V(0.07, 0.07, 0.07), cf(i * 0.18, y2 * 0.86, z * 0.335), y, M.Metal) end end end add("U", "band", V(1.02, 0.06, 0.7), cf(0, 0.26, 0), y, nil, shiny) add("U", "band", V(1.02, 0.06, 0.7), cf(0, -0.28, 0), y, nil, shiny)
	-- a little window with the works going round
	add("U", "tube", V(0.56, 0.1, 0.56), cf(0, 0, -0.35, 90, 0, 0), y, M.Metal) add("U", "disc", V(0.5, 0.06, 0.5), cf(0, 0, -0.33, 90, 0, 0), rgb(40, 34, 40)) for i, g in { { -0.08, 0.05, 0.3, 1 }, { 0.12, -0.08, 0.2, -1.5 } } do move(cf(g[1], g[2], -0.385), function(t) return A(0, 0, t * g[4] * 1.4) end, function() add("U", "gear", V(g[3], g[3], 0.05), cf(0, 0, 0), i == 1 and BRASS or STEEL, M.Metal) end) end
	add("U", "cyl", V(0.3, 0.17, 0.17), cf(0, 0.06, 0.44, 0, 90, 0), BRASS, M.Metal) move(cf(0, 0.06, 0.74), function(t, x) return A(0, 0, t * (1.4 + x.speed * 0.3)) end, function() add("U", "keyhead", V(1.0, 0.5, 0.13), cf(0, 0, 0), BRASS, M.Metal, shiny) end)
	for _, s in { "UA", "LA", "UL", "LL" } do pair(s, "disc", V(s:sub(2) == "A" and 0.38 or 0.48, 0.07, s:sub(2) == "A" and 0.4 or 0.5), cf(0, -0.24, 0), y, M.Metal) end pair("UA", "ball", V(0.42, 0.42, 0.42), cf(0, 0.16, 0), y, nil, shiny)
	-- painted hair, painted smile
	K.hood(0.67, rgb(110, 60, 36), nil, shiny, 0.03, 0.02) add("H", "egg", V(0.7, 0.24, 0.2), K.on(0.1, 0.4, 0.02) * A(0, 0, rad(10)), rgb(110, 60, 36), nil, shiny) add("H", "disc", V(0.5, 0.16, 0.5), cf(0, 0.68, 0), r, nil, shiny) add("H", "cone", V(0.4, 0.5, 0.4), cf(0, 0.98, 0), y, nil, shiny) add("H", "ball", V(0.16, 0.16, 0.16), cf(0, 1.24, 0), r, nil, shiny)
	for _, x in { -0.4, 0.4 } do add("H", "egg", V(0.22, 0.22, 0.03), K.on(x, -0.17, 0.01), rgb(240, 90, 90)) end add("H", "tube", V(1.32, 0.02, 1.28), cf(0, 0, 0, 90, 0, 0), rgb(190, 150, 120))
	return { hair = false, ears = false, face = "grin" }
end
function S.skin_plague()
	local b, l = rgb(36, 32, 40), rgb(78, 58, 46)
	paint("body", b) paint("feet", BLACK, M.Leather) K.gloves(l, M.Leather) paint("head", b)
	add("P", "frustum", V(1.4, 1.1, 1.14), cf(0, -0.36, 0), b, M.Fabric) add("U", "cape", V(1.62, 0.8, 1.0), cf(0, 0.16, 0.08), l, M.Leather) add("U", "frustum", V(1.56, 0.46, 1.12), cf(0, 0.24, 0), l, M.Leather) add("U", "disc", V(0.92, 0.2, 0.76), cf(0, 0.48, 0), b, M.Fabric) K.belt(l, BRASS) K.buttons(4, BRASS, -0.02, 0.17)
	K.hood(0.76, b, M.Fabric, nil, 0, 0.02) add("H", "egg", V(1.14, 1.1, 0.5), cf(0, -0.06, -0.42), l, M.Leather)
	add("H", "cone", V(0.56, 1.24, 0.5), cf(0, -0.24, -1.12, -78, 0, 0), l, M.Leather) for i = 0, 3 do twin("H", "ball", V(0.05, 0.05, 0.05), cf(0.22 - i * 0.04, -0.12 - i * 0.02, -0.78 - i * 0.18), BRASS, M.Metal) end
	for _, x in { -0.29, 0.29 } do add("H", "tube", V(0.42, 0.14, 0.42), cf(x, 0.1, -0.64, 90, -x * 70, 0), BRASS, M.Metal) local e = add("H", "disc", V(0.36, 0.1, 0.36), cf(x, 0.1, -0.64, 90, -x * 70, 0), rgb(130, 255, 120), M.Neon, { Transparency = 0.1 }) K.light(e, rgb(130, 255, 120), 6, 0.7) end
	add("H", "egg", V(2.24, 0.13, 2.2), cf(0, 0.44, 0, -4, 0, 0), b, M.Leather) add("H", "frustum", V(1.24, 0.6, 1.24), cf(0, 0.74, 0.02, -4, 0, 0), b, M.Leather) add("H", "disc", V(1.2, 0.12, 1.2), cf(0, 0.54, 0.01, -4, 0, 0), rgb(130, 40, 44), M.Fabric) add("H", "soft", V(0.24, 0.2, 0.06), cf(0, 0.55, -0.61, -4, 0, 0), BRASS, M.Metal)
	move(cf(-0.62, 0.02, -0.1), function(t, x) return A(rad(sin(t * 4) * (3 + x.speed)), 0, rad(sin(t * 3) * 5)) end, function() rod("P", V(0, 0.1, 0), V(0, -0.16, 0), 0.04, BRASS, M.Metal) add("P", "disc", V(0.3, 0.06, 0.3), cf(0, -0.18, 0), BRASS, M.Metal) add("P", "disc", V(0.3, 0.06, 0.3), cf(0, -0.5, 0), BRASS, M.Metal) local f = add("P", "drop", V(0.17, 0.28, 0.17), cf(0, -0.33, 0), rgb(130, 255, 120), M.Neon) K.light(f, rgb(130, 255, 120), 9, 0.9) add("P", "disc", V(0.27, 0.28, 0.27), cf(0, -0.34, 0), rgb(220, 255, 220), M.Glass, { Transparency = 0.7 }) end)
	K.fx(add("H", "ball", V(0.1, 0.1, 0.1), cf(0, -0.4, -1.6), b, nil, { Transparency = 1 }), "smoke", rgb(130, 220, 120), { Rate = 4, Size = NumberSequence.new(0.15, 0.6) })
	return { hair = false, ears = false, face = false }
end
function S.skin_teddy()
	local f, l = rgb(168, 112, 66), rgb(226, 186, 132)
	paint("all", f, M.Fabric) add("H", "egg", V(1.48, 1.36, 1.4), cf(0, 0, 0), f, M.Fabric) add("U", "cushion", V(1.2, 1.14, 0.96), cf(0, -0.04, 0), f, M.Fabric) add("P", "cushion", V(1.14, 0.7, 0.92), cf(0, 0.02, 0), f, M.Fabric)
	for _, s in { "UA", "LA" } do pair(s, "pill", V(0.44, 0.66, 0.46), cf(0, 0, 0), f, M.Fabric) end pair("UL", "pill", V(0.54, 0.76, 0.56), cf(0, 0, 0), f, M.Fabric) pair("LL", "pill", V(0.5, 0.7, 0.52), cf(0, 0, 0), f, M.Fabric) pair("F", "egg", V(0.58, 0.5, 0.86), cf(0, 0.04, -0.02), f, M.Fabric) pair("F", "egg", V(0.42, 0.4, 0.2), cf(0, 0.06, -0.38, -20, 0, 0), l, M.Fabric) pair("H", "egg", V(0.42, 0.44, 0.44), cf(0, 0, 0), f, M.Fabric)
	add("U", "egg", V(0.86, 1.06, 0.2), cf(0, -0.14, -0.43), l, M.Fabric)
	for _, x in { -1, 1 } do add("H", "egg", V(0.56, 0.56, 0.26), cf(x * 0.52, 0.6, 0), f, M.Fabric) add("H", "egg", V(0.36, 0.36, 0.14), cf(x * 0.51, 0.59, -0.1), l, M.Fabric) end
	add("H", "egg", V(0.66, 0.5, 0.4), cf(0, -0.2, -0.62), l, M.Fabric) add("H", "egg", V(0.26, 0.17, 0.14), cf(0, -0.06, -0.8), BLACK) rod("H", V(0, -0.12, -0.82), V(0, -0.28, -0.81), 0.03, BLACK) add("H", "smile", V(0.26, 0.08, 0.05), cf(0, -0.3, -0.79), BLACK)
	add("H", "button", V(0.32, 0.32, 0.1), cf(-0.3, 0.12, -0.64, 0, 24, 0), rgb(40, 34, 60)) add("H", "button", V(0.26, 0.26, 0.1), cf(0.32, 0.1, -0.64, 0, -24, 20), rgb(196, 40, 60))
	for i = 0, 6 do add("H", "box", V(0.13, 0.03, 0.03), cf(0.02, 0.62 - i * 0.07, -0.33 - i * 0.055, 0, 0, 0), BLACK) add("U", "box", V(0.13, 0.03, 0.03), cf(0, 0.28 - i * 0.12, -0.53 + math.abs(i - 3) * 0.012, 0, 0, 0), rgb(120, 76, 44)) end
	add("U", "heart", V(0.34, 0.32, 0.08), cf(0.28, 0.1, -0.5, 0, -14, 10), rgb(214, 60, 80), M.Fabric) for _, x in { -1, 1 } do add("U", "drop", V(0.32, 0.44, 0.16), cf(x * 0.2, 0.46, -0.48, 0, 0, x * 90), rgb(60, 110, 190), M.Fabric) end add("U", "ball", V(0.2, 0.2, 0.2), cf(0, 0.46, -0.52), rgb(60, 110, 190), M.Fabric)
	-- a bit of stuffing coming out
	for i = 1, 5 do add("LUA", "ball", V(0.2, 0.2, 0.2), cf(-0.16 - (i % 2) * 0.08, 0.26 - i * 0.05, (i - 3) * 0.07), WHITE, M.Fabric) end
	return { hair = false, ears = false, face = false }
end
function S.skin_doll()
	local china, d, glow = rgb(248, 240, 234), rgb(120, 150, 206), rgb(110, 255, 230)
	paint("head", china, M.SmoothPlastic, { Reflectance = 0.1 }) paint("hands", china, M.SmoothPlastic, { Reflectance = 0.1 }) paint("forearms", china, M.SmoothPlastic, { Reflectance = 0.1 }) paint("vest", d) paint("short", d) paint("hips", WHITE) paint("legs", china, M.SmoothPlastic, { Reflectance = 0.1 }) paint("feet", BLACK, M.SmoothPlastic, { Reflectance = 0.1 })
	pair("UA", "egg", V(0.62, 0.56, 0.6), cf(0.04, 0.12, 0), d, M.Fabric) pair("UA", "disc", V(0.42, 0.1, 0.44), cf(0, -0.2, 0), WHITE, M.Fabric) pair("LA", "ball", V(0.34, 0.34, 0.34), cf(0, 0.22, 0), rgb(214, 200, 190)) pair("LL", "ball", V(0.42, 0.42, 0.42), cf(0, 0.2, 0), rgb(214, 200, 190)) pair("LL", "disc", V(0.44, 0.26, 0.46), cf(0, -0.18, 0), WHITE, M.Fabric)
	K.skirt(WHITE, 1.86, 0.86, M.Fabric, -0.32) K.skirt(d, 1.78, 0.78, M.Fabric, -0.22) add("P", "band", V(1.02, 0.16, 0.72), cf(0, 0.14, 0), rgb(200, 60, 90), M.Fabric) for _, x in { -1, 1 } do add("P", "drop", V(0.36, 0.56, 0.16), cf(x * 0.26, 0.16, 0.48, 0, 0, x * 100), rgb(200, 60, 90), M.Fabric) end
	for i = 1, 10 do local a = i / 10 * 2 * pi add("U", "egg", V(0.26, 0.12, 0.2), cf(cos(a) * 0.36, 0.44, sin(a) * 0.3) * A(0, -a, 0), WHITE, M.Fabric) end K.buttons(3, WHITE, 0.14, 0.2)
	local h = K.hairColour() K.hood(0.7, h, nil, nil, 0.02, 0.03) for i = -2, 2 do add("H", "egg", V(0.3, 0.32, 0.16), K.on(i * 0.2, 0.38, 0.02), h) end
	for _, s in { -1, 1 } do for c = 0, 1 do move(cf(s * (0.62 + c * 0.02), 0.02, -0.12 + c * 0.32), function(t, x) return A(rad(sin(t * 4 + c) * (2 + x.speed * 0.8)), 0, rad(s * (6 + sin(t * 3 + c) * 2))) end, function() for i = 0, 5 do add("H", "egg", V(0.27 - i * 0.015, 0.17, 0.27 - i * 0.015), cf(0, -i * 0.14, 0, 0, 0, 16), h) end end) end end
	add("H", "egg", V(0.7, 0.2, 0.3), cf(0, 0.68, 0.1), rgb(200, 60, 90), M.Fabric) for _, x in { -1, 1 } do add("H", "drop", V(0.34, 0.5, 0.16), cf(x * 0.26, 0.76, 0.1, 0, 0, -x * 74), rgb(200, 60, 90), M.Fabric) end
	-- she's been dropped. There's something in there
	add("H", "egg", V(0.34, 0.4, 0.08), K.on(0.27, 0.05, 0.0), rgb(14, 12, 20)) local e = add("H", "ball", V(0.13, 0.13, 0.13), K.on(0.26, 0.03, 0.03), glow, M.Neon) K.light(e, glow, 6, 0.8) local c = { { 0.27, 0.24 }, { 0.2, 0.36 }, { 0.3, 0.46 }, { 0.42, 0.1 }, { 0.5, -0.02 }, { 0.44, -0.16 }, { 0.16, -0.1 }, { 0.2, -0.22 }, { 0.12, -0.34 } } for i = 1, 8 do if i ~= 3 and i ~= 6 then local p, q = K.on(c[i][1], c[i][2], 0.012).Position, K.on(c[i + 1][1], c[i + 1][2], 0.012).Position rod("H", p, q, 0.028, glow, M.Neon) end end
	add("H", "egg", V(0.17, 0.24, 0.09), K.on(-0.235, 0, 0.005), rgb(60, 110, 170)) add("H", "egg", V(0.08, 0.13, 0.05), K.on(-0.235, 0, 0.04), BLACK) for i = -1, 1 do rod("H", K.on(-0.235 + i * 0.07, 0.12, 0.01).Position, K.on(-0.245 + i * 0.1, 0.19, 0.05).Position, 0.02, BLACK) end add("H", "egg", V(0.2, 0.14, 0.03), K.on(-0.4, -0.16, 0.004), rgb(240, 130, 140)) add("H", "heart", V(0.13, 0.1, 0.05), K.on(0, -0.28, 0.01), rgb(200, 40, 60))
	return { hair = false, ears = false, face = false }
end
function S.skin_yarn()
	local c, d, l = rgb(196, 34, 52), rgb(140, 18, 38), rgb(232, 88, 96)
	paint("all", c, M.Fabric)
	local r = Random.new(11) local tones = { c, d, l }
	for i = 1, 9 do add("U", "band", V(1.05, 0.075, 0.73), cf(0, 0.44 - i * 0.1, 0, r:NextNumber(-9, 9), 0, r:NextNumber(-9, 9)), tones[i % 3 + 1], M.Fabric) add("H", "ring", V(1.36, 0.1, 1.32), CFrame.new(0, 0, 0) * A(rad(r:NextNumber(-70, 70)), 0, rad(r:NextNumber(-70, 70))), tones[i % 3 + 1], M.Fabric) end
	for _, s in { "L", "R" } do for i = 0, 4 do for _, e in { { "UA", 0.37, 0.39, 0.24 }, { "LA", 0.35, 0.37, 0.23 }, { "UL", 0.48, 0.5, 0.3 }, { "LL", 0.43, 0.45, 0.26 } } do add(s .. e[1], "disc", V(e[2], 0.06, e[3]), cf(0, e[4] - i * e[4] / 2, 0, r:NextNumber(-14, 14), 0, r:NextNumber(-14, 14)), tones[(i + #e[1]) % 3 + 1], M.Fabric) end end end
	for _, s in { -1, 1 } do rod("U", V(s * 0.5, -0.4, 0.44), V(-s * 0.46, 1.0, 0.5), 0.09, rgb(224, 200, 150), M.Metal) add("U", "ball", V(0.2, 0.2, 0.2), cf(-s * 0.46, 1.04, 0.5), CREAM) end
	for i = 1, 5 do local a = rad(i * 72) for j = 1, 4 do move(cf(cos(a) * 0.5, 0.4, sin(a) * 0.46), function(t, x) return CFrame.new(cos(a) * j * 0.13, j * 0.15 + sin(t * 2 + i - j * 0.5) * 0.05 * j, sin(a) * j * 0.13 + math.min(x.speed, 16) * 0.012 * j) end, function() add("H", "ball", V(0.1, 0.1, 0.1), cf(0, 0, 0), tones[(i + j) % 3 + 1], M.Fabric) end) end end
	for _, x in { -0.24, 0.24 } do add("H", "button", V(0.36, 0.36, 0.1), K.on(x, 0.02, 0.07) * A(0, 0, x * 3), CREAM) end rope("H", { K.on(-0.24, -0.24, 0.08).Position, K.on(-0.08, -0.3, 0.08).Position, K.on(0.08, -0.3, 0.08).Position, K.on(0.24, -0.24, 0.08).Position }, 0.035, CREAM) for i = -2, 2 do add("H", "box", V(0.025, 0.1, 0.03), K.on(i * 0.085, -0.28, 0.08), CREAM) end
	K.tail({ 0.14, 0.12, 0.12, 0.11, 0.1, 0.1, 0.09, 0.09 }, c, M.Fabric, 24)
	return { hair = false, ears = false, face = false }
end
function S.skin_jack()
	local r, y, b, p = rgb(210, 40, 60), rgb(250, 206, 66), rgb(56, 90, 190), rgb(120, 50, 160)
	paint("LUA", r) paint("RUA", y) paint("LLA", y) paint("RLA", r) paint("hips", p) paint("LUL", y) paint("RUL", r) paint("LLL", r) paint("RLL", y) paint("feet", p) paint("vest", p) K.gloves(WHITE) paint("head", rgb(250, 246, 240), M.SmoothPlastic)
	add("U", "soft", V(1.3, 1.02, 1.12), cf(0, -0.1, 0), b) for _, z in { -1, 1 } do add("U", "star", V(0.62, 0.6, 0.1), cf(0, -0.1, z * 0.55), y) add("U", "soft", V(1.18, 0.1, 0.08), cf(0, 0.32, z * 0.54), r) add("U", "soft", V(1.18, 0.1, 0.08), cf(0, -0.52, z * 0.54), r) end twin("U", "star", V(0.1, 0.5, 0.52), cf(0.65, -0.1, 0), y, nil, { Size = V(0.5, 0.5, 0.1) })
	add("U", "soft", V(1.3, 0.1, 1.12), cf(0, 0.74, 0.86, 74, 0, 0), b) add("U", "soft", V(1.14, 0.12, 0.96), cf(0, 0.76, 0.83, 74, 0, 0), r)
	add("U", "cyl", V(0.2, 0.12, 0.12), cf(0.72, -0.1, 0), BRASS, M.Metal) move(cf(0.84, -0.1, 0), function(t, x) return A(t * (1.6 + x.speed * 0.3), 0, 0) end, function() add("U", "box", V(0.08, 0.44, 0.1), cf(0, 0.18, 0), BRASS, M.Metal) add("U", "pill", V(0.13, 0.28, 0.13), cf(0.14, 0.36, 0, 0, 0, 90), r) end)
	for i = 0, 3 do add("U", "ring", V(0.62, 0.07, 0.62), cf(0, 0.44 + i * 0.05, 0, i % 2 == 0 and 7 or -7, 0, 0), STEEL, M.Metal) end for i = 1, 10 do local a = i / 10 * 2 * pi add("H", "cone", V(0.3, 0.36, 0.1), CFrame.new(cos(a) * 0.52, -0.6, sin(a) * 0.52) * A(0, -a - pi / 2, 0) * A(rad(-104), 0, 0), i % 2 == 0 and y or r, M.Fabric) end
	for i, s in { { -1, r }, { 1, y }, { 0, b } } do move(cf(s[1] * 0.42, 0.5, i == 3 and 0.12 or 0.02), function(t, x) return A(rad(i == 3 and 18 or 0) + rad(sin(t * 6 + i) * (3 + x.speed * 0.7)), 0, rad(-s[1] * (34 + sin(t * 5 + i) * (3 + x.speed * 0.7)))) end, function() add("H", "cone", V(0.74, 1.0, 0.74), cf(0, 0.36, 0), s[2], M.Fabric) local bell = add("H", "ball", V(0.24, 0.24, 0.24), cf(0, 0.9, 0), BRASS, M.Metal, { Reflectance = 0.15 }) end) end add("H", "disc", V(1.34, 0.2, 1.3), cf(0, 0.32, 0.02), p, M.Fabric) K.hood(0.67, p, M.Fabric, nil, 0.02, 0.04)
	for _, x in { -0.235, 0.235 } do add("H", "star", V(0.3, 0.46, 0.04), K.on(x, 0, 0), x < 0 and r or b) add("H", "egg", V(0.13, 0.19, 0.07), K.on(x, 0, 0.02), BLACK) end add("H", "ball", V(0.2, 0.2, 0.2), K.on(0, -0.12, 0.05), r, nil, { Reflectance = 0.1 }) add("H", "smile", V(0.62, 0.2, 0.06), K.on(0, -0.27, 0.0), r) add("H", "smile", V(0.48, 0.12, 0.07), K.on(0, -0.26, 0.01), WHITE)
	return { hair = false, ears = false, face = false }
end
function S.skin_candle()
	local w, f = rgb(248, 234, 200), rgb(255, 186, 80)
	paint("all", w, M.SmoothPlastic, { Reflectance = 0.04 })
	local r = Random.new(6)
	for i = 1, 12 do local a = i / 12 * 2 * pi local long = r:NextNumber(0.3, 0.9) add("H", "pill", V(0.2, long, 0.16), CFrame.new(cos(a) * 0.55, 0.42 - long * 0.3, sin(a) * 0.54) * A(0, -a, 0) * A(0, 0, rad(-14)), (sin(a) < -0.5 and w or w:Lerp(WHITE, 0.4))) end add("H", "egg", V(1.3, 0.56, 1.28), cf(0, 0.4, 0), w:Lerp(WHITE, 0.4)) add("H", "disc", V(0.86, 0.12, 0.86), cf(0, 0.64, 0), f, M.Neon, { Transparency = 0.25 })
	for i = 1, 9 do local a = i * 0.7 local long = r:NextNumber(0.2, 0.6) add("U", "pill", V(0.15, long, 0.12), cf(cos(a) * 0.44, 0.4 - long / 2, sin(a) > 0 and 0.33 or -0.33), w:Lerp(WHITE, 0.4)) end for _, s in { "UA", "LA", "UL", "LL" } do pair(s, "pill", V(0.12, 0.32, 0.12), cf(0.1, 0.04, s:sub(2) == "A" and -0.14 or -0.2), w:Lerp(WHITE, 0.4)) end
	add("P", "egg", V(1.3, 0.3, 1.0), cf(0, -0.14, 0), w:Lerp(WHITE, 0.3)) rod("H", V(0, 0.6, 0), V(0.03, 0.92, 0), 0.07, rgb(60, 44, 40))
	move(cf(0.03, 0.92, 0), function(t, x) return CFrame.new(math.noise(t * 5, 2) * 0.05, 0, 0) * A(rad(math.min(x.speed, 16) * 2.4 + math.noise(t * 4) * 14), 0, rad(math.noise(3, t * 4) * 16)) end, function() local fl = add("H", "drop", V(0.44, 0.86, 0.44), cf(0, 0.3, 0), f, M.Neon, { Transparency = 0.12 }) add("H", "drop", V(0.24, 0.46, 0.24), cf(0, 0.18, 0), rgb(255, 246, 200), M.Neon) local l = K.light(fl, rgb(255, 170, 80), 15, 1.6) K.every(function(t) l.Brightness = 1.4 + math.noise(t * 6, 7) * 0.8 end) K.fx(fl, "fire", ColorSequence.new(rgb(255, 200, 100), rgb(255, 90, 30)), { Rate = 8, Size = NumberSequence.new(0.3, 0) }) end)
	for _, x in { -0.235, 0.235 } do add("H", "smile", V(0.2, 0.09, 0.05), K.on(x, 0.0, 0.01), rgb(90, 60, 40)) add("H", "egg", V(0.2, 0.12, 0.03), K.on(x * 1.7, -0.16, 0.0), rgb(255, 176, 120)) end add("H", "egg", V(0.1, 0.12, 0.05), K.on(0, -0.24, 0), rgb(150, 90, 60))
	return { hair = false, ears = false, face = false }
end
function S.skin_toadstool()
	local r, c, glow = rgb(214, 36, 48), rgb(246, 236, 216), rgb(255, 236, 170)
	paint("body", c, M.SmoothPlastic) paint("feet", rgb(96, 70, 48)) paint("hands", K.tone(), M.SmoothPlastic)
	add("H", "dome", V(2.5, 1.0, 2.46), cf(0, 0.78, 0), r, nil, { Reflectance = 0.05 }) add("H", "egg", V(2.4, 0.3, 2.36), cf(0, 0.3, 0), rgb(250, 226, 196)) for i = 1, 22 do local a = i / 22 * 2 * pi add("H", "box", V(0.72, 0.13, 0.03), CFrame.new(cos(a) * 0.78, 0.2, sin(a) * 0.77) * A(0, -a, 0), rgb(222, 190, 160)) end
	for i = 1, 13 do local y = 0.12 + (i % 4) * 0.23 local a = i * 2.4 local q = math.sqrt(1 - y * y) add("H", "ball", V(1, 1, 1) * (0.34 - (i % 3) * 0.07), cf(cos(a) * q * 1.22, 0.28 + y * 0.98, sin(a) * q * 1.2), glow, M.Neon, { Transparency = 0.08 }) end K.light(add("H", "ball", V(0.1, 0.1, 0.1), cf(0, 0.1, -0.9), glow, nil, { Transparency = 1 }), rgb(255, 210, 150), 9, 0.7)
	add("P", "skirt", V(1.5, 0.4, 1.3), cf(0, 0.1, 0), rgb(236, 220, 196)) for i = 1, 14 do local a = i / 14 * 2 * pi add("P", "leaf", V(0.3, 0.5, 0.07), CFrame.new(cos(a) * 0.5, -0.2, sin(a) * 0.4) * A(0, -a - pi / 2, 0) * A(rad(-24), 0, 0) , i % 2 == 0 and rgb(96, 160, 70) or rgb(130, 190, 86), M.Fabric) end add("U", "skirt", V(1.16, 0.34, 1.0), cf(0, 0.36, 0), rgb(236, 220, 196))
	add("H", "egg", V(0.42, 0.14, 0.18), cf(0.42, 1.27, -0.36, 0, 30, -14), rgb(226, 190, 120)) add("H", "ball", V(0.28, 0.28, 0.28), cf(0.46, 1.4, -0.34), rgb(170, 110, 70)) twin("H", "ball", V(0.05, 0.05, 0.05), cf(0.3, 1.5, -0.5), BLACK, nil, { Transparency = 1 }) for _, x in { 0.24, 0.32 } do rod("H", V(0.28, 1.32, -0.42), V(x, 1.48, -0.48), 0.03, rgb(226, 190, 120)) end
	K.fx(add("H", "box", V(1.8, 0.1, 1.8), cf(0, 0.1, 0), c, nil, { Transparency = 1 }), "spark", glow, { Rate = 7, Acceleration = V(0, -0.6, 0) })
	return { hair = false }
end
function S.skin_wolf()
	local f, l, n = rgb(108, 104, 112), rgb(206, 198, 190), rgb(214, 196, 226)
	paint("all", f, M.Fabric) paint("vest", n) paint("short", n) paint("hips", n)
	add("H", "egg", V(1.44, 1.3, 1.36), cf(0, 0, 0.02), f, M.Fabric) add("H", "egg", V(0.6, 0.46, 0.96), cf(0, -0.2, -0.82, 6, 0, 0), l, M.Fabric) add("H", "egg", V(0.56, 0.3, 0.9), cf(0, -0.04, -0.8, 8, 0, 0), f, M.Fabric) add("H", "egg", V(0.26, 0.2, 0.2), cf(0, 0.02, -1.24), BLACK, nil, { Reflectance = 0.1 })
	add("H", "egg", V(0.44, 0.1, 0.7), cf(0, -0.36, -0.84), rgb(120, 30, 40)) for i = 0, 4 do twin("H", "cone", V(0.09, i == 4 and 0.22 or 0.14, 0.07), cf(0.2 - (i == 4 and 0.06 or 0), -0.32, -0.62 - i * 0.12, 180, 0, 0), WHITE) end twin("H", "drop", V(0.44, 0.6, 0.2), cf(0.58, -0.22, -0.2, 0, 30, 130), f, M.Fabric)
	for _, x in { -0.3, 0.3 } do add("H", "egg", V(0.26, 0.2, 0.1), cf(x, 0.16, -0.63, 0, -x * 60, x < 0 and -18 or 18), rgb(255, 210, 60), M.Neon) add("H", "egg", V(0.07, 0.15, 0.05), cf(x * 0.94, 0.16, -0.69), BLACK) add("H", "egg", V(0.34, 0.1, 0.12), cf(x, 0.29, -0.62, 0, -x * 60, x < 0 and -24 or 24), f:Lerp(BLACK, 0.3), M.Fabric) end K.light(add("H", "ball", V(0.05, 0.05, 0.05), cf(0, 0.2, -0.9), f, nil, { Transparency = 1 }), rgb(255, 210, 90), 5, 0.5)
	-- Grandma's nightcap and specs. The better to see you with
	add("H", "dome", V(1.62, 0.76, 1.56), cf(0, 0.64, 0.08, 6, 0, 0), n, M.Fabric) for i = 1, 14 do local a = i / 14 * 2 * pi add("H", "egg", V(0.36, 0.2, 0.26), CFrame.new(cos(a) * 0.8, 0.3 + sin(a) * -0.05, sin(a) * 0.78 + 0.08) * A(0, -a, 0), WHITE, M.Fabric) end twin("H", "cone", V(0.46, 0.66, 0.24), cf(0.52, 0.86, 0.02, 0, 0, -20), f, M.Fabric) twin("H", "cone", V(0.28, 0.46, 0.12), cf(0.52, 0.84, -0.08, 0, 0, -20), rgb(220, 160, 160), M.Fabric)
	twin("H", "ring", V(0.44, 0.05, 0.44), cf(0.27, 0.06, -0.82, 80, 0, 0), BRASS, M.Metal) rod("H", V(-0.07, 0.08, -0.84), V(0.07, 0.08, -0.84), 0.04, BRASS, M.Metal)
	add("P", "skirt", V(1.66, 1.1, 1.4), cf(0, -0.36, 0), n, M.Fabric) for i = 1, 12 do local a = i / 12 * 2 * pi add("U", "egg", V(0.3, 0.14, 0.24), cf(cos(a) * 0.42, 0.42, sin(a) * 0.34) * A(0, -a, 0), WHITE, M.Fabric) end K.buttons(3, rgb(170, 130, 190), 0.12, 0.22) pair("UA", "disc", V(0.46, 0.12, 0.48), cf(0, -0.2, 0), WHITE, M.Fabric)
	for i = -1, 1 do pair("H", "cone", V(0.08, 0.2, 0.08), cf(i * 0.09, -0.18, -0.06, 180, 0, 0), BLACK) pair("F", "cone", V(0.1, 0.2, 0.1), cf(i * 0.13, -0.1, -0.42, -90, 0, 0), BLACK) end K.tail({ 0.34, 0.42, 0.44, 0.38, 0.26 }, f, M.Fabric, 26)
	return { hair = false, ears = false, face = false }
end
function S.skin_jelly()
	local c, g = rgb(255, 70, 120), rgb(255, 170, 200)
	local see = { Transparency = 0.35, Reflectance = 0.12 }
	paint("all", c, M.Glass, see) K.hide("vest") K.hide("hips") K.hide("head")
	local parts = {}
	local function wob(on, shape, size, at) local p = add(on, shape, size, at, c, M.Glass, see) K.every(function(t, x) local k = sin(t * 7 + at.Y * 4) * (0.02 + math.min(x.speed, 16) * 0.004) p.Size = V(size.X * (1 + k), size.Y * (1 - k), size.Z * (1 + k)) end) end
	wob("U", "cushion", V(1.24, 1.16, 1.0), cf(0, -0.04, 0)) wob("P", "cushion", V(1.3, 0.7, 1.06), cf(0, 0, 0)) wob("H", "egg", V(1.42, 1.34, 1.4), cf(0, 0, 0))
	local r = Random.new(3) local fruit = { rgb(255, 196, 60), rgb(140, 220, 90), rgb(120, 60, 180), rgb(255, 120, 50) }
	for i = 1, 12 do local on = i % 3 == 0 and "H" or "U" local home = V(r:NextNumber(-0.34, 0.34), r:NextNumber(-0.4, 0.4), r:NextNumber(-0.24, 0.24)) move(CFrame.new(home), function(t) return CFrame.new(sin(t * 0.7 + i) * 0.05, sin(t * 0.9 + i * 2) * 0.07, 0) * A(t * 0.3, i, 0) end, function() add(on, i % 2 == 0 and "ball" or "cushion", V(1, 1, 1) * r:NextNumber(0.16, 0.26), cf(0, 0, 0), fruit[i % 4 + 1], M.SmoothPlastic) end) end
	for _, s in { "LUA", "RUA", "LLA", "RLA", "LUL", "RUL", "LLL", "RLL" } do add(s, "ball", V(0.1, 0.1, 0.1), cf(0.02, 0.05, -0.04), g, M.Neon) end K.light(add("U", "ball", V(0.1, 0.1, 0.1), cf(0, 0, 0), g, M.Neon), c, 7, 0.9)
	for i = 1, 9 do local a = i / 9 * 2 * pi add("H", "egg", V(0.5, 0.34, 0.5), cf(cos(a) * 0.4, 0.62, sin(a) * 0.4), WHITE, M.SmoothPlastic) end add("H", "drop", V(0.86, 0.66, 0.86), cf(0, 0.86, 0), WHITE) add("H", "ball", V(0.34, 0.34, 0.34), cf(0, 1.2, 0), rgb(214, 20, 40), nil, { Reflectance = 0.15 }) rod("H", V(0, 1.32, 0), V(0.12, 1.6, 0.04), 0.035, rgb(90, 140, 60))
	for _, x in { -0.24, 0.24 } do add("H", "egg", V(0.17, 0.25, 0.09), cf(x, 0.0, -0.68, 0, -x * 60, 0), BLACK) add("H", "ball", V(0.06, 0.06, 0.06), cf(x + 0.03, 0.07, -0.73), WHITE, M.Neon) end add("H", "smile", V(0.26, 0.1, 0.05), cf(0, -0.28, -0.68), rgb(120, 10, 50))
	return { hair = false, ears = false, face = false }
end
return S
end
