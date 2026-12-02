--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HotbarUpdated = ReplicatedStorage.Remotes.HotbarUpdated

local HotbarService = {}
HotbarService.MAX_SLOTS = 5

-- Stores every player's hotbars
local PlayerHotbars = {}

-- Called when a player joins the game
function HotbarService.CreateHotbar(player)
	if PlayerHotbars[player] then return end

	PlayerHotbars[player] = {
		Slots = { false, false, false, false, false },
		EquippedSlot = false, -- false means empty-handed; 1-5 means that slot is held
	}

	HotbarService.SyncToClient(player)
end

-- Called when a player leaves so you don't leak memory
function HotbarService.RemoveHotbar(player)
	PlayerHotbars[player] = nil
end

-- Returns a player's hotbar table (used by GetHotbar and future server scripts)
function HotbarService.GetHotbar(player)
	return PlayerHotbars[player]
end

-- Sends the current 5-slot state to the player's UI
function HotbarService.SyncToClient(player)
	local data = PlayerHotbars[player]
	if data then
		HotbarUpdated:FireClient(player, data)
	end
end

return HotbarService