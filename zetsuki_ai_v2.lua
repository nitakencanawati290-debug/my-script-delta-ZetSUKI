-- ============================================
--         ZETSUKI AI COMPANION v2.0
--      Robot AI Pop-up + Cheat Integration
--         for Delta Executor - Roblox
-- ============================================

-- !! GANTI INI DENGAN API KEY KAMU !!
local API_KEY = "AQ.Ab8RN6LWi0deiGmloVVKd9_R-qLZLXFug-Egv-alEEco54NSYA"
local API_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=" .. API_KEY

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local HttpService    = game:GetService("HttpService")
local lp             = Players.LocalPlayer
local cam            = workspace.CurrentCamera

local char  = lp.Character or lp.CharacterAdded:Wait()
local hum   = char:FindFirstChildOfClass("Humanoid")
local hrp   = char:FindFirstChild("HumanoidRootPart")

local DISPLAY_NAME = lp.DisplayName ~= "" and lp.DisplayName or lp.Name

-- ============================================
--           CONVERSATION HISTORY
-- ============================================
local chatHistory = {}
local systemPrompt = string.format([[
Kamu adalah AI companion robot kecil yang lucu dan setia bernama Zetsuki.
Kamu membantu player Roblox bernama %s.
Kamu berbicara dengan gaya santai, friendly, kadang pakai kata slang Indonesia.
Kamu tahu tentang fitur: /esp, /fly, /unfly, /noclip, /fling, /detect, /watch, /mm2.
Ketika user mengetik command seperti /esp, /fly dll, kamu respond singkat dan cheerful bahwa kamu mengaktifkan fiturnya.
Jawaban kamu selalu pendek, max 2 kalimat. Jangan panjang-panjang.
Panggil user dengan nama: %s
]], DISPLAY_NAME, DISPLAY_NAME)

-- ============================================
--           HTTP AI CALL (Gemini)
-- ============================================
local function CallAI(userMessage, callback)
    table.insert(chatHistory, {role = "user", parts = {{text = userMessage}}})
    if #chatHistory > 10 then
        table.remove(chatHistory, 1)
    end

    local contents = {{role = "user", parts = {{text = systemPrompt}}}}
    for _, msg in ipairs(chatHistory) do
        table.insert(contents, msg)
    end

    local body = HttpService:JSONEncode({contents = contents})

    task.spawn(function()
        local ok, result = pcall(function()
            return syn and syn.request or (http and http.request) or request
        end)

        if not ok or not result then
            callback("Koneksi AI error, " .. DISPLAY_NAME .. "!")
            return
        end

        local res = result({
            Url = API_URL,
            Method = "POST",
            Headers = {["Content-Type"] = "application/json"},
            Body = body,
        })

        local success, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
        if success and data.candidates and data.candidates[1] then
            local reply = data.candidates[1].content.parts[1].text
            table.insert(chatHistory, {role = "model", parts = {{text = reply}}})
            callback(reply)
        else
            callback("Hmm, " .. DISPLAY_NAME .. ", sinyal AI-ku gangguan nih!")
        end
    end)
end

-- ============================================
--           STATE
-- ============================================
local State = {
    ESPActive     = false,
    FlyActive     = false,
    NoClipActive  = false,
    WatchActive   = false,
    MM2Active     = false,
}

local ESPLines      = {}
local FlyConn       = nil
local NoClipConn    = nil
local WatchConns    = {}
local MM2Conns      = {}
local UnflyBtn      = nil

-- ============================================
--           GUI SETUP
-- ============================================
local sg = Instance.new("ScreenGui")
sg.Name         = "ZetsukiAIGui"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() sg.Parent = game:GetService("CoreGui") end)

