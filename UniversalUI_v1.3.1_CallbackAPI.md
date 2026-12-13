# UniversalUI v1.3.1 — Callback API

This is a callback API update to the supplied UniversalUI v1.3 source. The repository's main `UniversalUI.lua` (v2.0.0) is unchanged. Callback/action tables only register functions; they do **not** create visible controls. Create each control explicitly in your caller script.

## Register callbacks when creating a window

Every value control that should use a keyed callback needs a matching `Flag` (or `Key`). Every button/keybind action needs a matching `Flag`/`Key` as well.

```lua
local Window = UniversalUI:CreateWindow({
    Callbacks = {
        AutoFarm = function(value, key, window, element)
            print(key, value)
        end,
    },
    Actions = {
        RunScan = function(window, key, element)
            print(key, "activated")
        end,
    },
})

local Tab = Window:Tab({ Title = "Main" })
local Section = Tab:Section({ Title = "Controls" })

local toggle = Section:Toggle({
    Flag = "AutoFarm",
    Title = "Auto Farm",
    Default = false,
})

local button = Section:Button({
    Key = "RunScan", -- Key is an alias for Flag
    Title = "Run Scan",
})
```

`Callbacks` run when a keyed value control changes. `Actions` run when a keyed Button is clicked, when a keyed Keybind is pressed, or when `Window:FireAction(key)` is called. Value callbacks receive `(value, key, window, element)`; action callbacks receive `(window, key, element)`.

## Replace or clear a callback after creation

```lua
Window:SetCallback("AutoFarm", function(value, key, window, element)
    print("replacement value handler", value)
end)

Window:SetAction("RunScan", function(window, key, element)
    print("replacement action handler")
end)

local valueHandler = Window:GetCallback("AutoFarm")
local actionHandler = Window:GetAction("RunScan")

Window:SetCallback("AutoFarm", nil) -- clear only the keyed value callback
Window:SetAction("RunScan", nil)  -- clear only the keyed action callback
```

Keys may be strings or numbers; they are normalized to strings. `SetCallback` and `SetAction` return the window for chaining. A callback can be registered before its control is created.

## Replace one control's inline callback

Each returned element also supports `SetCallback` and `GetCallback`:

```lua
toggle:SetCallback(function(value, element)
    print("toggle-local callback", value)
end)

button:SetCallback(function(element)
    print("button-local callback")
end)

toggle:SetCallback(nil) -- clear the inline callback
```

`Window:SetElementCallback(keyOrTitle, callback)` is the equivalent lookup helper; it returns `true` if an element was found and updated, otherwise `false`.

Inline and keyed callbacks are independent. If both are registered, both run. For a Keybind, the inline callback receives `(keyCode, element)` when the bound key is pressed; the keyed entry is dispatched through `Actions`.

```lua
Window:FireAction("RunScan") -- dispatch without clicking the button
```

Use `element:SetValue(value, false)` or `Window:SetValue(key, value, false)` to update a value without firing either its inline or keyed value callback.
