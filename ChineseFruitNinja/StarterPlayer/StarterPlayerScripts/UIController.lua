-- UIController.lua
-- Client-side UI controller for displaying game information
-- Place this in StarterPlayer > StarterPlayerScripts

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Wait for RemoteEvents
local updateWordEvent = ReplicatedStorage:WaitForChild("UpdateWord")
local sliceFeedbackEvent = ReplicatedStorage:WaitForChild("SliceFeedback")
local gameOverEvent = ReplicatedStorage:WaitForChild("GameOver")

-- UI Elements
local screenGui
local wordLabel
local scoreLabel
local livesLabel
local comboLabel
local feedbackLabel
local gameOverFrame

-- Create UI
local function createUI()
	-- Main ScreenGui
	screenGui = Instance.new("ScreenGui")
	screenGui.Name = "GameUI"
	screenGui.ResetOnSpawn = false
	screenGui.Parent = playerGui

	-- Chinese Word Label (Top Center)
	wordLabel = Instance.new("TextLabel")
	wordLabel.Name = "WordLabel"
	wordLabel.Size = UDim2.new(0, 400, 0, 100)
	wordLabel.Position = UDim2.new(0.5, -200, 0.05, 0)
	wordLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	wordLabel.BackgroundTransparency = 0.3
	wordLabel.BorderSizePixel = 0
	wordLabel.Text = "准备好了吗？" -- Ready?
	wordLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	wordLabel.TextSize = 60
	wordLabel.Font = Enum.Font.SourceSansBold
	wordLabel.TextStrokeTransparency = 0.5
	wordLabel.Parent = screenGui

	-- Add rounded corners
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = wordLabel

	-- Score Label (Top Left)
	scoreLabel = Instance.new("TextLabel")
	scoreLabel.Name = "ScoreLabel"
	scoreLabel.Size = UDim2.new(0, 200, 0, 50)
	scoreLabel.Position = UDim2.new(0.02, 0, 0.05, 0)
	scoreLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	scoreLabel.BackgroundTransparency = 0.5
	scoreLabel.BorderSizePixel = 0
	scoreLabel.Text = "分数: 0" -- Score: 0
	scoreLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	scoreLabel.TextSize = 30
	scoreLabel.Font = Enum.Font.SourceSansBold
	scoreLabel.TextXAlignment = Enum.TextXAlignment.Left
	scoreLabel.TextStrokeTransparency = 0.5
	scoreLabel.Parent = screenGui

	local scoreCorner = Instance.new("UICorner")
	scoreCorner.CornerRadius = UDim.new(0, 8)
	scoreCorner.Parent = scoreLabel

	local scorePadding = Instance.new("UIPadding")
	scorePadding.PaddingLeft = UDim.new(0, 10)
	scorePadding.Parent = scoreLabel

	-- Lives Label (Top Right)
	livesLabel = Instance.new("TextLabel")
	livesLabel.Name = "LivesLabel"
	livesLabel.Size = UDim2.new(0, 150, 0, 50)
	livesLabel.Position = UDim2.new(0.98, -150, 0.05, 0)
	livesLabel.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	livesLabel.BackgroundTransparency = 0.5
	livesLabel.BorderSizePixel = 0
	livesLabel.Text = "❤️ 3"
	livesLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	livesLabel.TextSize = 30
	livesLabel.Font = Enum.Font.SourceSansBold
	livesLabel.TextStrokeTransparency = 0.5
	livesLabel.Parent = screenGui

	local livesCorner = Instance.new("UICorner")
	livesCorner.CornerRadius = UDim.new(0, 8)
	livesCorner.Parent = livesLabel

	-- Combo Label (Below word)
	comboLabel = Instance.new("TextLabel")
	comboLabel.Name = "ComboLabel"
	comboLabel.Size = UDim2.new(0, 200, 0, 40)
	comboLabel.Position = UDim2.new(0.5, -100, 0.18, 0)
	comboLabel.BackgroundTransparency = 1
	comboLabel.Text = ""
	comboLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
	comboLabel.TextSize = 35
	comboLabel.Font = Enum.Font.SourceSansBold
	comboLabel.TextStrokeTransparency = 0.3
	comboLabel.Visible = false
	comboLabel.Parent = screenGui

	-- Feedback Label (Center)
	feedbackLabel = Instance.new("TextLabel")
	feedbackLabel.Name = "FeedbackLabel"
	feedbackLabel.Size = UDim2.new(0, 300, 0, 80)
	feedbackLabel.Position = UDim2.new(0.5, -150, 0.4, 0)
	feedbackLabel.BackgroundTransparency = 1
	feedbackLabel.Text = ""
	feedbackLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	feedbackLabel.TextSize = 50
	feedbackLabel.Font = Enum.Font.SourceSansBold
	feedbackLabel.TextStrokeTransparency = 0.3
	feedbackLabel.Visible = false
	feedbackLabel.Parent = screenGui

	-- Game Over Frame
	gameOverFrame = Instance.new("Frame")
	gameOverFrame.Name = "GameOverFrame"
	gameOverFrame.Size = UDim2.new(0, 400, 0, 300)
	gameOverFrame.Position = UDim2.new(0.5, -200, 0.5, -150)
	gameOverFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	gameOverFrame.BackgroundTransparency = 0.2
	gameOverFrame.BorderSizePixel = 0
	gameOverFrame.Visible = false
	gameOverFrame.Parent = screenGui

	local gameOverCorner = Instance.new("UICorner")
	gameOverCorner.CornerRadius = UDim.new(0, 16)
	gameOverCorner.Parent = gameOverFrame

	-- Game Over Title
	local gameOverTitle = Instance.new("TextLabel")
	gameOverTitle.Size = UDim2.new(1, 0, 0, 80)
	gameOverTitle.Position = UDim2.new(0, 0, 0.1, 0)
	gameOverTitle.BackgroundTransparency = 1
	gameOverTitle.Text = "游戏结束" -- Game Over
	gameOverTitle.TextColor3 = Color3.fromRGB(255, 50, 50)
	gameOverTitle.TextSize = 50
	gameOverTitle.Font = Enum.Font.SourceSansBold
	gameOverTitle.Parent = gameOverFrame

	-- Final Score Label
	local finalScoreLabel = Instance.new("TextLabel")
	finalScoreLabel.Name = "FinalScoreLabel"
	finalScoreLabel.Size = UDim2.new(1, 0, 0, 60)
	finalScoreLabel.Position = UDim2.new(0, 0, 0.45, 0)
	finalScoreLabel.BackgroundTransparency = 1
	finalScoreLabel.Text = "最终分数: 0" -- Final Score: 0
	finalScoreLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	finalScoreLabel.TextSize = 35
	finalScoreLabel.Font = Enum.Font.SourceSans
	finalScoreLabel.Parent = gameOverFrame

	-- Restart Button
	local restartButton = Instance.new("TextButton")
	restartButton.Name = "RestartButton"
	restartButton.Size = UDim2.new(0, 200, 0, 50)
	restartButton.Position = UDim2.new(0.5, -100, 0.75, 0)
	restartButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
	restartButton.BorderSizePixel = 0
	restartButton.Text = "再玩一次" -- Play Again
	restartButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	restartButton.TextSize = 28
	restartButton.Font = Enum.Font.SourceSansBold
	restartButton.Parent = gameOverFrame

	local restartCorner = Instance.new("UICorner")
	restartCorner.CornerRadius = UDim.new(0, 8)
	restartCorner.Parent = restartButton

	-- Restart button click
	restartButton.MouseButton1Click:Connect(function()
		gameOverFrame.Visible = false
		local startGameEvent = ReplicatedStorage:FindFirstChild("StartGame")
		if startGameEvent then
			startGameEvent:FireServer()
		end
	end)

	print("UI Created")
