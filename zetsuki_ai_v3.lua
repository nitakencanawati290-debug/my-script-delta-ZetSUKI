-- ============================================
--       ZETSUKI AI v3.0 - Floating Head
--         Delta Executor - Roblox
-- ============================================

local API_KEY = "AQ.Ab8RN6LWi0deiGmloVVKd9_R-qLZLXFug-Egv-alEEco54NSYA"
local API_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=" .. API_KEY

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local lp               = Players.LocalPlayer
local cam              = workspace.CurrentCamera

local char = lp.Character or lp.CharacterAdded:Wait()
local hum  = char:FindFirstChildOfClass("Humanoid")
local hrp  = char:FindFirstChild("HumanoidRootPart")
local DISPLAY_NAME = lp.DisplayName ~= "" and lp.DisplayName or lp.Name

-- ============================================
--           STATE
-- ============================================
local State = {
    ESPActive    = false,
    FlyActive    = false,
    NoClipActive = false,
    MM2Active    = false,
}

local ESPLines  = {}
local FlyConn   = nil
local NoClipConn= nil
local MM2Conns  = {}
local MM2Roles  = {}
local MM2ESP    = {}
local sheriffAlive = {}
local UnflyBtn  = nil
local espConn   = nil

-- ============================================
--           GEMINI AI
-- ============================================
local chatHistory = {}
local sysPrompt = string.format(
    "Kamu AI companion bernama Zetsuki, membantu player Roblox bernama %s. "..
    "Gaya santai, friendly, slang Indo. Jawab singkat max 1 kalimat. "..
    "Kalau user ketik command /esp /fly /noclip /fling /detect /mm2 respond cheerful singkat. "..
    "Panggil user: %s",
    DISPLAY_NAME, DISPLAY_NAME
)

local function CallAI(msg, cb)
    table.insert(chatHistory, {role="user", parts={{text=msg}}})
    if #chatHistory > 8 then table.remove(chatHistory,1) end
    local contents = {{role="user", parts={{text=sysPrompt}}}}
    for _,m in ipairs(chatHistory) do table.insert(contents,m) end
    local body = HttpService:JSONEncode({contents=contents})
    task.spawn(function()
        local ok, reqFn = pcall(function()
            return syn and syn.request or (http and http.request) or request
        end)
        if not ok or not reqFn then cb("Sinyal gangguan nih!") return end
        local res = reqFn({
            Url=API_URL, Method="POST",
            Headers={["Content-Type"]="application/json"},
            Body=body
        })
        local s, data = pcall(HttpService.JSONDecode, HttpService, res.Body)
        if s and data.candidates and data.candidates[1] then
            local reply = data.candidates[1].content.parts[1].text
            table.insert(chatHistory,{role="model",parts={{text=reply}}})
            cb(reply)
        else
            cb("Hmm error nih, " .. DISPLAY_NAME .. "!")
        end
    end)
end

-- ============================================
--           GUI ROOT
-- ============================================
local sg = Instance.new("ScreenGui")
sg.Name = "ZetsukiV3"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() sg.Parent = game:GetService("CoreGui") end)

-- ============================================
--      FLOATING CONTAINER (draggable)
-- ============================================
local container = Instance.new("Frame")
container.Name = "ZetsukiFloat"
container.Size = UDim2.new(0, 220, 0, 230)
container.Position = UDim2.new(0.5, -110, 0.5, -115)
container.BackgroundTransparency = 1
container.Active = true
container.Parent = sg

-- ============================================
--      ROBOT HEAD (floating, no bg)
-- ============================================
local headFrame = Instance.new("Frame")
headFrame.Size = UDim2.new(0, 110, 0, 110)
headFrame.Position = UDim2.new(0.5, -55, 0, 0)
headFrame.BackgroundTransparency = 1
headFrame.Parent = container

