-- ROOMS A: foyer, cloakroom, toilets, office, nursery, library, corridors
return function(R)
local rooms, P, V, rgb, M = R.rooms, R.P, R.V, R.rgb, Enum.Material
local TILE = { M.CeramicTiles, rgb(196, 206, 198) }

---------------------------------------------------------------- THE FOYER
function rooms.FO(b)
	b:clear()
	-- the way in
	b:put("mat", 0, 0, -41.3, 0, { w = 8, d = 3.6, text = "WIPE YOUR FEET" }) b:put("runner", 0, 0, -25, 0, { w = 6, len = 27 })
	for s = -1, 1, 2 do b:wall("palm", "N", s * 8.4, { seed = 4 + s }) b:walllamp("sconce", "N", s * 8.4, { y = 8.2, b = 0.6, range = 15 }) end
	b:wall("umbrellas", "N", -10.4, {}) b:put("hatstand", 9.6, 0, -39.6, 30, { cloth = "navy" })
	-- the front desk, dead ahead as you come in
	local desk = b:put("frontdesk", 0, 0, -6.8, 0)
	b:put("openbook", 0, 3.34, -7.1, 180) b:put("deskbell", 2.1, 3.34, -7.4, 0) b:put("telephone", -3.7, 3.34, -6.7, 14) b:put("wireless", 4.9, 3.34, -6.4, -8) b:put("sweetjar", 3.3, 3.34, -6.1, 0) b:put("vase", -5.4, 3.34, -6.6, 0) b:put("papers", -2.2, 3.34, -6.0, 20, { n = 5 })
	b:lamp("bankerlamp", -1.7, 3.34, -6.3, 0, { b = 0.8, range = 12 }) b:put("stool", 0.9, 0, -3.3, 0, { h = 2.2, seat = false })
	b:spot("SignIn", 0, 3.55, -7.2, 180) b:spot("Desk", 0, 0, -3.1, 0) b:spot("Radio", 4.9, 3.9, -6.6, 0) b:shows("SignIn", desk) b:shows("Desk", desk)
	b:wall("keyrack", "S", 0, { y = 5.1, w = 9.6, h = 4.2 }) b:words("S", 0, 10.9, 13, 1.7, "ST MORWEN'S VILLAGE HALL", { look = "bottle", col = rgb(222, 184, 100), edge = "brass" }) b:wall("clockwall", "S", 0, { y = 13.6, r = 1.25, hour = 7, min = 31 })
	-- sitting and waiting, on the left
	b:put("rug", -24.6, 0, -26.4, 0, { w = 15, d = 11.5 }) b:put("sofa", -24.6, 0, -20.6, 0, { cloth = "bottle", cushion = "greencloth" }) b:put("armchair", -30.4, 0, -26.8, -90, { cloth = "oxblood" }) b:put("armchair", -18.8, 0, -27.2, 90, { cloth = "oxblood", throw = "lace" })
	b:put("table", -24.6, 0, -26.8, 0, { w = 5, d = 2.6, h = 1.8, wood = "mahog" }) b:put("papers", -26, 1.8, -26.8, 0, { n = 4 }) b:put("teapot", -24.6, 1.8, -27.2, 30) b:put("cups", -24.7, 1.8, -26.2, 0, { n = 3 }) b:spot("Loot7", -23, 2.1, -26.8)
	b:lamp("floorlamp", -31.2, 0, -21, 0, { b = 0.8, range = 15 }) b:put("fern", -19.4, 0, -20.4, 0, { big = 1.15 })
	-- the other side: posters, prizes, a goldfish
	b:put("rug", 22, 0, -25, 0, { w = 14, d = 10, a = "ruggreen", c = "rugred" }) b:put("raffle", 22, 0, -26.5, 180) b:put("leaflets", 13.2, 0, -40.9, 180) b:wall("fishtank", "N", 33, {})
	b:put("easel", 9.4, 0, -13.6, 18, { text = "TONIGHT!\nGRAND BINGO\neyes down 7.31\n\nlast bus: 7.15" })
	b:put("armchair", 31.4, 0, -20.4, 60, { cloth = "tan" }) b:put("sidetable", 32.6, 0, -24.4, 0) b:lamp("tablelamp", 32.6, 2.55, -24.4, 0, { b = 0.6, range = 11 })
	for _, x in { -26, -14, 14, 26 } do if x ~= 14 then b:wall("radiator", "N", x, { n = 13, h = 2.4 }) end b:wall("curtains", "N", x, { w = 9.6, h = 10.4, y = 2.4, open = 0.17, cloth = "velvet", pelmet = true }) end
	-- the back wall
	b:wall("clocktall", "S", 23.2, {}) b:wall("notice", "S", 30.2, { y = 7.6, w = 7.4, h = 4.2, seed = 3, notes = { "BINGO\nevery Friday\nEVERY Friday", "LOST:\none ginger cat\nanswers to\nSweetpea", "KNITTING CIRCLE\nbring your\nown hair", "HAVE YOU\nSEEN PETER?\naged 9", "Hall for hire\n(not cellar)", "WANTED\nsmall helpers\nfor Grandma" } }) b:wall("bench", "S", 30.2, { w = 6.4 })
	b:wall("glasscabinet", "S", -25, {}) b:wall("portrait", "S", -25, { y = 11.2, seed = 21, w = 3, h = 3.6, wide = 54 }) b:wall("bench", "S", -32, { w = 5 }) b:wall("coatrail", "S", -32, { y = 0, wall = true, w = 5.4, n = 4, h = 6.2, from = 90 })
	-- up the side of each staircase: Grandma, and Grandma, and Grandma
	for i, q in { { -30.4, 8.2, 3.2, 4 }, { -25.2, 6.6, 2.6, 3.4 }, { -20.6, 5, 2, 2.6 } } do b:wall("portrait", "W", q[1], { at = -36.1, gap = 0.06, y = q[2], w = q[3], h = q[4], seed = i * 5, plate = ({ "MABEL 1931", "MABEL 1952", "MABEL 1977" })[i] }) end
	b:spot("MapSpot", 33.4, 3.4, -28, { 36, -28 }) local mapBoard = b.area.Props:FindFirstChild("MapBoard") if mapBoard then b:shows("MapSpot", mapBoard) end
	b:words("E", -28, 11.2, 8, 1.1, "WHERE ARE YOU?", { at = 36.1, gap = 0.06 }) b:put("tannoy", 8.6, 13.4, -0.62, 0)
	-- light
	b:ceiling("chandelier", 0, -24, { drop = 2.4, n = 8, r = 2.8, b = 1.1, range = 36 }) b:ceiling("pendant", -24, -24, { drop = 2.6, b = 0.9, range = 32, shade = "enamel" }) b:ceiling("pendant", 24, -24, { drop = 2.6, b = 0.9, range = 32, shade = "enamel" })
