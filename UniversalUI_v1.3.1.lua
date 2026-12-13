-- UniversalUI 1.3.1 • original v1.3 library plus keyed callback/action replacement APIs.
-- UI library only: component callbacks are caller supplied; this module changes no gameplay.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local UniversalUI = { Version = "1.3.1", Themes = {}, Theme = "Dark", _windows = {}, _toasts = {} }
local function rgb(hex)
    hex = hex:gsub("#", "")
    return Color3.fromRGB(tonumber(hex:sub(1,2),16),tonumber(hex:sub(3,4),16),tonumber(hex:sub(5,6),16))
end
local function palette(bg,surface,card,outlineColor,textColor,sub,accent,buttonColor,icon,input,accentSoft,success,warning,danger)
    local accentValue=rgb(accent)
    return {
        Background=rgb(bg),Surface=rgb(surface),Card=rgb(card),Outline=rgb(outlineColor),Text=rgb(textColor),SubText=rgb(sub),
        Accent=accentValue,AccentSoft=rgb(accentSoft or buttonColor),Button=rgb(buttonColor),Icon=rgb(icon),Input=rgb(input),
        Success=rgb(success or "55C69A"),Warning=rgb(warning or "EAB86A"),Danger=rgb(danger or "E77982"),
        GradientTop=rgb(card),GradientBottom=rgb(bg),Glow=accentValue,
    }
end
local builtin={
    Dark=palette("0B0B0B","141414","1C1C1C","353535","F5F5F5","A8A8A8","BEBEBE","292929","222222","111111","303030"),
    Light=palette("F3F5F8","FFFFFF","F9FAFC","DCE2EB","202938","69778A","546FD0","EDF1F7","58677D","F5F7FA","E4EAF9"),
    Rose=palette("140D12","1C121A","271923","49313F","FFF5F8","C9AEBB","D78BA8","35212D","F0C7D5","180F15","422D3A"),
    Plant=palette("09110D","111B15","19271E","33483A","F1FAF3","A6B9AA","83BD91","203329","BDE2C4","0D1711","273C2D"),
    Indigo=palette("0C0B17","151426","1E1D32","393750","F5F2FF","B2AEC9","A49AF0","292740","D0CAFF","11101D","37334F"),
    Sky=palette("091219","121F29","192B37","354F5E","F1F8FC","A8BFCE","71B7D5","203744","C1E5F3","0D1921","294555"),
    Violet=palette("110D18","1B1424","281D33","473553","FAF4FF","C3B1D0","BB91D6","34263E","E4C8EE","15101D","45344F"),
    Amber=palette("120F0A","1D180F","292215","4C3E29","FFF8EA","CBBE9D","D6A956","382D1C","F2D69D","171208","443722"),
    Midnight=palette("080F1A","101A29","17253A","2E4059","F1F5FF","A4B3C8","79A7E8","1B2B42","C5D9F5","0C1522","233954"),
    Graphite=palette("101215","181C21","20262D","3A424B","F4F5F6","A9B0B8","B5C0CC","292F36","D3DAE2","14181D","353C44"),
    Ocean=palette("071216","0D1B20","14262C","2B454B","EEF8F6","A3BCB7","78B5A9","1A3235","BFE5DA","0B171A","24403E"),
    Mocha=palette("140F0C","1E1713","2A211B","4B3D34","F8F2EB","C8B7A6","C49B76","382B23","E5D2BC","18120F","44362C"),
    Emerald=palette("09120F","111D18","192921","354B3E","F0F8F2","A8BDAF","83C59B","20362A","C4E6CE","0D1812","294234"),
    Pearl=palette("F1F1ED","FBFBF8","FFFFFF","DADBD4","242721","70766B","6D8067","E9ECE4","52604C","F5F5F0","E3E8DE"),
    Aurora=palette("090E18","101A2A","18263A","30445E","F3F7FF","A7B8D0","70E1CF","263D50","20354A","D7E9FF","0D1623","4BA98B","E7B96B","E77E91"),
    Prism=palette("100B15","1A1422","251A30","4A3553","FFF6FF","CFB8D3","F18BC5","5C3262","402447","F3D9FB","17101C","77D7A4","F0BF69","F0809B"),
}
builtin.Prism.GradientTop=rgb("3D2347");builtin.Prism.GradientBottom=rgb("120C18");builtin.Prism.Glow=builtin.Prism.Accent
for name,value in pairs(builtin) do UniversalUI.Themes[name]=value end
local function clone(t)
    local out={}; for k,v in pairs(t) do out[k]=v end; return out
end
local function create(class,parent,props)
    local o=Instance.new(class)
    for k,v in pairs(props or {}) do o[k]=v end
    o.Parent=parent
    return o
end
local function corner(o,n)
    create("UICorner",o,{CornerRadius=UDim.new(0,n or 9)})
end
local function outline(o,color,thickness)
    return create("UIStroke",o,{Color=color,Thickness=thickness or 1,Transparency=0.12})
end
local function text(parent,str,size,color,bold)
    return create("TextLabel",parent,{BackgroundTransparency=1,Text=tostring(str or ""),TextColor3=color,TextSize=size or 14,
        Font=bold and Enum.Font.GothamBold or Enum.Font.Gotham,TextXAlignment=Enum.TextXAlignment.Left,
        TextYAlignment=Enum.TextYAlignment.Center,TextTruncate=Enum.TextTruncate.AtEnd})
end
local function button(parent,str,color,fg)
    local b=create("TextButton",parent,{AutoButtonColor=false,Text=tostring(str or ""),TextColor3=fg,TextSize=14,Font=Enum.Font.GothamMedium,
        BackgroundColor3=color,BorderSizePixel=0})
    corner(b,8); return b
end
local WindIcons={
    crosshair="rbxassetid://134242818164054",footprints="rbxassetid://139192589041315",box="rbxassetid://101768155599700",
    info="rbxassetid://124560466474914",["sliders-horizontal"]="rbxassetid://85538382643347",["move-up"]="rbxassetid://84505444262658",
    wind="rbxassetid://114551690399915",["arrow-up-to-line"]="rbxassetid://108818207813537",house="rbxassetid://98755624629571",
    ["user-round"]="rbxassetid://136485052187963",eye="rbxassetid://100033680381365",["panels-top-left"]="rbxassetid://79858853850600",
    settings="rbxassetid://80758916183665",["rotate-ccw"]="rbxassetid://110116685948665",star="rbxassetid://136141469398409",
    sparkles="rbxassetid://138635884129147",search="rbxassetid://121018724060431",["chevron-down"]="rbxassetid://134243273101015",
}
local IconAliases={home="house",run="footprints",player="user-round",layout="panels-top-left",sliders="sliders-horizontal",target="crosshair",visual="eye"}
function UniversalUI:GetIcon(name)
    if type(name)=="number" then return "rbxassetid://"..tostring(name) end
    if type(name)~="string" then return nil end
    if name:match("^rbxassetid://%d+$") then return name end
    local pack,icon=name:match("^([^:]+):(.+)$")
    if pack and pack~="lucide" then return nil end
    icon=IconAliases[pack and icon or name] or (pack and icon or name)
    return WindIcons[icon]
end
local function safeCallback(fn,...)
    if type(fn)=="function" then
        local ok,err=pcall(fn,...)
        if not ok then warn("[UniversalUI callback] "..tostring(err)) end
    end
end
local function normalizeCallbackKey(key,apiName)
    assert(type(key)=="string" or type(key)=="number",apiName.." expects a string or number key")
    key=tostring(key)
    assert(key~="",apiName.." expects a non-empty key")
    return key
end
local function copyCallbackMap(source,apiName)
    assert(source==nil or type(source)=="table",apiName.." must be a table")
    local result={}
    for key,callback in pairs(source or {}) do
        key=normalizeCallbackKey(key,apiName)
        assert(type(callback)=="function",apiName.."['"..key.."'] must be a function")
        result[key]=callback
    end
    return result
end
local function themeOf(self)
    return UniversalUI.Themes[(self and self.Theme) or UniversalUI.Theme] or UniversalUI.Themes.Dark
end
local function addGradient(o,window,topKey,bottomKey,rotation)
    local p=themeOf(window)
    local gradient=create("UIGradient",o,{Rotation=rotation or 90,Color=ColorSequence.new(p[topKey],p[bottomKey])})
    table.insert(window._gradients,{Object=gradient,Top=topKey,Bottom=bottomKey})
    return gradient
end
local function addEditableAmbient(window,parent)
    local allocated
    local ok,result=pcall(function()
        local assetService=game:GetService("AssetService")
        local size=Vector2.new(128,72)
        local image=assetService:CreateEditableImage({Size=size});allocated=image
        local pixels=buffer.create(128*72*4)
        local function paint()
            local p=themeOf(window)
            for y=0,71 do for x=0,127 do
                local nx,ny=x/127,y/71
                local g1=math.exp(-(((nx-.22)/.34)^2+((ny-.12)/.75)^2)*2.4)
                local g2=math.exp(-(((nx-.82)/.32)^2+((ny-.28)/.8)^2)*2.2)
                local g3=math.exp(-(((nx-.55)/.58)^2+((ny-.9)/.3)^2)*3.1)
                local mix=math.clamp(g2*.45+g3*.3,0,1)
                local col=p.Accent:Lerp(p.Icon,mix)
                local alpha=math.clamp((g1*.52+g2*.5+g3*.24)*66,0,54)
                local i=(y*128+x)*4
                buffer.writeu8(pixels,i,math.floor(col.R*255));buffer.writeu8(pixels,i+1,math.floor(col.G*255))
                buffer.writeu8(pixels,i+2,math.floor(col.B*255));buffer.writeu8(pixels,i+3,math.floor(alpha))
            end end
            image:WritePixelsBuffer(Vector2.zero,size,pixels)
        end
        paint()
        local layer=create("ImageLabel",parent,{Name="EditableAmbient",BackgroundTransparency=1,BorderSizePixel=0,
            Position=UDim2.fromScale(0,0),Size=UDim2.fromScale(1,1),ImageTransparency=.2,ScaleType=Enum.ScaleType.Stretch,ZIndex=1})
        layer.ImageContent=Content.fromObject(image)
        layer.Active=false
        return {Image=image,Layer=layer,Paint=paint}
    end)
    if not ok then if allocated then pcall(function()allocated:Destroy()end) end;return nil end
    window._editableImages=window._editableImages or {}
    table.insert(window._editableImages,result.Image)
    window._proceduralRefresh=result.Paint
    return result.Layer
