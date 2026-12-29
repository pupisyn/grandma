-- THE GROUNDS: the front courtyard, the garden, the shed, the maze, the graves and the woods, all from parts. Edit only.
--   require(game.ServerStorage.GrandmaV4.Tools.GrandmaGrounds:Clone()).build()
local tools = game.ServerStorage.GrandmaV4.Tools
local R = require(tools.GrandmaRooms:Clone())
local P, V, M, rgb, rad = R.P, Vector3.new, Enum.Material, Color3.fromRGB, math.rad
local G = {}
G.R = R
-- ivy climbing a wall that faces -Z: crooked stems with leaves that thin out as they go up
function G.ivy(b, r, x, top)
	local M, rgb, V = Enum.Material, Color3.fromRGB, Vector3.new
	local z = -45.12
	for s = 1, 3 do
		local px, py, h = x + (s - 2) * 1.5, 0, top * (1 - (s % 2) * 0.28)
		local lean = (s - 2) * 0.16
		while py < h do
			local nx, ny = px + lean + r:NextNumber(-0.7, 0.7), py + r:NextNumber(0.9, 1.4)
			local mid, d = V((px + nx) / 2, (py + ny) / 2, z), V(nx - px, ny - py, 0)
			local stem = b:box("Ivy", mid.X - 0.06, mid.Y - d.Magnitude / 2, z - 0.06, mid.X + 0.06, mid.Y + d.Magnitude / 2, z + 0.06, M.Wood, rgb(70, 56, 40), { CanCollide = false, CastShadow = false })
			stem.CFrame = CFrame.new(stem.Position) * CFrame.Angles(0, 0, -math.atan2(d.X, d.Y))
			local n = math.max(2, math.floor((1 - py / (h + 2)) * 8))
			for _ = 1, n do -- leaves are little diamonds, some nearer to you than others
				local at, w = V(mid.X + r:NextNumber(-0.95, 0.95), mid.Y + r:NextNumber(-0.7, 0.7), z - r:NextNumber(0.06, 0.3)), r:NextNumber(0.34, 0.62)
				local leaf = b:box("Ivy", at.X - w / 2, at.Y - w / 2, at.Z - 0.04, at.X + w / 2, at.Y + w / 2, at.Z + 0.04, M.LeafyGrass, rgb(46, 74, 40):Lerp(rgb(106, 128, 62), r:NextNumber() ^ 1.6), { CanCollide = false, CastShadow = false })
				leaf.CFrame = CFrame.new(leaf.Position) * CFrame.Angles(r:NextNumber(-0.5, 0.5), r:NextNumber(-0.5, 0.5), math.pi / 4 + r:NextNumber(-0.5, 0.5))
			end
			px, py = nx, ny
		end
	end
end
-- everybody who ever won. { name, born, died, words }
G.GRAVES = {
	{ "MABEL PIKE", 1912, 1931, "She called\nher own number" }, { "ARTHUR COE", 1909, 1932, "Went to look\nfor Mabel" }, { "EDIE MARSH", 1927, 1934, "HOUSE!" }, { "WILF TANNER", 1899, 1936, "One off.\nAlways one off." }, { "NORA BELL", 1881, 1938, "Two fat ladies\nand one thin end" }, { "TOM SAYLE", 1932, 1941, "Only wanted\na biscuit" }, { "IVY FROST", 1903, 1943, "Lucky for some" }, { "STANLEY MOSS", 1888, 1945, "Survived the war.\nNot the bingo." }, { "HILDA CRANE", 1896, 1947, "She said the tea\ntasted funny" }, { "VERA PIKE", 1942, 1950, "Bless her\nlittle shoes" },
	{ "CYRIL WEBB", 1901, 1952, "Full house,\nempty chair" }, { "QUEENIE HART", 1890, 1954, "Never could\nsay no to cake" }, { "PERCY LUNT", 1906, 1956, "Missed the\nlast bus" }, { "JOAN FISK", 1948, 1958, "Ran in the\ncorridor" }, { "ALMA REED", 1911, 1960, "Knew too much\nabout stew" }, { "ERNEST DALE", 1897, 1961, "He heard\nhumming" }, { "WINNIE COLE", 1884, 1963, "Eyes down" }, { "BERT HOLLIS", 1908, 1964, "Told you\nI felt unwell" }, { "DORIS SHAW", 1919, 1966, "Seconds?\nYes please" }, { "PETER COE", 1958, 1967, "Best at\nhide and seek" },
	{ "GLADYS ORME", 1902, 1968, "Dabbed too soon" }, { "HAROLD PYM", 1900, 1969, "Opened the\nlittle door" }, { "ELSIE NUNN", 1913, 1970, "Her knitting\nis unfinished" }, { "FRANK TULLY", 1921, 1971, "Asked about\nthe cellar" }, { "MAVIS LOCK", 1916, 1972, "Key of the door,\n21. Never used it" }, { "SID BARROW", 1905, 1973, "Never been\nkissed. Until." }, { "OLIVE STEAD", 1910, 1974, "Won a night\nwith Grandma" }, { "NORMAN GEE", 1925, 1975, "He counted\nthe chairs" }, { "ENID RUDGE", 1907, 1976, "Such lovely\nlong hair" }, { "SUE BELL", 1971, 1977, "Only little.\nOnly six." }, { "DOT", 1903, 1978, "Lucky number\n31" },
}
function G.graveText(i) local g = G.GRAVES[i] return g[1] .. "\n" .. g[2] .. " - " .. g[3] .. "\n\n" .. g[4] end

