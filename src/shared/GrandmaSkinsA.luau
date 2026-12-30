-- SKINS, part 1: Common and Uncommon. Each one is a function that dresses the kid (see GrandmaLook for the helpers).
return function(K)
local S = {}
local add, pair, twin, paint, move, rod, rope, cf, rgb, V, A, M = K.add, K.pair, K.twin, K.paint, K.move, K.rod, K.rope, K.cf, K.rgb, K.V, K.A, K.M
local rad, sin, cos, pi = K.rad, K.sin, K.cos, K.pi
local WHITE, BLACK, CREAM, BRASS, RED, NAVY, WOOD = rgb(250, 248, 242), rgb(28, 24, 30), rgb(240, 228, 198), rgb(206, 168, 88), rgb(196, 40, 48), rgb(44, 54, 92), rgb(120, 78, 48)

---------------------------------------------------------------- COMMON
function S.skin_pyjamas()
	paint("body", rgb(112, 152, 214)) paint("feet", NAVY)
	K.stripes(WHITE) K.collar(WHITE) K.buttons(3, WHITE, 0.16, 0.24) K.cuffs(WHITE) K.turnups(WHITE)
	pair("F", "ball", V(0.17, 0.17, 0.17), cf(0, 0.14, -0.26), WHITE, M.Fabric)
end
function S.skin_jam()
	paint("body", rgb(246, 232, 214)) paint("feet", rgb(200, 44, 60))
	K.collar(rgb(200, 44, 60)) K.cuffs(rgb(200, 44, 60)) K.turnups(rgb(200, 44, 60))
	for _, p in { { -0.28, 0.2 }, { 0.26, 0.06 }, { -0.12, -0.12 }, { 0.08, 0.28 }, { 0.32, -0.28 }, { -0.32, -0.32 } } do add("U", "heart", V(0.17, 0.16, 0.05), cf(p[1], p[2], -0.345, 0, 0, p[1] * 60), rgb(214, 48, 66)) add("U", "heart", V(0.17, 0.16, 0.05), cf(p[1], p[2], 0.345, 0, 0, p[1] * 60), rgb(214, 48, 66)) end
	pair("UA", "heart", V(0.05, 0.16, 0.17), cf(0.175, 0, 0), rgb(214, 48, 66)) pair("UL", "heart", V(0.16, 0.15, 0.05), cf(0.03, 0, -0.235), rgb(214, 48, 66)) pair("LL", "heart", V(0.15, 0.14, 0.05), cf(-0.03, 0.04, -0.21), rgb(214, 48, 66))
	pair("F", "heart", V(0.24, 0.05, 0.22), cf(0, 0.17, -0.2, 0, 0, 0), WHITE)
end
function S.skin_dots()
	paint("body", rgb(250, 204, 78)) paint("feet", rgb(90, 176, 170))
	K.collar(rgb(90, 176, 170)) K.cuffs(rgb(90, 176, 170)) K.turnups(rgb(90, 176, 170)) K.buttons(3, rgb(90, 176, 170), 0.16, 0.24)
	for _, z in { -1, 1 } do for _, p in { { -0.3, 0.24, 0.15 }, { 0.28, 0.12, 0.18 }, { -0.26, -0.1, 0.19 }, { 0.3, -0.24, 0.14 }, { -0.14, -0.34, 0.12 }, { z * 0.02 + 0.16, 0.34, 0.1 } } do add("U", "egg", V(p[3], p[3], 0.05), cf(p[1], p[2], z * 0.335), WHITE, M.Fabric) end end
	pair("UA", "egg", V(0.06, 0.15, 0.15), cf(0.16, 0.04, 0), WHITE, M.Fabric) pair("LA", "egg", V(0.06, 0.12, 0.12), cf(0.15, 0.05, -0.02), WHITE, M.Fabric)
	pair("UL", "egg", V(0.16, 0.16, 0.06), cf(0.04, 0.02, -0.225), WHITE, M.Fabric) pair("LL", "egg", V(0.14, 0.14, 0.06), cf(-0.04, 0.06, -0.2), WHITE, M.Fabric)
