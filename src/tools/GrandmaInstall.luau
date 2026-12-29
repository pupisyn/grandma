-- SWITCHES THE GAME between version 3 (old) and version 4 (new). Edit only.
--   require(game.ServerStorage.GrandmaV4.Tools.GrandmaInstall:Clone()).install()      use version 4
--   .sync()        copy every changed version 4 script into the live game (do this after editing, before you press Play)
--   .uninstall()   go back to version 3
local SS, RS, SSS = game:GetService("ServerStorage"), game:GetService("ReplicatedStorage"), game:GetService("ServerScriptService")
local SPS = game:GetService("StarterPlayer").StarterPlayerScripts
local V4 = SS.GrandmaV4
local HOMES = { Shared = RS, Server = SSS, Client = SPS }
local I = {}
function I.sync()
	local n = 0
	for folder, home in HOMES do
		for _, s in V4[folder]:GetChildren() do
			local live = home:FindFirstChild(s.Name)
			if live and live.ClassName ~= s.ClassName then live:Destroy() live = nil end
			if not s:IsA("LuaSourceContainer") then -- a folder of models: always take the newest
				if live then live:Destroy() end
				live = s:Clone()
				live.Parent = home
			elseif not live then live = s:Clone() live.Parent = home n += 1
			elseif live.Source ~= s.Source then live.Source = s.Source n += 1 end
		end
	end
	return n .. " scripts updated"
end
function I.install()
	if SS:FindFirstChild("GrandmaV3Off") then return "already installed. " .. I.sync() end
	local off = Instance.new("Folder")
	off.Name = "GrandmaV3Off"
	for folder, home in HOMES do
		local f = Instance.new("Folder")
		f.Name = folder
		for _, s in home:GetChildren() do if s:IsA("LuaSourceContainer") and s.Name:find("^Grandma") then s.Parent = f end end
		f.Parent = off
	end
	workspace.GrandmaGame.Parent = off
	off.Parent = SS
	workspace.GrandmaV4Map.Name = "GrandmaGame"
	return "installed. " .. I.sync()
end
function I.uninstall()
	local off = SS:FindFirstChild("GrandmaV3Off")
	if not off then return "version 3 is already on" end
	workspace.GrandmaGame.Name = "GrandmaV4Map"
	for folder, home in HOMES do
		for _, s in home:GetChildren() do if s.Name:find("^Grandma") and s.Name ~= "GrandmaSets" then s:Destroy() end end
		for _, s in off[folder]:GetChildren() do s.Parent = home end
	end
	off.GrandmaGame.Parent = workspace
	off:Destroy()
	return "back to version 3"
end
return I