-- Outer shell
local shell = Instance.new("Frame")
shell.Size = UDim2.new(1, 0, 0.88, 0)
shell.Position = UDim2.new(0, 0, 0.12, 0)
shell.BackgroundColor3 = Color3.fromRGB(215, 215, 225)
shell.BorderSizePixel = 0
shell.Parent = headFrame
local sc = Instance.new("UICorner")
sc.CornerRadius = UDim.new(0.28, 0)
sc.Parent = shell
local ss = Instance.new("UIStroke")
ss.Color = Color3.fromRGB(80, 60, 140)
ss.Thickness = 2
ss.Parent = shell

-- Top dark band
local topBand = Instance.new("Frame")
topBand.Size = UDim2.new(0.7, 0, 0.18, 0)
topBand.Position = UDim2.new(0.15, 0, 0, 0)
topBand.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
topBand.BorderSizePixel = 0
topBand.Parent = shell
local tbc2 = Instance.new("UICorner")
tbc2.CornerRadius = UDim.new(0.5,0)
tbc2.Parent = topBand

-- Ear left
local earL = Instance.new("Frame")
earL.Size = UDim2.new(0.14,0,0.28,0)
earL.Position = UDim2.new(-0.08,0,0.3,0)
earL.BackgroundColor3 = Color3.fromRGB(30,30,40)
earL.BorderSizePixel = 0
earL.Parent = shell
local elc = Instance.new("UICorner")
elc.CornerRadius = UDim.new(0.4,0)
elc.Parent = earL

-- Ear right
local earR = Instance.new("Frame")
earR.Size = UDim2.new(0.14,0,0.28,0)
earR.Position = UDim2.new(0.94,0,0.3,0)
earR.BackgroundColor3 = Color3.fromRGB(30,30,40)
earR.BorderSizePixel = 0
earR.Parent = shell
local erc = Instance.new("UICorner")
erc.CornerRadius = UDim.new(0.4,0)
erc.Parent = earR

-- Face screen (black)
local faceScreen = Instance.new("Frame")
faceScreen.Size = UDim2.new(0.72,0,0.58,0)
faceScreen.Position = UDim2.new(0.14,0,0.22,0)
faceScreen.BackgroundColor3 = Color3.fromRGB(6,6,10)
faceScreen.BorderSizePixel = 0
faceScreen.Parent = shell
local fsc = Instance.new("UICorner")
fsc.CornerRadius = UDim.new(0.22,0)
fsc.Parent = faceScreen
local fss = Instance.new("UIStroke")
fss.Color = Color3.fromRGB(100,80,180)
fss.Thickness = 1.5
fss.Parent = faceScreen

-- Eyes
local function MakeEye(xPct)
    local e = Instance.new("Frame")
    e.Size = UDim2.new(0.22,0,0.22,0)
    e.Position = UDim2.new(xPct,0,0.2,0)
    e.BackgroundColor3 = Color3.fromRGB(255,255,255)
    e.BorderSizePixel = 0
    e.Parent = faceScreen
    local ec = Instance.new("UICorner")
    ec.CornerRadius = UDim.new(1,0)
    ec.Parent = e
    -- glow
    local eg = Instance.new("UIStroke")
    eg.Color = Color3.fromRGB(200,180,255)
    eg.Thickness = 1.5
    eg.Parent = e
end
MakeEye(0.12)
MakeEye(0.65)

-- Mouth (w shape)
local mouth = Instance.new("Frame")
mouth.Size = UDim2.new(0.3,0,0.12,0)
mouth.Position = UDim2.new(0.35,0,0.65,0)
mouth.BackgroundColor3 = Color3.fromRGB(255,255,255)
mouth.BorderSizePixel = 0
mouth.Parent = faceScreen
local mc2 = Instance.new("UICorner")
mc2.CornerRadius = UDim.new(1,0)
mc2.Parent = mouth

