-- =====================================================
-- Unix | Obsidian UI Complete (Animation Enabled)
-- =====================================================

local StarterGui = game:GetService("StarterGui")
local function Notify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = duration
        })
    end)
end

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library      = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager  = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local SoundService = game:GetService("SoundService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser = game:GetService("VirtualUser")
local Debris = game:GetService("Debris")

-- ブラックホール系キック対象の管理（通常退出と区別しつつ確実に通知するため）
local blackholeKickTargets = {}

local function markBlackholeTarget(player)
    if player and typeof(player) == "Instance" and player:IsA("Player") and player.UserId then
        blackholeKickTargets[player.UserId] = {
            DisplayName = player.DisplayName,
            Name = player.Name,
            MarkedAt = os.clock(),
        }
    end
end

local function markAllBlackholeTargets(excludeFriends)
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local skip = false
            if excludeFriends then
                local ok, isFriend = pcall(function()
                    return LocalPlayer:IsFriendsWith(player.UserId)
                end)
                if ok and isFriend then
                    skip = true
                end
            end
            if not skip then
                markBlackholeTarget(player)
            end
        end
    end
end

-- ★ここから起動時のモーション（アニメーション有効化）
Library.Animations = {
    ToggleWindow = true,
    TabSwitch = true,
    Groupbox = true,
    Dropdown = true,
    KeyPicker = true
}
-- ★ここまで

local Window = Library:CreateWindow({
    Title = "Unix",
    Footer = "Unix Private",
    NotifySide = "Right",
    ShowCustomCursor = true,
    EnableCompacting = true,
    SidebarCompacted = true,
})

-- =====================================================
-- UI本体の角丸を強める処理
-- =====================================================
local UI_CORNER_RADIUS = UDim.new(0, 14)
local SUB_CORNER_RADIUS = UDim.new(0, 10)

local function applyCornerToGui(guiObj, radius)
    if not guiObj or not guiObj.Parent or not guiObj:IsA("GuiObject") then return end
    if guiObj.Name == "TabRoundedBox" or guiObj.Name == "CustomBulbIcon" or guiObj.Name == "UnixIconFadeGui" then return end

    pcall(function()
        local existing = guiObj:FindFirstChildOfClass("UICorner")
        if existing then
            if existing.CornerRadius.Scale == 0 and existing.CornerRadius.Offset < radius.Offset then
                existing.CornerRadius = radius
            end
        else
            local corner = Instance.new("UICorner")
            corner.Name = "UnixRoundedCorner"
            corner.CornerRadius = radius
            corner.Parent = guiObj
        end
    end)
end

local function applyStrongUiCornerRadius(winObj)
    task.spawn(function()
        local roots = { CoreGui }
        local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
        if pg then table.insert(roots, pg) end

        for _ = 1, 50 do
            for _, root in ipairs(roots) do
                pcall(function()
                    for _, desc in ipairs(root:GetDescendants()) do
                        if desc:IsA("ScreenGui") and desc.Name ~= "UnixIconFadeGui" then
                            for _, child in ipairs(desc:GetChildren()) do
                                if child:IsA("GuiObject") and child.Name ~= "UnixIconFadeGui" then
                                    local sz = child.AbsoluteSize
                                    if sz.X >= 220 and sz.Y >= 150 then
                                        applyCornerToGui(child, UI_CORNER_RADIUS)
                                    elseif sz.X >= 80 and sz.Y >= 24 then
                                        applyCornerToGui(child, SUB_CORNER_RADIUS)
                                    end
                                end
                            end
                        elseif desc:IsA("GuiObject") then
                            local existing = desc:FindFirstChildOfClass("UICorner")
                            if existing then
                                local sz = desc.AbsoluteSize
                                local targetR = (sz.X >= 220 and sz.Y >= 150) and UI_CORNER_RADIUS or SUB_CORNER_RADIUS
                                if existing.CornerRadius.Scale == 0 and existing.CornerRadius.Offset < targetR.Offset then
                                    existing.CornerRadius = targetR
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(0.2)
        end
    end)
end

applyStrongUiCornerRadius(Window)

-- =====================================================
-- サイドバーをアイコンのみに強制縮小＆文字を隠す処理
-- =====================================================
local function forceIconOnlySidebar(winObj)
    task.spawn(function()
        local targetWidth = 44
        for _ = 1, 60 do
            pcall(function()
                if winObj and winObj.SetSidebarWidth then
                    winObj:SetSidebarWidth(targetWidth)
                end
            end)

            local roots = { CoreGui }
            local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
            if pg then table.insert(roots, pg) end

            for _, root in ipairs(roots) do
                pcall(function()
                    for _, desc in ipairs(root:GetDescendants()) do
                        if desc:IsA("TextLabel") then
                            local txt = desc.Text
                            if txt == "Home" or txt == "Target" or txt == "Blobman"
                                or txt == "Defense" or txt == "Visuals"
                                or txt == "Server" or txt == "Settings" then
                                desc.Visible = false
                                local parentObj = desc.Parent
                                if parentObj and parentObj:IsA("GuiObject") then
                                    parentObj.ClipsDescendants = true
                                    if parentObj.Size.X.Offset > targetWidth then
                                        parentObj.Size = UDim2.new(0, targetWidth, parentObj.Size.Y.Scale, parentObj.Size.Y.Offset)
                                    end
                                end
                                local grandParent = parentObj and parentObj.Parent
                                if grandParent and grandParent:IsA("GuiObject") then
                                    grandParent.ClipsDescendants = true
                                    if grandParent.Name:lower():find("side") or grandParent.Name:lower():find("tab") or grandParent.AbsoluteSize.X < 180 then
                                        if grandParent.Size.X.Offset > targetWidth then
                                            grandParent.Size = UDim2.new(0, targetWidth, grandParent.Size.Y.Scale, grandParent.Size.Y.Offset)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end)
            end
            task.wait(0.1)
        end
    end)
end

forceIconOnlySidebar(Window)

-- =====================================================
-- 通知音の設定とフック（UI表示完了フラグ対応）
-- =====================================================
local SOUND_ACHIEVEMENT = "rbxassetid://78959439349986"
local SOUND_DEFAULT_VOLUME = 2
local NotifySoundEnabled = true
local UiSplashFinished = false

local function playSound(soundId, volume)
    if not NotifySoundEnabled or not UiSplashFinished then return end
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = soundId or SOUND_ACHIEVEMENT
        s.Volume = volume or SOUND_DEFAULT_VOLUME
        s.Parent = Workspace
        s:Play()
        Debris:AddItem(s, 5)
    end)
end

local originalNotify = Library.Notify
Library.Notify = function(self, ...)
    playSound()
    return originalNotify(self, ...)
end

-- =====================================================
-- 起動時：背景暗転＋ピカン・キラッと光る電球アイコン → UI出現 → 通知
-- =====================================================
local function findObsidianTargets(winObj, splashGui)
    local foundGui = nil
    local foundFrame = nil

    if type(winObj) == "table" then
        for _, k in ipairs({ "Holder", "MainFrame", "Root", "WindowFrame", "Instance", "ScreenGui" }) do
            local v = winObj[k]
            if typeof(v) == "Instance" then
                if v:IsA("ScreenGui") and v ~= splashGui then
                    foundGui = v
                elseif v:IsA("GuiObject") then
                    foundFrame = v
                    local sg = v:FindFirstAncestorWhichIsA("ScreenGui")
                    if sg and sg ~= splashGui then foundGui = sg end
                end
            end
        end
    end

    local roots = { CoreGui }
    local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if pg then table.insert(roots, pg) end

    if not foundGui or not foundFrame then
        for _, root in ipairs(roots) do
            pcall(function()
                for _, desc in ipairs(root:GetDescendants()) do
                    if desc:IsA("TextLabel") and desc.Text == "Unix" then
                        local sg = desc:FindFirstAncestorWhichIsA("ScreenGui")
                        if sg and sg ~= splashGui and sg.Name ~= "UnixIconFadeGui" then
                            foundGui = foundGui or sg
                            local cur = desc.Parent
                            while cur and cur ~= sg do
                                if cur:IsA("GuiObject") then
                                    local sz = cur.AbsoluteSize
                                    if sz.X >= 250 and sz.Y >= 180 then
                                        foundFrame = cur
                                    elseif not foundFrame then
                                        foundFrame = cur
                                    end
                                end
                                cur = cur.Parent
                            end
                            if foundGui then break end
                        end
                    end
                end
            end)
            if foundGui then break end
        end
    end

    return foundGui, foundFrame
end

local function createRayBar(parent, name, position, size, rotation)
    local ray = Instance.new("Frame")
    ray.Name = name
    ray.AnchorPoint = Vector2.new(0.5, 0.5)
    ray.Position = position
    ray.Size = size
    ray.Rotation = rotation
    ray.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ray.BackgroundTransparency = 1
    ray.BorderSizePixel = 0
    ray.ZIndex = 4
    ray.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(1, 0)
    corner.Parent = ray

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(255, 244, 185)
    stroke.Thickness = 1.2
    stroke.Transparency = 1
    stroke.Parent = ray

    return {
        Frame = ray,
        Stroke = stroke,
        BaseSize = size,
        BasePos = position,
    }
end

local function createCustomBulb(parent)
    local bulbContainer = Instance.new("Frame")
    bulbContainer.Name = "CustomBulbIcon"
    bulbContainer.AnchorPoint = Vector2.new(0.5, 0.5)
    bulbContainer.Position = UDim2.fromScale(0.5, 0.5)
    bulbContainer.Size = UDim2.fromOffset(82, 82)
    bulbContainer.BackgroundTransparency = 1
    bulbContainer.ZIndex = 3
    bulbContainer.Parent = parent

    local pikanGlow = Instance.new("Frame")
    pikanGlow.Name = "PikanGlow"
    pikanGlow.AnchorPoint = Vector2.new(0.5, 0.5)
    pikanGlow.Position = UDim2.fromScale(0.5, 0.42)
    pikanGlow.Size = UDim2.fromOffset(30, 30)
    pikanGlow.BackgroundColor3 = Color3.fromRGB(255, 248, 200)
    pikanGlow.BackgroundTransparency = 1
    pikanGlow.BorderSizePixel = 0
    pikanGlow.ZIndex = 2
    pikanGlow.Parent = bulbContainer

    local pikanCorner = Instance.new("UICorner")
    pikanCorner.CornerRadius = UDim.new(1, 0)
    pikanCorner.Parent = pikanGlow

    local glassBulb = Instance.new("Frame")
    glassBulb.Name = "GlassBulb"
    glassBulb.AnchorPoint = Vector2.new(0.5, 0.5)
    glassBulb.Position = UDim2.fromScale(0.5, 0.41)
    glassBulb.Size = UDim2.fromOffset(26, 26)
    glassBulb.BackgroundColor3 = Color3.fromRGB(245, 248, 255)
    glassBulb.BackgroundTransparency = 1
    glassBulb.BorderSizePixel = 0
    glassBulb.ZIndex = 3
    glassBulb.Parent = bulbContainer

    local glassCorner = Instance.new("UICorner")
    glassCorner.CornerRadius = UDim.new(1, 0)
    glassCorner.Parent = glassBulb

    local glassStroke = Instance.new("UIStroke")
    glassStroke.Color = Color3.fromRGB(240, 245, 255)
    glassStroke.Thickness = 2
    glassStroke.Transparency = 1
    glassStroke.Parent = glassBulb

    local shineCurve = Instance.new("Frame")
    shineCurve.Name = "ShineCurve"
    shineCurve.AnchorPoint = Vector2.new(0.5, 0.5)
    shineCurve.Position = UDim2.new(0.74, 0, 0.56, 0)
    shineCurve.Size = UDim2.fromOffset(4, 10)
    shineCurve.Rotation = 16
    shineCurve.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    shineCurve.BackgroundTransparency = 1
    shineCurve.BorderSizePixel = 0
    shineCurve.ZIndex = 4
    shineCurve.Parent = glassBulb

    local shineCurveCorner = Instance.new("UICorner")
    shineCurveCorner.CornerRadius = UDim.new(1, 0)
    shineCurveCorner.Parent = shineCurve

    local shineDot = Instance.new("Frame")
    shineDot.Name = "ShineDot"
    shineDot.AnchorPoint = Vector2.new(0.5, 0.5)
    shineDot.Position = UDim2.new(0.68, 0, 0.25, 0)
    shineDot.Size = UDim2.fromOffset(3.5, 3.5)
    shineDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    shineDot.BackgroundTransparency = 1
    shineDot.BorderSizePixel = 0
    shineDot.ZIndex = 4
    shineDot.Parent = glassBulb

    local shineDotCorner = Instance.new("UICorner")
    shineDotCorner.CornerRadius = UDim.new(1, 0)
    shineDotCorner.Parent = shineDot

    local baseLine1 = Instance.new("Frame")
    baseLine1.Name = "BaseLine1"
    baseLine1.AnchorPoint = Vector2.new(0.5, 0.5)
    baseLine1.Position = UDim2.fromScale(0.5, 0.61)
    baseLine1.Size = UDim2.fromOffset(12, 2.5)
    baseLine1.BackgroundColor3 = Color3.fromRGB(240, 245, 255)
    baseLine1.BackgroundTransparency = 1
    baseLine1.BorderSizePixel = 0
    baseLine1.ZIndex = 4
    baseLine1.Parent = bulbContainer

    local baseLine1Corner = Instance.new("UICorner")
    baseLine1Corner.CornerRadius = UDim.new(1, 0)
    baseLine1Corner.Parent = baseLine1

    local baseLine2 = Instance.new("Frame")
    baseLine2.Name = "BaseLine2"
    baseLine2.AnchorPoint = Vector2.new(0.5, 0.5)
    baseLine2.Position = UDim2.fromScale(0.5, 0.665)
    baseLine2.Size = UDim2.fromOffset(12, 2.5)
    baseLine2.BackgroundColor3 = Color3.fromRGB(240, 245, 255)
    baseLine2.BackgroundTransparency = 1
    baseLine2.BorderSizePixel = 0
    baseLine2.ZIndex = 4
    baseLine2.Parent = bulbContainer

    local baseLine2Corner = Instance.new("UICorner")
    baseLine2Corner.CornerRadius = UDim.new(1, 0)
    baseLine2Corner.Parent = baseLine2

    local baseTip = Instance.new("Frame")
    baseTip.Name = "BaseTip"
    baseTip.AnchorPoint = Vector2.new(0.5, 0.5)
    baseTip.Position = UDim2.fromScale(0.5, 0.73)
    baseTip.Size = UDim2.fromOffset(10, 6)
    baseTip.BackgroundColor3 = Color3.fromRGB(240, 245, 255)
    baseTip.BackgroundTransparency = 1
    baseTip.BorderSizePixel = 0
    baseTip.ZIndex = 4
    baseTip.Parent = bulbContainer

    local baseTipCorner = Instance.new("UICorner")
    baseTipCorner.CornerRadius = UDim.new(0.45, 0)
    baseTipCorner.Parent = baseTip

    local rays = {
        createRayBar(bulbContainer, "RayTopLeft",  UDim2.fromScale(0.27, 0.22), UDim2.fromOffset(2.6, 8), -45),
        createRayBar(bulbContainer, "RayTop",      UDim2.fromScale(0.50, 0.14), UDim2.fromOffset(2.6, 9), 0),
        createRayBar(bulbContainer, "RayTopRight", UDim2.fromScale(0.73, 0.22), UDim2.fromOffset(2.6, 8), 45),
        createRayBar(bulbContainer, "RayLeft",     UDim2.fromScale(0.20, 0.41), UDim2.fromOffset(8, 2.6), 0),
        createRayBar(bulbContainer, "RayRight",    UDim2.fromScale(0.80, 0.41), UDim2.fromOffset(8, 2.6), 0),
    }

    local kiraSpark = Instance.new("Frame")
    kiraSpark.Name = "KiraSpark"
    kiraSpark.AnchorPoint = Vector2.new(0.5, 0.5)
    kiraSpark.Position = UDim2.fromScale(0.76, 0.20)
    kiraSpark.Size = UDim2.fromOffset(18, 18)
    kiraSpark.Rotation = 0
    kiraSpark.BackgroundTransparency = 1
    kiraSpark.ZIndex = 6
    kiraSpark.Parent = bulbContainer

    local kiraV = Instance.new("Frame")
    kiraV.Name = "KiraVertical"
    kiraV.AnchorPoint = Vector2.new(0.5, 0.5)
    kiraV.Position = UDim2.fromScale(0.5, 0.5)
    kiraV.Size = UDim2.new(0, 2.2, 1, 0)
    kiraV.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    kiraV.BackgroundTransparency = 1
    kiraV.BorderSizePixel = 0
    kiraV.ZIndex = 6
    kiraV.Parent = kiraSpark

    local kiraVCorner = Instance.new("UICorner")
    kiraVCorner.CornerRadius = UDim.new(1, 0)
    kiraVCorner.Parent = kiraV

    local kiraH = Instance.new("Frame")
    kiraH.Name = "KiraHorizontal"
    kiraH.AnchorPoint = Vector2.new(0.5, 0.5)
    kiraH.Position = UDim2.fromScale(0.5, 0.5)
    kiraH.Size = UDim2.new(1, 0, 0, 2.2)
    kiraH.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    kiraH.BackgroundTransparency = 1
    kiraH.BorderSizePixel = 0
    kiraH.ZIndex = 6
    kiraH.Parent = kiraSpark

    local kiraHCorner = Instance.new("UICorner")
    kiraHCorner.CornerRadius = UDim.new(1, 0)
    kiraHCorner.Parent = kiraH

    return {
        Container = bulbContainer,
        PikanGlow = pikanGlow,
        Glass = glassBulb,
        GlassStroke = glassStroke,
        ShineCurve = shineCurve,
        ShineDot = shineDot,
        BaseLine1 = baseLine1,
        BaseLine2 = baseLine2,
        BaseTip = baseTip,
        Rays = rays,
        KiraSpark = kiraSpark,
        KiraV = kiraV,
        KiraH = kiraH,
    }
end

local function setBulbTransparency(bulbParts, info, targets)
    local t = targets.main
    TweenService:Create(bulbParts.Glass, info, { BackgroundTransparency = t }):Play()
    TweenService:Create(bulbParts.GlassStroke, info, { Transparency = t }):Play()
    TweenService:Create(bulbParts.ShineCurve, info, { BackgroundTransparency = t }):Play()
    TweenService:Create(bulbParts.ShineDot, info, { BackgroundTransparency = t }):Play()
    TweenService:Create(bulbParts.BaseLine1, info, { BackgroundTransparency = t }):Play()
    TweenService:Create(bulbParts.BaseLine2, info, { BackgroundTransparency = t }):Play()
    TweenService:Create(bulbParts.BaseTip, info, { BackgroundTransparency = t }):Play()

    local rT = targets.rays ~= nil and targets.rays or t
    for _, ray in ipairs(bulbParts.Rays) do
        TweenService:Create(ray.Frame, info, { BackgroundTransparency = rT }):Play()
        TweenService:Create(ray.Stroke, info, { Transparency = rT }):Play()
    end

    if targets.glow ~= nil then
        TweenService:Create(bulbParts.PikanGlow, info, { BackgroundTransparency = targets.glow }):Play()
    end
    if targets.kira ~= nil then
        TweenService:Create(bulbParts.KiraV, info, { BackgroundTransparency = targets.kira }):Play()
        TweenService:Create(bulbParts.KiraH, info, { BackgroundTransparency = targets.kira }):Play()
    end
end

local function playCleanIconThenUi(winObj)
    task.spawn(function()
        local parentGui = nil
        pcall(function()
            local testGui = Instance.new("ScreenGui")
            testGui.Name = "UnixSplashTest"
            testGui.Parent = CoreGui
            testGui:Destroy()
            parentGui = CoreGui
        end)
        if not parentGui then
            parentGui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
        end
        if not parentGui then
            UiSplashFinished = true
            return
        end

        local splashGui = Instance.new("ScreenGui")
        splashGui.Name = "UnixIconFadeGui"
        splashGui.ResetOnSpawn = false
        splashGui.IgnoreGuiInset = true
        splashGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        splashGui.DisplayOrder = 999999
        splashGui.Parent = parentGui

        local dimBackdrop = Instance.new("Frame")
        dimBackdrop.Name = "DimBackdrop"
        dimBackdrop.Size = UDim2.fromScale(1, 1)
        dimBackdrop.Position = UDim2.fromScale(0, 0)
        dimBackdrop.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        dimBackdrop.BackgroundTransparency = 1
        dimBackdrop.BorderSizePixel = 0
        dimBackdrop.ZIndex = -1
        dimBackdrop.Parent = splashGui

        local iconBox = Instance.new("Frame")
        iconBox.Name = "UnixSquareIcon"
        iconBox.AnchorPoint = Vector2.new(0.5, 0.5)
        iconBox.Position = UDim2.fromScale(0.5, 0.5) + UDim2.fromOffset(0, 12)
        iconBox.Size = UDim2.fromOffset(96, 96)
        iconBox.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
        iconBox.BackgroundTransparency = 1
        iconBox.BorderSizePixel = 0
        iconBox.ZIndex = 1
        iconBox.Parent = splashGui

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 24)
        corner.Parent = iconBox

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(165, 195, 255)
        stroke.Thickness = 1.6
        stroke.Transparency = 1
        stroke.Parent = iconBox

        local boxScale = Instance.new("UIScale")
        boxScale.Scale = 0.82
        boxScale.Parent = iconBox

        local bulbParts = createCustomBulb(iconBox)

        local obsGui, obsFrame = nil, nil
        local keepDisabled = true
        local origGuiEnabled = true

        task.spawn(function()
            while keepDisabled do
                if not obsGui or not obsGui.Parent then
                    obsGui, obsFrame = findObsidianTargets(winObj, splashGui)
                    if obsGui then
                        origGuiEnabled = obsGui.Enabled
                    end
                end
                if obsGui and obsGui.Parent and obsGui.Enabled then
                    pcall(function() obsGui.Enabled = false end)
                end
                task.wait(0.03)
            end
        end)

        local enterInfo = TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        TweenService:Create(dimBackdrop, enterInfo, { BackgroundTransparency = 0.45 }):Play()
        TweenService:Create(iconBox, enterInfo, {
            BackgroundTransparency = 0.06,
            Position = UDim2.fromScale(0.5, 0.5)
        }):Play()
        TweenService:Create(stroke, enterInfo, { Transparency = 0.15 }):Play()
        TweenService:Create(boxScale, TweenInfo.new(0.5, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Scale = 1 }):Play()
        setBulbTransparency(bulbParts, enterInfo, {
            main = 0.05,
            rays = 0.15,
            glow = 1,
            kira = 1,
        })

        task.wait(0.38)

        local pikanInfo = TweenInfo.new(0.16, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        TweenService:Create(bulbParts.PikanGlow, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(76, 76),
            BackgroundTransparency = 0.52,
        }):Play()
        TweenService:Create(bulbParts.Glass, pikanInfo, {
            BackgroundColor3 = Color3.fromRGB(255, 253, 225),
        }):Play()
        TweenService:Create(boxScale, pikanInfo, { Scale = 1.08 }):Play()

        for _, ray in ipairs(bulbParts.Rays) do
            TweenService:Create(ray.Frame, pikanInfo, {
                BackgroundColor3 = Color3.fromRGB(255, 250, 210),
                BackgroundTransparency = 0,
            }):Play()
            TweenService:Create(ray.Stroke, pikanInfo, {
                Transparency = 0,
            }):Play()
        end

        bulbParts.KiraSpark.Rotation = -25
        TweenService:Create(bulbParts.KiraSpark, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(26, 26),
            Rotation = 45,
        }):Play()
        TweenService:Create(bulbParts.KiraV, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0,
        }):Play()
        TweenService:Create(bulbParts.KiraH, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0,
        }):Play()

        task.wait(0.22)

        TweenService:Create(bulbParts.PikanGlow, TweenInfo.new(0.45, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
            Size = UDim2.fromOffset(48, 48),
            BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(bulbParts.Glass, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            BackgroundColor3 = Color3.fromRGB(245, 248, 255),
        }):Play()
        TweenService:Create(boxScale, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Scale = 1,
        }):Play()
        TweenService:Create(bulbParts.KiraV, TweenInfo.new(0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
        }):Play()
        TweenService:Create(bulbParts.KiraH, TweenInfo.new(0.32, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
        }):Play()
        for _, ray in ipairs(bulbParts.Rays) do
            TweenService:Create(ray.Frame, TweenInfo.new(0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 0.15,
            }):Play()
        end

        task.wait(0.55)

        local exitInfo = TweenInfo.new(0.42, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        TweenService:Create(dimBackdrop, exitInfo, { BackgroundTransparency = 1 }):Play()
        TweenService:Create(iconBox, exitInfo, {
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0.5) - UDim2.fromOffset(0, 10)
        }):Play()
        TweenService:Create(stroke, exitInfo, { Transparency = 1 }):Play()
        TweenService:Create(boxScale, exitInfo, { Scale = 0.85 }):Play()
        setBulbTransparency(bulbParts, exitInfo, {
            main = 1,
            rays = 1,
            glow = 1,
            kira = 1,
        })

        task.wait(0.45)

        keepDisabled = false
        if splashGui and splashGui.Parent then
            splashGui:Destroy()
        end

        if not obsGui or not obsGui.Parent then
            obsGui, obsFrame = findObsidianTargets(winObj, splashGui)
        end

        if obsGui and obsGui.Parent then
            pcall(function()
                obsGui.Enabled = (origGuiEnabled ~= false)
            end)
        end

        if obsFrame and obsFrame.Parent then
            pcall(function()
                obsFrame.Visible = true
                local origPos = obsFrame.Position
                obsFrame.Position = origPos + UDim2.fromOffset(0, 14)

                local sc = obsFrame:FindFirstChildOfClass("UIScale")
                local createdScale = false
                local origScale = 1
                if not sc then
                    sc = Instance.new("UIScale")
                    sc.Scale = 0.95
                    sc.Parent = obsFrame
                    createdScale = true
                else
                    origScale = sc.Scale
                    sc.Scale = origScale * 0.95
                end

                local uiInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                TweenService:Create(obsFrame, uiInfo, { Position = origPos }):Play()
                local tweenScale = TweenService:Create(sc, uiInfo, { Scale = origScale })
                tweenScale:Play()

                if createdScale then
                    tweenScale.Completed:Connect(function()
                        if sc and sc.Parent then sc:Destroy() end
                    end)
                end
            end)
        end

        task.wait(0.52)
        UiSplashFinished = true
        Library:Notify({
            Title = "<b>Unix</b>",
            Description = "Script loaded successfully",
            Time = 3,
        })
    end)