end

---------------------------------------------------------------- THE CLOAKROOM: aisles of wet coats
function rooms.CL(b)
	b:clear()
	b:wall("coatrail", "W", -33.6, { wall = true, w = 11, h = 5.8, from = 1, seed = 2 }) b:wall("coatrail", "W", -10.6, { wall = true, w = 15, h = 5.8, from = 12, seed = 5 }) b:wall("coatrail", "E", -17.4, { wall = true, w = 17, h = 5.8, from = 26, seed = 9 })
	for i, z in { -33.4, -11.8 } do b:put("coatrail", -60, 0, z, 90, { w = i == 1 and 9.6 or 8.6, seed = i * 3, h = 5.6 }) end
	b:wall("crate", "N", -60.4, { w = 5.4, h = 1.8, d = 2.2, lid = true, wood = "oldplanks" }) b:put("signhang", -60.4, 1.1, -40.86, 180, { w = 3.6, h = 0.8, text = "LOST PROPERTY" }) b:spot("Battery1", -59.2, 2.1, -42) b:put("teddy", -61.8, 1.8, -42, 200, { button = true }) b:wall("curtains", "N", -60.5, { w = 8.6, h = 10, y = 2.6, open = 0.18, cloth = "navy" })
	b:put("sidetable", -50.2, 0, -37, 0) b:spot("Torch1", -50.2, 2.8, -37) b:put("crate", -70.1, 0, -41.8, -90, { w = 2, h = 1.7, d = 2, lid = true }) b:spot("Torch2", -70.1, 1.95, -41.8)
	b:wall("bench", "S", -56.8, { w = 5.4, wood = "pine" }) b:spot("Loot8", -55.4, 2.05, -1.9) b:wall("mirror", "S", -57, { y = 7, w = 2.6, h = 3.4 })
	b:put("shoes", -70.4, 0, -33.6, -90, { w = 10, n = 9 }) b:put("shoes", -70.4, 0, -10.6, -90, { w = 13, n = 11, seed = 8 }) b:put("umbrellas", -49.9, 0, -25.6, 0)
	b:words("E", -36, 8.4, 5, 2, "COATS LEFT HERE\nWILL BE KEPT", {}) b:words("W", -22.2, 10.2, 5, 1, "TOILETS", {}) b:put("mat", -66, 0, -2.2, 0, { w = 5, d = 2.6, text = "MIND YOUR HEAD" }) b:put("suitcase", -53.4, 0, -30, 20, { label = "PETER, 9" })
	b:ceiling("pendant", -60, -22, { drop = 3, b = 0.8, range = 25 })
