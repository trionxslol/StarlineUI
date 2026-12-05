-- // ModernUI V18 - Matrix / hacker style: one HUD island, matrix rain, terminal boot, mono font
local Library = {}
Library.Version = "1.0.0"
Library.Flags = {}                  -- saved controls (toggle, slider, dropdown, textbox)
Library.NotificationsEnabled = true
Library.Binding = false             -- true while a keybind is being rebound

-- // Services
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local TextService = game:GetService("TextService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

-- // GUI parent: hidden UI container / CoreGui sits above every PlayerGui, fallback is PlayerGui
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local GUI_NAME = "ModernUI"

local function GetGuiParent()
    if type(gethui) == "function" then
        local ok, ui = pcall(gethui)
        if ok and typeof(ui) == "Instance" then return ui end
    end
    local ok = pcall(function() return CoreGui.Name end)
    if ok then return CoreGui end
    return PlayerGui
end

local GuiParent = GetGuiParent()

-- cleanup old instances (all possible parents, old names too)
for _, parent in ipairs({ GuiParent, PlayerGui, CoreGui }) do
    pcall(function()
        for _, child in ipairs(parent:GetChildren()) do
            if child:IsA("ScreenGui") and (string.sub(child.Name, 1, 8) == "ModernUI" or child:FindFirstChild("DynamicIsland", true)) then
                child:Destroy()
            end
        end
    end)
end
local oldBlur = Lighting:FindFirstChild("ModernUIBlur")
if oldBlur then oldBlur:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 2147483647   -- highest possible, always drawn above other GUIs
pcall(function() ScreenGui.OnTopOfCoreBlur = true end)
pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
end)
ScreenGui.Parent = GuiParent

-- // Themes
local Themes = {
    ["Modern Dark"] = {
        Main = Color3.fromRGB(18, 18, 22), Sidebar = Color3.fromRGB(12, 12, 15),
        Element = Color3.fromRGB(30, 30, 37), Accent = Color3.fromRGB(0, 200, 255),
        Text = Color3.fromRGB(240, 240, 240), SubText = Color3.fromRGB(145, 145, 158),
        Stroke = Color3.fromRGB(52, 52, 62)
    },
    ["Cyberpunk"] = {
        Main = Color3.fromRGB(18, 6, 28), Sidebar = Color3.fromRGB(10, 0, 16),
        Element = Color3.fromRGB(38, 16, 54), Accent = Color3.fromRGB(255, 0, 150),
        Text = Color3.fromRGB(255, 255, 255), SubText = Color3.fromRGB(200, 120, 210),
        Stroke = Color3.fromRGB(90, 24, 112)
    },
    ["Ocean"] = {
        Main = Color3.fromRGB(10, 25, 40), Sidebar = Color3.fromRGB(5, 15, 25),
        Element = Color3.fromRGB(16, 38, 58), Accent = Color3.fromRGB(0, 255, 200),
        Text = Color3.fromRGB(255, 255, 255), SubText = Color3.fromRGB(150, 200, 255),
        Stroke = Color3.fromRGB(26, 70, 100)
    },
    ["Amethyst"] = {
        Main = Color3.fromRGB(20, 16, 30), Sidebar = Color3.fromRGB(13, 10, 20),
        Element = Color3.fromRGB(33, 27, 48), Accent = Color3.fromRGB(165, 120, 255),
        Text = Color3.fromRGB(245, 240, 255), SubText = Color3.fromRGB(150, 140, 175),
        Stroke = Color3.fromRGB(58, 48, 82)
    }
}
Themes["Crimson"] = {
    Main = Color3.fromRGB(24, 12, 14), Sidebar = Color3.fromRGB(16, 8, 10),
    Element = Color3.fromRGB(40, 20, 24), Accent = Color3.fromRGB(255, 70, 90),
    Text = Color3.fromRGB(250, 240, 240), SubText = Color3.fromRGB(170, 140, 145),
    Stroke = Color3.fromRGB(78, 38, 46)
}
Themes["Forest"] = {
    Main = Color3.fromRGB(12, 22, 16), Sidebar = Color3.fromRGB(8, 15, 11),
    Element = Color3.fromRGB(20, 36, 26), Accent = Color3.fromRGB(90, 230, 130),
    Text = Color3.fromRGB(235, 250, 240), SubText = Color3.fromRGB(130, 165, 140),
    Stroke = Color3.fromRGB(36, 66, 46)
}
Themes["Matrix"] = {
    Main = Color3.fromRGB(3, 9, 5), Sidebar = Color3.fromRGB(2, 6, 3),
    Element = Color3.fromRGB(7, 20, 11), Accent = Color3.fromRGB(0, 255, 70),
    Text = Color3.fromRGB(195, 255, 210), SubText = Color3.fromRGB(70, 160, 90),
    Stroke = Color3.fromRGB(0, 74, 28)
}
local ThemeOrder = { "Matrix", "Modern Dark", "Cyberpunk", "Ocean", "Amethyst", "Crimson", "Forest" }
local CurrentTheme = Themes["Matrix"]
local Themed = {}          -- { {Inst, Prop, Key} }
local ThemeCallbacks = {}  -- functions that re-render state-dependent colors

local function Theme(inst, prop, key)
    table.insert(Themed, { Inst = inst, Prop = prop, Key = key })
    inst[prop] = CurrentTheme[key]
end

local function OnTheme(fn)
    table.insert(ThemeCallbacks, fn)
end

-- // Helpers
local function Create(className, props)
    local inst = Instance.new(className)
    local parent = props.Parent
    for prop, val in pairs(props) do
        if prop ~= "Parent" then inst[prop] = val end
    end
    inst.Parent = parent
    return inst
end

local function Tween(inst, props, time, style, dir)
    local tw = TweenService:Create(inst, TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Corner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 8), Parent = parent })
end

local function Stroke(parent, thickness)
    local s = Create("UIStroke", { Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = parent })
    Theme(s, "Color", "Stroke")
    return s
end

local function FormatKey(input)
    local str = tostring(input)
    str = str:gsub("Enum.KeyCode.", ""):gsub("Enum.UserInputType.", "")
    if str == "MouseButton1" then return "MB1"
    elseif str == "MouseButton2" then return "MB2"
    elseif str == "MouseButton3" then return "MB3" end
    return str
end

local function FormatVersion(v)
    v = tostring(v)
    if v:sub(1, 1):lower() ~= "v" then v = "v" .. v end
    return v
end

local function GetGameName()
    local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
    if ok and info and info.Name then return info.Name end
    return "Unknown Game"
end

local function IsPointer(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function IsMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

-- Decides if a hotkey press should fire.
-- Keyboard keys ignore "gameProcessed" (games/Roblox itself, e.g. Shift Lock on RShift, mark them as processed),
-- but never fire while the player is typing in a TextBox. Mouse buttons still respect gameProcessed.
local function ShouldFire(input, gameProcessed)
    if UserInputService:GetFocusedTextBox() then return false end
    if input.UserInputType == Enum.UserInputType.Keyboard then return true end
    return not gameProcessed
end

-- Resolves a saved enum like { Type = "KeyCode", Name = "RightShift" }
local function ResolveSavedKey(tk)
    if type(tk) ~= "table" or not tk.Type or not tk.Name then return nil end
    local typeName = tostring(tk.Type):gsub("^Enum%.", "")
    local ok, item = pcall(function() return Enum[typeName][tk.Name] end)
    if ok and item then return item end
    return nil
end

-- // Glass row used by every element
local function MakeRow(parent, height)
    local Row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, height), BackgroundTransparency = 0.3,
        BorderSizePixel = 0, ClipsDescendants = true, Parent = parent
    })
    Theme(Row, "BackgroundColor3", "Element")
    Corner(Row, 10)
    local RowStroke = Stroke(Row)
    RowStroke.Transparency = 0.2
    return Row, RowStroke
end

local function MakeHit(row)
    return Create("TextButton", {
        Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = row
    })
end

local function AddHover(hit, rowStroke)
    hit.MouseEnter:Connect(function()
        Tween(rowStroke, { Color = CurrentTheme.Accent, Transparency = 0.35 }, 0.15)
        if rowStroke.Parent then Tween(rowStroke.Parent, { BackgroundTransparency = 0.15 }, 0.15) end
    end)
    hit.MouseLeave:Connect(function()
        Tween(rowStroke, { Color = CurrentTheme.Stroke, Transparency = 0.2 }, 0.15)
        if rowStroke.Parent then Tween(rowStroke.Parent, { BackgroundTransparency = 0.3 }, 0.15) end
    end)
end

local function AddClickScale(hit, target)
    local scale = Create("UIScale", { Parent = target })
    hit.MouseButton1Down:Connect(function() Tween(scale, { Scale = 0.98 }, 0.08) end)
    hit.MouseButton1Up:Connect(function() Tween(scale, { Scale = 1 }, 0.12) end)
    hit.MouseLeave:Connect(function() Tween(scale, { Scale = 1 }, 0.12) end)
end