local function yard() local area = workspace.GrandmaGame.Yard return R.place(area, area.Scenery, "YARD", nil), area end
-- grass, cobbles and the invisible fence stay; everything else goes
local KEEP = { Courtyard = true, Grass = true, Side = true, Fence = true }

function G.clear()
	local b, area = yard()
	for i, c in area.Scenery:GetChildren() do if not KEEP[c.Name] then c:Destroy() end if i % 200 == 0 then task.wait() end end
	for _, l in area.Lamps:GetChildren() do l:Destroy() end
	for _, c in area.Props:GetChildren() do if c.Name == "Minibus" or c.Name == "Bus" then c:Destroy() end end
end

function G.front()
	local b, area = yard()
	local r = Random.new(31)
	-- the path, puddles
	b:box("Path", -5, 0, -114, 5, 0.12, -44, M.Pavement, rgb(126, 118, 108)) for i = 0, 26 do for s = -1, 1, 2 do b:box("Kerb", s * 5.3 - 0.4, 0, -113.4 + i * 2.6, s * 5.3 + 0.4, 0.34, -111 + i * 2.6, M.Concrete, rgb(120, 114, 106), { CanCollide = false, CastShadow = false }) end end
	for _, q in { { 13, -66, 4 }, { -20, -96, 5 }, { -14, -60, 3 }, { 46, -84, 6 }, { -66, -96, 5 }, { 80, -70, 4 }, { 8, -104, 3 } } do for i = 0, 2 do local w = q[3] * (1 - i * 0.22) local p = b:box("Puddle", q[1] - w / 2 + i * 0.9, 0.01, q[2] - w * 0.36 + i * 0.5, q[1] + w / 2 + i * 0.9, 0.05 + i * 0.012, q[2] + w * 0.36 + i * 0.5, M.Glass, rgb(58, 66, 80), { Transparency = 0.25, Reflectance = 0.25, CanCollide = false, CastShadow = false }) p.Shape = Enum.PartType.Cylinder p.Size = V(0.04 + i * 0.012, w, w) p.CFrame = CFrame.new(p.Position) * CFrame.Angles(0, 0, math.pi / 2) end end
	-- the porch, with BINGO in bulbs over it
	local p = P.pen("Porch", CFrame.new(R.O + V(0, 0, -47.6)))
	p:b(0, 0, 0, 20, 0.16, 7.2, "stone") for s = -1, 1, 2 do p:b(s * 8.4, 0.1, -2.4, 2, 1.2, 2, "stone") p:c(s * 8.4, 1.3, -2.4, 0.72, 10.4, "white") p:c(s * 8.4, 1.3, -2.4, 0.95, 0.4, "white") p:c(s * 8.4, 11.3, -2.4, 0.98, 0.5, "white") p:b(s * 8.4, 0.1, 2.6, 1.6, 11.7, 1, "white") end
	p:b(0, 11.8, -0.4, 21, 1.5, 7.4, "white") p:b(0, 13.3, -0.4, 21.8, 0.4, 8.2, "dark") for s = -1, 1, 2 do p:raw("WedgePart", nil, V(8, 3.6, 10.9), CFrame.new(s * 5.45, 15.5, -0.4) * CFrame.Angles(0, rad(s * -90), 0), "slate") end p:cz(0, 14.8, -4.5, 0.9, 0.14, "brass") local num = p:b(0, 14.2, -4.62, 1.2, 1.2, 0.05, "brass") P.words(num, nil, "1931", { px = 60, font = P.TITLE, far = 90 })
	for i, l in { "B", "I", "N", "G", "O" } do local x = (3 - i) * 3.4 p:cz(x, 12.55, -4.24, 0.92, 0.3, "redpaint") p:cz(x, 12.55, -4.42, 0.74, 0.1, "bulb", { n = "Letter" .. i }) local q = p:b(x, 11.9, -4.5, 1.3, 1.3, 0.04, "bulb", { t = 1, n = "Sign" .. i }) P.words(q, nil, l, { px = 60, font = P.TITLE, col = rgb(130, 24, 26), glow = true, far = 200 }) for k = 0, 9 do local a = k * 0.628 p:s(x + math.cos(a) * 1.12, 12.55 + math.sin(a) * 1.12, -4.3, 0.2, "bulb", { n = "Bulb", shadow = false }) end end
	p.m.Parent = b.f b:lamp("pendant", 0, 11.8, -48.2, 0, { drop = 1.6, b = 1.6, range = 28, steady = true, shade = "enamel", shadows = false }) for s = -1, 1, 2 do b:lamp("sconce", s * 7.4, 6.4, -45.1, 0, { steady = true, b = 0.9, range = 16 }) end
	for s = -1, 1, 2 do b:put("fern", s * 6.6, 0.16, -49.6, 0, { big = 1.2, seed = 5 + s }) b:put("gnome", s * 10.6, 0, -50.2, s * 20, { coat = s < 0 and "redcloth" or "greencloth", rod = s < 0 }) end b:put("mat", 0, 0.14, -46.2, 0, { w = 8, d = 2.4, text = "SO GLAD YOU CAME" })
	b:put("notice", -14.4, 5.6, -45.05, 0, { w = 5, h = 4, notes = { "BINGO TONIGHT\ndoors 7\neyes down 7.31", "CHILDREN\nEAT FREE", "CHILDREN\nEAT, FREE", "no refunds\nno returns" } })
	-- beds and climbers along the front of the building
	for i, q in { { -26, "rose" }, { -42, "mixed" }, { -62, "rose" }, { -96, "mixed" }, { 30, "rose" }, { 42 + 4, "mixed" }, { 64, "rose" }, { 92, "mixed" } } do b:put("bed", q[1], 0, -47.4, 0, { w = 11, d = 3, kind = q[2], seed = i * 3 }) end
	for _, q in { { -20, 13 }, { -52, 16 }, { -76, 12 }, { 20, 15 }, { 54, 12 }, { 76, 16 } } do G.ivy(b, r, q[1], q[2]) end
	for _, x in { -48, 48 } do b:box("Drainpipe", x - 0.3, 0, -45.7, x + 0.3, 32, -45.1, M.Metal, rgb(48, 60, 54), { CanCollide = false }) end
	-- the old oak and its swing
	local pen = P.pen("Ring", CFrame.new(R.O + V(-44, 0, -82))) for i = 0, 21 do local a = i / 22 * 6.28 pen:raw("Part", nil, V(2.6, 1, 1), CFrame.new(math.cos(a) * 8.6, 0.5, math.sin(a) * 8.6) * CFrame.Angles(0, -a + math.pi / 2, 0), "stone") end pen:c(0, 0, 0, 8.4, 0.7, "leaf", { col = rgb(66, 86, 48) }) pen.m.Parent = b.f pen:hit(12, 1, 12, 0, 0, 0)
	b:put("oaktree", -44, 0.6, -82, 0, { h = 30, seed = 4 }) local limb = P.pen("Limb", CFrame.new(R.O + V(-44, 0, -82))) limb:rod(0, 9.6, 0, 10.6, 11.4, 1, 0.42, "driftwood", { col = rgb(74, 62, 54) }) limb:rod(10.6, 11.4, 1, 13, 12.6, 1.4, 0.22, "driftwood", { col = rgb(74, 62, 54) }) limb.m.Parent = b.f local sw = b:put("swing", -34.6, 1.9, -81.2, 0, { h = 9.3, name = "Swing" }) sw:AddTag("GrandmaSway") sw:SetAttribute("Pivot", V(R.O.X - 34.6, R.O.Y + 11.2, R.O.Z - 81.2)) sw:SetAttribute("Swing", 16)
	-- the villagers' cars. They came. Nobody ever drives away
	for i, q in { { -104, -62, 4, rgb(92, 118, 104) }, { -95, -61.4, -3, rgb(130, 48, 46) }, { -86, -62.2, 2, rgb(206, 192, 156) }, { -77, -61, -5, rgb(70, 92, 124) }, { -67.6, -62.4, 3, rgb(60, 60, 66) }, { -78, -102, 86, rgb(150, 128, 84) } } do b:put("car", q[1], 0, q[2], q[3], { col = q[4], plate = ({ "VPK 50E", "ART 32H", "WIF 88C", "DOT 31D", "BRN 22D", "CLV 77K" })[i] }) end
	-- the other side: where the bus stops, the telephone, somebody's bicycle
	b:put("baysign", 12.6, 0, -78.6, 90, { text = "31" }) b:put("gardenbench", 12.4, 0, -104.4, 180, {}) b:put("luggage", 15.6, 0, -101.4, 210) b:put("phonebox", 41, 0, -51.4, 0, { sign = "OUT OF ORDER.\nSorry dear. G." }) b:put("postbox", 37, 0, -50.4, 0) b:put("bike", 53, 0, -49.8, 82, {}) b:put("bike", 55.6, 0, -50, 96, { col = rgb(70, 110, 150) }) b:put("hopscotch", 62, 0.02, -64, 0) for i = 0, 2 do b:put("dustbin", 86 + i * 2.2, 0, -50.6 - (i % 2), 0) end b:put("gardenbench", 74, 0, -52, 0, {}) b:put("lamppost", 60, 0, -110, 0, { lit = false }) b:put("barrow", 100, 0, -58, 40) b:put("signpost", 9.6, 0, -111, 20, { arms = { "HOME  -", "ST MORWEN" } })
	-- the wall, the railings, the gate
	for s = -1, 1, 2 do for i = 0, 8 do b:put("ironfence", s * (15.4 + i * 11.9), 0, -114.6, 0, { w = 11.2, h = 6 }) b:box("Pier", s * (21.4 + i * 11.9) - 0.6, 0, -115.3, s * (21.4 + i * 11.9) + 0.6, 6.4, -113.9, M.Brick, rgb(112, 66, 52)) end
		b:box("GatePier", s * 9.2 - 1.2, 0, -115.8, s * 9.2 + 1.2, 9, -113.4, M.Brick, rgb(112, 66, 52)) b:box("GateCap", s * 9.2 - 1.5, 9, -116.1, s * 9.2 + 1.5, 9.5, -113.1, M.Concrete, rgb(140, 134, 124)) local ball = b:box("GateBall", s * 9.2 - 0.9, 9.5, -115.5, s * 9.2 + 0.9, 11.3, -113.7, M.Concrete, rgb(140, 134, 124)) ball.Shape = Enum.PartType.Ball end
	local gate = P.pen("GateShut", CFrame.new(R.O + V(0, 0, -114.6))) for i = -8, 8 do gate:c(i * 0.94, 0.3, 0, 0.1, 6.4 + (1 - (i / 8) ^ 2) * 1.8, "iron") gate:s(i * 0.94, 6.8 + (1 - (i / 8) ^ 2) * 1.8, 0, 0.3, "brass", { shadow = false }) end for _, y in { 0.7, 3.4, 6.2 } do gate:b(0, y, 0, 15.8, 0.3, 0.24, "iron") end gate:b(0, 0.3, 0, 0.4, 7.4, 0.36, "iron") for i = 0, 3 do gate:ring(i % 2 * 0.3 - 0.15, 3.4 + i * 0.14, -0.3, 0.6, 0.1, "steel", 8, true) end gate:hit(15.8, 8, 0.6, 0, 0, 0) gate.m.Parent = b.f
	local arch = P.pen("GateArch", CFrame.new(R.O + V(0, 0, -114.6))) for i = 0, 7 do local a, c = math.pi * i / 8, math.pi * (i + 1) / 8 for _, k in { 0, 1.4 } do arch:rod(math.cos(a) * 9, 10 + k + math.sin(a) * 3.4, 0, math.cos(c) * 9, 10 + k + math.sin(c) * 3.4, 0, 0.12, "iron") end end arch.m.Parent = b.f local sg = b:put("signhang", 0, 13.2, -114.3, 180, { w = 13, h = 1.7, text = "ST MORWEN'S VILLAGE HALL", look = "blackpaint", col = rgb(222, 184, 100) }) sg.Name = "GateSign" b:put("signhang", 0, 13.2, -114.9, 0, { w = 13, h = 1.7, text = "ST MORWEN'S VILLAGE HALL", look = "blackpaint", col = rgb(222, 184, 100) })
	for s = -1, 1, 2 do for i = 0, 8 do b:put("hedge", s * 113.4, 0, -110 + i * 7.4, 90, { w = 7.6, h = 6, seed = i + s * 5 }) end end
	-- lamps, and places to find things
	for i, z in { -58, -81, -104 } do for s = -1, 1, 2 do b:lamp("lamppost", s * 8.4, 0, z, 0, { steady = true, b = 1, range = 30, shadows = i == 1 }) end end b:lamp("lamppost", -60, 0, -84, 0, { steady = true, b = 0.9, range = 32 }) b:lamp("lamppost", 46, 0, -84, 0, { steady = true, b = 0.9, range = 32 }) b:lamp("lamppost", 88, 0, -80, 0, { steady = true, b = 0.7, range = 28 })
	for i, q in { { -108, -108 }, { 106, -106 }, { -107, -49.6 }, { 106, -49.6 } } do b:put("crate", q[1], 0, q[2], i * 20, { w = 2.4, h = 1.6, d = 2, lid = true, wood = "oldplanks" }) b:spot("Loot" .. i, q[1], 1.85, q[2]) end
	-- the bus
	local bus = b:put("bus", 24.6, 0, -73.1, 0, { into = area.Props, name = "Bus", dest = "ST MORWEN", num = "31" }) b:spot("Bus", 18.4, 0, -88, 90) area.Props.ExitZone.CFrame = CFrame.new(R.O + V(17.4, 6, -89)) b:shows("Bus", bus)
