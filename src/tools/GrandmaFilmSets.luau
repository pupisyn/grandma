-- THE FILM SETS: Grandma's parlour behind the title, and the road the bus drives down. Built once in Edit into ReplicatedStorage;
-- each screen makes its own copy (Client.GrandmaTitle and Client.GrandmaRide), so nobody else sees them.
local tools = game.ServerStorage.GrandmaV4.Tools
local RS = game:GetService("ReplicatedStorage")
local R = require(tools.GrandmaRooms:Clone())
local P, V, M, rgb, rad = R.P, Vector3.new, Enum.Material, Color3.fromRGB, math.rad
local people = game.ServerStorage.GrandmaV4.Characters
local F = {}
F.TITLE, F.RIDE = V(3000, 500, -3000), V(3000, 500, 3000)
local function fresh(name) local old = RS:FindFirstChild(name) if old then old:Destroy() end local f = Instance.new("Folder") f.Name = name f.Parent = RS return f end
local function person(kind, name, cf, into)
	local c = people[kind]:Clone() c.Name = name
	for _, d in c:GetDescendants() do if d:IsA("BasePart") then d.CanCollide, d.CanQuery, d.CanTouch = false, false, false elseif d:IsA("BaseScript") then d:Destroy() end end
	c.HumanoidRootPart.Anchored = true c:PivotTo(cf) c.Parent = into
	return c
end
local function sitting(c, top, look) local r = c.HumanoidRootPart c:PivotTo(CFrame.lookAlong(top + V(0, r.Size.Y / 2 + 0.05, 0), look) * r.CFrame:Inverse() * c:GetPivot()) end

