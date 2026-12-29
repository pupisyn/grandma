-- ROOMS D: upstairs, the attics, the cellars and the dining room
return function(R)
local rooms, P, V, rgb, M = R.rooms, R.P, R.V, R.rgb, Enum.Material
local def, rad, A = P.def, math.rad, CFrame.Angles

---------------------------------------------------------------- a few special things
def("gauge", { 2.4, 5, 1.6 }, function(p) -- the steam gauge: a big dial on a stand of pipes
	p:b(0, 0, 0.2, 2.6, 0.3, 2, "iron") for s = -1, 1, 2 do p:c(s * 0.7, 0.3, 0.3, 0.2, 7.6, "copper") p:c(s * 0.7, 1.6, 0.3, 0.3, 0.3, "brass") p:c(s * 0.7, 5.4, 0.3, 0.3, 0.3, "brass") end p:cz(0, 3.2, 0, 1.45, 0.5, "brass") p:cz(0, 3.2, -0.28, 1.25, 0.1, "china", { n = "Face" }) for i = 0, 10 do local a = rad(-130 + i * 26) p:raw("Part", nil, V(0.07, i % 5 == 0 and 0.34 or 0.2, 0.04), CFrame.new(math.sin(a) * 1.02, 3.2 + math.cos(a) * 1.02, -0.35) * A(0, 0, -a), i > 7 and "redplastic" or "black", { shadow = false }) end p:rod(0, 3.2, -0.38, 0.62, 3.66, -0.38, 0.05, "redplastic", { n = "Needle" }) p:cz(0, 3.2, -0.4, 0.14, 0.12, "brass") p:cx(0, 0.9, 0.3, 0.2, 2.6, "copper") p:ring(1.6, 0.9, 0.3, 0.5, 0.06, "redpaint", 10, true)
end)
def("wireboard", false, function(p) -- where the cellar lights are wired up. y = middle
	p:b(0, -2.5, -0.1, 6, 5, 0.2, "oldplanks") for i = 0, 4 do local x, c = -2 + i, ({ rgb(180, 40, 36), rgb(216, 176, 60), rgb(60, 110, 160), rgb(70, 130, 80), rgb(226, 220, 206) })[i + 1] p:c(x, 1.3, -0.4, 0.22, 0.5, "china") p:c(x, -1.9, -0.4, 0.22, 0.5, "china") p:bend({ { x, 1.3, -0.4 }, { x + 0.12, 0.7, -0.5 }, { x - 0.1, 0.3, -0.62 } }, 0.07, "rubber", { col = c }) p:bend({ { x, -1.4, -0.4 }, { x - 0.14, -0.8, -0.5 }, { x + 0.1, -0.4, -0.64 } }, 0.07, "rubber", { col = c }) end for _, y in { 2.1, -2.2 } do p:cx(0, y, -0.3, 0.1, 6, "lead") end p:c(2.4, 2.1, -0.3, 0.1, 6, "lead") local l = p:b(0, 1.95, -0.24, 2.6, 0.5, 0.04, "paper") P.words(l, nil, "LIGHTS (cellar)", { px = 70, far = 30 })
end)
def("biglever", { 2.4, 3, 2.6 }, function(p) p:b(0, 0, 0, 2.6, 0.5, 2.8, "iron") for s = -1, 1, 2 do p:b(s * 0.8, 0.5, 0, 0.4, 2, 1.6, "iron") p:cx(s * 0.8, 2.4, 0, 0.5, 0.42, "brass") end p:bar(0, 2.3, 0, 0, 6, 1.4, 0.3, "iron", { n = "Arm" }) p:s(0, 6.2, 1.48, 0.8, "redplastic") p:cx(0, 2.4, 0, 0.2, 2, "steel") p:cx(1.12, 2.4, 0, 1.3, 0.08, "iron") p:cx(1.17, 2.4, 0, 0.9, 0.1, "brass") local l = p:b(0, 0.9, -1.4, 2, 0.8, 0.08, "brass") P.words(l, nil, "DROP", { px = 50, font = P.TITLE, far = 60 }) end)
def("ballrack", { 6, 3, 6 }, function(p) for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:leg(sx * 2.7, sz * 2.7, 2.7, 0.3, "mahog") end end p:b(0, 2.3, 0, 6, 0.4, 6, "mahog") p:b(0, 2.66, 0, 6.3, 0.2, 6.3, "dark") p:b(0, 2.84, 0, 5.6, 0.08, 5.6, "velvet") for s = -1, 1, 2 do p:cx(0, 3.1, s * 3, 0.08, 6.2, "brass") p:cz(s * 3, 3.1, 0, 0.08, 6.2, "brass") end for sx = -1, 1, 2 do for sz = -1, 1, 2 do p:c(sx * 3, 2.86, sz * 3, 0.1, 0.5, "brass") p:s(sx * 3, 3.4, sz * 3, 0.3, "brass") end end end)
-- a very long table laid for thirty-two. o.w long (x), o.d deep
def("feast", nil, function(p, o)
	local W, D, H = o.w or 61, o.d or 8.4, 3.2 local n = 6
	for i = 0, n do local x = -W / 2 + 1.6 + i * (W - 3.2) / n for s = -1, 1, 2 do p:leg(x, s * (D / 2 - 0.9), H - 0.3, 0.32, "dark") end p:b(x, 0.5, 0, 0.3, 0.3, D - 1.8, "dark") end p:b(0, 0.5, 0, W - 4, 0.3, 0.3, "dark")
	p:b(0, H - 0.34, 0, W, 0.34, D, "dark") p:b(0, H, 0, W + 0.3, 0.05, D + 0.3, "linen", { col = rgb(196, 186, 162) }) for s = -1, 1, 2 do p:b(0, H - 1.5, s * (D / 2 + 0.12), W + 0.26, 1.52, 0.06, "linen", { col = rgb(186, 176, 152) }) p:b(0, H - 1.64, s * (D / 2 + 0.13), W + 0.3, 0.2, 0.09, "lace", { col = rgb(170, 160, 140) }) p:b(s * (W / 2 + 0.12), H - 1.5, 0, 0.06, 1.52, D + 0.2, "linen", { col = rgb(186, 176, 152) }) end p:b(0, H + 0.03, 0, W - 1, 0.04, 1.8, "velvet")
	p.hitbox = { W, H, D }
end)

