local source = game:HttpGet("https://raw.githubusercontent.com/bloodball/-back-ups-for-libs/main/cat")

source = source:gsub('background = "rbxassetid://5553946656"', 'background = ""')
source = source:gsub('backgroundcolor = Color3.fromRGB%(20, 20, 20%)', 'backgroundcolor = Color3.fromRGB(10, 10, 10)')

source = source:gsub('Color3.fromRGB%(28, 56, 139%)', 'Color3.fromRGB(255, 255, 255)')
source = source:gsub('Color3.fromRGB%(16, 31, 78%)', 'Color3.fromRGB(200, 200, 200)')

source = source:gsub("cursor = true,", "cursor = false,")

local Library = loadstring(source)()

local Settings = {
    Aimbot = {
        Enabled = false,
        TeamCheck = true,
        WallCheck = true,
        Smoothing = 2,
        FOV = 100,
        ShowFOV = false,
        TargetPart = "Head",
        Prediction = 0.15
    },
    ESP = {
        Enabled = false,
        TeamCheck = true,
        Boxes = false,
        Tracers = false,
        Names = false,
        Distance = false,
        Stickman = false,
        Color = Color3.fromRGB(255, 255, 255)
    }
}

local Window = Library:CreateWindow("Cattoware v2", Vector2.new(492, 598), Enum.KeyCode.RightControl)

local AimbotTab = Window:CreateTab("Aimbot")
local ESPTab = Window:CreateTab("Visuals")

local AimMain = AimbotTab:CreateSector("Main", "left")
AimMain:AddToggle("Enabled", false, function(v) Settings.Aimbot.Enabled = v end)
AimMain:AddToggle("Team Check", true, function(v) Settings.Aimbot.TeamCheck = v end)
AimMain:AddToggle("Wall Check", true, function(v) Settings.Aimbot.WallCheck = v end)
AimMain:AddDropdown("Target Part", {"Head", "HumanoidRootPart"}, "Head", false, function(v) Settings.Aimbot.TargetPart = v end)
AimMain:AddSlider("Smoothing", 1, 2, 20, 1, function(v) Settings.Aimbot.Smoothing = v end)
AimMain:AddSlider("Prediction", 0, 15, 50, 1, function(v) Settings.Aimbot.Prediction = v / 100 end)

local AimFOV = AimbotTab:CreateSector("FOV", "right")
AimFOV:AddToggle("Show FOV", false, function(v) Settings.Aimbot.ShowFOV = v end)
AimFOV:AddSlider("FOV Size", 50, 100, 500, 1, function(v) Settings.Aimbot.FOV = v end)

local ESPMain = ESPTab:CreateSector("ESP", "left")
ESPMain:AddToggle("Enabled", false, function(v) Settings.ESP.Enabled = v end)
ESPMain:AddToggle("Team Check", true, function(v) Settings.ESP.TeamCheck = v end)
ESPMain:AddToggle("Boxes", false, function(v) Settings.ESP.Boxes = v end)
ESPMain:AddToggle("Tracers", false, function(v) Settings.ESP.Tracers = v end)
ESPMain:AddToggle("Names", false, function(v) Settings.ESP.Names = v end)
ESPMain:AddToggle("Distance", false, function(v) Settings.ESP.Distance = v end)
ESPMain:AddToggle("Stickman", false, function(v) Settings.ESP.Stickman = v end)

local ESPColors = ESPTab:CreateSector("Colors", "right")
local ESPColorToggle = ESPColors:AddToggle("ESP Color", true, function() end)
ESPColorToggle:AddColorpicker(Settings.ESP.Color, function(v) Settings.ESP.Color = v end)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = game:GetService("Workspace").CurrentCamera
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1
FOVCircle.Transparency = 1
FOVCircle.Color = Color3.fromRGB(255, 255, 255)
FOVCircle.Filled = false

local function IsVisible(Part, Character)
    if not Settings.Aimbot.WallCheck then return true end
    local Params = RaycastParams.new()
    Params.FilterType = Enum.RaycastFilterType.Blacklist
    Params.FilterDescendantsInstances = {LocalPlayer.Character, Camera}
    local RaycastResult = workspace:Raycast(Camera.CFrame.Position, (Part.Position - Camera.CFrame.Position).Unit * (Part.Position - Camera.CFrame.Position).Magnitude, Params)
    if RaycastResult then
        return RaycastResult.Instance:IsDescendantOf(Character)
    end
    return true
end

