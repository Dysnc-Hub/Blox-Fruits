-- ============================================================
-- Dateko Hub | Obsidian UI (deividcomsono) - 2.5s FIX + PAUSA
-- ============================================================
local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()

local P=game:GetService("Players")
local R=game:GetService("ReplicatedStorage")
local LP=P.LocalPlayer

local function findRemote(parts)
 local cur=R
 for _,p in ipairs(parts) do cur=cur:FindFirstChild(p);if not cur then return nil end end
 return cur
end

local Cast=findRemote({"packages","Net","RF/FishingRod/Cast"})
local ReelFinish=findRemote({"packages","Net","RE/Reel/Finish"})
local ReelStart=findRemote({"packages","Net","RF/Reel/Start"})
local ReelSpeed=findRemote({"packages","Net","RE/FishingRod/ReelAnimSpeed"})

local function rnd(a,b) return a+math.random()*(b-a) end

-- ==========================================
-- CONFIGURAÇÕES (TEMPO 2.5s)
-- ==========================================
local CAST_MIN,CAST_MAX=0.8,1.2
local SHAKE_MIN,SHAKE_MAX=10,15
local REEL_DELAY=2.5  -- Tempo de clique na barra
-- ==========================================

local telOn,sel,saved=false,nil,nil
local castOn,shakeOn,reelOn=false,false,false
local SK="Posição Salva"

local L={
{"Madeira de Musgo",Vector3.new(392.83,134.58,250.39)},
{"Baía de Roslit",Vector3.new(-1471.19,133.00,655.28)},
{"Sunstone Island",Vector3.new(-925.16,134.04,-1125.12)},
{"Altar do Guardião",Vector3.new(18.84,153.09,-1019.27)},
{"Pântano de Mushgrove",Vector3.new(2550.11,132.58,-856.15)},
{"Vertigem",Vector3.new(-106.97,-731.91,1208.69)},
{"The Deeps",Vector3.new(941.78,-714.97,1266.91)},
{"Coral Bastion",Vector3.new(2460.42,-1096.09,749.26)},
{"Ruínas Colapsadas",Vector3.new(3134.37,-1101.95,1601.48)},
{"Ruínas Coroadas",Vector3.new(3121.54,-1126.79,2040.72)},
{"Música Subterrâneo",Vector3.new(2030.14,-644.93,2469.19)},
{"Calm Zone",Vector3.new(-4371.92,-11176.09,3708.25)},
{"Toxic Grove",Vector3.new(-2700.14,-311.82,-2287.74)},
{"Living Garden",Vector3.new(-2477.22,-317.67,-2873.75)},
{"Skycrest",Vector3.new(2753.76,1619.81,838.99)},
{"Ancient Island",Vector3.new(5977.33,199.50,328.27)},
}

local areaNames = {}
for _,v in ipairs(L) do table.insert(areaNames, v[1]) end
table.insert(areaNames, SK)

local function tp(p)
 local c=LP.Character;if not c then return end
 local h=c:FindFirstChildOfClass("Humanoid")
 if h and h.SeatPart then h.Sit=false;task.wait(.1) end
 local r=c:FindFirstChild("HumanoidRootPart")
 if r then r.CFrame=CFrame.new(p+Vector3.new(0,5,0));task.wait(.2) end
end

local function go(o)
 if not o or o=="" then return end
 if o==SK then if saved then tp(saved) end;return end
 for _,v in ipairs(L) do if v[1]==o then tp(v[2]);return end end
end

local rodCache=nil
local function getRod()
 if rodCache and rodCache.Parent then return rodCache end
 rodCache=nil
 local c=LP.Character;local b=LP:FindFirstChild("Backpack")
 if c then for _,t in ipairs(c:GetChildren()) do if t:IsA("Tool") and t.Name:lower():find("rod") then rodCache=t;return t end end end
 if b then for _,t in ipairs(b:GetChildren()) do if t:IsA("Tool") and t.Name:lower():find("rod") then rodCache=t;return t end end end
end

local function equip(r)
 local c=LP.Character;if not c then return false end
 if r.Parent==c then return true end
 local h=c:FindFirstChildOfClass("Humanoid");if not h then return false end
 pcall(function() h:EquipTool(r) end)
 local t=0;while r.Parent~=c and t<.15 do task.wait(.02);t=t+.02 end
 return r.Parent==c
end

local function cast()
 local c=LP.Character;if not c then return end
 local r=rodCache;if not r or r.Parent~=c then return end
 if Cast then pcall(function()
  if Cast:IsA("RemoteEvent") then Cast:FireServer(100,1)
  elseif Cast:IsA("RemoteFunction") then Cast:InvokeServer(100,true) end
 end) end
end

local function castLoop()
 while castOn do
  local r=getRod()
  if r and equip(r) then
   task.wait(rnd(0.1,0.2))
   cast()
  end
  task.wait(rnd(CAST_MIN,CAST_MAX))
 end
end