end
function S.skin_school()
	paint("top", rgb(92, 98, 112)) paint("shorts", rgb(52, 56, 68)) paint("socks", rgb(224, 224, 228)) paint("feet", BLACK, M.Leather)
	pair("UL", "egg", V(0.42, 0.3, 0.44), cf(0, -0.3, 0), K.tone())
	add("U", "wedge", V(0.05, 0.42, 0.24), cf(0.12, 0.24, -0.335, 0, 90, 180), WHITE) add("U", "wedge", V(0.05, 0.42, 0.24), cf(-0.12, 0.24, -0.335, 0, -90, 180), WHITE)
	K.collar(WHITE)
	add("U", "soft", V(0.13, 0.12, 0.08), cf(0, 0.36, -0.36), RED) add("U", "box", V(0.12, 0.34, 0.04), cf(0, 0.14, -0.365), RED, M.Fabric)
	for i = 0, 2 do add("U", "box", V(0.122, 0.035, 0.044), cf(0, 0.24 - i * 0.1, -0.365, 0, 0, 24), rgb(240, 200, 80), M.Fabric) end
	add("U", "band", V(1.016, 0.1, 0.696), cf(0, -0.42, 0), rgb(60, 66, 80), M.Fabric) K.cuffs(rgb(60, 66, 80))
	add("U", "soft", V(0.18, 0.2, 0.04), cf(-0.28, 0.1, -0.35), rgb(240, 200, 80), M.Fabric)
	rod("U", V(0.42, 0.46, -0.2), V(-0.5, -0.5, -0.28), 0.09, WOOD, M.Leather) rod("U", V(0.42, 0.46, 0.2), V(-0.5, -0.5, 0.28), 0.09, WOOD, M.Leather)
	add("P", "soft", V(0.24, 0.5, 0.6), cf(-0.62, -0.02, 0), WOOD, M.Leather) add("P", "box", V(0.03, 0.1, 0.1), cf(-0.745, 0, 0), BRASS, M.Metal)
	K.sole(rgb(60, 50, 46))
end
function S.skin_mac()
	local y = rgb(252, 202, 40)
	paint("top", y, M.SmoothPlastic) paint("hips", y, M.SmoothPlastic) paint("legs", rgb(70, 86, 128))
	add("P", "frustum", V(1.22, 0.62, 0.92), cf(0, -0.1, 0), y, M.SmoothPlastic)
	K.hood(0.8, y, M.SmoothPlastic, nil, 0, 0.02) add("H", "ring", V(1.24, 0.15, 1.2), cf(0, -0.1, -0.5, 90, 0, 0), rgb(255, 220, 96)) add("U", "disc", V(0.88, 0.2, 0.7), cf(0, 0.44, 0), y)
	add("U", "box", V(0.14, 0.94, 0.03), cf(0, -0.02, -0.35), rgb(255, 220, 96))
	for i = 0, 2 do add("U", "pill", V(0.07, 0.24, 0.07), cf(0, 0.26 - i * 0.28, -0.37, 0, 0, 90), rgb(120, 70, 40), M.Wood) end
	twin("P", "soft", V(0.28, 0.2, 0.06), cf(0.3, -0.06, -0.45, -14, 0, 0), rgb(255, 220, 96))
	K.boots(rgb(214, 44, 48), M.SmoothPlastic, rgb(255, 255, 255)) K.sole(WHITE)
	return { hair = false }
end
function S.skin_dungarees()
	local denim = rgb(66, 100, 160)
	paint("top", WHITE) paint("bottoms", denim) paint("feet", rgb(200, 60, 56), M.SmoothPlastic)
	for i = 0, 3 do add("U", "band", V(1.012, 0.09, 0.692), cf(0, 0.32 - i * 0.2, 0), RED, M.Fabric) end
	for i = -1, 1 do pair("UA", "disc", V(0.352, 0.07, 0.372), cf(0, i * 0.15, 0), RED, M.Fabric) pair("LA", "disc", V(0.332, 0.07, 0.352), cf(0, i * 0.14, 0), RED, M.Fabric) end
	add("U", "soft", V(0.72, 0.62, 0.1), cf(0, -0.16, -0.33), denim, M.Fabric) add("U", "band", V(1.03, 0.22, 0.71), cf(0, -0.4, 0), denim, M.Fabric)
	add("U", "soft", V(0.36, 0.26, 0.06), cf(0, -0.1, -0.39), rgb(84, 122, 186), M.Fabric)
	for _, x in { -1, 1 } do rope("U", { V(x * 0.28, 0.1, -0.37), V(x * 0.31, 0.42, -0.32), V(x * 0.29, 0.51, 0), V(x * 0.24, 0.42, 0.33), V(x * 0.1, -0.3, 0.36) }, 0.11, denim, M.Fabric) add("U", "button", V(0.14, 0.14, 0.06), cf(x * 0.28, 0.08, -0.4), BRASS, M.Metal) end
	K.turnups(rgb(150, 180, 220)) pair("UL", "soft", V(0.22, 0.24, 0.05), cf(0.02, -0.2, -0.23), rgb(226, 180, 90), M.Fabric)
	pair("F", "band", V(0.45, 0.08, 0.75), cf(0, -0.18, 0), WHITE) pair("F", "egg", V(0.3, 0.14, 0.2), cf(0, 0.04, -0.3), WHITE)