end

function UniversalUI:AddTheme(spec)
    assert(type(spec)=="table" and type(spec.Name)=="string","AddTheme expects {Name, Background, Surface, Card, Outline, Text, SubText, Accent, Button, Icon, Input}")
    local base=clone(UniversalUI.Themes.Dark)
    for key,value in pairs(spec) do
        if key~="Name" and base[key]~=nil then
            if typeof(value)=="Color3" then base[key]=value
            elseif type(value)=="string" then base[key]=rgb(value) end
        end
    end
    self.Themes[spec.Name]=base
    return base
end
function UniversalUI:SetTheme(name)
    assert(self.Themes[name],"Unknown theme: "..tostring(name))
    self.Theme=name
    for _,window in ipairs(self._windows) do window.Theme=name;window:_applyTheme() end
    for _,toast in ipairs(self._toasts) do if toast.Card and toast.Card.Parent then toast:ApplyTheme(self.Themes[name]) end end
    return self
end
function UniversalUI:GetThemes()
    local out={}; for name in pairs(self.Themes) do table.insert(out,name) end; table.sort(out); return out
end
function UniversalUI:Notify(config,themeName,owner)
    config=config or {}
    local player=Players.LocalPlayer
    if not player then return nil end
    local playerGui=player:WaitForChild("PlayerGui")
    local gui=playerGui:FindFirstChild("UniversalUI_Toasts")
    if not gui then gui=create("ScreenGui",playerGui,{Name="UniversalUI_Toasts",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=999}) end
    local p=themeOf({Theme=themeName or (owner and owner.Theme) or self.Theme})
    local count=#gui:GetChildren()
    local targetPosition=UDim2.new(1,-338,0,20+count*90)
    local card=create("Frame",gui,{BackgroundColor3=p.Card,BackgroundTransparency=.08,BorderSizePixel=0,Size=UDim2.fromOffset(320,82),Position=UDim2.new(1,16,0,20+count*90)})
    corner(card,14)
    if not owner or owner.Animations~=false then TweenService:Create(card,TweenInfo.new(.34,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=targetPosition,BackgroundTransparency=0}):Play()
    else card.Position=targetPosition;card.BackgroundTransparency=0 end
    local edge=outline(card,p.Outline)
    local gradient=create("UIGradient",card,{Rotation=90,Color=ColorSequence.new(p.GradientTop,p.Card)})
    local kind=tostring(config.Type or "Info"):lower()
    local stripeRole=if kind=="success" then "Success" elseif kind=="warning" then "Warning" elseif kind=="error" or kind=="danger" then "Danger" else "Accent"
    local stripe=create("Frame",card,{BackgroundColor3=p[stripeRole],BorderSizePixel=0,Position=UDim2.fromOffset(0,12),Size=UDim2.fromOffset(3,58)})
    corner(stripe,2)
    local title=text(card,config.Title or "Notification",15,p.Text,true);title.Position=UDim2.fromOffset(16,9);title.Size=UDim2.new(1,-48,0,24)
    local body=text(card,config.Content or config.Description or "",13,p.SubText,false);body.Position=UDim2.fromOffset(16,37);body.Size=UDim2.new(1,-30,0,34);body.TextWrapped=true
    local close=button(card,"×",p.Button,p.SubText);close.Position=UDim2.new(1,-31,0,7);close.Size=UDim2.fromOffset(24,24);corner(close,8)
    if owner then
        for _,pair in ipairs({{card,"Card"},{edge,"Outline"},{stripe,stripeRole},{title,"Text"},{body,"SubText"},{close,"Button"}}) do
            pair[1]:SetAttribute("UniversalRole",pair[2]);table.insert(owner._themed,{object=pair[1],role=pair[2]})
        end
        table.insert(owner._gradients,{Object=gradient,Top="GradientTop",Bottom="Card"})
    else
        local toast={Card=card,Edge=edge,Gradient=gradient,Stripe=stripe,StripeRole=stripeRole,Title=title,Body=body,CloseButton=close}
        function toast:ApplyTheme(theme)
            self.Card.BackgroundColor3=theme.Card;self.Edge.Color=theme.Outline
            self.Gradient.Color=ColorSequence.new(theme.GradientTop,theme.Card)
            self.Stripe.BackgroundColor3=theme[self.StripeRole] or theme.Accent
            self.Title.TextColor3=theme.Text;self.Body.TextColor3=theme.SubText
            self.CloseButton.BackgroundColor3=theme.Button;self.CloseButton.TextColor3=theme.Text
        end
        table.insert(self._toasts,toast)
        card.Destroying:Connect(function()for i=#self._toasts,1,-1 do if self._toasts[i]==toast then table.remove(self._toasts,i) end end end)
    end
    local closing=false
    local function closeToast()
        if closing or not card.Parent then return end;closing=true
        if not owner or owner.Animations~=false then
            local tw=TweenService:Create(card,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=UDim2.new(1,20,0,20+count*90),BackgroundTransparency=1})
            tw:Play();task.delay(.19,function()if card.Parent then card:Destroy()end end)
        else card:Destroy() end
    end
    close.Activated:Connect(closeToast)
    local duration=tonumber(config.Duration) or 4
    task.delay(math.max(1,duration),closeToast)
    return {Close=closeToast,Instance=card}
end

local Window={}; Window.__index=Window
local Tab={}; Tab.__index=Tab
local Section={}; Section.__index=Section
local Element={}; Element.__index=Element
local function setRole(instance,role,window)
    instance:SetAttribute("UniversalRole",role)
    table.insert(window._themed,{object=instance,role=role})
    if instance:IsA("TextButton") then
        local top=if role=="AccentButton" then "Accent" else "Button"
        addGradient(instance,window,top,"AccentSoft",90)
    end
end
local function themedOutline(o,window,thickness)
    local edge=outline(o,themeOf(window).Outline,thickness)
    setRole(edge,"Outline",window)
    return edge
