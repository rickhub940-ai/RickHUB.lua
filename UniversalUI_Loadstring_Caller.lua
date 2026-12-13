-- Full client-side example for the public UniversalUI API.
-- Replace LIBRARY_URL with the Raw URL where you host UniversalUI.lua.

local LIBRARY_URL = "https://raw.githubusercontent.com/rickhub940-ai/RickHUB.lua/arena/bcbe96a1-rickhub-lua/UniversalUI.lua"
local source = game:HttpGet(LIBRARY_URL)
local UniversalUI = assert(loadstring(source, "UniversalUI"))()

-- Library properties and methods.
print("UniversalUI version:", UniversalUI.Version)
for _, themeName in ipairs(UniversalUI:GetThemes()) do
    print("Built-in theme:", themeName)
end

-- AddTheme is currently a fixed-preset placeholder in this reference build:
-- Studio is already built in; arbitrary custom palettes are not supported here.
-- UniversalUI:AddTheme({ Name = "Studio" })

local Window = UniversalUI:CreateWindow({
    Title = "My Hub",
    Theme = "Dark",

    -- Value callbacks receive (newValue, key, window) and fire once at startup.
    Callbacks = {
        SpeedBoost = function(enabled, key, window)
            print(key, enabled)
            -- Add your own enable / disable code here.
        end,
        WalkSpeed = function(value, key, window)
            print(key, value)
            -- Add your own slider logic here.
        end,
    },

    -- Action callbacks receive (window, key), after the built-in action runs.
    Actions = {
        ResetMovement = function(window, key)
            print(key, "clicked")
            -- Add your own button action here.
        end,
    },
})

-- Apply a theme to every currently open UniversalUI window.
UniversalUI:SetTheme("Dark")

-- Read and write values. These names refer to controls already in the reference UI.
local walkSpeed = Window:GetValue("WalkSpeed")
print("Current WalkSpeed:", walkSpeed)
Window:SetValue("WalkSpeed", 24)

-- GetControl returns the matching Roblox UI instance, or nil if it does not exist.
local speedControl = Window:GetControl("SpeedBoost")
print("Speed control:", speedControl)

-- Subscribe after window creation. The optional third argument fires immediately.
local jumpConnection = Window:OnValueChanged("JumpPower", function(value, key, window)
    print(key, "changed to", value)
end, true)

local buttonConnection = Window:OnAction("DemoButton", function(window, key)
    print(key, "was clicked")
end)

-- Window appearance and visibility APIs.
Window:SetTitle("My Custom Hub")
Window:SetTheme("Light")
Window:SetSize(UDim2.fromOffset(900, 480))
Window:SetPosition(UDim2.fromOffset(80, 80))

Window:SetVisible(false)
print("Open?", Window:IsOpen())
Window:Toggle() -- toggles visibility
Window:Focus()  -- makes the window visible and focuses it

-- Disconnect event subscriptions when no longer needed.
-- jumpConnection:Disconnect()
-- buttonConnection:Disconnect()

-- Destroy the window when finished. Uncomment to close it immediately:
-- Window:Destroy()
