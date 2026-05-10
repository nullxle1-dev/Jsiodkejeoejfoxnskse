local _version = "1.6.64-fix"
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/download/" .. _version .. "/main.lua"))()

WindUI:SetFont("rbxassetid://12187375422")
WindUI:SetTheme("Dark")

local Window = WindUI:CreateWindow({
    Title = "ZeroByte",
    Icon = "rbxassetid://118984094934710",
    Author = "by Null",
})

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer

-- Connection management
local conns = {}
function addConn(name, conn)
    remConn(name)
    conns[name] = conn
end
function remConn(name)
    if conns[name] then
        conns[name]:Disconnect()
        conns[name] = nil
    end
end
function cleanConns()
    for k,v in pairs(conns) do
        v:Disconnect()
    end
    conns = {}
end

-- Helpers
function getChar()
    return player.Character or player.CharacterAdded:Wait()
end
function getHum()
    local char = getChar()
    return char:FindFirstChildOfClass("Humanoid")
end
function safeTp(cframe, opts)
    local char = getChar()
    local root = char:FindFirstChild("HumanoidRootPart")
    if root then
        root.CFrame = cframe
    end
end

local DiscordTab = Window:Tab({Title = "Discord", Icon = "message-circle"})

DiscordTab:Button({
    Title = "Copy Discord Invite",
    Callback = function()
        setclipboard("https://discord.gg/eGXukxuF84")
    end
})

local PlayerTab = Window:Tab({Title = "Player", Icon = "user-round"})

-- Infinite Stamina
local function startStam()
    addConn("Stam", RunService.Heartbeat:Connect(function()
        local char = getChar()
        if char then
            char:SetAttribute("Stamina", math.huge)
        end
    end))
end

-- Always Run
local function startRun()
    addConn("Run", RunService.Heartbeat:Connect(function()
        local h = getHum()
        if h then h.WalkSpeed = 24 end
    end))
end
local function stopRun() remConn("Run") end

-- Enable Jump
local function startJump()
    local h = getHum()
    if h then h.JumpHeight = 7.2 end
end
local function stopJump()
    remConn("Jump")
    local h = getHum()
    if h then h.JumpHeight = 0 end
end