end
local function addHover(o,window)
    local p=themeOf(window)
    local edge=outline(o,p.Outline,1)
    edge.Transparency=.62
    setRole(edge,"Outline",window)
    local function animate(entered)
        if not o.Parent then return end
        local t=themeOf(window)
        local color=entered and t.Accent or t.Outline
        local alpha=entered and .12 or .62
        TweenService:Create(edge,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Color=color,Transparency=alpha}):Play()
    end
    table.insert(window._connections,o.MouseEnter:Connect(function()animate(true)end))
    table.insert(window._connections,o.MouseLeave:Connect(function()animate(false)end))
    if o:IsA("GuiButton") then
        local ok,scale=pcall(function()return create("UIScale",o,{Name="PressFeedback",Scale=1})end)
        if ok then table.insert(window._connections,o.Activated:Connect(function()
            if window.Animations==false then return end
            TweenService:Create(scale,TweenInfo.new(.09,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=.975}):Play()
            task.delay(.09,function()if scale.Parent then TweenService:Create(scale,TweenInfo.new(.2,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()end end)
        end)) end
    end
    return edge
end
local function makeIcon(parent,name,size,position,window)
    if not name then return nil end
    local source=UniversalUI:GetIcon(name)
    if not source then return nil end
    local image=create("ImageLabel",parent,{Name="Icon",BackgroundTransparency=1,BorderSizePixel=0,Image=source,
        ImageColor3=themeOf(window).Icon,Size=UDim2.fromOffset(size,size),Position=position,ScaleType=Enum.ScaleType.Fit})
    setRole(image,"Icon",window)
    return image
end
function Window:_applyTheme()
    local t=themeOf(self)
    local function smooth(o,props)
        if self.Animations==false then for k,v in pairs(props) do o[k]=v end;return end
        local ok,tw=pcall(function()return TweenService:Create(o,TweenInfo.new(.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props)end)
        if ok then tw:Play() else for k,v in pairs(props) do pcall(function()o[k]=v end) end end
    end
    for _,item in ipairs(self._themed) do
        local o,role=item.object,item.role
        if o.Parent then
            if o:IsA("UIStroke") then smooth(o,{Color=t.Outline})
            elseif o:IsA("ScrollingFrame") then smooth(o,{ScrollBarImageColor3=t[role] or t.Accent})
            elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then smooth(o,{ImageColor3=t.Icon})
            elseif o:IsA("TextButton") then
                smooth(o,{BackgroundColor3=if role=="AccentButton" then t.Accent else (t[role] or t.Button),TextColor3=t.Text})
            elseif o:IsA("TextBox") then smooth(o,{BackgroundColor3=t.Input,TextColor3=t.Text,PlaceholderColor3=t.SubText})
            elseif o:IsA("TextLabel") then smooth(o,{TextColor3=t[role] or t.Text})
            else smooth(o,{BackgroundColor3=t[role] or t.Surface}) end
        end
    end
    for _,item in ipairs(self._gradients or {}) do
        if item.Object.Parent then item.Object.Color=ColorSequence.new(t[item.Top],t[item.Bottom]) end
    end
    for _,element in ipairs(self.Elements) do element:Refresh() end
    if self._proceduralRefresh then pcall(self._proceduralRefresh) end
    if self.SelectedTab then self.SelectedTab:Select() end
    if self.Gui then self.Gui:SetAttribute("Theme",self.Theme or UniversalUI.Theme) end
end
function Window:SetTitle(title)
    self.Title=tostring(title or "Universal")
    self.TitleLabel.Text=self.Title;return self
end
function Window:SetIcon(name)
    local source=UniversalUI:GetIcon(name)
    if self.IconObject then self.IconObject:Destroy();self.IconObject=nil end
    if source then self.IconObject=makeIcon(self.Topbar,name,24,UDim2.fromOffset(14,13),self) end
    self.TitleLabel.Position=UDim2.fromOffset(self.IconObject and 48 or 16,0)
    self.TitleLabel.Size=UDim2.new(1,self.IconObject and -104 or -70,1,0)
    self.Icon=name;return self
end
function Window:SetSize(size)
    assert(typeof(size)=="UDim2","SetSize expects UDim2")
    local x=math.clamp(size.X.Offset,self.MinSize.X,self.MaxSize.X)
    local y=math.clamp(size.Y.Offset,self.MinSize.Y,self.MaxSize.Y)
    self.Main.Size=UDim2.new(size.X.Scale,x,size.Y.Scale,y);return self
end
function Window:SetPosition(position)
    assert(typeof(position)=="UDim2","SetPosition expects UDim2")
    self.Main.Position=position;return self
end
function Window:SetToggleKey(key)
    assert(typeof(key)=="EnumItem" and key.EnumType==Enum.KeyCode,"SetToggleKey expects Enum.KeyCode")
    self.ToggleKey=key;return self
end
function Window:SetTheme(name)
    assert(UniversalUI.Themes[name],"Unknown theme: "..tostring(name))
    self.Theme=name;self:_applyTheme();return self
end
function Window:SetAnimations(enabled) self.Animations=not not enabled;return self end
function Window:SetAnimations(enabled) self.Animations=not not enabled;return self end
function Window:Open() self.Gui.Enabled=true;self.Main.Visible=true end
function Window:Close() self.Main.Visible=false;return self end
function Window:SetVisible(on) self.Main.Visible=not not on;return self end
function Window:Toggle() self.Main.Visible=not self.Main.Visible;return self end
function Window:IsOpen() return self.Main.Visible end
function Window:Minimize()
    if not self._minimized then
        self._restoreSize=self.Main.Size;self._minimized=true
        self.Sidebar.Visible=false;self.Pages.Visible=false
        self.Main.Size=UDim2.new(self.Main.Size.X.Scale,self.Main.Size.X.Offset,0,54)
    end
    return self
end
function Window:Restore()
    if self._minimized then
        self._minimized=false;self.Main.Size=self._restoreSize or UDim2.fromOffset(760,520)
        self.Sidebar.Visible=true;self.Pages.Visible=true
    end
    return self
end
function Window:Focus() self.Gui.Enabled=true;self.Main.Visible=true;self.Gui.DisplayOrder=math.max(self.Gui.DisplayOrder,20);return self end
function Window:GetTab(name)
    for _,tab in ipairs(self.Tabs) do if tab.Title==name then return tab end end
end
function Window:RemoveTab(name)
    local tab=type(name)=="table" and name or self:GetTab(name)
    if tab then tab:Destroy();return true end
    return false
end
function Window:GetElement(flag)
    if flag~=nil then flag=tostring(flag) end
    for _,element in ipairs(self.Elements) do
        if (flag~=nil and element.Flag==flag) or (element.TitleLabel and element.TitleLabel.Text==flag) then return element end
    end
end
function Window:GetValue(flag) local e=self:GetElement(flag);return e and e:GetValue() end
function Window:SetValue(flag,value,fire) local e=self:GetElement(flag);if e then e:SetValue(value,fire);return true end;return false end
function Window:SetCallback(key,callback)
    key=normalizeCallbackKey(key,"SetCallback")
    assert(callback==nil or type(callback)=="function","SetCallback callback must be a function or nil")
    self.Callbacks[key]=callback
    return self
end
function Window:GetCallback(key)
    return self.Callbacks[normalizeCallbackKey(key,"GetCallback")]
end
function Window:SetAction(key,callback)
    key=normalizeCallbackKey(key,"SetAction")
    assert(callback==nil or type(callback)=="function","SetAction callback must be a function or nil")
    self.Actions[key]=callback
    return self
end
function Window:GetAction(key)
    return self.Actions[normalizeCallbackKey(key,"GetAction")]
end
function Window:SetElementCallback(key,callback)
    local element=self:GetElement(key)
    if not element then return false end
    element:SetCallback(callback)
    return true
end
function Window:_emitValueChanged(key,value,element)
    if key==nil then return end
    safeCallback(self.Callbacks[key],value,key,self,element)
end
function Window:_emitAction(key,element)
    if key==nil then return end
    safeCallback(self.Actions[key],self,key,element)
end
function Window:FireAction(key)
    key=normalizeCallbackKey(key,"FireAction")
    self:_emitAction(key,self:GetElement(key))
    return self
end
function Window:GetTabs() return table.clone(self.Tabs) end
function Window:Notify(config) return UniversalUI:Notify(config,self.Theme,self) end
function Window:Destroy()
    for _,c in ipairs(self._connections) do c:Disconnect() end
    for _,image in ipairs(self._editableImages or {}) do pcall(function()image:Destroy()end) end
    if self.Gui then self.Gui:Destroy() end
    for i,w in ipairs(UniversalUI._windows) do if w==self then table.remove(UniversalUI._windows,i);break end end
end
function Window:Tab(config)
    config=config or {}
    local name=tostring(config.Title or "Tab")
    local page=create("ScrollingFrame",self.Pages,{Name="Page_"..name,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),
        CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=4,Visible=false})
    create("UIPadding",page,{PaddingTop=UDim.new(0,8),PaddingBottom=UDim.new(0,14),PaddingLeft=UDim.new(0,8),PaddingRight=UDim.new(0,8)})
    local layout=create("UIListLayout",page,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
    local tab=setmetatable({Window=self,Title=name,Page=page,Sections={},Elements={},Locked=false},Tab)
    local b=button(self.TabList,name,themeOf(self).Button,themeOf(self).Text)
    b.Name="TabButton_"..name;b.Size=UDim2.new(1,-8,0,42);b.TextXAlignment=Enum.TextXAlignment.Left
    b.Text="   "..name;b.LayoutOrder=#self.Tabs+1
    local tabIcon=makeIcon(b,config.Icon,18,UDim2.fromOffset(9,10),self)
    if tabIcon then b.Text="     "..name end
    tab.Icon=config.Icon;tab.IconObject=tabIcon
    setRole(b,"Button",self)
    tab.Button=b
    addHover(b,self)
    table.insert(self.Tabs,tab)
    table.insert(self._connections,b.Activated:Connect(function() tab:Select() end))
    table.insert(self._connections,layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function() page.CanvasSize=UDim2.new(0,0,0,layout.AbsoluteContentSize.Y+22) end))
    if not self.SelectedTab then tab:Select() end
    return tab
end
function Window:Section(config)
    -- Sidebar category shorthand: return a category with Tab() and an optional visible heading.
    config=config or {}; local category={Window=self,Title=config.Title or "Section",Tabs={}}
    function category:Tab(options) options=options or {}; options.Title=options.Title or self.Title;local t=self.Window:Tab(options);table.insert(self.Tabs,t);return t end
    return category
end
function Tab:SetTitle(name) self.Title=tostring(name);self.Button.Text=(self.IconObject and "     " or "   ")..self.Title;return self end
function Tab:SetIcon(name)
    local source=UniversalUI:GetIcon(name)
    if self.IconObject then self.IconObject:Destroy();self.IconObject=nil end
    if source then self.IconObject=makeIcon(self.Button,name,18,UDim2.fromOffset(9,10),self.Window) end
    self.Icon=name;self.Button.Text=(self.IconObject and "     " or "   ")..self.Title;return self
end
function Tab:Select()
    if self.Locked then return false end
    local t=themeOf(self.Window)
    for _,tab in ipairs(self.Window.Tabs) do
        local selected=tab==self
        tab.Page.Visible=selected
        if selected and self.Window.Animations~=false then
            tab.Page.Position=UDim2.fromOffset(10,0)
            TweenService:Create(tab.Page,TweenInfo.new(.22,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(0,0)}):Play()
        else tab.Page.Position=UDim2.fromOffset(0,0) end
        local color=if selected then t.Accent else t.Button
        if self.Window.Animations~=false then TweenService:Create(tab.Button,TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundColor3=color}):Play()
        else tab.Button.BackgroundColor3=color end
        for _,gradient in ipairs(self.Window._gradients) do
            if gradient.Object.Parent==tab.Button then
                gradient.Top=selected and "Accent" or "Button";gradient.Bottom="AccentSoft"
                gradient.Object.Color=ColorSequence.new(t[gradient.Top],t[gradient.Bottom])
            end
        end
    end
    self.Window.SelectedTab=self;return true
end
function Tab:Lock() self.Locked=true;self.Button.Active=false;self.Button.AutoButtonColor=false end
function Tab:Unlock() self.Locked=false;self.Button.Active=true end
function Tab:Section(config)
    config=config or {};local p=themeOf(self.Window)
    local card=create("Frame",self.Page,{Name="Section_"..tostring(config.Title or "Section"),BackgroundColor3=p.Card,BorderSizePixel=0,
        Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y})
    corner(card,12);themedOutline(card,self.Window,1)
    setRole(card,"Card",self.Window)
    local accent=create("Frame",card,{Name="SectionAccent",BackgroundColor3=p.Accent,BorderSizePixel=0,Position=UDim2.fromOffset(0,11),Size=UDim2.fromOffset(3,18)})
    corner(accent,2);setRole(accent,"Accent",self.Window)
    local head=button(card,config.Title or "Section",p.Card,p.Text);head.Name="Header";head.Position=UDim2.fromOffset(12,4);head.Size=UDim2.new(1,-24,0,32);head.TextXAlignment=Enum.TextXAlignment.Left
    setRole(head,"Card",self.Window)
    local sectionIcon=makeIcon(card,config.Icon,18,UDim2.fromOffset(13,11),self.Window)
    if sectionIcon then head.Position=UDim2.fromOffset(40,4);head.Size=UDim2.new(1,-52,0,32) end
    local list=create("Frame",card,{Name="Elements",BackgroundTransparency=1,Position=UDim2.fromOffset(10,38),Size=UDim2.new(1,-20,0,0),AutomaticSize=Enum.AutomaticSize.Y})
    create("UIListLayout",list,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder})
    create("UIPadding",list,{PaddingBottom=UDim.new(0,10)})
    local section=setmetatable({Tab=self,Window=self.Window,Frame=card,Header=head,List=list,IconObject=sectionIcon,Elements={},Collapsed=false,Config=config},Section)
    if config.Collapsible then
        table.insert(self.Window._connections,head.Activated:Connect(function()section:ToggleCollapse()end))
    else head.Active=false end
    table.insert(self.Sections,section)
    if config.DefaultCollapsed then section:Collapse() end
    return section