end

---------------------------------------------------------------- THE TOILETS: a lobby, the ladies on one side, the gents on the other
function rooms.TO(b)
	b:clear()
	local mat, col = TILE[1], TILE[2]
	b:inner("z", -29, -84, -72.5, 12, mat, col, { { -81, -76.4, 8.6 } }) b:inner("z", -15, -84, -72.5, 12, mat, col, { { -81, -76.4, 8.6 } }) b:inner("x", -84, -29.25, -14.75, 12, mat, col) b:inner("z", -22, -113.5, -84.25, 12, mat, col)
	-- signs over the doorways
	b:put("signhang", -78.7, 10, -28.72, 180, { w = 5, h = 1.3, text = "LADIES", look = "rose", col = rgb(70, 24, 40) }) b:put("signhang", -78.7, 10, -15.28, 0, { w = 5, h = 1.3, text = "GENTS", look = "navy", col = rgb(232, 226, 206) })
	-- the lobby
	b:put("scales", -82.1, 0, -22, -90) b:put("fern", -82.8, 0, -27.4, 0) b:put("bin", -73.8, 0, -27.6, 0) b:put("signhang", -73.0, 6.6, -17.2, 90, { w = 3, h = 2.2, text = "NOW WASH\nYOUR HANDS\n(we count them)" }) b:put("mopbucket", -82.7, 0, -16.7, 40) b:put("rollertowel", -73.02, 5.4, -28, 90)
	b:lamp("pendant", -78, 11.5, -22, 0, { drop = 2, b = 0.7, range = 17, shade = "enamel" })
