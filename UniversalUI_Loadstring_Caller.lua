-- UniversalUI example: the library starts blank; all tabs and controls are added here.
-- Replace LIBRARY_URL with the Raw URL for your hosted UniversalUI.lua.

local LIBRARY_URL = "https://raw.githubusercontent.com/rickhub940-ai/RickHUB.lua/arena/bcbe96a1-rickhub-lua/UniversalUI.lua"
local source = game:HttpGet(LIBRARY_URL)
local UniversalUI = assert(loadstring(source, "UniversalUI"))()

print("UniversalUI version:", UniversalUI.Version)
print("Themes:", table.concat(UniversalUI:GetThemes(), ", "))

-- Optional custom theme. Theme colors are Color3 values.
UniversalUI:AddTheme({
    Name = "Rick",
    Base = "Dark",
    Accent = Color3.fromRGB(255, 180, 65),
    Background = Color3.fromRGB(15, 13, 12),
})

local Window = UniversalUI:CreateWindow({
    Title = "My Hub",
    Theme = "Rick",
    Size = UDim2.fromOffset(760, 500),
    ToggleKey = Enum.KeyCode.RightControl,

    -- Callbacks are matched to controls by their Key.
    Callbacks = {
        AutoFarm = function(value, key, window)
            print(key, value)
            -- Add your own code here.
        end,
        StatAmount = function(value, key, window)
            print(key, value)
        end,
        Prediction = function(value, key, window)
            print(key, value)
        end,
    },

    -- Actions are matched to buttons by their Key.
    Actions = {
        ScanSpawns = function(window, key)
            window:Notify({
                Title = "Scan complete",
                Content = "Add your own result here.",
                Type = "Success",
                Duration = 3,
            })
        end,
    },
})

-- Add a tab and sections. The library creates no preset tabs or buttons.
local FarmTab = Window:CreateTab({ Title = "Farm", Icon = "⚙" })
local FarmSection = FarmTab:CreateSection({ Title = "Automation" })
FarmSection:AddToggle({
    Key = "AutoFarm",
    Title = "Auto Farm",
    Desc = "Enable or disable your own routine",
    Default = false,
})
FarmSection:AddToggle({ Key = "AutoChest", Title = "Auto Chest", Default = false })
FarmSection:AddButton({ Key = "ScanSpawns", Title = "Scan Spawns" })
FarmSection:AddDivider()
FarmSection:AddParagraph({
    Title = "Add your code",
    Content = "Use the callbacks above to connect your own logic to these controls.",
})

local StatsTab = Window:CreateTab({ Title = "Stats", Icon = "▤" })
local StatsSection = StatsTab:CreateSection("Upgrade")
StatsSection:AddToggle({ Key = "AutoStats", Title = "Auto Stats", Default = false })
StatsSection:AddSlider({
    Key = "StatAmount",
    Title = "Amount",
    Min = 1,
    Max = 100,
    Step = 1,
    Default = 1,
})
StatsSection:AddSlider({
    Key = "StatDelay",
    Title = "Delay",
    Min = 0.05,
    Max = 1,
    Step = 0.05,
    Default = 0.1,
})
StatsSection:AddDropdown({
    Key = "StatType",
    Title = "Stat type",
    Options = { "Melee", "Defense", "Sword", "Gun", "Fruit" },
    Default = "Melee",
})
StatsSection:AddInput({
    Key = "PresetName",
    Title = "Preset name",
    Placeholder = "Type a name",
    Default = "",
})
StatsSection:AddKeybind({
    Key = "StatsKeybind",
    Title = "Stats shortcut",
    Default = Enum.KeyCode.Unknown,
})
StatsSection:AddLabel({ Key = "StatsHint", Text = "Controls are defined by this caller script." })

local VisualTab = Window:Tab({ Title = "Visual", Icon = "◉" }) -- WindUI-style alias
local VisualSection = VisualTab:Section({ Title = "Aim settings" })
VisualSection:Toggle({ Key = "SilentAim", Title = "Silent Aim", Default = false })
VisualSection:Toggle({ Key = "ShowFOV", Title = "Show FOV", Default = false })
VisualSection:Toggle({ Key = "ShowLine", Title = "Show Target Line", Default = false })
VisualSection:Toggle({ Key = "TeamCheck", Title = "Team Check", Default = false })
VisualSection:Slider({ Key = "FOVSize", Title = "FOV size", Min = 10, Max = 500, Step = 1, Default = 150 })
VisualSection:Slider({ Key = "Prediction", Title = "Prediction", Min = 0, Max = 0.5, Step = 0.01, Default = 0.12 })
VisualSection:Dropdown({
    Key = "HitPart",
    Title = "Hit part",
    Options = { "HumanoidRootPart", "Head" },
    Default = "HumanoidRootPart",
})

-- UniversalUI and Window APIs.
UniversalUI:SetTheme("Rick") -- changes the default and all current windows
Window:SetTitle("My Custom Hub")
Window:SetTheme("Dark")
Window:SetSize(UDim2.fromOffset(760, 500))
Window:SetPosition(UDim2.fromOffset(80, 80))

local amount = Window:GetValue("StatAmount")
Window:SetValue("StatAmount", amount or 1)
local amountControl = Window:GetControl("StatAmount")
local amountElement = Window:GetElement("StatAmount")
print("Amount control:", amountControl, amountElement and amountElement:GetValue())

local valueConnection = Window:OnValueChanged("AutoFarm", function(value, key, window)
    print(key, "changed to", value)
end, true)
local actionConnection = Window:OnAction("ScanSpawns", function(window, key)
    print("Action observed:", key)
end)

Window:Notify({ Title = "Ready", Content = "Add your own controls and callbacks.", Type = "Info" })
print("Window open:", Window:IsOpen())

-- Other lifecycle methods; call these when needed:
-- Window:SetVisible(false)
-- Window:Toggle()
-- Window:Focus()
-- valueConnection:Disconnect()
-- actionConnection:Disconnect()
-- Window:FireAction("ScanSpawns")
-- Window:Destroy()
