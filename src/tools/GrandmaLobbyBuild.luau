-- THE LOBBY: the bus station (its four bays are the portals), the square, the graves, Grandma's garden, the Lost Property Office and the woods.
-- Same layout as the old lobby. Edit only: require(...GrandmaLobbyBuild:Clone()).build()
-- Numbers: x and z from the middle of the square (world 400, 6, 0), y from the ground.
local tools = game.ServerStorage.GrandmaV4.Tools
local R = require(tools.GrandmaRooms:Clone())
local Grounds = require(tools.GrandmaGrounds:Clone())
local P, V, M, rgb, rad = R.P, Vector3.new, Enum.Material, Color3.fromRGB, math.rad
local lobby = workspace.GrandmaGame.Lobby
local O = V(400, 6, 0)
local L = {}
local def, K, add, A = P.def, P.K, P.add, CFrame.Angles
local function folder(name, parent) parent = parent or lobby local f = parent:FindFirstChild(name) if f then f:Destroy() end f = Instance.new("Folder") f.Name = name f.Parent = parent return f end
local function space(f) return R.place(lobby, f, "LOBBY", O) end
-- one of the solid-modelled shapes (ReplicatedStorage.GrandmaShapes), put in with a pen
local function shape(p, name, size, cf, look, more)
	look = type(look) == "table" and look or K[look]
	local q = game.ReplicatedStorage.GrandmaShapes[name]:Clone()
	q.Name, q.Size, q.CFrame, q.Material, q.Color, q.Transparency, q.CastShadow = "Part", size, p.cf * cf, look[1], look[2], look[3] or 0, math.max(size.X, size.Y, size.Z) > 0.8
	for k, v in more or {} do q[k] = v end
	q.Parent = p.m
	return q
end

---------------------------------------------------------------- special things for the lobby
-- somebody to wear the hats in the shop: a shop dummy with a real Head and Torso (GrandmaAmbient dresses it)
def("mannequin", false, function(p, o)
	p:c(0, 0, 0, 0.9, 0.16, "dark") p:c(0, 0.1, 0, 0.09, 0.9, "brass") p:c(0, 0.9, 0, 0.5, 0.12, "dark") local t = p:b(0, 1, 0, 1.5, 1.5, 0.85, "linen", { n = "Torso" }) t.Transparency = 1 p:e(0, 1.75, 0, 1.5, 1.7, 0.95, "linen") p:c(0, 2.4, 0, 0.18, 0.4, "bone") local h = p:s(0, 3.2, 0, 1.2, "bone", { n = "Head" }) h.CastShadow = true for s = -1, 1, 2 do p:s(s * 0.2, 3.28, -0.55, 0.1, "black", { shadow = false }) end p:b(0, 2.96, -0.58, 0.2, 0.04, 0.04, "oxblood", { shadow = false }) p.m:SetAttribute("Hat", o.hat) p.m:AddTag("GrandmaStandIn")
end)
def("topiary", { 1.6, 5, 1.6 }, function(p, o) local g = { col = rgb(52, 78, 46) } p:b(0, 0, 0, 1.7, 1.4, 1.7, "white") p:b(0, 1.36, 0, 1.9, 0.2, 1.9, "white") p:b(0, 1.5, 0, 1.5, 0.12, 1.5, "soil") p:c(0, 1.5, 0, 0.12, 4.6, "tweed") if o.shape == "teapot" then p:e(0, 4.2, 0, 3, 2.5, 3, "leaf", g) p:s(0, 5.7, 0, 0.7, "leaf", g) p:bend({ { -1.3, 3.9, 0 }, { -2.2, 4.4, 0 }, { -2.5, 5.2, 0 } }, 0.26, "leaf", g) p:bend({ { 1.3, 4.8, 0 }, { 2.3, 4.8, 0 }, { 2.3, 3.8, 0 }, { 1.3, 3.5, 0 } }, 0.22, "leaf", g) else for i, d in { 2.6, 1.9, 1.3 } do p:s(0, 2.9 + (i - 1) * 1.55, 0, d, "leaf", g) end end end)
-- everybody's grandma, in bronze. Her head is its own model, so it can turn when you're not looking
def("statue", { { 9, 1.2, 9, 0, 0, 0 }, { 4.4, 5, 4.4, 0, 1.2, 0 } }, function(p, o)
	local bronze = { M.Metal, rgb(92, 116, 98), 0, 0.04 } local bronze2 = { M.CorrodedMetal, rgb(104, 122, 100), 0, 0 }
	p:b(0, 0, 0, 10, 0.5, 10, "stone") p:b(0, 0.5, 0, 8, 0.6, 8, "stone") p:b(0, 1.1, 0, 5, 0.5, 5, "marble") p:b(0, 1.6, 0, 4.2, 4.2, 4.2, "stone") p:b(0, 5.8, 0, 4.9, 0.5, 4.9, "marble")
	for i = 0, 3 do local cf = A(0, rad(i * 90), 0) local q = p:raw("Part", nil, V(3.4, 3, 0.08), cf * CFrame.new(0, 3.7, -2.14), "brass") P.words(q, nil, ({ "MABEL PIKE\nEVERYBODY'S GRANDMA\n\n1912 - ", "SHE NEVER FORGETS\nA NUMBER", "ERECTED BY\nTHE PEOPLE OF\nST MORWEN\nwho had no choice", "31" })[i + 1], { px = 50, font = P.TITLE, col = rgb(50, 26, 16), far = 60 }) end
	local y = 6.3 for i = 0, 7 do p:c(0, y + i * 0.55, 0, 1.75 - i * 0.12, 0.58, i % 2 == 0 and bronze or bronze2) end p:c(0, y + 4.3, 0, 0.86, 0.5, bronze) p:e(0, y + 5.6, 0, 2.3, 2.5, 1.7, bronze) p:e(0, y + 6.1, 0.1, 2.9, 1.6, 2, bronze2) p:b(0, y + 1.2, -1.5, 1.7, 3.2, 0.2, bronze2)
	p:rod(1.1, y + 6.2, -0.1, 1.9, y + 4.9, -0.9, 0.4, bronze) p:rod(1.9, y + 4.9, -0.9, 1.6, y + 5.4, -2.1, 0.33, bronze) p:s(1.55, y + 5.5, -2.3, 0.7, bronze) p:rod(-1.1, y + 6.2, -0.1, -2, y + 5, -0.8, 0.4, bronze) p:rod(-2, y + 5, -0.8, -1.7, y + 5.9, -1.9, 0.33, bronze) p:s(-1.65, y + 6, -2.1, 0.7, bronze) local ball = p:s(-1.65, y + 7, -2.2, 1.5, "bone") local n = p:b(-1.65, y + 6.6, -2.97, 0.8, 0.8, 0.04, "bone") P.words(n, nil, "32", { px = 60, font = P.TITLE, col = rgb(120, 24, 26), far = 90 }) p:c(1.55, y + 5.8, -2.35, 0.5, 0.08, bronze) p:c(1.55, y + 5.86, -2.35, 0.36, 0.5, bronze)
	-- the head
	local head = P.pen("StatueHead", p.cf * CFrame.new(0, y + 7.1, 0)) head:c(0, -0.6, 0, 0.36, 0.7, bronze) head:e(0, 0.75, 0, 1.7, 2, 1.7, bronze) head:e(0, 1.05, 0.15, 2, 1.8, 1.8, bronze2) head:s(0, 2.1, 0.3, 1, bronze2) for s = -1, 1, 2 do head:ring(s * 0.4, 0.85, -0.86, 0.32, 0.06, "brass", 10, true) head:s(s * 0.4, 0.85, -0.7, 0.34, bronze) head:e(s * 0.5, 0.42, -0.62, 0.5, 0.36, 0.4, bronze) end head:e(0, 0.62, -0.86, 0.32, 0.5, 0.36, bronze) head:bend({ { -0.44, 0.24, -0.72 }, { -0.2, 0.1, -0.84 }, { 0.2, 0.1, -0.84 }, { 0.44, 0.24, -0.72 } }, 0.06, "black") head.m:AddTag("GrandmaStatue") head.m.Parent = p.m
end)
def("bandstand", { { 20, 1.3, 20, 0, 0, 0 } }, function(p, o)
	local n = 8 for i = 0, n - 1 do local a = (i + 0.5) / n * 6.283 local x, z = math.cos(a) * 9.4, math.sin(a) * 9.4 local b = (i + 1.5) / n * 6.283 local x2, z2 = math.cos(b) * 9.4, math.sin(b) * 9.4 p:c(x, 1.2, z, 0.3, 10, "white") p:c(x, 1.2, z, 0.5, 0.8, "white") p:c(x, 10.6, z, 0.52, 0.5, "brass") for s = 0, 1 do p:bend({ { x * (1 - s * 0.0), 9, z }, { x + (x2 - x) * 0.13, 10.4, z + (z2 - z) * 0.13 } }, 0.1, "white") end if i ~= 5 then p:rod(x, 4, z, x2, 4, z2, 0.14, "white") p:rod(x, 1.8, z, x2, 1.8, z2, 0.1, "white") for k = 1, 7 do local t = k / 8 p:c(x + (x2 - x) * t, 1.8, z + (z2 - z) * t, 0.07, 2.2, "white", { shadow = false }) end end
		local mid = a + math.pi / n p:raw("Part", nil, V(7.4, 1.3, 0.5), CFrame.new(math.cos(mid) * 8.7, 0.62, math.sin(mid) * 8.7) * A(0, -mid + math.pi / 2, 0), "brick") p:raw("WedgePart", nil, V(8.2, 4, 10), CFrame.new(math.cos(mid) * 5, 13.1, math.sin(mid) * 5) * A(0, -mid - math.pi / 2, 0), i % 2 == 0 and "redpaint" or "cream") p:raw("Part", nil, V(8, 0.9, 0.3), CFrame.new(math.cos(mid) * 9.6, 10.9, math.sin(mid) * 9.6) * A(0, -mid + math.pi / 2, 0), "white") for k = -2, 2 do p:raw("Part", nil, V(1.2, 0.8, 0.14), CFrame.new(math.cos(mid) * 9.85, 10.3 - math.abs(k % 2) * 0.2, math.sin(mid) * 9.85) * A(0, -mid + math.pi / 2, 0) * CFrame.new(k * 1.4, 0, 0), k % 2 == 0 and "redpaint" or "cream", { shadow = false }) end end
	p:c(0, 1.05, 0, 9.3, 0.25, "planks") p:c(0, 14.8, 0, 1.4, 0.6, "white") p:c(0, 15.3, 0, 0.8, 1, "white") p:s(0, 16.8, 0, 1.2, "brass") p:rod(0, 17, 0, 0, 19, 0, 0.06, "brass") p:c(0, 11.2, 0, 9.2, 0.16, "cream") for i = 0, 7 do local a = i / 8 * 6.283 p:s(math.cos(a) * 6, 11, math.sin(a) * 6, 0.4, "bulb", { shadow = false }) end local b = p:s(0, 10.7, 0, 0.7, "bulb", { n = "Bulb" }) p:light(b, rgb(255, 204, 138), 1.2, 26)
end)

