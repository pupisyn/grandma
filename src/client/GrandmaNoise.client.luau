-- THE NOISE METER, once she's broken her glasses. She can't see you any more. She can hear you.
-- The needle is how much noise you're making right now, and the little ears are how cross she's getting. (The rules are in
-- Server.GrandmaBrain, "BLIND". This only shows them.) Also here: your hearts, her sniffing you, and wriggling free.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Config = require(RS:WaitForChild("GrandmaConfig"))
local Ui = require(RS:WaitForChild("GrandmaUi"))
local map = workspace:WaitForChild("GrandmaGame")
local me = Players.LocalPlayer
local make, text, tween, state, S = Ui.make, Ui.text, Ui.tween, Ui.state, Config.Sounds
local FLAT = Vector3.new(1, 0, 1)
local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

local box = make("CanvasGroup", { Name = "NoiseMeter", Size = UDim2.fromOffset(236, 150), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 1, -122), BackgroundTransparency = 1, GroupTransparency = 1 }, Ui.safe)
local plate = make("Frame", { Size = UDim2.new(1, -8, 1, -8), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.22, BorderSizePixel = 0 }, box)
Ui.corner(plate, 12)
make("UIStroke", { Color = Ui.GOLD, Transparency = 0.35, Thickness = 2 }, plate)
local words = text({ Size = UDim2.new(1, -16, 0, 22), Position = UDim2.fromOffset(8, 6), FontFace = Ui.TITLE, TextSize = 20, TextColor3 = Ui.GOLD, Text = "She's listening" }, plate)
local PIVOT = UDim2.new(0.5, 0, 0, 104)
local ticks = {}
for i = 0, 18 do
	local k = i / 18
	local arm = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = PIVOT, Size = UDim2.fromOffset(5, 132), Rotation = -66 + 132 * k, BackgroundTransparency = 1 }, plate)
	local colour = k < 0.35 and rgb(120, 190, 120) or k < 0.68 and rgb(232, 184, 80) or rgb(226, 62, 50)
	ticks[i] = make("Frame", { Size = UDim2.new(1, 0, 0, i % 3 == 0 and 14 or 9), BackgroundColor3 = colour, BorderSizePixel = 0 }, arm)
	Ui.corner(ticks[i], 2)
end
local needle = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = PIVOT, Size = UDim2.fromOffset(4, 108), Rotation = -66, BackgroundTransparency = 1, ZIndex = 3 }, plate)
make("Frame", { Size = UDim2.fromScale(1, 0.5), BackgroundColor3 = Ui.BONE, BorderSizePixel = 0, ZIndex = 3 }, needle)
local hub = make("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = PIVOT, Size = UDim2.fromOffset(18, 18), BackgroundColor3 = Ui.GOLD, BorderSizePixel = 0, ZIndex = 4 }, plate)
Ui.corner(hub, UDim.new(1, 0))
local how = text({ Size = UDim2.new(0, 96, 0, 18), Position = UDim2.new(0, 8, 1, -26), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left }, plate)
-- how cross is she? Five ears
local ears = {}
for i = 1, 5 do
	local e = make("Frame", { Size = UDim2.fromOffset(13, 18), Position = UDim2.new(1, -92 + (i - 1) * 17, 1, -28), BackgroundColor3 = rgb(70, 56, 52), BorderSizePixel = 0 }, plate)
	Ui.corner(e, UDim.new(0.5, 0))
	local hole = make("Frame", { Size = UDim2.fromOffset(6, 9), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = Ui.INK, BackgroundTransparency = 0.3, BorderSizePixel = 0 }, e)
	Ui.corner(hole, UDim.new(0.5, 0))
	ears[i] = e
end

-- hearts, by your number
local hearts = text({ Name = "Hearts", Size = UDim2.fromOffset(90, 26), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 268, 1, -84), TextSize = 24, TextColor3 = rgb(232, 66, 70), TextXAlignment = Enum.TextXAlignment.Left, Text = "" }, Ui.safe)
local function showHearts() hearts.Text = state.inMatch and string.rep("\u{2665} ", me:GetAttribute("Hearts") or 0) or "" end
me:GetAttributeChangedSignal("Hearts"):Connect(showHearts)
me:GetAttributeChangedSignal("InMatch"):Connect(function() task.wait(0.1) showHearts() end)

