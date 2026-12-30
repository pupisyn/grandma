-- TRAPS. She's been busy while everybody was asleep. They're somewhere else every time, and there are more of them the harder it is:
--   a squeaky board     tread on it and it shrieks. Creep, and it doesn't
--   a string of bells   across a doorway. Creep over it, or cut it
--   a mousetrap         SNAP. It hurts and it's loud. You can set it off yourself first
--   treacle             you can walk through it. Slowly
return function(Kit)
local Config, Place, rng, remote, rootOf = Kit.Config, Kit.Place, Kit.rng, Kit.remote, Kit.rootOf
local TweenService = game:GetService("TweenService")
local V, C, A, UP, M = Vector3.new, Color3.fromRGB, CFrame.Angles, Vector3.yAxis, Enum.Material
local S = Config.Sounds
local COUNT = { NORMAL = 12, HARD = 18, NIGHTMARE = 27, TORMENT = 48 }
local TIPS = {
	board = "The floorboards squeak. Creep over the loose ones (C).", bells = "She's strung bells across the doorways. Creep over them (C), or cut them down.",
	mousetrap = "Mousetraps! Look where you're putting your feet.", treacle = "Treacle. She's poured treacle on the floor.",
}
local function part(model, size, cf, colour, material, shape)
	local p = Instance.new("Part")
	p.Size, p.CFrame, p.Color, p.Material = size, cf, colour, material or M.SmoothPlastic
	if shape then p.Shape = shape end
	p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch = true, false, false, false
	p.Parent = model
	return p
end
local function newModel(m, name)
	local model = Instance.new("Model")
	model.Name, model.Parent = name, m.junk
	return model
end
local make = {}
function make.board(m, at)
	local hit = workspace:Raycast(at + UP, UP * -3, Place.shell())
	local floor = hit and hit.Instance
	local wood = not floor or floor.Material == M.Wood or floor.Material == M.WoodPlanks
	local colour = (floor and floor.Color or C(110, 76, 50)):Lerp(Color3.new(0, 0, 0), 0.3)
	local model, turn = newModel(m, "SqueakyBoard"), A(0, rng:NextInteger(0, 1) * math.pi / 2, 0)
	local cf = CFrame.new(at + UP * 0.02) * turn
	for i = -1, 1 do part(model, V(3, 0.09, 0.72), cf * CFrame.new(rng:NextNumber(-0.2, 0.2), i == 0 and 0.03 or 0, i * 0.76) * A(0, 0, i == 0 and 0.022 or 0), colour:Lerp(Color3.new(0, 0, 0), (i + 1) * 0.07), wood and M.Wood or floor.Material) end
	for _, x in { -1.2, 1.2 } do part(model, V(0.07, 0.03, 0.07), cf * CFrame.new(x, 0.07, 0), C(40, 38, 40), M.Metal) end
	return { model = model, r = 1.55 }
end
function make.mousetrap(m, at)
	local model = newModel(m, "Mousetrap")
	local cf = CFrame.new(at + UP * 0.05) * A(0, rng:NextNumber(0, 6.28), 0)
	part(model, V(1.1, 0.09, 0.6), cf, C(178, 140, 90), M.Wood)
	part(model, V(0.24, 0.1, 0.16), cf * CFrame.new(0.2, 0.09, 0), C(240, 200, 84))
	local bar = {}
	for _, b in { { V(0.05, 0.05, 0.52), CFrame.new(-0.46, 0.09, 0) }, { V(0.44, 0.05, 0.05), CFrame.new(-0.24, 0.09, 0.25) }, { V(0.44, 0.05, 0.05), CFrame.new(-0.24, 0.09, -0.25) } } do
		table.insert(bar, { part(model, b[1], cf * b[2], C(196, 198, 204), M.Metal), b[2] })
	end
	part(model, V(0.07, 0.1, 0.56), cf * CFrame.new(0, 0.07, 0), C(120, 122, 128), M.Metal)
	local function spring() for _, b in bar do TweenService:Create(b[1], TweenInfo.new(0.05), { CFrame = cf * A(0, 0, -math.pi + 0.08) * b[2] }):Play() end end
	return { model = model, r = 1.05, spring = spring }