-- ============================================================
-- MIRA DO SHAKE
-- ============================================================
local function isShakeButton(d)
 if not d:IsA("GuiButton") then return false end
 local cur=d
 for _=1,8 do
  if not cur then break end
  local n=cur.Name:lower()
  if n:find("shake") or n:find("whiteflash") then return true end
  cur=cur.Parent
 end
 for _,c in ipairs(d:GetDescendants()) do
  if c:IsA("TextLabel") and string.upper(c.Text):find("SACUDIR") then return true end
 end
 return false
end

local shakeBtns={}
local function addIfShake(d)
 if isShakeButton(d) then
  for _,x in ipairs(shakeBtns) do if x==d then return end end
  table.insert(shakeBtns,d)
 end
end
local function removeIfShake(d)
 for i,b in ipairs(shakeBtns) do if b==d then table.remove(shakeBtns,i);return end end
end

local function hookRoot(root)
 if not root then return end
 root.DescendantAdded:Connect(addIfShake)
 root.DescendantRemoving:Connect(removeIfShake)
 for _,d in ipairs(root:GetDescendants()) do addIfShake(d) end
end

hookRoot(LP:FindFirstChild("PlayerGui"))
pcall(function() hookRoot(game:GetService("CoreGui")) end)

task.spawn(function()
 while true do
  task.wait(0.5)
  if #shakeBtns==0 then
   local pg=LP:FindFirstChild("PlayerGui")
   if pg then for _,d in ipairs(pg:GetDescendants()) do addIfShake(d) end end
  end
 end
end)

local function getBestShake()
 for i=#shakeBtns,1,-1 do
  local b=shakeBtns[i]
  if not b.Parent then
   table.remove(shakeBtns,i)
  elseif b.Visible and b.AbsoluteSize.X>20 and b.AbsoluteSize.Y>20 then
   return b
  end
 end
 return nil
end

-- ============================================================
-- CLIQUE (VIM)
-- ============================================================
local vok,vim=pcall(function() return game:GetService("VirtualInputManager") end)
vim=vok and vim or nil

local function doClick(btn)
 if typeof(getconnections) == "function" then
  for _, sigName in ipairs({"MouseButton1Click", "Activated", "InputBegan", "TouchTap"}) do
   local sig = btn[sigName]
   if sig then
    local ok, conns = pcall(getconnections, sig)
    if ok and conns then
     local fired = false
     for _, c in ipairs(conns) do pcall(function() c:Fire() end); fired = true end
     if fired then return end
    end
   end
  end
 end
 if vim then
  local jitterX = math.random(-5, 5)
  local jitterY = math.random(-5, 5)
  local cx = (btn.AbsolutePosition.X + (btn.AbsoluteSize.X / 2)) + jitterX
  local cy = (btn.AbsolutePosition.Y + (btn.AbsoluteSize.Y / 2)) + jitterY
  pcall(function()
   vim:SendMouseButtonEvent(cx,cy,0,true,game,1)
   task.wait(math.random(5, 15) / 1000)
   vim:SendMouseButtonEvent(cx,cy,0,false,game,1)
  end)
 end
end

-- ============================================================
-- INSTANT REEL (MODO HÍBRIDO 2.5s + PAUSA DE 1s)
-- ============================================================
local function playHybridReel()
 task.spawn(function()
  Library:Notify("Dateko Hub", "Jogando a barra por 2.5s...", 2)
  
  -- 1. Inicia o minigame (avisa o servidor)
  if ReelStart then
   task.spawn(function()
    pcall(function() 
     if ReelStart:IsA("RemoteFunction") then ReelStart:InvokeServer()
     else ReelStart:FireServer() end
    end)
   end)
  end

  local endTime = tick() + REEL_DELAY
  
  -- 2. Simula cliques na tela para enganar o anti-cheat
  while tick() < endTime do
   if vim then
    pcall(function()
     local cx = workspace.CurrentCamera.ViewportSize.X / 2
     local cy = workspace.CurrentCamera.ViewportSize.Y / 2
     -- Clica com variação para parecer humano
     vim:SendMouseButtonEvent(cx + math.random(-15,15), cy + math.random(-15,15), 0, true, game, 1)
     task.wait(0.05)
     vim:SendMouseButtonEvent(cx + math.random(-15,15), cy + math.random(-15,15), 0, false, game, 1)
    end)
   end
   task.wait(0.05) 
  end
  
  -- 3. Dispara os remotes para garantir a captura
  Library:Notify("Dateko Hub", "Enviando remote...", 1.5)
  if ReelSpeed then
   pcall(function() ReelSpeed:FireServer(999999) end)
  end
  
  task.wait(0.1)
  
  if ReelFinish then
   pcall(function() ReelFinish:FireServer() end)
  end

  -- ========================================================
  -- AQUI ESTÁ A PAUSA PARA A TELA NÃO SUMIR RÁPIDO DEMAIS
  -- ========================================================
  task.wait(1.0) 
  -- ========================================================

  -- 4. Esconde a interface do jogo
  local hideTime = tick() + 3.5
  task.spawn(function()
   while tick() < hideTime do
    local pg = LP:FindFirstChild("PlayerGui")
    if pg then
     for _, gui in ipairs(pg:GetChildren()) do
      if gui:IsA("ScreenGui") then
       local n = gui.Name:lower()
       local isSafe = n:find("obsidian") or n:find("dateko") or n:find("fisch") or n:find("inventory") or n:find("backpack") or n:find("chat") or n:find("update") or n:find("core")
       if not isSafe then
        local isMinigame = n:find("shake") or n:find("reel") or n:find("minigame") or n:find("barra") or n:find("fish") or n:find("nuke")
        if isMinigame and gui.Enabled then 
         gui.Enabled = false 
        end
       end
      end
     end
    end
    task.wait(0.05)
   end
   -- Restaura
   local pg = LP:FindFirstChild("PlayerGui")
   if pg then
    for _, gui in ipairs(pg:GetChildren()) do
     if gui:IsA("ScreenGui") then
      local n = gui.Name:lower()
      local isMinigame = n:find("shake") or n:find("reel") or n:find("minigame") or n:find("barra") or n:find("fish") or n:find("nuke")
      if isMinigame and not gui.Enabled then gui.Enabled = true end
     end
    end
   end
   Library:Notify("Dateko Hub", "Finalizado.", 2)
  end)
 end)