end
function rooms.LO(b)
	b:clear()
	for i = 0, 3 do b:put("cubicle", -110.8 + i * 5, 0, -40.5, 180, { w = 5, d = 6, look = "pinkpaint", open = ({ 62, 14, 78, 20 })[i + 1], last = i == 0, busy = i == 1, words = ({ "Vera woz ere\n1950", "DON'T EAT\nTHE STEW", "31 GONE\n1 TO GO", nil })[i + 1] }) end
	for i = 0, 2 do b:put("basin", -91 - i * 7, 0, -23.35, 0, { frame = "brass" }) end b:spot("Basin1", -91, 3.4, -23.7, 180) b:spot("Basin2", -98, 3.4, -23.7, 180)
	b:wall("dresstable", "E", -34.6, { wood = "white", wig = true }) b:put("stool", -76.4, 0, -34.6, 0, { pad = "rose" }) b:put("sidetable", -88.4, 0, -42.3, 0) b:spot("Loot9", -88.4, 2.8, -42.3) b:put("bin", -87, 0, -23.4, 0, { look = "rose" }) b:put("rollertowel", -86.4, 5.4, -22.32, 0) b:wall("radiator", "W", -31.5, { n = 11, h = 2.4 }) b:put("fern", -112.6, 0, -24, 0) b:put("vase", -73.9, 2.9, -36, 0)
	b:lamp("pendant", -99, 11.5, -32, 0, { drop = 2, b = 0.7, range = 24, shade = "enamel" }) b:lamp("pendant", -78, 11.5, -37, 0, { drop = 2, b = 0.5, range = 16, shade = "enamel" })
end
function rooms.GE(b)
	b:clear()
	for i = 0, 1 do b:put("cubicle", -110.8 + i * 5, 0, -18.7, 180, { w = 5, d = 6, look = "teal", open = i == 0 and 74 or 24, last = i == 0, words = i == 0 and "she counts\nat night" or nil }) end
	for i = 0, 3 do b:wall("urinal", "S", -99 + i * 3.2, { gap = 1.12 }) end
	for i = 0, 1 do b:put("basin", -91 - i * 7, 0, -20.65, 180, {}) end b:spot("Basin3", -91, 3.4, -20.3, 0) b:spot("Basin4", -98, 3.4, -20.3, 0) b:put("rollertowel", -86.4, 5.4, -21.68, 180) b:put("bin", -87, 0, -20.7, 0)
	b:wall("bench", "E", -7.4, { w = 5, wood = "pine" }) b:spot("Loot10", -73.9, 2.05, -5.8) b:wall("signhang", "S", -78.6, { y = 7, w = 5, h = 2, text = "PLEASE LEAVE THIS ROOM\nAS YOU ENTERED IT:\nALIVE" }) b:put("mopbucket", -112.4, 0, -2.4, 10)
	b:lamp("pendant", -97, 11.5, -10, 0, { drop = 2, b = 0.7, range = 22, shade = "enamel" }) b:lamp("pendant", -78, 11.5, -7, 0, { drop = 2, b = 0.4, range = 14, shade = "enamel" })
end

