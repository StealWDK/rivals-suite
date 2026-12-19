-- Rivals Bench 1.0.5 Winter Glass. Public game identity verified 2026-12-19.
-- Player overlays, camera aim assist, and reversible original local weapon finishes. Live testing pending.
if game.GameId ~= 6035872082 and game.PlaceId ~= 17625359962 then
    warn("[rivals] Join RIVALS by Nosniy Games first.")
    return
end
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Input=game:GetService("UserInputService")
local Workspace=game:GetService("Workspace")
local player=Players.LocalPlayer
if not player then warn("[rivals] Local player unavailable");return end
local environment=type(getgenv)=="function" and getgenv() or _G
if environment.RivalsBench and environment.RivalsBench.unload then environment.RivalsBench.unload() end
local config={esp=false,aim=false,silent=false,aimMode="Always",skins=false,wall=true,teamCheck=true,teams=false,crosshair=true,fov=140,smoothing=12,head=true}
local state={alive=true,connections={},targets={},visuals={},aimPoint=nil,status="Ready",eligible=0,inFov=0,occluded=0}
local function track(connection) state.connections[#state.connections+1]=connection end
state.aimLatched=false
state.focused=true
local function aimActive(enabled,mode,latched,held,focused)
    if not enabled or not focused then return false end
    if mode=="Always" then return true end
    if mode=="Toggle" then return latched end
    return held
end
local parent=player:FindFirstChildOfClass("PlayerGui")
if type(gethui)=="function" then local ok,result=pcall(gethui);if ok and result then parent=result end end
if not parent then warn("[rivals] GUI parent unavailable");return end
local function make(class,owner,properties)
    local instance=Instance.new(class)
    for key,value in pairs(properties) do instance[key]=value end
    instance.Parent=owner
    return instance
end
local gui=make("ScreenGui",parent,{Name="RivalsBench",ResetOnSpawn=false,IgnoreGuiInset=true,DisplayOrder=12000})
local colors={background=Color3.fromRGB(20,24,34),card=Color3.fromRGB(38,43,58),text=Color3.fromRGB(244,246,255),accent=Color3.fromRGB(170,208,255),muted=Color3.fromRGB(154,163,184),red=Color3.fromRGB(178,73,99),on=Color3.fromRGB(47,67,94)}
local panel=make("Frame",gui,{Name="Panel",Size=UDim2.fromOffset(360,509),Position=UDim2.fromOffset(35,90),BackgroundColor3=colors.background,BackgroundTransparency=0.12,BorderSizePixel=0})
make("UICorner",panel,{CornerRadius=UDim.new(0,22)})
make("UIStroke",panel,{Color=Color3.fromRGB(202,218,255),Transparency=0.62,Thickness=1})
make("UIGradient",panel,{Rotation=120,Color=ColorSequence.new(Color3.fromRGB(49,55,76),Color3.fromRGB(18,22,32))})
local scale=make("UIScale",panel,{Scale=0.9})
local glow=make("Frame",panel,{Name="GlassRim",Position=UDim2.fromOffset(-3,-3),Size=UDim2.new(1,6,1,6),BackgroundTransparency=1,BorderSizePixel=0})
make("UICorner",glow,{CornerRadius=UDim.new(0,25)})
make("UIStroke",glow,{Color=Color3.fromRGB(128,169,255),Transparency=0.9,Thickness=3})
local sheen=make("Frame",panel,{Name="HeaderSheen",Position=UDim2.fromOffset(1,1),Size=UDim2.new(1,-2,0,60),BackgroundColor3=Color3.fromRGB(224,235,255),BackgroundTransparency=0.88,BorderSizePixel=0})
make("UICorner",sheen,{CornerRadius=UDim.new(0,21)})
local sheenGradient=make("UIGradient",sheen,{Rotation=15,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(0.35,1),NumberSequenceKeypoint.new(0.5,0.25),NumberSequenceKeypoint.new(0.65,1),NumberSequenceKeypoint.new(1,1)})})
local shimmerClock=0
local function text(owner,caption,x,y,width,height,size)
    return make("TextLabel",owner,{Text=caption,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(width,height),BackgroundTransparency=1,TextColor3=colors.text,Font=Enum.Font.Gotham,TextSize=size or 13,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true})
end
local function button(owner,caption,x,y,width,height,callback)
    local control=make("TextButton",owner,{Text=caption,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(width,height),BackgroundColor3=colors.card,BackgroundTransparency=0.16,TextColor3=colors.text,Font=Enum.Font.Gotham,TextSize=12,BorderSizePixel=0,AutoButtonColor=false})
    make("UICorner",control,{CornerRadius=UDim.new(0,10)})
    make("UIStroke",control,{Color=Color3.fromRGB(190,208,255),Transparency=0.86,Thickness=1})
    track(control.MouseEnter:Connect(function() control.BackgroundTransparency=0 end))
    track(control.MouseLeave:Connect(function() control.BackgroundTransparency=0.16 end))
    track(control.Activated:Connect(function() if state.alive then local ok,err=pcall(callback);if not ok then state.status=tostring(err) end end end))
    return control