-- Cheek marks
local function MakeCheek(xPct)
    local ck = Instance.new("Frame")
    ck.Size = UDim2.new(0.06,0,0.14,0)
    ck.Position = UDim2.new(xPct,0,0.6,0)
    ck.BackgroundColor3 = Color3.fromRGB(255,255,255)
    ck.BorderSizePixel = 0
    ck.Parent = faceScreen
    local ckc = Instance.new("UICorner")
    ckc.CornerRadius = UDim.new(1,0)
    ckc.Parent = ck
end
MakeCheek(0.08)
MakeCheek(0.86)

-- Antenna
local antBase = Instance.new("Frame")
antBase.Size = UDim2.new(0.04,0,0.16,0)
antBase.Position = UDim2.new(0.48,0,-0.15,0)
antBase.BackgroundColor3 = Color3.fromRGB(60,60,80)
antBase.BorderSizePixel = 0
antBase.Parent = shell

local antBall = Instance.new("Frame")
antBall.Size = UDim2.new(0,12,0,12)
antBall.Position = UDim2.new(0.5,-6,-1.2,0)
antBall.BackgroundColor3 = Color3.fromRGB(200,200,220)
antBall.BorderSizePixel = 0
antBall.Parent = antBase
local abc = Instance.new("UICorner")
abc.CornerRadius = UDim.new(1,0)
abc.Parent = antBall
local abs2 = Instance.new("UIStroke")
abs2.Color = Color3.fromRGB(100,80,180)
abs2.Thickness = 1.5
abs2.Parent = antBall

-- ============================================
--      BLINK ANIMATION
-- ============================================
task.spawn(function()
    while true do
        task.wait(math.random(3,6))
        -- blink: eyes shrink
        for _, child in ipairs(faceScreen:GetChildren()) do
            if child:IsA("Frame") and child ~= mouth then
                local origY = child.Size.Y.Scale
                TweenService:Create(child, TweenInfo.new(0.05), {
                    Size = UDim2.new(child.Size.X.Scale,0,0.02,0)
                }):Play()
                task.wait(0.08)
                TweenService:Create(child, TweenInfo.new(0.05), {
                    Size = UDim2.new(child.Size.X.Scale,0,origY,0)
                }):Play()
            end
        end
    end
end)

-- ============================================
--      FLOAT BOB ANIMATION
-- ============================================
task.spawn(function()
    local t = 0
    while true do
        t = t + task.wait(0.03)
        local offsetY = math.sin(t * 1.8) * 5
        container.Position = UDim2.new(
            container.Position.X.Scale,
            container.Position.X.Offset,
            container.Position.Y.Scale,
            container.Position.Y.Offset + offsetY * 0.02
        )
    end
end)

-- ============================================
--      SPEECH BUBBLE (reply area)
-- ============================================
local bubble = Instance.new("Frame")
bubble.Size = UDim2.new(1,0,0,52)
bubble.Position = UDim2.new(0,0,0,115)
bubble.BackgroundColor3 = Color3.fromRGB(18,10,32)
bubble.BorderSizePixel = 0
bubble.Parent = container

local bubc = Instance.new("UICorner")
bubc.CornerRadius = UDim.new(0,10)
bubc.Parent = bubble

local bubs = Instance.new("UIStroke")
bubs.Color = Color3.fromRGB(100,60,200)
bubs.Thickness = 1.5
bubs.Parent = bubble

local bubg = Instance.new("UIGradient")
bubg.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20,10,38)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12,8,24)),
})
bubg.Rotation = 135
bubg.Parent = bubble

-- Triangle pointer atas
local tri = Instance.new("Frame")
tri.Size = UDim2.new(0,14,0,10)
tri.Position = UDim2.new(0.5,-7,-0.18,0)
tri.BackgroundColor3 = Color3.fromRGB(100,60,200)
tri.BorderSizePixel = 0
tri.Rotation = 45
tri.Parent = bubble