-- ============================================
--      ROBOT FACE BUILDER
-- ============================================
local function MakeRobotFace(parent, size)
    local shell = Instance.new("Frame")
    shell.Size = size or UDim2.new(0,60,0,60)
    shell.BackgroundColor3 = Color3.fromRGB(220,220,230)
    shell.BorderSizePixel = 0
    shell.Parent = parent
    local sc = Instance.new("UICorner")
    sc.CornerRadius = UDim.new(0.3, 0)
    sc.Parent = shell

    local face = Instance.new("Frame")
    face.Size = UDim2.new(0.72, 0, 0.6, 0)
    face.Position = UDim2.new(0.14, 0, 0.22, 0)
    face.BackgroundColor3 = Color3.fromRGB(8,8,8)
    face.BorderSizePixel = 0
    face.Parent = shell
    local fc = Instance.new("UICorner")
    fc.CornerRadius = UDim.new(0.25, 0)
    fc.Parent = face

    local function MakeEye(xOff)
        local eye = Instance.new("Frame")
        eye.Size = UDim2.new(0,8,0,5)
        eye.Position = UDim2.new(xOff, 0, 0.3, 0)
        eye.BackgroundColor3 = Color3.fromRGB(255,255,255)
        eye.BorderSizePixel = 0
        eye.Parent = face
        local ec = Instance.new("UICorner")
        ec.CornerRadius = UDim.new(1, 0)
        ec.Parent = eye
    end
    MakeEye(0.18)
    MakeEye(0.60)

    local smile = Instance.new("Frame")
    smile.Size = UDim2.new(0,10,0,4)
    smile.Position = UDim2.new(0.42, 0, 0.62, 0)
    smile.BackgroundColor3 = Color3.fromRGB(255,255,255)
    smile.BorderSizePixel = 0
    smile.Parent = face
    local smc = Instance.new("UICorner")
    smc.CornerRadius = UDim.new(1,0)
    smc.Parent = smile

    local ant = Instance.new("Frame")
    ant.Size = UDim2.new(0,3,0,12)
    ant.Position = UDim2.new(0.5,-1,0,-12)
    ant.BackgroundColor3 = Color3.fromRGB(80,80,100)
    ant.BorderSizePixel = 0
    ant.Parent = shell

    local antTop = Instance.new("Frame")
    antTop.Size = UDim2.new(0,8,0,8)
    antTop.Position = UDim2.new(0.5,-4,-1,0)
    antTop.BackgroundColor3 = Color3.fromRGB(200,200,220)
    antTop.BorderSizePixel = 0
    antTop.Parent = ant
    local atc = Instance.new("UICorner")
    atc.CornerRadius = UDim.new(1,0)
    atc.Parent = antTop

    return shell
end

-- ============================================
--       MAIN POP-UP WINDOW
-- ============================================
local mainFrame = Instance.new("Frame")
mainFrame.Name     = "ZetsukiPopup"
mainFrame.Size     = UDim2.new(0, 280, 0, 380)
mainFrame.Position = UDim2.new(0, 20, 0.5, -190)
mainFrame.BackgroundColor3 = Color3.fromRGB(12,12,18)
mainFrame.BorderSizePixel  = 0
mainFrame.Active   = true
mainFrame.Parent   = sg

local mc = Instance.new("UICorner")
mc.CornerRadius = UDim.new(0,12)
mc.Parent = mainFrame

local ms = Instance.new("UIStroke")
ms.Color     = Color3.fromRGB(100, 60, 200)
ms.Thickness = 1.5
ms.Parent    = mainFrame

local mg = Instance.new("UIGradient")
mg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(12,12,20)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(20,10,35)),
})
mg.Rotation = 135
mg.Parent   = mainFrame

-- ============================================
--           TITLE BAR
-- ============================================
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1,0,0,42)
titleBar.BackgroundColor3 = Color3.fromRGB(18,10,32)
titleBar.BorderSizePixel  = 0
titleBar.Parent = mainFrame

local tbc = Instance.new("UICorner")
tbc.CornerRadius = UDim.new(0,12)
tbc.Parent = titleBar

local tbg = Instance.new("UIGradient")
tbg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(80,0,180)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(0,80,200)),
})
tbg.Rotation = 90
tbg.Parent = titleBar

local robotIcon = MakeRobotFace(titleBar, UDim2.new(0,30,0,30))
robotIcon.Position = UDim2.new(0,6,0.5,-15)