end

playCleanIconThenUi(Window)

local Tabs = {
    Home     = Window:AddTab("Home", "home"),
    Target   = Window:AddTab("Target", "target"),
    Blobman  = Window:AddTab("Blobman", "user"),
    Defense  = Window:AddTab("Defense", "shield"),
    Visuals  = Window:AddTab("Visuals", "eye"),
    Server   = Window:AddTab("Server", "server"),
    Settings = Window:AddTab("Settings", "settings"),
}

-- =====================================================
-- Unix 左タブ：確定選択されたタブのみ角丸枠表示＆アイコン回転
-- =====================================================
do
	local TAB_BOX_SIZE = UDim2.fromOffset(32, 32)
	local TAB_BOX_ACTIVE_SIZE = UDim2.fromOffset(34, 34)
	local TAB_SQUARE_RADIUS = UDim.new(0, 8)
	local TAB_SPIN_SPEED = 180
	local TAB_NAMES = {
		Home = true,
		Target = true,
		Blobman = true,
		Defense = true,
		Visuals = true,
		Server = true,
		Settings = true,
	}

	local hookedButtons = setmetatable({}, { __mode = "k" })
	local tabEntries = {}
	local activeTabBtn = nil
	local activeSpinIcons = {}
	local allIcons = setmetatable({}, { __mode = "k" })
	local spinAngle = 0
	local lastRescanTime = 0

	local function getGuiRoots()
		local roots = {}
		pcall(function()
			if CoreGui then table.insert(roots, CoreGui) end
		end)
		local pg = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pg then table.insert(roots, pg) end
		return roots
	end

	local function destroyAllTabRoundedBoxesExceptActive()
		for _, root in ipairs(getGuiRoots()) do
			pcall(function()
				for _, desc in ipairs(root:GetDescendants()) do
					if desc.Name == "TabRoundedBox" then
						if not activeTabBtn or not desc:IsDescendantOf(activeTabBtn) then
							desc:Destroy()
						end
					end
				end
			end)
		end
	end

	local function resetNonActiveIconRotations()
		local activeSet = {}
		for _, obj in ipairs(activeSpinIcons) do
			if obj and obj.Parent then
				activeSet[obj] = true
			end
		end

		for iconObj in pairs(allIcons) do
			if iconObj and iconObj.Parent and not activeSet[iconObj] then
				pcall(function()
					iconObj.Rotation = 0
				end)
			end
		end
	end

	local function ensureActiveBox(btn)
		if not btn or not btn.Parent then return nil end
		destroyAllTabRoundedBoxesExceptActive()

		local existing = btn:FindFirstChild("TabRoundedBox")
		if not existing then
			existing = Instance.new("Frame")
			existing.Name = "TabRoundedBox"
			existing.AnchorPoint = Vector2.new(0.5, 0.5)
			existing.Position = UDim2.fromScale(0.5, 0.5)
			existing.Size = TAB_BOX_SIZE
			existing.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			existing.BackgroundTransparency = 0.88
			existing.BorderSizePixel = 0
			existing.ZIndex = math.max(1, btn.ZIndex - 1)
			existing.Parent = btn

			local corner = Instance.new("UICorner")
			corner.CornerRadius = TAB_SQUARE_RADIUS
			corner.Parent = existing

			local stroke = Instance.new("UIStroke")
			stroke.Name = "BoxStroke"
			stroke.Color = Color3.fromRGB(255, 255, 255)
			stroke.Thickness = 1.6
			stroke.Transparency = 0.15
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			stroke.Parent = existing
		end
		existing.Visible = true
		return existing
	end

	local function isOtherTabDescendant(desc, currentBtn)
		for _, entry in ipairs(tabEntries) do
			local otherBtn = entry.Button
			if otherBtn and otherBtn ~= currentBtn then
				if desc == otherBtn or desc:IsDescendantOf(otherBtn) then
					return true
				end
			end
		end
		return false
	end

	local function isIconObject(desc, box)
		if not desc or not desc:IsA("GuiObject") then return false end
		if desc == box then return false end
		if desc.Name == "TabRoundedBox" or desc.Name == "BoxStroke" or desc.Name == "UnixRoundedCorner" then
			return false
		end
		if desc:IsA("UICorner") or desc:IsA("UIStroke") or desc:IsA("UIPadding") or desc:IsA("UIListLayout") or desc:IsA("UIGridLayout") or desc:IsA("UIScale") then
			return false
		end
		if desc:IsA("ImageLabel") or desc:IsA("ImageButton") then
			return true
		end
		if desc:IsA("TextLabel") then
			local txt = desc.Text
			if txt and TAB_NAMES[txt] then
				return false
			end
			if txt and txt ~= "" and #txt <= 4 then
				return true
			end
		end
		if desc.Name:lower():find("icon") then
			return true
		end
		local sz = desc.AbsoluteSize
		if sz.X > 0 and sz.Y > 0 and sz.X <= 36 and sz.Y <= 36 then
			return true
		end
		return false
	end

	local function collectTabIcons(btn)
		local found = {}
		local seen = {}
		if not btn or not btn.Parent then return found end

		local box = btn:FindFirstChild("TabRoundedBox")

		local function scanContainer(container)
			if not container or not container.Parent then return end
			for _, desc in ipairs(container:GetDescendants()) do
				if not seen[desc] and desc ~= btn and not isOtherTabDescendant(desc, btn) then
					if isIconObject(desc, box) then
						allIcons[desc] = true
						seen[desc] = true
						table.insert(found, desc)
					end
				end
			end
		end

		scanContainer(btn)
		if #found == 0 and btn.Parent and btn.Parent:IsA("GuiObject") then
			scanContainer(btn.Parent)
		end

		return found
	end

	local function syncActiveTabVisuals()
		if not activeTabBtn or not activeTabBtn.Parent then
			activeSpinIcons = {}
			destroyAllTabRoundedBoxesExceptActive()
			resetNonActiveIconRotations()
			return
		end

		ensureActiveBox(activeTabBtn)
		activeSpinIcons = collectTabIcons(activeTabBtn)
		resetNonActiveIconRotations()
	end

	local function stepTabSpin(dt)
		if not activeTabBtn or not activeTabBtn.Parent then
			resetNonActiveIconRotations()
			return
		end

		local now = os.clock()
		if #activeSpinIcons == 0 or (now - lastRescanTime) >= 0.25 then
			lastRescanTime = now
			activeSpinIcons = collectTabIcons(activeTabBtn)
			resetNonActiveIconRotations()
		end

		spinAngle = (spinAngle + TAB_SPIN_SPEED * dt) % 360

		for i = #activeSpinIcons, 1, -1 do
			local iconObj = activeSpinIcons[i]
			if iconObj and iconObj.Parent then
				pcall(function()
					iconObj.Rotation = spinAngle
				end)
			else
				table.remove(activeSpinIcons, i)
			end
		end
	end

	RunService.RenderStepped:Connect(stepTabSpin)
	RunService.Heartbeat:Connect(stepTabSpin)

	local function findTabButtonFromDescendant(desc)
		local cur = desc
		for _ = 1, 7 do
			if not cur then break end
			if cur:IsA("GuiButton") then
				return cur
			end
			cur = cur.Parent
		end
		return nil
	end

	local function selectTabButton(newBtn)
		if not newBtn or not newBtn.Parent then return end

		activeTabBtn = newBtn
		lastRescanTime = os.clock()
		activeSpinIcons = {}

		local activeBox = ensureActiveBox(activeTabBtn)
		if activeBox then
			local stroke = activeBox:FindFirstChildOfClass("UIStroke")
			activeBox.Size = TAB_BOX_SIZE
			activeBox.BackgroundTransparency = 0.96
			TweenService:Create(activeBox, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				BackgroundTransparency = 0.88,
				Size = TAB_BOX_ACTIVE_SIZE,
			}):Play()

			if stroke then
				stroke.Transparency = 0.5
				TweenService:Create(stroke, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Transparency = 0.15,
					Thickness = 1.6,
				}):Play()
			end
		end

		activeSpinIcons = collectTabIcons(activeTabBtn)
		resetNonActiveIconRotations()
	end

	local function registerTabButton(btn, tabName)
		if not btn or hookedButtons[btn] then return end
		hookedButtons[btn] = true
		table.insert(tabEntries, { Button = btn, Name = tabName })

		for _, desc in ipairs(btn:GetDescendants()) do
			if isIconObject(desc, nil) then
				allIcons[desc] = true
			end
		end

		if btn:IsA("GuiButton") then
			btn.Activated:Connect(function()
				task.defer(function()
					selectTabButton(btn)
				end)
			end)
			btn.MouseButton1Click:Connect(function()
				task.defer(function()
					selectTabButton(btn)
				end)
			end)
		end
	end

	local function hookTabObjectIfPossible(tabObj, tabName)
		if type(tabObj) ~= "table" then return end
		for _, k in ipairs({ "Button", "TabButton", "Holder", "Instance", "Frame", "Gui" }) do
			local v = tabObj[k]
			if typeof(v) == "Instance" then
				if v:IsA("GuiButton") then
					registerTabButton(v, tabName)
				elseif v:IsA("GuiObject") then
					local btn = findTabButtonFromDescendant(v)
					if btn then registerTabButton(btn, tabName) end
				end
			end
		end
	end

	local function selectHomeTabByDefault()
		if Tabs and Tabs.Home then
			pcall(function()
				if type(Tabs.Home.Select) == "function" then
					Tabs.Home:Select()
				elseif type(Tabs.Home.Show) == "function" then
					Tabs.Home:Show()
				elseif Window and type(Window.SelectTab) == "function" then
					Window:SelectTab(Tabs.Home)
				end
			end)
		end

		local homeBtn = nil
		for _, entry in ipairs(tabEntries) do
			if entry.Name == "Home" and entry.Button and entry.Button.Parent then
				homeBtn = entry.Button
				break
			end
		end
		if not homeBtn then
			for _, root in ipairs(getGuiRoots()) do
				pcall(function()
					for _, desc in ipairs(root:GetDescendants()) do
						if desc:IsA("TextLabel") and desc.Text == "Home" then
							local btn = findTabButtonFromDescendant(desc)
							if btn then
								homeBtn = btn
								break
							end
						end
					end
				end)
				if homeBtn then break end
			end
		end
		if homeBtn then
			selectTabButton(homeBtn)
		elseif #tabEntries > 0 and not activeTabBtn then
			selectTabButton(tabEntries[1].Button)
		end
	end

	local function scanAndHookUnixTabs()
		if type(Tabs) == "table" then
			for tName, tObj in pairs(Tabs) do
				hookTabObjectIfPossible(tObj, tName)
			end
		end

		for _, root in ipairs(getGuiRoots()) do
			pcall(function()
				for _, desc in ipairs(root:GetDescendants()) do
					if desc:IsA("TextLabel") and TAB_NAMES[desc.Text] then
						local btn = findTabButtonFromDescendant(desc)
						if btn then
							registerTabButton(btn, desc.Text)
						end
					end
				end
			end)
		end

		if not activeTabBtn then
			selectHomeTabByDefault()
		else
			syncActiveTabVisuals()
		end
	end

	task.spawn(function()
		for _ = 1, 30 do
			scanAndHookUnixTabs()
			if #tabEntries >= 7 then break end
			task.wait(0.25)
		end
		task.wait(0.4)
		selectHomeTabByDefault()
	end)
end

ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetFolder("UnixConfig")
SaveManager:SetFolder("UnixConfig/Configs")

ThemeManager:SetDefaultTheme({
    AccentColor = Color3.fromRGB(255, 255, 255),
    OutlineColor = Color3.fromRGB(50, 50, 50),
    BackgroundColor = Color3.fromRGB(10, 10, 10),
    MainColor = Color3.fromRGB(20, 20, 20),
    FontColor = Color3.fromRGB(255, 255, 255),
    FontFace = "Gotham",
})

-- =====================================================
-- Home タブ（アバター画像＋プロフィールカード＋右カラム）
-- =====================================================
local HomeGroup = Tabs.Home:AddLeftGroupbox("Profile", "user")

local function findGroupboxContentContainer(groupbox)
    if type(groupbox) == "table" then
        for _, key in ipairs({ "Container", "Holder", "Content", "Elements", "Frame", "Instance" }) do
            local val = groupbox[key]
            if typeof(val) == "Instance" and (val:IsA("Frame") or val:IsA("ScrollingFrame")) then
                return val
            end
        end
    end
    return nil
