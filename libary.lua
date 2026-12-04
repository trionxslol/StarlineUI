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
    CreateCorner(Ring, 40)
    
    local Stroke = Create("UIStroke", { Thickness = 4, Color = CurrentTheme.Accent, Parent = Ring })
    Create("UIGradient", {
        Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.8), NumberSequenceKeypoint.new(1, 1)}),
        Parent = Stroke
    })

    local Text = Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 1, 10),
        BackgroundTransparency = 1, Text = "LOADING", TextColor3 = CurrentTheme.Accent,
        TextSize = 12, Font = Enum.Font.GothamBold, Parent = LoadContainer
    })

    local spinning = true
    task.spawn(function()
        while spinning and Ring.Parent do
            Ring.Rotation = Ring.Rotation + 6
            RunService.RenderStepped:Wait()
        end
    end)

    TweenService:Create(Text, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {TextTransparency = 0.5}):Play()

    task.delay(1.5, function()
        spinning = false
        local fadeOut = TweenService:Create(LoadContainer, TweenInfo.new(0.4), {BackgroundTransparency = 1})
        TweenService:Create(Ring, TweenInfo.new(0.4), {Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, 0, 0.5, 0)}):Play()
        TweenService:Create(Stroke, TweenInfo.new(0.4), {Transparency = 1}):Play()
        TweenService:Create(Text, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
        fadeOut.Completed:Connect(function() LoadContainer:Destroy() end)
    end)
end

-- // FIXED: Notification System (Perfect Anchoring)
local ActiveNotifs = {}
local function UpdateNotifPositions()
    local count = 0
    for i = #ActiveNotifs, 1, -1 do
        local notif = ActiveNotifs[i]
        if notif and notif.Parent then
            -- AnchorPoint 1,1 means it anchors to bottom-right. Stacking goes up.
            local targetPos = UDim2.new(1, -20, 1, -20 - (count * 75))
            TweenService:Create(notif, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = targetPos}):Play()
            count = count + 1
        else
            table.remove(ActiveNotifs, i)
        end
    end
end

function Library:Notify(title, content, duration)
    duration = duration or 3
    local NotifFrame = Create("Frame", {
        Size = UDim2.new(0, 250, 0, 65), 
        Position = UDim2.new(1, 300, 1, -20), -- Start off-screen right
        AnchorPoint = Vector2.new(1, 1),     -- Anchor bottom-right
        BackgroundColor3 = CurrentTheme.Main, BorderSizePixel = 0, Parent = ScreenGui
    })
    CreateCorner(NotifFrame, 8)
    local Stroke = CreateStroke(NotifFrame, CurrentTheme.Stroke)
    
    local Accent = Create("Frame", { Size = UDim2.new(0, 3, 1, 0), BackgroundColor3 = CurrentTheme.Accent, BorderSizePixel = 0, Parent = NotifFrame })
    CreateCorner(Accent, 6)
    
    local TitleTxt = Create("TextLabel", { Size = UDim2.new(1, -15, 0, 20), Position = UDim2.new(0, 10, 0, 8), BackgroundTransparency = 1, Text = title, TextColor3 = CurrentTheme.Text, TextSize = 15, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = NotifFrame })
    local ContentTxt = Create("TextLabel", { Size = UDim2.new(1, -15, 1, -30), Position = UDim2.new(0, 10, 0, 30), BackgroundTransparency = 1, Text = content, TextColor3 = CurrentTheme.SubText, TextSize = 13, Font = Enum.Font.Gotham, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, Parent = NotifFrame })
    
    RegisterThemeElement(NotifFrame, "Frame", "Main")
    RegisterThemeElement(Stroke, "Stroke", "Stroke")
    RegisterThemeElement(Accent, "Accent", "Accent")
    RegisterThemeElement(TitleTxt, "Text", "Text")
    RegisterThemeElement(ContentTxt, "Text", "SubText")

    table.insert(ActiveNotifs, NotifFrame)
    UpdateNotifPositions()

    task.delay(duration, function()
        local fadeOut = TweenService:Create(NotifFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = UDim2.new(1, 300, 1, -20), BackgroundTransparency = 1})
        fadeOut:Play()
        fadeOut.Completed:Connect(function() NotifFrame:Destroy(); UpdateNotifPositions() end)
    end)
end