end
function Section:Collapse() self.Collapsed=true;self.List.Visible=false;self.Frame.AutomaticSize=Enum.AutomaticSize.None;self.Frame.Size=UDim2.new(1,0,0,42) end
function Section:Expand() self.Collapsed=false;self.List.Visible=true;self.Frame.AutomaticSize=Enum.AutomaticSize.Y end
function Section:ToggleCollapse() if self.Collapsed then self:Expand() else self:Collapse() end;return self end
function Section:GetElements() return table.clone(self.Elements) end
function Section:GetElement(flag) for _,element in ipairs(self.Elements) do if (flag~=nil and element.Flag==flag) or element.TitleLabel.Text==flag then return element end end end
local function makeRow(section,config,height)
    config=config or {};local w=section.Window;local p=themeOf(w)
    local key=config.Flag
    if key==nil then key=config.Key end
    if key~=nil then key=normalizeCallbackKey(key,"Control Key/Flag");config.Flag=key end
    local row=create("Frame",section.List,{Name=key or config.Title or "Element",BackgroundColor3=p.Surface,BackgroundTransparency=.12,BorderSizePixel=0,
        Size=UDim2.new(1,0,0,height or 50),LayoutOrder=#section.Elements+1})
    corner(row,12);setRole(row,"Surface",w);addHover(row,w)
    if w.Animations~=false then TweenService:Create(row,TweenInfo.new(.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{BackgroundTransparency=0}):Play()
    else row.BackgroundTransparency=0 end
    local iconObject=makeIcon(row,config.Icon,22,UDim2.fromOffset(12,13),w)
    local hasIcon=iconObject~=nil
    local left=if hasIcon then 42 else 12
    local title=text(row,config.Title or "Element",14,p.Text,true);title.Position=UDim2.fromOffset(left,5);title.Size=UDim2.new(.56,-left,0,21);setRole(title,"Text",w)
    local descLabel
    if config.Description or config.Desc then descLabel=text(row,config.Description or config.Desc,11,p.SubText,false);descLabel.Name="Description";descLabel.Position=UDim2.fromOffset(left,26);descLabel.Size=UDim2.new(.63,-left,0,18);setRole(descLabel,"SubText",w) end
    local handle=setmetatable({Window=w,Section=section,Row=row,TitleLabel=title,DescriptionLabel=descLabel,IconObject=iconObject,Config=config,Value=config.Value,Default=config.Value,Callback=config.Callback,Flag=key},Element)
    table.insert(section.Elements,handle);table.insert(section.Tab.Elements,handle);table.insert(w.Elements,handle)
    return handle,p
end
function Element:SetTitle(title) self.TitleLabel.Text=tostring(title);self.Config.Title=title;return self end
function Element:SetDescription(description)
    if not self.DescriptionLabel and description~=nil then
        local p=themeOf(self.Window);local labelObject=text(self.Row,"",11,p.SubText,false)
        labelObject.Name="Description";labelObject.Position=UDim2.fromOffset(12,26);labelObject.Size=UDim2.new(.63,-12,0,18)
        setRole(labelObject,"SubText",self.Window);self.DescriptionLabel=labelObject
    end
    if self.DescriptionLabel then self.DescriptionLabel.Text=tostring(description or "");self.DescriptionLabel.Visible=description~=nil end
    self.Config.Description=description;return self
end
function Element:SetCallback(callback)
    assert(callback==nil or type(callback)=="function","callback must be a function")
    self.Callback=callback;self.Config.Callback=callback;return self
end
function Element:GetCallback() return self.Callback end
function Element:SetIcon(name)
    local source=UniversalUI:GetIcon(name)
    if self.IconObject then self.IconObject:Destroy();self.IconObject=nil end
    if source then self.IconObject=makeIcon(self.Row,name,22,UDim2.fromOffset(12,13),self.Window) end
    local x=self.IconObject and 42 or 12
    self.TitleLabel.Position=UDim2.fromOffset(x,5);self.TitleLabel.Size=UDim2.new(.56,-x,0,21)
    if self.DescriptionLabel then self.DescriptionLabel.Position=UDim2.fromOffset(x,26);self.DescriptionLabel.Size=UDim2.new(.63,-x,0,18) end
    self.Config.Icon=name;return self
end
function Element:SetEnabled(enabled)
    enabled=not not enabled
    if self.Enabled==enabled then return self end
    self.Enabled=enabled
    if self.Row then
        self.Row.BackgroundTransparency=enabled and 0 or .35
        if not enabled then
            self._enabledState={}
            for _,object in ipairs(self.Row:GetDescendants()) do
                if object:IsA("GuiButton") or object:IsA("TextBox") or (object:IsA("GuiObject") and object.Active) then
                    self._enabledState[object]={Active=object.Active,AutoButtonColor=object:IsA("GuiButton") and object.AutoButtonColor or nil,
                        TextEditable=object:IsA("TextBox") and object.TextEditable or nil}
                    object.Active=false
                    if object:IsA("GuiButton") then object.AutoButtonColor=false end
                    if object:IsA("TextBox") then object.TextEditable=false end
                end
            end
        elseif self._enabledState then
            for object,state in pairs(self._enabledState) do
                if object.Parent then
                    object.Active=state.Active
                    if state.AutoButtonColor~=nil then object.AutoButtonColor=state.AutoButtonColor end
                    if state.TextEditable~=nil then object.TextEditable=state.TextEditable end
                end
            end
            self._enabledState=nil
        end
        self.Row.Active=enabled
    end
    return self
end
function Element:SetVisible(visible) if self.Row then self.Row.Visible=not not visible end;return self end
function Element:SetValue(value,fire)
    self.Value=value;self:Refresh()
    if fire~=false then
        safeCallback(self.Callback,value,self)
        self.Window:_emitValueChanged(self.Flag,value,self)
    end
    return self
end
function Element:GetValue() return self.Value end
function Element:Refresh() if self._refresh then self:_refresh() end;return self end
function Element:Destroy()
    if self._cleanup then pcall(self._cleanup);self._cleanup=nil end
    if self.Row then self.Row:Destroy() end
    for _,list in ipairs({self.Section.Elements,self.Section.Tab.Elements,self.Window.Elements}) do
        for i=#list,1,-1 do if list[i]==self then table.remove(list,i) end end
    end
end
function Element:SetDisabled(disabled) return self:SetEnabled(not disabled) end
function Section:SetTitle(title) self.Config.Title=tostring(title);self.Header.Text=self.Config.Title;return self end
function Section:SetIcon(name)
    local source=UniversalUI:GetIcon(name)
    if self.IconObject then self.IconObject:Destroy();self.IconObject=nil end
    if source then self.IconObject=makeIcon(self.Frame,name,18,UDim2.fromOffset(13,11),self.Window);self.Header.Position=UDim2.fromOffset(40,4);self.Header.Size=UDim2.new(1,-52,0,32)
    else self.Header.Position=UDim2.fromOffset(12,4);self.Header.Size=UDim2.new(1,-24,0,32) end
    self.Config.Icon=name;return self
end
function Section:Destroy()
    for _,element in ipairs(table.clone(self.Elements)) do element:Destroy() end
    for i=#self.Tab.Sections,1,-1 do if self.Tab.Sections[i]==self then table.remove(self.Tab.Sections,i) end end
    if self.Frame then self.Frame:Destroy() end
end
function Tab:GetSections() return table.clone(self.Sections) end
function Tab:GetElement(flag)
    for _,element in ipairs(self.Elements) do if (flag~=nil and element.Flag==flag) or element.TitleLabel.Text==flag then return element end end
end
function Tab:Destroy()
    if self.Window.SelectedTab==self then self.Window.SelectedTab=nil end
    for _,element in ipairs(table.clone(self.Elements)) do element:Destroy() end
    for i=#self.Window.Tabs,1,-1 do if self.Window.Tabs[i]==self then table.remove(self.Window.Tabs,i) end end
    if self.Button then self.Button:Destroy() end;if self.Page then self.Page:Destroy() end
    if not self.Window.SelectedTab and self.Window.Tabs[1] then self.Window.Tabs[1]:Select() end
end
function Section:Button(config)
    config=config or {};local h,p=makeRow(self,config,48)
    local buttonColor=(config.Variant=="Primary" or config.Primary) and p.Accent or p.Button
    local b=button(h.Row,config.ButtonText or config.Title or "Button",buttonColor,p.Text);b.Position=UDim2.new(1,-122,0,7);b.Size=UDim2.fromOffset(110,34);setRole(b,(config.Variant=="Primary" or config.Primary) and "AccentButton" or "Button",self.Window);addHover(b,self.Window)
    table.insert(self.Window._connections,b.Activated:Connect(function()
        self.Window:_emitAction(h.Flag,h)
        safeCallback(h.Callback,h)
    end));h.Button=b;return h
end
function Section:Toggle(config)
    config=config or {};local h,p=makeRow(self,config,50);local b=button(h.Row,"",p.Button,p.Text);b.Position=UDim2.new(1,-54,.5,-13);b.Size=UDim2.fromOffset(42,26);corner(b,13);setRole(b,"Button",self.Window)
    local dot=create("Frame",b,{Name="Thumb",BackgroundColor3=p.Icon,BorderSizePixel=0,Size=UDim2.fromOffset(18,18),Position=UDim2.fromOffset(4,4)});corner(dot,9);setRole(dot,"Icon",self.Window)
    h._refresh=function(self)
        local current=themeOf(self.Window);local pos=UDim2.fromOffset(self.Value and 20 or 4,4)
        if self.Window.Animations~=false then
            TweenService:Create(dot,TweenInfo.new(.2,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=pos}):Play()
            TweenService:Create(b,TweenInfo.new(.2,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundColor3=self.Value and current.Accent or current.Button}):Play()
        else dot.Position=pos;b.BackgroundColor3=self.Value and current.Accent or current.Button end
    end
    h.Default=config.Value==true
    h:SetValue(config.Value==true,false);table.insert(self.Window._connections,b.Activated:Connect(function()h:SetValue(not h.Value)end));h.Button=b;return h
end
function Section:Slider(config)
    config=config or {};local spec=config.Value; if type(spec)~="table" then spec={Min=config.Min or 0,Max=config.Max or 100,Default=tonumber(spec) or 50,Step=config.Step or 1} end
    local lo,hi=tonumber(spec.Min) or 0,tonumber(spec.Max) or 100;local step=tonumber(spec.Step) or 1
    local h,p=makeRow(self,config,66);local val=tonumber(spec.Default or config.Default) or lo
    local track=create("Frame",h.Row,{BackgroundColor3=p.Outline,BorderSizePixel=0,Position=UDim2.new(.59,0,.5,-4),Size=UDim2.new(.29,0,0,8)});corner(track,4);setRole(track,"Outline",self.Window)
    local fill=create("Frame",track,{BackgroundColor3=p.Accent,BorderSizePixel=0,Size=UDim2.new(0,0,1,0)});corner(fill,4);setRole(fill,"Accent",self.Window)
    local knob=create("TextButton",track,{Text="",AutoButtonColor=false,BackgroundColor3=p.Icon,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(0,0,.5,0),Size=UDim2.fromOffset(16,16)});corner(knob,8);setRole(knob,"Icon",self.Window)
    local read=text(h.Row,tostring(val),12,p.SubText,false);read.Position=UDim2.new(.89,0,0,0);read.Size=UDim2.new(.1,0,1,0);read.TextXAlignment=Enum.TextXAlignment.Right;setRole(read,"SubText",self.Window)
    h.Default=val
    h._refresh=function(self)
        local x=math.clamp((self.Value-lo)/math.max(hi-lo,1e-6),0,1)
        if self.Window.Animations~=false then
            TweenService:Create(fill,TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(x,0,1,0)}):Play()
            TweenService:Create(knob,TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.new(x,0,.5,0)}):Play()
        else fill.Size=UDim2.new(x,0,1,0);knob.Position=UDim2.new(x,0,.5,0) end
        read.Text=tostring(self.Value)
    end
    h:SetValue(val,false)
    local activeInput
    local function update(input)local x=math.clamp((input.Position.X-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1);local n=lo+(hi-lo)*x;n=lo+math.floor((n-lo)/step+.5)*step;h:SetValue(math.clamp(n,lo,hi))end
    local function begin(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then activeInput=i;update(i)end end
    track.Active=true
    table.insert(self.Window._connections,knob.InputBegan:Connect(begin))
    table.insert(self.Window._connections,track.InputBegan:Connect(begin))
    table.insert(self.Window._connections,UIS.InputChanged:Connect(function(i)
        if not activeInput then return end
        if activeInput.UserInputType==Enum.UserInputType.Touch and i.UserInputType==Enum.UserInputType.Touch then update(i)
        elseif activeInput.UserInputType==Enum.UserInputType.MouseButton1 and i.UserInputType==Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then update(i) end
    end))
    table.insert(self.Window._connections,UIS.InputEnded:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then activeInput=nil end
    end))
    h.Track=track;return h
end
function Section:Dropdown(config)
    config=config or {};local h,p=makeRow(self,config,52)
    local b=button(h.Row,tostring(config.Value or "Select…"),p.Button,p.Text);b.Position=UDim2.new(.57,0,0,8);b.Size=UDim2.new(.4,0,0,36);setRole(b,"Button",self.Window);addHover(b,self.Window)
    local searchable=config.Searchable==true
    local values=config.Values or {}
    local menu=create("ScrollingFrame",h.Row,{Name="Options",Visible=false,Active=true,BackgroundColor3=p.Card,BorderSizePixel=0,
        Position=UDim2.new(.57,0,1,-2),Size=UDim2.new(.4,0,0,math.min(#values*32+(searchable and 42 or 8),190)),
        CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=3,ZIndex=20})
    corner(menu,12);themedOutline(menu,self.Window,1);setRole(menu,"Card",self.Window);menu.ClipsDescendants=true;menu.BackgroundTransparency=1
    local menuGradient=addGradient(menu,self.Window,"GradientTop","Surface",90);menuGradient.Offset=Vector2.new(0,-.2)
    local fullMenuSize=menu.Size
    local list=create("UIListLayout",menu,{Padding=UDim.new(0,3),SortOrder=Enum.SortOrder.LayoutOrder})
    local searchBox
    if searchable then
        searchBox=create("TextBox",menu,{Name="Search",Text="",PlaceholderText=config.SearchPlaceholder or "Filter options…",ClearTextOnFocus=false,
            TextColor3=p.Text,PlaceholderColor3=p.SubText,TextSize=12,Font=Enum.Font.Gotham,BackgroundColor3=p.Input,BorderSizePixel=0,
            Size=UDim2.new(1,-8,0,30),LayoutOrder=0,ZIndex=21,TextXAlignment=Enum.TextXAlignment.Left})
        corner(searchBox,7);setRole(searchBox,"Input",self.Window)
        create("UIPadding",searchBox,{PaddingLeft=UDim.new(0,9),PaddingRight=UDim.new(0,7)})
    end
    local closeMenu
    local function refresh(self)
        local val=self.Value
        if type(val)=="table" then b.Text=table.concat(val,", ") else b.Text=tostring(val or "Select…") end
        for _,option in ipairs(menu:GetChildren()) do
            if option:IsA("TextButton") then
                local query=searchBox and searchBox.Text:lower() or ""
                option.Visible=query=="" or string.find(option.Text:lower(),query,1,true)~=nil
                local selected=if type(val)=="table" then table.find(val,option.Text)~=nil else tostring(val or "")==option.Text
                local tp=themeOf(h.Window)
                option.BackgroundColor3=selected and tp.AccentSoft or tp.Card
                option.TextColor3=selected and tp.Text or tp.SubText
            end
        end
    end
    h.Default=config.Value;h._refresh=refresh;h:SetValue(config.Value,false)
    for i,item in ipairs(values) do
        local name=tostring(item);local opt=button(menu,name,p.Card,p.Text);opt.Size=UDim2.new(1,-6,0,30);opt.LayoutOrder=i;opt.ZIndex=21;setRole(opt,"Button",self.Window);addHover(opt,self.Window)
        table.insert(self.Window._connections,opt.Activated:Connect(function()
            if config.Multi then
                local selected=type(h.Value)=="table" and table.clone(h.Value) or {}
                local found=table.find(selected,name);if found then table.remove(selected,found) else table.insert(selected,name) end
                h:SetValue(selected)
            else h:SetValue(name);closeMenu() end
        end))
    end
    refresh(h)
    if searchBox then table.insert(self.Window._connections,searchBox:GetPropertyChangedSignal("Text"):Connect(function()refresh(h)end)) end
    local menuOpen=false
    closeMenu=function()
        if not menuOpen then return end;menuOpen=false
        if self.Window.Animations==false then menu.Visible=false;menu.Size=UDim2.new(fullMenuSize.X.Scale,fullMenuSize.X.Offset,0,0);menu.BackgroundTransparency=1;return end
        TweenService:Create(menu,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Size=UDim2.new(fullMenuSize.X.Scale,fullMenuSize.X.Offset,0,0),BackgroundTransparency=1}):Play()
        task.delay(.19,function()if menu.Parent and not menuOpen then menu.Visible=false end end)
    end
    local function openMenu()
        menuOpen=true;menu.Visible=true;menu.Size=UDim2.new(fullMenuSize.X.Scale,fullMenuSize.X.Offset,0,0);menu.BackgroundTransparency=1
        if self.Window.Animations==false then menu.Size=fullMenuSize;menu.BackgroundTransparency=0
        else TweenService:Create(menu,TweenInfo.new(.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Size=fullMenuSize,BackgroundTransparency=0}):Play() end
        if searchBox then searchBox:CaptureFocus() end
    end
    table.insert(self.Window._connections,b.Activated:Connect(function()if menuOpen then closeMenu() else openMenu() end end))
    table.insert(self.Window._connections,list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()menu.CanvasSize=UDim2.new(0,0,0,list.AbsoluteContentSize.Y+4)end))
    h.Menu=menu;h.Button=b;h.SearchBox=searchBox;return h
end
function Section:Input(config)
    config=config or {};local h,p=makeRow(self,config,50);local box=create("TextBox",h.Row,{ClearTextOnFocus=false,Text=tostring(config.Value or config.Default or ""),PlaceholderText=config.Placeholder or "Type here…",TextColor3=p.Text,PlaceholderColor3=p.SubText,
        TextSize=13,Font=Enum.Font.Gotham,BackgroundColor3=p.Input,BorderSizePixel=0,Position=UDim2.new(.57,0,0,8),Size=UDim2.new(.4,0,0,34),TextXAlignment=Enum.TextXAlignment.Left})
    corner(box,7);setRole(box,"Input",self.Window);h.Default=box.Text;h._refresh=function(self)box.Text=tostring(self.Value or "")end;h:SetValue(box.Text,false)
    table.insert(self.Window._connections,box.FocusLost:Connect(function()h:SetValue(box.Text)end));h.TextBox=box;return h
end
function Section:Colorpicker(config)
    config=config or {};local colors=config.Values or {rgb("E85D75"),rgb("65C58A"),rgb("5CA8F2"),rgb("A77AF2"),rgb("F2B84B"),rgb("FFFFFF")}
    local h,p=makeRow(self,config,50);local b=button(h.Row,"",p.Button,p.Text);b.Position=UDim2.new(1,-52,.5,-15);b.Size=UDim2.fromOffset(38,30);setRole(b,"Button",self.Window)
    local swatch=create("Frame",b,{BackgroundColor3=colors[1],BorderSizePixel=0,Position=UDim2.fromOffset(5,5),Size=UDim2.fromOffset(28,20)});corner(swatch,5)
    h.Default=config.Default or colors[1]
    h._refresh=function(self)swatch.BackgroundColor3=self.Value end;h:SetValue(config.Default or colors[1],false)
    local menu=create("Frame",h.Row,{Visible=false,BackgroundColor3=p.Card,BorderSizePixel=0,Position=UDim2.new(1,-190,1,-4),Size=UDim2.fromOffset(180,42),ZIndex=20});corner(menu,8);setRole(menu,"Card",self.Window)
    for i,c in ipairs(colors) do local chip=create("TextButton",menu,{Name="Color"..i,Text="",AutoButtonColor=false,BackgroundColor3=c,BorderSizePixel=0,Position=UDim2.fromOffset(6+(i-1)*28,8),Size=UDim2.fromOffset(22,22),ZIndex=21});corner(chip,11)
        table.insert(self.Window._connections,chip.Activated:Connect(function()h:SetValue(c);menu.Visible=false end)) end
    table.insert(self.Window._connections,b.Activated:Connect(function()menu.Visible=not menu.Visible end));h.Menu=menu;return h
end
function Section:Keybind(config)
    config=config or {};local h,p=makeRow(self,config,50);local b=button(h.Row,tostring(config.Value or config.Default or "Set key"),p.Button,p.Text);b.Position=UDim2.new(.7,0,0,8);b.Size=UDim2.new(.27,0,0,34);setRole(b,"Button",self.Window)
    local listening=false;h.Default=config.Value or config.Default;h._refresh=function(self)b.Text=typeof(self.Value)=="EnumItem" and self.Value.Name or tostring(self.Value or "Set key")end;h:SetValue(config.Value or config.Default,false)
    table.insert(self.Window._connections,b.Activated:Connect(function()listening=true;b.Text="Press key…"end))
    local conn=UIS.InputBegan:Connect(function(input,processed)
        if listening and input.KeyCode~=Enum.KeyCode.Unknown then
            listening=false;h:SetValue(input.KeyCode)
        elseif not processed and input.KeyCode==h.Value then
            self.Window:_emitAction(h.Flag,h)
            safeCallback(h.Callback,input.KeyCode,h)
        end
    end)
    table.insert(self.Window._connections,conn);h.Button=b;return h
end
function Section:Paragraph(config)
    config=config or {};local h,p=makeRow(self,config,tonumber(config.Height) or 66);local desc=h.Row:FindFirstChild("Description")
    if desc then desc.Position=UDim2.fromOffset(12,28);desc.Size=UDim2.new(1,-24,0,32);desc.TextWrapped=true end
    return h
end
function Section:Divider(config)
    config=config or {};local h,p=makeRow(self,{Title=config.Title or ""},18);h.Row.BackgroundTransparency=1
    local line=create("Frame",h.Row,{BackgroundColor3=p.Outline,BorderSizePixel=0,Position=UDim2.new(0,0,.5,0),Size=UDim2.new(1,0,0,1)});setRole(line,"Outline",self.Window);return h
end
function Section:Progress(config)
    config=config or {};local spec=type(config.Value)=="table" and config.Value or {}
    local lo=tonumber(spec.Min or config.Min) or 0;local hi=tonumber(spec.Max or config.Max) or 100
    local initial=tonumber(spec.Value or spec.Default or config.Default) or lo
    local h,p=makeRow(self,config,66)
    local track=create("Frame",h.Row,{Name="Track",BackgroundColor3=p.Outline,BorderSizePixel=0,Position=UDim2.new(0,12,0,48),Size=UDim2.new(.76,-12,0,6)})
    corner(track,3);setRole(track,"Outline",self.Window)
    local fill=create("Frame",track,{Name="Fill",BackgroundColor3=p.Accent,BorderSizePixel=0,Size=UDim2.new(0,0,1,0)})
    corner(fill,3);setRole(fill,"Accent",self.Window)
    local read=text(h.Row,"",12,p.SubText,true);read.Position=UDim2.new(.78,0,0,41);read.Size=UDim2.new(.2,0,0,18);read.TextXAlignment=Enum.TextXAlignment.Right;setRole(read,"SubText",self.Window)
    h.Min,h.Max,h.Default=lo,hi,initial
    h._refresh=function(self)
        local fraction=math.clamp(((tonumber(self.Value) or lo)-lo)/math.max(hi-lo,1e-6),0,1)
        TweenService:Create(fill,TweenInfo.new(.18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(fraction,0,1,0)}):Play()
        read.Text=if type(config.Format)=="function" then tostring(config.Format(self.Value)) else string.format("%d%%",math.floor(fraction*100+.5))
    end
    h:SetValue(initial,false);h.Track=track;h.Fill=fill;h.Readout=read
    return h
end
function Section:Viewport(config)
    config=config or {}
    local height=math.clamp(tonumber(config.Height) or 188,132,360)
    local h,p=makeRow(self,config,height)
    local view=create("ViewportFrame",h.Row,{Name="ModelPreview",BackgroundColor3=p.Input,BorderSizePixel=0,
        Position=UDim2.fromOffset(8,48),Size=UDim2.new(1,-16,1,-56),Ambient=Color3.fromRGB(170,185,210),
        LightColor=Color3.fromRGB(255,245,230),LightDirection=Vector3.new(-1,-1,-1),ZIndex=2})
    corner(view,10);setRole(view,"Input",self.Window);themedOutline(view,self.Window,1)
    local world=create("WorldModel",view,{Name="World"})
    local camera=create("Camera",view,{Name="PreviewCamera",FieldOfView=tonumber(config.FieldOfView) or 38})
    view.CurrentCamera=camera
    local hModel
    local function fit(model)
        if not model then return end
        local ok,boxC,boxS=pcall(function()
            if model:IsA("Model") then return model:GetBoundingBox() end
            return model.CFrame,model.Size
        end)
        if not ok then return end
        local center,size
        if model:IsA("Model") then center,size=boxC,boxS else center,size=boxC,model.Size end
        local radius=math.max(size.X,size.Y,size.Z,1)*1.65
        camera.CFrame=CFrame.lookAt(center.Position+Vector3.new(radius*.8,radius*.55,radius),center.Position)
    end
    local function setModel(source)
        if hModel then hModel:Destroy();hModel=nil end
        if not source or not source:IsA("Model") and not source:IsA("BasePart") then return false end
        local ok,copy=pcall(function()return source:Clone()end)
        if not ok or not copy then return false end
        if copy:IsA("BasePart") then
            local wrapper=Instance.new("Model");wrapper.Name="PreviewModel";copy.Parent=wrapper;copy=wrapper
        end
        for _,part in ipairs(copy:GetDescendants()) do if part:IsA("BasePart") then part.Anchored=true end end
        copy.Parent=world;hModel=copy;fit(copy);return true
    end
    local initial=config.Model
    if initial then setModel(initial) end
    local speed=tonumber(config.SpinSpeed) or .65
    local spinning=false
    local elapsed=0
    local basePivot
    if hModel then basePivot=hModel:GetPivot() end
    local spinConnection
    local function stopSpin()
        if not spinConnection then return end
        spinConnection:Disconnect()
        for i=#self.Window._connections,1,-1 do if self.Window._connections[i]==spinConnection then table.remove(self.Window._connections,i);break end end
        spinConnection=nil
    end
    local function startSpin()
        if spinConnection or not hModel then return end
        spinConnection=RunService.RenderStepped:Connect(function(dt)
            if hModel and hModel.Parent and self.Window.Main.Visible and self.Window.SelectedTab==h.Section.Tab then
                elapsed+=dt*speed;hModel:PivotTo(basePivot*CFrame.Angles(0,elapsed,0))
            end
        end)
        table.insert(self.Window._connections,spinConnection)
    end
    h._cleanup=stopSpin
    h.SetModel=function(_,model)local ok=setModel(model);if ok then elapsed=0;basePivot=hModel:GetPivot();h.Model=hModel;if spinning then stopSpin();startSpin()end end;return ok end
    h.SetAutoRotate=function(_,enabled)
        spinning=not not enabled
        if spinning and hModel then elapsed=0;basePivot=hModel:GetPivot();startSpin() else stopSpin() end
        return h
    end
    h.SetSpinSpeed=function(_,value)speed=tonumber(value) or speed;return h end
    h.SetFieldOfView=function(_,value)
        local fov=math.clamp(tonumber(value) or camera.FieldOfView,20,70)
        if self.Window.Animations~=false then TweenService:Create(camera,TweenInfo.new(.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{FieldOfView=fov}):Play()
        else camera.FieldOfView=fov end
        return h
    end
    if config.AutoRotate==true then spinning=true;startSpin() end
    h.Viewport=view;h.Camera=camera;h.World=world;h.Model=hModel
    return h
end
function Section:Badge(config)
    config=config or {};local h,p=makeRow(self,config,44)
    local tag=create("TextLabel",h.Row,{Name="Badge",BackgroundColor3=p.AccentSoft,BorderSizePixel=0,Text="",TextColor3=p.Accent,
        Font=Enum.Font.GothamSemibold,TextSize=11,TextXAlignment=Enum.TextXAlignment.Center,Position=UDim2.new(1,-102,.5,-12),Size=UDim2.fromOffset(88,24)})
    corner(tag,12)
    local status=tostring(config.Status or "Accent"):lower()
    h.Default=config.Value or config.Text or "Ready"
    h._refresh=function(self)
        local paletteNow=themeOf(self.Window)
        local color=if status=="success" or status=="ok" then paletteNow.Success elseif status=="warning" then paletteNow.Warning elseif status=="error" or status=="danger" then paletteNow.Danger else paletteNow.Accent
        tag.Text=tostring(self.Value or "");tag.TextColor3=color;tag.BackgroundColor3=color:Lerp(paletteNow.Background,.84)
    end
    h:SetValue(config.Value or config.Text or "Ready",false);h.Badge=tag
    return h
end
function Section:TextInput(config) return self:Input(config) end
function Section:SearchDropdown(config) config=table.clone(config or {});config.Searchable=true;return self:Dropdown(config) end
function Section:MultiDropdown(config) config=table.clone(config or {});config.Multi=true;return self:Dropdown(config) end
function Section:ColorPicker(config) return self:Colorpicker(config) end
function Section:ProgressBar(config) return self:Progress(config) end
function Section:Label(config) return self:Paragraph(config) end
function Tab:Button(c) return self:_default():Button(c) end
function Tab:Toggle(c) return self:_default():Toggle(c) end
function Tab:Slider(c) return self:_default():Slider(c) end
function Tab:Dropdown(c) return self:_default():Dropdown(c) end
function Tab:Input(c) return self:_default():Input(c) end
function Tab:Colorpicker(c) return self:_default():Colorpicker(c) end
function Tab:ColorPicker(c) return self:Colorpicker(c) end
function Tab:Keybind(c) return self:_default():Keybind(c) end
function Tab:Paragraph(c) return self:_default():Paragraph(c) end
function Tab:Label(c) return self:_default():Label(c) end
function Tab:Divider(c) return self:_default():Divider(c) end
function Tab:Progress(c) return self:_default():Progress(c) end
function Tab:ProgressBar(c) return self:Progress(c) end
function Tab:Badge(c) return self:_default():Badge(c) end
function Tab:TextInput(c) return self:_default():TextInput(c) end
function Tab:SearchDropdown(c) return self:_default():SearchDropdown(c) end
function Tab:MultiDropdown(c) return self:_default():MultiDropdown(c) end
function Tab:_default() if not self.DefaultSection then self.DefaultSection=self:Section({Title="Controls"}) end;return self.DefaultSection end
function Window:GetAllElements() return table.clone(self.Elements) end
local function encodeConfigValue(value)
    local kind=typeof(value)
    if kind=="Color3" then return {__type="Color3",R=value.R,G=value.G,B=value.B}
    elseif kind=="EnumItem" then return {__type="EnumItem",EnumType=value.EnumType.Name,Name=value.Name}
    elseif kind=="Vector2" then return {__type="Vector2",X=value.X,Y=value.Y}
    elseif kind=="Vector3" then return {__type="Vector3",X=value.X,Y=value.Y,Z=value.Z}
    elseif kind=="UDim" then return {__type="UDim",Scale=value.Scale,Offset=value.Offset}
    elseif kind=="UDim2" then return {__type="UDim2",X=encodeConfigValue(value.X),Y=encodeConfigValue(value.Y)}
    elseif type(value)=="table" then local out={};for k,v in pairs(value) do out[k]=encodeConfigValue(v) end;return out end
    return value
end
local function decodeConfigValue(value)
    if type(value)~="table" then return value end
    if value.__type=="Color3" then return Color3.new(value.R,value.G,value.B)
    elseif value.__type=="Vector2" then return Vector2.new(value.X,value.Y)
    elseif value.__type=="Vector3" then return Vector3.new(value.X,value.Y,value.Z)
    elseif value.__type=="UDim" then return UDim.new(value.Scale,value.Offset)
    elseif value.__type=="UDim2" then local x,y=decodeConfigValue(value.X),decodeConfigValue(value.Y);return UDim2.new(x.Scale,x.Offset,y.Scale,y.Offset)
    elseif value.__type=="EnumItem" then
        local ok,enum=pcall(function()return Enum[value.EnumType]end)
        return ok and enum and enum[value.Name] or nil
    end
    local out={};for k,v in pairs(value) do out[k]=decodeConfigValue(v) end;return out
end
function Window:GetConfig()
    local flags={};for _,e in ipairs(self.Elements) do if e.Flag then flags[e.Flag]=encodeConfigValue(e.Value) end end
    return {Theme=self.Theme or UniversalUI.Theme,Flags=flags}
end
function Window:ExportConfig() return HttpService:JSONEncode(self:GetConfig()) end
function Window:SaveConfig() return self:ExportConfig() end
function Window:GetState() return self:GetConfig() end
function Window:SetState(state)
    if type(state)=="table" and state.Flags==nil then
        if state.Theme~=nil then state={Theme=state.Theme,Flags={}}
        else state={Flags=state} end
    end
    return self:ApplyConfig(state)
end
function Window:LoadConfig(config) return self:ApplyConfig(config) end
function Window:ApplyConfig(config)
    if type(config)=="string" then config=HttpService:JSONDecode(config) end
    config=config or {};if config.Theme and UniversalUI.Themes[config.Theme] then self:SetTheme(config.Theme) end
    for _,e in ipairs(self.Elements) do local v=config.Flags and config.Flags[e.Flag];if v~=nil then e:SetValue(decodeConfigValue(v),false) end end
    return self
end
function Window:ResetConfig()
    for _,e in ipairs(self.Elements) do e:SetValue(e.Default,false) end
    self:SetTheme("Dark");return self
end
function Window:Dialog(config)
    config=config or {};local p=themeOf(self);local shade=create("Frame",self.Gui,{Name="DialogShade",BackgroundColor3=p.Background,BackgroundTransparency=.35,Size=UDim2.fromScale(1,1),ZIndex=100});setRole(shade,"Background",self)
    local card=create("Frame",shade,{BackgroundColor3=p.Card,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(360,190),ZIndex=101});corner(card,14);setRole(card,"Card",self);themedOutline(card,self,1);addGradient(card,self,"GradientTop","Card",90)
    local title=text(card,config.Title or "Confirm",18,p.Text,true);title.Position=UDim2.fromOffset(18,15);title.Size=UDim2.new(1,-36,0,28);title.ZIndex=102;setRole(title,"Text",self)
    local desc=text(card,config.Content or config.Description or "",14,p.SubText,false);desc.Position=UDim2.fromOffset(18,49);desc.Size=UDim2.new(1,-36,0,70);desc.TextWrapped=true;desc.ZIndex=102;setRole(desc,"SubText",self)
    local function close() if shade.Parent then shade:Destroy() end end
    local cancel=button(card,config.CancelText or "Cancel",p.Button,p.Text);cancel.Position=UDim2.new(0,18,1,-52);cancel.Size=UDim2.fromOffset(142,36);cancel.ZIndex=102;setRole(cancel,"Button",self);cancel.Activated:Connect(function()safeCallback(config.OnCancel);close()end)
    local confirm=button(card,config.ConfirmText or "Confirm",p.Accent,p.Text);confirm.Position=UDim2.new(1,-160,1,-52);confirm.Size=UDim2.fromOffset(142,36);confirm.ZIndex=102;setRole(confirm,"AccentButton",self);confirm.Activated:Connect(function()safeCallback(config.OnConfirm);close()end)
    return {Close=close,Instance=shade}
end
function Window:Confirm(config) return self:Dialog(config) end
function Window:Toast(config) return self:Notify(config) end
function Window:Prompt(config)
    config=config or {};local p=themeOf(self)
    local shade=create("Frame",self.Gui,{Name="PromptShade",BackgroundColor3=p.Background,BackgroundTransparency=.38,Size=UDim2.fromScale(1,1),ZIndex=100});setRole(shade,"Background",self)
    local card=create("Frame",shade,{BackgroundColor3=p.Card,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(380,220),ZIndex=101})
    corner(card,14);setRole(card,"Card",self);themedOutline(card,self,1);addGradient(card,self,"GradientTop","Card",90)
    local title=text(card,config.Title or "Enter a value",18,p.Text,true);title.Position=UDim2.fromOffset(18,16);title.Size=UDim2.new(1,-36,0,28);title.ZIndex=102;setRole(title,"Text",self)
    local desc=text(card,config.Content or config.Description or "",13,p.SubText,false);desc.Position=UDim2.fromOffset(18,48);desc.Size=UDim2.new(1,-36,0,36);desc.TextWrapped=true;desc.ZIndex=102;setRole(desc,"SubText",self)
    local input=create("TextBox",card,{Text=tostring(config.Default or ""),PlaceholderText=config.Placeholder or "Type here…",ClearTextOnFocus=false,
        TextColor3=p.Text,PlaceholderColor3=p.SubText,TextSize=14,Font=Enum.Font.Gotham,BackgroundColor3=p.Input,BorderSizePixel=0,
        Position=UDim2.fromOffset(18,96),Size=UDim2.new(1,-36,0,38),ZIndex=102,TextXAlignment=Enum.TextXAlignment.Left})
    corner(input,8);setRole(input,"Input",self);create("UIPadding",input,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,8)})
    local function close() if shade.Parent then shade:Destroy() end end
    local cancel=button(card,config.CancelText or "Cancel",p.Button,p.Text);cancel.Position=UDim2.new(1,-176,1,-50);cancel.Size=UDim2.fromOffset(72,34);cancel.ZIndex=102;setRole(cancel,"Button",self)
    local submit=button(card,config.ConfirmText or "Save",p.Accent,p.Text);submit.Position=UDim2.new(1,-96,1,-50);submit.Size=UDim2.fromOffset(78,34);submit.ZIndex=102;setRole(submit,"AccentButton",self)
    cancel.Activated:Connect(function()safeCallback(config.OnCancel);close()end)
    submit.Activated:Connect(function()safeCallback(config.Callback,input.Text);close()end)
    return {Close=close,Submit=function()safeCallback(config.Callback,input.Text);close()end,Input=input,Instance=shade}
end
function UniversalUI:CreateWindow(config)
    config=config or {}
    local callbacks=copyCallbackMap(config.Callbacks,"Callbacks")
    local actions=copyCallbackMap(config.Actions,"Actions")
    local player=Players.LocalPlayer
    assert(player,"CreateWindow must be called from a client LocalScript")
    local playerGui=player:WaitForChild("PlayerGui")
    local old=playerGui:FindFirstChild(config.Name or "UniversalUI_Library");if old then old:Destroy() end
    local gui=create("ScreenGui",playerGui,{Name=config.Name or "UniversalUI_Library",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=config.DisplayOrder or 20})
    local chosenTheme=config.Theme or UniversalUI.Theme
    if not UniversalUI.Themes[chosenTheme] then chosenTheme=UniversalUI.Theme end
    local window=setmetatable({
        Gui=gui,Title=config.Title or "Universal",Theme=chosenTheme,Tabs={},Elements={},
        Callbacks=callbacks,Actions=actions,
        _themed={},_gradients={},_connections={},Animations=config.Animations~=false,_editableImages={},
        MinSize=config.MinSize or Vector2.new(500,340),MaxSize=config.MaxSize or Vector2.new(1100,800),
    },Window)
    local p=themeOf(window)
    local defaultSize=UDim2.fromOffset(760,520)
    local camera=workspace.CurrentCamera
    if camera then
        local viewport=camera.ViewportSize
        if viewport.X<950 or viewport.Y<650 then defaultSize=UDim2.new(.94,0,.86,0) end
    end
    local main=create("Frame",gui,{Name="Main",BackgroundColor3=p.Surface,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=config.Size or defaultSize,Active=true})
    corner(main,16);themedOutline(main,window,1);window.Main=main;setRole(main,"Surface",window)
    if not config.Size and camera then
        window._autoSize=true
        table.insert(window._connections,camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            local v=camera.ViewportSize
            if v.X<950 or v.Y<650 then main.Size=UDim2.new(.94,0,.86,0) else main.Size=UDim2.fromOffset(760,520) end
        end))
    end
    addGradient(main,window,"GradientTop","GradientBottom",90)
    addEditableAmbient(window,main)
    local top=create("Frame",main,{Name="Topbar",BackgroundColor3=p.Card,BorderSizePixel=0,Size=UDim2.new(1,0,0,54),Active=true});corner(top,16);window.Topbar=top;setRole(top,"Card",window)
    addGradient(top,window,"GradientTop","Surface",0)
    local accentRail=create("Frame",top,{Name="AccentRail",BackgroundColor3=p.Accent,BorderSizePixel=0,Position=UDim2.new(0,0,1,-2),Size=UDim2.new(1,0,0,2)})
    setRole(accentRail,"Accent",window)
    local title=text(top,window.Title,17,p.Text,true);title.Position=UDim2.fromOffset(16,0);title.Size=UDim2.new(1,-70,1,0);window.TitleLabel=title;setRole(title,"Text",window)
    window.Icon=config.Icon;window.IconObject=makeIcon(top,config.Icon,24,UDim2.fromOffset(14,13),window)
    if window.IconObject then title.Position=UDim2.fromOffset(48,0);title.Size=UDim2.new(1,-104,1,0) end
    local close=button(top,"×",p.Button,p.Text);close.Position=UDim2.new(1,-44,.5,-16);close.Size=UDim2.fromOffset(32,32);close.TextSize=20;setRole(close,"Button",window);close.Activated:Connect(function()window:Close()end)
    local sidebar=create("Frame",main,{Name="Sidebar",BackgroundColor3=p.Background,BorderSizePixel=0,Position=UDim2.fromOffset(8,58),Size=UDim2.new(0,148,1,-68)});corner(sidebar,10);window.Sidebar=sidebar;setRole(sidebar,"Background",window)
    local tabList=create("ScrollingFrame",sidebar,{Name="Tabs",BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.fromOffset(5,6),Size=UDim2.new(1,-10,1,-12),CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=7,Active=true,ScrollingEnabled=true,ElasticBehavior=Enum.ElasticBehavior.WhenScrollable})
    create("UIListLayout",tabList,{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder});window.TabList=tabList
    tabList.ScrollBarImageColor3=p.Accent;table.insert(window._themed,{object=tabList,role="Accent"})
    local pages=create("Frame",main,{Name="Pages",BackgroundTransparency=1,Position=UDim2.fromOffset(164,58),Size=UDim2.new(1,-172,1,-68)});window.Pages=pages
    local drag=false;top.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=true;window._dragStart=i.Position;window._startPos=main.Position end end)
    table.insert(window._connections,UIS.InputChanged:Connect(function(i)if drag and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-window._dragStart;main.Position=window._startPos+UDim2.fromOffset(d.X,d.Y)end end))
    table.insert(window._connections,UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then drag=false end end))
    window.ToggleKey=config.ToggleKey or Enum.KeyCode.RightControl
    table.insert(window._connections,UIS.InputBegan:Connect(function(i,processed)if not processed and not UIS:GetFocusedTextBox() and i.KeyCode==window.ToggleKey then window:Toggle()end end))
    if config.Resizable~=false then
        local grip=button(main,"◢",p.Button,p.Icon);grip.Position=UDim2.new(1,-34,1,-28);grip.Size=UDim2.fromOffset(28,24);setRole(grip,"Button",window)
        local resizing=false;grip.InputBegan:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then resizing=true;window._resizeStart=i.Position;window._sizeStart=main.Size end end)
        table.insert(window._connections,UIS.InputChanged:Connect(function(i)if resizing and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local d=i.Position-window._resizeStart;local w=math.clamp(window._sizeStart.X.Offset+d.X,window.MinSize.X,window.MaxSize.X);local h=math.clamp(window._sizeStart.Y.Offset+d.Y,window.MinSize.Y,window.MaxSize.Y);main.Size=UDim2.fromOffset(w,h)end end))
        table.insert(window._connections,UIS.InputEnded:Connect(function(i)if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then resizing=false end end))
    end
    table.insert(UniversalUI._windows,window);window:_applyTheme()
    return window
