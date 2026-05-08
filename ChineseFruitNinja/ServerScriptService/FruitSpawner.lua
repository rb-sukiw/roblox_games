-- FruitSpawner.lua
-- Handles spawning and physics of fruits
-- Place this in ServerScriptService

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local FruitData = require(ReplicatedStorage:WaitForChild("FruitData"))

local FruitSpawner = {}
FruitSpawner.ActiveFruits = {} -- Track all active fruits
FruitSpawner.FruitFolder = nil

-- Configuration
local CONFIG = {
	SPAWN_HEIGHT = 5,          -- Y position where fruits spawn
	DESPAWN_HEIGHT = 50,       -- Y position where fruits are destroyed
	MIN_SPAWN_X = -20,         -- Minimum X spawn position
	MAX_SPAWN_X = 20,          -- Maximum X spawn position
	SPAWN_Z = 0,               -- Z position for spawning
	LAUNCH_FORCE_MIN = 50,     -- Minimum upward force
	LAUNCH_FORCE_MAX = 70,     -- Maximum upward force
	HORIZONTAL_FORCE = 10,     -- Random horizontal force
	ROTATION_SPEED = 2,        -- Rotation speed for fruits
}

-- Initialize spawner
function FruitSpawner:Initialize()
	-- Create folder to hold fruits
	self.FruitFolder = Instance.new("Folder")
	self.FruitFolder.Name = "Fruits"
	self.FruitFolder.Parent = workspace

	-- Start cleanup loop
	self:StartCleanupLoop()

	print("FruitSpawner initialized")
end

-- Create a fruit part
function FruitSpawner:CreateFruitPart(fruitName)
	local properties = FruitData.FruitProperties[fruitName]
	if not properties then
		warn("No properties found for fruit:", fruitName)
		return nil
	end

	-- Create fruit part
	local fruit = Instance.new("Part")
	fruit.Name = fruitName
	fruit.Size = properties.Size
	fruit.Color = properties.Color
	fruit.Shape = Enum.PartType.Ball
	fruit.Material = Enum.Material.SmoothPlastic
	fruit.TopSurface = Enum.SurfaceType.Smooth
	fruit.BottomSurface = Enum.SurfaceType.Smooth
	fruit.Anchored = false
	fruit.CanCollide = false
	fruit.CastShadow = false

	-- Add custom attribute to identify fruit type
	fruit:SetAttribute("FruitType", fruitName)
	fruit:SetAttribute("IsSliced", false)

	-- Add BodyVelocity for physics control
	local bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
	bodyVelocity.Parent = fruit

	-- Add BodyAngularVelocity for rotation
	local bodyAngular = Instance.new("BodyAngularVelocity")
	bodyAngular.MaxTorque = Vector3.new(4000, 4000, 4000)
	bodyAngular.AngularVelocity = Vector3.new(
		math.random(-CONFIG.ROTATION_SPEED, CONFIG.ROTATION_SPEED),
		math.random(-CONFIG.ROTATION_SPEED, CONFIG.ROTATION_SPEED),
		math.random(-CONFIG.ROTATION_SPEED, CONFIG.ROTATION_SPEED)
	)
	bodyAngular.Parent = fruit

	return fruit
end

