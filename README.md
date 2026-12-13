# UniversalUI 2.0

`UniversalUI.lua` เป็น UI library ฝั่ง client ที่เริ่มต้นด้วยหน้าต่างเปล่า ไม่มีแท็บหรือปุ่มสำเร็จรูป คุณสร้างแท็บ/section/control เองจาก caller script ได้ในรูปแบบคล้าย WindUI

## โหลด library

```lua
local LIBRARY_URL = "https://raw.githubusercontent.com/rickhub940-ai/RickHUB.lua/arena/bcbe96a1-rickhub-lua/UniversalUI.lua"
local UniversalUI = loadstring(game:HttpGet(LIBRARY_URL))()
```

ใช้ลิงก์ branch ด้านบนระหว่างที่ยังไม่ merge เข้า `main`; หลัง merge แล้วค่อยเปลี่ยน URL เป็น `/main/UniversalUI.lua` ได้ ตัวอย่างเต็มอยู่ใน `UniversalUI_Loadstring_Caller.lua`

## สร้าง UI ของตัวเอง

```lua
local Window = UniversalUI:CreateWindow({
    Title = "My Hub",
    Theme = "Dark",
    Size = UDim2.fromOffset(760, 500),
    ToggleKey = Enum.KeyCode.RightControl,
    Callbacks = {
        AutoFarm = function(value, key, window)
            print(key, value)
        end,
    },
    Actions = {
        ScanSpawns = function(window, key)
            window:Notify({ Title = "Done", Content = "Scan finished", Type = "Success" })
        end,
    },
})

local Tab = Window:CreateTab({ Title = "Farm", Icon = "⚙" })
local Section = Tab:CreateSection({ Title = "Automation" })

Section:AddToggle({ Key = "AutoFarm", Title = "Auto Farm", Default = false })
Section:AddButton({ Key = "ScanSpawns", Title = "Scan Spawns" })
Section:AddSlider({ Key = "Speed", Title = "Speed", Min = 1, Max = 100, Default = 25 })
```

ปุ่มจะเรียก `Actions[key]` ตาม `Key` ของปุ่ม ส่วน Toggle/Slider/Dropdown/Input/Keybind จะเรียก `Callbacks[key]` เมื่อค่าเปลี่ยน และเรียกตอนสร้างครั้งแรกด้วย (กำหนด `FireOnInit = false` เพื่อปิดการเรียกครั้งแรก) สามารถใส่ `Callback = function(...) ... end` แยกใน options ของคอนโทรลได้ด้วย

## API ที่ใช้สร้างคอนโทรล

```lua
local Tab = Window:CreateTab({ Title = "Settings" })
local Section = Tab:CreateSection("General")

Section:AddButton({ Key = "Apply", Title = "Apply", Callback = function(window, key) end })
Section:AddToggle({ Key = "Enabled", Title = "Enabled", Default = true, Callback = function(value) end })
Section:AddSlider({ Key = "Amount", Title = "Amount", Min = 0, Max = 100, Step = 1, Default = 10 })
Section:AddDropdown({ Key = "Mode", Title = "Mode", Options = { "A", "B" }, Default = "A" })
Section:AddInput({ Key = "Name", Title = "Name", Placeholder = "Type here", Default = "" })
Section:AddKeybind({ Key = "Hotkey", Title = "Hotkey", Default = Enum.KeyCode.Unknown })
Section:AddLabel({ Key = "Hint", Text = "Custom label" })
Section:AddParagraph({ Title = "Info", Content = "Description text" })
Section:AddDivider()
```

WindUI-style aliases ก็ใช้ได้: `Window:Tab(...)`, `Tab:Section(...)`, `Tab:Button(...)`, `Tab:Toggle(...)`, `Tab:Slider(...)`, `Tab:Dropdown(...)` เป็นต้น ถ้าเพิ่ม control ผ่าน Tab โดยตรง library จะสร้าง section เปล่าให้โดยอัตโนมัติ

## ค่าของ controls และ events

```lua
Window:SetValue("Amount", 30)
print(Window:GetValue("Amount"))

local instance = Window:GetControl("Amount")
local element = Window:GetElement("Amount")
element:SetValue(50)
print(element:GetValue())

element:SetVisible(false)
element:SetEnabled(false)
element:Destroy()

local changed = Window:OnValueChanged("Amount", function(value, key, window)
    print(key, value)
end, true) -- true = เรียกทันทีหนึ่งครั้ง

local action = Window:OnAction("Apply", function(window, key)
    print(key, "clicked")
end)
changed:Disconnect()
action:Disconnect()
```

## เมธอดอื่น

- Library: `GetThemes()`, `AddTheme(spec)`, `SetTheme(name)`, `CreateWindow(config)`
- Window: `CreateTab(config)`, `CreateSection(config)`, `GetValue(key)`, `SetValue(key, value)`, `GetControl(key)`, `GetElement(key)`
- Window events: `OnValueChanged(key, callback, fireImmediately)`, `OnAction(key, callback)`, `FireAction(key)`
- Window settings: `SetTitle(title)`, `SetTheme(name)`, `SetSize(UDim2)`, `SetPosition(UDim2)`, `SetVisible(boolean)`, `Toggle()`, `IsOpen()`, `Focus()`, `Notify(options)`, `Destroy()`
- Tab: `CreateSection(config)`, `Select()`, `SetTitle(title)`, `Destroy()`
- Section: `AddButton`, `AddToggle`, `AddSlider`, `AddDropdown`, `AddInput`, `AddKeybind`, `AddLabel`, `AddParagraph`, `AddDivider`

Theme ใหม่เพิ่มได้ด้วย `UniversalUI:AddTheme({ Name = "MyTheme", Base = "Dark", Accent = Color3.fromRGB(255, 180, 65) })`
