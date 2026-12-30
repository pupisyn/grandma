-- WHAT TIME IS IT? Every clock in the building (and the one on the bus station) tells the time in the story.
-- The server says how far along the night is (attribute Clock on the map). A clock with the attribute Stopped has stopped, whatever the time is.
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Ui = require(RS:WaitForChild("GrandmaUi"))
local map = workspace:WaitForChild("GrandmaGame")
local V = Vector3.new

local base, till, slow, since = 18 * 60 + 12, 18 * 60 + 30, 20, 0
local function read()
	local a, b, c, d = (map:GetAttribute("Clock") or ""):match("^([%d%.]+),([%d%.]+),([%d%.]+),([%d%.]+)$")
	if a then base, till, slow, since = tonumber(a), tonumber(b), tonumber(c), tonumber(d) end
end
map:GetAttributeChangedSignal("Clock"):Connect(read)
read()
function Ui.clockNow() return math.min(till, base + (workspace:GetServerTimeNow() - since) / math.max(0.1, slow)) % 1440 end
function Ui.clockWords(m)
	m = math.floor(m or Ui.clockNow())
	local h = math.floor(m / 60)
	return string.format("%d:%02d %s", (h + 11) % 12 + 1, m % 60, h < 12 and "am" or "pm")
end

-- the hands: where the middle of the face is, and which part is which (the grandfather clocks' and the tower's have no names)
local clocks = {}
local function find(model)
	local c = { model = model, hands = {} }
	local tall, tower = model.Name == "clocktall", model.Name == "TowerClock"
	c.middle = tall and V(0, 7.05, 0) or V(0, 0, 0)
	for _, d in model:GetDescendants() do
		if not d:IsA("BasePart") then continue end
		local q = model:GetPivot():PointToObjectSpace(d.Position)
		if d.Name == "HourHand" then c.hands.hour = { p = d, z = q.Z, axis = "X" }
		elseif d.Name == "MinuteHand" and d:IsA("BasePart") then c.hands.minute = { p = d, z = q.Z, axis = "X" }
		elseif tall and math.abs(q.Z + 0.82) < 0.006 and d.Size.X < 0.4 then c.hands.hour = { p = d, z = q.Z, axis = "X" }
		elseif tall and math.abs(q.Z + 0.83) < 0.004 and d.Size.X < 0.6 then c.hands.minute = { p = d, z = q.Z, axis = "X" }
		elseif tower and math.abs(q.Z + 0.42) < 0.01 then c.hands.hour = { p = d, z = q.Z, axis = "Z" }
		elseif tower and math.abs(q.Z + 0.46) < 0.01 then c.hands.minute = { p = d, z = q.Z, axis = "Z" } end
	end
	return c.hands.hour and c.hands.minute and c or nil
end
local function point(c, hand, turn) -- turn = how far round, 0 to 1. (You're looking at it from the front, so it goes the other way)
	local a = turn * math.pi * 2
	local dir = V(-math.sin(a), math.cos(a), 0)
	local p, long = hand.p, hand.axis == "X" and hand.p.Size.X or hand.p.Size.Z
	local at = c.middle + dir * long * 0.42 + V(0, 0, hand.z)
	local cf
	if hand.axis == "X" then cf = CFrame.fromMatrix(at, dir, V(0, 0, 1):Cross(dir), V(0, 0, 1))
	else cf = CFrame.fromMatrix(at, V(0, 0, 1), dir:Cross(V(0, 0, 1)), dir) end
	p.CFrame = c.model:GetPivot() * cf
end
local function gather()
	table.clear(clocks)
	for _, d in map:GetDescendants() do
		if d:IsA("Model") and (d.Name == "clocktall" or d.Name == "clockwall" or d.Name == "TowerClock") then
			local ok, c = pcall(find, d)
			if ok and c then table.insert(clocks, c) end
		end
	end
end
local nextLook = 0
while true do
	if os.clock() > nextLook then nextLook = os.clock() + 12 gather() end -- (far away ones come and go)
	local now, eye = Ui.clockNow(), workspace.CurrentCamera.CFrame.Position
	for i, c in clocks do
		if not c.model.Parent or (c.model:GetPivot().Position - eye).Magnitude > 160 then continue end
		local m = c.model:GetAttribute("Stopped") or now + (i % 3 - 1) * 0.4 -- (no two clocks quite agree)
		pcall(point, c, c.hands.hour, (m % 720) / 720)
		pcall(point, c, c.hands.minute, (m % 60) / 60)
	end
	task.wait(0.5)
end