---------------------------------------------------------------- UPSTAIRS
function rooms.UL(b)
	b:clear()
	b:put("runner", 0, 0, -26, 90, { w = 7, len = 66 }) b:ceiling("chandelier", 0, -29, { drop = 3.4, r = 2.4, b = 0.9, range = 32 }) for _, x in { -25, 25 } do b:ceiling("pendant", x, -20, { drop = 3, b = 0.6, range = 24 }) end
	-- she's the same age in every one of them
	for i, x in { -11.6, -6.4, -1.2 } do b:wall("portrait", "N", x, { at = -14.3, gap = 0.04, y = 7.4, w = 3, h = 3.8, seed = 9, plate = ({ "1931", "1952", "1977" })[i], turn = 180 }) end for _, m in b.f:GetChildren() do if m.Name == "portrait" then m:PivotTo(CFrame.new(m.WorldPivot.Position) * A(0, 0, 0)) end end
	b:wall("signhang", "S", 7, { at = -14.3, gap = 0.04, y = 10.2, w = 4, h = 0.9, text = "PROJECTION" })
	for i, x in { -44, -38.6, -21, 21, 38.6, 44 } do b:wall("portrait", "S", x, { y = 8, seed = i * 4 + 50, w = 2.6, h = 3.2, wide = i > 3 and 56 or nil }) end
	-- little sitting places either side of the projection box
	b:put("sofa", -16.2, 0, -8, 90, { cloth = "greencloth" }) b:put("rug", -21, 0, -8, 0, { w = 8, d = 8, a = "rugblue" }) b:put("sidetable", -16, 0, -2.4) b:lamp("tablelamp", -16, 2.55, -2.4, 0, { b = 0.6, range = 14 }) b:put("fern", -24, 0, -1.8, 0, { big = 1.2 })
	b:put("roundtable", 20.4, 0, -7.4, 0, { r = 1.7, h = 2.8 }) b:put("armchair", 24.2, 0, -7.4, 90, { cloth = "tan" }) b:put("armchair", 16.8, 0, -7.4, -90, { cloth = "tan" }) b:put("rug", 20.4, 0, -7.4, 0, { w = 9, d = 8, a = "ruggreen" }) b:put("blocks", 20.4, 2.8, -7.4, 20, { words = { "Y", "O", "U", "R", "GO" } })
	-- along the windows
	for _, x in { -36, -18, 0, 18, 36 } do b:wall("curtains", "N", x, { w = 9.6, h = 11, y = 2, open = 0.17, cloth = "velvet" }) end for _, x in { -18, 18 } do b:wall("bench", "N", x, { w = 6.4 }) end b:wall("radiator", "N", 0, { n = 14, h = 2.4 }) b:wall("palm", "N", -9, {}) b:wall("palm", "N", 9, { seed = 3 }) b:wall("clocktall", "N", 27, {}) b:wall("glasscabinet", "N", -31.4 + 0.4, { gap = 1.8, seed = 4 })
	b:put("stool", -40.4, 0, -42.4, 0, { h = 1.7, seat = false }) b:spot("Loot1", -40.4, 2, -42.4) b:spot("Loot2", 19.6, 2.05, -42.3) b:words("W", -39.2, 10.4, 5, 1, "BOXES", {}) b:words("E", -39.2, 10.4, 5, 1, "COSTUMES", {}) b:put("sheeted", 31, 0, -2.6 - 9, 180, { of = "someone" })
	-- the projection box
	b:put("projector", 0, 0, -4, 180, { lit = false }) b:put("shelves", -12.4, 0, -7, -90, { w = 7, h = 7, d = 1.4, stuff = "tins", shelves = 4 }) b:put("reels", -9.4, 0, -12, 0, { n = 7 }) b:put("reels", -7.2, 0, -12.4, 30, { label = "BINGO NIGHT 1967" }) b:put("table", 11.6, 0, -4.6, 90, { w = 5, d = 2.2, h = 2.9 }) b:put("reels", 11.6, 2.9, -5.6, 0, { n = 2, label = "HER FAVOURITE" }) b:put("chair", 9, 0, -4.6, -90) b:put("suitcase", 12.4, 0, -11.6, 60) b:lamp("cagelamp", 0, 9.8, -8, 0, { b = 0.5, range = 15 })
