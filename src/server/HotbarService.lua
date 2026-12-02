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

	local slots = {}
	for i = 1, HotbarService.MAX_SLOTS do
		slots[i] = false
	end

	PlayerHotbars[player] = {
		Slots = slots,
		EquippedSlot = 1,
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