end

-- Update Chinese word display
local function updateWord(chineseWord)
	if wordLabel then
		wordLabel.Text = chineseWord

		-- Animate
		wordLabel.TextTransparency = 1
		local tween = TweenService:Create(wordLabel, TweenInfo.new(0.3), {TextTransparency = 0})
		tween:Play()
	end
end

-- Update score display
local function updateScore(score)
	if scoreLabel then
		scoreLabel.Text = "分数: " .. tostring(score)
	end
end

-- Update lives display
local function updateLives(lives)
	if livesLabel then
		local hearts = string.rep("❤️ ", lives)
		livesLabel.Text = hearts

		-- Flash animation on damage
		local tween = TweenService:Create(livesLabel, TweenInfo.new(0.2), {BackgroundTransparency = 0.2})
		tween:Play()
		tween.Completed:Connect(function()
			local tween2 = TweenService:Create(livesLabel, TweenInfo.new(0.2), {BackgroundTransparency = 0.5})
			tween2:Play()
		end)
	end
end

-- Show feedback (correct/wrong)
local function showFeedback(isCorrect, points)
	if not feedbackLabel then return end

	if isCorrect then
		feedbackLabel.Text = "正确! +" .. tostring(points)
		feedbackLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
	else
		feedbackLabel.Text = "错误!"
		feedbackLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
	end

	feedbackLabel.Visible = true
	feedbackLabel.TextTransparency = 0
	feedbackLabel.Size = UDim2.new(0, 300, 0, 80)

	-- Animate
	local tween = TweenService:Create(feedbackLabel, TweenInfo.new(0.5), {
		TextTransparency = 1,
		Size = UDim2.new(0, 400, 0, 100)
	})
	tween:Play()

	task.delay(0.5, function()
		feedbackLabel.Visible = false
	end)
