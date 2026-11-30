-- Carrega Rayfield Gen2
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "Notorus Hub",
    subtitle = "v3.0 • Nova Geração",
    sidebarLayout = true,
    theme = "cobalt",
    loadingTitle = "Carregando Notorus...",
    loadingSubtitle = "preparando interface",
    configuration = { Enabled = false },
    keySystem = false
})

local function safeBtn(tab, name, fn)
    tab:CreateButton({
        name = name,
        callback = function()
            local success, err = pcall(fn)
            if not success then
                Window:Notify({ title = "Erro", content = tostring(err):sub(1,80), duration = 5 })
            end
        end
    })
end

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

-- ===================== MM2 ESP (JOGADORES + ARMA CAÍDA) =====================
local COLOR_GRAY   = Color3.fromRGB(150, 150, 150)
local COLOR_RED    = Color3.fromRGB(255, 50, 50)
local COLOR_BLUE   = Color3.fromRGB(50, 150, 255)
local COLOR_GREEN  = Color3.fromRGB(50, 255, 50)
local COLOR_YELLOW = Color3.fromRGB(255, 255, 0)

local cachedRoles = {}
local espCache = {}
local myRole = nil
local weaponEspCache = {}

local function detectMyRole()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")
    if not char then return end
    local function checkTools(c)
        if not c then return nil end
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") then
                local n = t.Name:lower()
                if n:find("knife") or n:find("dagger") then return "Murderer" end
                if n:find("gun") or n:find("revolver") or n:find("pistol") then return "Sheriff" end
            end
        end
        return nil
    end
    local r = checkTools(char) or checkTools(backpack)
    if r then myRole = r end
end

local function tryCaptureRoles()
    detectMyRole()
    local specialFound = false
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            local backpack = plr:FindFirstChild("Backpack")
            if char then
                if not (cachedRoles[plr] and cachedRoles[plr] ~= "Innocent") then
                    local role = nil
                    for _, tool in ipairs(char:GetChildren()) do
                        if tool:IsA("Tool") then
                            local n = tool.Name:lower()
                            if n:find("knife") or n:find("dagger") then role = "Murderer" end
                            if n:find("gun") or n:find("revolver") or n:find("pistol") then role = "Sheriff" end
                        end
                    end
                    if not role and backpack then
                        for _, tool in ipairs(backpack:GetChildren()) do
                            if tool:IsA("Tool") then
                                local n = tool.Name:lower()
                                if n:find("knife") or n:find("dagger") then role = "Murderer" end
                                if n:find("gun") or n:find("revolver") or n:find("pistol") then role = "Sheriff" end
                            end
                        end
                    end
                    if role then cachedRoles[plr] = role; specialFound = true end
                else
                    specialFound = true
                end
            end
        end
    end
    if specialFound or myRole == "Murderer" or myRole == "Sheriff" then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and not cachedRoles[plr] then cachedRoles[plr] = "Innocent" end
        end
    end
end

local function getColor(plr)
    local role = cachedRoles[plr]
    if role == "Murderer" then return COLOR_RED end
    if role == "Sheriff" then return COLOR_BLUE end
    if role == "Innocent" then return COLOR_GREEN end
    return COLOR_GRAY
end

local function clearAll()
    for _, entry in pairs(espCache) do
        if entry.highlight then entry.highlight:Destroy() end
    end
    espCache = {}
    cachedRoles = {}
    myRole = nil
    for _, entry in pairs(weaponEspCache) do
        if entry.box then entry.box:Destroy() end
    end
    weaponEspCache = {}
end

local function updatePlayerESP()
    local players = Players:GetPlayers()
    local seen = {}
    for _, plr in ipairs(players) do
        if plr ~= LocalPlayer then
            local char = plr.Character
            if char then
                seen[plr] = true
                local color = getColor(plr)
                local entry = espCache[plr]
                if not entry then
                    local hl = Instance.new("Highlight")
                    hl.Name = "MM2_Role_ESP"
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.FillTransparency = 0.75
                    hl.OutlineTransparency = 0
                    hl.Adornee = char
                    hl.FillColor = color
                    hl.OutlineColor = color
                    hl.Parent = game:GetService("CoreGui")
                    espCache[plr] = {highlight = hl, adornee = char, color = color}
                else
                    if entry.adornee ~= char then
                        entry.highlight.Adornee = char
                        entry.adornee = char
                    end
                    if entry.color ~= color then
                        entry.highlight.FillColor = color
                        entry.highlight.OutlineColor = color
                        entry.color = color
                    end
                end
            else
                if espCache[plr] then
                    if espCache[plr].highlight then espCache[plr].highlight:Destroy() end
                    espCache[plr] = nil
                end
            end
        end
    end
    for plr, entry in pairs(espCache) do
        if not seen[plr] then
            if entry.highlight then entry.highlight:Destroy() end
            espCache[plr] = nil
        end
    end
end

