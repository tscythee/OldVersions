-- GUI Inspector | LocalScript para Roblox Studio (experiencias autorizadas)
-- Coloque em StarterPlayer > StarterPlayerScripts e execute Play.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local existing = playerGui:FindFirstChild("DaishynGUIInspector")
if existing then existing:Destroy() end

local C = {
    bg = Color3.fromRGB(16, 17, 21), panel = Color3.fromRGB(25, 27, 34),
    border = Color3.fromRGB(52, 55, 69), text = Color3.fromRGB(239, 240, 245),
    muted = Color3.fromRGB(159, 163, 179), accent = Color3.fromRGB(145, 132, 204),
    good = Color3.fromRGB(121, 205, 159), warn = Color3.fromRGB(236, 190, 124)
}
local function new(class, parent, props)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function corner(o, r)
    new("UICorner", o, {CornerRadius = UDim.new(0, r or 8)})
end
local function stroke(o)
    new("UIStroke", o, {Color = C.border, Thickness = 1, Transparency = 0.25})
end
local gui = new("ScreenGui", playerGui, {Name = "DaishynGUIInspector", ResetOnSpawn = false, DisplayOrder = 100, ZIndexBehavior = Enum.ZIndexBehavior.Sibling})
local main = new("Frame", gui, {AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.fromScale(0.5,0.5), Size = UDim2.new(0.92,0,0.76,0), BackgroundColor3 = C.bg, BorderSizePixel = 0})
new("UISizeConstraint", main, {MaxSize = Vector2.new(720,550)})
corner(main,12); stroke(main)
local function label(parent, text, pos, size, color, font, ts)
    return new("TextLabel", parent, {Text = text, Position = pos, Size = size, BackgroundTransparency = 1, TextColor3 = color or C.text, Font = font or Enum.Font.Gotham, TextSize = ts or 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd})
end
local function button(parent, text, pos, size, bg)
    local b = new("TextButton", parent, {Text = text, Position = pos, Size = size, BackgroundColor3 = bg or C.panel, BorderSizePixel = 0, TextColor3 = C.text, TextSize = 12, Font = Enum.Font.GothamMedium, AutoButtonColor = true})
    corner(b,7); stroke(b); return b