local bubbleLbl = Instance.new("TextLabel")
bubbleLbl.Text = "Halo " .. DISPLAY_NAME .. "! Ketik command atau tanya aku~"
bubbleLbl.TextSize = 11
bubbleLbl.Font = Enum.Font.Gotham
bubbleLbl.TextColor3 = Color3.fromRGB(210,185,255)
bubbleLbl.BackgroundTransparency = 1
bubbleLbl.Size = UDim2.new(1,-12,1,0)
bubbleLbl.Position = UDim2.new(0,6,0,0)
bubbleLbl.TextWrapped = true
bubbleLbl.TextXAlignment = Enum.TextXAlignment.Left
bubbleLbl.TextYAlignment = Enum.TextYAlignment.Center
bubbleLbl.Parent = bubble

-- ============================================
--      INPUT BAR
-- ============================================
local inputBar = Instance.new("Frame")
inputBar.Size = UDim2.new(1,0,0,34)
inputBar.Position = UDim2.new(0,0,0,172)
inputBar.BackgroundColor3 = Color3.fromRGB(14,8,26)
inputBar.BorderSizePixel = 0
inputBar.Parent = container

local ibc2 = Instance.new("UICorner")
ibc2.CornerRadius = UDim.new(0,10)
ibc2.Parent = inputBar

local ibs2 = Instance.new("UIStroke")
ibs2.Color = Color3.fromRGB(80,40,160)
ibs2.Thickness = 1.5
ibs2.Parent = inputBar

local inputBox = Instance.new("TextBox")
inputBox.PlaceholderText = "/fly, /esp, /noclip ... atau tanya"
inputBox.PlaceholderColor3 = Color3.fromRGB(100,80,150)
inputBox.Text = ""
inputBox.TextSize = 11
inputBox.Font = Enum.Font.Gotham
inputBox.TextColor3 = Color3.fromRGB(220,210,255)
inputBox.BackgroundTransparency = 1
inputBox.ClearTextOnFocus = false
inputBox.Size = UDim2.new(1,-38,1,0)
inputBox.Position = UDim2.new(0,8,0,0)
inputBox.TextXAlignment = Enum.TextXAlignment.Left
inputBox.Parent = inputBar

local sendBtn = Instance.new("TextButton")
sendBtn.Text = ">"
sendBtn.TextSize = 13
sendBtn.Font = Enum.Font.GothamBold
sendBtn.TextColor3 = Color3.new(1,1,1)
sendBtn.BackgroundColor3 = Color3.fromRGB(90,0,200)
sendBtn.Size = UDim2.new(0,28,0,24)
sendBtn.Position = UDim2.new(1,-32,0.5,-12)
sendBtn.Parent = inputBar

local sbc2 = Instance.new("UICorner")
sbc2.CornerRadius = UDim.new(0,7)
sbc2.Parent = sendBtn

-- Status dots row
local dotRow = Instance.new("Frame")
dotRow.Size = UDim2.new(1,0,0,14)
dotRow.Position = UDim2.new(0,0,0,210)
dotRow.BackgroundTransparency = 1
dotRow.Parent = container

local dotLayout = Instance.new("UIListLayout")
dotLayout.FillDirection = Enum.FillDirection.Horizontal
dotLayout.Padding = UDim.new(0,6)
dotLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
dotLayout.Parent = dotRow

local dotDefs = {
    {id="ESP", key="ESPActive"},
    {id="FLY", key="FlyActive"},
    {id="CLIP", key="NoClipActive"},
    {id="MM2", key="MM2Active"},
}
local dots = {}

for _, d in ipairs(dotDefs) do
    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0,30,0,12)
    dot.BackgroundColor3 = Color3.fromRGB(40,20,60)
    dot.BorderSizePixel = 0
    dot.Parent = dotRow
    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(0,4)
    dc.Parent = dot
    local dl = Instance.new("TextLabel")
    dl.Text = d.id
    dl.TextSize = 8
    dl.Font = Enum.Font.GothamBold
    dl.TextColor3 = Color3.fromRGB(120,100,160)
    dl.BackgroundTransparency = 1
    dl.Size = UDim2.new(1,0,1,0)
    dl.Parent = dot
    dots[d.key] = {frame=dot, lbl=dl}