end

function G.garden()
	local b, area = yard()
	local r = Random.new(77)
	local function path(x1, z1, x2, z2) b:box("Path", x1, 0, z1, x2, 0.1, z2, M.Pebble, rgb(150, 138, 116), { CastShadow = false }) end
	-- steps down to the cellar: the walls round them and the doors laid open
	b:box("Curb", -32.2, 0, 142, -31, 1, 170.5, M.Cobblestone, rgb(110, 104, 96)) b:box("Curb", -25, 0, 142, -23.8, 1, 170.5, M.Cobblestone, rgb(110, 104, 96)) for _, x in { -34, -22 } do b:box("HatchDoor", x - 1.5, 0, 161, x + 1.5, 0.4, 170, M.WoodPlanks, rgb(84, 62, 46)) for _, z in { 163, 168 } do b:box("HatchStrap", x - 1.5, 0.38, z - 0.2, x + 1.5, 0.5, z + 0.2, M.CorrodedMetal, rgb(90, 74, 62), { CanCollide = false }) end end b:put("signpost", -20.6, 0, 172, 0, { h = 5, arms = { "CELLAR  no" } })
	-- paths: door to fountain, to the shed, to the graves
	path(-38, 138, -32.4, 176) path(-38, 171.4, 6, 176) path(-3, 171.4, 3, 192) path(-86, 199, -8, 205) path(8, 196, 40, 202) path(-3, 204, 3, 246) path(3, 228, 36, 233) path(-92, 199, -84, 203)
	b:put("fountain", 0, 0, 198, 0) for i, q in { { 0, 186.6, 180 }, { 0, 209.4, 0 }, { -11.4, 193, 90 + 180 }, { 11.4, 205, 90 } } do b:put("gardenbench", q[1] + (i < 3 and 7 or 0), 0, q[2], q[3], {}) end for i = 0, 3 do local a = i * math.pi / 2 + math.pi / 4 b:put("bed", math.cos(a) * 13, 0, 198 + math.sin(a) * 13, i % 2 == 0 and 45 or -45, { w = 9, d = 3.4, kind = "rose", seed = i * 9 }) end b:put("sundial", -14, 0, 214, 20) b:put("rosearch", -35.2, 0, 144, 0, {}) b:put("rosearch", 0, 0, 180, 0, { seed = 3 }) b:put("rosearch", 24, 0, 199, 90, { seed = 6 })
	-- the kitchen garden: rows of sweetpeas up canes, cabbages, somebody watching over them
	for i = 0, 3 do b:put("bed", -66, 0, 150 + i * 8, 0, { w = 26, d = 3.6, kind = i == 3 and "dead" or "sweetpea", seed = i * 5, n = 22 }) end b:put("scarecrow", -44, 0, 156, -60) b:put("scarecrow", -86, 0, 166, 70) for i = 0, 9 do local x, z = -98 + (i % 5) * 2.8, 150 + math.floor(i / 5) * 3 local pen = P.pen("Cabbage", CFrame.new(R.O + V(x, 0, z))) pen:e(0, 0.5, 0, 1.4, 1.1, 1.4, "leaf", { col = rgb(104, 134, 88) }) for k = 0, 4 do local a = k * 1.256 pen:raw("Part", nil, V(1, 0.1, 1), CFrame.new(math.cos(a) * 0.7, 0.36, math.sin(a) * 0.7) * CFrame.Angles(0, -a, rad(40)), "leaf", { col = rgb(88, 118, 76), shadow = false }) end pen.m.Parent = b.f end
	b:put("barrow", -48, 0, 174, 110) b:put("wateringcan", -52, 0, 172.6, 30) b:put("beehive", -104, 0, 164, 90) b:put("beehive", -104, 0, 169, 90) b:put("beehive", -104, 0, 174, 90) b:put("greenhouse", -66, 0, 228, 180) b:put("well", -40, 0, 188, 20)
	b:put("pond", -34, 0, 232, 0, { r = 9 }) for i, q in { { -42.4, 225, -130, "greencloth" }, { -26, 224.4, 150, "navy" }, { -25, 238, 60, "mustard" }, { -43.4, 239, -50, "redcloth" } } do b:put("gnome", q[1], 0, q[2], q[3], { coat = q[4], rod = i < 3 }) end
	-- the shed, and what's in it
	b:put("shed", -92, 0, 203, -90, { name = "Shed" }) b:put("workbench", -92, 0.18, 208, 0) b:put("mower", -96, 0.18, 199, 60) b:put("shelves", -98.4, 0.18, 203, -90, { w = 5, h = 6, d = 1.4, stuff = "pots", shelves = 4 }) for i = 0, 2 do b:put("broom", -88 + i * 1.6, 0.18, 209.2, 0) end b:put("sack", -87, 0.18, 198, 0, { text = "BONE MEAL" }) b:lamp("cagelamp", -92, 10.6, 203, 0, { drop = 1.6, steady = true, b = 0.8, range = 18 })
	local lever = P.pen("SteamLever", CFrame.new(R.O + V(-90, 0, 197.4)) * CFrame.Angles(0, math.pi, 0)) lever:b(0, 0.18, 0, 2.6, 4.6, 0.5, "iron") lever:cz(0, 3.2, -0.4, 0.7, 0.4, "brass") lever:bar(0, 3.2, -0.6, 0.9, 5.6, -0.8, 0.24, "steel") lever:s(0.95, 5.7, -0.8, 0.6, "redplastic") lever:c(-0.9, 4.6, 0, 0.2, 5, "copper") lever:c(0.9, 4.6, 0, 0.2, 5, "copper") local lp = lever:b(0, 1, -0.28, 2, 0.8, 0.05, "cream") P.words(lp, nil, "STEAM", { px = 50, font = P.TITLE, far = 40 }) lever:hit(2.6, 4.8, 0.8) lever.m.Parent = b.f b:spot("Lever", -90, 3.2, 198, 0) b:shows("Lever", lever.m) b:put("crate", -85.8, 0.18, 207.4, 0, { w = 2, h = 1.6, d = 1.8, lid = true }) b:spot("Loot9", -85.8, 2.05, 207.4)
	-- THE MAZE: 8 by 6, hedges taller than you. x 36..108, z 146..200
	local cw, cd, x0, z0, nx, nz = 9, 9, 36, 146, 8, 6
	local open, seen = {}, {}
	local function key(ax, az, bx, bz) return math.min(ax, bx) .. ":" .. math.min(az, bz) .. ":" .. math.max(ax, bx) .. ":" .. math.max(az, bz) end
	local stack = { { 1, 6 } } seen["1:6"] = true
	while #stack > 0 do local c = stack[#stack] local list = {} for _, d in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } } do local x, z = c[1] + d[1], c[2] + d[2] if x >= 1 and x <= nx and z >= 1 and z <= nz and not seen[x .. ":" .. z] then table.insert(list, { x, z }) end end if #list == 0 then table.remove(stack) else local n = list[r:NextInteger(1, #list)] seen[n[1] .. ":" .. n[2]] = true open[key(c[1], c[2], n[1], n[2])] = true table.insert(stack, n) end end
	for _ = 1, 9 do local x, z = r:NextInteger(1, nx - 1), r:NextInteger(1, nz - 1) if r:NextNumber() < 0.5 then open[key(x, z, x + 1, z)] = true else open[key(x, z, x, z + 1)] = true end end -- a few loops, so nobody gets cornered every time
	local function hedge(x, z, yaw) b:put("hedge", x, 0, z, yaw, { w = 9.9, h = 6.4, d = 2.2, seed = math.floor(x * 3 + z), col = rgb(40, 62, 40) }) end
	for x = 1, nx do for z = 1, nz do local cx, cz = x0 + (x - 0.5) * cw, z0 + (z - 0.5) * cd if x < nx and not open[key(x, z, x + 1, z)] then hedge(cx + cw / 2, cz, 90) end if z < nz and not open[key(x, z, x, z + 1)] then hedge(cx, cz + cd / 2, 0) end if x == 1 and z ~= 6 then hedge(x0, cz, 90) end if x == nx then hedge(x0 + nx * cw, cz, 90) end if z == 1 then hedge(cx, z0, 0) end if z == nz and x ~= nx then hedge(cx, z0 + nz * cd, 0) end end end
	b:put("signpost", 31.6, 0, 191, -30, { h = 6, arms = { "MAZE", "NOBODY'S FINISHED" } }) b:put("rosearch", 36, 0, 195.5, 90, { seed = 9 }) b:put("sundial", 76.5, 0, 168.5, 0) b:put("gnome", 58.5, 0, 150.5, 10, {}) b:put("gnome", 103.5, 0, 159.5, 90, { coat = "navy" }) b:put("dummy", 94.5, 0, 186.5, 200, { dress = "lace", head = "sack", sleeves = true }) b:put("teddy", 85.4, 0, 150.6, 40, { button = true })
	-- THE GRAVES: thirty-one of them, and one that's ready
	for i = 1, 31 do local row, col = math.floor((i - 1) / 8), (i - 1) % 8 local g = G.GRAVES[i] local child = g[3] - g[2] < 14 b:put("grave", 41 + col * 8.8 + (row % 2) * 1.6, 0, 219 + row * 11.6, r:NextNumber(-5, 5), { kind = child and 6 or i == 1 and 4 or (i * 7) % 5 + 1, text = G.graveText(i), seed = i, moss = i < 18, flowers = child or i == 1 or i == 31 }) end
	local gx, gz = 41 + 7 * 8.8 + 1.6, 219 + 3 * 11.6 b:put("grave", gx, 0, gz, 0, { kind = 1, text = "RESERVED\n\n32", mound = false }) b:box("OpenGrave", gx - 1.5, 0.01, gz - 6, gx + 1.5, 0.06, gz - 1, M.SmoothPlastic, rgb(8, 7, 9), { CanCollide = false, CastShadow = false }) b:put("coalheap", gx + 4.4, 0, gz - 3.6, 0, { n = 16, name = "Earth" }) for _, q in b.f:GetChildren() do if q.Name == "Earth" then for _, w in q:GetChildren() do if w:IsA("BasePart") and w.Material == M.Basalt then w.Material, w.Color = M.Ground, rgb(74, 56, 42) end end end end
	b:put("mausoleum", 22, 0, 250, 90 + 180, { text = "PIKE" }) for i = 0, 5 do b:put("ironfence", 35.2, 0, 212 + i * 7.4, 90, { w = 7.4, h = 4.4 }) end b:put("oaktree", 28, 0, 216, 0, { h = 24, seed = 12 }) b:put("oaktree", -8, 0, 236, 40, { h = 26, seed = 21 }) b:put("oaktree", -92, 0, 184, 0, { h = 22, seed = 8 }) b:put("gardenbench", 30, 0, 236, 90, {})
	-- hedges round the edge, lamps, and places to find things
	for i = 0, 22 do b:put("hedge", -110 + i * 10, 0, 259.6, 0, { w = 10.4, h = 6.4, d = 2.6, seed = i }) end for i = 0, 11 do for s = -1, 1, 2 do b:put("hedge", s * 113, 0, 143 + i * 10, 90, { w = 10.4, h = 6.4, d = 2.6, seed = i * 2 + s }) end end
	for i, q in { { -41.6, 146, true }, { -8, 176 }, { 9, 190 }, { -60, 208 }, { 32, 210 }, { 74, 208 }, { -20, 246 }, { -98, 180 } } do b:lamp("lamppost", q[1], 0, q[2], 0, { steady = true, b = 0.8, range = 32, shadows = q[3] }) end
	for i, q in { { 5, -107, 143 }, { 6, 30, 143.4 }, { 7, -106, 253 }, { 8, 107, 254 }, { 10, 85, 154.5 } } do b:put(i % 2 == 0 and "barrel" or "crate", q[2], 0, q[3], i * 17, i % 2 == 0 and { s = 0.62 } or { w = 2.2, h = 1.6, d = 2, lid = true, wood = "oldplanks" }) b:spot("Loot" .. q[1], q[2], 1.85, q[3]) end
	b:spot("Patrol4", -12, 0, 150) b:spot("Patrol5", -60, 0, 184) b:spot("Patrol6", 28, 0, 186) b:spot("Patrol7", 7, 0, 212) b:spot("Patrol8", -60, 0, 246) b:spot("Patrol9", 62, 0, 208.6) b:spot("Patrol10", 0, 0, 252)
