-- PEOPLE, ON YOUR SCREEN: smooth walking, breathing, heads then bodies turning to look, leaning into a run,
-- and seated villagers who drink tea, knit, clap, doze and chat. All of it sits on top of the normal animations.
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Ui = require(RS:WaitForChild("GrandmaUi"))
local state = Ui.state
local Place = require(RS:WaitForChild("GrandmaPlace"))
local TextChatService = game:GetService("TextChatService")
local CALLS = { "Over here, duck! Card, please!", "Yoo-hoo! I've no card, love!", "One for me, poppet!", "Ooh, a lucky one, please!", "Don't forget me, my lovely!", "Card for table five, pet!", "Quick, quick! It's nearly eyes down!", "I'll have the one with 88 on it!" }
local function bubble(model, words)
	local head = model:FindFirstChild("Head")
	if head then TextChatService:DisplayBubble(head, words) end
end
local HELLOS = { "Hello, duck!", "Alright, poppet?", "Ooh, a little one!", "Cooee!", "Evening, sweetheart!", "Mind the handbag!", "You'll catch your death!", "Coo, you've grown!" }
local OOHS = { "Ooh, one off!", "Ooh! Got it!", "That's me!", "Typical!", "Come on, come ON!", "Never my number!", "Oh, smashing!" }
local lastHello, calledAt = 0, -9
local me = Players.LocalPlayer
local map = workspace:WaitForChild("GrandmaGame")
local function eyeAt() return state.eye or workspace.CurrentCamera.CFrame.Position end -- in a minigame the camera is somewhere else, but you aren't