end

local function UpdateDots()
    for key, d in pairs(dots) do
        local on = State[key]
        TweenService:Create(d.frame, TweenInfo.new(0.2), {
            BackgroundColor3 = on
                and Color3.fromRGB(80,0,180)
                or Color3.fromRGB(40,20,60)
        }):Play()
        d.lbl.TextColor3 = on
            and Color3.fromRGB(220,200,255)
            or Color3.fromRGB(120,100,160)
    end
end

-- ============================================
--      SET REPLY HELPER
-- ============================================
local function SetReply(text)
    bubbleLbl.Text = text
    -- bounce animation
    TweenService:Create(bubble, TweenInfo.new(0.1), {
        Size = UDim2.new(1,0,0,58)
    }):Play()
    task.delay(0.15, function()
        TweenService:Create(bubble, TweenInfo.new(0.15), {
            Size = UDim2.new(1,0,0,52)
        }):Play()
    end)
end

-- ============================================
--      DRAGGABLE
-- ============================================
do
    local dragging, dragStart, startPos
    container.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = inp.Position
            startPos = container.Position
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
            container.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

-- ============================================
--      ESP LINES
-- ============================================
local function ClearESP()
    for _,v in pairs(ESPLines) do pcall(function() v:Remove() end) end
    ESPLines = {}
end

local function StartESP()
    local drawings = {}
    for _,p in ipairs(Players:GetPlayers()) do
        if p ~= lp then
            local line = Drawing.new("Line")
            line.Thickness = 1.5
            line.Color = Color3.fromRGB(180,80,255)
            line.Transparency = 0.25
            line.Visible = true
            drawings[p] = line
            table.insert(ESPLines, line)
        end
    end
    espConn = RunService.RenderStepped:Connect(function()
        if not State.ESPActive then return end
        local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
        for p,line in pairs(drawings) do
            if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local pos, vis = cam:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
                line.From = center
                line.To = Vector2.new(pos.X, pos.Y)
                line.Visible = vis
            end
        end
    end)
end

local function ToggleESP(on)
    State.ESPActive = on
    if on then StartESP()
    else
        if espConn then espConn:Disconnect() end
        ClearESP()
    end
    UpdateDots()
end