end
-- Familiar Create/Add aliases make the module easy to adapt without claiming WindUI parity.
Window.CreateTab=Window.Tab
Window.AddTab=Window.Tab
Window.CreateSection=Window.Section
Window.AddSection=Window.Section
Tab.CreateSection=Tab.Section
Tab.Switch=Tab.Toggle
Section.Switch=Section.Toggle
Section.Action=Section.Button
Tab.Action=Tab.Button
local componentAliases={
    Button="Button",Action="Button",Toggle="Toggle",Switch="Toggle",Slider="Slider",Dropdown="Dropdown",SearchDropdown="SearchDropdown",
    MultiDropdown="MultiDropdown",Input="Input",TextInput="TextInput",Colorpicker="Colorpicker",ColorPicker="ColorPicker",
    Keybind="Keybind",Paragraph="Paragraph",Label="Label",Divider="Divider",Progress="Progress",ProgressBar="ProgressBar",Badge="Badge",Viewport="Viewport",
}
for alias,target in pairs(componentAliases) do
    Tab["Add"..alias]=Tab[target]
    Tab["Create"..alias]=Tab[target]
    Section["Add"..alias]=Section[target]
    Section["Create"..alias]=Section[target]
end
UniversalUI.Window=Window
UniversalUI.Tab=Tab
UniversalUI.Section=Section
UniversalUI.Element=Element
return UniversalUI