end

local function loadPlayerAvatar(avatarImage, fallbackTextLabel, userId)
    local uidStr = tostring(userId)
    local candidates = {
        "rbxthumb://type=AvatarHeadShot&id=" .. uidStr .. "&w=150&h=150",
        "rbxthumb://type=AvatarHeadShot&id=" .. uidStr .. "&w=100&h=100",
        "rbxthumb://type=AvatarHeadShot&id=" .. uidStr .. "&w=420&h=420",
        "rbxthumb://type=Avatar&id=" .. uidStr .. "&w=150&h=150",
    }

    for attempt = 1, 5 do
        if not avatarImage or not avatarImage.Parent then return end

        local ok, content, isReady = pcall(function()
            return Players:GetUserThumbnailAsync(
                userId,
                Enum.ThumbnailType.AvatarHeadShot,
                Enum.ThumbnailSize.Size150x150
            )
        end)

        if ok and type(content) == "string" and content ~= "" then
            avatarImage.Image = content
            if isReady then
                if fallbackTextLabel then fallbackTextLabel.Visible = false end
                return
            end
        end

        task.wait(0.6)
    end

    for _, thumbUrl in ipairs(candidates) do
        if not avatarImage or not avatarImage.Parent then return end
        avatarImage.Image = thumbUrl
        task.wait(0.35)
        if avatarImage.IsLoaded then
            if fallbackTextLabel then fallbackTextLabel.Visible = false end
            return
        end
    end

    if fallbackTextLabel and avatarImage and avatarImage.Parent then
        local nameSrc = LocalPlayer.DisplayName ~= "" and LocalPlayer.DisplayName or LocalPlayer.Name
        fallbackTextLabel.Text = string.sub(nameSrc, 1, 1):upper()
        fallbackTextLabel.Visible = true
    end
end

local function buildAvatarCard(groupbox)
    local targetParent = findGroupboxContentContainer(groupbox)
    if not targetParent then return end

    local card = Instance.new("Frame")
    card.Name = "UnixAvatarCard"
    card.Size = UDim2.new(1, 0, 0, 76)
    card.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
    card.BackgroundTransparency = 0.15
    card.BorderSizePixel = 0
    card.LayoutOrder = -100
    card.Parent = targetParent

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 8)
    cardCorner.Parent = card

    local cardStroke = Instance.new("UIStroke")
    cardStroke.Color = Color3.fromRGB(90, 105, 145)
    cardStroke.Thickness = 1
    cardStroke.Transparency = 0.45
    cardStroke.Parent = card

    local avatarHolder = Instance.new("Frame")
    avatarHolder.Name = "AvatarHolder"
    avatarHolder.AnchorPoint = Vector2.new(0, 0.5)
    avatarHolder.Position = UDim2.new(0, 10, 0.5, 0)
    avatarHolder.Size = UDim2.fromOffset(56, 56)
    avatarHolder.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
    avatarHolder.BorderSizePixel = 0
    avatarHolder.ClipsDescendants = true
    avatarHolder.Parent = card

    local avatarHolderCorner = Instance.new("UICorner")
    avatarHolderCorner.CornerRadius = UDim.new(1, 0)
    avatarHolderCorner.Parent = avatarHolder

    local avatarStroke = Instance.new("UIStroke")
    avatarStroke.Color = Color3.fromRGB(175, 205, 255)
    avatarStroke.Thickness = 1.5
    avatarStroke.Transparency = 0.25
    avatarStroke.Parent = avatarHolder

    local fallbackLabel = Instance.new("TextLabel")
    fallbackLabel.Name = "FallbackInitial"
    fallbackLabel.Size = UDim2.fromScale(1, 1)
    fallbackLabel.BackgroundTransparency = 1
    fallbackLabel.Text = ""
    fallbackLabel.TextColor3 = Color3.fromRGB(220, 232, 255)
    fallbackLabel.TextSize = 22
    fallbackLabel.Font = Enum.Font.GothamBold
    fallbackLabel.Visible = false
    fallbackLabel.ZIndex = 2
    fallbackLabel.Parent = avatarHolder

    local avatarImage = Instance.new("ImageLabel")
    avatarImage.Name = "AvatarImage"
    avatarImage.Size = UDim2.fromScale(1, 1)
    avatarImage.BackgroundTransparency = 1
    avatarImage.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(LocalPlayer.UserId) .. "&w=150&h=150"
    avatarImage.ImageTransparency = 0
    avatarImage.ScaleType = Enum.ScaleType.Crop
    avatarImage.ZIndex = 3
    avatarImage.Parent = avatarHolder

    local avatarImageCorner = Instance.new("UICorner")
    avatarImageCorner.CornerRadius = UDim.new(1, 0)
    avatarImageCorner.Parent = avatarImage

    task.spawn(function()
        loadPlayerAvatar(avatarImage, fallbackLabel, LocalPlayer.UserId)
    end)

    local infoFrame = Instance.new("Frame")
    infoFrame.Name = "InfoFrame"
    infoFrame.Position = UDim2.new(0, 76, 0, 10)
    infoFrame.Size = UDim2.new(1, -84, 1, -20)
    infoFrame.BackgroundTransparency = 1
    infoFrame.Parent = card

    local displayLabel = Instance.new("TextLabel")
    displayLabel.Name = "DisplayNameLabel"
    displayLabel.Size = UDim2.new(1, 0, 0, 20)
    displayLabel.Position = UDim2.new(0, 0, 0, 0)
    displayLabel.BackgroundTransparency = 1
    displayLabel.Text = LocalPlayer.DisplayName
    displayLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    displayLabel.TextSize = 15
    displayLabel.Font = Enum.Font.GothamBold
    displayLabel.TextXAlignment = Enum.TextXAlignment.Left
    displayLabel.TextTruncate = Enum.TextTruncate.AtEnd
    displayLabel.Parent = infoFrame

    local handleLabel = Instance.new("TextLabel")
    handleLabel.Name = "HandleLabel"
    handleLabel.Size = UDim2.new(1, 0, 0, 16)
    handleLabel.Position = UDim2.new(0, 0, 0, 20)
    handleLabel.BackgroundTransparency = 1
    handleLabel.Text = "@" .. LocalPlayer.Name
    handleLabel.TextColor3 = Color3.fromRGB(165, 178, 205)
    handleLabel.TextSize = 12
    handleLabel.Font = Enum.Font.Gotham
    handleLabel.TextXAlignment = Enum.TextXAlignment.Left
    handleLabel.TextTruncate = Enum.TextTruncate.AtEnd
    handleLabel.Parent = infoFrame

    local idLabel = Instance.new("TextLabel")
    idLabel.Name = "UserIdLabel"
    idLabel.Size = UDim2.new(1, 0, 0, 16)
    idLabel.Position = UDim2.new(0, 0, 0, 38)
    idLabel.BackgroundTransparency = 1
    idLabel.Text = "UserId: " .. tostring(LocalPlayer.UserId)
    idLabel.TextColor3 = Color3.fromRGB(130, 140, 160)
    idLabel.TextSize = 11
    idLabel.Font = Enum.Font.GothamMedium
    idLabel.TextXAlignment = Enum.TextXAlignment.Left
    idLabel.Parent = infoFrame
end

buildAvatarCard(HomeGroup)