end
function rooms.BX(b)
	b:clear()
	-- stacks of boxes to squeeze between
	b:wall("shelves", "W", -36, { w = 9, h = 8, stuff = "boxes" }) b:wall("shelves", "W", -24, { w = 9, h = 8, stuff = "boxes", seed = 5 })
	local r = Random.new(9) for i, q in { { -53, -29 }, { -50.6, -29.4 }, { -52, -25 }, { -58, -31 }, { -64.4, -16 }, { -67.4, -15 }, { -65.8, -12.4 }, { -54, -17 }, { -51.4, -16.2 } } do local h = 0 for j = 1, r:NextInteger(1, 3) do local s = r:NextNumber(1.9, 2.8) b:put("crate", q[1], h, q[2], r:NextNumber(-14, 14), { w = s, h = s * 0.8, d = s * 0.9, lid = true, wood = j % 2 == 0 and "pine" or "oldplanks" }) h += s * 0.8 end end
	b:put("pram", -56.6, 0, -8.6, 30, { doll = true }) b:put("trunk", -69.6, 0, -4 - 1.4, -90, { open = true }) b:put("sheeted", -61, 0, -37, 20, { of = "lamp" }) b:put("dollhouse", -57.6, 0, -41.4, 180) b:put("xmasbox", -53.6, 0, -33.6, 30, {}) b:put("suitcase", -61.6, 0, -13.6, 60, { label = "JOAN, 10" }) b:put("suitcase", -62.4, 0, -11, 80, { look = "bottle" }) b:put("easel", -66.6, 0, -28 + 1.6, -60, { text = "1 2 3 4 5\n... 30 31\n\n?" }) b:put("rockinghorse", -51.6, 0, -11, 200)
	b:put("crate", -69.8, 0, -42.2, 0, { w = 2.2, h = 1.6, d = 1.8, lid = true }) b:spot("Loot3", -69.8, 1.85, -42.2) b:put("cobweb", -71.4, 11.3, -43.2, 0, { s = 2.6 }) b:put("mask", -60, 8.2, -0.56, 0, {}) b:lamp("candle", -57.4, 0, -20.6, 0, { steady = true, range = 20 }) b:ceiling("cagelamp", -60, -24, { b = 0.4, range = 18, shadows = false })
end
function rooms.CO(b)
	b:clear()
	for i, z in { -31, -23, -14.6 } do b:put("coatrail", 60.4, 0, z, 0, { w = 11, seed = i * 6, h = 5.6, cloths = ({ { "velvet", "rose", "lace", "mustard" }, { "navy", "teal", "blackcloth", "greycloth" }, { "greencloth", "redcloth", "tweed", "lace" } })[i] }) end
	for i, q in { { -36, 7.4, 1.1 }, { -32.6, 5.6, 0.8 }, { -29.6, 7.8, 1 }, { -26, 6, 1.2 }, { -22, 7.6, 0.9 }, { -18.4, 5.8, 1 }, { -14.6, 7.4, 1.3 } } do b:wall("mask", "E", q[1], { y = q[2], s = q[3], wide = i == 7 and 1.2 or 0.6 }) end
	b:put("dummy", 51.6, 0, -30, -60, { dress = "yarn", head = "sack", sleeves = true }) b:put("dummy", 52, 0, -22, -90, { dress = "lace", veil = true }) b:put("dummy", 51.6, 0, -13.6, -110, { dress = "navy" }) b:wall("dresstable", "N", 60.5, { wig = true, wood = "white" }) b:put("stool", 60.5, 0, -40.2, 0, { pad = "rose" }) b:wall("wardrobebig", "N", 69 - 0.6, { mirror = true }) b:put("trunk", 53.4, 0, -36.4 + 1.4, 0, { open = true, wood = "navy" }) b:put("mirror", 71.44, 5, -7.6, 90, { w = 3, h = 7 }) b:put("throne", 55, 0, -7.6, -60)
	b:put("crate", 69.8, 0, -3, 0, { w = 2.2, h = 1.6, d = 1.8, lid = true }) b:spot("Loot4", 69.8, 1.85, -3) b:wall("signhang", "S", 57, { y = 8.4, w = 6, h = 1.4, text = "TRY ONE ON" }) for i = 0, 3 do b:put("hat", 57 + i * 2.2, 0, -10.4 + (i % 2) * 0.8, i * 50, { style = i % 3 + 1, cloth = ({ "navy", "rose", "mustard", "redcloth" })[i + 1] }) end
	b:ceiling("pendant", 60, -27, { drop = 1.8, b = 0.6, range = 22 }) b:ceiling("pendant", 60, -8, { drop = 1.8, b = 0.4, range = 16, shadows = false }) b:lamp("tablelamp", 62, 2.88, -42.4, 0, { b = 0.5, range = 12 })
