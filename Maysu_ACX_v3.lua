-- Maysu Loader v3.0 | Anime Crusaders X
-- by Pusat331 | github.com/Pusat331/maysu-loader

local function showError(err)
    pcall(function()
        local p = game:GetService("Players").LocalPlayer
        local sg = Instance.new("ScreenGui")
        sg.Parent = p.PlayerGui
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0,400,0,80)
        f.Position = UDim2.new(0,10,0,10)
        f.BackgroundColor3 = Color3.fromRGB(150,0,0)
        f.Parent = sg
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1,0,1,0)
        t.Text = "HATA: "..tostring(err)
        t.TextColor3 = Color3.fromRGB(255,255,255)
        t.TextSize = 11
        t.Font = Enum.Font.Gotham
        t.BackgroundTransparency = 1
        t.TextWrapped = true
        t.Parent = f
    end)
end

local ok, err = pcall(function()

repeat task.wait() until game:IsLoaded()

local player = game:GetService("Players").LocalPlayer
repeat task.wait() until player

-- ══ DOUBLE RUN KORUMASI ══
_G.MaysuRunning = true

-- ══ SERVİSLER ══
local TweenService    = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService      = game:GetService("RunService")
local RS              = game:GetService("ReplicatedStorage")

-- ══ REMOTE INVOKE ══
local function invoke(name, ...)
    local ok, res = pcall(function()
        local ep = RS:FindFirstChild("endpoints")
        if not ep then return end
        local c2s = ep:FindFirstChild("client_to_server")
        if not c2s then return end
        local rf = c2s:FindFirstChild(name)
        if not rf then return end
        if rf:IsA("RemoteFunction") then
            return rf:InvokeServer(...)
        elseif rf:IsA("RemoteEvent") then
            rf:FireServer(...)
        end
    end)
    return ok and res or nil
end

-- ══ AYARLAR ══
local cfg = {
    autoFarm    = false,
    autoPlay    = false,
    antiAFK     = false,
    skipWave    = false,
    autoUpgrade = false,
    autoRedeem  = false,
    autoCook    = false,
}

-- ══ GUI PARENT (CoreGui > PlayerGui) ══
local function getParent()
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return player.PlayerGui
end

-- Eskiyi sil
pcall(function()
    for _, p in ipairs({game:GetService("CoreGui"), player.PlayerGui}) do
        local old = p:FindFirstChild("MaysuHub")
        if old then old:Destroy() end
    end
end)

-- ══ EKRAN GUI ══
local sg = Instance.new("ScreenGui")
sg.Name = "MaysuHub"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 1000
sg.Parent = getParent()

-- ══ RENKLER ══
local BG     = Color3.fromRGB(13, 15, 25)
local SIDE   = Color3.fromRGB(18, 20, 35)
local CARD   = Color3.fromRGB(26, 30, 52)
local ACCENT = Color3.fromRGB(66, 135, 245)
local GREEN  = Color3.fromRGB(50, 160, 100)
local RED    = Color3.fromRGB(180, 60, 60)
local WHITE  = Color3.fromRGB(230, 235, 255)
local DIM    = Color3.fromRGB(120, 130, 165)
local TOGON  = Color3.fromRGB(50, 200, 100)
local TOGOFF = Color3.fromRGB(55, 60, 90)

-- ══ YARDIMCI FONKSİYONLAR ══
local function cr(n, p)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, n)
    c.Parent = p
    return c
end

local function pad(t,b,l,r,p)
    local u = Instance.new("UIPadding")
    u.PaddingTop    = UDim.new(0,t)
    u.PaddingBottom = UDim.new(0,b)
    u.PaddingLeft   = UDim.new(0,l)
    u.PaddingRight  = UDim.new(0,r)
    u.Parent = p
end

local function tw(obj, goals, t)
    TweenService:Create(obj, TweenInfo.new(t or 0.18, Enum.EasingStyle.Quad), goals):Play()
end

-- ══ ANA PENCERE ══
local W, H = 500, 400
local win = Instance.new("Frame")
win.Name = "Window"
win.Size = UDim2.new(0, W, 0, H)
win.Position = UDim2.new(0, 10, 0, 10)
win.BackgroundColor3 = BG
win.BorderSizePixel = 0
win.ClipsDescendants = true
win.Parent = sg
cr(12, win)

-- stroke
local stk = Instance.new("UIStroke")
stk.Color = Color3.fromRGB(40,50,80)
stk.Thickness = 1.5
stk.Parent = win