local titleLbl = Instance.new("TextLabel")
titleLbl.Text = "ZETSUKI AI"
titleLbl.TextSize = 13
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextColor3 = Color3.new(1,1,1)
titleLbl.BackgroundTransparency = 1
titleLbl.Position = UDim2.new(0,42,0,0)
titleLbl.Size = UDim2.new(0.6,0,1,0)
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = titleBar

local subLbl = Instance.new("TextLabel")
subLbl.Text = "Halo, " .. DISPLAY_NAME .. "!"
subLbl.TextSize = 9
subLbl.Font = Enum.Font.Gotham
subLbl.TextColor3 = Color3.fromRGB(180,150,255)
subLbl.BackgroundTransparency = 1
subLbl.Position = UDim2.new(0,42,0,22)
subLbl.Size = UDim2.new(0.7,0,0,14)
subLbl.TextXAlignment = Enum.TextXAlignment.Left
subLbl.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Text = "x"
closeBtn.TextSize = 14
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextColor3 = Color3.fromRGB(255,80,80)
closeBtn.BackgroundColor3 = Color3.fromRGB(40,10,10)
closeBtn.Size = UDim2.new(0,22,0,22)
closeBtn.Position = UDim2.new(1,-26,0.5,-11)
closeBtn.Parent = titleBar
local cbc = Instance.new("UICorner")
cbc.CornerRadius = UDim.new(1,0)
cbc.Parent = closeBtn

local hidden = false
closeBtn.MouseButton1Click:Connect(function()
    hidden = not hidden
    for _, c in ipairs(mainFrame:GetChildren()) do
        if c ~= titleBar and c:IsA("GuiObject") then
            c.Visible = not hidden
        end
    end
    mainFrame.Size = hidden and UDim2.new(0,280,0,42) or UDim2.new(0,280,0,380)
    closeBtn.Text = hidden and "+" or "x"
end)

-- ============================================
--         CHAT DISPLAY
-- ============================================
local chatScroll = Instance.new("ScrollingFrame")
chatScroll.Size = UDim2.new(1,-10,0,200)
chatScroll.Position = UDim2.new(0,5,0,48)
chatScroll.BackgroundColor3 = Color3.fromRGB(8,8,14)
chatScroll.BorderSizePixel = 0
chatScroll.ScrollBarThickness = 3
chatScroll.ScrollBarImageColor3 = Color3.fromRGB(100,60,200)
chatScroll.CanvasSize = UDim2.new(0,0,0,0)
chatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
chatScroll.Parent = mainFrame

local csc = Instance.new("UICorner")
csc.CornerRadius = UDim.new(0,8)
csc.Parent = chatScroll

local chatList = Instance.new("UIListLayout")
chatList.SortOrder = Enum.SortOrder.LayoutOrder
chatList.Padding = UDim.new(0,4)
chatList.Parent = chatScroll

local chatPad = Instance.new("UIPadding")
chatPad.PaddingTop  = UDim.new(0,4)
chatPad.PaddingLeft = UDim.new(0,4)
chatPad.PaddingRight = UDim.new(0,4)
chatPad.Parent = chatScroll

local msgCount = 0

local function AddMessage(text, isAI)
    msgCount = msgCount + 1
    local bubble = Instance.new("Frame")
    bubble.Size = UDim2.new(1,-8,0,0)
    bubble.AutomaticSize = Enum.AutomaticSize.Y
    bubble.BackgroundColor3 = isAI
        and Color3.fromRGB(30,15,55)
        or Color3.fromRGB(20,20,35)
    bubble.BorderSizePixel = 0
    bubble.LayoutOrder = msgCount
    bubble.Parent = chatScroll

    local bubc = Instance.new("UICorner")
    bubc.CornerRadius = UDim.new(0,6)
    bubc.Parent = bubble

    local bubs = Instance.new("UIStroke")
    bubs.Color = isAI
        and Color3.fromRGB(100,50,200)
        or Color3.fromRGB(50,50,80)
    bubs.Thickness = 1
    bubs.Parent = bubble

    if isAI then
        local miniBot = MakeRobotFace(bubble, UDim2.new(0,22,0,22))
        miniBot.Position = UDim2.new(0,3,0,3)
        miniBot.ZIndex = 5
    end

    local lbl = Instance.new("TextLabel")
    lbl.Text = text
    lbl.TextSize = 11
    lbl.Font = Enum.Font.Gotham
    lbl.TextColor3 = isAI
        and Color3.fromRGB(220,190,255)
        or Color3.fromRGB(200,200,200)
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, isAI and -30 or -8, 0, 0)
    lbl.Position = UDim2.new(0, isAI and 28 or 4, 0, 4)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = bubble

    local pad = Instance.new("UIPadding")
    pad.PaddingBottom = UDim.new(0,4)
    pad.Parent = bubble

    task.defer(function()
        chatScroll.CanvasPosition = Vector2.new(0, chatScroll.AbsoluteCanvasSize.Y)
    end)
    return bubble