HomeGroup:AddDivider()
local serverCountLabel = HomeGroup:AddLabel("Players in Server: " .. #Players:GetPlayers() .. " / " .. Players.MaxPlayers)
local sessionStartTick = os.clock()
local sessionTimeLabel = HomeGroup:AddLabel("Session Time: 00:00")

local function refreshServerInfo()
    pcall(function()
        serverCountLabel:SetText("Players in Server: " .. #Players:GetPlayers() .. " / " .. Players.MaxPlayers)
    end)
end

Players.PlayerAdded:Connect(refreshServerInfo)
Players.PlayerRemoving:Connect(refreshServerInfo)

task.spawn(function()
    while sessionTimeLabel do
        local elapsed = math.floor(os.clock() - sessionStartTick)
        local mins = math.floor(elapsed / 60)
        local secs = elapsed % 60
        pcall(function()
            sessionTimeLabel:SetText(string.format("Session Time: %02d:%02d", mins, secs))
        end)
        task.wait(1)
    end
end)

local ActiveStatusGroup = Tabs.Home:AddRightGroupbox("Active Status", "activity")
local activeCountLabel = ActiveStatusGroup:AddLabel("Active Features: 0")
local activeListLabel = ActiveStatusGroup:AddLabel("None")

local QuickActionsGroup = Tabs.Home:AddRightGroupbox("Quick Actions", "zap")

local function applyDropdownValues(dropdown, names)
    if not dropdown or type(names) ~= "table" then return false end
    local okAny = false
    for _, methodName in ipairs({ "Refresh", "SetValues", "Update", "Reload" }) do
        local fn = dropdown[methodName]
        if type(fn) == "function" then
            local ok = pcall(function()
                fn(dropdown, names)
            end)
            if ok then
                okAny = true
            end
        end
    end
    return okAny
end

-- =====================================================
-- Target タブ (グラブキック)
-- =====================================================
local TargetGroup = Tabs.Target:AddLeftGroupbox("Grab Kick (BETA)", "crosshair")

local GE = ReplicatedStorage:WaitForChild("GrabEvents")
local SetNetworkOwner = GE:WaitForChild("SetNetworkOwner")
local DestroyGrabLine = GE:FindFirstChild("DestroyGrabLine")
local CreateLineRemote = GE:FindFirstChild("CreateGrabLine")
local SpawnToyRemote = ReplicatedStorage:WaitForChild("MenuToys"):WaitForChild("SpawnToyRemoteFunction")

local GrabKickState = {
    Enabled = false,
    SelectedTargetName = nil,
    Distance = 25,
    LagBurst = 18,
    LagInterval = 0.02,
    PaletteBusy = false,
    PaletteItem = nil,
    PaletteConn = nil,
    RunTask = nil,
    LagRunning = false,
}

local function getPlayerNames()
    local names = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            table.insert(names, player.DisplayName .. " (@" .. player.Name .. ")")
        end
    end
    return names
end

local function findPlayerByDisplay(displayStr)
    if not displayStr or displayStr == "" then return nil end
    for _, p in ipairs(Players:GetPlayers()) do
        if (p.DisplayName .. " (@" .. p.Name .. ")") == displayStr then
            return p
        end
    end
    return nil
end

local TargetDropdown

local function syncGrabKickDropdown(names)
    if not names then names = getPlayerNames() end
    local currentPlayer = GrabKickState.SelectedTargetName and Players:FindFirstChild(GrabKickState.SelectedTargetName) or nil
    if not currentPlayer then
        GrabKickState.SelectedTargetName = nil
        if TargetDropdown and TargetDropdown.SetValue then
            pcall(function() TargetDropdown:SetValue("") end)
        end
        return
    end
    local expectedLabel = currentPlayer.DisplayName .. " (@" .. currentPlayer.Name .. ")"
    local stillInList = false
    for _, label in ipairs(names) do
        if label == expectedLabel then
            stillInList = true
            break
        end
    end
    if not stillInList then
        GrabKickState.SelectedTargetName = nil
        if TargetDropdown and TargetDropdown.SetValue then
            pcall(function() TargetDropdown:SetValue("") end)
        end
    elseif TargetDropdown and TargetDropdown.SetValue then
        pcall(function() TargetDropdown:SetValue(expectedLabel) end)
    end
end

local function refreshGrabKickList(showNotify)
    local names = getPlayerNames()
    applyDropdownValues(TargetDropdown, names)
    syncGrabKickDropdown(names)
    if showNotify then
        Library:Notify({ Title = "Unix", Description = "リストを更新しました", Time = 2 })
    end
end

local function TeleportAndClaim(targetPlayer, myRoot)
    if not targetPlayer.Character or not myRoot then return end
    markBlackholeTarget(targetPlayer)
    local tRoot = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not tRoot then return end
    local savedCF = myRoot.CFrame
    myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 2)
    for _ = 1, 15 do SetNetworkOwner:FireServer(tRoot, tRoot.CFrame); task.wait() end
    myRoot.CFrame = savedCF
end

local function SpawnPallet()
    if GrabKickState.PaletteBusy then return nil end
    GrabKickState.PaletteBusy = true
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local hrp = char:WaitForChild("HumanoidRootPart")
    local w = 0
    while (LocalPlayer:FindFirstChild("InPlot") and LocalPlayer.InPlot.Value and LocalPlayer:FindFirstChild("InOwnedPlot") and not LocalPlayer.InOwnedPlot.Value) and w < 50 do task.wait(0.1); w = w + 1 end
    w = 0
    while LocalPlayer:FindFirstChild("CanSpawnToy") and not LocalPlayer.CanSpawnToy.Value and w < 50 do task.wait(0.1); w = w + 1 end
    local spawnCF = hrp.CFrame * CFrame.new(0, 14, 20)
    local folder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
    if not folder then folder = Workspace:FindFirstChild("PlotItems") if folder then folder = folder:FindFirstChild("Plot1") end end
    if not folder then folder = Workspace end
    local spawned = nil
    local conn = folder.ChildAdded:Connect(function(c) if c.Name == "PalletLightBrown" then spawned = c end end)
    task.spawn(function() pcall(function() SpawnToyRemote:InvokeServer("PalletLightBrown", spawnCF, Vector3.zero) end) end)
    local t0 = tick()
    repeat task.wait(0.05) until spawned or (tick() - t0) > 5
    if conn then conn:Disconnect() end
    if not spawned then GrabKickState.PaletteBusy = false return nil end
    local sp = spawned:FindFirstChild("SoundPart") or spawned:WaitForChild("SoundPart", 3)
    if not sp then pcall(function() spawned:Destroy() end) GrabKickState.PaletteBusy = false return nil end
    local gotOwner = false
    for _ = 1, 20 do pcall(function() SetNetworkOwner:FireServer(sp, sp.CFrame) end) task.wait(0.05) if sp:FindFirstChild("PartOwner") then gotOwner = true break end end
    if not gotOwner then pcall(function() spawned:Destroy() end) GrabKickState.PaletteBusy = false return nil end
    for _, v in pairs(spawned:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false; v.Transparency = 0.8 end end
    spawned.Name = "RagdollPalete"
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(0, math.huge, 0)
    bv.Velocity = Vector3.new(0, 900, 0)
    bv.Parent = sp
    GrabKickState.PaletteBusy = false
    return spawned
end

local function StartLagSpam()
    if GrabKickState.LagRunning or not CreateLineRemote then return end
    GrabKickState.LagRunning = true
    task.spawn(function()
        while GrabKickState.LagRunning do
            local target = GrabKickState.SelectedTargetName and Players:FindFirstChild(GrabKickState.SelectedTargetName)
            if not target or not target.Parent then
                GrabKickState.LagRunning = false
                break
            end
            local spawnLoc = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChild("Spawn") or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
            if spawnLoc then
                local burst = math.max(1, math.floor(GrabKickState.LagBurst or 18))
                for _ = 1, burst do
                    if not GrabKickState.LagRunning then break end
                    pcall(function()
                        CreateLineRemote:FireServer(spawnLoc, CFrame.new(math.random(-2010000000, 2000000001), 0, math.random(-2008100000, 2000200000)))
                    end)
                end
            end
            task.wait(math.max(0.01, GrabKickState.LagInterval or 0.02))
        end
    end)
end
local function StopLagSpam() GrabKickState.LagRunning = false end

local function StartGrabKickLoop()
    if GrabKickState.RunTask then pcall(function() task.cancel(GrabKickState.RunTask) end) GrabKickState.RunTask = nil end
    GrabKickState.RunTask = task.spawn(function()
        while GrabKickState.Enabled do
            local target = GrabKickState.SelectedTargetName and Players:FindFirstChild(GrabKickState.SelectedTargetName)
            local myChar = LocalPlayer.Character
            local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if target and myRoot and target.Character then
                markBlackholeTarget(target)
                local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
                if tRoot then
                    if (myRoot.Position - tRoot.Position).Magnitude > GrabKickState.Distance then TeleportAndClaim(target, myRoot) end
                    for _ = 1, 5 do pcall(function() SetNetworkOwner:FireServer(tRoot, tRoot.CFrame) end) end
                    if DestroyGrabLine then DestroyGrabLine:FireServer(tRoot) end
                    tRoot.AssemblyLinearVelocity = Vector3.zero
                    tRoot.AssemblyAngularVelocity = Vector3.zero
                    local bp = tRoot:FindFirstChild("ControlBP")
                    if not bp then bp = Instance.new("BodyPosition") bp.Name = "ControlBP" bp.MaxForce = Vector3.new(math.huge, math.huge, math.huge) bp.P = 800000 bp.Parent = tRoot end
                    bp.Position = myRoot.Position + Vector3.new(5, 10, 5)
                end
            end
            RunService.RenderStepped:Wait()
        end
        local target = GrabKickState.SelectedTargetName and Players:FindFirstChild(GrabKickState.SelectedTargetName)
        if target and target.Character then
            local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
            if tRoot and tRoot:FindFirstChild("ControlBP") then tRoot.ControlBP:Destroy() end
        end
    end)
end

local function StartPaletteLoop()
    if GrabKickState.PaletteConn then GrabKickState.PaletteConn:Disconnect() GrabKickState.PaletteConn = nil end
    GrabKickState.PaletteConn = RunService.RenderStepped:Connect(function()
        if not GrabKickState.Enabled or not GrabKickState.SelectedTargetName then return end
        local target = Players:FindFirstChild(GrabKickState.SelectedTargetName)
        if not target or not target.Character then return end
        markBlackholeTarget(target)
        local tRoot = target.Character:FindFirstChild("HumanoidRootPart")
        local tHum = target.Character:FindFirstChild("Humanoid")
        if not tRoot or not tHum then return end
        if GrabKickState.PaletteItem and GrabKickState.PaletteItem:IsDescendantOf(Workspace) then
            local sp = GrabKickState.PaletteItem:FindFirstChild("SoundPart")
            if sp then if not sp:FindFirstChild("PartOwner") then GrabKickState.PaletteItem:Destroy() GrabKickState.PaletteItem=nil end else GrabKickState.PaletteItem:Destroy() GrabKickState.PaletteItem=nil end
        end
        if not GrabKickState.PaletteBusy and (not GrabKickState.PaletteItem or not GrabKickState.PaletteItem:IsDescendantOf(Workspace)) then
            local folder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
            GrabKickState.PaletteItem = folder and folder:FindFirstChild("RagdollPalete") or SpawnPallet()
        end
        if GrabKickState.PaletteItem and GrabKickState.PaletteItem:FindFirstChild("SoundPart") then
            local rag = tHum:FindFirstChild("Ragdolled")
            if rag and not rag.Value then GrabKickState.PaletteItem.SoundPart.Position = tRoot.Position end
        end
    end)
end

TargetDropdown = TargetGroup:AddDropdown("TargetPlayer", {
    Text = "ターゲットを選択",
    Values = getPlayerNames(),
    Default = "",
    Callback = function(Value)
        local p = findPlayerByDisplay(Value)
        GrabKickState.SelectedTargetName = p and p.Name or nil
        if p then markBlackholeTarget(p) end
    end,
})
local oldDropdownFunc = TargetDropdown.Open
TargetDropdown.Open = function(self, ...) refreshGrabKickList(false) return oldDropdownFunc(self, ...) end

TargetGroup:AddButton({
    Text = "プレイヤーリストを更新",
    Func = function() refreshGrabKickList(true) end,
})

TargetGroup:AddSlider("GrabKickDistance", {
    Text = "テレポート距離",
    Default = 25,
    Min = 5,
    Max = 100,
    Rounding = 0,
    Callback = function(Value)
        GrabKickState.Distance = Value
    end,
})

TargetGroup:AddSlider("GrabKickLagBurst", {
    Text = "Lag 送信回数",
    Default = 18,
    Min = 1,
    Max = 120,
    Rounding = 0,
    Callback = function(Value)
        GrabKickState.LagBurst = Value
    end,
})

TargetGroup:AddSlider("GrabKickLagIntervalMs", {
    Text = "Lag 送信間隔 (ms)",
    Default = 20,
    Min = 10,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        GrabKickState.LagInterval = Value / 1000
    end,
})

TargetGroup:AddToggle("GrabKickToggle", {
    Text = "Grab Kick",
    Default = false,
    Callback = function(Value)
        GrabKickState.Enabled = Value
        if Value then
            if not GrabKickState.SelectedTargetName or not Players:FindFirstChild(GrabKickState.SelectedTargetName) then
                Library:Notify({ Title = "Error", Description = "ターゲットを選択してください", Time = 3 })
                GrabKickState.Enabled = false
                if Library.Options.GrabKickToggle then
                    pcall(function() Library.Options.GrabKickToggle:SetValue(false) end)
                end
                return
            end
            local p = Players:FindFirstChild(GrabKickState.SelectedTargetName)
            if p then markBlackholeTarget(p) end
            StartLagSpam()
            StartGrabKickLoop()
            StartPaletteLoop()
            Library:Notify({ Title = "Unix", Description = "Grab Kick を開始しました", Time = 2 })
        else
            StopLagSpam()
            if GrabKickState.RunTask then pcall(function() task.cancel(GrabKickState.RunTask) end) GrabKickState.RunTask = nil end
            if GrabKickState.PaletteConn then pcall(function() GrabKickState.PaletteConn:Disconnect() end) GrabKickState.PaletteConn = nil end
            if GrabKickState.PaletteItem then pcall(function() GrabKickState.PaletteItem:Destroy() end) GrabKickState.PaletteItem = nil end
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr.Character then
                    local tRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                    if tRoot and tRoot:FindFirstChild("ControlBP") then
                        pcall(function() tRoot.ControlBP:Destroy() end)
                    end
                end
            end
            Library:Notify({ Title = "Unix", Description = "Grab Kick を停止しました", Time = 2 })
        end
    end,
})

Players.PlayerAdded:Connect(function() task.wait(0.5) refreshGrabKickList(false) end)

-- =====================================================
-- Blobman タブ (Drift Kick + Drift Kick All)
-- =====================================================
local BlobGroup = Tabs.Blobman:AddLeftGroupbox("Drift Kick", "user")
local orbitRunning = false
local selectedActionTargetName = ""
local radius = 19
local speed = 12
local heightOffset = 0
local angle = 0
local currentLoopId = 0
local playerMap = {}

local function getPlayerNamesBlob()
    local names = {} playerMap = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local displayStr = player.DisplayName .. " (@" .. player.Name .. ")"
            table.insert(names, displayStr) playerMap[displayStr] = player.Name
        end
    end
    return names
end

local TargetDropdownBlob = BlobGroup:AddDropdown("DriftTarget", {
    Text = "ターゲットを選択",
    Values = getPlayerNamesBlob(),
    Default = "",
    Callback = function(Value)
        selectedActionTargetName = playerMap[Value] or ""
        if selectedActionTargetName ~= "" then
            local p = Players:FindFirstChild(selectedActionTargetName)
            if p then markBlackholeTarget(p) end
        end
    end,
})

local function syncDriftKickDropdown(names)
    if not names then names = getPlayerNamesBlob() end
    local currentPlayer = (selectedActionTargetName ~= "") and Players:FindFirstChild(selectedActionTargetName) or nil
    if not currentPlayer then
        selectedActionTargetName = ""
        if TargetDropdownBlob and TargetDropdownBlob.SetValue then
            pcall(function() TargetDropdownBlob:SetValue("") end)
        end
        return
    end
    local expectedLabel = currentPlayer.DisplayName .. " (@" .. currentPlayer.Name .. ")"
    local stillInList = false
    for _, label in ipairs(names) do
        if label == expectedLabel then
            stillInList = true
            break
        end
    end
    if not stillInList then
        selectedActionTargetName = ""
        if TargetDropdownBlob and TargetDropdownBlob.SetValue then
            pcall(function() TargetDropdownBlob:SetValue("") end)
        end
    elseif TargetDropdownBlob and TargetDropdownBlob.SetValue then
        pcall(function() TargetDropdownBlob:SetValue(expectedLabel) end)
    end
end

local function refreshDriftKickList(showNotify)
    local names = getPlayerNamesBlob()
    applyDropdownValues(TargetDropdownBlob, names)
    syncDriftKickDropdown(names)
    if showNotify then
        Library:Notify({ Title = "Unix", Description = "リストを更新しました", Time = 2 })
    end
end

BlobGroup:AddButton({
    Text = "プレイヤーリストを更新",
    Func = function() refreshDriftKickList(true) end,
})

Players.PlayerAdded:Connect(function() task.wait(0.5) refreshDriftKickList(false) end)

Players.PlayerRemoving:Connect(function(leavingPlayer)
    if not leavingPlayer then return end
    local leavingName = leavingPlayer.Name

    if GrabKickState.SelectedTargetName == leavingName then
        GrabKickState.SelectedTargetName = nil
        if GrabKickState.Enabled then
            GrabKickState.Enabled = false
            StopLagSpam()
            if GrabKickState.RunTask then pcall(function() task.cancel(GrabKickState.RunTask) end) GrabKickState.RunTask = nil end
            if GrabKickState.PaletteConn then pcall(function() GrabKickState.PaletteConn:Disconnect() end) GrabKickState.PaletteConn = nil end
            if GrabKickState.PaletteItem then pcall(function() GrabKickState.PaletteItem:Destroy() end) GrabKickState.PaletteItem = nil end
            if Library.Options.GrabKickToggle then
                pcall(function() Library.Options.GrabKickToggle:SetValue(false) end)
            end
        end
        task.defer(function()
            refreshGrabKickList(false)
            Library:Notify({ Title = "Unix", Description = "選択中のターゲットが退出したためリセットしました", Time = 3 })
        end)
    else
        task.defer(function()
            refreshGrabKickList(false)
        end)
    end

    if selectedActionTargetName == leavingName then
        selectedActionTargetName = ""
        if orbitRunning then
            orbitRunning = false
            currentLoopId = currentLoopId + 1
            if Library.Options.DriftKickToggle then
                pcall(function() Library.Options.DriftKickToggle:SetValue(false) end)
            end
        end
        task.defer(function()
            refreshDriftKickList(false)
            Library:Notify({ Title = "Unix", Description = "Drift Kick ターゲットが退出したためリセットしました", Time = 3 })
        end)
    else
        task.defer(function()
            refreshDriftKickList(false)
        end)
    end
end)

BlobGroup:AddToggle("DriftKickToggle", {
    Text = "drift kick",
    Default = false,
    Callback = function(v)
        orbitRunning = v
        currentLoopId = currentLoopId + 1
        local myLoopId = currentLoopId
        if not v then return end
        local target = Players:FindFirstChild(selectedActionTargetName)
        if target and target ~= LocalPlayer then
            markBlackholeTarget(target)
            local blobman = nil
            local spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
            if spawned then blobman = spawned:FindFirstChild("CreatureBlobman") end
            if not blobman then
                local mt = ReplicatedStorage:FindFirstChild("MenuToys")
                local st = mt and mt:FindFirstChild("SpawnToyRemoteFunction")
                if st then
                    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    local spawnCF = myRoot and (myRoot.CFrame + Vector3.new(0, 5, 0)) or CFrame.new(0, 50, 0)
                    st:InvokeServer("CreatureBlobman", spawnCF, Vector3.zero)
                    task.wait(0.8)
                    spawned = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
                    if spawned then blobman = spawned:FindFirstChild("CreatureBlobman") end
                end
            end
            if not blobman then
                for _, obj in ipairs(Workspace:GetChildren()) do
                    if obj.Name == "CreatureBlobman" and obj:FindFirstChild("VehicleSeat") then blobman = obj break end
                end
            end
            if blobman then
                local scriptObj = blobman:FindFirstChild("BlobmanSeatAndOwnerScript")
                local grabRemote = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
                local dropRemote = scriptObj and scriptObj:FindFirstChild("CreatureDrop")
                local lDet = blobman:FindFirstChild("LeftDetector")
                local rDet = blobman:FindFirstChild("RightDetector")
                local lWeld = lDet and (lDet:FindFirstChild("LeftWeld") or lDet:FindFirstChild("RigidConstraint"))
                local rWeld = rDet and (rDet:FindFirstChild("RightWeld") or rDet:FindFirstChild("RigidConstraint"))
                local seat = blobman:FindFirstChild("VehicleSeat")
                local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
                if seat and hum then
                    if seat.Occupant ~= hum then
                        LocalPlayer.Character.HumanoidRootPart.CFrame = seat.CFrame + Vector3.new(0, 2, 0)
                        task.wait(0.2) seat:Sit(hum) task.wait(0.5)
                    end
                end
                local GE2 = ReplicatedStorage:FindFirstChild("GrabEvents")
                if GE2 and grabRemote and dropRemote and ((lDet and lWeld) or (rDet and rWeld)) then
                    Library:Notify({ Title = "Unix", Description = "drift kick を開始します", Time = 3 })
                    task.spawn(function()
                        local blobRoot = blobman:FindFirstChild("HumanoidRootPart") or blobman.PrimaryPart
                        local Det = rDet or lDet
                        local Weld = rWeld or lWeld
                        while orbitRunning do
                            if myLoopId ~= currentLoopId then break end
                            if not target or not target.Parent then break end
                            markBlackholeTarget(target)
                            local tChar = target.Character
                            local tHum = tChar and tChar:FindFirstChild("Humanoid")
                            local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
                            if tChar and tRoot and tHum and tHum.Health > 0 then
                                local bringStart = tick()
                                while tick() - bringStart < 0.35 do
                                    if myLoopId ~= currentLoopId or not orbitRunning or not blobman or not blobman.Parent then break end
                                    if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                                        local currentTRoot = target.Character.HumanoidRootPart
                                        blobRoot.CFrame = currentTRoot.CFrame
                                        blobRoot.AssemblyLinearVelocity = Vector3.zero
                                        pcall(function()
                                            if Det then grabRemote:FireServer(Det, currentTRoot, Weld) end
                                            GE2.CreateGrabLine:FireServer(currentTRoot, Vector3.zero, currentTRoot.Position, false)
                                            GE2.SetNetworkOwner:FireServer(currentTRoot, blobRoot.CFrame)
                                        end)
                                    end
                                    RunService.Heartbeat:Wait()
                                end
                                if myLoopId ~= currentLoopId or not orbitRunning or not blobman or not blobman.Parent then break end
                                tChar = target.Character
                                tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
                                tHum = tChar and tChar:FindFirstChild("Humanoid")
                                if tChar and tRoot and tHum and tHum.Health > 0 then
                                    local SavedPos = tRoot.CFrame
                                    local targetCenterCFrame = SavedPos + Vector3.new(0, 30, 0)
                                    local lastTime = tick() local lastDropTime = tick() local dropCount = 0
                                    while orbitRunning and blobman and blobman.Parent do
                                        if myLoopId ~= currentLoopId then break end
                                        if not target or not target.Parent then break end
                                        markBlackholeTarget(target)
                                        tChar = target.Character
                                        tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
                                        tHum = tChar and tChar:FindFirstChild("Humanoid")
                                        if not tChar or not tRoot or not tHum or tHum.Health <= 0 then break end
                                        if dropCount < 2 and (tick() - lastDropTime) > 0.8 then
                                            dropCount = dropCount + 1
                                            pcall(function()
                                                local rightWeld = blobman:FindFirstChild("RightDetector") and blobman.RightDetector:FindFirstChild("RightWeld")
                                                if rightWeld then dropRemote:FireServer(rightWeld) end
                                                GE2.DestroyGrabLine:FireServer(tRoot)
                                            end)
                                            blobRoot.CFrame = SavedPos
                                            blobRoot.AssemblyLinearVelocity = Vector3.zero
                                            RunService.Heartbeat:Wait()
                                            if target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                                                local currentTRoot = target.Character.HumanoidRootPart
                                                blobRoot.CFrame = currentTRoot.CFrame
                                                blobRoot.AssemblyLinearVelocity = Vector3.zero
                                                pcall(function()
                                                    if Det then grabRemote:FireServer(Det, currentTRoot, Weld) end
                                                    GE2.CreateGrabLine:FireServer(currentTRoot, Vector3.zero, currentTRoot.Position, false)
                                                    GE2.SetNetworkOwner:FireServer(currentTRoot, blobRoot.CFrame)
                                                end)
                                            end
                                            lastTime = tick() lastDropTime = tick() continue
                                        end
                                        if tRoot and tHum and tHum.Health > 0 and blobRoot then
                                            local currentTime = tick() local dt = currentTime - lastTime lastTime = currentTime
                                            angle = angle + (speed * dt)
                                            local offsetX = math.cos(angle) * radius local offsetZ = math.sin(angle) * radius
                                            local blobPos = targetCenterCFrame.Position + Vector3.new(offsetX, heightOffset, offsetZ)
                                            blobRoot.CFrame = CFrame.new(blobPos, targetCenterCFrame.Position)
                                            blobRoot.AssemblyLinearVelocity = Vector3.zero
                                            blobRoot.AssemblyAngularVelocity = Vector3.zero
                                            tRoot.CFrame = targetCenterCFrame
                                            tRoot.AssemblyLinearVelocity = Vector3.zero
                                            tRoot.AssemblyAngularVelocity = Vector3.zero
                                            pcall(function()
                                                tHum.PlatformStand = true tHum.Sit = true
                                                GE2.SetNetworkOwner:FireServer(tRoot, targetCenterCFrame)
                                                local rightWeld = blobman:FindFirstChild("RightDetector") and blobman.RightDetector:FindFirstChild("RightWeld")
                                                if rightWeld then dropRemote:FireServer(rightWeld) end
                                                GE2.DestroyGrabLine:FireServer(tRoot)
                                                if Det then grabRemote:FireServer(Det, tRoot, Weld) end
                                                GE2.CreateGrabLine:FireServer(tRoot, Vector3.zero, targetCenterCFrame.Position, false)
                                            end)
                                        else break end
                                        RunService.Heartbeat:Wait()
                                    end
                                    if not orbitRunning or myLoopId ~= currentLoopId then
                                        if blobRoot and SavedPos then
                                            pcall(function()
                                                local rightWeld = blobman:FindFirstChild("RightDetector") and blobman.RightDetector:FindFirstChild("RightWeld")
                                                if rightWeld then dropRemote:FireServer(rightWeld) end
                                                if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then GE2.DestroyGrabLine:FireServer(target.Character.HumanoidRootPart) end
                                            end)
                                            blobRoot.CFrame = SavedPos
                                            blobRoot.AssemblyLinearVelocity = Vector3.zero
                                        end
                                        break
                                    end
                                end
                            end
                            RunService.Heartbeat:Wait()
                        end
                    end)
                else
                    Library:Notify({ Title = "Error", Description = "必要なRemoteEventやDetectorが見つかりません", Time = 5 })
                    orbitRunning = false
                end
            else
                Library:Notify({ Title = "Error", Description = "Blobmanの取得・生成に失敗しました", Time = 3 })
                orbitRunning = false
            end
        else
            Library:Notify({ Title = "Error", Description = "ターゲットが無効です", Time = 3 })
            orbitRunning = false
        end
    end
})

-- =====================================================
-- Blobman タブ (Drift Kick All)
-- =====================================================
local DriftKickAllGroup = Tabs.Blobman:AddRightGroupbox("Drift Kick All", "users")

local tbl2 = {
    kickExcludeFriends = true,
    gkaCircleRadius = 6,
    gkaCenterY = 50,
    gkaBlobRotateRadius = 18,
    gkaBlobRotateSpeed = 4,
}

local spawnToyRemoteFunction = ReplicatedStorage:WaitForChild("MenuToys"):WaitForChild("SpawnToyRemoteFunction")

local function getChar() return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait() end

local function spawnBlobmanIfNeeded()
    local v3 = getChar()
    local v4 = Workspace:WaitForChild(LocalPlayer.Name .. "SpawnedInToys")
    local creatureBlobman = v4:FindFirstChild("CreatureBlobman")
    if creatureBlobman then return creatureBlobman end
    task.spawn(function() pcall(function() spawnToyRemoteFunction:InvokeServer("CreatureBlobman", v3.Head.CFrame, Vector3.zero) end) end)
    local creatureBlobman2 = nil
    for i = 1, 50 do
        creatureBlobman2 = v4:FindFirstChild("CreatureBlobman")
        if not creatureBlobman2 then task.wait(0.05) continue end
        break
    end
    return creatureBlobman2
end

local function sitOnBlobman(arg)
    if not arg then return end
    local vehicleSeat = arg:FindFirstChildWhichIsA("VehicleSeat", true)
    local character = LocalPlayer.Character
    local humanoid_ = character and character:FindFirstChildOfClass("Humanoid")
    if vehicleSeat and humanoid_ and not vehicleSeat.Occupant then
        task.wait(0.1)
        pcall(function() vehicleSeat:Sit(humanoid_) end)
    end
end

local flag2 = false
local tbl13 = {}
-- 自Pingを抑えつつ相手側・サーバー側に強い負荷をかけるバースト/間隔設定（Drift Kick All）
local DRIFT_ALL_LAG_BURST = 85
local DRIFT_ALL_LAG_INTERVAL = 0.11

local function startLineLag()
    if flag2 then return end
    flag2 = true
    local thread = coroutine.create(function()
        while flag2 do
            local grabEvents2 = ReplicatedStorage:FindFirstChild("GrabEvents")
            grabEvents2 = grabEvents2 and grabEvents2:FindFirstChild("CreateGrabLine")
            if grabEvents2 then
                local spawnLocation = Workspace:FindFirstChild("SpawnLocation") or Workspace:FindFirstChild("Spawn") or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))
                if spawnLocation then
                    for i = 1, DRIFT_ALL_LAG_BURST do
                        if flag2 then
                            local n8 = math.random(-2140500000, 2104000001)
                            local n9 = math.random(-2.11e9, 2101000000)
                            pcall(function()
                                grabEvents2:FireServer(spawnLocation, CFrame.new(n8, 0, n9))
                            end)
                        else
                            break
                        end
                    end
                end
            end
            if flag2 then task.wait(DRIFT_ALL_LAG_INTERVAL) end
        end
    end)
    table.insert(tbl13, thread)
    coroutine.resume(thread)
end

local function stopLineLag()
    flag2 = false
    task.wait(0.05)
    for _, v5 in ipairs(tbl13) do pcall(coroutine.close, v5) end
    tbl13 = {}
end

