-- WHERE EVERYTHING IS (version 4). Which area and which room is this spot in?
-- Room boxes are in "building numbers": x, z on the floor and y = height above the ground floor. Add ORIGIN to get the real place.
local Place = {}
Place.ORIGIN = Vector3.new(400, 60, 2400) -- the middle of the great hall's front wall, at floor level
Place.LOBBY = Vector3.new(400, 6, 0) -- the middle of the lobby, at ground level

-- key = { name, area, x1, z1, x2, z2, floor, height }
Place.ROOMS = {
	-- ground floor
	GH = { "the bingo hall", "house", -60, 0, 60, 100, 0, 42 },
	SG = { "the stage", "house", -36, 100, 36, 126, 4, 38 },
	US = { "under the stage", "house", -36, 100, 36, 126, 0, 3.4 },
	DR = { "the dressing room", "house", -60, 100, -36, 126, 0, 16 },
	PS = { "the prop store", "house", 36, 100, 60, 126, 0, 16 },
	BS = { "the backstage corridor", "house", -72, 126, 72, 138, 0, 16 },
	WC = { "the west corridor", "house", -72, 0, -60, 126, 0, 16 },
	EC = { "the east corridor", "house", 60, 0, 72, 126, 0, 16 },
	FO = { "the foyer", "house", -48, -44, 48, 0, 0, 16 },
	CL = { "the cloakroom", "house", -72, -44, -48, 0, 0, 16 },
	OF = { "the office", "house", 48, -44, 72, 0, 0, 16 },
	TO = { "the toilets", "house", -84, -29, -72, -15, 0, 12 }, -- the little lobby between the two
	LO = { "the ladies", "house", -114, -44, -72, -22, 0, 12 },
	GE = { "the gents", "house", -114, -22, -72, 0, 0, 12 },
	KI = { "the kitchen", "house", -114, 0, -72, 46, 0, 14 },
	PA = { "the pantry", "house", -114, 46, -72, 70, 0, 11 },
	SR = { "the store room", "house", -114, 70, -72, 104, 0, 12 },
	LA = { "the laundry", "house", -114, 104, -72, 138, 0, 12 },
	NU = { "the nursery", "house", 72, -44, 114, 0, 0, 13 },
	LI = { "the library", "house", 72, 0, 114, 42, 0, 14 },
	GP = { "Grandma's parlour", "house", 72, 42, 114, 86, 0, 13 },
	GB = { "Grandma's bedroom", "house", 72, 86, 114, 118, 0, 12 },
	SE = { "the sewing room", "house", 72, 118, 114, 138, 0, 11 },
	-- upstairs
	UL = { "the upstairs landing", "attic", -48, -44, 48, 0, 17, 15 },
	BX = { "the box room", "attic", -72, -44, -48, 0, 17, 12 },
	CO = { "the costume room", "attic", 48, -44, 72, 0, 17, 12 },
	AW = { "the west attic", "attic", -114, 0, -60, 70, 17, 12 },
	AE = { "the doll attic", "attic", 60, 0, 114, 70, 17, 12 },
	-- down below
	BO = { "the boiler room", "cellar", -114, 100, -72, 138, -20, 15 },
	CC = { "the cellar passage", "cellar", -72, 112, -20, 126, -20, 13 },
	PI = { "the pickle store", "cellar", -72, 84, -20, 112, -20, 13 },
	GT = { "the gas tunnel", "cellar", -72, 126, -20, 142, -20, 13 },
	CG = { "the cage room", "cellar", -20, 96, 24, 142, -20, 15 },
	DN = { "Grandma's dining room", "sub", -86, 4, 14, 60, -44, 18 },
}
-- outside: { name, x1, z1, x2, z2 }, the little ones first
Place.OUTSIDE = {
	{ "the shed", -98, 193, -81, 213 }, { "the greenhouse", -72, 221, -60, 235 }, { "the porch", -11, -54, 11, -44 }, { "the fountain", -13, 186, 13, 212 },
	{ "the pond", -48, 218, -20, 246 }, { "the vegetable patch", -112, 140, -44, 182 }, { "the hedge maze", 35, 145, 109, 201 }, { "the graveyard", 14, 206, 114, 262 },
}
Place.AREA_FOLDERS = { house = "Hall", attic = "Attic", cellar = "Cellar", sub = "SubBasement", yard = "Yard" }