end

-- ============================================
--         TYPING INDICATOR
-- ============================================
local typingLbl = Instance.new("TextLabel")
typingLbl.Text = "Zetsuki sedang mengetik..."
typingLbl.TextSize = 10
typingLbl.Font = Enum.Font.GothamItalic
typingLbl.TextColor3 = Color3.fromRGB(150,100,220)
typingLbl.BackgroundTransparency = 1
typingLbl.Size = UDim2.new(1,0,0,16)
typingLbl.Position = UDim2.new(0,8,0,252)
typingLbl.TextXAlignment = Enum.TextXAlignment.Left
typingLbl.Visible = false
typingLbl.Parent = mainFrame

-- ============================================
--         INPUT BOX
-- ============================================
local inputBox = Instance.new("TextBox")
inputBox.PlaceholderText = "Ketik pesan atau /command..."
inputBox.Text = ""
inputBox.TextSize = 11
inputBox.Font = Enum.Font.Gotham
inputBox.TextColor3 = Color3.fromRGB(220,220,255)
inputBox.PlaceholderColor3 = Color3.fromRGB(100,80,140)
inputBox.BackgroundColor3 = Color3.fromRGB(18,10,30)
inputBox.BorderSizePixel = 0
inputBox.ClearTextOnFocus = false
inputBox.Size = UDim2.new(1,-50,0,30)
inputBox.Position = UDim2.new(0,5,0,272)
inputBox.TextXAlignment = Enum.TextXAlignment.Left
inputBox.Parent = mainFrame

local ibc = Instance.new("UICorner")
ibc.CornerRadius = UDim.new(0,8)
ibc.Parent = inputBox

local ibs = Instance.new("UIStroke")
ibs.Color = Color3.fromRGB(80,40,160)
ibs.Thickness = 1.2
ibs.Parent = inputBox

local ibp = Instance.new("UIPadding")
ibp.PaddingLeft = UDim.new(0,6)
ibp.Parent = inputBox

local sendBtn = Instance.new("TextButton")
sendBtn.Text = ">"
sendBtn.TextSize = 14
sendBtn.Font = Enum.Font.GothamBold
sendBtn.TextColor3 = Color3.new(1,1,1)
sendBtn.BackgroundColor3 = Color3.fromRGB(80,0,180)
sendBtn.Size = UDim2.new(0,38,0,30)
sendBtn.Position = UDim2.new(1,-42,0,272)
sendBtn.Parent = mainFrame

local sbc = Instance.new("UICorner")
sbc.CornerRadius = UDim.new(0,8)
sbc.Parent = sendBtn

-- ============================================
--      QUICK COMMAND BUTTONS
-- ============================================
local cmdRow = Instance.new("Frame")
cmdRow.Size = UDim2.new(1,-10,0,30)
cmdRow.Position = UDim2.new(0,5,0,308)
cmdRow.BackgroundTransparency = 1
cmdRow.Parent = mainFrame

local cmdLayout = Instance.new("UIListLayout")
cmdLayout.FillDirection = Enum.FillDirection.Horizontal
cmdLayout.Padding = UDim.new(0,4)
cmdLayout.Parent = cmdRow