end
local function beams(b, sign) for _, z in { 12, 35, 58 } do b:box("Beam", sign * 60.6, 9.4, z - 0.4, sign * 92, 10.2, z + 0.4, M.Wood, rgb(70, 48, 34), { CanCollide = false }) b:box("Beam", sign * 89.6, 0, z - 0.4, sign * 90.4, 10, z + 0.4, M.Wood, rgb(70, 48, 34)) end end
function rooms.AW(b)
	b:clear() beams(b, -1)
	b:put("gauge", -92, 0, 60.6, 180) b:spot("Dial", -92, 3.2, 59.8, 0) b:put("watertank", -84.6, 0, 64.4, 180) b:put("pipes", -76, 5, 69.4, 0, { w = 18 })
	-- a tea party under dust sheets
	b:put("rug", -76, 0, 22, 0, { w = 14, d = 12, a = "ruggreen" }) b:put("sheeted", -76, 0, 22, 0, { of = "table" }) b:put("sheeted", -80.8, 0, 22, -90, { of = "someone" }) b:put("sheeted", -71.4, 0, 22, 90, { of = "someone" }) b:put("sheeted", -74.4, 0, 26, 0, { of = "someone", scale = 0.7 }) b:put("sheeted", -78.4, 0, 18, 180, { of = "chair" }) b:put("sheeted", -66.6, 0, 27, 30, { of = "lamp" })
	b:put("brassbed", -104.6, 0, 24, 90, { quilt = "greycloth" }) b:put("trunk", -98, 0, 30.6, 40, {}) b:put("trunk", -100.6, 0, 46, -90, { open = true, wood = "navy" }) b:put("pram", -86, 0, 47, 120, {}) b:put("dollhouse", -97, 0, 14, -40) b:put("xmasbox", -72, 0, 52, 10, {}) b:put("xmasbox", -68.6, 0, 53, -20, { text = "XMAS 1931" }) b:put("rockingchair", -70, 0, 60, 200, { shawl = "greycloth" }) b:put("clocktall", -62.4, 0, 28, 90) b:put("easel", -84, 0, 8, 160, { text = "STEAM\nneedle must sit\non her number" }) b:put("mower", -103, 0, 58, 40) b:put("winerack", -61.8, 0, 52.6, 90)
	local r = Random.new(3) for i, q in { { -88, 34 }, { -85.6, 32 }, { -108, 40 }, { -106, 36 }, { -94, 6 }, { -74, 40 + 4.6 }, { -66, 6 + 2 } } do local h = 0 for j = 1, r:NextInteger(1, 2) do local s = r:NextNumber(1.8, 2.6) b:put("crate", q[1], h, q[2], r:NextNumber(-20, 20), { w = s, h = s * 0.8, d = s * 0.9, lid = true, wood = "oldplanks" }) h += s * 0.8 end end
	for i, q in { { -98.4, 4 }, { -98.4, 66 } } do b:put("crate", q[1], 0, q[2], 0, { w = 2.2, h = 1.6, d = 1.8, lid = true }) b:spot("Loot" .. (i + 4), q[1], 1.85, q[2]) end b:put("cobweb", -60.9, 11.2, 0.8, 90, { s = 3 })
	b:ceiling("cagelamp", -76, 30, { drop = 1.4, b = 0.6, range = 26 }) b:ceiling("cagelamp", -80, 56, { drop = 1.4, b = 0.5, range = 22, shadows = false }) b:lamp("candle", -95.4, 0, 54, 0, { steady = true, range = 18 })
end
function rooms.AE(b)
	b:clear() beams(b, 1)
	-- shelves of them, all looking at the door
	for i, z in { 12, 24 } do b:put("shelves", 88, 0, z, 90, { w = 10, h = 7, shelves = 3, gaps = 1, top = false }) for j = 0, 1 do for k = 0, 4 do b:put("doll", 87.9, 0.42 + j * 3.2, z - 4 + k * 2, 90, { seed = i * 20 + j * 5 + k, crack = (j + k) % 3 == 0, empty = (i + k) % 4 == 0, scale = 1.15 }) end end end
	for i, z in { 50, 60 } do b:put("bench", 78 + i * 0, 0, z, 90, { w = 8 }) for k = 0, 2 do b:put("doll", 77.7, 1.8, z - 2.6 + k * 2.6, 90, { seed = i * 31 + k, scale = 1.3, empty = k == 1 }) end end
	-- the dolls' tea party. One chair's free
	b:put("rug", 72, 0, 24, 0, { w = 13, d = 12, a = "rugcream", b = "rugred" }) b:put("roundtable", 72, 0, 24, 0, { r = 2, h = 2.4, cloth = "rose" }) b:put("teapot", 72, 2.46, 24, 0) b:put("cups", 72.9, 2.46, 24.6, 0, { n = 3 }) for i = 0, 3 do local a = i * math.pi / 2 + 0.6 local x, z = 72 + math.cos(a) * 3.6, 24 + math.sin(a) * 3.6 local yaw = math.deg(math.atan2(math.cos(a), math.sin(a))) b:put("stool", x, 0, z, yaw, { h = 1.3, seat = false }) if i < 3 then b:put("doll", x, 1.34, z, yaw, { seed = i + 60, scale = 1.9, crack = i == 1, dress = ({ "rose", "navy", "redcloth" })[i + 1] }) end end
	-- the big one, with her back to you
	b:put("rockingchair", 102, 0, 36, 90 + 180, { seat = false }) b:put("doll", 102, 1.95, 36, 90 + 180, { seed = 99, scale = 2.5, dress = "lace", empty = true })
	b:put("dollhouse", 98, 0, 50, 60) b:put("dollhouse", 95, 0, 8, -20) b:put("pram", 67, 0, 48, 200, { doll = true }) b:put("pram", 84, 0, 40, 40, { doll = true }) b:put("toybox", 64, 0, 34, -90) b:put("rockinghorse", 68, 0, 62, 160) b:put("trunk", 104, 0, 58, 60, { open = true }) b:put("easel", 82, 0, 6, 190, { text = "new friends\nIIII IIII IIII\nIIII IIII IIII I" }) b:put("sheeted", 92, 0, 62, 180, { of = "someone" }) b:put("bedkid", 104, 0, 18, -90, { quilt = "rose" }) for k = 0, 2 do b:put("doll", 101.8 + k * 1.8, 2.2, 18, -90, { seed = 70 + k }) end
	for i, q in { { 98.4, 4 }, { 98.4, 66 } } do b:put("crate", q[1], 0, q[2], 0, { w = 2.2, h = 1.6, d = 1.8, lid = true }) b:spot("Loot" .. (i + 6), q[1], 1.85, q[2]) end
	b:ceiling("cagelamp", 74, 24, { drop = 1.4, b = 0.6, range = 26 }) b:ceiling("cagelamp", 80, 54, { drop = 1.4, b = 0.4, range = 20, shadows = false }) b:lamp("nightlight", 96.4, 0, 30, 0, { steady = true, range = 18 })
