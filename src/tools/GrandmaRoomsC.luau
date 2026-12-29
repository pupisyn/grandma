-- ROOMS C: kitchen, pantry, store room, laundry, and Grandma's own rooms
return function(R)
local rooms, P, V, rgb, M = R.rooms, R.P, R.V, R.rgb, Enum.Material

function rooms.KI(b)
	b:clear()
	-- under the windows: cupboards, sink, more cupboards, then the range
	b:wall("counter", "W", 6.2, { w = 5.4 }) b:wall("sink", "W", 12, {}) b:wall("counter", "W", 21.2, { w = 13, drawers = true }) b:wall("range", "W", 33.8, { flue = 9.6 }) b:wall("counter", "W", 41.4, { w = 6.6 })
	b:put("kettle", -111.7, 3.62, 35.5, 90) b:spot("Kettle", -110.6, 3.8, 35.4, 90) b:put("breadbin", -112, 3.12, 5.6, -90) b:put("teapot", -111.8, 3.12, 17, 0) b:put("cups", -111.9, 3.12, 19.4, 90) b:put("cakedome", -111.8, 3.12, 24.4) b:put("mixingbowl", -111.8, 3.12, 41.4) b:put("choppingboard", -111.8, 3.12, 43.4, 80)
	for _, z in { 12, 26 } do b:wall("curtains", "W", z, { w = 8.8, h = 9, y = 3.4, open = 0.14, cloth = "mustard" }) end b:put("hanging", -110.6, 11, 19, 90, { w = 9, of = "herbs", n = 7, up = 2.6 })
	-- the big table in the middle
	b:put("table", -93, 0, 23, 0, { w = 11, d = 5.4, h = 3, wood = "pine" }) b:spot("Jars", -93, 3.2, 23) b:put("sack", -86, 0, 27.2, 20, { text = "FLOUR" }) b:put("sack", -84.2, 0, 26.4, -10, { text = "SUGAR", look = "tweed" }) b:put("buns", -97.2, 3, 23.6) b:put("knitting", -99.6, 0, 27, 0) for _, q in { { -96, 19.4 }, { -90, 19.4 }, { -96, 26.6 } } do b:put("stool", q[1], 0, q[2], 0, { h = 1.9 }) end
	b:put("potrack", -93, 13.5, 23, 0, { w = 9, d = 3, drop = 4.6, n = 13 })
	-- along the front wall: the dumb waiter, the fridge, a dresser full of plates
	b:wall("dumbwaiter", "N", -79, {}) b:spot("KitchenDumbwaiter", -79, 0, 3.4, 180) b:wall("fridge", "N", -85.4, {}) b:wall("dresser", "N", -92.4, {}) b:wall("crate", "N", -98.2, { w = 2.6, h = 1.6, d = 2, of = "bread", ofcol = rgb(150, 110, 70), d2 = 1 }) b:wall("clockwall", "N", -88.7, { y = 9.6, r = 1.1, hour = 3, min = 7 }) b:put("crate", -111.8, 0, 2.2, 0, { w = 2.4, h = 1.7, d = 2, lid = true }) b:spot("Loot11", -111.8, 1.95, 2.2) b:put("bin", -76, 0, 1.6, 0)
	-- the hatch through to the corridor, and a shelf of cups under it
	b:wall("counter", "E", 24, { w = 12, h = 3, look = "cream" }) b:put("cups", -74, 3.02, 20.4, 90) b:put("cups", -74, 3.02, 27, 90) b:put("deskbell", -73.6, 3.02, 23.8) b:put("sandwiches", -74.2, 3.02, 24.8, 90)
	-- the back wall: cupboards and THE jar
	b:wall("counter", "S", -96, { w = 13, drawers = true }) b:wall("wallunit", "S", -98.4, { w = 7, h = 2.8, y = 7 }) b:put("sweetjar", -91.6, 3.12, 44, 0) b:spot("Butterscotch", -91.6, 3.8, 43.8, 180) b:spot("Torch6", -100.6, 3.4, 44) b:put("cakedome", -95.2, 3.12, 44, 0, { dome = false, cake = "walnut" }) b:put("telephone", -88.6 - 1.2, 3.12, 44, 0) b:wall("blackboard", "S", -92.4, { y = 8.4, w = 4, h = 3.4, text = "TO DO\n\nstew\nstew\nmore salt\nchildren" })
	b:put("mopbucket", -76.2, 0, 33.6, 0) b:put("broom", -86.6, 0, 45.2, 0) b:wall("fern", "S", -86.6 + 0, {}) b:spot("Patrol9", -85, 0, 14)
	b:ceiling("pendant", -83, 16, { drop = 3, b = 0.8, range = 26, shade = "cream" }) b:ceiling("pendant", -102, 33, { drop = 3, b = 0.8, range = 26, shade = "cream" }) b:ceiling("pendant", -102, 10, { drop = 3, b = 0.6, range = 22, shade = "cream", shadows = false })