local function GetClosestPlayer()
    local Closest = nil
    local MaxDist = Settings.Aimbot.FOV
    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("Humanoid") and v.Character.Humanoid.Health > 0 then
            if Settings.Aimbot.TeamCheck and v.Team == LocalPlayer.Team then continue end
            local Part = v.Character:FindFirstChild(Settings.Aimbot.TargetPart)
            if Part and IsVisible(Part, v.Character) then
                local ScreenPos, OnScreen = Camera:WorldToViewportPoint(Part.Position)
                if OnScreen then
                    local Dist = (Vector2.new(ScreenPos.X, ScreenPos.Y) - UserInputService:GetMouseLocation()).Magnitude
                    if Dist < MaxDist then
                        Closest = v
                        MaxDist = Dist
                    end
                end
            end
        end
    end
    return Closest
end

RunService.RenderStepped:Connect(function()
    FOVCircle.Visible = Settings.Aimbot.ShowFOV
    FOVCircle.Radius = Settings.Aimbot.FOV
    FOVCircle.Position = UserInputService:GetMouseLocation()
    if Settings.Aimbot.Enabled and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
        local TargetPlayer = GetClosestPlayer()
        if TargetPlayer and TargetPlayer.Character then
            local Part = TargetPlayer.Character:FindFirstChild(Settings.Aimbot.TargetPart)
            if Part then
                local Velocity = TargetPlayer.Character.HumanoidRootPart.Velocity
                local PredictedPos = Part.Position + (Velocity * Settings.Aimbot.Prediction)
                local TargetPos = Camera:WorldToViewportPoint(PredictedPos)
                local MousePos = UserInputService:GetMouseLocation()
                if mousemoverel then
                    mousemoverel((TargetPos.X - MousePos.X) / Settings.Aimbot.Smoothing, (TargetPos.Y - MousePos.Y) / Settings.Aimbot.Smoothing)
                end
            end
        end
    end
end)