end
local heading=text(panel,"Rivals Bench",20,14,235,26,20)
heading.Font=Enum.Font.GothamMedium;heading.Active=true
local subtitle=text(panel,"RIVALS  /  1.0.5",21,39,245,15,9)
subtitle.TextColor3=colors.muted
local reopen=button(gui,"Rivals Bench",16,16,150,36,function() panel.Visible=true end)
reopen.Visible=false
local function visible(value) panel.Visible=value;reopen.Visible=not value end
track(reopen.Activated:Connect(function() visible(true) end))
button(panel,"−",313,14,28,28,function() visible(false) end)
local tabRail=make("Frame",panel,{Position=UDim2.fromOffset(18,72),Size=UDim2.fromOffset(324,34),BackgroundColor3=Color3.fromRGB(14,17,25),BackgroundTransparency=0.25,BorderSizePixel=0})
make("UICorner",tabRail,{CornerRadius=UDim.new(0,12)})
local aimPage=make("Frame",panel,{Name="AimPage",Position=UDim2.fromOffset(18,120),Size=UDim2.fromOffset(324,252),BackgroundTransparency=1})
local visualPage=make("Frame",panel,{Name="VisualPage",Position=UDim2.fromOffset(18,120),Size=UDim2.fromOffset(324,252),BackgroundTransparency=1,Visible=false})
local aimTab,visualTab
local function selectTab(name)
    aimPage.Visible=name=="Aim";visualPage.Visible=name=="Visuals"
    aimTab.BackgroundTransparency=name=="Aim" and 0 or 1
    visualTab.BackgroundTransparency=name=="Visuals" and 0 or 1
    aimTab.TextColor3=name=="Aim" and colors.text or colors.muted
    visualTab.TextColor3=name=="Visuals" and colors.text or colors.muted
end
aimTab=button(tabRail,"Aim",3,3,157,28,function() selectTab("Aim") end)
visualTab=button(tabRail,"Visuals",164,3,157,28,function() selectTab("Visuals") end)
local rows,switches={},{}
local layout={aim={aimPage,0},silent={aimPage,46},wall={aimPage,92},esp={visualPage,0},teams={visualPage,46},skins={visualPage,92},crosshair={visualPage,138}}
local function toggle(key,caption)
    local slot=layout[key]
    local row=button(slot[1],"",0,slot[2],324,42,function()
        config[key]=not config[key]
        if key=="aim" then state.aimLatched=false end
        if key=="skins" and not config.skins and state.restoreSkins then state.restoreSkins() end
    end)
    row:SetAttribute("Caption",caption)
    local captionLabel=text(row,caption,13,0,210,42,12)
    local rail=make("Frame",row,{Position=UDim2.fromOffset(266,11),Size=UDim2.fromOffset(43,22),BackgroundColor3=Color3.fromRGB(75,82,100),BorderSizePixel=0})
    make("UICorner",rail,{CornerRadius=UDim.new(1,0)})
    local knob=make("Frame",rail,{Position=UDim2.fromOffset(3,3),Size=UDim2.fromOffset(16,16),BackgroundColor3=colors.text,BorderSizePixel=0})
    make("UICorner",knob,{CornerRadius=UDim.new(1,0)})
    switches[key]={label=captionLabel,rail=rail,knob=knob}
    rows[key]=row