-- Instant Prompts
local function startPrompt()
    for _, prompt in pairs(Workspace:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") then
            prompt.HoldDuration = 0
        end
    end
end
local function stopPrompt()
    for _, prompt in pairs(Workspace:GetDescendants()) do
        if prompt:IsA("ProximityPrompt") then
            prompt.HoldDuration = 1
        end
    end
end

-- Anti Slow
local function startAntiSlow()
    addConn("AntiSlow", RunService.Heartbeat:Connect(function()
        local char = getChar()
        if char then
            local runSpeed = char:GetAttribute("RunSpeed") or 24
            char.Humanoid.WalkSpeed = runSpeed
            char:SetAttribute("CustomSpeed", runSpeed)
        end
    end))
end
local function stopAntiSlow() remConn("AntiSlow") end

-- UI Toggles
PlayerTab:Toggle({Title="Infinite Stamina", Callback=function(state) if state then startStam() else remConn("Stam") end end})
PlayerTab:Toggle({Title="Always Run", Callback=function(state) if state then startRun() else stopRun() end end})
PlayerTab:Toggle({Title="Enable Jumping", Callback=function(state) if state then startJump() else stopJump() end end})
PlayerTab:Toggle({Title="Instant Prompts", Callback=function(state) if state then startPrompt() else stopPrompt() end end})
PlayerTab:Toggle({Title="Anti Slow", Callback=function(state) if state then startAntiSlow() else stopAntiSlow() end end})
  
local SurvivorTab = Window:Tab({Title = "Survivor", Icon = "shield"})

-- Safer Generator Completion
local function safeCompleteGenerator(gen)
    if gen and gen:FindFirstChild("Prompt") then
        for i = 1, 10 do
            task.wait(0.2)
            ReplicatedStorage.Remotes.Generator:FireServer(gen, 0.1) -- small increments
        end
    end
end

-- Auto Generator
local function startAutoGen()
    addConn("AutoGen", RunService.Heartbeat:Connect(function()
        local char = getChar()
        if char and char:FindFirstChild("HumanoidRootPart") then
            local gens = Workspace:FindFirstChild("Generators")
            if gens then
                for _, gen in pairs(gens:GetChildren()) do
                    safeCompleteGenerator(gen)
                end
            end
        end
    end))
end
local function stopAutoGen() remConn("AutoGen") end

-- Auto Farm (AFK farming generators)
local function startAutoFarm()
    addConn("AutoFarm", RunService.Heartbeat:Connect(function()
        local gens = Workspace:FindFirstChild("Generators")
        if gens then
            for _, gen in pairs(gens:GetChildren()) do
                safeCompleteGenerator(gen)
                task.wait(2) -- delay to reduce lag
            end
        end
    end))
end
local function stopAutoFarm() remConn("AutoFarm") end

local function completeAllGenerators()
    local gens = Workspace:FindFirstChild("Generators")
    if gens then
        for _, gen in pairs(gens:GetChildren()) do
            local root = gen:FindFirstChild("PrimaryPart") or gen:FindFirstChild("RootPart")
            if root then
                safeTp(root.CFrame + Vector3.new(0,3,0), {Speed = 600})
                safeCompleteGenerator(gen)
                task.wait(2)
            end
        end
    end
end

-- Fullbright
local function startFullbright()
    addConn("Fullbright", RunService.Heartbeat:Connect(function()
        game.Lighting.Brightness = 2
        game.Lighting.ClockTime = 12
        game.Lighting.FogEnd = 100000
    end))
end
local function stopFullbright() remConn("Fullbright") end

-- No Barriers
local function startNoBarrier()
    local barriers = Workspace:FindFirstChild("Barriers")
    if barriers then
        for _, barrier in pairs(barriers:GetChildren()) do
            barrier.CanCollide = false
        end
    end
end
local function stopNoBarrier()
    local barriers = Workspace:FindFirstChild("Barriers")
    if barriers then
        for _, barrier in pairs(barriers:GetChildren()) do
            barrier.CanCollide = true
        end
    end
end

-- UI Toggles & Buttons
SurvivorTab:Toggle({Title="Auto Generator", Callback=function(state) if state then startAutoGen() else stopAutoGen() end end})
SurvivorTab:Toggle({Title="Auto Farm", Callback=function(state) if state then startAutoFarm() else stopAutoFarm() end end})
SurvivorTab:Button({Title="Complete All Generators", Callback=function() completeAllGenerators() end})
SurvivorTab:Toggle({Title="Fullbright", Callback=function(state) if state then startFullbright() else stopFullbright() end end})
SurvivorTab:Toggle({Title="No Barriers", Callback=function(state) if state then startNoBarrier() else stopNoBarrier() end end})
  
-- ZeroByte Improved Script (Part 5 Extended: ESP Tab)

local ESPTab = Window:Tab({Title = "ESP", Icon = "eye"})

-- ESP utility
local function createESP(obj, color, label)
    if obj and not obj:FindFirstChild("ESP") then
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESP"
        highlight.FillColor = color
        highlight.OutlineColor = color
        highlight.FillTransparency = 0.7
        highlight.OutlineTransparency = 0
        highlight.Parent = obj

        local billboard = Instance.new("BillboardGui")
        billboard.Name = "ESPLabel"
        billboard.Size = UDim2.new(0,100,0,50)
        billboard.Adornee = obj
        billboard.AlwaysOnTop = true
        billboard.Parent = obj

        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1,0,1,0)
        text.BackgroundTransparency = 1
        text.TextColor3 = color
        text.TextStrokeTransparency = 0.5
        text.Text = label
        text.Parent = billboard
    end
end

-- Survivor ESP
local function startSurvivorESP()
    addConn("SurvivorESP", RunService.RenderStepped:Connect(function()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Team and plr.Team.Name == "Survivor" then
                createESP(plr.Character, Color3.fromRGB(0,255,0), "Survivor")
            end
        end
    end))
end
local function stopSurvivorESP() remConn("SurvivorESP") end

-- Killer ESP
local function startKillerESP()
    addConn("KillerESP", RunService.RenderStepped:Connect(function()
        for _, plr in pairs(Players:GetPlayers()) do
            if plr ~= player and plr.Character and plr.Team and plr.Team.Name == "Killer" then
                createESP(plr.Character, Color3.fromRGB(255,0,0), "Killer")
            end
        end
    end))