local function CreateESP(Player)
    if not Drawing then return end
    local Box = Drawing.new("Square")
    Box.Thickness = 1
    Box.Filled = false
    Box.Transparency = 1
    local Tracer = Drawing.new("Line")
    Tracer.Thickness = 1
    Tracer.Transparency = 1
    local Name = Drawing.new("Text")
    Name.Size = 14
    Name.Center = true
    Name.Outline = true
    Name.Transparency = 1
    local Skeleton = {
        Head_UpperTorso = Drawing.new("Line"),
        UpperTorso_LowerTorso = Drawing.new("Line"),
        UpperTorso_LeftUpperArm = Drawing.new("Line"),
        LeftUpperArm_LeftLowerArm = Drawing.new("Line"),
        UpperTorso_RightUpperArm = Drawing.new("Line"),
        RightUpperArm_RightLowerArm = Drawing.new("Line"),
        LowerTorso_LeftUpperLeg = Drawing.new("Line"),
        LeftUpperLeg_LeftLowerLeg = Drawing.new("Line"),
        LowerTorso_RightUpperLeg = Drawing.new("Line"),
        RightUpperLeg_RightLowerLeg = Drawing.new("Line"),
    }
    for _, line in pairs(Skeleton) do line.Thickness = 1 line.Transparency = 1 line.Visible = false end
    local Connection
    Connection = RunService.RenderStepped:Connect(function()
        if not Player or not Player.Parent then
            Box:Remove() Tracer:Remove() Name:Remove()
            for _, line in pairs(Skeleton) do line:Remove() end
            Connection:Disconnect() return
        end
        if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character:FindFirstChild("Humanoid") and Player.Character.Humanoid.Health > 0 then
            local RootPart = Player.Character.HumanoidRootPart
            local Pos, OnScreen = Camera:WorldToViewportPoint(RootPart.Position)
            local IsAlly = false
            if Settings.ESP.TeamCheck and LocalPlayer.Team ~= nil and Player.Team ~= nil then
                if Player.Team == LocalPlayer.Team then IsAlly = true end
            end
            local Show = Settings.ESP.Enabled and OnScreen and not IsAlly
            local Distance = (Camera.CFrame.Position - RootPart.Position).Magnitude
            if Show and Settings.ESP.Boxes then
                local TopPos = Camera:WorldToViewportPoint(RootPart.Position + Vector3.new(0, 3, 0))
                local BottomPos = Camera:WorldToViewportPoint(RootPart.Position - Vector3.new(0, 3.5, 0))
                local SizeY = math.abs(BottomPos.Y - TopPos.Y)
                local SizeX = SizeY * 0.6
                Box.Size = Vector2.new(SizeX, SizeY)
                Box.Position = Vector2.new(Pos.X - SizeX / 2, Pos.Y - SizeY / 2)
                Box.Color = Settings.ESP.Color
                Box.Visible = true
            else Box.Visible = false end
            if Show and Settings.ESP.Tracers then
                Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                Tracer.To = Vector2.new(Pos.X, Pos.Y)
                Tracer.Color = Settings.ESP.Color
                Tracer.Visible = true
            else Tracer.Visible = false end
            if Show and (Settings.ESP.Names or Settings.ESP.Distance) then
                local DisplayText = ""
                if Settings.ESP.Names then DisplayText = Player.Name end
                if Settings.ESP.Distance then DisplayText = DisplayText ~= "" and DisplayText .. " [" .. math.floor(Distance) .. "m]" or math.floor(Distance) .. "m" end
                Name.Position = Vector2.new(Pos.X, Pos.Y - (Box.Size.Y / 2) - 15)
                Name.Text = DisplayText
                Name.Color = Settings.ESP.Color
                Name.Visible = true
            else Name.Visible = false end
            if Show and Settings.ESP.Stickman then
                local Char = Player.Character
                local Parts = {
                    Head = Char:FindFirstChild("Head"),
                    UpperTorso = Char:FindFirstChild("UpperTorso") or Char:FindFirstChild("Torso"),
                    LowerTorso = Char:FindFirstChild("LowerTorso") or Char:FindFirstChild("Torso"),
                    LeftArm = Char:FindFirstChild("LeftUpperArm") or Char:FindFirstChild("Left Arm"),
                    LeftLowerArm = Char:FindFirstChild("LeftLowerArm"),
                    RightArm = Char:FindFirstChild("RightUpperArm") or Char:FindFirstChild("Right Arm"),
                    RightLowerArm = Char:FindFirstChild("RightLowerArm"),
                    LeftLeg = Char:FindFirstChild("LeftUpperLeg") or Char:FindFirstChild("Left Leg"),
                    LeftLowerLeg = Char:FindFirstChild("LeftLowerLeg"),
                    RightLeg = Char:FindFirstChild("RightUpperLeg") or Char:FindFirstChild("Right Leg"),
                    RightLowerLeg = Char:FindFirstChild("RightLowerLeg")
                }
                local function GetPos(Part)
                    if not Part then return nil end
                    local p, os = Camera:WorldToViewportPoint(Part.Position)
                    if os then return Vector2.new(p.X, p.Y) end
                    return nil
                end
                local Points = { Head = GetPos(Parts.Head), UT = GetPos(Parts.UpperTorso), LT = GetPos(Parts.LowerTorso), LA = GetPos(Parts.LeftArm), LLA = GetPos(Parts.LeftLowerArm), RA = GetPos(Parts.RightArm), RLA = GetPos(Parts.RightLowerArm), LL = GetPos(Parts.LeftLeg), LLL = GetPos(Parts.LeftLowerLeg), RL = GetPos(Parts.RightLeg), RLL = GetPos(Parts.RightLowerLeg) }
                local function DrawLine(Line, P1, P2)
                    if P1 and P2 then Line.From = P1 Line.To = P2 Line.Color = Settings.ESP.Color Line.Visible = true else Line.Visible = false end
                end
                DrawLine(Skeleton.Head_UpperTorso, Points.Head, Points.UT)
                DrawLine(Skeleton.UpperTorso_LowerTorso, Points.UT, Points.LT)
                DrawLine(Skeleton.UpperTorso_LeftUpperArm, Points.UT, Points.LA)
                DrawLine(Skeleton.LeftUpperArm_LeftLowerArm, Points.LA, Points.LLA)
                DrawLine(Skeleton.UpperTorso_RightUpperArm, Points.UT, Points.RA)
                DrawLine(Skeleton.RightUpperArm_RightLowerArm, Points.RA, Points.RLA)
                DrawLine(Skeleton.LowerTorso_LeftUpperLeg, Points.LT, Points.LL)
                DrawLine(Skeleton.LeftUpperLeg_LeftLowerLeg, Points.LL, Points.LLL)
                DrawLine(Skeleton.LowerTorso_RightUpperLeg, Points.LT, Points.RL)
                DrawLine(Skeleton.RightUpperLeg_RightLowerLeg, Points.RL, Points.RLL)
            else for _, line in pairs(Skeleton) do line.Visible = false end end
        else Box.Visible = false Tracer.Visible = false Name.Visible = false for _, line in pairs(Skeleton) do line.Visible = false end end
    end)
end

for _, v in pairs(Players:GetPlayers()) do if v ~= LocalPlayer then CreateESP(v) end end
Players.PlayerAdded:Connect(function(v) if v ~= LocalPlayer then CreateESP(v) end end)

ESPTab:CreateConfigSystem("right")
