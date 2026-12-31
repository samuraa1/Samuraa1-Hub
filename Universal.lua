local function fetch(url)
    local ok, result = pcall(function()
        local chunk = assert(loadstring(game:HttpGet(url)))
        return chunk
    end)
    if not ok then
        warn("Samuraa1 Hub | Module failed to load")
    else
        return result
    end
end

local Players = game:GetService("Players")
local Run = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Http = game:GetService("HttpService")
local Teleport = game:GetService("TeleportService")
local me = Players.LocalPlayer
local gui = me and me:WaitForChild("PlayerGui", 10)
if not gui then return warn("Samuraa1 Hub | PlayerGui unavailable") end

local env = (type(getgenv) == "function" and getgenv()) or _G
local launch = {}
env.Samuraa1UniversalLaunch = launch
local localFactory,themeFactory = ...
local factory = type(localFactory) == "function" and localFactory
    or fetch("https://raw.githubusercontent.com/samuraa1/MentalityUI/main/test.lua")
if not factory or env.Samuraa1UniversalLaunch ~= launch then return end
local previous = env.Samuraa1Universal
if previous then previous:Unload() end
local loaded, lib = pcall(factory)
if not loaded or type(lib) ~= "table" or type(lib.OnUnload) ~= "function" then
    return warn("Samuraa1 Hub | MentalityUI failed to initialize")
end
if env.Samuraa1UniversalLaunch ~= launch then
    lib:Unload()
    return
end
env.Samuraa1Universal = lib
local active = true
local changes, connections = {}, {}
local overlay = Instance.new("ScreenGui")
overlay.Name = "Samuraa1UniversalHUD"
overlay.ResetOnSpawn = false
overlay.IgnoreGuiInset = true
overlay.DisplayOrder = 5
overlay.Parent = gui

local function connect(signal, callback)
    table.insert(connections, signal:Connect(callback))
end

local function set(obj, prop, value)
    if not obj then return end
    local props = changes[obj]
    local saved = props and props[prop]
    if value == nil then
        if saved then
            if obj[prop] == saved.last then obj[prop] = saved.original end
            props[prop] = nil
            if not next(props) then changes[obj] = nil end
        end
        return
    end
    props = props or {}
    changes[obj] = props
    if not saved or obj[prop] ~= saved.last then
        saved = {original = obj[prop]}
        props[prop] = saved
    end
    if obj[prop] ~= value then obj[prop] = value end
    saved.last = obj[prop]
end

local function restore(obj)
    for prop in pairs(changes[obj] or {}) do
        pcall(set, obj, prop, nil)
    end
    changes[obj] = nil
end

lib:OnUnload(function()
    active = false
    for _, c in ipairs(connections) do c:Disconnect() end
    for obj in pairs(changes) do restore(obj) end
    overlay:Destroy()
    if env.Samuraa1Universal == lib then env.Samuraa1Universal = nil end
end)

local titles = {
    ["Custom WalkSpeed"]="Override walk speed", WalkSpeed="Walk speed",
    ["Custom jump"]="Override jump", Power="Jump power", Height="Jump height",
    ["Custom Hip height"]="Override hip height",
    ["Anti stuck"]="Recover when stuck", ["Return after respawn"]="Return to last position",
    ["Refresh at current position"]="Respawn in place",
    ["Custom Max zoom"]="Set maximum zoom", ["Custom Min zoom"]="Set minimum zoom",
    ["Max zoom"]="Maximum zoom", ["Min zoom"]="Minimum zoom",
    ["Custom FOV"]="Override field of view", FOV="Field of view",
    Horizontal="Horizontal offset", Vertical="Vertical offset",
    ["CFrame speed"]="Movement boost", ["Extra studs per second"]="Boost speed",
    ["Dash on X"]="Press X to dash", ["Custom Time"]="Override time of day",
    Time="Time of day", ["Custom Brightness"]="Override brightness",
    ["Custom Gravity"]="Override gravity", ["Local render distance"]="Limit render distance",
    ["Disable Textures"]="Disable textures", ["Disable Decals"]="Disable decals",
    ["Disable Beams"]="Disable beams", ["Disable Trails"]="Disable trails",
    ["Disable Particles"]="Disable Particles", ["Geometry limit"]="Player Draw Limit",
    ["Player labels"]="Player Names", ["Display names"]="Use Display Names",
    ["Health text"]="Health Points", ["Distance text"]="Player Distance",
    ["Team name"]="Team Name", ["Equipped tool"]="Equipped Item",
    ["Label outline"]="Text Outline", ["Health bar"]="Health Bar",
    ["Friends color"]="Highlight Friends", ["Team colors"]="Use Team Colors",
    ["Character outline"]="Character Outline", Chams="Character Fill",
    ["Fill transparency"]="Fill Transparency", ["Label range"]="Draw Distance",
    ["Label size"]="Nameplate Size", Thickness="Stroke Width",
    ["Enable compact ESP"]="Apply Signature Style", ["Hide player ESP"]="Clear Player Visuals",
    ["Player radar"]="Mini Radar", ["Offscreen arrows"]="Offscreen Indicators",
    Tracers="Player Tracers", Skeleton="Skeleton Overlay",
    ["NPC ESP"]="NPC Markers", ["Item ESP"]="Item Markers", ["Tool ESP"]="Tool Markers",
    ["Waypoint ESP"]="Saved Waypoints", ["Active features"]="Active Feature List",
    Watermark="Hub Branding", FPS="Frame Rate", Ping="Network Ping", Clock="Local Time",
    Coordinates="Position (XYZ)", Speed="Movement Speed", ["Session time"]="Session Timer",
    ["Drag HUD elements"]="Edit Layout", ["Reset HUD positions"]="Reset Layout",
    ["Hide HUD"]="Hide All Widgets", ["Panel opacity"]="Background Opacity",
    ["Show marker distance"]="Waypoint distance",
    ["Mobile size"]="Button scale",
    ["Target distance"]="Max Target Distance", Radius="FOV Radius", ["Aim response"]="Tracking Speed",
    ["FOV circle"]="Show FOV Circle", ["Target indicator"]="Show Target Marker",
    Aimbot="Aimbot", ["Aim assist"]="Aim Assist", Triggerbot="Triggerbot",
    ["Team check"]="Ignore Teammates", ["Visibility check"]="Line of Sight Check",
    ["Silent aim"]="Silent Aim", ["Silent hit chance"]="Silent Aim Hit Chance",
    ["Silent aim at nearest"]="Prioritize Nearest Player", Prediction="Movement Prediction",
    ["Aim FOV"]="Aim Angle", Smoothness="Aim Smoothing",
    ["Aim hold"]="Hold to Aim", ["Aim follow"]="Target Lock", ["Aim visibility"]="Visible Targets Only",
    ["Aim stickiness"]="Lock Tolerance", ["Aim hit chance"]="Aim Hit Chance",
    ["Hitbox expander"]="Hitbox Expander",
    ["Expand size"]="Hitbox Expansion", ["Ignore expanding teammates"]="Skip Team Hitboxes",
    ["Auto key"]="Repeat key or action", ["Instant Prompts"]="Instant prompts",
    ["Interval (tenths)"]="Repeat interval (0.1 s)",
    ["Capture seconds"]="Hide duration",
    ["Retry failed Rejoin"]="Retry failed rejoin", ["Notification seconds"]="Display duration",
    ["Hop to random loaded server"]="Join random server on page",
    ["Autoload current setup here"]="Autoload for this game", ["Clear place autoload"]="Disable autoload for this game",
}
local units = {
    ["Label range"]=" studs", ["Visible distance"]=" studs", ["Target distance"]=" studs",
    ["Prompt range"]=" studs", ["Follow distance"]=" studs", ["Effect radius"]=" studs",
    ["X-Ray radius"]=" studs", ["Label size"]=" px", ["Text size"]=" px", Radius=" px",
    Thickness=" px", ["Crosshair size"]=" px", ["Crosshair opacity"]="%",
    ["Radar range"]=" studs", ["Radar size"]=" px", ["Marker size"]=" px",
    ["Crosshair gap"]=" px", ["Crosshair width"]=" px", ["Nameplate opacity"]="%",
    ["Line transparency"]="%", ["Fill transparency"]="%", ["Wall transparency"]="%",
    ["Panel opacity"]="%", ["Mobile size"]="%", Sensitivity="%",
    ["Notification seconds"]=" s", ["Capture seconds"]=" s",
    FOV="°", ["Degrees per second"]="°/s",
    ["Silent hit chance"]="%", ["Aim hit chance"]="%", ["Smoothness"]="%",
    ["Expand size"]=" studs", ["Aim stickiness"]="°", ["Aim FOV"]="°",
}
local function titleCase(text)
    return (text:gsub("%f[%a]%l",string.upper))
end

local function titleFor(key)
    return titleCase(titles[key] or key)
end

local tips={
    ["Ghost Trails"]="Fading silhouettes for up to six nearby moving players.",
    ["Sound ESP"]="Shows a pulse for non-looping sounds played by nearby characters.",
    ["Visibility Colors"]="Tint clear targets mint and obstructed targets coral. Overrides team and friend colors.",
    ["Damage Ghost Bar"]="Holds the previous health level briefly after taking damage.",
    ["Gradient Box Fill"]="Adds a soft vertical tint behind the character.",
    ["Headshot Nameplates"]="Shows an avatar portrait beside player names.",
    ["Radar Avatars"]="Replaces radar dots with small profile portraits.",
    ["Custom jump"]="Roblox uses either Jump Power or Jump Height. Only the active setting affects this character.",
    ["Return after respawn"]="Returns to your saved position after respawning.",
    ["Air walk"]="Keeps your current height while walking. Turn off Fly to use it.",
    Fly="Move with WASD. Space rises and Left Ctrl descends.",
    ["Vehicle fly"]="Sit in the driver seat. Use WASD, Space and Left Ctrl.",
    Spinbot="Rotates the character in place. Shift Lock pauses while spinning.",
    ["Start freecam"]="WASD moves the camera, Q and E change height, arrow keys rotate it.",
    ["Stop automation (F8)"]="Stops automatic actions. F8 also turns off camera aiming.",
    ["Apply skybox"]="Enter a texture ID for each of the six faces before applying.",
    ["Flat water"]="Stops terrain waves without changing reflections.",
    ["Parts per frame"]="Lower values spread rendering updates over more frames.",
    ["Geometry limit"]="Draws the closest players first. Lower this on busy servers.",
    ["Label range"]="Maximum distance from your character for player and world labels.",
    ["Radar range"]="Sets the radar scale in studs. Players outside this radius stay on the rim.",
    ["Player labels"]="Show usernames. Turn on Use Display Names to show display names instead.",
    ["Crosshair gap"]="Distance from the center to each arm of the crosshair, in pixels.",
    ["World label limit"]="Caps the number of visible map markers. Saved waypoints have priority.",
    ["World scan limit"]="Limits nearby parts checked per scan. Higher limits cost more time.",
    ["Enable compact ESP"]="Shows names, distance, health bars, outlines and corner boxes.",
    ["Auto interact"]="Set an action or object filter. Each visible prompt runs once.",
    ["Auto key"]="Space jumps, X dashes and E equips. Key entries use virtual input.",
    ["Auto clicker"]="Clicks at the cursor while the menu is closed. Press F8 to stop.",
    ["Silent aim"]="Redirects the equipped tool's hitscan to the target. The camera stays still.",
    ["Silent hit chance"]="Percentage of shots redirected to the target. 100 sends every shot.",
    ["Silent aim at nearest"]="Picks the closest valid target instead of the one nearest the cursor.",
    ["Prediction"]="Leads moving targets using their root velocity and ping.",
    ["Aim priority"]="Nearest picks the closest player, Center picks the one closest to the cursor, Lowest HP picks the weakest.",
    ["Aim FOV"]="Aim cone radius in degrees around the screen center.",
    ["Smoothness"]="Lower values snap faster. 100 keeps the aim slow and natural.",
    ["Aim hold"]="Only aim while the selected mouse button is held.",
    ["Aim follow"]="Re-acquire the same target each frame instead of re-picking.",
    ["Aim visibility"]="Requires an unobstructed line of sight to the target part.",
    ["Aim stickiness"]="Angle tolerance that keeps the current target locked.",
    ["Aim hit chance"]="Percentage of frames the aim actually snaps to the target.",
    ["Hitbox expander"]="Locally resizes the body part selected in Aim At. Server hit detection may differ.",
    ["Expand size"]="Adds the same number of studs to the selected part and the blue preview cube.",
    ["Ignore expanding teammates"]="Skips teammates when expanding hitboxes.",
    ["Quick wheel"]="Press V or tap Quick. Switch pages in the center to reach all 12 slots.",
    ["Drag HUD elements"]="Drag the handles, then choose Done to save their positions.",
    ["Hide game UI"]="Temporarily hides game screens during capture. Press F8 to restore them.",
    ["Remember visits"]="Keeps recent server IDs on this device when file storage is available.",
    ["Autoload current setup here"]="Loads this setup on future launches in the current game.",
    ["Disable all"]="Stops automation and turns off all active switches. Saved files are kept.",
}
local function divider(group,title)
    local label=titleCase(title)
    if group.Divider then group:Divider(label) else group:Label(label) end
end

local icons={
    Character="user", Movement="wind", Avatar="shirt", Animations="play", Session="heart-pulse",
    Aim="crosshair", Targeting="scan", Studio="box", Players="users", Drawing="pencil", World="globe",
    Widgets="monitor", Layout="move", Lighting="sun", Sky="cloud", Effects="sparkles", Rendering="layers",
    Servers="server", Waypoints="map-pin", Destinations="navigation",
    Shortcuts="bookmark", Preferences="sliders-horizontal", Configuration="settings",
}
local function sub(page,name)
    if not page.SubTab then return page end
    page.groups=page.groups or {}
    if not page.groups[name] then
        page.groups[name]=page:SubTab({Name=titleCase(name),Icon=icons[name]})
    end
    return page.groups[name]
end

local function skin(frame,radius)
    frame.BackgroundColor3=Color3.fromRGB(17,19,27)
    frame.BackgroundTransparency=0.1
    frame.BorderSizePixel=0
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(0,radius or 10)
    corner.Parent=frame
    local stroke=Instance.new("UIStroke")
    stroke.Color=Color3.fromRGB(169,182,213)
    stroke.Transparency=0.78
    stroke.Parent=frame
end

local function chip(parent,w,h,color,radius)
    local f=Instance.new("Frame")
    f.AnchorPoint=Vector2.new(0.5,0.5)
    f.BorderSizePixel=0
    f.Size=UDim2.fromOffset(w,h)
    f.BackgroundColor3=color
    if radius then
        local c=Instance.new("UICorner")
        c.CornerRadius=UDim.new(0,radius)
        c.Parent=f
    end
    f.Parent=parent
    return f
end

local function shade(frame)
    local gradient=Instance.new("UIGradient")
    gradient.Color=ColorSequence.new(Color3.fromRGB(255,255,255),Color3.fromRGB(141,150,176))
    gradient.Rotation=65
    gradient.Parent=frame
end

local sectionIcons={
    ["Walking and sprinting"]="gauge",["Jump settings"]="arrow-up",["Air movement"]="wind",
    ["Ground movement"]="footprints",["Dash and jumps"]="zap",Recovery="shield",["Respawn and idle"]="refresh-cw",
    ["Session stats"]="activity",["Local character"]="user",Effects="sparkles",Emotes="play",
    ["Movement animations"]="footprints",["Lens and zoom"]="zoom-in",["Camera controls"]="camera",
    ["Free Camera"]="video",Screenshots="image",["Lighting and physics"]="sun",["Lighting presets"]="palette",
    ["Skybox and atmosphere"]="cloud",["X-Ray"]="scan",["Post effects"]="sparkles",Graphics="monitor",
    ["Nearby graphics"]="layers",["Memory and frame rate"]="activity",["Player actions"]="users",
    ["Player details"]="contact",["Player activity"]="history",["Public servers"]="globe",["Current server"]="server",
    ["Recent servers"]="history",["Supported games"]="gamepad-2",["Quick wheel"]="circle-dot",
    ["Pinned features"]="bookmark",["Mobile controls"]="smartphone",Notifications="bell",["Hub controls"]="power",
    ["Saved settings"]="save",Markers="map-pin",Navigation="navigation",["Share markers"]="share-2",
    ["Saved locations"]="map-pin",Coordinates="crosshair",["Position history"]="history",
    ["Aim controls"]="crosshair",["Target filters"]="filter",Reticle="scan",Tracking="focus",
    Hitboxes="box",["Shot settings"]="mouse-pointer",["Auto clicker"]="mouse",Equipment="backpack",
    ["Key repeater"]="keyboard",["Proximity prompts"]="hand",
    Nameplates="contact", Visibility="eye", ["Boxes and skeletons"]="scan",
    ["Radar and indicators"]="radar", ["Map markers"]="map-pin", ["Names and tags"]="tags",
    ["Live preview"]="box",["ESP themes"]="palette",["Preview layout"]="move",
    ["Status widgets"]="activity", Crosshair="crosshair", ["Panel style"]="palette",
    ["Widget positions"]="move", ["Layout editor"]="layout-dashboard", ["Widget presets"]="layers",
}

local function dashboard(name)
    local frame=Instance.new("Frame")
    frame.Name=name
    frame.Visible=false
    frame.Parent=overlay
    skin(frame)
    frame.BackgroundColor3=Color3.fromRGB(25,29,43)
    shade(frame)
    local scale=Instance.new("UIScale")
    scale.Parent=frame
    local function fit()
        local viewport=overlay.AbsoluteSize
        local size=frame.Size
        scale.Scale=math.clamp(math.min((viewport.X-20)/math.max(1,size.X.Offset),
            (viewport.Y-20)/math.max(1,size.Y.Offset)),0.3,1)
    end
    connect(overlay:GetPropertyChangedSignal("AbsoluteSize"),fit)
    local rows={}
    local previous={}
    local lastSize,lastAccent,lastCount
    local function label(parent,align,font)
        local text=Instance.new("TextLabel")
        text.BackgroundTransparency=1
        text.TextXAlignment=align
        text.TextTruncate=Enum.TextTruncate.AtEnd
        text.Font=font
        text.Text=""
        text.Parent=parent
        return text
    end
    local rule=chip(frame,1,1,Color3.fromRGB(100,115,142))
    rule.BackgroundTransparency=0.65
    local monogram={}
    for i=1,3 do
        local bar=chip(frame,4,14,Color3.new(1,1,1),2)
        bar.Rotation=22
        bar.BackgroundTransparency=(i-1)*0.22
        monogram[i]=bar
    end
    local heading=label(frame,Enum.TextXAlignment.Left,Enum.Font.GothamBold)
    local total=label(frame,Enum.TextXAlignment.Right,Enum.Font.GothamBold)
    local lastHeader
    local function render(keys,content,size,accent,opacity,featureCount)
        local count=#keys
        frame.Visible=count>0
        if count==0 then return end
        local brand=keys[1]=="Watermark"
        local header=brand or not content
        local width=math.max(brand and 212 or 202,size*(content and 17 or 16))
        local height=size+10
        local offset=header and height+11 or 0
        local layoutChanged=lastSize~=size or lastCount~=count or lastAccent~=accent or lastHeader~=header
        if layoutChanged then
            lastSize,lastAccent,lastCount,lastHeader=size,accent,count,header
            local rowCount=count-(brand and 1 or 0)
            frame.Size=UDim2.fromOffset(width,rowCount*height+offset+(rowCount>0 and 16 or 7))
            fit()
            rule.Visible=header and rowCount>0
            rule.Position=UDim2.fromOffset(width/2,offset+2)
            rule.Size=UDim2.fromOffset(width-26,1)
            for i,bar in ipairs(monogram) do
                bar.Visible=brand
                bar.Position=UDim2.fromOffset(11+6*i,offset/2+2)
                bar.BackgroundColor3=accent
            end
            heading.Visible,total.Visible=header,header
            local leftEdge=brand and 40 or 14
            local split=math.floor(width*0.65)
            heading.Position=UDim2.fromOffset(leftEdge,2)
            heading.Size=UDim2.fromOffset(split-leftEdge-6,offset)
            heading.TextSize=brand and size+1 or size
            heading.TextColor3=Color3.fromRGB(243,246,255)
            heading.Text=brand and "Samuraa1 Hub" or "Active Features"
            total.Position=UDim2.fromOffset(split,2)
            total.Size=UDim2.fromOffset(width-split-14,offset)
            total.TextSize=math.max(10,size-3)
            total.TextColor3=accent
        end
        if header then total.Text=brand and "UNIVERSAL" or tostring(featureCount or count) end
        frame.BackgroundTransparency=1-opacity/100
        local first=brand and 2 or 1
        local used=count-first+1
        for index=1,used do
            local key=keys[first+index-1]
            local row=rows[index]
            if not layoutChanged and previous[index]==key then
                if content and row.right.Text~=content[key] then row.right.Text=content[key] end
                continue
            end
            previous[index]=key
            if not row then
                row={left=label(frame,Enum.TextXAlignment.Left,Enum.Font.GothamMedium),
                    right=label(frame,Enum.TextXAlignment.Right,Enum.Font.GothamMedium),
                    dot=chip(frame,5,5,accent,3)}
                rows[index]=row
            end
            local left,right,dot=row.left,row.right,row.dot
            local y=8+offset+(index-1)*height
            local x=content and 14 or 26
            dot.Visible=not content
            dot.Position=UDim2.fromOffset(15,y+height/2)
            dot.BackgroundColor3=accent
            left.Visible=true
            left.Position=UDim2.fromOffset(x,y)
            left.Size=UDim2.fromOffset(content and math.floor(width*0.42) or width-x-10,height)
            left.TextSize=size-1
            left.TextColor3=content and Color3.fromRGB(170,183,206) or Color3.fromRGB(233,237,251)
            left.Text=key
            right.Visible=content~=nil
            if content then
                right.Position=UDim2.fromOffset(math.floor(width*0.46),y)
                right.Size=UDim2.fromOffset(math.floor(width*0.54)-14,height)
                right.TextColor3=(key=="FPS" or key=="Ping") and accent or Color3.fromRGB(245,247,255)
                right.TextSize=size
                right.Text=content[key]
            end
        end
        for i=used+1,#rows do
            local row=rows[i]
            row.left.Visible,row.right.Visible,row.dot.Visible=false,false,false
        end
    end
    return {frame=frame,render=render}
end

local function portrait(parent,id,size)
    local face=Instance.new("ImageLabel")
    face.Name="Portrait"
    face.BackgroundColor3=Color3.fromRGB(46,56,76)
    face.AnchorPoint=Vector2.new(0.5,0.5)
    face.Size=UDim2.fromOffset(size,size)
    face.BorderSizePixel=0
    face.Image="rbxthumb://type=AvatarHeadShot&id="..id.."&w=150&h=150"
    local corner=Instance.new("UICorner")
    corner.CornerRadius=UDim.new(1,0)
    corner.Parent=face
    local edge=Instance.new("UIStroke")
    edge.Thickness=1.5
    edge.Parent=face
    face.Parent=parent
    return face
end

local function healthFill(item,ratio,smooth,delayed)
    if item.ratio==ratio and item.smooth==smooth and item.delayed==delayed then return end
    local old=item.ratio
    item.ratio,item.smooth,item.delayed=ratio,smooth,delayed
    local target=UDim2.fromScale(ratio,1)
    local color=Color3.fromHSV(ratio*0.43,0.65,1)
    if item.change then item.change:Cancel() item.change=nil end
    if item.loss then item.loss:Cancel() item.loss=nil end
    if smooth and old and ratio~=old then
        item.change=game:GetService("TweenService"):Create(item.fill,TweenInfo.new(0.19,Enum.EasingStyle.Quad),
            {Size=target,BackgroundColor3=color})
        item.change:Play()
    else
        item.fill.Size=target
        item.fill.BackgroundColor3=color
    end
    item.damage.Visible=delayed
    if delayed and old and ratio<old then
        item.damage.Size=UDim2.fromScale(math.max(old,item.damage.Size.X.Scale),1)
        item.loss=game:GetService("TweenService"):Create(item.damage,TweenInfo.new(0.45,Enum.EasingStyle.Quad,
            Enum.EasingDirection.Out,0,false,0.25),{Size=target})
        item.loss:Play()
    else
        item.damage.Size=target
    end
end

local function gradientBox(item,parent,pos,w,h,opacity)
    if not item.box then
        local box=chip(parent,1,1,item.color,2)
        box.ZIndex=1
        local gradient=Instance.new("UIGradient")
        gradient.Rotation=90
        gradient.Transparency=NumberSequence.new({
            NumberSequenceKeypoint.new(0,0.88),NumberSequenceKeypoint.new(0.6,0.55),NumberSequenceKeypoint.new(1,0)})
        gradient.Parent=box
        item.box=box
    end
    local box=item.box
    box.Visible=true
    box.Position=UDim2.fromOffset(pos.X,pos.Y)
    box.Size=UDim2.fromOffset(w*2,h*2)
    box.BackgroundColor3=item.color
    box.BackgroundTransparency=1-opacity/100
end

local function applyOffsets(item,layout)
    local offset=layout.Plate
    item.plate.Position=UDim2.new(0.5,offset.X,0.5,offset.Y-13)
    local bar=layout.Bar
    item.bar.Position=UDim2.new(0.5,bar.X,0.5,bar.Y-10)
    local dist=layout.Distance
    item.distance.Position=UDim2.new(1,dist.X-10-item.reserve,0,dist.Y+4)
    local info=layout.Details
    item.detail.Position=UDim2.fromOffset(item.inset+info.X,item.size+7+info.Y)
end

local function layoutSettings()
    local layout={}
    for _,key in ipairs({"Plate","Bar","Distance","Details"}) do
        local flag="U_VisualOffset"..key
        local function setOffset(x,y)
            if type(x)~="number" or type(y)~="number" or x~=x or y~=y then return end
            local limit=key=="Plate" or key=="Bar"
            x=math.round(math.clamp(x,limit and -96 or -58,limit and 96 or 58))
            y=math.round(math.clamp(y,limit and -60 or -28,limit and 160 or 28))
            layout[key]=Vector2.new(x,y)
            lib.Flags[flag]={x,y}
        end
        setOffset(0,0)
        lib.SetFlags[flag]=function(v)
            if type(v)=="table" then setOffset(v[1],v[2]) end
        end
    end
    return layout
end

local function clearEffects(item)
    if item.audios then
        for _,connection in pairs(item.audios) do connection:Disconnect() end
        item.audios=nil
    end
    if item.pulse then item.pulse:Destroy() item.pulse=nil end
    if item.ghosts then
        for _,ghost in ipairs(item.ghosts) do
            for _,line in ipairs(ghost.lines) do line:Destroy() end
        end
        item.ghosts=nil
    end
    item.audioChar,item.lastSound,item.sampleTime,item.lastPosition=nil,nil,nil,nil
end

local function listen(item,char)
    if item.audioChar==char then return end
    if item.audioChar then clearEffects(item) end
    item.audioChar=char
    local audios={}
    item.audios=audios
    local count=0
    local function add(obj)
        if count>=24 or not obj:IsA("Sound") or audios[obj] then return end
        count+=1
        audios[obj]=obj.Played:Connect(function()
            if obj.Volume>0 and not obj.Looped and obj:IsDescendantOf(char) then
                item.lastSound=os.clock()
            end
        end)
    end
    audios.added=char.DescendantAdded:Connect(add)
    audios.removed=char.DescendantRemoving:Connect(function(obj)
        if audios[obj] then audios[obj]:Disconnect() audios[obj]=nil count-=1 end
    end)
    for _,obj in ipairs(char:GetDescendants()) do add(obj) end
end

local function pulseSound(item,pos,now)
    local age=now-(item.lastSound or -1)
    if not item.lastSound or age>=0.76 or not pos then
        if item.pulse then item.pulse.Visible=false end
        return
    end
    if not item.pulse then
        local ring=chip(overlay,1,1,item.color,100)
        ring.BackgroundTransparency=1
        local edge=Instance.new("UIStroke")
        edge.Thickness=2
        edge.Parent=ring
        item.pulse=ring
    end
    local ring=item.pulse
    local t=age/0.76
    local d=16+66*(1-(1-t)^2)
    ring.Visible=true
    ring.Size=UDim2.fromOffset(d,d)
    ring.Position=UDim2.fromOffset(pos.X,pos.Y)
    ring.UIStroke.Color=item.color
    ring.UIStroke.Transparency=0.1+0.9*t
end

