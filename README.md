# UniversalUI

`UniversalUI.lua` เป็น UI library ฝั่ง client สำหรับโหลดแบบ `loadstring` โดยไฟล์จะ `return` ตาราง library กลับมา สามารถเรียกสร้างหน้าต่างด้วย `UniversalUI:CreateWindow(...)` แล้วผูกฟังก์ชันของคุณเข้ากับปุ่มและสวิตช์ที่มีอยู่ได้

## วิธีเรียกใช้

แก้ `LIBRARY_URL` ใน [`UniversalUI_Loadstring_Caller.lua`](UniversalUI_Loadstring_Caller.lua) ให้เป็น Raw URL ของไฟล์ `UniversalUI.lua` ที่คุณโฮสต์ไว้ แล้วเรียกจาก client context:

```lua
local UniversalUI = loadstring(game:HttpGet(LIBRARY_URL))()

local Window = UniversalUI:CreateWindow({
    Title = "My Hub",
    Theme = "Dark",
})
```

ดูตัวอย่างเต็มได้ใน `UniversalUI_Loadstring_Caller.lua`

## ใส่ฟังก์ชันของคุณเอง

ใช้ `Callbacks` สำหรับสวิตช์/สไลเดอร์ และ `Actions` สำหรับปุ่มคำสั่ง:

```lua
local Window = UniversalUI:CreateWindow({
    Title = "My Hub",
    Theme = "Dark",
    Callbacks = {
        SpeedBoost = function(enabled, key, window)
            -- ใส่โค้ดเปิด/ปิดฟังก์ชันของคุณตรงนี้
        end,
        WalkSpeed = function(value, key, window)
            -- ใส่โค้ดที่ใช้ค่าจากสไลเดอร์ตรงนี้
        end,
    },
    Actions = {
        ResetMovement = function(window, key)
            -- ใส่โค้ดเมื่อกดปุ่มตรงนี้
        end,
    },
})
```

Callback จะถูกเรียกผ่าน `pcall`; ถ้าโค้ด callback มี error จะ `warn` โดยไม่ทำให้ UI หยุดทำงาน ค่า callback ของ `Callbacks` จะถูกเรียกหนึ่งครั้งตอนสร้างหน้าต่างด้วยค่าปัจจุบัน และเรียกซ้ำเมื่อค่ามีการเปลี่ยน ส่วน `Actions` จะทำงานหลังจาก action ภายในของ UI

เพิ่ม callback หรืออ่าน/เปลี่ยนค่าได้หลังสร้างหน้าต่าง:

```lua
Window:OnValueChanged("JumpPower", function(value, key, window)
    print(key, value)
end, true) -- true คือเรียกทันทีหนึ่งครั้งด้วยค่าปัจจุบัน

Window:OnAction("DemoButton", function(window, key)
    print(key, "clicked")
end)

local speed = Window:GetValue("WalkSpeed")
Window:SetValue("WalkSpeed", 24)
```

`OnValueChanged` และ `OnAction` คืนค่า connection ที่เรียก `:Disconnect()` ได้ ส่วน `Window:GetControl(name)` ใช้หา Instance ของคอนโทรลที่มีอยู่

## คีย์ของคอนโทรล

ตัวอย่างคีย์ค่าที่มีให้ เช่น `Aimbot`, `SpeedBoost`, `ESPPlayers`, `WalkSpeed`, `JumpPower`, `FlyHack`, `InfiniteJump`, `UISize`, `Animations` รวมถึงคอนโทรลในหน้า `API` และ `3D` ส่วนคีย์ของ action เช่น `ResetMovement`, `ResetAbilities`, `ResetIndicators`, `ResetDisplay`, `Center`, `Fit`, `Collapse`, `Hide`, `GoHome` และ `DemoButton`

เวอร์ชันนี้เป็น UI ตัวอย่างที่มีหน้าและคอนโทรลกำหนดไว้แล้ว สามารถผูก logic ของคุณกับคอนโทรลเหล่านี้ผ่าน callbacks ได้ หากต้องการเพิ่มหน้า/คอนโทรลที่มองเห็นได้ ต้องต่อยอด `buildScreen()` และ `attach()` ใน `UniversalUI.lua`

## เมธอดของหน้าต่าง

- `Window:SetTitle(title)`
- `Window:SetTheme(name)`
- `Window:SetVisible(boolean)`, `Window:Toggle()`, `Window:IsOpen()`, `Window:Focus()`
- `Window:SetPosition(UDim2)`, `Window:SetSize(UDim2)`
- `Window:GetValue(key)`, `Window:SetValue(key, value)`, `Window:GetControl(name)`
- `Window:OnValueChanged(key, callback, fireImmediately)`, `Window:OnAction(key, callback)`
- `Window:Destroy()`

`UniversalUI:GetThemes()` ใช้ดูชื่อธีมที่มี และ `UniversalUI:SetTheme(name)` ใช้เปลี่ยนธีมของหน้าต่างที่เปิดอยู่ `UniversalUI:AddTheme(spec)` ใน reference build นี้ยังไม่รองรับการเพิ่ม palette ใหม่; ยอมรับเฉพาะชื่อ `Studio` ที่เป็นธีม built-in อยู่แล้ว ส่วนชื่ออื่นจะแจ้ง error

`UniversalUI_Loadstring_Caller.lua` แสดงตัวอย่างการเรียก API ของ library และ window รวมถึงการ subscribe/disconnect callbacks และเมธอดควบคุมหน้าต่าง