end
label(main,"GUI INSPECTOR",UDim2.fromOffset(16,12),UDim2.new(1,-118,0,24),C.text,Enum.Font.GothamBold,18)
label(main,"Diagnostico local / somente leitura",UDim2.fromOffset(16,38),UDim2.new(1,-32,0,20),C.muted)
local minimize = button(main,"Minimizar",UDim2.new(1,-101,0,14),UDim2.fromOffset(86,28))
local bar = new("Frame",main,{Position=UDim2.fromOffset(14,66),Size=UDim2.new(1,-28,0,36),BackgroundTransparency=1})
local capture = button(bar,"1. Registrar",UDim2.fromScale(0,0),UDim2.new(0.333,-4,1,0))
local compare = button(bar,"2. Comparar",UDim2.fromScale(0.333,0),UDim2.new(0.334,-4,1,0),Color3.fromRGB(61,54,91))
local clear = button(bar,"Limpar",UDim2.fromScale(0.667,0),UDim2.new(0.333,0,1,0))
local status = label(main,"Registre a interface com o menu fechado.",UDim2.fromOffset(16,110),UDim2.new(1,-32,0,22),C.muted)
local filter = new("TextBox",main,{Position=UDim2.fromOffset(14,140),Size=UDim2.new(1,-28,0,32),BackgroundColor3=C.panel,BorderSizePixel=0,Text="",PlaceholderText="Filtrar caminho ou tipo...",PlaceholderColor3=C.muted,TextColor3=C.text,Font=Enum.Font.Gotham,TextSize=13,ClearTextOnFocus=false,TextXAlignment=Enum.TextXAlignment.Left})
corner(filter); stroke(filter); new("UIPadding",filter,{PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)})
local scroll = new("ScrollingFrame",main,{Position=UDim2.fromOffset(14,182),Size=UDim2.new(1,-28,1,-220),BackgroundColor3=C.panel,BorderSizePixel=0,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ScrollBarThickness=5,ScrollingDirection=Enum.ScrollingDirection.Y,ScrollBarImageColor3=C.accent})
corner(scroll); stroke(scroll)
local report = new("TextBox",scroll,{Position=UDim2.fromOffset(10,10),Size=UDim2.new(1,-24,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundTransparency=1,Text="Nenhuma comparacao realizada.",TextColor3=C.text,Font=Enum.Font.Code,TextSize=13,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,TextWrapped=true,MultiLine=true,ClearTextOnFocus=false,TextEditable=false})
local footer = label(main,"F6: registrar  |  F7: comparar  |  F8: ocultar/mostrar",UDim2.new(0,16,1,-30),UDim2.new(1,-32,0,22),C.muted,Enum.Font.Gotham,11)
local restore = button(gui,"Inspector",UDim2.new(0,12,0.5,-18),UDim2.fromOffset(90,36)); restore.Visible=false
local function visible(v) main.Visible=v; restore.Visible=not v end
minimize.Activated:Connect(function() visible(false) end)
restore.Activated:Connect(function() visible(true) end)

local before, rows = nil, {}
local function snap()
    local result, count = {}, 0
    for _, o in ipairs(playerGui:GetDescendants()) do
        if not o:IsDescendantOf(gui) and (o:IsA("GuiObject") or o:IsA("ScreenGui")) then
            local entry = {path=o:GetFullName(), class=o.ClassName}
            if o:IsA("GuiObject") then
                entry.state=tostring(o.Visible); entry.prop="Visible"
                entry.pos=tostring(o.Position); entry.size=tostring(o.Size)
            else
                entry.state=tostring(o.Enabled); entry.prop="Enabled"
            end
            result[o]=entry; count=count+1
        end
    end
    return result,count
end
local function render()
    local q=string.lower(filter.Text)
    local out={}
    for _, line in ipairs(rows) do
        if q=="" or string.find(string.lower(line),q,1,true) then out[#out+1]=line end
    end
    report.Text=#out>0 and table.concat(out,"\n\n") or (#rows==0 and "Nenhuma alteracao registrada." or "Nenhum resultado para o filtro.")
    scroll.CanvasPosition=Vector2.new(0,0)
end
filter:GetPropertyChangedSignal("Text"):Connect(render)
local function register()
    local n
    before,n=snap(); rows={}; filter.Text=""; render()
    status.Text="Registrado: "..n.." elementos. Abra o menu manualmente."
    status.TextColor3=C.good
    visible(false)
end
local function comparison()
    visible(true)
    if not before then status.Text="Registre primeiro (F6)."; status.TextColor3=C.warn; return end
    local after,n=snap()
    local changed={}
    local function add(rank, text) changed[#changed+1]={rank=rank,text=text} end
    for o,a in pairs(after) do
        local b=before[o]
        if not b then add(1,"[NOVO] "..a.path.." ("..a.class..")")
        else
            if a.state~=b.state then add(1,"["..a.prop.."] "..a.path.."\n"..b.state.." -> "..a.state) end
            if a.path~=b.path then add(2,"[CAMINHO] "..b.path.."\n-> "..a.path) end
            if a.pos~=b.pos then add(3,"[POSICAO] "..a.path.."\n"..tostring(b.pos).." -> "..tostring(a.pos)) end
            if a.size~=b.size then add(3,"[TAMANHO] "..a.path.."\n"..tostring(b.size).." -> "..tostring(a.size)) end
        end
    end
    for o,b in pairs(before) do
        if not after[o] then add(2,"[REMOVIDO] "..b.path) end
    end
    table.sort(changed,function(a,b) if a.rank==b.rank then return a.text<b.text end return a.rank<b.rank end)
    rows={}
    for _,v in ipairs(changed) do rows[#rows+1]=v.text end
    filter.Text=""; render()
    status.Text=#rows.." alteracoes / "..n.." elementos analisados"
    status.TextColor3=C.good
end
capture.Activated:Connect(register); compare.Activated:Connect(comparison)
clear.Activated:Connect(function() before=nil; rows={}; filter.Text=""; render(); status.Text="Registre a interface com o menu fechado."; status.TextColor3=C.muted end)
local connection=UIS.InputBegan:Connect(function(input,processed)
    if processed or UIS:GetFocusedTextBox() then return end
    if input.KeyCode==Enum.KeyCode.F6 then register()
    elseif input.KeyCode==Enum.KeyCode.F7 then comparison()
    elseif input.KeyCode==Enum.KeyCode.F8 then visible(not main.Visible) end
end)
gui.Destroying:Connect(function() connection:Disconnect() end)