-- ══ TITLE BAR ══
local bar = Instance.new("Frame")
bar.Size = UDim2.new(1,0,0,42)
bar.BackgroundColor3 = SIDE
bar.BorderSizePixel = 0
bar.Parent = win

-- title
local ttl = Instance.new("TextLabel")
ttl.Text = "⚡ MAYSU LOADER"
ttl.Font = Enum.Font.GothamBold
ttl.TextSize = 15
ttl.TextColor3 = WHITE
ttl.BackgroundTransparency = 1
ttl.Position = UDim2.new(0, 14, 0, 0)
ttl.Size = UDim2.new(0, 220, 1, 0)
ttl.TextXAlignment = Enum.TextXAlignment.Left
ttl.Parent = bar

-- subtitle
local sub = Instance.new("TextLabel")
sub.Text = "Anime Crusaders X"
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextColor3 = DIM
sub.BackgroundTransparency = 1
sub.Position = UDim2.new(0, 14, 0.5, 0)
sub.Size = UDim2.new(0, 200, 0.5, 0)
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = bar

-- status
local statusLbl = Instance.new("TextLabel")
statusLbl.Text = "● Idle"
statusLbl.Font = Enum.Font.GothamMedium
statusLbl.TextSize = 11
statusLbl.TextColor3 = GREEN
statusLbl.BackgroundTransparency = 1
statusLbl.Position = UDim2.new(1,-160,0,0)
statusLbl.Size = UDim2.new(0,120,1,0)
statusLbl.TextXAlignment = Enum.TextXAlignment.Right
statusLbl.Parent = bar

local function setStatus(txt, col)
    statusLbl.Text = "● "..txt
    statusLbl.TextColor3 = col or GREEN
end

-- kapat butonu
local xbtn = Instance.new("TextButton")
xbtn.Text = "✕"
xbtn.Font = Enum.Font.GothamBold
xbtn.TextSize = 13
xbtn.TextColor3 = DIM
xbtn.BackgroundTransparency = 1
xbtn.Size = UDim2.new(0,38,1,0)
xbtn.Position = UDim2.new(1,-38,0,0)
xbtn.Parent = bar
xbtn.MouseButton1Click:Connect(function()
    win.Visible = false
    _G.MaysuVisible = false
end)
xbtn.MouseEnter:Connect(function() xbtn.TextColor3 = RED end)
xbtn.MouseLeave:Connect(function() xbtn.TextColor3 = DIM end)

-- ══ DRAG ══
do
    local drag, ds, sp = false, nil, nil
    bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true; ds = i.Position; sp = win.Position
        end
    end)
    bar.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            local d = i.Position - ds
            win.Position = UDim2.new(sp.X.Scale, sp.X.Offset+d.X, sp.Y.Scale, sp.Y.Offset+d.Y)
        end
    end)
end

-- ══ BODY ══
local body = Instance.new("Frame")
body.Size = UDim2.new(1,0,1,-42)
body.Position = UDim2.new(0,0,0,42)
body.BackgroundTransparency = 1
body.Parent = win

-- ══ SOL SİDEBAR ══
local SB_W = 54
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0,SB_W,1,0)
sidebar.BackgroundColor3 = SIDE
sidebar.BorderSizePixel = 0
sidebar.Parent = body

local sbList = Instance.new("UIListLayout")
sbList.FillDirection = Enum.FillDirection.Vertical
sbList.Padding = UDim.new(0,2)
sbList.HorizontalAlignment = Enum.HorizontalAlignment.Center
sbList.SortOrder = Enum.SortOrder.LayoutOrder
sbList.Parent = sidebar
pad(6,6,0,0,sidebar)

-- çizgi
local sdiv = Instance.new("Frame")
sdiv.Size = UDim2.new(0,1,1,0)
sdiv.Position = UDim2.new(1,-1,0,0)
sdiv.BackgroundColor3 = Color3.fromRGB(35,42,65)
sdiv.BorderSizePixel = 0
sdiv.Parent = sidebar

-- ══ SAĞ PANEL ══
local panel = Instance.new("ScrollingFrame")
panel.Size = UDim2.new(1,-SB_W,1,0)
panel.Position = UDim2.new(0,SB_W,0,0)
panel.BackgroundColor3 = Color3.fromRGB(20,23,40)
panel.BorderSizePixel = 0
panel.ScrollBarThickness = 3
panel.ScrollBarImageColor3 = ACCENT
panel.CanvasSize = UDim2.new(0,0,0,2000)
panel.Parent = body
pad(10,10,12,12,panel)