---------------------------------------------------------------- THE BUS STATION
local BAYS = {
	{ -31.5, "NORMAL", rgb(112, 28, 34), rgb(228, 216, 184), "ST MORWEN", "1" }, { -10.5, "HARD", rgb(36, 74, 56), rgb(226, 216, 190), "ST MORWEN", "2" }, { 10.5, "HARD", rgb(36, 54, 92), rgb(222, 214, 196), "ST MORWEN", "3" }, { 31.5, "NIGHTMARE", rgb(20, 18, 22), rgb(86, 16, 22), "GRANDMA", "4" },
}
function L.station()
	local old = lobby:FindFirstChild("HallFront") if old then old:Destroy() end
	for _, n in { "Minibus", "StopSign", "StopPole" } do local x = lobby:FindFirstChild(n) if x then x:Destroy() end end
	local f = folder("BusStation") local b = space(f)
	-- the building: long, low and tiled, with a clock tower in the middle
	b:box("Body", -43, 0, -92, 43, 15, -63, M.Brick, rgb(122, 74, 58)) b:box("Plinth", -43.4, 0, -92.4, 43.4, 2.2, -62.6, M.CeramicTiles, rgb(40, 70, 60)) b:box("Band", -43.3, 2.2, -92.3, 43.3, 3, -62.7, M.CeramicTiles, rgb(216, 204, 172)) b:box("Band", -43.5, 12.6, -92.5, 43.5, 15, -62.5, M.Concrete, rgb(214, 202, 172)) b:box("Coping", -44, 15, -93, 44, 15.8, -62, M.Concrete, rgb(180, 168, 142)) for i = 0, 2 do b:box("Stripe", -43.7, 13 + i * 0.6, -92.6, 43.7, 13.2 + i * 0.6, -62.36, M.Metal, rgb(48, 78, 66), { CastShadow = false }) end
	b:box("Tower", -8, 0, -78, 8, 36, -62.2, M.Brick, rgb(122, 74, 58)) for s = -1, 1, 2 do b:box("TowerRib", s * 7 - 0.7, 2.2, -62.4, s * 7 + 0.7, 38, -61.2, M.Concrete, rgb(214, 202, 172)) b:box("TowerRib", s * 4.6 - 0.4, 15.8, -62.4, s * 4.6 + 0.4, 34, -61.5, M.Concrete, rgb(214, 202, 172)) end for i = 0, 2 do b:box("Step", -8.6 + i * 1.6, 36 + i * 1.4, -78.6 + i * 1.6, 8.6 - i * 1.6, 37.4 + i * 1.4, -61.6 - i * 1.4, M.Concrete, rgb(206, 194, 164)) end b:box("Mast", -0.2, 40, -70.2, 0.2, 48, -69.8, M.Metal, rgb(60, 60, 64)) local red = b:box("MastLight", -0.5, 48, -70.5, 0.5, 49, -69.5, M.Neon, rgb(230, 40, 36), { Shape = Enum.PartType.Ball }) red:AddTag("GrandmaBlink")
	local face = P.pen("TowerClock", CFrame.new(O + V(0, 30, -61.9)) * A(0, math.pi, 0)) face:cz(0, 0, 0, 3.4, 0.4, "brass") local dial = face:cz(0, 0, -0.16, 3.1, 0.3, "bulb") dial.Color = rgb(255, 236, 190) face:light(dial, rgb(255, 224, 160), 1, 20) for i = 0, 11 do local a = rad(i * 30) face:raw("Part", nil, V(0.18, i % 3 == 0 and 0.8 or 0.4, 0.08), CFrame.new(math.sin(a) * 2.5, math.cos(a) * 2.5, -0.36) * A(0, 0, -a), "black", { shadow = false }) end face:bar(0, 0, -0.42, 0.95, -1.2, -0.42, 0.24, "black") face:bar(0, 0, -0.46, -0.24, -2.4, -0.46, 0.16, "black") face:cz(0, 0, -0.5, 0.26, 0.14, "redplastic") face.m.Parent = f
	for i, l in { "B", "U", "S" } do b:put("signhang", 0, 25.4 - i * 2.7, -61.9, 180, { w = 2.6, h = 2.5, text = l, look = "greenmetal", edge = "brass", col = rgb(255, 226, 150), glow = true, far = 220 }) end
	-- shopfront windows, lit from inside, with people's shapes in one of them
	for i, x in { -37, -27.4, -17.8, 17.8, 27.4, 37 } do b:box("WindowFrame", x - 3.9, 3.4, -62.9, x + 3.9, 11.8, -62.3, M.Metal, rgb(48, 78, 66)) local g = b:box("WindowGlow", x - 3.5, 3.8, -62.5, x + 3.5, 11.4, -62.1, M.Neon, rgb(176, 128, 66)) g.CastShadow = false for k = 1, 2 do b:box("Glazing", x - 3.5 + k * 2.33 - 0.09, 3.8, -62.14, x - 3.5 + k * 2.33 + 0.09, 11.4, -61.98, M.Metal, rgb(48, 78, 66)) end for k = 1, 2 do b:box("Glazing", x - 3.5, 3.8 + k * 2.5, -62.14, x + 3.5, 3.94 + k * 2.5, -61.98, M.Metal, rgb(48, 78, 66)) end
		if i == 2 or i == 5 then local s = P.pen("Shape", CFrame.new(O + V(x + 1, 3.8, -62.02))) local ink = { M.SmoothPlastic, rgb(38, 24, 18), 0, 0 } s:b(0, 0, 0, 2, 2.6, 0.08, ink) s:cz(0, 3.2, 0, 0.75, 0.08, ink) s:cz(0, 4.1, 0, 0.42, 0.08, ink) s.m.Parent = f end local l = Instance.new("PointLight") l.Color, l.Brightness, l.Range = rgb(255, 196, 120), 0.7, 14 l.Parent = g end
	-- the doors (shut) and the boards over them
	b:box("DoorFrame", -5, 0, -62.4, 5, 10, -61.7, M.Metal, rgb(48, 78, 66)) for s = -1, 1, 2 do b:box("Door", s * 2.35 - 2.2, 0.2, -61.9, s * 2.35 + 2.2, 9.6, -61.5, M.Wood, rgb(74, 46, 36)) b:box("DoorGlass", s * 2.35 - 1.5, 4.6, -61.6, s * 2.35 + 1.5, 8.8, -61.44, M.Glass, rgb(200, 170, 110), { Transparency = 0.2 }) b:box("DoorBar", s * 2.35 - 1.7, 3.8, -61.5, s * 2.35 + 1.7, 4.1, -61.2, M.Metal, rgb(186, 146, 74)) end b:put("signhang", 2.3, 6.8, -61.3, 180, { w = 2, h = 1.2, text = "CLOSED\nuntil morning", look = "paper", font = P.HAND })
	b:put("departures", 0, 13.6, -61.0, 180, { w = 20, h = 6.4 })
	b:put("ticketwindow", -12.4, 0, -61.3, 180, {}) b:put("vending", 12, 0, -61, 180) b:put("scales", 15.4, 0, -60.8, 180) b:put("leaflets", -41, 0, -61.6, 180) b:put("honours", 22.6, 7.4, -61.86, 180, { w = 0.2, h = 0.2, solid = false }):Destroy()
	for i, q in { { -32.2, "VISIT ST MORWEN\n\nyou'll never\nwant to leave", "duckegg" }, { -22.6, "GRANDMA'S\nBINGO NIGHT\n\nEVERY night.", "yellowpaint" }, { 22.6, "MISSING\n\nPETER COE, 9\n\nlast seen on\nTHE LAST BUS", "white" }, { 32.2, "KEEP YOUR\nTICKET.\n\nSHE WILL\nKEEP YOU.", "redpaint" } } do b:put("signhang", q[1], 7.4, -62.1, 180, { w = 1.7, h = 4.2, text = q[2], look = q[3], col = q[3] == "redpaint" and rgb(240, 226, 196) or rgb(60, 24, 24), far = 40 }) end
	-- the canopy over the bays
	b:put("shelter", 0, 0, -53.4, 180, { w = 88, d = 16, h = 14.4, name = "Canopy" }) for i = 0, 7 do local x = -38.5 + i * 11 b:put("pendant", x, 14.6, -52, 0, { drop = 1.6, b = 0.9, range = 24, shadows = false, shade = "greenmetal" }) end
	b:box("Forecourt", -46, -0.4, -62, 46, 0.06, -20, M.Asphalt, rgb(62, 62, 66)) for i = 0, 15 do b:box("KerbStone", -46 + i * 5.75, 0, -20.6, -40.3 + i * 5.75, 0.2, -19.6, M.Concrete, rgb(134, 128, 118), { CanCollide = false }) end
	-- four bays, four buses
	local portals = lobby.Portals
	local signs = {} for _, m in portals:GetChildren() do signs[m.Name] = m.Sign:Clone() end
	portals:ClearAllChildren()
	for i, q in BAYS do
		local x = q[1] local m = Instance.new("Model") m.Name = "Portal" .. i m:SetAttribute("Mode", q[2])
		local pb = R.place(lobby, m, "LOBBY", O)
		local lo, hi = { M.SmoothPlastic, q[3], 0, 0.06 }, { M.SmoothPlastic, q[4], 0, 0.05 }
		local bus = pb:put("bus", x, 0.06, -44.4, 180, { lo = lo, hi = hi, dest = q[5], num = i == 4 and "32" or "31", name = "Bus" }) bus:SetAttribute("Bay", i)
		if i == 4 then for _, d in bus:GetDescendants() do if d.Name == "CabinLight" then d.Color = rgb(224, 40, 34) local l = d:FindFirstChildOfClass("PointLight") if l then l.Color = rgb(255, 40, 30) end elseif d.Name == "Headlight" then d.Color = rgb(255, 90, 70) for _, s in d:GetDescendants() do if s:IsA("SpotLight") then s.Color = rgb(255, 80, 60) end end end end bus:AddTag("GrandmaFlicker") end
		-- the island you queue on, beside the open door
		pb:box("Island", x + 5.4, 0, -60, x + 11.2, 0.5, -25.4, M.Concrete, rgb(128, 122, 112)) pb:box("IslandEdge", x + 5.2, 0, -60.2, x + 11.4, 0.4, -25.2, M.Concrete, rgb(210, 200, 170))
		pb:box("Pad", x + 5.5, 0.5, -34, x + 11.1, 0.56, -25.6, M.SmoothPlastic, rgb(214, 172, 60), { CanCollide = false }) pb:box("PadInner", x + 5.9, 0.52, -33.6, x + 10.7, 0.62, -26, M.Concrete, rgb(96, 90, 82), { CanCollide = false }) local words = pb:box("PadWords", x + 6.1, 0.6, -33.2, x + 10.5, 0.66, -26.4, M.Concrete, rgb(96, 90, 82), { CanCollide = false }) P.words(words, Enum.NormalId.Top, "ALL\nABOARD", { px = 40, font = P.TITLE, col = rgb(230, 190, 80), far = 60 }) words.Size = V(6.8, 0.06, 4.4) words.CFrame = CFrame.new(words.Position) * A(0, -math.pi / 2, 0) words:SetAttribute("Turned", 2)
		pb:put("baysign", x + 10.4, 0.5, -24.8, 180, { text = q[6] }) pb:put("gardenbench", x + 10.1, 0.5, -45, 90, {}) for _, z in { -36, -40 } do pb:put("ironfence", x + 10.9, 0.5, z, 90, { w = 3.8, h = 3.4 }) end if i % 2 == 0 then pb:put("luggage", x + 9.4, 0.5, -52, 200, { a = ({ "Tom, 9", "Vera, 8", "Joan, 10", "YOU" })[i], b = ({ "Edie, 7", "Ivy, 8", "Sue, 6", "" })[i] }) else pb:put("bin", x + 10, 0.5, -52, 0, { full = true }) end
		for k = 0, 5 do pb:box("BayLine", x - 4.4 + k * 1.6, 0.05, -24.6, x - 3.8 + k * 1.6, 0.09, -21.4, M.SmoothPlastic, rgb(214, 172, 60), { CanCollide = false, CastShadow = false }) end
		local zone = pb:box("Zone", x + 4.4, 0, -34.4, x + 11.4, 11, -25.2, M.SmoothPlastic, rgb(255, 255, 255), { Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false })
		-- how many aboard: the same screen as before, on a proper board
		local s = signs["Portal" .. i] or signs.Portal1 s.Size = V(6.4, 3.8, 0.4) s.CFrame = CFrame.new(O + V(x + 8.2, 12.4, -25.4)) s.Transparency = 0 s.Material, s.Color = M.SmoothPlastic, rgb(24, 23, 27) s.Parent = m
		pb:box("SignFrame", x + 4.8, 10.3, -25.9, x + 11.6, 14.5, -25.62, M.Metal, rgb(48, 78, 66)) for _, d in { 5.2, 11.2 } do pb:box("SignPost", x + d - 0.14, 0.5, -25.94, x + d + 0.14, 14.5, -25.66, M.Metal, rgb(48, 78, 66)) end local lamp = pb:box("SignLamp", x + 5.6, 14.6, -25.4, x + 10.8, 14.8, -24.9, M.Neon, i == 4 and rgb(230, 50, 40) or rgb(255, 214, 150), { CanCollide = false }) local l = Instance.new("PointLight") l.Color, l.Brightness, l.Range = lamp.Color, 1, 18 l.Parent = lamp
		m.Parent = portals
	end
