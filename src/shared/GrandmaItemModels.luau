-- what every carryable thing looks like. build(kind) gives a Model whose PrimaryPart "Grip" is where the hand goes
local V, C, M = Vector3.new, Color3.fromRGB, Enum.Material
local I = {}
I.names = { glassL = "Half of her glasses", glassR = "The other half of her glasses", glasses = "Grandma's glasses", alarm = "Alarm clock", marbles = "Marbles", popper = "Party popper", toffee = "Treacle toffee", slippers = "Fluffy slippers", cardigan = "Spare cardigan", hairpin = "Hairpin", torch = "Torch", battery = "Battery", milk = "Milk bottle", sugar = "Sugar bowl", biscuits = "Biscuit tin", tea = "Cup of tea", fuse = "Fuse", backkey = "Back door key", attickey = "Attic key", ball = "Winner's ball", matches = "Matches", petrol = "Petrol can", padlock = "Padlock", inhaler = "Grandma's inhaler", reel = "Film reel" }
local UP = CFrame.Angles(0, 0, math.pi / 2)
function I.build(kind)
	local model = Instance.new("Model")
	model.Name = "Item_" .. kind
	local grip = Instance.new("Part")
	grip.Name, grip.Size, grip.Transparency = "Grip", V(0.2, 0.2, 0.2), 1
	grip.Anchored, grip.CanCollide, grip.CanQuery, grip.CanTouch, grip.Massless = true, false, false, false, true
	grip.Parent = model
	model.PrimaryPart = grip
	local function part(size, cf, colour, material, shape)
		local p = Instance.new("Part")
		p.Size, p.CFrame, p.Color, p.Material = size, cf, colour, material or M.SmoothPlastic
		if shape then p.Shape = shape end
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless = true, false, false, false, true
		p.Parent = model
		return p
	end
	local function tube(d, h, at, colour, material) return part(V(h, d, d), CFrame.new(at) * UP, colour, material, Enum.PartType.Cylinder) end
	if kind == "inhaler" then -- the blue puffer: an L of a body, the metal can sticking out of the top
		local blue, dark = C(40, 120, 214), C(24, 78, 150)
		part(V(0.42, 0.72, 0.34), CFrame.new(0, 0, 0.02) * CFrame.Angles(math.rad(8), 0, 0), blue)
		part(V(0.38, 0.3, 0.5), CFrame.new(0, -0.3, -0.24), blue)
		part(V(0.3, 0.2, 0.04), CFrame.new(0, -0.3, -0.5), C(20, 30, 46))
		part(V(0.42, 0.08, 0.54), CFrame.new(0, -0.47, -0.22), dark)
		tube(0.3, 0.34, V(0, 0.5, 0.08), C(196, 200, 208), M.Metal)
		tube(0.33, 0.07, V(0, 0.38, 0.07), C(120, 126, 136), M.Metal)
		tube(0.24, 0.04, V(0, 0.69, 0.08), C(226, 228, 232), M.Metal)
		part(V(0.03, 0.3, 0.24), CFrame.new(0.22, 0.02, 0.02), C(240, 236, 224)) -- chemist's label
		part(V(0.035, 0.05, 0.18), CFrame.new(0.22, 0.08, 0.02), C(190, 50, 56))
	elseif kind == "reel" then -- two tin plates with film wound between them
		local tin, edge, film = C(176, 180, 186), C(120, 124, 132), C(44, 30, 26)
		local function plate(d, z, thick, colour, material) return part(V(thick, d, d), CFrame.new(0, 0.42, z) * CFrame.Angles(0, math.pi / 2, 0), colour, material or M.Metal, Enum.PartType.Cylinder) end
		plate(1.3, 0.1, 0.03, tin) plate(1.3, -0.1, 0.03, tin)
		plate(1.05, 0, 0.18, film, M.SmoothPlastic)
		for _, z in { -0.12, 0.12 } do
			plate(0.3, z, 0.03, edge)
			for i = 0, 2 do local a = i / 3 * math.pi * 2 part(V(0.2, 0.2, 0.012), CFrame.new(math.cos(a) * 0.36, 0.42 + math.sin(a) * 0.36, z * 1.04), film, M.SmoothPlastic) end
		end
		part(V(0.5, 0.2, 0.02), CFrame.new(0, 0.86, 0.13), C(232, 222, 196)) part(V(0.36, 0.03, 0.025), CFrame.new(0, 0.88, 0.132), C(130, 30, 30))
		model:ScaleTo(0.74)
	elseif kind == "torch" then -- points along -Z
		local fwd = CFrame.Angles(0, math.pi / 2, 0)
		local red, dark, brass = C(140, 32, 30), C(78, 18, 18), C(186, 148, 78)
		local function ring(z, long, wide, colour, material) return part(V(long, wide, wide), CFrame.new(0, 0, z) * fwd, colour, material or M.Metal, Enum.PartType.Cylinder) end
		ring(0.02, 0.86, 0.27, red) -- the barrel, with ribs to grip
		for i = 0, 5 do ring(0.3 - i * 0.075, 0.03, 0.296, dark) end
		ring(0.45, 0.05, 0.34, brass)
		ring(0.52, 0.1, 0.3, dark)
		ring(-0.42, 0.06, 0.33, brass)
		for i = 0, 4 do ring(-0.47 - i * 0.04, 0.045, 0.34 + i * 0.045, C(196, 198, 204)) end -- the bell
		ring(-0.67, 0.07, 0.57, brass)
		ring(-0.7, 0.03, 0.47, C(255, 240, 200), M.Glass).Name = "Lens"
		part(V(0.11, 0.05, 0.26), CFrame.new(0, 0.15, -0.16), brass, M.Metal) -- the switch
		part(V(0.07, 0.06, 0.1), CFrame.new(0, 0.18, -0.2), C(28, 26, 26))
		for _, s in { -1, 1 } do part(V(0.03, 0.03, 0.16), CFrame.new(s * 0.07, 0, 0.64), brass, M.Metal) end -- a loop to hang it by
		part(V(0.17, 0.03, 0.03), CFrame.new(0, 0, 0.72), brass, M.Metal)
	elseif kind == "glassL" or kind == "glassR" or kind == "glasses" then
		local red = C(196, 40, 44)
		for _, s in { -1, 1 } do
			if kind == "glassL" and s == 1 or kind == "glassR" and s == -1 then continue end
			local mid = V(s * 0.33, 0, 0)
			for i = 0, 11 do local a = i / 12 * math.pi * 2 part(V(0.06, 0.16, 0.07), CFrame.new(mid + V(math.cos(a) * 0.25, math.sin(a) * 0.2, 0)) * CFrame.Angles(0, 0, a), red) end
			part(V(0.02, 0.4, 0.48), CFrame.new(mid) * CFrame.Angles(0, math.pi / 2, 0), C(206, 230, 240), M.Glass, Enum.PartType.Cylinder).Transparency = 0.45
			part(V(0.02, 0.36, 0.03), CFrame.new(mid + V(0.03, 0, -0.02)) * CFrame.Angles(0, 0, 0.6), C(240, 250, 255)) -- the crack
			part(V(0.05, 0.05, 0.62), CFrame.new(s * 0.6, 0.06, 0.3) * CFrame.Angles(0, s * -0.06, 0), red)
			part(V(0.09, 0.05, 0.06), CFrame.new(s * 0.05, 0.05, 0), red)
		end
		if kind == "glasses" then part(V(0.12, 0.13, 0.12), CFrame.new(0, 0.05, 0), C(236, 226, 196), M.Fabric) end -- sticky tape round the middle
	elseif kind == "battery" then tube(0.28, 0.6, V(0, 0, 0), C(40, 70, 110), M.Metal) tube(0.12, 0.1, V(0, 0.34, 0), C(190, 190, 190), M.Metal) tube(0.29, 0.18, V(0, 0.1, 0), C(214, 172, 80), M.Metal)
	elseif kind == "milk" then tube(0.5, 0.9, V(0, 0.1, 0), C(236, 236, 228), M.Glass) tube(0.28, 0.3, V(0, 0.65, 0), C(236, 236, 228), M.Glass) tube(0.32, 0.08, V(0, 0.82, 0), C(190, 40, 44))
	elseif kind == "sugar" then tube(0.75, 0.4, V(0, 0, 0), C(206, 196, 170)) tube(0.62, 0.08, V(0, 0.23, 0), C(250, 248, 240), M.Sand)
	elseif kind == "biscuits" then tube(1, 0.55, V(0, 0, 0), C(36, 70, 60), M.Metal) tube(1.04, 0.1, V(0, 0.31, 0), C(186, 146, 74), M.Metal)
	elseif kind == "tea" then tube(0.75, 0.06, V(0, -0.25, 0), C(226, 220, 204)) tube(0.45, 0.45, V(0, 0, 0), C(232, 226, 210)) tube(0.37, 0.02, V(0, 0.22, 0), C(140, 86, 44)).Name = "Liquid" part(V(0.18, 0.28, 0.08), CFrame.new(0.3, 0, 0), C(232, 226, 210))
	elseif kind == "fuse" then part(V(0.7, 0.34, 0.34), CFrame.new(), C(226, 214, 186), M.Glass, Enum.PartType.Cylinder) for _, s in { -1, 1 } do part(V(0.18, 0.38, 0.38), CFrame.new(s * 0.36, 0, 0), C(176, 140, 74), M.Metal, Enum.PartType.Cylinder) end
	elseif kind == "backkey" or kind == "attickey" then
		local col = kind == "backkey" and C(176, 140, 74) or C(110, 110, 116)
		part(V(0.08, 0.34, 0.34), CFrame.new(0, 0, 0.3) * CFrame.Angles(0, math.pi / 2, 0), col, M.Metal, Enum.PartType.Cylinder)
		part(V(0.08, 0.08, 0.6), CFrame.new(0, 0, -0.1), col, M.Metal)
		part(V(0.08, 0.2, 0.08), CFrame.new(0, -0.12, -0.32), col, M.Metal)
	elseif kind == "alarm" then -- two bells, a hammer and a cross face
		local brass, cream = C(186, 146, 74), C(238, 230, 206)
		tube(0.02, 0.02, V(0, 0, 0), brass)
		part(V(0.3, 0.86, 0.86), CFrame.new(0, 0, 0) * CFrame.Angles(0, math.pi / 2, 0), C(120, 36, 34), M.Metal, Enum.PartType.Cylinder)
		part(V(0.04, 0.74, 0.74), CFrame.new(0, 0, -0.16) * CFrame.Angles(0, math.pi / 2, 0), cream, nil, Enum.PartType.Cylinder)
		part(V(0.04, 0.26, 0.03), CFrame.new(0, 0.1, -0.19), C(20, 18, 18)) part(V(0.2, 0.04, 0.03), CFrame.new(0.08, 0, -0.19), C(20, 18, 18))
		for _, s in { -1, 1 } do
			part(V(0.38, 0.3, 0.38), CFrame.new(s * 0.26, 0.5, 0) * CFrame.Angles(0, 0, -s * 0.5), brass, M.Metal, Enum.PartType.Ball)
			part(V(0.1, 0.26, 0.1), CFrame.new(s * 0.26, -0.46, 0) * CFrame.Angles(0, 0, s * 0.4), brass, M.Metal)
		end
		part(V(0.06, 0.24, 0.06), CFrame.new(0, 0.56, 0), brass, M.Metal).Name = "Hammer"
	elseif kind == "marbles" then -- a little cloth bag
		part(V(0.6, 0.6, 0.6), CFrame.new(0, -0.05, 0), C(96, 60, 110), M.Fabric, Enum.PartType.Ball)
		tube(0.22, 0.22, V(0, 0.3, 0), C(96, 60, 110), M.Fabric) tube(0.27, 0.05, V(0, 0.24, 0), C(214, 176, 90), M.Fabric)
		for i, c in { C(80, 170, 230), C(230, 90, 80), C(120, 210, 120) } do part(V(0.15, 0.15, 0.15), CFrame.new(-0.2 + i * 0.1, 0.42 + (i % 2) * 0.05, 0.02 * i), c, M.Glass, Enum.PartType.Ball) end
	elseif kind == "popper" then
		tube(0.34, 0.3, V(0, 0.18, 0), C(206, 46, 70)) tube(0.26, 0.14, V(0, 0, 0), C(236, 206, 90)) tube(0.14, 0.3, V(0, -0.18, 0), C(206, 46, 70))
		part(V(0.02, 0.36, 0.02), CFrame.new(0, -0.46, 0), C(240, 236, 224)) for i = 0, 3 do part(V(0.07, 0.07, 0.02), CFrame.new(math.cos(i * 1.6) * 0.12, 0.1 + i * 0.07, -0.17), C(240, 236, 224)) end
	elseif kind == "toffee" then
		part(V(0.5, 0.22, 0.3), CFrame.new(), C(150, 84, 34), M.Glass) for _, s in { -1, 1 } do part(V(0.2, 0.24, 0.26), CFrame.new(s * 0.34, 0, 0) * CFrame.Angles(0, 0, s * 0.3), C(214, 172, 70), M.Foil) end
	elseif kind == "slippers" then
		for _, s in { -1, 1 } do
			part(V(0.36, 0.14, 0.86), CFrame.new(s * 0.22, -0.1, 0), C(214, 128, 156), M.Fabric)
			part(V(0.42, 0.36, 0.46), CFrame.new(s * 0.22, 0.04, -0.2), C(238, 170, 192), M.Fabric, Enum.PartType.Ball)
			part(V(0.2, 0.2, 0.2), CFrame.new(s * 0.22, 0.2, -0.34), C(250, 246, 240), M.Fabric, Enum.PartType.Ball)
		end
	elseif kind == "cardigan" then
		for i = 0, 2 do part(V(0.95 - i * 0.05, 0.13, 0.7), CFrame.new(0, -0.14 + i * 0.13, 0) * CFrame.Angles(0, i * 0.08, 0), C(150, 96, 128):Lerp(C(110, 66, 96), i % 2 * 0.4), M.Fabric) end
		for i = 0, 2 do part(V(0.1, 0.03, 0.1), CFrame.new(-0.2 + i * 0.2, 0.2, -0.1), C(240, 232, 210)) end
	elseif kind == "hairpin" then
		for _, s in { -1, 1 } do part(V(0.04, 0.05, 0.9), CFrame.new(s * 0.07, 0, 0), C(60, 56, 60), M.Metal) end part(V(0.18, 0.05, 0.05), CFrame.new(0, 0, 0.45), C(60, 56, 60), M.Metal) part(V(0.2, 0.2, 0.2), CFrame.new(0, 0, 0.5), C(200, 60, 80), M.Glass, Enum.PartType.Ball)
	elseif kind == "ball" then part(V(0.7, 0.7, 0.7), CFrame.new(), C(214, 172, 80), M.Metal, Enum.PartType.Ball)
	elseif kind == "matches" then part(V(0.6, 0.22, 0.4), CFrame.new(), C(170, 40, 34), M.Cardboard) part(V(0.62, 0.1, 0.2), CFrame.new(), C(226, 212, 176), M.Cardboard)
	elseif kind == "petrol" then part(V(0.9, 1.1, 0.45), CFrame.new(0, -0.5, 0), C(150, 40, 32), M.Metal) part(V(0.5, 0.12, 0.14), CFrame.new(-0.1, 0.12, 0), C(150, 40, 32), M.Metal) tube(0.18, 0.3, V(0.32, 0.18, 0), C(40, 40, 40), M.Metal)
	elseif kind == "padlock" then part(V(0.5, 0.45, 0.2), CFrame.new(0, -0.3, 0), C(150, 130, 80), M.Metal) for _, s in { -1, 1 } do part(V(0.08, 0.3, 0.08), CFrame.new(s * 0.16, 0.05, 0), C(160, 160, 165), M.Metal) end part(V(0.4, 0.08, 0.08), CFrame.new(0, 0.22, 0), C(160, 160, 165), M.Metal)
	elseif kind == "cage" then -- the big bingo cage, carried by two
		local brass = C(186, 146, 74)
		part(V(4.6, 0.3, 2.6), CFrame.new(0, -1.3, 0), C(80, 52, 34), M.Wood)
		for _, s in { -1, 1 } do part(V(1.6, 0.2, 0.2), CFrame.new(s * 2.9, -1.1, 0), C(80, 52, 34), M.Wood) part(V(0.2, 2.2, 0.2), CFrame.new(s * 1.7, -0.2, 0), brass, M.Metal) end
		for i = 0, 11 do local a = i / 12 * math.pi * 2 part(V(3.2, 0.08, 0.08), CFrame.new(0, 0.4 + math.cos(a) * 1.15, math.sin(a) * 1.15), brass, M.Metal) end
		for _, x in { -1.6, 0, 1.6 } do for i = 0, 11 do local a = i / 12 * math.pi * 2 part(V(0.08, 0.08, 0.62), CFrame.new(x, 0.4 + math.cos(a) * 1.15, math.sin(a) * 1.15) * CFrame.Angles(a, 0, 0), brass, M.Metal) end end
		for i = 1, 9 do part(V(0.45, 0.45, 0.45), CFrame.new(math.random(-12, 12) / 10, -0.45 + math.random(0, 3) / 10, math.random(-5, 5) / 10), C(230, 220, 190), M.SmoothPlastic, Enum.PartType.Ball) end
	end
	return model
end
-- a torch in its owner's colour (GrandmaCosmetics)
function I.tint(model, colour)
	if model:GetAttribute("Tint") == colour then return end
	model:SetAttribute("Tint", colour)
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") then
			local was = p:GetAttribute("Was") or p.Color
			p:SetAttribute("Was", was)
			if was == C(140, 32, 30) then p.Color = colour:Lerp(C(20, 14, 18), 0.45) elseif was == C(78, 18, 18) then p.Color = colour:Lerp(C(20, 14, 18), 0.72) elseif p.Name == "Lens" then p.Color = colour end
		end
	end
end
return I