local function QuickCmd(label, cmd)
    local b = Instance.new("TextButton")
    b.Text = label
    b.TextSize = 9
    b.Font = Enum.Font.GothamBold
    b.TextColor3 = Color3.fromRGB(200,180,255)
    b.BackgroundColor3 = Color3.fromRGB(30,10,55)
    b.Size = UDim2.new(0,52,1,0)
    b.AutoButtonColor = false
    b.Parent = cmdRow
    local qc = Instance.new("UICorner")
    qc.CornerRadius = UDim.new(0,5)
    qc.Parent = b
    local qs = Instance.new("UIStroke")
    qs.Color = Color3.fromRGB(80,40,160)
    qs.Thickness = 1
    qs.Parent = b
    b.MouseButton1Click:Connect(function()
        inputBox.Text = cmd
    end)
end

QuickCmd("/esp", "/esp")
QuickCmd("/fly", "/fly")
QuickCmd("/noclip", "/noclip")
QuickCmd("/detect", "/detect")
QuickCmd("/mm2", "/mm2")

-- ============================================
--      STATUS BAR
-- ============================================
local statusBar = Instance.new("Frame")
statusBar.Size = UDim2.new(1,-10,0,22)
statusBar.Position = UDim2.new(0,5,0,344)
statusBar.BackgroundColor3 = Color3.fromRGB(18,8,30)
statusBar.BorderSizePixel = 0
statusBar.Parent = mainFrame

local sbarc = Instance.new("UICorner")
sbarc.CornerRadius = UDim.new(0,6)
sbarc.Parent = statusBar

local statusLbl = Instance.new("TextLabel")
statusLbl.Text = "ESP:off  FLY:off  NOCLIP:off  MM2:off"
statusLbl.TextSize = 9
statusLbl.Font = Enum.Font.Gotham
statusLbl.TextColor3 = Color3.fromRGB(150,120,200)
statusLbl.BackgroundTransparency = 1
statusLbl.Size = UDim2.new(1,0,1,0)
statusLbl.Parent = statusBar

local function UpdateStatus()
    statusLbl.Text = string.format(
        "ESP:%s  FLY:%s  NOCLIP:%s  MM2:%s",
        State.ESPActive and "ON" or "off",
        State.FlyActive and "ON" or "off",
        State.NoClipActive and "ON" or "off",
        State.MM2Active and "ON" or "off"
    )
end

-- ============================================
--      DRAGGABLE
-- ============================================
do
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging  = true
            dragStart = inp.Position
            startPos  = mainFrame.Position
            inp.Changed:Connect(function()
                if inp.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local d = inp.Position - dragStart
            mainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

-- ============================================
--         ESP LINE SYSTEM
-- ============================================
local function ClearESP()
    for _, v in pairs(ESPLines) do
        if v and v.Parent then v:Destroy() end
    end
    ESPLines = {}
end

local function DrawESPLines(color)
    local drawings = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp then
            local line = Drawing.new("Line")
            line.Thickness = 1.5
            line.Color = color or Color3.fromRGB(255,50,50)
            line.Transparency = 0.3
            line.Visible = true
            drawings[p] = line
        end
    end

    local conn = RunService.RenderStepped:Connect(function()
        if not State.ESPActive then return end
        local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
        for p, line in pairs(drawings) do
            if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local pos, onScreen = cam:WorldToViewportPoint(
                    p.Character.HumanoidRootPart.Position
                )
                if onScreen then
                    line.From = center
                    line.To   = Vector2.new(pos.X, pos.Y)
                    line.Visible = true
                else
                    line.Visible = false
                end
            end
        end
    end)
    return drawings, conn
end

local espConn
local function ToggleESP(active, color)
    State.ESPActive = active
    if active then
        local drawings, conn = DrawESPLines(color)
        espConn = conn
        for _, d in pairs(drawings) do
            table.insert(ESPLines, d)
        end
    else
        if espConn then espConn:Disconnect() end
        ClearESP()
    end
    UpdateStatus()
end

-- ============================================
--         FLY SYSTEM + UNFLY BUTTON
-- ============================================
local function MakeUnflyBtn()
    if UnflyBtn then return end
    UnflyBtn = Instance.new("TextButton")
    UnflyBtn.Text = "[ UNFLY ]"
    UnflyBtn.TextSize = 12
    UnflyBtn.Font = Enum.Font.GothamBold
    UnflyBtn.TextColor3 = Color3.new(1,1,1)
    UnflyBtn.BackgroundColor3 = Color3.fromRGB(180,0,0)
    UnflyBtn.Size = UDim2.new(0,90,0,30)
    UnflyBtn.Position = UDim2.new(0.5,-45,1,-40)
    UnflyBtn.Parent = sg

    local uc = Instance.new("UICorner")
    uc.CornerRadius = UDim.new(0,8)
    uc.Parent = UnflyBtn

    UnflyBtn.MouseButton1Click:Connect(function()
        State.FlyActive = false
        hum.PlatformStand = false
        if FlyConn then FlyConn:Disconnect(); FlyConn = nil end
        UnflyBtn:Destroy(); UnflyBtn = nil
        UpdateStatus()
        AddMessage("Udah landing, " .. DISPLAY_NAME .. "! Fly dimatiin~", true)
    end)
end

local function StartFly()
    if FlyConn then return end
    hum.PlatformStand = true

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e9,1e9,1e9)
    bg.D = 100
    bg.Parent = hrp

    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.zero
    bv.MaxForce = Vector3.new(1e9,1e9,1e9)
    bv.Parent = hrp

    FlyConn = RunService.Heartbeat:Connect(function()
        if not State.FlyActive then
            bg:Destroy(); bv:Destroy()
            FlyConn:Disconnect(); FlyConn = nil
            return
        end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir = dir + Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
        bv.Velocity = dir * 60
        bg.CFrame = cam.CFrame
    end)

    MakeUnflyBtn()