end

---------------------------------------------------------------- THE SQUARE
function L.square()
	for _, c in lobby:GetChildren() do local n = c.Name if n:find("^Mem") or n == "Candle" or n == "Flame" or n:find("^Bench") or n == "BareTree" or n == "PhoneBox" or n == "Bandstand" or n == "StreetLamps" or n == "FairyLights" or n:find("^Board%a") or n == "Board" or n == "Poster" then if n ~= "Boards" then c:Destroy() end end end
	local f = folder("Square") local b = space(f) local r = Random.new(8)
	b:put("statue", 0, 0, 0, 180) for i = 0, 11 do local a = i / 12 * 6.283 b:put("candle", math.cos(a) * 4.4, 0.5, math.sin(a) * 4.4, 0, { h = r:NextNumber(0.3, 0.8), glow = i % 4 == 0, range = 9 }) end b:put("vase", 2.6, 1.1, 2.9) b:put("vase", -2.8, 1.1, 2.6, 0, { seed = 3 }) b:put("teddy", 0.6, 1.1, 3.1, 170, { button = true })
	for i = 0, 27 do local a = i / 28 * 6.283 b:box("Sett", math.cos(a) * 9 - 0.7, 0, math.sin(a) * 9 - 0.7, math.cos(a) * 9 + 0.7, 0.05, math.sin(a) * 9 + 0.7, M.Slate, rgb(86, 84, 88), { CanCollide = false, CastShadow = false, Rotation = V(0, -math.deg(a), 0) }) end
	local bs = folder("Bandstand") local bb = space(bs) bb:put("bandstand", 46, -0.2, 2, 0) bb:put("sidetable", 46, 1.1, 2, 0) bb:put("gramophone", 46, 3.65, 2, -90, { name = "LobbyGramophone" }) for i, q in { { 41, -1, 60 }, { 50.6, 6, -120 }, { 42, 7, 140 } } do bb:put("chair", q[1], 1.1, q[2], q[3], { wood = "white" }) end bb:put("mic", 40.6, 1.1, 3.2, 90)
	-- benches (Reg and Ivy sit on two of them), lamps, telephone, notices
	b:put("gardenbench", -14, 0, -20.2, 180, { seat = false }) b:put("gardenbench", 20, 0, 30, 0, { seat = false }) b:put("gardenbench", 14, 0, -20.2 + 0, 180, {}) b:put("gardenbench", -20, 0, 30, 0, {}) b:put("gardenbench", -28, 0, 8, -90, {}) b:put("gardenbench", 27, 0, 14, 90, {})
	for i, q in { { -24, -14 }, { 24, -14 }, { -11, 22 }, { 11, 22 }, { -30, 26 }, { 32, 26 }, { -40, 50.6 }, { -14, 50.6 }, { 13, 50.6 }, { 46, 50.6 }, { 74, 50.6 }, { -66, 50.6 }, { 62, -6 }, { -28, -2 - 8 } } do b:put("lamppost", q[1], 0, q[2], 0, { b = 1, range = 30, shadows = i <= 4 }) end
	b:put("phonebox", -26.4, 0, 45.6, 180, { sign = "it only rings\nit never\nanswers" }) b:put("postbox", -21.6, 0, 47.4, 180) b:put("signpost", 7.6, 0, 42, 25, { arms = { "BUS STATION", "THE GARDEN", "CHURCH", "HOME  -" }, h = 8.4 }) b:put("bike", -32, 0, 46.6, 84, {})
	b:put("notice", -16, 6.4, 20.04, 180, { w = 7.4, h = 5, seed = 12, notes = { "HOW TO PLAY\n1. get on a bus\n2. do what\nGrandma says", "3. until the\nlights go out\n4. then don't", "DON'T RUN\nshe hears it", "HAVE YOU SEEN\nany of them?", "Lost teddy.\nOne eye.", "BINGO\nTONIGHT\n(again)" } }) for s = -1, 1, 2 do b:box("NoticeLeg", -16 + s * 3.6 - 0.2, 0, 19.7, -16 + s * 3.6 + 0.2, 9.4, 20.1, M.Wood, rgb(66, 44, 34)) end b:box("NoticeRoof", -20.4, 9.3, 18.7, -11.6, 9.6, 21.1, M.Slate, rgb(70, 70, 76)) b:put("sconce", -16, 8.7, 20.1, 180, { b = 0.8, range = 12 })
	for i, q in { { 45.6, -40, 26 }, { -44, 38, 28 }, { 78, 38, 26 }, { -48, 22, 24 }, { 60, 32, 24 } } do b:put("oaktree", q[1], -0.2, q[2], i * 60, { h = q[3], seed = i * 4 }) end b:put("car", 62, 0.1, 57.6, 90, { col = rgb(92, 118, 104), plate = "REG 22B" }) b:put("car", -44, 0.1, 64, -90, { col = rgb(206, 192, 156), plate = "IVY 08L" }) for i = 0, 2 do b:put("dustbin", 86 - i * 2.4, 0, 74.4, 0) end
	for _, q in { { -9, 34, 4 }, { 18, -8, 5 }, { -33, 57, 6 }, { 30, 62, 5 } } do for i = 0, 2 do local w = q[3] * (1 - i * 0.22) b:box("Puddle", q[1] - w / 2 + i * 0.7, 0.04, q[2] - w * 0.36 + i * 0.4, q[1] + w / 2 + i * 0.7, 0.13 + i * 0.012, q[2] + w * 0.36 + i * 0.4, M.Glass, rgb(58, 66, 80), { Transparency = 0.25, Reflectance = 0.25, CanCollide = false, CastShadow = false }) end end
	-- bunting from the bandstand to the station
	for i, q in { { 37, 12, 2, 8, 15.4, -48 }, { 46, 12, -7, 40, 15.4, -48 }, { -11, 11, 22, 11, 11, 22 } } do local a, c = V(q[1], q[2], q[3]), V(q[4], q[5], q[6]) local n = math.floor((c - a).Magnitude / 2.2) local prev = a for k = 1, n do local t = k / n local pt = a:Lerp(c, t) - V(0, math.sin(t * math.pi) * 2.4, 0) local s = b:box("String", 0, 0, 0, 0.05, 0.05, (pt - prev).Magnitude, M.Fabric, rgb(200, 190, 170), { CanCollide = false, CastShadow = false }) s.CFrame = CFrame.lookAt(O + (pt + prev) / 2, O + pt) local w = Instance.new("WedgePart") w.Name, w.Anchored, w.CanCollide, w.CastShadow, w.Size, w.Material, w.Color = "Flag", true, false, false, V(0.06, 1.1, 0.9), M.Fabric, ({ rgb(150, 40, 40), rgb(210, 190, 150), rgb(60, 90, 80), rgb(190, 146, 66) })[k % 4 + 1] w.CFrame = CFrame.lookAt(O + (pt + prev) / 2 - V(0, 0.6, 0), O + pt - V(0, 0.6, 0)) * A(math.pi, 0, 0) w.Parent = f prev = pt end end