end

-- ============================================================
-- LOOP PRINCIPAL
-- ============================================================
local loopRunning=false
local function startLoop()
 if loopRunning then return end
 loopRunning=true
 task.spawn(function()
  local lastClick=0
  local clickDelay=1/rnd(SHAKE_MIN,SHAKE_MAX)
  
  local reelPlayed = false
  local wasShakeVisible = false

  while shakeOn or reelOn do
   local now=tick()
   local targetBtn=getBestShake()
   local inGame=targetBtn~=nil

   if inGame then
    wasShakeVisible = true
    reelPlayed = false
   else
    if wasShakeVisible and not reelPlayed then
     reelPlayed = true
     if reelOn then
      playHybridReel()
     end
    end
   end

   if shakeOn and targetBtn and (now-lastClick)>=clickDelay then
    lastClick=now
    clickDelay=1/rnd(SHAKE_MIN,SHAKE_MAX)
    doClick(targetBtn)
   end

   task.wait(0.02)
  end
  loopRunning=false
 end)
end

-- ============================================================
-- INTERFACE OBSIDIAN
-- ============================================================
local Window = Library:CreateWindow({
    Title = "Dateko Hub",
    Footer = "Fisch Edition",
    NotifySide = "Right",
    ShowCustomCursor = true,
})

local Tabs = {
    Teleporte = Window:AddTab("Teleporte", "map-pin"),
    Pescar = Window:AddTab("Pescar", "fish"),
}

local TPGroup = Tabs.Teleporte:AddLeftGroupbox("Configurações")

TPGroup:AddToggle("TPToggle", {
    Text = "Ativar Teleporte",
    Default = false,
    Callback = function(state)
        telOn = state
        if state and sel then go(sel) end
    end
})

TPGroup:AddButton({
    Text = "Salvar Posição Atual",
    Func = function()
        local c = LP.Character
        if c then
            local r = c:FindFirstChild("HumanoidRootPart")
            if r then
                saved = r.Position
                Library:Notify("Dateko Hub", "Posição Salva!", 2)
            end
        end
    end
})

TPGroup:AddDropdown("AreaDropdown", {
    Text = "Escolha a Área",
    Values = areaNames,
    Default = 1,
    Callback = function(option)
        sel = option
        if telOn then go(option) end
    end
})

TPGroup:AddButton({
    Text = "Ir para Área Selecionada",
    Func = function()
        if telOn and sel then go(sel)
        else Library:Notify("Dateko Hub", "Ative o Teleporte primeiro.", 2) end
    end
})

local FishLeft = Tabs.Pescar:AddLeftGroupbox("Auto Pesca")

FishLeft:AddToggle("AutoCast", {
    Text = "Auto Cast",
    Default = false,
    Callback = function(state)
        castOn = state
        if state then task.spawn(castLoop) end
    end
})

FishLeft:AddButton({
    Text = "Equipar Vara",
    Func = function()
        local r = getRod()
        if r then equip(r) else Library:Notify("Dateko Hub", "Nenhuma vara encontrada.", 2) end
    end
})

FishLeft:AddButton({
    Text = "Castar Agora",
    Func = function()
        local r = getRod()
        if r then equip(r); task.wait(0.1) end
        cast()
    end
})

local FishRight = Tabs.Pescar:AddRightGroupbox("Minigame")

FishRight:AddToggle("AutoShake", {
    Text = "Auto Shake (Anti-Ban)",
    Default = false,
    Callback = function(state)
        shakeOn = state
        if state then startLoop() end
    end
})

FishRight:AddToggle("InstantReel", {
    Text = "Instant Catch (Híbrido 2.5s)",
    Default = false,
    Callback = function(state)
        reelOn = state
        if state then startLoop() end
    end
})