-- ServerScriptService / HotbarInit (Script)
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local HotbarService = require(script.Parent.HotbarService)
local GetHotbar = ReplicatedStorage.Remotes.GetHotbar

-- Create hotbar when a player joins
Players.PlayerAdded:Connect(function(player)
	HotbarService.CreateHotbar(player)
end)

-- Safety check for Studio testing (in case your player loaded before this script ran)
for _, player in ipairs(Players:GetPlayers()) do
	HotbarService.CreateHotbar(player)
end

-- Clean up when a player leaves
Players.PlayerRemoving:Connect(function(player)
	HotbarService.RemoveHotbar(player)
end)

-- Lets the client request its 5 slots as soon as the UI finishes loading
GetHotbar.OnServerInvoke = function(player)
	-- Ensure hotbar exists even if client asked slightly before PlayerAdded finished
	if not HotbarService.GetHotbar(player) then
		HotbarService.CreateHotbar(player)
	end
	return HotbarService.GetHotbar(player)
end