end
function S.skin_kit()
	local c, w = rgb(150, 26, 44), rgb(120, 190, 236)
	paint("vest", c) paint("short", w) paint("shorts", WHITE) paint("socks", c) paint("feet", BLACK, M.Leather)
	paint("forearms", K.tone(), M.SmoothPlastic) pair("UL", "egg", V(0.42, 0.32, 0.44), cf(0, -0.3, 0), K.tone())
	add("U", "band", V(1.016, 0.05, 0.696), cf(0, 0.34, 0), w, M.Fabric) add("U", "disc", V(0.6, 0.12, 0.5), cf(0, 0.47, 0), w, M.Fabric)
	for _, z in { -1, 1 } do local p = add("U", "box", V(z < 0 and 0.36 or 0.66, z < 0 and 0.36 or 0.62, 0.02), cf(z < 0 and 0.2 or 0, -0.04, z * 0.342), c, M.Fabric, { Transparency = 1 }) K.words(p, z < 0 and Enum.NormalId.Front or Enum.NormalId.Back, "32", WHITE) end
	add("U", "soft", V(0.16, 0.18, 0.04), cf(-0.28, 0.14, -0.35), BRASS)
	pair("LL", "disc", V(0.43, 0.1, 0.45), cf(0, 0.2, 0), w, M.Fabric) pair("UL", "disc", V(0.47, 0.06, 0.49), cf(0, -0.1, 0), c, M.Fabric)
	for i = -1, 1 do pair("F", "ball", V(0.09, 0.09, 0.09), cf(i * 0.11, -0.19, i * 0.2), WHITE) end
end
function S.skin_jumper()
	local g = rgb(58, 128, 84)
	paint("top", g) paint("bottoms", rgb(110, 82, 60)) paint("feet", rgb(84, 56, 40), M.Leather)
	add("U", "cushion", V(1.12, 1.06, 0.8), cf(0, -0.02, 0), g, M.Fabric) add("U", "disc", V(0.78, 0.2, 0.66), cf(0, 0.47, 0), rgb(236, 224, 196), M.Fabric)
	for i = 1, 12 do local a = i / 12 * 2 * pi add("U", "egg", V(0.13, 0.16, 0.1), cf(cos(a) * 0.52, -0.5, sin(a) * 0.36), rgb(236, 224, 196), M.Fabric) end
	pair("LA", "disc", V(0.42, 0.14, 0.44), cf(0, -0.2, 0), rgb(236, 224, 196), M.Fabric) pair("LA", "pill", V(0.38, 0.6, 0.4), cf(0, 0, 0), g, M.Fabric) pair("UA", "pill", V(0.4, 0.66, 0.42), cf(0, 0, 0), g, M.Fabric)
	-- a sheep. She tried her best
	add("U", "egg", V(0.42, 0.3, 0.12), cf(0.04, 0, -0.39), WHITE, M.Fabric) for i = 1, 8 do local a = i / 8 * 2 * pi add("U", "ball", V(0.13, 0.13, 0.13), cf(0.04 + cos(a) * 0.17, sin(a) * 0.1, -0.4), WHITE, M.Fabric) end
	add("U", "egg", V(0.16, 0.18, 0.1), cf(-0.2, 0.06, -0.43), BLACK, M.Fabric) for _, x in { -0.23, -0.17 } do add("U", "ball", V(0.04, 0.04, 0.04), cf(x, 0.09, -0.48), WHITE, M.Neon) end
	for _, x in { -0.08, 0.02, 0.1, 0.18 } do rod("U", V(x, -0.12, -0.4), V(x, -0.24, -0.4), 0.045, BLACK) end
	for _, y in { 0.28, -0.3 } do for i = -3, 3 do add("U", "box", V(0.07, 0.07, 0.03), cf(i * 0.12, y, -0.385, 0, 0, 45), WHITE, M.Fabric) end end