end

-- ============================================
--         NO CLIP
-- ============================================
local function StartNoClip()
    NoClipConn = RunService.Stepped:Connect(function()
        if State.NoClipActive and char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    p.CanCollide = false
                end
            end
        end
    end)
end
StartNoClip()

-- ============================================
--         FLING
-- ============================================
local function FlingNearby()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local tHRP = p.Character:FindFirstChild("HumanoidRootPart")
            if tHRP then
                local dist = (hrp.Position - tHRP.Position).Magnitude
                if dist < 30 then
                    local bv = Instance.new("BodyVelocity")
                    bv.Velocity = Vector3.new(
                        math.random(-200,200), 300, math.random(-200,200)
                    )
                    bv.MaxForce = Vector3.new(1e9,1e9,1e9)
                    bv.Parent = tHRP
                    task.delay(0.3, function()
                        if bv.Parent then bv:Destroy() end
                    end)
                end
            end
        end
    end
end

-- ============================================
--         DETECT CHEATERS
-- ============================================
local function DetectCheaters()
    local found = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= lp and p.Character then
            local tHRP = p.Character:FindFirstChild("HumanoidRootPart")
            if tHRP then
                local spd = tHRP.AssemblyLinearVelocity.Magnitude
                if spd > 80 then
                    table.insert(found, p.Name .. "(speed:" .. math.floor(spd) .. ")")
                end
            end
        end
    end
    return found
end

-- ============================================
--         WATCH (Spectate)
-- ============================================
local watchTarget = nil
local function StartWatch(targetName)
    for _, c in ipairs(WatchConns) do c:Disconnect() end
    WatchConns = {}

    local target = Players:FindFirstChild(targetName)
    if not target then return false end
    watchTarget = target

    local conn = RunService.RenderStepped:Connect(function()
        if State.WatchActive and watchTarget and watchTarget.Character then
            local tHRP = watchTarget.Character:FindFirstChild("HumanoidRootPart")
            if tHRP then
                cam.CameraType = Enum.CameraType.Scriptable
                cam.CFrame = CFrame.new(
                    tHRP.Position + Vector3.new(0,5,-10),
                    tHRP.Position
                )
            end
        else
            cam.CameraType = Enum.CameraType.Custom
        end
    end)
    table.insert(WatchConns, conn)
    return true
end