end

---------------------------------------------------------------- THE GRAVES
function L.graves()
	local f = folder("Graveyard") local b = space(f) local r = Random.new(3)
	for i = 1, 20 do local row, col = math.floor((i - 1) / 5), (i - 1) % 5 local g = Grounds.GRAVES[i] local child = g[3] - g[2] < 14 b:put("grave", -81 + col * 9 + (row % 2) * 1.8, 0, -20 + row * 14.6 + (row >= 2 and 5 or 0), -90 + r:NextNumber(-5, 5), { kind = child and 6 or i == 1 and 4 or (i * 7) % 5 + 1, text = Grounds.graveText(i), seed = i, moss = i > 8, flowers = child or i == 1 }) end
	for i = 0, 5 do b:put("ironfence", -34, 0, -28.4 + i * 4.6 - (i > 4 and 0 or 0), 90, { w = 4.6, h = 4.6 }) end for i = 0, 5 do b:put("ironfence", -34, 0, 9.6 + i * 4.6, 90, { w = 4.6, h = 4.6 }) end b:put("ironfence", -61, 0, -31, 0, { w = 53, h = 4.6 }) for s = -1, 1, 2 do b:box("GatePier", -34.9, 0, s * 5.2 - 0.9, -33.1, 6.4, s * 5.2 + 0.9, M.Brick, rgb(112, 66, 52)) local ball = b:box("GateBall", -34.7, 6.4, s * 5.2 - 0.7, -33.3, 7.8, s * 5.2 + 0.7, M.Concrete, rgb(140, 134, 124)) ball.Shape = Enum.PartType.Ball end b:put("signhang", -33.5, 7.8, 0, -90, { w = 8.4, h = 1.2, text = "ST MORWEN'S CHURCHYARD", look = "blackpaint", col = rgb(222, 184, 100) }) for _, z in { -4.4, 4.4 } do b:box("SignRod", -33.8, 6, z - 0.1, -33.6, 8.6, z + 0.1, M.Metal, rgb(36, 36, 40)) end
	b:put("mausoleum", -78, 0, 42, -90 - 90, { text = "PIKE" }) b:put("oaktree", -58, -0.2, 45, 0, { h = 26, seed = 6 }) b:put("oaktree", -86, -0.2, -28, 0, { h = 24, seed = 16 }) b:put("lamppost", -56, 0, 2, 0, { b = 0.8, range = 26 }) b:put("lamppost", -80, 0, 4, 0, { b = 0.6, range = 24 }) b:put("gardenbench", -47, 0, -3.6, 0, {}) b:put("barrow", -45, 0, 32, 40) b:box("OpenGrave", -48.4, 0.12, 36.6, -43.4, 0.17, 39.6, M.SmoothPlastic, rgb(8, 7, 9), { CanCollide = false, CastShadow = false }) b:put("grave", -42, 0, 38.1, 90, { kind = 1, text = "RESERVED\n\n32", mound = false })