-- ============================================
--      FLY + UNFLY
-- ============================================
local function MakeUnflyBtn()
    if UnflyBtn then return end
    UnflyBtn = Instance.new("TextButton")
    UnflyBtn.Text = "UNFLY"
    UnflyBtn.TextSize = 11
    UnflyBtn.Font = Enum.Font.GothamBold
    UnflyBtn.TextColor3 = Color3.new(1,1,1)
    UnflyBtn.BackgroundColor3 = Color3.fromRGB(160,0,0)
    UnflyBtn.Size = UDim2.new(0,70,0,26)
    UnflyBtn.Position = UDim2.new(0.5,-35,1,-32)
    UnflyBtn.Parent = sg
    local uc = Instance.new("UICorner")
    uc.CornerRadius = UDim.new(0,7)
    uc.Parent = UnflyBtn
    UnflyBtn.MouseButton1Click:Connect(function()
        State.FlyActive = false
        hum.PlatformStand = false
        if FlyConn then FlyConn:Disconnect(); FlyConn=nil end
        UnflyBtn:Destroy(); UnflyBtn=nil
        UpdateDots()
        SetReply("Landed! Fly off, " .. DISPLAY_NAME .. "~")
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
            FlyConn:Disconnect(); FlyConn=nil
            return
        end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir=dir+cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir=dir-cam.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir=dir-cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir=dir+cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir=dir+Vector3.new(0,1,0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir=dir-Vector3.new(0,1,0) end
        bv.Velocity = dir*60
        bg.CFrame = cam.CFrame
    end)
    MakeUnflyBtn()
end

-- ============================================
--      NO CLIP
-- ============================================
local function StartNoClip()
    NoClipConn = RunService.Stepped:Connect(function()
        if not State.NoClipActive or not char then return end
        for _,p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide=false end
        end
    end)
end
StartNoClip()

-- ============================================
--      FLING
-- ============================================
local function FlingNearby()
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=lp and p.Character then
            local tHRP = p.Character:FindFirstChild("HumanoidRootPart")
            if tHRP and (hrp.Position-tHRP.Position).Magnitude < 35 then
                local bv = Instance.new("BodyVelocity")
                bv.Velocity = Vector3.new(math.random(-200,200),350,math.random(-200,200))
                bv.MaxForce = Vector3.new(1e9,1e9,1e9)
                bv.Parent = tHRP
                task.delay(0.3, function() if bv.Parent then bv:Destroy() end end)
            end
        end
    end
end

-- ============================================
--      DETECT
-- ============================================
local function DetectCheaters()
    local found = {}
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=lp and p.Character then
            local tHRP = p.Character:FindFirstChild("HumanoidRootPart")
            if tHRP and tHRP.AssemblyLinearVelocity.Magnitude > 80 then
                table.insert(found, p.Name)
            end
        end
    end
    return found
end

-- ============================================
--      MM2
-- ============================================
local function GetMM2Roles()
    for _,p in ipairs(Players:GetPlayers()) do
        if p.Character then
            if p.Character:FindFirstChild("Revolver") or p.Character:FindFirstChild("Sheriff") then
                MM2Roles[p.Name]="sheriff"
            end
            if p.Character:FindFirstChild("Knife") or p.Character:FindFirstChild("Murder") then
                MM2Roles[p.Name]="murder"
            end
        end
    end
end

local function StartMM2()
    local drawings = {}
    for name,role in pairs(MM2Roles) do
        local p = Players:FindFirstChild(name)
        if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local line = Drawing.new("Line")
            line.Thickness = 2
            line.Color = role=="sheriff"
                and Color3.fromRGB(0,120,255)
                or Color3.fromRGB(255,30,30)
            line.Visible = true
            drawings[name] = line
            MM2ESP[name] = line
        end
    end

    local conn = RunService.RenderStepped:Connect(function()
        if not State.MM2Active then return end
        GetMM2Roles()
        local center = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y)
        for name,line in pairs(drawings) do
            local p = Players:FindFirstChild(name)
            if p and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                line.Color = MM2Roles[name]=="sheriff"
                    and Color3.fromRGB(0,120,255)
                    or Color3.fromRGB(255,30,30)
                local pos,vis = cam:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
                line.From=center; line.To=Vector2.new(pos.X,pos.Y); line.Visible=vis
            end
        end
    end)
    table.insert(MM2Conns, conn)

    local sheriffConn = RunService.Heartbeat:Connect(function()
        if not State.MM2Active then return end
        for name,role in pairs(MM2Roles) do
            if role=="sheriff" then
                local p = Players:FindFirstChild(name)
                if p and p.Character then
                    local h = p.Character:FindFirstChildOfClass("Humanoid")
                    if h and h.Health<=0 and sheriffAlive[name]~=false then
                        sheriffAlive[name]=false
                        SetReply("Sheriff mati! Nyari pistol... " .. DISPLAY_NAME .. " siap?")
                        task.wait(1)
                        for _,obj in ipairs(workspace:GetDescendants()) do
                            local n = obj.Name:lower()
                            if (n:find("revolver") or n:find("gun") or n:find("sheriff"))
                                and obj:IsA("BasePart") and not obj.Anchored then
                                hrp.CFrame = CFrame.new(obj.Position+Vector3.new(0,3,0))
                                SetReply("Pistol ketemu, udah TP ke sana!")
                                break
                            end
                        end
                    elseif h and h.Health>0 then sheriffAlive[name]=true end
                end
            end
        end
    end)
    table.insert(MM2Conns, sheriffConn)
