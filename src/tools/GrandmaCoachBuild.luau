-- THE COACH HOME: the one that's full. Stands on the path outside the front door, facing the gates.
-- Run in Studio: require(ServerStorage.GrandmaV4.Tools.GrandmaCoachBuild:Clone()).build()  -> GrandmaGame.Yard.Props.Coach (hidden by GrandmaBus until it's wanted)
local B = {}
local P = require(game.ServerStorage.GrandmaV4.Tools.GrandmaProps:Clone())
local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
local O = V(400, 60, 2400)
B.AT = CFrame.new(O + V(1.2, 0, -78)) -- its front looks along -Z, towards the gates
function B.build()
	local props = workspace.GrandmaGame.Yard.Props
	local old = props:FindFirstChild("Coach") if old then old:Destroy() end
	local lo, hi = { M.SmoothPlastic, rgb(16, 58, 66), 0, 0.08 }, { M.SmoothPlastic, rgb(178, 152, 104), 0, 0.03 }
	local gold = { M.Metal, rgb(222, 178, 88), 0, 0.15 }
	local m, p = P.make("bus", B.AT, nil, { lo = lo, hi = hi, dest = "HOME", num = "31", name = "Coach" })
	-- a gold line, and the name down both sides
	for s = -1, 1, 2 do
		p:b(s * 4.66, 4.05, 0.6, 0.06, 0.14, s < 0 and 26 or 31, gold, { shadow = false }) p:b(s * 4.66, 1.5, 0.6, 0.06, 0.14, 14, gold, { shadow = false })
		local board = p:b(s * 4.64, 1.85, -0.1, 0.05, 1.9, 14.4, lo, { shadow = false })
		P.words(board, s < 0 and Enum.NormalId.Left or Enum.NormalId.Right, "MORWEN MYSTERY TOURS", { px = 40, font = P.TITLE, col = rgb(250, 214, 130), far = 90 })
	end
	-- it's lit up like a front room in there
	for i = 0, 3 do
		local b = p:b(0, 8.96, -9.6 + i * 6.2, 1.8, 0.1, 0.8, "bulb", { n = "Glow", shadow = false })
		local l = Instance.new("PointLight") l.Color, l.Brightness, l.Range = rgb(255, 196, 120), 0.5, 10 l.Parent = b
	end
	-- steamed-up curtains at the back window
	for s = -1, 1, 2 do p:b(s * 2.1, 5.3, 16.6, 0.8, 2.6, 0.1, "redcloth", { shadow = false }) end
	local function mark(name, x, y, z, size, turn)
		local q = Instance.new("Part")
		q.Name, q.Size, q.CFrame, q.Transparency, q.Anchored, q.CanCollide, q.CanQuery, q.CanTouch = name, size, B.AT * CFrame.new(x, y, z) * CFrame.Angles(0, turn or 0, 0), 1, true, false, false, false
		q.Parent = m
		return q
	end
	local n = 0
	for _, x in { -2.1, 2.1 } do -- one by every window (they're big people)
		for i = 0, 6 do n += 1 mark(string.format("Rider%02d", n), x, 3.66, -8.2 + i * 3.5, V(1.2, 0.1, 1.4)) end
	end
	for i = 0, 6 do mark(string.format("Stand%02d", i + 1), 0, 2.15, -6.45 + i * 3.5, V(1, 0.1, 1)) end -- and more standing up down the middle
	for _, d in m:GetDescendants() do if d.Name == "Window" then d.Transparency = 0.8 end end
	mark("Driver", 2.6, 3.8, -13.2, V(1.6, 0.1, 1.4))
	mark("DoorSpot", -6.4, 3.4, -14.9, V(1, 1, 1))
	local engine = mark("Engine", 0, 2, -15, V(1, 1, 1))
	-- exhaust, round the back
	local pipe = mark("Pipe", -3.4, 1, 17.6, V(0.4, 0.4, 0.4), math.pi)
	local e = Instance.new("ParticleEmitter")
	e.Name, e.Texture, e.Color = "Smoke", "rbxasset://textures/particles/smoke_main.dds", ColorSequence.new(rgb(150, 156, 170))
	e.Size, e.Transparency = NumberSequence.new(0.6, 3.4), NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.72), NumberSequenceKeypoint.new(1, 1) })
	e.Lifetime, e.Rate, e.Speed, e.SpreadAngle, e.Rotation, e.RotSpeed, e.EmissionDirection, e.LightInfluence = NumberRange.new(1.4, 2.4), 14, NumberRange.new(2, 4), Vector2.new(14, 14), NumberRange.new(0, 360), NumberRange.new(-30, 30), Enum.NormalId.Front, 1
	e.Parent = pipe
	m.WorldPivot = B.AT
	m.Parent = props
	return "coach " .. #m:GetDescendants()
end
return B