end

---------------------------------------------------------------- GRANDMA'S GARDEN
function L.garden()
	local g = lobby.Garden
	for _, c in g:GetChildren() do local n = c.Name if n == "BareTree" or n == "Fountain" or n == "FountainWater" or n:find("^Bench") or n == "LowHedge" or n == "Rose" or n == "Topiary" or n:find("^Shop") and n ~= "ShopSpot" or n == "Stall" or n == "LedgerStand" or n:find("^Arch") or n == "New" then c:Destroy() end end
	local f = folder("New", g) local b = space(f)
	-- the way in: an arch of roses and hedges either side
	b:put("rosearch", 89, 0, 4, 90, { seed = 2, scale = 1.35 }) b:put("signhang", 88, 12.4, 4, 90, { w = 9, h = 1.6, text = "GRANDMA'S GARDEN", look = "white", col = rgb(120, 24, 40) }) for i, z in { -52, -42, -32, -22, -12, 18, 28, 38, 48, 58 } do b:put("hedge", 90.4, 0, z, 90, { w = 10.4, h = 6, seed = i }) end for i = 0, 10 do b:put("hedge", 96 + i * 10.2, 0, -55.6, 0, { w = 10.6, h = 6, seed = i }) b:put("hedge", 96 + i * 10.2, 0, 67.4, 0, { w = 10.6, h = 6, seed = i + 20 }) end
	b:box("Path", 88, 0, -0.5, 190, 0.1, 8.5, M.Pebble, rgb(156, 142, 118)) b:box("Path", 140.6, 0, -44, 149.4, 0.1, 40, M.Pebble, rgb(156, 142, 118)) b:box("Path", 104, 0, 28, 176, 0.09, 35.6, M.Pebble, rgb(150, 136, 112)) b:box("Path", 98, 0, -43, 196, 0.09, -35, M.Pebble, rgb(150, 136, 112))
	b:put("fountain", 145, 0, 4, 0, { scale = 1.25 }) for i = 0, 3 do local a = i * math.pi / 2 + math.pi / 4 b:put("bed", 145 + math.cos(a) * 16, 0, 4 + math.sin(a) * 16, i % 2 == 0 and 45 or -45, { w = 13, d = 4, kind = i % 2 == 0 and "rose" or "mixed", seed = i * 9 }) end
	for i, q in { { 112, -15, "ball" }, { 124, -15, "teapot" }, { 166, -15, "teapot" }, { 178, -15, "ball" }, { 112, 18, "teapot" }, { 126, 20, "ball" }, { 164, 20, "ball" }, { 178, 18, "teapot" } } do b:put("topiary", q[1], 0, q[2], i * 40, { shape = q[3] }) end for i, q in { { 118, -15 }, { 172, -15 }, { 119, 19 }, { 171, 19 } } do b:put("hedge", q[1], 0, q[2], 0, { w = 9, h = 2.6, d = 2.2, seed = i * 6 }) end
	for i, q in { { 126, 9.6, 0 }, { 164, 9.6, 0 }, { 126, -1.8, 180 }, { 164, -1.8, 180 } } do b:put("gardenbench", q[1], 0, q[2], q[3], {}) end for i, q in { { 100, -5 }, { 100, 13 }, { 137, -20 }, { 153, -20 }, { 137, 26 }, { 153, 26 }, { 182, -12 }, { 182, 24 } } do b:put("lamppost", q[1], 0, q[2], 0, { b = 0.9, range = 28 }) end
	b:put("greenhouse", 106, 0, 56, 0) b:put("pond", 178, 0, 47, 0, { r = 9 }) for i, q in { { 170, 40.4, -140, "greencloth" }, { 187, 41, 120, "navy" }, { 186, 55, 40, "redcloth" }, { 170, 54, -50, "mustard" } } do b:put("gnome", q[1], 0, q[2], q[3], { coat = q[4], rod = i < 3 }) end b:put("beehive", 196, 0, 60, 90) b:put("sundial", 100, 0, 22) b:put("scarecrow", 98, 0, -24, -60) for i = 0, 1 do b:put("bed", 104, 0, -29 + i * 7, 0, { w = 18 - i * 6, d = 3.6, kind = "sweetpea", seed = i }) end
	for i, q in { { 98, 62 }, { 160, 60 }, { 197, -50 }, { 97, -49 } } do b:put("oaktree", q[1], -0.2, q[2], i * 50, { h = 24, seed = i * 5 }) end
	-- the ledger, open on its stand
	b:put("sidetable", 166, 0, 40, 0, { doily = false, scale = 1.4 }) b:put("openbook", 166, 3.62, 40, 180, { scale = 1.3, text = "THE LEDGER\n\n1. Edie\n2. Tom\n3. Vera\n...\n32." }) local book = g:FindFirstChild("LedgerBook") if book then book.Transparency, book.CanCollide = 1, false book.Position = O + V(166, 4.4, 40) end b:put("candle", 167.4, 3.6, 40.6, 0, { range = 10 })
