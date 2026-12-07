local Library = {}
Library.Version = "1.0.0"
Library.Flags = {}
Library.NotificationsEnabled = true
Library.Binding = false

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local MarketplaceService = game:GetService("MarketplaceService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local GUI_NAME = "Voltrix"
local FONT = Enum.Font.RobotoMono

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

for _, parent in ipairs({ GuiParent, PlayerGui, CoreGui }) do
    pcall(function()
        for _, child in ipairs(parent:GetChildren()) do
            if child:IsA("ScreenGui") and string.sub(child.Name, 1, 7) == "Voltrix" then
                child:Destroy()
            end
        end
    end)
end
local oldBlur = Lighting:FindFirstChild("VoltrixBlur")
if oldBlur then oldBlur:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = GUI_NAME
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 2147483647
pcall(function() ScreenGui.OnTopOfCoreBlur = true end)
pcall(function()
    if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
end)
ScreenGui.Parent = GuiParent

local Themes = {
    Vigil = {
        Main = Color3.fromRGB(16, 16, 18), Panel = Color3.fromRGB(20, 20, 23), Element = Color3.fromRGB(27, 27, 31),
        Hover = Color3.fromRGB(35, 35, 41), Accent = Color3.fromRGB(140, 112, 240), Text = Color3.fromRGB(224, 224, 230),
        SubText = Color3.fromRGB(128, 128, 140), Stroke = Color3.fromRGB(44, 44, 52)
    },
    Frost = {
        Main = Color3.fromRGB(14, 17, 22), Panel = Color3.fromRGB(18, 22, 28), Element = Color3.fromRGB(24, 29, 37),
        Hover = Color3.fromRGB(31, 38, 48), Accent = Color3.fromRGB(86, 170, 255), Text = Color3.fromRGB(225, 232, 240),
        SubText = Color3.fromRGB(125, 138, 155), Stroke = Color3.fromRGB(40, 50, 64)
    },
    Crimson = {
        Main = Color3.fromRGB(18, 14, 15), Panel = Color3.fromRGB(23, 18, 19), Element = Color3.fromRGB(31, 24, 26),
        Hover = Color3.fromRGB(41, 32, 35), Accent = Color3.fromRGB(235, 72, 88), Text = Color3.fromRGB(236, 226, 228),
        SubText = Color3.fromRGB(145, 126, 130), Stroke = Color3.fromRGB(54, 40, 44)
    },
    Forest = {
        Main = Color3.fromRGB(14, 18, 15), Panel = Color3.fromRGB(18, 23, 19), Element = Color3.fromRGB(24, 31, 26),
        Hover = Color3.fromRGB(31, 41, 34), Accent = Color3.fromRGB(88, 205, 125), Text = Color3.fromRGB(226, 238, 229),
        SubText = Color3.fromRGB(124, 144, 130), Stroke = Color3.fromRGB(38, 52, 43)
    },
    Xmas = {
        Main = Color3.fromRGB(14, 18, 17), Panel = Color3.fromRGB(17, 23, 21), Element = Color3.fromRGB(23, 31, 28),
        Hover = Color3.fromRGB(30, 41, 37), Accent = Color3.fromRGB(226, 56, 66), Text = Color3.fromRGB(236, 240, 236),
        SubText = Color3.fromRGB(130, 150, 142), Stroke = Color3.fromRGB(40, 58, 50)
    }
}
local ThemeOrder = { "Vigil", "Frost", "Crimson", "Forest", "Xmas" }

local function CopyTable(t)
    local c = {}
    for k, v in pairs(t) do c[k] = v end
    return c
end

local CurrentTheme = CopyTable(Themes.Vigil)
local Themed = {}
local ThemeCallbacks = {}

local function Theme(inst, prop, key)
    table.insert(Themed, { Inst = inst, Prop = prop, Key = key })
    inst[prop] = CurrentTheme[key]
end

local function OnTheme(fn)
    table.insert(ThemeCallbacks, fn)
end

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
    local tw = TweenService:Create(inst, TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Corner(parent, radius)
    return Create("UICorner", { CornerRadius = UDim.new(0, radius or 3), Parent = parent })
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

local function ShouldFire(input, gameProcessed)
    if UserInputService:GetFocusedTextBox() then return false end
    if input.UserInputType == Enum.UserInputType.Keyboard then return true end
    return not gameProcessed
end

local function ResolveSavedKey(tk)
    if type(tk) ~= "table" or not tk.Type or not tk.Name then return nil end
    local typeName = tostring(tk.Type):gsub("^Enum%.", "")
    local ok, item = pcall(function() return Enum[typeName][tk.Name] end)
    if ok and item then return item end
    return nil
end

local function EncodeValue(v)
    local t = typeof(v)
    if t == "Color3" then
        return { __c = { math.floor(v.R * 255 + 0.5), math.floor(v.G * 255 + 0.5), math.floor(v.B * 255 + 0.5) } }
    elseif t == "EnumItem" then
        return { __e = { Type = (tostring(v.EnumType):gsub("^Enum%.", "")), Name = v.Name } }
    end
    return v
end

local function DecodeValue(v)
    if type(v) == "table" then
        if v.__c then return Color3.fromRGB(v.__c[1], v.__c[2], v.__c[3]) end
        if v.__e then return ResolveSavedKey(v.__e) end
    end
    return v
end

local function MakeLabel(parent, text, size, colorKey, props)
    local lbl = Create("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextSize = size or 13, Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = parent
    })
    if props then for k, v in pairs(props) do lbl[k] = v end end
    Theme(lbl, "TextColor3", colorKey or "Text")
    return lbl
end

local function MakeRow(parent, height)
    local Row = Create("Frame", {
        Size = UDim2.new(1, 0, 0, height), BorderSizePixel = 0, ClipsDescendants = true, Parent = parent
    })
    Theme(Row, "BackgroundColor3", "Element")
    Corner(Row, 3)
    local RowStroke = Stroke(Row)
    return Row, RowStroke
end

local function MakeHit(row, height)
    return Create("TextButton", {
        Size = UDim2.new(1, 0, height and 0 or 1, height or 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Parent = row
    })
end

local function AddHover(hit, row, rowStroke)
    hit.MouseEnter:Connect(function()
        Tween(rowStroke, { Color = CurrentTheme.Accent }, 0.15)
        Tween(row, { BackgroundColor3 = CurrentTheme.Hover }, 0.15)
    end)
    hit.MouseLeave:Connect(function()
        Tween(rowStroke, { Color = CurrentTheme.Stroke }, 0.15)
        Tween(row, { BackgroundColor3 = CurrentTheme.Element }, 0.15)
    end)
end

local KindColors = {
    success = Color3.fromRGB(90, 220, 130),
    warning = Color3.fromRGB(255, 190, 80),
    error = Color3.fromRGB(255, 90, 90)
}

local Toasts = {}
local TOAST_STEP = 66

local function RestackToasts()
    local offset = 16
    for i = #Toasts, 1, -1 do
        Tween(Toasts[i], { Position = UDim2.new(1, -16, 1, -offset) }, 0.35)
        offset = offset + TOAST_STEP
    end
end

function Library:Notify(title, content, duration, kind)
    if not Library.NotificationsEnabled or not ScreenGui.Parent then return end
    duration = duration or 3
    local kindColor = KindColors[string.lower(tostring(kind or ""))]

    local Toast = Create("Frame", {
        Size = UDim2.fromOffset(250, 58), AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 280, 1, -16),
        BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 20, Parent = ScreenGui
    })
    Theme(Toast, "BackgroundColor3", "Main")
    Corner(Toast, 3)
    Stroke(Toast)

    local Bar = Create("Frame", { Size = UDim2.new(0, 2, 1, 0), BorderSizePixel = 0, ZIndex = 21, Parent = Toast })
    if kindColor then Bar.BackgroundColor3 = kindColor else Theme(Bar, "BackgroundColor3", "Accent") end

    MakeLabel(Toast, tostring(title), 13, "Text", {
        Size = UDim2.new(1, -22, 0, 16), Position = UDim2.new(0, 14, 0, 7), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 21
    })
    MakeLabel(Toast, tostring(content), 12, "SubText", {
        Size = UDim2.new(1, -22, 0, 26), Position = UDim2.new(0, 14, 0, 25), TextWrapped = true,
        TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 21
    })

    local Timer = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 2), Position = UDim2.new(0, 0, 1, -2), BorderSizePixel = 0, ZIndex = 21, Parent = Toast
    })
    if kindColor then Timer.BackgroundColor3 = kindColor else Theme(Timer, "BackgroundColor3", "Accent") end
    Tween(Timer, { Size = UDim2.new(0, 0, 0, 2) }, duration, Enum.EasingStyle.Linear)

    table.insert(Toasts, Toast)
    RestackToasts()

    task.delay(duration, function()
        for i, t in ipairs(Toasts) do
            if t == Toast then table.remove(Toasts, i) break end
        end
        RestackToasts()
        local out = Tween(Toast, { Position = UDim2.new(1, 280, Toast.Position.Y.Scale, Toast.Position.Y.Offset) }, 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
        out.Completed:Connect(function() Toast:Destroy() end)
    end)
end

function Library:CreateWindow(titleText, toggleKey, config)
    config = config or {}
    local Window = {}
    local Connections = {}
    local Destroyed, IsOpen, Ready = false, false, false
    local function Track(c) table.insert(Connections, c) return c end

    local W, H = 580, 400
    local BlurSize = config.BlurSize or 10
    local UserScale = 1
    local CurrentThemeName = "Vigil"
    local SnowOn = config.Snow ~= false
    local LightsOn = config.Lights ~= false
    local StatsOn = config.Stats ~= false

    if config.Theme and Themes[config.Theme] then
        CurrentTheme = CopyTable(Themes[config.Theme])
        CurrentThemeName = config.Theme
    end

    local Blur
    if config.Blur == true then
        Blur = Create("BlurEffect", { Name = "VoltrixBlur", Size = 0, Parent = Lighting })
    end

    local Holder = Create("Frame", {
        Name = "Window", Size = UDim2.fromOffset(W, H), AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, Visible = false, Parent = ScreenGui
    })
    local HolderScale = Create("UIScale", { Scale = 0.94, Parent = Holder })
    Create("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 40, 1, 40),
        BackgroundTransparency = 1, Image = "rbxassetid://6014261993", ImageColor3 = Color3.new(0, 0, 0),
        ImageTransparency = 0.5, ScaleType = Enum.ScaleType.Slice, SliceCenter = Rect.new(49, 49, 450, 450), Parent = Holder
    })

    local Main = Create("CanvasGroup", {
        Name = "Main", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0, BorderSizePixel = 0,
        GroupTransparency = 1, Parent = Holder
    })
    Theme(Main, "BackgroundColor3", "Main")
    Corner(Main, 4)
    Stroke(Main)

    local Snow = Create("Frame", {
        Name = "Snow", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ClipsDescendants = true,
        ZIndex = 0, Visible = SnowOn, Parent = Main
    })
    local Flakes = {}
    local LAYER_SIZE = { 2, 3, 5 }
    local LAYER_SPEED = { 16, 30, 52 }
    local LAYER_AMP = { 4, 8, 14 }
    local LAYER_ALPHA = { 0.65, 0.5, 0.3 }
    for i = 1, 56 do
        local layer = (i % 3) + 1
        local size = LAYER_SIZE[layer]
        local flake = Create("Frame", {
            Size = UDim2.fromOffset(size, size), BackgroundColor3 = Color3.new(1, 1, 1),
            BackgroundTransparency = LAYER_ALPHA[layer], BorderSizePixel = 0, ZIndex = 0, Parent = Snow
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = flake })
        Flakes[i] = {
            F = flake, X = math.random() * W, Y = math.random() * H, Layer = layer,
            Speed = LAYER_SPEED[layer] * (0.8 + math.random() * 0.4), Amp = LAYER_AMP[layer] * (0.6 + math.random() * 0.8),
            Freq = 0.5 + math.random() * 1.2, Phase = math.random() * 6.28, Alpha = LAYER_ALPHA[layer]
        }
    end

    local AccentLine = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, ZIndex = 6, Parent = Main
    })
    Theme(AccentLine, "BackgroundColor3", "Accent")

    local Lights = Create("Frame", {
        Name = "Lights", Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, ZIndex = 5, Visible = LightsOn, Parent = Main
    })
    local BULB_COLORS = {
        Color3.fromRGB(235, 60, 60), Color3.fromRGB(70, 200, 110), Color3.fromRGB(255, 200, 80), Color3.fromRGB(110, 170, 255)
    }
    local Bulbs = {}
    local BULB_COUNT = 26
    for i = 1, BULB_COUNT do
        local x = ((i - 0.5) / BULB_COUNT) * W
        local drop = 3 + math.abs(math.sin(((i - 0.5) / BULB_COUNT) * math.pi * 5)) * 5
        local wire = Create("Frame", {
            Size = UDim2.fromOffset(1, drop), Position = UDim2.fromOffset(x, 0), BackgroundColor3 = Color3.fromRGB(60, 60, 66),
            BorderSizePixel = 0, ZIndex = 5, Parent = Lights
        })
        local bulb = Create("Frame", {
            Size = UDim2.fromOffset(5, 6), AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(x + 0.5, drop),
            BackgroundColor3 = BULB_COLORS[(i % #BULB_COLORS) + 1], BorderSizePixel = 0, ZIndex = 5, Parent = Lights
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = bulb })
        Bulbs[i] = { F = bulb, Phase = math.random() * 6.28 }
    end

    local TitleBar = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 2, Parent = Main
    })
    MakeLabel(TitleBar, titleText or "UI NAME", 15, "Text", {
        Size = UDim2.new(0.5, 0, 0, 20), Position = UDim2.new(0, 12, 0, 15), ZIndex = 3
    })
    local StatsLabel = MakeLabel(TitleBar, "", 11, "SubText", {
        Size = UDim2.new(0, 220, 0, 20), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -40, 0, 15),
        TextXAlignment = Enum.TextXAlignment.Right, Visible = StatsOn, ZIndex = 3
    })

    local CloseBtn = Create("TextButton", {
        Size = UDim2.fromOffset(22, 22), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 14),
        BackgroundTransparency = 1, Text = "x", TextSize = 15, Font = FONT, AutoButtonColor = false, ZIndex = 4, Parent = TitleBar
    })
    Theme(CloseBtn, "TextColor3", "SubText")
    CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, { TextColor3 = Color3.fromRGB(255, 90, 90) }, 0.15) end)
    CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, { TextColor3 = CurrentTheme.SubText }, 0.15) end)

    local TitleDivider = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0, 40), BorderSizePixel = 0, ZIndex = 2, Parent = Main
    })
    Theme(TitleDivider, "BackgroundColor3", "Stroke")

    local BODY_Y = 48
    local Sidebar = Create("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, 140, 1, -(BODY_Y + 8)), Position = UDim2.new(0, 8, 0, BODY_Y),
        BackgroundTransparency = 0.15, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2, Parent = Main
    })
    Theme(Sidebar, "BackgroundColor3", "Panel")
    Corner(Sidebar, 3)
    Stroke(Sidebar)

    local SearchBox = Create("TextBox", {
        Name = "Search", Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 8, 0, 8),
        BackgroundTransparency = 0, Text = "", PlaceholderText = "search", TextSize = 12, Font = FONT,
        TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, BorderSizePixel = 0, ZIndex = 3, Parent = Sidebar
    })
    Theme(SearchBox, "BackgroundColor3", "Element")
    Theme(SearchBox, "TextColor3", "Text")
    Theme(SearchBox, "PlaceholderColor3", "SubText")
    Corner(SearchBox, 3)
    Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = SearchBox })
    local SearchStroke = Stroke(SearchBox)
    SearchBox.Focused:Connect(function() Tween(SearchStroke, { Color = CurrentTheme.Accent }, 0.15) end)
    SearchBox.FocusLost:Connect(function() Tween(SearchStroke, { Color = CurrentTheme.Stroke }, 0.15) end)

    local TabList = Create("ScrollingFrame", {
        Name = "TabList", Size = UDim2.new(1, 0, 1, -76), Position = UDim2.new(0, 0, 0, 40),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 3, Parent = Sidebar
    })
    Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabList })
    Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 2), Parent = TabList })

    local FooterDivider = Create("Frame", {
        Size = UDim2.new(1, -16, 0, 1), Position = UDim2.new(0, 8, 1, -36), BorderSizePixel = 0, ZIndex = 3, Parent = Sidebar
    })
    Theme(FooterDivider, "BackgroundColor3", "Stroke")
    local GameLabel = MakeLabel(Sidebar, config.Game or GetGameName(), 11, "SubText", {
        Size = UDim2.new(1, -16, 0, 14), Position = UDim2.new(0, 8, 1, -30), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 3
    })
    local VersionLabel = MakeLabel(Sidebar, FormatVersion(config.Version or Library.Version), 11, "Accent", {
        Size = UDim2.new(1, -16, 0, 14), Position = UDim2.new(0, 8, 1, -16), ZIndex = 3
    })

    local ContentFrame = Create("Frame", {
        Name = "Content", Size = UDim2.new(1, -164, 1, -(BODY_Y + 8)), Position = UDim2.new(0, 156, 0, BODY_Y),
        BackgroundTransparency = 0.15, BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 2, Parent = Main
    })
    Theme(ContentFrame, "BackgroundColor3", "Panel")
    Corner(ContentFrame, 3)
    Stroke(ContentFrame)

    local dragging, dragStart, startPos = false, nil, nil
    TitleBar.InputBegan:Connect(function(input)
        if IsPointer(input) then
            dragging = true
            dragStart = input.Position
            startPos = Holder.Position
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

    local function MakeDraggable(area, track, onChange)
        local active = false
        local function update(input)
            local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
            onChange(rel)
        end
        area.InputBegan:Connect(function(input)
            if IsPointer(input) then
                active = true
                update(input)
            end
        end)
        Track(UserInputService.InputEnded:Connect(function(input)
            if IsPointer(input) then active = false end
        end))
        Track(UserInputService.InputChanged:Connect(function(input)
            if active and IsMove(input) then update(input) end
        end))
    end

    local startTime = os.clock()
    local frames, statTimer = 0, 0
    local lastFps, lastPing = 0, 0

    local function Uptime()
        local t = math.floor(os.clock() - startTime)
        if t >= 3600 then
            return string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60)
        end
        return string.format("%02d:%02d", math.floor(t / 60), t % 60)
    end

    local function RenderStats()
        StatsLabel.Text = string.format("%d fps  %d ms  %s", lastFps, lastPing, Uptime())
    end

    Track(RunService.RenderStepped:Connect(function(dt)
        if not IsOpen then return end
        dt = math.min(dt, 0.1)
        local now = os.clock()

        if SnowOn then
            local wind = math.sin(now * 0.25) * 10
            for _, f in ipairs(Flakes) do
                f.Y = f.Y + f.Speed * dt
                f.X = f.X + wind * f.Layer * 0.4 * dt
                if f.Y > H + 6 then
                    f.Y = -6
                    f.X = math.random() * W
                end
                if f.X > W + 10 then f.X = -10 elseif f.X < -10 then f.X = W + 10 end
                f.F.Position = UDim2.fromOffset(f.X + math.sin(now * f.Freq + f.Phase) * f.Amp, f.Y)
                if f.Layer == 3 then
                    f.F.BackgroundTransparency = f.Alpha + 0.15 * math.sin(now * 2 + f.Phase)
                end
            end
        end

        if LightsOn then
            for _, b in ipairs(Bulbs) do
                b.F.BackgroundTransparency = 0.05 + 0.5 * (0.5 + 0.5 * math.sin(now * 2.2 + b.Phase))
            end
        end

        frames = frames + 1
        statTimer = statTimer + dt
        if statTimer >= 0.5 then
            lastFps = math.floor(frames / statTimer + 0.5)
            pcall(function()
                lastPing = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
            end)
            frames, statTimer = 0, 0
            if StatsOn then RenderStats() end
        end
    end))

    local openToken = 0
    local function SetOpen(open)
        if Destroyed then return end
        IsOpen = open
        openToken = openToken + 1
        local token = openToken
        if open then
            Holder.Visible = true
            HolderScale.Scale = UserScale * 0.94
            Tween(HolderScale, { Scale = UserScale }, 0.3)
            Tween(Main, { GroupTransparency = 0 }, 0.25)
            if Blur then Tween(Blur, { Size = BlurSize }, 0.3) end
        else
            Tween(HolderScale, { Scale = UserScale * 0.96 }, 0.2)
            Tween(Main, { GroupTransparency = 1 }, 0.2)
            if Blur then Tween(Blur, { Size = 0 }, 0.2) end
            task.delay(0.22, function()
                if token == openToken and not IsOpen and not Destroyed then Holder.Visible = false end
            end)
        end
    end

    task.defer(function()
        if Destroyed then return end
        Ready = true
        RenderStats()
        SetOpen(true)
    end)

    local function ApplyTheme(instant)
        for i = #Themed, 1, -1 do
            local obj = Themed[i]
            if not obj.Inst or not obj.Inst.Parent then
                table.remove(Themed, i)
            elseif instant then
                obj.Inst[obj.Prop] = CurrentTheme[obj.Key]
            else
                Tween(obj.Inst, { [obj.Prop] = CurrentTheme[obj.Key] }, 0.3)
            end
        end
        for _, fn in ipairs(ThemeCallbacks) do task.spawn(fn) end
    end

    function Window:SetTheme(themeName)
        if not Themes[themeName] then return end
        CurrentTheme = CopyTable(Themes[themeName])
        CurrentThemeName = themeName
        ApplyTheme(false)
    end

    function Window:GetTheme()
        return CurrentThemeName
    end

    function Window:SetAccent(color)
        CurrentTheme = CopyTable(CurrentTheme)
        CurrentTheme.Accent = color
        ApplyTheme(true)
    end

    function Window:SetScale(scale)
        UserScale = math.clamp(tonumber(scale) or 1, 0.5, 1.5)
        if IsOpen then Tween(HolderScale, { Scale = UserScale }, 0.2) end
    end

    function Window:SetToggleKey(key)
        if key then toggleKey = key end
    end

    function Window:SetSnow(on)
        SnowOn = on == true
        Snow.Visible = SnowOn
    end

    function Window:SetLights(on)
        LightsOn = on == true
        Lights.Visible = LightsOn
    end

    function Window:SetStats(on)
        StatsOn = on == true
        StatsLabel.Visible = StatsOn
        if StatsOn then RenderStats() end
    end

    function Window:SetTransparency(amount)
        local trans = math.clamp(tonumber(amount) or 0, 0, 100) / 100
        Tween(Main, { BackgroundTransparency = trans }, 0.2)
        Tween(Sidebar, { BackgroundTransparency = math.clamp(trans + 0.15, 0, 1) }, 0.2)
        Tween(ContentFrame, { BackgroundTransparency = math.clamp(trans + 0.15, 0, 1) }, 0.2)
    end

    function Window:SetBlur(size)
        BlurSize = math.clamp(tonumber(size) or 0, 0, 56)
        if not Blur then
            Blur = Create("BlurEffect", { Name = "VoltrixBlur", Size = 0, Parent = Lighting })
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

    function Window:Notify(title, content, duration, kind)
        Library:Notify(title, content, duration, kind)
    end

    local Hotkeys = {}
    local HotkeyPopup = nil
    local BindingTarget = nil
    local IsCapturingHotkey = false
    local ActiveKeyButton = nil
    local ActiveStatusLabel = nil

    local function MatchesHotkey(key, input)
        if not key then
            return false
        end
        return input.KeyCode == key or input.UserInputType == key
    end

    local function SetHotkey(entry, key)
        if entry.Kind == "Toggle" and entry.Mode == "Hold" and entry.Held then
            entry.Held = false
            entry.SetState(false, true, true)
        end
        entry.Key = key
        entry.Held = false
    end

    local function CloseHotkeyPopup()
        if HotkeyPopup then
            HotkeyPopup:Destroy()
            HotkeyPopup = nil
        end
        BindingTarget = nil
        IsCapturingHotkey = false
        ActiveKeyButton = nil
        ActiveStatusLabel = nil
        Library.Binding = false
    end

    local function OpenHotkeyPopup(entry)
        if Destroyed then
            return
        end
        CloseHotkeyPopup()

        BindingTarget = entry
        Library.Binding = true

        local Overlay = Create("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 0.4,
            Text = "",
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 80,
            Parent = ScreenGui,
        })

        HotkeyPopup = Overlay
        Overlay.MouseButton1Click:Connect(CloseHotkeyPopup)

        local Popup = Create("Frame", {
            Size = UDim2.fromOffset(270, entry.Kind == "Toggle" and 190 or 145),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BorderSizePixel = 0,
            ZIndex = 81,
            Parent = Overlay,
        })

        Theme(Popup, "BackgroundColor3", "Main")
        Corner(Popup, 5)
        Stroke(Popup)

        MakeLabel(Popup, "HOTKEY SETTINGS", 14, "Text", {
            Position = UDim2.fromOffset(14, 12),
            Size = UDim2.new(1, -45, 0, 20),
            ZIndex = 82,
        })

        local Close = Create("TextButton", {
            Size = UDim2.fromOffset(25, 25),
            Position = UDim2.new(1, -32, 0, 8),
            Text = "×",
            TextSize = 18,
            Font = FONT,
            BackgroundTransparency = 1,
            AutoButtonColor = false,
            ZIndex = 83,
            Parent = Popup,
        })

        Theme(Close, "TextColor3", "SubText")
        Close.MouseButton1Click:Connect(CloseHotkeyPopup)

        local KeyButton = Create("TextButton", {
            Name = "KeyButton",
            Size = UDim2.new(1, -28, 0, 30),
            Position = UDim2.fromOffset(14, 43),
            Text = entry.Key and FormatKey(entry.Key) or "Click to bind",
            TextSize = 12,
            Font = FONT,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 82,
            Parent = Popup,
        })

        Theme(KeyButton, "BackgroundColor3", "Element")
        Theme(KeyButton, "TextColor3", "Accent")
        Corner(KeyButton, 3)
        Stroke(KeyButton)
        ActiveKeyButton = KeyButton

        local Status = MakeLabel(Popup, "Select a key for this control", 11, "SubText", {
            Position = UDim2.fromOffset(14, 78),
            Size = UDim2.new(1, -28, 0, 18),
            ZIndex = 82,
        })
        ActiveStatusLabel = Status

        KeyButton.MouseButton1Click:Connect(function()
            IsCapturingHotkey = true
            KeyButton.Text = "..."
            Status.Text = "Press any key (Esc to cancel)..."
        end)

        if entry.Kind == "Toggle" then
            MakeLabel(Popup, "Activation mode", 11, "SubText", {
                Position = UDim2.fromOffset(14, 103),
                Size = UDim2.new(1, -28, 0, 16),
                ZIndex = 82,
            })

            local function MakeModeButton(name, x, mode)
                local Btn = Create("TextButton", {
                    Size = UDim2.fromOffset(112, 27),
                    Position = UDim2.fromOffset(x, 123),
                    Text = name,
                    TextSize = 11,
                    Font = FONT,
                    AutoButtonColor = false,
                    BorderSizePixel = 0,
                    ZIndex = 82,
                    Parent = Popup,
                })

                Theme(Btn, "BackgroundColor3", "Element")
                Corner(Btn, 3)
                Stroke(Btn)

                local function Refresh()
                    Btn.TextColor3 = entry.Mode == mode
                        and CurrentTheme.Accent
                        or CurrentTheme.SubText
                end
                Refresh()
                OnTheme(Refresh)

                Btn.MouseButton1Click:Connect(function()
                    if entry.Mode == "Hold" and entry.Held then
                        entry.Held = false
                        entry.SetState(false, true, true)
                    end
                    entry.Mode = mode
                    Refresh()
                end)
            end

            MakeModeButton("Hold", 14, "Hold")
            MakeModeButton("Toggle", 144, "Toggle")
        end

        local Clear = Create("TextButton", {
            Size = UDim2.new(1, -28, 0, 25),
            Position = UDim2.new(0, 14, 1, -35),
            Text = "Clear binding",
            TextSize = 11,
            Font = FONT,
            AutoButtonColor = false,
            BorderSizePixel = 0,
            ZIndex = 82,
            Parent = Popup,
        })

        Theme(Clear, "BackgroundColor3", "Element")
        Theme(Clear, "TextColor3", "SubText")
        Corner(Clear, 3)

        Clear.MouseButton1Click:Connect(function()
            SetHotkey(entry, nil)
            KeyButton.Text = "Unbound"
            Status.Text = "Hotkey cleared"
        end)
    end

    Track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if Destroyed then
            return
        end

        if BindingTarget then
            if input.KeyCode == Enum.KeyCode.Escape then
                if IsCapturingHotkey then
                    IsCapturingHotkey = false
                    if ActiveKeyButton then
                        ActiveKeyButton.Text = BindingTarget.Key and FormatKey(BindingTarget.Key) or "Click to bind"
                    end
                    if ActiveStatusLabel then
                        ActiveStatusLabel.Text = "Capture cancelled"
                    end
                else
                    CloseHotkeyPopup()
                end
                return
            end

            if not IsCapturingHotkey then
                return
            end

            local key
            if input.KeyCode ~= Enum.KeyCode.Unknown then
                key = input.KeyCode
            elseif input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.MouseButton2
                or input.UserInputType == Enum.UserInputType.MouseButton3 then
                key = input.UserInputType
            end

            if not key then
                return
            end

            SetHotkey(BindingTarget, key)
            IsCapturingHotkey = false

            if ActiveKeyButton then
                ActiveKeyButton.Text = FormatKey(key)
            end
            if ActiveStatusLabel then
                ActiveStatusLabel.Text = "Bound to " .. FormatKey(key)
            end

            BindingTarget = nil
            task.defer(function()
                Library.Binding = false
            end)
            return
        end

        if Library.Binding or not ShouldFire(input, gameProcessed) then
            return
        end

        for _, entry in ipairs(Hotkeys) do
            if entry.Key and MatchesHotkey(entry.Key, input) and not entry.Held then
                entry.Held = true
                if entry.Kind == "Button" then
                    if entry.Callback then
                        pcall(entry.Callback)
                    end
                elseif entry.Kind == "Toggle" then
                    if entry.Mode == "Hold" then
                        entry.SetState(true, true, true)
                    else
                        entry.SetState(not entry.GetState(), true, true)
                    end
                end
            end
        end
    end))

    Track(UserInputService.InputEnded:Connect(function(input)
        if Destroyed then
            return
        end

        for _, entry in ipairs(Hotkeys) do
            if entry.Held and MatchesHotkey(entry.Key, input) then
                entry.Held = false
                if entry.Kind == "Toggle" and entry.Mode == "Hold" then
                    entry.SetState(false, true, true)
                end
            end
        end
    end))

    function Window:Destroy()
        if Destroyed then return end
        Destroyed = true
        CloseHotkeyPopup()
        Library.Binding = false
        for _, c in ipairs(Connections) do
            if c and c.Connected then c:Disconnect() end
        end
        table.clear(Connections)
        table.clear(Toasts)
        if Blur then Blur:Destroy() end
        if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
    end

    local Tabs = {}
    local ActiveTab = nil

    local function ApplySearch()
        local q = string.lower(SearchBox.Text)
        for _, t in ipairs(Tabs) do
            for _, child in ipairs(t.Page:GetChildren()) do
                if child:IsA("GuiObject") then
                    if q == "" then
                        child.Visible = true
                    else
                        local lbl = child:FindFirstChildWhichIsA("TextLabel")
                        child.Visible = lbl ~= nil and string.find(string.lower(lbl.Text), q, 1, true) ~= nil
                    end
                end
            end
        end
    end
    SearchBox:GetPropertyChangedSignal("Text"):Connect(ApplySearch)

    local function RefreshTabs()
        for _, t in ipairs(Tabs) do
            local active = (t == ActiveTab)
            Tween(t.Button, {
                TextColor3 = active and CurrentTheme.Accent or CurrentTheme.SubText,
                BackgroundTransparency = active and 0 or 1,
                BackgroundColor3 = CurrentTheme.Element
            }, 0.2)
            Tween(t.Stroke, { Transparency = active and 0 or 1 }, 0.2)
        end
    end
    OnTheme(RefreshTabs)

    local function SelectTab(tab)
        if ActiveTab == tab then return end
        ActiveTab = tab
        for _, t in ipairs(Tabs) do t.Page.Visible = false end
        tab.Page.Visible = true
        tab.Page.Position = UDim2.new(0, 8, 0, 16)
        Tween(tab.Page, { Position = UDim2.new(0, 8, 0, 8) }, 0.3)
        RefreshTabs()
    end

    function Window:CreateTab(name)
        local Tab = {}

        local Button = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, Text = name,
            TextColor3 = CurrentTheme.SubText, TextSize = 13, Font = FONT, AutoButtonColor = false,
            BackgroundColor3 = CurrentTheme.Element, BorderSizePixel = 0, ZIndex = 3, Parent = TabList
        })
        Corner(Button, 3)
        local ButtonStroke = Create("UIStroke", {
            Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = Button
        })
        Theme(ButtonStroke, "Color", "Stroke")

        local Page = Create("ScrollingFrame", {
            Size = UDim2.new(1, -16, 1, -16), Position = UDim2.new(0, 8, 0, 8), BackgroundTransparency = 1,
            BorderSizePixel = 0, Visible = false, ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 3, Parent = ContentFrame
        })
        Theme(Page, "ScrollBarImageColor3", "Accent")
        Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Page })
        Create("UIPadding", { PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 4), Parent = Page })

        local TabObj = { Button = Button, Page = Page, Stroke = ButtonStroke }
        table.insert(Tabs, TabObj)

        Button.MouseEnter:Connect(function()
            if ActiveTab ~= TabObj then Tween(Button, { TextColor3 = CurrentTheme.Text }, 0.15) end
        end)
        Button.MouseLeave:Connect(function()
            if ActiveTab ~= TabObj then Tween(Button, { TextColor3 = CurrentTheme.SubText }, 0.15) end
        end)
        Button.MouseButton1Click:Connect(function() SelectTab(TabObj) end)

        if not ActiveTab then
            ActiveTab = TabObj
            Page.Visible = true
            RefreshTabs()
        end

        function Tab:AddSection(text)
            local Sec = Create("Frame", { Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, Parent = Page })
            local Lbl = MakeLabel(Sec, tostring(text), 13, "Text", {
                Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X
            })
            local Line = Create("Frame", { BorderSizePixel = 0, Parent = Sec })
            Theme(Line, "BackgroundColor3", "Stroke")
            local function Fit()
                local w = Lbl.TextBounds.X + 8
                Line.Position = UDim2.new(0, w, 0.5, 0)
                Line.Size = UDim2.new(1, -w, 0, 1)
            end
            Lbl:GetPropertyChangedSignal("TextBounds"):Connect(Fit)
            Fit()
        end

        function Tab:AddDivider()
            local Div = Create("Frame", { Size = UDim2.new(1, 0, 0, 1), BorderSizePixel = 0, Parent = Page })
            Theme(Div, "BackgroundColor3", "Stroke")
        end

        function Tab:AddLabel(text)
            local Lbl = MakeLabel(Page, tostring(text), 13, "Text", { Size = UDim2.new(1, 0, 0, 22) })
            Create("UIPadding", { PaddingLeft = UDim.new(0, 2), Parent = Lbl })
            return { Set = function(newText) Lbl.Text = tostring(newText) end }
        end

        function Tab:AddButton(text, callback)
            local Row, RowStroke = MakeRow(Page, 28)
            local Hit = MakeHit(Row)

            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(1, 0, 1, 0),
                TextXAlignment = Enum.TextXAlignment.Center,
            })

            AddHover(Hit, Row, RowStroke)

            local Entry = {
                Kind = "Button",
                Name = text,
                Key = nil,
                Held = false,
                Callback = callback,
            }

            table.insert(Hotkeys, Entry)

            Hit.MouseButton1Click:Connect(function()
                Row.BackgroundColor3 = CurrentTheme.Accent
                Tween(Row, { BackgroundColor3 = CurrentTheme.Hover }, 0.35)

                if callback then
                    pcall(callback)
                end
            end)

            Hit.MouseButton2Click:Connect(function()
                OpenHotkeyPopup(Entry)
            end)

            return {
                GetKey = function()
                    return Entry.Key
                end,
                SetKey = function(key)
                    SetHotkey(Entry, key)
                end,
            }
        end

        function Tab:AddToggle(text, default, callback, flag)
            local Row, RowStroke = MakeRow(Page, 28)
            local Hit = MakeHit(Row)

            AddHover(Hit, Row, RowStroke)

            local Box = Create("Frame", {
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.new(0, 8, 0.5, -8),
                BorderSizePixel = 0,
                Parent = Row,
            })

            Theme(Box, "BackgroundColor3", "Main")
            Corner(Box, 3)

            local BoxStroke = Stroke(Box)

            local Fill = Create("Frame", {
                Size = UDim2.fromOffset(0, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                BorderSizePixel = 0,
                Parent = Box,
            })

            Theme(Fill, "BackgroundColor3", "Accent")
            Corner(Fill, 2)

            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(1, -40, 1, 0),
                Position = UDim2.new(0, 34, 0, 0),
            })

            local isOn = default == true
            local function Render(animate)
                local t = animate and 0.18 or 0
                local s = isOn and 8 or 0
                Tween(Fill, {
                    Size = UDim2.fromOffset(s, s),
                }, t)

                Tween(BoxStroke, {
                    Color = isOn and CurrentTheme.Accent or CurrentTheme.Stroke,
                }, t)
            end

            Render(false)
            OnTheme(function()
                Render(true)
            end)

            local function SetState(value, fire, notify)
                value = value == true
                if isOn == value then
                    return
                end
                isOn = value
                Render(true)

                if fire and callback then
                    pcall(callback, isOn)
                end

                if notify then
                    if isOn then
                        Library:Notify(text, "Enabled", 2, "success")
                    else
                        Library:Notify(text, "Disabled", 2, "warning")
                    end
                end
            end

            local Entry = {
                Kind = "Toggle",
                Name = text,
                Key = nil,
                Held = false,
                Mode = "Toggle",
                SetState = SetState,
                GetState = function()
                    return isOn
                end,
            }

            table.insert(Hotkeys, Entry)

            Hit.MouseButton1Click:Connect(function()
                SetState(not isOn, true, true)
            end)

            Hit.MouseButton2Click:Connect(function()
                OpenHotkeyPopup(Entry)
            end)

            local Control = {
                Set = function(value, fire)
                    SetState(value, fire == true, fire == true)
                end,
                Get = function()
                    return isOn
                end,
                GetKey = function()
                    return Entry.Key
                end,
                SetKey = function(key)
                    SetHotkey(Entry, key)
                end,
                GetMode = function()
                    return Entry.Mode
                end,
                SetMode = function(mode)
                    if mode ~= "Hold" and mode ~= "Toggle" then
                        return
                    end
                    if Entry.Mode == "Hold" and Entry.Held then
                        Entry.Held = false
                        SetState(false, true, true)
                    end
                    Entry.Mode = mode
                end,
            }

            if flag then
                Library.Flags[flag] = Control
            end

            return Control
        end

        function Tab:AddSlider(text, min, max, default, callback, flag)
            min = min or 0
            max = max or 100
            default = default or min
            if max < min then min, max = max, min end
            if max == min then max = min + 1 end
            default = math.clamp(default, min, max)

            local Row = MakeRow(Page, 42)
            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(1, -80, 0, 18), Position = UDim2.new(0, 8, 0, 5)
            })
            local ValueLabel = MakeLabel(Row, tostring(default), 12, "Accent", {
                Size = UDim2.new(0, 64, 0, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 5),
                TextXAlignment = Enum.TextXAlignment.Right
            })

            local Track = Create("Frame", {
                Size = UDim2.new(1, -16, 0, 4), Position = UDim2.new(0, 8, 0, 29), BorderSizePixel = 0, Parent = Row
            })
            Theme(Track, "BackgroundColor3", "Main")
            Corner(Track, 2)
            local Fill = Create("Frame", {
                Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BorderSizePixel = 0, Parent = Track
            })
            Theme(Fill, "BackgroundColor3", "Accent")
            Corner(Fill, 2)
            local Knob = Create("Frame", {
                Size = UDim2.fromOffset(8, 12), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new((default - min) / (max - min), 0, 0.5, 0), BorderSizePixel = 0, ZIndex = 2, Parent = Track
            })
            Theme(Knob, "BackgroundColor3", "Text")
            Corner(Knob, 2)

            local current = default
            local function SetRel(rel, fire)
                local value = math.floor(min + ((max - min) * rel) + 0.5)
                local snapped = (value - min) / (max - min)
                Tween(Fill, { Size = UDim2.new(snapped, 0, 1, 0) }, 0.08)
                Tween(Knob, { Position = UDim2.new(snapped, 0, 0.5, 0) }, 0.08)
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
                    Tween(Fill, { Size = UDim2.new(rel, 0, 1, 0) }, 0.15)
                    Tween(Knob, { Position = UDim2.new(rel, 0, 0.5, 0) }, 0.15)
                    ValueLabel.Text = tostring(value)
                    if fire and callback then callback(value) end
                end,
                Get = function() return current end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        function Tab:AddParagraph(title, content)
            local Row = MakeRow(Page, 0)
            Row.Size = UDim2.new(1, 0, 0, 0)
            Row.AutomaticSize = Enum.AutomaticSize.Y
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
                PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), Parent = Row
            })
            Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Row })
            MakeLabel(Row, tostring(title), 13, "Accent", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, LayoutOrder = 1
            })
            local Body = MakeLabel(Row, tostring(content), 12, "SubText", {
                Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true,
                TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2
            })
            return { Set = function(newContent) Body.Text = tostring(newContent) end }
        end

        function Tab:AddTextBox(text, default, callback, flag)
            local Row = MakeRow(Page, 54)
            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(1, -16, 0, 18), Position = UDim2.new(0, 8, 0, 4)
            })
            local BoxFrame = Create("Frame", {
                Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 8, 0, 24), BorderSizePixel = 0, Parent = Row
            })
            Theme(BoxFrame, "BackgroundColor3", "Main")
            Corner(BoxFrame, 3)
            local BoxStroke = Stroke(BoxFrame)
            local Box = Create("TextBox", {
                Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 6, 0, 0), BackgroundTransparency = 1,
                Text = default or "", PlaceholderText = "...", TextSize = 12, Font = FONT,
                TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = BoxFrame
            })
            Theme(Box, "TextColor3", "Text")
            Theme(Box, "PlaceholderColor3", "SubText")
            Box.Focused:Connect(function() Tween(BoxStroke, { Color = CurrentTheme.Accent }, 0.15) end)
            Box.FocusLost:Connect(function()
                Tween(BoxStroke, { Color = CurrentTheme.Stroke }, 0.15)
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
                Name = "ConsoleFrame", Size = UDim2.new(1, 0, 0, 220), BorderSizePixel = 0, ClipsDescendants = true, Parent = Page
            })
            Theme(Frame, "BackgroundColor3", "Element")
            Corner(Frame, 3)
            Stroke(Frame)

            MakeLabel(Frame, "console", 13, "Accent", {
                Size = UDim2.new(1, -16, 0, 24), Position = UDim2.new(0, 8, 0, 0)
            })

            local LogList = Create("ScrollingFrame", {
                Size = UDim2.new(1, -16, 1, -32), Position = UDim2.new(0, 8, 0, 24), BorderSizePixel = 0,
                ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0),
                ClipsDescendants = true, Parent = Frame
            })
            Theme(LogList, "BackgroundColor3", "Main")
            Theme(LogList, "ScrollBarImageColor3", "Accent")
            Corner(LogList, 3)
            Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = LogList })
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4),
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
                    Size = UDim2.new(1, -5, 0, 16), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
                    Text = "[" .. os.date("%H:%M:%S") .. "] [" .. level .. "] " .. tostring(message),
                    TextColor3 = colors[level] or CurrentTheme.Text, TextSize = 12, Font = FONT,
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

        local function BuildDropdown(text, optionCount)
            local Row, RowStroke = MakeRow(Page, 28)
            local Hit = MakeHit(Row, 28)
            AddHover(Hit, Row, RowStroke)

            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(0.5, -8, 0, 28), Position = UDim2.new(0, 8, 0, 0)
            })
            local ValueLabel = MakeLabel(Row, "", 12, "Accent", {
                Size = UDim2.new(0.5, -30, 0, 28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -26, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd
            })
            local Arrow = MakeLabel(Row, "+", 13, "SubText", {
                Size = UDim2.fromOffset(16, 28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0),
                TextXAlignment = Enum.TextXAlignment.Center
            })

            local List = Create("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, -32), Position = UDim2.new(0, 0, 0, 30), BackgroundTransparency = 1,
                BorderSizePixel = 0, ScrollBarThickness = 2, AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0), Parent = Row
            })
            Theme(List, "ScrollBarImageColor3", "Accent")
            Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = List })
            Create("UIPadding", {
                PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5), Parent = List
            })

            local isOpen = false
            local function SetOpenState(open)
                isOpen = open
                local h = open and (32 + math.clamp(optionCount * 26 + 6, 20, 150)) or 28
                Tween(Row, { Size = UDim2.new(1, 0, 0, h) }, 0.25)
                Arrow.Text = open and "-" or "+"
            end
            Hit.MouseButton1Click:Connect(function() SetOpenState(not isOpen) end)

            return List, ValueLabel, SetOpenState
        end

        local function MakeOption(list, option, alignLeft)
            local Btn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 0, Text = option, TextSize = 12, Font = FONT,
                TextXAlignment = alignLeft and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
                AutoButtonColor = false, BorderSizePixel = 0, Parent = list
            })
            Theme(Btn, "BackgroundColor3", "Main")
            Corner(Btn, 3)
            if alignLeft then Create("UIPadding", { PaddingLeft = UDim.new(0, 8), Parent = Btn }) end
            Btn.MouseEnter:Connect(function() Tween(Btn, { BackgroundColor3 = CurrentTheme.Hover }, 0.1) end)
            Btn.MouseLeave:Connect(function() Tween(Btn, { BackgroundColor3 = CurrentTheme.Main }, 0.1) end)
            return Btn
        end

        function Tab:AddDropdown(text, options, default, callback, flag)
            local List, ValueLabel, SetOpenState = BuildDropdown(text, #options)
            ValueLabel.Text = tostring(default or "select")
            local buttons = {}
            local selected = default

            local function Refresh()
                for opt, b in pairs(buttons) do
                    Tween(b, { TextColor3 = (opt == selected) and CurrentTheme.Accent or CurrentTheme.Text }, 0.15)
                end
            end
            OnTheme(Refresh)

            for _, option in ipairs(options) do
                local Btn = MakeOption(List, option, false)
                buttons[option] = Btn
                Btn.MouseButton1Click:Connect(function()
                    selected = option
                    ValueLabel.Text = option
                    Refresh()
                    SetOpenState(false)
                    if callback then callback(option) end
                end)
            end
            for opt, b in pairs(buttons) do
                b.TextColor3 = (opt == selected) and CurrentTheme.Accent or CurrentTheme.Text
            end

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

        function Tab:AddMultiDropdown(text, options, default, callback, flag)
            local List, ValueLabel = BuildDropdown(text, #options)
            local selectedOptions = {}
            if default then for _, d in ipairs(default) do selectedOptions[d] = true end end

            local function ToArray()
                local array = {}
                for _, o in ipairs(options) do if selectedOptions[o] then table.insert(array, o) end end
                return array
            end

            local function UpdateText()
                local n = #ToArray()
                ValueLabel.Text = n > 0 and (n .. " selected") or "none"
            end
            UpdateText()

            local checks = {}
            local function RefreshChecks()
                for opt, c in pairs(checks) do
                    Tween(c, { BackgroundColor3 = selectedOptions[opt] and CurrentTheme.Accent or CurrentTheme.Element }, 0.12)
                end
            end
            OnTheme(RefreshChecks)

            for _, option in ipairs(options) do
                local Btn = MakeOption(List, option, true)
                Theme(Btn, "TextColor3", "Text")
                local Check = Create("Frame", {
                    Size = UDim2.fromOffset(10, 10), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0),
                    BackgroundColor3 = selectedOptions[option] and CurrentTheme.Accent or CurrentTheme.Element,
                    BorderSizePixel = 0, Parent = Btn
                })
                Corner(Check, 2)
                Stroke(Check)
                checks[option] = Check
                Btn.MouseButton1Click:Connect(function()
                    selectedOptions[option] = not selectedOptions[option]
                    RefreshChecks()
                    UpdateText()
                    if callback then callback(ToArray()) end
                end)
            end

            local Control = {
                Get = function() return ToArray() end,
                Set = function(array, fire)
                    selectedOptions = {}
                    if type(array) == "table" then for _, d in ipairs(array) do selectedOptions[d] = true end end
                    RefreshChecks()
                    UpdateText()
                    if fire and callback then callback(ToArray()) end
                end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        function Tab:AddKeybind(text, defaultKey, callback, onChanged, flag)
            defaultKey = defaultKey or Enum.KeyCode.RightShift
            local Row, RowStroke = MakeRow(Page, 28)
            local Hit = MakeHit(Row)
            AddHover(Hit, Row, RowStroke)
            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(1, -110, 1, 0), Position = UDim2.new(0, 8, 0, 0)
            })
            local Pill = Create("TextLabel", {
                Size = UDim2.fromOffset(88, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0),
                Text = FormatKey(defaultKey), TextSize = 11, Font = FONT, BorderSizePixel = 0, Parent = Row
            })
            Theme(Pill, "BackgroundColor3", "Main")
            Theme(Pill, "TextColor3", "Accent")
            Corner(Pill, 3)
            local PillStroke = Stroke(Pill)

            local isBinding = false
            local currentKey = defaultKey
            Hit.MouseButton1Click:Connect(function()
                if isBinding then return end
                isBinding = true
                Library.Binding = true
                Pill.Text = "..."
                Tween(PillStroke, { Color = CurrentTheme.Accent }, 0.15)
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
                    Tween(PillStroke, { Color = CurrentTheme.Stroke }, 0.15)
                    task.defer(function() Library.Binding = false end)
                    if onChanged then onChanged(currentKey) end
                    return
                end
                if Library.Binding then return end
                if ((input.KeyCode == currentKey) or (input.UserInputType == currentKey)) and ShouldFire(input, gameProcessed) then
                    if callback then callback() end
                end
            end))

            local Control = {
                Get = function() return currentKey end,
                Set = function(key)
                    if not key then return end
                    currentKey = key
                    Pill.Text = FormatKey(key)
                    if onChanged then onChanged(key) end
                end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        function Tab:AddColorPicker(text, defaultColor, callback, flag)
            defaultColor = defaultColor or Color3.fromRGB(255, 255, 255)
            local Row, RowStroke = MakeRow(Page, 28)
            local Hit = MakeHit(Row, 28)
            AddHover(Hit, Row, RowStroke)
            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(1, -50, 0, 28), Position = UDim2.new(0, 8, 0, 0)
            })
            local Swatch = Create("Frame", {
                Size = UDim2.fromOffset(20, 14), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 7),
                BackgroundColor3 = defaultColor, BorderSizePixel = 0, Parent = Row
            })
            Corner(Swatch, 3)
            Stroke(Swatch)

            local R, G, B = math.floor(defaultColor.R * 255 + 0.5), math.floor(defaultColor.G * 255 + 0.5), math.floor(defaultColor.B * 255 + 0.5)
            local sliders = {}

            local function Apply(fire)
                local c = Color3.fromRGB(R, G, B)
                Swatch.BackgroundColor3 = c
                if fire and callback then callback(c) end
            end

            local Expand = Create("Frame", {
                Size = UDim2.new(1, -16, 0, 66), Position = UDim2.new(0, 8, 0, 34), BackgroundTransparency = 1, Parent = Row
            })
            local function RGBSlider(name, value, y, color)
                local Slider = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 18), Position = UDim2.new(0, 0, 0, y), ClipsDescendants = true,
                    BorderSizePixel = 0, Parent = Expand
                })
                Theme(Slider, "BackgroundColor3", "Main")
                Corner(Slider, 3)
                local Fill = Create("Frame", {
                    Size = UDim2.new(value / 255, 0, 1, 0), BackgroundColor3 = color, BackgroundTransparency = 0.35,
                    BorderSizePixel = 0, Parent = Slider
                })
                local Txt = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = name .. " " .. value,
                    TextColor3 = Color3.new(1, 1, 1), TextSize = 11, Font = FONT, ZIndex = 2, Parent = Slider
                })
                MakeDraggable(Slider, Slider, function(rel)
                    local v = math.floor(rel * 255 + 0.5)
                    Fill.Size = UDim2.new(rel, 0, 1, 0)
                    Txt.Text = name .. " " .. v
                    if name == "R" then R = v elseif name == "G" then G = v else B = v end
                    Apply(true)
                end)
                sliders[name] = function(v)
                    Fill.Size = UDim2.new(v / 255, 0, 1, 0)
                    Txt.Text = name .. " " .. v
                end
            end
            RGBSlider("R", R, 0, Color3.fromRGB(235, 60, 60))
            RGBSlider("G", G, 24, Color3.fromRGB(60, 200, 90))
            RGBSlider("B", B, 48, Color3.fromRGB(70, 110, 255))

            local isOpen = false
            Hit.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                Tween(Row, { Size = UDim2.new(1, 0, 0, isOpen and 108 or 28) }, 0.25)
            end)

            local Control = {
                Get = function() return Color3.fromRGB(R, G, B) end,
                Set = function(color, fire)
                    if typeof(color) ~= "Color3" then return end
                    R, G, B = math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5)
                    sliders.R(R)
                    sliders.G(G)
                    sliders.B(B)
                    Apply(fire)
                end
            }
            if flag then Library.Flags[flag] = Control end
            return Control
        end

        function Tab:AddProgressBar(text, defaultPercent)
            defaultPercent = math.clamp(tonumber(defaultPercent) or 0, 0, 100)
            local Row = MakeRow(Page, 42)
            MakeLabel(Row, text, 13, "Text", {
                Size = UDim2.new(1, -80, 0, 18), Position = UDim2.new(0, 8, 0, 5)
            })
            local Percent = MakeLabel(Row, defaultPercent .. "%", 12, "Accent", {
                Size = UDim2.new(0, 64, 0, 18), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 5),
                TextXAlignment = Enum.TextXAlignment.Right
            })
            local Track = Create("Frame", {
                Size = UDim2.new(1, -16, 0, 4), Position = UDim2.new(0, 8, 0, 29), BorderSizePixel = 0, Parent = Row
            })
            Theme(Track, "BackgroundColor3", "Main")
            Corner(Track, 2)
            local Fill = Create("Frame", { Size = UDim2.new(defaultPercent / 100, 0, 1, 0), BorderSizePixel = 0, Parent = Track })
            Theme(Fill, "BackgroundColor3", "Accent")
            Corner(Fill, 2)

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

    local SETTINGS_FILE = "Voltrix_Settings.json"
    local CONFIG_FOLDER = "Voltrix_Configs"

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
            if ok then data[flag] = EncodeValue(value) end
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
            if control then pcall(control.Set, DecodeValue(value), true) end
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

    function Window:CreateSettingsTab(tabName)
        local defaultBlur = (config.Blur == true) and (config.BlurSize or 10) or 0
        local defaultTheme = CurrentThemeName
        for k, v in pairs(LoadSettings()) do Settings[k] = v end

        if not Themes[Settings.Theme or ""] then Settings.Theme = CurrentThemeName end
        Settings.Transparency = tonumber(Settings.Transparency) or 0
        Settings.Blur = tonumber(Settings.Blur) or defaultBlur
        Settings.Scale = tonumber(Settings.Scale) or 100
        if Settings.Snow == nil then Settings.Snow = SnowOn end
        if Settings.Lights == nil then Settings.Lights = LightsOn end
        if Settings.Stats == nil then Settings.Stats = StatsOn end
        if Settings.Notifications == nil then Settings.Notifications = true end

        Window:SetTheme(Settings.Theme)
        if type(Settings.Accent) == "table" and #Settings.Accent == 3 then
            Window:SetAccent(Color3.fromRGB(Settings.Accent[1], Settings.Accent[2], Settings.Accent[3]))
        end
        Window:SetTransparency(Settings.Transparency)
        if Settings.Blur > 0 or Blur then Window:SetBlur(Settings.Blur) end
        Window:SetScale(Settings.Scale / 100)
        Window:SetSnow(Settings.Snow)
        Window:SetLights(Settings.Lights)
        Window:SetStats(Settings.Stats)
        Library.NotificationsEnabled = Settings.Notifications
        local savedKey = ResolveSavedKey(Settings.ToggleKey)
        if savedKey then toggleKey = savedKey end

        local Tab = Window:CreateTab(tabName or "Settings")

        Tab:AddSection("Theme")
        local AccentPicker
        local ThemeDD = Tab:AddDropdown("Theme", ThemeOrder, CurrentThemeName, function(name)
            Window:SetTheme(name)
            Settings.Theme = name
            Settings.Accent = nil
            SaveSettings()
            if AccentPicker then AccentPicker.Set(CurrentTheme.Accent, false) end
        end)
        AccentPicker = Tab:AddColorPicker("Accent", CurrentTheme.Accent, function(color)
            Window:SetAccent(color)
            Settings.Accent = {
                math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5)
            }
            SaveSettings()
        end)

        Tab:AddSection("Atmosphere")
        Tab:AddToggle("Snow", Settings.Snow, function(v)
            Window:SetSnow(v)
            Settings.Snow = v
            SaveSettings()
        end)
        Tab:AddToggle("Lights", Settings.Lights, function(v)
            Window:SetLights(v)
            Settings.Lights = v
            SaveSettings()
        end)

        Tab:AddSection("Window")
        local TransSlider = Tab:AddSlider("Transparency", 0, 60, Settings.Transparency, function(v)
            Window:SetTransparency(v)
            Settings.Transparency = v
            SaveSettings()
        end)
        local BlurSlider = Tab:AddSlider("Background blur", 0, 40, Settings.Blur, function(v)
            Window:SetBlur(v)
            Settings.Blur = v
            SaveSettings()
        end)
        local ScaleSlider = Tab:AddSlider("UI scale (%)", 70, 130, Settings.Scale, function(v)
            Window:SetScale(v / 100)
            Settings.Scale = v
            SaveSettings()
        end)
        Tab:AddToggle("Show stats", Settings.Stats, function(v)
            Window:SetStats(v)
            Settings.Stats = v
            SaveSettings()
        end)
        Tab:AddToggle("Notifications", Settings.Notifications, function(v)
            Library.NotificationsEnabled = v
            Settings.Notifications = v
            SaveSettings()
        end)

        Tab:AddSection("Controls")
        Tab:AddKeybind("Toggle menu", toggleKey, nil, function(key)
            Window:SetToggleKey(key)
            Settings.ToggleKey = { Type = (tostring(key.EnumType):gsub("^Enum%.", "")), Name = key.Name }
            SaveSettings()
        end)

        Tab:AddSection("Configs")
        local cfgName = "default"
        Tab:AddTextBox("Config name", "default", function(text) cfgName = text end)
        Tab:AddButton("Save config", function()
            local ok, err = Window:SaveConfig(cfgName)
            Library:Notify(ok and "Config saved" or "Save failed", ok and CleanName(cfgName) or tostring(err), 3, ok and "success" or "error")
        end)
        Tab:AddButton("Load config", function()
            local ok, err = Window:LoadConfig(cfgName)
            Library:Notify(ok and "Config loaded" or "Load failed", ok and CleanName(cfgName) or tostring(err), 3, ok and "success" or "error")
        end)

        Tab:AddSection("Misc")
        Tab:AddButton("Reset appearance", function()
            Window:SetTheme(defaultTheme)
            Window:SetTransparency(0)
            Window:SetBlur(defaultBlur)
            Window:SetScale(1)
            ThemeDD.Set(defaultTheme)
            AccentPicker.Set(CurrentTheme.Accent, false)
            TransSlider.Set(0)
            BlurSlider.Set(defaultBlur)
            ScaleSlider.Set(100)
            Settings.Theme, Settings.Accent = defaultTheme, nil
            Settings.Transparency, Settings.Blur, Settings.Scale = 0, defaultBlur, 100
            SaveSettings()
            Library:Notify("Appearance reset", "Default look restored", 3, "success")
        end)
        Tab:AddButton("Unload UI", function() Window:Destroy() end)

        return Tab
    end

    if config.MobileButton ~= false and UserInputService.TouchEnabled then
        local Mobile = Create("TextButton", {
            Size = UDim2.fromOffset(40, 40), Position = UDim2.new(0, 14, 0.5, -20), Text = string.upper(string.sub(tostring(titleText or "U"), 1, 1)),
            TextSize = 16, Font = FONT, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0, Parent = ScreenGui
        })
        Theme(Mobile, "BackgroundColor3", "Accent")
        Corner(Mobile, 4)
        Mobile.MouseButton1Click:Connect(function()
            if Ready then SetOpen(not IsOpen) end
        end)
    end

    toggleKey = toggleKey or Enum.KeyCode.RightShift
    Track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if Destroyed or not Ready or Library.Binding then return end
        if input.KeyCode == toggleKey or input.UserInputType == toggleKey then
            if ShouldFire(input, gameProcessed) then
                SetOpen(not IsOpen)
            end
        end
    end))
    CloseBtn.MouseButton1Click:Connect(function() Window:Destroy() end)

    return Window
end

return Library