end
toggle("aim","Aim assist")
toggle("silent","Silent Aim")
toggle("wall","Wall check")
toggle("esp","Player ESP")
toggle("teams","Show teammates")
toggle("skins","Local skin changer")
toggle("crosshair","Crosshair & FOV circle")
text(aimPage,"TUNING",2,145,180,17,10).TextColor3=colors.muted
local fovOptions={80,140,200,280}
local smoothOptions={6,12,20,32}
local fovIndex,smoothIndex=2,2
local fovButton=button(aimPage,"",0,170,100,32,function() fovIndex=fovIndex%#fovOptions+1;config.fov=fovOptions[fovIndex] end)
local smoothButton=button(aimPage,"",112,170,100,32,function() smoothIndex=smoothIndex%#smoothOptions+1;config.smoothing=smoothOptions[smoothIndex] end)
local activationModes={"Toggle","Hold","Always"}
local activationIndex=3
local activationButton=button(aimPage,"",224,170,100,32,function()
    activationIndex=activationIndex%#activationModes+1;config.aimMode=activationModes[activationIndex];state.aimLatched=false;state.status="Aim activation: "..config.aimMode
end)
activationButton.TextSize=11
local partButton=button(aimPage,"",0,214,156,32,function() config.head=not config.head end)
local teamButton=button(aimPage,"Team check · ON",168,214,156,32,function() config.teamCheck=not config.teamCheck end)

local statusCard=make("Frame",panel,{Position=UDim2.fromOffset(18,389),Size=UDim2.fromOffset(324,57),BackgroundColor3=Color3.fromRGB(15,20,30),BackgroundTransparency=0.15,BorderSizePixel=0})
make("UICorner",statusCard,{CornerRadius=UDim.new(0,12)})
make("UIStroke",statusCard,{Color=colors.accent,Transparency=0.9,Thickness=1})
local statusLabel=text(statusCard,"",12,7,300,43,10)
statusLabel.TextColor3=colors.muted
local unload
local terminate=button(panel,"Terminate",18,462,156,30,function() unload() end)
terminate.BackgroundColor3=Color3.fromRGB(75,38,53)
terminate.TextColor3=Color3.fromRGB(255,168,187)
text(panel,"Right Shift · menu",190,462,135,30,10).TextColor3=colors.muted
local grip=button(panel,"◢",325,473,22,22,function() end)
grip.BackgroundTransparency=1;grip.TextColor3=colors.muted
selectTab("Aim")

local circle=make("Frame",gui,{Name="FOV",AnchorPoint=Vector2.new(0.5,0.5),BackgroundTransparency=1,Size=UDim2.fromOffset(280,280)})
make("UICorner",circle,{CornerRadius=UDim.new(1,0)})
make("UIStroke",circle,{Color=colors.accent,Thickness=1,Transparency=0.4})
local crosshair=text(gui,"+",0,0,20,20,21)
crosshair.AnchorPoint=Vector2.new(0.5,0.5);crosshair.TextXAlignment=Enum.TextXAlignment.Center
local drag,resize
track(heading.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then drag={input=input,start=input.Position,position=panel.Position};resize=nil end
end))
track(grip.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then resize={input=input,start=input.Position,scale=scale.Scale};drag=nil end
end))
track(Input.InputChanged:Connect(function(input)
    if input.UserInputType~=Enum.UserInputType.MouseMovement and input.UserInputType~=Enum.UserInputType.Touch then return end
    if resize then scale.Scale=math.clamp(resize.scale+math.max((input.Position.X-resize.start.X)/360,(input.Position.Y-resize.start.Y)/509),0.6,1.3)
    elseif drag then
        local delta=input.Position-drag.start
        panel.Position=UDim2.fromOffset(math.max(0,drag.position.X.Offset+delta.X),math.max(0,drag.position.Y.Offset+delta.Y))
    end
end))
track(Input.InputEnded:Connect(function(input)
    if resize and input.UserInputType==resize.input.UserInputType then resize=nil end
    if drag and input.UserInputType==drag.input.UserInputType then drag=nil end
end))
track(Input.WindowFocusReleased:Connect(function() drag=nil;resize=nil;state.aimPoint=nil;state.aimLatched=false;state.focused=false end))
track(Input.WindowFocused:Connect(function() state.focused=true end))
local function rootOf(model)
    return model and (model:FindFirstChild("UpperTorso") or model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart or model:FindFirstChild("Head"))
end
local function faction(model,owner)
    local team=model and (model:GetAttribute("TeamId") or model:GetAttribute("TeamName") or model:GetAttribute("Faction") or model:GetAttribute("Team"))
    if team~=nil then return tostring(team) end
    if owner then
        team=owner:GetAttribute("TeamId") or owner:GetAttribute("TeamName") or owner:GetAttribute("Faction")
        if team~=nil then return tostring(team) end
        if not owner.Neutral and owner.Team then return tostring(owner.Team) end
    end
    return team and tostring(team) or nil
end
local function enemy(target)
    if not config.teamCheck then return true end
    local ours=faction(player.Character,player)
    local theirs=faction(target.model,target.owner)
    if ours~=nil and theirs~=nil then return ours~=theirs end
    return true
end
local function living(model)
    if not model.Parent then return false end
    if model:GetAttribute("Alive")==false then return false end
    local humanoid=model:FindFirstChildOfClass("Humanoid")
    if humanoid then return humanoid.Health>0 end
    local health=model:GetAttribute("Health")
    return type(health)=="number" and health>0