end
function make.treacle(m, at)
	local model, wide = newModel(m, "Treacle"), rng:NextNumber(4.6, 6.4)
	local flat = CFrame.new(at + UP * 0.035) * A(0, 0, math.pi / 2)
	part(model, V(0.05, wide, wide), flat, C(46, 22, 8), M.SmoothPlastic, Enum.PartType.Cylinder).Reflectance = 0.16
	for i = 1, 5 do
		local a, d = i / 5 * 6.28 + rng:NextNumber(0, 0.8), rng:NextNumber(0.9, 1.9)
		part(model, V(0.045, d, d), flat + V(math.cos(a), 0, math.sin(a)) * (wide / 2 + rng:NextNumber(-0.4, 0.2)), C(46, 22, 8), M.SmoothPlastic, Enum.PartType.Cylinder).Reflectance = 0.16
	end
	return { model = model, r = wide / 2 + 0.2 }
end
function make.bells(m, _, gate)
	local side, n = gate.n:Cross(UP), gate.n * (rng:NextInteger(0, 1) * 2 - 1)
	local floor = workspace:Raycast(gate.c + n * 1.5 + UP, UP * -10, Place.shell())
	if not floor then return nil end
	local mid = V(gate.c.X, floor.Position.Y + 0.95, gate.c.Z) + n * 1.5
	-- from one wall to the other
	local ends = {}
	for _, s in { 1, -1 } do
		local hit = workspace:Raycast(mid, side * s * (gate.half + 1.6), Place.shell())
		ends[s] = mid + side * s * (hit and hit.Distance or gate.half + 0.25)
	end
	local model, a, b = newModel(m, "BellString"), ends[1], ends[-1]
	local long = (a - b).Magnitude
	if long < 2 or long > 14 then model:Destroy() return nil end
	part(model, V(long, 0.035, 0.035), CFrame.lookAt((a + b) / 2, b) * A(0, math.pi / 2, 0), C(150, 34, 40), M.Fabric, Enum.PartType.Cylinder)
	for _, e in { a, b } do part(model, V(0.13, 0.13, 0.13), CFrame.new(e), C(160, 130, 70), M.Metal, Enum.PartType.Ball) end
	local bells, count = {}, math.clamp(math.floor(long / 0.95), 3, 9)
	for i = 1, count do
		local at = a:Lerp(b, i / (count + 1)) - UP * 0.13
		table.insert(bells, part(model, V(0.2, 0.2, 0.2), CFrame.new(at), C(206, 164, 78), M.Metal, Enum.PartType.Ball))
		part(model, V(0.03, 0.05, 0.12), CFrame.new(at - UP * 0.07), C(30, 24, 16))
	end
	local function spring() -- down it comes, ringing
		for _, p in model:GetChildren() do
			TweenService:Create(p, TweenInfo.new(0.34 + rng:NextNumber(0, 0.12), Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = p.CFrame.Rotation + V(p.Position.X, floor.Position.Y + 0.08, p.Position.Z) + n * rng:NextNumber(-0.7, 0.7) }):Play()
		end
	end
	return { model = model, r = long / 2 + 0.5, spring = spring, plane = { at = mid, n = gate.n, side = side, half = long / 2 }, was = {} }
end
local WORDS = { mousetrap = { "Set it off", "Mousetrap" }, bells = { "Cut it down", "Bells on a string" } }

local function trip(m, t, player, info)
	local at = t.at
	if t.kind == "board" then
		Kit.playAt(m, at, S.boards, 0.6, 60)
		Kit.noise(m, at, 48 * (info.soft or 1), player)
		TweenService:Create(t.model:GetChildren()[2], TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, true), { CFrame = t.model:GetChildren()[2].CFrame - UP * 0.07 }):Play()
	elseif t.kind == "mousetrap" then
		t.done = true
		t.spring()
		Kit.playAt(m, at, S.snap, 1.1, 70)
		Kit.noise(m, at, 58, player)
		player:SetAttribute("StaggeredUntil", workspace:GetServerTimeNow() + 1.3)
		remote:FireClient(player, "hit")
		remote:FireClient(player, "say", "", "OW! My TOE!", 2)
	elseif t.kind == "bells" then
		t.done = true
		t.spring()
		for i = 0, 3 do task.delay(i * 0.11, Kit.playAt, m, at, S.bell, 0.5 - i * 0.09, 95) end
		Kit.playAt(m, at, S.clink, 1, 80)
		Kit.noise(m, at, 92, player)
	end
	info.tips = info.tips or {}
	if not info.tips[t.kind] then info.tips[t.kind] = true task.delay(1.6, function() if m.players[player] then remote:FireClient(player, "toast", "Careful!", TIPS[t.kind]) end end) end