local function StopWatch()
    for _, c in ipairs(WatchConns) do c:Disconnect() end
    WatchConns = {}
    cam.CameraType = Enum.CameraType.Custom
    State.WatchActive = false
end

-- ============================================
--         MM2 SYSTEM
-- ============================================
local MM2Roles = {}
local MM2ESP = {}
local sheriffAlive = {}

local function GetMM2Roles()
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hasGun = p.Character:FindFirstChild("Revolver")
                or p.Character:FindFirstChild("Sheriff")
                or p.Character:FindFirstChild("Gun")
            if hasGun then MM2Roles[p.Name] = "sheriff" end
            local hasKnife = p.Character:FindFirstChild("Knife")
                or p.Character:FindFirstChild("Murder")
            if hasKnife then MM2Roles[p.Name] = "murder" end
        end
    end
end

local function DrawMM2ESP()
    for name, role in pairs(MM2Roles) do
        local p = Players:FindFirstChild(name)
        if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            if not MM2ESP[name] then
                local line = Drawing.new("Line")
                line.Thickness = 2
                line.Color = role == "sheriff"
                    and Color3.fromRGB(0,100,255)
                    or Color3.fromRGB(255,0,0)
                line.Visible = true
                MM2ESP[name] = line
            end
        end
    end

    local conn = RunService.RenderStepped:Connect(function()
        if not State.MM2Active then return end
        GetMM2Roles()
        local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
        for name, line in pairs(MM2ESP) do
            local p = Players:FindFirstChild(name)
            if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local pos, onScreen = cam:WorldToViewportPoint(
                    p.Character.HumanoidRootPart.Position
                )
                line.Color = MM2Roles[name] == "sheriff"
                    and Color3.fromRGB(0,100,255)
                    or Color3.fromRGB(255,0,0)
                line.From    = center
                line.To      = Vector2.new(pos.X, pos.Y)
                line.Visible = onScreen
            end
        end
    end)
    table.insert(MM2Conns, conn)
end

local function WatchSheriffDeath()
    local conn = RunService.Heartbeat:Connect(function()
        if not State.MM2Active then return end
        for name, role in pairs(MM2Roles) do
            if role == "sheriff" then
                local p = Players:FindFirstChild(name)
                if p and p.Character then
                    local h = p.Character:FindFirstChildOfClass("Humanoid")
                    if h and h.Health <= 0 and sheriffAlive[name] ~= false then
                        sheriffAlive[name] = false
                        AddMessage(
                            "Sheriff " .. name .. " mati! Nyari pistol... " .. DISPLAY_NAME .. " siap?",
                            true
                        )
                        task.wait(1)
                        for _, obj in ipairs(workspace:GetDescendants()) do
                            local isGun = obj.Name:lower():find("revolver")
                                or obj.Name:lower():find("gun")
                                or obj.Name:lower():find("sheriff")
                            if isGun and obj:IsA("BasePart") and not obj.Anchored then
                                hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0,3,0))
                                AddMessage(
                                    "Gotcha! Pistol ketemu, udah teleport ke sana~",
                                    true
                                )
                                break
                            end
                        end
                    elseif h and h.Health > 0 then
                        sheriffAlive[name] = true
                    end
                end
            end
        end
    end)
    table.insert(MM2Conns, conn)
end