end

---------------------------------------------------------------- THE CELLARS
function rooms.BO(b)
	b:clear()
	b:put("boiler", -93, 0, 133.4, 0, { flue = 6 }) b:put("coalheap", -81, 0, 106.6, 0) for s = -1, 1, 2 do b:box("Bunker", -81 + s * 4.4 - 0.2, 0, 103, -81 + s * 4.4 + 0.2, 2.2, 110, M.WoodPlanks, rgb(84, 62, 46)) end b:put("chute", -81, 9, 100.56, 180) b:spot("ChuteEnd", -80, 0, 112)
	b:put("pipes", -93, 11, 137.4, 0, { w = 40, runs = { { 0, 0.4, "rust" }, { 1.3, 0.24, "copper" } } }) b:put("pipes", -113.4, 9, 120, -90, { w = 30, runs = { { 0, 0.34, "rust" }, { -1.2, 0.2, "lead" } } })
	b:put("workbench", -97, 0, 102, 180) b:put("crate", -103.6, 0, 102, 0, { w = 2.4, h = 1.6, d = 2, lid = true }) b:spot("Loot1", -103.6, 1.85, 102) b:put("barrel", -75, 0, 127, 0) b:put("barrel", -75.2, 0, 129.2, 0, { s = 0.8 }) b:put("crate", -74.6, 0, 113 - 1, 0, { w = 2.2, h = 1.6, d = 2, lid = true }) b:spot("Loot2", -74.6, 1.85, 112) b:put("sack", -88.6, 0, 102, 0, { text = "COAL", look = "tweed" }) b:put("sack", -90.6, 0, 101.8, 20, { look = "tweed" })
	-- somebody small has been sleeping here
	b:put("rug", -106.6, 0, 134, 0, { w = 6, d = 5, a = "rugblue", plain = true }) b:put("sack", -108.6, 0, 135.6, 0) b:put("teddy", -106, 0.1, 135.4, 200, { button = true }) b:put("signhang", -106, 5, 137.4, 0, { w = 5, h = 1.4, text = "day 1 day 2 day 3\nIIII IIII IIII II", font = P.HAND, look = "card" })
	b:ceiling("cagelamp", -93, 118, { drop = 3, b = 0.6, range = 26 }) b:lamp("candle", -104.4, 0.1, 135, 0, { steady = true, range = 14 }) b:put("extinguisher", -86.4, 0, 137, 0)
end
function rooms.CC(b)
	b:clear()
	b:wall("wireboard", "S", -46, { y = 4, gap = 0.52 }) b:spot("Wires", -46, 4, 124.8, 180)
	b:put("pipes", -46, 10.2, 112.56, 180, { w = 50 }) b:wall("winerack", "S", -58.4, {}) b:wall("winerack", "S", -64, { seed = 4 }) b:wall("barrel", "N", -50.6, { s = 1.2, tap = true }) b:wall("barrel", "N", -47, { s = 1.2, tap = true }) b:wall("barrel", "N", -43.4, { s = 1.2, tap = true }) b:wall("sack", "N", -39.6, {}) b:put("crate", -22.8, 0, 113.8, 0, { w = 2.2, h = 1.6, d = 2, lid = true }) b:spot("Loot5", -22.8, 1.85, 113.8) b:put("crate", -27.4, 0, 124, 10, { w = 2.6, h = 2, d = 2, lid = true }) b:put("barrel", -30.8, 0, 124.2, 0) b:put("sack", -53, 0, 124.4, 0)
	b:put("signhang", -34.4 - 3.4, 7, 112.56, 180, { w = 5, h = 1, text = "PICKLES" }) b:put("cobweb", -20.9, 12.3, 112.9, -90, { s = 2.6 }) for i, q in { { -56, 118 }, { -36, 121 } } do b:box("Puddle", q[1] - 2, 0.01, q[2] - 1.4, q[1] + 2, 0.04, q[2] + 1.4, M.Glass, rgb(60, 70, 78), { Transparency = 0.35, Reflectance = 0.2, CanCollide = false, CastShadow = false }) end
	b:ceiling("cagelamp", -58, 119, { drop = 1, b = 0.5, range = 20 }) b:ceiling("cagelamp", -31, 119, { drop = 1, b = 0.4, range = 20 })