end
local function stopKillerESP() remConn("KillerESP") end

-- Generator ESP
local function startGeneratorESP()
    addConn("GenESP", RunService.RenderStepped:Connect(function()
        local gens = Workspace:FindFirstChild("Generators")
        if gens then
            for _, gen in pairs(gens:GetChildren()) do
                createESP(gen, Color3.fromRGB(0,0,255), "Generator")
            end
        end
    end))
end
local function stopGeneratorESP() remConn("GenESP") end

-- Battery ESP
local function startBatteryESP()
    addConn("BatteryESP", RunService.RenderStepped:Connect(function()
        local batteries = Workspace:FindFirstChild("Batteries")
        if batteries then
            for _, bat in pairs(batteries:GetChildren()) do
                createESP(bat, Color3.fromRGB(255,255,0), "Battery")
            end
        end
    end))
end
local function stopBatteryESP() remConn("BatteryESP") end

-- Fusebox ESP
local function startFuseboxESP()
    addConn("FuseboxESP", RunService.RenderStepped:Connect(function()
        local fuseboxes = Workspace:FindFirstChild("Fuseboxes")
        if fuseboxes then
            for _, fb in pairs(fuseboxes:GetChildren()) do
                createESP(fb, Color3.fromRGB(255,128,0), "Fusebox")
            end
        end
    end))
end
local function stopFuseboxESP() remConn("FuseboxESP") end

-- Trap ESP
local function startTrapESP()
    addConn("TrapESP", RunService.RenderStepped:Connect(function()
        local traps = Workspace:FindFirstChild("Traps")
        if traps then
            for _, trap in pairs(traps:GetChildren()) do
                createESP(trap, Color3.fromRGB(128,0,128), "Trap")
            end
        end
    end))
end
local function stopTrapESP() remConn("TrapESP") end

-- UI Toggles
ESPTab:Toggle({Title="Survivor ESP", Callback=function(state) if state then startSurvivorESP() else stopSurvivorESP() end end})
ESPTab:Toggle({Title="Killer ESP", Callback=function(state) if state then startKillerESP() else stopKillerESP() end end})
ESPTab:Toggle({Title="Generator ESP", Callback=function(state) if state then startGeneratorESP() else stopGeneratorESP() end end})
ESPTab:Toggle({Title="Battery ESP", Callback=function(state) if state then startBatteryESP() else stopBatteryESP() end end})
ESPTab:Toggle({Title="Fusebox ESP", Callback=function(state) if state then startFuseboxESP() else stopFuseboxESP() end end})
ESPTab:Toggle({Title="Trap ESP", Callback=function(state) if state then startTrapESP() else stopTrapESP() end end})
  
local TeleportTab = Window:Tab({Title = "Teleport", Icon = "map"})

-- Teleport to Lobby
TeleportTab:Button({
    Title = "Lobby",
    Callback = function()
        local lobby = Workspace:FindFirstChild("Lobby")
        if lobby and lobby:FindFirstChild("Player Position") then
            safeTp(lobby["Player Position"].CFrame + Vector3.new(0,3,0), {Speed = 600})
        end
    end
})

-- Teleport to Exit
TeleportTab:Button({
    Title = "Exit",
    Callback = function()
        local exit = Workspace:FindFirstChild("ExitDoor")
        if exit then
            safeTp(exit.CFrame + Vector3.new(0,3,0), {Speed = 600})
        end
    end
})

-- Teleport to Player Dropdown
local playerList = {}
for _, plr in pairs(Players:GetPlayers()) do
    table.insert(playerList, plr.Name)
end

local dropdown = TeleportTab:Dropdown({
    Title = "Select Player",
    Values = playerList,
    Callback = function(selected)
        local target = Players:FindFirstChild(selected)
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
            safeTp(target.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0), {Speed = 600})
        end
    end
})

-- Update dropdown when players join/leave
Players.PlayerAdded:Connect(function(plr)
    table.insert(playerList, plr.Name)
    dropdown:SetValues(playerList)
end)

Players.PlayerRemoving:Connect(function(plr)
    for i, name in ipairs(playerList) do
        if name == plr.Name then
            table.remove(playerList, i)
            break
        end
    end
    dropdown:SetValues(playerList)
end)