end

-- lay some. areas = { house = true, ... }, share = how much of the usual number
function Kit.layTraps(m, areas, share)
	local Nav = Kit.Nav
	if not Nav or not Nav.ready then return end
	m.traps = m.traps or {}
	local list = m.traps
	local want = math.floor((COUNT[m.modeName] or 12) * (share or 1) + 0.5)
	local function roomy(at, gap)
		for _, t in list do if (t.at - at).Magnitude < gap then return false end end
		for player in m.players do local r = rootOf(player) if r and (r.Position - at).Magnitude < 9 then return false end end
		return true
	end
	local doors = {}
	for _, g in Nav.gates do if g.door and areas[Place.areaAt(g.c)] and not g.door:GetAttribute("Locked") then table.insert(doors, g) end end
	rng:Shuffle(doors)
	for i = 1, want do
		local roll = rng:NextNumber()
		local kind = roll < 0.4 and "board" or roll < 0.62 and "mousetrap" or roll < 0.8 and "bells" or "treacle"
		local gate = kind == "bells" and table.remove(doors) or nil
		if kind == "bells" and not gate then kind = "board" end
		for _ = 1, 8 do
			local at = gate and gate.c or Nav.random(rng, areas, kind == "treacle" and 2 or 1)
			if at and (gate or roomy(at, 9)) then
				local t = make[kind](m, at, gate)
				if t then
					t.kind, t.at, t.cool = kind, t.plane and t.plane.at or at, {}
					if WORDS[kind] then
						local holder = part(t.model, V(0.2, 0.2, 0.2), CFrame.new(t.at + UP * 0.2), C(0, 0, 0))
						holder.Transparency = 1
						t.prompt = Kit.newPrompt(m, holder, WORDS[kind][1], WORDS[kind][2], 1, function(player)
							if t.done then return end
							t.done = true
							t.spring()
							t.prompt:Destroy()
							Kit.playAt(m, t.at, kind == "bells" and S.clink or S.snap, 0.35, 34)
							Kit.noise(m, t.at, 15, player) -- (quietly)
						end, 5)
					end
					table.insert(list, t)
				end
				break
			end
			if gate then break end
		end
	end
	if m.trapsOn then return end
	m.trapsOn = true
	task.spawn(function()
		while m.running and not m.over do
			task.wait(0.08)
			local now = os.clock()
			for player, info in m.players do
				local r = rootOf(player)
				if not r or info.cupboard or r.Anchored then continue end
				local feet, v, sticky = r.Position - UP * 1.9, (r.AssemblyLinearVelocity * V(1, 0, 1)).Magnitude, false
				local creeping = info.crouching or v < Config.CrouchSpeed + 0.8
				for _, t in m.traps do
					if t.done then continue end
					local d = feet - t.at
					if math.abs(d.Y) > 3.4 or (d * V(1, 0, 1)).Magnitude > t.r + (t.plane and 1.5 or 0) then if t.plane then t.was[player] = nil end continue end
					if t.kind == "treacle" then
						sticky = true
						if v > 1 and now > (t.cool[player] or 0) then t.cool[player] = now + 0.7 Kit.playAt(m, feet, S.plop, 0.25, 30) end
					elseif t.plane then
						local through = d:Dot(t.plane.n)
						local s = through > 0 and 1 or -1
						local crossed = (t.was[player] and t.was[player] ~= s) or math.abs(through) < 0.3
						t.was[player] = s
						if crossed and math.abs(d:Dot(t.plane.side)) < t.plane.half + 0.3 and not creeping then trip(m, t, player, info) if t.prompt then t.prompt:Destroy() end end
					elseif t.kind == "mousetrap" or (not creeping and now > (t.cool[player] or 0)) then
						if t.kind == "mousetrap" and creeping and v < 0.5 then continue end
						t.cool[player] = now + 1.6
						trip(m, t, player, info)
						if t.done and t.prompt then t.prompt:Destroy() end
					end
				end
				if (player:GetAttribute("Sticky") == true) ~= sticky then player:SetAttribute("Sticky", sticky or nil) end
			end
		end
		for player in m.audience do player:SetAttribute("Sticky", nil) end
	end)
end
end