end
function rooms.PI(b)
	b:clear()
	-- rows and rows of jars. Don't look too closely
	for i, x in { -65, -56 } do b:wall("shelves", "N", x + (i == 1 and 1.4 or 1.2), { w = 7, h = 9, shelves = 5, stuff = "jars", fill = "leaf", seed = i, gaps = 0.05 }) end b:wall("shelves", "N", -36, { w = 9, h = 9, shelves = 5, stuff = "jars", fill = "greenglass", gaps = 0.05 }) b:wall("shelves", "N", -26.6 - 0.2, { w = 8, h = 9, shelves = 5, stuff = "jars", gaps = 0.05 })
	for i, q in { { -60, 100, 12 }, { -33, 99.4, 11 } } do for s = -1, 1, 2 do b:put("shelves", q[1], 0, q[2] + s * 0.8, s < 0 and 0 or 180, { w = q[3], h = 7.6, shelves = 4, stuff = "jars", seed = i * 7 + s, fill = ({ "jam", "amber", "leaf", "rose" })[i * 2 + (s > 0 and 0 or -1)], gaps = 0.06 }) end end
	for i, x in { -51.4, -46.6, -41.8 } do b:wall("barrel", "S", x, { s = 1.7, tap = true, gap = 2.5 }) end b:put("signhang", -46.6, 7.6, 111.4, 0, { w = 9, h = 1.4, text = "GRANDMA'S SPECIAL RESERVE" })
	b:put("stepladder", -51 - 1.6, 0, 91, 30) b:put("crate", -70, 0, 110, 0, { w = 2.4, h = 1.6, d = 2, lid = true }) b:spot("Loot3", -70, 1.85, 110) b:put("crate", -22.4, 0, 86.2 + 2.4, 0, { w = 2.2, h = 1.6, d = 2, lid = true }) b:spot("Loot4", -22.4, 1.85, 88.6) b:put("sack", -66.6, 0, 109.8, 0, { text = "SALT" }) b:put("mixingbowl", -70 + 1.4, 1.6, 110.2) b:put("table", -46.4, 0, 104.4, 0, { w = 5, d = 2.4, h = 2.9, wood = "pine" }) b:put("choppingboard", -47, 2.9, 104.4, 10) b:put("cakedome", -45, 2.9, 104.4, 0, { dome = true, cake = "bone" })
	b:ceiling("cagelamp", -46, 95, { drop = 1.4, b = 0.6, range = 28 }) b:lamp("candle", -44.4, 2.9, 104.8, 0, { steady = true, range = 12, h = 0.5 }) b:ceiling("cagelamp", -30, 107, { drop = 1.4, b = 0.4, range = 18, shadows = false })
end
function rooms.GT(b)
	b:clear()
	for _, x in { -67.5, -57.5, -47.5, -37.5, -22.4 } do for _, z in { { 126.5, 127.3 }, { 140.7, 141.5 } } do b:box("Rib", x - 0.6, 0, z[1], x + 0.6, 12, z[2], M.Brick, rgb(104, 88, 76)) end b:box("Rib", x - 0.6, 11.2, 127.3, x + 0.6, 12, 140.7, M.Brick, rgb(104, 88, 76), { CanCollide = false }) end
	b:put("pipes", -46, 4.6, 126.56, 180, { w = 50, runs = { { 0, 0.5, "rust" }, { 1.8, 0.36, "yellowpaint" }, { -1.8, 0.24, "lead" } } }) b:put("pipes", -52, 9.4, 141.4, 0, { w = 38, runs = { { 0, 0.4, "yellowpaint" } } })
	b:put("barrel", -70, 0, 128.6 + 1.6, 0) b:put("crate", -70, 0, 139.6, 0, { w = 2.4, h = 1.6, d = 2, lid = true }) b:spot("Loot6", -70, 1.85, 139.6) b:put("crate", -43, 0, 139.4, 12, { w = 2.6, h = 2, d = 2, lid = true }) b:put("coalheap", -52.4, 0, 138.6, 0, { n = 18 }) b:put("signhang", -40, 7, 141.4, 0, { w = 7, h = 1.6, text = "GAS! NO FLAMES\n(she smells it)", look = "yellowpaint", col = rgb(30, 24, 20) }) b:put("mask", -62.6, 7.4, 141.4, 0, { wide = 1.1 }) b:put("signhang", -22.4 - 9.6, 10, 141.4, 0, { w = 1, h = 0.5, text = "OUT" })
	b:ceiling("cagelamp", -40, 134, { drop = 0.8, b = 0.4, range = 22 }) b:lamp("candle", -65, 0, 129.4, 0, { steady = true, range = 16 })