local SAYS = {
	prowl = { "She's listening", Ui.GOLD }, leave = { "She's moving off", Ui.GOLD }, hark = { "She heard something", rgb(255, 196, 90) }, creep = { "She's coming to see", rgb(255, 150, 70) },
	run = { "SHE HEARD YOU. RUN!", rgb(255, 70, 60) }, sniff = { "Don't. Move.", rgb(190, 220, 255) }, stunned = { "She can't hear a thing", rgb(150, 220, 150) },
}
local level, spike, shown, still = 0, 0, false, 0
local function blindOne()
	local stuff = map:FindFirstChild("MatchStuff")
	for _, c in stuff and stuff:GetChildren() or {} do if c:GetAttribute("Blind") then return c end end
	return nil
end
local her, nextLook = nil, 0
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	if now > nextLook then nextLook = now + 0.4 her = state.inMatch and blindOne() or nil end
	local on = her ~= nil and her.Parent ~= nil and not me:GetAttribute("Hiding") and me:GetAttribute("InMatch") == true
	if on ~= shown then
		shown = on
		tween(box, 0.5, { GroupTransparency = on and 0 or 1 })
	end
	if not on then return end
	local root = me.Character and me.Character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local v = (root.AssemblyLinearVelocity * FLAT).Magnitude
	local loud = v < 0.8 and 0 or v < Config.CrouchSpeed + 0.8 and 0.1 or v > Config.WalkSpeed + 3 and 0.94 or 0.5
	loud *= me:GetAttribute("Soft") or 1
	if (me:GetAttribute("Debuffs") or ""):find("Wheeze") then loud = math.max(loud, 0.2) end
	spike = math.max(0, spike - dt * 0.75)
	local want = math.clamp(math.max(loud + math.noise(now * 7, 1) * 0.05 * (loud > 0 and 1 or 0.3), spike), 0, 1)
	level += (want - level) * (1 - math.exp(-dt * (want > level and 16 or 5)))
	needle.Rotation = -66 + 132 * level
	for i = 0, 18 do ticks[i].BackgroundTransparency = level >= i / 18 and 0 or 0.78 end
	how.Text = level < 0.06 and "Silent" or level < 0.25 and "Creeping" or level < 0.6 and "Footsteps" or level < 0.8 and "Loud" or "DEAFENING"
	local doing, cross = her:GetAttribute("State"), her:GetAttribute("Anger") or 0
	if her:GetAttribute("Stunned") then doing = "stunned" end
	local says = SAYS[doing] or SAYS.prowl
	words.Text = says[1]
	words.TextColor3 = (doing == "run" or doing == "sniff") and Ui.settings.flashes ~= false and says[2]:Lerp(Ui.BONE, 0.5 + 0.5 * math.sin(now * 9)) or says[2]
	for i, e in ears do e.BackgroundColor3 = cross >= i / 5 - 0.1 and rgb(226, 70, 56):Lerp(rgb(255, 170, 90), 1 - i / 5) or rgb(70, 56, 52) end
	plate.Position = UDim2.fromOffset(4 + math.noise(now * 20, 4) * 8 * math.max(0, level - 0.6) * 2, 4 + math.noise(4, now * 20) * 8 * math.max(0, level - 0.6) * 2)
end)

local on = {}
function on.noise(amount) spike = math.max(spike, math.clamp(tonumber(amount) or 0.4, 0, 1)) end
-- her face is right by yours, and she's breathing you in
function on.sniffed(from)
	still = os.clock()
	Ui.oneShot(math.random() < 0.5 and S.breath or S.breath2, 0.9, 0.72 + math.random() * 0.1, 2.2)
	Ui.oneShot(S.heartbeat, 1.1, 1.25, 1.4)
	Ui.shake(0.09, 1)
	local edges = Ui.edges
	if edges then tween(edges, 0.15, { GroupTransparency = 0 }) task.delay(0.4, function() if os.clock() - still > 0.35 then tween(edges, 0.8, { GroupTransparency = 0.25 }) end end) end
end
function on.reach()
	Ui.oneShot(S.boards, 0.7, 0.8, 1.4)
	Ui.shake(0.45, 0.8)
	Ui.toast("She doesn't fit", "Her arm does. Get back!")
end
function on.wriggle(what, left)
	Ui.oneShot(Config.Stingers[2], 0.9)
	Ui.oneShot(S.rip, 0.9)
	Ui.shake(1.2, 0.9)
	if what == "cardigan" then Ui.toast("She's got the cardigan!", "Not you. RUN!", rgb(255, 190, 120)) else Ui.toast("You wriggled free!", left > 0 and left .. " left. RUN!" or "You won't manage that twice. RUN!", rgb(255, 120, 120)) end
end
RS:WaitForChild("GrandmaEvent").OnClientEvent:Connect(function(kind, ...) if on[kind] then on[kind](...) end end)
