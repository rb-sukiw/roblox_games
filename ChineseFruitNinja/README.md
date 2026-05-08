# Chinese Fruit Ninja - Roblox Game

A fun educational game that combines the excitement of Fruit Ninja with Chinese language learning! Players must slice the correct fruit/veggie that matches the Chinese word displayed at the top of the screen.

## Game Concept

- A Chinese word is displayed at the top of the screen (e.g., "苹果" - apple)
- Multiple fruits fly upward across the screen
- Players must slice the **correct** fruit that matches the Chinese word
- Slicing the correct fruit earns points and combos
- Slicing wrong fruits or missing correct ones costs lives
- Game ends when you run out of lives (3 lives total)

## Features

- **10 Chinese Words**: Apple, Banana, Watermelon, Orange, Grape, Strawberry, Peach, Pear, Cherry, Lemon
- **Combo System**: Consecutive correct answers multiply your score
- **Lives System**: 3 lives, lose one for mistakes or missing correct fruits
- **Visual Effects**: Slicing trails, fruit explosions, particle effects
- **Smooth Physics**: Realistic fruit arcs and trajectories
- **Mobile & Desktop**: Works with both mouse and touch controls

## Installation Instructions

### Step 1: Create a New Roblox Game

1. Open Roblox Studio
2. Create a new Baseplate or empty game
3. Save your game

### Step 2: Set Up the Folder Structure

In Roblox Studio Explorer, you need to set up the following structure:

```
ReplicatedStorage
├── FruitData (ModuleScript)

ServerScriptService
├── GameManager (ModuleScript)
├── FruitSpawner (ModuleScript)
└── MainServer (Script)

StarterPlayer
└── StarterPlayerScripts
    ├── SliceHandler (LocalScript)
    └── UIController (LocalScript)
```

### Step 3: Copy the Scripts

1. **ReplicatedStorage/FruitData**
   - Create a `ModuleScript` in `ReplicatedStorage`
   - Name it `FruitData`
   - Copy contents from `ReplicatedStorage/FruitData.lua`

2. **ServerScriptService/GameManager**
   - Create a `ModuleScript` in `ServerScriptService`
   - Name it `GameManager`
   - Copy contents from `ServerScriptService/GameManager.lua`

3. **ServerScriptService/FruitSpawner**
   - Create a `ModuleScript` in `ServerScriptService`
   - Name it `FruitSpawner`
   - Copy contents from `ServerScriptService/FruitSpawner.lua`

4. **ServerScriptService/MainServer**
   - Create a `Script` in `ServerScriptService`
   - Name it `MainServer`
   - Copy contents from `ServerScriptService/MainServer.lua`