end
function S.skin_gown()
	local c, d = rgb(122, 30, 46), rgb(226, 178, 90)
	paint("top", c) paint("hips", c) paint("legs", rgb(236, 226, 204)) paint("feet", c)
	add("P", "frustum", V(1.24, 0.95, 0.96), cf(0, -0.3, 0), c, M.Fabric) add("P", "box", V(0.06, 0.85, 0.05), cf(0.04, -0.3, -0.42, -10, 0, 0), d, M.Fabric)
	add("U", "wedge", V(0.05, 0.5, 0.26), cf(0.13, 0.22, -0.335, 0, 90, 180), rgb(236, 226, 204)) add("U", "wedge", V(0.05, 0.5, 0.26), cf(-0.13, 0.22, -0.335, 0, -90, 180), rgb(236, 226, 204))
	for _, x in { -1, 1 } do rope("U", { V(x * 0.02, -0.06, -0.38), V(x * 0.29, 0.44, -0.3), V(x * 0.26, 0.5, 0.05), V(0, 0.48, 0.32) }, 0.13, d, M.Fabric) end
	K.belt(d) K.cuffs(d) for _, x in { -0.05, 0.08 } do rod("P", V(x, 0.12, -0.4), V(x * 2.2, -0.3, -0.5), 0.07, d, M.Fabric) add("P", "drop", V(0.12, 0.2, 0.12), cf(x * 2.2, -0.38, -0.5), d, M.Fabric) end
	add("P", "ball", V(0.17, 0.17, 0.17), cf(0, 0.12, -0.4), d, M.Fabric)
	pair("F", "egg", V(0.4, 0.2, 0.3), cf(0, 0.1, -0.16), rgb(236, 226, 204), M.Fabric)
	return { face = "sleepy" }
end
function S.skin_bobble()
	local c, w = rgb(200, 52, 60), WHITE
	paint("top", c) paint("bottoms", rgb(60, 70, 110)) paint("feet", rgb(130, 86, 52), M.Leather)
	add("U", "cushion", V(1.16, 1.02, 0.86), cf(0, 0, 0), c, M.SmoothPlastic) for i = -1, 1 do add("U", "band", V(1.17, 0.03, 0.84), cf(0, i * 0.26, 0), c:Lerp(BLACK, 0.3)) end
	pair("UA", "pill", V(0.46, 0.64, 0.48), cf(0, 0, 0), c) pair("LA", "pill", V(0.42, 0.56, 0.44), cf(0, 0.02, 0), c) pair("H", "egg", V(0.36, 0.38, 0.38), cf(0, 0, 0), rgb(80, 140, 90), M.Fabric)
	add("U", "box", V(0.05, 0.9, 0.04), cf(0, 0, -0.43), rgb(210, 210, 216), M.Metal)
	add("U", "disc", V(0.92, 0.26, 0.84), cf(0, 0.46, 0), w, M.Fabric) rod("U", V(-0.24, 0.42, -0.4), V(-0.28, -0.12, -0.46), 0.17, w, M.Fabric)
	K.hat(c, M.Fabric, 0.2, 0.66) add("H", "disc", V(1.44, 0.22, 1.42), cf(0, 0.3, 0.02), w, M.Fabric) for i = 1, 14 do local a = i / 14 * 2 * pi add("H", "box", V(0.1, 0.1, 0.05), cf(cos(a) * 0.62, 0.55, sin(a) * 0.62 + 0.02, 0, 0, 0) * CFrame.Angles(0, -a + pi / 2, 0) * CFrame.Angles(0, 0, pi / 4), w, M.Fabric) end
	move(cf(0, 0.84, 0.02), function(t, x) return A(rad(sin(t * 8) * (2 + x.speed)), 0, rad(cos(t * 7) * (2 + x.speed))) end, function() add("H", "ball", V(0.42, 0.42, 0.42), cf(0, 0.16, 0), w, M.Fabric) end)
	K.boots(rgb(130, 86, 52), M.Leather, w)
	return { hair = false }
end

