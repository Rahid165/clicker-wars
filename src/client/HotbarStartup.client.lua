local Players = game:GetService("Players")
local player = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local playerGui = player:WaitForChild("PlayerGui")
local screenGui = playerGui:WaitForChild("ScreenGui")

local hotbarFrame = screenGui:WaitForChild("HotbarFrame")
local slotsHolder = hotbarFrame:WaitForChild("SlotHolder")

local GetHotbar = ReplicatedStorage.Remotes.GetHotbar
local HotbarUpdated = ReplicatedStorage.Remotes.HotbarUpdated

local slot = ReplicatedStorage.Prefabs.Slot