local gkaRunning = false
local gkaConnection = nil
local gkaExecute = function()
    if gkaRunning then return end
    gkaRunning = true
    markAllBlackholeTargets(tbl2.kickExcludeFriends)
    task.spawn(function()
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 10)
        if not humanoidRootPart then gkaRunning = false return end

        local tbl14 = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local ok, result = pcall(function() return LocalPlayer:IsFriendsWith(player.UserId) end)
                if not (tbl2.kickExcludeFriends and ok and result) then
                    markBlackholeTarget(player)
                    local character2 = player.Character
                    character2 = character2 and character2:FindFirstChild("HumanoidRootPart")
                    if character2 then
                        table.insert(tbl14, { player = player, hrp = character2 })
                    end
                end
            end
        end

        if #tbl14 == 0 then
            Library:Notify({ Title = "Drift Kick All", Description = "No targets!", Time = 3 })
            gkaRunning = false
            return
        end

        Library:Notify({ Title = "Drift Kick All", Description = "Starting...", Time = 3 })
        pcall(startLineLag)

        local v5 = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
        if v5 then
            local creatureBlobman = v5:FindFirstChild("CreatureBlobman")
            if creatureBlobman then
                pcall(function() creatureBlobman:Destroy() end)
                task.wait(0.133)
            end
        end

        local v6 = spawnBlobmanIfNeeded()
        if not v6 then
            Library:Notify({ Title = "Drift Kick All", Description = "Blobman spawn failed!", Time = 3 })
            gkaRunning = false
            return
        end

        task.wait(0.1)
        sitOnBlobman(v6)
        task.wait(0.3)

        local tbl15 = {}
        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:IsA("BasePart") then
                tbl15[descendant] = descendant.CanCollide
                descendant.CanCollide = false
            end
        end

        local function bkGrab(arg, arg2)
            if not arg or not arg.Parent then return end
            for _, v7 in ipairs({ "Left", "Right" }) do
                local v8 = arg:FindFirstChild(v7 .. "Detector")
                local v9 = v8 and v8:FindFirstChild(v7 .. "Weld")
                local scriptObj = arg:FindFirstChild("BlobmanSeatAndOwnerScript")
                local creatureGrab = scriptObj and scriptObj:FindFirstChild("CreatureGrab")
                if v8 and v9 and creatureGrab then pcall(function() creatureGrab:FireServer(v8, arg2, v9) end) end
            end
        end

        local function bkRere(arg, arg2)
            if not arg or not arg.Parent then return end
            for _, v7 in ipairs({ "Left", "Right" }) do
                local v8 = arg:FindFirstChild(v7 .. "Detector")
                local v9 = v8 and v8:FindFirstChild(v7 .. "Weld")
                local scriptObj = arg:FindFirstChild("BlobmanSeatAndOwnerScript")
                local creatureRelease = scriptObj and scriptObj:FindFirstChild("CreatureRelease")
                if v9 and creatureRelease then pcall(function() creatureRelease:FireServer(v9, arg2) end) end
            end
        end

        local function bkDrop(arg, arg2)
            if not arg or not arg.Parent then return end
            for _, v7 in ipairs({ "Left", "Right" }) do
                local v8 = arg:FindFirstChild(v7 .. "Detector")
                local v9 = v8 and v8:FindFirstChild(v7 .. "Weld")
                local scriptObj = arg:FindFirstChild("BlobmanSeatAndOwnerScript")
                local creatureDrop = scriptObj and scriptObj:FindFirstChild("CreatureDrop")
                if v9 and creatureDrop then pcall(function() creatureDrop:FireServer(v9, arg2) end) end
            end
        end

        local grabEvents2 = ReplicatedStorage:WaitForChild("GrabEvents")

        local function bkUngrab(arg)
            local destroyGrabLine = grabEvents2:FindFirstChild("DestroyGrabLine")
            if arg and destroyGrabLine then pcall(function() destroyGrabLine:FireServer(arg) end) end
        end

        Library:Notify({ Title = "Drift Kick All", Description = "Gathering...", Time = 3 })
        local setNetworkOwner2 = grabEvents2:FindFirstChild("SetNetworkOwner")

        for _, v7 in ipairs(tbl14) do
            if gkaRunning then
                markBlackholeTarget(v7.player)
                pcall(function()
                    humanoidRootPart.CFrame = v7.hrp.CFrame
                    humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
                end)
                task.wait(0.11)
                if setNetworkOwner2 and v7.hrp and v7.hrp.Parent then
                    for i = 1, 8 do pcall(function() setNetworkOwner2:FireServer(v7.hrp, v7.hrp.CFrame) end) end
                end
                if (humanoidRootPart.Position - v7.hrp.Position).Magnitude <= 35 then
                    for i = 1, 5 do
                        if not (not v7.hrp.Parent or not v6.Parent) then
                            bkGrab(v6, v7.hrp) task.wait() bkRere(v6, v7.hrp) continue
                        end
                        break
                    end
                end
                if setNetworkOwner2 and v7.hrp and v7.hrp.Parent then
                    for i = 1, 4 do pcall(function() setNetworkOwner2:FireServer(v7.hrp, v7.hrp.CFrame) end) end
                end
                continue
            end
            break
        end

        local gkaCenterY = tbl2.gkaCenterY or 50
        local gkaCircleRadius = tbl2.gkaCircleRadius or 6
        local n9 = #tbl14

        pcall(function()
            humanoidRootPart.CFrame = CFrame.new(0, gkaCenterY, 0)
            humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
        end)
        task.wait(0.2)
        humanoidRootPart.Anchored = true

        for i, v7 in ipairs(tbl14) do
            local n10 = 6.2831853071795862 / n9 * (i - 1)
            local vector = Vector3.new(math.cos(n10) * gkaCircleRadius, 0, math.sin(n10) * gkaCircleRadius)
            pcall(function()
                v7.hrp.CFrame = CFrame.new(humanoidRootPart.Position.X + vector.X, gkaCenterY, humanoidRootPart.Position.Z + vector.Z)
                v7.hrp.AssemblyLinearVelocity = Vector3.zero
                v7.hrp.AssemblyAngularVelocity = Vector3.zero
            end)
        end

        task.wait(0.2)
        local setNetworkOwner3 = grabEvents2:FindFirstChild("SetNetworkOwner")
        for _, v7 in ipairs(tbl14) do
            if setNetworkOwner3 and v7.hrp and v7.hrp.Parent then
                for i = 1, 10 do pcall(function() setNetworkOwner3:FireServer(v7.hrp, v7.hrp.CFrame) end) end
            end
        end

        task.wait(0.1)
        for _, v7 in ipairs(tbl14) do bkUngrab(v7.hrp) end
        for _, v7 in ipairs(tbl14) do bkDrop(v6, v7.hrp) end

        humanoidRootPart.Anchored = false
        local now = os.clock()
        while os.clock() - now < 0.05 do
            for _, v7 in ipairs(tbl14) do
                task.spawn(function()
                    if v7.hrp and v7.hrp.Parent and v6 and v6.Parent then bkGrab(v6, v7.hrp) end
                end)
            end
            task.wait()
        end

        for _, descendant in ipairs(character:GetDescendants()) do
            if descendant:IsA("BasePart") and tbl15[descendant] ~= nil then
                descendant.CanCollide = tbl15[descendant]
            end
        end

        Library:Notify({ Title = "Drift Kick All", Description = "Orbit starting!", Time = 3 })
        local gkaBlobRotateRadius = tbl2.gkaBlobRotateRadius or 18

        if not v6.Parent then
            pcall(function()
                humanoidRootPart.CFrame = CFrame.new(0, gkaCenterY + 3, gkaBlobRotateRadius)
                humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
            end)
            task.wait(0.2)
            v6 = spawnBlobmanIfNeeded()
            if not v6 then
                Library:Notify({ Title = "Drift Kick All", Description = "Blobman spawn failed!", Time = 3 })
                gkaRunning = false
                return
            end
            sitOnBlobman(v6)
            task.wait(0.35)
        else
            local humanoid_ = character:FindFirstChildOfClass("Humanoid")
            if not (humanoid_ and humanoid_.SeatPart) then
                pcall(function()
                    humanoidRootPart.CFrame = CFrame.new(0, gkaCenterY + 3, gkaBlobRotateRadius)
                    humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                end)
                task.wait(0.2)
                sitOnBlobman(v6)
                task.wait(0.35)
            else
                pcall(function()
                    humanoidRootPart.CFrame = CFrame.new(0, gkaCenterY + 3, gkaBlobRotateRadius)
                    humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
                end)
                task.wait(0.15)
            end
        end

        local tbl16 = {}
        for i, v7 in ipairs(tbl14) do
            if v7.hrp and v7.hrp.Parent then
                local n10 = 6.2831853071795862 / n9 * (i - 1)
                local n11 = math.cos(n10) * gkaCircleRadius
                local n12 = math.sin(n10) * gkaCircleRadius
                pcall(function()
                    v7.hrp.CFrame = CFrame.new(n11, gkaCenterY, n12)
                    v7.hrp.AssemblyLinearVelocity = Vector3.zero
                end)
                local bodyPosition = Instance.new("BodyPosition")
                bodyPosition.MaxForce = Vector3.new(4e9, 5e9, 4e9)
                bodyPosition.P = 100000000
                bodyPosition.D = 10000
                bodyPosition.Position = Vector3.new(n11, gkaCenterY, n12)
                bodyPosition.Parent = v7.hrp
                table.insert(tbl16, bodyPosition)
            end
        end

        tbl13 = tbl14
        local n8 = 0

        task.delay(8, function()
            for _, v7 in ipairs(tbl16) do pcall(function() v7:Destroy() end) end
        end)

        local n10 = 0
        local n11 = 0
        local gkaBlobRotateSpeed = tbl2.gkaBlobRotateSpeed or 4

        gkaConnection = RunService.RenderStepped:Connect(function(deltaTime)
            if not gkaRunning then
                pcall(function() gkaConnection:Disconnect() end)
                gkaConnection = nil
                return
            end
            if not v6 or not v6.Parent then return end

            n10 -= deltaTime
            if n10 <= 0 then
                n10 = 0.5
                local humanoid_ = character:FindFirstChildOfClass("Humanoid")
                if not (humanoid_ and humanoid_.SeatPart) then
                    task.spawn(function() sitOnBlobman(v6) end)
                end
            end

            n11 -= deltaTime
            if n11 <= 0 then
                n11 = 3
                local flag3 = false
                for _, v7 in ipairs(tbl13) do
                    if v7.player and v7.player.Parent then flag3 = true break end
                end
                if not flag3 then
                    Library:Notify({ Title = "Drift Kick All", Description = "All targets gone, stopping.", Time = 3 })
                    task.spawn(function()
                        gkaRunning = false
                        if gkaConnection then gkaConnection:Disconnect() gkaConnection = nil end
                        pcall(stopLineLag)
                    end)
                    return
                end
                pcall(startLineLag)
            end

            n8 += gkaBlobRotateSpeed * deltaTime
            local n12 = math.cos(n8) * gkaBlobRotateRadius
            local n13 = math.sin(n8) * gkaBlobRotateRadius
            local humanoidRootPart2 = v6:FindFirstChild("HumanoidRootPart") or v6:FindFirstChildWhichIsA("BasePart", true)

            if humanoidRootPart2 then
                pcall(function()
                    local position = humanoidRootPart2.Position
                    humanoidRootPart2.AssemblyLinearVelocity = (Vector3.new(n12, gkaCenterY + 2, n13) - position) * 60
                    humanoidRootPart2.CFrame = CFrame.new(humanoidRootPart2.Position) * CFrame.Angles(0, -(n8 + 1.5707963267948966), 0)
                end)
            end

            local n14 = #tbl13
            if n14 > 0 then
                local v7 = tbl13[math.random(1, n14)]
                if v7 and v7.hrp and v7.hrp.Parent then task.spawn(function() bkGrab(v6, v7.hrp) end) end
                for i, v8 in ipairs(tbl13) do
                    local hrp = v8.hrp
                    if hrp and hrp.Parent then
                        local n15 = 6.2831853071795862 / n14 * (i - 1)
                        pcall(function()
                            hrp.CFrame = CFrame.new(math.cos(n15) * gkaCircleRadius, gkaCenterY, math.sin(n15) * gkaCircleRadius)
                            hrp.AssemblyLinearVelocity = Vector3.zero
                        end)
                    end
                end
            end
        end)
    end)
end

local function gkaStop()
    gkaRunning = false
    if gkaConnection then
        pcall(function() gkaConnection:Disconnect() end)
        gkaConnection = nil
    end
    tbl13 = {}
    pcall(stopLineLag)
    Library:Notify({ Title = "Drift Kick All", Description = "Stopped.", Time = 2 })
end

DriftKickAllGroup:AddButton({
    Text = "Gather + Blobman Orbit Kick (All)",
    Func = function() gkaExecute() end,
})

DriftKickAllGroup:AddButton({
    Text = "Stop Gather Kick All",
    Func = function() gkaStop() end,
})

DriftKickAllGroup:AddSlider("gkaCircleRadius", {
    Text = "Circle Radius",
    Default = 6,
    Min = 2,
    Max = 25,
    Rounding = 1,
    Callback = function(v) tbl2.gkaCircleRadius = v end,
})

DriftKickAllGroup:AddSlider("gkaCenterY", {
    Text = "Center Height Y",
    Default = 50,
    Min = 10,
    Max = 300,
    Rounding = 0,
    Callback = function(v) tbl2.gkaCenterY = v end,
})

DriftKickAllGroup:AddSlider("gkaBlobRotateRadius", {
    Text = "Blob Orbit Radius",
    Default = 18,
    Min = 5,
    Max = 60,
    Rounding = 1,
    Callback = function(v) tbl2.gkaBlobRotateRadius = v end,
})

DriftKickAllGroup:AddSlider("gkaBlobRotateSpeed", {
    Text = "Blob Orbit Speed x0.1",
    Default = 40,
    Min = 5,
    Max = 200,
    Rounding = 0,
    Callback = function(v) tbl2.gkaBlobRotateSpeed = v * 0.1 end,
})

-- =====================================================
-- Blobman タブ (Kick All)
-- =====================================================
local KickAllGroup = Tabs.Blobman:AddLeftGroupbox("Kick All", "user-minus")

local currentBlob = nil
local isActive = false
local playerStatus = {}
local whitelistFriends = false

local function GetAllPlayersKickAll()
    local players = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local isFriend = false
            if whitelistFriends then
                pcall(function()
                    isFriend = LocalPlayer:IsFriendsWith(player.UserId)
                end)
            end
            if not isFriend then
                table.insert(players, player)
            end
        end
    end
    return players
end

local function GetMyRootKickAll()
    return LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
end

local function ResetTargetsKickAll()
    for id, status in pairs(playerStatus) do
        if status == "Targeting" then playerStatus[id] = nil end
    end
end

