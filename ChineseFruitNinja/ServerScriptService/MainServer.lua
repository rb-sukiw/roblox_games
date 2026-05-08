-- MainServer.lua
-- Main server orchestrator script
-- Place this in ServerScriptService

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

-- Create RemoteEvents if they don't exist
local function createRemoteEvent(name)
	local event = ReplicatedStorage:FindFirstChild(name)
	if not event then
		event = Instance.new("RemoteEvent")
		event.Name = name
		event.Parent = ReplicatedStorage
	end
	return event
end

-- Create all necessary RemoteEvents
local sliceEvent = createRemoteEvent("SliceFruit")
local startGameEvent = createRemoteEvent("StartGame")
local updateWordEvent = createRemoteEvent("UpdateWord")
local sliceFeedbackEvent = createRemoteEvent("SliceFeedback")
local gameOverEvent = createRemoteEvent("GameOver")
local spawnWaveEvent = createRemoteEvent("RequestSpawnWave")

-- Wait for modules to load
local GameManager = require(script.Parent:WaitForChild("GameManager"))
local FruitSpawner = require(script.Parent:WaitForChild("FruitSpawner"))

-- Initialize spawner
FruitSpawner:Initialize()

print("Server initialized - Chinese Fruit Ninja")

-- Handle player joining
Players.PlayerAdded:Connect(function(player)
	print("Player joined:", player.Name)
	GameManager:InitializePlayer(player)

	-- Wait for player to load
	wait(2)

	-- Auto-start game (or you can add a start button on client)
	GameManager:StartGame(player)

	-- Spawn first wave
	local playerData = GameManager:GetPlayerData(player)
	if playerData then
		FruitSpawner:SpawnWave(playerData.CurrentCorrectFruit, 3)
	end
end)

-- Handle player leaving
Players.PlayerRemoving:Connect(function(player)
	print("Player left:", player.Name)
	GameManager.Players[player.UserId] = nil
end)

-- Handle fruit slice from client
sliceEvent.OnServerEvent:Connect(function(player, fruit)
	if not fruit or not fruit:IsA("BasePart") then return end

	local fruitType = fruit:GetAttribute("FruitType")
	local isSliced = fruit:GetAttribute("IsSliced")

	-- Prevent double-slicing
	if isSliced then return end

	print(string.format("%s sliced: %s", player.Name, fruitType))

	-- Notify game manager
	GameManager:OnFruitSliced(player, fruitType)

	-- Destroy the fruit
	FruitSpawner:DestroyFruit(fruit)
end)

-- Handle start game request
startGameEvent.OnServerEvent:Connect(function(player)
	print("Start game requested by:", player.Name)
	GameManager:StartGame(player)

	-- Spawn first wave
	local playerData = GameManager:GetPlayerData(player)
	if playerData then
		FruitSpawner:SpawnWave(playerData.CurrentCorrectFruit, 3)
	end
end)

-- Handle spawn wave request (when player gets correct answer)
spawnWaveEvent.OnServerEvent:Connect(function(player)
	local playerData = GameManager:GetPlayerData(player)
	if playerData and playerData.IsPlaying then
		FruitSpawner:SpawnWave(playerData.CurrentCorrectFruit, 3)
	end
end)

-- Spawn fruits periodically
task.spawn(function()
	while true do
		wait(3) -- Spawn wave every 3 seconds

		for _, player in ipairs(Players:GetPlayers()) do
			local playerData = GameManager:GetPlayerData(player)
			if playerData and playerData.IsPlaying then
				-- Check if there are few active fruits, spawn more
				if #FruitSpawner:GetActiveFruits() < 3 then
					FruitSpawner:SpawnWave(playerData.CurrentCorrectFruit, 3)
				end
			end
		end
	end
end)

print("Main server script loaded successfully")
