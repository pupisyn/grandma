-- ROOMS B: the bingo hall, the stage and everything behind it
return function(R)
local rooms, P, V, rgb, M = R.rooms, R.P, R.V, R.rgb, Enum.Material
local NAMES = { "1931 Mabel Pike", "1932 Arthur Coe", "1934 Edie Marsh", "1936 Wilf Tanner", "1938 Nora Bell", "1941 Tom Sayle", "1943 Ivy Frost", "1945 Stanley Moss", "1947 Hilda Crane", "1950 Vera Pike", "1952 Cyril Webb", "1954 Queenie Hart", "1956 Percy Lunt", "1958 Joan Fisk", "1960 Alma Reed", "1961 Ernest Dale", "1963 Winnie Cole", "1964 Bert Hollis", "1966 Doris Shaw", "1967 Peter Coe", "1968 Gladys Orme", "1969 Harold Pym", "1970 Elsie Nunn", "1971 Frank Tully", "1972 Mavis Lock", "1973 Sid Barrow", "1974 Olive Stead", "1975 Norman Gee", "1976 Enid Rudge", "1977 Sue Bell" }

function rooms.GH(b)
	b:clear({ Balcony = true, Bunting = true, Chandeliers = true, Walls = true }, true)
	local f = b.f
	local function group(n) local g = Instance.new("Folder") g.Name = n g.Parent = f return g end
	-- one good column where there used to be two poking through each other
	local bal = f:FindFirstChild("Balcony") if bal then for _, c in bal:GetChildren() do if c.Name == "Column" or c.Name == "Collar" or c.Name == "Plinth" or c.Name == "Capital" then c:Destroy() end end end
	local cols = group("Columns")
	for _, p in R.map.Structure:GetChildren() do
		if p.Name == "Pillar" and p.Size.Y > 15 then
			p.Transparency, p.CastShadow = 1, false
			local q = p.Position - R.O
			local pen = P.pen("Column", CFrame.new(R.O + V(q.X, 0, q.Z)))
			pen:b(0, 0, 0, 2.1, 0.7, 2.1, "dark") pen:c(0, 0.7, 0, 0.95, 0.35, "brass") pen:c(0, 1, 0, 0.74, 13.4, "mahog", { col = rgb(92, 34, 30) }) pen:c(0, 4.6, 0, 0.84, 0.3, "brass") pen:c(0, 13.8, 0, 0.86, 0.3, "brass") pen:c(0, 14.1, 0, 1, 0.5, "mahog") pen:b(0, 14.6, 0, 2.3, 1.36, 2.3, "dark")
			pen.m.Parent = cols
		end
	end
	-- twenty-four tables, four chairs each: two looking at the stage, one at each end turned towards it
	local tables = group("Tables")
	local i = 0
	for _, z in { 72, 56, 40, 24 } do for _, x in { -42, -27, -12, 12, 27, 42 } do
		i += 1
		b:put("bingotable", x, 0, z, 0, { into = tables, name = "BingoTable" .. i, seed = i * 11, style = (i * 3 + math.floor(i / 6)) % 4 + 1, cards = 4 }) b:spot("Table" .. i, x, 3, z)
		local pad = ({ "oxblood", "bottle", "redcloth", "navy" })[(i * 3 + math.floor(i / 6)) % 4 + 1]
		for s, q in { { -1.5, -2.95, 180 }, { 1.5, -2.95, 180 }, { -3.95, 0, -114 }, { 3.95, 0, 114 } } do
			local attr = { Table = i, Place = s } if i == 3 and s == 1 then attr.For = "Reg" elseif i == 4 and s == 1 then attr.For = "Dot" end
			b:put("chair", x + q[1], 0, z + q[2], q[3], { into = tables, pad = pad, attr = attr })
		end
	end end
	b:put("runner", 0, 0, 45, 0, { w = 7, len = 86 })
	-- the tea bar, under the balcony on the left
	local tea = group("TeaBar") local t = { into = tea } local function tb(n, x, y, z, yaw, o) o = o or {} o.into = tea return b:put(n, x, y, z, yaw, o) end
	b:put("teabar", -51.6, 0, 54.5, -90, { into = tea, w = 26 })
	tb("urn", -51.8, 3.36, 45, -90) tb("urn", -51.8, 3.36, 47.4, -90) tb("cups", -51.5, 3.36, 50, 0, { n = 6 }) tb("cakedome", -51.4, 3.36, 56.8) tb("cakedome", -51.4, 3.36, 59, 0, { cake = "walnut" }) tb("buns", -51.4, 3.36, 61.2) tb("sandwiches", -51.4, 3.36, 63.6, 90) tb("till", -51.7, 3.36, 66, -90) tb("teapot", -51.4, 3.36, 52.4, 60) tb("sweetjar", -51.3, 3.36, 54.4)
	b:wall("dresser", "W", 44.6, { into = tea, wood = "cream" }) b:wall("sink", "W", 52, { into = tea, look = "cream" }) b:wall("dresser", "W", 59.4, { into = tea, wood = "cream", seed = 40 }) b:wall("counter", "W", 66.6, { into = tea, w = 6, look = "cream" }) tb("breadbin", -58.1, 3.12, 66, -90) tb("mixingbowl", -58, 3.12, 68.4)
	b:wall("blackboard", "W", 66.8, { into = tea, y = 8, w = 6, h = 5, text = "TEAS\n\nTea ......... 3p\nBun ......... 5p\nCake ....... 8p\nStew ....... free\n(for children)" }) b:put("signhang", -50.05, 14.2, 54.5, -90, { into = tea, w = 12, h = 1.6, text = "TEA & CAKES", look = "teal", col = rgb(238, 222, 176), edge = "brass" }) b:spot("MabelStart", -55, 0, 52, -90)
	-- the right-hand side: thirty names in gold, prizes, somewhere to sit
	local east = group("EastSide")
	b:wall("honours", "E", 55.5, { into = east, y = 9, w = 20, h = 9, px = 34, text = "LUCKY WINNERS OF ST MORWEN\n" .. (function() local t2 = {} for n = 1, 30, 3 do t2[#t2 + 1] = NAMES[n] .. "      " .. NAMES[n + 1] .. "      " .. NAMES[n + 2] end return table.concat(t2, "\n") end)() })
	b:wall("sideboard", "E", 55.5, { into = east }) b:wall("glasscabinet", "E", 48.6, { into = east }) b:wall("glasscabinet", "E", 62.6, { into = east, seed = 5 }) for _, z in { 52, 59 } do b:put("photoframe", 57.9, 3.26, z == 52 and 54 or 57, 80, { into = east, seed = z, young = z == 52 }) end
	b:wall("bench", "E", 41, { into = east, w = 6 }) b:wall("bench", "E", 71.6, { into = east, w = 6 }) for _, z in { 17.6, 20.4 } do b:put("stackchairs", 57.8, 0, z, 90, { into = east, n = 4 + z % 2 }) end b:put("tablestack", 56.6, 0, 6.6, 90, { into = east }) b:wall("notice", "E", 21, { into = east, y = 8.6, w = 6, h = 3.6, notes = { "RULES\n1. Shout HOUSE\n2. Loudly", "RULES\n3. Winners\nstay behind", "NO SPITTING", "Next week:\nthe same people" } })
	-- the corner with the music, by the stage
	local gran = group("GrandmaCorner") b:put("rug", 53.6, 0, 93.4, 0, { into = gran, w = 9, d = 9, a = "ruggreen", c = "rugred" }) b:put("rockingchair", 55.4, 0, 95.4, 30, { into = gran, shawl = "rose" }) b:put("sidetable", 51.6, 0, 97, 0, { into = gran, doily = false }) b:put("gramophone", 51.6, 2.55, 97, 10, { into = gran }) b:put("records", 57.4, 0, 90.4, 90, { into = gran }) b:put("knitting", 52.6, 0, 93, 0, { into = gran }) b:spot("GrandmaCorner", 52, 0, 95, 30)
	-- all round the walls
	local decor = group("Decor")
	for _, q in { { "W", 17.6 }, { "W", 72.6 }, { "E", 36.6 }, { "E", 75.6 }, { "N", -36 }, { "N", 36 }, { "N", 4 } } do b:wall("radiator", q[1], q[2], { into = decor, n = 13 }) end
	for i2, q in { { "W", 17.6 }, { "W", 38.4 }, { "W", 72.8 }, { "W", 90.8 }, { "E", 41 }, { "E", 72 }, { "E", 90 }, { "N", -42 }, { "N", -28 }, { "N", 28 }, { "N", 42 } } do b:wall("portrait", q[1], q[2], { into = decor, y = 9.4, seed = i2 * 9, w = 3, h = 3.8, wide = i2 % 3 == 0 and 56 or nil }) end
	b:wall("clockwall", "N", 0, { into = decor, y = 11.6, r = 2, hour = 7, min = 31 }) b:words("N", 0, 7.4, 12, 1.6, "NOBODY LEAVES A WINNER", { into = decor }) b:put("signhang", -31.6, 12.6, 99.2, 0, { into = decor, w = 5, h = 1.2, text = "DRESSING ROOMS" })
	b:put("crate", -56, 0, 3.2, 0, { into = decor, w = 2.6, h = 1.7, d = 2.2, lid = true }) b:put("sack", -53.6, 0, 3, 0, { into = decor, text = "CARDS" }) b:spot("Loot1", -56, 1.95, 3.2) b:put("crate", 56, 0, 2.6, 0, { into = decor, w = 2.6, h = 1.7, d = 2.2, lid = true }) b:spot("Loot2", 56, 1.95, 2.6) b:put("stool", -55.4, 0, 97.8, 0, { into = decor, h = 1.7, seat = false }) b:spot("Loot3", -55.4, 2.0, 97.8) b:spot("Loot4", -24.4, 3.3, 56) b:spot("Loot5", 29.6, 3.3, 24)
	b:put("firebucket", 45.6, 1.4, 99.3, 0, { into = decor }) b:put("fern", -46, 0, 97.4, 0, { into = decor, big = 1.3 }) b:put("palm", 43, 0, 97, 0, { into = decor })
	-- the piano, and the chart of calls
	b:put("piano", -38, 0, 98.0, 0, { into = decor }) b:put("stool", -38, 0, 94.6, 0, { into = decor, h = 1.9, seat = false }) b:spot("Piano", -38, 3.3, 97.3, 180)
	b:put("blackboard", 35, 7.4, 99.3, 0, { into = decor, w = 9, h = 7, text = "THE CALLS\n1 Kelly's Eye   2 One little duck   3 Cup of tea\n4 Knock at the door   5 Man alive   7 Lucky\n8 Garden gate   9 Doctor's orders   11 Legs\n13 Unlucky for some   16 Never been kissed\n21 Key of the door   22 Two little ducks\n26 Pick and mix   30 Dirty Gertie\n31 Get up and run   32 Buckle my shoe" }) b:spot("Chart", 35, 3.2, 98.2, 180)
	-- the big number screen: a ring of bulbs round it
	local screen = b.area.Props:FindFirstChild("BingoScreen")
	if screen then
		local w, h = screen.Size.X, screen.Size.Y local pen = P.pen("ScreenFrame", screen.CFrame)
		for s = -1, 1, 2 do pen:b(s * (w / 2 + 0.6), -h / 2 - 1.2, 0, 1.2, h + 2.4, 1.2, "redpaint") pen:b(0, s * (h / 2 + 0.6) - 0.6, 0, w, 1.2, 1.2, "redpaint") for k = 0, 12 do pen:s(s * (w / 2 + 0.6), -h / 2 + k * h / 12, -0.66, 0.42, "bulb", { n = k % 2 == 0 and "ChaseA" or "ChaseB", shadow = false }) end for k = 0, 24 do pen:s(-w / 2 + k * w / 24, s * (h / 2 + 0.6), -0.66, 0.42, "bulb", { n = k % 2 == 0 and "ChaseA" or "ChaseB", shadow = false }) end end
		pen.m.Parent = decor
	end
	for _, n in { "NumberBoard", "BoardFrame" } do for _, c in b.area.Props:GetChildren() do if c.Name == n then c:Destroy() end end end
	-- balcony seats
	local seats = group("BalconySeats")
	for _, s in { -1, 1 } do for _, z in { 15, 17.5, 20, 22.5, 25, 27.5, 36, 46, 48.5, 56, 58.5, 61, 63.5, 66, 68.5, 88, 90.5, 93, 95.5 } do b:put("theatreseat", s * 57.4, 17, z, s * 90, { into = seats }) end end for _, x in { -22, -19.4, -16.8, -14.2, -11.6, -6, -3.4, -0.8, 1.8, 4.4, 10, 12.6, 15.2, 17.8, 20.4 } do b:put("theatreseat", x, 17, 3.2, 180, { into = seats }) end
	b:put("sheeted", 57, 17, 3.4, 40, { into = seats, of = "someone" }) b:put("crate", -57, 17, 3.6, 0, { into = seats, w = 3, h = 2, d = 2, lid = true })
	-- wall lights on the columns
	for _, l in b.area.Lamps:GetChildren() do if l:GetAttribute("Room") == "GH" and l.Name == "Lamp" then local q = l:GetBoundingBox().Position - R.O if q.Y < 16.5 then l:Destroy() end end end
	for _, s in { -1, 1 } do for _, z in { 26.5, 55.5, 84.5 } do b:lamp("sconce", s * 49.1, 8.6, z, s * 90, { b = 0.7, range = 20 }) end b:lamp("sconce", s * 30, 8.6, 12.9, 180, { b = 0.7, range = 20 }) b:lamp("pendant", s * 55, 15.9, 20, 0, { drop = 2, b = 0.6, range = 20, shadows = false }) b:lamp("pendant", s * 55, 15.9, 50, 0, { drop = 2, b = 0.7, range = 22, shadows = false }) end
end

function rooms.SG(b)
	b:clear(nil, true)
	-- the painted sea at the back, with a big paper moon
	b:put("runner", 0, 0.02, 113, 90, { w = 10, len = 40, a = "rugred" })
	local back = P.pen("Backdrop", CFrame.new(R.O + V(0, 4, 125.2)))
	back:b(0, 0, 0, 58, 27, 0.2, "navy", { col = rgb(28, 34, 62) }) back:cz(13, 18, -0.2, 4, 0.1, "bone") for i = 0, 2 do back:cz(11.8 + i * 1.6, 17 + i * 1.1, -0.27, 0.6 - i * 0.1, 0.04, "linen") end
	for j = 0, 3 do for i = 0, 19 do back:cz(-28 + i * 3 + (j % 2) * 1.5, 1 + j * 1.1, -0.3 - (3 - j) * 0.08, 1.9, 0.08, "bluepaint", { col = rgb(44, 74, 104):Lerp(rgb(110, 146, 164), j * 0.24), shadow = false }) end end
	for i = 1, 26 do back:s(-28 + (i * 17.3) % 56, 9 + (i * 7.7) % 17, -0.14, 0.3, "bone", { shadow = false }) end
	back:w(-13, 6.4, -1.2, 0.2, 9, 6, "white", 90) back:w(-9.6, 6.4, -1.2, 0.2, 6.4, 3.4, "white", -90) back:b(-11.4, 4.4, -1.2, 9, 1.6, 0.3, "redpaint") back:b(-11.3, 5.6, -1.2, 0.3, 10.6, 0.3, "oak") back.m.Parent = b.f
	-- curtains: the big ones at the front, and two sets of legs behind
	b:put("curtains", 0, 0, 101.6, 0, { w = 58, h = 21.4, open = 0.12, fold = 0.9, cloth = "velvet", pelmet = true, tie = true }) b:put("curtains", 0, 0, 110, 0, { w = 62, h = 23, open = 0.12, fold = 1, cloth = "oxblood", tie = false }) b:put("curtains", 0, 0, 119, 0, { w = 62, h = 23, open = 0.1, fold = 1, cloth = "velvet", tie = false })
	b:box("Border", -34, 20.4, 109, 34, 25, 109.3, M.Fabric, rgb(92, 14, 24)) b:box("Border", -34, 21, 118, 34, 26, 118.3, M.Fabric, rgb(80, 12, 20))
	-- the caller's place
	for s = -1, 1, 2 do b:put("speaker", s * 24.6, 0, 103.6, s * -14) b:put("fern", s * 21, 0, 103.2, 0, { big = 1.4 }) end b:put("mic", 3.2, 0, 111.4, 0, { h = 5.4 }) b:put("throne", 0, 0, 119.4, 0) b:put("bingomachine", 11, 0, 114, 14) b:put("roundtable", -10.4, 0, 113, 0, { r = 1.8, h = 3, cloth = "redcloth" }) b:put("vase", -10.4, 3.05, 113, 0)
	b:box("Mark", -1.6, 0.02, 108.4, 1.6, 0.05, 111.6, M.SmoothPlastic, rgb(224, 190, 90), { CanCollide = false, CastShadow = false }) b:box("Mark", -1.3, 0.03, 108.7, 1.3, 0.07, 111.3, M.WoodPlanks, rgb(84, 56, 38), { CanCollide = false, CastShadow = false })
	b:put("stepladder", 31, 0, 122, 20) b:put("sandbag", 32.6, 0, 105, 0) b:put("sandbag", -32.8, 0, 105.4, 40) b:put("sandbag", -33, 0, 121, 80) b:put("crate", -31.6, 0, 123.4, 10, { w = 3, h = 2, d = 2, lid = true })
	for s = -1, 1, 2 do for i = 0, 3 do b:box("Rope", s * 34.4 - 0.08 + i * 0.4 * s, 0.6, 107.92, s * 34.4 + 0.08 + i * 0.4 * s, 30, 108.08, M.Fabric, rgb(186, 164, 120), { CanCollide = false }) end end
end

-- under the stage: someone has made a den down here
function rooms.US(b)
	b:clear()
	for x = -30, 30, 10 do for _, z in { 106, 114, 122 } do if not (x == -10 and z == 106) and not (x == 20 and z == 122) then b:box("Post", x - 0.3, 0, z - 0.3, x + 0.3, 3.3, z + 0.3, M.Wood, rgb(74, 52, 38)) end end end for _, z in { 106, 114, 122 } do b:box("Joist", -35.4, 2.95, z - 0.2, 35.4, 3.36, z + 0.2, M.Wood, rgb(66, 46, 34), { CanCollide = false }) end
	b:put("rug", -20, 0, 118, 8, { w = 9, d = 7, a = "rugblue" }) b:put("sack", -23.6, 0, 120.6, 0, {}) b:put("teddy", -20.6, 0.1, 120.8, 10, { button = true }) b:put("doll", -18.8, 0.1, 120.4, -20, { crack = true, empty = true }) b:put("blocks", -16.8, 0.08, 117, 30, { words = { "R", "U", "N" } }) b:lamp("candle", -20, 0.1, 116.4, 0, { steady = true, range = 12 }) b:lamp("candle", 4, 0.02, 110.4, 0, { steady = true, range = 10, h = 0.5 }) b:put("suitcase", -24.4, 0, 116.6, 70, { label = "EDIE, 7" })
	b:put("crate", 30, 0, 103.6, 0, { w = 2.4, h = 1.2, d = 1.8, lid = true }) b:spot("Loot6", 30, 1.45, 103.6) b:put("crate", 12, 0, 118, 24, { w = 2.6, h = 2, d = 2, lid = true }) b:put("mask", 15, 1.2, 125.2, 0, { s = 0.9 }) b:put("yarnball", 1, 0, 113, 0, { tail = true }) b:put("signhang", -20, 2.3, 125.3, 0, { w = 4.6, h = 1.2, text = "she cant fit\nunder here", font = P.HAND, look = "card" }) b:put("reels", 26, 0, 116, 0) b:put("barrel", 8, 0, 103, 0, { s = 0.9 })
end

function rooms.DR(b)
	b:clear()
	-- two make-up tables with bulbs all round the mirrors
	for i, x in { -54.4, -47.6 } do b:wall("table", "N", x, { w = 5.6, d = 2.2, h = 3, wood = "white", d2 = 1, gap = 2 }) local mx = x local pen = P.pen("MakeupMirror", CFrame.new(R.O + V(mx, 6.2, 100.56)) * CFrame.Angles(0, math.pi, 0)) pen:b(0, -1.8, -0.06, 4.4, 3.8, 0.1, "white") pen:b(0, -1.5, -0.12, 3.6, 3.2, 0.06, "mirror") pen.m.Parent = b.f for k = 0, 4 do for s = -1, 1, 2 do local bulb = b:box("Bulb", mx + s * 2 - 0.16, 4.7 + k * 0.72 - 0.16, 100.62, mx + s * 2 + 0.16, 4.7 + k * 0.72 + 0.16, 100.94, M.Neon, rgb(255, 214, 150), { Shape = Enum.PartType.Ball, CanCollide = false, CastShadow = false }) bulb.Name = "MirrorBulb" end end b:put("chair", x, 0, 104.4, 0, { pad = "rose" }) end
	b:put("doll", -56.4, 3.02, 101.8, 180, { seed = 3 }) b:put("vase", -45.6, 3.02, 101.6, 0) b:put("hat", -52.6, 3.02, 101.8, 0, { style = 3 }) b:put("mask", -54.4, 9.6, 100.56, 180, { s = 0.8 })
	b:wall("coatrail", "W", 117.6, { w = 9, cloths = { "velvet", "rose", "lace", "mustard", "teal", "oxblood" }, h = 5.8 }) b:put("stool", -57.4, 0, 123.4, 0, { h = 1.7, seat = false }) b:spot("Loot22", -57.4, 2.0, 123.4) b:wall("wardrobebig", "S", -42, { mirror = true }) b:put("dummy", -44.6, 0, 108.4, 200, { dress = "rose", sleeves = true }) b:put("dummy", -39, 0, 104, 220, { dress = "lace", veil = true, head = "sack" }) b:put("armchair", -39.4, 0, 121.6, 60, { cloth = "rose" }) b:put("rug", -50, 0, 113, 0, { w = 11, d = 9 }) b:put("trunk", -46, 0, 116.8, 25, { open = true, wood = "navy" }) b:put("hatstand", -38.4, 0, 101.8, 0, { cloth = "redcloth" }) b:wall("radiator", "S", -46.8 + 0, { n = 5 })
	b:wall("portrait", "W", 121, { y = 9, w = 3.4, h = 4.6, seed = 31, plate = "MABEL! THE LUCKY CALLER" }) b:words("N", -41, 9, 7, 2.6, "MABEL PIKE\nTHE LUCKY CALLER\none night only, 1931", { look = "yellowpaint" })
	b:wall("tannoy", "W", 111.5, { y = 12 }) b:lamp("tablelamp", -50.8, 3.02, 101.6, 0, { b = 0.7, range = 14, shade = "lace" }) b:ceiling("pendant", -48, 113, { drop = 2.6, b = 0.7, range = 24 })
end

function rooms.PS(b)
	b:clear()
	b:wall("shelves", "N", 46, { w = 9, h = 8.4, stuff = "mix", gaps = 0.1 }) b:put("throne", 55.8, 0, 102.6, 200) b:put("flat", 39.8, 0, 124.4, 8, { of = "house" }) b:put("flat", 45.4, 0, 123.6, -6, { of = "moon" }) b:put("flat", 38, 0, 102.4, 150, { of = "tree" })
	b:put("crate", 57.8, 0, 122.8, 0, { w = 3, h = 2.4, d = 3, lid = true }) b:spot("Loot23", 57.8, 2.65, 122.8) b:put("crate", 57.6, 0, 118.6, 12, { w = 2.6, h = 2, d = 2.4, lid = true }) b:put("sheeted", 57, 0, 113.4, 90, { of = "someone" }) b:put("dummy", 53.6, 0, 101.8, 180, { dress = "redcloth", head = "sack" }) b:put("rockinghorse", 43.4, 0, 108.4, 130) b:put("barrel", 38.4, 0, 108.6, 0) b:put("trunk", 53.4, 0, 121.4, 200, { wood = "bottle" }) b:put("suitcase", 48.4, 0, 122.8, 10, { label = "PROPS" })
	-- a giant playing card, a giant die, a paper moon
	b:put("signhang", 59.36, 9, 116, 90, { w = 4, h = 5.6, text = "32\n\nQUEEN", look = "white" }) b:box("Die", 51.6, 0, 110, 53.8, 2.2, 112.2, M.SmoothPlastic, rgb(224, 216, 196)) for i, q in { { 0, 0 }, { 0.6, 0.6 }, { -0.6, -0.6 }, { 0.6, -0.6 }, { -0.6, 0.6 } } do b:box("Pip", 52.7 + q[1] - 0.2, 2.18, 111.1 + q[2] - 0.2, 52.7 + q[1] + 0.2, 2.24, 111.1 + q[2] + 0.2, M.SmoothPlastic, rgb(120, 24, 26), { CanCollide = false }) end
	b:spot("HeavyStart", 48, 0, 113) b:put("rug", 48, 0, 113, 0, { w = 7, d = 6, plain = true }) b:lamp("candle", 57.6, 2.02, 118.6, 0, { steady = true, range = 14 }) b:ceiling("pendant", 48, 113, { drop = 2.6, b = 0.7, range = 24 })
end

function rooms.BS(b)
	b:clear()
	b:put("runner", 0, 0, 131.6, 90, { w = 4.4, len = 116, a = "ruggreen" })
	for i, q in { { -38, "sea" }, { -31.6, "tree" }, { -20, "moon" } } do b:put("flat", q[1], 0, 127.9, 180, { of = q[2] }) end b:put("coatrail", 7, 0, 128, 0, { w = 9, cloths = { "velvet", "mustard", "teal", "rose", "lace" } }) b:put("crate", 32, 0, 128, 0, { w = 3.4, h = 2.4, d = 2, lid = true }) b:put("crate", 36, 0, 128, 0, { w = 2.4, h = 1.8, d = 2, lid = true }) b:put("sandbag", 40, 0, 127.6, 0) b:put("dummy", -9, 0, 128.2, 200, { dress = "navy" }) b:put("mask", 16, 8, 126.56, 180, { s = 1.3 }) b:put("mask", 18.6, 7.2, 126.56, 180, { s = 1, wide = 1 })
	for _, x in { -56, -12, 12, 48 } do b:wall("radiator", "S", x, { n = 13, h = 2.4 }) b:wall("curtains", "S", x, { w = 9.4, h = 9.4, y = 2.4, open = 0.16, cloth = "tweed" }) end
	b:put("crate", 40, 0, 136.4, 0, { w = 2.4, h = 1.7, d = 2, lid = true }) b:spot("Loot24", 40, 1.95, 136.4) b:wall("bench", "S", 28, { w = 7 }) b:wall("notice", "S", 28, { y = 8, w = 6, h = 3.6, notes = { "PERFORMERS:\nquiet please", "Curtain up\n7.31", "WHO keeps\nleaving wool\nabout?", "Find Arthur" } }) b:put("stepladder", 57, 0, 135.4, 90) b:put("extinguisher", -25, 0, 137, 0) b:put("mopbucket", -36.6, 0, 136.4, 0) b:put("umbrellas", -25, 0, 136.8, 0)
	b:words("S", -30.2, 11, 6, 1.2, "GARDEN. KEEP SHUT", {}) for i, x in { -66, -2, 20, 38, 64 } do b:wall("portrait", "S", x, { y = 8.6, seed = i * 13, wide = i > 2 and 56 or nil }) end b:spot("BackDoor", -30.2, 3.5, 136.9, 180)
	for _, x in { -48, 0, 48 } do b:ceiling("pendant", x, 132, { drop = 3, b = 0.6, range = 26, shadows = x == 0 }) end
end
end