end

-- the woods all round: tall dark firs, bare oaks between them
function G.woods(b, list, seed) -- list = { { x1, z1, x2, z2, how many, keep out function }, ... }
	local r, n = Random.new(seed or 5), 0
	local folder = Instance.new("Folder") folder.Name = "Woods"
	for _, q in list do
		local placed = {}
		for _ = 1, q[5] do
			for _ = 1, 12 do
				local x, z = r:NextNumber(q[1], q[3]), r:NextNumber(q[2], q[4]) local fine = true
				for _, o in placed do if (o[1] - x) ^ 2 + (o[2] - z) ^ 2 < 40 then fine = false break end end
				if fine then table.insert(placed, { x, z }) n += 1 if r:NextNumber() < 0.14 then b:put("oaktree", x, -0.2, z, r:NextNumber(0, 360), { h = r:NextNumber(20, 30), seed = n, solid = false, into = folder }) else b:put("spruce", x, -0.4, z, 0, { h = r:NextNumber(26, 46), seed = n, lite = q[6] ~= false, solid = false, into = folder }) end break end
			end
			if n % 24 == 0 then task.wait() end
		end
	end
	folder.Parent = b.f
	return n
end
function G.trees()
	local b = yard()
	return G.woods(b, { { -168, -168, 168, -122, 44 }, { -168, -122, -120, -46, 18 }, { 120, -122, 168, -46, 18 }, { -168, 266, 168, 308, 44 }, { -168, 138, -120, 264, 22 }, { 120, 138, 168, 264, 22 }, { -168, -40, -122, 134, 22 }, { 122, -40, 168, 134, 22 } }, 9)
end
function G.build() G.clear() task.wait() G.front() task.wait() G.garden() task.wait() local n = G.trees() return "trees " .. n .. ", things " .. #workspace.GrandmaGame.Yard:GetDescendants() end
return G