end
local scanRunning=false
local function scan()
    if scanRunning then return end
    scanRunning=true
    task.spawn(function()
        local ok,err=pcall(function()
            local targets,known,owners={},{},{}
            local online=Players:GetPlayers()
            state.playersSeen=#online
            for _,other in ipairs(online) do
                owners[other.Name]=other
                if other~=player and other.Character then
                    targets[#targets+1]={model=other.Character,owner=other,kind="Player"}
                    known[other.Character]=true
                end
            end
            local queue,index={Workspace},1
            while index<=#queue and index<=5000 and state.alive do
                local node=queue[index];index=index+1
                if node~=Workspace.CurrentCamera and node~=player.Character then
                    if node:IsA("Model") and not known[node] and node.Name~=player.Name then
                        local root=rootOf(node)
                        local health=node:FindFirstChildOfClass("Humanoid")
                        if root and (health or type(node:GetAttribute("Health"))=="number") then
                            local owner=owners[node.Name]
                            if not owner then
                                local id=node:GetAttribute("UserId") or node:GetAttribute("PlayerUserId")
                                if id then for _,candidate in ipairs(online) do if candidate.UserId==id then owner=candidate;break end end end
                            end
                            -- Display mannequins and practice dummies are not player opponents.
                            if owner and owner~=player then targets[#targets+1]={model=node,owner=owner,kind="Player"};known[node]=true end
                        end
                    end
                    for _,child in ipairs(node:GetChildren()) do if #queue<5000 then queue[#queue+1]=child end end
                end
                if index%100==0 then task.wait() end
            end
            if state.alive then state.targets=targets end
        end)
        if not ok then state.status="Target scan: "..tostring(err) end
        scanRunning=false
    end)
end
local function clearVisual(model)
    local entry=state.visuals[model]
    if entry then entry.highlight:Destroy();entry.billboard:Destroy();state.visuals[model]=nil end
end
local function updateVisuals()
    local localRoot=rootOf(player.Character)
    local kept,count={},0
    for _,target in ipairs(state.targets) do
        local root=rootOf(target.model)
        local enabled=target.kind=="Player" and config.esp
        if enabled and root and localRoot and count<45 and (target.kind=="Vehicle" or living(target.model))
            and (config.teams or enemy(target)) and (root.Position-localRoot.Position).Magnitude<=5000 then
            count=count+1;kept[target.model]=true
            local entry=state.visuals[target.model]
            if not entry then
                local highlight=make("Highlight",gui,{Adornee=target.model,FillTransparency=0.8,OutlineTransparency=0,DepthMode=Enum.HighlightDepthMode.AlwaysOnTop})
                local billboard=make("BillboardGui",gui,{Adornee=root,AlwaysOnTop=true,Size=UDim2.fromOffset(180,42),StudsOffset=Vector3.new(0,3,0),MaxDistance=5000})
                local caption=text(billboard,"",0,0,180,42,11);caption.TextXAlignment=Enum.TextXAlignment.Center
                entry={highlight=highlight,billboard=billboard,caption=caption};state.visuals[target.model]=entry
            end
            entry.billboard.Adornee=root
            entry.highlight.FillColor=target.kind=="Vehicle" and Color3.fromRGB(255,191,83) or Color3.fromRGB(255,100,110)
            local humanoid=target.model:FindFirstChildOfClass("Humanoid")
            entry.caption.Text=target.model.Name.." · "..math.floor((root.Position-localRoot.Position).Magnitude).." studs"..(humanoid and ("\n"..math.ceil(humanoid.Health).." HP") or "")
        end
    end
    for model in pairs(state.visuals) do if not kept[model] then clearVisual(model) end end
end
local function pickTarget(camera,radius)
    radius=radius or config.fov
    local selected,best=nil,radius*radius
    state.eligible=0;state.inFov=0;state.occluded=0
    local centre=camera.ViewportSize/2
    for _,target in ipairs(state.targets) do
        if target.kind~="Vehicle" and enemy(target) and living(target.model) then
            state.eligible=state.eligible+1
            local part=config.head and target.model:FindFirstChild("Head") or rootOf(target.model)
            part=part or rootOf(target.model)
            if part then
                local screen,onScreen=camera:WorldToViewportPoint(part.Position)
                local distance=(screen.X-centre.X)^2+(screen.Y-centre.Y)^2
                if onScreen and screen.Z>0 and distance<best then
                    state.inFov=state.inFov+1
                    local parameters=RaycastParams.new()
                    parameters.FilterType=Enum.RaycastFilterType.Exclude
                    local excluded={camera,target.model}
                    if player.Character then excluded[#excluded+1]=player.Character end
                    parameters.FilterDescendantsInstances=excluded
                    parameters.RespectCanCollide=true
                    local hit=config.wall and Workspace:Raycast(camera.CFrame.Position,part.Position-camera.CFrame.Position,parameters)
                    if not hit or hit.Instance:IsDescendantOf(target.model) then selected=part;best=distance
                    else state.occluded=state.occluded+1 end
                end
            end
        end
    end
    return selected
end
local finishes={
    {name="Frost",color=Color3.fromRGB(149,208,248),material=Enum.Material.Glass,reflectance=0.12},
    {name="Cherry",color=Color3.fromRGB(185,48,87),material=Enum.Material.SmoothPlastic,reflectance=0.15},
    {name="Gold",color=Color3.fromRGB(225,177,67),material=Enum.Material.Metal,reflectance=0.22},
    {name="Obsidian",color=Color3.fromRGB(33,29,48),material=Enum.Material.Metal,reflectance=0.18},
}
local skinIndex=1
local originalAppearance={}
local activePartSources={}
local appearanceCount=0
local function restoreAppearance(part,entry)
    for _,clone in ipairs(entry.skinClones or {}) do pcall(function() clone:Destroy() end) end
    pcall(function()
        part.Color=entry.color;part.Material=entry.material;part.Reflectance=entry.reflectance
        if entry.texture~=nil then part.TextureID=entry.texture end
    end)
    for _,appearance in ipairs(entry.surfaces) do
        if part.Parent then pcall(function() appearance.Parent=part end)
        else pcall(function() appearance:Destroy() end) end
    end
    for decal,transparency in pairs(entry.decals) do pcall(function() decal.Transparency=transparency end) end
end
local function restoreSkins()
    for part,entry in pairs(originalAppearance) do restoreAppearance(part,entry) end
    originalAppearance={};activePartSources={};appearanceCount=0;state.skinParts=0
end
state.restoreSkins=restoreSkins
local function applyFinish(part)
    local name=part.Name:lower()
    local ancestor=part.Parent
    for _=1,6 do
        if not ancestor then break end
        local ancestorName=ancestor.Name:lower()
        if ancestorName:find("arm",1,true) or ancestorName:find("hand",1,true) or ancestorName:find("sleeve",1,true) then return end
        ancestor=ancestor.Parent
    end
    if name:find("arm",1,true) or name:find("hand",1,true) or name=="humanoidrootpart" or part.Transparency>=1 then return end
    local entry=originalAppearance[part]
    if not entry then
        if appearanceCount>=350 then return end
        entry={color=part.Color,material=part.Material,reflectance=part.Reflectance,surfaces={},decals={}}
        if part:IsA("MeshPart") then entry.texture=part.TextureID end
        for _,child in ipairs(part:GetChildren()) do
            if child:IsA("SurfaceAppearance") then entry.surfaces[#entry.surfaces+1]=child
            elseif child:IsA("Decal") or child:IsA("Texture") then entry.decals[child]=child.Transparency end
        end
        originalAppearance[part]=entry;appearanceCount=appearanceCount+1
    end
    if entry.applied==skinIndex then return end
    local finish=finishes[skinIndex]
    part.Color=finish.color;part.Material=finish.material;part.Reflectance=finish.reflectance
    if entry.texture~=nil then part.TextureID="" end
    for _,appearance in ipairs(entry.surfaces) do appearance.Parent=nil end
    for decal in pairs(entry.decals) do decal.Transparency=1 end
    entry.applied=skinIndex
end
local sourceForPart,applyAssetAppearance
local function skinStep()
    if not config.skins then return end
    for part,entry in pairs(originalAppearance) do
        if not part.Parent then restoreAppearance(part,entry);originalAppearance[part]=nil;appearanceCount=appearanceCount-1 end
    end
    local viewModels=Workspace:FindFirstChild("ViewModels")
    local firstPerson=viewModels and viewModels:FindFirstChild("FirstPerson")
    local camera=Workspace.CurrentCamera
    local roots={}
    if firstPerson then roots[#roots+1]=firstPerson end
    if camera then
        for _,child in ipairs(camera:GetChildren()) do
            local name=child.Name:lower()
            if child:IsA("Model") and (name:find("viewmodel",1,true) or name:find("weapon",1,true)) then roots[#roots+1]=child end
        end
    end
    local count=0
    for _,root in ipairs(roots) do
        local queue,index={root},1
        while index<=#queue and index<=500 do
            local node=queue[index];index=index+1
            if node:IsA("BasePart") then
                local source=sourceForPart and sourceForPart(node)
                local ok
                if source then ok=pcall(applyAssetAppearance,node,source)
                else ok=pcall(applyFinish,node) end
                if ok and originalAppearance[node] then count=count+1 end
            end
            for _,child in ipairs(node:GetChildren()) do if #queue<500 then queue[#queue+1]=child end end
        end
    end
    state.skinParts=count
end
local skinButton=button(visualPage,"",0,186,324,34,function() skinIndex=skinIndex%#finishes+1 end)

local selectedWeapon=1
local selectedAsset=1
local activeSkinAssets={}
local skinWeapons,skinAssets={},{}
local skinCatalogueAt=-100
local function cleanName(name) return tostring(name):lower():gsub("[^%w]","") end
local function scanSkinCatalogue()
    skinWeapons={};skinAssets={}
    local scripts=player:FindFirstChild("PlayerScripts")
    local assets=scripts and scripts:FindFirstChild("Assets")
    local models=assets and assets:FindFirstChild("ViewModels")
    local weapons=models and models:FindFirstChild("Weapons")
    if weapons then
        for _,weapon in ipairs(weapons:GetChildren()) do
            if weapon:IsA("Model") then skinWeapons[#skinWeapons+1]=weapon.Name end
        end
    end
    if models then
        local queue,index={models},1
        while index<=#queue and index<2500 do
            local node=queue[index];index=index+1
            if node~=weapons and node:IsA("Model") and node.Parent~=weapons then
                skinAssets[#skinAssets+1]={name=node.Parent.Name.." / "..node.Name,model=node}
            elseif node~=weapons then
                for _,child in ipairs(node:GetChildren()) do if #queue<2500 then queue[#queue+1]=child end end
            end
        end
    end
    table.sort(skinWeapons)
    table.sort(skinAssets,function(a,b) return a.name<b.name end)
    selectedWeapon=math.max(1,math.min(selectedWeapon,#skinWeapons))
    selectedAsset=1
    skinCatalogueAt=os.clock()
end
sourceForPart=function(part)
    local name=part.Name:lower()
    if name:find("arm",1,true) or name:find("hand",1,true) then return nil end
    local first=Workspace:FindFirstChild("ViewModels")
    first=first and first:FindFirstChild("FirstPerson")
    local model=part
    while model and model.Parent and model.Parent~=first and model.Parent~=Workspace.CurrentCamera do model=model.Parent end
    if not model or not model.Parent then return nil end
    local weaponName=model.Name:match("^"..player.Name:gsub("([^%w])","%%%1").."%s+%-%s+(.+)$") or model:GetAttribute("WeaponName") or model.Name
    local selection=activeSkinAssets[cleanName(weaponName)]
    if not selection then return nil end
    local root=selection.model
    if not root.Parent then return nil end
    local queue,index={root},1
    while index<=#queue and index<350 do
        local node=queue[index];index=index+1
        if node:IsA("BasePart") and cleanName(node.Name)==cleanName(part.Name) then return node end
        for _,child in ipairs(node:GetChildren()) do if #queue<350 then queue[#queue+1]=child end end
    end
    return nil
end
applyAssetAppearance=function(part,source)
    local existing=originalAppearance[part]
    if not existing then
        applyFinish(part)
        existing=originalAppearance[part]
    end
    if not existing or activePartSources[part]==source then return end
    local clones=existing.skinClones or {}
    for _,clone in ipairs(clones) do clone:Destroy() end
    existing.skinClones={}
    part.Color=source.Color;part.Material=source.Material;part.Reflectance=source.Reflectance
    if part:IsA("MeshPart") and source:IsA("MeshPart") then part.TextureID=source.TextureID end
    for _,child in ipairs(source:GetChildren()) do
        if child:IsA("SurfaceAppearance") or child:IsA("Decal") or child:IsA("Texture") then
            local clone=child:Clone()
            if clone then clone.Parent=part;existing.skinClones[#existing.skinClones+1]=clone end
        end
    end
    activePartSources[part]=source
end
local function filteredSkins(query)
    local result={}
    query=query:lower()
    for _,entry in ipairs(skinAssets) do
        if entry.name:lower():find(query,1,true) then result[#result+1]=entry end
    end
    return result
end
local browser=make("Frame",gui,{Name="SkinBrowser",Size=UDim2.fromOffset(330,284),Position=UDim2.fromOffset(405,90),BackgroundColor3=colors.background,BackgroundTransparency=0.08,BorderSizePixel=0,Visible=false})
make("UICorner",browser,{CornerRadius=UDim.new(0,16)})
make("UIStroke",browser,{Color=colors.accent,Transparency=0.65,Thickness=1})
text(browser,"LOADED SKINS",16,12,245,24,15)
button(browser,"−",288,12,26,24,function() browser.Visible=false end)
local search=make("TextBox",browser,{Position=UDim2.fromOffset(16,46),Size=UDim2.fromOffset(298,30),Text="",PlaceholderText="Search skin name or case",ClearTextOnFocus=false,BackgroundColor3=colors.card,TextColor3=colors.text,Font=Enum.Font.Gotham,TextSize=12,BorderSizePixel=0})
local weaponButton=button(browser,"Scan weapons",16,86,298,30,function() selectedWeapon=selectedWeapon%math.max(1,#skinWeapons)+1 end)
local assetLabel=text(browser,"",16,124,298,34,11)
button(browser,"Previous",16,164,143,28,function() local entries=filteredSkins(search.Text);selectedAsset=(selectedAsset-2)%math.max(1,#entries)+1 end)
button(browser,"Next",171,164,143,28,function() local entries=filteredSkins(search.Text);selectedAsset=selectedAsset%math.max(1,#entries)+1 end)
button(browser,"Apply locally",16,202,143,30,function()
    local entries=filteredSkins(search.Text)
    local entry=entries[selectedAsset]
    local weapon=skinWeapons[selectedWeapon]
    if not entry or not weapon then state.status="No loaded weapon or skin selected";return end
    restoreSkins()
    activePartSources={}
    activeSkinAssets[cleanName(weapon)]=entry
    config.skins=true
    state.status="Local texture skin set for "..weapon
end)
button(browser,"Restore all",171,202,143,30,function()
    activeSkinAssets={};activePartSources={};restoreSkins();config.skins=false
end)
button(browser,"Refresh assets",16,242,143,26,scanSkinCatalogue)
text(browser,"Matching weapon parts only",171,242,143,26,10).TextColor3=colors.muted
local function updateSkinBrowser()
    if not browser.Visible then return end
    if os.clock()-skinCatalogueAt>10 then scanSkinCatalogue() end
    local entries=filteredSkins(search.Text)
    if selectedAsset>#entries then selectedAsset=1 end
    weaponButton.Text="Weapon · "..(skinWeapons[selectedWeapon] or "none loaded")
    assetLabel.Text=#entries>0 and (selectedAsset.."/"..#entries.." · "..entries[selectedAsset].name) or "No matching skins loaded"
end
button(visualPage,"Browse loaded skins",0,226,324,26,function() browser.Visible=not browser.Visible;if browser.Visible then scanSkinCatalogue() end end)

local silentBridge=environment.RivalsBenchRayBridge or {handler=nil}
state.silentAvailable=environment.RivalsBenchRayBridge~=nil
state.silentReason=state.silentAvailable and "Existing ray hook ready" or "Not initialized"
state.silentRays=0
state.redirectedRays=0
local function rewriteShot(origin,direction)
    if config.silent then state.observedRays=(state.observedRays or 0)+1 end
    if not state.alive or not config.silent or not state.focused or not state.firing or not state.silentPoint then return nil end
    if typeof(origin)~="Vector3" or typeof(direction)~="Vector3" or not state.cameraOrigin then return nil end
    if direction.Magnitude<20 or (origin-state.cameraOrigin).Magnitude>25 then return nil end
    state.silentRays=state.silentRays+1
    local point=state.silentTarget and state.silentTarget.Parent and state.silentTarget.Position or state.silentPoint
    local delta=point-origin
    if delta.Magnitude<0.01 or delta.Magnitude>direction.Magnitude then return nil end
    -- Limit changes to forward weapon-length rays while the fire button is down.
    if direction.Unit:Dot(delta.Unit)<math.cos(math.rad(25)) then return nil end
    state.redirectedRays=state.redirectedRays+1
    return delta.Unit*direction.Magnitude
end
silentBridge.handler=rewriteShot
local ownedSilentHandler=rewriteShot
local function installSilent()
    if state.silentAvailable then return end
    if type(checkcaller)~="function" then state.silentReason="Executor missing checkcaller";return end
    local function attempt(mode)
        local original
        local callback=function(owner,...)
            local intercept=owner==Workspace and (mode=="Direct" or getnamecallmethod()=="Raycast")
            if intercept and not checkcaller() and silentBridge.handler then
                local arguments=table.pack(...)
                local ok,changed=pcall(silentBridge.handler,arguments[1],arguments[2])
                if ok and changed then
                    arguments[2]=changed
                    return original(owner,table.unpack(arguments,1,arguments.n))
                end
            end
            return original(owner,...)
        end
        local ok,err=pcall(function()
            local wrapped=type(newcclosure)=="function" and newcclosure(callback) or callback
            if mode=="Direct" then original=hookfunction(Workspace.Raycast,wrapped)
            else original=hookmetamethod(game,"__namecall",wrapped) end
            assert(type(original)=="function","Hook did not return original function")
        end)
        if ok then
            environment.RivalsBenchRayBridge=silentBridge
            state.silentAvailable=true;state.silentReason=mode.." ray hook ready"
        else state.silentReason=tostring(err):sub(1,150) end
    end
    if type(hookfunction)=="function" then attempt("Direct") end
    if not state.silentAvailable and type(hookmetamethod)=="function" and type(getnamecallmethod)=="function" then attempt("Namecall") end
    if not state.silentAvailable and state.silentReason=="Not initialized" then state.silentReason="Executor lacks raycast hook support" end
end
installSilent()

-- RIVALS Utility uses an endpoint and range rather than a direction vector.
-- Keep the original result construction and all optional arguments intact.
local utilityBridge=environment.RivalsBenchUtilityBridge
local utilityOk,utilityError=pcall(function()
    local storage=game:GetService("ReplicatedStorage")
    local modules=storage:FindFirstChild("Modules")
    local module=modules and modules:FindFirstChild("Utility")
    if not module then return end
    local utility=require(module)
    if type(utility)~="table" or type(utility.Raycast)~="function" then return end
    if not utilityBridge or utilityBridge.utility~=utility or utility.Raycast~=utilityBridge.wrapper then
        local bridge={utility=utility,original=utility.Raycast}
        bridge.wrapper=function(self,origin,endpoint,range,...)
            if bridge.handler and typeof(origin)=="Vector3" and typeof(endpoint)=="Vector3" and type(range)=="number" then
                local delta=endpoint-origin
                if delta.Magnitude>0.001 then
                    local ok,direction=pcall(bridge.handler,origin,delta.Unit*range)
                    if ok and direction then endpoint=origin+direction end
                end
            end
            return bridge.original(self,origin,endpoint,range,...)
        end
        utility.Raycast=bridge.wrapper
        utilityBridge=bridge
        environment.RivalsBenchUtilityBridge=bridge
    end
    utilityBridge.handler=rewriteShot
    state.silentAvailable=true
    state.silentReason="Utility endpoint adapter ready"
    state.utilityAvailable=true
end)
if not utilityOk then state.utilityError=tostring(utilityError):sub(1,120) end

local aimBinding="RivalsBenchAim_"..tostring(player.UserId)
unload=function()
    if not state.alive then return end
    state.alive=false;state.aimPoint=nil;state.silentPoint=nil;state.silentTarget=nil
    RunService:UnbindFromRenderStep(aimBinding)
    if silentBridge.handler==ownedSilentHandler then silentBridge.handler=nil end
    if utilityBridge and utilityBridge.handler==ownedSilentHandler then utilityBridge.handler=nil end
    restoreSkins()
    for _,connection in ipairs(state.connections) do connection:Disconnect() end
    for model in pairs(state.visuals) do clearVisual(model) end
    gui:Destroy()
    if environment.RivalsBench and environment.RivalsBench.state==state then environment.RivalsBench=nil end
end
track(Input.InputBegan:Connect(function(input,processed)
    if processed or Input:GetFocusedTextBox() then return end
    if input.UserInputType==Enum.UserInputType.MouseButton2 and config.aim and config.aimMode=="Toggle" then
        state.aimLatched=not state.aimLatched
        state.status="Aim tracking "..(state.aimLatched and "ON" or "OFF")
    elseif input.KeyCode==Enum.KeyCode.RightShift then visible(not panel.Visible)
    elseif input.KeyCode==Enum.KeyCode.End then unload() end
end))
RunService:BindToRenderStep(aimBinding,Enum.RenderPriority.Camera.Value+10,function(dt)
    local camera=Workspace.CurrentCamera
    if not state.alive or not camera or not state.aimPoint then return end
    if aimActive(config.aim,config.aimMode,state.aimLatched,Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2),state.focused) then
        camera.CFrame=camera.CFrame:Lerp(CFrame.lookAt(camera.CFrame.Position,state.aimPoint),1-math.exp(-config.smoothing*dt))
    end
end)
local visualClock,targetClock=0,0
state.nextScan=0
track(RunService.RenderStepped:Connect(function(dt)
    local camera=Workspace.CurrentCamera
    if not state.alive or not camera then return end
    targetClock=targetClock+dt;visualClock=visualClock+dt
    if panel.Visible then
        shimmerClock=(shimmerClock+math.min(dt,0.1)*0.075)%1
        sheenGradient.Offset=Vector2.new(shimmerClock*2-1,0)
    end
    state.cameraOrigin=camera.CFrame.Position
    state.firing=state.focused and Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
    local centre=camera.ViewportSize/2
    local radius=config.fov
    circle.Position=UDim2.fromOffset(centre.X,centre.Y);circle.Size=UDim2.fromOffset(radius*2,radius*2)
    circle.Visible=config.crosshair;crosshair.Visible=config.crosshair
    crosshair.Position=UDim2.fromOffset(centre.X,centre.Y)
    if targetClock>=0.025 then
        targetClock=0
        local canTarget=state.focused and not Input:GetFocusedTextBox()
        local target=config.aim and canTarget and pickTarget(camera,config.fov)
        state.aimPoint=target and target.Position or nil
        local silentTarget=config.silent and canTarget and pickTarget(camera,config.fov)
        state.silentTarget=silentTarget or nil
        state.silentPoint=silentTarget and silentTarget.Position or nil
    end
    if visualClock>=0.2 then
        visualClock=0
        local ok,err=pcall(updateVisuals)
        if not ok then state.status=tostring(err) end
        for key,row in pairs(rows) do
            local mode=config[key] and "ON" or "OFF"
            if key=="silent" and config.silent and not state.silentAvailable then mode="UNSUPPORTED" end
            local sw=switches[key]
            local pending=mode~="ON" and mode~="OFF"
            local caption=row:GetAttribute("Caption")
            local newText=caption..(pending and (" · "..mode) or "")
            if sw.label.Text~=newText then sw.label.Text=newText end
            if sw.mode~=mode then
                sw.mode=mode
                sw.rail.BackgroundColor3=mode=="ON" and Color3.fromRGB(113,165,235) or (pending and Color3.fromRGB(169,128,63) or Color3.fromRGB(75,82,100))
                sw.knob.Position=UDim2.fromOffset(mode=="ON" and 24 or 3,3)
                row.BackgroundColor3=mode=="ON" and colors.on or colors.card
            end
        end
        fovButton.Text="FOV · "..math.floor(radius).." px";smoothButton.Text="Speed · "..config.smoothing
        activationButton.Text=config.aimMode=="Toggle" and ("Toggle · "..(state.aimLatched and "ON" or "OFF")) or config.aimMode
        partButton.Text="Target · "..(config.head and "Head" or "Torso")
        teamButton.Text="Team check · "..(config.teamCheck and "ON" or "OFF")
        local skinOk,skinError=pcall(skinStep)
        if not skinOk then state.status="Skin update: "..tostring(skinError) end
        updateSkinBrowser()
        skinButton.Text="Finish · "..finishes[skinIndex].name.." · local appearance"
        local activity=state.status
        if config.aim or config.silent then
            if not state.focused then activity="Paused · focus the Roblox window"
            elseif Input:GetFocusedTextBox() then activity="Paused · close the text input"
            elseif #state.targets==0 then activity="No player opponents · join a duel"
            elseif state.eligible==0 then activity="No living enemies · check match teams"
            elseif state.occluded>0 and not state.aimPoint and not state.silentPoint then activity="Target blocked by geometry"
            elseif not state.aimPoint and not state.silentPoint then activity="No enemy inside the FOV circle"
            elseif config.aim and not aimActive(true,config.aimMode,state.aimLatched,Input:IsMouseButtonPressed(Enum.UserInputType.MouseButton2),true) then activity=config.aimMode=="Toggle" and "Right click to activate aim" or "Hold right click to activate aim"
            else activity="Target acquired" end
        end
        local details=config.silent and (state.silentAvailable and (" · calls "..(state.observedRays or 0).." / redirects "..state.redirectedRays) or (" · "..state.silentReason)) or ""
        statusLabel.Text=string.format("%d opponents · %d eligible · %d blocked\n%s%s",#state.targets,state.eligible,state.occluded,activity,details)
        if (config.aim or config.silent) and os.clock()>=(state.nextDiagnostic or 0) and (state.diagnosticCount or 0)<18 then
            state.nextDiagnostic=os.clock()+5;state.diagnosticCount=(state.diagnosticCount or 0)+1
            print("[rivals:match] "..statusLabel.Text:gsub("\n"," | ").." | aim selected="..tostring(state.aimPoint~=nil).." | silent selected="..tostring(state.silentPoint~=nil).." | activation="..config.aimMode.." | latched="..tostring(state.aimLatched))
        end

    end
end))
task.spawn(function()
    while state.alive do
        if os.clock()>=state.nextScan then
            state.nextScan=os.clock()+3
            scan()
        end
        task.wait(0.25)
    end
end)
environment.RivalsBench={config=config,state=state,unload=unload}
print("[rivals] v1.0.5 Winter Glass loaded. Right Shift: menu. End: terminate. Aim activation defaults to Always when enabled.")
