-- // UI Library V13 - Ultimate Animations, New Features, Perfect Toasts
local Library = {}

-- // Services
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- // Globals
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ModernUI_V13"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- // Themes Configuration
local Themes = {
    ["Modern Dark"] = {
        Main = Color3.fromRGB(18, 18, 22), Sidebar = Color3.fromRGB(12, 12, 15),
        Element = Color3.fromRGB(28, 28, 34), Accent = Color3.fromRGB(0, 200, 255),
        Text = Color3.fromRGB(240, 240, 240), SubText = Color3.fromRGB(140, 140, 150),
        Stroke = Color3.fromRGB(45, 45, 52)
    },
    ["Cyberpunk"] = {
        Main = Color3.fromRGB(15, 5, 25), Sidebar = Color3.fromRGB(10, 0, 15),
        Element = Color3.fromRGB(35, 15, 50), Accent = Color3.fromRGB(255, 0, 150),
        Text = Color3.fromRGB(255, 255, 255), SubText = Color3.fromRGB(200, 100, 200),
        Stroke = Color3.fromRGB(80, 20, 100)
    },
    ["Ocean"] = {
        Main = Color3.fromRGB(10, 25, 40), Sidebar = Color3.fromRGB(5, 15, 25),
        Element = Color3.fromRGB(15, 35, 55), Accent = Color3.fromRGB(0, 255, 200),
        Text = Color3.fromRGB(255, 255, 255), SubText = Color3.fromRGB(150, 200, 255),
        Stroke = Color3.fromRGB(20, 60, 90)
    }
}
local CurrentTheme = Themes["Modern Dark"]
local ThemeElements = { Frames = {}, Texts = {}, Accents = {}, Strokes = {} }

local function RegisterThemeElement(inst, type, key)
    if type == "Frame" then table.insert(ThemeElements.Frames, {Inst = inst, Key = key})
    elseif type == "Text" then table.insert(ThemeElements.Texts, {Inst = inst, Key = key})
    elseif type == "Accent" then table.insert(ThemeElements.Accents, {Inst = inst, Key = key}) 
    elseif type == "Stroke" then table.insert(ThemeElements.Strokes, {Inst = inst, Key = key}) end
end

-- // Helper Functions
local function Create(className, properties)
    local inst = Instance.new(className)
    for prop, val in pairs(properties) do inst[prop] = val end
    return inst
end

local function CreateCorner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 6), Parent = parent })
end

local function CreateStroke(parent, color)
    return Create("UIStroke", { Color = color, Thickness = 1, Parent = parent })
end

-- // NEW: Click Animation Helper
local function AddClickAnimation(guiObject)
    local scale = Instance.new("UIScale")
    scale.Parent = guiObject
    
    guiObject.MouseButton1Down:Connect(function()
        TweenService:Create(scale, TweenInfo.new(0.1), {Scale = 0.95}):Play()
    end)
    guiObject.MouseButton1Up:Connect(function()
        TweenService:Create(scale, TweenInfo.new(0.1), {Scale = 1}):Play()
    end)
    guiObject.MouseLeave:Connect(function()
        TweenService:Create(scale, TweenInfo.new(0.1), {Scale = 1}):Play()
    end)
end

local function FormatKey(input)
    local str = tostring(input)
    str = str:gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
    if str == "MouseButton1" then return "MB1"
    elseif str == "MouseButton2" then return "MB2"
    elseif str == "MouseButton3" then return "MB3" end
    return str
end

-- // Cool Localized Loading Animation
local function PlayLocalLoadingAnimation()
    local LoadContainer = Create("Frame", {
        Size = UDim2.new(0, 80, 0, 80), Position = UDim2.new(0.5, -40, 0.5, -40),
        BackgroundTransparency = 1, ZIndex = 100, Parent = ScreenGui
    })

    local Ring = Create("Frame", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Parent = LoadContainer })
end
return Library