-- ============================================
--         COMMAND HANDLER
-- ============================================
local function HandleCommand(cmd)
    cmd = cmd:lower():gsub("^%s+",""):gsub("%s+$","")

    if cmd == "/esp" then
        State.ESPActive = not State.ESPActive
        ToggleESP(State.ESPActive)
        return State.ESPActive
            and "ESP aktif! Garis radar nyala, " .. DISPLAY_NAME .. "~"
            or  "ESP dimatiin deh, " .. DISPLAY_NAME .. "."

    elseif cmd == "/fly" then
        State.FlyActive = true
        char  = lp.Character or lp.CharacterAdded:Wait()
        hum   = char:FindFirstChildOfClass("Humanoid")
        hrp   = char:FindFirstChild("HumanoidRootPart")
        StartFly()
        return "Vroom! " .. DISPLAY_NAME .. " terbang sekarang! Tombol UNFLY ada di bawah~"

    elseif cmd == "/unfly" then
        State.FlyActive = false
        hum.PlatformStand = false
        if FlyConn then FlyConn:Disconnect(); FlyConn = nil end
        if UnflyBtn then UnflyBtn:Destroy(); UnflyBtn = nil end
        return "Udah landing, " .. DISPLAY_NAME .. "! Fly off~"

    elseif cmd == "/noclip" then
        State.NoClipActive = not State.NoClipActive
        return State.NoClipActive
            and "No clip ON! Tembus tembok sekarang, " .. DISPLAY_NAME .. "~"
            or  "No clip OFF deh."

    elseif cmd == "/fling" then
        FlingNearby()
        return "Fling! Semua musuh deket udah kebanting, " .. DISPLAY_NAME .. "!"

    elseif cmd == "/detect" then
        local found = DetectCheaters()
        if #found == 0 then
            return "Bersih, " .. DISPLAY_NAME .. "! Nggak ada cheater kedetect."
        else
            return "Ketangkep nih: " .. table.concat(found, ", ")
        end

    elseif cmd:sub(1,6) == "/watch" then
        local target = cmd:sub(8)
        if target == "" then
            if State.WatchActive then
                StopWatch()
                return "Watch dimatiin, kamera balik normal, " .. DISPLAY_NAME .. "."
            else
                return "Ketik /watch [username] buat spectate."
            end
        else
            State.WatchActive = true
            local ok = StartWatch(target)
            return ok
                and "Nonton " .. target .. " sekarang, " .. DISPLAY_NAME .. "~"
                or  "Player " .. target .. " nggak ketemu."
        end

    elseif cmd == "/mm2" then
        State.MM2Active = not State.MM2Active
        if State.MM2Active then
            GetMM2Roles()
            DrawMM2ESP()
            WatchSheriffDeath()
            return "MM2 mode ON! Sheriff=biru, Murder=merah. Pantau terus, " .. DISPLAY_NAME .. "~"
        else
            for _, c in ipairs(MM2Conns) do c:Disconnect() end
            MM2Conns = {}
            for _, l in pairs(MM2ESP) do l:Remove() end
            MM2ESP = {}
            MM2Roles = {}
            return "MM2 mode OFF deh, " .. DISPLAY_NAME .. "."
        end

    else
        return nil
    end
end

-- ============================================
--         SEND HANDLER
-- ============================================
local busy = false

local function OnSend()
    if busy then return end
    local text = inputBox.Text
    if text == "" then return end
    inputBox.Text = ""
    busy = true

    AddMessage(DISPLAY_NAME .. ": " .. text, false)

    local cmdReply = HandleCommand(text)
    UpdateStatus()

    if cmdReply then
        task.wait(0.3)
        AddMessage(cmdReply, true)
        busy = false
    else
        typingLbl.Visible = true
        CallAI(text, function(reply)
            typingLbl.Visible = false
            AddMessage(reply, true)
            busy = false
        end)
    end
end

sendBtn.MouseButton1Click:Connect(OnSend)
inputBox.FocusLost:Connect(function(enter)
    if enter then OnSend() end
end)

-- ============================================
--         CHARACTER REFRESH
-- ============================================
lp.CharacterAdded:Connect(function(newChar)
    char = newChar
    hum  = newChar:WaitForChild("Humanoid")
    hrp  = newChar:WaitForChild("HumanoidRootPart")
    if State.NoClipActive then StartNoClip() end
    if State.FlyActive then StartFly() end
    if State.MM2Active then GetMM2Roles() end
end)

-- ============================================
--         GREETING
-- ============================================
task.wait(0.5)
AddMessage(
    "Hai " .. DISPLAY_NAME .. "! Aku Zetsuki, AI companion kamu~ Ketik /esp, /fly, /noclip, /fling, /detect, /watch [nama], atau /mm2 buat mulai!",
    true
)

print("[ ZETSUKI AI v2.0 LOADED - " .. DISPLAY_NAME .. " ]")