---------------------------------------------------------------- THE OFFICE
function rooms.OF(b)
	b:clear()
	b:put("rug", 60, 0, -27, 0, { w = 12, d = 9, a = "rugblue", c = "rugred" }) b:put("desk", 60, 0, -31.4, 180) b:put("swivelchair", 60, 0, -34.6, 180) b:put("typewriter", 60.2, 3.08, -31.8, 180) b:put("telephone", 57.8, 3.08, -31, 200) b:put("papers", 58.7, 3.08, -30.4, 0, { n = 9 }) b:lamp("bankerlamp", 62.5, 3.08, -32, 180, { b = 0.8, range = 12 }) b:spot("Inhaler1", 61.7, 3.4, -30.6)
	for i = 0, 2 do b:wall("filing", "E", -42.4 + i * 1.86, { open = i == 1 and 2 or nil, labels = ({ { "A to F", "G to M", "N to S", "KEPT" }, { "1931", "1950", "1967", "1977" }, { "bus", "teas", "keys", "children" } })[i + 1] }) end
	b:wall("drawers", "E", -34.4, { wood = "oak" }) b:spot("Torch3", 70.3, 3.65, -34.4) b:wall("safe", "N", 54.4, {}) b:spot("Battery4", 54.4, 3.3, -42) b:wall("radiator", "N", 60.5, { n = 12, h = 2.4 }) b:wall("curtains", "N", 60.5, { w = 8.4, h = 10, y = 2.6, open = 0.18, cloth = "tweed" })
	-- Whitlock has been working something out
	local board = b:wall("notice", "W", -16.4, { y = 7.8, w = 10, h = 5.4, seed = 6, notes = { "EDIE MARSH\nlast seen\n1934", "TOM SAYLE\n1941", "VERA PIKE\n1950", "31 chairs.\nWHY 32?", "PETER COE\n1967", "it's ALWAYS\nthe last bus", "SUE BELL\n1977", "she doesn't\nget OLDER" } }) for _, q in { { -3.4, 1.2, -1.2, -1.2 }, { -1.2, -1.2, 1.2, 1.2 }, { 1.2, 1.2, 3.6, -1.1 }, { -3.6, -1.2, 1.2, -1.2 } } do local a, c = V(q[1], q[2], -0.3), V(q[3], q[4], -0.3) local s = Instance.new("Part") s.Name, s.Anchored, s.CanCollide, s.CanQuery, s.CastShadow, s.Material, s.Color, s.Size, s.CFrame = "RedString", true, false, false, false, M.Fabric, rgb(190, 30, 40), V(0.05, 0.05, (a - c).Magnitude), board.WorldPivot * CFrame.lookAt((a + c) / 2, c) s.Parent = board end
	b:wall("sideboard", "W", -16.4, { wood = "oak", runner = false }) b:put("teapot", 50, 3.25, -18.4, 40) b:put("cups", 50.1, 3.25, -17, 90, { n = 3 }) b:put("records", 50, 3.25, -14.2, -90) b:spot("Loot16", 50, 3.5, -15.7)
	b:wall("bookcase", "S", 56, { w = 6, h = 9.4 }) b:wall("bookcase", "E", -13, { w = 6, h = 9.4, seed = 12, gaps = 0.25 }) b:put("hatstand", 50.4, 0, -9.4, 0, { cloth = "greycloth" }) b:put("chair", 66.8, 0, -17.6, 100) b:put("bin", 56, 0, -34.2, 0, { full = true }) b:put("globe", 69.8, 0, -28.6, 0) b:put("broom", 61.3, 0, -1.2, 0) b:words("E", -13, 11.4, 5, 1, "MR A. WHITLOCK", {})
	b:ceiling("pendant", 60, -20, { drop = 3, b = 0.8, range = 26 })
end