---------------------------------------------------------------- UNCOMMON
function S.skin_chef()
	paint("top", WHITE) paint("bottoms", rgb(70, 74, 86)) paint("feet", BLACK, M.Leather)
	for _, x in { -0.16, 0.16 } do for i = 0, 2 do add("U", "egg", V(0.1, 0.1, 0.05), cf(x, 0.2 - i * 0.22, -0.345), rgb(40, 40, 48)) end end
	add("U", "box", V(0.02, 0.86, 0.02), cf(0.02, 0, -0.342), rgb(206, 206, 210)) K.cuffs(WHITE, M.SmoothPlastic)
	add("U", "disc", V(0.76, 0.16, 0.6), cf(0, 0.46, 0), RED, M.Fabric) add("U", "drop", V(0.22, 0.34, 0.1), cf(-0.08, 0.28, -0.36, 0, 0, -20), RED, M.Fabric) add("U", "drop", V(0.22, 0.34, 0.1), cf(0.08, 0.28, -0.36, 0, 0, 20), RED, M.Fabric)
	add("P", "soft", V(0.86, 0.8, 0.08), cf(0, -0.22, -0.37), WHITE, M.Fabric) add("P", "soft", V(0.4, 0.24, 0.05), cf(0, -0.1, -0.42), rgb(226, 226, 230), M.Fabric)
	rod("P", V(-0.36, 0.2, -0.4), V(-0.36, -0.36, -0.44), 0.07, WOOD, M.Wood) add("P", "egg", V(0.2, 0.26, 0.09), cf(-0.36, 0.28, -0.4), WOOD, M.Wood)
	for i = -2, 2 do pair("UL", "box", V(0.02, 0.66, 0.02), cf(i * 0.07, 0, -0.225), rgb(150, 154, 166)) end
	add("H", "disc", V(1.2, 0.34, 1.18), cf(0, 0.52, 0.02), WHITE, M.Fabric) for i = 1, 9 do local a = i / 9 * 2 * pi add("H", "ball", V(0.56, 0.56, 0.56), cf(cos(a) * 0.42, 0.88, sin(a) * 0.42 + 0.02), WHITE, M.Fabric) end add("H", "egg", V(1.1, 0.6, 1.1), cf(0, 1.0, 0.02), WHITE, M.Fabric)
	return { hair = 10 }
end
function S.skin_pirate()
	paint("top", WHITE) paint("bottoms", rgb(70, 50, 60)) paint("feet", BLACK, M.Leather)
	for i = -2, 2 do add("U", "band", V(1.012, 0.08, 0.692), cf(0, i * 0.17, 0), RED, M.Fabric) end for i = -1, 1 do pair("UA", "disc", V(0.352, 0.07, 0.372), cf(0, i * 0.15, 0), RED, M.Fabric) pair("LA", "disc", V(0.332, 0.07, 0.352), cf(0, i * 0.14, 0), RED, M.Fabric) end
	for _, x in { -1, 1 } do add("U", "soft", V(0.4, 0.98, 0.74), cf(x * 0.33, -0.02, 0), rgb(46, 40, 66), M.Fabric) add("U", "egg", V(0.08, 0.08, 0.05), cf(x * 0.2, 0.1, -0.38), BRASS, M.Metal) add("U", "egg", V(0.08, 0.08, 0.05), cf(x * 0.2, -0.14, -0.38), BRASS, M.Metal) end
	K.belt(BLACK, BRASS) add("P", "band", V(1.0, 0.16, 0.7), cf(0, -0.04, 0), RED, M.Fabric)
	K.hide("RLL") K.hide("RF") rod("RLL", V(0, 0.3, 0), V(0, -0.5, 0), 0.17, WOOD, M.Wood) add("RLL", "disc", V(0.4, 0.14, 0.42), cf(0, 0.22, 0), rgb(90, 60, 40), M.Leather) add("RLL", "disc", V(0.22, 0.07, 0.22), cf(0, -0.5, 0), BRASS, M.Metal)
	add("LLL", "disc", V(0.47, 0.34, 0.49), cf(0, -0.08, 0), BLACK, M.Leather)
	K.hat(RED, M.Fabric, 0.22, 0.52, 1.38) add("H", "disc", V(1.38, 0.13, 1.36), cf(0, 0.26, 0.02), RED, M.Fabric) for i = 1, 12 do local a = i * 2.4 local y = 0.32 + (i % 3) * 0.13 local q = 0.69 * math.sqrt(1 - ((y - 0.22) / 0.52) ^ 2) add("H", "ball", V(0.1, 0.1, 0.1), cf(cos(a) * q, y, sin(a) * q + 0.02), WHITE) end
	add("H", "ball", V(0.2, 0.2, 0.2), cf(0.52, 0.18, 0.44), RED, M.Fabric) for i = 1, 2 do move(cf(0.55, 0.16, 0.5), function(t, x) return A(rad(20 + x.speed * 3 + sin(t * 5 + i) * 7), 0, rad(i * 14 - 8)) end, function() add("H", "drop", V(0.18, 0.62, 0.07), cf(0, -0.3, 0, 0, 0, 180), RED, M.Fabric) end) end
	add("H", "egg", V(0.32, 0.3, 0.06), K.on(0.235, 0, 0.03), BLACK, M.Leather) add("H", "tube", V(1.33, 0.05, 1.29), cf(0, 0.1, 0, 0, 0, 18), BLACK, M.Leather) add("H", "ring", V(0.22, 0.05, 0.22), cf(-0.66, -0.2, 0.02, 0, 0, 90), BRASS, M.Metal)
	return { hair = false, face = "grin" }
