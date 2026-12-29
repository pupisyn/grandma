-- WEST's helpers on top of the BuildKit. Edit only, never used in the game. (Safe to delete once the map is finished.)
local SS = game:GetService("ServerStorage")
local V4 = SS.GrandmaV4
local B = require(V4.Tools.GrandmaBuildKit:Clone())
local V, M, rgb = Vector3.new, Enum.Material, Color3.fromRGB
local W = { B = B }

---------------------------------------------------------------- MESHES: from the generator into GrandmaV4.Assets
-- W.collect("start of the prompt", "Name", front, props) finds the freshly made model in the workspace and files it as a master
function W.collect(prefix, name, front, props)
	local found
	for _, m in workspace:GetChildren() do if m:IsA("Model") and m.Name:sub(1, #prefix) == prefix then found = m break end end
	if not found then return name .. ": not there yet" end
	local old = V4.Assets:FindFirstChild(name)
	if old then old:Destroy() end
	local model = Instance.new("Model")
	model.Name = name
	local base = found:GetPivot().Rotation
	local parts = {}
	for _, p in found:GetDescendants() do if p:IsA("BasePart") then table.insert(parts, p) end end
	local turn = parts[1].CFrame.Rotation:Inverse()
	local mid = parts[1].Position
	for i, p in parts do
		p.CFrame = turn * (p.CFrame - mid)
		p.Name = #parts == 1 and name or p.Parent.Name
		p.Anchored, p.CanTouch, p.CanCollide = true, false, false
		pcall(function() p.CollisionFidelity = Enum.CollisionFidelity.Box end)
		for k, v in props or {} do p[k] = v end
		p.Parent = model
	end
	model.PrimaryPart = parts[1]
	if front then model:SetAttribute("Front", front) end
	model:SetAttribute("By", "WEST")
	model.Parent = V4.Assets
	found:Destroy()
	local _, s = model:GetBoundingBox()
	return string.format("%s: %.2f x %.2f x %.2f, %d part(s)", name, s.X, s.Y, s.Z, #parts)
end

---------------------------------------------------------------- A LIT STUDIO far from the building, to look at meshes in
W.STUDIO = V(-700, 100, 2400)
function W.studio(names, yaw)
	local f = workspace.GrandmaV4Map:FindFirstChild("WestStudio")
	if f then f:Destroy() end
	if not names then return end
	f = Instance.new("Folder")
	f.Name = "WestStudio"
	local o = W.STUDIO
	B.part(f, "Floor", V(120, 1, 60), CFrame.new(o + V(0, -0.5, 0)), M.SmoothPlastic, rgb(120, 118, 114))
	B.part(f, "Back", V(120, 40, 1), CFrame.new(o + V(0, 20, 22)), M.SmoothPlastic, rgb(130, 128, 124))
	for x = -40, 40, 20 do
		local l = B.part(f, "Light", V(1, 1, 1), CFrame.new(o + V(x, 14, -14)), M.Neon, rgb(255, 250, 240), { Transparency = 1 })
		local p = Instance.new("PointLight")
		p.Range, p.Brightness, p.Color, p.Shadows, p.Parent = 40, 1.6, rgb(255, 246, 232), x == 0, l
	end
	local keep = B.O
	B.origin(o)
	local total, sizes = 0, {}
	for i, n in names do
		local a = V4.Assets:FindFirstChild(n) or SS.GrandmaAssets:FindFirstChild(n)
		if a then local _, s = a:GetBoundingBox() sizes[i] = math.max(s.X, s.Z) + 1.2 total += sizes[i] else sizes[i] = 0 end
	end
	local x = total / 2 -- first name on the left when you look from -Z
	for i, n in names do
		if sizes[i] > 0 then
			B.put(n, f, x - sizes[i] / 2, 0, 0, yaw or 0, { solid = false })
			x -= sizes[i]
		end
	end
	B.origin(keep)
	f.Parent = workspace.GrandmaV4Map
	return total
end

return W