local panelList = Instance.new("UIListLayout")
panelList.FillDirection = Enum.FillDirection.Vertical
panelList.Padding = UDim.new(0,6)
panelList.SortOrder = Enum.SortOrder.LayoutOrder
panelList.Parent = panel

-- ══ TAB SİSTEMİ ══
local TABS = {
    {key="farm",    icon="⚔",  label="Farm"},
    {key="units",   icon="👾", label="Units"},
    {key="rewards", icon="🎁", label="Rewards"},
    {key="settings",icon="⚙",  label="Settings"},
}

local pages = {}
local tabBtns = {}
local activeTab = ""

local function switchTab(key)
    activeTab = key
    for k, pg in pairs(pages) do pg.Visible = (k==key) end
    for k, t in pairs(tabBtns) do
        local on = (k==key)
        tw(t.bg, {BackgroundColor3 = on and ACCENT or Color3.fromRGB(0,0,0)})
        tw(t.bg, {BackgroundTransparency = on and 0 or 1})
        t.ico.TextColor3 = on and WHITE or DIM
        t.lbl.TextColor3 = on and WHITE or DIM
    end
end

for i, tab in ipairs(TABS) do
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(0,44,0,46)
    bg.BackgroundColor3 = ACCENT
    bg.BackgroundTransparency = 1
    bg.LayoutOrder = i
    bg.Parent = sidebar
    cr(8,bg)

    local ico = Instance.new("TextLabel")
    ico.Text = tab.icon
    ico.Font = Enum.Font.GothamBold
    ico.TextSize = 17
    ico.TextColor3 = DIM
    ico.BackgroundTransparency = 1
    ico.Size = UDim2.new(1,0,0,26)
    ico.Position = UDim2.new(0,0,0,4)
    ico.TextXAlignment = Enum.TextXAlignment.Center
    ico.Parent = bg

    local lbl = Instance.new("TextLabel")
    lbl.Text = tab.label
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 8
    lbl.TextColor3 = DIM
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1,0,0,14)
    lbl.Position = UDim2.new(0,0,0,28)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.Parent = bg

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1,0,1,0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = bg
    hit.MouseButton1Click:Connect(function() switchTab(tab.key) end)

    tabBtns[tab.key] = {bg=bg, ico=ico, lbl=lbl}
end

-- ══ SAYFA OLUŞTURUCU ══
local function newPage(key)
    local pg = Instance.new("Frame")
    pg.Name = key
    pg.Size = UDim2.new(1,0,0,2000)
    pg.BackgroundTransparency = 1
    pg.Visible = false
    pg.Parent = panel

    local ll = Instance.new("UIListLayout")
    ll.FillDirection = Enum.FillDirection.Vertical
    ll.Padding = UDim.new(0,6)
    ll.SortOrder = Enum.SortOrder.LayoutOrder
    ll.Parent = pg

    pages[key] = pg
    return pg
end

-- ══ SECTION HEADER ══
local function secHdr(parent, txt, order)
    local f = Instance.new("Frame")
    f.BackgroundTransparency = 1
    f.Size = UDim2.new(1,0,0,22)
    f.LayoutOrder = order or 0
    f.Parent = parent

    local t = Instance.new("TextLabel")
    t.Text = txt:upper()
    t.Font = Enum.Font.GothamBold
    t.TextSize = 10
    t.TextColor3 = ACCENT
    t.BackgroundTransparency = 1
    t.Size = UDim2.new(1,0,1,0)
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = f

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1,0,0,1)
    line.Position = UDim2.new(0,0,1,-1)
    line.BackgroundColor3 = Color3.fromRGB(35,42,65)
    line.BorderSizePixel = 0
    line.Parent = f
    return f
end

