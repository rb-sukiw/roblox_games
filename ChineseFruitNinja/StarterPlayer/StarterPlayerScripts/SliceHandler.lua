-- SliceHandler.lua
-- Client-side script to handle mouse/touch input for slicing
-- Place this in StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera

-- Wait for RemoteEvents
local sliceEvent = ReplicatedStorage:WaitForChild("SliceFruit")

-- Slice configuration
local CONFIG = {
	SLICE_DISTANCE = 8,        -- Maximum distance from camera to detect fruits
	TRAIL_LENGTH = 20,         -- Number of trail parts
	CHECK_INTERVAL = 0.05,     -- How often to check for hits (in seconds)
}

-- State
local isSlicing = false
local lastMousePosition = nil
local trailParts = {}
local lastCheckTime = 0

-- Create trail effect
local function createTrailPart(position)
	local trail = Instance.new("Part")
	trail.Name = "SliceTrail"
	trail.Size = Vector3.new(0.2, 0.2, 3)
	trail.Color = Color3.fromRGB(255, 255, 255)
	trail.Material = Enum.Material.Neon
	trail.Anchored = true
	trail.CanCollide = false
	trail.Transparency = 0.3
	trail.CastShadow = false
	trail.Position = position
	trail.Parent = workspace

	-- Add to trail parts
	table.insert(trailParts, trail)

	-- Remove old trail parts
	if #trailParts > CONFIG.TRAIL_LENGTH then
		local oldTrail = table.remove(trailParts, 1)
		oldTrail:Destroy()
	end

	-- Fade out trail
	task.spawn(function()
		for i = 1, 10 do
			trail.Transparency = trail.Transparency + 0.07
			task.wait(0.02)
		end
		trail:Destroy()
	end)

	return trail
end

-- Clear all trail parts
local function clearTrail()
	for _, trail in ipairs(trailParts) do
		if trail and trail.Parent then
			trail:Destroy()
		end
	end
	trailParts = {}
end

-- Check for fruit hits using raycast
local function checkForFruitHits(startPos, endPos)
	-- Create raycast params
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Include

	-- Get fruits folder
	local fruitsFolder = workspace:FindFirstChild("Fruits")
	if not fruitsFolder then return end

	-- Only include fruits in raycast
	local fruits = fruitsFolder:GetChildren()
	if #fruits == 0 then return end

	raycastParams.FilterDescendantsInstances = fruits

	-- Perform raycast
	local direction = (endPos - startPos)
	local distance = direction.Magnitude
	if distance < 0.1 then return end

	local rayResult = workspace:Raycast(startPos, direction, raycastParams)

	if rayResult and rayResult.Instance then
		local fruit = rayResult.Instance

		-- Check if it's actually a fruit
		if fruit:GetAttribute("FruitType") and not fruit:GetAttribute("IsSliced") then
			print("Hit fruit:", fruit:GetAttribute("FruitType"))

			-- Send to server
			sliceEvent:FireServer(fruit)

			-- Create visual effect at hit point
			createTrailPart(rayResult.Position)

			return fruit
		end
	end
end

-- Alternative: Check for fruits in region (more forgiving)
local function checkForFruitsInPath(startPos, endPos)
	local fruitsFolder = workspace:FindFirstChild("Fruits")
	if not fruitsFolder then return end

	local midPoint = (startPos + endPos) / 2
	local distance = (endPos - startPos).Magnitude

	-- Check all fruits
	for _, fruit in ipairs(fruitsFolder:GetChildren()) do
		if fruit:IsA("BasePart") and fruit:GetAttribute("FruitType") then
			-- Skip if already sliced
			if fruit:GetAttribute("IsSliced") then continue end

			-- Check if fruit is close to the slice path
			local fruitPos = fruit.Position
			local distanceToPath = (fruitPos - midPoint).Magnitude

			-- If fruit is within slice range
			if distanceToPath < (fruit.Size.Magnitude / 2 + 2) then
				-- Additional check: is fruit between start and end?
				local toFruit = fruitPos - startPos
				local pathDir = (endPos - startPos).Unit
				local projection = toFruit:Dot(pathDir)

				if projection > 0 and projection < distance then
					print("Hit fruit (region):", fruit:GetAttribute("FruitType"))

					-- Send to server
					sliceEvent:FireServer(fruit)

					return fruit
				end
			end
		end
	end
end

-- Handle mouse/touch movement
local function onInputMoved(input)
	if not isSlicing then return end

	-- Get mouse position in 3D space
	local mouseRay = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
	local mousePosition = mouseRay.Origin + mouseRay.Direction * CONFIG.SLICE_DISTANCE

	-- Create trail
	createTrailPart(mousePosition)

	-- Check for fruit hits (throttled)
	local currentTime = tick()
	if lastMousePosition and (currentTime - lastCheckTime) >= CONFIG.CHECK_INTERVAL then
		-- Use both methods for better detection
		checkForFruitHits(lastMousePosition, mousePosition)
		checkForFruitsInPath(lastMousePosition, mousePosition)

		lastCheckTime = currentTime
	end

	lastMousePosition = mousePosition
end

-- Handle input began (mouse down / touch start)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.UserInputType == Enum.UserInputType.MouseButton1 or
	   input.UserInputType == Enum.UserInputType.Touch then
		isSlicing = true

		-- Initialize position
		local mouseRay = camera:ScreenPointToRay(input.Position.X, input.Position.Y)
		lastMousePosition = mouseRay.Origin + mouseRay.Direction * CONFIG.SLICE_DISTANCE
		lastCheckTime = tick()

		print("Started slicing")
	end
end)

-- Handle input ended (mouse up / touch end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or
	   input.UserInputType == Enum.UserInputType.Touch then
		isSlicing = false
		lastMousePosition = nil

		-- Clear trail after a delay
		task.wait(0.2)
		clearTrail()

		print("Stopped slicing")
	end
end)

-- Handle input changed (mouse movement / touch drag)
UserInputService.InputChanged:Connect(function(input, gameProcessed)
	if gameProcessed then return end

	if input.UserInputType == Enum.UserInputType.MouseMovement or
	   input.UserInputType == Enum.UserInputType.Touch then
		onInputMoved(input)
	end
end)

print("SliceHandler loaded - Ready to slice!")
