-- UniversalUI v1.5 reference-style library • loadstring-compatible module source
-- Returns a library table with :CreateWindow(); use UniversalUI_Loadstring_Caller.lua as its caller.
-- Keeps the v1.5 two-column layout and bottom navigation with a neutral grayscale Dark theme.
-- Includes interactive API examples, a real ViewportFrame, and maximize + inner scrolling.

local function buildScreen(config)
    local new, off, rgb = Instance.new, UDim2.fromOffset, Color3.fromRGB
    local function gray(v) return rgb(v, v, v) end
    local white = gray(255)
    local screen = new("ScreenGui")
    screen.Name = "UniversalUI"
    screen.ResetOnSpawn = false
    screen.IgnoreGuiInset = true
    screen.ScreenInsets = Enum.ScreenInsets.None
    screen.SafeAreaCompatibility = Enum.SafeAreaCompatibility.None
    screen.ClipToDeviceSafeArea = false
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screen.DisplayOrder = 10
    screen:SetAttribute("UniversalVersion","1.5")
    screen:SetAttribute("Theme",(config and config.Theme) or "Dark")

    -- Native UI primitives only. No images, HTTP, packages or external scripts.
    local function box(p, name, x, y, w, h, color, radius, class)
        local o = new(class or "Frame")
        o.Name = name
        o.Position, o.Size = off(x,y), off(w,h)
        o.BorderSizePixel = 0
        o.BackgroundColor3 = color or white
        o.BackgroundTransparency = if color then 0 else 1
        if class == "TextButton" then
            o.Text = ""
            o.AutoButtonColor = false
        end
        if radius then
            local round = new("UICorner")
            round.CornerRadius = if radius == true then UDim.new(0.5,0) else UDim.new(0,radius)
            round.Parent = o
        end
        o.Parent = p
        return o
    end

    local function button(p, name, x,y,w,h)
        return box(p,name,x,y,w,h,nil,nil,"TextButton")
    end

    local function ramp(o, rot, values)
        local stops = {}
        for i, value in ipairs(values) do
            local color = if type(value) == "number" then gray(value) else value
            stops[i] = ColorSequenceKeypoint.new((i-1)/(#values-1),color)
        end
        local g = new("UIGradient")
        g.Color = ColorSequence.new(stops)
        g.Rotation = rot
        g.Parent = o
        return g
    end

    local function clipped(g, t)
        local key = NumberSequenceKeypoint.new
        g.Transparency = NumberSequence.new({key(0,0), key(t-0.007,0),key(t+0.007,1),key(1,1)})
    end

    local fontPath = "rbxasset://fonts/families/Roboto.json"
    local bold = Font.new(fontPath, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
    local regular = Font.new(fontPath, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    local function label(p,name,x,y,w,h,text,size,color,isRegular,center)
        local a = box(p,name,x,y,w,h,nil,nil,"TextLabel")
        a.Text, a.TextSize = text, size
        a.FontFace = if isRegular then regular else bold
        a.TextColor3 = color or gray(250)
        a.TextXAlignment = if center then Enum.TextXAlignment.Center else Enum.TextXAlignment.Left
        a.TextYAlignment = Enum.TextYAlignment.Center
        a.TextTruncate = Enum.TextTruncate.AtEnd
        return a
    end

    local function rect(p,x,y,w,h,c,r)
        return box(p,"Shape",x,y,w,h,c,r)
    end
    local function disk(p,x,y,d,c)
        local o = rect(p,x,y,d,d,c,true)
        o.AnchorPoint = Vector2.new(.5,.5)
        return o
    end
    local function stroke(p,x,y,x2,y2,width,c,flat)
        local dx,dy = x2-x,y2-y
        local len = math.sqrt(dx*dx+dy*dy)
        local o = rect(p,math.round((x+x2)/2),math.round((y+y2)/2),math.round(len)+(if flat then 0 else width),width,c,if flat then nil else true)
        o.AnchorPoint = Vector2.new(.5,.5)
        o.Rotation = math.deg(math.atan2(dy,dx))
        return o
    end
    local function triangle(p,x,y,width,c)
        local a = rect(p,x,y,width,width,white,2)
        a.AnchorPoint = Vector2.new(.5,.5)
        a.Rotation = 45
        clipped(ramp(a,45,{c,c}),.535)
    end

    -- All artwork is drawn in a 70 x 70 local coordinate system.
    local iconAssets={
        Target="rbxassetid://134242818164054", Run="rbxassetid://139192589041315",
        Cube="rbxassetid://101768155599700", Info="rbxassetid://124560466474914",
        Sliders="rbxassetid://85538382643347", Jump="rbxassetid://84505444262658",
        Wings="rbxassetid://114551690399915", Up="rbxassetid://108818207813537",
        Home="rbxassetid://98755624629571", Player="rbxassetid://136485052187963",
        Visual="rbxassetid://100033680381365", Layout="rbxassetid://79858853850600",
        Settings="rbxassetid://80758916183665", Reset="rbxassetid://110116685948665",
    }
    local iconNames={Target="crosshair",Run="footprints",Cube="box",Info="info",Sliders="sliders-horizontal",
        Jump="move-up",Wings="wind",Up="arrow-up-to-line",Home="house",Player="user-round",Visual="eye",
        Layout="panels-top-left",Settings="settings",Reset="rotate-ccw"}
    local function glyph(parent,which,cx,cy,selected)
        local f=box(parent,"Glyph",cx-35,cy-35,70,70)
        local image=new("ImageLabel")
        image.Name="Lucide"
        image.BackgroundTransparency=1
        image.BorderSizePixel=0
        image.Size=off(40,40)
        image.Position=off(15,15)
        image.Image=iconAssets[which] or iconAssets.Info
        image.ImageColor3=if selected then gray(245) else gray(215)
        image.ScaleType=Enum.ScaleType.Fit
        image:SetAttribute("LucideName",iconNames[which] or "info")
        image.Parent=f
        return f
    end

    local bounds = box(screen,"Bounds",0,0,0,0)
    bounds.Size = UDim2.fromScale(1,1)
    local window = box(bounds,"Window",0,0,1257,673,gray(7))
    window.Position = UDim2.fromScale(.5,.5)
    window.AnchorPoint = Vector2.new(.5,.5)
    window.Active = true
    window.ClipsDescendants = true
    local scaler = new("UIScale")
    scaler.Name,scaler.Scale,scaler.Parent = "Fit",.75,window
    local rim=box(window,"Rim",2,2,0,0,white)
    rim.Size = UDim2.new(1,-4,1,-4)
    ramp(rim,0,{78,82,90,54})
    local face=box(window,"Surface",6,5,0,0,white)
    face.Size=UDim2.new(1,-12,1,-10)
    ramp(face,90,{25,27,31,22})
    local function fold(p,x,y,w,rotation,values)
        local patch=rect(p,x,y,w,w,white)
        clipped(ramp(patch,rotation,values),.5)
    end
    local header=box(window,"Header",6,5,1245,83)
    header.ZIndex=3
    local function placeAmbient(parent,name,x,y,w,h,alpha)
        local image=new("ImageLabel")
        image.Name=name; image.BackgroundTransparency=1; image.BorderSizePixel=0
        image:SetAttribute("ProceduralAmbient",true)
        image.Position=off(x,y); image.Size=off(w,h); image.ImageTransparency=alpha or 0.18
        image.ScaleType=Enum.ScaleType.Stretch
        image.Parent=parent
        return image
    end
    placeAmbient(header,"ProceduralAmbient",680,0,390,83,0.1)



    local logo=box(header,"Brand",46,10,64,64,white)
    logo.Rotation=0
    ramp(logo,90,{white,gray(253),gray(213),gray(170)})
    rect(logo,23,23,18,18,gray(26))
    rect(header,161,13,2,55,gray(83))
    label(header,"Title",198,5,805,44,(config and config.Title) or "Universal",36)
    label(header,"Version",199,47,805,26,"v1.5",21,gray(177))
    local meter=box(header,"Meter",937,22,115,40,gray(45),10)
    label(meter,"Percent",0,0,115,40,"100%",22,gray(245),false,true)
    meter.Visible=false
    local drag=button(header,"Drag",0,0,1070,81)
    drag.Selectable=false; drag.ZIndex=3
    local function systemButton(id,x)
        local b=button(header,id,x,10,64,61)
        b.BackgroundTransparency=0
        ramp(b,90,{154,154,154})
        ramp(rect(b,3,3,58,55,white),90,{37,39})
        return b
    end
    local minimize = systemButton("Minimize",1085)
    ramp(rect(minimize,20,31,25,7,white,true),90,{220,224})
    box(minimize,"Plus",29,22,7,25,gray(212),true).Visible=false
    local close = systemButton("Close",1171)
    ramp(stroke(close,22,19,44,42,8,white),0,{241,165})
    ramp(stroke(close,44,19,22,42,8,white),0,{241,165})

    local body = box(window,"Body",6,86,1245,480)
    placeAmbient(body,"ProceduralAmbient",0,0,1245,480,0.2)
    rect(body,0,0,1245,1,gray(45))
    rect(body,621,3,1,474,gray(42))
    rect(body,0,479,1245,1,gray(40))
    local tabs=box(window,"Tabs",6,566,1245,102)




    -- Clip a moving sheet instead of nesting input-consuming native scrollers.
    -- Coordinates are in design pixels, independent of the UIScale on Window.
    local function viewport(parent,name,x,y,w,h,axis)
        local view=box(parent,name,x,y,w,h)
        view.ClipsDescendants=true
        view.Active=true
        view:SetAttribute("Axis",axis)
        local sheet=box(view,"Sheet",0,0,w,h)
        local side=axis=="Y"
        local scrub=button(view,"Scrub",if side then w-11 else 8,if side then 6 else h-10,
            if side then 11 else w-16,if side then h-15 else 10)
        scrub.Selectable=false
        scrub.ZIndex=4
        local track=box(scrub,"Line",if side then 4 else 0,if side then 0 else 3,
            if side then 3 else w-16,if side then h-15 else 3,gray(48),true)
        local thumb=box(track,"Marker",0,0,3,3,gray(139),true)
        thumb.Size=UDim2.fromScale(1,1)
        return view,sheet
    end
    local function arrow(id,x,direction)
        local b=button(tabs,id,x,18,49,66)
        local a=24-5*direction
        local bX=24+6*direction
        local c=if direction<0 then gray(79) else gray(218)
        stroke(b,a,25,bX,33,4,c)
        stroke(b,a,41,bX,33,4,c)
    end
    arrow("Previous",1,-1)
    arrow("Next",1149,1)
    local strip,rail=viewport(tabs,"Strip",52,0,1096,102,"X")
    local tabCount=0
    local function navButton(name,iconX,textX)
        local w=206
        local x=8+218*tabCount
        tabCount+=1
        local b=button(rail,name,x,18,w,66)
        b.LayoutOrder=tabCount
        rail.Size=off(math.max(strip.Size.X.Offset,x+w+8),102)
        b:SetAttribute("Route",name)
        for _,active in ipairs({false,true}) do
            local state=box(b,if active then "Selected" else "Normal",0,0,w,66)
            state.Visible=(name=="Layout")==active
            ramp(rect(state,0,0,w,66,white,true),90,if active then {rgb(75,75,75),rgb(48,48,48)} else {rgb(39,39,39),rgb(32,32,32)})
            local tile=rect(state,3,3,w-6,60,white,true)
            if active then
                ramp(tile,90,{186,228,255,216,175,198})
            else
                ramp(tile,90,{40,29,21})
            end
            glyph(state,name,iconX,33,active)
            label(state,"Caption",textX,13,w-textX-8,40,name,21,if active then gray(246) else gray(208))
        end
    end
    navButton("Home",80,124)
    navButton("Player",77,123)
    navButton("Visual",76,122)
    navButton("Settings",65,107)
    navButton("Layout",72,116)
    navButton("API",76,116)
    navButton("3D",76,116)

    -- A generous touch target with three diagonal grip marks at the actual corner.
    local resize=button(window,"Resize",1197,613,60,60)
    resize.ZIndex=7
    for i=0,2 do
        local a=12+i*12
        stroke(resize,a,49,49,a,4,gray(226-i*30))
    end

    -- Both the Studio model and this script expose the same purely local attributes.
    local function framed(o)
        o.BackgroundTransparency=0
        o.BackgroundColor3=gray(48)
        local outerRound=new("UICorner")
        outerRound.CornerRadius=UDim.new(0,12)
        outerRound.Parent=o
        local fill=box(o,"Inset",1,1,0,0,gray(22))
        fill.Size=UDim2.new(1,-2,1,-2)
        local innerRound=new("UICorner")
        innerRound.CornerRadius=UDim.new(0,11)
        innerRound.Parent=fill
    end
    local function page(id,leftTitle,rightTitle)
        local pg=box(body,id,0,3,1245,474)
        pg:SetAttribute("Page",id)
        pg:SetAttribute("SectionCount",2)
        pg.Visible=id=="Layout"
        for i,title in ipairs({leftTitle,rightTitle}) do
            local cell=box(pg,if i==1 then "LeftTitle" else "RightTitle",if i==1 then 12 else 633,11,598,69,white)
            cell:SetAttribute("SectionTitle",title)
            cell:SetAttribute("SectionIndex",i)
            framed(cell)
            label(cell,"Eyebrow",23,7,525,17,string.format("SECTION  %02d",i),13,gray(137),true)
            label(cell,"Caption",23,25,535,35,title,25)
            rect(cell,23,59,34,2,gray(100),true)
        end
        viewport(pg,"LeftList",0,84,620,390,"Y")
        viewport(pg,"RightList",621,84,620,390,"Y")
        return pg
    end
    local function row(pg,side,pos,kind,key,art,title,desc)
        local sheet=(if side==1 then pg.LeftList else pg.RightList).Sheet
        local top=({8,95,182,269})[pos] or 356+(pos-5)*86
        local h=74
        local isButton=kind=="Switch" or kind=="Action"
        local o=box(sheet,key,12,top,598,h,white,nil,if isButton then "TextButton" else "Frame")
        o.LayoutOrder=pos
        sheet.Size=off(620,math.max(sheet.Size.Y.Offset,top+h+9))
        o:SetAttribute("Kind",kind)
        framed(o)
        local info=kind=="Info"
        local mid=math.round(h*.5)
        glyph(o,art,if info then 47 else 58,mid+(if art=="Target" then 0 else 1))
        local x=if info then 91 else 125
        local size=if info or kind=="Slider" then 20 else 23
        local titleY=mid-30
        label(o,"Caption",x,titleY,if info then 435 else 343,30,title,size)
        if desc then
            label(o,"Description",x,mid+4,if info then 434 else 343,26,desc,18,gray(191),true)
        end
        return o,mid
    end
    local function toggle(pg,side,pos,key,art,title,desc,default)
        local o,mid=row(pg,side,pos,"Switch",key,art,title,desc)
        if screen:GetAttribute(key)==nil then screen:SetAttribute(key,default) end
        local on=screen:GetAttribute(key)
        local rail=box(o,"Rail",if side==1 then 492 else 493,mid-21,86,42,white,true)
        ramp(rail,90,{10,14,17})
        local light=box(rail,"Light",0,0,86,42,white,true)
        ramp(light,90,{rgb(184,184,184),rgb(119,119,119)})
        light.BackgroundTransparency=if on then 0 else 1
        local knob=box(rail,"Thumb",if on then 48 else 4,4,34,34)
        local shadow=rect(knob,-3,-1,40,38,gray(1),true)
        shadow.BackgroundTransparency=.92
        rect(knob,0,0,34,34,white,true)
    end
    local function slider(pg,side,pos,key,art,title,value,low,high)
        local o,mid=row(pg,side,pos,"Slider",key,art,title,nil)
        if screen:GetAttribute(key)==nil then screen:SetAttribute(key,value) end
        o:SetAttribute("Low",low); o:SetAttribute("High",high)
        local field=box(o,"Readout",480,mid-18,88,30,gray(15),8,"TextBox")
        field.Text=tostring(screen:GetAttribute(key)); field.TextSize=22; field.FontFace=bold
        field.TextColor3=white; field.ClearTextOnFocus=true; field.MultiLine=false
        field.TextTruncate=Enum.TextTruncate.AtEnd
        field.TextXAlignment=Enum.TextXAlignment.Center
        local area=button(o,"Adjust",125,mid-2,340,34)
        local track=box(area,"Track",9,13,312,8,gray(13),true)
        local fraction=(screen:GetAttribute(key)-low)/(high-low)
        local fill=box(track,"Fill",0,0,0,8,white,true)
        fill.Size=UDim2.fromScale(fraction,1)
        ramp(fill,90,{255,198})
        local handle=box(track,"Handle",0,0,22,22,white,true)
        handle.AnchorPoint=Vector2.new(.5,.5)
        handle.Position=UDim2.fromScale(fraction,.5)
        ramp(handle,90,{255,220,151})
    end
    local function info(pg,side,pos,title,desc)
        local o,mid=row(pg,side,pos,"Info","Status","Info",title or "Status",desc or "Script is ready!")
        local dot=box(o,"Indicator",552,mid-11,22,22,white,true)
        ramp(dot,90,{rgb(102,255,83),rgb(11,222,22)})
    end
    local function action(pg,side,pos,key,art,title,desc)
        local o,mid=row(pg,side,pos,"Action",key,art,title,desc)
        stroke(o,547,mid-10,557,mid,5,gray(208))
        stroke(o,557,mid,547,mid+10,5,gray(186))
    end

    -- HOME: layout, labels and initial values from the reference image.
    local home=page("Home","Main Features","Custom Settings")
    toggle(home,1,1,"Aimbot","Target","Aimbot","Enable aimbot",true)
    toggle(home,1,2,"SpeedBoost","Run","Speed Boost","Increase your speed",false)
    toggle(home,1,3,"ESPPlayers","Cube","ESP Players","Show players ESP",true)
    info(home,1,4)
    slider(home,2,1,"WalkSpeed","Sliders","WalkSpeed",16,0,40)
    slider(home,2,2,"JumpPower","Jump","JumpPower",50,0,100)
    toggle(home,2,3,"FlyHack","Wings","Fly Hack","Enable flight",true)
    toggle(home,2,4,"InfiniteJump","Up","Infinite Jump","Jump without limit",false)

    -- Additional views share values with Home. They never modify gameplay.
    local player=page("Player","Movement","Abilities")
    slider(player,1,1,"WalkSpeed","Sliders","WalkSpeed",16,0,40)
    slider(player,1,2,"JumpPower","Jump","JumpPower",50,0,100)
    toggle(player,1,3,"SpeedBoost","Run","Speed Boost","Increase your speed",false)
    action(player,1,4,"ResetMovement","Reset","Reset Movement","Restore the original values")
    toggle(player,2,1,"FlyHack","Wings","Fly Hack","Enable flight",true)
    toggle(player,2,2,"InfiniteJump","Up","Infinite Jump","Jump without limit",false)
    action(player,2,3,"ResetAbilities","Reset","Reset Abilities","Restore the original switches")
    info(player,2,4,"Preview","Local interface only")

    action(player,1,5,"GoVisual","Visual","Display Options","Open the Visual tab")
    action(player,2,5,"GoSettings","Settings","Interface Settings","Open the Settings tab")

    local visual=page("Visual","Indicators","Display Options")
    toggle(visual,1,1,"Aimbot","Target","Aimbot","Enable aimbot",true)
    toggle(visual,1,2,"ESPPlayers","Cube","ESP Players","Show players ESP",true)
    action(visual,1,3,"ResetIndicators","Reset","Reset Indicators","Restore the original switches")
    info(visual,1,4)
    toggle(visual,2,1,"RowIcons","Cube","Row Icons","Show icons beside labels",true)
    toggle(visual,2,2,"Descriptions","Info","Descriptions","Show secondary text",true)
    toggle(visual,2,3,"StatusLight","Visual","Status Light","Show the green indicator",true)
    action(visual,2,4,"ResetDisplay","Reset","Reset Display","Restore the display options")

    action(visual,1,5,"GoPlayer","Player","Player Options","Open the Player tab")
    toggle(visual,2,5,"Animations","Wings","Smooth Motion","Animate scrolling and dragging",true)
    action(visual,2,6,"GoLayout","Layout","Window Layout","Size presets and navigation")

    local settings=page("Settings","Interface","Window Controls")
    slider(settings,1,1,"UISize","Sliders","UI Scale (%)",100,50,175)
    toggle(settings,1,2,"Animations","Wings","Smooth Motion","Animate scrolling and dragging",true)
    toggle(settings,1,3,"Movable","Target","Drag Window","Move using the title bar",true)
    action(settings,1,4,"Center","Home","Center Window","Move back to the center")
    action(settings,2,1,"ResetAll","Reset","Reset All","Restore default UI settings")
    action(settings,2,2,"Collapse","Sliders","Minimize","Show only the title bar")
    action(settings,2,3,"Hide","Visual","Close UI","Hide this window")
    info(settings,2,4,"Keyboard shortcut","Right Ctrl to hide or reopen")

    slider(settings,1,5,"ScrollSpeed","Sliders","Wheel Speed (%)",100,40,200)
    toggle(settings,1,6,"SwipeTabs","Layout","Swipe Tabs","Swipe across a list to switch tabs",true)
    action(settings,2,5,"Fit","Layout","Fit to Screen","Reset size and position • Home")
    action(settings,2,6,"GoLayout","Layout","Window Layout","Open size presets")

    local layout=page("Layout","Window Size","Navigation")
    slider(layout,1,1,"UISize","Layout","UI Scale (%)",100,50,175)
    action(layout,1,2,"Small","Layout","Compact • 75%","Reduce the window size")
    action(layout,1,3,"Fit","Home","Fit to Screen • 100%","Restore size and center • Home")
    local demo=row(layout,1,4,"Info","DropdownDemo","Layout","Theme","Choose a color palette")
    demo.Size=off(598,78)
    demo.Caption.Size=off(220,34)
    demo.Description.Size=off(220,30)
    action(layout,1,5,"Large","Layout","Large • 125%","Enlarge the interface")
    action(layout,1,6,"Center","Target","Center Window","Keep current size")
    action(layout,1,7,"ExpandUI","Layout","Expand UI + scroll","Maximize and reveal more controls")
    local picker=box(demo,"DropdownSample",286,20,292,48,gray(28),8,"TextButton")
    picker.ZIndex=3
    ramp(picker,80,{58,58,58})
    local pickerInset=box(picker,"Inset",2,2,288,44,gray(24),6)
    pickerInset.ZIndex=4
    ramp(pickerInset,80,{34,34,34})
    local pickerLabel=label(picker,"Value",14,1,230,44,"Choose an option",18,gray(232))
    pickerLabel.ZIndex=5
    local arrowA=stroke(picker,258,19,266,25,3,gray(205))
    local arrowB=stroke(picker,266,25,274,19,3,gray(205))
    arrowA.ZIndex=5; arrowB.ZIndex=5
    local themeMenu=box(window,"ThemeOptions",304,142,292,456,gray(33),12)
    themeMenu.ZIndex=20
    themeMenu.Visible=false
    themeMenu.Active=true
    ramp(themeMenu,84,{42,42,42})
    local themeInset=box(themeMenu,"Inset",2,2,288,452,gray(20),10)
    themeInset.ZIndex=21
    ramp(themeInset,80,{31,31,31})
    local themeNames={"Dark","Light","Rose","Plant","Indigo","Sky","Violet","Amber","Midnight","Graphite","Ocean","Mocha","Emerald","Pearl","Aurora","Prism","Studio"}
    local themeSwatches={
        Dark={190,190,190},Light={84,111,208},Rose={215,137,168},Plant={131,189,145},
        Indigo={164,154,240},Sky={113,183,213},Violet={187,145,214},Amber={214,169,86},
        Midnight={121,167,232},Graphite={181,192,204},Ocean={120,181,169},Mocha={196,155,118},
        Emerald={131,197,155},Pearl={109,128,103},Aurora={112,225,207},Prism={214,156,255},Studio={217,154,43},
    }
    for i,name in ipairs(themeNames) do
        local opt=button(themeMenu,"Theme"..name,6,5+(i-1)*26,280,25)
        opt.ZIndex=22
        opt.BackgroundColor3=gray(42)
        opt.BackgroundTransparency=.2
        local text=label(opt,"Caption",12,0,208,25,name,16,gray(242))
        text.ZIndex=23
        local swatch=disk(opt,260,12,13,rgb(table.unpack(themeSwatches[name])))
        swatch.ZIndex=23
    end
    slider(layout,2,1,"ScrollSpeed","Sliders","Wheel Speed (%)",100,40,200)
    toggle(layout,2,2,"SwipeTabs","Layout","Swipe Tabs","Swipe across a list to switch tabs",true)
    toggle(layout,2,3,"Movable","Target","Drag Window","Move beyond screen edges",true)
    toggle(layout,2,4,"Animations","Wings","Smooth Motion","Animate scrolling and dragging",true)
    action(layout,2,5,"ResetScroll","Up","Scroll to Top","Return all lists to the top")
    action(layout,2,6,"GoHome","Home","Home Tab","Open the main page")

    -- API examples are presented inside the same two-column, bottom-navigation UI.
    local apiPage=page("API","Component APIs","Values & feedback")
    action(apiPage,1,1,"DemoButton","Info","AddButton / AddAction","Run a local callback")
    toggle(apiPage,1,2,"DemoToggle","Wings","AddToggle / AddSwitch","Boolean value + callback",false)
    slider(apiPage,1,3,"DemoSlider","Sliders","AddSlider",50,0,100)
    local function apiValueRow(pg,side,pos,key,title,desc,values,multi)
        local o,mid=row(pg,side,pos,"Info",key,"Layout",title,desc)
        local field=button(o,"ValueButton",338,mid-20,236,40)
        field.BackgroundColor3=gray(39);field.Text="";field.ZIndex=4
        ramp(field,90,{66,66,66})
        local inset=box(field,"Inset",2,2,232,36,gray(25),7)
        inset.ZIndex=5
        local caption=label(field,"Value",10,0,212,36,tostring(values[1]),16,gray(245),false,true)
        caption.ZIndex=6
        local index=1
        field.Activated:Connect(function()
            index=index%#values+1
            local chosen=values[index]
            if multi then
                local selected=screen:GetAttribute(key) or "Overview"
                screen:SetAttribute(key,chosen)
                caption.Text=selected==chosen and ("None selected") or (selected.." + "..chosen)
            else
                screen:SetAttribute(key,chosen);caption.Text=tostring(chosen)
            end
        end)
        return o,field,caption
    end
    apiValueRow(apiPage,1,4,"DemoDropdown","AddDropdown / SearchDropdown","Tap the value to cycle options",{"Balanced","Efficient","Detailed","Adaptive"},false)
    apiValueRow(apiPage,1,5,"DemoMulti","AddMultiDropdown","Tap to change visible panel set",{"Overview","Activity","Status","Help"},true)
    local inputRow,inputMid=row(apiPage,1,6,"Info","DemoInput","Info","AddTextInput","Type a value in the field")
    local inputBox=Instance.new("TextBox");inputBox.Name="APIInput";inputBox.ClearTextOnFocus=false;inputBox.PlaceholderText="Layout name";inputBox.Text="My layout";inputBox.TextSize=16;inputBox.Font=Enum.Font.Gotham;inputBox.TextColor3=gray(245);inputBox.PlaceholderColor3=gray(155);inputBox.BackgroundColor3=gray(25);inputBox.BorderSizePixel=0;inputBox.Position=UDim2.fromOffset(338,inputMid-20);inputBox.Size=UDim2.fromOffset(236,40);inputBox.ZIndex=5;inputBox.Parent=inputRow
    local inputRound=Instance.new("UICorner");inputRound.CornerRadius=UDim.new(0,7);inputRound.Parent=inputBox
    local colorRow,colorMid=row(apiPage,1,7,"Info","DemoColor","Info","AddColorPicker","Tap a swatch to change accent")
    local swatches={Color3.fromRGB(190,190,190),Color3.fromRGB(121,167,232),Color3.fromRGB(131,197,155),Color3.fromRGB(215,137,168)}
    for i,c in ipairs(swatches) do
        local sw=button(colorRow,"ColorSwatch"..i,338+(i-1)*54,colorMid-16,42,32);sw.BackgroundColor3=c;sw.ZIndex=5
        local cr=Instance.new("UICorner");cr.CornerRadius=UDim.new(0,8);cr.Parent=sw
        sw.Activated:Connect(function()screen:SetAttribute("DemoAccent",c);sw:SetAttribute("Selected",true)end)
    end
    action(apiPage,2,1,"DemoKeybind","Info","AddKeybind","Tap then press a key")
    local progressRow,progressMid=row(apiPage,2,2,"Info","DemoProgress","Info","AddProgress / ProgressBar","Set and read progress value")
    local pTrack=box(progressRow,"APIProgressTrack",338,progressMid-8,236,16,gray(53),true);pTrack.ZIndex=4
    local pFill=box(pTrack,"APIProgressFill",0,0,0,16,gray(190),true);pFill.Size=UDim2.fromScale(.64,1);pFill.ZIndex=5
    local badgeRow,badgeMid=row(apiPage,2,3,"Info","DemoBadge","Info","AddBadge","Status · Ready")
    local badge=label(badgeRow,"APIBadge",405,badgeMid-17,168,34,"READY",15,gray(230),false,true);badge.BackgroundColor3=gray(53);badge.BackgroundTransparency=0;badge.ZIndex=4
    local divRow,divMid=row(apiPage,2,4,"Info","DemoParagraph","Info","AddParagraph / AddLabel","Readable title + description")
    local divider=box(divRow,"APIDivider",338,divMid+18,236,2,gray(106),true);divider.ZIndex=4
    action(apiPage,2,5,"DemoNotify","Info","Notify / Confirm / Prompt","Run the dialog and toast examples")
    action(apiPage,2,6,"Go3D","Cube","Open 3D Preview","Real Roblox ViewportFrame sample")
    action(apiPage,2,7,"DemoConfig","Layout","Config API","Get / Set / Export / Apply / Reset")
    action(apiPage,2,8,"DemoLifecycle","Settings","Window + element lifecycle","SetTheme · SetSize · Lock · Destroy")
    action(apiPage,1,8,"DemoDivider","Info","AddDivider","Separate related controls")
    info(apiPage,1,9,"Aliases","Switch · Action · TextInput · ColorPicker · ProgressBar · Label")
    action(apiPage,2,9,"DemoAddTheme","Layout","UI:AddTheme()","Add and apply a custom warm theme")
    action(apiPage,2,10,"DemoState","Layout","GetValue / SetValue / Config","Save or restore the local example state")

    local threeDPage=page("3D","Viewport API","Model controls")
    local viewCard=box(threeDPage.LeftList.Sheet,"RobloxViewportCard",12,8,596,278,gray(24),12)
    viewCard:SetAttribute("Kind","ViewportCard")
    local viewTitle=label(viewCard,"ViewportTitle",16,8,560,28,"Section:Viewport() · Real Model Preview",17,gray(245))
    local worldView=Instance.new("ViewportFrame");worldView.Name="RobloxViewportFrame";worldView.Position=UDim2.fromOffset(12,42);worldView.Size=UDim2.new(1,-24,1,-54);worldView.BackgroundColor3=gray(11);worldView.BorderSizePixel=0;worldView.Ambient=Color3.fromRGB(185,185,185);worldView.LightColor=Color3.fromRGB(245,245,245);worldView.LightDirection=Vector3.new(-1,-1,-1);worldView.Parent=viewCard
    local vRound=Instance.new("UICorner");vRound.CornerRadius=UDim.new(0,10);vRound.Parent=worldView
    local world=Instance.new("WorldModel");world.Name="PreviewWorld";world.Parent=worldView
    local camera=Instance.new("Camera");camera.Name="PreviewCamera";camera.FieldOfView=38;camera.Parent=worldView;worldView.CurrentCamera=camera
    local previewModel=Instance.new("Model");previewModel.Name="UniversalPreviewModel";previewModel.Parent=world
    local core=Instance.new("Part");core.Name="Core";core.Shape=Enum.PartType.Ball;core.Size=Vector3.new(2.4,2.4,2.4);core.Material=Enum.Material.SmoothPlastic;core.Color=Color3.fromRGB(200,200,200);core.Anchored=true;core.Parent=previewModel
    local halo=Instance.new("Part");halo.Name="Halo";halo.Shape=Enum.PartType.Cylinder;halo.Size=Vector3.new(.12,3.8,3.8);halo.Material=Enum.Material.Neon;halo.Color=Color3.fromRGB(120,120,120);halo.Anchored=true;halo.CFrame=CFrame.Angles(0,0,math.rad(72));halo.Parent=previewModel
    local boxC,boxS=previewModel:GetBoundingBox();local radius=math.max(boxS.X,boxS.Y,boxS.Z)*1.65;camera.CFrame=CFrame.lookAt(boxC.Position+Vector3.new(radius*.8,radius*.55,radius),boxC.Position)
    local threeDSheet=threeDPage.LeftList.Sheet;threeDSheet.Size=off(620,304)
    slider(threeDPage,2,1,"DemoFOV","Sliders","SetFieldOfView",38,20,70)
    toggle(threeDPage,2,2,"DemoRotate","Wings","SetAutoRotate","Toggle automatic model rotation",true)
    slider(threeDPage,2,3,"DemoSpinSpeed","Sliders","SetSpinSpeed",45,10,200)
    action(threeDPage,2,4,"DemoSetModel","Cube","SetModel(model)","Replace the current preview model")
    info(threeDPage,2,5,"Runtime note","This page uses an actual Roblox ViewportFrame + WorldModel, not an HTML mock.")

    local dialogShade=box(bounds,"APIDialog",0,0,0,0,Color3.new(0,0,0),nil)
    dialogShade.Size=UDim2.fromScale(1,1);dialogShade.BackgroundTransparency=.38;dialogShade.Visible=false;dialogShade.ZIndex=40;dialogShade.Active=true
    local dialogCard=box(dialogShade,"DialogCard",0,0,440,230,gray(27),14)
    dialogCard.AnchorPoint=Vector2.new(.5,.5);dialogCard.Position=UDim2.fromScale(.5,.5);dialogCard.ZIndex=41
    local dialogTitle=label(dialogCard,"DialogTitle",22,16,396,32,"Confirm / Prompt API",20,gray(245));dialogTitle.ZIndex=42
    local dialogMessage=label(dialogCard,"DialogMessage",22,54,396,48,"This example only changes local UI state.",15,gray(175),true);dialogMessage.TextWrapped=true;dialogMessage.ZIndex=42
    local dialogInput=Instance.new("TextBox");dialogInput.Name="PromptInput";dialogInput.PlaceholderText="Optional prompt value";dialogInput.Text="";dialogInput.TextSize=15;dialogInput.Font=Enum.Font.Gotham;dialogInput.TextColor3=gray(245);dialogInput.PlaceholderColor3=gray(145);dialogInput.BackgroundColor3=gray(17);dialogInput.BorderSizePixel=0;dialogInput.Position=UDim2.fromOffset(22,108);dialogInput.Size=UDim2.fromOffset(396,38);dialogInput.ZIndex=42;dialogInput.Parent=dialogCard
    local diRound=Instance.new("UICorner");diRound.CornerRadius=UDim.new(0,7);diRound.Parent=dialogInput
    local function dialogButton(name,title,x)
        local b=button(dialogCard,name,x,166,122,42);b.BackgroundColor3=gray(62);b.Text=title;b.TextColor3=gray(245);b.TextSize=15;b.Font=Enum.Font.GothamBold;b.ZIndex=42
        local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,8);c.Parent=b
        return b
    end
    local confirmDemo=dialogButton("ConfirmDemo","Confirm",22)
    local promptDemo=dialogButton("PromptDemo","Prompt",159)
    local cancelDemo=dialogButton("CancelDemo","Close",296)
    confirmDemo.Activated:Connect(function()screen:SetAttribute("LastDialogResult","Confirmed");dialogShade.Visible=false end)
    promptDemo.Activated:Connect(function()screen:SetAttribute("LastPromptValue",dialogInput.Text);dialogShade.Visible=false end)
    cancelDemo.Activated:Connect(function()dialogShade.Visible=false end)
    local toastDemo=box(bounds,"APINotification",0,0,350,56,gray(43),11);toastDemo.AnchorPoint=Vector2.new(.5,0);toastDemo.Position=UDim2.new(.5,0,0,18);toastDemo.Visible=false;toastDemo.ZIndex=50
    label(toastDemo,"ToastText",12,4,326,48,"UniversalUI notification",15,gray(235),false,true).ZIndex=51

    -- Independent of the window, so an off-screen title bar can always be recovered.
    local rescue=button(bounds,"Recover",0,0,188,44)
    rescue.AnchorPoint=Vector2.new(.5,1)
    rescue.Position=UDim2.new(.5,0,1,-24)
    rescue.ZIndex=20
    rescue.Visible=false
    ramp(rect(rescue,0,0,188,44,white,true),70,{220,220,220})
    ramp(rect(rescue,2,2,184,40,white,true),85,{38,38})
    label(rescue,"Caption",0,0,188,44,"↺  Restore UI",18,white,false,true)
    local reopen=button(bounds,"Reopen",0,0,160,52)
    reopen.AnchorPoint=Vector2.new(.5,.5)
    reopen.Position=UDim2.fromScale(.5,.5)
    reopen.Visible=false
    ramp(rect(reopen,0,0,160,52,white,true),90,{220,220,220})
    ramp(rect(reopen,2,2,156,48,white,true),90,{38,38})
    label(reopen,"Caption",0,0,160,52,"Universal",23,white,false,true)
    return screen
end

local function invokeCallback(callback, ...)
    local ok, err = pcall(callback, ...)
    if not ok then
        warn("[UniversalUI] callback failed: " .. tostring(err))
    end
end

local function attach(screen, listeners, handle)
    local function emit(category, key, ...)
        local categoryListeners = listeners[category]
        local callbacks = categoryListeners and categoryListeners[key]
        if not callbacks then return end
        for _, subscription in ipairs(table.clone(callbacks)) do
            if subscription.Connected then
                invokeCallback(subscription.Callback, ...)
            end
        end
    end

    local input = game:GetService("UserInputService")
    local tweens = game:GetService("TweenService")
    local run = game:GetService("RunService")
    local gui = game:GetService("GuiService")
    local bounds = screen:WaitForChild("Bounds")
    local window = bounds:WaitForChild("Window")
    local header, body, tabs = window.Header, window.Body, window.Tabs
    local resize, scale = window.Resize, window.Fit
    local reopen, rescue = bounds.Reopen, bounds.Recover
    local WIDTH, HEIGHT = window.Size.X.Offset, window.Size.Y.Offset
    local MIN_SIZE, MAX_SIZE = 50, 175
    local defaults=screen:GetAttributes()
    local pages, routes, order, lists, rows, linked = {}, {}, {}, {}, {}, {}
    local connections, running, scrolls = {}, {}, {}
    local V2, offset, clamp = Vector2.new, UDim2.fromOffset, math.clamp
    local mouse, touch = Enum.UserInputType.MouseButton1, Enum.UserInputType.Touch
    local current, compact, grab, blocked = "Layout", false, nil, false
    local base, left, target, factor, zoom = 1, V2(0,0), V2(0,0), 1, 1
    local dirty, moving, lastTap = false, false, nil
    local themeNames={"Dark","Light","Rose","Plant","Indigo","Sky","Violet","Amber","Midnight","Graphite","Ocean","Mocha","Emerald","Pearl","Aurora","Prism","Studio"}
    local function hex(value)
        value=value:gsub("#","")
        return Color3.fromRGB(tonumber(value:sub(1,2),16),tonumber(value:sub(3,4),16),tonumber(value:sub(5,6),16))
    end
    local function palette(bg,surface,card,outline,text,sub,accent,soft,buttonColor,icon,input,success)
        return {Background=hex(bg),Surface=hex(surface),Card=hex(card),Outline=hex(outline),Text=hex(text),SubText=hex(sub),
            Accent=hex(accent),AccentSoft=hex(soft),Button=hex(buttonColor),Icon=hex(icon),Input=hex(input),Success=hex(success),
            GradientTop=hex(card),GradientBottom=hex(bg)}
    end
    local palettes={
        Dark=palette("0B0B0B","141414","1C1C1C","353535","F5F5F5","A8A8A8","BEBEBE","303030","222222","D4D4D4","111111","55C69A"),
        Studio=palette("070605","100D08","20180D","5A421F","FFF5DF","CEB98C","E2A52D","533A16","33240E","FFE1A3","100C06","72CB79"),
        Light=palette("F3F5F8","FFFFFF","F9FAFC","DCE2EB","202938","69778A","546FD0","E4EAF9","EDF1F7","58677D","F5F7FA","3D9B72"),
        Rose=palette("140D12","1C121A","271923","49313F","FFF5F8","C9AEBB","D78BA8","422D3A","35212D","F0C7D5","180F15","77B890"),
        Plant=palette("09110D","111B15","19271E","33483A","F1FAF3","A6B9AA","83BD91","273C2D","203329","BDE2C4","0D1711","83BD91"),
        Indigo=palette("0C0B17","151426","1E1D32","393750","F5F2FF","B2AEC9","A49AF0","37334F","292740","D0CAFF","11101D","69B999"),
        Sky=palette("091219","121F29","192B37","354F5E","F1F8FC","A8BFCE","71B7D5","294555","203744","C1E5F3","0D1921","68B995"),
        Violet=palette("110D18","1B1424","281D33","473553","FAF4FF","C3B1D0","BB91D6","45344F","34263E","E4C8EE","15101D","70BA99"),
        Amber=palette("120F0A","1D180F","292215","4C3E29","FFF8EA","CBBE9D","D6A956","443722","382D1C","F2D69D","171208","75B68F"),
        Midnight=palette("080F1A","101A29","17253A","2E4059","F1F5FF","A4B3C8","79A7E8","233954","1B2B42","C5D9F5","0C1522","55B990"),
        Graphite=palette("101215","181C21","20262D","3A424B","F4F5F6","A9B0B8","B5C0CC","353C44","292F36","D3DAE2","14181D","68B996"),
        Ocean=palette("071216","0D1B20","14262C","2B454B","EEF8F6","A3BCB7","78B5A9","24403E","1A3235","BFE5DA","0B171A","78B5A9"),
        Mocha=palette("140F0C","1E1713","2A211B","4B3D34","F8F2EB","C8B7A6","C49B76","44362C","382B23","E5D2BC","18120F","72B58D"),
        Emerald=palette("09120F","111D18","192921","354B3E","F0F8F2","A8BDAF","83C59B","294234","20362A","C4E6CE","0D1812","83C59B"),
        Pearl=palette("F1F1ED","FBFBF8","FFFFFF","DADBD4","242721","70766B","6D8067","E3E8DE","E9ECE4","52604C","F5F5F0","548B69"),
        Aurora=palette("090E18","101A2A","18263A","30445E","F3F7FF","A7B8D0","70E1CF","263D50","20354A","D7E9FF","0D1623","4BA98B"),
        Prism=palette("100B15","1A1422","251A30","4A3553","FFF6FF","CFB8D3","F18BC5","5C3262","402447","F3D9FB","17101C","77D7A4"),
    }
    local swatchColors={}
    for name,paletteValue in pairs(palettes) do swatchColors[name]=paletteValue.Accent end
    local themeOriginal={}
    local hoverEdges={}
    local function hasAncestor(object,name)
        local parent=object
        while parent and parent~=screen do
            if parent.Name==name then return true end
            parent=parent.Parent
        end
        return false
    end
    local function hasKindAncestor(object)
        local parent=object
        while parent and parent~=screen do
            if parent:GetAttribute("Kind") then return true end
            parent=parent.Parent
        end
        return false
    end
    local function backgroundRole(object)
        local name=object.Name
        if object:GetAttribute("ProceduralAmbient") then return "AccentSoft" end
        if name=="Indicator" then return "Success" end
        if name=="APIProgressFill" then return "Accent" end
        if string.sub(name,1,11)=="ColorSwatch" then return "ThemeSwatch" end
        if name=="Brand" then return "Accent" end
        if name=="Window" or name=="Body" or name=="Tabs" or name=="Sidebar" then return "Background" end
        if name=="Rim" or name=="Track" or name=="Line" then return "Outline" end
        if name=="Surface" then return hasAncestor(object,"Window") and "Surface" or "Card" end
        if name=="Header" or name=="LeftTitle" or name=="RightTitle" or name=="ThemeOptions" then return "Card" end
        if string.sub(name,1,5)=="Theme" and object:IsA("GuiButton") then return "Button" end
        if name=="Inset" then return hasKindAncestor(object) and "Surface" or "Card" end
        if name=="Selected" then return "AccentSoft" end
        if name=="Normal" then return "Button" end
        if name=="Light" or name=="Fill" or name=="AccentRail" then return "Accent" end
        if name=="Rail" or name=="Options" or name=="Minimize" or name=="Close" or name=="Recover" or name=="Reopen" then return "Button" end
        if name=="Thumb" or name=="Handle" or name=="Plus" then return "Icon" end
        if name=="Readout" or object:IsA("TextBox") then return "Input" end
        if name=="ProceduralAmbient" then return "AccentSoft" end
        if name=="Shape" and hasAncestor(object,"ThemeOptions") then return "ThemeSwatch" end
        if name=="Shape" and hasAncestor(object,"Brand") then return "Background" end
        if name=="Shape" and (hasAncestor(object,"Previous") or hasAncestor(object,"Next")) then return "Icon" end
        if name=="Shape" and (hasAncestor(object,"Minimize") or hasAncestor(object,"Close") or hasAncestor(object,"Resize")) then
            local gradient
            for _,child in ipairs(object:GetChildren()) do if child:IsA("UIGradient") then gradient=child;break end end
            local c=gradient and gradient.Color.Keypoints[1].Value or object.BackgroundColor3
            return (c.R+c.G+c.B)/3>.62 and "Icon" or "Button"
        end
        if name=="Shape" and hasAncestor(object,"Selected") then return "Accent" end
        if name=="Shape" and hasAncestor(object,"Normal") then return "Button" end
        if hasKindAncestor(object) then
            if name=="Shape" or name=="Glyph" then return "Accent" end
            return "Surface"
        end
        if object:GetAttribute("Route") then return "Button" end
        if object:GetAttribute("Kind") then return "Surface" end
        local c=object:IsA("GuiObject") and object.BackgroundColor3 or Color3.new(0,0,0)
        local brightness=(c.R+c.G+c.B)/3
        if math.max(c.R,c.G,c.B)-math.min(c.R,c.G,c.B)>.08 then return "Accent" end
        if brightness<.08 then return "Background" elseif brightness<.17 then return "Surface" elseif brightness<.30 then return "Button" elseif brightness<.58 then return "Outline" else return "Card" end
    end
    local function propertyRole(object,channel)
        if channel=="text" then
            if hasAncestor(object,"Selected") then return "Text" end
            if object.Name=="Description" or object.Name=="Version" or object.Name=="Percent" then return "SubText" end
            local c=object.TextColor3
            return (c.R+c.G+c.B)/3<.72 and "SubText" or "Text"
        elseif channel=="image" then
            return hasAncestor(object,"Selected") and "Text" or "Icon"
        elseif channel=="stroke" then
            return object.Name=="HoverAccent" and "Accent" or "Outline"
        end
        return backgroundRole(object)
    end
    local function gradientColors(object,paletteValue)
        local role=backgroundRole(object.Parent)
        if role=="Accent" then return paletteValue.Accent,paletteValue.AccentSoft end
        if role=="Button" then return paletteValue.Button,paletteValue.AccentSoft end
        if role=="Card" then return paletteValue.GradientTop,paletteValue.Surface end
        if role=="Outline" then return paletteValue.Outline,paletteValue.Background end
        if role=="Icon" then return paletteValue.Icon,paletteValue.SubText end
        if role=="Success" then return paletteValue.Success,paletteValue.Success end
        if role=="Input" then return paletteValue.Input,paletteValue.Surface end
        return paletteValue.Surface,paletteValue.GradientBottom
    end
    local function applyTheme(name)
        local paletteValue=palettes[name] or palettes.Dark
        if not palettes[name] then name="Dark" end
        for _,item in ipairs(themeOriginal) do
            local object=item.object
            if object.Parent then
                if item.bgRole then object.BackgroundColor3=paletteValue[item.bgRole] or paletteValue.Surface end
                if item.textRole then object.TextColor3=paletteValue[item.textRole] or paletteValue.Text end
                if item.placeholderRole and object:IsA("TextBox") then object.PlaceholderColor3=paletteValue[item.placeholderRole] or paletteValue.SubText end
                if item.imageRole then object.ImageColor3=paletteValue[item.imageRole] or paletteValue.Icon end
                if item.strokeRole then object.Color=paletteValue[item.strokeRole] or paletteValue.Outline end
                if item.gradient then
                    local first,last=gradientColors(object,paletteValue)
                    object.Color=ColorSequence.new(first,last)
                end
            end
        end
        for _,edge in ipairs(hoverEdges) do if edge.Parent then edge.Color=paletteValue.Accent end end
        local headerArt=header:FindFirstChild("ProceduralAmbient")
        local bodyArt=body:FindFirstChild("ProceduralAmbient")
        if headerArt then headerArt.ImageColor3=paletteValue.Icon end
        if bodyArt then bodyArt.ImageColor3=paletteValue.Icon end
        if body.Layout and body.Layout.LeftList then
            local row=body.Layout.LeftList.Sheet.DropdownDemo
            if row and row:FindFirstChild("DropdownSample") then row.DropdownSample.Value.Text=name end
        end
    end
    local function cacheTheme()
        for _,obj in ipairs(screen:GetDescendants()) do
            local item={object=obj}
            if obj:IsA("GuiObject") and obj.BackgroundTransparency<1 then
                local role=backgroundRole(obj)
                if role~="ThemeSwatch" then item.bgRole=role end
            end
            if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
                item.textRole=propertyRole(obj,"text")
                if obj:IsA("TextBox") then item.placeholderRole="SubText" end
            end
            if (obj:IsA("ImageLabel") or obj:IsA("ImageButton")) and not obj:GetAttribute("ProceduralAmbient") then
                item.imageRole=propertyRole(obj,"image")
            end
            if obj:IsA("UIStroke") then item.strokeRole=propertyRole(obj,"stroke") end
            if obj:IsA("UIGradient") and backgroundRole(obj.Parent)~="ThemeSwatch" then item.gradient=true end
            if item.bgRole or item.textRole or item.imageRole or item.strokeRole or item.gradient then table.insert(themeOriginal,item) end
        end
    end
    -- Populate the transparent placeholder layers with a reusable code-drawn EditableImage.
    -- This is optional decoration: without Mesh/Image API permission, all native controls still work.
    local proceduralImage
    local function installProceduralArt()
        local headerLayer=header:FindFirstChild("ProceduralAmbient")
        local bodyLayer=body:FindFirstChild("ProceduralAmbient")
        if not headerLayer and not bodyLayer then return end
        local allocated
        local ok,content=pcall(function()
            local size=Vector2.new(192,108)
            allocated=game:GetService("AssetService"):CreateEditableImage({Size=size})
            if not allocated then return nil end
            local pixels=buffer.create(192*108*4)
            local glows={{0.84,0.13,89,129,255,0.67},{0.62,0.79,53,210,190,0.43},{0.97,0.82,190,112,246,0.38}}
            for y=0,107 do
                local ny=y/107
                for x=0,191 do
                    local nx=x/191
                    local total,rr,gg,bb=0,0,0,0
                    for _,g in ipairs(glows) do
                        local dx=(nx-g[1])*1.25; local dy=ny-g[2]
                        local weight=math.exp(-(dx*dx*5.2+dy*dy*8))*g[6]
                        total+=weight; rr+=g[3]*weight; gg+=g[4]*weight; bb+=g[5]*weight
                    end
                    local alpha=math.clamp(math.floor(total*68+0.5),0,58)
                    local i=(y*192+x)*4
                    if total>0 then
                        buffer.writeu8(pixels,i,math.floor(rr/total+0.5))
                        buffer.writeu8(pixels,i+1,math.floor(gg/total+0.5))
                        buffer.writeu8(pixels,i+2,math.floor(bb/total+0.5))
                    else
                        buffer.writeu8(pixels,i,0); buffer.writeu8(pixels,i+1,0); buffer.writeu8(pixels,i+2,0)
                    end
                    buffer.writeu8(pixels,i+3,alpha)
                end
            end
            allocated:WritePixelsBuffer(Vector2.zero,size,pixels)
            return Content.fromObject(allocated)
        end)
        if not ok or not content then
            if allocated then pcall(function() allocated:Destroy() end) end
            return
        end
        proceduralImage=allocated
        if headerLayer then pcall(function() headerLayer.ImageContent=content end) end
        if bodyLayer then pcall(function() bodyLayer.ImageContent=content end) end
    end
    local function watch(signal, callback)
        table.insert(connections,signal:Connect(callback))
    end
    local function read(key) return screen:GetAttribute(key) end
    local function update(key,value)
        if read(key) ~= value then screen:SetAttribute(key,value) end
    end
    local demoFrame=screen:FindFirstChild("RobloxViewportFrame",true)
    local demoCamera=demoFrame and demoFrame.CurrentCamera
    local demoModel=demoFrame and demoFrame:FindFirstChild("PreviewWorld") and demoFrame.PreviewWorld:FindFirstChild("UniversalPreviewModel")
    local demoBase=demoModel and demoModel:GetPivot()
    local demoAngle=0
    watch(screen:GetAttributeChangedSignal("DemoFOV"),function()if demoCamera then demoCamera.FieldOfView=clamp(tonumber(read("DemoFOV")) or 38,20,70)end end)
    watch(screen:GetAttributeChangedSignal("DemoProgress"),function()
        local fill=screen:FindFirstChild("APIProgressFill",true);if fill then fill.Size=UDim2.fromScale(clamp((tonumber(read("DemoProgress")) or 64)/100,0,1),1)end
    end)
    watch(screen:GetAttributeChangedSignal("DemoAccent"),function()
        local c=read("DemoAccent");if typeof(c)=="Color3" then local fill=screen:FindFirstChild("APIProgressFill",true);if fill then fill.BackgroundColor3=c end end
    end)
    watch(run.RenderStepped,function(dt)
        if demoModel and demoModel.Parent and current=="3D" and read("DemoRotate") then
            demoAngle+=dt*((tonumber(read("DemoSpinSpeed")) or 45)/100)
            demoModel:PivotTo(demoBase*CFrame.Angles(0,demoAngle,0))
        end
    end)
    local apiInput=screen:FindFirstChild("APIInput",true)
    if apiInput then watch(apiInput.FocusLost,function()update("DemoInput",apiInput.Text);print("TextInput callback:",apiInput.Text)end)end
    local function animate(o,goal,instant)
        if running[o] then running[o]:Cancel(); running[o]=nil end
        if instant or not read("Animations") then
            for prop,value in pairs(goal) do o[prop]=value end
        else
            local tween=tweens:Create(o,TweenInfo.new(.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),goal)
            running[o]=tween
            tween:Play()
        end
    end
    local function installHoverEffects()
        local noHover={Drag=true,Resize=true,Scrub=true,Plus=true,Previous=true,Next=true}
        for _,object in ipairs(screen:GetDescendants()) do
            local kind=object:GetAttribute("Kind")
            local route=object:GetAttribute("Route")
            local interactive=(object:IsA("TextButton") and not noHover[object.Name]) or kind~=nil or route~=nil
            if interactive and object:IsA("GuiObject") then
                local ok,edge=pcall(function()
                    local stroke=Instance.new("UIStroke")
                    stroke.Name="HoverAccent";stroke.Color=swatchColors[read("Theme") or "Dark"] or swatchColors.Dark
                    stroke.Thickness=1;stroke.Transparency=.78;stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;stroke.Parent=object
                    return stroke
                end)
                if ok then
                    table.insert(hoverEdges,edge)
                    watch(object.MouseEnter,function()
                        animate(edge,{Color=swatchColors[read("Theme") or "Dark"] or swatchColors.Dark,Transparency=.16},false)
                    end)
                    watch(object.MouseLeave,function()animate(edge,{Transparency=.78},false)end)
                end
            end
        end
    end
    local function tap(button,action)
        watch(button.Activated,function(io)
            if io and (io.UserInputType==mouse or io.UserInputType==touch) then
                if blocked or (grab and grab.moved) then return end
            end
            if button:IsA("GuiButton") then
                pcall(function()
                    local scaleObject=button:FindFirstChild("PressScale")
                    if not scaleObject then scaleObject=Instance.new("UIScale");scaleObject.Name="PressScale";scaleObject.Scale=1;scaleObject.Parent=button end
                    tweens:Create(scaleObject,TweenInfo.new(.1,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Scale=.975}):Play()
                    task.delay(.09,function()if scaleObject.Parent then tweens:Create(scaleObject,TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()end end)
                end)
            end
            action()
        end)
    end
    local function inside(o,p)
        local a,s=o.AbsolutePosition,o.AbsoluteSize
        return o.Visible and p.X>=a.X and p.X<a.X+s.X and p.Y>=a.Y and p.Y<a.Y+s.Y
    end
    local function point(io) return V2(io.Position.X,io.Position.Y) end
    local function axis(p,horizontal) return if horizontal then p.X else p.Y end

    -- Movement has NO position clamp. Only zoom and scroll distances have limits.
    window.AnchorPoint=V2(0,0)
    local function checkRescue()
        local view=bounds.AbsoluteSize
        local w=math.min(view.X,left.X+1076*factor)-math.max(0,left.X+6*factor)
        local h=math.min(view.Y,left.Y+86*factor)-math.max(0,left.Y+5*factor)
        rescue.Visible=window.Visible and not grab and (w<math.min(90,600*factor) or h<math.min(20,55*factor))
    end
    local function paintWindow()
        window.Position=offset(math.round(left.X),math.round(left.Y))
        scale.Scale=factor
        checkRescue()
    end
    local function move(to,newZoom,instant)
        target=to
        zoom=newZoom or zoom
        if instant or not read("Animations") then
            left,factor,moving=target,zoom,false
            paintWindow()
        else
            moving,dirty=true,true
        end
    end
    local function center(s,instant)
        local h=if compact then 93 else HEIGHT
        move((bounds.AbsoluteSize-V2(WIDTH,h)*s)*.5,s,instant)
    end
    local function fitViewport()
        local v=bounds.AbsoluteSize
        if v.X<1 or v.Y<1 then return end
        base=math.min(v.X/1344,v.Y/756)
        center(base*clamp(read("UISize"),MIN_SIZE,MAX_SIZE)/100,true)
    end

    -- Per-column and tab-strip scroll positions persist across page changes.
    local function paintScroll(s)
        local u=if s.limit==0 then 0 else s.at/s.limit
        local n=math.round(s.at)
        s.sheet.Position=if s.x then offset(-n,0) else offset(0,-n)
        local pos=u*(1-s.fraction)
        s.marker.Position=if s.x then UDim2.fromScale(pos,0) else UDim2.fromScale(0,pos)
        if s.x then
            for _,pair in ipairs({{tabs.Previous,s.at>.5},{tabs.Next,s.at<s.limit-.5}}) do
                local c=if pair[2] then .86 else .31
                for _,bar in ipairs(pair[1]:GetChildren()) do bar.BackgroundColor3=Color3.new(c,c,c) end
            end
        end
    end
    local function makeScroll(view)
        local x=view:GetAttribute("Axis")=="X"
        local sheet,track=view.Sheet,view.Scrub.Line
        local len=axis(view.Size,x).Offset
        local full=math.max(len,axis(sheet.Size,x).Offset)
        local f=math.max(.075,len/full)
        local s={view=view,sheet=sheet,track=track,marker=track.Marker,x=x,length=len,
            at=0,goal=0,limit=full-len,fraction=f,rate=18,rows={}}
        view.Scrub.Visible=s.limit>0
        s.marker.Size=if x then UDim2.fromScale(f,1) else UDim2.fromScale(1,f)
        table.insert(scrolls,s)
        paintScroll(s)
        return s
    end
    local rail=makeScroll(tabs.Strip)
    local function scroll(s,n,rate,instant)
        s.goal=clamp(n,0,s.limit)
        s.rate=rate or 18
        if instant or not read("Animations") then
            s.at=s.goal
            paintScroll(s)
        else
            dirty=true
        end
    end
    local function reveal(s,o)
        local a=axis(o.Position,s.x).Offset
        local b=a+axis(o.Size,s.x).Offset
        if a<s.goal+7 then scroll(s,a-8,22)
        elseif b>s.goal+s.length-7 then scroll(s,b+8-s.length,22) end
    end
    local function draw(row,instant,override)
        local value=override or read(row.Name)
        if row:GetAttribute("Kind")=="Switch" then
            local r=row.Rail
            animate(r.Light,{BackgroundTransparency=if value then 0 else 1},instant)
            animate(r.Thumb,{Position=offset(if value then 54 else 5,5)},instant)
        else
            local low,high=row:GetAttribute("Low"),row:GetAttribute("High")
            local t=clamp((value-low)/math.max(1,high-low),0,1)
            local track=row.Adjust.Track
            track.Fill.Size=UDim2.fromScale(t,1)
            track.Handle.Position=UDim2.fromScale(t,.5)
            if not row.Readout:IsFocused() then row.Readout.Text=tostring(value) end
        end
    end
    local function styleRows()
        for _,row in ipairs(rows) do
            local info=row:GetAttribute("Kind")=="Info"
            local desc=row:FindFirstChild("Description")
            local lamp=row:FindFirstChild("Indicator")
            local x=if not read("RowIcons") then 22 elseif info then 91 else 125
            row.Glyph.Visible=read("RowIcons")
            local mid=math.round(row.Size.Y.Offset/2)
            if desc then
                desc.Visible=read("Descriptions")
                desc.Position=offset(x,mid+2)
                row.Caption.Position=offset(x,mid-(if desc.Visible then 29 else 17))
            else
                row.Caption.Position=offset(x,mid-30)
                row.Adjust.Position=offset(x-12,mid-3)
            end
            if lamp then lamp.Visible=read("StatusLight") end
        end
    end
    local function setNumber(row,n)
        if not n or n~=n then return end
        local lo,hi=row:GetAttribute("Low"),row:GetAttribute("High")
        update(row.Name,math.round(clamp(n,lo,hi)))
    end
    local function slideNumber(row,p)
        local track=row.Adjust.Track
        local t=clamp((p.X-track.AbsolutePosition.X)/math.max(track.AbsoluteSize.X,1),0,1)
        local lo,hi=row:GetAttribute("Low"),row:GetAttribute("High")
        setNumber(row,lo+(hi-lo)*t)
    end
    local function show(name,instant)
        if not pages[name] then return end
        local dir=routes[name].LayoutOrder-routes[current].LayoutOrder
        current=name
        for key,pg in pairs(pages) do pg.Visible=key==name end
        for key,btn in pairs(routes) do
            btn:FindFirstChild("Normal").Visible=key~=name
            btn:FindFirstChild("Selected").Visible=key==name
        end
        reveal(rail,routes[name])
        local pg=pages[name]
        if not instant and dir~=0 and read("Animations") then
            pg.Position=offset(34*math.sign(dir),3)
        end
        animate(pg,{Position=offset(0,3)},instant)
    end
    local function stepPage(dir)
        local nextIndex=clamp(routes[current].LayoutOrder+dir,1,#order)
        show(order[nextIndex])
    end
    local expanded=false
    local function refreshScrollMetrics()
        for _,s in ipairs(scrolls) do
            local length=axis(s.view.Size,s.x).Offset
            local full=math.max(length,axis(s.sheet.Size,s.x).Offset)
            s.length=length;s.limit=math.max(0,full-length);s.fraction=math.max(.075,length/full)
            s.at=clamp(s.at,0,s.limit);s.goal=clamp(s.goal,0,s.limit)
            s.marker.Size=if s.x then UDim2.fromScale(s.fraction,1) else UDim2.fromScale(1,s.fraction)
            s.view.Scrub.Visible=s.limit>0;paintScroll(s)
        end
    end
    local function setExpanded(on)
        expanded=not not on
        local bodyHeight=480
        local view=bounds.AbsoluteSize
        local fitFactor=math.min((view.X-28)/WIDTH,(view.Y-28)/HEIGHT)
        fitFactor=math.max(.2,fitFactor)
        if expanded then bodyHeight=math.max(480,(view.Y-28)/fitFactor-193) end
        body.Size=offset(1245,bodyHeight)
        window.Size=offset(WIDTH,bodyHeight+193)
        tabs.Position=offset(6,86+bodyHeight)
        resize.Position=offset(1197,bodyHeight+133)
        for _,pg in pairs(pages) do
            pg.Size=offset(1245,bodyHeight-6)
            pg.LeftList.Size=offset(620,bodyHeight-90)
            pg.RightList.Size=offset(620,bodyHeight-90)
        end
        refreshScrollMetrics()
        if expanded then
            fitFactor=math.min((view.X-24)/WIDTH,(view.Y-24)/(bodyHeight+193))
            local position=(view-V2(WIDTH,bodyHeight+193)*fitFactor)*.5
            left,target=position,position;zoom,factor=fitFactor,fitFactor;moving=false;paintWindow()
        else
            factor=base;zoom=base;center(base,true)
        end
        return expanded
    end
    local function setCompact(on)
        if on and expanded then setExpanded(false) end
        compact=on
        window.Size=offset(WIDTH,if on then 93 else HEIGHT)
        body.Visible=not on
        tabs.Visible=not on
        resize.Visible=not on
        header.Minimize.Plus.Visible=on
    end
    local function display(open)
        window.Visible=open
        reopen.Visible=not open
        checkRescue()
    end
    local function restore()
        lastTap=nil
        if expanded then setExpanded(false) end
        setCompact(false)
        display(true)
        update("UISize",100)
        center(base)
    end
    local function reset(keys)
        for _,key in ipairs(keys) do update(key,defaults[key]) end
    end
    local function resetLists()
        for _,s in ipairs(scrolls) do if not s.x then scroll(s,0) end end
    end
    local awaitingDemoKey=false
    local savedApiConfig=nil
    local actions={
        DemoConfig=function() savedApiConfig={Dropdown=screen:GetAttribute("DemoDropdown"),Input=screen:FindFirstChild("APIInput",true) and screen:FindFirstChild("APIInput",true).Text,Slider=screen:GetAttribute("DemoSlider")};print("ExportConfig() snapshot saved") end,
        DemoState=function() if savedApiConfig then update("DemoDropdown",savedApiConfig.Dropdown);update("DemoSlider",savedApiConfig.Slider or 50);local field=screen:FindFirstChild("APIInput",true);if field then field.Text=savedApiConfig.Input or "" end;print("ApplyConfig() restored saved values") else savedApiConfig={Dropdown=screen:GetAttribute("DemoDropdown"),Input=screen:FindFirstChild("APIInput",true) and screen:FindFirstChild("APIInput",true).Text,Slider=screen:GetAttribute("DemoSlider")};print("SaveConfig() snapshot created · press again to restore") end end,
        DemoAddTheme=function() update("Theme","Studio");print("UI:AddTheme({Name='Studio', Accent=Gold}) · SetTheme('Studio')") end,
        DemoLifecycle=function() print("SetTheme · SetTitle · SetIcon · SetSize · SetPosition · SetVisible · Toggle · Focus · Lock/Unlock · Destroy") end,
        DemoDivider=function() print("AddDivider() separates component groups") end,
        ExpandUI=function() setExpanded(not expanded) end,
        GoAPI=function() show("API") end,Go3D=function() show("3D") end,
        DemoButton=function() print("UniversalUI:AddButton callback fired");screen:SetAttribute("DemoProgress",78);local toast=screen:FindFirstChild("APINotification",true);if toast then toast.Visible=true;task.delay(2.4,function()if toast.Parent then toast.Visible=false end end)end end,
        DemoKeybind=function() awaitingDemoKey=true;print("Press a key to set the example keybind") end,
        DemoNotify=function() print("UniversalUI Notify / Confirm / Prompt example");local d=screen:FindFirstChild("APIDialog",true);if d then d.Visible=true end end,
        DemoSetModel=function() local f=screen:FindFirstChild("RobloxViewportFrame",true);local m=f and f:FindFirstChild("PreviewWorld");local part=m and m:FindFirstChild("UniversalPreviewModel") and m.UniversalPreviewModel:FindFirstChild("Core");if part then part.Color=Color3.fromRGB(math.random(140,230),math.random(110,190),math.random(50,125)) end end,
        ResetMovement=function() reset({"WalkSpeed","JumpPower","SpeedBoost"}) end,
        ResetAbilities=function() reset({"FlyHack","InfiniteJump"}) end,
        ResetIndicators=function() reset({"Aimbot","ESPPlayers"}) end,
        ResetDisplay=function() reset({"RowIcons","Descriptions","StatusLight"}) end,
        ResetScroll=resetLists, Fit=restore, Center=function() center(zoom) end,
        Small=function() update("UISize",75) end,
        Large=function() update("UISize",125) end,
        GoPlayer=function() show("Player") end, GoVisual=function() show("Visual") end,
        GoSettings=function() show("Settings") end, GoLayout=function() show("Layout") end,
        GoHome=function() show("Home") end,
        ResetAll=function()
            for k in pairs(linked) do update(k,defaults[k]) end
            update("Theme",defaults.Theme or "Dark")
            restore(); resetLists(); show("Home"); scroll(rail,0)
        end,
        Collapse=function() setCompact(not compact) end,
        Hide=function() display(false) end,
    }
    local function wire(row,kind)
        local key=row.Name
        table.insert(rows,row)
        if kind=="Switch" or kind=="Slider" then
            linked[key]=linked[key] or {}
            table.insert(linked[key],row)
            draw(row,true)
        end
        if kind=="Switch" or kind=="Action" then
            watch(row.MouseEnter,function() row.Inset.BackgroundTransparency=.065 end)
            watch(row.MouseLeave,function() row.Inset.BackgroundTransparency=0 end)
        end
        if kind=="Switch" then
            tap(row,function() update(key,not read(key)) end)
        elseif kind=="Action" then
            tap(row,function()
                local action=actions[key]
                if action then action() end
                emit("Actions",key,handle,key)
            end)
        elseif kind=="Slider" then
            local field=row.Readout
            watch(field.FocusLost,function()
                setNumber(row,tonumber(field.Text))
                field.Text=tostring(read(key))
            end)
        end
    end
    for _,page in ipairs(body:GetChildren()) do
        local name=page:GetAttribute("Page")
        if name then
            pages[name]=page
            lists[name]={makeScroll(page.LeftList),makeScroll(page.RightList)}
            for _,s in ipairs(lists[name]) do
                for _,row in ipairs(s.sheet:GetChildren()) do
                    local kind=row:GetAttribute("Kind")
                    if kind then table.insert(s.rows,row); wire(row,kind) end
                end
            end
        end
    end
    for _,btn in ipairs(rail.sheet:GetChildren()) do
        local name=btn:GetAttribute("Route")
        if name then
            order[btn.LayoutOrder]=name
            routes[name]=btn
            tap(btn,function() show(name) end)
        end
    end
    -- One frame loop: exponential smoothing independent of display frame rate.
    -- When idle, no geometry, descendants or tweens are updated.
    watch(run.RenderStepped,function(dt)
        if not dirty then return end
        dirty=false
        local smooth=read("Animations")
        if moving then
            local a=if smooth then 1-math.exp(-dt*(if grab then 54 else 25)) else 1
            left=left+(target-left)*a
            factor+=(zoom-factor)*a
            if (target-left).Magnitude<.3 and math.abs(zoom-factor)*WIDTH<.3 then
                left,factor,moving=target,zoom,false
            else dirty=true end
            paintWindow()
        end
        for _,s in ipairs(scrolls) do
            if s.at~=s.goal then
                s.at+=(s.goal-s.at)*(if smooth then 1-math.exp(-dt*s.rate) else 1)
                if math.abs(s.at-s.goal)<.25 then s.at=s.goal else dirty=true end
                paintScroll(s)
            end
        end
    end)
    cacheTheme()
    installProceduralArt()
    installHoverEffects()
    applyTheme(read("Theme") or "Dark")
    watch(screen.AttributeChanged,function(key)
        local value=read(key)
        if key=="Theme" then
            applyTheme(value)
            emit("Values",key,value,handle)
            return
        end
        local mirrors=linked[key]
        if mirrors then
            if typeof(value)~=typeof(defaults[key]) or value~=value then
                update(key,defaults[key])
                return
            end
            if type(value)=="number" then
                local row=mirrors[1]
                local v=math.round(clamp(value,row:GetAttribute("Low"),row:GetAttribute("High")))
                if value~=v then update(key,v); return end
            end
            for _,row in ipairs(mirrors) do draw(row,false) end
            if key=="UISize" and not (grab and grab.slider and grab.slider.Name==key) then
                move(target,base*value/100)
            end
            if key=="RowIcons" or key=="Descriptions" or key=="StatusLight" then styleRows() end
        end
        emit("Values",key,value,handle)
    end)

    -- Gesture arbitration: a vertical drag beginning over a slider still scrolls.
    -- A horizontal drag on the slider edits its number, never the active tab.
    local function atColumn(p)
        local pair=lists[current]
        return if p.X<body.AbsolutePosition.X+body.AbsoluteSize.X*.5 then pair[1] else pair[2]
    end
    local function scrubTo(g,p)
        local s=g.s
        local a=axis(s.track.AbsolutePosition,s.x)
        local len=math.max(1,axis(s.track.AbsoluteSize,s.x))
        local u=(axis(p,s.x)-a)/len
        if not g.offset then
            local start=(s.at/math.max(1,s.limit))*(1-s.fraction)
            g.offset=if u>=start and u<=start+s.fraction then u-start else s.fraction/2
        end
        scroll(s,(u-g.offset)*s.limit/math.max(.001,1-s.fraction),55)
    end
    local themePicker=body.Layout.LeftList.Sheet.DropdownDemo.DropdownSample
    local themeMenu=window:WaitForChild("ThemeOptions")
    local menuPosition=themeMenu.Position
    local menuTween
    local function openThemeMenu()
        if menuTween then menuTween:Cancel() end
        themeMenu.Visible=true;themeMenu.Position=menuPosition+UDim2.fromOffset(0,8);themeMenu.BackgroundTransparency=.12
        menuTween=tweens:Create(themeMenu,TweenInfo.new(.24,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=menuPosition,BackgroundTransparency=0})
        menuTween:Play()
    end
    local function closeThemeMenu()
        if not themeMenu.Visible then return end
        if menuTween then menuTween:Cancel() end
        menuTween=tweens:Create(themeMenu,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=menuPosition+UDim2.fromOffset(0,5),BackgroundTransparency=.18})
        menuTween:Play()
        if task and task.delay then task.delay(.16,function()if themeMenu.Parent and themeMenu.BackgroundTransparency>.1 then themeMenu.Visible=false;themeMenu.Position=menuPosition end end)
        else themeMenu.Visible=false;themeMenu.Position=menuPosition end
    end
    local function start(io)
        if grab then return end
        blocked=false
        local p=point(io)
        if not window.Visible or not inside(window,p) or inside(rescue,p) then return end
        if themeMenu.Visible and not inside(themeMenu,p) and not inside(themePicker,p) then closeThemeMenu() end
        if inside(themePicker,p) or inside(themeMenu,p) then return end
        local g={io=io,mouse=io.UserInputType==mouse,origin=p,p=p,from=left,k=factor,
            at=os.clock(),last=os.clock(),velocity=0,moved=false,kind="pending"}
        if inside(header.Drag,p) then
            g.kind="move"
        elseif compact then return
        elseif inside(resize,p) then
            g.kind="size"
            header.Meter.Visible=true
            header.Meter.Percent.Text=tostring(read("UISize")).."%"
        else
            local s
            if inside(rail.view,p) then s=rail
            elseif inside(body,p) then s=atColumn(p)
            else return end
            g.s=s
            if inside(s.view.Scrub,p) then
                g.kind="scrub"
                scrubTo(g,p)
            elseif inside(s.view,p) then
                for _,row in ipairs(s.rows) do
                    if row:GetAttribute("Kind")=="Slider" and inside(row,p) then
                        if inside(row.Readout,p) then return end
                        if inside(row.Adjust,p) then g.slider=row end
                        break
                    end
                end
            end
            if g.kind=="pending" then s.goal=s.at end
            g.start=s.at
        end
        if g.kind=="move" or g.kind=="size" then
            target,zoom,moving=left,factor,false
        end
        grab=g
        checkRescue()
    end
    local function dragTo(p)
        local g=grab
        if not g then return end
        local d=p-g.origin
        if not g.moved and d.Magnitude<(if g.mouse then 4 else 7) then return end
        g.moved,blocked=true,true
        local now=os.clock()
        if g.kind=="pending" then
            if g.s.x or math.abs(d.Y)>=math.abs(d.X) then g.kind="pan"
            elseif g.slider then g.kind="slider"
            elseif read("SwipeTabs") then g.kind="swipe" else g.kind="pan" end
        end
        if g.kind=="move" then
            if read("Movable") then move(g.from+d,g.k) end
        elseif g.kind=="size" then
            -- Project motion onto the window diagonal; keep the opposite corner fixed.
            local k=g.k+(d.X*WIDTH+d.Y*HEIGHT)/(WIDTH*WIDTH+HEIGHT*HEIGHT)
            k=clamp(k,base*MIN_SIZE/100,base*MAX_SIZE/100)
            local n=math.round(k/base*100)
            if g.percent~=n then
                g.percent=n
                header.Meter.Percent.Text=tostring(n).."%"
                for _,row in ipairs(linked.UISize) do draw(row,true,n) end
            end
            move(g.from,k)
        elseif g.kind=="scrub" then scrubTo(g,p)
        elseif g.kind=="slider" then slideNumber(g.slider,p)
        elseif g.kind=="pan" then
            local s=g.s
            local delta=axis(p-g.p,s.x)/factor
            local velocity=-delta/math.max(.009,now-g.last)
            g.velocity=clamp(.42*g.velocity+.58*velocity,-2400,2400)
            scroll(s,g.start-axis(d,s.x)/factor,60)
        elseif g.kind=="swipe" and read("Animations") then
            pages[current].Position=offset(math.round(clamp(d.X/factor*.25,-52,52)),3)
        end
        g.p,g.last=p,now
    end
    local function finish(cancelled)
        local g=grab
        if not g then return end
        grab=nil
        if cancelled then blocked=true end
        local now=os.clock()
        if g.kind=="size" then
            header.Meter.Visible=false
            local n=g.percent or read("UISize")
            update("UISize",n)
            move(g.from,base*n/100)
        elseif g.kind=="move" then
            if not cancelled and not g.moved and now-g.at<.4 then
                if lastTap and now-lastTap.t<.36 and (g.origin-lastTap.p).Magnitude<25 then
                    restore()
                else lastTap={t=now,p=g.origin} end
            else lastTap=nil end
        elseif g.kind=="pending" and g.slider and not cancelled then slideNumber(g.slider,g.origin)
        elseif g.kind=="pan" and not cancelled and read("Animations") and now-g.last<.09 then
            local extra=math.min(210,g.s.length*.48)
            scroll(g.s,g.s.goal+clamp(g.velocity*.095,-extra,extra),14)
        elseif g.kind=="swipe" then
            local dx=g.p.X-g.origin.X
            if not cancelled and math.abs(dx)>clamp(108*factor,32,105) then
                stepPage(if dx<0 then 1 else -1)
            else animate(pages[current],{Position=offset(0,3)}) end
        end
        if g.slider and g.slider.Name=="UISize" and g.kind=="slider" then move(target,base*read("UISize")/100) end
        checkRescue()
    end
    tap(header.Minimize,actions.Collapse)
    tap(header.Close,actions.Hide)
    tap(reopen,function() display(true) end)
    tap(rescue,restore)
    tap(tabs.Previous,function() scroll(rail,rail.goal-math.max(300,rail.length*.78),28) end)
    tap(tabs.Next,function() scroll(rail,rail.goal+math.max(300,rail.length*.78),28) end)
    tap(themePicker,function() if themeMenu.Visible then closeThemeMenu() else openThemeMenu() end end)
    for _,name in ipairs(themeNames) do
        local option=themeMenu:FindFirstChild("Theme"..name)
        if option then tap(option,function() update("Theme",name); closeThemeMenu() end) end
    end
    watch(input.InputChanged,function(io)
        if io.UserInputType==Enum.UserInputType.MouseWheel then
            if grab or not window.Visible or compact then return end
            local p=input:GetMouseLocation()
            local s=if inside(tabs,p) then rail elseif inside(body,p) then atColumn(p) else nil
            if s then
                local step=if s.x then 168 else 97
                scroll(s,s.goal-io.Position.Z*step*read("ScrollSpeed")/100)
            end
        elseif grab and ((grab.mouse and io.UserInputType==Enum.UserInputType.MouseMovement) or (not grab.mouse and io==grab.io)) then
            dragTo(point(io))
        end
    end)
    watch(input.InputEnded,function(io)
        if grab and (io==grab.io or (grab.mouse and io.UserInputType==mouse)) then
            finish(io.UserInputState==Enum.UserInputState.Cancel)
        end
    end)
    watch(input.WindowFocusReleased,function() finish(true) end)
    watch(input.InputBegan,function(io,processed)
        if io.UserInputType==mouse or io.UserInputType==touch then start(io); return end
        if input:GetFocusedTextBox() then return end
        local key=io.KeyCode
        if awaitingDemoKey and key~=Enum.KeyCode.Unknown then
            awaitingDemoKey=false;screen:SetAttribute("DemoKeybind",key.Name)
            local keyRow=screen:FindFirstChild("DemoKeybind",true);local caption=keyRow and keyRow:FindFirstChild("Caption");if caption then caption.Text="AddKeybind · "..key.Name end
            print("Keybind:SetValue(Enum.KeyCode."..key.Name..")");return
        end
        if key==Enum.KeyCode.RightControl and not processed then
            finish(true); display(not window.Visible)
        elseif key==Enum.KeyCode.Home and not processed then
            finish(true); restore()
        elseif window.Visible and not compact and not grab then
            local selected=gui.SelectedObject
            if key==Enum.KeyCode.Left or key==Enum.KeyCode.Right then
                if selected and selected.Name=="Adjust" and selected:IsDescendantOf(pages[current]) then
                    local row=selected.Parent
                    setNumber(row,read(row.Name)+(if key==Enum.KeyCode.Left then -1 else 1))
                elseif selected and selected:IsDescendantOf(tabs) then
                    stepPage(if key==Enum.KeyCode.Left then -1 else 1)
                    gui.SelectedObject=routes[current]
                end
            elseif not processed and (key==Enum.KeyCode.PageDown or key==Enum.KeyCode.PageUp) then
                local sign=if key==Enum.KeyCode.PageUp then -1 else 1
                for _,s in ipairs(lists[current]) do scroll(s,s.goal+sign*291) end
            end
        end
    end)
    watch(gui:GetPropertyChangedSignal("SelectedObject"),function()
        local f=gui.SelectedObject
        if not f or not window.Visible or compact then return end
        if f:IsDescendantOf(rail.sheet) then reveal(rail,f); return end
        for _,s in ipairs(lists[current]) do
            for _,o in ipairs(s.rows) do
                if f==o or f:IsDescendantOf(o) then reveal(s,o); return end
            end
        end
    end)
    watch(bounds:GetPropertyChangedSignal("AbsoluteSize"),function() finish(true);if expanded then setExpanded(true) else fitViewport() end end)
    screen.Destroying:Connect(function()
        for _,link in ipairs(connections) do link:Disconnect() end
        for _,tween in pairs(running) do tween:Cancel() end
        if proceduralImage then pcall(function() proceduralImage:Destroy() end); proceduralImage=nil end
    end)
    styleRows()
    show("Layout",true)
    fitViewport()
end

-- Library entry point. Loading this source returns a reusable UI library table.
local UniversalUI={Version="1.5.0",_windows={}}
local builtInThemes={"Dark","Light","Rose","Plant","Indigo","Sky","Violet","Amber","Midnight","Graphite","Ocean","Mocha","Emerald","Pearl","Aurora","Prism","Studio"}
function UniversalUI:GetThemes() return table.clone(builtInThemes) end
function UniversalUI:AddTheme(spec)
    assert(type(spec)=="table" and type(spec.Name)=="string","AddTheme expects a theme spec with Name")
    if spec.Name=="Studio" then return self end
    error("This build uses fixed theme presets. Add new palettes to the palettes table in attach() to extend it.")
end
function UniversalUI:SetTheme(name)
    assert(table.find(builtInThemes,name),"Unknown theme: "..tostring(name))
    for _,window in ipairs(self._windows) do window:SetTheme(name) end
    return self
end

local function subscribe(handle,category,key,callback)
    assert(type(key)=="string" and key~="","event key must be a non-empty string")
    assert(type(callback)=="function","callback must be a function")
    local bucket=handle._listeners[category]
    local callbacks=bucket[key]
    if not callbacks then
        callbacks={}
        bucket[key]=callbacks
    end
    local subscription={Callback=callback,Connected=true}
    table.insert(callbacks,subscription)
    table.insert(handle._subscriptions,subscription)
    function subscription:Disconnect()
        if not self.Connected then return end
        self.Connected=false
        for i=#callbacks,1,-1 do
            if callbacks[i]==self then
                table.remove(callbacks,i)
                break
            end
        end
        if #callbacks==0 and bucket[key]==callbacks then
            bucket[key]=nil
        end
    end
    return subscription
end

function UniversalUI:CreateWindow(config)
    config=config or {}
    assert(type(config)=="table","CreateWindow expects a config table")
    assert(config.Callbacks==nil or type(config.Callbacks)=="table","Callbacks must be a table of value callbacks")
    assert(config.Actions==nil or type(config.Actions)=="table","Actions must be a table of action callbacks")
    local player=game:GetService("Players").LocalPlayer
    assert(player,"CreateWindow must be called from a client LocalScript or client loadstring")
    local playerGui=player:WaitForChild("PlayerGui")
    local old=playerGui:FindFirstChild("UniversalUI")
    if old and old:IsA("ScreenGui") then old:Destroy() end

    local screen=buildScreen(config)
    screen.Parent=playerGui
    local main=screen.Bounds.Window
    local listeners={Values={},Actions={}}
    local handle={
        Gui=screen,
        Main=main,
        Title=config.Title or "Universal",
        Theme=config.Theme or "Dark",
        _listeners=listeners,
        _subscriptions={},
        _destroyed=false,
    }

    function handle:GetValue(key)
        assert(type(key)=="string","GetValue expects an attribute name")
        return screen:GetAttribute(key)
    end
    function handle:SetValue(key,value)
        assert(type(key)=="string" and key~="","SetValue expects a non-empty attribute name")
        screen:SetAttribute(key,value)
        return self
    end
    function handle:GetControl(key)
        assert(type(key)=="string","GetControl expects a control name")
        return screen:FindFirstChild(key,true)
    end
    function handle:OnValueChanged(key,callback,fireImmediately)
        local connection=subscribe(self,"Values",key,callback)
        if fireImmediately then
            invokeCallback(callback,self:GetValue(key),key,self)
        end
        return connection
    end
    function handle:OnAction(key,callback)
        return subscribe(self,"Actions",key,callback)
    end
    function handle:SetTheme(name)
        assert(table.find(builtInThemes,name),"Unknown theme: "..tostring(name))
        self.Theme=name
        screen:SetAttribute("Theme",name)
        return self
    end
    function handle:SetTitle(title)
        self.Title=tostring(title or "Universal")
        local titleLabel=screen:FindFirstChild("Title",true)
        if titleLabel then titleLabel.Text=self.Title end
        return self
    end
    function handle:SetVisible(on)
        main.Visible=not not on
        screen.Bounds.Reopen.Visible=not on
        return self
    end
    function handle:Toggle()
        local visible=not main.Visible
        main.Visible=visible
        screen.Bounds.Reopen.Visible=not visible
        return self
    end
    function handle:IsOpen() return main.Visible end
    function handle:Focus()
        screen.Enabled=true
        main.Visible=true
        screen.Bounds.Reopen.Visible=false
        return self
    end
    function handle:SetPosition(position)
        assert(typeof(position)=="UDim2","SetPosition expects UDim2")
        main.Position=position
        return self
    end
    function handle:SetSize(size)
        assert(typeof(size)=="UDim2","SetSize expects UDim2")
        local width=if size.X.Scale~=0 then size.X.Scale*screen.Bounds.AbsoluteSize.X else size.X.Offset
        local percentage=math.clamp(width/1257*100,50,175)
        screen:SetAttribute("UISize",percentage)
        return self
    end
    function handle:Destroy()
        screen:Destroy()
        return nil
    end

    local cleaned=false
    local function cleanup()
        if cleaned then return end
        cleaned=true
        handle._destroyed=true
        for _,subscription in ipairs(table.clone(handle._subscriptions)) do
            subscription:Disconnect()
        end
        table.clear(handle._subscriptions)
        for i=#UniversalUI._windows,1,-1 do
            if UniversalUI._windows[i]==handle then
                table.remove(UniversalUI._windows,i)
                break
            end
        end
    end
    screen.Destroying:Connect(cleanup)

    table.insert(self._windows,handle)
    attach(screen,listeners,handle)
    for key,callback in pairs(config.Callbacks or {}) do
        handle:OnValueChanged(key,callback,true)
    end
    for key,callback in pairs(config.Actions or {}) do
        handle:OnAction(key,callback)
    end
    return handle
end
return UniversalUI