local function KickAll()
    if isActive then return end
    isActive = true
    markAllBlackholeTargets(whitelistFriends)

    local allPlayers = GetAllPlayersKickAll()
    if #allPlayers == 0 then
        Library:Notify({
            Name = "対象がいません",
            Title = "対象がいません",
            Description = "キックできるプレイヤーがいません。",
            Time = 3
        })
        isActive = false
        return
    end

    for _, targetPlayer in ipairs(allPlayers) do
        playerStatus[targetPlayer.UserId] = "Targeting"
        markBlackholeTarget(targetPlayer)
    end

    local rootPart = GetMyRootKickAll()
    if rootPart then
        local spawnPos = rootPart.CFrame * CFrame.new(0, 0, -5)
        ReplicatedStorage.MenuToys.SpawnToyRemoteFunction:InvokeServer("CreatureBlobman", spawnPos, Vector3.new(0, 127, 0))
    end
    task.wait(0.5)

    local toyFolder = Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
    currentBlob = toyFolder and toyFolder:FindFirstChild("CreatureBlobman")
    if not currentBlob then
        ResetTargetsKickAll()
        isActive = false
        return
    end

    local vehicleSeat = currentBlob:FindFirstChild("VehicleSeat")
    if vehicleSeat and LocalPlayer.Character then
        vehicleSeat:Sit(LocalPlayer.Character:FindFirstChildOfClass("Humanoid"))
    end
    task.wait(0.3)

    local myRoot = GetMyRootKickAll()
    if not myRoot then
        ResetTargetsKickAll()
        isActive = false
        return
    end

    for _, targetPlayer in ipairs(allPlayers) do
        local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            myRoot.CFrame = targetRoot.CFrame
            task.wait(0.02)
            for i = 1, 3 do
                pcall(function()
                    currentBlob.BlobmanSeatAndOwnerScript.CreatureGrab:FireServer(
                        currentBlob.LeftDetector, targetRoot, currentBlob.LeftDetector.LeftWeld
                    )
                    currentBlob.BlobmanSeatAndOwnerScript.CreatureRelease:FireServer(currentBlob.LeftDetector.LeftWeld)
                end)
                if i < 3 then task.wait(0.08) end
            end
        end
    end

    myRoot.CFrame = CFrame.new(0, 100, 0)
    task.wait(0.1)

    for _, part in ipairs(currentBlob:GetDescendants()) do
        if part:IsA("BasePart") then pcall(function() part.Anchored = true end) end
    end
    task.wait(0.1)

    local radiusKickAll = 15
    for i, targetPlayer in ipairs(allPlayers) do
        local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            local angleKickAll = math.rad((i - 1) * (360 / #allPlayers))
            local x = radiusKickAll * math.cos(angleKickAll)
            local z = radiusKickAll * math.sin(angleKickAll)
            targetRoot.CFrame = CFrame.new(x, 110, z)
        end
    end
    task.wait(0.1)

    for _ = 1, 2 do
        for _, targetPlayer in ipairs(allPlayers) do
            local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
            if targetRoot then
                task.spawn(function()
                    pcall(function()
                        ReplicatedStorage.GrabEvents.SetNetworkOwner:FireServer(targetRoot, CFrame.new(targetRoot.Position))
                        ReplicatedStorage.GrabEvents.DestroyGrabLine:FireServer(targetRoot)
                    end)
                end)
            end
        end
        task.wait(0.1)
    end

    task.wait(0.3)

    for _, targetPlayer in ipairs(allPlayers) do
        local targetRoot = targetPlayer.Character and targetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if targetRoot then
            task.spawn(function()
                pcall(function()
                    currentBlob.BlobmanSeatAndOwnerScript.CreatureGrab:FireServer(
                        currentBlob.LeftDetector, targetRoot, currentBlob.LeftDetector.LeftWeld
                    )
                    currentBlob.BlobmanSeatAndOwnerScript.CreatureGrab:FireServer(
                        currentBlob.RightDetector, targetRoot, currentBlob.RightDetector.RightWeld
                    )
                end)
            end)
        end
    end

    task.wait(0.1)

    for _, targetPlayer in ipairs(allPlayers) do
        if targetPlayer and targetPlayer.Parent == Players then
            playerStatus[targetPlayer.UserId] = "Kicked"
            markBlackholeTarget(targetPlayer)
        end
    end

    myRoot.CFrame = CFrame.new(0, -50000, 0)

    for _, part in ipairs(currentBlob:GetDescendants()) do
        if part:IsA("BasePart") then pcall(function() part.Anchored = false end) end
    end

    task.wait(1)
    isActive = false
end

KickAllGroup:AddButton({
    Text = "Kick All",
    Func = KickAll
})

KickAllGroup:AddDivider()

KickAllGroup:AddToggle("WhitelistFriendsToggle", {
    Text = "Whitelist Friends",
    Default = false,
    Callback = function(Value)
        whitelistFriends = Value
    end
})

-- =====================================================
-- Blobman タブ (No Blob Kick)
-- =====================================================
local NoBlobGroup = Tabs.Blobman:AddRightGroupbox("No Blob Kick", "user-x")

local function getAllPlayers()
    local list = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then table.insert(list, p) end
    end
    return list
end

local function IsInPlot(player)
    local inPlot = player:FindFirstChild("InPlot")
    return inPlot and inPlot.Value
end

local function teleportToPlayer(myRoot, targetHrp)
    if myRoot and targetHrp then
        myRoot.CFrame = targetHrp.CFrame * CFrame.new(0, 0, 2)
    end
end

local function spamOwnership(part)
    if part and SetNetworkOwner then
        for _ = 1, 5 do
            pcall(function() SetNetworkOwner:FireServer(part, part.CFrame) end)
        end
    end
end

local function destroyLineOnPlayer(hrp)
    if hrp and DestroyGrabLine then
        pcall(function() DestroyGrabLine:FireServer(hrp) end)
    end
end

local noBlobLagRunning = false
local noBlobLagTask = nil
-- 自Pingを上げにくくしつつ相手側・サーバー側に強い負荷をかけるバースト/間隔設定（No Blob Kick）
local NO_BLOB_LAG_BURST = 22
local NO_BLOB_LAG_INTERVAL = 0.09

local function startNoBlobLag()
    if noBlobLagRunning or not CreateLineRemote then return end
    noBlobLagRunning = true
    noBlobLagTask = task.spawn(function()
        while noBlobLagRunning do
            local targetPlayer = nil
            for _, p in ipairs(getAllPlayers()) do
                if p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                    targetPlayer = p.Character.HumanoidRootPart
                    break
                end
            end

            if targetPlayer then
                for _ = 1, NO_BLOB_LAG_BURST do
                    if not noBlobLagRunning then break end
                    pcall(function()
                        CreateLineRemote:FireServer(targetPlayer, CFrame.new(
                            math.random(-2000000000, 2000000000),
                            0,
                            math.random(-2000000000, 2000000000)
                        ))
                    end)
                end
            end

            task.wait(NO_BLOB_LAG_INTERVAL)
        end
    end)
end

local function stopNoBlobLag()
    noBlobLagRunning = false
    if noBlobLagTask then
        pcall(function() task.cancel(noBlobLagTask) end)
        noBlobLagTask = nil
    end
end

local antiLagWasOn = false
local noBlobRunning = false

local function executeNoBlobKick()
    if noBlobRunning then return end
    noBlobRunning = true
    task.spawn(function()
        local playersToKick = {}
        for _, p in ipairs(getAllPlayers()) do
            if not IsInPlot(p) and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                markBlackholeTarget(p)
                table.insert(playersToKick, { player = p, hrp = p.Character.HumanoidRootPart })
            end
        end
        
        if #playersToKick == 0 then
            noBlobRunning = false
            Library:Notify({ Title = "No Blob Kick", Description = "対象者がいません", Time = 3 })
            return
        end
        
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then noBlobRunning = false return end
        
        if Library.Options.AntiLagToggle and Library.Options.AntiLagToggle.Value then
            antiLagWasOn = true
            Library.Options.AntiLagToggle:SetValue(false)
            task.wait(0.1)
        end
        
        startNoBlobLag()
        
        for _, data in ipairs(playersToKick) do
            markBlackholeTarget(data.player)
            teleportToPlayer(myRoot, data.hrp)
            task.wait(0.16)
            spamOwnership(data.hrp)
            task.wait(0.05)
            spamOwnership(data.hrp)
            task.wait(0.05)
        end
        
        local angleStep = (2 * math.pi) / #playersToKick
        for i, data in ipairs(playersToKick) do
            local angle = (i - 1) * angleStep
            local x = math.cos(angle) * 80
            local z = math.sin(angle) * 80
            local pos = Vector3.new(x, 32, z)
            
            pcall(function()
                data.hrp.CFrame = CFrame.new(pos) * CFrame.Angles(math.rad(45), 0, math.rad(45))
                data.hrp.AssemblyLinearVelocity = Vector3.zero
                data.hrp.AssemblyAngularVelocity = Vector3.zero
            end)
            
            local attachment = Instance.new("Attachment")
            attachment.Parent = data.hrp
            
            local alignPosition = Instance.new("AlignPosition")
            alignPosition.Attachment0 = attachment
            alignPosition.Mode = Enum.PositionAlignmentMode.OneAttachment
            alignPosition.Position = pos
            alignPosition.MaxForce = 1e6
            alignPosition.Responsiveness = 300
            alignPosition.ApplyAtCenterOfMass = true
            alignPosition.Parent = data.hrp
            
            task.delay(3, function()
                pcall(function() alignPosition:Destroy() end)
                pcall(function() attachment:Destroy() end)
            end)
        end
        
        task.wait(1.3)
        for _, data in ipairs(playersToKick) do
            destroyLineOnPlayer(data.hrp)
        end
        
        local waitDeadline = os.clock() + 10
        while os.clock() < waitDeadline do
            local anyRemaining = false
            for _, data in ipairs(playersToKick) do
                if data.player and data.player.Parent == Players then
                    anyRemaining = true
                    break
                end
            end
            if not anyRemaining then break end
            task.wait(0.25)
        end
        stopNoBlobLag()
        
        if antiLagWasOn then
            if Library.Options.AntiLagToggle then
                Library.Options.AntiLagToggle:SetValue(true)
            end
            antiLagWasOn = false
        end
        
        noBlobRunning = false
        Library:Notify({ Title = "No Blob Kick", Description = "完了", Time = 3 })
    end)
end

NoBlobGroup:AddButton({
    Text = "Execute NoBlob Kick",
    Func = function() executeNoBlobKick() end,
})

NoBlobGroup:AddButton({
    Text = "Stop Lag",
    Func = function()
        stopNoBlobLag()
        Library:Notify({ Title = "No Blob Kick", Description = "Lagを停止しました", Time = 2 })
    end,
})

-- =====================================================
-- Visuals タブ
-- =====================================================
local VisualGroup = Tabs.Visuals:AddLeftGroupbox("Visual Options", "eye")
local ThirdPersonFlag = false
local SavedCameraMode, SavedCamMinZoom, SavedCamMaxZoom

local function ThirdPerson_Start()
    if ThirdPersonFlag then return end
    ThirdPersonFlag = true
    SavedCameraMode = LocalPlayer.CameraMode
    SavedCamMinZoom = LocalPlayer.CameraMinZoomDistance
    SavedCamMaxZoom = LocalPlayer.CameraMaxZoomDistance
    LocalPlayer.CameraMode = Enum.CameraMode.Classic
    LocalPlayer.CameraMinZoomDistance = 0
    LocalPlayer.CameraMaxZoomDistance = 100000
    task.spawn(function()
        while ThirdPersonFlag do
            task.wait(0.3)
            local char = LocalPlayer.Character
            if char then
                for _, child in pairs(char:GetChildren()) do
                    if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and child.Name ~= "CamPart" then child.LocalTransparencyModifier = 0 end
                    if child:IsA("Accessory") then local p = child:FindFirstChildWhichIsA("BasePart") if p then p.LocalTransparencyModifier = 0 end end
                end
            end
        end
    end)
end
local function ThirdPerson_Stop()
    ThirdPersonFlag = false
    LocalPlayer.CameraMode = SavedCameraMode or Enum.CameraMode.LockFirstPerson
    if SavedCamMinZoom then LocalPlayer.CameraMinZoomDistance = SavedCamMinZoom end
    if SavedCamMaxZoom then LocalPlayer.CameraMaxZoomDistance = SavedCamMaxZoom end
end
VisualGroup:AddToggle("ThirdPerson", { Text = "Third Person", Default = false, Callback = function(state) if state then ThirdPerson_Start() else ThirdPerson_Stop() end end })

local Camera = Workspace.CurrentCamera
VisualGroup:AddSlider("FOVSlider", { Text = "FOV", Default = 70, Min = 70, Max = 120, Rounding = 0, Callback = function(Value) if Camera then Camera.FieldOfView = Value end end })

local WaterWalkActive = false
local function WaterWalk_Apply(state)
    local map = Workspace:FindFirstChild("Map") if not map then return end
    local always = map:FindFirstChild("AlwaysHereTweenedObjects") if not always then return end
    local ocean = always:FindFirstChild("Ocean") if not ocean then return end
    local obj = ocean:FindFirstChild("Object") if not obj then return end
    local objModel = obj:FindFirstChild("ObjectModel") if not objModel then return end
    for _, child in pairs(objModel:GetChildren()) do if child:IsA("BasePart") then child.CanCollide = state end end
end
VisualGroup:AddToggle("WaterWalk", { Text = "Water Walk", Default = false, Callback = function(state) WaterWalkActive = state WaterWalk_Apply(state) end })

-- =====================================================
-- Defense タブ
-- =====================================================
local DefenseGroup = Tabs.Defense:AddLeftGroupbox("Anti Toy", "shield")

local MenuToys = ReplicatedStorage:FindFirstChild("MenuToys") or ReplicatedStorage:WaitForChild("MenuToys", 5)
local SpawnRemoteAnti = MenuToys and MenuToys:FindFirstChild("SpawnToyRemoteFunction")
local BuyToyRemoteAnti = MenuToys and MenuToys:FindFirstChild("BuyToyRemoteFunction")
local DestroyToyAnti = MenuToys and MenuToys:FindFirstChild("DestroyToy")
local SetNetworkOwnerAnti = ReplicatedStorage:FindFirstChild("GrabEvents") and ReplicatedStorage.GrabEvents:FindFirstChild("SetNetworkOwner")
local StickyPartEvent = ReplicatedStorage:FindFirstChild("PlayerEvents") and ReplicatedStorage.PlayerEvents:FindFirstChild("StickyPartEvent")
local CharacterEvents = ReplicatedStorage:FindFirstChild("CharacterEvents")
local StruggleRemote = CharacterEvents and CharacterEvents:FindFirstChild("Struggle")
local RagdollRemote = CharacterEvents and CharacterEvents:FindFirstChild("RagdollRemote")

local KatanaStyles = {
    ["背中"] = { Offset = CFrame.new(0, 0.05, 0.5) * CFrame.Angles(0, 0, math.rad(45)) * CFrame.Angles(math.rad(90), 0, 0) },
    ["腰"]   = { Offset = CFrame.new(-0.8, -0.4, 0.5) * CFrame.Angles(math.rad(90), 0, 0) },
}
local SelectedKatanaStyle = "背中"
local KatanaStyleList = { "背中", "腰" }

local AntiToyConfig = {
    ["ToolPickaxe"] = { Display = "つるはし", AttachTo = "Torso", Offset = CFrame.new(-0.02, 0.97, 0.67) * CFrame.Angles(math.rad(-88.5), math.rad(-0.4), math.rad(-0.4)) },
    ["ToolPencil"] = { Display = "鉛筆", AttachTo = "Torso", Offset = CFrame.new(0, -1, 0) * CFrame.Angles(0, math.pi, 0) },
    ["NinjaShuriken"] = { Display = "手裏剣", AttachTo = "FirePlayerPart", Offset = CFrame.new() * CFrame.Angles(math.rad(90), 0, 0), Rename = "AntiKick" },
    ["NinjaKatana"] = { Display = "忍者刀", AttachTo = "Torso", Offset = KatanaStyles["背中"].Offset },
}

local DisplayToName = {}
local ToyDisplayList = {}
for n, c in pairs(AntiToyConfig) do
    if type(c) == "table" and c.Display then
        DisplayToName[c.Display] = n
        table.insert(ToyDisplayList, c.Display)
    end
end
table.sort(ToyDisplayList)

local SelectedToy, IsActive = "NinjaShuriken", false
local CurrentToy, MaintainConn

local function GetFolder()
    return Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
end

local function Clear()
    if MaintainConn then MaintainConn:Disconnect() MaintainConn = nil end
    CurrentToy = nil
    task.spawn(function()
        for _ = 1, 5 do
            local inv = GetFolder()
            if inv then
                for _, v in pairs(inv:GetChildren()) do
                    if AntiToyConfig[v.Name] or v.Name == "AntiKick" then
                        pcall(function() DestroyToyAnti:FireServer(v) end)
                    end
                end
            end
            task.wait(0.05)
        end
    end)
end

local function AttachPart(char)
    local cfg = AntiToyConfig[SelectedToy]
    if not cfg then return end
    if cfg.AttachTo == "FirePlayerPart" then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        return hrp and (hrp:FindFirstChild("FirePlayerPart") or hrp:WaitForChild("FirePlayerPart", 3))
    end
    return char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("HumanoidRootPart")
end

local function SpawnAntiToy()
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local inv = GetFolder()
    if not inv then return end
    local spawned
    local conn = inv.ChildAdded:Connect(function(c) if c.Name == SelectedToy then spawned = c end end)
    task.spawn(function() pcall(function() SpawnRemoteAnti:InvokeServer(SelectedToy, hrp.CFrame * CFrame.new(0, 2, 3), Vector3.zero) end) end)
    local t = tick()
    repeat task.wait(0.05) until spawned or tick() - t > 1.5
    conn:Disconnect()
    return spawned or inv:FindFirstChild(SelectedToy)
end

local function GetMainPart(toy)
    return toy:FindFirstChild("StickyPart") or toy:FindFirstChild("Handle") or toy:FindFirstChild("Blade") or toy:FindFirstChildWhichIsA("BasePart")
end

local function IsAttached(toy)
    if not toy or not toy.Parent then return false end
    local main = GetMainPart(toy)
    if not main then return false end
    local sw = main:FindFirstChild("StickyWeld")
    if not sw then return false end
    local part = AttachPart(LocalPlayer.Character)
    if not part then return false end
    return sw.Part0 == part or sw.Part1 == part
end

local function StickAntiToy(toy)
    if not toy then return end
    local main = GetMainPart(toy)
    if not main then return end
    local cfg = AntiToyConfig[SelectedToy]
    if not cfg then return end
    local offset = SelectedToy == "NinjaKatana" and KatanaStyles[SelectedKatanaStyle].Offset or cfg.Offset
    local part = AttachPart(LocalPlayer.Character)
    if not part then return end

    if SetNetworkOwnerAnti then pcall(function() SetNetworkOwnerAnti:FireServer(main, main.CFrame) end) end
    if StickyPartEvent then pcall(function() StickyPartEvent:FireServer(main, part, offset) end) end

    local old = main:FindFirstChild("StickyWeld")
    if old then old:Destroy() end
    local weld = Instance.new("Weld")
    weld.Name = "StickyWeld"
    weld.Part0 = main
    weld.Part1 = part
    weld.C0 = offset:Inverse()
    weld.Parent = main

    for _, o in pairs(toy:GetDescendants()) do
        if o:IsA("BasePart") then o.CanTouch = false o.CanCollide = false o.CanQuery = false o.Massless = true end
    end
    if cfg.Rename then toy.Name = cfg.Rename end
    CurrentToy = toy

    if MaintainConn then MaintainConn:Disconnect() end
    MaintainConn = RunService.Heartbeat:Connect(function()
        if not IsActive or not CurrentToy or not CurrentToy.Parent then
            if MaintainConn then MaintainConn:Disconnect() MaintainConn = nil end
            return
        end
        local char = LocalPlayer.Character
        if not char then return end
        local attach = AttachPart(char)
        if not attach then return end
        local m = GetMainPart(CurrentToy)
        if m then
            local off = SelectedToy == "NinjaKatana" and KatanaStyles[SelectedKatanaStyle].Offset or AntiToyConfig[SelectedToy].Offset
            m.CFrame = attach.CFrame * off
            if SelectedToy == "NinjaKatana" then
                local po = m:FindFirstChild("PartOwner")
                if po and po.Value ~= LocalPlayer.Name and SetNetworkOwnerAnti then pcall(function() SetNetworkOwnerAnti:FireServer(m, m.CFrame) end) end
                if StickyPartEvent then pcall(function() StickyPartEvent:FireServer(m, attach, off) end) end
            end
        end
    end)
end

local function FindAntiToy()
    local inv = GetFolder()
    if not inv then return end
    local cfg = AntiToyConfig[SelectedToy]
    return inv:FindFirstChild(SelectedToy) or (cfg and cfg.Rename and inv:FindFirstChild(cfg.Rename)) or inv:FindFirstChild("AntiKick")
end

local function LoopAntiToy()
    while IsActive do
        task.wait(0.1)
        local char = LocalPlayer.Character
        if not char or not char:FindFirstChild("Humanoid") or char.Humanoid.Health <= 0 then continue end
        local toy = FindAntiToy()
        if not toy then
            toy = SpawnAntiToy()
            if toy then task.wait(0.2) StickAntiToy(toy) end
        elseif toy ~= CurrentToy then
            StickAntiToy(toy)
        elseif not IsAttached(toy) then
            StickAntiToy(toy)
        end
    end
    Clear()
end

DefenseGroup:AddDropdown("AntiToySelect", {
    Text = "トイを選択",
    Values = ToyDisplayList,
    Default = "手裏剣",
    Callback = function(v)
        local n = DisplayToName[v]
        if n then
            SelectedToy = n
            if IsActive then
                IsActive = false
                Clear()
                task.wait(0.1)
                IsActive = true
                task.spawn(LoopAntiToy)
            end
        end
    end,
})

DefenseGroup:AddDropdown("KatanaStyleSelect", {
    Text = "忍者刀の付け方",
    Values = KatanaStyleList,
    Default = "背中",
    Callback = function(v)
        SelectedKatanaStyle = v
        if IsActive and SelectedToy == "NinjaKatana" then
            local t = FindAntiToy()
            if t then pcall(function() DestroyToyAnti:FireServer(t) end) end
        end
    end,
})

DefenseGroup:AddToggle("AntiToyToggle", {
    Text = "Anti Kick Toy",
    Default = false,
    Callback = function(state)
        IsActive = state
        if state then
            task.spawn(LoopAntiToy)
            Library:Notify({ Title = "Unix", Description = "Anti Toy ON", Time = 2 })
        else
            Clear()
            Library:Notify({ Title = "Unix", Description = "Anti Toy OFF", Time = 2 })
        end
    end,
})

-- =====================================================
-- Anti Grab (Defense タブ - 指定抽出コード準拠版)
-- =====================================================
local AntiGrabGroup = Tabs.Defense:AddRightGroupbox("Anti Grab", "shield-alert")

local antiGrabState = {
    Enabled = false,
    ragdollCount = 0,
    antiGrabProce = false,
    charAddedConn = nil,
    headConn = nil,
    renderConn = nil,
}

local function cleanupAntiGrab()
    if antiGrabState.charAddedConn then
        antiGrabState.charAddedConn:Disconnect()
        antiGrabState.charAddedConn = nil
    end
    if antiGrabState.headConn then
        antiGrabState.headConn:Disconnect()
        antiGrabState.headConn = nil
    end
    if antiGrabState.renderConn then
        antiGrabState.renderConn:Disconnect()
        antiGrabState.renderConn = nil
    end
    antiGrabState.antiGrabProce = false
    antiGrabState.ragdollCount = 0

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp then
        pcall(function() hrp.Anchored = false end)
    end
end

local function setupAntiGrabHandler(character)
    if not character or not antiGrabState.Enabled then return end
    local hrp = character:WaitForChild("HumanoidRootPart", 10)
    local hum = character:WaitForChild("Humanoid", 10)
    local head = character:WaitForChild("Head", 10)

    if not (hrp and hum and head) then return end

    if antiGrabState.headConn then
        antiGrabState.headConn:Disconnect()
        antiGrabState.headConn = nil
    end

    antiGrabState.headConn = head.ChildAdded:Connect(function(child)
        if child.Name ~= "PartOwner" or not antiGrabState.Enabled then return end

        hum.Sit = false

        if antiGrabState.ragdollCount < 100 then
            if not RagdollRemote then
                CharacterEvents = ReplicatedStorage:FindFirstChild("CharacterEvents")
                RagdollRemote = CharacterEvents and CharacterEvents:FindFirstChild("RagdollRemote")
            end
            if RagdollRemote then
                pcall(function() RagdollRemote:FireServer(hrp, 0) end)
            end
            antiGrabState.ragdollCount = antiGrabState.ragdollCount + 1
        end

        if not antiGrabState.antiGrabProce then
            antiGrabState.antiGrabProce = true
            hrp.Anchored = true

            local isHeld = LocalPlayer:WaitForChild("IsHeld", 5)
            while antiGrabState.Enabled and (not isHeld or not isHeld.Value) do
                task.wait()
            end

            if antiGrabState.renderConn then
                antiGrabState.renderConn:Disconnect()
                antiGrabState.renderConn = nil
            end

            antiGrabState.renderConn = RunService.RenderStepped:Connect(function()
                if hrp and hrp.Parent and hum then
                    hrp.CFrame = hrp.CFrame + hum.MoveDirection * 0.3
                end
            end)

            while antiGrabState.Enabled and isHeld and isHeld.Value do
                task.wait()
            end

            if antiGrabState.renderConn then
                antiGrabState.renderConn:Disconnect()
                antiGrabState.renderConn = nil
            end
            if hrp and hrp.Parent then
                hrp.Anchored = false
            end
            antiGrabState.antiGrabProce = false
        end
    end)
end

local function ToggleAntiGrab(enabled)
    antiGrabState.Enabled = enabled
    cleanupAntiGrab()

    if enabled then
        task.spawn(function()
            while antiGrabState.Enabled do
                if not StruggleRemote then
                    CharacterEvents = ReplicatedStorage:FindFirstChild("CharacterEvents")
                    StruggleRemote = CharacterEvents and CharacterEvents:FindFirstChild("Struggle")
                end
                if StruggleRemote then
                    pcall(function()
                        StruggleRemote:FireServer(LocalPlayer)
                    end)
                end
                antiGrabState.ragdollCount = 0
                task.wait(0.1)
            end
        end)

        if LocalPlayer.Character then
            task.spawn(setupAntiGrabHandler, LocalPlayer.Character)
        end
        antiGrabState.charAddedConn = LocalPlayer.CharacterAdded:Connect(setupAntiGrabHandler)
    end
end

AntiGrabGroup:AddToggle("AntiGrabToggle", {
    Text = "Anti Grab",
    Default = false,
    Callback = function(state)
        ToggleAntiGrab(state)
        if state then
            Library:Notify({ Title = "Unix", Description = "Anti Grab ON", Time = 2 })
        else
            Library:Notify({ Title = "Unix", Description = "Anti Grab OFF", Time = 2 })
        end
    end,
})

-- =====================================================
-- Anti Lag (指定抽出コード準拠版)
-- =====================================================
local AntiLagGroup = Tabs.Defense:AddRightGroupbox("Anti Lag", "activity")

local function ToggleAntiLag(enabled)
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local CharacterAndBeamMove = ps and ps:FindFirstChild("CharacterAndBeamMove")
    if CharacterAndBeamMove then
        CharacterAndBeamMove.Disabled = enabled
    end
end

AntiLagGroup:AddToggle("AntiLagToggle", {
    Text = "Anti Lag",
    Default = false,
    Callback = function(Value)
        ToggleAntiLag(Value)
        if Value then
            Library:Notify({ Title = "Unix", Description = "Anti Lag ON", Time = 2 })
        else
            Library:Notify({ Title = "Unix", Description = "Anti Lag OFF", Time = 2 })
        end
    end,
})

-- =====================================================
-- Extra Defense (抽出された全Anti系 + Auto Respawn / Auto Attacker)
-- =====================================================
local ExtraDefenseGroup = Tabs.Defense:AddLeftGroupbox("Extra Defenses", "shield-check")

local ExtraDefenseState = {
    AntiBurn = false,
    AntiExplosion = false,
    AntiBananaSit = false,
    AntiSticky = false,
    AntiPaint = false,
    AntiAFK = false,
    AntiVoid = false,
    AntiRagdoll = false,
    AntiInputLag = false,
    AntiKickGrab = false,
    AntiKickV2 = false,
    AutoRespawn = false,
    SelectedSpawn = "Spawn",
    AutoAttacker = false,
    AttackerMode = "Death",
    originalVoidHeight = nil,
    paintPartsBackup = {},
    paintConnections = {},
    notifiedNoCoins = false,
    SpawnLocations = {
        ["Spawn"] = CFrame.new(4, -7, -3),
        ["Green Safe-House"] = CFrame.new(-584, -6, 93),
        ["Chinese Safe-House"] = CFrame.new(579, 124, -94),
        ["Blue Safe-House"] = CFrame.new(538, 96, -372),
        ["Witch Safe-House"] = CFrame.new(296, -4, 494),
        ["Red Safe-House"] = CFrame.new(-516, -6, -162)
    }
}

local function getDefenseChar()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function getDefenseRoot()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getDefenseToysFolder()
    return Workspace:FindFirstChild(LocalPlayer.Name .. "SpawnedInToys")
end

-- 1. Anti-Burn
local burnConnection = nil
local mapHole = Workspace:FindFirstChild("Map")
    and Workspace.Map:FindFirstChild("Hole")
    and Workspace.Map.Hole:FindFirstChild("PoisonBigHole")
local extPart = mapHole and mapHole:FindFirstChild("ExtinguishPart")
local originalBurnPos = extPart and extPart.Position or Vector3.new()

local function ToggleAntiBurn(enabled)
    ExtraDefenseState.AntiBurn = enabled
    if enabled then
        if not burnConnection then
            burnConnection = RunService.Heartbeat:Connect(function()
                if not ExtraDefenseState.AntiBurn then return end
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if hrp and extPart then
                    local fireLight = hrp:FindFirstChild("FireLight")
                    local fireEmitter = hrp:FindFirstChild("FireParticleEmitter")
                    if fireLight or fireEmitter then
                        extPart.CFrame = hrp.CFrame
                    else
                        extPart.CFrame = CFrame.new(originalBurnPos)
                    end
                end
            end)
        end
    else
        if burnConnection then
            burnConnection:Disconnect()
            burnConnection = nil
        end
        if extPart then
            pcall(function() extPart.CFrame = CFrame.new(originalBurnPos) end)
        end
    end
end

-- 2. Anti-Explosion
local function ToggleAntiExplosion(enabled)
    ExtraDefenseState.AntiExplosion = enabled
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local handler = ps and ps:FindFirstChild("ClientExoplosionHandler")
    if handler then
        pcall(function() handler.Enabled = not enabled end)
    end
end

-- 3. Anti-Banana + Snowball
local function ToggleAntiBananaSit(enabled)
    ExtraDefenseState.AntiBananaSit = enabled
    if enabled then
        task.spawn(function()
            while ExtraDefenseState.AntiBananaSit do
                task.wait()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local cam = Workspace.CurrentCamera
                if hum and hrp and cam and hum.Health > 0 then
                    pcall(function()
                        hum.Sit = true
                        hum:ChangeState(Enum.HumanoidStateType.Running)
                        local vec = cam.CFrame.LookVector
                        hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + Vector3.new(vec.X, 0, vec.Z))
                    end)
                    task.wait()
                    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
                end
            end
        end)
    end
end

-- 4. Anti-Sticky
local function ToggleAntiSticky(enabled)
    ExtraDefenseState.AntiSticky = enabled
    local ps = LocalPlayer:FindFirstChild("PlayerScripts")
    local stickyScript = ps and ps:FindFirstChild("StickyPartsTouchDetection")
    if stickyScript then
        pcall(function() stickyScript.Disabled = enabled end)
    end
end

-- 5. Anti-Paint
local function ToggleAntiPaint(enabled)
    ExtraDefenseState.AntiPaint = enabled

    local function setTouchQuery(state)
        local char = LocalPlayer.Character
        if char then
            for _, v in ipairs(char:GetChildren()) do
                if v:IsA("BasePart") then
                    pcall(function()
                        v.CanTouch = state
                        v.CanQuery = state
                    end)
                end
            end
        end
    end

    if enabled then
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and obj.Name == "PaintPlayerPart" then
                pcall(function()
                    local clone = obj:Clone()
                    clone.Archivable = true
                    ExtraDefenseState.paintPartsBackup[obj:GetDebugId()] = {
                        clone = clone,
                        parent = obj.Parent
                    }
                    obj:Destroy()
                end)
            end
        end

        local conn = Workspace.DescendantAdded:Connect(function(obj)
            if ExtraDefenseState.AntiPaint and obj:IsA("BasePart") and obj.Name == "PaintPlayerPart" then
                task.defer(function()
                    if obj and obj.Parent then
                        pcall(function()
                            local clone = obj:Clone()
                            clone.Archivable = true
                            ExtraDefenseState.paintPartsBackup[obj:GetDebugId()] = {
                                clone = clone,
                                parent = obj.Parent
                            }
                            obj:Destroy()
                        end)
                    end
                end)
            end
        end)
        table.insert(ExtraDefenseState.paintConnections, conn)
        setTouchQuery(false)
    else
        for _, conn in ipairs(ExtraDefenseState.paintConnections) do
            if conn.Connected then conn:Disconnect() end
        end
        ExtraDefenseState.paintConnections = {}

        for _, data in pairs(ExtraDefenseState.paintPartsBackup) do
            if data.clone and data.parent then
                pcall(function() data.clone.Parent = data.parent end)
            end
        end
        ExtraDefenseState.paintPartsBackup = {}
        setTouchQuery(true)
    end
end

-- 6. Anti-AFK
local afkIdledConn = nil
local function ToggleAntiAFK(enabled)
    ExtraDefenseState.AntiAFK = enabled
    if not enabled then
        if afkIdledConn then
            afkIdledConn:Disconnect()
            afkIdledConn = nil
        end
        return
    end

    if not afkIdledConn then
        afkIdledConn = LocalPlayer.Idled:Connect(function()
            if ExtraDefenseState.AntiAFK then
                pcall(function()
                    VirtualUser:CaptureController()
                    VirtualUser:ClickButton2(Vector2.new())
                end)
            end
        end)
    end

    task.spawn(function()
        while ExtraDefenseState.AntiAFK do
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:Button1Down(Vector2.new(0, 0))
            end)
            task.wait(0.1)
            pcall(function()
                VirtualUser:Button1Up(Vector2.new(0, 0))
            end)
            task.wait(600)
        end
    end)