local ghostParts={"Head","UpperTorso","LowerTorso","LeftUpperArm","RightUpperArm","LeftUpperLeg","RightUpperLeg",
    "Torso","Left Arm","Right Arm","Left Leg","Right Leg"}
local function ghosts(item,char,rootPos,cam,now,life)
    local pool=item.ghosts or {}
    item.ghosts=pool
    if now>=(item.sampleTime or 0) then
        item.sampleTime=now+life/4
        local distance=item.lastPosition and (rootPos-item.lastPosition).Magnitude or 0
        if distance>48 then
            for _,ghost in ipairs(pool) do ghost.at=-10 end
        elseif distance>0.22 then
            local ghost=#pool==4 and table.remove(pool,1) or {lines={},parts={}}
            ghost.at=now
            table.clear(ghost.parts)
            for _,name in ipairs(ghostParts) do
                local part=char:FindFirstChild(name)
                if part and part:IsA("BasePart") then
                    local up=part.CFrame.UpVector*part.Size.Y*0.36
                    table.insert(ghost.parts,{part.Position-up,part.Position+up,part.Size.X})
                end
            end
            table.insert(pool,ghost)
        end
        item.lastPosition=rootPos
    end
    local zoom=cam.ViewportSize.Y/(2*math.tan(math.rad(cam.FieldOfView)/2))
    for _,ghost in ipairs(pool) do
        local t=math.clamp((now-ghost.at)/life,0,1)
        if t>=1 then
            if not ghost.hidden then
                for _,line in ipairs(ghost.lines) do line.Visible=false end
                ghost.hidden=true
            end
            continue
        end
        ghost.hidden=false
        for i,part in ipairs(ghost.parts) do
            local a,visible=cam:WorldToViewportPoint(part[1])
            local b=cam:WorldToViewportPoint(part[2])
            local line=ghost.lines[i]
            if not line then
                line=chip(overlay,1,1,item.color,20)
                ghost.lines[i]=line
            end
            line.Visible=visible and b.Z>1 and a.Z>1
            if line.Visible then
                local delta=Vector2.new(b.X-a.X,b.Y-a.Y)
                local width=math.clamp(zoom*part[3]*0.75/a.Z,1,60)
                line.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
                line.Size=UDim2.fromOffset(delta.Magnitude+width*0.6,width)
                line.Rotation=math.deg(math.atan2(delta.Y,delta.X))
                line.BackgroundColor3=item.color
                line.BackgroundTransparency=0.67+0.33*t
            end
        end
        for i=#ghost.parts+1,#ghost.lines do ghost.lines[i].Visible=false end
    end
end

local function buildStudio(group,layout,refresh,visible)
    local host=group.Items and group.Items.Content
    if not host then return end
    local panel=Instance.new("Frame")
    panel.Name="VisualStudio"
    panel.ZIndex=2
    connect(panel.DescendantAdded,function(child)
        if child:IsA("GuiObject") then child.ZIndex=panel.ZIndex end
    end)
    panel.Size=UDim2.new(1,0,0,392)
    panel.BackgroundColor3=Color3.fromRGB(15,21,34)
    panel.ClipsDescendants=true
    panel.Active=true
    panel.Parent=host.Instance
    skin(panel,10)
    shade(panel)
    local function caption(text,x,y,w)
        local label=Instance.new("TextLabel")
        label.Text=text
        label.Size=UDim2.fromOffset(w,20)
        label.Position=UDim2.new(x,0,0,y)
        label.AnchorPoint=Vector2.new(0.5,0)
        label.BackgroundTransparency=1
        label.TextColor3=Color3.fromRGB(163,187,217)
        label.Font=Enum.Font.GothamMedium
        label.TextSize=11
        label.Parent=panel
        return label
    end
    local header=caption("SAMURAA1 HUB    /    STUDIO",0.5,7,200)
    caption("Drag to rotate  ·  Drag labels to move",0.5,365,252)
    for i=1,3 do
        local ring=chip(panel,85*i,85*i,Color3.new(1,1,1),150)
        ring.Position=UDim2.new(0.5,0,0,214)
        ring.BackgroundTransparency=1
        local stroke=Instance.new("UIStroke")
        stroke.Color=Color3.fromRGB(95,144,191)
        stroke.Transparency=0.82+i*0.04
        stroke.Parent=ring
    end
    local view=Instance.new("ViewportFrame")
    view.Size=UDim2.fromScale(1,1)
    view.BackgroundTransparency=1
    view.Ambient=Color3.fromRGB(164,177,201)
    view.LightColor=Color3.fromRGB(240,248,255)
    view.LightDirection=Vector3.new(-0.4,-1,-0.6)
    view.Parent=panel
    local cam=Instance.new("Camera")
    cam.FieldOfView=31
    cam.CFrame=CFrame.new(0,0.51,16.9)
    cam.Parent=view
    view.CurrentCamera=cam
    local rig=Instance.new("Model")
    rig.Parent=view
    local trim={}
    local dark=Color3.fromRGB(42,55,78)
    local ceramic=Color3.fromRGB(185,205,227)
    local function part(name,size,x,y,z,color,angle)
        local block=Instance.new("Part")
        block.Name=name
        block.Anchored=true
        block.CanCollide=false
        block.Size=size
        block.CFrame=CFrame.new(x,y,z)*CFrame.Angles(0,0,math.rad(angle or 0))
        block.Material=color and Enum.Material.SmoothPlastic or Enum.Material.Neon
        block.Color=color or Color3.fromRGB(117,216,255)
        block.Parent=rig
        if not color then table.insert(trim,block) end
        return block
    end
    local vec=Vector3.new
    local rootPart=part("HumanoidRootPart",vec(1,1,1),0,0,0,dark)
    rootPart.Transparency=1
    rig.PrimaryPart=rootPart
    part("Torso",vec(1.86,1.9,0.95),0,0,0,dark)
    part("Vest",vec(1.8,1.08,1.04),0,0.34,0,ceramic)
    part("Belt",vec(1.94,0.28,1.02),0,-0.78,0,dark)
    part("Head",vec(1.17,1.06,1.12),0,1.55,0,ceramic)
    part("Mask",vec(1.21,0.46,1.16),0,1.55,0,dark)
    part("Visor",vec(0.98,0.105,0.05),0,1.57,0.59)
    for i=-1,1 do part("Stripe",vec(0.09,0.43,0.06),i*0.18,0.38,0.55,nil,-20) end
    for _,sign in ipairs({-1,1}) do
        local side=sign<0 and "Right" or "Left"
        part(side.." Arm",vec(0.78,1.86,0.85),sign*1.41,0,0,dark,sign*5)
        part("Shoulder",vec(0.9,0.7,0.97),sign*1.36,0.64,0,ceramic,sign*5)
        part("Cuff",vec(0.81,0.12,0.89),sign*1.46,-0.54,0,nil,sign*5)
        part(side.." Leg",vec(0.87,1.92,0.86),sign*0.51,-1.96,0,dark,sign*3)
        part("Knee",vec(0.81,0.62,0.16),sign*0.51,-1.93,0.43,ceramic,sign*3)
        part("Boot",vec(0.95,0.45,1.08),sign*0.55,-2.77,0.09,dark)
    end
    local sample={canvas=panel,root=rootPart,player={Character=rig,Name="Samuraa1 Hub",DisplayName="Samuraa1 Hub",
        UserId=me.UserId,Team={Name="Azure"},TeamColor={Color=Color3.fromRGB(127,196,255)}},
        health={Health=100,MaxHealth=100},cam={FieldOfView=31,CFrame=cam.CFrame}}
    function sample.cam:WorldToViewportPoint(position)
        local point=self.CFrame:PointToObjectSpace(position)
        local scale=self.ViewportSize.Y/(-2*point.Z*math.tan(math.rad(self.FieldOfView)/2))
        return Vector3.new(self.ViewportSize.X/2+point.X*scale,self.ViewportSize.Y/2-point.Y*scale,-point.Z),true
    end
    local yaw,target=-0.38,-0.38
    local drag,elapsed,damageAt=nil,0,nil
    local function hit(obj,pos)
        local d=pos-obj.AbsolutePosition
        return obj.Visible and d.X>=-3 and d.Y>=-4 and d.X<=obj.AbsoluteSize.X+3 and d.Y<=obj.AbsoluteSize.Y+4
    end
    local function pointer(input) return Vector2.new(input.Position.X,input.Position.Y) end
    connect(panel.InputBegan,function(input)
        local touch=input.UserInputType==Enum.UserInputType.Touch
        if drag or not (touch or input.UserInputType==Enum.UserInputType.MouseButton1) then return end
        local pos=pointer(input)
        local item=sample.item
        local key
        if item then
            if hit(item.bar,pos) then key="Bar"
            elseif item.plate.Visible then
                if item.distance.Text~="" and hit(item.distance,pos) then key="Distance"
                elseif hit(item.detail,pos) then key="Details"
                elseif hit(item.plate,pos) then key="Plate" end
            end
        end
        drag={input=input,touch=touch,pos=pos,key=key,from=key and layout[key] or target}
    end)
    connect(Input.InputChanged,function(input)
        if not drag or (drag.touch and input~=drag.input) or (not drag.touch and input.UserInputType~=Enum.UserInputType.MouseMovement) then return end
        local delta=pointer(input)-drag.pos
        if drag.key then
            local offset=drag.from+delta*(392/math.max(1,panel.AbsoluteSize.Y))
            lib.SetFlags["U_VisualOffset"..drag.key]({offset.X,offset.Y})
        else target=drag.from+delta.X*0.018 end
    end)
    connect(Input.InputEnded,function(input) if drag and drag.input==input then drag=nil end end)
    connect(Input.WindowFocusReleased,function() drag=nil end)
    connect(Run.RenderStepped,function(dt)
        if not visible() or not panel.Parent or panel.AbsoluteSize.X<1 then drag=nil return end
        elapsed+=dt
        local turning=math.abs(yaw-target)>0.001
        if not turning and not drag and elapsed<0.08 then return end
        yaw+=(target-yaw)*(1-math.exp(-elapsed*18))
        elapsed=0
        local now=os.clock()
        if not damageAt then
            damageAt=now+2.6
        elseif now>=damageAt then
            sample.health.Health=sample.health.Health<=38 and 100 or sample.health.Health-31
            damageAt=now+2.6
        end
        local scale=392/panel.AbsoluteSize.Y
        sample.cam.ViewportSize=panel.AbsoluteSize*scale
        if sample.yaw~=yaw then
            rig:PivotTo(CFrame.Angles(0,yaw,0))
            sample.yaw=yaw
        end
        local color=refresh(sample)
        if header.TextColor3~=color then
            header.TextColor3=color
            for _,piece in ipairs(trim) do piece.Color=color end
        end
    end)
    lib:OnUnload(function() panel:Destroy() end)
end

local function startupTheme()
    local factory=themeFactory
    if not factory and type(localFactory)~="function" then
        factory=fetch("https://raw.githubusercontent.com/samuraa1/MentalityUI/main/ThemeManager.lua")
    end
    if type(factory)=="function" then
        local ok,manager=pcall(function()
            local tm=factory()
            tm:SetLibrary(lib)
            tm:SetFolder("Samuraa1Hub")
            assert(type(tm.BuildThemeSection)=="function" and type(tm.ApplySavedDefault)=="function")
            return tm
        end)
        if ok then return manager end
    end
    if lib.Palettes and lib.Palettes.Winter and lib.ApplyPalette then
        lib:ApplyPalette(lib.Palettes.Winter,"Winter")
    end
end

local function createSettings(window,manager,commands,copy)
    if window.TabDivider then window:TabDivider() end
    local binds
    if not Input.TouchEnabled then binds=lib:KeybindList("Keybinds") end
    local settings=lib:CreateSettingsPage(window,binds,{HideThemeSelector=manager~=nil})
    if not settings then return end
    if manager then
        local ok=pcall(function()
            manager:BuildThemeSection(settings)
            if not manager:ApplySavedDefault() then manager:LoadTheme("Winter") end
        end)
        if not ok and lib.Palettes and lib.Palettes.Winter then
            lib:ApplyPalette(lib.Palettes.Winter,"Winter")
        end
    end
    local feedback=settings:Section({Name="Feedback",Icon="messages-square",Side=1,LayoutOrder=-100})
    local draft=""
    feedback:Textbox({Flag="_UniversalFeedback",Default="",Placeholder="Your message…",Finished=false,
        Tooltip="Draft feedback locally. Copy it to share it yourself.",Callback=function(v) draft=v end})
    feedback:Button({Name="Copy Feedback",Icon="copy",Callback=function()
        if draft:find("%S") then copy(draft) end
    end})
    local session=settings:Section({Name="Script",Icon="file-code-2",Side=1,LayoutOrder=10})
    session:Label("Samuraa1 Hub  ·  Universal")
    session:Divider("Teleport & Rejoin")
    session:Button({Name="Copy Game Link",Icon="link",Callback=commands["Copy game link"]})
    session:Button({Name="Rejoin Server",Icon="refresh-cw",Callback=commands.Rejoin})
    local actions=settings:Section({Name="Actions",Icon="power",Side=2,LayoutOrder=10})
    actions:Button({Name="Disable All",Icon="circle-stop",Callback=commands["Disable all"]})
    actions:Button({Name="Unload Script",Icon="power",Callback=commands["Unload hub"]})
end

local function quickButton(parent,name,title,icon,width,height)
    local button=Instance.new("TextButton")
    button.Name=name
    button.Text=""
    button.AutoButtonColor=false
    button.AnchorPoint=Vector2.new(0.5,0.5)
    button.Size=UDim2.fromOffset(width,height)
    skin(button,name=="Close" and 36 or 13)
    button.BackgroundTransparency=0.03
    button.ZIndex=10
    button.Parent=parent
    local edge=button.UIStroke
    edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
    local gradient=Instance.new("UIGradient")
    gradient.Color=ColorSequence.new(Color3.new(1,1,1),Color3.fromRGB(178,199,230))
    gradient.Rotation=80
    gradient.Parent=button
    local scale=Instance.new("UIScale")
    scale.Parent=button
    local glyph=Instance.new("ImageLabel")
    glyph.Name="Glyph"
    glyph.AnchorPoint=Vector2.new(0.5,0.5)
    glyph.BackgroundTransparency=1
    glyph.Size=UDim2.fromOffset(21,21)
    glyph.Position=UDim2.fromScale(0.5,0.33)
    glyph.ZIndex=11
    glyph.Parent=button
    local label=Instance.new("TextLabel")
    label.Name="Caption"
    label.Text=title
    label.BackgroundTransparency=1
    label.Font=Enum.Font.GothamMedium
    label.TextSize=12
    label.TextWrapped=true
    label.TextTruncate=Enum.TextTruncate.AtEnd
    label.ZIndex=11
    label.Parent=button
    local dot=chip(button,6,6,Color3.new(1,1,1),3)
    dot.Position=UDim2.new(1,-10,0,10)
    dot.ZIndex=12
    local enabled,hover,held=false,false,nil
    local tween
    local function paint()
        local theme=lib.Theme
        local accent=name=="Stop" and Color3.fromRGB(255,131,148) or theme.Accent
        local base=theme["Section Background"] or theme.Background
        button.BackgroundColor3=base:Lerp(accent,enabled and 0.3 or hover and 0.2 or 0.08)
        label.TextColor3=theme.Text
        glyph.ImageColor3=accent
        edge.Color=accent
        edge.Transparency=(enabled or hover) and 0.12 or 0.67
        dot.BackgroundColor3=accent
        dot.Visible=enabled
    end
    local function animate()
        if tween then tween:Cancel() end
        tween=game:GetService("TweenService"):Create(scale,TweenInfo.new(0.12,Enum.EasingStyle.Quad),
            {Scale=held and 0.92 or hover and 1.035 or 1})
        tween:Play()
        paint()
    end
    local function release()
        if held or hover then held=nil hover=false animate() end
    end
    connect(button.MouseEnter,function() hover=true animate() end)
    connect(button.MouseLeave,release)
    connect(button.InputBegan,function(input)
        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
            held=input
            animate()
        end
    end)
    connect(button.InputEnded,function(input)
        if input==held then held=nil animate() end
    end)
    connect(Input.WindowFocusReleased,release)
    local function update(on,text,symbol)
        enabled=on
        if text then label.Text=text end
        if symbol then
            local url,offset,size
            if lib.ResolveIcon then url,offset,size=lib:ResolveIcon(symbol) end
            glyph.Visible=url~=nil and url~=""
            if glyph.Visible then
                glyph.Image=url
                glyph.ImageRectOffset=offset or Vector2.zero
                glyph.ImageRectSize=size or Vector2.zero
            end
            local top=glyph.Visible and 30 or 0
            label.Position=UDim2.fromOffset(4,top)
            label.Size=UDim2.new(1,-8,1,-top-3)
        end
        paint()
    end
    update(false,title,icon)
    return button,update
end