-- // Main Window Creation
function Library:CreateWindow(titleText, toggleKey)
    local Window = {}
    local WindowConnections = {}
    local IsDestroyed = false
    PlayLocalLoadingAnimation()

    local MainFrame = Create("Frame", {
        Name = "MainFrame", Size = UDim2.new(0, 0, 0, 0), Position = UDim2.new(0.5, -325, 0.5, -225),
        BackgroundColor3 = CurrentTheme.Main, BorderSizePixel = 0, ClipsDescendants = true, Parent = ScreenGui
    })
    CreateCorner(MainFrame, 12)
    local MainStroke = CreateStroke(MainFrame, CurrentTheme.Stroke)
    RegisterThemeElement(MainFrame, "Frame", "Main")
    RegisterThemeElement(MainStroke, "Stroke", "Stroke")

    task.delay(1.5, function()
        TweenService:Create(MainFrame, TweenInfo.new(0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.new(0, 650, 0, 450) }):Play()
    end)

    local Sidebar = Create("Frame", {
        Name = "Sidebar", Size = UDim2.new(0, 160, 1, 0), BackgroundColor3 = CurrentTheme.Sidebar, BorderSizePixel = 0, Parent = MainFrame
    })
    CreateCorner(Sidebar, 12)
    RegisterThemeElement(Sidebar, "Frame", "Sidebar")

    local ProfileContainer = Create("Frame", { Size = UDim2.new(1, 0, 0, 85), Position = UDim2.new(0, 0, 1, -90), BackgroundTransparency = 1, Parent = Sidebar })
    local Avatar = Create("ImageLabel", { Size = UDim2.new(0, 42, 0, 42), Position = UDim2.new(0.5, -21, 0, 0), BackgroundColor3 = CurrentTheme.Element, Image = "rbxthumb://type=AvatarHeadShot&id=".. LocalPlayer.UserId .."&w=48&h=48", Parent = ProfileContainer })
    CreateCorner(Avatar, 21)
    local UserStroke = CreateStroke(Avatar, CurrentTheme.Accent)
    local UserTxt = Create("TextLabel", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, 48), BackgroundTransparency = 1, Text = LocalPlayer.Name, TextColor3 = CurrentTheme.Text, TextSize = 14, Font = Enum.Font.GothamBold, Parent = ProfileContainer })
    
    RegisterThemeElement(Avatar, "Frame", "Element")
    RegisterThemeElement(UserStroke, "Stroke", "Accent")
    RegisterThemeElement(UserTxt, "Text", "Text")

    local TabList = Create("ScrollingFrame", {
        Name = "TabList", Size = UDim2.new(1, 0, 1, -105), Position = UDim2.new(0, 0, 0, 10), 
        BackgroundTransparency = 1, ScrollBarThickness = 2, ScrollBarImageColor3 = CurrentTheme.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), Parent = Sidebar
    })
    Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabList })
    Create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = TabList })
    RegisterThemeElement(TabList, "Accent", "Accent")

    local Title = Create("TextLabel", {
        Name = "Title", Size = UDim2.new(1, -200, 0, 60), Position = UDim2.new(0, 170, 0, 0),
        BackgroundTransparency = 1, Text = titleText or "UI NAME", TextColor3 = CurrentTheme.Text, TextSize = 32, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = MainFrame
    })
    RegisterThemeElement(Title, "Text", "Text")

    local CloseBtn = Create("TextButton", {
        Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(1, -45, 0, 15), BackgroundColor3 = CurrentTheme.Element,
        Text = "X", TextColor3 = Color3.fromRGB(255, 100, 100), TextSize = 16, Font = Enum.Font.GothamBold, Parent = MainFrame
    })
    CreateCorner(CloseBtn, 6)
    RegisterThemeElement(CloseBtn, "Frame", "Element")
    AddClickAnimation(CloseBtn)
    
    CloseBtn.MouseEnter:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 100, 100), TextColor3 = Color3.fromRGB(255, 255, 255)}):Play() end)
    CloseBtn.MouseLeave:Connect(function() TweenService:Create(CloseBtn, TweenInfo.new(0.2), {BackgroundColor3 = CurrentTheme.Element, TextColor3 = Color3.fromRGB(255, 100, 100)}):Play() end)

    local ContentContainer = Create("Frame", {
        Name = "ContentContainer", Size = UDim2.new(1, -180, 1, -80), Position = UDim2.new(0, 170, 0, 60),
        BackgroundTransparency = 1, ClipsDescendants = true, Parent = MainFrame
    })

    -- // Draggable Window
    local dragging, dragInput, dragStart, startPos
    local function updateDrag(input)
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
    Title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = MainFrame.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    Title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input) if input == dragInput and dragging then updateDrag(input) end end)

    function Window:SetTheme(themeName)
        if not Themes[themeName] then return end
        CurrentTheme = Themes[themeName]
        for _, obj in pairs(ThemeElements.Frames) do if obj.Inst and obj.Inst.Parent then TweenService:Create(obj.Inst, TweenInfo.new(0.3), {BackgroundColor3 = CurrentTheme[obj.Key]}):Play() end end
        for _, obj in pairs(ThemeElements.Texts) do if obj.Inst and obj.Inst.Parent then TweenService:Create(obj.Inst, TweenInfo.new(0.3), {TextColor3 = CurrentTheme[obj.Key]}):Play() end end
        for _, obj in pairs(ThemeElements.Accents) do if obj.Inst and obj.Inst.Parent then TweenService:Create(obj.Inst, TweenInfo.new(0.3), {BackgroundColor3 = CurrentTheme[obj.Key]}):Play() end end
        for _, obj in pairs(ThemeElements.Strokes) do if obj.Inst and obj.Inst.Parent then TweenService:Create(obj.Inst, TweenInfo.new(0.3), {Color = CurrentTheme[obj.Key]}):Play() end end
    end
    
    function Window:SetTransparency(amount)
        local trans = math.clamp(tonumber(amount) or 0, 0, 100) / 100
        TweenService:Create(MainFrame, TweenInfo.new(0.2), {BackgroundTransparency = trans}):Play()
        TweenService:Create(Sidebar, TweenInfo.new(0.2), {BackgroundTransparency = trans}):Play()
        for _, obj in pairs(ThemeElements.Frames) do if obj.Inst and obj.Inst.Parent then TweenService:Create(obj.Inst, TweenInfo.new(0.2), {BackgroundTransparency = trans}):Play() end end
        for _, obj in pairs(ThemeElements.Strokes) do if obj.Inst and obj.Inst.Parent then TweenService:Create(obj.Inst, TweenInfo.new(0.2), {Transparency = trans}):Play() end end
    end

    local ActiveTab = nil
    local KeybindConnections = {}
    
    function Window:CreateTab(name)
        local Tab = {}
        
        local TabButton = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element,
            Text = "  " .. name, TextColor3 = CurrentTheme.SubText, TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, Parent = TabList
        })
        CreateCorner(TabButton, 6)
        RegisterThemeElement(TabButton, "Frame", "Element")
        RegisterThemeElement(TabButton, "Text", "SubText")
        AddClickAnimation(TabButton)

        TabButton.MouseEnter:Connect(function()
            if TabButton.BackgroundColor3 ~= CurrentTheme.Main then TweenService:Create(TabButton, TweenInfo.new(0.2), {BackgroundColor3 = CurrentTheme.Stroke}):Play() end
        end)
        TabButton.MouseLeave:Connect(function()
            if TabButton.BackgroundColor3 ~= CurrentTheme.Main then TweenService:Create(TabButton, TweenInfo.new(0.2), {BackgroundColor3 = CurrentTheme.Element}):Play() end
        end)

        local TabPage = Create("ScrollingFrame", {
            Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false,
            ScrollBarThickness = 3, ScrollBarImageColor3 = CurrentTheme.Accent,
            AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(0, 0, 0, 0), Parent = ContentContainer
        })
        Create("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabPage })
        RegisterThemeElement(TabPage, "Accent", "Accent")

        TabButton.MouseButton1Click:Connect(function()
            for _, page in pairs(ContentContainer:GetChildren()) do if page:IsA("ScrollingFrame") then page.Visible = false end end
            for _, btn in pairs(TabList:GetChildren()) do 
                if btn:IsA("TextButton") then 
                    btn.BackgroundColor3 = CurrentTheme.Element
                    btn.TextColor3 = CurrentTheme.SubText
                end 
            end
            
            -- NEW: Tab Switch Animation
            TabPage.Visible = true
            TabPage.Position = UDim2.new(0, 0, 0, 15)
            TabPage.BackgroundTransparency = 1
            TweenService:Create(TabPage, TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(0, 0, 0, 0)}):Play()
            
            TabButton.BackgroundColor3 = CurrentTheme.Main
            TabButton.TextColor3 = CurrentTheme.Accent
        end)

        if not ActiveTab then 
            ActiveTab = TabButton
            TabButton.BackgroundColor3 = CurrentTheme.Main
            TabButton.TextColor3 = CurrentTheme.Accent
            TabPage.Visible = true 
        end

        function Tab:AddSection(text)
            Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 25), BackgroundTransparency = 1, Text = text,
                TextColor3 = CurrentTheme.Accent, TextSize = 13, Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left, Parent = TabPage
            })
        end

        function Tab:AddDivider()
            local Div = Create("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = CurrentTheme.Stroke, BorderSizePixel = 0, Parent = TabPage})
            RegisterThemeElement(Div, "Frame", "Stroke")
        end

        function Tab:AddLabel(text)
            local Label = Create("TextLabel", {
                Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = CurrentTheme.Element,
                Text = "  " .. text, TextColor3 = CurrentTheme.Text, TextSize = 14,
                Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Parent = TabPage
            })
            CreateCorner(Label, 6)
            RegisterThemeElement(Label, "Frame", "Element")
            RegisterThemeElement(Label, "Text", "Text")
        end

        function Tab:AddButton(text, callback)
            local Button = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element,
                Text = text, TextColor3 = CurrentTheme.Text, TextSize = 14,
                Font = Enum.Font.Gotham, Parent = TabPage
            })
            CreateCorner(Button, 6)
            local Stroke = CreateStroke(Button, CurrentTheme.Stroke)
            RegisterThemeElement(Button, "Frame", "Element")
            RegisterThemeElement(Button, "Text", "Text")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")
            AddClickAnimation(Button)
            
            Button.MouseEnter:Connect(function() TweenService:Create(Button, TweenInfo.new(0.2), {BackgroundColor3 = CurrentTheme.Accent}):Play(); TweenService:Create(Button, TweenInfo.new(0.2), {TextColor3 = CurrentTheme.Main}):Play() end)
            Button.MouseLeave:Connect(function() TweenService:Create(Button, TweenInfo.new(0.2), {BackgroundColor3 = CurrentTheme.Element}):Play(); TweenService:Create(Button, TweenInfo.new(0.2), {TextColor3 = CurrentTheme.Text}):Play() end)
            Button.MouseButton1Click:Connect(function() if callback then callback() end end)
        end

        function Tab:AddToggle(text, default, callback)
            local Toggle = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element,
                Text = "  " .. text, TextColor3 = CurrentTheme.Text, TextSize = 14,
                Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Parent = TabPage
            })
            CreateCorner(Toggle, 6)
            local Stroke = CreateStroke(Toggle, CurrentTheme.Stroke)
            RegisterThemeElement(Toggle, "Frame", "Element")
            RegisterThemeElement(Toggle, "Text", "Text")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")
            AddClickAnimation(Toggle)
            
            local isOn = default or false
            local ToggleBG = Create("Frame", { Size = UDim2.new(0, 36, 0, 20), Position = UDim2.new(1, -45, 0.5, -10), BackgroundColor3 = isOn and CurrentTheme.Accent or CurrentTheme.Sidebar, Parent = Toggle })
            CreateCorner(ToggleBG, 10)
            
            local Knob = Create("Frame", { Size = UDim2.new(0, 16, 0, 16), Position = isOn and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8), BackgroundColor3 = Color3.fromRGB(255, 255, 255), Parent = ToggleBG })
            CreateCorner(Knob, 8)

            Toggle.MouseButton1Click:Connect(function()
                isOn = not isOn
                TweenService:Create(ToggleBG, TweenInfo.new(0.2), {BackgroundColor3 = isOn and CurrentTheme.Accent or CurrentTheme.Sidebar}):Play()
                TweenService:Create(Knob, TweenInfo.new(0.2, Enum.EasingStyle.Quart), {Position = isOn and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)}):Play()
                if callback then callback(isOn) end
            end)
        end

        function Tab:AddSlider(text, min, max, default, callback)
            min = min or 0; max = max or 100; default = default or min
            if max < min then min, max = max, min end
            if max == min then max = min + 1 end
            default = math.clamp(default, min, max)
            local SliderContainer = Create("Frame", { Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element, Parent = TabPage })
            CreateCorner(SliderContainer, 6)
            local Stroke = CreateStroke(SliderContainer, CurrentTheme.Stroke)
            RegisterThemeElement(SliderContainer, "Frame", "Element")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")

            local Fill = Create("Frame", { Size = UDim2.new((default - min) / (max - min), 0, 1, 0), BackgroundColor3 = CurrentTheme.Accent, BorderSizePixel = 0, Parent = SliderContainer })
            CreateCorner(Fill, 6)
            RegisterThemeElement(Fill, "Frame", "Accent")


            local TextLabel = Create("TextLabel", {
                Size = UDim2.new(1, -10, 1, 0),
                Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = text .. ": " .. tostring(default),
                TextColor3 = Color3.fromRGB(255, 255, 255),
                TextSize = 15,
                TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
                TextStrokeTransparency = 0.35,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                ZIndex = 2,
                Parent = SliderContainer
            })


            local dragging = false
            local function updateSlider(input)
                local relX = math.clamp((input.Position.X - SliderContainer.AbsolutePosition.X) / SliderContainer.AbsoluteSize.X, 0, 1)
                local value = math.floor(min + ((max - min) * relX) + 0.5)
                TweenService:Create(Fill, TweenInfo.new(0.05), {Size = UDim2.new(relX, 0, 1, 0)}):Play()
                TextLabel.Text = text .. ": " .. tostring(value)
                if callback then callback(value) end
            end

            SliderContainer.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true; updateSlider(input) end
            end)
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
            end)
            UserInputService.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then updateSlider(input) end
            end)
        end

        function Tab:AddTextBox(text, default, callback)
            local BoxContainer = Create("Frame", { Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element, Parent = TabPage })
            CreateCorner(BoxContainer, 6)
            local Stroke = CreateStroke(BoxContainer, CurrentTheme.Stroke)
            RegisterThemeElement(BoxContainer, "Frame", "Element")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")

            local TextBox = Create("TextBox", {
                Size = UDim2.new(1, -20, 1, 0), Position = UDim2.new(0, 10, 0, 0), BackgroundTransparency = 1,
                Text = default or "", PlaceholderText = text, TextColor3 = CurrentTheme.Text,
                PlaceholderColor3 = CurrentTheme.SubText, TextSize = 14, Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left, Parent = BoxContainer
            })
            RegisterThemeElement(TextBox, "Text", "Text")
            
            -- NEW: Focus Animation for TextBox
            TextBox.Focused:Connect(function()
                TweenService:Create(Stroke, TweenInfo.new(0.2), {Color = CurrentTheme.Accent, Thickness = 2}):Play()
            end)
            TextBox.FocusLost:Connect(function()
                TweenService:Create(Stroke, TweenInfo.new(0.2), {Color = CurrentTheme.Stroke, Thickness = 1}):Play()
                if callback then callback(TextBox.Text) end 
            end)
        end

        
        function Tab:AddConsole(maxEntries)
            maxEntries = math.clamp(tonumber(maxEntries) or 50, 1, 200)
        
            local ConsoleFrame = Create("Frame", {
                Name = "ConsoleFrame",
                Size = UDim2.new(1, 0, 0, 250),
                BackgroundColor3 = CurrentTheme.Element,
                BorderSizePixel = 0,
                Parent = TabPage
            })
            CreateCorner(ConsoleFrame, 6)
        
            local ConsoleStroke = CreateStroke(ConsoleFrame, CurrentTheme.Stroke)
            RegisterThemeElement(ConsoleFrame, "Frame", "Element")
            RegisterThemeElement(ConsoleStroke, "Stroke", "Stroke")
        
            local Header = Create("TextLabel", {
                Size = UDim2.new(1, -20, 0, 30),
                Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = "LIVE CONSOLE",
                TextColor3 = CurrentTheme.Accent,
                TextSize = 14,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ConsoleFrame
            })
        
            local LogList = Create("ScrollingFrame", {
                Name = "LogList",
                Size = UDim2.new(1, -16, 1, -42),
                Position = UDim2.new(0, 8, 0, 34),
                BackgroundColor3 = CurrentTheme.Main,
                BorderSizePixel = 0,
                ScrollBarThickness = 3,
                ScrollBarImageColor3 = CurrentTheme.Accent,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                Parent = ConsoleFrame
            })
            CreateCorner(LogList, 5)
        
            local LogLayout = Create("UIListLayout", {
                Padding = UDim.new(0, 3),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = LogList
            })
        
            Create("UIPadding", {
                PaddingTop = UDim.new(0, 5),
                PaddingBottom = UDim.new(0, 5),
                PaddingLeft = UDim.new(0, 5),
                PaddingRight = UDim.new(0, 5),
                Parent = LogList
            })
        
            local Entries = {}
            local EntryCount = 0
        
            local Console = {}
        
            function Console:Add(message, level)
                level = string.upper(tostring(level or "INFO"))
                message = tostring(message)
        
                local colors = {
                    INFO = Color3.fromRGB(100, 180, 255),
                    SUCCESS = Color3.fromRGB(100, 230, 140),
                    WARNING = Color3.fromRGB(255, 190, 80),
                    ERROR = Color3.fromRGB(255, 90, 90)
                }
        
                EntryCount = EntryCount + 1
        
                local LogLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -5, 0, 22),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Text = "[" .. os.date("%H:%M:%S") .. "] [" .. level .. "] " .. message,
                    TextColor3 = colors[level] or CurrentTheme.Text,
                    TextSize = 13,
                    Font = Enum.Font.Code,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextYAlignment = Enum.TextYAlignment.Top,
                    TextWrapped = true,
                    LayoutOrder = -EntryCount,
                    Parent = LogList
                })
        
                table.insert(Entries, LogLabel)
        
                while #Entries > maxEntries do
                    local Oldest = table.remove(Entries, 1)
                    if Oldest and Oldest.Parent then
                        Oldest:Destroy()
                    end
                end
            end
        
            function Console:Clear()
                for _, entry in ipairs(Entries) do
                    if entry and entry.Parent then
                        entry:Destroy()
                    end
                end
        
                table.clear(Entries)
                EntryCount = 0
            end
        
            return Console
        end


        function Tab:AddDropdown(text, options, default, callback)
            local DropdownContainer = Create("Frame", { Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element, ClipsDescendants = true, Parent = TabPage })
            CreateCorner(DropdownContainer, 6)
            local Stroke = CreateStroke(DropdownContainer, CurrentTheme.Stroke)
            RegisterThemeElement(DropdownContainer, "Frame", "Element")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")

            local DropdownButton = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element,
                Text = "  " .. text .. "  /  " .. tostring(default), TextColor3 = CurrentTheme.Text,
                TextSize = 14, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Parent = DropdownContainer
            })
            CreateCorner(DropdownButton, 6)
            RegisterThemeElement(DropdownButton, "Frame", "Element")
            RegisterThemeElement(DropdownButton, "Text", "Text")
            AddClickAnimation(DropdownButton)

            local OptionList = Create("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, -35), Position = UDim2.new(0, 0, 0, 35), BackgroundTransparency = 1,
                CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, Parent = DropdownContainer
            })
            Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = OptionList })

            local isOpen = false
            for _, option in ipairs(options) do
                local OptionBtn = Create("TextButton", {
                    Size = UDim2.new(1, -4, 0, 30), BackgroundColor3 = CurrentTheme.Main,
                    Text = option, TextColor3 = CurrentTheme.Text, TextSize = 13, Font = Enum.Font.Gotham, Parent = OptionList
                })
                CreateCorner(OptionBtn, 4)
                RegisterThemeElement(OptionBtn, "Frame", "Main")
                RegisterThemeElement(OptionBtn, "Text", "Text")
                
                OptionBtn.MouseEnter:Connect(function() TweenService:Create(OptionBtn, TweenInfo.new(0.1), {BackgroundColor3 = CurrentTheme.Accent, TextColor3 = CurrentTheme.Main}):Play() end)
                OptionBtn.MouseLeave:Connect(function() TweenService:Create(OptionBtn, TweenInfo.new(0.1), {BackgroundColor3 = CurrentTheme.Main, TextColor3 = CurrentTheme.Text}):Play() end)
                
                OptionBtn.MouseButton1Click:Connect(function()
                    DropdownButton.Text = "  " .. text .. "  /  " .. option
                    isOpen = false
                    TweenService:Create(DropdownContainer, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 35)}):Play()
                    if callback then callback(option) end
                end)
            end

            DropdownButton.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                if isOpen then
                    local targetSize = math.clamp(#options * 32, 35, 160)
                    TweenService:Create(DropdownContainer, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 35 + targetSize)}):Play()
                else
                    TweenService:Create(DropdownContainer, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 35)}):Play()
                end
            end)
        end

        -- NEW: Multi Dropdown
        function Tab:AddMultiDropdown(text, options, default, callback)
            local DropdownContainer = Create("Frame", { Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element, ClipsDescendants = true, Parent = TabPage })
            CreateCorner(DropdownContainer, 6)
            local Stroke = CreateStroke(DropdownContainer, CurrentTheme.Stroke)
            RegisterThemeElement(DropdownContainer, "Frame", "Element")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")

            local DropdownButton = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element,
                Text = "  " .. text .. "  /  Select...", TextColor3 = CurrentTheme.Text,
                TextSize = 14, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Parent = DropdownContainer
            })
            CreateCorner(DropdownButton, 6)
            RegisterThemeElement(DropdownButton, "Frame", "Element")
            RegisterThemeElement(DropdownButton, "Text", "Text")
            AddClickAnimation(DropdownButton)

            local OptionList = Create("ScrollingFrame", {
                Size = UDim2.new(1, 0, 1, -35), Position = UDim2.new(0, 0, 0, 35), BackgroundTransparency = 1,
                CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, Parent = DropdownContainer
            })
            Create("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder, Parent = OptionList })

            local isOpen = false
            local selectedOptions = {}
            
            if default then
                for _, def in ipairs(default) do selectedOptions[def] = true end
            end

            local function updateButtonText()
                local count = 0
                for _ in pairs(selectedOptions) do count = count + 1 end
                DropdownButton.Text = "  " .. text .. "  /  " .. (count > 0 and (count .. " selected") or "Select...")
            end
            updateButtonText()

            for _, option in ipairs(options) do
                local OptionBtn = Create("TextButton", {
                    Size = UDim2.new(1, -4, 0, 30), BackgroundColor3 = CurrentTheme.Main,
                    Text = "  " .. option, TextColor3 = CurrentTheme.Text, TextSize = 13, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Parent = OptionList
                })
                CreateCorner(OptionBtn, 4)
                RegisterThemeElement(OptionBtn, "Frame", "Main")
                RegisterThemeElement(OptionBtn, "Text", "Text")
                
                local Check = Create("Frame", {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(1, -20, 0.5, -7), BackgroundColor3 = selectedOptions[option] and CurrentTheme.Accent or CurrentTheme.Sidebar, Parent = OptionBtn})
                CreateCorner(Check, 4)
                
                OptionBtn.MouseButton1Click:Connect(function()
                    selectedOptions[option] = not selectedOptions[option]
                    TweenService:Create(Check, TweenInfo.new(0.1), {BackgroundColor3 = selectedOptions[option] and CurrentTheme.Accent or CurrentTheme.Sidebar}):Play()
                    updateButtonText()
                    
                    local array = {}
                    for k, v in pairs(selectedOptions) do if v then table.insert(array, k) end end
                    if callback then callback(array) end
                end)
            end

            DropdownButton.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                if isOpen then
                    local targetSize = math.clamp(#options * 32, 35, 160)
                    TweenService:Create(DropdownContainer, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 35 + targetSize)}):Play()
                else
                    TweenService:Create(DropdownContainer, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, 35)}):Play()
                end
            end)
        end

        function Tab:AddKeybind(text, defaultKey, callback)
            defaultKey = defaultKey or Enum.KeyCode.RightShift
            local KeybindBtn = Create("TextButton", {
                Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element,
                Text = "  " .. text .. "  [" .. FormatKey(defaultKey) .. "]",
                TextColor3 = CurrentTheme.Text, TextSize = 14, Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Left, Parent = TabPage
            })
            CreateCorner(KeybindBtn, 6)
            local Stroke = CreateStroke(KeybindBtn, CurrentTheme.Stroke)
            RegisterThemeElement(KeybindBtn, "Frame", "Element")
            RegisterThemeElement(KeybindBtn, "Text", "Text")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")
            AddClickAnimation(KeybindBtn)

            local isBinding = false
            local currentKey = defaultKey
            KeybindBtn.MouseButton1Click:Connect(function()
                if isBinding then return end
                isBinding = true
                KeybindBtn.Text = "  " .. text .. "  [Press Key/Mouse...]"
                KeybindBtn.TextColor3 = CurrentTheme.Accent
            end)

            local connection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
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
                    KeybindBtn.Text = "  " .. text .. "  [" .. FormatKey(currentKey) .. "]"
                    KeybindBtn.TextColor3 = CurrentTheme.Text
                    return
                end

                if not gameProcessed and ((input.KeyCode == currentKey) or (input.UserInputType == currentKey)) then
                    if callback then callback() end
                end
            end)
            table.insert(WindowConnections, connection)
        end

        -- NEW: Color Picker
        function Tab:AddColorPicker(text, defaultColor, callback)
            defaultColor = defaultColor or Color3.fromRGB(255, 255, 255)
            local PickerContainer = Create("Frame", { Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element, ClipsDescendants = true, Parent = TabPage })
            CreateCorner(PickerContainer, 6)
            local Stroke = CreateStroke(PickerContainer, CurrentTheme.Stroke)
            RegisterThemeElement(PickerContainer, "Frame", "Element")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")

            local Button = Create("TextButton", {Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element, Text = "  " .. text, TextColor3 = CurrentTheme.Text, TextSize = 14, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Parent = PickerContainer})
            RegisterThemeElement(Button, "Frame", "Element")
            RegisterThemeElement(Button, "Text", "Text")
            AddClickAnimation(Button)
            
            local ColorDisplay = Create("Frame", { Size = UDim2.new(0, 20, 0, 20), Position = UDim2.new(1, -30, 0.5, -10), BackgroundColor3 = defaultColor, Parent = Button })
            CreateCorner(ColorDisplay, 4)
            CreateStroke(ColorDisplay, CurrentTheme.Stroke)

            local R, G, B = math.floor(defaultColor.R * 255), math.floor(defaultColor.G * 255), math.floor(defaultColor.B * 255)
            local function UpdateColor()
                ColorDisplay.BackgroundColor3 = Color3.fromRGB(R, G, B)
                if callback then callback(Color3.fromRGB(R, G, B)) end
            end

            local ExpandFrame = Create("Frame", { Size = UDim2.new(1, -20, 0, 90), Position = UDim2.new(0, 10, 0, 40), BackgroundTransparency = 1, Parent = PickerContainer })
            
            local function CreateRGBSlider(name, val, yPos, color)
                local Slider = Create("Frame", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.new(0, 0, 0, yPos), BackgroundColor3 = CurrentTheme.Sidebar, Parent = ExpandFrame })
                CreateCorner(Slider, 4)
                local Fill = Create("Frame", { Size = UDim2.new(val/255, 0, 1, 0), BackgroundColor3 = color, BorderSizePixel = 0, Parent = Slider })
                CreateCorner(Fill, 4)
                local Txt = Create("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = name .. ": " .. val, TextColor3 = CurrentTheme.Text, TextSize = 12, Font = Enum.Font.GothamBold, Parent = Slider })
                
                local drag = false
                Slider.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then drag = true end
                end)
                UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
                        local relX = math.clamp((input.Position.X - Slider.AbsolutePosition.X) / Slider.AbsoluteSize.X, 0, 1)
                        local newVal = math.floor(relX * 255)
                        Fill.Size = UDim2.new(relX, 0, 1, 0)
                        Txt.Text = name .. ": " .. newVal
                        
                        if name == "R" then R = newVal elseif name == "G" then G = newVal else B = newVal end
                        UpdateColor()
                    end
                end)
            end
            
            CreateRGBSlider("R", R, 0, Color3.fromRGB(255, 0, 0))
            CreateRGBSlider("G", G, 30, Color3.fromRGB(0, 255, 0))
            CreateRGBSlider("B", B, 60, Color3.fromRGB(0, 0, 255))

            local isOpen = false
            Button.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                local targetSize = isOpen and 140 or 35
                TweenService:Create(PickerContainer, TweenInfo.new(0.2), {Size = UDim2.new(1, 0, 0, targetSize)}):Play()
            end)
        end
        
        -- NEW: Progress Bar
        function Tab:AddProgressBar(text, defaultPercent)
            defaultPercent = math.clamp(tonumber(defaultPercent) or 0, 0, 100)
            local BarContainer = Create("Frame", { Size = UDim2.new(1, 0, 0, 35), BackgroundColor3 = CurrentTheme.Element, Parent = TabPage })
            CreateCorner(BarContainer, 6)
            local Stroke = CreateStroke(BarContainer, CurrentTheme.Stroke)
            RegisterThemeElement(BarContainer, "Frame", "Element")
            RegisterThemeElement(Stroke, "Stroke", "Stroke")

            local Fill = Create("Frame", { Size = UDim2.new(defaultPercent/100, 0, 1, 0), BackgroundColor3 = CurrentTheme.Accent, BorderSizePixel = 0, Parent = BarContainer })
            CreateCorner(Fill, 6)
            RegisterThemeElement(Fill, "Frame", "Accent")

            local Txt = Create("TextLabel", { Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = text .. " (" .. defaultPercent .. "%)", TextColor3 = CurrentTheme.Main, TextSize = 13, Font = Enum.Font.GothamBold, ZIndex = 2, Parent = BarContainer })
            
            return {
                Set = function(percent)
                    percent = math.clamp(percent, 0, 100)
                    TweenService:Create(Fill, TweenInfo.new(0.2), {Size = UDim2.new(percent/100, 0, 1, 0)}):Play()
                    Txt.Text = text .. " (" .. percent .. "%)"
                end
            }
        end

        return Tab
    end

    function Window:Destroy()
        if IsDestroyed then return end
        IsDestroyed = true
        for _, connection in ipairs(WindowConnections) do
            if connection and connection.Connected then connection:Disconnect() end
        end
        table.clear(WindowConnections)
        if ScreenGui and ScreenGui.Parent then
            ScreenGui:Destroy()
        end
    end

    function Window:SetVisible(visible)
        if IsDestroyed then return end
        MainFrame.Visible = visible == true
    end

    toggleKey = toggleKey or Enum.KeyCode.RightShift
    local toggleConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not IsDestroyed and not gameProcessed then
            if (input.KeyCode == toggleKey) or (input.UserInputType == toggleKey) then
                MainFrame.Visible = not MainFrame.Visible
            end
        end
    end)
    table.insert(WindowConnections, toggleConnection)

    CloseBtn.MouseButton1Click:Connect(function()
        Window:Destroy()
    end)

    return Window
end

return Library