end

-- 7. Anti-Void
local function ToggleAntiVoid(enabled)
    ExtraDefenseState.AntiVoid = enabled
    if enabled then
        if not ExtraDefenseState.originalVoidHeight then
            ExtraDefenseState.originalVoidHeight = Workspace.FallenPartsDestroyHeight
        end
        pcall(function() Workspace.FallenPartsDestroyHeight = -1e95 end)
    else
        pcall(function()
            Workspace.FallenPartsDestroyHeight = ExtraDefenseState.originalVoidHeight or -500
        end)
    end
end

-- 8. Anti-Ragdoll
local ragdollConnections = {}
local ragdollCharAddedConn = nil

local function ToggleAntiRagdoll(enabled)
    ExtraDefenseState.AntiRagdoll = enabled

    local function clearConnections()
        for _, conn in ipairs(ragdollConnections) do
            if conn then conn:Disconnect() end
        end
        ragdollConnections = {}
    end

    local function protectHumanoid(humanoid)
        pcall(function()
            humanoid.BreakJointsOnDeath = false
            humanoid.AutoRotate = true
            humanoid.PlatformStand = false
        end)

        table.insert(ragdollConnections, humanoid.HealthChanged:Connect(function(health)
            if ExtraDefenseState.AntiRagdoll and health <= 0 then
                pcall(function() humanoid.Health = 1 end)
            end
        end))

        table.insert(ragdollConnections, humanoid:GetPropertyChangedSignal("AutoRotate"):Connect(function()
            if ExtraDefenseState.AntiRagdoll and humanoid.AutoRotate == false then
                pcall(function() humanoid.AutoRotate = true end)
            end
        end))

        table.insert(ragdollConnections, humanoid:GetPropertyChangedSignal("PlatformStand"):Connect(function()
            if ExtraDefenseState.AntiRagdoll and humanoid.PlatformStand == true then
                pcall(function() humanoid.PlatformStand = false end)
            end
        end))

        table.insert(ragdollConnections, RunService.RenderStepped:Connect(function()
            if ExtraDefenseState.AntiRagdoll then
                if humanoid.Sit and humanoid.SeatPart == nil then
                    pcall(function() humanoid.Sit = false end)
                end
            end
        end))
    end

    local function onCharacter(char)
        local humanoid = char:WaitForChild("Humanoid", 5)
        if humanoid and ExtraDefenseState.AntiRagdoll then
            protectHumanoid(humanoid)
        end
    end

    if enabled then
        if LocalPlayer.Character then
            onCharacter(LocalPlayer.Character)
        end
        ragdollCharAddedConn = LocalPlayer.CharacterAdded:Connect(onCharacter)
    else
        clearConnections()
        if ragdollCharAddedConn then
            ragdollCharAddedConn:Disconnect()
            ragdollCharAddedConn = nil
        end
    end
end

-- 9. Anti-InputLag
local function ToggleAntiInputLag(enabled)
    ExtraDefenseState.AntiInputLag = enabled
    if enabled then
        task.spawn(function()
            local ToyName = "FoodHamburger"
            while ExtraDefenseState.AntiInputLag do
                local char = LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                if not hrp then
                    RunService.Heartbeat:Wait()
                    continue
                end

                local toysFolder = getDefenseToysFolder()
                local burger = toysFolder and toysFolder:FindFirstChild(ToyName)
                if not burger and ExtraDefenseState.AntiInputLag then
                    pcall(function()
                        SpawnRemoteAnti:InvokeServer(ToyName, hrp.CFrame * CFrame.new(0, 5, 0), Vector3.new(0, 0, 0))
                    end)
                    task.wait(0.1)
                    continue
                end

                if burger and ExtraDefenseState.AntiInputLag then
                    local holdPart = burger:FindFirstChild("HoldPart", true)
                    if holdPart then
                        local hRemote = holdPart:FindFirstChild("HoldItemRemoteFunction")
                        local dRemote = holdPart:FindFirstChild("DropItemRemoteFunction")
                        local hPlayer = holdPart:FindFirstChild("HoldingPlayer")
                        if hPlayer and hPlayer.Value and hPlayer.Value ~= LocalPlayer then
                            if dRemote then
                                pcall(function()
                                    dRemote:InvokeServer(burger, hrp.CFrame * CFrame.new(0, 2000, 0), Vector3.new(0, 0, 0))
                                end)
                            end
                            pcall(function() burger:Destroy() end)
                        elseif hRemote and dRemote then
                            pcall(function()
                                hRemote:InvokeServer(burger, char)
                                dRemote:InvokeServer(burger, hrp.CFrame * CFrame.new(0, 2000, 0), Vector3.new(0, 0, 0))
                            end)
                        end
                    end
                end
                task.wait()
            end
        end)
    end
end

-- 10. Anti-Kick-Grab
local antiKickGrabConn = nil
local function ToggleAntiKickGrab(enabled)
    ExtraDefenseState.AntiKickGrab = enabled
    if antiKickGrabConn then
        antiKickGrabConn:Disconnect()
        antiKickGrabConn = nil
    end
    if enabled then
        antiKickGrabConn = RunService.Heartbeat:Connect(function()
            if not ExtraDefenseState.AntiKickGrab then return end
            local character = LocalPlayer.Character
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local fp = hrp:FindFirstChild("FirePlayerPart")
                local partOwner = fp and fp:FindFirstChild("PartOwner")
                if partOwner and partOwner.Value ~= LocalPlayer.Name then
                    pcall(function()
                        if RagdollRemote then RagdollRemote:FireServer(hrp, 0) end
                        if StruggleRemote then StruggleRemote:FireServer() end
                    end)
                end
            end
        end)
    end
end

-- 11. Anti-Kick V2 (NinjaKunai)
local function ToggleAntiKickV2(enabled)
    ExtraDefenseState.AntiKickV2 = enabled
    if enabled then
        ExtraDefenseState.notifiedNoCoins = false
    end

    local function inner_toyspn(toyName, cf)
        if SpawnRemoteAnti then
            SpawnRemoteAnti:InvokeServer(toyName, cf, Vector3.new(0, 0, 0))
        end
    end

    local function inner_toyspn2(toyName)
        local hrp = getDefenseRoot()
        if hrp then
            local cf = hrp.CFrame
            inner_toyspn(toyName, cf - Vector3.new(cf.LookVector.X * 20, -15, cf.LookVector.Z * 20))
        end
    end

    local function kickLoop()
        local character = LocalPlayer.Character
        if not character then return end

        local hrp = character:FindFirstChild("HumanoidRootPart")
        local hum = character:FindFirstChildOfClass("Humanoid")
        local leg = character:FindFirstChild("Right Leg") or character:FindFirstChild("RightFoot")
        if not hrp or not hum or not leg or hum.Health <= 0 then return end
        if LocalPlayer:FindFirstChild("InPlot") and LocalPlayer.InPlot.Value then return end

        local toysFolder = getDefenseToysFolder()
        if not toysFolder then return end

        local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local menuGui = pg and pg:FindFirstChild("MenuGui")
        local toyContents = menuGui
            and menuGui:FindFirstChild("Menu")
            and menuGui.Menu:FindFirstChild("TabContents")
            and menuGui.Menu.TabContents:FindFirstChild("Toys")
            and menuGui.Menu.TabContents.Toys:FindFirstChild("Contents")

        if toyContents and not toyContents:FindFirstChild("NinjaKunai") and BuyToyRemoteAnti then
            local ok, success = pcall(function()
                return BuyToyRemoteAnti:InvokeServer("NinjaKunai")
            end)
            if not ok or not success then
                if not ExtraDefenseState.notifiedNoCoins then
                    Library:Notify({ Title = "Anti Kick V2", Description = "NinjaKunai の購入に必要なコインが足りません", Time = 3 })
                    ExtraDefenseState.notifiedNoCoins = true
                end
                return
            end
        end

        local kunai = toysFolder:FindFirstChild("NinjaKunai")
        if kunai then
            local sticky = kunai:FindFirstChild("StickyPart", true)
            if sticky then
                local weld = sticky:FindFirstChild("StickyWeld")
                local attachedPart = weld and weld.Part1
                if not weld or attachedPart ~= leg then
                    if DestroyToyAnti then pcall(function() DestroyToyAnti:FireServer(kunai) end) end
                    task.wait(0.1)
                end
            else
                if DestroyToyAnti then pcall(function() DestroyToyAnti:FireServer(kunai) end) end
                task.wait(0.1)
            end
        elseif LocalPlayer:FindFirstChild("CanSpawnToy") and LocalPlayer.CanSpawnToy.Value then
            task.spawn(function() pcall(inner_toyspn2, "NinjaKunai") end)
            local newKunai = toysFolder:WaitForChild("NinjaKunai", 3)
            if newKunai then
                local sticky = newKunai:FindFirstChild("StickyPart", true)
                if sticky then
                    local weld = sticky:WaitForChild("StickyWeld", 2)
                    if SetNetworkOwnerAnti then pcall(function() SetNetworkOwnerAnti:FireServer(sticky, sticky.CFrame) end) end
                    local retry = 0
                    while ExtraDefenseState.AntiKickV2 and weld and weld.Part1 == nil and retry < 20 do
                        if StickyPartEvent then
                            pcall(function()
                                StickyPartEvent:FireServer(
                                    sticky,
                                    leg,
                                    CFrame.new(0.0490287527, 0.5, 0, 0, 0.00739139877, -0.999561906,
                                        -0.998452604, -0.0478846952, 0.0282763243, -0.0476547107, 0.99882561, 0) * CFrame.Angles(0, 0, 0)
                                )
                            end)
                        end
                        task.wait(0.1)
                        retry = retry + 1
                    end
                end
            end
        end
    end

    if enabled then
        task.spawn(function()
            while ExtraDefenseState.AntiKickV2 do
                pcall(kickLoop)
                task.wait(0.1)
            end
        end)
    end