end

function rooms.PA(b)
	b:clear()
	for i, x in { -105.6, -95.4 } do b:wall("shelves", "N", x, { w = 9.6, h = 8, stuff = ({ "tins", "jars" })[i], shelves = 5, gaps = 0.08 }) end
	b:wall("shelves", "S", -110.2, { w = 5.6, h = 8, stuff = "tins", shelves = 5 }) b:wall("shelves", "S", -98, { w = 9.4, h = 8, stuff = "mix", shelves = 5 })
	-- the tall shelf with the biscuits on top
	b:wall("shelves", "S", -104.6, { w = 3.6, h = 9.4, stuff = "tins", shelves = 5, gaps = 0.3, wood = "oak" }) b:put("signhang", -104.6, 9.9, 67.5, 0, { w = 3, h = 0.7, text = "GROWN-UPS ONLY" }) b:spot("BiscuitShelf", -104.6, 0, 65.8, 180) b:spot("BiscuitTin", -104.6, 9.7, 68.3)
	for s = -1, 1, 2 do b:put("shelves", -98, 0, 58.6 + s * 0.8, s * -90 + 90, { w = 13, h = 6.4, stuff = s < 0 and "jars" or "boxes", shelves = 4 }) end
	b:wall("table", "W", 52.4, { w = 4.4, d = 2.6, h = 2.9, wood = "marble" }) b:put("churn", -112.4, 0, 56.6) b:put("churn", -112.2, 0, 58.4) b:spot("Milk", -112, 3.15, 52.2) b:put("crate", -112.2, 0, 48.4, 0, { w = 2.4, h = 1.6, d = 1.8, lid = true }) b:spot("Loot12", -112.2, 1.85, 48.4)
	b:put("barrel", -80, 0, 67.6, 0, { s = 1.12 }) b:spot("Sugar", -80, 3.2, 67.6) b:put("sack", -76.8, 0, 67.8, 0, { text = "SUGAR" }) b:put("sack", -74.6, 0, 67.2, 30, {}) b:put("barrel", -74.6, 0, 63.8, 90, { tap = true }) b:put("crate", -74.4, 0, 59.6, 90, { of = "jam", ofcol = rgb(170, 50, 40) }) b:put("crate", -74.4, 0, 56.8, 90, { of = "leaf", ofcol = rgb(92, 124, 62) }) b:put("crate", -74.4, 1.62, 58.2, 80, { of = "bread" })
	b:put("hanging", -84, 9.2, 60, 90, { w = 9, of = "hams", n = 5, up = 1.4 }) b:put("hanging", -110, 9.2, 62, 0, { w = 6, of = "sausages", n = 6, up = 1.4 }) b:wall("mask", "E", 52, { y = 8.4, s = 0.7 })
	b:ceiling("pendant", -84, 54, { drop = 1.6, b = 0.7, range = 20 }) b:ceiling("pendant", -106, 63, { drop = 1.6, b = 0.6, range = 18, shadows = false }) b:lamp("candle", -75.4, 0, 48.6, 0, { steady = true, range = 14 })
end