end

-- ============================================
--      COMMAND HANDLER
-- ============================================
local function HandleCommand(raw)
    local cmd = raw:lower():gsub("^%s+",""):gsub("%s+$","")

    if cmd=="/esp" then
        State.ESPActive = not State.ESPActive
        ToggleESP(State.ESPActive)
        return State.ESPActive
            and "ESP ON! Garis radar nyala, " .. DISPLAY_NAME .. "~"
            or  "ESP dimatiin."

    elseif cmd=="/fly" then
        State.FlyActive = true
        char=lp.Character or lp.CharacterAdded:Wait()
        hum=char:FindFirstChildOfClass("Humanoid")
        hrp=char:FindFirstChild("HumanoidRootPart")
        StartFly(); UpdateDots()
        return "Vroom! " .. DISPLAY_NAME .. " terbang! Pencet UNFLY buat turun~"

    elseif cmd=="/unfly" then
        State.FlyActive=false
        hum.PlatformStand=false
        if FlyConn then FlyConn:Disconnect();FlyConn=nil end
        if UnflyBtn then UnflyBtn:Destroy();UnflyBtn=nil end
        UpdateDots()
        return "Landed " .. DISPLAY_NAME .. "!"

    elseif cmd=="/noclip" then
        State.NoClipActive = not State.NoClipActive
        UpdateDots()
        return State.NoClipActive
            and "No clip ON! Tembus tembok, " .. DISPLAY_NAME .. "~"
            or  "No clip OFF."

    elseif cmd=="/fling" then
        FlingNearby()
        return "Kebanting semua! " .. DISPLAY_NAME .. " OP banget~"

    elseif cmd=="/detect" then
        local f = DetectCheaters()
        return #f==0
            and "Bersih! Nggak ada cheater, " .. DISPLAY_NAME .. "."
            or  "Ketangkep: " .. table.concat(f,", ")

    elseif cmd=="/mm2" then
        State.MM2Active = not State.MM2Active
        if State.MM2Active then
            GetMM2Roles(); StartMM2(); UpdateDots()
            return "MM2 ON! Biru=Sheriff, Merah=Murder. Siap " .. DISPLAY_NAME .. "~"
        else
            for _,c in ipairs(MM2Conns) do c:Disconnect() end
            MM2Conns={}
            for _,l in pairs(MM2ESP) do pcall(function() l:Remove() end) end
            MM2ESP={}; MM2Roles={}; UpdateDots()
            return "MM2 OFF deh."
        end
    end
    return nil
end

-- ============================================
--      SEND LOGIC
-- ============================================
local busy = false
local function OnSend()
    if busy then return end
    local text = inputBox.Text
    if text=="" then return end
    inputBox.Text=""
    busy=true

    local cmdReply = HandleCommand(text)
    if cmdReply then
        SetReply(cmdReply)
        busy=false
    else
        SetReply("Lagi mikir...")
        CallAI(text, function(reply)
            SetReply(reply)
            busy=false
        end)
    end
end

sendBtn.MouseButton1Click:Connect(OnSend)
inputBox.FocusLost:Connect(function(enter)
    if enter then OnSend() end
end)

-- ============================================
--      CHAR REFRESH
-- ============================================
lp.CharacterAdded:Connect(function(newChar)
    char=newChar
    hum=newChar:WaitForChild("Humanoid")
    hrp=newChar:WaitForChild("HumanoidRootPart")
    if State.NoClipActive then StartNoClip() end
    if State.FlyActive then StartFly() end
    if State.MM2Active then GetMM2Roles() end
end)

print("[ ZETSUKI AI v3.0 - " .. DISPLAY_NAME .. " - LOADED ]")