-- a square of a room, seen from behind her chair. The fire is at -Z, the camera at +Z
function F.title()
	local f = fresh("GrandmaTitleSet") local b = R.place(f, f, "TITLE", F.TITLE)
	local paper, wood, dark = rgb(112, 60, 58), rgb(84, 52, 36), rgb(54, 34, 26)
	b:box("Floor", -16, -1, -13, 16, 0, 14, M.WoodPlanks, rgb(92, 60, 40)) b:box("Ceiling", -16, 13, -13, 16, 14, 14, M.Plaster, rgb(150, 132, 106)) b:box("WallN", -16, 0, -13, 16, 13, -12, M.Plaster, paper) b:box("WallW", -16, 0, -13, -15, 13, -7, M.Plaster, paper) b:box("WallW", -16, 0, 2, -15, 13, 14, M.Plaster, paper) b:box("WallW", -16, 0, -7, -15, 3, 2, M.Plaster, paper) b:box("WallW", -16, 11.4, -7, -15, 13, 2, M.Plaster, paper) b:box("WallE", 15, 0, -13, 16, 13, 14, M.Plaster, paper) b:box("WallS", -16, 0, 13, 16, 13, 14, M.Plaster, paper)
	for i = 0, 15 do for j = 0, 5 do if (i + j) % 2 == 0 then b:box("Motif", -15 + i * 2, 5.4 + j * 1.3, -12.02, -14.5 + i * 2, 5.9 + j * 1.3, -11.97, M.Fabric, rgb(142, 82, 74), { CanCollide = false, CastShadow = false, Rotation = V(0, 0, 45) }) end end end
	b:box("Panel", -15, 0, -12, 15, 4.4, -11.8, M.Wood, wood) b:box("Rail", -15, 4.4, -12, 15, 4.8, -11.6, M.Wood, dark) b:box("Panel", 14.8, 0, -12, 15, 4.4, 13, M.Wood, wood) b:box("Rail", 14.6, 4.4, -12, 15, 4.8, 13, M.Wood, dark) b:box("Panel", -15, 0, -12, -14.8, 3, 13, M.Wood, wood) b:box("Cornice", -15, 12.2, -12, 15, 13, -11.2, M.Plaster, rgb(170, 152, 122)) for i = -1, 1 do b:box("Beam", -15, 12, i * 7 - 0.5, 15, 13, i * 7 + 0.5, M.Wood, dark) end
	-- the fire
	b:put("grandfireplace", 0, 0, -10.6, 180, { scale = 0.6, name = "Fire" })
	b:put("rug", 0, 0, -2.6, 0, { w = 14, d = 10 })
	-- the window, with weather in it
	local g = b:box("Glass", -15.6, 3, -7, -15.4, 11.4, 2, M.Glass, rgb(70, 88, 130), { Transparency = 0.35, CanCollide = false }) g.Name = "StormGlass" for _, z in { -4, -1 } do b:box("Bar", -15.7, 3, z - 0.1, -15.2, 11.4, z + 0.1, M.Wood, rgb(196, 184, 160)) end for _, y in { 5.8, 8.6 } do b:box("Bar", -15.7, y - 0.1, -7, -15.2, y + 0.1, 2, M.Wood, rgb(196, 184, 160)) end b:box("Sill", -15.6, 2.7, -7.6, -14.3, 3, 2.6, M.Wood, rgb(196, 184, 160)) b:put("curtains", -14.6, 2, -2.5, -90, { w = 10, h = 9.8, open = 0.17, cloth = "velvet", pelmet = true }) local sky = b:box("Storm", -26, 2, -4, -25, 14, 0, M.SmoothPlastic, rgb(0, 0, 0), { Transparency = 1, CanCollide = false }) local l = Instance.new("SpotLight") l.Name, l.Face, l.Angle, l.Range, l.Brightness, l.Color, l.Shadows = "Lightning", Enum.NormalId.Right, 60, 60, 0, rgb(200, 216, 255), true l.Parent = sky
	b:put("oaktree", -27, -4, -8, 0, { h = 24, seed = 3, solid = false }) b:put("spruce", -34, -6, 6, 0, { h = 30, solid = false, lite = true })
	-- all her things
	b:put("sidetable", 4.6, 0, -2.4) b:put("teapot", 4.4, 2.55, -2.6, 40) b:put("photoframe", 5, 2.55, -2, 200, { seed = 8, young = true }) b:put("knitting", -3.6, 0, -2) b:put("yarnball", 1.6, 0, 3.6, 150, { tail = true, d = 0.9 }) b:put("floorlamp", 8.6, 0, -7.4, 0, { shade = "rose", b = 0.5 }) b:put("clocktall", 11.6, 0, -11, 180, { name = "Clock" }) b:put("birdcage", -10.6, 0, -9.4, 0, { bird = false }) b:put("glasscabinet", 13.6, 0, -3, 90, { stuff = "china" }) b:put("catbasket", -6.4, 0, -6.4, 30, { cat = true, name = "?" }) b:put("sideboard", -9.6, 0, -10.6, 180, {}) b:put("wireless", -11, 3.26, -10.8, 170) b:put("doll", -8.4, 3.24, -10.6, 170, { seed = 5, crack = true }) b:put("armchair", 9.4, 0, 1.4, 60, { cloth = "rose", throw = "lace", seat = false }) b:put("doll", 9.3, 1.76, 1.4, 60, { seed = 11, scale = 1.3, empty = true })
	for i, q in { { -11.4, 8.6, 2.4 }, { -8, 7.4, 1.8 }, { 8.2, 8.8, 2.4 }, { 12.6, 8, 1.6 } } do local m = b:put("portrait", q[1], q[2], -11.96, 180, { w = q[3], h = q[3] * 1.3, seed = i * 6, wide = i == 3 and 58 or nil }) m:AddTag("GrandmaTitleEyes") end for i, z in { -6, 5, 9 } do b:put("portrait", 14.96, 8.4, z, 90, { w = 2, h = 2.6, seed = 30 + i }) end
	-- close to you: a card, and a cup gone cold
	b:put("roundtable", -5.6, 0, 7.6, 0, { r = 1.8, h = 3, cloth = "redcloth" }) b:put("cups", -6.2, 3.06, 7.2, 20, { n = 1 }) local card = b:box("Card", -5.6, 3.06, 6.8, -3.9, 3.1, 8, M.Cardboard, rgb(240, 226, 190), { CanCollide = false }) P.words(card, Enum.NormalId.Top, " 3   9  17  24  31\n\n 7  12  19  26  32", { px = 70, far = 40 }) b:put("candle", -6.8, 3.06, 8.3, 0, { range = 10, h = 0.7 })
	-- Grandma, with her back to you
	local chair = b:put("rockingchair", 0, 0, -3.2, 0, { shawl = "rose", seat = false, name = "Rocker", scale = 0.86 }) local cushion = b:box("Cushion", -0.8, 1.66, -4, 0.8, 2.3, -2.45, M.Fabric, rgb(120, 34, 44), { CanCollide = false }) cushion.Parent = chair local gran = person("Grandma", "Gran", CFrame.new(), f) sitting(gran, F.TITLE + V(0, 2.3, -3.25), V(0, 0, -1))
	-- moonlight from the window, and a breath of light from where you are, so you can see her when she turns round
	for _, q in { { "Moon", V(-13.6, 8.6, -2), V(1, -0.42, -0.12), rgb(128, 158, 236), 2.6, 34, 70, true }, { "Fill", V(-2.4, 7.4, 8), V(0.2, -0.3, -1), rgb(255, 206, 160), 0.55, 24, 74, false } } do local p = b:box(q[1], q[2].X - 0.1, q[2].Y - 0.1, q[2].Z - 0.1, q[2].X + 0.1, q[2].Y + 0.1, q[2].Z + 0.1, M.SmoothPlastic, q[4], { Transparency = 1, CanCollide = false, CastShadow = false }) p.CFrame = CFrame.lookAlong(p.Position, q[3]) local s = Instance.new("SpotLight") s.Face, s.Color, s.Brightness, s.Range, s.Angle, s.Shadows = Enum.NormalId.Front, q[4], q[5], q[6], q[7], q[8] s.Parent = p end
	for _, d in gran:GetDescendants() do if d.Name == "Stick" or d.Name == "StickHandle" then d.Transparency = 1 end end
	return #f:GetDescendants()
