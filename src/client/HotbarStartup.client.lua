local Players = game:GetService("Players")
local player = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local playerGui = player:WaitForChild("PlayerGui")
local screenGui = playerGui:WaitForChild("ScreenGui")

local hotbarFrame = screenGui:WaitForChild("HotbarFrame")

local GetHotbar = ReplicatedStorage.Remotes.GetHotbar
local HotbarUpdated = ReplicatedStorage.Remotes.HotbarUpdated

local slot = ReplicatedStorage:WaitForChild("Prefabs"):WaitForChild("Slot")

local hotbarData = GetHotbar:InvokeServer()
local maxSlots = #hotbarData.Slots

local slotFrames = {}

for i = 1, maxSlots do
	local newSlot = slot:Clone()
	newSlot.Name = "Slot_" .. i
	newSlot.LayoutOrder = i -- Keeps slots ordered 1..5 if SlotHolder has a UIListLayout
	newSlot.Visible = true
	newSlot.Parent = hotbarFrame

	slotFrames[i] = newSlot
end