local posed = {} -- [model] = info
local JOINTS = { "Neck", "Waist", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow" }
local function pose(model)
	if posed[model] or not model:IsA("Model") or not model:FindFirstChildOfClass("Humanoid") then return end
	local p = { joints = {}, was = {}, out = {}, yaw = 0, pitch = 0, twist = 0, up = 0, tilt = 0, twitch = 0, lean = 0, phase = model:GetAttribute("Breathe") or math.random() * 6 }
	for _, d in model:GetDescendants() do
		if (d:IsA("AnimationConstraint") or d:IsA("Motor6D")) and table.find(JOINTS, d.Name) then p.joints[d.Name] = d end
	end
	if p.joints.Neck then posed[model] = p end
end
local function watchFolder(folder)
	for _, c in folder:GetChildren() do task.delay(0.3, pose, c) end
	folder.ChildAdded:Connect(function(c) task.delay(0.3, pose, c) end)
end
map.ChildAdded:Connect(function(c) if c.Name == "MatchStuff" then watchFolder(c) end end)
if map:FindFirstChild("MatchStuff") then watchFolder(map.MatchStuff) end
task.spawn(function() watchFolder(map:WaitForChild("Lobby"):WaitForChild("LobbyPeople")) end)
local function watchPlayer(player)
	player.CharacterAdded:Connect(function(c) task.delay(1.5, pose, c) end)
	if player.Character then task.delay(1.5, pose, player.Character) end
end
-- people who are far away arrive in bits (streaming), or go and come back: keep checking that everybody's joints are found
task.spawn(function()
	while true do
		task.wait(0.7)
		for model, p in posed do
			if not p.joints.Neck:IsDescendantOf(workspace) then posed[model] = nil
			elseif (p.looks or 0) < 6 then -- the rest of the joints may have turned up since
				p.looks = (p.looks or 0) + 1
				for _, d in model:GetDescendants() do
					if (d:IsA("AnimationConstraint") or d:IsA("Motor6D")) and table.find(JOINTS, d.Name) then p.joints[d.Name] = d end
				end
			end
		end
		for _, folder in { map:FindFirstChild("MatchStuff") or false, map:FindFirstChild("Lobby") and map.Lobby:FindFirstChild("LobbyPeople") or false } do
			if folder then for _, c in folder:GetChildren() do if not posed[c] then pose(c) end end end
		end
		for _, player in Players:GetPlayers() do if player.Character and not posed[player.Character] then pose(player.Character) end end
	end
end)
Players.PlayerAdded:Connect(watchPlayer)
for _, p in Players:GetPlayers() do watchPlayer(p) end

-- add a bit on top of whatever the animation is doing, without it ever piling up
local function bend(p, name, cf)
	local j = p.joints[name]
	if not j then return end
	local now = j.Transform
	if now == p.out[name] then now = p.was[name] end
	p.was[name] = now
	p.out[name] = cf * now
	j.Transform = p.out[name]
end
local A = CFrame.Angles
local function towards(a, b, rate, dt) return a + (b - a) * (1 - math.exp(-dt * rate)) end

-- the server moves NPCs 20 times a second: draw the steps in between
RunService.PreRender:Connect(function(dt)
	for model, p in posed do
		local at = model:GetAttribute("At")
		local root = at and model:FindFirstChild("HumanoidRootPart")
		if not root then p.shown = nil continue end
		if not p.shown or (p.shown.Position - at.Position).Magnitude > 8 then p.shown = at end
		local next = p.shown:Lerp(at, 1 - math.exp(-dt * 18))
		-- never cut a corner through a wall while drawing in between
		if Place.wallBetween(next.Position, at.Position, 0) then next = at end
		p.shown = next
		root.CFrame = p.shown
	end
end)

-- a number's been called: the players look up at the big screen, and somebody always has something to say
map:GetAttributeChangedSignal("BingoNow"):Connect(function()
	if type(map:GetAttribute("BingoNow")) ~= "number" then return end
	calledAt = os.clock()
	local near = {}
	for model in posed do
		local act = model:GetAttribute("Act")
		local head = model:FindFirstChild("Head")
		if (act == "dab" or act == "card") and head and (head.Position - eyeAt()).Magnitude < 45 then table.insert(near, model) end
	end
	if #near > 0 then task.delay(1.6, bubble, near[math.random(1, #near)], OOHS[math.random(1, #OOHS)]) end
end)

local function sitting(p, style, t)
	local k = t + p.phase * 3
	local ls, rs, le, re, ly, ry, nod = 0, 0, 0, 0, 0, 0, 0
	if (style == "dab" or style == "card") and os.clock() - calledAt < 3.2 then
		local age = os.clock() - calledAt
		if age < 1.5 then ls, rs, le, re, nod = 0.35, 0.35, 0.9, 0.9, 0.35 -- eyes on the big screen
		else ls, rs, le, re, nod = 0.4, 0.5, 0.95, 0.7 + math.abs(math.sin(age * 9)) * 0.45, -0.4 end -- dab!
	elseif style == "dab" then
		ls, rs, le, re, nod = 0.4, 0.45, 0.95, 0.95, -0.3 + math.sin(k * 0.7) * 0.08
	elseif style == "paper" then
		ls, rs, le, re = 0.75, 0.75, 0.75, 0.75
		ly, ry, nod = -0.12, 0.12, -0.12 + math.sin(k * 0.3) * 0.05
	elseif style == "laugh" then
		local ha = math.clamp(math.sin(k * 0.55) * 2.5 - 0.8, 0, 1)
		rs, re = 0.3 + ha * 0.6, 0.9 + math.sin(k * 3.1) * 0.2
		ls, le = 0.2, 0.6
		nod = ha * (0.25 + math.sin(k * 13) * 0.1)
	elseif style == "tea" then
		local sip = math.clamp(math.sin(k * 0.8) * 3 - 2, 0, 1)
		rs, re, nod = 0.35 + sip * 0.6, 0.9 + sip * 0.7, sip * 0.2
		ls, le = 0.2, 0.7
	elseif style == "knit" then
		ls, rs = 0.35, 0.35
		le, re, nod = 1.15 + math.sin(k * 7) * 0.13, 1.15 - math.sin(k * 7) * 0.13, -0.3
	elseif style == "clap" then
		local on = math.sin(k * 0.6) > 0.55
		ls, rs = on and 0.75 or 0.15, on and 0.75 or 0.15
		le, re = on and 0.8 or 0.5, on and 0.8 or 0.5
		local c = on and math.abs(math.sin(k * 8)) * 0.35 or 0
		ly, ry = -c, c
	elseif style == "doze" then
		nod = -0.45 - math.sin(k * 0.9) * 0.08
		ls, rs, le, re = 0.15, 0.15, 0.5, 0.5
	elseif style == "chat" then
		local on = math.sin(k * 0.5) > 0
		rs, re = on and 0.4 + math.sin(k * 3) * 0.15 or 0.15, on and 1 + math.sin(k * 4.3) * 0.25 or 0.5
		ls, le, nod = 0.15, 0.5, on and math.sin(k * 2.7) * 0.08 or 0
	elseif style == "card" then
		ls, rs, le, re, nod = 0.4, 0.4, 0.95, 0.95 + math.clamp(math.sin(k * 1.7) * 4 - 3, 0, 1) * 0.5, -0.35
	elseif style == "wave" then
		local on = math.sin(k * 0.35) > 0.8
		rs, re = on and 2.2 or 0.2, on and 0.6 + math.sin(k * 9) * 0.35 or 0.5
		ls, le = 0.2, 0.6
	end
	return ls, rs, le, re, ly, ry, nod
end

RunService.PreSimulation:Connect(function(dt)
	local eye, t = eyeAt(), os.clock()
	for model, p in posed do
		if not model.Parent then posed[model] = nil continue end
		local head, torso = model:FindFirstChild("Head"), model:FindFirstChild("UpperTorso")
		if not head or not torso or (head.Position - eye).Magnitude > 100 then continue end
		local player = Players:GetPlayerFromCharacter(model)
		if player == me then continue end

		-- where are they looking?
		local look
		if player then
			local aim = player:GetAttribute("Aim")
			if typeof(aim) == "Vector3" then look = head.Position + aim * 10 end
		else
			local who = model:GetAttribute("LookAt")
			if who then
				local other = Players:GetPlayerByUserId(who)
				local h = other and other.Character and other.Character:FindFirstChild("Head")
				if h then look = other == me and eye or h.Position end
			end
			look = look or model:GetAttribute("LookAtPos")
			local d = (head.Position - eye).Magnitude
			if not look and model:GetAttribute("HeadTrack") and d < 30 then look = eye end
			if not look and model:GetAttribute("SitStyle") and d < 11 and math.sin(t * 0.4 + p.phase) > 0 then look = eye end
		end
		local yaw, pitch = 0, 0
		local root = model:FindFirstChild("HumanoidRootPart")
		if look and root and (look - head.Position).Magnitude > 0.5 then
			local d = root.CFrame:VectorToObjectSpace((look - head.Position).Unit)
			local owl = model:GetAttribute("FullTurn") -- necks shouldn't go that far round
			if d.Z < 0.5 or owl then
				yaw = math.clamp(math.atan2(-d.X, -d.Z), owl and -2.95 or -1.5, owl and 2.95 or 1.5)
				pitch = math.clamp(math.asin(math.clamp(d.Y, -1, 1)), -0.6, 0.5)
			end
		end
		local hunter = model:GetAttribute("Hunter")
		if hunter and math.random() < dt * 0.8 then p.twitch = (math.random() - 0.5) * 1.1 end -- something's wrong with her neck
		p.twitch *= math.exp(-dt * 7)
		p.up = towards(p.up, model:GetAttribute("NeckUp") or 0, 5, dt)
		p.tilt = towards(p.tilt, math.rad(model:GetAttribute("NeckTilt") or 0), 5, dt)
		local round = model:GetAttribute("FullTurn")
		p.yaw = towards(p.yaw, yaw, round and 1.5 or 8, dt) -- head first...
		p.twist = towards(p.twist, round and 0 or yaw * 0.35, 2.6, dt) -- ...then the body follows
		p.pitch = towards(p.pitch, pitch, 6, dt)

		-- how fast are they going?
		local speed = model:GetAttribute("Speed") or (player and root and (root.AssemblyLinearVelocity * Vector3.new(1, 0, 1)).Magnitude) or 0
		p.lean = towards(p.lean, math.clamp((speed - (player and 13 or 9)) / 10, 0, 1) * (model:GetAttribute("Kind") == "Grandma" and 0.28 or 0.18), 5, dt)
		local breath = math.sin(t * (1.6 + p.lean * 12) + p.phase)

		local ls, rs, le, re, ly, ry, nod = 0, 0, 0, 0, 0, 0, 0
		local style = model:GetAttribute("SitStyle")
		if style then ls, rs, le, re, ly, ry, nod = sitting(p, style, t) end
		local act = model:GetAttribute("Act")
		local bend_, roll = 0, 0
		local distance = (head.Position - eye).Magnitude
		if not style and act then -- busy people on their feet
			local k = t + p.phase * 3
			if act == "sweep" then ls, rs, le, re, ly, bend_ = 0.55 + math.sin(k * 2.2) * 0.3, 0.55 + math.sin(k * 2.2) * 0.3, 0.6, 0.6, math.sin(k * 2.2) * 0.35, -0.18
			elseif act == "pour" then local tip = math.clamp(math.sin(k * 0.7) * 3 - 1.5, 0, 1) rs, re, ls, le, nod = 0.55 + tip * 0.3, 0.9 - tip * 0.25, 0.2, 0.7, -0.2 * tip
			elseif act == "book" then local thump = math.clamp(math.sin(k * 1.3) * 4 - 3, 0, 1) rs, re, ls, le, nod = 0.55 - thump * 0.3, 1.1 - thump * 0.3, 0.45, 0.8, -0.2
			elseif act == "dance" then ls, rs, le, re, roll = 1.15, 1.15, 0.6, 0.6, math.sin(k * 3.2) * 0.09
			end
		end
		if model:GetAttribute("Calling") then
			rs, re = 2.3, 0.6 + math.sin(t * 9) * 0.4
			if distance < 60 and t > (p.nextCall or 0) then p.nextCall = t + 11 + math.random() * 6 p.asked = (p.asked or math.random(1, #CALLS)) % #CALLS + 1 bubble(model, CALLS[p.asked]) end
		elseif model:GetAttribute("Talking") then -- big enthusiastic hands
			rs, re = 0.7 + math.sin(t * 4.1) * 0.45, 0.9 + math.sin(t * 6.3) * 0.35
			ls, le = 0.45 + math.sin(t * 3.3 + 2) * 0.35, 0.8 + math.sin(t * 5.2 + 1) * 0.3
			nod = math.sin(t * 5) * 0.09
		elseif model:GetAttribute("Bye") then
			if not p.said and distance < 50 then p.said = true bubble(model, model:GetAttribute("Bye")) end
		elseif act and act ~= "doze" and act ~= "paper" then
			if distance < 7.5 and not p.near and t - lastHello > 4 then
				p.near, p.waveTill, lastHello = true, t + 2, t
				bubble(model, HELLOS[math.random(1, #HELLOS)])
			elseif distance > 14 then p.near = false end
			if t < (p.waveTill or 0) then rs, re = 2.2, 0.6 + math.sin(t * 10) * 0.4 end
		end
		if model:GetAttribute("Stunned") then -- doubled over, coughing
			local cough = math.abs(math.sin(t * 8))
			bend_, ls, rs, le, re, nod = -0.75 - cough * 0.18, 0.9, 1.2, 1.3, 1.9, -0.25 - cough * 0.2
		end
		if not style and (act or model:GetAttribute("Talking") or model:GetAttribute("Stunned")) then
			p.le = towards(p.le or 0, le, 8, dt)
			p.re = towards(p.re or 0, re, 8, dt)
		else p.le, p.re = le, re end
		p.ls = towards(p.ls or 0, ls, 6, dt)
		p.rs = towards(p.rs or 0, rs, 6, dt)

		p.duck = towards(p.duck or 0, model:GetAttribute("Seated") == nil and player and player:GetAttribute("Crouching") and 1 or 0, 8, dt)
		nod += p.duck * 0.45
		p.bend = towards(p.bend or 0, bend_, 7, dt)
		bend(p, "Waist", A(breath * 0.022 - p.lean - p.duck * 0.65 + p.bend, p.twist, math.sin(t * 0.5 + p.phase) * 0.015 + roll))
		bend(p, "Neck", CFrame.new(0, p.up, 0) * A(0, p.yaw - p.twist, 0) * A(p.pitch + nod + p.lean * 0.7 - breath * 0.015, 0, p.tilt + p.twitch))
		bend(p, "LeftShoulder", A(p.ls, ly, -0.025 * breath))
		bend(p, "RightShoulder", A(p.rs, ry, 0.025 * breath))
		if style or p.le > 0.02 or p.re > 0.02 then
			bend(p, "LeftElbow", A(p.le, 0, 0))
			bend(p, "RightElbow", A(p.re, 0, 0))
		end
	end
end)