local function commandPalette(commands,switches,values,controls,notify)
    local entries,rows,matches={},{},{}
    for _,key in ipairs(switches) do
        table.insert(entries,{label=titleFor(key),key=key,search=key:lower()})
    end
    for name,run in pairs(commands) do
        if name~="Open Command Bar" then
            table.insert(entries,{label=titleFor(name),run=run,search=name:lower()})
        end
    end
    for _,entry in ipairs(entries) do entry.title=entry.label:lower() end
    table.sort(entries,function(a,b) return a.title<b.title end)
    local screen=Instance.new("ScreenGui")
    screen.Name="Samuraa1Commands"
    screen.ResetOnSpawn=false
    screen.DisplayOrder=120
    screen.Enabled=false
    screen.Parent=gui
    local backdrop=Instance.new("TextButton")
    backdrop.Size=UDim2.fromScale(1,1)
    backdrop.Text=""
    backdrop.AutoButtonColor=false
    backdrop.Modal=true
    backdrop.BorderSizePixel=0
    backdrop.BackgroundColor3=Color3.fromRGB(4,9,16)
    backdrop.BackgroundTransparency=0.36
    backdrop.Parent=screen
    local panel=Instance.new("Frame")
    skin(panel,16)
    panel.Active=true
    panel.AnchorPoint=Vector2.new(0.5,0.5)
    panel.Position=UDim2.fromScale(0.5,0.45)
    panel.BackgroundTransparency=0.02
    panel.Parent=backdrop
    local function textField(kind,y,height)
        local field=Instance.new(kind)
        field.Size=UDim2.new(1,-28,0,height)
        field.Position=UDim2.fromOffset(14,y)
        field.BackgroundTransparency=1
        field.BorderSizePixel=0
        field.Font=Enum.Font.GothamMedium
        field.TextXAlignment=Enum.TextXAlignment.Left
        field.TextColor3=lib.Theme.Text
        field.TextSize=14
        field.Text=""
        field.Parent=panel
        return field
    end
    local header=textField("TextLabel",7,24)
    header.Text="SAMURAA1 HUB     /     COMMANDS"
    header.TextSize=11
    local input=textField("TextBox",32,42)
    input.ClearTextOnFocus=false
    input.PlaceholderText="Search actions or type on, off, toggle…"
    input.TextSize=17
    local footer=textField("TextLabel",0,28)
    footer.TextSize=11
    local index,first,verb,capacity=1,1,nil,6
    local function paint()
        local theme=lib.Theme
        panel.BackgroundColor3=theme.Background
        header.TextColor3=theme.Accent
        input.TextColor3=theme.Text
        footer.TextColor3=theme.Text
        footer.TextTransparency=0.25
        footer.Text=#matches==0 and "No results. Try a shorter name." or
            ("↑ ↓  Select     Enter  Run     Esc  Close      %d / %d"):format(index,#matches)
        for i,row in ipairs(rows) do
            local n=first+i-1
            local item=matches[n]
            row.Visible=i<=capacity and item~=nil
            if row.Visible then
                local selected=n==index
                row.BackgroundColor3=theme.Accent
                row.BackgroundTransparency=selected and 0.83 or 1
                row.TextColor3=selected and theme.Accent or theme.Text
                row.Text="   "..item.label
                row.State.Text=item.key and (values[item.key] and "ON" or "OFF") or "RUN"
                row.State.TextColor3=item.key and values[item.key] and theme.Accent or theme.Text
            end
        end
    end
    local function filter()
        local query=input.Text:lower():match("^%s*(.-)%s*$")
        local word,rest=query:match("^(%a+)%s+(.+)$")
        verb=nil
        if word=="on" or word=="off" or word=="toggle" then verb=word query=rest end
        table.clear(matches)
        index,first=1,1
        for _,item in ipairs(entries) do
            if verb and not item.key then continue end
            local a=item.title:find(query,1,true)
            local b=item.search:find(query,1,true)
            if a or b then
                item.score=(item.title==query or item.search==query) and 0 or (a==1 or b==1) and 1 or 2
                table.insert(matches,item)
            end
        end
        if query~="" then
            table.sort(matches,function(a,b)
                if a.score==b.score then return a.title<b.title end
                return a.score<b.score
            end)
        end
        paint()
    end
    local function close()
        screen.Enabled=false
        if input:IsFocused() then input:ReleaseFocus() end
    end
    local function run(n)
        local item=matches[n]
        if not screen.Enabled or not item then return end
        close()
        if item.key then
            local value=verb=="on" or (verb~="off" and not values[item.key])
            controls[item.key]:Set(value)
            notify(item.label..(values[item.key] and " · On" or " · Off"))
        else item.run() end
    end
    for i=1,6 do
        local row=textField("TextButton",76+(i-1)*40,37)
        row.AutoButtonColor=false
        row.TextTruncate=Enum.TextTruncate.AtEnd
        local round=Instance.new("UICorner")
        round.CornerRadius=UDim.new(0,8)
        round.Parent=row
        local state=textField("TextLabel",0,37)
        state.Name="State"
        state.Size=UDim2.fromOffset(48,37)
        state.Position=UDim2.new(1,-56,0,0)
        state.TextSize=11
        state.TextXAlignment=Enum.TextXAlignment.Right
        state.Parent=row
        rows[i]=row
        connect(row.Activated,function() run(first+i-1) end)
    end
    local function fit()
        local size=screen.AbsoluteSize
        capacity=math.clamp(math.floor((size.Y*0.86-116)/40),1,6)
        panel.Size=UDim2.fromOffset(math.clamp(size.X-24,180,520),116+capacity*40)
        footer.Position=UDim2.fromOffset(14,79+capacity*40)
        first=math.max(1,index-capacity+1)
        paint()
    end
    commands.Palette=function()
        if screen.Enabled then return close() end
        screen.Enabled=true
        input.Text=""
        filter()
        fit()
        input:CaptureFocus()
    end
    connect(screen:GetPropertyChangedSignal("AbsoluteSize"),fit)
    connect(input:GetPropertyChangedSignal("Text"),filter)
    connect(input.FocusLost,function(enter)
        if enter and screen.Enabled then run(index) end
    end)
    connect(backdrop.Activated,close)
    connect(Input.WindowFocusReleased,close)
    connect(Input.InputBegan,function(event,consumed)
        local code=event.KeyCode
        if code==Enum.KeyCode.K and (Input:IsKeyDown(Enum.KeyCode.LeftControl) or Input:IsKeyDown(Enum.KeyCode.RightControl)) then
            if screen.Enabled or (not consumed and not Input:GetFocusedTextBox()) then commands.Palette() end
        elseif screen.Enabled then
            if code==Enum.KeyCode.Escape then close()
            elseif #matches>0 and (code==Enum.KeyCode.Down or code==Enum.KeyCode.Up) then
                index=(index-1+(code==Enum.KeyCode.Down and 1 or -1))%#matches+1
                first=math.clamp(first,math.max(1,index-capacity+1),index)
                paint()
            end
        end
    end)
    lib:OnUnload(function() screen:Destroy() end)
end

local function bindPlayerCubes(values,camera,root,humanoid)
    local cubes={}
    local function removeCube(player)
        local cube=cubes[player]
        if cube then cube:Destroy() cubes[player]=nil end
    end
    local function clearCubes()
        for player in pairs(cubes) do removeCube(player) end
    end
    local function updateCubes()
        local cam=camera()
        if not values["Hitbox expander"] or not cam then
            if next(cubes) then clearCubes() end
            return
        end
        local side=5+values["Expand size"]
        local size=Vector3.one*side
        for _,player in ipairs(Players:GetPlayers()) do
            if player==me then continue end
            local anchor=root(player)
            local h=humanoid(player)
            if not anchor or not h or h.Health<=0 or (anchor.Position-cam.CFrame.Position).Magnitude>values["Target distance"]
                or (values["Ignore expanding teammates"] and me.Team and player.Team==me.Team) then
                removeCube(player)
                continue
            end
            local cube=cubes[player]
            if not cube then
                cube=Instance.new("BoxHandleAdornment")
                cube.Name="Samuraa1Cube"
                cube.Color3=Color3.fromRGB(28,66,255)
                cube.Transparency=0.58
                cube.AlwaysOnTop=false
                cube.Parent=gui
                cubes[player]=cube
            end
            if cube.Adornee~=anchor then cube.Adornee=anchor end
            if cube.Size~=size then cube.Size=size end
            local offset=side/2-math.max(3,h.HipHeight+1)
            if math.abs(cube.CFrame.Y-offset)>0.001 then cube.CFrame=CFrame.new(0,offset,0) end
        end
    end
    connect(Players.PlayerRemoving,removeCube)
    lib:OnUnload(clearCubes)
    local cubeElapsed,lastExpansion=0,nil
    connect(Run.Heartbeat,function(dt)
        if not values["Hitbox expander"] then
            if next(cubes) then clearCubes() end
            cubeElapsed,lastExpansion=0,nil
            return
        end
        cubeElapsed+=dt
        if lastExpansion~=values["Expand size"] or cubeElapsed>=0.15 then
            cubeElapsed,lastExpansion=0,values["Expand size"]
            updateCubes()
        end
    end)
end

local function start()
    local manager=startupTheme()
    if not active or env.Samuraa1UniversalLaunch~=launch then return end
    lib.Folders.Configs = "Samuraa1Hub/Universal_" .. tostring(game.PlaceId)
    local window = lib:Window({Name = "Samuraa1 Hub", SubName = "Universal", Logo = "97594400820219"})
    local muted, notificationSeconds = false, 3
    local quiet = {}
    local function notify(msg, category)
        if active and not muted and not quiet[category or "General"] then
            lib:Notification({Title = "Universal", Description = msg, Duration = notificationSeconds})
        end
    end
    local function copy(value)
        if type(setclipboard) == "function" and pcall(setclipboard, tostring(value)) then
            notify("Copied", "Clipboard")
        else
            notify("Clipboard unavailable", "Clipboard")
        end
    end
    local function page(name,icon,groups)
        local tab=window:Page({Name=name,Icon=icon})
        for _,group in ipairs(groups or {}) do sub(tab,group) end
        return tab
    end
    local function section(tab, name, side)
        return tab:Section({Name = titleCase(name), Side = side, Icon=sectionIcons[name]})
    end
    local function overlayButton(parent,name,title,width)
        local b=Instance.new("TextButton")
        b.Name=name
        b.Text=title
        b.Size=UDim2.fromOffset(width,48)
        b.AnchorPoint=Vector2.new(0.5,0.5)
        b.BackgroundColor3=Color3.fromRGB(24,30,40)
        b.TextColor3=Color3.fromRGB(231,244,249)
        b.Font=Enum.Font.GothamMedium
        b.TextSize=13
        b.TextWrapped=true
        b.BorderSizePixel=0
        b.Selectable=true
        b.ZIndex=10
        b.Parent=parent
        local radius=Instance.new("UICorner")
        radius.CornerRadius=UDim.new(0,8)
        radius.Parent=b
        return b
    end
    local commands = {}
    local function button(s, name, cb)
        local function run()
            if active and not pcall(cb) then notify(name .. " unavailable") end
        end
        commands[name] = run
        s:Button({Name = titleFor(name), Tooltip = tips[name], Callback = run})
    end
    local values, controls, switches, defaults = {}, {}, {}, {}
    local dirtySwitches, enabledCount = true, 0
    local syncQuick
    local function toggle(s, name, cb)
        values[name] = false
        local control = s:Toggle({Name = titleFor(name), Tooltip = tips[name], Flag = "U_" .. name, Default = false, Callback = function(v)
            if not active then return end
            if values[name] ~= v then
                enabledCount += v and 1 or -1
                dirtySwitches = true
            end
            values[name] = v
            if cb then cb(v) end
            if syncQuick then syncQuick(name,v) end
        end})
        controls[name] = control
        table.insert(switches, name)
    end
    local function slider(s, name, min, max, default, cb, caption, suffix)
        defaults[name]=default
        values[name] = default
        controls[name] = s:Slider({Name = caption and titleCase(caption) or titleFor(name), Tooltip = tips[name], Suffix = suffix or units[name], Flag = "U_" .. name, Min = min, Max = max,
            Default = default, Decimals = 1, Callback = function(v)
                if not active then return end
                if type(v)~="number" or not (v>=min and v<=max) then return end
                values[name] = v
                if cb then cb(v) end
            end})
    end
    local function override(s, name, min, max, default, get, prop)
        local flag = "Custom " .. name
        local function apply()
            set(get(), prop, values[flag] and values[name] or nil)
        end
        toggle(s, flag, apply)
        slider(s, name, min, max, default, apply)
        return apply
    end
    local function humanoid(player)
        local char = player and player.Character
        return char and char:FindFirstChildOfClass("Humanoid")
    end
    local function root(player)
        local char = player and player.Character
        return char and char:FindFirstChild("HumanoidRootPart")
    end
    local function camera() return workspace.CurrentCamera end
    local started = os.clock()
    local fps, ping, deaths, distance = 0, 0, 0, 0
    local function elapsed()
        local t = math.floor(os.clock() - started)
        return string.format("%02d:%02d:%02d", math.floor(t / 3600), math.floor(t / 60) % 60, t % 60)
    end
    local dash = window:DashboardPage({
        Name="Dashboard", Icon="layout-dashboard", WelcomeText="WELCOME TO", HubName="SAMURAA1 HUB",
        StatusText="Universal mode", Badge="PLAYER", GameName="PLACE "..game.PlaceId,
        GameDescription="Welcome, "..me.DisplayName..". Choose a shortcut below.\nPress Ctrl + K to search commands.",
        Links={
            {Icon="terminal",Tooltip="Command Bar · Ctrl + K",Callback=function() if commands.Palette then commands.Palette() end end},
            {Icon="link",Tooltip="Copy game link",Callback=function() copy("https://www.roblox.com/games/"..game.PlaceId) end},
            {Icon="copy",Tooltip="Copy place ID",Callback=function() copy(game.PlaceId) end},
        },
        Credits={{Name="Samuraa1",Role="Script Creator"},{Name="Mentality",Role="UI Library"}},
        Stats = {
            {Name = "FPS", Icon = "activity", GetValue = function() return tostring(fps) end},
            {Name = "PING", Icon = "wifi", GetValue = function() return ping .. " ms" end},
            {Name = "PLAYERS", Icon = "users", GetValue = function() return tostring(#Players:GetPlayers()) end},
            {Name = "UPTIME", Icon = "clock", GetValue = elapsed},
        },
    })
    task.spawn(function()
        local ok,info=pcall(function()
            return game:GetService("MarketplaceService"):GetProductInfoAsync(game.PlaceId,Enum.InfoType.Asset)
        end)
        if not active or not ok or type(info)~="table" or type(info.Name)~="string" then return end
        local name=info.Name:gsub("%s+"," "):match("^%s*(.-)%s*$")
        if name=="" or name:lower()=="ugc" then return end
        dash.GameName=name
        local label=dash.Items and dash.Items.GameName and dash.Items.GameName.Instance
        if label then
            label.RichText=false
            label.TextTruncate=Enum.TextTruncate.AtEnd
            label.Text=name
        end
    end)
    local quick=page("Favorites","bookmark",{"Shortcuts","Preferences","Configuration"})
    window:Category("Gameplay")
    local playerTab=page("Player","user",{"Character","Movement","Avatar","Animations","Session"})
    local combatTab=page("Combat","crosshair",{"Aim","Targeting"})
    local teleportTab=page("Teleports","navigation",{"Destinations","Waypoints"})
    local autoTab=page("Automation","repeat")
    local serverTab=page("Server","globe",{"Players","Servers"})
    window:Category("Display")
    local visualTab=page("Visuals","eye",{"Studio","Players","Drawing","World"})
    local hudTab=page("HUD","monitor",{"Widgets","Layout"})
    local cameraTab=page("Camera","camera")
    local worldTab=page("Environment","sun",{"Lighting","Sky","Effects","Rendering"})
    for _, info in ipairs({
        {"PLAYER", "Fly, climb and dash", "wind", playerTab},
        {"TELEPORTS", "Destinations and return history", "navigation", teleportTab},
        {"VISUALS", "Player overlays and markers", "eye", visualTab},
        {"AUTOMATION", "Tools and input controls", "repeat", autoTab},
        {"FAVORITES", "Quick Wheel and mobile controls", "bookmark", quick},
        {"SERVER", "Rejoin and server details", "globe", serverTab},
    }) do
        dash:AddCard({Name = info[1], Description = info[2], Icon = info[3], Tab = info[4]})
    end

    local motion = section(sub(playerTab,"Character"), "Walking and sprinting", 1)
    local session = section(sub(playerTab,"Session"), "Respawn and idle", 1)
    local sessionStats=section(sub(playerTab,"Session"),"Session stats",2)
    do
        local idleConnection
        local function stopIdle()
            if idleConnection then
                idleConnection:Disconnect()
                idleConnection=nil
            end
        end
        toggle(session,"Anti AFK",function(enabled)
            stopIdle()
            if not enabled then return end
            local ok, controller = pcall(function() return game:GetService("VirtualUser") end)
            local function unavailable()
                controls["Anti AFK"]:Set(false)
                notify("Anti AFK unavailable in this client")
            end
            if not ok or not controller or not me.Idled then return unavailable() end
            idleConnection=me.Idled:Connect(function()
                if not active or not values["Anti AFK"] or Input:GetFocusedTextBox() then return end
                local sent=pcall(function()
                    controller:CaptureController()
                    controller:ClickButton2(Vector2.new(0,0))
                end)
                if not sent and active then unavailable() end
            end)
        end)
        lib:OnUnload(stopIdle)
    end
    local statsLabel = sessionStats:Label("Waiting for character")
    local currentHumanoid, lastPosition, deathPosition, died
    local function current() return currentHumanoid end
    local sprinting, extraJump, lastJump = false, false, 0
    local function speed()
        local base = values["Custom WalkSpeed"] and values.WalkSpeed or nil
        set(current(), "WalkSpeed", sprinting and values["Sprint speed"] or base)
    end
    toggle(motion, "Custom WalkSpeed", speed)
    slider(motion, "WalkSpeed", 0, 100, 16, speed)
    toggle(motion,"Auto walk")
    divider(motion,"Sprint")
    local function jump()
        local h = current()
        if not h then return end
        set(h, "JumpPower", values["Custom jump"] and h.UseJumpPower and values.Power or nil)
        set(h, "JumpHeight", values["Custom jump"] and not h.UseJumpPower and values.Height or nil)
    end
    toggle(motion, "Auto sprint")
    toggle(motion, "Hold Shift to sprint", function(v)
        if not v and sprinting then sprinting = false speed() end
    end)
    slider(motion, "Sprint speed", 1, 120, 26, speed)
    divider(motion,"Hip height")
    local height=override(motion,"Hip height",0,12,2,current,"HipHeight")
    local jumpSettings=section(sub(playerTab,"Character"),"Jump settings",2)
    toggle(jumpSettings,"Custom jump",jump)
    slider(jumpSettings,"Power",0,150,50,jump)
    slider(jumpSettings,"Height",0,50,7,jump)
    divider(jumpSettings,"Jump behavior")
    toggle(jumpSettings,"Double jump")
    toggle(jumpSettings,"Infinite jump")
    toggle(jumpSettings,"Bunny hop")
    toggle(jumpSettings,"No jump cooldown")
    local stuckAt, stuckSince, refreshAt
    local returnAfterDeath
    divider(session,"Respawn")
    toggle(session,"Return after respawn",function(v)
        if not v then returnAfterDeath=nil end
    end)
    local function rememberDeath(r)
        returnAfterDeath=nil
        if not r then return end
        deathPosition=r.Position
        if values["Return after respawn"] and not refreshAt and r.Position.Y>workspace.FallenPartsDestroyHeight+35 then
            returnAfterDeath={frame=r.CFrame,expires=os.clock()+60}
        end
    end
    local function restorePosition(r)
        local target=refreshAt or returnAfterDeath
        refreshAt,returnAfterDeath=nil,nil
        if target and os.clock()<=target.expires then
            r.CFrame=target.frame
            lastPosition=nil
        end
    end
    local function resetCharacter(refresh)
        local h, r = current(), root(me)
        if not h or h.Health <= 0 then return notify("Wait for your character") end
        refreshAt = refresh and r and {frame=r.CFrame, expires=os.clock()+25} or nil
        h.Health = 0
    end
    button(session,"Reset character",function() resetCharacter(false) end)
    button(session,"Refresh at current position",function() resetCharacter(true) end)
    local function updateMovement(enabled)
        local h = current()
        local held = enabled and (values["Auto sprint"] or (values["Hold Shift to sprint"] and Input:IsKeyDown(Enum.KeyCode.LeftShift)))
        if held ~= sprinting then
            sprinting = held
            speed()
        end
        if not h or h.Health <= 0 then return end
        if h.FloorMaterial ~= Enum.Material.Air then
            extraJump = false
            if enabled and values["Bunny hop"] and h.MoveDirection.Magnitude > 0 then h.Jump = true end
        end
        if values["Anti ragdoll"] then
            local state = h:GetState()
            if state == Enum.HumanoidStateType.Ragdoll or state == Enum.HumanoidStateType.FallingDown then
                h:ChangeState(Enum.HumanoidStateType.GettingUp)
            end
        end
        if enabled and values["Anti stuck"] and not h.Sit and h.MoveDirection.Magnitude > 0.3 then
            local r = root(me)
            if r and (not stuckAt or (r.Position-stuckAt).Magnitude > 1) then
                stuckAt,stuckSince = r.Position,os.clock()
            elseif r and os.clock()-stuckSince > 1.5 then
                h.Jump = true
                stuckAt = nil
            end
        else
            stuckAt = nil
        end
        if enabled and values["Auto walk"] then h:Move(Vector3.new(0,0,-1), true) end
    end
    button(session, "Sit / stand", function() current().Sit = not current().Sit end)
    button(sessionStats, "Copy coordinates", function() copy(root(me).Position) end)
    local cosmetics = section(sub(playerTab,"Avatar"), "Local character", 1)
    local colors = section(sub(playerTab,"Avatar"), "Effects", 2)
    local glow = Instance.new("Highlight")
    glow.DepthMode = Enum.HighlightDepthMode.Occluded
    glow.FillTransparency = 0.65
    glow.Enabled = false
    glow.Parent = overlay
    local trail, top, bottom
    local function clearTrail()
        if trail then trail:Destroy() top:Destroy() bottom:Destroy() end
        trail, top, bottom = nil, nil, nil
    end
    local function appearance()
        local char = me.Character
        glow.Adornee = char
        glow.Enabled = values["Character glow"] == true
        local color = Color3.fromHSV((values.Hue or 0) / 360, 0.75, 1)
        glow.FillColor, glow.OutlineColor = color, color
        local r = root(me)
        if not values.Trail or not r then
            clearTrail()
        else
            if not trail then
                top, bottom = Instance.new("Attachment"), Instance.new("Attachment")
                top.Position, bottom.Position = Vector3.new(0,1,0), Vector3.new(0,-1,0)
                top.Parent, bottom.Parent = r, r
                trail = Instance.new("Trail")
                trail.Attachment0, trail.Attachment1 = top, bottom
                trail.Parent = r
            end
            trail.Color = ColorSequence.new(color)
            trail.Lifetime = values["Trail duration"] / 10
        end
        if char then
            for _, item in ipairs(char:GetChildren()) do
                if item:IsA("BasePart") then
                    local hidden=values["Invisible locally"] or (values.Headless and item.Name=="Head")
                        or (values["Hide right leg"] and (item.Name=="Right Leg" or item.Name=="RightLowerLeg" or item.Name=="RightFoot"))
                    set(item,"LocalTransparencyModifier",hidden and 1 or nil)
                    if not values["Rainbow character"] then set(item,"Color",nil) end
                end
                if item:IsA("Accessory") then
                    local handle = item:FindFirstChild("Handle")
                    if handle and handle:IsA("BasePart") then
                        set(handle, "LocalTransparencyModifier", (values["Hide accessories"] or values["Invisible locally"]) and 1 or nil)
                    end
                end
            end
        end
    end
    toggle(cosmetics, "Hide accessories", appearance)
    for _,key in ipairs({"Invisible locally","Headless","Hide right leg"}) do toggle(cosmetics,key,appearance) end
    do
        local emotes=section(sub(playerTab,"Animations"),"Emotes",1)
        local track,nameTag,nickname=nil,nil,""
        local function stopTrack()
            if track then track:Stop(0.15) track:Destroy() track=nil end
        end
        local selected, busy
        local chooser = emotes:Dropdown({Name="Equipped Emotes", Flag="_U_EquippedEmotes", Items={}, Search=true,
            Callback=function(name) selected=name end})
        local catalogStatus = emotes:Label("Load your character's emotes")
        local function resetCatalog()
            busy, selected = nil, nil
            chooser:Refresh({})
            catalogStatus:SetText("Load your character's emotes")
        end
        connect(me.CharacterRemoving, resetCatalog)
        button(emotes, "Load equipped emotes", function()
            local h = current()
            if busy then return end
            if not h then return notify("Wait for your character") end
            local previous = selected
            resetCatalog()
            catalogStatus:SetText("Reading equipped emotes...")
            local ok, entries = pcall(function()
                local description = h:GetAppliedDescription()
                local read, list = pcall(description.GetEquippedEmotes, description)
                description:Destroy()
                if read then return list end
            end)
            if not active or current() ~= h then return end
            if not ok or type(entries) ~= "table" then
                return catalogStatus:SetText("Could not read emotes. Try loading again.")
            end
            table.sort(entries, function(a,b) return a.Slot < b.Slot end)
            local names = {}
            for _, entry in ipairs(entries) do table.insert(names, entry.Name) end
            if #names == 0 then return catalogStatus:SetText("No emotes equipped on this character") end
            chooser:Refresh(names)
            chooser:Set(previous and table.find(names,previous) and previous or names[1])
            catalogStatus:SetText(#names .. " equipped")
        end)
        button(emotes, "Play equipped emote", function()
            local h, name = current(), selected
            if not h or not name then return notify("Load and select an emote first") end
            if busy then return end
            busy = h
            stopTrack()
            catalogStatus:SetText("Starting " .. name)
            local ok, played = pcall(function() return h:PlayEmoteAsync(name) end)
            if not active or busy ~= h or current() ~= h then return end
            busy = nil
            catalogStatus:SetText(ok and played and ("Played " .. name) or "Emote unavailable on this rig")
        end)
        local function removeTag()
            if nameTag then nameTag:Destroy() nameTag=nil end
        end
        local function resetStyle()
            stopTrack()
            removeTag()
        end
        lib:OnUnload(resetStyle)
        connect(me.CharacterRemoving,resetStyle)
        colors:Textbox({Flag="U_Nickname",Placeholder="Local name tag",Finished=false,Callback=function(v) nickname=v end})
        toggle(colors,"Custom name tag",function(v) if not v then removeTag() end end)
        divider(colors,"Visual effects")
        toggle(colors,"Character glow",appearance)
        toggle(colors,"Rainbow character",appearance)
        toggle(colors,"Trail",appearance)
        local id=""
        divider(emotes,"Custom animation")
        emotes:Textbox({Flag="U_Animation",Placeholder="Animation asset ID",Finished=false,Callback=function(v) id=v end})
        slider(emotes,"Playback speed (%)",20,250,100,function(v) if track then track:AdjustSpeed(v/100) end end)
        toggle(emotes,"Loop animation",function(v) if track then track.Looped=v end end)
        button(emotes,"Play animation",function()
            if not id:match("^%d+$") then return notify("Enter a numeric animation ID") end
            local animator=current() and current():FindFirstChildOfClass("Animator")
            if not animator then return notify("Animator unavailable") end
            stopTrack()
            local animation=Instance.new("Animation")
            animation.AnimationId="rbxassetid://"..id
            local ok,result=pcall(animator.LoadAnimation,animator,animation)
            animation:Destroy()
            if not ok then return notify("Animation unavailable for this character") end
            track=result
            track.Looped=values["Loop animation"]
            track:Play(0.15,1,values["Playback speed (%)"]/100)
        end)
        button(emotes,"Stop animation",stopTrack)
        local t=0
        connect(Run.Heartbeat,function(dt)
            if not (values["Rainbow character"] or values["Custom name tag"]) or not me.Character then return end
            t=t+dt
            if t<0.1 then return end
            t=0
            if values["Rainbow character"] then
                local c=Color3.fromHSV(os.clock()/5%1,0.75,1)
                for _,obj in ipairs(me.Character:GetChildren()) do
                    if obj:IsA("BasePart") then set(obj,"Color",c) end
                end
            end
            local head=me.Character:FindFirstChild("Head")
            if head and values["Custom name tag"] then
                if not nameTag then
                    nameTag=Instance.new("BillboardGui")
                    nameTag.Size=UDim2.fromOffset(240,36)
                    nameTag.StudsOffset=Vector3.new(0,2,0)
                    local text=Instance.new("TextLabel")
                    text.Name="Caption"
                    text.Size=UDim2.fromScale(1,1)
                    text.TextSize=17
                    text.BackgroundTransparency=1
                    text.TextStrokeTransparency=0.1
                    text.Parent=nameTag
                    nameTag.Parent=gui
                end
                nameTag.Enabled=overlay.Enabled
                nameTag.Adornee=head
                nameTag.Caption.Text=nickname~="" and nickname or me.DisplayName
                nameTag.Caption.TextColor3=Color3.fromHSV(values.Hue/360,0.6,1)
            end
        end)
    end
    do
        local panel = section(sub(playerTab,"Animations"), "Movement animations", 2)
        local ids, changed = {}, {}
        local groups = {"Walk", "Run", "Idle", "Jump"}
        local status = panel:Label("Enter an ID and press Enter")
        local charListener, slotListener
        local function releaseSlots()
            if slotListener then slotListener:Disconnect() slotListener = nil end
            for anim in pairs(changed) do set(anim, "AnimationId", nil) end
            table.clear(changed)
        end
        local function releaseAnimations()
            if charListener then charListener:Disconnect() charListener = nil end
            releaseSlots()
        end
        local function apply(animate)
            local count, requested = 0, 0
            for _, key in ipairs(groups) do
                local id = ids[key]
                local group = animate:FindFirstChild(string.lower(key))
                if id then requested = requested + 1 end
                if id and group then
                    for _, anim in ipairs(group:GetChildren()) do
                        if anim:IsA("Animation") then
                            set(anim, "AnimationId", "rbxassetid://" .. id)
                            changed[anim] = true
                            count = count + 1
                        end
                    end
                end
            end
            if requested == 0 then status:SetText("Enter an ID and press Enter")
            elseif count == 0 then status:SetText("No matching Animate slots")
            else status:SetText(count .. " slots set. Switch movement to preview.") end
        end
        local function bindAnimations(char)
            releaseAnimations()
            if not values["Custom movement animations"] then return status:SetText("Original animations") end
            status:SetText("Waiting for standard Animate")
            if not char then return end
            local function bindScript(script)
                if not active or script.Name ~= "Animate" or char ~= me.Character then return end
                releaseSlots()
                slotListener = script.DescendantAdded:Connect(function(child)
                    if child:IsA("Animation") and script.Parent == me.Character then apply(script) end
                end)
                apply(script)
            end
            charListener = char.ChildAdded:Connect(bindScript)
            local animate = char:FindFirstChild("Animate")
            if animate then bindScript(animate) end
        end
        for _, name in ipairs(groups) do
            panel:Textbox({Flag="U_Motion" .. name, Placeholder=name .. " animation ID", Finished=true,
                Callback=function(value)
                    if not active then return end
                    local id = value:match("^%s*(%d+)%s*$")
                    if value ~= "" and (not id or tonumber(id) <= 0 or #id > 18) then
                        return notify(name .. " needs a numeric asset ID")
                    end
                    ids[name] = id
                    if values["Custom movement animations"] then bindAnimations(me.Character) end
                end})
        end
        toggle(panel, "Custom movement animations", function() bindAnimations(me.Character) end)
        connect(me.CharacterAdded, function(char)
            if values["Custom movement animations"] then bindAnimations(char) end
        end)
        connect(me.CharacterRemoving, releaseAnimations)
        lib:OnUnload(releaseAnimations)
    end
    slider(colors, "Hue", 0, 360, 180, appearance)
    slider(colors, "Trail duration", 1, 30, 5, appearance)
    local childAdded, resetMovement, bindPart
    local spawnPosition, safePosition
    local boundCharacter, childRemoved
    local function detach()
        if resetMovement and currentHumanoid then resetMovement() end
        stuckAt = nil
        spawnPosition, safePosition = nil, nil
        sprinting, extraJump, lastJump = false, false, 0
        clearTrail()
        if childAdded then childAdded:Disconnect() childAdded=nil end
        if childRemoved then childRemoved:Disconnect() childRemoved=nil end
        if boundCharacter then
            for _,part in ipairs(boundCharacter:GetChildren()) do
                if changes[part] then restore(part) end
                if part:IsA("Accessory") then
                    local handle = part:FindFirstChild("Handle")
                    if handle and changes[handle] then restore(handle) end
                end
            end
            boundCharacter=nil
        end
        if died then died:Disconnect() died=nil end
        if currentHumanoid then restore(currentHumanoid) end
        currentHumanoid, lastPosition = nil, nil
    end
    lib:OnUnload(detach)
    local offset
    local function attach(char)
        local h = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 8)
        if not active or char ~= me.Character or not h or not h:IsA("Humanoid") then return end
        detach()
        currentHumanoid, boundCharacter = h, char
        if char.DescendantRemoving then
            childRemoved = char.DescendantRemoving:Connect(function(obj)
                if changes[obj] then restore(obj) end
            end)
        end
        local initialRoot = root(me)
        local function spawned(r)
            spawnPosition = r.Position
            restorePosition(r)
        end
        if initialRoot then spawned(initialRoot) end
        if offset then offset() end
        appearance()
        childAdded = char.ChildAdded:Connect(function(child)
            if bindPart then bindPart(child) end
            if child.Name == "HumanoidRootPart" then spawned(child) end
            if child:IsA("Accessory") or child.Name == "HumanoidRootPart" then appearance() end
        end)
        speed()
        height()
        jump()
        died = h.Died:Connect(function()
            deaths = deaths + 1
            local r = root(me)
            rememberDeath(r)
            if resetMovement then resetMovement() end
        end)
    end
    connect(me.CharacterRemoving, detach)
    connect(me.CharacterAdded, attach)
    if me.Character then task.spawn(attach, me.Character) end

    local lens = section(cameraTab, "Lens and zoom", 1)
    local view = section(cameraTab, "Camera controls", 2)
    local fov = override(lens, "FOV", 10, 120, 70, camera, "FieldOfView")
    local function zoom()
        local maximum = values["Custom Max zoom"] and values["Max zoom"] or nil
        local minimum = values["Custom Min zoom"] and values["Min zoom"] or nil
        if minimum and maximum then minimum = math.min(minimum, maximum) end
        set(me, "CameraMinZoomDistance", minimum and math.min(minimum, me.CameraMaxZoomDistance) or nil)
        set(me, "CameraMaxZoomDistance", maximum and math.max(maximum, me.CameraMinZoomDistance) or nil)
        if minimum then set(me, "CameraMinZoomDistance", math.min(minimum, me.CameraMaxZoomDistance)) end
    end
    divider(lens,"Zoom limits")
    toggle(lens, "Custom Max zoom", zoom)
    slider(lens, "Max zoom", 1, 500, 128, zoom)
    toggle(lens, "Custom Min zoom", zoom)
    slider(lens, "Min zoom", 1, 100, 1, zoom)
    local function sensitivity()
        set(Input, "MouseDeltaSensitivity", values["Custom sensitivity"] and values.Sensitivity/100 or nil)
    end
    toggle(view, "Custom sensitivity", sensitivity)
    slider(view, "Sensitivity", 5, 300, 100, sensitivity)
    offset = function()
        set(current(), "CameraOffset", values["Camera offset"] and Vector3.new(values.Horizontal/10,values.Vertical/10,0) or nil)
    end
    divider(view,"Camera offset")
    toggle(view, "Camera offset", offset)
    slider(view, "Horizontal", -50, 50, 0, offset)
    slider(view, "Vertical", -50, 50, 0, offset)
    divider(view,"Perspective")
    toggle(view, "First person", function(v)
        if v and values["Third person"] then controls["Third person"]:Set(false) end
        set(me, "CameraMode", v and Enum.CameraMode.LockFirstPerson or nil)
    end)
    local watching, oldCamera = nil, camera()
    local free, pitch, yaw = false, 0, 0
    local rise,descend=false,false
    do
        local flight = section(sub(playerTab,"Movement"), "Air movement", 1)
        local jumps=section(sub(playerTab,"Movement"),"Dash and jumps",1)
        local safety=section(sub(playerTab,"Session"),"Recovery",2)
        toggle(safety,"Anti ragdoll")
        toggle(safety,"Anti stuck")
        divider(safety,"Falls and void")
        local collision = section(sub(playerTab,"Movement"), "Ground movement", 2)
        local parts, flying, nextDash = {}, nil, 0
        local vehicle, wallParams
        local function stopVehicle()
            if vehicle and vehicle.Parent then vehicle.AssemblyLinearVelocity = Vector3.zero end
            vehicle = nil
        end
        local function land()
            if flying and flying.Parent then
                flying.AssemblyLinearVelocity = Vector3.zero
            end
            flying = nil
        end
        local function releaseParts()
            for part in pairs(parts) do set(part, "CanCollide", nil) end
            table.clear(parts)
        end
        bindPart = function(part)
            if values.Noclip and part:IsA("BasePart") then parts[part] = true end
        end
        toggle(collision, "Noclip", function(v)
            releaseParts()
            if v and me.Character then
                for _, part in ipairs(me.Character:GetChildren()) do bindPart(part) end
            end
        end)
        toggle(flight, "Fly", function(v) if not v then land() end end)
        slider(flight, "Fly speed", 5, 200, 55)
        toggle(flight, "Air walk", function(v) if not v and not values.Fly then land() end end)
        divider(flight,"Vehicle flight")
        toggle(flight, "Vehicle fly", function(v) if not v then stopVehicle() end end)
        slider(flight, "Vehicle speed", 10, 250, 80)
        toggle(collision, "Wall climb")
        slider(collision, "Climb speed", 4, 65, 20)
        toggle(collision, "Walk on water")
        divider(collision,"Speed boost")
        toggle(collision, "CFrame speed")
        slider(collision, "Extra studs per second", 1, 80, 10)
        divider(collision,"Rotation")
        toggle(collision, "Spinbot", function(v)
            if v then set(current(),"AutoRotate",false) else set(current(),"AutoRotate",nil) end
        end)
        slider(collision, "Degrees per second", 45, 1080, 360)
        toggle(safety, "Anti fall")
        slider(safety, "Fall rescue distance", 15, 250, 60)
        local waterParams
        local function flyVehicle(seat)
            if vehicle ~= seat then
                stopVehicle()
                vehicle = seat
            end
            local cam = camera()
            if not cam or Input:GetFocusedTextBox() then
                seat.AssemblyLinearVelocity = Vector3.zero
                return
            end
            local key = Enum.KeyCode
            local function axis(positive, negative)
                return (Input:IsKeyDown(positive) and 1 or 0) - (Input:IsKeyDown(negative) and 1 or 0)
            end
            local dir = cam.CFrame.LookVector * axis(key.W,key.S) + cam.CFrame.RightVector * axis(key.D,key.A)
                + Vector3.new(0,axis(key.Space,key.LeftControl),0)
            seat.AssemblyLinearVelocity = dir * (values["Vehicle speed"] / math.max(1,dir.Magnitude))
        end
        local climbUntil=0
        local function climb(r,h,velocity)
            local move=h.MoveDirection*Vector3.new(1,0,1)
            if not values["Wall climb"] or values.Noclip or move.Magnitude<0.1 then
                climbUntil=0
                return
            end
            if not wallParams then
                wallParams = RaycastParams.new()
                wallParams.FilterType = Enum.RaycastFilterType.Exclude
                wallParams.FilterDescendantsInstances = {me.Character}
                wallParams.RespectCanCollide = true
            end
            local dir=move.Unit
            local reach=dir*2.5
            local hit=workspace:Raycast(r.Position,reach,wallParams)
            local now=os.clock()
            local clearance=math.max(3,h.HipHeight+r.Size.Y/2)
            if hit and math.abs(hit.Normal.Y)<0.3 then
                climbUntil=now+0.35
                r.AssemblyLinearVelocity=Vector3.new(velocity.X,values["Climb speed"],velocity.Z)
            elseif now<climbUntil then
                local feet=r.Position-Vector3.yAxis*(clearance-0.1)
                local lower=workspace:Raycast(feet,reach,wallParams)
                if lower and math.abs(lower.Normal.Y)<0.35 then
                    climbUntil=now+0.35
                    r.AssemblyLinearVelocity=dir*3+Vector3.yAxis*math.min(22,values["Climb speed"])
                elseif not workspace:Raycast(r.Position,reach,wallParams) then
                    local top=workspace:Raycast(r.Position+reach,-Vector3.yAxis*(clearance+3),wallParams)
                    if top and top.Normal.Y>0.6 then
                        r.AssemblyLinearVelocity=dir*math.clamp(h.WalkSpeed,12,24)+Vector3.yAxis*5
                    end
                    climbUntil=0
                end
            end
        end
        toggle(jumps, "Dash on X")
        slider(jumps, "Dash speed", 20, 200, 85)
        slider(jumps, "Jump velocity", 30, 180, 90)
        local function impulse(forward, vertical)
            local h, r = current(), root(me)
            if free or not h or h.Health <= 0 or h.Sit or not r or os.clock() < nextDash then return end
            if values.Fly or values["Air walk"] then return notify("Turn off Fly and Air walk first") end
            local dir = h.MoveDirection
            if dir.Magnitude < 0.05 then dir = r.CFrame.LookVector end
            local v = r.AssemblyLinearVelocity
            local flat = forward and dir * values["Dash speed"] or v
            r.AssemblyLinearVelocity = Vector3.new(flat.X, vertical and values["Jump velocity"] or v.Y, flat.Z)
            nextDash = os.clock() + 0.35
        end
        divider(jumps,"Actions")
        button(jumps, "Dash", function() impulse(true,false) end)
        button(jumps, "High jump", function() impulse(false,true) end)
        button(jumps, "Long jump", function() impulse(true,true) end)
        connect(Input.InputBegan, function(input, consumed)
            if not consumed and values["Dash on X"] and input.KeyCode == Enum.KeyCode.X and not Input:GetFocusedTextBox() then
                impulse(true,false)
            end
        end)
        toggle(safety, "Anti void")
        divider(safety,"Fling protection")
        local guard={}
        toggle(safety,"Anti fling",function() table.clear(guard) end)
        slider(safety, "Fling threshold", 120, 600, 260)
        local function stopFling(r,h,dt)
            if not values["Anti fling"] or not r or not h or h.Health<=0 or h.Sit or r.Anchored
                or values.Fly or values["Vehicle fly"] or values["Air walk"] then
                guard.root=nil
                return false
            end
            local v=r.AssemblyLinearVelocity
            local limit=values["Fling threshold"]
            local up=math.max(85,math.min(135,limit*0.45),h.JumpPower*1.35)
            local spin=r.AssemblyAngularVelocity.Magnitude>65 and not values.Spinbot
            local previous=guard.root==r and guard.position
            local step=math.clamp(dt,1/240,0.1)
            local burst=previous and r.Position.Y-previous.Y>math.max(4,up*step+1) and v.Y>45
            local fast=v.Y>up or v.X*v.X+v.Z*v.Z>limit*limit
            local impulse=os.clock()<nextDash and v.Y<=values["Jump velocity"]+5
                and v.Magnitude<=values["Dash speed"]+values["Jump velocity"]+10
            if spin or ((fast or burst) and not impulse) then
                if previous and (r.Position-previous).Magnitude<math.max(120,limit*step*4) then
                    r.CFrame=guard.frame
                end
                r.AssemblyAngularVelocity=Vector3.zero
                r.AssemblyLinearVelocity=Vector3.zero
                guard.root=nil
                return true
            end
            guard.root,guard.frame,guard.position=r,r.CFrame,r.Position
            return false
        end
        connect(Run.PostSimulation,function(dt)
            if values["Anti fling"] then stopFling(root(me),current(),dt) end
        end)
        button(safety, "Return to safe ground", function()
            local r = root(me)
            if not r or not safePosition then return notify("No grounded position yet") end
            r.CFrame = CFrame.new(safePosition + Vector3.new(0,2,0)) * r.CFrame.Rotation
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            lastPosition = nil
        end)
        resetMovement = function()
            land()
            stopVehicle()
            wallParams = nil
            climbUntil=0
            table.clear(guard)
            releaseParts()
            nextDash = 0
            waterParams = nil
            for _, key in ipairs({"Fly","Air walk","Noclip","Vehicle fly","Spinbot"}) do
                if values[key] then controls[key]:Set(false) end
            end
        end
        connect(Run.Stepped, function(_,dt)
            if not (flying or vehicle or values.Fly or values["Vehicle fly"] or values.Noclip
                or values["Air walk"] or values["Walk on water"] or values["Wall climb"]
                or values["Anti fling"] or values["Anti fall"] or values["Anti void"]
                or values["CFrame speed"] or values.Spinbot) then return end
            local h = current()
            if not h or h.Health <= 0 then return end
            if values["Vehicle fly"] and not free and h.SeatPart and h.SeatPart:IsA("VehicleSeat") and h.SeatPart.Occupant == h then
                land()
                flyVehicle(h.SeatPart)
                return
            elseif vehicle then
                stopVehicle()
            end
            if values.Noclip then
                for part in pairs(parts) do
                    if part.Parent ~= me.Character then
                        set(part,"CanCollide",nil)
                        parts[part] = nil
                    elseif part.CanCollide then
                        set(part,"CanCollide",false)
                    end
                end
            end
            local r = root(me)
            if not r or h.Sit then return land() end
            local velocity = r.AssemblyLinearVelocity
            if stopFling(r,h,dt) then return end
            if values["Anti void"] and safePosition and r.Position.Y < workspace.FallenPartsDestroyHeight + 35 then
                commands["Return to safe ground"]()
                return
            end
            if h.FloorMaterial ~= Enum.Material.Air and not values.Noclip and not flying and math.abs(velocity.Y) < 5 then
                safePosition = r.Position
            end
            if free then return land() end
            if values["Anti fall"] and safePosition and velocity.Y < -10 and safePosition.Y-r.Position.Y > values["Fall rescue distance"] then
                commands["Return to safe ground"]()
                return
            end
            local step = math.min(dt or 0,0.05)
            if values.Spinbot then r.CFrame = r.CFrame * CFrame.Angles(0,math.rad(values["Degrees per second"])*step,0) end
            if values["CFrame speed"] and not values.Fly and not Input:GetFocusedTextBox() then
                r.CFrame = r.CFrame + h.MoveDirection * (values["Extra studs per second"]*step)
            end
            if values["Walk on water"] and not values.Fly and not values["Air walk"] and velocity.Y <= 0 then
                if not waterParams then
                    waterParams = RaycastParams.new()
                    waterParams.FilterType = Enum.RaycastFilterType.Exclude
                    waterParams.FilterDescendantsInstances = {me.Character}
                    waterParams.IgnoreWater = false
                end
                local heightAbove = math.max(3,h.HipHeight+r.Size.Y/2)
                local hit = workspace:Raycast(r.Position+Vector3.new(0,2,0), Vector3.new(0,-heightAbove-2.2,0),waterParams)
                if hit and hit.Material == Enum.Material.Water then
                    r.AssemblyLinearVelocity = Vector3.new(velocity.X, math.clamp((hit.Position.Y+heightAbove-r.Position.Y)*18,0,20), velocity.Z)
                    return
                end
            end
            if values.Fly or values["Air walk"] then
                flying = r
                local vertical = 0
                local dir = h.MoveDirection
                if Input:GetFocusedTextBox() then
                    dir = Vector3.zero
                elseif values.Fly then
                    vertical = ((rise or Input:IsKeyDown(Enum.KeyCode.Space)) and 1 or 0)
                        - ((descend or Input:IsKeyDown(Enum.KeyCode.LeftControl)) and 1 or 0)
                end
                local rate = values.Fly and values["Fly speed"] or h.WalkSpeed
                r.AssemblyLinearVelocity = Vector3.new(dir.X,vertical,dir.Z)*rate
            else
                climb(r,h,velocity)
            end
        end)
    end
    connect(Input.JumpRequest, function()
        local h = current()
        if free or not h or h.Health <= 0 or Input:GetFocusedTextBox() then return end
        local now = os.clock()
        if h.FloorMaterial ~= Enum.Material.Air then
            lastJump = now
            if values["No jump cooldown"] then h:ChangeState(Enum.HumanoidStateType.Jumping) end
            return
        end
        if now - lastJump < 0.18 or h:GetState() ~= Enum.HumanoidStateType.Freefall then return end
        if values["Infinite jump"] or (values["Double jump"] and not extraJump) then
            extraJump, lastJump = true, now
            h:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
    local function endFree()
        if not free then return end
        free = false
        for _, prop in ipairs({"CFrame","Focus","CameraType"}) do set(oldCamera, prop, nil) end
    end
    lib:OnUnload(endFree)
    local function stopView()
        endFree()
        watching = nil
        set(camera(), "CameraSubject", nil)
        local cam = camera()
        if cam and current() and (not cam.CameraSubject or not cam.CameraSubject.Parent) then
            cam.CameraSubject = current()
        end
    end
    connect(workspace:GetPropertyChangedSignal("CurrentCamera"), function()
        endFree()
        if oldCamera then restore(oldCamera) end
        watching, oldCamera = nil, camera()
        fov()
    end)
    local fly = section(cameraTab, "Free Camera", 1)
    slider(fly, "Camera speed", 1, 150, 30)
    slider(fly, "Turn speed", 10, 300, 92)
    button(fly, "Start freecam", function()
        stopView()
        local cam = camera()
        if not cam then return end
        pitch, yaw = cam.CFrame:ToOrientation()
        set(cam, "CameraType", Enum.CameraType.Scriptable)
        free = true
    end)
    button(fly, "Stop freecam", endFree)
    toggle(view,"Third person",function(v)
        if v then
            controls["First person"]:Set(false)
            set(me,"CameraMode",Enum.CameraMode.Classic)
            controls["Min zoom"]:Set(5)
            controls["Custom Min zoom"]:Set(true)
        else
            if not values["First person"] then set(me,"CameraMode",nil) end
            controls["Custom Min zoom"]:Set(false)
        end
    end)
    local locked
    local function releaseLock()
        if not locked then return end
        if Input.MouseBehavior==Enum.MouseBehavior.LockCenter then
            Input.MouseBehavior=Enum.MouseBehavior.Default
        end
        if not (locked==current() and values.Spinbot) then set(locked,"AutoRotate",nil) end
        locked=nil
    end
    lib:OnUnload(releaseLock)
    connect(Input.WindowFocusReleased,releaseLock)
    toggle(view,"Shift lock",function(v) if not v then releaseLock() end end)
    local function shiftLock()
        local h,r,cam=current(),root(me),camera()
        if free or watching or window.IsOpen or Input:GetFocusedTextBox() or not h or h.Health<=0
            or not r or not cam or h.Sit or h.PlatformStand or values.Spinbot or values.Fly then
            return releaseLock()
        end
        if locked~=h then releaseLock() locked=h end
        Input.MouseBehavior=Enum.MouseBehavior.LockCenter
        set(h,"AutoRotate",false)
        local flat=cam.CFrame.LookVector*Vector3.new(1,0,1)
        if flat.Magnitude>0.001 then r.CFrame=CFrame.lookAt(r.Position,r.Position+flat) end
    end
    local function axis(positive, negative)
        return (Input:IsKeyDown(positive) and 1 or 0) - (Input:IsKeyDown(negative) and 1 or 0)
    end
    local function moveCamera(dt)
        local cam, key = camera(), Enum.KeyCode
        if not cam or Input:GetFocusedTextBox() then return end
        if cam.CameraType ~= Enum.CameraType.Scriptable then return endFree() end
        dt = math.min(dt, 0.1)
        local turn = math.rad(values["Turn speed"])*dt
        pitch = math.clamp(pitch + axis(key.Up,key.Down)*turn, -1.54, 1.54)
        yaw = yaw + axis(key.Left,key.Right)*turn
        local direction = Vector3.new(axis(key.D,key.A), axis(key.E,key.Q), axis(key.S,key.W))
        local frame = CFrame.new(cam.CFrame.Position) * CFrame.fromOrientation(pitch,yaw,0)
        frame = frame * CFrame.new(direction * (values["Camera speed"] * dt / math.max(1,direction.Magnitude)))
        set(cam, "CFrame", frame)
        set(cam, "Focus", frame * CFrame.new(0,0,-12))
        if current() then current():Move(Vector3.zero, false) end
    end
    button(view, "Reset camera", function()
        stopView()
        for _, name in ipairs({"Third person","Shift lock","Custom FOV","Custom Min zoom","Custom Max zoom","Custom sensitivity","Camera offset","First person"}) do
            controls[name]:Set(false)
        end
    end)
    divider(lens,"FOV presets")
    for _, preset in ipairs({{"Portrait",40},{"Standard",70},{"Wide",95}}) do
        button(lens, preset[1], function()
            controls.FOV:Set(preset[2])
            controls["Custom FOV"]:Set(true)
        end)
    end

    local light = section(sub(worldTab,"Lighting"), "Lighting and physics", 1)
    do
        local sky=section(sub(worldTab,"Sky"),"Skybox and atmosphere",1)
        local customSky,customAir,ownsSky
        local faces={"Bk","Dn","Ft","Lf","Rt","Up"}
        local ids={}
        local function restoreSky()
            if customSky then
                if ownsSky then customSky:Destroy() else restore(customSky) end
                customSky=nil
            end
        end
        lib:OnUnload(restoreSky)
        for _,side in ipairs(faces) do
            local face=({Bk="Back",Dn="Bottom",Ft="Front",Lf="Left",Rt="Right",Up="Top"})[side]
            sky:Textbox({Flag="U_Sky"..side,Placeholder=face.." Texture ID",Finished=false,Callback=function(v) ids[side]=v end})
        end
        button(sky,"Apply skybox",function()
            for _,side in ipairs(faces) do
                if not ids[side] or not ids[side]:match("^%d+$") then return notify("Enter all six texture IDs") end
            end
            restoreSky()
            local existing=Lighting:FindFirstChildOfClass("Sky")
            ownsSky=not existing
            customSky=existing or Instance.new("Sky")
            for _,side in ipairs(faces) do
                local prop="Skybox"..side
                local asset="rbxassetid://"..ids[side]
                if existing then set(customSky,prop,asset) else customSky[prop]=asset end
            end
            customSky.Parent=Lighting
        end)
        button(sky,"Restore skybox",restoreSky)
        local function air()
            if not values["Custom atmosphere"] then
                if customAir then restore(customAir) customAir:Destroy() customAir=nil end
                for _,obj in ipairs(Lighting:GetChildren()) do
                    if obj:IsA("Atmosphere") then
                        set(obj,"Haze",nil)
                        set(obj,"Density",values["No fog"] and 0 or nil)
                    end
                end
                return
            end
            local obj=Lighting:FindFirstChildOfClass("Atmosphere")
            if not obj then
                customAir=Instance.new("Atmosphere")
                customAir.Parent=Lighting
                obj=customAir
            end
            set(obj,"Density",values["No fog"] and 0 or values.Density/100)
            set(obj,"Haze",values.Haze/10)
        end
        divider(sky,"Atmosphere")
        toggle(sky,"Custom atmosphere",air)
        slider(sky,"Density",0,100,30,air)
        slider(sky,"Haze",0,100,0,air)
        lib:OnUnload(function() if customAir then customAir:Destroy() end end)
    end
    local presets = section(sub(worldTab,"Lighting"), "Lighting presets", 2)
    local transparency = section(sub(worldTab,"Sky"),"X-Ray",2)
    local function lighting() return Lighting end
    override(light, "Gravity", 0, 400, 196, function() return workspace end, "Gravity")
    divider(light,"Time and weather")
    override(light, "Time", 0, 23, 14, lighting, "ClockTime")
    override(light, "Brightness", 0, 10, 2, lighting, "Brightness")
    toggle(light, "No fog", function(v)
        set(Lighting, "FogEnd", v and 1000000 or nil)
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Atmosphere") then set(child, "Density", v and 0 or (values["Custom atmosphere"] and values.Density/100 or nil)) end
        end
    end)
    local function tint()
        local color=values["Custom ambient"] and Color3.fromHSV(values["Ambient hue"]/360,0.42,values["Ambient intensity"]/100)
            or (values["Bright ambient"] and Color3.new(1,1,1) or nil)
        set(Lighting,"Ambient",color)
        set(Lighting,"OutdoorAmbient",color)
    end
    divider(light,"Ambient light")
    toggle(light,"Bright ambient",tint)
    slider(light,"Ambient hue",0,360,195,tint)
    slider(light,"Ambient intensity",0,100,75,tint)
    toggle(light,"Custom ambient",tint)
    local effects = section(sub(worldTab,"Effects"), "Post effects", 1)
    local graphics = section(sub(worldTab,"Effects"), "Graphics", 2)
    local effectNames = {
        BloomEffect = "Disable bloom", BlurEffect = "Disable blur", SunRaysEffect = "Disable sun rays",
        DepthOfFieldEffect = "Disable depth of field", ColorCorrectionEffect = "Disable color correction",
        Clouds = "Disable clouds",
    }
    local function effect(obj)
        local flag = effectNames[obj.ClassName]
        if flag then
            if values[flag] then set(obj, "Enabled", false) else set(obj, "Enabled", nil) end
        end
    end
    local function refreshEffects()
        for _, parent in ipairs({Lighting, workspace.Terrain, camera()}) do
            for _, child in ipairs(parent:GetChildren()) do effect(child) end
        end
    end
    for _, class in ipairs({"BloomEffect","BlurEffect","SunRaysEffect","DepthOfFieldEffect","ColorCorrectionEffect","Clouds"}) do
        toggle(effects, effectNames[class], refreshEffects)
    end
    connect(Lighting.ChildAdded, effect)
    connect(workspace.Terrain.ChildAdded, effect)
    toggle(graphics, "Disable shadows", function(v)
        if v then set(Lighting, "GlobalShadows", false) else set(Lighting, "GlobalShadows", nil) end
    end)
    toggle(graphics, "Flat water", function(v)
        for _, property in ipairs({"WaterWaveSize", "WaterWaveSpeed"}) do
            set(workspace.Terrain, property, v and 0 or nil)
        end
    end)
    do
    local nearby = section(sub(worldTab,"Rendering"),"Nearby graphics",1)
    local batch
    do
        local parts,indices={},{}
        local faded={}
        local function releasePart(part)
            if not faded[part] then return end
            faded[part]=nil
            set(part,"LocalTransparencyModifier",nil)
        end
        local added,removed,cursor,nextPass=nil,nil,1,0
        local function track(obj)
            if obj:IsA("BasePart") and not obj:IsA("Terrain") and not indices[obj] then
                table.insert(parts,obj)
                indices[obj]=#parts
            end
        end
        local function forget(obj)
            local i=indices[obj]
            if not i then return end
            local tail=parts[#parts]
            parts[i],indices[tail]=tail,i
            parts[#parts],indices[obj]=nil,nil
            releasePart(obj)
        end
        local function clear()
            if added then added:Disconnect() removed:Disconnect() added,removed=nil,nil end
            for part in pairs(faded) do releasePart(part) end
            table.clear(parts)
            table.clear(indices)
        end
        local function refresh()
            cursor,nextPass=1,0
            if not (values["Local render distance"] or values["X-Ray"]) then return clear() end
            if added then return end
            added=workspace.DescendantAdded:Connect(track)
            removed=workspace.DescendantRemoving:Connect(forget)
            for _,obj in ipairs(workspace:GetDescendants()) do track(obj) end
        end
        lib:OnUnload(clear)
        toggle(transparency,"X-Ray",refresh)
        slider(transparency,"Wall transparency",10,95,65,refresh)
        slider(transparency,"X-Ray radius",10,2000,150,refresh)
        toggle(transparency,"Include moving parts",refresh)
        toggle(nearby,"Local render distance",refresh)
        slider(nearby,"Visible distance",10,2000,100,refresh)
        slider(nearby,"Parts per frame",64,2048,512)
        connect(Run.Heartbeat,function()
            if not added or os.clock()<nextPass then return end
            local cam=camera()
            if not cam then return end
            local origin=cam.CFrame.Position
            local last=math.min(#parts,cursor+values["Parts per frame"]-1)
            for i=cursor,last do
                local part=parts[i]
                local alpha
                if (part.Anchored or values["Include moving parts"]) and not (me.Character and part:IsDescendantOf(me.Character)) then
                    local model=part:FindFirstAncestorOfClass("Model")
                    if not model or not model:FindFirstChildOfClass("Humanoid") then
                        local distance=(part.Position-origin).Magnitude-part.Size.Magnitude*0.5
                        if values["Local render distance"] and distance>values["Visible distance"] then
                            alpha=1
                        elseif values["X-Ray"] and distance<=values["X-Ray radius"] then
                            alpha=values["Wall transparency"]/100
                        end
                    end
                end
                if alpha then
                    set(part,"LocalTransparencyModifier",alpha)
                    faded[part]=true
                else
                    releasePart(part)
                end
            end
            cursor=last+1
            if cursor>#parts then cursor,nextPass=1,os.clock()+0.15 end
        end)
    end
    local layers={Texture="Textures",Decal="Decals",Beam="Beams",Trail="Trails",ParticleEmitter="Particles"}
    local tracked,params,elapsedScan={},nil,0
    local function restoreNearby()
        batch=nil
        for obj,prop in pairs(tracked) do set(obj,prop,nil) end
        table.clear(tracked)
        elapsedScan=1
    end
    divider(nearby,"Surface and particle effects")
    for _,key in ipairs({"Textures","Decals","Beams","Trails","Particles"}) do
        toggle(nearby,"Disable "..key,restoreNearby)
    end
    toggle(nearby,"Disable reflections",restoreNearby)
    slider(nearby,"Effect radius",20,250,100,restoreNearby)
    local function startScan()
        local needsChildren = false
        for _,key in pairs(layers) do needsChildren=needsChildren or values["Disable "..key] end
        local enabled = needsChildren or values["Disable reflections"]
        local r = enabled and root(me)
        if not r then
            if next(tracked) then restoreNearby() end
            return
        end
        if not params then
            params=OverlapParams.new()
            params.MaxParts=192
            params.FilterType=Enum.RaycastFilterType.Exclude
        end
        params.FilterDescendantsInstances={me.Character}
        local radius=values["Effect radius"]
        return {parts=workspace:GetPartBoundsInRadius(r.Position,radius,params), origin=r.Position,
            character=me.Character, seen={}, cursor=1, needsChildren=needsChildren}
    end
    local function disable(obj)
            local flag=layers[obj.ClassName]
            if flag and values["Disable "..flag] then
                local prop=(flag=="Textures" or flag=="Decals") and "Transparency" or "Enabled"
                if prop=="Transparency" then set(obj,prop,1) else set(obj,prop,false) end
                tracked[obj]=prop
                batch.seen[obj]=true
            end
    end
    connect(Run.Heartbeat,function(dt)
        elapsedScan+=dt
        if batch and batch.character~=me.Character then batch=nil end
        if not batch then
            if elapsedScan<1 then return end
            elapsedScan=0
            batch=startScan()
            if not batch then return end
        end
        local last=math.min(batch.cursor+11,#batch.parts)
        for index=batch.cursor,last do
            local part=batch.parts[index]
            if not part.Parent then continue end
            if (part.Position-batch.origin).Magnitude>values["Effect radius"] then continue end
            if values["Disable reflections"] then
                set(part,"Reflectance",0)
                batch.seen[part],tracked[part]=true,"Reflectance"
            end
            if not batch.needsChildren then continue end
            for i,child in ipairs(part:GetChildren()) do
                if i>24 then break end
                disable(child)
                if child:IsA("Attachment") then
                    for j,effect in ipairs(child:GetChildren()) do
                        if j>12 then break end
                        disable(effect)
                    end
                end
            end
        end
        batch.cursor=last+1
        if last<#batch.parts then return end
        for obj,prop in pairs(tracked) do
            if not batch.seen[obj] then set(obj,prop,nil) tracked[obj]=nil end
        end
        batch=nil
    end)
    local function graphicsMode(v)
        if not v then controls["Local render distance"]:Set(false) controls["X-Ray"]:Set(false) end
        for _,key in pairs(layers) do controls["Disable "..key]:Set(v) end
        controls["Disable reflections"]:Set(v)
        for _, name in pairs(effectNames) do controls[name]:Set(v) end
        controls["Disable shadows"]:Set(v)
        controls["Flat water"]:Set(v)
    end
    divider(graphics,"Quality presets")
    button(graphics, "Low graphics", function() graphicsMode(true) end)
    button(graphics, "Restore graphics", function() graphicsMode(false) end)
    end
    local monitors = section(sub(worldTab,"Rendering"), "Memory and frame rate", 2)
    local memory = monitors:Label("Memory · waiting")
    if type(getfpscap) == "function" and type(setfpscap) == "function" then
        local previousCap, applied
        local function cap()
            local ok, limit = pcall(getfpscap)
            if not ok or type(limit) ~= "number" then return notify("Could not read frame limit") end
            if values["Limit FPS"] and active then
                if limit ~= applied then previousCap = limit end
                if pcall(setfpscap, values["FPS limit"]) then applied = values["FPS limit"]
                else notify("Could not set frame limit") end
            elseif applied then
                if limit == applied then pcall(setfpscap, previousCap) end
                previousCap, applied = nil, nil
            end
        end
        slider(monitors, "FPS limit", 20, 360, 60, cap)
        toggle(monitors, "Limit FPS", cap)
        lib:OnUnload(function() values["Limit FPS"] = false cap() end)
    else
        monitors:Label("FPS limit unavailable")
    end
    local movable={}
    for _, preset in ipairs({{"Day",14,2},{"Sunset",18,2},{"Night",1,1},{"Fullbright",12,4},{"Cinematic",17,3,37,18},{"Realistic",13,3,28,4},{"Vintage",16,2,45,24}}) do
        button(presets, preset[1], function()
            controls.Time:Set(preset[2])
            controls.Brightness:Set(preset[3])
            controls["Custom Time"]:Set(true)
            controls["Custom Brightness"]:Set(true)
            controls["Bright ambient"]:Set(preset[1] == "Fullbright")
            controls["No fog"]:Set(preset[1] == "Fullbright")
            controls["Custom atmosphere"]:Set(preset[4]~=nil)
            if preset[4] then controls.Density:Set(preset[4]) controls.Haze:Set(preset[5]) end
        end)
    end
    button(presets, "Restore lighting", function()
        controls["Custom ambient"]:Set(false)
        commands["Restore skybox"]()
        controls["Custom atmosphere"]:Set(false)
        for _, key in ipairs({"Custom Time","Custom Brightness","Bright ambient","No fog","Custom Gravity"}) do
            controls[key]:Set(false)
        end
    end)

    local list = section(sub(serverTab,"Players"), "Player actions", 1)
    local details = section(sub(serverTab,"Players"), "Player details", 2)
    local selected, avatarIds = me.Name, {}
    local function names()
        local result = {}
        table.clear(avatarIds)
        for _, p in ipairs(Players:GetPlayers()) do
            table.insert(result, p.Name)
            avatarIds[p.Name]=p.UserId
        end
        table.sort(result)
        return result
    end
    local picker = list:Dropdown({Name = "Player", Flag = "U_Player", Items = names(), Default = selected, AvatarUserIds=avatarIds,
        Search = true, Callback = function(v) selected = v end})
    local function target()
        local p = selected and Players:FindFirstChild(selected)
        if p and p:IsA("Player") then return p end
    end
    local refreshPending=false
    local function refreshList()
        refreshPending=false
        if not active then return end
        local name = target() and selected or me.Name
        picker:Refresh(names())
        picker:Set(name)
    end
    local function queueRefresh()
        if not refreshPending then
            refreshPending=true
            task.defer(refreshList)
        end
    end
    local info = details:Label("Select a player")
    local health = details:Label("")
    local team = details:Label("")
    divider(list,"Spectate")
    button(list, "Spectate", function()
        local p = target()
        local h = humanoid(p)
        if not h or not camera() then return notify("Character unavailable") end
        endFree()
        set(camera(), "CameraSubject", h)
        watching = p
    end)
    button(list, "Stop spectating", stopView)
    button(list, "Random player", function()
        local all = names()
        local index = table.find(all,me.Name)
        if index then table.remove(all,index) end
        if #all == 0 then return notify("No other players here") end
        picker:Set(all[math.random(#all)])
    end)
    divider(details,"Copy player info")
    button(details, "Copy username", function() copy(target().Name) end)
    button(details, "Copy User ID", function() copy(target().UserId) end)
    button(details, "Copy profile link", function() copy("https://www.roblox.com/users/" .. target().UserId .. "/profile") end)
    local checkFriend
    local activity=section(sub(serverTab,"Players"),"Player activity",2)
    toggle(activity,"Join notifications")
    toggle(activity,"Leave notifications")
    toggle(activity, "Friend notifications",function(v)
        if v then for _,p in ipairs(Players:GetPlayers()) do checkFriend(p,false) end end
    end)
    local friends = setmetatable({}, {__mode="k"})
    local friendQueue,friendRunning={},false
    checkFriend = function(p, joined)
        if p == me or friends[p] ~= nil then return end
        friends[p] = false
        table.insert(friendQueue,{player=p,joined=joined})
        if friendRunning then return end
        friendRunning=true
        task.spawn(function()
            while active and #friendQueue>0 do
                local job=table.remove(friendQueue)
                local player=job.player
                if player.Parent==Players and (values["Friends color"] or values["Friend notifications"]) then
                    local ok,yes=pcall(function() return me:IsFriendsWith(player.UserId) end)
                    if not active then break end
                    if ok and player.Parent==Players then
                        friends[player]=yes
                        if yes and job.joined and values["Friend notifications"] then notify("Friend joined · "..player.Name, "Players") end
                    elseif not ok then
                        task.delay(30,function() if active then friends[player]=nil end end)
                    end
                    if #friendQueue>0 then task.wait(0.1) end
                else
                    friends[player]=nil
                end
            end
            friendRunning=false
        end)
    end
    divider(activity,"Recent events")
    local recent = activity:Label("No joins or leaves yet")
    local events = {}
    local function record(p, action)
        local event = os.date("%H:%M:%S") .. " " .. p.Name .. " " .. action
        table.insert(events, event)
        if #events > 30 then table.remove(events,1) end
        recent:SetText(event)
    end
    button(activity, "Copy activity", function() copy(table.concat(events,"\n")) end)
    button(activity, "Clear activity", function() table.clear(events) recent:SetText("No joins or leaves yet") end)
    local studio={tab=sub(visualTab,"Studio"),offsets=layoutSettings()}
    studio.preview=section(studio.tab,"Live preview",2)
    studio.styles=section(studio.tab,"ESP themes",1)
    studio.layout=section(studio.tab,"Preview layout",1)
    local tags = section(sub(visualTab,"Players"),"Nameplates",1)
    local filters = section(sub(visualTab,"Players"),"Visibility",2)
    local labels = {}
    local geometry = section(sub(visualTab,"Drawing"),"Boxes and skeletons",1)
    local linesPanel = section(sub(visualTab,"Drawing"),"Radar and indicators",2)
    local visibility=tags:Label("Player overlays off")
    slider(geometry,"Geometry limit",1,128,24)
    local hideBoards=false
    local boxMode, tracerOrigin = "Off","Bottom"
    controls.Box=geometry:Dropdown({Name="Box Style",Flag="U_Box",Items={"Off","Box","Corners","3D"},Default="Off",
        Callback=function(v) boxMode=v end})
    toggle(geometry,"Skeleton")
    toggle(geometry,"Gradient Box Fill")
    slider(geometry,"Gradient Opacity",5,65,26,nil,nil,"%")
    divider(geometry,"Motion")
    toggle(geometry,"Ghost Trails")
    slider(geometry,"Trail Lifetime",3,16,7,nil,"Trail Lifetime (0.1 s)")
    toggle(linesPanel,"Player radar")
    toggle(linesPanel,"Radar Avatars")
    slider(linesPanel,"Radar range",30,1000,180)
    slider(linesPanel,"Radar size",100,240,164)
    divider(linesPanel,"Indicators")
    toggle(linesPanel,"Sound ESP")
    toggle(linesPanel,"Offscreen arrows")
    toggle(linesPanel,"Tracers")
    linesPanel:Dropdown({Name="Tracer Origin",Flag="U_Origin",Items={"Bottom","Center","Top"},Default="Bottom",
        Callback=function(v) tracerOrigin=v end})
    divider(geometry,"Line style")
    slider(geometry,"Thickness",1,5,2)
    slider(geometry,"Line transparency",0,95,10)
    local function needsText()
        return values["Player labels"] or values["Display names"] or values["Health text"]
            or values["Distance text"] or values["Team name"] or values["Equipped tool"] or values["Headshot Nameplates"]
    end
    local function needsDrawing()
        return boxMode~="Off" or values.Skeleton or values.Tracers
            or values["Offscreen arrows"] or values["Player radar"]
            or values["Gradient Box Fill"] or values["Ghost Trails"] or values["Sound ESP"] or values["Radar Avatars"]
    end
    local function clearLines(item)
        clearEffects(item)
        if item.box then item.box:Destroy() item.box=nil end
        if item.icon then item.icon:Destroy() item.icon=nil end
        if item.lines then
            for _, line in ipairs(item.lines) do line:Destroy() end
            item.lines=nil
        end
    end
    local function removeLabel(p)
        if labels[p] then
            clearLines(labels[p])
            if labels[p].highlight then labels[p].highlight:Destroy() end
            labels[p].board:Destroy()
            labels[p] = nil
        end
    end
    local function clearLabels()
        for p in pairs(labels) do removeLabel(p) end
    end
    lib:OnUnload(clearLabels)
    local tint=Color3.fromRGB(117,216,255)
    local palette={Ice=tint,Mint=Color3.fromRGB(103,242,191),Rose=Color3.fromRGB(255,131,164),
        Amber=Color3.fromRGB(255,204,115),White=Color3.fromRGB(244,247,255)}
    slider(filters, "Label range", 20, 3000, 600)
    toggle(filters, "Hide teammates")
    divider(filters,"Colors")
    toggle(filters,"Visibility Colors")
    studio.accent=filters:Dropdown({Name="Marker Color",Flag="U_ESPAccent",Items={"Ice","Mint","Rose","Amber","White"},Default="Ice",
        Callback=function(v) tint=palette[v] or palette.Ice end})
    button(tags,"Enable compact ESP",function()
        studio.apply("Samuraa1")
    end)
    button(tags,"Hide player ESP",function()
        for _,name in ipairs({"Player labels","Display names","Distance text","Health text","Team name","Equipped tool",
            "Gradient Box Fill","Headshot Nameplates","Ghost Trails","Radar Avatars","Sound ESP",
            "Health bar","Chams","Character outline","Skeleton","Tracers","Offscreen arrows","Player radar"}) do
            controls[name]:Set(false)
        end
        controls.Box:Set("Off")
    end)
    divider(tags,"Nameplate details")
    toggle(tags,"Player labels")
    toggle(tags,"Headshot Nameplates")
    for _,name in ipairs({"Display names","Distance text","Equipped tool","Team name"}) do toggle(tags,name) end
    divider(tags,"Health")
    toggle(tags,"Health text")
    toggle(tags,"Health bar")
    toggle(tags,"Animated Health")
    toggle(tags,"Damage Ghost Bar")
    toggle(filters,"Team colors")
    toggle(filters,"Friends color")
    divider(filters,"Character highlight")
    toggle(filters,"Character outline")
    toggle(filters, "Chams")
    slider(filters, "Fill transparency",0,100,65)
    local labelFont = "Gotham"
    divider(tags,"Typography")
    toggle(tags,"Label outline")
    tags:Dropdown({Name="Font", Flag="U_TagFont", Items={"Code","Gotham","GothamBold","SourceSans"}, Default="Gotham",
        Callback=function(v) labelFont=v end})
    slider(tags, "Label size", 10, 22, 14)
    slider(tags,"Nameplate opacity",0,100,88)
    do
        local themes={
            Samuraa1={accent="Ice",box="Corners",opacity=26,face=true,hp=true,dist=true,outline=true},
            Minimal={accent="White",box="Off",opacity=0},
            Frost={accent="Mint",box="Box",opacity=17,face=true,dist=true},
            Neon={accent="Rose",box="3D",opacity=32,hp=true,outline=true,trails=true},
            Tactical={accent="Amber",box="Corners",opacity=0,hp=true,dist=true,tool=true,bones=true},
        }
        function studio.apply(name)
            local preset=themes[name]
            studio.accent:Set(preset.accent)
            controls.Box:Set(preset.box)
            local options={
                ["Player labels"]=true,["Health bar"]=true,["Animated Health"]=true,
                ["Damage Ghost Bar"]=name~="Minimal",["Headshot Nameplates"]=preset.face or false,
                ["Health text"]=preset.hp or false,["Distance text"]=preset.dist or false,
                ["Equipped tool"]=preset.tool or false,["Team name"]=false,["Team colors"]=false,
                ["Visibility Colors"]=false,["Friends color"]=false,["Gradient Box Fill"]=preset.opacity>0,
                ["Character outline"]=preset.outline or false,Chams=false,Skeleton=preset.bones or false,
                ["Ghost Trails"]=preset.trails or false,Thickness=name=="Minimal" and 1 or 2,
                ["Nameplate opacity"]=name=="Minimal" and 65 or 88,["Line transparency"]=10,
                ["Label size"]=name=="Minimal" and 12 or 14,
            }
            if preset.opacity>0 then options["Gradient Opacity"]=preset.opacity end
            for key,value in pairs(options) do controls[key]:Set(value) end
        end
        for _,name in ipairs({"Samuraa1","Minimal","Frost","Neon","Tactical"}) do
            button(studio.styles,name.." Theme",function() studio.apply(name) end)
        end
        studio.layout:Label("Drag Name, HP, Distance or Details")
        studio.layout:Label("Sample Shown When ESP Is Off")
        button(studio.layout,"Reset Label Positions",function()
            for key in pairs(studio.offsets) do lib.SetFlags["U_VisualOffset"..key]({0,0}) end
        end)
    end
    local function boardVisible()
        return not hideBoards and (needsText() or values["Health bar"])
    end
    local function updateLabel(p,origin,sample)
        local r=sample and sample.root or root(p)
        local demo=sample and sample.demo
        local h=sample and sample.health or humanoid(p)
        if not r or not h or h.Health<=0 or (not sample and values["Hide teammates"] and me.Team and me.Team==p.Team) then
            return removeLabel(p)
        end
        local range=sample and 48 or (origin-r.Position).Magnitude
        if range>values["Label range"] and not sample then return removeLabel(p) end
        local item=sample and sample.item or labels[p]
        if item and item.character~=p.Character then removeLabel(p) item=nil end
        if not item then
            local board=Instance.new(sample and "Frame" or "BillboardGui")
            board.Name = "UniversalName"
            board.Size=UDim2.fromOffset(500,420)
            if sample then
                board.BackgroundTransparency=1
                board.AnchorPoint=Vector2.new(0.5,0.5)
                board.Position=UDim2.new(0.5,0,0,88)
                board.ZIndex=sample.canvas.ZIndex
            else
                board.StudsOffsetWorldSpace=Vector3.new(0,3.35,0)
                board.AlwaysOnTop=true
                board.LightInfluence=0
                board.ResetOnSpawn=false
            end
            local plate=Instance.new("Frame")
            plate.AnchorPoint=Vector2.new(0.5,1)
            plate.Position=UDim2.new(0.5,0,0.5,-13)
            plate.Parent=board
            skin(plate,7)
            plate.BackgroundColor3=Color3.fromRGB(25,30,44)
            shade(plate)
            local stripe=chip(plate,3,14,tint,2)
            stripe.Position=UDim2.new(0,8,0.5,0)
            local function textRow()
                local row=Instance.new("TextLabel")
                row.BackgroundTransparency=1
                row.TextTruncate=Enum.TextTruncate.AtEnd
                row.Text=""
                row.Parent=plate
                return row
            end
            local caption,detail=textRow(),textRow()
            caption.TextXAlignment=Enum.TextXAlignment.Left
            detail.TextXAlignment=Enum.TextXAlignment.Left
            local distanceLabel=textRow()
            distanceLabel.Font=Enum.Font.GothamMedium
            distanceLabel.TextXAlignment=Enum.TextXAlignment.Right
            detail.TextColor3=Color3.fromRGB(212,222,238)
            detail.Font=Enum.Font.Gotham
            local bar=Instance.new("Frame")
            bar.AnchorPoint=Vector2.new(0.5,0)
            bar.BackgroundColor3=Color3.fromRGB(49,54,67)
            bar.BorderSizePixel=0
            bar.Parent=board
            local damage=Instance.new("Frame")
            damage.BackgroundColor3=Color3.fromRGB(255,176,112)
            damage.BorderSizePixel=0
            damage.Parent=bar
            local fill=Instance.new("Frame")
            fill.BorderSizePixel=0
            fill.Parent=bar
            for _,frame in ipairs({bar,damage,fill}) do
                local rounded=Instance.new("UICorner")
                rounded.CornerRadius=UDim.new(0,2)
                rounded.Parent=frame
            end
            board.Parent=sample and sample.canvas or gui
            item={stripe=stripe,distance=distanceLabel,board=board,plate=plate,caption=caption,detail=detail,bar=bar,
                fill=fill,damage=damage,character=p.Character}
            if sample then sample.item=item else labels[p]=item end
        end
        item.range = range
        if sample then item.board.Visible=sample.demo or boardVisible()
        else
            item.board.Enabled=boardVisible()
            item.board.Adornee=r
            item.board.MaxDistance=math.huge
        end
        local name=values["Display names"] and p.DisplayName or p.Name
        local details={}
        if demo or values["Health text"] then table.insert(details,math.ceil(h.Health).." HP") end
        if values["Team name"] and p.Team then table.insert(details,p.Team.Name) end
        local tool=values["Equipped tool"] and p.Character:FindFirstChildOfClass("Tool")
        if tool then table.insert(details,tool.Name)
        elseif sample and values["Equipped tool"] then table.insert(details,"Sword") end
        local showFace=(demo or values["Headshot Nameplates"]) and not lib.Anonymous
        local showName=demo or values["Player labels"] or values["Display names"] or values["Headshot Nameplates"]
        local secondary=table.concat(details,"  ·  ")
        if not showName then name,secondary=secondary,"" end
        local distanceText=(demo or values["Distance text"]) and (math.floor(range).." st") or ""
        if name=="" then name,distanceText=distanceText,"" end
        item.plate.Visible=(demo or needsText()) and name~=""
        local size=values["Label size"]
        local extra=secondary~="" and size+3 or 0
        local height=size+12+extra
        local font=Enum.Font[labelFont]
        local distanceWidth=distanceText~="" and size*4 or 0
        local inset=showFace and size+36 or 16
        if item.inset~=inset or item.name~=name or item.secondary~=secondary or item.size~=size or item.font~=font or item.reserve~=distanceWidth then
            item.inset=inset
            if showFace and not item.face then item.face=portrait(item.plate,p.UserId,24) end
            if item.face then
                item.face.Visible=showFace
                item.face.Position=UDim2.new(0,inset/2+3,0.5,0)
                item.face.Size=UDim2.fromOffset(size+6,size+6)
            end
            item.name,item.secondary,item.size,item.font,item.reserve=name,secondary,size,font,distanceWidth
            item.caption.Text=name
            item.caption.TextSize=size
            item.caption.Font=font==Enum.Font.Gotham and Enum.Font.GothamBold or font
            item.caption.Position=UDim2.fromOffset(inset,4)
            item.caption.Size=UDim2.new(1,-inset-10-distanceWidth,0,size+4)
            item.distance.Size=UDim2.fromOffset(distanceWidth,size+4)
            item.distance.TextSize=math.max(10,size-2)
            item.detail.Visible=extra>0
            item.detail.Text=secondary
            item.detail.TextSize=math.max(10,size-2)
            item.detail.Size=UDim2.new(1,-inset-10,0,extra)
            local measure=game:GetService("TextService")
            local bounds=Vector2.new(4096,80)
            local width=measure:GetTextSize(name,size,item.caption.Font,bounds).X+distanceWidth
            if extra>0 then width=math.max(width,measure:GetTextSize(secondary,item.detail.TextSize,item.detail.Font,bounds).X) end
            item.width=math.clamp(math.ceil(width)+inset+16,86,290)
            item.plate.Size=UDim2.fromOffset(item.width,height)
            item.stripe.Size=UDim2.fromOffset(3,height-12)
        end
        item.distance.Text=distanceText
        item.plate.BackgroundTransparency=1-values["Nameplate opacity"]/100
        item.color=values["Team colors"] and p.Team and p.TeamColor.Color or tint
        if not sample and values["Friends color"] then
            checkFriend(p,false)
            if friends[p] then item.color = Color3.fromRGB(105,255,181) end
        end
        if values["Visibility Colors"] and item.occluded~=nil then
            item.color=item.occluded and Color3.fromRGB(255,121,149) or Color3.fromRGB(95,245,196)
        end
        if item.face then item.face.UIStroke.Color=item.color end
        applyOffsets(item,studio.offsets)
        item.stripe.BackgroundColor3=item.color
        item.distance.TextColor3=item.color
        item.caption.TextColor3=Color3.fromRGB(247,249,255)
        item.caption.TextStrokeTransparency = values["Label outline"] and 0 or 1
        item.bar.Visible = demo or values["Health bar"]
        if item.bar.Visible then
            local ratio=math.clamp(h.Health/math.max(h.MaxHealth,1),0,1)
            item.bar.Size=UDim2.fromOffset(item.plate.Visible and item.width-6 or 86,4)
            healthFill(item,ratio,demo or values["Animated Health"],demo or values["Damage Ghost Bar"])
        end
        if sample then return end
        if values["Character outline"] or values.Chams then
            if not item.highlight then
                local outline = Instance.new("Highlight")
                outline.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                outline.FillTransparency = 1
                outline.Parent = p.Character
                item.highlight = outline
            end
            if item.highlight.Parent~=p.Character then
                item.highlight:Destroy()
                item.highlight=nil
                return
            end
            item.highlight.Adornee = p.Character
            item.highlight.Enabled = overlay.Enabled
            item.highlight.FillColor = item.color
            item.highlight.FillTransparency = values.Chams and values["Fill transparency"]/100 or 1
            item.highlight.OutlineTransparency = values["Character outline"] and 0 or 1
            item.highlight.OutlineColor = item.color
        elseif item.highlight then
            item.highlight:Destroy()
            item.highlight = nil
        end
    end
    local drawQueue={}
    local function byRange(a,b) return labels[a].range<labels[b].range end
    local lastStatus
    local function updateLabels(r)
        table.clear(drawQueue)
        local enabled=needsDrawing() or needsText() or values["Health bar"] or values.Chams or values["Character outline"]
        if not enabled or not r then
            if next(labels) then clearLabels() end
            local message=enabled and "Waiting for character" or "Player overlays off"
            if lastStatus~=message then visibility:SetText(message) lastStatus=message end
            return
        end
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= me then
                updateLabel(p, r.Position)
                if labels[p] then table.insert(drawQueue,p) end
            end
        end
        if #drawQueue>1 then table.sort(drawQueue,byRange) end
        if values["Visibility Colors"] and me.Character then
            local cam=camera()
            for _=1,math.min(8,#drawQueue) do
                studio.cursor=(studio.cursor or 0)%#drawQueue+1
                local p=drawQueue[studio.cursor]
                local part=root(p)
                if cam and part and p.Character then
                    labels[p].occluded=#cam:GetPartsObscuringTarget({part.Position},{me.Character,p.Character})>0
                end
            end
        end
        if lastStatus~=#drawQueue then
            lastStatus=#drawQueue
            visibility:SetText(lastStatus==0 and "No other players in range" or (lastStatus.." players in range"))
        end
    end
    do
        local radar=Instance.new("Frame")
        movable.Radar=radar
        radar.Size=UDim2.fromOffset(152,152)
        radar.Position=UDim2.new(1,-164,1,-164)
        radar.BackgroundColor3=Color3.fromRGB(15,19,29)
        radar.BackgroundTransparency=0.15
        radar.BorderSizePixel=0
        radar.Visible=false
        radar.Parent=overlay
        skin(radar,76)
        local radarScale=Instance.new("UIScale")
        radarScale.Parent=radar
        shade(radar)
        for _,diameter in ipairs({48,94,136}) do
            local ring=chip(radar,diameter,diameter,tint,76)
            ring.Position=UDim2.fromScale(0.5,0.5)
            ring.BackgroundTransparency=1
            local stroke=Instance.new("UIStroke")
            stroke.Color=Color3.fromRGB(153,187,223)
            stroke.Transparency=0.78
            stroke.Parent=ring
        end
        for i=0,35 do
            local angle=math.rad(10*i)
            local tick=chip(radar,1,i%9==0 and 8 or 3,Color3.fromRGB(156,188,219))
            tick.Position=UDim2.fromOffset(76+math.sin(angle)*71,76-math.cos(angle)*71)
            tick.Rotation=i*10
            tick.BackgroundTransparency=i%9==0 and 0.1 or 0.48
        end
        for i=1,2 do
            local axis=Instance.new("Frame")
            axis.AnchorPoint=Vector2.new(0.5,0.5)
            axis.Position=UDim2.fromScale(0.5,0.5)
            axis.Size=UDim2.fromOffset(144,1)
            axis.Rotation=(i-1)*90
            axis.BorderSizePixel=0
            axis.BackgroundColor3=Color3.fromRGB(58,62,78)
            axis.Parent=radar
        end
        local center=Instance.new("TextLabel")
        center.Size=UDim2.fromScale(1,1)
        center.BackgroundTransparency=1
        center.Text="▲"
        center.TextColor3=Color3.fromRGB(240,245,255)
        center.TextSize=15
        center.ZIndex=4
        center.Parent=radar
        local corners={{-2,-3,-1},{2,-3,-1},{2,3,-1},{-2,3,-1},{-2,-3,1},{2,-3,1},{2,3,1},{-2,3,1}}
        local bones={
            {"Head","UpperTorso","LowerTorso"},{"LeftHand","LeftLowerArm","LeftUpperArm","UpperTorso","RightUpperArm","RightLowerArm","RightHand"},
            {"LeftFoot","LeftLowerLeg","LeftUpperLeg","LowerTorso","RightUpperLeg","RightLowerLeg","RightFoot"},
            {"Head","Torso"},{"Left Arm","Torso","Right Arm"},{"Left Leg","Torso","Right Leg"},
        }
        local radarOrigin,radarForward
        local function draw(p,item,cam,sample,rank)
            local r=sample and sample.root or root(p)
            local parentLayer=sample and sample.canvas or overlay
            local demo=sample and sample.demo
            local mode=demo and "Corners" or boxMode
            if not r then return clearLines(item) end
            local size=cam.ViewportSize
            local color=item.color
            local count=0
            local lines=item.lines or {}
            item.lines=lines
            local function segment(a,b,width,parent)
                if not a or not b then return end
                count=count+1
                local line=lines[count]
                if not line then
                    line=Instance.new("Frame")
                    line.AnchorPoint=Vector2.new(0.5,0.5)
                    line.BorderSizePixel=0
                    local cap=Instance.new("UICorner")
                    cap.CornerRadius=UDim.new(1,0)
                    cap.Parent=line
                    local edge=Instance.new("UIStroke")
                    edge.Color=Color3.fromRGB(8,12,22)
                    edge.Transparency=0.52
                    edge.Thickness=1
                    edge.Parent=line
                    lines[count]=line
                end
                local v=b-a
                line.ZIndex=parent and 3 or 2
                line.Parent=parent or parentLayer
                line.Size=UDim2.fromOffset(math.max(v.Magnitude,1),width or values.Thickness)
                line.Position=UDim2.fromOffset((a.X+b.X)/2,(a.Y+b.Y)/2)
                line.Rotation=math.deg(math.atan2(v.Y,v.X))
                line.BackgroundColor3=color
                line.BackgroundTransparency=values["Line transparency"]/100
                line.UIStroke.Transparency=0.52+line.BackgroundTransparency*0.48
                line.Visible=true
            end
            local function project(pos)
                local v=cam:WorldToViewportPoint(pos)
                if v.Z>0.1 then return Vector2.new(v.X,v.Y) end
            end
            local useIcon=not sample and radar.Visible and radarOrigin and values["Radar Avatars"] and not lib.Anonymous
            if item.icon and not useIcon then item.icon.Visible=false end
            if not sample and radar.Visible and radarOrigin then
                local delta=r.Position-radarOrigin
                local f=radarForward
                local v=Vector2.new(-delta.X*f.Z+delta.Z*f.X,-delta.X*f.X-delta.Z*f.Z)
                local dot=Vector2.new(76,76)+v*(65/math.max(v.Magnitude,values["Radar range"]))
                if useIcon then
                    if not item.icon then
                        item.icon=portrait(radar,p.UserId,15)
                        item.icon.ZIndex=3
                    end
                    item.icon.Position=UDim2.fromOffset(dot.X,dot.Y)
                    item.icon.UIStroke.Color=color
                    item.icon.Visible=true
                else
                    segment(dot-Vector2.new(3,0),dot+Vector2.new(3,0),6,radar)
                end
            end
            local at,onScreen=cam:WorldToViewportPoint(r.Position)
            local pos=Vector2.new(at.X,at.Y)
            if not sample then
                local audio=values["Sound ESP"] and rank<=12
                local trail=values["Ghost Trails"] and rank<=6
                if (not audio and item.audios) or (not trail and item.ghosts) then clearEffects(item) end
                if audio then
                    listen(item,p.Character)
                    pulseSound(item,onScreen and pos or nil,os.clock())
                end
                if trail then ghosts(item,p.Character,r.Position,cam,os.clock(),values["Trail Lifetime"]/10) end
            end
            local h
            if onScreen and at.Z>0.1 and (values["Gradient Box Fill"] or demo or mode~="Off") then
                h=math.clamp(1.5*size.Y/(at.Z*math.tan(math.rad(cam.FieldOfView)/2)),4,math.max(4,size.Y))
            end
            if h and (values["Gradient Box Fill"] or demo) then
                gradientBox(item,parentLayer,pos,h*0.63,h,values["Gradient Opacity"])
            elseif item.box then item.box.Visible=false end
            if not onScreen and values["Offscreen arrows"] then
                local relative=cam.CFrame:PointToObjectSpace(r.Position)
                local v=Vector2.new(relative.X,-relative.Y)
                local n=v.Magnitude>0.01 and v.Unit or Vector2.new(0,1)
                local safe=size/2-Vector2.new(32,48)
                local tip=size/2+n*math.max(0,math.min(safe.X/math.max(0.001,math.abs(n.X)),safe.Y/math.max(0.001,math.abs(n.Y))))
                local side=Vector2.new(-n.Y,n.X)*6
                segment(tip,tip-n*11+side,3)
                segment(tip,tip-n*11-side,3)
                segment(tip-n*12,tip-n*15,3)
            elseif onScreen then
                if values.Tracers then
                    local y=tracerOrigin=="Bottom" and size.Y or tracerOrigin=="Top" and 0 or size.Y/2
                    segment(Vector2.new(size.X/2,y),pos)
                end
                local char=p.Character
                if values.Skeleton then
                    for _,chain in ipairs(bones) do
                        local last
                        for _,name in ipairs(chain) do
                            local part=char:FindFirstChild(name)
                            local point=part and part:IsA("BasePart") and project(part.Position)
                            segment(last,point)
                            last=point
                        end
                    end
                end
                if mode=="3D" then
                    local pts={}
                    for i,c in ipairs(corners) do pts[i]=project(r.CFrame*Vector3.new(c[1],c[2],c[3])) end
                    for i=1,4 do
                        local j=i%4+1
                        segment(pts[i],pts[j])
                        segment(pts[i+4],pts[j+4])
                        segment(pts[i],pts[i+4])
                    end
                elseif mode~="Off" and h then
                    local w=h*0.63
                    local x,y=math.round(pos.X),math.round(pos.Y)
                    local length=math.min(w*0.65,18)
                    for _,sign in ipairs({-1,1}) do
                        if mode=="Corners" then
                            for _,side in ipairs({-1,1}) do
                                local corner=Vector2.new(x+sign*w,y+side*h)
                                segment(corner,corner-Vector2.new(sign*length,0))
                                segment(corner,corner-Vector2.new(0,side*length))
                            end
                        else
                            segment(Vector2.new(x-w,y+sign*h),Vector2.new(x+w,y+sign*h))
                            segment(Vector2.new(x+sign*w,y-h),Vector2.new(x+sign*w,y+h))
                        end
                    end
                end
            end
            for i=count+1,#lines do lines[i].Visible=false end
        end
        buildStudio(studio.preview,studio.offsets,function(sample)
            sample.demo=not (needsText() or values["Health bar"] or boxMode~="Off" or values.Skeleton or values["Gradient Box Fill"])
            updateLabel(sample.player,Vector3.zero,sample)
            draw(sample.player,sample.item,sample.cam,sample,1)
            return sample.item.color
        end,function()
            return active and window.IsOpen and visualTab.Active and (studio.tab==visualTab or visualTab.ActiveSubTab==studio.tab)
        end)
        local elapsedDraw=0
        local drawn=false
        connect(Run.RenderStepped,function(dt)
            elapsedDraw=elapsedDraw+dt
            if elapsedDraw<1/60 and dt<1/65 then return end
            elapsedDraw=dt<1/65 and elapsedDraw%(1/60) or 0
            radar.Visible=values["Player radar"] or values["Radar Avatars"]
            local cam=camera()
            local enabled=needsDrawing()
            if not enabled or not cam then
                if drawn then
                    for _,item in pairs(labels) do clearLines(item) end
                    drawn=false
                end
                return
            end
            drawn=true
            if radar.Visible then
                radarScale.Scale=values["Radar size"]/152
                local origin=root(me)
                radarOrigin=origin and origin.Position
                local forward=cam.CFrame.LookVector*Vector3.new(1,0,1)
                radarForward=forward.Magnitude>0.001 and forward.Unit or radarForward or Vector3.new(0,0,-1)
            end
            for i,p in ipairs(drawQueue) do
                local item=labels[p]
                if item then
                    if i<=values["Geometry limit"] then draw(p,item,cam,nil,i) elseif item.lines then clearLines(item) end
                end
            end
        end)
    end
    connect(Players.PlayerAdded, function(p)
        record(p, "joined")
        if values["Friend notifications"] then checkFriend(p,true) end
        if values["Join notifications"] then notify(p.Name .. " joined", "Players") end
        queueRefresh()
    end)
    connect(Players.PlayerRemoving, function(p)
        record(p, "left")
        if values["Friend notifications"] and friends[p] then notify("Friend left · " .. p.Name, "Players") end
        removeLabel(p)
        if watching == p then stopView() end
        if values["Leave notifications"] then notify(p.Name .. " left", "Players") end
        queueRefresh()
    end)

    local locations = section(sub(teleportTab,"Waypoints"), "Markers", 1)
    local nav = section(sub(teleportTab,"Waypoints"), "Navigation", 2)
    local points, pointName, chosen = {}, "", nil
    local pointHues={}
    local path = "Samuraa1Hub/markers_" .. game.PlaceId .. ".json"
    local function exportMarkers()
        local records = {}
        for name, pos in pairs(points) do
            table.insert(records, {name, pos.X, pos.Y, pos.Z, pointHues[name]})
        end
        return Http:JSONEncode(records)
    end
    local function persist()
        if not pcall(function() writefile(path, exportMarkers()) end) then
            notify("Markers available for this session only")
        end
    end
    locations:Textbox({Flag = "U_PointName", Placeholder = "Marker name", Finished = false,
        Callback = function(v) pointName = v end})
    local markers = locations:Dropdown({Name = "Markers", Flag = "U_Marker", Items = {}, Search = true,
        Callback = function(v) chosen = v end})
    local function updateMarkers(name)
        local all = {}
        for key in pairs(points) do table.insert(all, key) end
        table.sort(all)
        markers:Refresh(all)
        chosen = name or all[1]
        if chosen then markers:Set(chosen) end
    end
    if type(isfile) == "function" and type(readfile) == "function" then
        local ok, data = pcall(function()
            if not isfile(path) then return {} end
            local raw = readfile(path)
            assert(#raw < 65536)
            return Http:JSONDecode(raw)
        end)
        if ok and type(data) == "table" then
            for index, row in ipairs(data) do
                if index > 100 then break end
                if type(row) == "table" and type(row[1]) == "string" and #row[1] <= 48
                    and type(row[2]) == "number" and type(row[3]) == "number" and type(row[4]) == "number"
                    and math.abs(row[2]) < 1e9 and math.abs(row[3]) < 1e9 and math.abs(row[4]) < 1e9 then
                    points[row[1]] = Vector3.new(row[2], row[3], row[4])
                    if type(row[5])=="number" and row[5]>=0 and row[5]<=360 then pointHues[row[1]]=row[5] end
                end
            end
            updateMarkers()
        else
            notify("Could not read markers")
            persist = function() notify("File unchanged · session only") end
        end
    end
    local function savePoint(pos)
        if not pos then return notify("No position available") end
        local key = pointName:match("^%s*(.-)%s*$")
        if #key == 0 or #key > 48 then return notify("Enter a name (1–48 bytes)") end
        local count = 0
        for _ in pairs(points) do count = count + 1 end
        if count >= 100 and not points[key] then return notify("Marker limit reached") end
        points[key] = pos
        updateMarkers(key)
        persist()
    end
    button(locations, "Save current position", function() savePoint(root(me).Position) end)
    button(locations, "Save last death", function() savePoint(deathPosition) end)
    divider(locations,"Manage waypoints")
    button(locations, "Rename selected", function()
        if not chosen or not points[chosen] then return notify("Select a marker first") end
        local key = pointName:match("^%s*(.-)%s*$")
        if #key == 0 or #key > 48 then return notify("Enter a name (1–48 bytes)") end
        if points[key] then return notify("Name already in use") end
        points[key], points[chosen] = points[chosen], nil
        pointHues[key],pointHues[chosen]=pointHues[chosen],nil
        updateMarkers(key)
        persist()
    end)
    button(locations, "Select nearest", function()
        local pos = root(me).Position
        local nearest, best = nil, math.huge
        for name, point in pairs(points) do
            local range = (point - pos).Magnitude
            if range < best then nearest, best = name, range end
        end
        if nearest then markers:Set(nearest) else notify("No markers yet") end
    end)
    button(locations, "Remove selected", function()
        if chosen then points[chosen],pointHues[chosen]=nil,nil updateMarkers() persist() end
    end)
    local pointInfo = nav:Label("No marker")
    button(nav, "Copy position", function() if points[chosen] then copy(points[chosen]) end end)
    toggle(nav, "Show marker distance")
    do
        local objects = section(sub(visualTab,"World"),"Map markers",1)
        local matches = section(sub(visualTab,"World"),"Names and tags",2)
        local marked, markerHue = {}, 170
        local seconds,nextScan,nearParams=0,0,nil
        local candidates={}
        local rows={}
        local hues={NPC=Color3.fromRGB(255,154,133),Item=Color3.fromRGB(250,211,119),Tool=Color3.fromRGB(142,196,255)}
        local function badge()
            local frame=chip(overlay,160,26,Color3.fromRGB(18,23,34))
            frame.AnchorPoint=Vector2.new(0.5,1)
            skin(frame,6)
            frame.Visible=false
            local pin=chip(frame,7,7,tint,1)
            pin.Position=UDim2.new(0.5,0,1,6)
            pin.Rotation=45
            local function field(x,font)
                local text=Instance.new("TextLabel")
                text.Position=UDim2.fromOffset(x,0)
                text.BackgroundTransparency=1
                text.Font=font
                text.TextXAlignment=Enum.TextXAlignment.Left
                text.TextTruncate=Enum.TextTruncate.AtEnd
                text.TextColor3=Color3.fromRGB(237,242,255)
                text.Parent=frame
                return text
            end
            local kind=field(9,Enum.Font.GothamBold)
            local title=field(50,Enum.Font.GothamMedium)
            local distance=field(0,Enum.Font.Gotham)
            distance.TextXAlignment=Enum.TextXAlignment.Right
            distance.TextColor3=Color3.fromRGB(186,197,217)
            return {frame=frame,kind=kind,title=title,distance=distance,pin=pin}
        end
        local function clear()
            nextScan=0
            table.clear(candidates)
            for _,label in pairs(marked) do label.frame:Destroy() end
            table.clear(marked)
            table.clear(rows)
        end
        lib:OnUnload(clear)
        for _, name in ipairs({"NPC ESP","Tool ESP","Item ESP","Waypoint ESP"}) do toggle(objects,name,clear) end
        divider(objects,"Appearance")
        slider(objects,"World label limit",4,64,28)
        slider(objects,"Marker size",10,18,13)
        local rules={}
        local kinds={"NPC","Tool","Item"}
        matches:Label("Exact names, folder names or tags · separate with commas")
        for _,kind in ipairs(kinds) do
            local initial=({NPC="NPC,NPCs,Enemies",Tool="Tool,Tools,Weapons",Item="Item,Items,Loot,Pickup,Collectible"})[kind]
            local function parse(input)
                local names={}
                for token in input:sub(1,256):gmatch("[^,]+") do
                    local name=token:match("^%s*(.-)%s*$")
                    if name~="" then names[name:lower()]=name end
                end
                rules[kind]=names
                clear()
            end
            parse(initial)
            matches:Textbox({Name=kind.." Matches",Flag="U_"..kind.."Matches",Default=initial,
                Placeholder=kind.." names and tags",Finished=true,Callback=parse})
        end
        slider(matches,"World scan limit",128,2048,512,clear)
        divider(nav,"Marker color")
        slider(nav,"Waypoint hue",0,360,170,function(v) markerHue=v end)
        button(nav,"Save hue for selected marker",function()
            if not points[chosen] then return notify("Select a marker first") end
            pointHues[chosen]=markerHue
            persist()
        end)
        button(nav,"Use default hue",function()
            if not points[chosen] then return notify("Select a marker first") end
            pointHues[chosen]=nil
            persist()
        end)
        button(nav,"Toggle waypoint ESP",function() controls["Waypoint ESP"]:Set(not values["Waypoint ESP"]) end)
        local service=game:GetService("CollectionService")
        local function collect(r)
            table.clear(candidates)
            nearParams=nearParams or OverlapParams.new()
            nearParams.MaxParts=values["World scan limit"]
            nearParams.FilterType=Enum.RaycastFilterType.Exclude
            local exclude={}
            for _,p in ipairs(Players:GetPlayers()) do
                if p.Character then table.insert(exclude,p.Character) end
            end
            nearParams.FilterDescendantsInstances=exclude
            local checked={}
            local function classify(obj)
                if checked[obj]~=nil then return checked[obj] end
                local kind
                if obj:IsA("Tool") then kind="Tool"
                elseif obj:IsA("Model") and (obj:FindFirstChildOfClass("Humanoid") or obj:FindFirstChildOfClass("AnimationController")) then
                    kind="NPC"
                else
                    for _,key in ipairs(kinds) do
                        if values[key.." ESP"] and (rules[key][obj.Name:lower()] or obj:GetAttribute("Is"..key)==true
                            or (obj.Parent and obj.Parent:IsA("Folder") and rules[key][obj.Parent.Name:lower()])) then
                            kind=key
                            break
                        end
                    end
                end
                checked[obj]=kind or false
                return kind
            end
            for _,part in ipairs(workspace:GetPartBoundsInRadius(r.Position,values["Label range"],nearParams)) do
                local obj=part
                for _=1,8 do
                    if not obj or obj==workspace then break end
                    if not obj:IsA("Folder") then
                        local kind=classify(obj)
                        if kind then
                            if values[kind.." ESP"] then candidates[obj]={part=part,kind=kind} end
                            break
                        end
                    end
                    obj=obj.Parent
                end
            end
            for _,kind in ipairs(kinds) do
                if not values[kind.." ESP"] then continue end
                for _,tag in pairs(rules[kind]) do
                    for i,obj in ipairs(service:GetTagged(tag)) do
                        if i>256 then break end
                        if not obj:IsDescendantOf(workspace) or obj:IsA("Folder") then continue end
                        local model=obj:IsA("Model") and obj or obj:FindFirstAncestorOfClass("Model")
                        if model and Players:GetPlayerFromCharacter(model) then continue end
                        local part=obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart",true)
                        if part then candidates[obj]={part=part,kind=kind} end
                    end
                end
            end
        end
        connect(Run.Heartbeat,function(dt)
            seconds=seconds+dt
            if seconds<0.25 then return end
            seconds=0
            local scan=values["NPC ESP"] or values["Item ESP"] or values["Tool ESP"]
            if not scan and next(candidates) then table.clear(candidates) end
            if not (scan or values["Waypoint ESP"]) then return end
            local cam,r=camera(),root(me)
            if not cam or not r then return clear() end
            local seen={}
            table.clear(rows)
            local function mark(key,name,pos,color,kind,part)
                local dist=(pos-r.Position).Magnitude
                if part and dist>values["Label range"] then return end
                local at,visible=cam:WorldToViewportPoint(pos)
                if visible then
                    table.insert(rows,{key=key,pos=pos,part=part,name=name,color=color,kind=kind,dist=dist,at=at})
                end
            end
            if values["Waypoint ESP"] then
                for name,pos in pairs(points) do mark(name,name,pos,Color3.fromHSV((pointHues[name] or markerHue)/360,0.65,1),"PIN") end
            end
            if scan and os.clock()>=nextScan then nextScan=os.clock()+1 collect(r) end
            for obj,entry in pairs(candidates) do
                local part=entry.part
                if part:IsDescendantOf(workspace) then
                    mark(obj,obj.Name,part.Position,hues[entry.kind],entry.kind:upper(),part)
                else candidates[obj]=nil end
            end
            table.sort(rows,function(a,b)
                if a.kind=="PIN" and b.kind~="PIN" then return true end
                if b.kind=="PIN" and a.kind~="PIN" then return false end
                return a.dist<b.dist
            end)
            local size=values["Marker size"]
            local measure=game:GetService("TextService")
            local taken={}
            for _,row in ipairs(rows) do
                if #taken>=values["World label limit"] then break end
                local blocked=false
                for _,prev in ipairs(taken) do
                    if math.abs(row.at.Y-prev.Y)<size+21 and math.abs(row.at.X-prev.X)<size*16 then
                        blocked=true
                        break
                    end
                end
                if blocked then continue end
                table.insert(taken,row.at)
                local label=marked[row.key] or badge()
                marked[row.key]=label
                seen[row.key]=true
                label.part,label.pos=row.part,row.pos
                if label.name~=row.name or label.size~=size then
                    label.name,label.size=row.name,size
                    local width=math.clamp(measure:GetTextSize(row.name,size,Enum.Font.GothamMedium,Vector2.new(4096,80)).X+6,32,size*10)
                    local left=size*3+12
                    label.frame.Size=UDim2.fromOffset(left+width+size*4+10,size+13)
                    label.kind.Size=UDim2.new(0,left-10,1,0)
                    label.kind.TextSize=size-2
                    label.title.Position=UDim2.fromOffset(left,0)
                    label.title.Size=UDim2.new(0,width,1,0)
                    label.title.TextSize=size
                    label.title.Text=row.name
                    label.distance.Position=UDim2.fromOffset(left+width,0)
                    label.distance.Size=UDim2.new(0,size*4,1,0)
                    label.distance.TextSize=size-1
                end
                label.kind.Text=row.kind
                label.kind.TextColor3=row.color
                label.pin.BackgroundColor3=row.color
                label.distance.Text=string.format("%.0f st",row.dist)
            end
            for key,label in pairs(marked) do
                if not seen[key] then label.frame:Destroy() marked[key]=nil end
            end
        end)
        connect(Run.RenderStepped,function()
            if not next(marked) or not overlay.Enabled then return end
            local cam=camera()
            if not cam then return end
            for _,label in pairs(marked) do
                local pos=label.part and label.part.Position or label.pos
                local at,visible=cam:WorldToViewportPoint(pos)
                label.frame.Visible=visible
                if visible then label.frame.Position=UDim2.fromOffset(math.round(at.X),math.round(at.Y)-7) end
            end
        end)
    end
    do
        local destinations = section(sub(teleportTab,"Destinations"), "Saved locations", 1)
        local coords=section(sub(teleportTab,"Destinations"),"Coordinates",2)
        local people=list
        local travel = section(sub(teleportTab,"Destinations"), "Position history", 2)
        local history, xyz, following = {}, {}, nil
        local historyLabel = travel:Label("No previous positions")
        local function updateHistory()
            historyLabel:SetText(#history .. " / 20 saved positions")
        end
        local function move(pos, back)
            local r, h = root(me), current()
            if not r or not h or h.Health <= 0 then return notify("Character unavailable") end
            if h.Sit then return notify("Stand up first") end
            if not pos then return notify("Destination unavailable") end
            if not (math.abs(pos.X) < 1e7 and math.abs(pos.Y) < 1e7 and math.abs(pos.Z) < 1e7)
                or pos.Y <= workspace.FallenPartsDestroyHeight + 5 then return notify("Invalid destination") end
            local before = r.Position
            r.CFrame = CFrame.new(pos) * r.CFrame.Rotation
            r.AssemblyLinearVelocity = Vector3.zero
            r.AssemblyAngularVelocity = Vector3.zero
            lastPosition, following = nil, nil
            if back then
                table.remove(history)
            else
                if #history == 20 then table.remove(history,1) end
                table.insert(history,before)
            end
            updateHistory()
        end
        button(travel, "Back", function() move(history[#history],true) end)
        button(travel, "Clear position history", function() table.clear(history) updateHistory() end)
        button(destinations, "Spawn position", function() move(spawnPosition) end)
        button(destinations, "Last death", function() move(deathPosition) end)
        button(destinations, "Selected waypoint", function() move(points[chosen]) end)
        button(nav, "Go to marker", function() move(points[chosen]) end)
        for _, axis in ipairs({"X","Y","Z"}) do
            coords:Textbox({Flag = "_U_Coord"..axis, Placeholder = axis, Finished = false,
                Callback = function(v) xyz[axis] = tonumber(v) end})
        end
        button(coords, "Go to XYZ", function()
            if not (xyz.X and xyz.Y and xyz.Z) then return notify("Enter X, Y and Z") end
            move(Vector3.new(xyz.X,xyz.Y,xyz.Z))
        end)
        toggle(destinations, "Ctrl + click TP")
        connect(Input.InputBegan, function(input, consumed)
            if consumed or not values["Ctrl + click TP"] or free or Input:GetFocusedTextBox() then return end
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 or not Input:IsKeyDown(Enum.KeyCode.LeftControl) then return end
            local mouse = me:GetMouse()
            local h, r = current(), root(me)
            if mouse.Target and r and h then
                move(mouse.Hit.Position + Vector3.new(0,math.max(3, h.HipHeight + r.Size.Y/2),0))
            end
        end)
        divider(people,"Travel")
        local function otherRoot()
            local p = target()
            if not p or p == me then notify("Select another player") return end
            local r = root(p)
            if not r then notify("Player unavailable") return end
            return r
        end
        button(people, "Go to player", function()
            local r = otherRoot()
            if r then move(r.Position - r.CFrame.LookVector * 4) end
        end)
        divider(destinations,"Selected player")
        destinations:Label("Choose a player in Server → Players")
        button(destinations,"Teleport to player",function() commands["Go to player"]() end)
        divider(people,"Follow")
        slider(people, "Follow distance", 3, 25, 6)
        local function stopFollow()
            if following and current() and root(me) then current():MoveTo(root(me).Position) end
            following = nil
        end
        button(people, "Follow on foot", function()
            if otherRoot() then
                controls["Auto walk"]:Set(false)
                following = target()
            end
        end)
        button(people, "Stop following", stopFollow)
        lib:OnUnload(stopFollow)
        connect(me.CharacterRemoving, stopFollow)
        local timer = 0
        connect(Run.Heartbeat,function(dt)
            if not following then return end
            timer = timer + dt
            if timer < 0.3 then return end
            timer = 0
            local h, r, other = current(), root(me), root(following)
            if not h or not r or not other or h.Health <= 0 or following.Parent ~= Players or free or values["Auto walk"] then
                return stopFollow()
            end
            local delta = r.Position - other.Position
            if delta.Magnitude > values["Follow distance"] then
                h:MoveTo(other.Position + delta.Unit * values["Follow distance"])
            else
                h:MoveTo(r.Position)
            end
        end)
    end
    local transfer = section(sub(teleportTab,"Waypoints"), "Share markers", 1)
    button(transfer, "Copy markers as JSON", function() copy(exportMarkers()) end)
    local incoming = ""
    transfer:Textbox({Flag = "_U_MarkerImport", Placeholder = "Paste JSON", Finished = false,
        Callback = function(v) incoming = v end})
    button(transfer, "Import new names", function()
        if #incoming > 65535 then return notify("Marker data too large") end
        local ok, rows = pcall(Http.JSONDecode, Http, incoming)
        if not ok or type(rows) ~= "table" or #rows < 1 or #rows > 100 then return notify("Invalid marker list") end
        local added, colorsByName, count, first = {}, {}, 0, nil
        for _ in pairs(points) do count = count + 1 end
        for _, row in ipairs(rows) do
            if type(row) ~= "table" or type(row[1]) ~= "string" or not row[1]:find("%S")
                or #row[1] > 48 or row[1]:find("%c") then return notify("Invalid marker name") end
            for i = 2,4 do
                if type(row[i]) ~= "number" or not (math.abs(row[i]) < 1e9) then return notify("Invalid coordinates") end
            end
            local key = row[1]
            if row[5]~=nil and not (type(row[5])=="number" and row[5]>=0 and row[5]<=360) then
                return notify("Invalid marker hue")
            end
            if not points[key] and not added[key] then
                count = count + 1
                if count > 100 then return notify("Marker limit reached") end
                added[key] = Vector3.new(row[2],row[3],row[4])
                colorsByName[key]=row[5]
                first = first or key
            end
        end
        if not first then return notify("All names already exist") end
        for key, pos in pairs(added) do points[key],pointHues[key]=pos,colorsByName[key] end
        updateMarkers(first)
        persist()
    end)

    local display = section(sub(hudTab,"Widgets"),"Status widgets",1)
    local layout = section(sub(hudTab,"Widgets"),"Crosshair",2)
    local theme = section(sub(hudTab,"Widgets"),"Panel style",1)
    local function textLabel(size)
        local label = Instance.new("TextLabel")
        label.BackgroundTransparency = 1
        label.Font = Enum.Font.Code
        label.TextSize = size
        label.TextColor3 = Color3.fromRGB(228,245,255)
        label.TextStrokeTransparency = 0.25
        label.Text = ""
        label.Parent = overlay
        return label
    end
    local hud=dashboard("Status")
    local accent=Color3.fromRGB(144,172,255)
    for _,name in ipairs({"Watermark","FPS","Ping","Session time","Clock"}) do toggle(display,name) end
    divider(display,"Movement")
    for _,name in ipairs({"Coordinates","Speed"}) do toggle(display,name) end
    slider(theme,"Text size",11,20,14,function() dirtySwitches=true end)
    slider(theme,"Panel opacity",15,100,90,function() dirtySwitches=true end)
    theme:Dropdown({Name="Panel Accent",Flag="U_PanelAccent",Items={"Iris","Mint","Rose","Amber"},Default="Iris",
        Callback=function(v)
            accent=({Iris=Color3.fromRGB(144,172,255),Mint=Color3.fromRGB(108,235,195),
                Rose=Color3.fromRGB(255,131,160),Amber=Color3.fromRGB(255,201,112)})[v] or accent
            dirtySwitches=true
        end})
    divider(display,"Feature list")
    toggle(display,"Active features")
    local activeList=dashboard("Active")
    local editor=section(sub(hudTab,"Layout"),"Widget positions",1)
    local editActions=section(sub(hudTab,"Layout"),"Layout editor",2)
    do
        movable.HUD,movable.List=hud.frame,activeList.frame
        local coords={{"HUD",2,8},{"List",98,44},{"Radar",98,97}}
        local handles={}
        local drag,done
        local function place(key,x,y)
            local anchor=Vector2.new(x/100,y/100)
            local pos=UDim2.fromScale(anchor.X,anchor.Y)
            local obj=movable[key]
            obj.AnchorPoint,obj.Position=anchor,pos
            if handles[key] then handles[key].AnchorPoint,handles[key].Position=anchor,pos end
        end
        for _,spec in ipairs(coords) do
            local key=spec[1]
            local function apply() place(key,values[key.." X"],values[key.." Y"]) end
            divider(editor,key=="HUD" and "Status panel" or key=="List" and "Active features" or key)
            slider(editor,key.." X",0,100,spec[2],apply,"Horizontal position","%")
            slider(editor,key.." Y",0,100,spec[3],apply,"Vertical position","%")
            apply()
        end
        local function finishDrag()
            if not drag then return end
            local d=drag
            drag=nil
            controls[d.key.." X"]:Set(d.x)
            controls[d.key.." Y"]:Set(d.y)
        end
        local function close()
            if not done or not done.Visible then return end
            finishDrag()
            done.Visible=false
            for _,b in pairs(handles) do b.Visible=false end
            window:SetOpen(true)
        end
        local function init()
            done=overlayButton(overlay,"SaveLayout","Done",92)
            done.Position=UDim2.new(0.5,0,1,-32)
            done.ZIndex=11
            connect(done.Activated,close)
            for _,spec in ipairs(coords) do
                local key=spec[1]
                local b=overlayButton(overlay,"Drag"..key,key,104)
                handles[key]=b
                connect(b.InputBegan,function(input)
                    local touch=input.UserInputType==Enum.UserInputType.Touch
                    if drag or (not touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then return end
                    local x,y=values[key.." X"],values[key.." Y"]
                    drag={key=key,input=input,touch=touch,origin=input.Position,x0=x,y0=y,x=x,y=y}
                end)
            end
            connect(Input.InputChanged,function(input)
                local d=drag
                if not d then return end
                if d.touch then
                    if input~=d.input then return end
                elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
                local delta=input.Position-d.origin
                local area=overlay.AbsoluteSize-handles[d.key].AbsoluteSize
                d.x=math.clamp(math.round(d.x0+100*delta.X/math.max(1,area.X)),0,100)
                d.y=math.clamp(math.round(d.y0+100*delta.Y/math.max(1,area.Y)),0,100)
                place(d.key,d.x,d.y)
            end)
            connect(Input.InputEnded,function(input)
                if drag and drag.input==input then finishDrag() end
            end)
            connect(Input.InputBegan,function(input)
                if input.KeyCode==Enum.KeyCode.Escape then close() end
            end)
            connect(Input.WindowFocusReleased,finishDrag)
        end
        button(editActions,"Drag HUD elements",function()
            if not done then init() end
            for key,b in pairs(handles) do
                place(key,values[key.." X"],values[key.." Y"])
                b.Visible=true
            end
            done.Visible=true
            window:SetOpen(false)
        end)
        button(editActions,"Reset HUD positions",function()
            close()
            for _,spec in ipairs(coords) do
                controls[spec[1].." X"]:Set(spec[2])
                controls[spec[1].." Y"]:Set(spec[3])
            end
        end)
    end
    do
        local cross=chip(overlay,64,64,Color3.new(1,1,1))
        cross.Position=UDim2.fromScale(0.5,0.5)
        cross.BackgroundTransparency=1
        cross.Visible=false
        cross.ZIndex=7
        local arms={}
        local color=Color3.new(1,1,1)
        local shape="Cross"
        local circle=chip(cross,24,24,color,64)
        circle.Position=UDim2.fromScale(0.5,0.5)
        circle.BackgroundTransparency=1
        local rim=Instance.new("UIStroke")
        rim.Parent=circle
        local dot=chip(cross,4,4,color,16)
        dot.Position=UDim2.fromScale(0.5,0.5)
        for i=1,4 do arms[i]=chip(cross,8,2,color,1) end
        for _,piece in ipairs({dot,arms[1],arms[2],arms[3],arms[4]}) do
            local edge=Instance.new("UIStroke")
            edge.Color=Color3.fromRGB(6,10,16)
            edge.Parent=piece
        end
        local function redraw()
            local diameter=values["Crosshair size"] or 24
            local width=values["Crosshair width"] or 2
            local gap=math.min(values["Crosshair gap"] or 4,diameter/2-1)
            local length=diameter/2-gap
            local opacity=(values["Crosshair opacity"] or 100)/100
            cross.Visible=values.Crosshair==true
            circle.Visible=shape=="Ring"
            circle.Size=UDim2.fromOffset(diameter,diameter)
            rim.Thickness=width
            rim.Color=color
            rim.Transparency=1-opacity
            dot.Visible=shape=="Dot" or values["Center dot"]==true
            local d=shape=="Dot" and math.max(3,math.round(diameter/4)) or width+1
            dot.Size=UDim2.fromOffset(d,d)
            dot.BackgroundColor3=color
            dot.BackgroundTransparency=1-opacity
            dot.UIStroke.Transparency=1-opacity*0.68
            for i,arm in ipairs(arms) do
                local angle=(i-1)*90+(shape=="Diagonal" and 45 or 0)
                local radius=gap+length/2
                arm.Visible=shape=="Cross" or shape=="Diagonal"
                arm.Rotation=angle
                arm.Size=UDim2.fromOffset(length,width)
                arm.Position=UDim2.new(0.5,math.cos(math.rad(angle))*radius,0.5,math.sin(math.rad(angle))*radius)
                arm.BackgroundColor3=color
                arm.BackgroundTransparency=1-opacity
                arm.UIStroke.Transparency=1-opacity*0.68
            end
        end
        toggle(layout,"Crosshair",redraw)
        local picker=layout:Dropdown({Name="Reticle Shape",Flag="U_Shape",Items={"Cross","Dot","Diagonal","Ring"},Default="Cross",
            Callback=function(v) shape=v redraw() end})
        local oldShapes={["+"]="Cross",["•"]="Dot",["×"]="Diagonal",["○"]="Ring"}
        lib.SetFlags.U_Shape=function(v) picker:Set(oldShapes[v] or v) end
        toggle(layout,"Center dot",redraw)
        divider(layout,"Size and spacing")
        slider(layout,"Crosshair size",10,54,24,redraw)
        slider(layout,"Crosshair width",1,5,2,redraw)
        slider(layout,"Crosshair gap",0,16,4,redraw)
        divider(layout,"Appearance")
        slider(layout,"Crosshair opacity",0,100,100,redraw)
        layout:Dropdown({Name="Reticle Color",Flag="U_Color",Items={"White","Ice","Mint","Rose","Gold"},Default="White",
            Callback=function(v) color=palette[v] or palette.Amber redraw() end})
        redraw()
    end

    do
        local nextUse, nextEquip, nextPick, focus = 0,0,0,nil
        local aim=section(sub(combatTab,"Aim"),"Aim controls",1)
        local filtersAim=section(sub(combatTab,"Targeting"),"Target filters",1)
        local reticle=section(sub(combatTab,"Aim"),"Reticle",1)
        local tools=section(autoTab,"Auto clicker",1)
        local automatic=section(autoTab,"Key repeater",1)
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5,0.5)
        ring.Position = UDim2.fromScale(0.5,0.5)
        ring.BackgroundTransparency = 1
        ring.Visible = false
        ring.Parent = overlay
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(1,0)
        corner.Parent = ring
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(142,207,255)
        stroke.Transparency=0.25
        stroke.Parent = ring
        local indicator = textLabel(15)
        indicator.Size=UDim2.fromOffset(212,28)
        indicator.Position=UDim2.new(0.5,-106,0.5,36)
        indicator.Font=Enum.Font.GothamMedium
        indicator.TextSize=13
        indicator.TextTruncate=Enum.TextTruncate.AtEnd
        indicator.TextStrokeTransparency=1
        indicator.Visible=false
        skin(indicator,8)
        ring.Size = UDim2.fromOffset(240,240)
        toggle(reticle,"FOV circle",function(v) ring.Visible=v end)
        slider(reticle,"Radius",20,900,120,function(v) ring.Size=UDim2.fromOffset(v*2,v*2) end)
        button(reticle,"Toggle crosshair",function() controls.Crosshair:Set(not values.Crosshair) end)
        toggle(reticle,"Target indicator",function() indicator.Visible=false end)
        local activation="Always"
        toggle(aim,"Aimbot")
        aim:Dropdown({Name="Activation",Flag="U_AimActivation",Items={"Always","Hold RMB","Hold LMB"},Default="Always",
            Callback=function(v) activation=v end})
        aim:Label("Close the menu to aim. F8 stops.")
        toggle(aim,"Aim assist")
        slider(aim,"Aim response",1,30,9)
        divider(aim,"Trigger")
        toggle(aim,"Triggerbot")
        aim:Label("Trigger uses the equipped Tool")
        aim=section(sub(combatTab,"Aim"),"Tracking",2)
        local aimPriority="Nearest"
        aim:Dropdown({Name="Target Priority",Flag="U_AimPriority",Items={"Nearest","Center","Lowest HP"},Default="Nearest",
            Callback=function(v) aimPriority=v end})
        slider(aim,"Aim FOV",5,180,45)
        slider(aim,"Smoothness",0,100,35)
        local aimHoldKey="RMB"
        divider(aim,"Hold controls")
        toggle(aim,"Aim hold")
        aim:Dropdown({Name="Hold Button",Flag="U_AimHoldKey",Items={"RMB","LMB"},Default="RMB",
            Callback=function(v) aimHoldKey=v end})
        divider(aim,"Target lock")
        toggle(aim,"Aim follow")
        toggle(aim,"Aim visibility")
        toggle(aim,"Prediction")
        slider(aim,"Aim stickiness",0,30,8)
        slider(aim,"Aim hit chance",0,100,100)
        aim=section(sub(combatTab,"Targeting"),"Shot settings",2)
        toggle(aim,"Silent aim",function(v) if v then trySilent() end end)
        slider(aim,"Silent hit chance",0,100,100)
        toggle(aim,"Silent aim at nearest")
        aim:Label("Uses the equipped Tool. Camera does not move.")
        do
            local boxes=section(sub(combatTab,"Targeting"),"Hitboxes",2)
            toggle(boxes,"Hitbox expander")
            slider(boxes,"Expand size",1,12,4)
            toggle(boxes,"Ignore expanding teammates")
        end
        toggle(filtersAim,"Team check")
        toggle(filtersAim,"Visibility check")
        slider(filtersAim,"Target distance",20,1500,300)
        local aimPart = "Head"
        filtersAim:Dropdown({Name="Aim At",Flag="U_AimPart",Items={"Head","Torso","HumanoidRootPart"},Default="Head",
            Callback=function(v) aimPart=v end})
        local silentHooked, silentOriginal = false, nil
        local function trySilent()
            if silentHooked then return true end
            local ok, wrapped = pcall(function()
                local mouse = me:GetMouse()
                assert(mouse and mouse.Parent, "no mouse")
                local function resolve()
                    local cam = camera()
                    if not cam or not active or not values["Silent aim"] then return nil end
                    if free or watching or window.IsOpen or game:GetService("GuiService").MenuIsOpen or Input:GetFocusedTextBox() then return nil end
                    local h = current()
                    if not h or h.Health <= 0 or h.Sit then return nil end
                    local part = pickSilent(cam, values["Silent aim at nearest"])
                    if part and math.random(100) <= values["Silent hit chance"] then return part end
                    return nil
                end
                local function hook(mt)
                    local prev = mt.__index
                    mt.__index = function(self, key)
                        if key == "Target" or key == "Hit" then
                            local target = resolve()
                            if target then
                                local cam = camera()
                                local point = target.Position
                                local unit = (point - cam.CFrame.Position).Unit
                                return key == "Target" and target or CFrame.new(point) * CFrame.lookAt(Vector3.zero, -unit)
                            end
                        end
                        return prev and prev(self, key) or nil
                    end
                    silentOriginal = prev
                end
                if getrawmetatable and setrawmetatable then
                    hook(getrawmetatable(mouse))
                else
                    local mt = getmetatable(mouse)
                    if mt and mt.__index then hook(mt) end
                end
                return true
            end)
            silentHooked = ok and wrapped ~= nil
            if silentHooked then notify("Silent aim hooked", "Automation") else notify("Silent aim unavailable on this executor", "Automation") end
            return silentHooked
        end
        local function aimPartOf(char,p)
            local part=char:FindFirstChild(aimPart)
            if not part and aimPart=="Torso" then part=char:FindFirstChild("UpperTorso") end
            if not part or not part:IsA("BasePart") then part=root(p) end
            if part and part:IsA("BasePart") then return part end
        end
        local function targetOf(part)
            local char=part and part.Parent
            while char and not char:IsA("Model") do char=char.Parent end
            return char and Players:GetPlayerFromCharacter(char) or nil
        end
        local function predict(part,p)
            if not values.Prediction then return part.Position end
            local r=root(p)
            if not r then return part.Position end
            local cam=camera()
            local dist=(part.Position-cam.CFrame.Position).Magnitude
            local travel=dist/900
            return part.Position + r.AssemblyLinearVelocity*(travel+ping/1000)
        end
        local hitboxParams=RaycastParams.new()
        hitboxParams.FilterType=Enum.RaycastFilterType.Exclude
        local excludedCharacter,expanded,originalSize,appliedSize
        bindPlayerCubes(values,camera,root,humanoid)
        local function hitboxOff()
            if expanded and expanded.Parent and expanded.Size==appliedSize then
                expanded.Size=originalSize
            end
            expanded,originalSize,appliedSize=nil,nil,nil
        end
        local function eligiblePart(p)
            if not p or p==me or not p.Character then return end
            if values["Ignore expanding teammates"] and me.Team and me.Team==p.Team then return end
            local h=humanoid(p)
            if h and h.Health>0 then return aimPartOf(p.Character,p) end
        end
        local function hitboxTarget(cam)
            if excludedCharacter~=me.Character then
                excludedCharacter=me.Character
                hitboxParams.FilterDescendantsInstances={excludedCharacter}
            end
            local mouse=Input:GetMouseLocation()
            local ray=cam:ViewportPointToRay(mouse.X,mouse.Y)
            local range=values["Target distance"]
            local hit=workspace:Raycast(ray.Origin,ray.Direction*range,hitboxParams)
            local player=hit and targetOf(hit.Instance)
            if player then return eligiblePart(player) end
            local best,bestDot=nil,0.995
            for _,p in ipairs(Players:GetPlayers()) do
                local part=eligiblePart(p)
                if part then
                    local delta=part.Position-ray.Origin
                    local distance=delta.Magnitude
                    if distance>0.01 and distance<=range then
                        local dot=ray.Direction:Dot(delta.Unit)
                        if dot>bestDot then best,bestDot=part,dot end
                    end
                end
            end
            if best then
                local obstruction=workspace:Raycast(ray.Origin,best.Position-ray.Origin,hitboxParams)
                if not obstruction or obstruction.Instance:IsDescendantOf(best.Parent) then return best end
            end
        end
        lib:OnUnload(hitboxOff)
        connect(me.CharacterRemoving,hitboxOff)
        connect(Run.RenderStepped,function()
            if not values["Hitbox expander"] then
                if expanded then hitboxOff() end
                return
            end
            local cam=camera()
            local h=humanoid(me)
            if not cam or not root(me) or not h or h.Health<=0 then return hitboxOff() end
            local part=hitboxTarget(cam)
            if part~=expanded then
                hitboxOff()
                if not part then return end
                expanded=part
                originalSize=part.Size
            end
            if not part then return end
            if appliedSize and part.Size~=appliedSize then originalSize=part.Size end
            local size=originalSize+Vector3.one*values["Expand size"]
            if part.Size~=size then part.Size=size end
            appliedSize=part.Size
        end)
        local function useTool()
            local tool = me.Character and me.Character:FindFirstChildOfClass("Tool")
            if not tool or not tool.Enabled or os.clock()<nextUse then return end
            nextUse = os.clock()+1/values["Uses per second"]
            pcall(function() tool:Activate() end)
        end
        local clickMode,virtual,nextClick="Left Click",nil,0
        local guiService=game:GetService("GuiService")
        local pendingClick
        local function releaseClick()
            local press=pendingClick
            if not press then return end
            pendingClick=nil
            pcall(function() virtual:SendMouseButton(press.pos,press.mouse,false,0) end)
        end
        lib:OnUnload(releaseClick)
        toggle(tools,"Auto clicker",function(v)
            nextClick=0
            if not v then releaseClick() end
        end)
        local clickPicker=tools:Dropdown({Name="Click Mode",Flag="U_ClickMode",Items={"Left Click","Right Click"},Default="Left Click",
            Callback=function(v) clickMode=v end})
        slider(tools,"Uses per second",1,20,6,nil,"Clicks Per Second"," CPS")
        lib.SetFlags.U_ClickMode=function(value)
            clickPicker:Set(type(value)=="string" and value:lower()=="right click" and "Right Click" or "Left Click")
        end
        local function sendInput(feature,key)
            if guiService.MenuIsOpen or Input:GetFocusedTextBox() or window.IsOpen then return end
            local ok=pcall(function()
                virtual=virtual or assert(Input:CreateVirtualInput())
                if key then
                    if Input:IsKeyDown(key) then return end
                    virtual:SendKey(true,key,false)
                    virtual:SendKey(false,key,false)
                else
                    local pos=Input:GetMouseLocation()
                    local mouse=clickMode=="Left Click" and Enum.UserInputType.MouseButton1 or Enum.UserInputType.MouseButton2
                    if Input:IsMouseButtonPressed(mouse) then return end
                    if pendingClick then return end
                    virtual.ScreenInsets=Enum.ScreenInsets.None
                    virtual:SendMouseButton(pos,mouse,true,0)
                    pendingClick={pos=pos,mouse=mouse,untilTime=os.clock()+0.025}
                end
            end)
            if not ok then
                controls[feature]:Set(false)
                notify(feature.." stopped · virtual input unavailable or blocked","Automation")
            end
        end
        local toolName = ""
        tools=section(autoTab,"Equipment",2)
        tools:Textbox({Flag="U_Equip",Placeholder="Tool name (blank for first)",Finished=false,Callback=function(v) toolName=v end})
        local function equip()
            local bag = me:FindFirstChildOfClass("Backpack")
            local h = current()
            if not bag or not h or h.Health<=0 then return false end
            local tool = toolName=="" and bag:FindFirstChildOfClass("Tool") or bag:FindFirstChild(toolName)
            if not tool or not tool:IsA("Tool") then return false end
            h:EquipTool(tool)
            return true
        end
        button(tools,"Equip now",function() if not equip() then notify("No matching tool in Backpack") end end)
        toggle(tools,"Auto equip")
        local function pick(cam)
            local center=cam.ViewportSize/2
            local best,bestScore=nil,math.huge
            local fov=math.rad(values["Aim FOV"])
            for _,p in ipairs(Players:GetPlayers()) do
                if p==me or (values["Team check"] and me.Team and me.Team==p.Team) then continue end
                local char,h=p.Character,humanoid(p)
                if not char or not h or h.Health<=0 then continue end
                local part=aimPartOf(char,p)
                if not part then continue end
                local point=predict(part,p)
                local distance=(point-cam.CFrame.Position).Magnitude
                if distance<0.01 or distance>values["Target distance"] then continue end
                local pos,visible=cam:WorldToViewportPoint(point)
                if not visible or pos.Z<=0 then continue end
                local delta=(Vector2.new(pos.X,pos.Y)-center).Magnitude
                local angle=math.atan(delta/math.max(1,pos.Z*math.tan(math.rad(cam.FieldOfView)/2)*2))
                if angle>fov then continue end
                if (values["Visibility check"] or values["Aim visibility"])
                    and #cam:GetPartsObscuringTarget({point},{me.Character,char})>0 then continue end
                local score
                if aimPriority=="Center" then score=delta
                elseif aimPriority=="Lowest HP" then score=h.Health
                else score=distance end
                if score<bestScore then best,bestScore=part,score end
            end
            return best
        end
        local function pickSilent(cam,ignoreCursor)
            local center=cam.ViewportSize/2
            local best,bestScore=nil,math.huge
            for _,p in ipairs(Players:GetPlayers()) do
                if p==me or (values["Team check"] and me.Team and me.Team==p.Team) then continue end
                local char,h=p.Character,humanoid(p)
                if not char or not h or h.Health<=0 then continue end
                local part=aimPartOf(char,p)
                if not part then continue end
                local point=predict(part,p)
                local distance=(point-cam.CFrame.Position).Magnitude
                if distance<0.01 or distance>values["Target distance"] then continue end
                local pos,visible=cam:WorldToViewportPoint(point)
                if not visible or pos.Z<=0 then continue end
                local delta=(Vector2.new(pos.X,pos.Y)-center).Magnitude
                if not ignoreCursor and delta>values.Radius then continue end
                if (values["Visibility check"] or values["Aim visibility"])
                    and #cam:GetPartsObscuringTarget({point},{me.Character,char})>0 then continue end
                local score=ignoreCursor and distance or delta
                if score<bestScore then best,bestScore=part,score end
            end
            return best
        end
        local function equipped()
            return me.Character and me.Character:FindFirstChildOfClass("Tool")
        end
        local promptService=game:GetService("ProximityPromptService")
        local heldPrompt, promptName, holdId=nil,"",0
        local function releasePrompt()
            holdId=holdId+1
            if heldPrompt then
                local prompt=heldPrompt
                heldPrompt=nil
                pcall(function() prompt:InputHoldEnd() end)
            end
        end
        if promptService.PromptShown and promptService.PromptHidden then
            local interact=section(autoTab,"Proximity prompts",2)
            local visible={}
            local function updateHold(prompt,instant)
                if instant and prompt.HoldDuration>0 then
                    set(prompt,"HoldDuration",0)
                elseif not instant then
                    set(prompt,"HoldDuration",nil)
                end
            end
            toggle(interact,"Instant Prompts",function(enabled)
                releasePrompt()
                for prompt in pairs(visible) do updateHold(prompt,enabled) end
            end)
            local objectName,partial="",false
            local function changed()
                releasePrompt()
                for prompt in pairs(visible) do visible[prompt]=true end
            end
            toggle(interact,"Auto interact",changed)
            slider(interact,"Prompt range",1,100,12,changed)
            divider(interact,"Match filters")
            interact:Textbox({Flag="U_PromptAction",Placeholder="Action text",Finished=false,
                Callback=function(v) promptName=v:lower() changed() end})
            interact:Textbox({Flag="U_PromptObject",Placeholder="Object text",Finished=false,
                Callback=function(v) objectName=v:lower() changed() end})
            toggle(interact,"Partial match",function(v) partial=v changed() end)
            local function matches(text,filter)
                return filter=="" or text:lower()==filter or (partial and text:lower():find(filter,1,true)~=nil)
            end
            connect(promptService.PromptShown,function(prompt)
                visible[prompt]=true
                if values["Instant Prompts"] then updateHold(prompt,true) end
            end)
            local nextCheck=0
            connect(Run.Heartbeat,function()
                if not values["Auto interact"] or os.clock()<nextCheck then return end
                nextCheck=os.clock()+0.2
                if window.IsOpen or guiService.MenuIsOpen or Input:GetFocusedTextBox() or free or watching then
                    if heldPrompt then releasePrompt() end
                    return
                end
                if heldPrompt or (promptName=="" and objectName=="") then return end
                local r=root(me)
                if not r then return end
                local closest,best=nil,values["Prompt range"]
                for prompt,pending in pairs(visible) do
                    local parent=prompt.Parent
                    if not pending or not parent or not prompt.Enabled or not matches(prompt.ActionText,promptName)
                        or not matches(prompt.ObjectText,objectName) then continue end
                    local pos=parent:IsA("Attachment") and parent.WorldPosition or (parent:IsA("PVInstance") and parent:GetPivot().Position)
                    if pos then
                        local distance=(r.Position-pos).Magnitude
                        if distance<=best and distance<=prompt.MaxActivationDistance then closest,best=prompt,distance end
                    end
                end
                if not closest then return end
                visible[closest]=false
                heldPrompt=closest
                local id=holdId
                if not pcall(function() closest:InputHoldBegin() end) then releasePrompt() return end
                task.delay(closest.HoldDuration+0.08,function()
                    if active and id==holdId then releasePrompt() end
                end)
            end)
            connect(promptService.PromptHidden,function(prompt)
                if prompt==heldPrompt then releasePrompt() end
                visible[prompt]=nil
                updateHold(prompt,false)
            end)
            lib:OnUnload(releasePrompt)
        end
        local function cancel()
            for _, key in ipairs({"Auto clicker","Auto equip","Triggerbot","Auto key","Auto interact","Instant Prompts","Silent aim","Hitbox expander","Aimbot","Aim assist"}) do
                if controls[key] and values[key] then controls[key]:Set(false) end
            end
        end
        local actionsByKey={Space="Jump",X="Dash",E="Equip",["High Jump"]="High jump",["Long Jump"]="Long jump"}
        local repeatKey, nextRepeat = "Space",0
        local keys={"Space","X","E","High Jump","Long Jump","Use"}
        local codes={}
        for _,code in ipairs(Enum.KeyCode:GetEnumItems()) do
            if code.Value>0 and code.Value<1000 and not table.find({"F8","Escape","Return","Slash","Tab","Backquote"},code.Name) then
                local label="Key · "..code.Name
                codes[label]=code
                table.insert(keys,label)
            end
        end
        toggle(automatic,"Auto key")
        local repeatPicker=automatic:Dropdown({Name="Repeat Action",Flag="U_RepeatKey",Items=keys,Default="Space",Search=true,
            Callback=function(v) repeatKey=v end})
        lib.SetFlags.U_RepeatKey=function(value)
            if type(value)=="string" then repeatPicker:Set(titleCase(value)) end
        end
        slider(automatic,"Interval (tenths)",2,100,10)
        button(automatic,"Stop automation (F8)",cancel)
        local function perform(action)
            if action=="Use" then useTool()
            elseif action=="Jump" and current() then current().Jump=true
            elseif action=="Dash" or action=="High jump" or action=="Long jump" or action=="Sit / stand" then commands[action]()
            elseif action=="Unequip" and current() then current():UnequipTools()
            elseif action=="Equip" then equip() end
        end
        connect(Input.InputBegan,function(input)
            if input.KeyCode==Enum.KeyCode.F8 then
                cancel()
                return
            end
        end)
        connect(me.CharacterRemoving,cancel)
        connect(Input.WindowFocusReleased,cancel)
        connect(guiService.MenuOpened,cancel)
        connect(Run.RenderStepped,function(dt)
            if pendingClick and (os.clock()>=pendingClick.untilTime or window.IsOpen or Input:GetFocusedTextBox()) then releaseClick() end
            if not (values["Auto key"] or values["Auto equip"] or values["Auto clicker"]) then return end
            local now = os.clock()
            if free or watching or window.IsOpen or Input:GetFocusedTextBox() or not current() or current().Health<=0 then
                return
            end
            if values["Auto key"] and now>=nextRepeat then
                nextRepeat=now+values["Interval (tenths)"]/10
                if codes[repeatKey] then sendInput("Auto key",codes[repeatKey])
                else perform(actionsByKey[repeatKey] or repeatKey) end
            end
            if values["Auto equip"] and now>=nextEquip then
                nextEquip=now+1
                local tool=equipped()
                if not tool or (toolName~="" and tool.Name~=toolName) then equip() end
            end
            if values["Auto clicker"] and now>=nextClick then
                nextClick=now+1/values["Uses per second"]
                sendInput("Auto clicker")
            end
        end)
        local binding="Samuraa1Camera_"..Http:GenerateGUID(false)
        local function resetFocus()
            focus,nextPick=nil,0
            indicator.Visible=false
        end
        local function updateAim(dt)
            if not (values.Aimbot or values["Aim assist"] or values.Triggerbot or values["Target indicator"]) then
                if focus or indicator.Visible then resetFocus() end
                return
            end
            local cam,h=camera(),current()
            if not cam or not h or h.Health<=0 or free or watching or window.IsOpen
                or guiService.MenuIsOpen or Input:GetFocusedTextBox() then return resetFocus() end
            local holdType = aimHoldKey == "LMB" and Enum.UserInputType.MouseButton1 or Enum.UserInputType.MouseButton2
            local held=activation=="Always" or Input:IsMouseButtonPressed(
                activation=="Hold LMB" and Enum.UserInputType.MouseButton1 or Enum.UserInputType.MouseButton2)
            local holdBlocked = values["Aim hold"] and not Input:IsMouseButtonPressed(holdType)
            local aiming=held and not holdBlocked and (values.Aimbot or values["Aim assist"])
            if not aiming and not values.Triggerbot and not values["Target indicator"] then return resetFocus() end
            local now=os.clock()
            if now>=nextPick or (focus and not focus:IsDescendantOf(workspace)) then
                nextPick=now+(values["Aim follow"] and 0.015 or 0.03)
                local keep = values["Aim follow"] and focus and focus:IsDescendantOf(workspace) and focus.Parent
                local keepOk = false
                if keep then
                    local kh = humanoid(Players:GetPlayerFromCharacter(keep) or me)
                    local kcam = camera()
                    if kh and kh.Health > 0 and kcam then
                        local dist = (focus.Position - kcam.CFrame.Position).Magnitude
                        local _, onScreen = kcam:WorldToViewportPoint(focus.Position)
                        keepOk = onScreen and dist <= values["Target distance"]
                    end
                end
                if not keepOk then
                    local next = pick(cam)
                    if next ~= focus then focus = next end
                end
                indicator.Visible=values["Target indicator"]
                if indicator.Visible then
                    indicator.Text=focus and ("  "..focus.Parent.Name.."  ·  "..focus.Name.."  ") or "No target in range"
                    indicator.TextColor3=focus and Color3.fromRGB(111,237,192) or Color3.fromRGB(190,201,219)
                end
            end
            if not focus or not focus.Parent then return end
            local targetPoint = predict(focus, Players:GetPlayerFromCharacter(focus.Parent) or me)
            if aiming and (targetPoint-cam.CFrame.Position).Magnitude>0.01 then
                local goal=CFrame.lookAt(cam.CFrame.Position,targetPoint)
                local hitChance=values["Aim hit chance"]
                local snap = values.Aimbot and math.random(100) <= hitChance or values["Aim assist"]
                local smooth = values.Aimbot and (1-math.exp(-dt*(values["Aim response"]*10*(1-values.Smoothness/100)))) or 1
                local blend = snap and (values["Aim assist"] and (1-math.exp(-dt*values["Aim response"])) or smooth) or 0
                if blend>0 then cam.CFrame=cam.CFrame:Lerp(goal,math.clamp(blend,0,1)) end
            end
            if values.Triggerbot then
                local hit=me:GetMouse().Target
                if hit and hit:IsDescendantOf(focus.Parent) then useTool() end
            end
        end
        Run:BindToRenderStep(binding,Enum.RenderPriority.Camera.Value+1,updateAim)
        lib:OnUnload(function() Run:UnbindFromRenderStep(binding) end)
    end
    local browser = section(sub(serverTab,"Servers"), "Public servers", 1)
    local ids = section(sub(serverTab,"Servers"), "Current server", 2)
    local population = ids:Label("Players · " .. #Players:GetPlayers())
    local servers, selectedServer, loading, nextRequest = {}, nil, false, 0
    local currentPage, sortOrder, cursors, pageRows = 0, "Asc", {}, {}
    local serverState = browser:Label("Choose a sort order to load servers")
    local serverPicker = browser:Dropdown({Name = "Server", Flag = "U_Server", Items = {}, Search = true,
        Callback = function(v) selectedServer = v end})
    local history = section(sub(serverTab,"Servers"), "Recent servers", 2)
    local visited, order = {}, {}
    local historyPath = "Samuraa1Hub/servers_" .. game.PlaceId .. ".json"
    local canSave = type(isfile) == "function" and type(readfile) == "function" and type(writefile) == "function"
    local function remember(id)
        if type(id) ~= "string" or #id ~= 36 or not id:match("^[%x%-]+$") or visited[id] then return end
        if #order < 30 then
            table.insert(order,id)
            visited[id] = true
        end
    end
    remember(game.JobId)
    if canSave then
        local ok, saved = pcall(function()
            if not isfile(historyPath) then return {} end
            local raw = readfile(historyPath)
            assert(#raw < 4096)
            return Http:JSONDecode(raw)
        end)
        if ok and type(saved) == "table" then
            for _, id in ipairs(saved) do remember(id) end
        else
            canSave = false
        end
    end
    local function saveHistory()
        if not canSave or not pcall(function() writefile(historyPath, Http:JSONEncode(order)) end) then
            notify("Server history unavailable", "Servers")
        end
    end
    local function showPage()
        if currentPage == 0 then return end
        local previousId = servers[selectedServer]
        local options, selected = {}, nil
        table.clear(servers)
        for i,row in ipairs(pageRows) do
            if row.id ~= game.JobId and row.playing < row.maxPlayers
                and not (values["Skip visited servers"] and visited[row.id]) then
                local label = string.format("%d/%d · %s", row.playing, row.maxPlayers, row.id:sub(1,8))
                if servers[label] then label = label .. " #" .. i end
                servers[label] = row.id
                table.insert(options, label)
                if row.id == previousId then selected = label end
            end
        end
        serverPicker:Refresh(options)
        selectedServer = selected or options[1]
        if selectedServer then serverPicker:Set(selectedServer) end
        local more = cursors[currentPage+1] ~= nil
        local count = #options > 0 and (#options .. " open") or (more and "None open. Try next." or "None open. Change order.")
        serverState:SetText("Page " .. currentPage .. " · " .. count)
    end
    if canSave then
        toggle(history, "Remember visits", function(v) if v then saveHistory() end end)
        toggle(browser, "Skip visited servers", showPage)
        button(history, "Copy recent IDs", function() copy(table.concat(order,"\n")) end)
        button(history, "Clear history", function()
            table.clear(order)
            table.clear(visited)
            remember(game.JobId)
            saveHistory()
            showPage()
        end)
    else
        history:Label("Storage unavailable")
    end
    local function refreshServers(sort, number)
        if loading then return notify("A page is already loading", "Servers") end
        local cursor = number == 1 and "" or cursors[number]
        if not cursor then return notify(number < 1 and "Already on the first page" or "No more pages", "Servers") end
        local waitTime = nextRequest - os.clock()
        if waitTime > 0 then return notify("Try again in " .. math.ceil(waitTime) .. "s", "Servers") end
        loading, nextRequest = true, os.clock() + 5
        serverState:SetText("Loading page " .. number .. "...")
        local ok, response = pcall(function()
            local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=" .. sort .. "&limit=100"
            if cursor ~= "" then url = url .. "&cursor=" .. Http:UrlEncode(cursor) end
            local result = Http:JSONDecode(game:HttpGet(url))
            if type(result) ~= "table" or type(result.data) ~= "table" or #result.data > 100 then return end
            for i,row in pairs(result.data) do
                if type(i) ~= "number" or i < 1 or i > #result.data or type(row) ~= "table"
                    or type(row.id) ~= "string" or row.id == "" or type(row.playing) ~= "number"
                    or type(row.maxPlayers) ~= "number" or row.playing < 0 or row.maxPlayers < 1 then return end
            end
            if result.nextPageCursor == "" then result.nextPageCursor = nil end
            local nextCursor = result.nextPageCursor
            if nextCursor ~= nil and (type(nextCursor) ~= "string" or #nextCursor > 4096 or nextCursor == cursor) then return end
            return result
        end)
        loading = false
        if not active then return end
        if not ok or not response then
            serverState:SetText(currentPage == 0 and "Load failed. Retry the sort." or ("Load failed. Still on page " .. currentPage))
            return notify("Server list unavailable. Try again.", "Servers")
        end
        for i = #cursors,number+1,-1 do cursors[i] = nil end
        cursors[number], cursors[number+1] = cursor, response.nextPageCursor
        currentPage, sortOrder, pageRows = number, sort, response.data
        showPage()
    end
    divider(browser,"Sort by population")
    button(browser, "Load smallest first", function() refreshServers("Asc",1) end)
    button(browser, "Load largest first", function() refreshServers("Desc",1) end)
    divider(browser,"Pages")
    button(browser, "Previous page", function() refreshServers(sortOrder,currentPage-1) end)
    button(browser, "Next page", function()
        if currentPage == 0 then return notify("Choose a sort order first", "Servers") end
        refreshServers(sortOrder,currentPage+1)
    end)
    button(browser, "Reload page", function() refreshServers(sortOrder,math.max(1,currentPage)) end)
    divider(browser,"Server selection")
    button(browser, "Select random", function()
        local options = {}
        for label in pairs(servers) do table.insert(options, label) end
        if #options == 0 then return notify("Load servers first", "Servers") end
        serverPicker:Set(options[math.random(#options)])
    end)
    local nextJoin, pendingRejoin = 0, nil
    local pendingDestination
    local function join(id, retry)
        if not id or id == "" then return notify("No server selected", "Servers") end
        if os.clock() < nextJoin then return notify("Please wait before joining again", "Servers") end
        pendingRejoin=nil
        nextJoin = os.clock() + 5
        if not retry and id==game.JobId and values["Retry failed Rejoin"] then
            pendingRejoin={id=id,expires=os.clock()+20}
        end
        local ok=pcall(function() Teleport:TeleportToPlaceInstance(game.PlaceId, id, me) end)
        if not ok then
            pendingRejoin=nil
            notify("Teleport could not start", "Servers")
        end
    end
    if Teleport.TeleportInitFailed then
        toggle(ids,"Retry failed Rejoin",function() pendingRejoin=nil end)
        connect(Teleport.TeleportInitFailed,function(player,result,_,place,options)
            if player==me and place~=game.PlaceId and place==pendingDestination then
                pendingDestination=nil
                notify("Teleport failed · "..result.Name,"Servers")
                return
            end
            local request=pendingRejoin
            if not request or request.scheduled or player~=me or place~=game.PlaceId then return end
            if not options or options.ServerInstanceId~=request.id then return end
            if os.clock()>request.expires or result~=Enum.TeleportResult.Failure then
                pendingRejoin=nil
                return
            end
            request.scheduled=true
            notify("Rejoin failed. Retrying once in 6 seconds.", "Servers")
            task.delay(6,function()
                if active and pendingRejoin==request and values["Retry failed Rejoin"] and game.JobId==request.id then
                    join(request.id,true)
                end
            end)
        end)
    end
    button(browser, "Join selected", function() join(servers[selectedServer]) end)
    button(browser, "Hop to random loaded server", function()
        local candidates = {}
        for _,id in pairs(servers) do
            if not values["Skip visited servers"] or not visited[id] then table.insert(candidates,id) end
        end
        if #candidates == 0 then return notify("Load available servers first", "Servers") end
        join(candidates[math.random(#candidates)])
    end)
    button(ids, "Rejoin", function() join(game.JobId) end)
    divider(ids,"Copy server info")
    button(ids, "Copy Job ID", function() copy(game.JobId) end)
    button(ids, "Copy Place ID", function() copy(game.PlaceId) end)
    button(ids, "Copy Universe ID", function() copy(game.GameId) end)
    button(ids, "Copy game link", function() copy("https://www.roblox.com/games/" .. game.PlaceId) end)
    do
        local capture=section(cameraTab,"Screenshots",2)
        local restoreShot
        slider(capture,"Capture seconds",1,60,5)
        toggle(capture,"Keep HUD")
        toggle(capture,"Keep player labels")
        toggle(capture,"Hide game UI")
        local function finish()
            if restoreShot then restoreShot() end
        end
        button(capture,"Start screenshot mode",function()
            finish()
            local wasOpen=window.IsOpen
            local hidden={}
            local function hide(layer)
                if layer:IsA("ScreenGui") and layer.Enabled then
                    hidden[layer]=true
                    set(layer,"Enabled",false)
                end
            end
            window:SetOpen(false)
            hideBoards=not values["Keep player labels"]
            if not values["Keep HUD"] then hide(overlay) end
            if values["Hide game UI"] then
                for _,layer in ipairs(gui:GetChildren()) do
                    if layer~=overlay then hide(layer) end
                end
            end
            for _,item in pairs(labels) do item.board.Enabled=boardVisible() end
            local function restoreCapture()
                if restoreShot~=restoreCapture then return end
                restoreShot=nil
                for layer in pairs(hidden) do set(layer,"Enabled",nil) end
                hideBoards=false
                for _,item in pairs(labels) do item.board.Enabled=boardVisible() end
                if active and wasOpen then window:SetOpen(true) end
            end
            restoreShot=restoreCapture
            task.delay(values["Capture seconds"],restoreCapture)
        end)
        button(capture,"End screenshot mode",finish)
        connect(Input.InputBegan,function(input)
            if input.KeyCode==Enum.KeyCode.F8 then finish() end
        end)
    end
    local games = section(sub(serverTab,"Servers"),"Supported games",1)
    local catalog = {
        ["Restaurant Tycoon 3"]=119048529960596, ["Break your Bones"]=123821081589134,
        ["Expedition Antarctica"]=2693023319, ["Raft Tycoon"]=76137189788863,
        ["The Dropper"]=166731267, ["Humanlife 3: Civilization"]=133115820245903,
        ["No Jumping Obby"]=17321628486, ["Secure the Airport"]=102054284786904,
        ["Elemental Powers Tycoon"]=10253248401,
    }
    local titles, gameTitle = {}, "Restaurant Tycoon 3"
    for title in pairs(catalog) do table.insert(titles,title) end
    table.sort(titles)
    games:Dropdown({Name = "Supported Games", Flag = "U_Game", Items = titles, Default = gameTitle,
        Search = true, Callback = function(v) gameTitle = v end})
    button(games,"Teleport to Game",function()
        local place=catalog[gameTitle]
        if not place then return notify("Choose a supported game") end
        if place==game.PlaceId then return notify("Already in "..gameTitle) end
        if os.clock()<nextJoin then return notify("Please wait before joining again","Servers") end
        nextJoin=os.clock()+5
        pendingDestination=place
        local ok=pcall(function() Teleport:Teleport(place,me) end)
        if not ok then pendingDestination=nil notify("Teleport failed. Try again.","Servers") end
    end)

    local favorites = section(sub(quick,"Shortcuts"), "Quick wheel", 1)
    local actions = section(sub(quick,"Configuration"),"Hub controls",2)
    local slots={}
    local wheel,trigger
    local wheelKeys={page=1}
    local function showWheel(open)
        if not wheel then return end
        wheel.Visible=open
        if wheelKeys.trigger then wheelKeys.trigger(open) end
        if wheelKeys.mobile then wheelKeys.mobile(open) end
        if not open then return end
        local icons={Crosshair="crosshair",["No fog"]="sun",["Custom FOV"]="scan",Fly="wind",
            ["Auto sprint"]="footprints",["Waypoint ESP"]="map-pin"}
        for i=1,6 do
            local key=slots["Slot "..((wheelKeys.page-1)*6+i)]
            wheelKeys[i](values[key],titleFor(key),icons[key] or "toggle-right")
        end
    end
    local function buildWheel()
        if wheel then return end
        wheel=Instance.new("Frame")
        wheel.Name="QuickWheel"
        wheel.BackgroundTransparency=1
        wheel.AnchorPoint=Vector2.new(0.5,0.5)
        wheel.Position=UDim2.fromScale(0.5,0.5)
        wheel.Size=UDim2.fromOffset(384,304)
        wheel.ZIndex=20
        wheel.Visible=false
        wheel.Parent=overlay
        local scale=Instance.new("UIScale")
        scale.Parent=wheel
        local function fit()
            local size=overlay.AbsoluteSize
            scale.Scale=math.clamp(math.min((size.X-16)/384,(size.Y-24)/304),0.4,1)
        end
        connect(overlay:GetPropertyChangedSignal("AbsoluteSize"),fit)
        fit()
        local disc=chip(wheel,248,248,lib.Theme.Background,124)
        disc.Position=UDim2.fromScale(0.5,0.5)
        disc.BackgroundTransparency=0.16
        local ring=Instance.new("UIStroke")
        ring.Color=lib.Theme.Accent
        ring.Transparency=0.45
        ring.Parent=disc
        for i=1,6 do
            local angle=math.rad(i*60-180)
            local b,update=quickButton(wheel,"Slot"..i,"","circle",118,72)
            wheelKeys[i]=update
            b.Position=UDim2.fromOffset(192+math.cos(angle)*132,152+math.sin(angle)*128)
            connect(b.Activated,function()
                showWheel(false)
                commands["Toggle Slot "..((wheelKeys.page-1)*6+i)]()
            end)
        end
        local pages,refresh=quickButton(wheel,"Page","1 / 2","layers",84,58)
        pages.Position=UDim2.fromOffset(192,119)
        connect(pages.Activated,function()
            wheelKeys.page=3-wheelKeys.page
            refresh(false,wheelKeys.page.." / 2")
            showWheel(true)
        end)
        local close=quickButton(wheel,"Close","Close","x",62,58)
        close.Position=UDim2.fromOffset(192,185)
        connect(close.Activated,function() showWheel(false) end)
        trigger,wheelKeys.trigger=quickButton(overlay,"Wheel","Quick","circle-dot",64,58)
        trigger.Position=UDim2.new(1,-42,0.6,0)
        trigger.Visible=false
        connect(trigger.Activated,function() showWheel(not wheel.Visible) end)
    end
    toggle(favorites,"Quick wheel",function(v)
        if v then buildWheel() end
        if trigger then trigger.Visible=v and not values["Mobile controls"] end
        showWheel(false)
    end)
    connect(Input.InputBegan,function(input,consumed)
        if not wheel or Input:GetFocusedTextBox() then return end
        if input.KeyCode==Enum.KeyCode.Escape then showWheel(false)
        elseif not consumed and values["Quick wheel"] and input.KeyCode==Enum.KeyCode.V then showWheel(not wheel.Visible) end
    end)
    local alerts=section(sub(quick,"Preferences"),"Notifications",2)
    toggle(alerts,"Mute notifications",function(v) muted=v end)
    slider(alerts,"Notification seconds",1,10,3,function(v) notificationSeconds=v end)
    divider(alerts,"Mute by category")
    for _,category in ipairs({"General","Clipboard","Players","Favorites","Servers","Automation"}) do
        toggle(alerts,"Mute "..category,function(v) quiet[category]=v end)
    end
    do
        local panel
        local buttons={}
        local states={Fly="Fly",Sprint="Auto sprint",Lock="Shift lock"}
        local symbols={"wind","arrow-up","arrow-down","zap","undo-2","octagon-minus","arrow-up-from-line",
            "footprints","armchair","backpack","lock","circle-dot"}
        syncQuick=function(name,v)
            for action,flag in pairs(states) do
                if name==flag and buttons[action] then buttons[action](v) end
            end
            if wheel and wheel.Visible then showWheel(true) end
        end
        local function place()
            if not panel then return end
            local x,y=values["Mobile X"]/100,values["Mobile Y"]/100
            panel.AnchorPoint=Vector2.new(x,y)
            panel.Position=UDim2.fromScale(x,y)
            local size=overlay.AbsoluteSize
            panel.Scale.Scale=math.max(0.35,math.min(values["Mobile size"]/100,(size.X-12)/220,(size.Y-12)/278))
        end
        local mobile=section(sub(quick,"Preferences"),"Mobile controls",1)
        slider(mobile,"Mobile X",0,100,96,place)
        slider(mobile,"Mobile Y",0,100,70,place)
        slider(mobile,"Mobile size",60,130,90,place)
        local function release()
            rise,descend=false,false
            if buttons.Up then buttons.Up(false) buttons.Down(false) end
        end
        local function init()
            panel=Instance.new("Frame")
            panel.Name="MobileControls"
            panel.ZIndex=9
            skin(panel,18)
            panel.BackgroundColor3=lib.Theme.Background
            panel.BackgroundTransparency=0.15
            panel.Size=UDim2.fromOffset(220,278)
            connect(overlay:GetPropertyChangedSignal("AbsoluteSize"),place)
            local scale=Instance.new("UIScale")
            scale.Name="Scale"
            scale.Parent=panel
            panel.Parent=overlay
            place()
            for i,action in ipairs({"Fly","Up","Down","Dash","Back","Stop","Jump","Sprint","Sit","Equip","Lock","Quick"}) do
                local b,update=quickButton(panel,action,action,symbols[i],62,58)
                buttons[action]=update
                if action=="Quick" then wheelKeys.mobile=update end
                b.Position=UDim2.fromOffset(41+((i-1)%3)*69,41+math.floor((i-1)/3)*65)
                if action=="Up" or action=="Down" then
                    local held
                    connect(b.InputBegan,function(input)
                        if input.UserInputType==Enum.UserInputType.Touch or input.UserInputType==Enum.UserInputType.MouseButton1 then
                            held=input
                            update(true)
                            if action=="Up" then rise=true else descend=true end
                        end
                    end)
                    connect(Input.InputEnded,function(input)
                        if input==held then
                            held=nil
                            update(false)
                            if action=="Up" then rise=false else descend=false end
                        end
                    end)
                else
                    connect(b.Activated,function()
                        if action=="Fly" then controls.Fly:Set(not values.Fly)
                        elseif action=="Stop" then commands["Disable all"]()
                        elseif action=="Jump" then if current() then current().Jump=true end
                        elseif action=="Sprint" then controls["Auto sprint"]:Set(not values["Auto sprint"])
                        elseif action=="Sit" then commands["Sit / stand"]()
                        elseif action=="Equip" then commands["Equip now"]()
                        elseif action=="Lock" then controls["Shift lock"]:Set(not values["Shift lock"])
                        elseif action=="Quick" then buildWheel() showWheel(not wheel.Visible)
                        else commands[action]() end
                    end)
                end
            end
            connect(Input.WindowFocusReleased,release)
            connect(me.CharacterRemoving,release)
        end
        toggle(mobile,"Mobile controls",function(v)
            if v and not panel then init() end
            if panel then panel.Visible=v end
            if trigger then trigger.Visible=not v and values["Quick wheel"] end
            if v then
                for action,flag in pairs(states) do buttons[action](values[flag]) end
                buttons.Quick(wheel and wheel.Visible or false)
            elseif not values["Quick wheel"] then showWheel(false) end
            release()
        end)
    end
    table.sort(switches,function(a,b) return titleFor(a)<titleFor(b) end)
    local optionsByTitle,featureTitles={},{}
    for i,key in ipairs(switches) do
        local title=titleFor(key)
        optionsByTitle[title]=key
        featureTitles[i]=title
    end
    do
        local slot="Slot 1"
        local names={}
        local initial={"Crosshair","No fog","Custom FOV","Fly","Auto sprint","Waypoint ESP",
            "Shift lock","Infinite jump","Wall climb","Air walk","Anti fling","Auto clicker"}
        for i=1,#initial do names[i]="Slot "..i end
        local feature
        local function assign(label,name)
            if not table.find(switches,name) then return end
            slots[label]=name
            if lib.Flags then lib.Flags["U_"..label]=name end
            if wheel and wheel.Visible then showWheel(true) end
        end
        divider(favorites,"Slot assignment")
        favorites:Dropdown({Name="Edit Slot",Flag="_U_EditSlot",Items=names,Default=slot,
            Callback=function(v)
                slot=v
                if feature then feature:Set(titleFor(slots[slot]),true) end
            end})
        feature=favorites:Dropdown({Name="Assign Feature",Flag="_U_SlotFeature",Items=featureTitles,Default=titleFor(initial[1]),Search=true,
            Callback=function(name) assign(slot,optionsByTitle[name]) end})
        favorites:Label("Slots 1–6 on Page 1  ·  7–12 on Page 2")
        for i,label in ipairs(names) do
            assign(label,initial[i])
            if lib.SetFlags then
                lib.SetFlags["U_"..label]=function(name)
                    assign(label,name)
                    if slot==label then feature:Set(titleFor(slots[label]),true) end
                end
            end
            commands["Toggle "..label]=function()
                local name=slots[label]
                controls[name]:Set(not values[name])
                notify(titleFor(name)..(values[name] and " enabled" or " disabled"), "Favorites")
            end
        end
    end
    do
        local pinned=section(sub(quick,"Shortcuts"),"Pinned features",2)
        local selected
        local picker=pinned:Dropdown({Name="Pinned",Flag="_U_Pinned",Items={},Search=true,
            Callback=function(v) selected=optionsByTitle[v] end})
        local edit=pinned:Dropdown({Name="Edit Favorites",Flag="_U_PinnedTitles",Items=featureTitles,Multi=true,Search=true,Default={},
            Callback=function(list)
                local valid,titlesList={},{}
                for _,title in ipairs(list) do
                    local key=optionsByTitle[title]
                    if key and not table.find(valid,key) then
                        table.insert(valid,key)
                        table.insert(titlesList,title)
                    end
                end
                lib.Flags.U_PinnedFeatures=valid
                local pick=table.find(valid,selected) and selected or valid[1]
                picker:Refresh(titlesList)
                selected=pick
                if pick then picker:Set(titleFor(pick),true) end
            end})
        lib.Flags.U_PinnedFeatures={}
        lib.SetFlags.U_PinnedFeatures=function(list)
            if type(list)~="table" then return end
            local names={}
            for _,key in ipairs(list) do
                if table.find(switches,key) then table.insert(names,titleFor(key)) end
            end
            edit:Set(names)
        end
        button(pinned,"Toggle pinned feature",function()
            if not selected then return notify("Choose favorites first","Favorites") end
            controls[selected]:Set(not values[selected])
            notify(titleFor(selected)..(values[selected] and " enabled" or " disabled"),"Favorites")
        end)
    end
    local profiles = section(sub(hudTab,"Widgets"),"Widget presets",2)
    local hudKeys = {"Watermark","FPS","Ping","Session time","Clock","Coordinates","Speed",
        "Active features","Crosshair","Show marker distance"}
    for _, preset in ipairs({
        {"Samuraa1","Watermark","FPS","Ping","Session time"},
        {"Minimal","FPS","Ping"},
        {"Exploration","Coordinates","Speed","Show marker distance"},
        {"Hide HUD"},
    }) do
        button(profiles, preset[1], function()
            for _, key in ipairs(hudKeys) do controls[key]:Set(table.find(preset,key) ~= nil) end
        end)
    end
    actions:Label("Ctrl + K   ·   Command Bar")
    actions:Label("V   ·   Quick Wheel")
    actions:Label("F8   ·   Stop Automation")
    button(actions,"Open Command Bar",function() if commands.Palette then commands.Palette() end end)
    divider(actions,"Session actions")
    button(actions, "Disable all", function()
        controls.Box:Set("Off")
        commands["End screenshot mode"]()
        commands["Restore skybox"]()
        commands["Stop animation"]()
        stopView()
        commands["Stop following"]()
        commands["Stop automation (F8)"]()
        for _, name in ipairs(switches) do
            if values[name] then controls[name]:Set(false) end
        end
    end)
    button(actions, "Unload hub", function() lib:Unload() end)
    local config=section(sub(quick,"Configuration"),"Saved settings",1)
    button(config,"Reset toggles and sliders",function()
        commands["Disable all"]()
        for key,value in pairs(defaults) do controls[key]:Set(value) end
    end)
    local autoLoad, initialConfig
    if type(lib.GetConfig)=="function" and type(lib.LoadConfig)=="function" then
        button(config,"Restore default settings",function()
            if not initialConfig then return notify("No default settings snapshot") end
            commands["Reset toggles and sliders"]()
            if lib:LoadConfig(initialConfig)==false then return notify("Could not restore defaults") end
            notify("Defaults restored. Saved files kept.")
        end)
    end
    if type(readfile)=="function" and type(isfile)=="function" and type(writefile)=="function" then
        local global="Samuraa1Hub/UniversalGlobal.json"
        local startup="Samuraa1Hub/UniversalStart_"..game.PlaceId..".json"
        local function loadSaved(file)
            if not isfile(file) then return notify("Save a config first") end
            local raw=readfile(file)
            if #raw>262144 or lib:LoadConfig(raw)==false then notify("Invalid config file") end
        end
        local function save(file)
            local data=lib:GetConfig()
            if not data then return notify("Unable to read settings") end
            writefile(file,data)
            notify("Settings saved")
        end
        divider(config,"Global settings")
        button(config,"Save global config",function() save(global) end)
        button(config,"Load global config",function() loadSaved(global) end)
        divider(config,"This game")
        button(config,"Autoload current setup here",function() save(startup) end)
        button(config,"Clear place autoload",function() writefile(startup,"{}") end)
        autoLoad=function()
            if isfile(startup) then
                loadSaved(startup)
                commands["Stop automation (F8)"]()
            end
        end
    else
        config:Label("File storage unavailable")
    end
    commandPalette(commands,switches,values,controls,notify)
    createSettings(window,manager,commands,copy)

    local frames, period, tickTime = 0, 0, 0
    local lines,readings = {},{}
    local captions={["Show marker distance"]="Waypoint",["Session time"]="Session"}
    local hudVisible=false
    local function line(name, value)
        if not values[name] then return end
        local key=captions[name] or name
        table.insert(lines,key)
        readings[key]=value
    end
    local function readouts(r)
        if dirtySwitches then
            dirtySwitches=false
            hudVisible=false
            for _,key in ipairs(hudKeys) do
                if values[key] and key~="Active features" and key~="Crosshair" then
                    hudVisible=true
                    break
                end
            end
            if not hudVisible then hud.frame.Visible=false end
            local enabled={}
            if values["Active features"] then
                for _,key in ipairs(switches) do
                    if values[key] then table.insert(enabled,titleFor(key)) end
                    if #enabled==12 then break end
                end
                if enabledCount>12 then table.insert(enabled,"+" .. (enabledCount-12) .. " more") end
            end
            activeList.render(enabled,nil,values["Text size"],accent,values["Panel opacity"],enabledCount)
        end
        if not hudVisible then return end
        table.clear(lines)
        line("Watermark", "UNIVERSAL")
        line("FPS", tostring(fps))
        line("Ping", ping .. " ms")
        if values["Session time"] then line("Session time", elapsed()) end
        if values.Clock then line("Clock", os.date("%H:%M:%S")) end
        if r then
            local pos = r.Position
            if values.Coordinates then line("Coordinates", string.format("%.0f  %.0f  %.0f", pos.X, pos.Y, pos.Z)) end
            if values.Speed then line("Speed", string.format("%.1f studs/s", r.AssemblyLinearVelocity.Magnitude)) end
            if values["Show marker distance"] and points[chosen] then
                local text = string.format("%s · %.0f studs", chosen, (points[chosen] - pos).Magnitude)
                line("Show marker distance", text)
            end
        end
        hud.render(lines,readings,values["Text size"],accent,values["Panel opacity"])
    end
    local function updateDetails(r)
        if watching and camera() and camera().CameraSubject ~= humanoid(watching) then stopView() end
        if not window.IsOpen then return end
        if serverTab.Active then population:SetText("Players · " .. #Players:GetPlayers()) end
        if worldTab.Active then
            local ok, mb = pcall(function() return game:GetService("Stats"):GetTotalMemoryUsageMb() end)
            memory:SetText(ok and string.format("Memory · %.0f MB", mb) or "Memory unavailable")
        end
        if playerTab.Active then statsLabel:SetText(string.format("%d deaths · %.0f studs", deaths, distance)) end
        if teleportTab.Active then
            local point = points[chosen]
            pointInfo:SetText(point and r and string.format("%.0f studs away", (point - r.Position).Magnitude) or "No marker")
        end
        if not serverTab.Active then return end
        local p = target()
        local h = humanoid(p)
        local other = root(p)
        info:SetText(p and (p.DisplayName .. " · " .. p.AccountAge .. " days") or "No player")
        local range = r and other and string.format(" · %.0f studs", (r.Position - other.Position).Magnitude) or ""
        health:SetText(h and string.format("%.0f / %.0f HP%s", h.Health, h.MaxHealth, range) or "No character")
        local tool = p and p.Character and p.Character:FindFirstChildOfClass("Tool")
        team:SetText((p and p.Team and p.Team.Name or "Neutral") .. " · " .. (tool and tool.Name or "No tool"))
    end
    connect(Run.RenderStepped, function(dt)
        frames = frames + 1
        if values["Shift lock"] then shiftLock() end
        if sprinting or values["Auto sprint"] or values["Hold Shift to sprint"] or values["Anti stuck"]
            or values["Auto walk"] or values["Anti ragdoll"]
            or values["Bunny hop"] or extraJump then
            updateMovement(not free and not Input:GetFocusedTextBox())
        end
        if free then moveCamera(dt) end
    end)
    connect(Run.Heartbeat,function(dt)
        period, tickTime = period + dt, tickTime + dt
        if tickTime < 0.15 then return end
        tickTime = 0
        local r = root(me)
        if r then
            if current() and current().FloorMaterial~=Enum.Material.Air and not values.Noclip and not values.Fly
                and not values["Air walk"] and not current().Sit and math.abs(r.AssemblyLinearVelocity.Y)<5 then
                safePosition=r.Position
            end
            if lastPosition then distance = distance + (r.Position - lastPosition).Magnitude end
            lastPosition = r.Position
        end
        if period >= 1 then
            fps = math.floor(frames/period + 0.5)
            period, frames = 0, 0
            local ok, latency = pcall(me.GetNetworkPing, me)
            if ok then ping = math.floor(latency * 1000 + 0.5) end
            updateDetails(r)
        end
        updateLabels(r)
        readouts(r)
    end)
    window:Init()
    if type(lib.GetConfig)=="function" then initialConfig=lib:GetConfig() end
    if autoLoad and not pcall(autoLoad) then notify("Could not load place settings") end
    notify("Universal mode · Ready")
end

local ok, err = pcall(start)
if not ok then
    lib:Unload()
    warn("Samuraa1 Universal | " .. tostring(err))
end