end

-- Show combo
local function showCombo(combo)
	if not comboLabel or combo <= 1 then
		if comboLabel then comboLabel.Visible = false end
		return
	end

	comboLabel.Text = string.format("连击 x%d!", combo)
	comboLabel.Visible = true
	comboLabel.TextTransparency = 0

	-- Pulse animation
	local tween = TweenService:Create(comboLabel, TweenInfo.new(0.3, Enum.EasingStyle.Bounce), {
		TextSize = 40
	})
	tween:Play()

	task.wait(0.3)

	local tween2 = TweenService:Create(comboLabel, TweenInfo.new(0.2), {
		TextSize = 35
	})
	tween2:Play()
end

-- Show game over screen
local function showGameOver(finalScore)
	if not gameOverFrame then return end

	local finalScoreLabel = gameOverFrame:FindFirstChild("FinalScoreLabel")
	if finalScoreLabel then
		finalScoreLabel.Text = "最终分数: " .. tostring(finalScore)
	end

	gameOverFrame.Visible = true

	-- Animate
	gameOverFrame.Size = UDim2.new(0, 0, 0, 0)
	local tween = TweenService:Create(gameOverFrame, TweenInfo.new(0.5, Enum.EasingStyle.Bounce), {
		Size = UDim2.new(0, 400, 0, 300)
	})
	tween:Play()
end

-- Initialize
createUI()

-- Listen for events from server
updateWordEvent.OnClientEvent:Connect(function(chineseWord)
	print("Received word update:", chineseWord)
	updateWord(chineseWord)
end)

sliceFeedbackEvent.OnClientEvent:Connect(function(isCorrect, points, newScore, lives)
	print(string.format("Feedback - Correct: %s, Points: %d, Score: %d, Lives: %d",
		tostring(isCorrect), points, newScore, lives))

	showFeedback(isCorrect, points)
	updateScore(newScore)
	updateLives(lives)

	-- Show combo if correct
	if isCorrect and points > 10 then
		local combo = points / 10
		showCombo(combo)
	end
end)

gameOverEvent.OnClientEvent:Connect(function(finalScore)
	print("Game Over! Final Score:", finalScore)
	showGameOver(finalScore)
end)

print("UIController loaded - UI ready!")