end
function S.skin_detective()
	local c, d = rgb(186, 152, 106), rgb(140, 108, 72)
	paint("top", c) paint("hips", c) paint("legs", rgb(70, 62, 66)) paint("feet", rgb(66, 42, 32), M.Leather)
	add("P", "frustum", V(1.2, 0.78, 0.94), cf(0, -0.2, 0), c, M.Fabric) add("P", "box", V(0.03, 0.7, 0.03), cf(0.06, -0.2, -0.44, -8, 0, 0), d) K.belt(d, BRASS)
	for _, x in { -0.17, 0.17 } do for i = 0, 1 do add("U", "button", V(0.13, 0.13, 0.05), cf(x, 0.02 - i * 0.24, -0.35), rgb(70, 48, 34)) end end
	twin("U", "leaf", V(0.34, 0.6, 0.1), cf(0.26, 0.28, -0.33, 0, 0, 30), d, M.Fabric) add("U", "disc", V(0.84, 0.24, 0.7), cf(0, 0.46, 0.02), c, M.Fabric)
	add("U", "cape", V(1.5, 0.62, 0.86), cf(0, 0.22, 0.12), c, M.Fabric) K.cuffs(d) twin("P", "soft", V(0.26, 0.2, 0.06), cf(0.32, -0.1, -0.44, -10, 0, 0), d, M.Fabric)
	-- deerstalker
	K.hat(c, M.Fabric, 0.2, 0.62) add("H", "egg", V(0.98, 0.12, 0.62), cf(0, 0.28, -0.66, 12, 0, 0), d, M.Fabric) add("H", "egg", V(0.98, 0.12, 0.62), cf(0, 0.26, 0.7, -14, 0, 0), d, M.Fabric)
	twin("H", "egg", V(0.16, 0.66, 0.7), cf(0.6, 0.5, 0.02, 0, 0, -28), d, M.Fabric) add("H", "ball", V(0.16, 0.16, 0.16), cf(0, 0.84, 0.02), d, M.Fabric)
	add("H", "disc", V(1.425, 0.05, 1.405), cf(0, 0.32, 0.02), rgb(120, 60, 50), M.Fabric)
	add("RH", "ring", V(0.46, 0.06, 0.46), cf(0.02, -0.34, -0.12, 0, 0, 90), BRASS, M.Metal) add("RH", "cyl", V(0.03, 0.4, 0.4), cf(0.02, -0.34, -0.12), rgb(190, 226, 240), M.Glass, { Transparency = 0.5 }) rod("RH", V(0.02, -0.12, -0.04), V(0.02, 0.1, 0.04), 0.07, WOOD, M.Wood)
	return { hair = 10 }
end
function S.skin_fire()
	local c, y = rgb(52, 50, 60), rgb(232, 255, 70)
	paint("body", c) paint("feet", BLACK, M.SmoothPlastic)
	for _, e in { { "U", 1.016, 0.696, -0.1 }, { "U", 1.016, 0.696, -0.36 } } do add(e[1], "band", V(e[2], 0.12, e[3]), cf(0, e[4], 0), y, M.Neon, { Transparency = 0.15 }) add(e[1], "band", V(e[2] + 0.004, 0.04, e[3] + 0.004), cf(0, e[4], 0), rgb(220, 220, 226), M.Metal) end
	pair("LA", "disc", V(0.336, 0.1, 0.356), cf(0, 0, 0), y, M.Neon) pair("LL", "disc", V(0.416, 0.1, 0.436), cf(0, 0.06, 0), y, M.Neon)
	add("U", "box", V(0.06, 0.9, 0.03), cf(0, 0, -0.35), rgb(220, 220, 226), M.Metal) K.belt(rgb(200, 40, 40), BRASS) K.gloves(rgb(120, 82, 50), M.Leather) add("U", "disc", V(0.86, 0.2, 0.68), cf(0, 0.46, 0), c, M.Fabric) K.sole(rgb(180, 40, 40))
	local h = rgb(240, 196, 40)
	K.hat(h, nil, 0.18, 0.72, 1.46, { Reflectance = 0.06 }) add("H", "egg", V(1.66, 0.12, 1.86), cf(0, 0.22, 0.12, -6, 0, 0), h) add("H", "egg", V(0.2, 1.0, 1.5), cf(0, 0.42, 0.04), h) add("H", "soft", V(0.34, 0.4, 0.1), cf(0, 0.52, -0.62, -20, 0, 0), RED) add("H", "star", V(0.24, 0.24, 0.06), cf(0, 0.53, -0.68, -20, 0, 0), BRASS, M.Metal)
	add("H", "egg", V(1.12, 0.36, 0.1), cf(0, 0.3, -0.76, -20, 0, 0), rgb(200, 230, 245), M.Glass, { Transparency = 0.55 })
	return { hair = false }