local function updateWeaponESP()
    local seen = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") then
            local n = obj.Name:lower()
            local isWeapon = n:find("knife") or n:find("dagger") or n:find("gun") or n:find("revolver") or n:find("pistol")
            if isWeapon then
                local parent = obj.Parent
                local equipada = false
                if parent and parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid") then
                    equipada = true
                end
                if parent and parent:IsA("Backpack") then
                    equipada = true
                end
                if not equipada then
                    local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                    if handle then
                        seen[obj] = true
                        local entry = weaponEspCache[obj]
                        if not entry then
                            local box = Instance.new("BoxHandleAdornment")
                            box.Name = "Notorus_Weapon_ESP"
                            box.Adornee = handle
                            box.Size = Vector3.new(3, 3, 3)
                            box.AlwaysOnTop = true
                            box.ZIndex = 5
                            box.Transparency = 0.3
                            box.Color3 = COLOR_YELLOW
                            box.Parent = game:GetService("CoreGui")
                            weaponEspCache[obj] = {box = box, adornee = handle}
                        else
                            if entry.adornee ~= handle then
                                entry.box.Adornee = handle
                                entry.adornee = handle
                            end
                        end
                    end
                end
            end
        end
    end
    for obj, entry in pairs(weaponEspCache) do
        if not seen[obj] then
            if entry.box then entry.box:Destroy() end
            weaponEspCache[obj] = nil
        end
    end
end

local espRunning = false
local espConn = nil
local espTimer, roleTimer = 0, 0
local lastMapName = nil
local lastToolCount = 0

local function startESP()
    if espRunning then return end
    espRunning = true
    espTimer, roleTimer = 0, 0
    lastMapName, lastToolCount = nil, 0
    espConn = RunService.Heartbeat:Connect(function(dt)
        if not espRunning then return end
        espTimer = espTimer + dt
        roleTimer = roleTimer + dt

        local currentMap = nil
        for _, obj in ipairs(workspace:GetChildren()) do
            local n = obj.Name:lower()
            if n:find("map") or n:find("house") or n:find("area") then currentMap = obj.Name; break end
        end
        if currentMap and lastMapName and currentMap ~= lastMapName then clearAll() end
        lastMapName = currentMap or lastMapName

        local toolCount = 0
        for _, plr in ipairs(Players:GetPlayers()) do
            local char = plr.Character
            if char and char:FindFirstChildWhichIsA("Tool") then toolCount = toolCount + 1 end
        end
        if toolCount == 0 and lastToolCount > 0 then clearAll() end
        lastToolCount = toolCount

        if LocalPlayer.Character == nil and lastToolCount > 0 then clearAll() end

        if espTimer >= 0.3 then
            espTimer = 0
            updatePlayerESP()
            updateWeaponESP()
        end
        if roleTimer >= 0.5 then roleTimer = 0; tryCaptureRoles() end
    end)
end

local function stopESP()
    espRunning = false
    if espConn then espConn:Disconnect(); espConn = nil end
    clearAll()
end

