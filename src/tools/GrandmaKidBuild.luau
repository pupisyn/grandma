-- THE BASE KID: everybody is this child. 3.8 studs tall, big head, short legs. The clothes, face and hair are put on by GrandmaSkins.
-- require(ServerStorage.GrandmaV4.Tools.GrandmaKidBuild:Clone()).install() -> StarterPlayer.StarterCharacter and ReplicatedStorage.GrandmaKid
local K = {}
local RS = game:GetService("ReplicatedStorage")
local V = Vector3.new
local ROOT = 1.9 -- how high the middle of the root part is
-- name = { shape, size, middle }  (feet on the floor at y = 0, looking along -Z, the left side is -X)
local LIMBS = {
	Head = { "egg", V(1.3, 1.24, 1.26), V(0, 3.04, 0) },
	UpperTorso = { "soft", V(1.0, 1.0, 0.68), V(0, 1.93, 0) },
	LowerTorso = { "soft", V(0.96, 0.5, 0.66), V(0, 1.38, 0) },
	UpperArm = { "pill", V(0.34, 0.62, 0.36), V(0.62, 2.03, 0) },
	LowerArm = { "pill", V(0.32, 0.6, 0.34), V(0.66, 1.63, 0) },
	Hand = { "egg", V(0.29, 0.33, 0.32), V(0.67, 1.31, 0) },
	UpperLeg = { "pill", V(0.45, 0.74, 0.47), V(0.24, 1.0, 0) },
	LowerLeg = { "pill", V(0.4, 0.66, 0.42), V(0.24, 0.56, 0) },
	Foot = { "shoe", V(0.44, 0.4, 0.74), V(0.25, 0.2, -0.1) },
}
local PINK, BLUE, NAVY = Color3.fromRGB(236, 188, 156), Color3.fromRGB(108, 148, 204), Color3.fromRGB(64, 78, 120)
local COLOUR = { Head = PINK, Hand = PINK, Foot = NAVY }
-- joint = { from, to, where }
local JOINTS = {
	{ "Root", "HumanoidRootPart", "LowerTorso", V(0, 1.38, 0) }, { "Waist", "LowerTorso", "UpperTorso", V(0, 1.52, 0) }, { "Neck", "UpperTorso", "Head", V(0, 2.44, 0) },
	{ "Shoulder", "UpperTorso", "UpperArm", V(0.55, 2.2, 0) }, { "Elbow", "UpperArm", "LowerArm", V(0.65, 1.82, 0) }, { "Wrist", "LowerArm", "Hand", V(0.67, 1.42, 0) },
	{ "Hip", "LowerTorso", "UpperLeg", V(0.24, 1.26, 0) }, { "Knee", "UpperLeg", "LowerLeg", V(0.24, 0.76, 0) }, { "Ankle", "LowerLeg", "Foot", V(0.24, 0.32, 0) },
}
local SIDED = { UpperArm = true, LowerArm = true, Hand = true, UpperLeg = true, LowerLeg = true, Foot = true }

function K.build(name)
	local m = Instance.new("Model")
	m.Name = name or "GrandmaKid"
	local shapes = RS:WaitForChild("GrandmaShapes")
	local root = Instance.new("Part")
	root.Name, root.Size, root.Transparency, root.Anchored, root.CanCollide = "HumanoidRootPart", V(1.2, 1.5, 0.7), 1, false, true
	root.CFrame = CFrame.new(0, ROOT, 0)
	root.TopSurface, root.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
	root.Parent = m
	m.PrimaryPart = root
	local function limb(full, l, side)
		local p = shapes[l[1]]:Clone()
		p.Name, p.Size = full, l[2]
		p.CFrame = CFrame.new(l[3].X * side, l[3].Y, l[3].Z)
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.Massless, p.CastShadow = false, full == "Head" or full == "UpperTorso", true, true, false, true
		local key = full:gsub("^Left", ""):gsub("^Right", "")
		p.Color, p.Material = COLOUR[key] or BLUE, (COLOUR[key] and key ~= "Foot") and Enum.Material.SmoothPlastic or Enum.Material.Fabric
		p.CustomPhysicalProperties = PhysicalProperties.new(0.7, 0.3, 0.1)
		p.Parent = m
		return p
	end
	for key, l in LIMBS do
		if SIDED[key] then limb("Left" .. key, l, -1) limb("Right" .. key, l, 1) else limb(key, l, 1) end
	end
	local function join(joint, from, to, where)
		local a, b = m[from], m[to]
		local here = CFrame.new(where)
		local a0, a1 = Instance.new("Attachment"), Instance.new("Attachment")
		a0.Name, a1.Name = joint .. "RigAttachment", joint .. "RigAttachment"
		a0.CFrame, a1.CFrame = a.CFrame:ToObjectSpace(here), b.CFrame:ToObjectSpace(here)
		a0.Parent, a1.Parent = a, b
		local j = Instance.new("Motor6D")
		j.Name, j.Part0, j.Part1, j.C0, j.C1 = joint, a, b, a0.CFrame, a1.CFrame
		j.Parent = b
	end
	for _, j in JOINTS do
		if SIDED[j[3]] then
			for _, s in { { "Left", -1 }, { "Right", 1 } } do
				join(s[1] .. j[1], SIDED[j[2]] and s[1] .. j[2] or j[2], s[1] .. j[3], V(j[4].X * s[2], j[4].Y, j[4].Z))
			end
		else join(j[1], j[2], j[3], j[4]) end
	end
	local hum = Instance.new("Humanoid")
	hum.RigType, hum.AutomaticScalingEnabled, hum.RequiresNeck, hum.BreakJointsOnDeath = Enum.HumanoidRigType.R15, false, false, true
	hum.HipHeight = ROOT - root.Size.Y / 2
	hum.CameraOffset = V(0, -0.65, 0) -- (the same as EYES in GrandmaMovement)
	local animator = Instance.new("Animator")
	animator.Parent = hum
	hum.Parent = m
	m:SetAttribute("GrandmaKid", true)
	return m
end
function K.install()
	for _, place in { { RS, "GrandmaKid" }, { game:GetService("StarterPlayer"), "StarterCharacter" } } do
		local was = place[1]:FindFirstChild(place[2])
		if was then was:Destroy() end
		K.build(place[2]).Parent = place[1]
	end
	return "kid installed"
end
return K
