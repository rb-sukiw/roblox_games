-- GameManager.lua
-- Main game logic controller
-- Place this in ServerScriptService

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local FruitData = require(ReplicatedStorage:WaitForChild("FruitData"))

local GameManager = {}
GameManager.Players = {} -- Store player game states

-- Game configuration
local CONFIG = {
	MAX_LIVES = 3,
	CORRECT_POINTS = 10,
	WRONG_PENALTY = -5,
	ROUND_DURATION = 3, -- seconds between fruit spawns
}

-- Initialize player game state
function GameManager:InitializePlayer(player)
	self.Players[player.UserId] = {
		Score = 0,
		Lives = CONFIG.MAX_LIVES,
		CurrentWord = "",
		CurrentCorrectFruit = "",
		IsPlaying = false,
		Combo = 0
	}

	print("Initialized player:", player.Name)
end

-- Start game for player
function GameManager:StartGame(player)
	local playerData = self.Players[player.UserId]
	if not playerData then
		self:InitializePlayer(player)
		playerData = self.Players[player.UserId]
	end

	-- Reset game state
	playerData.Score = 0
	playerData.Lives = CONFIG.MAX_LIVES
	playerData.IsPlaying = true
	playerData.Combo = 0

	-- Start first round
	self:StartNewRound(player)

	print("Game started for:", player.Name)
end

-- Start a new round (new Chinese word)
function GameManager:StartNewRound(player)
	local playerData = self.Players[player.UserId]
	if not playerData or not playerData.IsPlaying then return end

	-- Select random Chinese word
	local chineseWord = FruitData:GetRandomWord()
	local correctFruit = FruitData:GetFruitFromWord(chineseWord)

	playerData.CurrentWord = chineseWord
	playerData.CurrentCorrectFruit = correctFruit

	-- Send to client to update UI
	local updateEvent = ReplicatedStorage:FindFirstChild("UpdateWord")
	if updateEvent then
		updateEvent:FireClient(player, chineseWord)
	end

	print(string.format("New round - Word: %s, Correct fruit: %s", chineseWord, correctFruit))

	return chineseWord, correctFruit
end

-- Handle fruit slice
function GameManager:OnFruitSliced(player, fruitName)
	local playerData = self.Players[player.UserId]
	if not playerData or not playerData.IsPlaying then return end

	local isCorrect = (fruitName == playerData.CurrentCorrectFruit)

	if isCorrect then
		-- Correct answer
		playerData.Combo = playerData.Combo + 1
		local points = CONFIG.CORRECT_POINTS * playerData.Combo
		playerData.Score = playerData.Score + points

		print(string.format("%s sliced correct fruit! +%d points (Combo: %d)",
			player.Name, points, playerData.Combo))

		-- Send feedback to client
		local feedbackEvent = ReplicatedStorage:FindFirstChild("SliceFeedback")
		if feedbackEvent then
			feedbackEvent:FireClient(player, true, points, playerData.Score, playerData.Lives)
		end

		-- Start new round after correct answer
		wait(0.5)
		self:StartNewRound(player)
	else
		-- Wrong answer
		playerData.Combo = 0
		playerData.Lives = playerData.Lives - 1
		playerData.Score = playerData.Score + CONFIG.WRONG_PENALTY

		print(string.format("%s sliced wrong fruit! Lives: %d", player.Name, playerData.Lives))

		-- Send feedback to client
		local feedbackEvent = ReplicatedStorage:FindFirstChild("SliceFeedback")
		if feedbackEvent then
			feedbackEvent:FireClient(player, false, CONFIG.WRONG_PENALTY, playerData.Score, playerData.Lives)
		end

		-- Check game over
		if playerData.Lives <= 0 then
			self:EndGame(player)
		end
	end
end

-- Handle missed fruit (correct fruit fell off screen)
function GameManager:OnFruitMissed(player, fruitName)
	local playerData = self.Players[player.UserId]
	if not playerData or not playerData.IsPlaying then return end

	-- Only penalize if missed the correct fruit
	if fruitName == playerData.CurrentCorrectFruit then
		playerData.Lives = playerData.Lives - 1
		playerData.Combo = 0

		print(string.format("%s missed correct fruit! Lives: %d", player.Name, playerData.Lives))

		-- Send feedback to client
		local feedbackEvent = ReplicatedStorage:FindFirstChild("SliceFeedback")
		if feedbackEvent then
			feedbackEvent:FireClient(player, false, 0, playerData.Score, playerData.Lives)
		end

		-- Check game over
		if playerData.Lives <= 0 then
			self:EndGame(player)
		else
			-- Start new round
			wait(0.5)
			self:StartNewRound(player)
		end
	end
end

-- End game
function GameManager:EndGame(player)
	local playerData = self.Players[player.UserId]
	if not playerData then return end

	playerData.IsPlaying = false

	print(string.format("Game Over for %s! Final Score: %d", player.Name, playerData.Score))

	-- Send game over to client
	local gameOverEvent = ReplicatedStorage:FindFirstChild("GameOver")
	if gameOverEvent then
		gameOverEvent:FireClient(player, playerData.Score)
	end
end

-- Get player data
function GameManager:GetPlayerData(player)
	return self.Players[player.UserId]
end

return GameManager