end
function rooms.CG(b)
	b:clear()
	-- the cell, x 4..22, z 96.5..110
	b:put("bars", 13, 0, 110.2, 0, { w = 18, h = 9 }) b:put("bars", 4, 0, 103.4, 90, { w = 13.4, h = 9 }) b:put("bars", 22, 0, 103.4, 90, { w = 13.4, h = 9 }) for i = 0, 9 do b:box("RoofBar", 4 + i * 2, 8.86, 96.6, 4.14 + i * 2, 9, 110.2, P.K.rust[1], P.K.rust[2], { CastShadow = i % 2 == 0 }) end b:box("RoofBar", 4, 8.7, 103, 22, 8.9, 103.4, P.K.iron[1], P.K.iron[2])
	local lock = P.make("safe", CFrame.new(R.O + V(5.4, b.y + 2.4, 110.5)) * A(0, math.pi, 0), b.f, { solid = false, scale = 0.42 }) lock.Name = "Lock" for i = 0, 5 do b:put("yarnball", 4.7 + (i % 3) * 0.55, 2.2 + math.floor(i / 3) * 0.6, 110.6 + (i % 2) * 0.2, i * 50, { d = 0.62 }) end b:spot("CageLock", 5, 3, 110.4, 180) b:shows("CageLock", lock)
	b:put("rug", 17, 0, 106, 0, { w = 6, d = 5, a = "tweed", plain = true }) b:put("sack", 18.6, 0, 107.4, 0) b:put("mopbucket", 20, 0, 99, 0) b:put("knitting", 14.6, 0, 99.4) b:put("yarnball", 16, 0, 101.4, 30, { tail = true }) b:put("yarnball", 13, 0, 101, 200, { tail = true }) b:put("signhang", 13, 5, 96.56, 180, { w = 8, h = 2.4, text = "IIII IIII IIII IIII IIII IIII I\nMabel Pike, 1931 to\nnow", font = P.HAND, look = "stone", col = rgb(226, 220, 206) })
	-- the rest of the room
	b:wall("shelves", "E", 122, { w = 11, h = 7, stuff = "mix", shelves = 4 }) b:put("table", -11, 0, 106, 90, { w = 8, d = 3.4, h = 3, wood = "oldplanks" }) b:put("spools", -11, 3, 108.6, 90) b:put("papers", -11, 3, 105.6, 0, { n = 7 }) b:lamp("candle", -11, 3, 103.6, 0, { steady = true, range = 14 }) b:put("rockingchair", -7.4, 0, 106, 90 + 180, { shawl = "yarn" }) b:put("crate", -16.6, 0, 139.4, 0, { w = 3, h = 2.4, d = 2.4, lid = true }) b:put("crate", 20.6, 0, 114, 0, { w = 2.2, h = 1.6, d = 2, lid = true }) b:spot("Loot7", 20.6, 1.85, 114) b:put("crate", 16.4, 0, 139.8, 0, { w = 2.2, h = 1.6, d = 2, lid = true }) b:spot("Loot8", 16.4, 1.85, 139.8) b:put("barrel", 12.6, 0, 140, 0) b:put("sack", -12.6, 0, 140, 0) b:wall("honours", "N", -9, { y = 6.6, w = 9, h = 6, px = 40, gap = 0.52, text = "KEPT\n\n1 2 3 4 5 6 7 8\n9 10 11 12 13 14 15\n16 17 18 19 20 21\n22 23 24 25 26 27\n28 29 30 31\n(32)" })
	for i, z in { 126.6, 131.4 } do b:put("dummy", -17.4, 0, z, -90, { s = 0.7, dress = i == 1 and "yarn" or "greycloth", head = "sack" }) end
	b:ceiling("cagelamp", 2, 120, { drop = 2.4, b = 0.6, range = 28 }) b:ceiling("cagelamp", 13, 103, { drop = 5, b = 0.3, range = 14, shadows = false })
end