---------------------------------------------------------------- THE NURSERY: four little beds and one big chair
function rooms.NU(b)
	b:clear()
	b:put("rug", 93, 0, -22, 0, { w = 17, d = 13, a = "rugblue", b = "rugcream", c = "rugred" })
	for i, q in { { "W", -33.4, "navy", "rose" }, { "W", -10, "greencloth", "linen" }, { "E", -33.4, "redcloth", "linen" }, { "E", -10, "mustard", "navy" } } do
		local west = q[1] == "W" local x = west and 76.3 or 109.7
		b:put("bedkid", x, 0, q[2], west and -90 or 90, { quilt = q[3], quilt2 = q[4], teddy = i % 2 == 1 })
		b:spot("Lie" .. i, west and 76.6 or 109.4, 2.45, q[2], west and { 114, q[2] } or { 72, q[2] }) b:spot("Bed" .. i, west and 81.8 or 104.2, 0, q[2], west and { 72, q[2] } or { 114, q[2] })
		b:put("signhang", west and 72.66 or 113.34, 6, q[2], west and -90 or 90, { w = 2.6, h = 0.7, text = ({ "TOM", "EDIE", "PETER", "(YOU)" })[i], font = P.HAND })
	end
	b:put("rockingchair", 93, 0, -22, 0, { shawl = "lace", pad = "rose", name = "GrandmaChair" }) b:spot("NightChair", 93, 0, -22, 0) b:put("knitting", 95.6, 0, -23, 0) b:put("yarnball", 90.4, 0, -20.6, 0, { tail = true })
	b:put("roundtable", 92, 0, -35.6, 0, { r = 1.7, h = 2.2, cloth = "lace", trim = "rose" }) b:put("cups", 92, 2.26, -35.5, 0, { n = 4 }) b:spot("Cocoa", 92, 2.7, -35.6, 180) for i = 0, 3 do local a = i * math.pi / 2 + 0.78 b:put("stool", 92 + math.cos(a) * 2.7, 0, -35.6 + math.sin(a) * 2.7, 0, { h = 1.4, pad = "bluepaint", wood = "pine" }) end
	b:wall("drawers", "N", 92, { wood = "duckegg", open = true }) b:lamp("nightlight", 92, 3.42, -42.4, 0, { steady = true, b = 0.5, range = 16 }) b:put("doll", 90.8, 3.38, -42.3, 170, { seed = 4 }) b:put("doll", 93.2, 3.38, -42.3, 190, { seed = 9, crack = true })
	b:wall("toybox", "N", 100, {}) b:wall("dollhouse", "S", 89, {}) b:put("rockinghorse", 97.4, 0, -6.4, 24) b:put("trainset", 86, 0, -14.2, 0) b:put("blocks", 95.6, 0, -14.6, 20, { words = { "S", "T", "A", "Y" } }) b:put("top", 99.6, 0, -16, 0) b:put("easel", 101.4, 0, -25.4, 62, {}) b:wall("bookcase", "S", 81.4, { w = 5, h = 4.4, wood = "white", shelves = 3 }) b:put("abacus", 80.4, 4.7, -1.5, 0) b:put("teddy", 82.6, 4.66, -1.5, 0, { look = "greycloth" })
	b:wall("heightchart", "W", -28.6, {}) b:put("sidetable", 111.4, 0, -3.4, 0) b:spot("Battery5", 111.4, 2.8, -3.4) b:put("stool", 111.4, 0, -41.4, 0, { h = 1.7, seat = false }) b:spot("Loot17", 111.4, 2.0, -41.4) b:put("sidetable", 75, 0, -4.4, 0) b:lamp("tablelamp", 75, 2.55, -4.4, 0, { b = 0.6, range = 15, shade = "mustard" })
	b:put("mobile", 77.6, 12.5, -33.4, 0, { drop = 4.6 }) b:put("mobile", 108.4, 12.5, -10, 0, { drop = 4.6 })
	for _, z in { -32, -14 } do b:wall("curtains", "E", z, { w = 9, h = 9, y = 2.4, open = 0.16, cloth = "duckegg" }) end for _, x in { 84, 100 } do b:wall("curtains", "N", x, { w = 9, h = 9, y = 2.4, open = 0.16, cloth = "duckegg" }) end b:wall("radiator", "N", 84, { n = 12, h = 2.4 }) b:wall("portrait", "S", 97.6, { y = 8.4, seed = 31, wide = 56 }) b:words("W", -22.2, 10.6, 6, 1, "SLEEP TIGHT", { font = P.HAND })
	b:ceiling("pendant", 93, -22, { drop = 2, b = 0.6, range = 28, shade = "duckegg" })
end