end
function S.skin_caretaker()
	local c = rgb(120, 92, 62)
	paint("top", c) paint("hips", c) paint("legs", rgb(74, 74, 84)) paint("feet", rgb(50, 36, 30), M.Leather)
	add("P", "frustum", V(1.16, 0.74, 0.88), cf(0, -0.18, 0), c, M.Fabric) add("P", "box", V(0.03, 0.7, 0.03), cf(0, -0.18, -0.42, -7, 0, 0), rgb(84, 62, 42)) K.buttons(3, rgb(60, 44, 34), 0.02, 0.2)
	add("U", "wedge", V(0.05, 0.36, 0.2), cf(0.1, 0.28, -0.335, 0, 90, 180), WHITE) add("U", "wedge", V(0.05, 0.36, 0.2), cf(-0.1, 0.28, -0.335, 0, -90, 180), WHITE) twin("U", "leaf", V(0.24, 0.52, 0.08), cf(0.2, 0.28, -0.33, 0, 0, 24), rgb(96, 72, 48), M.Fabric) add("U", "box", V(0.1, 0.28, 0.04), cf(0, 0.22, -0.36), rgb(60, 90, 70), M.Fabric)
	twin("P", "soft", V(0.3, 0.26, 0.06), cf(0.3, -0.12, -0.41, -8, 0, 0), rgb(96, 72, 48), M.Fabric) add("U", "soft", V(0.24, 0.2, 0.05), cf(-0.28, 0.04, -0.35), rgb(96, 72, 48), M.Fabric) for i = 0, 2 do rod("U", V(-0.35 + i * 0.07, 0.08, -0.36), V(-0.35 + i * 0.07, 0.24, -0.36), 0.035, i == 1 and RED or rgb(230, 190, 80)) end
	add("P", "ring", V(0.3, 0.04, 0.3), cf(0.5, -0.02, -0.12, 0, 0, 90), rgb(180, 180, 190), M.Metal) for i = 1, 4 do move(cf(0.52, -0.14, -0.12), function(t, x) return A(rad(i * 22 - 55 + sin(t * 6 + i) * (3 + x.speed)), 0, 0) end, function() rod("P", V(0, 0, 0), V(0, -0.26, 0), 0.04, i % 2 == 0 and BRASS or rgb(180, 180, 190), M.Metal) add("P", "box", V(0.03, 0.07, 0.09), cf(0, -0.24, 0.05), i % 2 == 0 and BRASS or rgb(180, 180, 190), M.Metal) end) end
	-- flat cap and a moustache that isn't his
	add("H", "egg", V(1.46, 0.6, 1.5), cf(0, 0.42, 0.02, -8, 0, 0), rgb(96, 90, 84), M.Fabric) add("H", "egg", V(0.98, 0.1, 0.6), cf(0, 0.36, -0.68, 10, 0, 0), rgb(76, 72, 68), M.Fabric)
	twin("H", "drop", V(0.13, 0.32, 0.1), K.on(0.11, -0.2, 0.05) * A(0, 0, rad(-104)), rgb(220, 220, 224), M.Fabric)
	return { hair = 10 }
end
function S.skin_bee()
	local y, b = rgb(255, 200, 40), rgb(40, 34, 40)
	K.onesie(y, nil) paint("sleeves", b) paint("legs", b) paint("feet", b) K.gloves(b)
	add("U", "cushion", V(1.14, 1.14, 0.92), cf(0, -0.06, 0.04), y, M.Fabric) add("P", "cushion", V(1.08, 0.7, 0.88), cf(0, 0.06, 0.04), y, M.Fabric)
	for _, q in { 0.2, -0.16 } do add("U", "band", V(1.13, 0.17, 0.91), cf(0, q, 0.04), b, M.Fabric) end add("P", "band", V(1.09, 0.17, 0.89), cf(0, 0.06, 0.04), b, M.Fabric) add("P", "cone", V(0.26, 0.4, 0.26), cf(0, -0.1, 0.58, 110, 0, 0), b)
	for side = -1, 1, 2 do move(cf(side * 0.22, 0.2, 0.42), function(t, x) return A(0, rad(-side * (20 + sin(t * 40) * 16)), 0) end, function() add("U", "egg", V(0.86, 0.5, 0.04), cf(side * 0.46, 0.18, 0, 0, 0, side * 24), rgb(214, 240, 255), M.Glass, { Transparency = 0.35 }) add("U", "egg", V(0.6, 0.36, 0.04), cf(side * 0.36, -0.12, 0, 0, 0, side * -20), rgb(214, 240, 255), M.Glass, { Transparency = 0.35 }) end) end
	for side = -1, 1, 2 do move(cf(side * 0.24, 0.72, -0.12), function(t) return A(rad(sin(t * 5 + side) * 8), 0, rad(-side * 16)) end, function() rod("H", V(0, 0, 0), V(0, 0.36, -0.1), 0.05, b) add("H", "ball", V(0.15, 0.15, 0.15), cf(0, 0.4, -0.11), b) end) end
	return { hair = false }
