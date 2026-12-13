-- UniversalUI 2.0 - extensible client-side UI library for Roblox Luau.
-- Load this source with loadstring(... )() to receive the UniversalUI table.

local UniversalUI = {
    Version = "2.0.0",
    _windows = {},
    _themes = {},
    _themeOrder = {},
    _defaultTheme = "Dark",
}

local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local function copyTable(source)
    local result = {}
    for key, value in pairs(source) do
        result[key] = value
    end
    return result
end

UniversalUI._themes.Dark = {
    Background = rgb(12, 14, 18),
    Surface = rgb(20, 23, 29),
    Sidebar = rgb(16, 18, 23),
    Card = rgb(25, 29, 36),
    Button = rgb(32, 37, 46),
    Input = rgb(17, 20, 26),
    Track = rgb(51, 58, 69),
    Border = rgb(57, 65, 78),
    Text = rgb(241, 244, 249),
    Muted = rgb(157, 166, 181),
    Accent = rgb(111, 186, 255),
    Success = rgb(99, 210, 151),
    Danger = rgb(244, 101, 101),
}
UniversalUI._themes.Light = {
    Background = rgb(237, 241, 247),
    Surface = rgb(255, 255, 255),
    Sidebar = rgb(246, 248, 251),
    Card = rgb(255, 255, 255),
    Button = rgb(233, 238, 245),
    Input = rgb(246, 248, 251),
    Track = rgb(214, 221, 231),
    Border = rgb(209, 217, 228),
    Text = rgb(34, 42, 54),
    Muted = rgb(102, 114, 132),
    Accent = rgb(67, 118, 220),
    Success = rgb(49, 158, 105),
    Danger = rgb(208, 67, 67),
}
UniversalUI._themes.Ocean = {
    Background = rgb(8, 18, 24),
    Surface = rgb(13, 29, 38),
    Sidebar = rgb(10, 24, 32),
    Card = rgb(18, 39, 49),
    Button = rgb(25, 50, 62),
    Input = rgb(12, 27, 35),
    Track = rgb(43, 72, 83),
    Border = rgb(49, 83, 95),
    Text = rgb(236, 247, 250),
    Muted = rgb(157, 187, 195),
    Accent = rgb(66, 190, 214),
    Success = rgb(83, 204, 151),
    Danger = rgb(239, 105, 113),
}

local function safeCall(callback, ...)
    if type(callback) ~= "function" then
        return
    end
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[UniversalUI] callback failed: " .. tostring(err))
    end
end

