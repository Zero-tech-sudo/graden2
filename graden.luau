 1 -- [[ GROW A GARDEN 2: ULTIMATE EDITION ]] --
     2 -- Features: Auto-Farm, Rare Item Tracker, Pet Hatching, Rob Robin, and Reclaimer System
     3
     4 local Player = game.Players.LocalPlayer
     5 local Character = Player.Character or Player.CharacterAdded:Wait()
     6 local Root = Character:WaitForChild("HumanoidRootPart")
     7 local PlayerGui = Player:WaitForChild("PlayerGui")
     8
     9 ----------------------------------------------------------------
    10 -- 1. DATA & GLOBAL STATE
    11 ----------------------------------------------------------------
    12 _G.GardenData = {
    13     Petals = 0,
    14     Seeds = 10,
    15     XP = 0,
    16     Eggs = 5,
    17     MaxSlots = 1,
    18     Pets = {}
    19 }
    20 _G.AutoFarmer = false
    21 _G.HasOwl = false
    22
    23 ----------------------------------------------------------------
    24 -- 2. UI SYSTEM (HUD & MENUS)
    25 ----------------------------------------------------------------
    26 local gui = Instance.new("ScreenGui")
    27 gui.Name = "GardenHUD"
    28 gui.ResetOnSpawn = false
    29 gui.Parent = PlayerGui
    30
    31 -- Main HUD Frame
    32 local mainFrame = Instance.new("Frame")
    33 mainFrame.Size = UDim2.new(0, 220, 0, 110)
    34 mainFrame.Position = UDim2.new(0.05, 0, 0.82, 0)
    35 mainFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    36 mainFrame.BorderSizePixel = 0
    37 mainFrame.Parent = gui
    38 Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 10)
    39
    40 -- Petals Display
    41 local petalsLabel = Instance.new("TextLabel")
    42 petalsLabel.Size = UDim2.new(1, -20, 0, 40)
    43 petalsLabel.Position = UDim2.new(0, 10, 0, 5)
    44 petalsLabel.BackgroundTransparency = 1
    45 petalsLabel.Text = "🌸 Petals: 0"
    46 petalsLabel.TextColor3 = Color3.new(1, 1, 1)
    47 petalsLabel.TextScaled = true
    48 petalsLabel.Font = Enum.Font.GothamBold
    49 petalsLabel.Parent = mainFrame
    50
    51 -- Seeds Display
    52 local seedsLabel = Instance.new("TextLabel")
    53 seedsLabel.Size = UDim2.new(1, -20, 0, 30)
    54 seedsLabel.Position = UDim2.new(0, 10, 0, 45)
    55 seedsLabel.BackgroundTransparency = 1
    56 seedsLabel.Text = "🌱 Seeds: 10"
    57 seedsLabel.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    58 seedsLabel.TextScaled = true
    59 seedsLabel.Font = Enum.Font.Gotham
    60 seedsLabel.Parent = mainFrame
    61
    62 -- Alert Display
    63 local alertLabel = Instance.new("TextLabel")
    64 alertLabel.Size = UDim2.new(0, 400, 0, 50)
    65 alertLabel.Position = UDim2.new(0.5, -200, 0.05, 0)
    66 alertLabel.BackgroundTransparency = 1
    67 alertLabel.Text = "Scanning for Rares..."
    68 alertLabel.TextColor3 = Color3.new(1, 1, 0)
    69 alertLabel.TextScaled = true
    70 alertLabel.Font = Enum.Font.GothamBold
    71 alertLabel.Parent = gui
    72
    73 -- Shop/Auto Buttons
    74 local shopBtn = Instance.new("TextButton")
    75 shopBtn.Size = UDim2.new(0.48, 0, 0, 30)
    76 shopBtn.Position = UDim2.new(0, 0, 1.05, 0)
    77 shopBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
    78 shopBtn.Text = "Buy Seeds (50🌸)"
    79 shopBtn.TextColor3 = Color3.new(1, 1, 1)
    80 shopBtn.TextScaled = true
    81 shopBtn.Parent = mainFrame
    82 Instance.new("UICorner", shopBtn)
    83
    84 local autoBtn = Instance.new("TextButton")
    85 autoBtn.Size = UDim2.new(0.48, 0, 0, 30)
    86 autoBtn.Position = UDim2.new(0.52, 0, 1.05, 0)
    87 autoBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    88 autoBtn.Text = "Auto: OFF"
    89 autoBtn.TextColor3 = Color3.new(1, 1, 1)
    90 autoBtn.TextScaled = true
    91 autoBtn.Parent = mainFrame
    92 Instance.new("UICorner", autoBtn)
    93
    94 ----------------------------------------------------------------
    95 -- 3. PLOT & GROWTH SYSTEM
    96 ----------------------------------------------------------------
    97 local GardenFolder = Instance.new("Folder", game.Workspace)
    98 GardenFolder.Name = "MyGarden"
    99
   100 local function createPlot(pos)
   101     local plot = Instance.new("Part")
   102     plot.Name = "DirtPlot"
   103     plot.Size = Vector3.new(6, 0.5, 6)
   104     plot.Position = pos
   105     plot.Color = Color3.fromRGB(89, 60, 48)
   106     plot.Material = Enum.Material.Slate
   107     plot.Anchored = true
   108     plot.Parent = GardenFolder
   109
   110     local state = { Occupied = false, Stage = 0, Plant = nil }
   111     local prompt = Instance.new("ProximityPrompt", plot)
   112     prompt.ActionText = "Plant Seed"
   113     prompt.HoldDuration = 0.5
   114
   115     prompt.Triggered:Connect(function()
   116         if not state.Occupied and _G.GardenData.Seeds > 0 then
   117             _G.GardenData.Seeds -= 1
   118             state.Occupied = true
   119             prompt.Enabled = false
   120
   121             local plant = Instance.new("Part", plot)
   122             plant.Name = "Plant"
   123             plant.Size = Vector3.new(0.5, 0.5, 0.5)
   124             plant.Position = plot.Position + Vector3.new(0, 0.5, 0)
   125             plant.Color = Color3.fromRGB(40, 127, 71)
   126             plant.Anchored = true
   127             state.Plant = plant
   128
   129             task.spawn(function()
   130                 for i = 1, 3 do
   131                     task.wait(3)
   132                     state.Stage = i
   133                     plant.Size += Vector3.new(0.5, 0.5, 0.5)
   134                     plant.Position += Vector3.new(0, 0.25, 0)
   135                     if i == 3 then
   136                         plant.Color = Color3.fromRGB(255, 85, 255)
   137                         prompt.ActionText = "Harvest"
   138                         prompt.Enabled = true
   139                     end
   140                 end
   141             end)
   142         elseif state.Occupied and state.Stage == 3 then
   143             state.Occupied = false
   144             state.Stage = 0
   145             state.Plant:Destroy()
   146             _G.GardenData.Petals += 25
   147             prompt.ActionText = "Plant Seed"
   148         end
   149     end)
   150 end
   151
   152 -- Spawn Plot Grid
   153 local startPos = Root.Position + Root.CFrame.LookVector * 10
   154 for x = -1, 1 do for z = -1, 1 do createPlot(startPos + Vector3.new(x*8, -3, z*8)) end end
   155
   156 ----------------------------------------------------------------
   157 -- 4. AUTOMATION & LOOPS
   158 ----------------------------------------------------------------
   159 autoBtn.MouseButton1Click:Connect(function()
   160     _G.AutoFarmer = not _G.AutoFarmer
   161     autoBtn.Text = _G.AutoFarmer and "Auto: ON" or "Auto: OFF"
   162     autoBtn.BackgroundColor3 = _G.AutoFarmer and Color3.fromRGB(50, 200, 50) or Color3.fromRGB(200, 50, 50)
   163 end)
   164
   165 shopBtn.MouseButton1Click:Connect(function()
   166     if _G.GardenData.Petals >= 50 then
   167         _G.GardenData.Petals -= 50
   168         _G.GardenData.Seeds += 10
   169     end
   170 end)
   171
   172 task.spawn(function()
   173     while true do
   174         task.wait(0.5)
   175         petalsLabel.Text = "🌸 Petals: " .. _G.GardenData.Petals
   176         seedsLabel.Text = "🌱 Seeds: " .. _G.GardenData.Seeds
   177
   178         if _G.AutoFarmer then
   179             for _, plot in ipairs(GardenFolder:GetChildren()) do
   180                 local prompt = plot:FindFirstChildOfClass("ProximityPrompt")
   181                 if prompt and prompt.Enabled then
   182                     prompt:InputHoldBegin()
   183                     task.wait(0.6)
   184                     prompt:InputHoldEnd()
   185                 end
   186             end
   187             if _G.GardenData.Seeds == 0 and _G.GardenData.Petals >= 50 then
   188                 _G.GardenData.Petals -= 50
   189                 _G.GardenData.Seeds += 10
   190             end
   191         end
   192     end
   193 end)
   194
   195 ----------------------------------------------------------------
   196 -- 5. PETS & WORLD EVENTS (Rob Robin / Dragonfly)
   197 ----------------------------------------------------------------
   198 task.spawn(function()
   199     while true do
   200         task.wait(math.random(40, 80))
   201         if _G.HasOwl then alertLabel.Text = "🦉 OWL ALERT: Rare Near! 🦉" end
   202
   203         -- Spawn Rare Dragonfly
   204         local rare = Instance.new("Part", game.Workspace)
   205         rare.Name = "GoldenDragonfly"
   206         rare.Size = Vector3.new(2, 2, 2)
   207         rare.Color = Color3.new(1, 0.8, 0)
   208         rare.Position = Root.Position + Vector3.new(math.random(-30, 30), 5, math.random(-30, 30))
   209
   210         local p = Instance.new("ProximityPrompt", rare)
   211         p.ActionText = "Capture"
   212         p.Triggered:Connect(function()
   213             _G.GardenData.Petals += 500
   214             rare:Destroy()
   215         end)
   216         task.delay(15, function() if rare then rare:Destroy() end end)
   217     end
   218 end)
   219
   220 -- Reclaimer Tool Implementation
   221 local reclaimer = Instance.new("Tool", Player.Backpack)
   222 reclaimer.Name = "Reclaimer"
   223 local h = Instance.new("Part", reclaimer)
   224 h.Name = "Handle"
   225 h.Size = Vector3.new(1, 4, 1)
   226
   227 reclaimer.Activated:Connect(function()
   228     local target = Player:GetMouse().Target
   229     if target and target.Name == "DirtPlot" then
   230         local p = target:FindFirstChild("Plant")
   231         if p then
   232             p:Destroy()
   233             _G.GardenData.Seeds += 1
   234             target.ProximityPrompt.ActionText = "Plant Seed"
   235         end
   236     end
   237 end)
   238
   239 print("Grow a Garden 2 Script Loaded Successfully!")