-- ══ TOGGLE ══
local toggleOrder = 0
local function newToggle(parent, cfgKey, labelTxt)
    toggleOrder = toggleOrder + 1

    local row = Instance.new("Frame")
    row.BackgroundColor3 = CARD
    row.Size = UDim2.new(1,0,0,36)
    row.LayoutOrder = toggleOrder
    row.Parent = parent
    cr(8,row)

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelTxt
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextColor3 = WHITE
    lbl.BackgroundTransparency = 1
    lbl.Position = UDim2.new(0,10,0,0)
    lbl.Size = UDim2.new(1,-60,1,0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0,42,0,22)
    pill.Position = UDim2.new(1,-50,0.5,-11)
    pill.BackgroundColor3 = cfg[cfgKey] and TOGON or TOGOFF
    pill.Parent = row
    cr(11,pill)

    local thumb = Instance.new("Frame")
    thumb.Size = UDim2.new(0,18,0,18)
    thumb.Position = cfg[cfgKey] and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9)
    thumb.BackgroundColor3 = WHITE
    thumb.Parent = pill
    cr(9,thumb)

    local function set(val)
        cfg[cfgKey] = val
        tw(pill, {BackgroundColor3 = val and TOGON or TOGOFF})
        tw(thumb, {Position = val and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9)})
    end

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1,0,1,0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = row
    hit.MouseButton1Click:Connect(function() set(not cfg[cfgKey]) end)
    hit.MouseEnter:Connect(function() tw(row,{BackgroundColor3=Color3.fromRGB(32,37,62)}) end)
    hit.MouseLeave:Connect(function() tw(row,{BackgroundColor3=CARD}) end)

    return row, set
end

-- ══ BUTON ══
local function newBtn(parent, txt, color, onClick, order)
    toggleOrder = toggleOrder + 1
    local btn = Instance.new("TextButton")
    btn.Text = txt
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = WHITE
    btn.BackgroundColor3 = color or ACCENT
    btn.Size = UDim2.new(1,0,0,34)
    btn.LayoutOrder = order or toggleOrder
    btn.AutoButtonColor = false
    btn.Parent = parent
    cr(8,btn)
    btn.MouseButton1Click:Connect(function()
        if onClick then onClick() end
    end)
    btn.MouseEnter:Connect(function() tw(btn,{BackgroundTransparency=0.15}) end)
    btn.MouseLeave:Connect(function() tw(btn,{BackgroundTransparency=0}) end)
    return btn
end

-- ══════════════════════════════════
--  FARM SAYFASI
-- ══════════════════════════════════
local farmPg = newPage("farm")
toggleOrder = 0

secHdr(farmPg, "Auto Play", 1)
newToggle(farmPg, "autoPlay", "Auto Play")
newToggle(farmPg, "autoFarm", "Auto Farm")

secHdr(farmPg, "Wave", 10)
newToggle(farmPg, "skipWave", "Skip Wave Vote")

secHdr(farmPg, "Anti-AFK", 20)
newToggle(farmPg, "antiAFK", "Anti-AFK")

-- ══════════════════════════════════
--  UNITS SAYFASI
-- ══════════════════════════════════
local unitsPg = newPage("units")
toggleOrder = 0

secHdr(unitsPg, "Units", 1)
newToggle(unitsPg, "autoUpgrade", "Auto Upgrade")

-- ══════════════════════════════════
--  REWARDS SAYFASI
-- ══════════════════════════════════
local rewardsPg = newPage("rewards")
toggleOrder = 0

secHdr(rewardsPg, "Auto", 1)
newToggle(rewardsPg, "autoRedeem", "Auto Redeem Rewards")

secHdr(rewardsPg, "Claim All", 10)
newBtn(rewardsPg, "🎁  CLAIM ALL REWARDS", GREEN, function()
    setStatus("Claiming...", Color3.fromRGB(220,160,50))
    task.spawn(function()
        local list = {
            "claim_daily_reward","redeem_all_quests","claim_battlepass_rewards",
            "events_claim","event_pass_claim","claim_all_index","ClaimMilestone",
            "ClaimGroupRewards","claim_free_rewards","login_rewards_claim",
            "claim_guidebook","claim_release_rewards",
        }
        for _, name in ipairs(list) do
            invoke(name)
            task.wait(0.3)
        end
        setStatus("Idle", GREEN)
    end)
end, 11)

-- ══════════════════════════════════
--  SETTINGS SAYFASI
-- ══════════════════════════════════
local settingsPg = newPage("settings")
toggleOrder = 0

secHdr(settingsPg, "Info", 1)