end

-- 12. Auto-Respawn
local respawnConnection = nil
local function ToggleAutoRespawn(enabled, spawnLocation)
    ExtraDefenseState.AutoRespawn = enabled
    if spawnLocation then
        ExtraDefenseState.SelectedSpawn = spawnLocation
    end
    if respawnConnection then
        respawnConnection:Disconnect()
        respawnConnection = nil
    end
    if enabled then
        respawnConnection = LocalPlayer.CharacterAdded:Connect(function(char)
            if not ExtraDefenseState.AutoRespawn then return end
            local hrp = char:WaitForChild("HumanoidRootPart", 5)
            if hrp then
                local targetCFrame = ExtraDefenseState.SpawnLocations[ExtraDefenseState.SelectedSpawn]
                if targetCFrame then
                    task.wait()
                    pcall(function() hrp.CFrame = targetCFrame end)
                end
            end
        end)
    end
end

-- 13. Auto-Attacker
local attackerCoroutine = nil
local function ToggleAutoAttacker(enabled, mode)
    ExtraDefenseState.AutoAttacker = enabled
    if mode then
        ExtraDefenseState.AttackerMode = mode
    end
    if attackerCoroutine then
        pcall(function() coroutine.close(attackerCoroutine) end)
        attackerCoroutine = nil
    end
    if not enabled then return end

    attackerCoroutine = coroutine.create(function()
        while ExtraDefenseState.AutoAttacker do
            task.wait(0.02)
            local character = LocalPlayer.Character
            local head = character and character:FindFirstChild("Head")
            local localHRP = character and character:FindFirstChild("HumanoidRootPart")
            if not (character and head and localHRP) then continue end

            local partOwner = head:FindFirstChild("PartOwner")
            if not partOwner then continue end

            local attacker = Players:FindFirstChild(partOwner.Value)
            if not (attacker and attacker.Character) then continue end

            local targetChar = attacker.Character
            local hrp = targetChar:FindFirstChild("HumanoidRootPart")
            local hum = targetChar:FindFirstChildOfClass("Humanoid")
            local torso = targetChar:FindFirstChild("Torso") or targetChar:FindFirstChild("UpperTorso")
            if not hrp or not hum then continue end

            pcall(function()
                if StruggleRemote then StruggleRemote:FireServer() end
            end)

            if ExtraDefenseState.AttackerMode == "Death" then
                pcall(function()
                    if SetNetworkOwner then SetNetworkOwner:FireServer(hrp, hrp.CFrame) end
                    task.wait(0.05)
                    for _, bp in ipairs(targetChar:GetChildren()) do
                        if bp:IsA("BasePart") then
                            bp.CFrame = CFrame.new(0, -1e9, 0)
                            bp.CanCollide = false
                        end
                    end
                    hum.Health = 0
                    hum:ChangeState(Enum.HumanoidStateType.Dead)
                    if DestroyGrabLine then DestroyGrabLine:FireServer(hrp) end
                end)
            elseif ExtraDefenseState.AttackerMode == "Knockback" then
                local knockback = Instance.new("BodyVelocity")
                knockback.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                knockback.Velocity = (localHRP.CFrame.LookVector * 200) + Vector3.new(0, 50, 0)
                knockback.Parent = hrp
                Debris:AddItem(knockback, 1)
            elseif ExtraDefenseState.AttackerMode == "airSuspend" and torso then
                local velocity = torso:FindFirstChild("l") or Instance.new("BodyVelocity")
                velocity.Name = "l"
                velocity.Velocity = Vector3.new(0, 5000, 0)
                velocity.MaxForce = Vector3.new(0, math.huge, 0)
                velocity.Parent = torso
                Debris:AddItem(velocity, 1)
            elseif ExtraDefenseState.AttackerMode == "Freeze" then
                local freezeVel = Instance.new("BodyVelocity")
                freezeVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)
                freezeVel.Velocity = Vector3.new(0, 0, 0)
                freezeVel.Parent = hrp
                Debris:AddItem(freezeVel, 2)
            end
        end
    end)
    coroutine.resume(attackerCoroutine)
end

local spawnLocationNames = {
    "Spawn",
    "Green Safe-House",
    "Chinese Safe-House",
    "Blue Safe-House",
    "Witch Safe-House",
    "Red Safe-House"
}

ExtraDefenseGroup:AddToggle("AntiBurnToggle", {
    Text = "Anti Burn",
    Default = false,
    Callback = function(state) ToggleAntiBurn(state) end,
})

ExtraDefenseGroup:AddToggle("AntiExplosionToggle", {
    Text = "Anti Explosion",
    Default = false,
    Callback = function(state) ToggleAntiExplosion(state) end,
})

ExtraDefenseGroup:AddToggle("AntiBananaSitToggle", {
    Text = "Anti Banana Sit",
    Default = false,
    Callback = function(state) ToggleAntiBananaSit(state) end,
})

ExtraDefenseGroup:AddToggle("AntiStickyToggle", {
    Text = "Anti Sticky",
    Default = false,
    Callback = function(state) ToggleAntiSticky(state) end,
})

ExtraDefenseGroup:AddToggle("AntiPaintToggle", {
    Text = "Anti Paint",
    Default = false,
    Callback = function(state) ToggleAntiPaint(state) end,
})

ExtraDefenseGroup:AddToggle("AntiAFKToggle", {
    Text = "Anti AFK",
    Default = false,
    Callback = function(state) ToggleAntiAFK(state) end,
})

ExtraDefenseGroup:AddToggle("AntiVoidToggle", {
    Text = "Anti Void",
    Default = false,
    Callback = function(state) ToggleAntiVoid(state) end,
})

ExtraDefenseGroup:AddToggle("AntiRagdollToggle", {
    Text = "Anti Ragdoll",
    Default = false,
    Callback = function(state) ToggleAntiRagdoll(state) end,
})

ExtraDefenseGroup:AddToggle("AntiKickGrabToggle", {
    Text = "Anti Kick Grab",
    Default = false,
    Callback = function(state) ToggleAntiKickGrab(state) end,
})

ExtraDefenseGroup:AddToggle("AntiKickV2Toggle", {
    Text = "Anti Kick V2 (Kunai)",
    Default = false,
    Callback = function(state) ToggleAntiKickV2(state) end,
})

ExtraDefenseGroup:AddToggle("AntiInputLagToggle", {
    Text = "Anti Input Lag",
    Default = false,
    Callback = function(state) ToggleAntiInputLag(state) end,
})

ExtraDefenseGroup:AddDivider()

ExtraDefenseGroup:AddDropdown("AutoRespawnLocation", {
    Text = "Respawn Location",
    Values = spawnLocationNames,
    Default = "Spawn",
    Callback = function(v)
        ExtraDefenseState.SelectedSpawn = v
    end,
})

ExtraDefenseGroup:AddToggle("AutoRespawnToggle", {
    Text = "Auto Respawn",
    Default = false,
    Callback = function(state) ToggleAutoRespawn(state, ExtraDefenseState.SelectedSpawn) end,
})

ExtraDefenseGroup:AddDropdown("AutoAttackerModeSelect", {
    Text = "Attacker Mode",
    Values = { "Death", "Knockback", "airSuspend", "Freeze" },
    Default = "Death",
    Callback = function(v)
        ExtraDefenseState.AttackerMode = v
    end,
})

ExtraDefenseGroup:AddToggle("AutoAttackerToggle", {
    Text = "Auto Attacker",
    Default = false,
    Callback = function(state) ToggleAutoAttacker(state, ExtraDefenseState.AttackerMode) end,
})

-- =====================================================
-- Server タブ (ラインラグ)
-- =====================================================
local ServerGroup = Tabs.Server:AddLeftGroupbox("Server Actions", "server")

local LineLagRunning = false
local LineLagTask = nil
local LineLagBurst = 10
local LineLagInterval = 0.04

local function stopServerLineLag()
    LineLagRunning = false
    if LineLagTask then
        pcall(function() task.cancel(LineLagTask) end)
        LineLagTask = nil
    end
end

ServerGroup:AddSlider("LineLagBurstSlider", {
    Text = "Line Lag 送信回数",
    Default = 10,
    Min = 1,
    Max = 120,
    Rounding = 0,
    Callback = function(Value)
        LineLagBurst = Value
    end,
})

ServerGroup:AddSlider("LineLagIntervalMsSlider", {
    Text = "Line Lag 送信間隔 (ms)",
    Default = 40,
    Min = 10,
    Max = 500,
    Rounding = 0,
    Callback = function(Value)
        LineLagInterval = Value / 1000
    end,
})

ServerGroup:AddToggle("LineLagToggle", {
    Text = "Line Lag",
    Default = false,
    Callback = function(state)
        if state then
            if not CreateLineRemote then
                Library:Notify({ Title = "Error", Description = "CreateGrabLineが見つかりません", Time = 3 })
                if Library.Options.LineLagToggle then Library.Options.LineLagToggle:SetValue(false) end
                return
            end
            stopServerLineLag()
            LineLagRunning = true
            markAllBlackholeTargets(false)
            Library:Notify({ Title = "Unix", Description = "Line Lagを開始しました", Time = 2 })

            LineLagTask = task.spawn(function()
                while LineLagRunning do
                    local spawnLoc = Workspace:FindFirstChild("SpawnLocation")
                        or Workspace:FindFirstChild("Spawn")
                        or (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"))

                    if spawnLoc then
                        local burst = math.max(1, math.floor(LineLagBurst or 10))
                        for _ = 1, burst do
                            if not LineLagRunning then break end
                            pcall(function()
                                CreateLineRemote:FireServer(spawnLoc, CFrame.new(
                                    math.random(-2000000000, 2000000000),
                                    0,
                                    math.random(-2000000000, 2000000000)
                                ))
                            end)
                        end
                    end

                    task.wait(math.max(0.01, LineLagInterval or 0.04))
                end
            end)
        else
            stopServerLineLag()
            Library:Notify({ Title = "Unix", Description = "Line Lagを停止しました", Time = 2 })
        end
    end,
})

-- =====================================================
-- Settings タブ (Config 機能)
-- =====================================================
local SettingsGroup = Tabs.Settings:AddLeftGroupbox("Menu", "wrench")
SettingsGroup:AddButton({ Text = "Unload", Func = function() Library:Unload() end })

local ConfigGroup = Tabs.Settings:AddLeftGroupbox("Config", "folder")

ConfigGroup:AddButton({
    Text = "Save Config",
    Func = function()
        SaveManager:Save()
        Library:Notify({ Title = "Unix", Description = "設定を保存しました", Time = 2 })
    end,
})

ConfigGroup:AddButton({
    Text = "Load Config",
    Func = function()
        SaveManager:Load()
        Library:Notify({ Title = "Unix", Description = "設定を読み込みました", Time = 2 })
    end,
})

ConfigGroup:AddToggle("NotifySoundToggle", {
    Text = "Notify Sound",
    Default = true,
    Callback = function(state) NotifySoundEnabled = state end,
})

ThemeManager:ApplyToTab(Tabs.Settings)

-- =====================================================
-- Active Status 更新＆Quick Actions ボタン登録
-- =====================================================
local function refreshActiveStatus()
    local active = {}
    if GrabKickState.Enabled then table.insert(active, "Grab Kick") end
    if orbitRunning then table.insert(active, "Drift Kick") end
    if gkaRunning then table.insert(active, "Drift Kick All") end
    if isActive then table.insert(active, "Kick All") end
    if noBlobRunning or noBlobLagRunning then table.insert(active, "No Blob Kick") end
    if IsActive then table.insert(active, "Anti Toy") end
    if antiGrabState.Enabled then table.insert(active, "Anti Grab") end
    if Library.Options.AntiLagToggle and Library.Options.AntiLagToggle.Value then table.insert(active, "Anti Lag") end
    if ExtraDefenseState.AntiBurn then table.insert(active, "Anti Burn") end
    if ExtraDefenseState.AntiExplosion then table.insert(active, "Anti Explosion") end
    if ExtraDefenseState.AntiBananaSit then table.insert(active, "Anti Banana Sit") end
    if ExtraDefenseState.AntiSticky then table.insert(active, "Anti Sticky") end
    if ExtraDefenseState.AntiPaint then table.insert(active, "Anti Paint") end
    if ExtraDefenseState.AntiAFK then table.insert(active, "Anti AFK") end
    if ExtraDefenseState.AntiVoid then table.insert(active, "Anti Void") end
    if ExtraDefenseState.AntiRagdoll then table.insert(active, "Anti Ragdoll") end
    if ExtraDefenseState.AntiKickGrab then table.insert(active, "Anti Kick Grab") end
    if ExtraDefenseState.AntiKickV2 then table.insert(active, "Anti Kick V2") end
    if ExtraDefenseState.AntiInputLag then table.insert(active, "Anti Input Lag") end
    if ExtraDefenseState.AutoRespawn then table.insert(active, "Auto Respawn") end
    if ExtraDefenseState.AutoAttacker then table.insert(active, "Auto Attacker") end
    if LineLagRunning then table.insert(active, "Line Lag") end
    if ThirdPersonFlag then table.insert(active, "Third Person") end
    if WaterWalkActive then table.insert(active, "Water Walk") end

    pcall(function()
        activeCountLabel:SetText("Active Features: " .. tostring(#active))
        if #active == 0 then
            activeListLabel:SetText("None")
        else
            activeListLabel:SetText(table.concat(active, ", "))
        end
    end)
end

task.spawn(function()
    while activeCountLabel do
        refreshActiveStatus()
        task.wait(0.5)
    end
end)

local function copyToClipboard(text)
    local setter = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if setter then
        pcall(setter, tostring(text))
        return true
    end
    return false
end

QuickActionsGroup:AddButton({
    Text = "Stop All Active",
    Func = function()
        GrabKickState.Enabled = false
        StopLagSpam()
        if GrabKickState.RunTask then pcall(function() task.cancel(GrabKickState.RunTask) end) GrabKickState.RunTask = nil end
        if GrabKickState.PaletteConn then pcall(function() GrabKickState.PaletteConn:Disconnect() end) GrabKickState.PaletteConn = nil end
        if GrabKickState.PaletteItem then pcall(function() GrabKickState.PaletteItem:Destroy() end) GrabKickState.PaletteItem = nil end

        orbitRunning = false
        currentLoopId = currentLoopId + 1
        gkaStop()
        isActive = false
        ResetTargetsKickAll()
        stopNoBlobLag()
        noBlobRunning = false

        IsActive = false
        Clear()
        ToggleAntiGrab(false)
        ToggleAntiLag(false)

        ToggleAntiBurn(false)
        ToggleAntiExplosion(false)
        ToggleAntiBananaSit(false)
        ToggleAntiSticky(false)
        ToggleAntiPaint(false)
        ToggleAntiAFK(false)
        ToggleAntiVoid(false)
        ToggleAntiRagdoll(false)
        ToggleAntiKickGrab(false)
        ToggleAntiKickV2(false)
        ToggleAntiInputLag(false)
        ToggleAutoRespawn(false)
        ToggleAutoAttacker(false)

        stopServerLineLag()

        local toggleKeys = {
            "GrabKickToggle", "DriftKickToggle", "AntiToyToggle", "AntiGrabToggle", "AntiLagToggle", "LineLagToggle",
            "AntiBurnToggle", "AntiExplosionToggle", "AntiBananaSitToggle", "AntiStickyToggle",
            "AntiPaintToggle", "AntiAFKToggle", "AntiVoidToggle", "AntiRagdollToggle",
            "AntiKickGrabToggle", "AntiKickV2Toggle", "AntiInputLagToggle",
            "AutoRespawnToggle", "AutoAttackerToggle"
        }
        for _, key in ipairs(toggleKeys) do
            if Library.Options[key] and Library.Options[key].Value then
                pcall(function() Library.Options[key]:SetValue(false) end)
            end
        end

        refreshActiveStatus()
        Library:Notify({ Title = "Unix", Description = "稼働中の機能を停止しました", Time = 2 })
    end,
})

QuickActionsGroup:AddButton({
    Text = "Copy UserId",
    Func = function()
        if copyToClipboard(LocalPlayer.UserId) then
            Library:Notify({ Title = "Unix", Description = "UserIdをコピーしました", Time = 2 })
        else
            Library:Notify({ Title = "Unix", Description = "UserId: " .. tostring(LocalPlayer.UserId), Time = 3 })
        end
    end,
})

QuickActionsGroup:AddButton({
    Text = "Copy JobId",
    Func = function()
        local jobId = game.JobId ~= "" and game.JobId or "Studio / Local"
        if copyToClipboard(jobId) then
            Library:Notify({ Title = "Unix", Description = "JobIdをコピーしました", Time = 2 })
        else
            Library:Notify({ Title = "Unix", Description = "JobId: " .. jobId, Time = 3 })
        end
    end,
})

QuickActionsGroup:AddButton({
    Text = "Rejoin Server",
    Func = function()
        Library:Notify({ Title = "Unix", Description = "サーバーに入り直しています...", Time = 2 })
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
    end,
})

-- =====================================================
-- Draggable Watermark (FPS & Ping)
-- =====================================================
local Watermark = Library:AddDraggableLabel("Unix | 0 fps | 0 ms", "lightbulb")
Watermark:SetVisible(true)
task.spawn(function()
    while Watermark and Watermark.Label and Watermark.Label.Parent do
        local ok, ping = pcall(function() return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
        if ok and ping then
            Watermark:SetText(("Unix | %d fps | %d ms"):format(math.floor(Stats.Workspace.Heartbeat:GetValue()), ping))
        end
        task.wait(1)
    end
end)

-- =====================================================
-- ブラックホール系キックで相手が抜けた時のみ通知
-- =====================================================
Players.PlayerAdded:Connect(function(player)
    if player and player.UserId then
        blackholeKickTargets[player.UserId] = nil
    end
end)

Players.PlayerRemoving:Connect(function(player)
    if not player or player == LocalPlayer then return end

    local userId = player.UserId
    local snapDisplay = player.DisplayName
    local snapName = player.Name
    local record = userId and blackholeKickTargets[userId]

    if record then
        local elapsed = os.clock() - (record.MarkedAt or 0)
        if elapsed <= 180 then
            local disp = record.DisplayName or snapDisplay or "Unknown"
            local uname = record.Name or snapName or "Unknown"
            blackholeKickTargets[userId] = nil
            task.delay(0.15, function()
                pcall(function()
                    Library:Notify({
                        Title = "<b>Player Kicked</b>",
                        Description = disp .. " (" .. uname .. ") was kicked.",
                        Time = 4,
                    })
                end)
            end)
            return
        end
        blackholeKickTargets[userId] = nil
    end
end)
