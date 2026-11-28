--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local localPlayer = Players.LocalPlayer
local cubeClickEvent = ReplicatedStorage:WaitForChild("CubeClickEvent") :: RemoteEvent

local MAX_CLICK_DISTANCE = 32

UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
	if gameProcessed or input.UserInputType ~= Enum.UserInputType.MouseButton1 then
		return
	end

	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	local mouseLocation = UserInputService:GetMouseLocation()
	local unitRay = camera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)

	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	local character = localPlayer.Character
	raycastParams.FilterDescendantsInstances = if character then { character } else {}

	local result = Workspace:Raycast(unitRay.Origin, unitRay.Direction * MAX_CLICK_DISTANCE, raycastParams)
	if result and result.Instance:GetAttribute("OwnerUserId") ~= nil then
		cubeClickEvent:FireServer(result.Instance)
	end
end)
