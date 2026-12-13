-- Example for UniversalUI 1.3.1 keyed callbacks/actions and runtime replacement.
-- Replace this URL with the raw URL of the library file in your own repository/branch.
local LIBRARY_URL = "https://raw.githubusercontent.com/rickhub940-ai/RickHUB.lua/arena/bcbe96a1-rickhub-lua/UniversalUI_v1.3.1.lua"
local UniversalUI = loadstring(game:HttpGet(LIBRARY_URL))()

-- Callback maps register handlers only; they do not create controls.
local Window = UniversalUI:CreateWindow({
    Title = "Callback API example",
    Callbacks = {
        AutoFarm = function(value, key, window, element)
            print("Value changed:", key, value, element)
        end,
    },
    Actions = {
        RunScan = function(window, key, element)
            print("Action fired:", key, element)
        end,
    },
})

local Tab = Window:Tab({ Title = "Main" })
local Section = Tab:Section({ Title = "Controls" })

local autoFarm = Section:Toggle({
    Flag = "AutoFarm",
    Title = "Auto Farm",
    Default = false,
})

local scanButton = Section:Button({
    Key = "RunScan", -- Key is an alias for Flag
    Title = "Run Scan",
})

-- Replace the window-level value callback at any time; nil removes it.
Window:SetCallback("AutoFarm", function(value, key, window, element)
    print("Updated callback:", key, value)
end)

-- Replace the window-level action callback at any time; nil removes it.
Window:SetAction("RunScan", function(window, key, element)
    print("Updated action:", key, element)
end)

-- Or change just this control's inline Callback.
autoFarm:SetCallback(function(value, element)
    print("Control-local toggle callback:", value)
end)

scanButton:SetCallback(function(element)
    print("Control-local button callback:", element)
end)

-- The two layers are independent: clearing a keyed callback keeps an inline one.
Window:SetCallback("AutoFarm", nil)

-- Optional helpers:
-- autoFarm:SetCallback(nil)                 -- clear this control's inline callback
-- Window:GetCallback("AutoFarm")            -- get keyed value callback
-- Window:GetAction("RunScan")               -- get keyed action callback
-- Window:SetElementCallback("AutoFarm", fn) -- set inline callback by key/title; returns true if found
-- Window:FireAction("RunScan")              -- invoke a keyed action without clicking its control
