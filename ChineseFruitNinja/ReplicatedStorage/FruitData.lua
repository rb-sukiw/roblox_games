-- FruitData.lua
-- Module containing Chinese word to fruit mappings and game data
-- Place this in ReplicatedStorage

local FruitData = {}

-- Chinese word to fruit name mapping
FruitData.WordToFruit = {
	["苹果"] = "Apple",      -- píngguǒ
	["香蕉"] = "Banana",     -- xiāngjiāo
	["西瓜"] = "Watermelon", -- xīguā
	["橙子"] = "Orange",     -- chéngzi
	["葡萄"] = "Grape",      -- pútáo
	["草莓"] = "Strawberry", -- cǎoméi
	["桃子"] = "Peach",      -- táozi
	["梨子"] = "Pear",       -- lízi
	["樱桃"] = "Cherry",     -- yīngtáo
	["柠檬"] = "Lemon",      -- níngméng
}

-- Fruit properties (colors for basic implementation)
FruitData.FruitProperties = {
	Apple = {
		Color = Color3.fromRGB(220, 20, 60),
		Size = Vector3.new(2, 2, 2)
	},
	Banana = {
		Color = Color3.fromRGB(255, 225, 53),
		Size = Vector3.new(3, 1.5, 1.5)
	},
	Watermelon = {
		Color = Color3.fromRGB(0, 128, 0),
		Size = Vector3.new(3, 3, 3)
	},
	Orange = {
		Color = Color3.fromRGB(255, 140, 0),
		Size = Vector3.new(2, 2, 2)
	},
	Grape = {
		Color = Color3.fromRGB(128, 0, 128),
		Size = Vector3.new(1.5, 1.5, 1.5)
	},
	Strawberry = {
		Color = Color3.fromRGB(255, 0, 76),
		Size = Vector3.new(1.5, 1.8, 1.5)
	},
	Peach = {
		Color = Color3.fromRGB(255, 218, 185),
		Size = Vector3.new(2, 2, 2)
	},
	Pear = {
		Color = Color3.fromRGB(209, 226, 49),
		Size = Vector3.new(2, 2.5, 2)
	},
	Cherry = {
		Color = Color3.fromRGB(222, 49, 99),
		Size = Vector3.new(1.2, 1.2, 1.2)
	},
	Lemon = {
		Color = Color3.fromRGB(255, 247, 0),
		Size = Vector3.new(2, 2.2, 2)
	}
}

-- Get all Chinese words as array
function FruitData:GetAllWords()
	local words = {}
	for word, _ in pairs(self.WordToFruit) do
		table.insert(words, word)
	end
	return words
end

-- Get random Chinese word
function FruitData:GetRandomWord()
	local words = self:GetAllWords()
	return words[math.random(1, #words)]
end

-- Get fruit name from Chinese word
function FruitData:GetFruitFromWord(chineseWord)
	return self.WordToFruit[chineseWord]
end

-- Get random fruits (excluding one specific fruit)
function FruitData:GetRandomFruits(count, excludeFruit)
	local allFruits = {}
	for _, fruitName in pairs(self.WordToFruit) do
		if fruitName ~= excludeFruit then
			table.insert(allFruits, fruitName)
		end
	end

	-- Shuffle and return
	local selected = {}
	for i = 1, math.min(count, #allFruits) do
		local randomIndex = math.random(1, #allFruits)
		table.insert(selected, allFruits[randomIndex])
		table.remove(allFruits, randomIndex)
	end

	return selected
end

return FruitData