end
function S.skin_ladybird()
	local c, b = rgb(214, 36, 40), rgb(34, 28, 34)
	K.onesie(b, nil) 
	for side = -1, 1, 2 do move(cf(0, 0.44, 0.26), function(t, x) return A(rad(math.min(x.speed, 14) * 1.2), rad(side * (2 + math.min(x.speed, 14) * 1.8)), rad(side * math.min(x.speed, 14))) end, function() add("U", "egg", V(0.78, 1.34, 0.72), cf(side * 0.3, -0.58, 0.16), c, nil, { Reflectance = 0.06 }) for _, d in { { 0.34, -0.3, 0.42 }, { 0.46, -0.66, 0.44 }, { 0.26, -0.94, 0.42 } } do add("U", "egg", V(0.22, 0.26, 0.14), cf(side * d[1], d[2], d[3]), b) end end) end
	for side = -1, 1, 2 do move(cf(side * 0.24, 0.72, -0.12), function(t) return A(rad(sin(t * 4 + side) * 8), 0, rad(-side * 18)) end, function() rod("H", V(0, 0, 0), V(0, 0.32, -0.1), 0.05, b) add("H", "ball", V(0.17, 0.17, 0.17), cf(0, 0.36, -0.11), c) end) end
	twin("H", "egg", V(0.26, 0.24, 0.1), cf(0.44, 0.52, -0.42, 40, -30, 0), WHITE, M.Fabric)
	return { hair = false }
end
function S.skin_frog()
	local g = rgb(104, 190, 76)
	K.onesie(g, rgb(224, 238, 170))
	for _, x in { -0.4, 0.4 } do add("H", "ball", V(0.5, 0.5, 0.5), cf(x, 0.66, -0.3), g, M.Fabric) add("H", "ball", V(0.36, 0.36, 0.36), cf(x, 0.7, -0.4), WHITE) add("H", "egg", V(0.18, 0.12, 0.08), cf(x, 0.7, -0.57), BLACK) end
	add("H", "smile", V(0.9, 0.16, 0.06), cf(0, 0.44, -0.67, -24, 0, 0), rgb(60, 120, 50)) for _, x in { -1, 1 } do pair("F", "ball", V(0.2, 0.18, 0.2), cf(x * 0.17, -0.06, -0.36), g:Lerp(WHITE, 0.2), M.Fabric) end pair("F", "ball", V(0.2, 0.18, 0.2), cf(0, -0.06, -0.42), g:Lerp(WHITE, 0.2), M.Fabric)
	for _, d in { { -0.3, 0.24 }, { 0.24, 0.1 }, { -0.1, -0.2 }, { 0.32, -0.3 } } do add("U", "egg", V(0.2, 0.2, 0.06), cf(d[1], d[2], 0.335), rgb(70, 150, 56), M.Fabric) end
	return { hair = false }
end
function S.skin_bunny()
	local w, p = rgb(250, 240, 244), rgb(255, 176, 200)
	K.onesie(w, p)
	for side = -1, 1, 2 do move(cf(side * 0.28, 0.66, 0.06), function(t, x) return A(rad(8 + x.speed * 2 + sin(t * 5 + side) * 4), 0, rad(-side * (12 + (side == 1 and 14 or 0) + sin(t * 2) * 3))) end, function() add("H", "egg", V(0.34, 1.16, 0.2), cf(0, 0.5, 0), w, M.Fabric) add("H", "egg", V(0.2, 0.9, 0.12), cf(0, 0.5, -0.07), p, M.Fabric) end) end
	add("P", "ball", V(0.44, 0.44, 0.44), cf(0, 0, 0.46), WHITE, M.Fabric) pair("F", "egg", V(0.26, 0.05, 0.22), cf(0, 0.17, -0.16), p, M.Fabric)
	return { hair = false }
end
return S
end