end

---------------------------------------------------------------- THE LOST PROPERTY OFFICE (what used to be Brenda's stall)
function L.shop()
	local g = lobby.Garden local f = folder("LostProperty", g) local b = space(f)
	local TEAL, MUST = rgb(38, 84, 82), rgb(206, 158, 66)
	b:box("Deck", 106, 0, 36.4, 134, 0.5, 52.4, M.WoodPlanks, rgb(112, 78, 52)) b:box("Back", 107, 0.5, 51.2, 133, 14, 51.8, M.WoodPlanks, TEAL) for s = -1, 1, 2 do local x = 120 + s * 12.8 b:box("Side", x - 0.3, 0.5, 38.4, x + 0.3, 14, 51.8, M.WoodPlanks, TEAL) b:box("CornerPost", x - 0.55, 0.5, 37.4, x + 0.55, 14.4, 38.6, M.Wood, MUST) b:box("Shutter", x + s * 0.5 - 0.2, 3.6, 33.4, x + s * 0.5 + 0.2, 12.6, 38, M.WoodPlanks, MUST) end
	-- a big curly front with the name in lights
	local p = P.pen("Front", CFrame.new(O + V(120, 0, 37.6))) local paint, gold, cream = { M.Wood, TEAL, 0, 0 }, { M.Wood, MUST, 0, 0 }, K.cream
	p:b(0, 13.4, 0, 28, 3.6, 0.8, paint) p:b(0, 13.1, -0.1, 28.8, 0.4, 1.1, gold) p:b(0, 17, -0.1, 28.8, 0.4, 1.1, gold) shape(p, "mouth", V(13, 6.5, 0.8), CFrame.new(0, 20.35, 0.02), paint) shape(p, "mouth", V(13.9, 6.95, 0.7), CFrame.new(0, 20.55, 0.1), gold) for s = -1, 1, 2 do p:raw("Part", Enum.PartType.Cylinder, V(0.9, 3.4, 3.4), CFrame.new(s * 11.6, 17.4, 0) * A(0, rad(90), 0), gold) p:raw("Part", Enum.PartType.Cylinder, V(1, 2.4, 2.4), CFrame.new(s * 11.6, 17.4, 0) * A(0, rad(90), 0), paint) p:s(s * 11.6, 17.4, -0.5, 0.8, "brass") end
	local name = p:b(0, 13.9, -0.46, 24, 2.6, 0.1, cream) P.words(name, nil, "LOST PROPERTY OFFICE", { px = 40, font = P.TITLE, col = rgb(120, 24, 30), glow = true, far = 200 }) local sub = p:b(0, 17.5, -0.46, 8.6, 2.8, 0.1, cream) P.words(sub, nil, "things children\nleft behind\n~ one careful owner ~", { px = 50, font = P.HAND, col = rgb(60, 30, 26), glow = true, far = 90 }) for k = 0, 23 do p:s(-13.2 + k * 1.15, 13.3, -0.72, 0.32, "bulb", { n = k % 2 == 0 and "ChaseA" or "ChaseB", shadow = false }) p:s(-13.2 + k * 1.15, 17.2, -0.72, 0.32, "bulb", { n = k % 2 == 0 and "ChaseB" or "ChaseA", shadow = false }) end for k = 1, 11 do local a = k / 12 * math.pi p:s(math.cos(a) * 6.5, 17.2 + math.sin(a) * 6.5, -0.5, 0.36, "bulb", { n = k % 2 == 0 and "ChaseA" or "ChaseB", shadow = false }) end p.m.Parent = f
	-- striped awning over the counter
	for i = 0, 13 do local x = 107 + i * 2 b:box("Awning", x, 0, 0, x + 2, 0.18, 5.2, M.Fabric, i % 2 == 0 and rgb(178, 48, 50) or rgb(232, 222, 196)).CFrame = CFrame.new(O + V(x + 1, 11.9, 35.2)) * A(rad(-24), 0, 0) local v = b:box("Valance", x, 10.1, 32.7, x + 2, 10.9, 32.84, M.Fabric, i % 2 == 0 and rgb(178, 48, 50) or rgb(232, 222, 196), { CanCollide = false }) end
	b:box("Roof", 106, 14, 38.05, 134, 14.5, 52.6, M.Slate, rgb(64, 66, 74))
	-- the counter, the till, Brenda's stool; shelves right up the back wall
	b:put("teabar", 120, 0.5, 38.8, 0, { w = 21 }) b:put("till", 129.1, 3.86, 38.9, -8) b:put("deskbell", 122.8, 3.86, 38.2) b:put("sweetjar", 112.7, 3.86, 38.8) b:put("openbook", 118, 3.86, 38.6, 180, { text = "FOUND:\n1 left shoe\n1 tooth\n1 Peter" }) b:put("stool", 124, 0.5, 42.6, 0, { h = 2.4 })
	for i, x in { 111.6, 120, 128.4 } do b:put("shelves", x, 0.5, 50.2, 0, { w = 8, h = 11.4, d = 1.7, shelves = 4, stuff = ({ "boxes", "mix", "linen" })[i], gaps = 0.55 }) end
	-- things to try on, on people-shaped stands
	-- (GrandmaAmbient puts real kids on these podiums, wearing the best of today's shelf)
	for i, q in { { 109.4, 35 }, { 130.6, 35 }, { 102.8, 32.4 }, { 137.2, 32.4 } } do
		local x, z = q[1], q[2]
		local d = P.pen("Podium", CFrame.new(O + V(x, 0, z))) d:c(0, 0, 0, 1.9, 0.4, "dark") d:c(0, 0.4, 0, 1.7, 1.1, i % 2 == 0 and paint or gold) d:c(0, 1.5, 0, 1.86, 0.2, "brass") d:c(0, 1.62, 0, 1.6, 0.12, "cream") for k = 0, 11 do local a = k / 12 * 6.283 d:s(math.cos(a) * 1.74, 0.62, math.sin(a) * 1.74, 0.2, "brass", { shadow = false }) end d.m.Parent = f
		local plate = b:box("Plate", x - 1.35, 0.72, z - 1.86, x + 1.35, 1.44, z - 1.7, M.Metal, rgb(206, 166, 88), { CanCollide = false })
		local hit = b:box("PodiumHit", x - 1.6, 0, z - 1.6, x + 1.6, 1.74, z + 1.6, M.SmoothPlastic, rgb(255, 255, 255), { Transparency = 1 })
		local stand = b:box("Stand", x - 0.5, 1.74, z - 0.5, x + 0.5, 1.84, z + 0.5, M.SmoothPlastic, rgb(255, 255, 255), { Transparency = 1, CanCollide = false, CanQuery = false }) stand:SetAttribute("Slot", i) stand:AddTag("GrandmaStandIn")
		local sp = b:box("Spot", x - 0.2, 10, z - 2.6, x + 0.2, 10.3, z - 2.2, M.Neon, rgb(255, 220, 160), { CanCollide = false, Transparency = 1 }) sp.CFrame = CFrame.lookAt(sp.Position, O + V(x, 3.4, z)) local l = Instance.new("SpotLight") l.Face, l.Angle, l.Brightness, l.Range, l.Color = Enum.NormalId.Front, 58, 2.6, 16, rgb(255, 234, 200) l.Parent = sp
	end
	-- the cases, all along the best shelf, each in its own light
	for _, m in f:GetChildren() do if m.Name == "shelves" then for _, d in m:GetDescendants() do if d:IsA("BasePart") and d.Name ~= "Hit" and math.max(d.Size.X, d.Size.Z) < 6 and d.Position.Y > O.Y + 4.6 and d.Position.Y < O.Y + 7.8 and d.Size.Y < 3 and math.abs(d.Position.X - m:GetPivot().X) < 3.6 then d:Destroy() end end end end
	local cases = Instance.new("Folder") cases.Name = "Cases" cases.Parent = f
	for i, id in { "tin", "suitcase", "handbag", "cage", "storm", "nightmare" } do
		local x = ({ 130.35, 126.45, 121.95, 118.05, 113.55, 109.65 })[i]
		local m = game.ServerStorage.GrandmaV4.Shared.GrandmaCases[id]:Clone() m:ScaleTo(0.94) m:PivotTo(CFrame.new(O + V(x, 4.5, 50.1)) * A(0, rad((x - 120) * -1.1), 0)) m.Parent = cases
		local c = ({ rgb(150, 190, 255), rgb(255, 206, 150), rgb(255, 150, 170), rgb(255, 224, 140), rgb(130, 220, 255), rgb(255, 90, 90) })[i]
		local lamp = b:box("CaseLamp", x - 1.2, 7.86, 49.4, x + 1.2, 7.94, 49.6, M.Neon, c, { CanCollide = false, CastShadow = false }) local l = Instance.new("SpotLight") l.Face, l.Angle, l.Brightness, l.Range, l.Color = Enum.NormalId.Bottom, 120, 1.7, 6, c l.Parent = lamp
	end
	local spot = b:box("CaseSpot", 126.4, 3.9, 35.8, 126.8, 4.3, 36.2, M.SmoothPlastic, rgb(255, 255, 255), { Transparency = 1, CanCollide = false, CanQuery = false })
	-- piles of what children leave behind
	b:put("luggage", 101, 0, 38.6, 160, { a = "Edie, 7", b = "Tom, 9" }) b:put("luggage", 100, 0, 43, 200, { a = "Ivy, 8", b = "Peter, 9" }) b:put("pram", 138.8, 0, 41, 150, { doll = true }) b:put("trunk", 138, 0, 46.4, -100, { open = true }) b:put("umbrellas", 104.6, 0.5, 37.6) b:put("rockinghorse", 98.6, 0, 33, 130) do -- the shoes nobody came back for
		local p, cols = P.pen("shoes", CFrame.new(O + V(120, 0.52, 35.5))), { rgb(178, 44, 48), rgb(48, 70, 120), rgb(150, 96, 52), rgb(36, 32, 36), rgb(236, 228, 210), rgb(74, 122, 92), rgb(206, 158, 66) } for k = 0, 9 do local x, c = -7.4 + k * 1.64, cols[k % #cols + 1] for s = -1, 1, 2 do if not (k == 6 and s == 1) then local cf = CFrame.new(x + s * 0.27, 0.23, (k * 7 % 3) * 0.05) * A(0, rad((k * 13 % 5 - 2) * 4 + s * 4), 0) shape(p, "shoe", V(0.42, 0.46, 0.82), cf, { M.Leather, c }) shape(p, "band", V(0.45, 0.08, 0.86), cf * CFrame.new(0, -0.2, 0), { M.SmoothPlastic, rgb(46, 30, 26) }) if k % 2 == 0 then shape(p, "button", V(0.14, 0.14, 0.06), cf * CFrame.new(s * 0.2, 0.06, 0.02) * A(0, rad(s * -90), 0), { M.SmoothPlastic, rgb(240, 200, 110) }) end end end end p.m.Parent = f end b:put("crate", 135.8, 0.0, 37.6, 0, { of = "yarn", ofcol = rgb(188, 60, 60) }) b:put("teddy", 126.6, 0.5, 45.2, 20, { button = true }) b:put("doll", 110.6, 3.86, 38.6, 0, { seed = 7, crack = true }) b:put("globe", 109, 0.5, 45) b:put("birdcage", 131.4, 0.5, 47, 200, {}) b:put("clocktall", 131.6, 0.5, 42.6, 90) b:put("coatrail", 96.6, 0, 47.6, 24, { w = 6 })
	b:put("blackboard", 106.2, 7.4, 45, -90 + 180, { w = 6, h = 5, text = "NEW THINGS\nEVERY DAY!\n\ncases opened\nwhile you wait\n\npaid in BUTTONS" }) b:put("easel", 141.6, 0, 33, 24, { text = "TRY\nSOMETHING\nON" })
	for _, x in { 112, 120, 128 } do b:put("pendant", x, 13.9, 43, 0, { drop = 2, b = 0.9, range = 18, shadows = false, shade = "enamel" }) end
end

function L.cottage()
	local c = lobby.Cottage for _, x in c:GetChildren() do if x.Name == "RockingChair" or x.Name == "New" then x:Destroy() end end
	local f = folder("New", c) local b = space(f) b:put("rockingchair", 200, 1.1, -3, 90, { shawl = "rose" }) b:put("knitting", 199.4, 1.1, 0.6) b:put("sidetable", 200.6, 1.1, 1.8) b:put("teapot", 200.6, 3.65, 1.8, 40) b:put("catbasket", 199.4, 1.1, -7.4, 60, { cat = true, name = "?" }) b:put("fern", 193, 1.1, 14, 0, { big = 1.3 }) for i, z in { -9, 17 } do b:put("bed", 186.6, 0, z, 90, { w = 9, d = 3, kind = "rose", seed = i }) end
	local sit = c:FindFirstChild("GrandmaSit") if sit then sit.Position = O + V(200, 1.1, -3) end local stand = c:FindFirstChild("GrandmaStand") if stand then stand.Position = O + V(194, 1.1, 4) end
end

---------------------------------------------------------------- THE WOODS
function L.woods()
	local spots = L.trees
	if not spots then spots = {} local old = lobby:FindFirstChild("Forest") if old then for _, t in old:GetChildren() do local p = t:IsA("Model") and t:GetPivot().Position or t:IsA("BasePart") and t.Position if p then table.insert(spots, { p.X, p.Z }) end end end end
	local f = folder("Forest") local b = space(f) local r, n = Random.new(12), 0
	for i, q in spots do
		local x, z = q[1] - 400, q[2]
		if not (x > -47 and x < 47 and z < -58 and z > -96) then
			n += 1
			if r:NextNumber() < 0.12 then b:put("oaktree", x, -0.3, z, r:NextNumber(0, 360), { h = r:NextNumber(20, 30), seed = i, solid = false }) else b:put("spruce", x, -0.5, z, 0, { h = r:NextNumber(28, 50), seed = i, lite = true, solid = false }) end
		end
		if i % 24 == 0 then task.wait() end
	end
	return n
end
function L.build()
	local out = {}
	for _, n in { "station", "square", "graves", "garden", "shop", "cottage", "woods" } do local ok, err = pcall(L[n]) table.insert(out, n .. " " .. (ok and tostring(err or "ok") or "ERROR " .. tostring(err))) task.wait() end
	return table.concat(out, "\n") .. "\nthings " .. #lobby:GetDescendants()
end
return L