local function infoRow(parent, ltext, rtext, order)
    toggleOrder = toggleOrder + 1
    local row = Instance.new("Frame")
    row.BackgroundColor3 = CARD
    row.Size = UDim2.new(1,0,0,32)
    row.LayoutOrder = order or toggleOrder
    row.Parent = parent
    cr(6,row)
    pad(0,0,10,10,row)

    local l = Instance.new("TextLabel")
    l.Text = ltext
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 12
    l.TextColor3 = DIM
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(0.5,0,1,0)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = row

    local r = Instance.new("TextLabel")
    r.Text = rtext
    r.Font = Enum.Font.GothamBold
    r.TextSize = 12
    r.TextColor3 = WHITE
    r.BackgroundTransparency = 1
    r.Size = UDim2.new(0.5,0,1,0)
    r.Position = UDim2.new(0.5,0,0,0)
    r.TextXAlignment = Enum.TextXAlignment.Right
    r.Parent = row
end

infoRow(settingsPg, "Version",  "v3.0")
infoRow(settingsPg, "Game",     "Anime Crusaders X")
infoRow(settingsPg, "Player",   player.Name)
infoRow(settingsPg, "Remotes",  "696 found")

secHdr(settingsPg, "Keybind", 20)
local kbRow = Instance.new("Frame")
kbRow.BackgroundColor3 = CARD
kbRow.Size = UDim2.new(1,0,0,36)
kbRow.LayoutOrder = 21
kbRow.Parent = settingsPg
cr(8,kbRow)
pad(0,0,10,10,kbRow)

local kbLabel = Instance.new("TextLabel")
kbLabel.Text = "Toggle (RCtrl)"
kbLabel.Font = Enum.Font.GothamMedium
kbLabel.TextSize = 12
kbLabel.TextColor3 = WHITE
kbLabel.BackgroundTransparency = 1
kbLabel.Size = UDim2.new(1,0,1,0)
kbLabel.TextXAlignment = Enum.TextXAlignment.Left
kbLabel.Parent = kbRow

-- ══ TOGGLE KEY ══
local guiKey = Enum.KeyCode.RightControl
local guiVisible = true

UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == guiKey then
        guiVisible = not guiVisible
        win.Visible = guiVisible
    end
end)

-- ══ İLK TAB ══
switchTab("farm")

-- ══ AÇILIŞ ANİMASYONU ══
win.Size = UDim2.new(0,W,0,0)
TweenService:Create(win, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
    Size = UDim2.new(0,W,0,H),
}):Play()

-- ══ GAME LOOPS ══

-- Auto upgrade (5 sn)
task.spawn(function()
    while task.wait(5) do
        if cfg.autoUpgrade then
            pcall(function()
                local units = workspace:FindFirstChild("_UNITS")
                if units then
                    for _, u in ipairs(units:GetChildren()) do
                        invoke("upgrade_unit_ingame", u.Name)
                        task.wait(0.1)
                    end
                end
            end)
        end
    end
end)

-- Anti-AFK (60 sn)
task.spawn(function()
    while task.wait(60) do
        if cfg.antiAFK then
            pcall(function()
                local VU = game:GetService("VirtualUser")
                VU:CaptureController()
                VU:ClickButton2(Vector2.new(0,0))
            end)
        end
    end
end)

-- Auto redeem (30 sn)
task.spawn(function()
    while task.wait(30) do
        if cfg.autoRedeem then
            invoke("redeem_all_quests")
            invoke("claim_daily_reward")
        end
    end
end)

-- Game events
pcall(function()
    local ep = RS:FindFirstChild("endpoints")
    if ep then
        local s2c = ep:FindFirstChild("server_to_client")
        if s2c then
            local gf = s2c:FindFirstChild("game_finished")
            if gf then
                gf.OnClientEvent:Connect(function()
                    task.wait(2)
                    if cfg.autoFarm then
                        invoke("request_start_game")
                    end
                    if cfg.autoRedeem then
                        invoke("redeem_all_quests")
                        invoke("claim_daily_reward")
                    end
                end)
            end
            local ws = s2c:FindFirstChild("wave_started")
            if ws then
                ws.OnClientEvent:Connect(function()
                    if cfg.skipWave then
                        task.wait(0.5)
                        invoke("vote_wave_skip")
                    end
                end)
            end
        end
    end
end)

-- ══ BİLDİRİM ══
pcall(function()
    game:GetService("StarterGui"):SetCore("SendNotification",{
        Title = "Maysu Loader v3.0",
        Text = "Loaded! RCtrl = toggle",
        Duration = 4,
    })
end)

setStatus("Idle", GREEN)
print("[Maysu v3.0] Loaded for " .. player.Name)
print("[Maysu v3.0] Window pos: " .. tostring(win.Position))
print("[Maysu v3.0] SG parent: " .. tostring(sg.Parent))

end) -- pcall sonu
if not ok then showError(err) end