5. **StarterPlayer/StarterPlayerScripts/SliceHandler**
   - Navigate to `StarterPlayer > StarterPlayerScripts` (if StarterPlayer doesn't exist, create it)
   - Create a `LocalScript`
   - Name it `SliceHandler`
   - Copy contents from `StarterPlayer/StarterPlayerScripts/SliceHandler.lua`

6. **StarterPlayer/StarterPlayerScripts/UIController**
   - In the same location, create another `LocalScript`
   - Name it `UIController`
   - Copy contents from `StarterPlayer/StarterPlayerScripts/UIController.lua`

### Step 4: Set Up the Camera

For the best experience, set up a fixed camera:

1. In Roblox Studio, go to the `Workspace`
2. Insert a `Camera` object
3. Set the camera position and orientation:
   - Position: `(0, 25, 30)` (adjust as needed)
   - Look at: `(0, 10, 0)`
4. In `StarterPlayer`, set:
   - `CameraMode` to `Classic` or `LockFirstPerson` (your choice)
   - Adjust `CameraMaxZoomDistance` and `CameraMinZoomDistance` for desired view

### Step 5: Test the Game

1. Click the "Play" button in Roblox Studio
2. The game should automatically start
3. Move your mouse and click-drag to slice fruits
4. Try to slice the fruit that matches the Chinese word at the top!

## How to Play

### Controls

- **Mouse**: Click and drag to slice
- **Touch**: Tap and drag on mobile devices

### Scoring

- **Correct Fruit**: +10 points (base)
- **Combo Multiplier**: Each consecutive correct answer multiplies your points
  - 1st correct: +10 points
  - 2nd correct: +20 points (2x combo)
  - 3rd correct: +30 points (3x combo)
  - And so on...
- **Wrong Fruit**: -5 points and lose 1 life
- **Missed Correct Fruit**: Lose 1 life

### Lives

- You start with 3 lives (❤️❤️❤️)
- Lose a life when you:
  - Slice the wrong fruit
  - Miss the correct fruit (let it fall)
- Game ends when you reach 0 lives

## Customization

### Adding More Chinese Words

Edit `ReplicatedStorage/FruitData.lua`:

```lua
FruitData.WordToFruit = {
    ["苹果"] = "Apple",
    ["香蕉"] = "Banana",
    -- Add more words here:
    ["胡萝卜"] = "Carrot",  -- húluóbo
    ["西红柿"] = "Tomato",  -- xīhóngshì
}
```

Don't forget to add corresponding fruit properties:

```lua
FruitData.FruitProperties = {
    Carrot = {
        Color = Color3.fromRGB(255, 127, 0),
        Size = Vector3.new(1.5, 2.5, 1.5)
    },
    -- etc...
}
```

### Adjusting Difficulty

Edit the CONFIG tables in various scripts:

**FruitSpawner.lua** - Spawn settings:
```lua
LAUNCH_FORCE_MIN = 50,  -- Increase for faster fruits
LAUNCH_FORCE_MAX = 70,
```

**GameManager.lua** - Game rules:
```lua
MAX_LIVES = 3,          -- Change number of lives
CORRECT_POINTS = 10,    -- Change point values
```

**MainServer.lua** - Spawn rate:
```lua
wait(3)  -- Change this number to spawn fruits more/less frequently
```

### Adding 3D Fruit Models

Currently, the game uses simple colored spheres. To add custom 3D models:

1. Create or import fruit models into Roblox Studio
2. Store them in `ReplicatedStorage` in a folder called "FruitModels"
3. Modify `FruitSpawner:CreateFruitPart()` to clone models instead of creating parts:

```lua
local fruitModel = ReplicatedStorage.FruitModels:FindFirstChild(fruitName)
if fruitModel then
    fruit = fruitModel:Clone()
    -- Set up physics, attributes, etc.
end
```

## Troubleshooting

### Fruits Don't Spawn
- Check the Output window for errors
- Ensure `MainServer` script is running (should see "Server initialized" message)
- Check that all ModuleScripts are correctly named and placed

### Can't Slice Fruits
- Make sure `SliceHandler` LocalScript is in `StarterPlayerScripts`
- Check that RemoteEvents are being created (Output should show no errors)
- Try adjusting `SLICE_DISTANCE` in SliceHandler.lua

### Chinese Characters Don't Display
- Roblox supports Unicode/UTF-8 by default
- If characters appear as boxes, try using a different Font in `UIController.lua`
- Try: `Font = Enum.Font.SourceSans` or `Font = Enum.Font.Arial`

### Performance Issues
- Reduce the number of spawned fruits in `MainServer.lua`
- Increase the cleanup interval
- Simplify fruit models/effects

## Technical Details

### Architecture

- **Client-Server Model**: Game logic runs on server, UI and input on client
- **RemoteEvents**: Used for client-server communication
- **ModuleScripts**: Reusable code for game systems
- **LocalScripts**: Client-side input and UI handling

### Key Systems

1. **FruitData**: Central data storage for Chinese words and fruit properties
2. **GameManager**: Handles game state, scoring, lives, rounds
3. **FruitSpawner**: Spawns and manages fruit physics
4. **SliceHandler**: Detects mouse/touch input and fruit hits
5. **UIController**: Displays Chinese words, score, lives, feedback
6. **MainServer**: Orchestrates all server-side systems

### RemoteEvents Used

- `SliceFruit`: Client → Server (player sliced a fruit)
- `StartGame`: Client → Server (start/restart game)
- `UpdateWord`: Server → Client (new Chinese word)
- `SliceFeedback`: Server → Client (correct/wrong feedback)
- `GameOver`: Server → Client (game ended)
- `RequestSpawnWave`: Client → Server (spawn more fruits)

## Future Enhancements

- [ ] Add sound effects (swoosh, slice, correct/wrong sounds)
- [ ] Add background music
- [ ] Implement leaderboards with DataStore
- [ ] Add power-ups (slow motion, double points, extra life)
- [ ] Add more word categories (vegetables, animals, colors)
- [ ] Add difficulty levels (easy, medium, hard)
- [ ] Add multiplayer mode
- [ ] Add tutorial/practice mode
- [ ] Add achievements system
- [ ] Improve 3D fruit models with textures

## Credits

Created for Chinese language learning through gamification.

## License

Feel free to use and modify this game for educational purposes!

---

**Have fun learning Chinese!** 加油！(Jiā yóu - Keep going!)