-- Spawn a wave of fruits
function FruitSpawner:SpawnWave(correctFruit, wrongFruitCount)
	wrongFruitCount = wrongFruitCount or 3

	-- Get wrong fruits
	local wrongFruits = FruitData:GetRandomFruits(wrongFruitCount, correctFruit)

	-- Combine all fruits
	local allFruits = {correctFruit}
	for _, fruit in ipairs(wrongFruits) do
		table.insert(allFruits, fruit)
	end

	-- Shuffle fruits
	for i = #allFruits, 2, -1 do
		local j = math.random(1, i)
		allFruits[i], allFruits[j] = allFruits[j], allFruits[i]
	end

	-- Spawn each fruit
	local spawnedFruits = {}
	for i, fruitName in ipairs(allFruits) do
		local fruit = self:SpawnFruit(fruitName, i - 1, #allFruits)
		if fruit then
			table.insert(spawnedFruits, fruit)
		end
	end

	return spawnedFruits
end

-- Spawn a single fruit
function FruitSpawner:SpawnFruit(fruitName, index, totalCount)
	index = index or 0
	totalCount = totalCount or 1

	local fruit = self:CreateFruitPart(fruitName)
	if not fruit then return nil end

	-- Calculate spawn position (spread across X axis)
	local xSpacing = (CONFIG.MAX_SPAWN_X - CONFIG.MIN_SPAWN_X) / (totalCount + 1)
	local xPos = CONFIG.MIN_SPAWN_X + (xSpacing * (index + 1))

	local spawnPos = Vector3.new(
		xPos + math.random(-2, 2), -- Add some randomness
		CONFIG.SPAWN_HEIGHT,
		CONFIG.SPAWN_Z
	)

	fruit.Position = spawnPos
	fruit.Parent = self.FruitFolder

	-- Apply launch force
	local bodyVelocity = fruit:FindFirstChildOfClass("BodyVelocity")
	if bodyVelocity then
		local launchForce = math.random(CONFIG.LAUNCH_FORCE_MIN, CONFIG.LAUNCH_FORCE_MAX)
		local horizontalForce = math.random(-CONFIG.HORIZONTAL_FORCE, CONFIG.HORIZONTAL_FORCE)

		bodyVelocity.Velocity = Vector3.new(horizontalForce, launchForce, 0)
	end

	-- Track fruit
	table.insert(self.ActiveFruits, fruit)

	print("Spawned fruit:", fruitName, "at", spawnPos)

	return fruit
end

-- Destroy a fruit (when sliced)
function FruitSpawner:DestroyFruit(fruit)
	if not fruit or not fruit.Parent then return end

	-- Mark as sliced to prevent double-destruction
	fruit:SetAttribute("IsSliced", true)

	-- Create slice effect (two halves)
	self:CreateSliceEffect(fruit)

	-- Remove from active fruits
	for i, activeFruit in ipairs(self.ActiveFruits) do
		if activeFruit == fruit then
			table.remove(self.ActiveFruits, i)
			break
		end
	end

	-- Destroy fruit
	fruit:Destroy()
end

-- Create visual effect when fruit is sliced
function FruitSpawner:CreateSliceEffect(fruit)
	local fruitName = fruit:GetAttribute("FruitType")
	local position = fruit.Position
	local color = fruit.Color

	-- Create two halves
	for i = 1, 2 do
		local half = Instance.new("Part")
		half.Name = fruitName .. "_Half"
		half.Size = fruit.Size * Vector3.new(0.5, 1, 1)
		half.Color = color
		half.Material = fruit.Material
		half.Anchored = false
		half.CanCollide = false
		half.CastShadow = false

		local offset = i == 1 and -1 or 1
		half.Position = position + Vector3.new(offset, 0, 0)
		half.Parent = self.FruitFolder

		-- Add velocity to halves
		local bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
		bodyVelocity.Velocity = Vector3.new(offset * 20, 10, 0)
		bodyVelocity.Parent = half

		-- Destroy halves after 2 seconds
		game:GetService("Debris"):AddItem(half, 2)
	end

	-- Create particle effect
	local particle = Instance.new("Part")
	particle.Name = "Particle"
	particle.Size = Vector3.new(0.5, 0.5, 0.5)
	particle.Color = color
	particle.Material = Enum.Material.Neon
	particle.Anchored = true
	particle.CanCollide = false
	particle.Position = position
	particle.Parent = self.FruitFolder
	particle.Transparency = 0.5

	game:GetService("Debris"):AddItem(particle, 0.5)
end

-- Cleanup loop to remove fruits that went too high or too low
function FruitSpawner:StartCleanupLoop()
	RunService.Heartbeat:Connect(function()
		for i = #self.ActiveFruits, 1, -1 do
			local fruit = self.ActiveFruits[i]

			if not fruit or not fruit.Parent then
				table.remove(self.ActiveFruits, i)
			elseif fruit.Position.Y > CONFIG.DESPAWN_HEIGHT or fruit.Position.Y < -10 then
				-- Fruit went off screen, remove it
				table.remove(self.ActiveFruits, i)
				fruit:Destroy()
			end
		end
	end)
end

-- Get all active fruits
function FruitSpawner:GetActiveFruits()
	return self.ActiveFruits
end

-- Clear all fruits
function FruitSpawner:ClearAllFruits()
	for _, fruit in ipairs(self.ActiveFruits) do
		if fruit and fruit.Parent then
			fruit:Destroy()
		end
	end
	self.ActiveFruits = {}
end

return FruitSpawner
