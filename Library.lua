-- Library.lua
-- UI Library própria para hubs de Roblox
-- Retorna uma tabela com funções de criação de UI

local Library = {}

Library.Theme = {
    Background = Color3.fromRGB(20, 20, 28),
    Surface = Color3.fromRGB(30, 30, 40),
    Accent = Color3.fromRGB(100, 150, 255),
    Text = Color3.fromRGB(240, 240, 240),
    SubText = Color3.fromRGB(150, 150, 160),
    Stroke = Color3.fromRGB(45, 45, 60),
    Font = Enum.Font.GothamMedium,
}

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

function Library:CreateWindow(config)
    local window = {}
    window.Name = config.Name or "Hub"
    window.Tabs = {}
    window.Flags = {}

    -- ScreenGui
    local gui = Instance.new("ScreenGui")
    gui.Name = "MeuHub"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = game:GetService("CoreGui")

    -- Frame principal
    local main = Instance.new("Frame")
    main.Size = UDim2.new(0, 550, 0, 400)
    main.Position = UDim2.new(0.5, -275, 0.5, -200)
    main.BackgroundColor3 = Library.Theme.Background
    main.BorderSizePixel = 0
    main.Parent = gui

    Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
    local stroke = Instance.new("UIStroke", main)
    stroke.Color = Library.Theme.Stroke
    stroke.Thickness = 1

    -- Barra de título
    local titleBar = Instance.new("Frame")
    titleBar.Size = UDim2.new(1, 0, 0, 36)
    titleBar.BackgroundTransparency = 1
    titleBar.Parent = main

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -80, 1, 0)
    title.Position = UDim2.new(0, 12, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = window.Name
    title.Font = Library.Theme.Font
    title.TextSize = 14
    title.TextColor3 = Library.Theme.Text
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = titleBar

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 28, 0, 28)
    close.Position = UDim2.new(1, -34, 0, 4)
    close.BackgroundColor3 = Library.Theme.Surface
    close.Text = "×"
    close.TextColor3 = Library.Theme.Text
    close.Font = Enum.Font.GothamBold
    close.TextSize = 16
    close.BorderSizePixel = 0
    close.Parent = titleBar
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
    close.MouseButton1Click:Connect(function() gui:Destroy() end)

    -- Sidebar (abas)
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 130, 1, -36)
    sidebar.Position = UDim2.new(0, 0, 0, 36)
    sidebar.BackgroundTransparency = 1
    sidebar.Parent = main

    -- Conteúdo
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -130, 1, -36)
    content.Position = UDim2.new(0, 130, 0, 36)
    content.BackgroundTransparency = 1
    content.Parent = main

    -- Arrastar janela
    local dragging, dragInput, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    titleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)

    -- Criar aba
    function window:CreateTab(tabConfig)
        local tab = {}
        tab.Name = tabConfig.Name
        tab.Items = {}

        local tabBtn = Instance.new("TextButton")
        tabBtn.Size = UDim2.new(1, -12, 0, 32)
        tabBtn.Position = UDim2.new(0, 6, 0, #window.Tabs * 36 + 6)
        tabBtn.BackgroundColor3 = Library.Theme.Background
        tabBtn.Text = tabConfig.Name
        tabBtn.Font = Library.Theme.Font
        tabBtn.TextSize = 13
        tabBtn.TextColor3 = Library.Theme.SubText
        tabBtn.BorderSizePixel = 0
        tabBtn.Parent = sidebar
        Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)

        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.new(1, -20, 1, -10)
        page.Position = UDim2.new(0, 10, 0, 5)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 4
        page.ScrollBarImageColor3 = Library.Theme.Stroke
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.Visible = false
        page.Parent = content

        window.Tabs[#window.Tabs + 1] = { button = tabBtn, page = page }

        local function selectTab()
            for _, t in ipairs(window.Tabs) do
                t.page.Visible = false
                t.button.TextColor3 = Library.Theme.SubText
                t.button.BackgroundColor3 = Library.Theme.Background
            end
            page.Visible = true
            tabBtn.TextColor3 = Library.Theme.Text
            tabBtn.BackgroundColor3 = Library.Theme.Accent
        end
        tabBtn.MouseButton1Click:Connect(selectTab)
        if #window.Tabs == 1 then selectTab() end

        -- Botão
        function tab:CreateButton(btnConfig)
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 34)
            btn.Position = UDim2.new(0, 5, 0, #tab.Items * 40 + 5)
            btn.BackgroundColor3 = Library.Theme.Surface
            btn.Text = btnConfig.Name
            btn.Font = Library.Theme.Font
            btn.TextSize = 13
            btn.TextColor3 = Library.Theme.Text
            btn.BorderSizePixel = 0
            btn.Parent = page
            Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
            local bs = Instance.new("UIStroke", btn)
            bs.Color = Library.Theme.Stroke
            bs.Thickness = 1

            btn.MouseEnter:Connect(function()
                TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Color3.fromRGB(40, 40, 55)}):Play()
            end)
            btn.MouseLeave:Connect(function()
                TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundColor3 = Library.Theme.Surface}):Play()
            end)
            btn.MouseButton1Click:Connect(function()
                if btnConfig.Callback then pcall(btnConfig.Callback) end
            end)

            tab.Items[#tab.Items + 1] = btn
            page.CanvasSize = UDim2.new(0, 0, 0, #tab.Items * 40 + 10)
            return btn
        end

        -- Toggle
        function tab:CreateToggle(toggleConfig)
            local container = Instance.new("Frame")
            container.Size = UDim2.new(1, -10, 0, 34)
            container.Position = UDim2.new(0, 5, 0, #tab.Items * 40 + 5)
            container.BackgroundColor3 = Library.Theme.Surface
            container.BorderSizePixel = 0
            container.Parent = page
            Instance.new("UICorner", container).CornerRadius = UDim.new(0, 6)

            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, -60, 1, 0)
            label.Position = UDim2.new(0, 10, 0, 0)
            label.BackgroundTransparency = 1
            label.Text = toggleConfig.Name
            label.Font = Library.Theme.Font
            label.TextSize = 13
            label.TextColor3 = Library.Theme.Text
            label.TextXAlignment = Enum.TextXAlignment.Left
            label.Parent = container

            local toggleBtn = Instance.new("TextButton")
            toggleBtn.Size = UDim2.new(0, 40, 0, 20)
            toggleBtn.Position = UDim2.new(1, -50, 0.5, -10)
            toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 65)
            toggleBtn.Text = ""
            toggleBtn.BorderSizePixel = 0
            toggleBtn.Parent = container
            Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1, 0)

            local dot = Instance.new("Frame")
            dot.Size = UDim2.new(0, 16, 0, 16)
            dot.Position = UDim2.new(0, 2, 0.5, -8)
            dot.BackgroundColor3 = Color3.fromRGB(200, 200, 200)
            dot.BorderSizePixel = 0
            dot.Parent = toggleBtn
            Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

            local state = toggleConfig.Default or false
            local flag = toggleConfig.Flag
            if flag then window.Flags[flag] = state end

            local function update()
                TweenService:Create(toggleBtn, TweenInfo.new(0.2), {
                    BackgroundColor3 = state and Library.Theme.Accent or Color3.fromRGB(50, 50, 65)
                }):Play()
                TweenService:Create(dot, TweenInfo.new(0.2), {
                    Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
                }):Play()
            end
            update()

            toggleBtn.MouseButton1Click:Connect(function()
                state = not state
                if flag then window.Flags[flag] = state end
                update()
                if toggleConfig.Callback then pcall(toggleConfig.Callback, state) end
            end)

            tab.Items[#tab.Items + 1] = container
            page.CanvasSize = UDim2.new(0, 0, 0, #tab.Items * 40 + 10)
            return toggleBtn
        end

        return tab
    end

    -- Notificação
    function window:Notify(text, duration)
        duration = duration or 3
        local notif = Instance.new("Frame")
        notif.Size = UDim2.new(0, 250, 0, 40)
        notif.Position = UDim2.new(1, -270, 0, 50)
        notif.BackgroundColor3 = Library.Theme.Background
        notif.BorderSizePixel = 0
        notif.Parent = gui
        Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 6)
        local ns = Instance.new("UIStroke", notif)
        ns.Color = Library.Theme.Accent
        ns.Thickness = 1

        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.new(1, -20, 1, 0)
        nl.Position = UDim2.new(0, 10, 0, 0)
        nl.BackgroundTransparency = 1
        nl.Text = text
        nl.Font = Library.Theme.Font
        nl.TextSize = 13
        nl.TextColor3 = Library.Theme.Text
        nl.Parent = notif

        task.delay(duration, function()
            TweenService:Create(notif, TweenInfo.new(0.3), {
                Position = UDim2.new(1, 0, 0, 50),
                BackgroundTransparency = 1
            }):Play()
            task.wait(0.3)
            notif:Destroy()
        end)
    end

    return window
end

return Library