local list = {}
for key, r in Place.ROOMS do
	r.key, r.name, r.area = key, r[1], r[2]
	r.x1, r.z1, r.x2, r.z2, r.y, r.h = r[3], r[4], r[5], r[6], r[7], r[8]
	r.centre = Place.ORIGIN + Vector3.new((r.x1 + r.x2) / 2, r.y, (r.z1 + r.z2) / 2)
	table.insert(list, r)
end
table.sort(list, function(a, b) return (a.x2 - a.x1) * (a.z2 - a.z1) < (b.x2 - b.x1) * (b.z2 - b.z1) end) -- little rooms first

-- which room is this in? (nil on the stairs or outside)
function Place.roomAt(p)
	local q = p - Place.ORIGIN
	for _, r in list do
		if q.X >= r.x1 and q.X <= r.x2 and q.Z >= r.z1 and q.Z <= r.z2 and q.Y >= r.y - 1 and q.Y <= r.y + r.h + 0.5 then return r.key, r end
	end
	return nil
end
-- lobby, house, attic (all of upstairs), cellar, sub or yard (the garden and the front courtyard)
function Place.areaAt(p)
	if p.Z < 1200 then return "lobby" end
	local _, r = Place.roomAt(p)
	if r then return r.area end
	local q = p - Place.ORIGIN
	if q.Y < -22 then return "sub" elseif q.Y < -2 then return "cellar" end
	if q.X > -115 and q.X < 115 and q.Z > -45 and q.Z < 139 then return q.Y > 15.5 and "attic" or "house" end
	return "yard"
end
function Place.roomName(p)
	local _, r = Place.roomAt(p)
	if r and r.key == "GH" and p.Y - Place.ORIGIN.Y > 15.5 then return "the balcony" end
	if r then return r.name end
	local a, q = Place.areaAt(p), p - Place.ORIGIN
	if a == "yard" then
		for _, o in Place.OUTSIDE do if q.X >= o[2] and q.X <= o[4] and q.Z >= o[3] and q.Z <= o[5] then return o[1] end end
		return q.Z < 0 and "the front courtyard" or "the garden"
	end
	return ({ sub = "the hidden stairs", cellar = "the cellar stairs", attic = "upstairs", house = "the stairs", lobby = "the village" })[a]
end
-- IS THERE A WALL IN THE WAY? True if a wall, floor, ceiling, shut door or window is between two places (furniture and people don't count).
-- slack = how close to the far end the wall may be before it counts (things are often fixed ON a wall). Works on the server and on screens.
local shell
local function shellParts()
	local map = workspace:FindFirstChild("GrandmaGame")
	if not map then return nil end
	if shell and shell.map == map and os.clock() - shell.at < 5 then return shell.params end
	local list = {}
	for _, n in { "Structure", "Doors", "Windows" } do table.insert(list, map:FindFirstChild(n)) end
	for _, folder in Place.AREA_FOLDERS do
		local rooms = map:FindFirstChild(folder) and map[folder]:FindFirstChild("Rooms")
		for _, r in rooms and rooms:GetChildren() or {} do table.insert(list, r:FindFirstChild("Shell")) table.insert(list, r:FindFirstChild("Inner")) end
	end
	local params = RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = Enum.RaycastFilterType.Include, list
	shell = { map = map, at = os.clock(), params = params }
	return params
end
function Place.wallBetween(a, b, slack)
	local d = b - a
	local far = d.Magnitude - (slack or 0.7)
	if far <= 0.05 then return false end
	local params = shellParts()
	if not params then return false end
	if workspace:Raycast(a, d.Unit * far, params) then return true end
	-- a pair of shut doors has a hair of a gap down the middle: look again, a little to the side
	local side = d.Unit:Cross(Vector3.yAxis)
	if side.Magnitude < 0.05 then return false end
	local hit = workspace:Raycast(a + side.Unit * 0.14, d.Unit * far, params)
	local doors = hit and shell.map:FindFirstChild("Doors")
	return doors ~= nil and hit.Instance:IsDescendantOf(doors)
end
function Place.shell() return shellParts() end -- the RaycastParams it uses, for your own casts

-- building numbers to a real place
function Place.at(x, y, z) return Place.ORIGIN + Vector3.new(x, y, z) end

return Place
