-- puts the whole shell together. Run it again any time: it only replaces the shell, never the furniture
return function(K)
	local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
	local Place = K.Place
	local map = workspace:FindFirstChild("GrandmaV4Map") or Instance.new("Folder")
	map.Name = "GrandmaV4Map"
	map.Parent = workspace
	for _, n in { "Doors", "Windows", "Frames", "Structure" } do local f = map:FindFirstChild(n) if f then f:Destroy() end end
	for _, n in { "BlockA", "BlockB", "BlockC", "FrontLock" } do local f = K.areaFolder(map, "house"):FindFirstChild(n) if f then f:Destroy() end end
	for key in Place.ROOMS do K.room(map, key) task.wait() end
	for i, o in K.OPENINGS do K.opening(map, o) if i % 8 == 0 then task.wait() end end

	local S = K.folder(map, "Structure")
	local BRICK, BRICKCOL = M.Brick, rgb(116, 72, 58)
	for i, w in K.OUTSIDE do
		local axis, at, a1, a2, y1, y2, out = table.unpack(w)
		K.panel(S, "Outside", axis, at, 0, out, a1, a2, y1, y2, BRICK, BRICKCOL)
	end
	-- slanted ends of the attic walls, seen from outside
	for _, z in { -0.5, 70.5 } do for _, s in { -1, 1 } do K.gable(S, "Outside", s * 114, s * 90, 22, 29, z, 1, BRICK, BRICKCOL) end end
	task.wait()
	-- partitions
	K.panel(S, "Partition", "z", 76.5, -0.25, 0.25, -113.5, -105.5, 0, 12, M.Brick, rgb(150, 134, 120))
	K.panel(S, "Partition", "x", -105.5, -0.25, 0.25, 76.25, 103.5, 0, 12, M.Brick, rgb(150, 134, 120))
	for _, x in { -14, 14 } do K.panel(S, "Partition", "x", x, -0.25, 0.25, -14, -0.5, 17, 27, M.Plaster, rgb(150, 126, 92)) end
	K.panel(S, "Partition", "z", -14, -0.25, 0.25, -14, 14, 17, 27, M.Plaster, rgb(150, 126, 92))
	K.box(S, "PartitionCeiling", -14.25, 27, -14.25, 14.25, 27.4, -0.5, M.Plaster, K.CREAM)
	task.wait()

	-- STAIRS
	local stone, stoneCol = M.Slate, rgb(108, 98, 92)
	K.stairs(S, "FoyerStairsW", "z", -8, 0, -34, 17, -47.5, -36, M.Wood, K.DARK, true)
	K.stairs(S, "FoyerStairsE", "z", -8, 0, -34, 17, 36, 47.5, M.Wood, K.DARK, true)
	K.stairs(S, "CellarStairs", "z", 77, 0, 107, -20, -112, -106, stone, stoneCol)
	for _, x in { -112.2, -105.8 } do -- the sides of the last few steps, in the boiler room
		local w = Instance.new("WedgePart")
		w.Name, w.Anchored, w.Material, w.Color = "StairSide", true, M.Brick, rgb(104, 80, 70)
		w.Size = V(0.4, 4.3, 6.5)
		w.CFrame = CFrame.new(K.O + V(x, -20 + 2.15, 103.75)) * CFrame.Angles(0, math.pi, 0)
		w.Parent = S
	end
	K.stairs(S, "HiddenStairs", "z", 84, -20, 50, -44, -50, -42, stone, rgb(84, 76, 72))
	K.stairs(S, "GardenStairs", "z", 142, -20, 170, 0, -31, -25, stone, stoneCol)
	K.stairs(S, "StageStepsW", "z", 94.5, 0, 100, 4, -27, -21, M.Wood, K.DARK)
	K.stairs(S, "StageStepsE", "z", 94.5, 0, 100, 4, 21, 27, M.Wood, K.DARK)
	K.stairs(S, "DressingSteps", "x", -43, 0, -36.5, 4, 111.5, 118, M.Wood, K.DARK)
	K.stairs(S, "PropSteps", "x", 43, 0, 36.5, 4, 111.5, 118, M.Wood, K.DARK)
	task.wait()
	-- the dens under the foyer stairs: a slanted side and a tall back
	for _, s in { -1, 1 } do
		local w = Instance.new("WedgePart")
		w.Name, w.Anchored, w.Material, w.Color = "StairSide", true, M.Wood, K.WOOD
		w.Size = V(0.4, 16.4, 25.6)
		w.CFrame = CFrame.new(K.O + V(s * 36.3, 8.1, -21.4)) * CFrame.Angles(0, math.pi, 0)
		w.Parent = S
		K.box(S, "StairBack", math.min(s * 36, s * 48), 0, -34.4, math.max(s * 36, s * 48), 16, -34, M.Wood, K.WOOD)
	end
	-- shafts
	local shaft, shaftCol = M.Brick, rgb(104, 80, 70)
	K.box(S, "Shaft", -112.5, -20, 76.5, -112, -1, 100, shaft, shaftCol)
	K.box(S, "Shaft", -106, -20, 76.5, -105.5, -1, 100, shaft, shaftCol)
	K.box(S, "Shaft", -112.5, -20, 76, -105.5, -1, 76.5, shaft, shaftCol)
	K.box(S, "Shaft", -50.5, -45, 60, -50, -9, 84, M.Cobblestone, rgb(84, 76, 72))
	K.box(S, "Shaft", -42, -45, 60, -41.5, -9, 84, M.Cobblestone, rgb(84, 76, 72))
	K.slope(S, "ShaftCeiling", "z", 84, -10.6, 60, -26.8, -50.5, -41.5, 0.6, M.Cobblestone, rgb(74, 66, 62))
	K.box(S, "ShaftFill", -50, -44, 59.6, -42, -37.6, 60, M.Cobblestone, rgb(84, 76, 72))
	for _, x in { { -50.4, -50 }, { -42, -41.6 } } do -- the sides of the last few steps, in the dining room
		local w = Instance.new("WedgePart")
		w.Name, w.Anchored, w.Material, w.Color = "StairSide", true, M.Cobblestone, rgb(84, 76, 72)
		w.Size = V(0.4, 7.1, 10)
		w.CFrame = CFrame.new(K.O + V((x[1] + x[2]) / 2, -44 + 3.55, 55))
		w.Parent = S
	end
	K.box(S, "Shaft", -31.5, -21, 142, -31, 0, 170, shaft, shaftCol)
	K.box(S, "Shaft", -25, -21, 142, -24.5, 0, 170, shaft, shaftCol)
	K.box(S, "ShaftCeiling", -31.5, -1.4, 142, -24.5, -0.6, 156, M.Concrete, rgb(90, 84, 78))
	K.box(S, "ShaftFloor", -31.5, -21, 142, -24.5, -20.2, 146, M.Concrete, rgb(90, 84, 78))
	task.wait()

	-- BALCONY round three sides of the hall
	for _, r in { { -60, 0, 60, 12 }, { -60, 12, -50, 100 }, { 50, 12, 60, 100 } } do
		K.box(S, "BalconyFloor", r[1], 16, r[2], r[3], 17, r[4], M.WoodPlanks, rgb(112, 74, 48))
		K.box(S, "BalconyUnder", r[1], 15.6, r[2], r[3], 16, r[4], M.Plaster, K.CREAM)
	end
	K.parapet(S, "z", 12, -50, 50, 17, 2.7)
	K.parapet(S, "x", -50, 12, 100, 17, 2.7)
	K.parapet(S, "x", 50, 12, 100, 17, 2.7)
	for _, x in { -50, 50 } do for z = 12, 99, 14.5 do K.box(S, "Pillar", x - 0.8, 0, z - 0.8, x + 0.8, 16, z + 0.8, M.Wood, K.DARK) end end
	for _, x in { -30, -8, 8, 30 } do K.box(S, "Pillar", x - 0.8, 0, 11.2, x + 0.8, 16, 12.8, M.Wood, K.DARK) end
	-- rails round the stair holes
	for _, s in { -1, 1 } do
		K.parapet(S, "x", s * 35.8, -34, -8, 17, 2.7)
		K.parapet(S, "z", -7.8, math.min(s * 36, s * 47.5), math.max(s * 36, s * 47.5), 17, 2.7)
	end
	task.wait()

	-- ROOFS
	local TILE, TILECOL = M.RoofShingles, rgb(62, 52, 54)
	for _, s in { -1, 1 } do
		K.slope(S, "HallRoofInside", "x", s * 61.5, 41.7, 0, 57.7, -0.5, 100.5, 0.5, M.WoodPlanks, rgb(96, 66, 44))
		K.slope(S, "Roof", "x", s * 63, 42.2, 0, 58.9, -1.8, 101.6, 0.8, TILE, TILECOL)
		K.gable(S, "Gable", s * 60, 0, 42, 57.6, 0, 1, M.Brick, BRICKCOL)
		K.gable(S, "Gable", s * 60, 0, 42, 57.6, 100, 1, M.Brick, BRICKCOL)
		K.gable(S, "GableInside", s * 60, 0, 42, 57.4, 0.75, 0.5, M.Plaster, rgb(176, 160, 128))
		K.gable(S, "GableInside", s * 60, 0, 42, 57.4, 99.25, 0.5, M.Plaster, rgb(176, 160, 128))
		-- low roofs
		K.slope(S, "Roof", "x", s * 116.5, 12.8, s * 72.5, 19.5, -46, -0.5, 0.8, TILE, TILECOL)
		K.slope(S, "Roof", "x", s * 116.5, 12.8, s * 72, 17.4, 70.5, 140, 0.8, TILE, TILECOL)
		K.gable(S, "Outside", s * 114, s * 72.5, 13, 19.2, -44.5, 1, M.Brick, BRICKCOL) -- fill the gaps under the low roofs
		K.gable(S, "Outside", s * 114, s * 72, 13, 17.2, 138.5, 1, M.Brick, BRICKCOL)
		-- attics: steep at the outside, nearly flat on top
		K.slope(S, "Roof", "x", s * 116, 21.2, s * 89.6, 29.6, -1.5, 71.5, 0.8, TILE, TILECOL)
		K.slope(S, "Roof", "x", s * 90, 29.6, s * 60.5, 31.4, -1.5, 71.5, 0.8, TILE, TILECOL)
		-- flat bits
		K.box(S, "FlatRoof", math.min(s * 72, s * 36), 16.2, 100, math.max(s * 72, s * 36), 17, 139, M.Slate, rgb(70, 66, 68))
		K.box(S, "FlatRoof", math.min(s * 72, s * 60), 16.2, 70, math.max(s * 72, s * 60), 17, 100, M.Slate, rgb(70, 66, 68))
	end
	K.box(S, "FlatRoof", -36, 16.2, 126, 36, 17, 139, M.Slate, rgb(70, 66, 68))
	K.box(S, "FlatRoof", -37, 42, 100, 37, 43, 127, M.Slate, rgb(70, 66, 68))
	K.slope(S, "Roof", "z", -46.5, 32.8, 0, 35.4, -74, 74, 0.8, TILE, TILECOL)

	-- planks
	K.boards(map, "BlockA", "HallWest1") K.boards(map, "BlockB", "HallEast1") K.boards(map, "BlockC", "Library2") K.boards(map, "FrontLock", "FrontDoor")
	for _, n in { "BlockA", "BlockB", "BlockC", "FrontLock" } do for _, p in map.Hall[n]:GetChildren() do p.Transparency, p.CanCollide, p.CanQuery = 1, false, false end end -- not nailed up until the story says so
	for _, a in { "house", "attic", "cellar", "sub", "yard" } do for _, n in { "Spots", "Lamps", "HidingSpots", "Props" } do K.folder(K.areaFolder(map, a), n) end end
	return map
end
