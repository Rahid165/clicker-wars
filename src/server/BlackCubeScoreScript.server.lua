--!strict
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local CubeSpawns = Workspace:WaitForChild("CubeSpawns")
local PlayerSpawns = Workspace:WaitForChild("PlayerSpawns")
local CubeClickEvent = ReplicatedStorage:WaitForChild("CubeClickEvent") :: RemoteEvent

local MAX_CLICK_DISTANCE = 35

local playerCubes: { [Player]: Part } = {}
local playerAssignedSpawns: { [Player]: SpawnLocation } = {}

local function getOrCreateLeaderstats(player: Player): Folder
	local existing = player:FindFirstChild("leaderstats")
	if existing and existing:IsA("Folder") then
		return existing
	end

	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	folder.Parent = player
	return folder
end

local function setupLeaderstats(player: Player)
	local leaderstats = getOrCreateLeaderstats(player)
	if not leaderstats:FindFirstChild("Score") then
		local score = Instance.new("IntValue")
		score.Name = "Score"
		score.Value = 0
		score.Parent = leaderstats
	end
end

local function findMatchingPlayerSpawn(cubeSpawnName: string): SpawnLocation?
	for _, child in PlayerSpawns:GetChildren() do
		if child:IsA("SpawnLocation") and child:GetAttribute("CubeSpawnName") == cubeSpawnName then
			return child
		end
	end
	return nil
end

local function moveCharacterToSpawn(character: Model, spawnLocation: SpawnLocation)
	task.defer(function()
		if character.Parent then
			character:PivotTo(spawnLocation.CFrame + Vector3.new(0, 3, 0))
		end
	end)
end

local function createPlayerCube(player: Player, spawnPointPart: BasePart): Part
	local cube = Instance.new("Part")
	cube.Name = player.Name .. "_BlackCube"
	cube.Size = Vector3.new(4, 4, 4)
	cube.Position = spawnPointPart.Position + Vector3.new(0, 2 + spawnPointPart.Size.Y / 2, 0)
	cube.Color = Color3.new(0, 0, 0)
	cube.Material = Enum.Material.SmoothPlastic
	cube.Anchored = true
	cube:SetAttribute("OwnerUserId", player.UserId)

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "OwnerLabel"
	billboard.Size = UDim2.fromOffset(160, 40)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = cube

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.fromScale(1, 1)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = player.DisplayName
	textLabel.TextColor3 = Color3.new(1, 1, 1)
	textLabel.TextStrokeTransparency = 0.2
	textLabel.TextScaled = true
	textLabel.Font = Enum.Font.GothamBold
	textLabel.Parent = billboard

	cube.Parent = Workspace
	return cube
end

local function occupySpawns(player: Player)
	if playerCubes[player] then
		return
	end

	for _, spawnPointPart in CubeSpawns:GetChildren() do
		if spawnPointPart:IsA("BasePart") then
			local occupiedBy = spawnPointPart:GetAttribute("occupiedBy")
			if occupiedBy == nil or occupiedBy == "" then
				spawnPointPart:SetAttribute("occupiedBy", player.Name)
				playerCubes[player] = createPlayerCube(player, spawnPointPart)

				local playerSpawn = findMatchingPlayerSpawn(spawnPointPart.Name)
				if playerSpawn then
					playerAssignedSpawns[player] = playerSpawn
					player.RespawnLocation = playerSpawn
					if player.Character then
						moveCharacterToSpawn(player.Character, playerSpawn)
					end
				end
				return
			end
		end
	end
end

local function onPlayerAdded(player: Player)
	setupLeaderstats(player)
	occupySpawns(player)

	player.CharacterAdded:Connect(function(character: Model)
		local assignedSpawn = playerAssignedSpawns[player]
		if assignedSpawn then
			moveCharacterToSpawn(character, assignedSpawn)
		end
	end)
end

CubeClickEvent.OnServerEvent:Connect(function(clickingPlayer: Player, clickedCube: unknown)
	if typeof(clickedCube) ~= "Instance" or not clickedCube:IsA("BasePart") then
		return
	end

	if clickedCube ~= playerCubes[clickingPlayer] then
		return
	end

	local character = clickingPlayer.Character
	local rootPart = if character then character:FindFirstChild("HumanoidRootPart") else nil
	if not rootPart or not rootPart:IsA("BasePart") then
		return
	end

	if (rootPart.Position - clickedCube.Position).Magnitude > MAX_CLICK_DISTANCE then
		return
	end

	local leaderstats = clickingPlayer:FindFirstChild("leaderstats")
	local score = if leaderstats then leaderstats:FindFirstChild("Score") else nil
	if score and score:IsA("IntValue") then
		score.Value += 1
	end
end)

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end

Players.PlayerRemoving:Connect(function(player: Player)
	local cube = playerCubes[player]
	if cube then
		cube:Destroy()
		playerCubes[player] = nil
	end
	playerAssignedSpawns[player] = nil

	for _, spawnPointPart in CubeSpawns:GetChildren() do
		if spawnPointPart:IsA("BasePart") and spawnPointPart:GetAttribute("occupiedBy") == player.Name then
			spawnPointPart:SetAttribute("occupiedBy", "")
		end
	end
end)