-- ===================== COMBATE =====================
local Combat = Window:CreateTab({ name = "Combate", icon = 0 })
safeBtn(Combat, "🎯 Aimbot + Hitbox (MB Combat)", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-MB-Combat-v1-or-Universal-Aimlock-Hitbox-Expander-Skeleton-238252"))() end)
safeBtn(Combat, "📐 Big Hitbox", function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Big-Hitbox-19330"))() end)
safeBtn(Combat, "👊 Fling de Soco", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Velocity-Fling-with-direction-245941"))() end)
safeBtn(Combat, "📦 Bring Part (OP Beta)", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Bring-Part-and-Op-V1-Beta-238240"))() end)

-- Time Stop
safeBtn(Combat, "⏱️ Time Stop", function()
    local Players2 = game:GetService("Players")
    local SoundService = game:GetService("SoundService")
    local UserInputService = game:GetService("UserInputService")
    local player = Players2.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local SOUND_ID = "129911659165213"
    local frozen = false
    local currentSound = nil

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "TimeStopGui"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 180, 0, 60)
    button.Position = UDim2.new(0, 20, 0.5, -30)
    button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    button.Text = "Time Stop"
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.Font = Enum.Font.GothamBold
    button.TextSize = 18
    button.Parent = screenGui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = button
    local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(255, 255, 255); stroke.Thickness = 1; stroke.Transparency = 0.5; stroke.Parent = button

    local function getCharacterParts(char)
        local parts = {}
        for _, obj in ipairs(char:GetDescendants()) do
            if obj:IsA("BasePart") then table.insert(parts, obj) end
        end
        return parts
    end

    local function freezeCharacter(char)
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.WalkSpeed = 0; humanoid.JumpPower = 0; humanoid.JumpHeight = 0 end
        for _, part in ipairs(getCharacterParts(char)) do part.Anchored = true end
    end

    local function unfreezeCharacter(char)
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.WalkSpeed = 16; humanoid.JumpPower = 50; humanoid.JumpHeight = 7.2 end
        for _, part in ipairs(getCharacterParts(char)) do part.Anchored = false end
    end

    local function playSound()
        if currentSound then currentSound:Destroy(); currentSound = nil end
        currentSound = Instance.new("Sound")
        currentSound.SoundId = "rbxassetid://" .. SOUND_ID
        currentSound.Volume = 2
        currentSound.Parent = SoundService
        currentSound:Play()
    end

    local function stopSound()
        if currentSound then currentSound:Stop(); currentSound:Destroy(); currentSound = nil end
    end

    local function freezeOthers()
        for _, otherPlayer in ipairs(Players2:GetPlayers()) do
            if otherPlayer ~= player and otherPlayer.Character then
                pcall(function() freezeCharacter(otherPlayer.Character) end)
            end
        end
        playSound()
        button.Text = "Time Stop"
        button.BackgroundColor3 = Color3.fromRGB(50, 180, 80)
        frozen = true
    end

    local function unfreezeOthers()
        for _, otherPlayer in ipairs(Players2:GetPlayers()) do
            if otherPlayer ~= player and otherPlayer.Character then
                pcall(function() unfreezeCharacter(otherPlayer.Character) end)
            end
        end
        stopSound()
        button.Text = "Time Stop"
        button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        frozen = false
    end

    button.MouseButton1Click:Connect(function()
        if frozen then unfreezeOthers() else freezeOthers() end
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == Enum.KeyCode.RightControl then
            screenGui.Enabled = not screenGui.Enabled
        end
    end)

    Players2.PlayerAdded:Connect(function(newPlayer)
        newPlayer.CharacterAdded:Connect(function(char)
            task.wait(1)
            if frozen then pcall(function() freezeCharacter(char) end) end
        end)
    end)
end)

-- ===================== MOVIMENTO =====================
local Move = Window:CreateTab({ name = "Movimento", icon = 0 })
safeBtn(Move, "🌀 TP TOOL", function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-TP-TOOL-213424"))() end)
safeBtn(Move, "🕊️ Fly Bypass (R15)", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Vencible-fly-gui-R15-210034"))() end)
safeBtn(Move, "👥 Fly com Clone (Desync)", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Desync-Script-FE-or-Character-Clone-and-Fly-238096"))() end)
Move:CreateSlider({ name="🏃 WalkSpeed", range={16,500}, increment=1, value=16, callback=function(v) local h=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if h then h.WalkSpeed=v end end })
Move:CreateSlider({ name="🦘 JumpPower", range={50,500}, increment=1, value=50, callback=function(v) local h=game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if h then h.JumpPower=v end end })
safeBtn(Move, "🌀 NoClip (Toggle)", function()
    local p = game.Players.LocalPlayer
    if _G.NoClipConn then _G.NoClipConn:Disconnect(); _G.NoClipConn = nil; return end
    _G.NoClipConn = RunService.Heartbeat:Connect(function()
        if p.Character then
            for _, v in pairs(p.Character:GetDescendants()) do
                if v:IsA("BasePart") then v.CanCollide = false end
            end
        end
    end)
end)

-- TP Save/Load
safeBtn(Move, "💾 TP Save/Load (Persistente)", function()
    local player = game.Players.LocalPlayer
    local savedPosition = nil
    local screenGui = Instance.new("ScreenGui")
    screenGui.Parent = player.PlayerGui
    screenGui.Name = "TPSystem"
    screenGui.ResetOnSpawn = false
    local mainFrame = Instance.new("Frame")
    mainFrame.Parent = screenGui
    mainFrame.Size = UDim2.new(0, 220, 0, 100)
    mainFrame.Position = UDim2.new(0.5, -110, 0.85, 0)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    mainFrame.BackgroundTransparency = 0.3
    mainFrame.BorderSizePixel = 2
    mainFrame.BorderColor3 = Color3.fromRGB(255, 255, 255)
    mainFrame.Active = true
    mainFrame.Draggable = true
    local saveButton = Instance.new("TextButton")
    saveButton.Parent = mainFrame
    saveButton.Size = UDim2.new(0, 90, 0, 40)
    saveButton.Position = UDim2.new(0.05, 0, 0.25, 0)
    saveButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    saveButton.BorderSizePixel = 2
    saveButton.BorderColor3 = Color3.fromRGB(255, 255, 255)
    saveButton.Text = "Salvar TP"
    saveButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    saveButton.TextScaled = true
    saveButton.Font = Enum.Font.GothamBold
    local teleportButton = Instance.new("TextButton")
    teleportButton.Parent = mainFrame
    teleportButton.Size = UDim2.new(0, 90, 0, 40)
    teleportButton.Position = UDim2.new(0.52, 0, 0.25, 0)
    teleportButton.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
    teleportButton.BorderSizePixel = 2
    teleportButton.BorderColor3 = Color3.fromRGB(255, 255, 255)
    teleportButton.Text = "Ir para TP"
    teleportButton.TextColor3 = Color3.fromRGB(255, 255, 255)
    teleportButton.TextScaled = true
    teleportButton.Font = Enum.Font.GothamBold
    local statusText = Instance.new("TextLabel")
    statusText.Parent = mainFrame
    statusText.Size = UDim2.new(0, 200, 0, 20)
    statusText.Position = UDim2.new(0.05, 0, 0.75, 0)
    statusText.BackgroundTransparency = 1
    statusText.Text = "Nenhum TP salvo"
    statusText.TextColor3 = Color3.fromRGB(255, 255, 255)
    statusText.TextScaled = true
    statusText.Font = Enum.Font.Gotham
    local function updateStatus()
        if savedPosition then
            statusText.Text = string.format("TP salvo em: %.1f, %.1f, %.1f", savedPosition.X, savedPosition.Y, savedPosition.Z)
        else
            statusText.Text = "Nenhum TP salvo"
        end
    end
    local function savePosition()
        local character = player.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        savedPosition = hrp.Position
        updateStatus()
        saveButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        task.wait(0.2)
        saveButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
    end
    local function teleportToSaved()
        if not savedPosition then return end
        local character = player.Character
        if not character then return end
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        hrp.CFrame = CFrame.new(savedPosition)
        teleportButton.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
        task.wait(0.2)
        teleportButton.BackgroundColor3 = Color3.fromRGB(0, 100, 255)
    end
    saveButton.MouseButton1Click:Connect(savePosition)
    teleportButton.MouseButton1Click:Connect(teleportToSaved)
    updateStatus()
end)

-- Botão Flutuante de Velocidade (agora na aba Movimento)
safeBtn(Move, "⚡ Criar Botão de Velocidade", function()
    if _G.VelBtnGui and _G.VelBtnGui.Parent then
        Window:Notify({title="Velocidade", content="O botão já está na tela!", duration=2})
        return
    end
    _G.VelBtnGui = Instance.new("ScreenGui")
    _G.VelBtnGui.Name = "NotorusVelBtn"
    _G.VelBtnGui.Parent = game:GetService("CoreGui")
    _G.VelBtnGui.ResetOnSpawn = false
    _G.VelBtnGui.DisplayOrder = 999
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 60, 0, 60)
    btn.Position = UDim2.new(0.5, -30, 0.7, 0)
    btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn.BackgroundTransparency = 0.2
    btn.Text = "⚡"
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 30
    btn.Font = Enum.Font.GothamBold
    btn.Active = true
    btn.Parent = _G.VelBtnGui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 30); corner.Parent = btn
    local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(255, 255, 255); stroke.Thickness = 2; stroke.Parent = btn
    local dragging = false
    local dragStart, startPos
    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = btn.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging then
            local delta = input.Position - dragStart
            btn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    btn.MouseButton1Click:Connect(function()
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then
            h.WalkSpeed = 18.30
            btn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
            Window:Notify({title="Velocidade", content="Velocidade ativada: 18.30", duration=2})
            task.wait(0.5)
            btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        end
    end)
end)

safeBtn(Move, "❌ Remover Botão de Velocidade", function()
    if _G.VelBtnGui then
        _G.VelBtnGui:Destroy()
        _G.VelBtnGui = nil
        Window:Notify({title="Velocidade", content="Botão removido.", duration=2})
    end
end)

-- ===================== VISUAL =====================
local Vis = Window:CreateTab({ name = "Visual", icon = 0 })
safeBtn(Vis, "🎨 Shaders RTX", function() loadstring(game:HttpGet("https://gist.githubusercontent.com/LickRazew/2d3f6937c63ba598f1858fba5a1ce39f/raw/"))() end)
safeBtn(Vis, "⚡ Flashback Cool", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/0Ben1/fe./main/L"))() end)
safeBtn(Vis, "🔦 FullBright", function()
    game:GetService("Lighting").Brightness = 10
    game:GetService("Lighting").Ambient = Color3.fromRGB(255,255,255)
end)
safeBtn(Vis, "⚡ FPS Booster", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Fps-Booster-V3-Universal-Joshzz-56009"))() end)
safeBtn(Vis, "🚀 FPS Max Super", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Fps-Booster-V3-57612"))() end)
safeBtn(Vis, "👁️ ESP Simples", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-simple-esp-217328"))() end)
Vis:CreateToggle({ name = "📦 MM2 ESP (Jogadores + Arma Caída)", value = false, flag = "MM2ESP", callback = function(state) if state then startESP() else stopESP() end end })

-- ===================== SCRIPTS =====================
local Scripts = Window:CreateTab({ name = "Scripts", icon = 0 })
safeBtn(Scripts, "♾️ Infinity Yield", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))() end)
safeBtn(Scripts, "👻 Invisibilidade", function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Invisible-FE-19153"))() end)
safeBtn(Scripts, "👑 GOD MODE", function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-Fe-god-mode-32124"))() end)
safeBtn(Scripts, "🛡️ Anti-Fling", function() loadstring(game:HttpGet("https://rawscripts.net/raw/Universal-Script-anti-fling-script-241540"))() end)
safeBtn(Scripts, "👁️ Anti AFK", function()
    local VU = game:GetService("VirtualUser")
    LocalPlayer.Idled:Connect(function()
        VU:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
        task.wait(1)
        VU:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
    end)
end)
safeBtn(Scripts, "💃 Emotes Free", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/7yd7/Hub/refs/heads/Branch/GUIS/Emotes.lua"))() end)
safeBtn(Scripts, "🛠️ Tool Giver", function() loadstring(game:HttpGet("https://scriptblox.com/raw/Universal-Script-Tool-Giver-modern-UI-36354"))() end)
safeBtn(Scripts, "🔪 Forsaken + MM2", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/Joystickplays/psychic-octo-invention/main/source/yarhm/1.21/yarhm.lua"))() end)
safeBtn(Scripts, "🏠 Brookhaven", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/KitUserss/DarkHub/refs/heads/main/carregamento"))() end)
safeBtn(Scripts, "🌪️ Natural Disaster", function() loadstring(game:HttpGet("https://pastebin.com/raw/Gk5jFVRK"))() end)
safeBtn(Scripts, "🔒 Shift Lock", function() loadstring(game:HttpGet("https://pastebin.com/raw/5Ce3YPsV"))() end)

-- Avatar Changer
safeBtn(Scripts, "🎭 Avatar Changer", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/darkdexv2/universalavatarchanger/main/avatarchanger"))() end)

-- Pegador de Interativos
safeBtn(Scripts, "📡 Pegador de Interativos", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/negbejhnhxuhgwi-a11y/ProximityPrompt-V10/main/script.lua"))() end)

-- Anotador
safeBtn(Scripts, "📝 Anotador", function()
    local Players2 = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local player = Players2.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local SAVE_FILE = "anotacoes_time_stop.txt"
    local notes = {}
    local function loadNotes()
        if writefile and readfile and isfile and isfile(SAVE_FILE) then
            local ok, data = pcall(readfile, SAVE_FILE)
            if ok and data and data ~= "" then
                for line in data:gmatch("[^\n]+") do table.insert(notes, line) end
            end
        end
    end
    loadNotes()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NotesGui"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 50, 0, 50)
    toggleBtn.Position = UDim2.new(1, -70, 1, -70)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    toggleBtn.Text = "✉"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 26
    toggleBtn.Parent = screenGui
    local tc = Instance.new("UICorner"); tc.CornerRadius = UDim.new(0, 12); tc.Parent = toggleBtn
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 340, 0, 420)
    panel.Position = UDim2.new(0.5, -170, 0.5, -210)
    panel.BackgroundColor3 = Color3.fromRGB(28, 28, 42)
    panel.BorderSizePixel = 0
    panel.Active = true
    panel.Draggable = true
    panel.Visible = false
    panel.Parent = screenGui
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 12); pc.Parent = panel
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "Anotações"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = panel
    local input = Instance.new("TextBox")
    input.Size = UDim2.new(1, -30, 0, 38)
    input.Position = UDim2.new(0, 15, 0, 45)
    input.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
    input.TextColor3 = Color3.fromRGB(255, 255, 255)
    input.PlaceholderText = "Digite uma anotação..."
    input.PlaceholderColor3 = Color3.fromRGB(100, 100, 120)
    input.Font = Enum.Font.Gotham
    input.TextSize = 14
    input.ClearTextOnFocus = false
    input.Parent = panel
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(0, 6); ic.Parent = input
    local addBtn = Instance.new("TextButton")
    addBtn.Size = UDim2.new(0, 100, 0, 36)
    addBtn.Position = UDim2.new(0, 15, 0, 90)
    addBtn.BackgroundColor3 = Color3.fromRGB(60, 130, 220)
    addBtn.Text = "Adicionar"
    addBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    addBtn.Font = Enum.Font.GothamBold
    addBtn.TextSize = 13
    addBtn.Parent = panel
    local ac = Instance.new("UICorner"); ac.CornerRadius = UDim.new(0, 8); ac.Parent = addBtn
    local saveBtn = Instance.new("TextButton")
    saveBtn.Size = UDim2.new(0, 100, 0, 36)
    saveBtn.Position = UDim2.new(0, 120, 0, 90)
    saveBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 80)
    saveBtn.Text = "Salvar"
    saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    saveBtn.Font = Enum.Font.GothamBold
    saveBtn.TextSize = 13
    saveBtn.Parent = panel
    local svc = Instance.new("UICorner"); svc.CornerRadius = UDim.new(0, 8); svc.Parent = saveBtn
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -30, 0, 20)
    status.Position = UDim2.new(0, 15, 0, 132)
    status.BackgroundTransparency = 1
    status.Text = ""
    status.TextColor3 = Color3.fromRGB(150, 150, 170)
    status.Font = Enum.Font.Gotham
    status.TextSize = 11
    status.Parent = panel
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -30, 1, -200)
    scroll.Position = UDim2.new(0, 15, 0, 160)
    scroll.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 6
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    scroll.Parent = panel
    local sc = Instance.new("UICorner"); sc.CornerRadius = UDim.new(0, 6); sc.Parent = scroll
    local listLayout = Instance.new("UIListLayout")
    listLayout.Padding = UDim.new(0, 4)
    listLayout.Parent = scroll
    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 4)
    padding.PaddingLeft = UDim.new(0, 4)
    padding.PaddingRight = UDim.new(0, 4)
    padding.Parent = scroll
    local function refreshList()
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("Frame") then child:Destroy() end
        end
        for i, text in ipairs(notes) do
            local item = Instance.new("Frame")
            item.Size = UDim2.new(1, -8, 0, 36)
            item.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
            item.BorderSizePixel = 0
            item.Parent = scroll
            local icorner = Instance.new("UICorner"); icorner.CornerRadius = UDim.new(0, 6); icorner.Parent = item
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -50, 1, 0)
            label.Position = UDim2.new(0, 8, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = text
            label.TextColor3 = Color3.fromRGB(230, 230, 240)
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Font = Enum.Font.Gotham
            label.TextSize = 13
            label.TextTruncate = Enum.TextTruncate.AtEnd
            label.Parent = item
            local del = Instance.new("TextButton")
            del.Size = UDim2.new(0, 30, 0, 30)
            del.Position = UDim2.new(1, -35, 0.5, -15)
            del.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
            del.Text = "X"
            del.TextColor3 = Color3.fromRGB(255, 255, 255)
            del.Font = Enum.Font.GothamBold
            del.TextSize = 13
            del.Parent = item
            local dc = Instance.new("UICorner"); dc.CornerRadius = UDim.new(0, 6); dc.Parent = del
            del.MouseButton1Click:Connect(function() table.remove(notes, i); refreshList() end)
        end
    end
    local function saveNotes()
        if writefile then
            local ok, err = pcall(function() writefile(SAVE_FILE, table.concat(notes, "\n")) end)
            if ok then
                status.Text = "Salvo com sucesso."
                status.TextColor3 = Color3.fromRGB(100, 255, 150)
            else
                status.Text = "Erro ao salvar: " .. tostring(err)
                status.TextColor3 = Color3.fromRGB(255, 100, 100)
            end
        else
            status.Text = "Executor sem writefile. Não salvou."
            status.TextColor3 = Color3.fromRGB(255, 200, 100)
        end
    end
    addBtn.MouseButton1Click:Connect(function()
        local t = input.Text
        if t and t ~= "" then
            table.insert(notes, t)
            input.Text = ""
            refreshList()
            status.Text = "Anotação adicionada."
            status.TextColor3 = Color3.fromRGB(150, 150, 170)
        end
    end)
    saveBtn.MouseButton1Click:Connect(saveNotes)
    local dragging = false
    local dragStart = nil
    local startPos = nil
    local moved = false
    toggleBtn.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = inp.Position
            startPos = toggleBtn.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            if math.abs(delta.X) > 3 or math.abs(delta.Y) > 3 then moved = true end
            toggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    toggleBtn.MouseButton1Click:Connect(function()
        if not moved then panel.Visible = not panel.Visible end
    end)
    UserInputService.InputBegan:Connect(function(inp, processed)
        if not processed and inp.KeyCode == Enum.KeyCode.RightControl then
            screenGui.Enabled = not screenGui.Enabled
        end
    end)
    refreshList()
end)

-- Trend Player
safeBtn(Scripts, "🎵 Trend Player", function()
    local Players2 = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local SoundService = game:GetService("SoundService")
    local player = Players2.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local currentSound = nil
    local currentTrack = nil
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "TrendPlayerGui"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = playerGui
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 340, 0, 400)
    mainFrame.Position = UDim2.new(0.5, -170, 0.5, -200)
    mainFrame.BackgroundColor3 = Color3.fromRGB(28, 28, 42)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    mainFrame.Draggable = true
    mainFrame.Parent = screenGui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = mainFrame
    local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(90, 90, 130); stroke.Thickness = 1; stroke.Parent = mainFrame
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 45)
    title.BackgroundTransparency = 1
    title.Text = "🎵 Trend Player"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20
    title.Parent = mainFrame
    local soundLabel = Instance.new("TextLabel")
    soundLabel.Size = UDim2.new(1, -30, 0, 18)
    soundLabel.Position = UDim2.new(0, 15, 0, 50)
    soundLabel.BackgroundTransparency = 1
    soundLabel.Text = "🎧 ID da Música"
    soundLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
    soundLabel.TextXAlignment = Enum.TextXAlignment.Left
    soundLabel.Font = Enum.Font.Gotham
    soundLabel.TextSize = 12
    soundLabel.Parent = mainFrame
    local soundInput = Instance.new("TextBox")
    soundInput.Size = UDim2.new(1, -30, 0, 38)
    soundInput.Position = UDim2.new(0, 15, 0, 70)
    soundInput.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
    soundInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    soundInput.PlaceholderText = "Ex: 9046327934"
    soundInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 120)
    soundInput.Font = Enum.Font.Gotham
    soundInput.TextSize = 14
    soundInput.ClearTextOnFocus = false
    soundInput.Parent = mainFrame
    local sc1 = Instance.new("UICorner"); sc1.CornerRadius = UDim.new(0, 6); sc1.Parent = soundInput
    local emoteLabel = Instance.new("TextLabel")
    emoteLabel.Size = UDim2.new(1, -30, 0, 18)
    emoteLabel.Position = UDim2.new(0, 15, 0, 118)
    emoteLabel.BackgroundTransparency = 1
    emoteLabel.Text = "🕺 ID do Emote"
    emoteLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
    emoteLabel.TextXAlignment = Enum.TextXAlignment.Left
    emoteLabel.Font = Enum.Font.Gotham
    emoteLabel.TextSize = 12
    emoteLabel.Parent = mainFrame
    local emoteInput = Instance.new("TextBox")
    emoteInput.Size = UDim2.new(1, -30, 0, 38)
    emoteInput.Position = UDim2.new(0, 15, 0, 138)
    emoteInput.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
    emoteInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    emoteInput.PlaceholderText = "Ex: 3360692915"
    emoteInput.PlaceholderColor3 = Color3.fromRGB(100, 100, 120)
    emoteInput.Font = Enum.Font.Gotham
    emoteInput.TextSize = 14
    emoteInput.ClearTextOnFocus = false
    emoteInput.Parent = mainFrame
    local sc2 = Instance.new("UICorner"); sc2.CornerRadius = UDim.new(0, 6); sc2.Parent = emoteInput
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(1, -30, 0, 22)
    statusLabel.Position = UDim2.new(0, 15, 0, 185)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = "Aguardando..."
    statusLabel.TextColor3 = Color3.fromRGB(150, 150, 170)
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextSize = 12
    statusLabel.Parent = mainFrame
    local function setStatus(msg, color)
        statusLabel.Text = msg
        statusLabel.TextColor3 = color or Color3.fromRGB(150, 150, 170)
    end
    local function playSound()
        local id = soundInput.Text:match("%d+")
        if not id then setStatus("⚠️ Digite um ID de som válido", Color3.fromRGB(255, 200, 100)); return end
        if currentSound then currentSound:Destroy(); currentSound = nil end
        currentSound = Instance.new("Sound")
        currentSound.SoundId = "rbxassetid://" .. id
        currentSound.Volume = 1
        currentSound.Parent = SoundService
        currentSound:Play()
        setStatus("🎵 Tocando som (ID: " .. id .. ")", Color3.fromRGB(100, 255, 150))
    end
    local function stopSound()
        if currentSound then currentSound:Stop(); currentSound:Destroy(); currentSound = nil; setStatus("⏹ Som parado", Color3.fromRGB(200, 200, 200)) end
    end
    local function playEmote()
        local id = emoteInput.Text:match("%d+")
        if not id then setStatus("⚠️ Digite um ID de emote válido", Color3.fromRGB(255, 200, 100)); return end
        local character = player.Character
        if not character then setStatus("⚠️ Personagem não encontrado", Color3.fromRGB(255, 100, 100)); return end
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local animator = humanoid and humanoid:FindFirstChildOfClass("Animator")
        if not animator then setStatus("⚠️ Animator não encontrado", Color3.fromRGB(255, 100, 100)); return end
        if currentTrack then currentTrack:Stop(); currentTrack = nil end
        local animation = Instance.new("Animation")
        animation.AnimationId = "rbxassetid://" .. id
        currentTrack = animator:LoadAnimation(animation)
        currentTrack.Looped = true
        currentTrack:Play()
        setStatus("🕺 Emote ativo (ID: " .. id .. ")", Color3.fromRGB(255, 200, 100))
    end
    local function stopEmote()
        if currentTrack then currentTrack:Stop(); currentTrack = nil end
        setStatus("⏹ Emote parado", Color3.fromRGB(200, 200, 200))
    end
    local function makeButton(text, pos, size, color, parent)
        local btn = Instance.new("TextButton")
        btn.Size = size
        btn.Position = pos
        btn.BackgroundColor3 = color
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 14
        btn.Parent = parent
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 8); c.Parent = btn
        return btn
    end
    local btnMusic = makeButton("🎵 Música", UDim2.new(0, 15, 0, 215), UDim2.new(0.5, -20, 0, 40), Color3.fromRGB(60, 130, 220), mainFrame)
    btnMusic.MouseButton1Click:Connect(function()
        if currentSound and currentSound.IsPlaying then stopSound() else playSound() end
    end)
    local btnEmote = makeButton("🕺 Emote", UDim2.new(0.5, 5, 0, 215), UDim2.new(0.5, -20, 0, 40), Color3.fromRGB(220, 100, 100), mainFrame)
    btnEmote.MouseButton1Click:Connect(function()
        if currentTrack and currentTrack.IsPlaying then stopEmote() else playEmote() end
    end)
    local btnBoth = makeButton("✨ Tocar os Dois", UDim2.new(0, 15, 0, 265), UDim2.new(1, -30, 0, 45), Color3.fromRGB(160, 80, 220), mainFrame)
    btnBoth.MouseButton1Click:Connect(function()
        local anyPlaying = (currentSound and currentSound.IsPlaying) or (currentTrack and currentTrack.IsPlaying)
        if anyPlaying then stopSound(); stopEmote(); setStatus("⏹ Tudo parado", Color3.fromRGB(200, 200, 200)) else playSound(); playEmote() end
    end)
    local btnStop = makeButton("⏹ Parar Tudo", UDim2.new(0, 15, 0, 320), UDim2.new(1, -30, 0, 38), Color3.fromRGB(60, 60, 75), mainFrame)
    btnStop.TextSize = 13
    btnStop.MouseButton1Click:Connect(function() stopSound(); stopEmote(); setStatus("⏹ Tudo parado", Color3.fromRGB(200, 200, 200)) end)
    UserInputService.InputBegan:Connect(function(input, processed)
        if not processed and input.KeyCode == Enum.KeyCode.RightControl then
            screenGui.Enabled = not screenGui.Enabled
        end
    end)
    setStatus("Pronto! Cole os IDs e use os botões.", Color3.fromRGB(100, 255, 150))
end)

-- Limpar Scripts
safeBtn(Scripts, "🧹 Limpar Scripts (só scripts, não o menu)", function()
    local removidos = 0
    local coreGui = game:GetService("CoreGui")
    local meusNomes = {
        ["Rayfield"] = true, ["RayfieldUI"] = true, ["RayfieldNotify"] = true,
        ["RayfieldKeySystem"] = true, ["NotorusClock"] = true, ["NotorusVelBtn"] = true,
    }
    local palavrasRoblox = {"touch", "control", "chat", "list", "backpack", "roblox", "topbar", "settings", "menu", "screen"}
    for _, gui in ipairs(coreGui:GetChildren()) do
        if gui:IsA("ScreenGui") then
            local nome = gui.Name
            local nomeLower = nome:lower()
            local remover = true
            if meusNomes[nome] then remover = false end
            if remover then
                pcall(function() if gui:GetAttribute("Notorus_Protected") == true then remover = false end end)
            end
            if remover then
                for _, palavra in ipairs(palavrasRoblox) do
                    if nomeLower:find(palavra) then remover = false; break end
                end
            end
            if remover then pcall(function() gui:Destroy() end); removidos = removidos + 1 end
        end
    end
    Window:Notify({ title = "Limpar Scripts", content = "Removidos "..removidos.." scripts. Menu, relógio e botões do Roblox intactos.", duration = 4 })
end)

-- Reentrar
safeBtn(Scripts, "🚪 Reentrar (Mesmo Servidor)", function()
    Window:Notify({title="Rejoin", content="Reconectando ao mesmo servidor em 3 segundos...", duration=3})
    task.wait(3)
    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
end)

-- ===================== MÚSICA =====================
local Music = Window:CreateTab({ name = "Música", icon = 0 })
Music:CreateInput({
    name = "ID da Música",
    placeholderText = "83707813531588",
    removeTextAfterFocusLost = false,
    flag = "MusicID",
    callback = function(t) _G.MusicID = t end
})
_G.CurrentSound = nil
Music:CreateSlider({
    name = "Volume",
    range = {0, 10},
    increment = 1,
    suffix = "vol",
    value = 5,
    flag = "MusicVolume",
    callback = function(Value)
        if _G.CurrentSound then _G.CurrentSound.Volume = Value end
    end
})
safeBtn(Music, "🎵 Tocar", function()
    local id = _G.MusicID or "83707813531588"
    if _G.CurrentSound then _G.CurrentSound:Destroy() end
    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://" .. id
    s.Volume = 5
    s.Looped = true
    s.Parent = workspace
    s:Play()
    _G.CurrentSound = s
end)
safeBtn(Music, "⏹️ Parar", function()
    if _G.CurrentSound then _G.CurrentSound:Destroy(); _G.CurrentSound = nil end
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("Sound") then v:Stop(); v:Destroy() end
    end
end)

-- ===================== RELÓGIO =====================
local ClockGui = Instance.new("ScreenGui")
ClockGui.Name = "NotorusClock"
ClockGui.Parent = game:GetService("CoreGui")
ClockGui.ResetOnSpawn = false
ClockGui:SetAttribute("Notorus_Protected", true)
local ClockFrame = Instance.new("Frame")
ClockFrame.Size = UDim2.new(0, 80, 0, 30)
ClockFrame.Position = UDim2.new(1, -90, 0, 10)
ClockFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
ClockFrame.BackgroundTransparency = 0.2
ClockFrame.BorderSizePixel = 0
ClockFrame.Parent = ClockGui
local ClockCorner = Instance.new("UICorner"); ClockCorner.CornerRadius = UDim.new(0, 6); ClockCorner.Parent = ClockFrame
local ClockLabel = Instance.new("TextLabel")
ClockLabel.Size = UDim2.new(1, 0, 1, 0)
ClockLabel.BackgroundTransparency = 1
ClockLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
ClockLabel.Font = Enum.Font.GothamBold
ClockLabel.TextSize = 15
ClockLabel.Text = "00:00"
ClockLabel.Parent = ClockFrame
task.spawn(function()
    while ClockGui.Parent do
        local t = os.date("*t")
        ClockLabel.Text = string.format("%02d:%02d", t.hour, t.min)
        task.wait(1)
    end
end)

Window:Notify({ title="Notorus Hub", content="Menu v3.0 carregado!", duration=5 })