---------------------------------------------------------------- THE LIBRARY
function rooms.LI(b)
	b:clear()
	for i, z in { 18.9, 27 } do b:wall("bookcase", "W", z, { w = 7.6, h = 10.4, seed = i }) end for i, x in { 82.4, 90, 97.6 } do b:wall("bookcase", "N", x, { w = 7.2, h = 10.4, seed = i + 4 }) end for i, x in { 78.4, 86.2, 104.2 } do b:wall("bookcase", "S", x, { w = 7.2, h = 10.4, seed = i + 9 }) end
	for i, z in { 18.2, 26.4 } do for s = -1, 1, 2 do b:put("bookcase", 83.6 + s * 0.7, 0, z, s * -90, { w = 7.8, h = 6.2, seed = i * 5 + s, gaps = 0.16 }) end end -- the row down the middle: read it from either side
	b:put("rug", 100, 0, 18.4, 0, { w = 15, d = 13 }) b:put("table", 100, 0, 18.4, 0, { w = 8, d = 4, h = 3, wood = "mahog" }) for s = -1, 1, 2 do b:put("chair", 100 + s * 2, 0, 21.4, 0) b:put("chair", 100 + s * 2, 0, 15.4, 180) b:lamp("bankerlamp", 100 + s * 2.6, 3, 18.4, 90, { b = 0.7, range = 12 }) end b:put("openbook", 98.8, 3, 17.6, 0, { text = "WHAT SHE EATS\n\n1. numbers\n2. names\n3. the littlest\nfirst" }) b:put("papers", 101.4, 3, 19.2, 0) b:spot("Inhaler2", 100.4, 3.3, 17.3)
	b:wall("fireplace", "S", 95.2, {}) b:put("mantel", 95.2, 4.86, 40.7, 0, { w = 6.4 }) b:put("armchair", 91.4, 0, 34.8, 150, { cloth = "bottle" }) b:put("armchair", 99, 0, 34.8, 210, { cloth = "bottle", throw = "tweed" }) b:put("rug", 95.2, 0, 35.4, 0, { w = 9, d = 5.4, a = "ruggreen" }) b:put("sidetable", 95.2, 0, 33.4, 0) b:put("teapot", 95.2, 2.55, 33.4, 0) b:wall("portrait", "S", 95.2, { y = 9.8, w = 3.6, h = 4.4, seed = 8, plate = "THE FOUNDER" })
	b:put("globe", 109.6, 0, 11.4, 0) b:put("ladder", 87.4, 0, 38.4, 0, { h = 9, lean = -9 }) b:put("sidetable", 111.2, 0, 39.4, 0) b:spot("Torch4", 111.2, 2.8, 39.4) b:put("stool", 111.4, 0, 3, 0, { h = 1.7, seat = false }) b:spot("Loot18", 111.4, 2.0, 3) b:spot("Patrol14", 91, 0, 25) b:put("clocktall", 112.1, 0, 20, 90) b:put("reels", 111.6, 0, 36, 0)
	for _, z in { 10.5, 28.5 } do b:wall("curtains", "E", z, { w = 9.8, h = 10, y = 2.4, open = 0.17, cloth = "bottle", pelmet = true }) end b:wall("radiator", "E", 28.5, { n = 13, h = 2.4 })
	b:ceiling("pendant", 96, 13, { drop = 2.6, b = 0.9, range = 30 }) b:ceiling("pendant", 95, 31, { drop = 2.6, b = 0.9, range = 28 })
end

---------------------------------------------------------------- THE TWO LONG CORRIDORS
local function corridor(b, w)
	b:clear()
	local mid = (b.x1 + b.x2) / 2 local east = w == "E" local out, inn = east and "E" or "W", east and "W" or "E"
	b:put("runner", mid, 0, 63, 0, { w = 5, len = 123 })
	for i, z in { 8, 20, 40, 52, 64, 74, 92, 100, 114 } do b:wall("portrait", inn, z, { y = 8.4, seed = i * 3 + (east and 40 or 0), w = i % 3 == 0 and 3 or 2.3, h = i % 3 == 0 and 3.8 or 3, wide = i > 5 and 56 or nil }) end
	b:walllamp("sconce", inn, 14, { y = 8.6 }) b:walllamp("sconce", inn, 46, { y = 8.6 }) b:walllamp("sconce", inn, 96, { y = 8.6 })
	for _, z in { 14, 58, 104 } do b:ceiling("pendant", mid, z, { drop = 3.2, b = 0.7, range = 24, shadows = false }) end
	b:put("tannoy", east and 71.4 or -71.4, 12, 48, east and 90 or -90)