local function make(className, parent, properties)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local function addCorner(object, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = object
    return corner
end

local function addStroke(object, color, thickness, transparency)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or rgb(57, 65, 78)
    stroke.Thickness = thickness or 1
    stroke.Transparency = transparency or 0
    stroke.Parent = object
    return stroke
end

local function readOptions(value)
    if type(value) == "table" then
        return value
    end
    if type(value) == "string" then
        return { Title = value }
    end
    return {}
end

local function firstSet(options, ...)
    for index = 1, select("#", ...) do
        local key = select(index, ...)
        if options[key] ~= nil then
            return options[key]
        end
    end
    return nil
end

local function formatNumber(value)
    local rounded = math.floor(value * 1000 + 0.5) / 1000
    if rounded == math.floor(rounded) then
        return tostring(math.floor(rounded))
    end
    return tostring(rounded)
end

local function subscribe(window, category, key, callback)
    assert(type(key) == "string" and key ~= "", "event key must be a non-empty string")
    assert(type(callback) == "function", "callback must be a function")

    local bucket = window._listeners[category]
    local listeners = bucket[key]
    if not listeners then
        listeners = {}
        bucket[key] = listeners
    end

    local connection = {
        Connected = true,
        Callback = callback,
    }
    table.insert(listeners, connection)
    table.insert(window._subscriptions, connection)

    function connection:Disconnect()
        if not self.Connected then
            return
        end
        self.Connected = false
        for index = #listeners, 1, -1 do
            if listeners[index] == self then
                table.remove(listeners, index)
                break
            end
        end
        if #listeners == 0 and bucket[key] == listeners then
            bucket[key] = nil
        end
    end

    return connection
end

local function removeWindowFromLibrary(window)
    for index = #UniversalUI._windows, 1, -1 do
        if UniversalUI._windows[index] == window then
            table.remove(UniversalUI._windows, index)
            break
        end
    end
end

function UniversalUI:GetThemes()
    return table.clone(self._themeOrder)
end

function UniversalUI:AddTheme(spec)
    assert(type(spec) == "table" and type(spec.Name) == "string" and spec.Name ~= "", "AddTheme expects { Name = string, ...Color3 fields }")
    assert(self._themes[spec.Name] == nil, "Theme already exists: " .. spec.Name)

    local base = self._themes[spec.Base or self._defaultTheme] or self._themes.Dark
    local theme = copyTable(base)
    local allowed = {
        Background = true,
        Surface = true,
        Sidebar = true,
        Card = true,
        Button = true,
        Input = true,
        Track = true,
        Border = true,
        Text = true,
        Muted = true,
        Accent = true,
        Success = true,
        Danger = true,
    }

    for key, value in pairs(spec) do
        if key ~= "Name" and key ~= "Base" then
            assert(allowed[key], "Unknown theme color: " .. tostring(key))
            assert(typeof(value) == "Color3", "Theme field '" .. key .. "' must be a Color3")
            theme[key] = value
        end
    end

    self._themes[spec.Name] = theme
    table.insert(self._themeOrder, spec.Name)
    for _, window in ipairs(self._windows) do
        if window.Theme == spec.Name and window._applyTheme then
            window:_applyTheme()
        end
    end
    return self
end

for themeName in pairs(UniversalUI._themes) do
    table.insert(UniversalUI._themeOrder, themeName)
end
table.sort(UniversalUI._themeOrder)

function UniversalUI:SetTheme(name)
    assert(self._themes[name], "Unknown theme: " .. tostring(name))
    self._defaultTheme = name
    for _, window in ipairs(table.clone(self._windows)) do
        if not window._destroyed then
            window:SetTheme(name)
        end
    end
    return self
end

function UniversalUI:CreateWindow(config)
    config = config or {}
    assert(type(config) == "table", "CreateWindow expects a config table")
    assert(config.Callbacks == nil or type(config.Callbacks) == "table", "Callbacks must be a table")
    assert(config.Actions == nil or type(config.Actions) == "table", "Actions must be a table")

    local players = game:GetService("Players")
    local userInput = game:GetService("UserInputService")
    local player = players.LocalPlayer
    assert(player, "CreateWindow must run in a client context")

    local playerGui = config.Parent or player:WaitForChild("PlayerGui")
    local themeName = config.Theme or self._defaultTheme or "Dark"
    assert(self._themes[themeName], "Unknown theme: " .. tostring(themeName))

    self._nextWindowId = (self._nextWindowId or 0) + 1
    local screen = Instance.new("ScreenGui")
    screen.Name = "UniversalUI_" .. tostring(self._nextWindowId)
    screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screen.DisplayOrder = config.DisplayOrder or 100
    screen.Parent = playerGui

    local window = {
        Gui = screen,
        Main = nil,
        Title = tostring(config.Title or "UniversalUI"),
        Theme = themeName,
        Tabs = {},
        _connections = {},
        _subscriptions = {},
        _listeners = { Values = {}, Actions = {} },
        _valueCallbacks = {},
        _actionCallbacks = {},
        _values = {},
        _elements = {},
        _nextElementId = 0,
        _destroyed = false,
        _awaitingKeybind = nil,
        _toggleKey = config.ToggleKey or Enum.KeyCode.RightControl,
        _notifyCount = 0,
    }

    for key, callback in pairs(config.Callbacks or {}) do
        assert(type(callback) == "function", "Callback for '" .. tostring(key) .. "' must be a function")
        window._valueCallbacks[key] = callback
    end
    for key, callback in pairs(config.Actions or {}) do
        assert(type(callback) == "function", "Action for '" .. tostring(key) .. "' must be a function")
        window._actionCallbacks[key] = callback
    end

    local palette = self._themes[themeName]
    local function track(owner, signal, callback)
        local connection = signal:Connect(callback)
        table.insert(window._connections, connection)
        if owner and owner ~= window and owner._connections then
            table.insert(owner._connections, connection)
        end
        return connection
    end

    local function setBackgroundRole(object, role)
        object:SetAttribute("UniversalUIBackgroundRole", role)
        if palette[role] then
            object.BackgroundColor3 = palette[role]
        end
    end

    local function setTextRole(object, role)
        object:SetAttribute("UniversalUITextRole", role)
        if palette[role] then
            object.TextColor3 = palette[role]
        end
    end

    local function setPlaceholderRole(object, role)
        object:SetAttribute("UniversalUIPlaceholderRole", role)
        if object:IsA("TextBox") and palette[role] then
            object.PlaceholderColor3 = palette[role]
        end
    end

    local function setStrokeRole(object, role)
        object:SetAttribute("UniversalUIStrokeRole", role)
        if palette[role] then
            object.Color = palette[role]
        end
    end

    function window:_applyTheme()
        palette = UniversalUI._themes[self.Theme]
        for _, object in ipairs(screen:GetDescendants()) do
            local backgroundRole = object:GetAttribute("UniversalUIBackgroundRole")
            if backgroundRole and object:IsA("GuiObject") and palette[backgroundRole] then
                object.BackgroundColor3 = palette[backgroundRole]
            end

            local textRole = object:GetAttribute("UniversalUITextRole")
            if textRole and (object:IsA("TextLabel") or object:IsA("TextButton") or object:IsA("TextBox")) and palette[textRole] then
                object.TextColor3 = palette[textRole]
            end

            local placeholderRole = object:GetAttribute("UniversalUIPlaceholderRole")
            if placeholderRole and object:IsA("TextBox") and palette[placeholderRole] then
                object.PlaceholderColor3 = palette[placeholderRole]
            end

            local strokeRole = object:GetAttribute("UniversalUIStrokeRole")
            if strokeRole and object:IsA("UIStroke") and palette[strokeRole] then
                object.Color = palette[strokeRole]
            end
        end
    end

    local function makeText(parent, text, size, role, properties)
        properties = properties or {}
        properties.BackgroundTransparency = 1
        properties.BorderSizePixel = 0
        properties.Text = tostring(text or "")
        properties.TextSize = size or 14
        properties.Font = properties.Font or Enum.Font.Gotham
        properties.TextXAlignment = properties.TextXAlignment or Enum.TextXAlignment.Left
        properties.TextYAlignment = properties.TextYAlignment or Enum.TextYAlignment.Center
        properties.TextWrapped = properties.TextWrapped or false
        local label = make("TextLabel", parent, properties)
        setTextRole(label, role or "Text")
        return label
    end

    local mainSize = config.Size or UDim2.fromOffset(720, 470)
    assert(typeof(mainSize) == "UDim2", "Size must be a UDim2")
    local main = make("Frame", screen, {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = config.Position or UDim2.fromScale(0.5, 0.5),
        Size = mainSize,
        BorderSizePixel = 0,
        Active = true,
        ClipsDescendants = true,
    })
    window.Main = main
    setBackgroundRole(main, "Background")
    addCorner(main, 12)
    local outerStroke = addStroke(main, palette.Border, 1, 0)
    setStrokeRole(outerStroke, "Border")

    local header = make("Frame", main, {
        Name = "Header",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, 0, 0, 48),
        BorderSizePixel = 0,
    })
    setBackgroundRole(header, "Surface")

    local titleLabel = makeText(header, window.Title, 17, "Text", {
        Name = "Title",
        Position = UDim2.fromOffset(16, 0),
        Size = UDim2.new(1, -64, 1, 0),
        Font = Enum.Font.GothamSemibold,
        TextTruncate = Enum.TextTruncate.AtEnd,
    })

    local closeButton = make("TextButton", header, {
        Name = "Close",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.fromOffset(32, 30),
        BorderSizePixel = 0,
        Text = "×",
        TextSize = 21,
        Font = Enum.Font.Gotham,
        AutoButtonColor = true,
    })
    setBackgroundRole(closeButton, "Button")
    setTextRole(closeButton, "Text")
    addCorner(closeButton, 7)

    local body = make("Frame", main, {
        Name = "Body",
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 1, -48),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    })

    local sidebarWidth = math.clamp(tonumber(config.SidebarWidth) or 155, 115, 240)
    local sidebar = make("Frame", body, {
        Name = "Sidebar",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BorderSizePixel = 0,
    })
    setBackgroundRole(sidebar, "Sidebar")

    local tabList = make("ScrollingFrame", sidebar, {
        Name = "TabList",
        Position = UDim2.fromOffset(8, 10),
        Size = UDim2.new(1, -16, 1, -20),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollingDirection = Enum.ScrollingDirection.Y,
    })
    local tabPadding = Instance.new("UIPadding")
    tabPadding.PaddingBottom = UDim.new(0, 8)
    tabPadding.Parent = tabList
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.Padding = UDim.new(0, 7)
    tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    tabLayout.Parent = tabList

    local separator = make("Frame", body, {
        Name = "Separator",
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BorderSizePixel = 0,
    })
    setBackgroundRole(separator, "Border")

    local pageHost = make("Frame", body, {
        Name = "Pages",
        Position = UDim2.new(0, sidebarWidth + 1, 0, 0),
        Size = UDim2.new(1, -sidebarWidth - 1, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    })

    function window:_fireValue(key, value)
        self._values[key] = value
        local callback = self._valueCallbacks[key]
        if callback then
            safeCall(callback, value, key, self)
        end
        local listeners = self._listeners.Values[key]
        if listeners then
            for _, connection in ipairs(table.clone(listeners)) do
                if connection.Connected then
                    safeCall(connection.Callback, value, key, self)
                end
            end
        end
    end

    function window:_fireAction(key)
        local callback = self._actionCallbacks[key]
        if callback then
            safeCall(callback, self, key)
        end
        local listeners = self._listeners.Actions[key]
        if listeners then
            for _, connection in ipairs(table.clone(listeners)) do
                if connection.Connected then
                    safeCall(connection.Callback, self, key)
                end
            end
        end
    end

    function window:CreateTab(tabOptions)
        assert(not self._destroyed, "Window has been destroyed")
        local options = readOptions(tabOptions)
        local title = tostring(firstSet(options, "Title", "Name") or "Tab")
        local icon = options.Icon and (tostring(options.Icon) .. "  ") or ""
        local index = #self.Tabs + 1

        local tabButton = make("TextButton", tabList, {
            Name = "TabButton" .. index,
            Size = UDim2.new(1, -2, 0, 38),
            BorderSizePixel = 0,
            Text = icon .. title,
            TextSize = 14,
            Font = Enum.Font.GothamSemibold,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = true,
            LayoutOrder = index,
        })
        setBackgroundRole(tabButton, "Button")
        setTextRole(tabButton, "Muted")
        addCorner(tabButton, 7)

        local page = make("ScrollingFrame", pageHost, {
            Name = "Page" .. index,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 4,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Visible = false,
        })
        local pagePadding = Instance.new("UIPadding")
        pagePadding.PaddingTop = UDim.new(0, 14)
        pagePadding.PaddingBottom = UDim.new(0, 14)
        pagePadding.PaddingLeft = UDim.new(0, 14)
        pagePadding.PaddingRight = UDim.new(0, 14)
        pagePadding.Parent = page
        local pageLayout = Instance.new("UIListLayout")
        pageLayout.Padding = UDim.new(0, 10)
        pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
        pageLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        pageLayout.Parent = page

        local tab = {
            Window = self,
            Title = title,
            Icon = options.Icon,
            Button = tabButton,
            Page = page,
            Sections = {},
            _connections = {},
            _defaultSection = nil,
        }

        function tab:Select()
            assert(not self.Window._destroyed, "Window has been destroyed")
            for _, other in ipairs(self.Window.Tabs) do
                local active = other == self
                other.Page.Visible = active
                other.Button:SetAttribute("UniversalUIBackgroundRole", active and "Accent" or "Button")
                other.Button:SetAttribute("UniversalUITextRole", active and "Text" or "Muted")
            end
            self.Window.SelectedTab = self
            self.Window:_applyTheme()
            return self
        end

        function tab:SetTitle(newTitle)
            self.Title = tostring(newTitle or "Tab")
            self.Button.Text = (self.Icon and (tostring(self.Icon) .. "  ") or "") .. self.Title
            return self
        end

        function tab:Destroy()
            for _, section in ipairs(table.clone(self.Sections)) do
                section:Destroy()
            end
            for _, connection in ipairs(self._connections) do
                if connection.Connected then connection:Disconnect() end
            end
            if self.Button then self.Button:Destroy() end
            if self.Page then self.Page:Destroy() end
            for position, existing in ipairs(self.Window.Tabs) do
                if existing == self then
                    table.remove(self.Window.Tabs, position)
                    break
                end
            end
            if self.Window.SelectedTab == self then
                self.Window.SelectedTab = nil
                local firstTab = self.Window.Tabs[1]
                if firstTab then firstTab:Select() end
            end
        end

        function tab:CreateSection(sectionOptions)
            assert(not self.Window._destroyed, "Window has been destroyed")
            local sectionConfig = readOptions(sectionOptions)
            local sectionTitle = tostring(firstSet(sectionConfig, "Title", "Name") or "")
            local sectionFrame = make("Frame", self.Page, {
                Name = "Section" .. tostring(#self.Sections + 1),
                Size = UDim2.new(1, -4, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BorderSizePixel = 0,
                LayoutOrder = #self.Sections + 1,
            })
            setBackgroundRole(sectionFrame, "Card")
            addCorner(sectionFrame, 9)
            local sectionStroke = addStroke(sectionFrame, palette.Border, 1, 0.25)
            setStrokeRole(sectionStroke, "Border")

            local topPadding = 12
            if sectionTitle ~= "" then
                makeText(sectionFrame, sectionTitle, 15, "Text", {
                    Name = "SectionTitle",
                    Position = UDim2.fromOffset(12, 8),
                    Size = UDim2.new(1, -24, 0, 24),
                    Font = Enum.Font.GothamSemibold,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                topPadding = 40
            end

            local items = make("Frame", sectionFrame, {
                Name = "Items",
                Position = UDim2.new(0, 12, 0, topPadding),
                Size = UDim2.new(1, -24, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            })
            local itemsLayout = Instance.new("UIListLayout")
            itemsLayout.Padding = UDim.new(0, 7)
            itemsLayout.SortOrder = Enum.SortOrder.LayoutOrder
            itemsLayout.Parent = items
            local itemsPadding = Instance.new("UIPadding")
            itemsPadding.PaddingBottom = UDim.new(0, 12)
            itemsPadding.Parent = items

            local section = {
                Window = self.Window,
                Tab = self,
                Title = sectionTitle,
                Instance = sectionFrame,
                Items = items,
                Elements = {},
                _connections = {},
            }

            local function createKey(elementOptions, kind)
                local key = firstSet(elementOptions, "Key", "Name", "Title")
                if key == nil or tostring(key) == "" then
                    self.Window._nextElementId += 1
                    key = kind .. tostring(self.Window._nextElementId)
                end
                key = tostring(key)
                assert(self.Window._elements[key] == nil, "Duplicate control key: " .. key)
                return key
            end

            local function registerElement(key, instance, value)
                local element = {
                    Key = key,
                    Instance = instance,
                    Window = self.Window,
                    Section = section,
                    _connections = {},
                    _value = value,
                    _setValue = nil,
                    _enabled = true,
                }
                self.Window._elements[key] = element
                table.insert(section.Elements, element)

                function element:GetValue()
                    return self._value
                end
                function element:SetValue(newValue, silent)
                    if self._setValue then
                        self:_setValue(newValue, silent)
                    end
                    return self
                end
                function element:SetVisible(visible)
                    if self.Instance and self.Instance.Parent then
                        self.Instance.Visible = not not visible
                    end
                    return self
                end
                function element:SetEnabled(enabled)
                    self._enabled = not not enabled
                    if self.Interactive and self.Interactive.Parent then
                        self.Interactive.Active = self._enabled
                        self.Interactive.AutoButtonColor = self._enabled
                    end
                    return self
                end
                function element:SetText(text)
                    if self.Label and self.Label.Parent then
                        self.Label.Text = tostring(text or "")
                    elseif self.Interactive and self.Interactive:IsA("TextButton") then
                        self.Interactive.Text = tostring(text or "")
                    end
                    return self
                end
                function element:Destroy()
                    for _, connection in ipairs(self._connections) do
                        if connection.Connected then connection:Disconnect() end
                    end
                    if self.Instance then self.Instance:Destroy() end
                    if self.Window._elements[self.Key] == self then
                        self.Window._elements[self.Key] = nil
                    end
                end

                return element
            end

            local function rowFrame(key, height, automaticSize)
                local frame = make("Frame", items, {
                    Name = key,
                    Size = UDim2.new(1, 0, 0, height or 44),
                    AutomaticSize = automaticSize and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
                    BorderSizePixel = 0,
                    LayoutOrder = #section.Elements + 1,
                })
                setBackgroundRole(frame, "Button")
                addCorner(frame, 7)
                return frame
            end

            local function titleAndDescription(parent, title, description, widthOffset)
                local titleLabel = makeText(parent, title, 14, "Text", {
                    Name = "Title",
                    Position = UDim2.fromOffset(11, description and 5 or 0),
                    Size = UDim2.new(1, -(widthOffset or 22), 0, description and 22 or 42),
                    Font = Enum.Font.GothamSemibold,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local descriptionLabel
                if description and description ~= "" then
                    descriptionLabel = makeText(parent, description, 12, "Muted", {
                        Name = "Description",
                        Position = UDim2.fromOffset(11, 27),
                        Size = UDim2.new(1, -(widthOffset or 22), 0, 19),
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    })
                end
                return titleLabel, descriptionLabel
            end

            function section:AddButton(buttonOptions)
                local options = readOptions(buttonOptions)
                local title = tostring(firstSet(options, "Title", "Name") or "Button")
                local description = firstSet(options, "Desc", "Description")
                local key = createKey(options, "Button")
                local height = description and 58 or 44
                local button = make("TextButton", items, {
                    Name = key,
                    Size = UDim2.new(1, 0, 0, height),
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = true,
                    LayoutOrder = #section.Elements + 1,
                })
                setBackgroundRole(button, "Button")
                addCorner(button, 7)
                local label = titleAndDescription(button, title, description, 44)
                local chevron = makeText(button, "›", 22, "Muted", {
                    Name = "Chevron",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -12, 0.5, 0),
                    Size = UDim2.fromOffset(20, 28),
                    TextXAlignment = Enum.TextXAlignment.Center,
                })
                local element = registerElement(key, button, nil)
                element.Label = label
                element.Interactive = button
                element.Press = function()
                    if not element._enabled then return end
                    window:_fireAction(key)
                    safeCall(options.Callback, window, key, element)
                end
                track(element, button.Activated, element.Press)
                return element
            end
            section.Button = section.AddButton

            function section:AddToggle(toggleOptions)
                local options = readOptions(toggleOptions)
                local title = tostring(firstSet(options, "Title", "Name") or "Toggle")
                local description = firstSet(options, "Desc", "Description")
                local key = createKey(options, "Toggle")
                local default = firstSet(options, "Default", "Value")
                if default == nil then default = false end
                assert(type(default) == "boolean", "Toggle Default/Value must be boolean")

                local frame = rowFrame(key, description and 60 or 46)
                local clickTarget = make("TextButton", frame, {
                    Name = "ClickTarget",
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = frame.ZIndex + 1,
                })
                local label, descriptionLabel = titleAndDescription(frame, title, description, 78)
                label.ZIndex = clickTarget.ZIndex + 1
                if descriptionLabel then descriptionLabel.ZIndex = clickTarget.ZIndex + 1 end
                local switch = make("Frame", frame, {
                    Name = "Switch",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -11, 0.5, 0),
                    Size = UDim2.fromOffset(42, 24),
                    BorderSizePixel = 0,
                    ZIndex = clickTarget.ZIndex + 1,
                })
                setBackgroundRole(switch, default and "Accent" or "Track")
                addCorner(switch, 12)
                local knob = make("Frame", switch, {
                    Name = "Knob",
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, default and 21 or 3, 0.5, 0),
                    Size = UDim2.fromOffset(18, 18),
                    BorderSizePixel = 0,
                    ZIndex = switch.ZIndex + 1,
                })
                setBackgroundRole(knob, "Surface")
                addCorner(knob, 9)

                local element = registerElement(key, frame, default)
                element.Label = label
                element.Interactive = clickTarget
                local function render()
                    switch:SetAttribute("UniversalUIBackgroundRole", element._value and "Accent" or "Track")
                    switch.BackgroundColor3 = palette[element._value and "Accent" or "Track"]
                    knob.Position = UDim2.new(0, element._value and 21 or 3, 0.5, 0)
                end
                function element:_setValue(newValue, silent)
                    assert(type(newValue) == "boolean", "Toggle value must be boolean")
                    local changed = newValue ~= self._value
                    self._value = newValue
                    window._values[key] = newValue
                    render()
                    if changed and not silent then
                        window:_fireValue(key, newValue)
                        safeCall(options.Callback, newValue, key, window)
                    end
                end
                element:SetValue(default, true)
                track(element, clickTarget.Activated, function()
                    if element._enabled then element:SetValue(not element._value) end
                end)
                if options.FireOnInit ~= false then
                    window:_fireValue(key, default)
                    safeCall(options.Callback, default, key, window)
                end
                return element
            end
            section.Toggle = section.AddToggle

            function section:AddSlider(sliderOptions)
                local options = readOptions(sliderOptions)
                local title = tostring(firstSet(options, "Title", "Name") or "Slider")
                local description = firstSet(options, "Desc", "Description")
                local key = createKey(options, "Slider")
                local minimum = tonumber(firstSet(options, "Min", "MinValue")) or 0
                local maximum = tonumber(firstSet(options, "Max", "MaxValue")) or 100
                assert(maximum > minimum, "Slider Max must be greater than Min")
                local step = tonumber(options.Step) or 1
                assert(step > 0, "Slider Step must be greater than zero")
                local default = tonumber(firstSet(options, "Default", "Value"))
                if default == nil then default = minimum end

                local frame = rowFrame(key, description and 76 or 64)
                local label, descriptionLabel = titleAndDescription(frame, title, description, 92)
                if descriptionLabel then
                    label.Position = UDim2.fromOffset(11, 3)
                    label.Size = UDim2.new(1, -100, 0, 20)
                    descriptionLabel.Position = UDim2.fromOffset(11, 22)
                    descriptionLabel.Size = UDim2.new(1, -100, 0, 18)
                else
                    label.Position = UDim2.fromOffset(11, 2)
                    label.Size = UDim2.new(1, -100, 0, 22)
                end
                local valueLabel = makeText(frame, "", 12, "Accent", {
                    Name = "Value",
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -11, 0, 4),
                    Size = UDim2.fromOffset(82, 20),
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Font = Enum.Font.GothamSemibold,
                })
                local trackFrame = make("Frame", frame, {
                    Name = "Track",
                    Position = UDim2.new(0, 11, 1, -17),
                    Size = UDim2.new(1, -22, 0, 7),
                    BorderSizePixel = 0,
                    Active = true,
                })
                setBackgroundRole(trackFrame, "Track")
                addCorner(trackFrame, 4)
                local fill = make("Frame", trackFrame, {
                    Name = "Fill",
                    Size = UDim2.fromScale(0, 1),
                    BorderSizePixel = 0,
                })
                setBackgroundRole(fill, "Accent")
                addCorner(fill, 4)
                local knob = make("Frame", trackFrame, {
                    Name = "Knob",
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.fromOffset(15, 15),
                    BorderSizePixel = 0,
                    ZIndex = trackFrame.ZIndex + 1,
                })
                setBackgroundRole(knob, "Surface")
                addCorner(knob, 8)
                addStroke(knob, palette.Accent, 1, 0)

                local element = registerElement(key, frame, default)
                element.Label = label
                element.Interactive = trackFrame
                local function normalize(value)
                    value = math.clamp(tonumber(value) or minimum, minimum, maximum)
                    value = minimum + math.floor((value - minimum) / step + 0.5) * step
                    value = math.clamp(value, minimum, maximum)
                    return math.floor(value * 1000 + 0.5) / 1000
                end
                local function render()
                    local fraction = (element._value - minimum) / (maximum - minimum)
                    fill.Size = UDim2.fromScale(fraction, 1)
                    knob.Position = UDim2.fromScale(fraction, 0.5)
                    valueLabel.Text = formatNumber(element._value)
                end
                function element:_setValue(newValue, silent)
                    local normalized = normalize(newValue)
                    local changed = normalized ~= self._value
                    self._value = normalized
                    window._values[key] = normalized
                    render()
                    if changed and not silent then
                        window:_fireValue(key, normalized)
                        safeCall(options.Callback, normalized, key, window)
                    end
                end
                element:SetValue(default, true)

                local dragging = false
                local function setFromX(x)
                    local width = math.max(trackFrame.AbsoluteSize.X, 1)
                    local fraction = math.clamp((x - trackFrame.AbsolutePosition.X) / width, 0, 1)
                    element:SetValue(minimum + (maximum - minimum) * fraction)
                end
                track(element, trackFrame.InputBegan, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        setFromX(input.Position.X)
                    end
                end)
                track(window, userInput.InputChanged, function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        setFromX(input.Position.X)
                    end
                end)
                track(window, userInput.InputEnded, function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
                        dragging = false
                    end
                end)
                if options.FireOnInit ~= false then
                    window:_fireValue(key, element._value)
                    safeCall(options.Callback, element._value, key, window)
                end
                return element
            end
            section.Slider = section.AddSlider

            function section:AddInput(inputOptions)
                local options = readOptions(inputOptions)
                local title = tostring(firstSet(options, "Title", "Name") or "Input")
                local key = createKey(options, "Input")
                local default = firstSet(options, "Default", "Value")
                if default == nil then default = "" end
                default = tostring(default)

                local frame = rowFrame(key, 48)
                local label = makeText(frame, title, 13, "Text", {
                    Name = "Title",
                    Position = UDim2.fromOffset(11, 0),
                    Size = UDim2.new(0.42, -8, 1, 0),
                    Font = Enum.Font.GothamSemibold,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local textBox = make("TextBox", frame, {
                    Name = "Input",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -9, 0.5, 0),
                    Size = UDim2.new(0.54, 0, 0, 32),
                    BorderSizePixel = 0,
                    Text = default,
                    PlaceholderText = tostring(options.Placeholder or "Enter text..."),
                    TextSize = 13,
                    Font = Enum.Font.Gotham,
                    ClearTextOnFocus = options.ClearTextOnFocus == true,
                    MultiLine = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                setBackgroundRole(textBox, "Input")
                setTextRole(textBox, "Text")
                setPlaceholderRole(textBox, "Muted")
                addCorner(textBox, 6)
                local padding = Instance.new("UIPadding")
                padding.PaddingLeft = UDim.new(0, 8)
                padding.PaddingRight = UDim.new(0, 8)
                padding.Parent = textBox

                local element = registerElement(key, frame, default)
                element.Label = label
                element.Input = textBox
                element.Interactive = textBox
                function element:_setValue(newValue, silent)
                    local value = tostring(newValue or "")
                    local changed = value ~= self._value
                    self._value = value
                    window._values[key] = value
                    textBox.Text = value
                    if changed and not silent then
                        window:_fireValue(key, value)
                        safeCall(options.Callback, value, key, window)
                    end
                end
                track(element, textBox.FocusLost, function()
                    element:SetValue(textBox.Text)
                end)
                if options.FireOnInit ~= false then
                    window:_fireValue(key, default)
                    safeCall(options.Callback, default, key, window)
                end
                return element
            end
            section.Input = section.AddInput

            function section:AddDropdown(dropdownOptions)
                local options = readOptions(dropdownOptions)
                local title = tostring(firstSet(options, "Title", "Name") or "Dropdown")
                local description = firstSet(options, "Desc", "Description")
                local key = createKey(options, "Dropdown")
                local choices = options.Options or {}
                assert(type(choices) == "table" and #choices > 0, "Dropdown requires a non-empty Options array")
                local default = firstSet(options, "Default", "Value")
                if default == nil then default = choices[1] end

                local frame = make("Frame", items, {
                    Name = key,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    LayoutOrder = #section.Elements + 1,
                })
                local titleLabel = makeText(frame, title, 13, "Text", {
                    Name = "Title",
                    Position = UDim2.fromOffset(1, 0),
                    Size = UDim2.new(1, -2, 0, 20),
                    Font = Enum.Font.GothamSemibold,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local descriptionLabel
                if description and description ~= "" then
                    descriptionLabel = makeText(frame, description, 12, "Muted", {
                        Name = "Description",
                        Position = UDim2.fromOffset(1, 19),
                        Size = UDim2.new(1, -2, 0, 18),
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    })
                end
                local buttonY = description and 40 or 24
                local selectButton = make("TextButton", frame, {
                    Name = "Select",
                    Position = UDim2.fromOffset(0, buttonY),
                    Size = UDim2.new(1, 0, 0, 36),
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = true,
                })
                setBackgroundRole(selectButton, "Input")
                addCorner(selectButton, 6)
                local selectedLabel = makeText(selectButton, tostring(default), 13, "Text", {
                    Name = "SelectedValue",
                    Position = UDim2.fromOffset(9, 0),
                    Size = UDim2.new(1, -34, 1, 0),
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local arrow = makeText(selectButton, "⌄", 16, "Muted", {
                    Name = "Arrow",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -8, 0.5, 0),
                    Size = UDim2.fromOffset(20, 24),
                    TextXAlignment = Enum.TextXAlignment.Center,
                })
                local optionsFrame = make("Frame", frame, {
                    Name = "Options",
                    Position = UDim2.fromOffset(0, buttonY + 40),
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    Visible = false,
                })
                local optionsLayout = Instance.new("UIListLayout")
                optionsLayout.Padding = UDim.new(0, 4)
                optionsLayout.SortOrder = Enum.SortOrder.LayoutOrder
                optionsLayout.Parent = optionsFrame

                local element = registerElement(key, frame, default)
                element.Label = titleLabel
                element.Interactive = selectButton
                element.Options = table.clone(choices)
                local function setDropdownValue(value, silent)
                    local changed = value ~= element._value
                    element._value = value
                    window._values[key] = value
                    selectedLabel.Text = tostring(value)
                    if changed and not silent then
                        window:_fireValue(key, value)
                        safeCall(options.Callback, value, key, window)
                    end
                end
                function element:_setValue(newValue, silent)
                    setDropdownValue(newValue, silent)
                end
                for choiceIndex, choice in ipairs(choices) do
                    local choiceButton = make("TextButton", optionsFrame, {
                        Name = "Option" .. choiceIndex,
                        Size = UDim2.new(1, 0, 0, 30),
                        BorderSizePixel = 0,
                        Text = tostring(choice),
                        TextSize = 13,
                        Font = Enum.Font.Gotham,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        AutoButtonColor = true,
                        LayoutOrder = choiceIndex,
                    })
                    setBackgroundRole(choiceButton, "Button")
                    setTextRole(choiceButton, "Text")
                    addCorner(choiceButton, 5)
                    local choicePadding = Instance.new("UIPadding")
                    choicePadding.PaddingLeft = UDim.new(0, 9)
                    choicePadding.Parent = choiceButton
                    track(element, choiceButton.Activated, function()
                        if not element._enabled then return end
                        element:SetValue(choice)
                        optionsFrame.Visible = false
                        arrow.Text = "⌄"
                    end)
                end
                track(element, selectButton.Activated, function()
                    if not element._enabled then return end
                    optionsFrame.Visible = not optionsFrame.Visible
                    arrow.Text = optionsFrame.Visible and "⌃" or "⌄"
                end)
                if options.FireOnInit ~= false then
                    window:_fireValue(key, default)
                    safeCall(options.Callback, default, key, window)
                end
                return element
            end
            section.Dropdown = section.AddDropdown

            function section:AddKeybind(keybindOptions)
                local options = readOptions(keybindOptions)
                local title = tostring(firstSet(options, "Title", "Name") or "Keybind")
                local key = createKey(options, "Keybind")
                local default = options.Default or options.Value or Enum.KeyCode.Unknown
                assert(typeof(default) == "EnumItem" and default.EnumType == Enum.KeyCode, "Keybind Default must be an Enum.KeyCode")
                local frame = rowFrame(key, 44)
                local label = makeText(frame, title, 13, "Text", {
                    Name = "Title",
                    Position = UDim2.fromOffset(11, 0),
                    Size = UDim2.new(1, -115, 1, 0),
                    Font = Enum.Font.GothamSemibold,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local keyButton = make("TextButton", frame, {
                    Name = "KeyButton",
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -9, 0.5, 0),
                    Size = UDim2.fromOffset(92, 29),
                    BorderSizePixel = 0,
                    Text = default == Enum.KeyCode.Unknown and "None" or default.Name,
                    TextSize = 12,
                    Font = Enum.Font.GothamSemibold,
                    AutoButtonColor = true,
                })
                setBackgroundRole(keyButton, "Input")
                setTextRole(keyButton, "Text")
                addCorner(keyButton, 6)
                local element = registerElement(key, frame, default)
                element.Label = label
                element.Interactive = keyButton
                function element:_setValue(newValue, silent)
                    assert(typeof(newValue) == "EnumItem" and newValue.EnumType == Enum.KeyCode, "Keybind value must be an Enum.KeyCode")
                    local changed = newValue ~= self._value
                    self._value = newValue
                    window._values[key] = newValue
                    keyButton.Text = newValue == Enum.KeyCode.Unknown and "None" or newValue.Name
                    if changed and not silent then
                        window:_fireValue(key, newValue)
                        safeCall(options.Callback, newValue, key, window)
                    end
                end
                track(element, keyButton.Activated, function()
                    if element._enabled then
                        window._awaitingKeybind = element
                        keyButton.Text = "Press key..."
                    end
                end)
                if options.FireOnInit ~= false then
                    window:_fireValue(key, default)
                    safeCall(options.Callback, default, key, window)
                end
                return element
            end
            section.Keybind = section.AddKeybind

            function section:AddLabel(labelOptions)
                local options = readOptions(labelOptions)
                local title = tostring(firstSet(options, "Title", "Name", "Text") or "Label")
                local key = createKey(options, "Label")
                local frame = make("Frame", items, {
                    Name = key,
                    Size = UDim2.new(1, 0, 0, 28),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    LayoutOrder = #section.Elements + 1,
                })
                local label = makeText(frame, title, 13, "Muted", {
                    Name = "Text",
                    Size = UDim2.new(1, 0, 1, 0),
                    TextTruncate = Enum.TextTruncate.AtEnd,
                })
                local element = registerElement(key, frame, nil)
                element.Label = label
                return element
            end
            section.Label = section.AddLabel

            function section:AddParagraph(paragraphOptions)
                local options = readOptions(paragraphOptions)
                local title = tostring(firstSet(options, "Title", "Name") or "")
                local content = tostring(firstSet(options, "Content", "Desc", "Description") or "")
                local key = createKey(options, "Paragraph")
                local frame = make("Frame", items, {
                    Name = key,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    LayoutOrder = #section.Elements + 1,
                })
                setBackgroundRole(frame, "Button")
                addCorner(frame, 7)
                local titleLabel = makeText(frame, title, 13, "Text", {
                    Name = "Title",
                    Position = UDim2.fromOffset(10, 7),
                    Size = UDim2.new(1, -20, 0, title ~= "" and 20 or 0),
                    Font = Enum.Font.GothamSemibold,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Visible = title ~= "",
                })
                local contentLabel = makeText(frame, content, 12, "Muted", {
                    Name = "Content",
                    Position = UDim2.fromOffset(10, title ~= "" and 29 or 8),
                    Size = UDim2.new(1, -20, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    TextWrapped = true,
                    TextYAlignment = Enum.TextYAlignment.Top,
                })
                local element = registerElement(key, frame, nil)
                element.Label = titleLabel
                element.Content = contentLabel
                function element:SetContent(newContent)
                    contentLabel.Text = tostring(newContent or "")
                    return self
                end
                return element
            end
            section.Paragraph = section.AddParagraph

            function section:AddDivider(dividerOptions)
                local options = readOptions(dividerOptions)
                local key = createKey(options, "Divider")
                local frame = make("Frame", items, {
                    Name = key,
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0,
                    LayoutOrder = #section.Elements + 1,
                })
                setBackgroundRole(frame, "Border")
                local element = registerElement(key, frame, nil)
                return element
            end
            section.Divider = section.AddDivider

            function section:Destroy()
                for _, element in ipairs(table.clone(self.Elements)) do
                    element:Destroy()
                end
                for _, connection in ipairs(self._connections) do
                    if connection.Connected then connection:Disconnect() end
                end
                if self.Instance then self.Instance:Destroy() end
                for index, existing in ipairs(self.Tab.Sections) do
                    if existing == self then
                        table.remove(self.Tab.Sections, index)
                        break
                    end
                end
                if self.Tab._defaultSection == self then
                    self.Tab._defaultSection = nil
                end
            end

            table.insert(self.Sections, section)
            return section
        end
        tab.Section = tab.CreateSection

        local function defaultSection()
            if not tab._defaultSection then
                tab._defaultSection = tab:CreateSection({ Title = "" })
            end
            return tab._defaultSection
        end
        local function makeTabProxy(sectionMethod)
            return function(_, options)
                local section = defaultSection()
                return section[sectionMethod](section, options)
            end
        end
        for _, methodName in ipairs({ "Button", "Toggle", "Slider", "Input", "Dropdown", "Keybind", "Label", "Paragraph", "Divider" }) do
            local sectionMethod = "Add" .. methodName
            tab[methodName] = makeTabProxy(sectionMethod)
            tab[sectionMethod] = tab[methodName]
        end

        table.insert(self.Tabs, tab)
        track(tab, tabButton.Activated, function() tab:Select() end)
        if #self.Tabs == 1 or options.Selected then
            tab:Select()
        end
        return tab
    end
    window.Tab = window.CreateTab

    function window:CreateSection(options)
        local tab = self.SelectedTab
        assert(tab, "Create a tab before adding a section")
        return tab:CreateSection(options)
    end

    function window:GetValue(key)
        assert(type(key) == "string", "GetValue expects a key string")
        return self._values[key]
    end

    function window:SetValue(key, value, silent)
        assert(not self._destroyed, "Window has been destroyed")
        assert(type(key) == "string" and key ~= "", "SetValue expects a non-empty key string")
        local element = self._elements[key]
        if element and element._setValue then
            element:SetValue(value, silent)
        else
            local changed = self._values[key] ~= value
            self._values[key] = value
            if changed and not silent then
                self:_fireValue(key, value)
            end
        end
        return self
    end

    function window:GetControl(key)
        local element = self._elements[key]
        return element and element.Instance or nil
    end

    function window:GetElement(key)
        return self._elements[key]
    end

    function window:OnValueChanged(key, callback, fireImmediately)
        local connection = subscribe(self, "Values", key, callback)
        if fireImmediately then
            safeCall(callback, self._values[key], key, self)
        end
        return connection
    end

    function window:OnAction(key, callback)
        return subscribe(self, "Actions", key, callback)
    end

    function window:FireAction(key)
        assert(type(key) == "string" and key ~= "", "FireAction expects an action key")
        self:_fireAction(key)
        return self
    end

    function window:SetTitle(newTitle)
        self.Title = tostring(newTitle or "UniversalUI")
        titleLabel.Text = self.Title
        return self
    end

    function window:SetTheme(name)
        assert(UniversalUI._themes[name], "Unknown theme: " .. tostring(name))
        self.Theme = name
        screen:SetAttribute("Theme", name)
        self:_applyTheme()
        return self
    end

    function window:SetVisible(visible)
        assert(not self._destroyed, "Window has been destroyed")
        main.Visible = not not visible
        screen.Enabled = true
        return self
    end

    function window:Toggle()
        return self:SetVisible(not main.Visible)
    end

    function window:IsOpen()
        return screen.Enabled and main.Visible
    end

    function window:Focus()
        screen.Enabled = true
        main.Visible = true
        return self
    end

    function window:SetPosition(position)
        assert(typeof(position) == "UDim2", "SetPosition expects a UDim2")
        main.Position = position
        return self
    end

    function window:SetSize(size)
        assert(typeof(size) == "UDim2", "SetSize expects a UDim2")
        main.Size = size
        return self
    end

    function window:Notify(notification)
        assert(not self._destroyed, "Window has been destroyed")
        local options = type(notification) == "string" and { Content = notification } or (notification or {})
        local title = tostring(options.Title or "Notification")
        local content = tostring(options.Content or options.Message or "")
        local duration = math.max(tonumber(options.Duration) or 3, 0.5)
        local notificationType = tostring(options.Type or "Info")
        local accentRole = notificationType == "Success" and "Success" or (notificationType == "Error" and "Danger" or "Accent")

        self._notifyCount += 1
        local toast = make("Frame", screen, {
            Name = "Notification",
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -18, 0, 18 + (self._notifyCount - 1) * 76),
            Size = UDim2.fromOffset(300, 64),
            BorderSizePixel = 0,
            ZIndex = 50,
        })
        setBackgroundRole(toast, "Card")
        addCorner(toast, 9)
        local toastStroke = addStroke(toast, palette.Border, 1, 0)
        setStrokeRole(toastStroke, "Border")
        local accent = make("Frame", toast, {
            Name = "Accent",
            Size = UDim2.new(0, 4, 1, -16),
            Position = UDim2.fromOffset(8, 8),
            BorderSizePixel = 0,
            ZIndex = 51,
        })
        setBackgroundRole(accent, accentRole)
        addCorner(accent, 3)
        makeText(toast, title, 13, "Text", {
            Name = "Title",
            Position = UDim2.fromOffset(20, 8),
            Size = UDim2.new(1, -30, 0, 20),
            Font = Enum.Font.GothamSemibold,
            ZIndex = 51,
        })
        makeText(toast, content, 12, "Muted", {
            Name = "Content",
            Position = UDim2.fromOffset(20, 29),
            Size = UDim2.new(1, -30, 0, 27),
            TextWrapped = true,
            TextYAlignment = Enum.TextYAlignment.Top,
            ZIndex = 51,
        })
        task.delay(duration, function()
            if toast.Parent then toast:Destroy() end
        end)
        return toast
    end

    local function cleanup()
        if window._cleaned then return end
        window._cleaned = true
        window._destroyed = true
        for _, connection in ipairs(table.clone(window._connections)) do
            if connection.Connected then connection:Disconnect() end
        end
        for _, connection in ipairs(table.clone(window._subscriptions)) do
            connection:Disconnect()
        end
        table.clear(window._connections)
        table.clear(window._subscriptions)
        removeWindowFromLibrary(window)
    end

    function window:Destroy()
        if not self._destroyed then
            screen:Destroy()
            cleanup()
        end
        return nil
    end

    table.insert(self._windows, window)
    track(window, closeButton.Activated, function() window:SetVisible(false) end)
    track(window, userInput.InputBegan, function(input, processed)
        if processed or self._destroyed then return end
        if self._awaitingKeybind then
            if input.KeyCode ~= Enum.KeyCode.Unknown then
                local target = self._awaitingKeybind
                self._awaitingKeybind = nil
                target:SetValue(input.KeyCode)
            end
            return
        end
        if userInput:GetFocusedTextBox() then return end
        if input.KeyCode == self._toggleKey then
            self:Toggle()
        end
    end)

    local dragging = false
    local dragOrigin
    local startPosition
    track(window, header.InputBegan, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragOrigin = input.Position
            startPosition = main.Position
        end
    end)
    track(window, userInput.InputChanged, function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local delta = input.Position - dragOrigin
            main.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
    track(window, userInput.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    track(window, screen.Destroying, cleanup)

    return window
end

return UniversalUI