end

-- the bus stands still; everything in "Moving" slides past it. The bus looks along -Z
function F.ride()
	local f = fresh("GrandmaRideSet") local b = R.place(f, f, "RIDE", F.RIDE)
	b:box("Grass", -300, -1, -400, 300, -0.1, 400, M.Grass, rgb(48, 58, 40)) b:box("Road", -7, -0.6, -400, 21, 0, 400, M.Asphalt, rgb(52, 52, 58)) for _, x in { -7.4, 21.4 } do b:box("Verge", x - 0.5, -0.5, -400, x + 0.5, 0.25, 400, M.Concrete, rgb(112, 108, 100)) end
	b:put("bus", 0, 0, 0, 0, { seats = true, name = "Bus" })
	local moving = Instance.new("Folder") moving.Name = "Moving" moving.Parent = f local mb = R.place(f, moving, "RIDE", F.RIDE) local r = Random.new(4)
	for i = 0, 23 do mb:box("Dash", 6.7, 0.01, i * 20 - 246, 7.3, 0.06, i * 20 - 238, M.SmoothPlastic, rgb(214, 210, 196), { CanCollide = false, CastShadow = false }) mb:box("CatsEye", 6.86, 0.02, i * 20 - 233, 7.14, 0.16, i * 20 - 232.7, M.Neon, rgb(255, 240, 190), { CanCollide = false, CastShadow = false }) end
	for i = 0, 11 do for _, x in { -11.6, 26 } do mb:box("Hedge", x - 1.3, -0.3, i * 40 - 240, x + 1.3, 4 + (i % 3) * 0.5, i * 40 - 201, M.LeafyGrass, rgb(44, 62, 40):Lerp(rgb(30, 44, 32), (i % 4) / 4)) end end
	for i = 0, 43 do local side = i % 2 == 0 and -1 or 1 local x = side < 0 and -16 - r:NextNumber(0, 40) or 31 + r:NextNumber(0, 40) if i % 6 == 5 then mb:put("oaktree", x, -0.3, i * 11 - 238, i * 40, { h = r:NextNumber(20, 28), seed = i, solid = false }) else mb:put("spruce", x, -0.5, i * 11 - 238, 0, { h = r:NextNumber(24, 44), seed = i, lite = true, solid = false }) end end
	for i = 0, 3 do mb:put("lamppost", -9.2, 0, i * 120 - 200, 0, { h = 14, b = 1.6, range = 36 }) end for i = 0, 5 do local x = 24 mb:box("Pole", x - 0.25, 0, i * 80 - 220.25, x + 0.25, 22, i * 80 - 219.75, M.Wood, rgb(72, 54, 42)) mb:box("PoleArm", x - 2, 20, i * 80 - 220.15, x + 2, 20.4, i * 80 - 219.85, M.Wood, rgb(72, 54, 42)) end
	-- the sign you pass at the end (kept out of the way until then)
	local sign = Instance.new("Folder") sign.Name = "Sign" sign.Parent = f local sb = R.place(f, sign, "RIDE", F.RIDE) for _, x in { -12.4, -6.2 } do sb:box("Post", x - 0.25 - 2.4, 0, -0.25, x + 0.25 - 2.4, 10.6, 0.25, M.Wood, rgb(196, 188, 170)) end local plate = sb:box("Plate", -15.6, 5.8, -0.45, -7.8, 10.8, -0.25, M.Wood, rgb(226, 218, 196)) local plate2 = sb:box("Plate", -15.6, 5.8, 0.25, -7.8, 10.8, 0.45, M.Wood, rgb(226, 218, 196)) for _, q in { { plate, Enum.NormalId.Front }, { plate2, Enum.NormalId.Back } } do P.words(q[1], q[2], "ST MORWEN\nPopulation 31\n\nPLEASE DRIVE SLOWLY\nshe likes to look", { px = 40, font = P.TITLE, col = rgb(40, 24, 22), far = 160 }) end
	local driver = person("Clive", "Driver", CFrame.new(), f) sitting(driver, F.RIDE + V(2.2, 3.8, -13), V(0, 0, -1)) local back = person("Grandma", "Back", CFrame.new(), f) sitting(back, F.RIDE + V(-2.95, 3.65, 12.8), V(0, 0, -1))
	return #f:GetDescendants()
end
function F.build() return "title " .. F.title() .. ", ride " .. F.ride() end
return F