end
function rooms.WC(b)
	corridor(b, "W")
	b:wall("bench", "W", 50, { w = 7 }) b:wall("radiator", "W", 58.4, { n = 13 }) b:wall("sideboard", "W", 68, {}) b:put("vase", -70.4, 3.26, 66, 0) b:put("telephone", -70.5, 3.26, 68.6, -90) b:put("photoframe", -70.6, 3.26, 70.2, -80, { seed = 12, young = true }) b:wall("leaflets", "W", 78.4, {}) b:wall("notice", "W", 102, { y = 7.2, w = 6, h = 3.6, notes = { "FIRE DRILL\nstay seated", "Kitchen rota:\nGrandma\nGrandma\nGrandma", "DO NOT\nRUN", "she can\nhear running" } }) b:wall("bench", "W", 102, { w = 6 })
	b:wall("firebucket", "E", 22, { y = 1.4 }) b:wall("radiator", "E", 46, { n = 12 }) b:wall("glasscabinet", "E", 62, { stuff = "china" }) b:wall("fern", "E", 71, { big = 1.1 }) b:wall("umbrellas", "E", 37, {}) b:put("crate", -70, 0, 121.6, 0, { w = 2.4, h = 1.6, d = 2.2, lid = true }) b:spot("Loot15", -70, 1.85, 121.6)
	b:words("W", 10.7, 10.4, 5, 1, "KITCHEN", {}) b:words("W", 38.7, 10.4, 5, 1, "KITCHEN", {}) b:words("W", 92.7, 10.4, 5, 1, "STORES", {}) b:words("E", 30, 11.2, 7, 1.2, "BINGO HALL", {}) b:words("E", 82, 11.2, 7, 1.2, "BINGO HALL", {}) b:words("E", 106.7, 10.4, 5, 1, "DRESSING ROOM", {})
end
function rooms.EC(b)
	corridor(b, "E")
	b:wall("radiator", "E", 22.6, { n = 13 }) b:wall("portrait", "E", 22.6, { y = 8.6, w = 3, h = 3.8, seed = 77, wide = 58 }) b:wall("sideboard", "E", 45, {}) b:put("birdcage", 65 + 5.2, 0, 52.6, 90, { bird = false }) b:put("tablelamp", 70.4, 3.26, 47, 0, { lit = false }) b:put("teapot", 70.4, 3.26, 44.6, 0) b:put("doll", 70.5, 3.24, 42.8, 90, { crack = true, seed = 2 })
	b:wall("codedial", "E", 68.4, { y = 4.0 }) b:spot("GrandmaDoor", 70.9, 4, 68.4, -90) b:wall("bench", "E", 76, { w = 7 }) b:wall("dresser", "E", 88, { wood = "mahog" }) b:wall("clocktall", "E", 97, {}) b:wall("radiator", "E", 110, { n = 13 }) b:wall("fern", "E", 119, { big = 1.2, dead = true })
	b:wall("bench", "W", 42, { w = 6 }) b:wall("glasscabinet", "W", 58, { stuff = "china", seed = 3 }) b:wall("firebucket", "W", 70.4, { y = 1.4 }) b:wall("umbrellas", "W", 21, {})
	b:words("E", 10.7, 10.4, 5, 1, "LIBRARY", {}) b:words("E", 34.7, 10.4, 5, 1, "LIBRARY", {}) b:words("E", 63.7, 10.4, 5.6, 1, "PRIVATE", {}) b:words("W", 30, 11.2, 7, 1.2, "BINGO HALL", {}) b:words("W", 82, 11.2, 7, 1.2, "BINGO HALL", {}) b:words("W", 106.7, 10.4, 5, 1, "PROPS", {})
	for i = 0, 2 do b:put("yarnball", 63 + i * 1.7, 0, 60 + i * 1.3, i * 40, { tail = i == 0 }) end
end
end