function rooms.SR(b)
	b:clear()
	b:wall("fusebox", "S", -96, { y = 4.2 }) b:spot("FuseBox", -96, 4.2, 102.6, 180)
	b:wall("workbench", "E", 81.6, {}) b:spot("Torch5", -74.4, 3.35, 83) b:wall("shelves", "E", 100, { w = 6, h = 3, shelves = 2, stuff = "tins" }) b:spot("Battery2", -73.9, 2.95, 100.6)
	b:wall("shelves", "N", -98.6, { w = 10, h = 8.4, stuff = "mix", shelves = 5 }) b:wall("shelves", "S", -108.4, { w = 8, h = 8.4, stuff = "boxes", shelves = 4 }) b:put("crate", -112.2, 0, 100.4, 0, { w = 2, h = 1.6, d = 1.8, lid = true }) b:spot("Loot13", -112.2, 1.85, 100.4)
	-- thirty-one little suitcases
	local r = Random.new(5) local who = { "EDIE, 7", "TOM, 9", "VERA, 8", "PETER, 9", "SUE, 6", "JOAN, 10", "WILF, 7", "IVY, 8", "CYRIL, 9", "ENID, 7", "BERT, 8" } local looks = { "tan", "oxblood", "bottle", "navy", "parcel", "greencloth" }
	for i = 1, 14 do local row = i <= 7 and 0 or i <= 12 and 1 or 2 local col = row == 0 and i - 1 or row == 1 and i - 8 + 0.5 or i - 13 + 1.4 b:put("suitcase", -102.6 + col * 2.3, row * 1.72, 85.4 + r:NextNumber(-0.2, 0.2), 180 + r:NextNumber(-9, 9), { look = looks[r:NextInteger(1, #looks)], label = who[(i - 1) % #who + 1], w = 2.2, h = 1.7, d = 0.9, seed = i }) end
	b:put("signhang", -95.6, 5.6, 86.1, 180, { w = 4, h = 0.9, text = "UNCLAIMED", look = "card" }) b:put("stackchairs", -88.8, 0, 72.4, 180, { n = 5 }) b:put("stackchairs", -86.6, 0, 72.4, 170, { n = 3 }) b:put("tablestack", -92, 0, 79.4, 6)
	b:put("xmasbox", -103.4, 0, 79.6, 100, {}) b:put("xmasbox", -103.2, 0, 76.2, 80, { text = "XMAS 1967" }) b:put("dummy", -100, 0, 79, 200, { dress = "redcloth", head = "sack", sash = "blackcloth" }) b:put("mower", -83.4, 0, 99.8, 160) b:put("stepladder", -104, 0, 92, 90) b:put("ladder", -105 + 0.4, 0, 97.4, -90, { h = 9, lean = -8 }) b:put("paint", -76.6, 0, 87.4) b:put("paint", -75.4, 0, 88, 0, { look = "greenmetal" }) b:put("broom", -87.4, 0, 103, 0) b:put("mopbucket", -90.4, 0, 101.4, 0) b:put("extinguisher", -77, 0, 103, 0) b:wall("firebucket", "S", -88.6, { y = 1.6 })
	b:words("S", -100.8, 8.6, 3.4, 1, "FUSES", {}) b:put("signhang", -109, 10.6, 76.2, 180, { w = 5, h = 1.2, text = "CELLAR. NO." }) b:spot("Patrol10", -86, 0, 92.6)
	b:ceiling("pendant", -88, 90, { drop = 1.8, b = 0.8, range = 26, shade = "steel" }) b:ceiling("cagelamp", -102, 74, { b = 0.4, range = 15, shadows = false })
end

function rooms.LA(b)
	b:clear()
	b:wall("copper", "W", 107.4, {}) b:wall("copper", "W", 113.6, { seed = 3 }) b:wall("chute", "W", 120.6, { y = 3.3 }) b:spot("LaundryChute", -112.4, 3, 120.6, 90) b:wall("sink", "W", 127.4, { look = "white" }) b:put("basket", -110.4, 0, 131.8, 20)
	b:put("table", -100, 0, 118, 0, { w = 7, d = 3.4, h = 3, wood = "pine" }) b:spot("Inhaler3", -98, 3.3, 118) for i, q in { { -102.6, "sheet" }, { -101.2, "rose" } } do for j = 0, 3 - i do b:box("Folded", q[1] - 0.6, 3 + j * 0.26, 117.2, q[1] + 0.6, 3.24 + j * 0.26, 118.8, M.Fabric, P.K[q[2]][2], { CanCollide = false }) end end
	for i = 0, 2 do b:wall("twintub", "S", -89.6 + i * 3.9, { seed = i }) end b:put("basket", -83.6, 3.2, 136, 0, {}) b:wall("counter", "S", -101.6, { w = 6, look = "white" }) b:spot("Battery3", -101.6, 3.35, 136) b:put("crate", -74.2, 0, 126.6, 0, { w = 2.4, h = 1.6, d = 2, lid = true }) b:spot("Loot14", -74.2, 1.85, 126.6)
	b:put("mangle", -106.6, 0, 134.6, 180) b:put("ironing", -91.4, 0, 108.6, 0, { cloth = "rose" }) b:put("clotheshorse", -77.4, 0, 116.8, 90) b:put("clotheshorse", -84, 0, 129.6, 20) b:wall("shelves", "E", 121, { w = 7, h = 7.6, stuff = "linen", shelves = 4 })
	-- sheets hung right across the room, low enough to lose somebody behind
	b:put("washing", -92, 6.8, 113, 0, { w = 30, n = 5, low = 4.4, high = 5.8 }) b:put("washing", -92, 6.8, 124, 0, { w = 34, n = 6, low = 4.4, high = 5.8 })
	b:wall("notice", "E", 111, { y = 7, w = 4.6, h = 3, notes = { "WASH DAY\nMonday", "whose blood\nis this", "31 pairs\nof socks" } }) b:words("W", 133, 8.6, 6, 1.2, "MONDAY IS WASH DAY", {})
	b:ceiling("pendant", -84, 118.6, { drop = 1.8, b = 0.7, range = 22, shade = "enamel" }) b:ceiling("pendant", -103, 126, { drop = 1.8, b = 0.7, range = 22, shade = "enamel" })
end

function rooms.GP(b)
	b:clear()
	b:put("rug", 93, 0, 70, 0, { w = 20, d = 15 }) b:put("rug", 92, 0, 53, 0, { w = 9, d = 9, a = "ruggreen", c = "rugred" })
	-- the fire, her chair, the settee
	b:wall("fireplace", "S", 99, { lit = true, wood = "dark" }) b:put("mantel", 99, 4.86, 84.4, 0, { w = 6.6, lit = true }) b:wall("portrait", "S", 99, { y = 10, w = 4, h = 4.4, seed = 1, wide = 58, plate = "MABEL, HOSTESS" })
	b:put("rockingchair", 104.6, 0, 78.4, 60, { shawl = "yarn", pad = "velvet" }) b:put("knitting", 102.4, 0, 75.8) b:put("yarnball", 100, 0, 74, 20, { tail = true }) b:put("sofa", 93.4, 0, 71.4, 180, { cloth = "rose" }) b:put("armchair", 88.6, 0, 78, 220, { cloth = "rose", cushion = "lace" }) b:put("table", 95, 0, 76.4, 0, { w = 4, d = 2, h = 1.8, wood = "mahog" }) b:put("teapot", 94.4, 1.8, 76.4, 30) b:put("cups", 95.8, 1.8, 76.4, 0, { n = 3 })
	b:put("catbasket", 105.4, 0, 82.6, -30, { cat = false, name = "Sugarplum" }) b:lamp("floorlamp", 90.2, 0, 81.6, 0, { b = 0.8, range = 16, shade = "rose" })
	-- tea for one, and the biscuits
	b:put("roundtable", 92, 0, 53, 0, { r = 2, h = 2.9, cloth = "lace", trim = "rose" }) b:put("buns", 91.2, 2.96, 52.2, 0) b:put("teapot", 93, 2.96, 52.2, 0, { look = "clay" }) b:spot("RoomBiscuits", 92, 3.4, 53.8) b:put("diningchair", 92, 0, 49.8, 180, { pad = "rose" }) b:put("diningchair", 95.6, 0, 53, 90, { pad = "rose" }) b:put("doll", 95.6, 1.86, 53, 90, { crack = true, seed = 6 })
	-- the wall of photographs (scratch one of them)
	for i, q in { { 95.4, 8.6 }, { 97.6, 9.4 }, { 100, 8.8 }, { 102.4, 9.3 }, { 104.6, 8.5 }, { 96.6, 6.6 }, { 99, 6.4 }, { 101.4, 6.6 }, { 103.8, 6.3 } } do b:wall("portrait", "N", q[1], { y = q[2], w = 1.5, h = 1.8, photo = true, young = i % 3 ~= 0, noeyes = i % 4 == 0, seed = i * 17 }) end b:spot("RoomWall", 100, 4.4, 43.2, 0) b:wall("sideboard", "N", 100, {}) b:put("wireless", 98.2, 3.26, 43.9, 180) b:lamp("tablelamp", 102, 3.26, 43.9, 0, { b = 0.7, range = 13 })
	b:wall("glasscabinet", "W", 52.6, { stuff = "china" }) b:wall("clocktall", "W", 57.4, {}) b:wall("dresser", "W", 72.4, { wood = "mahog", seed = 11 }) b:put("tv", 109.6, 0, 52, 130, { on = false }) b:put("birdcage", 111, 0, 58, 60, { bird = false }) b:put("fern", 111.8, 0, 70.6, 0, { big = 1.2 }) b:put("armchair", 109.4, 0, 65, 90, { cloth = "greencloth", throw = "lace" }) b:put("stool", 111.4, 0, 83.6, 0, { h = 1.7, seat = false }) b:spot("Loot19", 111.4, 2, 83.6)
	for _, z in { 51, 64, 77 } do b:wall("curtains", "E", z, { w = 9, h = 9.4, y = 2.4, open = 0.17, cloth = "rose", pelmet = true }) end b:wall("radiator", "E", 77, { n = 12, h = 2.3 }) b:spot("Patrol15", 84, 0, 64)
	b:ceiling("chandelier", 93, 63, { drop = 1.6, r = 1.8, b = 0.8, range = 28 })
end

function rooms.GB(b)
	b:clear()
	b:put("rug", 88, 0, 103, 0, { w = 16, d = 14, a = "rugcream", b = "rugred", c = "ruggold" })
	b:put("brassbed", 76.8, 0, 103.4, -90, { quilt = "rose" }) b:wall("sidetable", "W", 98.4, { gap = 1.7 }) b:lamp("tablelamp", 73.9, 2.55, 98.4, 0, { b = 0.7, range = 14 }) b:wall("drawers", "W", 110.4, { gap = 1.75, n = 3 }) b:spot("RoomPage", 73.9, 3.6, 110.4) b:put("photoframe", 73.6, 3.38, 109.2, -90, { seed = 2, photo = true }) b:wall("portrait", "W", 103.4, { y = 8.6, w = 3.4, h = 4, seed = 14, photo = true, plate = "ARTHUR 1931" })
	b:wall("dresstable", "E", 101.5, { wig = true }) b:put("stool", 109.6, 0, 101.5, 0, { pad = "rose" }) b:put("trunk", 110.6, 0, 112.4, 70, { open = false }) b:spot("RoomTrunk", 110.2, 2.7, 112.2) b:put("dummy", 106.6, 0, 115, 200, { dress = "lace", veil = true, sleeves = true }) b:put("sidetable", 74.8, 0, 88.4) b:spot("Loot20", 74.8, 2.8, 88.4)
	-- one pair of shoes from every child
	b:put("signhang", 101, 5.4, 86.66, 180, { w = 5, h = 0.8, text = "outgrown", font = P.HAND }) for j = 0, 2 do b:box("Shelf", 92.4, 0.9 + j * 1.3, 86.7, 109.4, 1.04 + j * 1.3, 88, M.Wood, P.K.white[2]) b:put("shoes", 100.9, 1.04 + j * 1.3, 87.3, 180, { w = 16.4, n = j == 2 and 9 or 11, seed = j * 5 }) end for _, x in { 92.5, 101, 109.3 } do b:box("Shelf", x - 0.08, 0, 86.7, x + 0.08, 4, 88, M.Wood, P.K.white[2]) end
	b:wall("wardrobebig", "S", 90.6, { mirror = true, wood = "walnut" }) b:put("armchair", 104.6, 0, 92.6, 150, { cloth = "rose" }) b:put("knitting", 107, 0, 93.4) b:wall("curtains", "E", 101.5, { w = 9.8, h = 9, y = 2.4, open = 0.18, cloth = "lace", pelmet = true }) b:put("birdcage", 95.6, 0, 116.4, 180, {})
	b:ceiling("pendant", 92, 102, { drop = 1.6, b = 0.6, range = 26, shade = "rose" })
end

function rooms.SE(b)
	b:clear()
	b:put("rug", 92, 0, 129, 0, { w = 14, d = 8, a = "ruggreen", c = "ruggold" })
	b:wall("sewingmachine", "E", 127.5, { cloth = "navy" }) b:put("chair", 109, 0, 127.5, -90, { pad = "rose" }) b:put("table", 92, 0, 129.4, 0, { w = 8, d = 4, h = 3, wood = "pine" }) b:put("clothroll", 90, 3, 129.8, 10, { len = 3, cloths = { "velvet", "navy", "lace" } }) b:box("Pattern", 93, 3.01, 128, 95.4, 3.05, 130.8, M.Fabric, rgb(120, 24, 34), { CanCollide = false }) b:put("spools", 91.4, 3, 131, 0) b:put("choppingboard", 94.2, 3.06, 128.6, 30)
	-- dresses in four sizes. The last one's yours
	for i, s in { 1, 0.86, 0.74, 0.62 } do b:put("dummy", 78 + i * 3.2, 0, 120.4, 170 + i * 6, { s = s, dress = ({ "rose", "navy", "redcloth", "yarn" })[i], sleeves = i > 1 }) end b:put("signhang", 90.8, 3.8, 118.7, 180, { w = 1.8, h = 0.8, text = "for YOU", font = P.HAND })
	b:wall("shelves", "N", 108.6, { w = 9, h = 7.6, stuff = "buttons", shelves = 5, gaps = 0.02 }) b:spot("RoomJars", 109, 3.8, 121, 0) b:wall("shelves", "S", 82, { w = 8, h = 7, stuff = "linen", shelves = 4 }) b:wall("counter", "S", 88.4, { w = 4, look = "cream", h = 2.9 }) b:spot("Battery6", 88.4, 3.15, 136) b:put("clothroll", 100.4, 0, 135.6, 0) b:put("clothroll", 104.6, 0, 135.4, 4, { cloths = { "lace", "greencloth", "yarn" } }) b:put("crate", 111.8, 0, 135.6, 0, { w = 2.4, h = 1.6, d = 2, lid = true }) b:spot("Loot21", 111.8, 1.85, 135.6) b:put("knitting", 98, 0, 126) b:put("ironing", 101.6, 0, 131.6, 90) b:wall("mirror", "W", 124, { y = 5.2, w = 3, h = 6 }) b:put("doll", 95, 3, 130.8, 0, { seed = 8, empty = true })
	b:wall("curtains", "E", 127.5, { w = 8.4, h = 8, y = 2.2, open = 0.16, cloth = "lace" }) b:wall("curtains", "S", 93.5, { w = 8.4, h = 8, y = 2.2, open = 0.16, cloth = "lace" })
	b:ceiling("pendant", 94, 128, { drop = 1.4, b = 0.7, range = 26 })
end
end