local function MakeLabel(parent, text, size, font, colorKey, props)
    local lbl = Create("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextSize = size or 14, Font = font or Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = parent
    })
    if props then for k, v in pairs(props) do lbl[k] = v end end
    Theme(lbl, "TextColor3", colorKey or "Text")
    return lbl
end

-- // Loading animation: terminal boot sequence
local BOOT_LINES = {
    "> initializing core...",
    "> bypassing firewall ......... OK",
    "> decrypting modules ........ OK",
    "> injecting interface ....... OK",
    "> ACCESS GRANTED"
}

local function PlayLoadingAnimation(onDone, name)
    local Box = Create("Frame", {
        Size = UDim2.fromOffset(330, 132), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        BackgroundColor3 = Color3.fromRGB(2, 7, 3), BackgroundTransparency = 0.03, BorderSizePixel = 0,
        ClipsDescendants = true, ZIndex = 100, Parent = ScreenGui
    })
    Corner(Box, 10)
    local BoxStroke = Create("UIStroke", { Thickness = 1.5, Color = CurrentTheme.Accent, Parent = Box })
    local Header = Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 22), Position = UDim2.new(0, 12, 0, 6), BackgroundTransparency = 1,
        Text = "root@" .. string.lower(tostring(name or "ui")) .. ":~#", TextColor3 = CurrentTheme.SubText,
        TextSize = 12, Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 101, Parent = Box
    })
    local Body = Create("TextLabel", {
        Size = UDim2.new(1, -24, 1, -34), Position = UDim2.new(0, 12, 0, 28), BackgroundTransparency = 1,
        Text = "", TextColor3 = CurrentTheme.Accent, TextSize = 13, Font = Enum.Font.Code,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 101, Parent = Box
    })
    task.spawn(function()
        local shown = {}
        for _, line in ipairs(BOOT_LINES) do
            local prefix = table.concat(shown, "\n") .. (#shown > 0 and "\n" or "")
            for i = 1, #line, 2 do
                Body.Text = prefix .. string.sub(line, 1, i) .. "_"
                task.wait(0.014)
            end
            table.insert(shown, line)
            Body.Text = table.concat(shown, "\n")
            task.wait(0.07)
        end
        task.wait(0.25)
        Tween(Box, { BackgroundTransparency = 1 }, 0.3)
        Tween(BoxStroke, { Transparency = 1 }, 0.3)
        Tween(Header, { TextTransparency = 1 }, 0.3)
        Tween(Body, { TextTransparency = 1 }, 0.3)
        task.wait(0.35)
        Box:Destroy()
        if onDone then onDone() end
    end)
end

-- // Notifications
local ActiveNotifs = {}
local NOTIF_STEP = 74

local function UpdateNotifPositions()
    local count = 0
    for i = #ActiveNotifs, 1, -1 do
        if not ActiveNotifs[i].Parent then table.remove(ActiveNotifs, i) end
    end
    for _, notif in ipairs(ActiveNotifs) do
        Tween(notif, { Position = UDim2.new(1, -20, 1, -20 - (count * NOTIF_STEP)) }, 0.35, Enum.EasingStyle.Quart)
        count = count + 1
    end
end

-- kind: "success" | "warning" | "error" | nil (uses accent color)
function Library:Notify(title, content, duration, kind)
    if not Library.NotificationsEnabled then return end
    duration = duration or 3
    if Library._IslandNotify and Library._IslandNotify(title, content, duration, kind) then return end
    local NotifColors = {
        success = Color3.fromRGB(90, 220, 130),
        warning = Color3.fromRGB(255, 190, 80),
        error = Color3.fromRGB(255, 90, 90)
    }
    local kindColor = NotifColors[string.lower(tostring(kind or ""))]
    local index = #ActiveNotifs
    local Notif = Create("Frame", {
        Size = UDim2.new(0, 260, 0, 66), AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, 300, 1, -20 - (index * NOTIF_STEP)),
        BackgroundColor3 = CurrentTheme.Main, BackgroundTransparency = 0.08, BorderSizePixel = 0,
        ClipsDescendants = true, Parent = ScreenGui
    })
    Theme(Notif, "BackgroundColor3", "Main")
    Corner(Notif, 10)
    Stroke(Notif)

    -- rounded, inset accent bar (never pokes out of the rounded corners)
    local Bar = Create("Frame", {
        Size = UDim2.new(0, 3, 1, -20), Position = UDim2.new(0, 6, 0, 10), BorderSizePixel = 0, Parent = Notif
    })
    Corner(Bar, 2)
    if kindColor then Bar.BackgroundColor3 = kindColor else Theme(Bar, "BackgroundColor3", "Accent") end

    MakeLabel(Notif, title, 15, Enum.Font.Code, "Text", {
        Size = UDim2.new(1, -30, 0, 20), Position = UDim2.new(0, 18, 0, 8)
    })
    MakeLabel(Notif, content, 13, Enum.Font.Code, "SubText", {
        Size = UDim2.new(1, -30, 0, 28), Position = UDim2.new(0, 18, 0, 28),
        TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top
    })

    -- rounded, inset timer bar
    local Timer = Create("Frame", {
        Size = UDim2.new(1, -24, 0, 2), Position = UDim2.new(0, 12, 1, -6), BorderSizePixel = 0, Parent = Notif
    })
    Corner(Timer, 1)
    if kindColor then Timer.BackgroundColor3 = kindColor else Theme(Timer, "BackgroundColor3", "Accent") end
    Tween(Timer, { Size = UDim2.new(0, 0, 0, 2) }, duration, Enum.EasingStyle.Linear)

    table.insert(ActiveNotifs, Notif)
    UpdateNotifPositions()

    task.delay(duration, function()
        for i, n in ipairs(ActiveNotifs) do
            if n == Notif then table.remove(ActiveNotifs, i) break end
        end
        UpdateNotifPositions()
        local out = Tween(Notif, { Position = UDim2.new(1, 300, 1, Notif.Position.Y.Offset) }, 0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        out.Completed:Connect(function() Notif:Destroy() end)
    end)
end

-- // Window
-- config = { Version = "1.0.0", Game = "Fish for a Fish", Blur = true, BlurSize = 14 }
function Library:CreateWindow(titleText, toggleKey, config)
    config = config or {}
    local Window = {}
    local Connections = {}
    local Destroyed, IsOpen, Ready = false, false, false
    local function Track(c) table.insert(Connections, c) return c end

    local BlurSize = config.BlurSize or 14
    local UserScale = 1
    local CurrentThemeName = "Matrix"
    local Blur
    if config.Blur ~= false then
        Blur = Create("BlurEffect", { Name = "ModernUIBlur", Size = 0, Parent = Lighting })
    end

    -- Holder (centered, scalable, shadow lives outside the clipped frame)
    local Holder = Create("Frame", {
        Name = "Window", Size = UDim2.fromOffset(680, 470), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, Parent = ScreenGui
    })
    local HolderScale = Create("UIScale", { Scale = 0.9, Parent = Holder })
    Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 60, 1, 60),
        BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.45, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), Parent = Holder
    })

    local MainFrame = Create("Frame", {
        Name = "MainFrame", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.08,
        BorderSizePixel = 0, ClipsDescendants = true, Parent = Holder
    })
    Theme(MainFrame, "BackgroundColor3", "Main")
    Corner(MainFrame, 16)
    local MainStroke = Create("UIStroke", {
        Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = MainFrame
    })
    Theme(MainStroke, "Color", "Accent")
    Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 0.45)
        }),
        Rotation = 45, Parent = MainStroke
    })
    Create("UIGradient", {
        Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(190, 190, 200)),
        Rotation = 125, Parent = MainFrame
    })

    -- Animated accent glow bar along the top edge (inset + rounded, so it never touches the corners)
    local Glow = Create("Frame", {
        Size = UDim2.new(1, -40, 0, 2), Position = UDim2.new(0, 20, 0, 0), BorderSizePixel = 0, ZIndex = 5, Parent = MainFrame
    })
    Corner(Glow, 1)
    Theme(Glow, "BackgroundColor3", "Accent")
    local GlowGradient = Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)
        }),
        Parent = Glow
    })
    Track(RunService.RenderStepped:Connect(function()
        GlowGradient.Offset = Vector2.new(((os.clock() * 0.45) % 2) - 1, 0)
    end))

    -- Sidebar (floating glass panel)
    local Sidebar = Create("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, 150, 1, -16), Position = UDim2.new(0, 8, 0, 8),
        BackgroundTransparency = 0.2, BorderSizePixel = 0, ClipsDescendants = true, Parent = MainFrame
    })
    Theme(Sidebar, "BackgroundColor3", "Sidebar")
    Corner(Sidebar, 10)
    local SidebarStroke = Stroke(Sidebar)
    SidebarStroke.Transparency = 0.5

    -- Brand block: version + game name
    local VersionLabel = MakeLabel(Sidebar, FormatVersion(config.Version or Library.Version), 14, Enum.Font.Code, "Accent", {
        Size = UDim2.new(1, -24, 0, 16), Position = UDim2.new(0, 14, 0, 12)
    })
    local GameLabel = MakeLabel(Sidebar, config.Game or GetGameName(), 11, Enum.Font.Code, "SubText", {
        Size = UDim2.new(1, -24, 0, 14), Position = UDim2.new(0, 14, 0, 29), TextTruncate = Enum.TextTruncate.AtEnd
    })
    local BrandDivider = Create("Frame", {
        Size = UDim2.new(1, -24, 0, 1), Position = UDim2.new(0, 12, 0, 52), BorderSizePixel = 0, BackgroundTransparency = 0.4, Parent = Sidebar
    })
    Corner(BrandDivider, 1)
    Theme(BrandDivider, "BackgroundColor3", "Stroke")

    -- Profile
    local Profile = Create("Frame", {
        Size = UDim2.new(1, -16, 0, 46), Position = UDim2.new(0, 8, 1, -54), BackgroundTransparency = 1, Parent = Sidebar
    })
    local Avatar = Create("ImageLabel", {
        Size = UDim2.fromOffset(36, 36), Position = UDim2.new(0, 0, 0.5, -18),
        Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=48&h=48", Parent = Profile
    })
    Theme(Avatar, "BackgroundColor3", "Element")
    Corner(Avatar, 18)
    local AvatarStroke = Create("UIStroke", { Thickness = 1.5, Parent = Avatar })
    Theme(AvatarStroke, "Color", "Accent")
    MakeLabel(Profile, LocalPlayer.DisplayName, 13, Enum.Font.Code, "Text", {
        Size = UDim2.new(1, -44, 0, 16), Position = UDim2.new(0, 44, 0, 6), TextTruncate = Enum.TextTruncate.AtEnd
    })
    MakeLabel(Profile, "@" .. LocalPlayer.Name, 11, Enum.Font.Code, "SubText", {
        Size = UDim2.new(1, -44, 0, 14), Position = UDim2.new(0, 44, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd
    })

    local SearchBox = Create("TextBox", {
        Name = "Search", Size = UDim2.new(1, -24, 0, 26), Position = UDim2.new(0, 12, 0, 60),
        BackgroundTransparency = 0.3, Text = "", PlaceholderText = "Search...", TextSize = 12,
        Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = Sidebar
    })
    Theme(SearchBox, "BackgroundColor3", "Element")
    Theme(SearchBox, "TextColor3", "Text")
    Theme(SearchBox, "PlaceholderColor3", "SubText")
    Corner(SearchBox, 6)
    Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = SearchBox })
    local SearchStroke = Stroke(SearchBox)
    SearchStroke.Transparency = 0.4

    local TabList = Create("ScrollingFrame", {
        Name = "TabList", Size = UDim2.new(1, 0, 1, -156), Position = UDim2.new(0, 0, 0, 92),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), Parent = Sidebar
    })
    Theme(TabList, "ScrollBarImageColor3", "Accent")
    Create("UIListLayout", { Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabList })
    Create("UIPadding", {
        PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = TabList
    })

    -- Title bar (drag handle)
    local TitleBar = Create("Frame", {
        Size = UDim2.new(1, -170, 0, 64), Position = UDim2.new(0, 166, 0, 0), BackgroundTransparency = 1, Parent = MainFrame
    })
    local baseTitle = "> " .. tostring(titleText or "UI NAME")
    local TitleLabel = MakeLabel(TitleBar, baseTitle, 26, Enum.Font.Code, "Text", {
        Size = UDim2.new(1, -50, 1, 0), Position = UDim2.new(0, 8, 0, 0)
    })
    task.spawn(function()
        local glyphs = "01#$%&@!?<>/|"
        local cursor = false
        while not Destroyed do
            cursor = not cursor
            local txt = baseTitle
            local glitched = false
            if math.random() < 0.14 and #txt > 3 then
                local i = math.random(3, #txt)
                local g = math.random(1, #glyphs)
                txt = string.sub(txt, 1, i - 1) .. string.sub(glyphs, g, g) .. string.sub(txt, i + 1)
                glitched = true
            end
            TitleLabel.Text = txt .. (cursor and "_" or " ")
            if glitched then
                task.wait(0.09)
                TitleLabel.Text = baseTitle .. (cursor and "_" or " ")
                task.wait(0.41)
            else
                task.wait(0.5)
            end
        end
    end)

    local CloseBtn = Create("TextButton", {
        Size = UDim2.fromOffset(30, 30), Position = UDim2.new(1, -42, 0, 17), BackgroundTransparency = 0.3,
        Text = "X", TextColor3 = Color3.fromRGB(255, 100, 100), TextSize = 15, Font = Enum.Font.Code,
        AutoButtonColor = false, Parent = MainFrame
    })
    Theme(CloseBtn, "BackgroundColor3", "Element")
    Corner(CloseBtn, 8)
    CloseBtn.MouseEnter:Connect(function()
        Tween(CloseBtn, { BackgroundColor3 = Color3.fromRGB(255, 90, 90), TextColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0 }, 0.15)
    end)
    CloseBtn.MouseLeave:Connect(function()
        Tween(CloseBtn, { BackgroundColor3 = CurrentTheme.Element, TextColor3 = Color3.fromRGB(255, 100, 100), BackgroundTransparency = 0.3 }, 0.15)
    end)

    local ContentContainer = Create("Frame", {
        Name = "ContentContainer", Size = UDim2.new(1, -176, 1, -72), Position = UDim2.new(0, 166, 0, 64),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = MainFrame
    })
    Corner(ContentContainer, 8)

    -- Drag
    local dragging, dragStart, startPos = false, nil, nil
    TitleBar.InputBegan:Connect(function(input)
        if IsPointer(input) then
            dragging = true; dragStart = input.Position; startPos = Holder.Position
        end
    end)
    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and IsMove(input) then
            local d = input.Position - dragStart
            Holder.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end))
    Track(UserInputService.InputEnded:Connect(function(input)
        if IsPointer(input) then dragging = false end
    end))

    -- Shared drag helper for slider-like controls
    local function MakeDraggable(area, track, onChange)
        local active = false
        local function update(input)
            local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            onChange(rel)
        end
        area.InputBegan:Connect(function(input)
            if IsPointer(input) then active = true; update(input) end
        end)
        Track(UserInputService.InputEnded:Connect(function(input)
            if IsPointer(input) then active = false end
        end))
        Track(UserInputService.InputChanged:Connect(function(input)
            if active and IsMove(input) then update(input) end
        end))
    end

    -- // Matrix rain (behind everything, only animates while the window is open)
    local RainEnabled = config.Rain ~= false
    local Rain = Create("Frame", {
        Name = "MatrixRain", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true,
        ZIndex = 0, Visible = RainEnabled, Parent = MainFrame
    })
    local RAIN_CHARS = "01ABCDEF23456789$#@%&*+=<>/"
    local RAIN_COLS, RAIN_LEN, RAIN_SIZE, RAIN_H = 30, 14, 13, 470
    local function RainText()
        local t = table.create(RAIN_LEN)
        for i = 1, RAIN_LEN do
            local c = math.random(1, #RAIN_CHARS)
            t[i] = string.sub(RAIN_CHARS, c, c)
        end
        return table.concat(t, "\n")
    end
    local RainColumns = {}
    for i = 1, RAIN_COLS do
        local x = (i - 1) / RAIN_COLS
        local y = -math.random(0, RAIN_H)
        local Col = Create("TextLabel", {
            Size = UDim2.fromOffset(RAIN_SIZE, RAIN_SIZE * RAIN_LEN), Position = UDim2.new(x, 0, 0, y),
            BackgroundTransparency = 1, Text = RainText(), TextSize = RAIN_SIZE, Font = Enum.Font.Code,
            TextYAlignment = Enum.TextYAlignment.Top, TextTransparency = 0.55, ZIndex = 0, Parent = Rain
        })
        Theme(Col, "TextColor3", "Accent")
        Create("UIGradient", {
            Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }),
            Rotation = 90, Parent = Col
        })
        table.insert(RainColumns, { Label = Col, X = x, Y = y, Speed = math.random(35, 95) })
    end
    local Scan = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 60), Position = UDim2.new(0, 0, 0, -60), BorderSizePixel = 0, ZIndex = 0, Parent = Rain
    })
    Theme(Scan, "BackgroundColor3", "Accent")
    Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.9), NumberSequenceKeypoint.new(1, 1)
        }),
        Rotation = 90, Parent = Scan
    })
    local rainTick = 0
    Track(RunService.RenderStepped:Connect(function(dt)
        if not (IsOpen and RainEnabled) then return end
        rainTick = rainTick + dt
        local mutate = rainTick > 0.12
        if mutate then rainTick = 0 end
        for _, c in ipairs(RainColumns) do
            c.Y = c.Y + c.Speed * dt
            if c.Y > RAIN_H then
                c.Y = -(RAIN_SIZE * RAIN_LEN) - math.random(0, 200)
                c.Speed = math.random(35, 95)
            end
            c.Label.Position = UDim2.new(c.X, 0, 0, c.Y)
            if mutate and math.random() < 0.4 then c.Label.Text = RainText() end
        end
        Scan.Position = UDim2.new(0, 0, 0, ((os.clock() * 110) % (RAIN_H + 120)) - 60)
    end))

    function Window:SetRain(on)
        RainEnabled = on == true
        Rain.Visible = RainEnabled
    end

    -- Open / close (token makes rapid toggling safe)
    local openToken = 0
    local function SetOpen(open)
        if Destroyed then return end
        IsOpen = open
        openToken = openToken + 1
        local token = openToken
        if open then
            Holder.Visible = true
            HolderScale.Scale = UserScale * 0.9
            Tween(HolderScale, { Scale = UserScale }, 0.35, Enum.EasingStyle.Back)
            if Blur then Tween(Blur, { Size = BlurSize }, 0.35) end
        else
            Tween(HolderScale, { Scale = UserScale * 0.92 }, 0.2)
            if Blur then Tween(Blur, { Size = 0 }, 0.2) end
            task.delay(0.2, function()
                if token == openToken and not IsOpen and not Destroyed then Holder.Visible = false end
            end)
        end
    end

    PlayLoadingAnimation(function()
        if Destroyed then return end
        Ready = true
        SetOpen(true)
    end, titleText)

    -- // Window API
    local function ApplyTheme(instant)
        for _, obj in ipairs(Themed) do
            if obj.Inst and obj.Inst.Parent then
                if instant then
                    obj.Inst[obj.Prop] = CurrentTheme[obj.Key]
                else
                    Tween(obj.Inst, { [obj.Prop] = CurrentTheme[obj.Key] }, 0.3)
                end
            end
        end
        for _, fn in ipairs(ThemeCallbacks) do task.spawn(fn) end
    end

    function Window:SetTheme(themeName)
        if not Themes[themeName] then return end
        local copy = {}
        for k, v in pairs(Themes[themeName]) do copy[k] = v end
        CurrentTheme = copy
        CurrentThemeName = themeName
        ApplyTheme(false)
    end

    function Window:GetTheme()
        return CurrentThemeName
    end

    function Window:SetAccent(color)
        local copy = {}
        for k, v in pairs(CurrentTheme) do copy[k] = v end
        copy.Accent = color
        CurrentTheme = copy
        ApplyTheme(true)
    end

    function Window:SetScale(scale)
        UserScale = math.clamp(tonumber(scale) or 1, 0.5, 1.5)
        if IsOpen then Tween(HolderScale, { Scale = UserScale }, 0.2) end
    end

    function Window:SetToggleKey(key)
        if key then toggleKey = key end
    end

    -- // HUD island (the only watermark / HUD): stats pill, hover panel with FPS graph, terminal notifications
    local ISLAND_BG = Color3.fromRGB(2, 7, 3)
    local TXT_MAIN = Color3.fromRGB(215, 255, 225)
    local TXT_SUB = Color3.fromRGB(95, 170, 115)
    local ISLAND_Y = 10
    local startTime = os.clock()
    local wmTitle = string.upper((tostring(titleText or "UI"):gsub("[<>&]", "")))

    local function Measure(str, size, font)
        local ok, s = pcall(function() return TextService:GetTextSize(str, size, font, Vector2.new(1000, 100)) end)
        return ok and s.X or (#str * size * 0.6)
    end

    local idleW = math.max(Measure("[" .. wmTitle .. "]  000 FPS  000 ms  UP 00:00:00", 13, Enum.Font.Code) + 56, 240)
    local hoverW = math.max(idleW + 30, 350)

    local Island = Create("Frame", {
        Name = "DynamicIsland", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, -90),
        Size = UDim2.fromOffset(idleW, 32), BackgroundColor3 = ISLAND_BG, BackgroundTransparency = 0.03,
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 10, Visible = config.Watermark ~= false, Parent = ScreenGui
    })
    Corner(Island, 22)
    local IslandStroke = Create("UIStroke", {
        Thickness = 1.2, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Island
    })
    Theme(IslandStroke, "Color", "Accent")
    local IslandDot = Create("Frame", {
        Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0, 16),
        BackgroundColor3 = CurrentTheme.Accent, BorderSizePixel = 0, ZIndex = 11, Parent = Island
    })
    Corner(IslandDot, 4)
    local Line1 = Create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 30, 0, 0), Size = UDim2.new(1, -44, 0, 32),
        RichText = true, Text = "", TextSize = 13, Font = Enum.Font.Code, TextColor3 = TXT_MAIN,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 11, Parent = Island
    })
    local Line2 = Create("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 30, 0, 28), Size = UDim2.new(1, -44, 0, 16),
        Text = "", TextSize = 11, Font = Enum.Font.Code, TextColor3 = TXT_SUB, TextTransparency = 1,
        TextTruncate = Enum.TextTruncate.AtEnd, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 11, Parent = Island
    })
    local IslandHit = Create("TextButton", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 12, Parent = Island
    })

    -- FPS graph (only visible while hovering)
    local GRAPH_BARS = 36
    local fpsHistory, Bars = {}, {}
    local Graph = Create("Frame", {
        Position = UDim2.new(0, 16, 0, 50), Size = UDim2.new(1, -32, 0, 26), BackgroundTransparency = 1,
        Visible = false, ZIndex = 11, Parent = Island
    })
    Create("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 2),
        HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Bottom,
        SortOrder = Enum.SortOrder.LayoutOrder, Parent = Graph
    })
    for i = 1, GRAPH_BARS do
        fpsHistory[i] = 0
        local bar = Create("Frame", {
            Size = UDim2.fromOffset(6, 2), BackgroundColor3 = CurrentTheme.Accent, BorderSizePixel = 0,
            LayoutOrder = i, ZIndex = 11, Parent = Graph
        })
        Corner(bar, 2)
        Bars[i] = bar
    end
    local function UpdateGraph()
        for i = 1, GRAPH_BARS do
            Bars[i].Size = UDim2.fromOffset(6, math.clamp(math.floor((fpsHistory[i] or 0) / 120 * 26), 2, 26))
            Bars[i].BackgroundColor3 = CurrentTheme.Accent
        end
    end

    local hovered, notifActive, typedFor, typeToken = false, nil, nil, 0
    local lastFps, lastPing, lastMem = 0, 0, 0

    local function Uptime()
        local t = math.floor(os.clock() - startTime)
        return string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60)
    end

    local function StatsText()
        local c = CurrentTheme.Accent
        return string.format(
            '<font color="rgb(%d,%d,%d)">[%s]</font>  %d FPS  %d ms  UP %s',
            math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5),
            wmTitle, lastFps, lastPing, Uptime()
        )
    end

    local function InfoText()
        return LocalPlayer.Name .. "@" .. GameLabel.Text .. "  |  " .. VersionLabel.Text .. "  |  MEM " .. lastMem .. "MB"
    end

    local function TypeOut(label, text, token)
        task.spawn(function()
            for i = 1, #text, 2 do
                if typeToken ~= token or Destroyed then return end
                label.Text = string.sub(text, 1, i) .. "_"
                task.wait(0.015)
            end
            if typeToken == token and not Destroyed then label.Text = text end
        end)
    end

    local function ApplyIsland()
        if Destroyed then return end
        local w, h, y1, h1 = idleW, 32, 0, 32
        local showGraph = false
        IslandDot.BackgroundColor3 = CurrentTheme.Accent
        if notifActive then
            local n = notifActive
            w = math.clamp(math.max(Measure("> " .. n.title, 13, Enum.Font.Code), Measure(n.content, 11, Enum.Font.Code)) + 60, 240, 460)
            h, y1, h1 = 56, 8, 18
            Line1.RichText = false
            Line1.Text = "> " .. n.title
            Line1.TextColor3 = n.color or TXT_MAIN
            if n.color then IslandDot.BackgroundColor3 = n.color end
            Tween(Line2, { TextTransparency = 0 }, 0.3)
            if typedFor ~= n then
                typedFor = n
                typeToken = typeToken + 1
                Line2.Text = ""
                TypeOut(Line2, n.content, typeToken)
            end
        else
            typedFor = nil
            Line1.RichText = true
            Line1.TextColor3 = TXT_MAIN
            Line1.Text = StatsText()
            if hovered then
                w, h, y1, h1 = hoverW, 84, 7, 18
                showGraph = true
                Line2.Text = InfoText()
                Tween(Line2, { TextTransparency = 0 }, 0.3)
            else
                Tween(Line2, { TextTransparency = 1 }, 0.15)
            end
        end
        Graph.Visible = showGraph
        if showGraph then UpdateGraph() end
        Tween(Island, { Size = UDim2.fromOffset(w, h) }, 0.45, Enum.EasingStyle.Back)
        Tween(Line1, { Position = UDim2.new(0, 30, 0, y1), Size = UDim2.new(1, -44, 0, h1) }, 0.35)
    end
    OnTheme(ApplyIsland)
    ApplyIsland()
    Tween(Island, { Position = UDim2.new(0.5, 0, 0, ISLAND_Y) }, 0.6, Enum.EasingStyle.Back)

    IslandHit.MouseEnter:Connect(function() hovered = true; ApplyIsland() end)
    IslandHit.MouseLeave:Connect(function() hovered = false; ApplyIsland() end)
    IslandHit.MouseButton1Click:Connect(function()
        if Ready then SetOpen(not IsOpen) end
    end)

    -- notifications play inside the island one after another (toasts are only the fallback if the island is hidden)
    local islandQueue, islandBusy = {}, false
    local KindColors = {
        success = Color3.fromRGB(90, 220, 130), warning = Color3.fromRGB(255, 190, 80), error = Color3.fromRGB(255, 90, 90)
    }
    local function ShowNextIsland()
        if islandBusy or Destroyed then return end
        local n = table.remove(islandQueue, 1)
        if not n then return end
        islandBusy = true
        notifActive = n
        ApplyIsland()
        task.delay(n.duration, function()
            if Destroyed then return end
            notifActive = nil
            ApplyIsland()
            task.delay(0.5, function()
                islandBusy = false
                ShowNextIsland()
            end)
        end)
    end
    Library._IslandNotify = function(title, content, duration, kind)
        if Destroyed or not Island.Visible then return false end
        if #islandQueue >= 8 then table.remove(islandQueue, 1) end
        table.insert(islandQueue, {
            title = tostring(title), content = tostring(content), duration = duration or 3,
            color = KindColors[string.lower(tostring(kind or ""))]
        })
        ShowNextIsland()
        return true
    end

    local wmFrames, wmTime = 0, 0
    Track(RunService.RenderStepped:Connect(function(dt)
        wmFrames = wmFrames + 1
        wmTime = wmTime + dt
        IslandDot.BackgroundTransparency = 0.35 * (0.5 + 0.5 * math.sin(os.clock() * 3))
        if wmTime >= 0.5 then
            lastFps = math.floor(wmFrames / wmTime + 0.5)
            pcall(function()
                lastPing = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
            end)
            pcall(function() lastMem = math.floor(Stats:GetTotalMemoryUsageMb() + 0.5) end)
            table.remove(fpsHistory, 1)
            table.insert(fpsHistory, lastFps)
            if not notifActive then
                Line1.Text = StatsText()
                if hovered then
                    Line2.Text = InfoText()
                    UpdateGraph()
                end
            end
            wmFrames, wmTime = 0, 0
        end
    end))

    function Window:SetWatermark(visible)
        Island.Visible = visible == true
    end

    function Window:SetTransparency(amount)
        local trans = math.clamp(tonumber(amount) or 0, 0, 100) / 100
        Tween(MainFrame, { BackgroundTransparency = trans }, 0.2)
        Tween(Sidebar, { BackgroundTransparency = math.clamp(trans + 0.12, 0, 1) }, 0.2)
    end

    function Window:SetBlur(size)
        BlurSize = math.clamp(tonumber(size) or 0, 0, 56)
        if not Blur then
            Blur = Create("BlurEffect", { Name = "ModernUIBlur", Size = 0, Parent = Lighting })
        end
        if IsOpen then Tween(Blur, { Size = BlurSize }, 0.25) end
    end

    function Window:SetVersion(version, gameName)
        if version then VersionLabel.Text = FormatVersion(version) end
        if gameName then GameLabel.Text = gameName end
    end

    function Window:SetVisible(visible)
        if Ready then SetOpen(visible == true) end
    end

    function Window:Destroy()
        if Destroyed then return end
        Destroyed = true
        Library._IslandNotify = nil
        for _, c in ipairs(Connections) do
            if c and c.Connected then c:Disconnect() end
        end
        table.clear(Connections)
        if Blur then Blur:Destroy() end
        if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    end

    -- // Tabs
    local Tabs = {}
    local ActiveTab = nil

    local function RowText(child)
        local lbl = child:FindFirstChildWhichIsA("TextLabel")
        if lbl then return lbl.Text end
        local box = child:FindFirstChildWhichIsA("TextBox")
        if box then return box.PlaceholderText end
        return nil
    end

    local function ApplySearch()
        local q = string.lower(SearchBox.Text)
        for _, t in ipairs(Tabs) do
            for _, child in ipairs(t.Page:GetChildren()) do
                if child:IsA("GuiObject") then
                    if q == "" then
                        child.Visible = true
                    else
                        local s = RowText(child)
                        child.Visible = s ~= nil and string.find(string.lower(s), q, 1, true) ~= nil
                    end
                end
            end
        end
    end
    SearchBox:GetPropertyChangedSignal("Text"):Connect(ApplySearch)

    local function RefreshTabs()
        for _, t in ipairs(Tabs) do
            local active = (t == ActiveTab)
            t.Button.Text = (active and "> " or "") .. t.Name
            Tween(t.Button, {
                TextColor3 = active and CurrentTheme.Accent or CurrentTheme.SubText,
                BackgroundTransparency = active and 0.85 or 1
            }, 0.2)
            Tween(t.Indicator, { Transparency = active and 0.6 or 1 }, 0.2)
        end
    end
    OnTheme(RefreshTabs)

    local function SelectTab(tab)
        if ActiveTab == tab then return end
        ActiveTab = tab
        for _, t in ipairs(Tabs) do t.Page.Visible = false end
        tab.Page.Visible = true
        tab.Page.Position = UDim2.new(0, 0, 0, 14)
        Tween(tab.Page, { Position = UDim2.new(0, 0, 0, 0) }, 0.25)
        RefreshTabs()
    end

    function Window:CreateTab(name)
        local Tab = {}

        local Button = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, Text = name,
            TextColor3 = CurrentTheme.SubText, TextSize = 14, Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, Parent = TabList
        })
        Theme(Button, "BackgroundColor3", "Accent")
        Corner(Button, 10)
        Create("UIPadding", { PaddingLeft = UDim.new(0, 14), Parent = Button })
        local Indicator = Create("UIStroke", {
            Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Button
        })
        Theme(Indicator, "Color", "Accent")

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
            ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0), Parent = ContentContainer
        })
        Theme(Page, "ScrollBarImageColor3", "Accent")
        Create("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Page })
        Create("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), Parent = Page })

        local TabObj = { Button = Button, Page = Page, Indicator = Indicator, Name = name }
        table.insert(Tabs, TabObj)

        Button.MouseEnter:Connect(function()
            if ActiveTab ~= TabObj then Tween(Button, { BackgroundTransparency = 0.93 }, 0.15) end
        end)
        Button.MouseLeave:Connect(function()
            if ActiveTab ~= TabObj then Tween(Button, { BackgroundTransparency = 1 }, 0.15) end
        end)
        Button.MouseButton1Click:Connect(function() SelectTab(TabObj) end)

        if not ActiveTab then
            ActiveTab = TabObj
            Page.Visible = true
            RefreshTabs()
        end

        -- Section header
        function Tab:AddSection(text)
            MakeLabel(Page, string.upper(tostring(text)), 11, Enum.Font.Code, "Accent", {
                Size = UDim2.new(1, 0, 0, 26), TextYAlignment = Enum.TextYAlignment.Bottom
            })
        end

        function Tab:AddDivider()
            local Div = Create("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, BackgroundTransparency = 0.3, Parent = Page })
            Corner(Div, 1)
            Theme(Div, "BackgroundColor3", "Stroke")
        end

        function Tab:AddLabel(text)
            local Row = MakeRow(Page, 32)
            local Lbl = MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 12, 0, 0)
            })
            return { Set = function(newText) Lbl.Text = tostring(newText) end }
        end

        function Tab:AddButton(text, callback)
            local Row, RowStroke = MakeRow(Page, 36)
            local Hit = MakeHit(Row)
            MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, 0, 1, 0), TextXAlignment = Enum.TextXAlignment.Center, Active = false
            })
            AddHover(Hit, RowStroke)
            AddClickScale(Hit, Row)
            Hit.MouseButton1Click:Connect(function()
                Row.BackgroundColor3 = CurrentTheme.Accent
                Row.BackgroundTransparency = 0.5
                Tween(Row, { BackgroundColor3 = CurrentTheme.Element, BackgroundTransparency = 0.3 }, 0.3)
                if callback then callback() end
            end)
        end

        function Tab:AddToggle(text, default, callback, flag)
            local Row, RowStroke = MakeRow(Page, 38)
            local Hit = MakeHit(Row)
            MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, -70, 1, 0), Position = UDim2.new(0, 12, 0, 0)
            })
            AddHover(Hit, RowStroke)
            AddClickScale(Hit, Row)

            local Switch = Create("Frame", {
                Size = UDim2.fromOffset(38, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Parent = Row
            })
            Corner(Switch, 10)
            local Knob = Create("Frame", {
                Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = Color3.new(1, 1, 1), Parent = Switch
            })
            Corner(Knob, 8)

            local isOn = default == true
            local function Render(animate)
                local t = animate and 0.2 or 0
                Tween(Switch, { BackgroundColor3 = isOn and CurrentTheme.Accent or CurrentTheme.Sidebar }, t)
                Tween(Knob, { Position = isOn and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0) }, t, Enum.EasingStyle.Quart)
            end
            Render(false)
            OnTheme(function() Render(true) end)

            Hit.MouseButton1Click:Connect(function()
                isOn = not isOn
                Render(true)
                if callback then callback(isOn) end
            end)

            local Control = {
                Set = function(value, fire)
                    isOn = value == true
                    Render(true)
                    if fire and callback then callback(isOn) end
                end,
                Get = function() return isOn end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        -- Readable slider: label + value on top, track below
        function Tab:AddSlider(text, min, max, default, callback, flag)
            min = min or 0; max = max or 100; default = default or min
            if max < min then min, max = max, min end
            if max == min then max = min + 1 end
            default = math.clamp(default, min, max)

            local Row, RowStroke = MakeRow(Page, 50)
            MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, -90, 0, 18), Position = UDim2.new(0, 12, 0, 7)
            })
            local ValueLabel = MakeLabel(Row, tostring(default), 14, Enum.Font.Code, "Accent", {
                Size = UDim2.new(0, 70, 0, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 7),
                TextXAlignment = Enum.TextXAlignment.Right
            })

            local Track = Create("Frame", {
                Size = UDim2.new(1, -24, 0, 8), Position = UDim2.new(0, 12, 0, 32), BorderSizePixel = 0, Parent = Row
            })
            Theme(Track, "BackgroundColor3", "Sidebar")
            Corner(Track, 4)

            local Fill = Create("Frame", {
                Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BorderSizePixel = 0, Parent = Track
            })
            Theme(Fill, "BackgroundColor3", "Accent")
            Corner(Fill, 4)
            Create("UIGradient", {
                Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(205, 205, 215)), Parent = Fill
            })

            local Knob = Create("Frame", {
                Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0),
                BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 2, Parent = Track
            })
            Corner(Knob, 7)
            local KnobStroke = Create("UIStroke", { Thickness = 2, Parent = Knob })
            Theme(KnobStroke, "Color", "Accent")

            local current = default
            local function SetRel(rel, fire)
                local value = math.floor(min + ((max - min) * rel) + 0.5)
                local snapped = (value - min) / (max - min)
                Tween(Fill, { Size = UDim2.new(snapped, 0, 1, 0) }, 0.06)
                Tween(Knob, { Position = UDim2.new(snapped, 0, 0.5, 0) }, 0.06)
                ValueLabel.Text = tostring(value)
                if value ~= current then
                    current = value
                    if fire and callback then callback(value) end
                end
            end
            MakeDraggable(Row, Track, function(rel) SetRel(rel, true) end)

            local Control = {
                Set = function(value, fire)
                    value = math.clamp(tonumber(value) or min, min, max)
                    current = value
                    local rel = (value - min) / (max - min)
                    Fill.Size = UDim2.new(rel, 0, 1, 0)
                    Knob.Position = UDim2.new(rel, 0, 0.5, 0)
                    ValueLabel.Text = tostring(value)
                    if fire and callback then callback(value) end
                end,
                Get = function() return current end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        -- Info card with a title and auto-sizing wrapped text (changelogs, notes, warnings)
        function Tab:AddParagraph(title, content)
            local Row = MakeRow(Page, 0)
            Row.Size = UDim2.new(1, 0, 0, 0)
            Row.AutomaticSize = Enum.AutomaticSize.Y
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = Row
            })
            Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Row })
            MakeLabel(Row, title, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1
            })
            local Body = MakeLabel(Row, content, 13, Enum.Font.Code, "SubText", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2
            })
            return { Set = function(newContent) Body.Text = tostring(newContent) end }
        end

        function Tab:AddTextBox(text, default, callback, flag)
            local Row, RowStroke = MakeRow(Page, 36)
            local Box = Create("TextBox", {
                Size = UDim2.new(1, -24, 1, 0), Position = UDim2.new(0, 12, 0, 0), BackgroundTransparency = 1,
                Text = default or "", PlaceholderText = text, TextSize = 14, Font = Enum.Font.Code,
                TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = Row
            })
            Theme(Box, "TextColor3", "Text")
            Theme(Box, "PlaceholderColor3", "SubText")
            Box.Focused:Connect(function()
                Tween(RowStroke, { Color = CurrentTheme.Accent, Thickness = 2, Transparency = 0 }, 0.2)
            end)
            Box.FocusLost:Connect(function()
                Tween(RowStroke, { Color = CurrentTheme.Stroke, Thickness = 1, Transparency = 0.2 }, 0.2)
                if callback then callback(Box.Text) end
            end)

            local Control = {
                Get = function() return Box.Text end,
                Set = function(value, fire)
                    Box.Text = tostring(value)
                    if fire and callback then callback(Box.Text) end
                end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        function Tab:AddConsole(maxEntries)
            maxEntries = math.clamp(tonumber(maxEntries) or 50, 1, 200)

            local Frame = Create("Frame", {
                Name = "ConsoleFrame", Size = UDim2.new(1, 0, 0, 250), BackgroundTransparency = 0.3, BorderSizePixel = 0,
                ClipsDescendants = true, Parent = Page
            })
            Theme(Frame, "BackgroundColor3", "Element")
            Corner(Frame, 8)
            local FrameStroke = Stroke(Frame)
            FrameStroke.Transparency = 0.2

            MakeLabel(Frame, "LIVE CONSOLE", 13, Enum.Font.Code, "Accent", {
                Size = UDim2.new(1, -24, 0, 28), Position = UDim2.new(0, 12, 0, 0)
            })

            local LogList = Create("ScrollingFrame", {
                Size = UDim2.new(1, -16, 1, -38), Position = UDim2.new(0, 8, 0, 30), BackgroundTransparency = 0.3,
                BorderSizePixel = 0, ScrollBarThickness = 3, AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0), ClipsDescendants = true, Parent = Frame
            })
            Theme(LogList, "BackgroundColor3", "Main")
            Theme(LogList, "ScrollBarImageColor3", "Accent")
            Corner(LogList, 6)
            Create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = LogList })
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5),
                PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = LogList
            })

            local Entries, EntryCount = {}, 0
            local Console = {}
            local colors = {
                INFO = Color3.fromRGB(100, 180, 255), SUCCESS = Color3.fromRGB(100, 230, 140),
                WARNING = Color3.fromRGB(255, 190, 80), ERROR = Color3.fromRGB(255, 90, 90)
            }

            function Console:Add(message, level)
                level = string.upper(tostring(level or "INFO"))
                EntryCount = EntryCount + 1
                local Log = Create("TextLabel", {
                    Size = UDim2.new(1, -5, 0, 20), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
                    Text = "[" .. os.date("%H:%M:%S") .. "] [" .. level .. "] " .. tostring(message),
                    TextColor3 = colors[level] or CurrentTheme.Text, TextSize = 13, Font = Enum.Font.Code,
                    TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = true, LayoutOrder = -EntryCount, Parent = LogList
                })
                table.insert(Entries, Log)
                while #Entries > maxEntries do
                    local oldest = table.remove(Entries, 1)
                    if oldest then oldest:Destroy() end
                end
            end

            function Console:Clear()
                for _, e in ipairs(Entries) do if e then e:Destroy() end end
                table.clear(Entries)
                EntryCount = 0
            end

            return Console
        end

        -- Shared builder for dropdown shells
        local function BuildDropdown(text, optionCount)
            local Row, RowStroke = MakeRow(Page, 38)
            local Hit = MakeHit(Row)
            Hit.Size = UDim2.new(1, 0, 0, 38)
            AddHover(Hit, RowStroke)

            MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(0.5, -12, 0, 38), Position = UDim2.new(0, 12, 0, 0)
            })
            local ValueLabel = MakeLabel(Row, "", 13, Enum.Font.Code, "Accent", {
                Size = UDim2.new(0.5, -40, 0, 38), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -32, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd
            })
            local Arrow = MakeLabel(Row, ">", 14, Enum.Font.Code, "SubText", {
                Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -18, 0, 19),
                TextXAlignment = Enum.TextXAlignment.Center
            })

            local List = Create("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, -42), Position = UDim2.new(0, 0, 0, 42), BackgroundTransparency = 1,
                BorderSizePixel = 0, ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0), Parent = Row
            })
            Theme(List, "ScrollBarImageColor3", "Accent")
            Create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = List })
            Create("UIPadding", {
                PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), Parent = List
            })

            local isOpen = false
            local function SetOpenState(open)
                isOpen = open
                local h = open and (42 + math.clamp(optionCount * 31 + 6, 20, 170)) or 38
                Tween(Row, { Size = UDim2.new(1, 0, 0, h) }, 0.25)
                Tween(Arrow, { Rotation = open and 90 or 0 }, 0.2)
            end
            Hit.MouseButton1Click:Connect(function() SetOpenState(not isOpen) end)

            return List, ValueLabel, SetOpenState
        end

        function Tab:AddDropdown(text, options, default, callback, flag)
            local List, ValueLabel, SetOpenState = BuildDropdown(text, #options)
            ValueLabel.Text = tostring(default or "Select...")
            local buttons = {}
            local selected = default

            local function Refresh()
                for opt, b in pairs(buttons) do
                    Tween(b, { TextColor3 = (opt == selected) and CurrentTheme.Accent or CurrentTheme.Text }, 0.15)
                end
            end
            OnTheme(Refresh)

            for _, option in ipairs(options) do
                local Btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 0.5, Text = option, TextSize = 13,
                    Font = Enum.Font.Code, AutoButtonColor = false, Parent = List
                })
                Theme(Btn, "BackgroundColor3", "Main")
                Corner(Btn, 6)
                buttons[option] = Btn
                Btn.MouseEnter:Connect(function() Tween(Btn, { BackgroundTransparency = 0.1 }, 0.1) end)
                Btn.MouseLeave:Connect(function() Tween(Btn, { BackgroundTransparency = 0.5 }, 0.1) end)
                Btn.MouseButton1Click:Connect(function()
                    selected = option
                    ValueLabel.Text = option
                    Refresh()
                    SetOpenState(false)
                    if callback then callback(option) end
                end)
            end
            for opt, b in pairs(buttons) do b.TextColor3 = (opt == selected) and CurrentTheme.Accent or CurrentTheme.Text end

            local Control = {
                Get = function() return selected end,
                Set = function(option, fire)
                    if not buttons[option] then return end
                    selected = option
                    ValueLabel.Text = option
                    Refresh()
                    if fire and callback then callback(option) end
                end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        function Tab:AddMultiDropdown(text, options, default, callback)
            local List, ValueLabel, SetOpenState = BuildDropdown(text, #options)
            local selectedOptions = {}
            if default then for _, d in ipairs(default) do selectedOptions[d] = true end end

            local function UpdateText()
                local n = 0
                for _, v in pairs(selectedOptions) do if v then n = n + 1 end end
                ValueLabel.Text = n > 0 and (n .. " selected") or "Select..."
            end
            UpdateText()

            local checks = {}
            local function RefreshChecks()
                for opt, c in pairs(checks) do
                    Tween(c, { BackgroundColor3 = selectedOptions[opt] and CurrentTheme.Accent or CurrentTheme.Sidebar }, 0.12)
                end
            end
            OnTheme(RefreshChecks)

            for _, option in ipairs(options) do
                local Btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 0.5, Text = option, TextSize = 13,
                    Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false, Parent = List
                })
                Theme(Btn, "BackgroundColor3", "Main")
                Theme(Btn, "TextColor3", "Text")
                Corner(Btn, 6)
                Create("UIPadding", { PaddingLeft = UDim.new(0, 10), Parent = Btn })
                local Check = Create("Frame", {
                    Size = UDim2.fromOffset(14, 14), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
                    BackgroundColor3 = selectedOptions[option] and CurrentTheme.Accent or CurrentTheme.Sidebar, Parent = Btn
                })
                Corner(Check, 4)
                checks[option] = Check

                Btn.MouseEnter:Connect(function() Tween(Btn, { BackgroundTransparency = 0.1 }, 0.1) end)
                Btn.MouseLeave:Connect(function() Tween(Btn, { BackgroundTransparency = 0.5 }, 0.1) end)
                Btn.MouseButton1Click:Connect(function()
                    selectedOptions[option] = not selectedOptions[option]
                    RefreshChecks()
                    UpdateText()
                    local array = {}
                    for _, o in ipairs(options) do if selectedOptions[o] then table.insert(array, o) end end
                    if callback then callback(array) end
                end)
            end
        end

        function Tab:AddKeybind(text, defaultKey, callback, onChanged)
            defaultKey = defaultKey or Enum.KeyCode.RightShift
            local Row, RowStroke = MakeRow(Page, 38)
            local Hit = MakeHit(Row)
            AddHover(Hit, RowStroke)
            AddClickScale(Hit, Row)
            MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, -120, 1, 0), Position = UDim2.new(0, 12, 0, 0)
            })
            local Pill = Create("TextLabel", {
                Size = UDim2.fromOffset(90, 24), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0),
                BackgroundTransparency = 0.2, Text = FormatKey(defaultKey), TextSize = 12, Font = Enum.Font.Code, Parent = Row
            })
            Theme(Pill, "BackgroundColor3", "Sidebar")
            Theme(Pill, "TextColor3", "Accent")
            Corner(Pill, 6)

            local isBinding = false
            local currentKey = defaultKey
            Hit.MouseButton1Click:Connect(function()
                if isBinding then return end
                isBinding = true
                Library.Binding = true
                Pill.Text = "Press key..."
            end)

            Track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if isBinding then
                    if input.KeyCode ~= Enum.KeyCode.Unknown then
                        currentKey = input.KeyCode
                    elseif input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.MouseButton2
                        or input.UserInputType == Enum.UserInputType.MouseButton3 then
                        currentKey = input.UserInputType
                    else
                        return
                    end
                    isBinding = false
                    Pill.Text = FormatKey(currentKey)
                    task.defer(function() Library.Binding = false end)
                    if onChanged then onChanged(currentKey) end
                    return
                end
                if Library.Binding then return end
                if ((input.KeyCode == currentKey) or (input.UserInputType == currentKey)) and ShouldFire(input, gameProcessed) then
                    if callback then callback() end
                end
            end))

            return {
                Get = function() return currentKey end,
                Set = function(key)
                    currentKey = key
                    Pill.Text = FormatKey(key)
                end
            }
        end

        function Tab:AddColorPicker(text, defaultColor, callback)
            defaultColor = defaultColor or Color3.fromRGB(255, 255, 255)
            local Row, RowStroke = MakeRow(Page, 38)
            local Hit = MakeHit(Row)
            Hit.Size = UDim2.new(1, 0, 0, 38)
            AddHover(Hit, RowStroke)
            MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, -60, 0, 38), Position = UDim2.new(0, 12, 0, 0)
            })
            local Swatch = Create("Frame", {
                Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 19),
                BackgroundColor3 = defaultColor, Parent = Row
            })
            Corner(Swatch, 6)
            Stroke(Swatch)

            local R, G, B = math.floor(defaultColor.R * 255 + 0.5), math.floor(defaultColor.G * 255 + 0.5), math.floor(defaultColor.B * 255 + 0.5)
            local function Apply()
                local c = Color3.fromRGB(R, G, B)
                Swatch.BackgroundColor3 = c
                if callback then callback(c) end
            end

            local Expand = Create("Frame", {
                Size = UDim2.new(1, -24, 0, 80), Position = UDim2.new(0, 12, 0, 46), BackgroundTransparency = 1, Parent = Row
            })
            local function RGBSlider(name, value, y, color)
                local Slider = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 22), Position = UDim2.new(0, 0, 0, y), ClipsDescendants = true, Parent = Expand
                })
                Theme(Slider, "BackgroundColor3", "Sidebar")
                Corner(Slider, 6)
                local Fill = Create("Frame", { Size = UDim2.new(value / 255, 0, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0, Parent = Slider })
                Corner(Fill, 6)
                local Txt = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = name .. ": " .. value,
                    TextColor3 = Color3.new(1, 1, 1), TextStrokeColor3 = Color3.new(0, 0, 0), TextStrokeTransparency = 0.4,
                    TextSize = 12, Font = Enum.Font.Code, ZIndex = 2, Parent = Slider
                })
                MakeDraggable(Slider, Slider, function(rel)
                    local v = math.floor(rel * 255 + 0.5)
                    Fill.Size = UDim2.new(rel, 0, 1, 0)
                    Txt.Text = name .. ": " .. v
                    if name == "R" then R = v elseif name == "G" then G = v else B = v end
                    Apply()
                end)
            end
            RGBSlider("R", R, 0, Color3.fromRGB(235, 60, 60))
            RGBSlider("G", G, 29, Color3.fromRGB(60, 200, 90))
            RGBSlider("B", B, 58, Color3.fromRGB(70, 110, 255))

            local isOpen = false
            Hit.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                Tween(Row, { Size = UDim2.new(1, 0, 0, isOpen and 136 or 38) }, 0.25)
            end)
        end

        function Tab:AddProgressBar(text, defaultPercent)
            defaultPercent = math.clamp(tonumber(defaultPercent) or 0, 0, 100)
            local Row = MakeRow(Page, 50)
            MakeLabel(Row, text, 14, Enum.Font.Code, "Text", {
                Size = UDim2.new(1, -90, 0, 18), Position = UDim2.new(0, 12, 0, 7)
            })
            local Percent = MakeLabel(Row, defaultPercent .. "%", 14, Enum.Font.Code, "Accent", {
                Size = UDim2.new(0, 70, 0, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 7),
                TextXAlignment = Enum.TextXAlignment.Right
            })
            local Track = Create("Frame", {
                Size = UDim2.new(1, -24, 0, 8), Position = UDim2.new(0, 12, 0, 32), BorderSizePixel = 0, Parent = Row
            })
            Theme(Track, "BackgroundColor3", "Sidebar")
            Corner(Track, 4)
            local Fill = Create("Frame", { Size = UDim2.new(defaultPercent / 100, 0, 1, 0), BorderSizePixel = 0, Parent = Track })
            Theme(Fill, "BackgroundColor3", "Accent")
            Corner(Fill, 4)

            return {
                Set = function(percent)
                    percent = math.clamp(tonumber(percent) or 0, 0, 100)
                    Tween(Fill, { Size = UDim2.new(percent / 100, 0, 1, 0) }, 0.25)
                    Percent.Text = math.floor(percent + 0.5) .. "%"
                end
            }
        end

        return Tab
    end

    -- // Persistence (needs executor file functions, silently skipped otherwise)
    local SETTINGS_FILE = "ModernUI_Settings_v2.json"
    local CONFIG_FOLDER = "ModernUI_Configs"

    local function CanFile()
        return type(writefile) == "function" and type(readfile) == "function" and type(isfile) == "function"
    end

    local function CleanName(name)
        local clean = (tostring(name or ""):gsub("[^%w_%-]", ""))
        if clean == "" then clean = "default" end
        return clean
    end

    function Window:SaveConfig(name)
        if not CanFile() then return false, "Executor has no file functions" end
        local data = {}
        for flag, control in pairs(Library.Flags) do
            local ok, value = pcall(control.Get)
            if ok then data[flag] = value end
        end
        return pcall(function()
            if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(CONFIG_FOLDER) then
                makefolder(CONFIG_FOLDER)
            end
            writefile(CONFIG_FOLDER .. "/" .. CleanName(name) .. ".json", HttpService:JSONEncode(data))
        end)
    end

    function Window:LoadConfig(name)
        if not CanFile() then return false, "Executor has no file functions" end
        local clean = CleanName(name)
        local path = CONFIG_FOLDER .. "/" .. clean .. ".json"
        local ok, data = pcall(function()
            if not isfile(path) then error("Config '" .. clean .. "' not found", 0) end
            return HttpService:JSONDecode(readfile(path))
        end)
        if not ok then return false, data end
        for flag, value in pairs(data) do
            local control = Library.Flags[flag]
            if control then pcall(control.Set, value, true) end
        end
        return true
    end

    local Settings = {}
    local saveToken = 0
    local function SaveSettings()
        if not CanFile() then return end
        saveToken = saveToken + 1
        local token = saveToken
        task.delay(0.6, function()
            if token ~= saveToken then return end
            pcall(function() writefile(SETTINGS_FILE, HttpService:JSONEncode(Settings)) end)
        end)
    end

    local function LoadSettings()
        if not CanFile() then return {} end
        local ok, data = pcall(function()
            if isfile(SETTINGS_FILE) then return HttpService:JSONDecode(readfile(SETTINGS_FILE)) end
        end)
        if ok and type(data) == "table" then return data end
        return {}
    end

    -- Call this once, after your own tabs, to get a ready-made Settings tab.
    function Window:CreateSettingsTab(tabName)
        local defaultBlur = (config.Blur == false) and 0 or (config.BlurSize or 14)
        for k, v in pairs(LoadSettings()) do Settings[k] = v end

        if not Themes[Settings.Theme or ""] then Settings.Theme = CurrentThemeName end
        Settings.Transparency = tonumber(Settings.Transparency) or 8
        Settings.Blur = tonumber(Settings.Blur) or defaultBlur
        Settings.Scale = tonumber(Settings.Scale) or 100
        if Settings.Watermark == nil then Settings.Watermark = config.Watermark ~= false end
        if Settings.Notifications == nil then Settings.Notifications = true end

        -- apply saved look
        Window:SetTheme(Settings.Theme)
        if type(Settings.Accent) == "table" and #Settings.Accent == 3 then
            Window:SetAccent(Color3.fromRGB(Settings.Accent[1], Settings.Accent[2], Settings.Accent[3]))
        end
        Window:SetTransparency(Settings.Transparency)
        Window:SetBlur(Settings.Blur)
        Window:SetScale(Settings.Scale / 100)
        Window:SetWatermark(Settings.Watermark)
        if Settings.Rain == nil then Settings.Rain = config.Rain ~= false end
        Window:SetRain(Settings.Rain)
        Library.NotificationsEnabled = Settings.Notifications
        local savedKey = ResolveSavedKey(Settings.ToggleKey)
        if savedKey then toggleKey = savedKey end

        local Tab = Window:CreateTab(tabName or "Settings")

        Tab:AddSection("Theme")
        local ThemeDD = Tab:AddDropdown("Theme", ThemeOrder, CurrentThemeName, function(name)
            Window:SetTheme(name)
            Settings.Theme = name
            Settings.Accent = nil
            SaveSettings()
        end)
        Tab:AddColorPicker("Accent Color", CurrentTheme.Accent, function(color)
            Window:SetAccent(color)
            Settings.Accent = {
                math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5)
            }
            SaveSettings()
        end)

        Tab:AddSection("Window")
        local TransSlider = Tab:AddSlider("Transparency", 0, 60, Settings.Transparency, function(v)
            Window:SetTransparency(v)
            Settings.Transparency = v
            SaveSettings()
        end)
        local BlurSlider = Tab:AddSlider("Background Blur", 0, 40, Settings.Blur, function(v)
            Window:SetBlur(v)
            Settings.Blur = v
            SaveSettings()
        end)
        local ScaleSlider = Tab:AddSlider("UI Scale (%)", 70, 130, Settings.Scale, function(v)
            Window:SetScale(v / 100)
            Settings.Scale = v
            SaveSettings()
        end)
        Tab:AddToggle("HUD Island", Settings.Watermark, function(v)
            Window:SetWatermark(v)
            Settings.Watermark = v
            SaveSettings()
        end)
        Tab:AddToggle("Matrix Rain", Settings.Rain, function(v)
            Window:SetRain(v)
            Settings.Rain = v
            SaveSettings()
        end)
        Tab:AddToggle("Notifications", Settings.Notifications, function(v)
            Library.NotificationsEnabled = v
            Settings.Notifications = v
            SaveSettings()
        end)

        Tab:AddSection("Controls")
        Tab:AddKeybind("Toggle Menu", toggleKey, nil, function(key)
            Window:SetToggleKey(key)
            -- tostring(key.EnumType) is "Enum.KeyCode", the "Enum." prefix must go or loading fails
            Settings.ToggleKey = { Type = (tostring(key.EnumType):gsub("^Enum%.", "")), Name = key.Name }
            SaveSettings()
        end)

        Tab:AddSection("Configs")
        local cfgName = "default"
        Tab:AddTextBox("Config name", "default", function(text) cfgName = text end)
        Tab:AddButton("Save Config", function()
            local ok, err = Window:SaveConfig(cfgName)
            Library:Notify(ok and "Config saved" or "Save failed", ok and CleanName(cfgName) or tostring(err), 3, ok and "success" or "error")
        end)
        Tab:AddButton("Load Config", function()
            local ok, err = Window:LoadConfig(cfgName)
            Library:Notify(ok and "Config loaded" or "Load failed", ok and CleanName(cfgName) or tostring(err), 3, ok and "success" or "error")
        end)

        Tab:AddSection("Misc")
        Tab:AddButton("Reset Appearance", function()
            Window:SetTheme("Matrix")
            Window:SetTransparency(8)
            Window:SetBlur(defaultBlur)
            Window:SetScale(1)
            ThemeDD.Set("Matrix")
            TransSlider.Set(8)
            BlurSlider.Set(defaultBlur)
            ScaleSlider.Set(100)
            Settings.Theme, Settings.Accent = "Matrix", nil
            Settings.Transparency, Settings.Blur, Settings.Scale = 8, defaultBlur, 100
            SaveSettings()
            Library:Notify("Appearance reset", "Default look restored", 3, "success")
        end)
        Tab:AddButton("Unload UI", function() Window:Destroy() end)

        return Tab
    end

    -- Floating open/close button for touch devices
    if config.MobileButton ~= false and UserInputService.TouchEnabled then
        local Mobile = Create("TextButton", {
            Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 14, 0.5, -23), BackgroundTransparency = 0.1,
            Text = string.upper(string.sub(tostring(titleText or "U"), 1, 1)), TextSize = 20, Font = Enum.Font.Code,
            TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, Parent = ScreenGui
        })
        Theme(Mobile, "BackgroundColor3", "Accent")
        Corner(Mobile, 23)
        Mobile.MouseButton1Click:Connect(function()
            if Ready then SetOpen(not IsOpen) end
        end)
    end

    -- Toggle key + close
    toggleKey = toggleKey or Enum.KeyCode.RightShift
    Track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if Destroyed or not Ready or Library.Binding then return end
        if input.KeyCode == toggleKey or input.UserInputType == toggleKey then
            -- keyboard toggle works even if Roblox/the game already "processed" the key (e.g. RShift = Shift Lock)
            if ShouldFire(input, gameProcessed) then
                SetOpen(not IsOpen)
            end
        end
    end))
    CloseBtn.MouseButton1Click:Connect(function() Window:Destroy() end)

    return Window
end

return Library