---------------------------------------------------------------- GRANDMA'S DINING ROOM
function rooms.DN(b)
	local props = b.area.Props
	b:clear()
	for _, c in props:GetChildren() do if c.Name:find("^FamilyChair") or c.Name == "EmptyChair" or c.Name == "DiningTable" or c.Name == "GreatCage" or c.Name == "CageChain" or c.Name == "SocketStand" then c:Destroy() end end
	-- the ceiling, with a brick shaft over the cage
	for _, s in b.home.Shell:GetChildren() do if s.Name == "Ceiling" then s:Destroy() end end
	local cm, cc = M.Rock, rgb(60, 52, 52) local shell = b.home.Shell
	for _, q in { { -86, 4, -27, 60 }, { -13, 4, 14, 60 }, { -27, 4, -13, 37 }, { -27, 51, -13, 60 } } do b:box("Ceiling", q[1], 17.5, q[2], q[3], 18, q[4], cm, cc, nil, shell) end
	for _, q in { { -27.5, 36.5, -27, 51.5 }, { -13, 36.5, -12.5, 51.5 }, { -27, 36.5, -13, 37 }, { -27, 51, -13, 51.5 } } do b:box("ShaftWall", q[1], 17.4, q[2], q[3], 34, q[4], M.Brick, rgb(74, 58, 54), nil, shell) end b:box("ShaftTop", -27.5, 34, 36.5, -12.5, 34.5, 51.5, cm, cc, nil, shell)
	-- the fire
	b:put("grandfireplace", -84.0, 0, 22, -90, { name = "GreatFireplace" })
	-- the table, laid for thirty-two
	b:put("rug", -39.6, 0, 22, 0, { w = 70, d = 22, a = "rugred", b = "ruggold" }) b:put("feast", -39.6, 0, 22, 0, { w = 59, d = 8.4 })
	local function chair(name, x, z, yaw, attr) local m = b:put("diningchair", x, 0, z, yaw, { attr = attr, into = props }) m.Name = name return m end
	for i = 1, 31 do local near = i <= 16 local k = near and i - 1 or i - 17 local x = near and -67.2 + k * 3.68 or -65.4 + k * 3.68 chair("FamilyChair" .. i, x, near and 27.3 or 16.7, near and 0 or 180, { Guest = i }) b:put("place", x, 3.24, near and 25 or 19, near and 180 or 0, { kind = i, card = i % 2 == 0 and tostring(i) or nil }) end
	chair("EmptyChair", -7.4, 22, 90, { For = "32" }) b:put("place", -11.6, 3.24, 22, 90 + 180, { kind = 3, card = "YOU" }) b:spot("Chair32", -4.6, 0, 22, { -40, 22 })
	b:put("throne", -72.6, 0, 22, -90, {}) b:put("place", -67.6 - 0.2, 3.24, 22, -90 + 180, { kind = 0 }) b:spot("GrandmaStart", -74, 0, 22, { 0, 22 })
	for i = 0, 5 do local x = -62 + i * 9 b:put(i % 2 == 0 and "bigpie" or "cakedome", x, 3.28, 22, 0, { dome = false }) b:lamp("candle", x + 4.5, 3.28, 22, 0, { steady = true, h = 1.2, range = 16, glow = i % 2 == 0 }) b:lamp("candle", x + 3.7, 3.28, 22.4, 0, { steady = true, h = 0.7, glow = false }) end
	-- the children, in frames, in order
	for i = 1, 15 do b:wall("portrait", "N", -67 + (i - 1) * 5.2, { y = i % 2 == 0 and 9.6 or 7.4, w = 2, h = 2.5, photo = true, young = true, noeyes = i > 11, seed = 100 + i, gap = 0.52 }) end for i = 1, 9 do b:wall("portrait", "S", -38 + (i - 1) * 5.6, { y = i % 2 == 0 and 9.6 or 7.4, w = 2, h = 2.5, photo = true, young = true, seed = 140 + i, gap = 0.52 }) end for i = 1, 4 do b:wall("portrait", "S", -81 + (i - 1) * 6.4, { y = 8, w = 2, h = 2.5, photo = true, young = true, seed = 160 + i, gap = 0.52 }) end
	b:put("blackboard", -46, 12.6, 49.8, 0, { w = 0.1, h = 0.1, solid = false }):Destroy()
	-- the great cage, up in its shaft
	local cage = P.make("greatcage", CFrame.new(R.O + V(-20, b.y + 15, 44)), props, { r = 5, h = 9.5 }) cage.Name = "GreatCage" cage:SetAttribute("Down", CFrame.new(R.O + V(-20, b.y + 0.05, 44)))
	for _, q in { { -26, 38 }, { -14, 38 }, { -26, 50 }, { -14, 50 } } do b:put("yarnball", q[1], 17.2, q[2], 0, { d = 0.1 }):Destroy() end
	for i = 0, 7 do b:box("Mark", -20 + math.cos(i * 0.785) * 5 - 0.7, 0.02, 44 + math.sin(i * 0.785) * 5 - 0.7, -20 + math.cos(i * 0.785) * 5 + 0.7, 0.06, 44 + math.sin(i * 0.785) * 5 + 0.7, M.Metal, rgb(150, 110, 60), { CanCollide = false, CastShadow = false, Shape = Enum.PartType.Block }) end b:spot("Centre", -20, 0, 44)
	b:put("biglever", -38, 0, 44, -60) b:spot("CageLever", -38, 2.6, 44)
	-- where you load it: a desk of five sockets with pipes running up into the shaft
	b:box("SocketDesk", -10.6, 0, 49.6, 1.4, 2.5, 51.9, M.Wood, P.K.mahog[2]) b:box("SocketTop", -11, 2.5, 49.2, 1.8, 2.76, 52.3, M.Wood, P.K.dark[2]) local pen = P.pen("Pipes", CFrame.new(R.O + V(0, b.y, 0))) for i = 0, 4 do local x = -9 + i * 2.2 pen:bend({ { x, 2.7, 51.6 }, { x, 9 + i * 0.9, 51.6 }, { x - 3 + i * -1.0, 12.4 + i * 0.7, 51 }, { -14.4, 15 + i * 0.4, 48.6 - i * 1.2 } }, 0.24, i % 2 == 0 and "brass" or "copper") end pen.m.Parent = b.f b:put("signhang", -4.6, 4.4, 59.4, 0, { w = 8, h = 2, text = "LOAD IN ORDER\nTHEN DROP", look = "yellowpaint", col = rgb(60, 16, 14) }) b:spot("Cage", -4.6, 0, 46.6, 180)
	b:put("ballrack", 9, 0, 26, 0) b:spot("BallRack", 9, 3, 26)
	-- the pot, the dumb waiter, bits round the edges
	b:put("cauldron", -79, 0, 50, 0) b:spot("Cauldron", -79, 3, 50) b:wall("dumbwaiter", "N", -79, {}) b:spot("Dumbwaiter", -79, 0, 7.8, 0)
	for _, q in { { -60, 7 }, { -28, 7 }, { 4, 7 }, { -66, 56 }, { -30, 56 }, { 5, 38 } } do b:lamp("candelabra", q[1], 0, q[2], 0, { steady = true, range = 20 }) end
	b:put("sideboard", -20, 0, 6, 180, { wood = "dark" }) b:put("bigpie", -21.6, 3.26, 6, 0) b:put("urn", -18.4, 3.26, 6.2, 180) b:put("cups", -20, 3.26, 5.8, 0) b:put("sideboard", -44, 0, 6, 180, { wood = "dark" }) b:put("sandwiches", -44, 3.26, 6, 0) b:put("dresser", -10, 0, 6, 180, { wood = "dark" }) b:put("clocktall", -52, 0, 5.8, 180, { wood = "dark" }) b:put("glasscabinet", -68.4 + 0.4, 0, 5.9, 180, {}) b:put("shoes", -58, 0, 58.6, 0, { w = 9, n = 8 })
	for i, q in { { -84, 6.4 }, { 11.8, 6 }, { -83.6, 57.6 }, { 12, 52 }, { -61.6 + 8, 58 } } do b:put("crate", q[1], 0, q[2], 0, { w = 2.2, h = 1.6, d = 1.8, lid = true, wood = "oldplanks" }) b:spot("Loot" .. i, q[1], 1.85, q[2]) end b:spot("Patrol4", -44, 0, 10.6)
	for _, x in { -62, -39.6, -17 } do b:lamp("chandelier", x, 17.4, 22, 0, { drop = 2.6, r = 2.8, n = 8, steady = true, b = 0.9, range = 30, col = rgb(255, 166, 92), shadows = x == -39.6 }) end
	for _, i in { 1, 2, 3, 4, 5 } do local s = props:FindFirstChild("Socket" .. i) if s then s.Position = R.O + V(-9 + (i - 1) * 2.2, b.y + 2.9, 50.4) end end
end
end
