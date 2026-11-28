--!strict
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

RunService:BindToRenderStep("HideFirstPersonCursor", Enum.RenderPriority.Camera.Value + 1, function()
	local camera = Workspace.CurrentCamera
	if not camera then
		return
	end

	local distance = (camera.CFrame.Position - camera.Focus.Position).Magnitude
	UserInputService.MouseIconEnabled = distance > 1.5
end)
