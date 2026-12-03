--[[
    ╔══════════════════════════════════════════════════════╗
    ║           MAYSU LOADER  v3.0 — ACX Hub              ║
    ║         Anime Crusaders X Script Hub                ║
    ║   github.com/Pusat331/maysu-loader  (auto-update)   ║
    ╚══════════════════════════════════════════════════════╝

    Features:
    • Auto Farm (wave loop, claim all, priority system)
    • Auto Play (uses game's built-in AutoPlay API)
    • Unit Manager (spawn, upgrade, sell)
    • Reward Claimer (daily, quests, milestones, BP, events)
    • Anti-AFK
    • Kitchen System
    • 6-Language Support (EN/TR/PT/DE/FR/JP)
    • Anime Adventures-style UI
]]

-- ════════════════════════════════════════════════════
--  EXECUTOR COMPAT
-- ════════════════════════════════════════════════════
if not task then task = {
    wait = function(t) wait(t or 0) end,
    spawn = function(f) spawn(f) end,
    defer = function(f) spawn(f) end,
    delay = function(t,f) delay(t,f) end,
} end
if not setclipboard then setclipboard = function() end end
if not getgenv then getgenv = function() return {} end end

-- Prevent double-execution
if getgenv().MaysuLoaded then
    warn("[Maysu] Already running!")
    return
end
getgenv().MaysuLoaded = true

-- ════════════════════════════════════════════════════
--  SERVICES
-- ════════════════════════════════════════════════════
local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local RunService      = game:GetService("RunService")
local TweenService    = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local StarterGui      = game:GetService("StarterGui")

local player = Players.LocalPlayer
local mouse  = player:GetMouse()

-- ════════════════════════════════════════════════════
--  REMOTE ENDPOINTS
-- ════════════════════════════════════════════════════
local endpoints = RS:WaitForChild("endpoints", 10)
local c2s = endpoints and endpoints:FindFirstChild("client_to_server")
local s2c = endpoints and endpoints:FindFirstChild("server_to_client")

local function invoke(name, ...)
    if not c2s then return nil end
    local rf = c2s:FindFirstChild(name)
    if not rf then return nil end
    local ok, res = pcall(function()
        if rf:IsA("RemoteFunction") then
            return rf:InvokeServer(...)
        elseif rf:IsA("RemoteEvent") then
            rf:FireServer(...)
            return true
        end
    end)
    return ok and res or nil
end

local function listen(name, fn)
    if not s2c then return end
    local re = s2c:FindFirstChild(name)
    if re and re:IsA("RemoteEvent") then
        re.OnClientEvent:Connect(fn)
    end
end

-- ════════════════════════════════════════════════════
--  LANGUAGE SYSTEM
-- ════════════════════════════════════════════════════
local LANGS = {
    EN = {
        -- Tabs
        tab_farm     = "Farm",
        tab_units    = "Units",
        tab_rewards  = "Rewards",
        tab_settings = "Settings",
        tab_info     = "Info",
        -- Farm
        sec_autoplay  = "Auto Play",
        sec_farm      = "Farm Settings",
        sec_priority  = "Priority",
        sec_antiafk   = "Anti-AFK",
        lbl_autoplay  = "Auto Play",
        lbl_autofarm  = "Auto Farm",
        lbl_skipwave  = "Skip Wave",
        lbl_antiafk   = "Anti-AFK",
        lbl_autostart = "Auto Start Game",
        lbl_rejoinin  = "Infinite Rejoin",
        lbl_priority  = "Priority Mode",
        lbl_pEvent    = "Events First",
        lbl_pRaid     = "Raids First",
        lbl_pInfinite = "Infinite First",
        lbl_pNormal   = "Normal Stages",
        -- Units
        sec_spawn     = "Spawn Units",
        sec_upgrade   = "Unit Upgrades",
        lbl_autospawn = "Auto Spawn",
        lbl_autoupgrade = "Auto Upgrade",
        lbl_autosell  = "Auto Sell Weak",
        lbl_maxupg    = "Max Upgrade",
        -- Rewards
        sec_daily     = "Daily Rewards",
        sec_quests    = "Quests",
        sec_bp        = "Battle Pass",
        sec_events    = "Events",
        lbl_claimall  = "Claim All Rewards",
        lbl_claimdaily = "Daily Reward",
        lbl_claimquest = "Claim Quests",
        lbl_claimbp   = "Claim Battle Pass",
        lbl_claimevents = "Claim Events",
        lbl_claimindex = "Claim Index",
        lbl_claimmilestone = "Claim Milestones",
        lbl_claimgroup = "Claim Group",
        lbl_autoredeem = "Auto Redeem",
        btn_claimall  = "CLAIM ALL",
        -- Settings
        sec_language  = "Language",
        sec_ui        = "UI Settings",
        lbl_lang      = "Language",
        lbl_theme     = "Theme",
        lbl_uiscale   = "UI Scale",
        lbl_keybind   = "Toggle Keybind",
        -- Kitchen
        sec_kitchen   = "Kitchen",
        lbl_autocook  = "Auto Cook",
        lbl_cooktype  = "Cook Type",
        -- Status
        status_idle   = "Idle",
        status_farming = "Farming...",
        status_claiming = "Claiming rewards...",
        status_waiting = "Waiting for game...",
        status_autoplay = "AutoPlay running",
        -- Info
        ver_label     = "Version",
        game_label    = "Game",
        player_label  = "Player",
        disc_label    = "Discord",
        -- Misc
        on_text  = "ON",
        off_text = "OFF",
        saved    = "Saved!",
    },
    TR = {
        tab_farm = "Çiftlik", tab_units = "Üniteler", tab_rewards = "Ödüller",
        tab_settings = "Ayarlar", tab_info = "Bilgi",
        sec_autoplay = "Otomatik Oyna", sec_farm = "Çiftlik Ayarları",
        sec_priority = "Öncelik", sec_antiafk = "Anti-AFK",
        lbl_autoplay = "Otomatik Oyna", lbl_autofarm = "Otomatik Farm",
        lbl_skipwave = "Dalgayı Atla", lbl_antiafk = "Anti-AFK",
        lbl_autostart = "Oyunu Otomatik Başlat", lbl_rejoinin = "Sonsuz Yeniden Katıl",
        lbl_priority = "Öncelik Modu", lbl_pEvent = "Önce Etkinlikler",
        lbl_pRaid = "Önce Baskınlar", lbl_pInfinite = "Önce Sonsuz",
        lbl_pNormal = "Normal Haritalar",
        sec_spawn = "Ünite Yerleştir", sec_upgrade = "Ünite Geliştirme",
        lbl_autospawn = "Otomatik Yerleştir", lbl_autoupgrade = "Otomatik Geliştir",
        lbl_autosell = "Zayıfları Sat", lbl_maxupg = "Maksimum Geliştir",
        sec_daily = "Günlük Ödüller", sec_quests = "Görevler",
        sec_bp = "Battle Pass", sec_events = "Etkinlikler",
        lbl_claimall = "Tüm Ödülleri Al", lbl_claimdaily = "Günlük Ödül",
        lbl_claimquest = "Görevleri Al", lbl_claimbp = "Battle Pass Al",
        lbl_claimevents = "Etkinlikleri Al", lbl_claimindex = "Index Al",
        lbl_claimmilestone = "Kilometre Taşları", lbl_claimgroup = "Grup Ödülü",
        lbl_autoredeem = "Otomatik Al", btn_claimall = "TÜMÜNÜ AL",
        sec_language = "Dil", sec_ui = "Arayüz Ayarları",
        lbl_lang = "Dil", lbl_theme = "Tema", lbl_uiscale = "Arayüz Ölçeği",
        lbl_keybind = "Açma/Kapama Tuşu",
        sec_kitchen = "Mutfak", lbl_autocook = "Otomatik Pişir", lbl_cooktype = "Yemek Türü",
        status_idle = "Boşta", status_farming = "Farming yapılıyor...",
        status_claiming = "Ödüller alınıyor...", status_waiting = "Oyun bekleniyor...",
        status_autoplay = "AutoPlay çalışıyor",
        ver_label = "Sürüm", game_label = "Oyun", player_label = "Oyuncu", disc_label = "Discord",
        on_text = "AÇIK", off_text = "KAPALI", saved = "Kaydedildi!",
    },
    PT = {
        tab_farm = "Farm", tab_units = "Unidades", tab_rewards = "Recompensas",
        tab_settings = "Config", tab_info = "Info",
        sec_autoplay = "Auto Play", sec_farm = "Config Farm", sec_priority = "Prioridade",
        sec_antiafk = "Anti-AFK", lbl_autoplay = "Auto Play", lbl_autofarm = "Auto Farm",
        lbl_skipwave = "Pular Onda", lbl_antiafk = "Anti-AFK",
        lbl_autostart = "Iniciar Jogo Auto", lbl_rejoinin = "Rejoin Infinito",
        lbl_priority = "Modo Prioridade", lbl_pEvent = "Eventos Primeiro",
        lbl_pRaid = "Raids Primeiro", lbl_pInfinite = "Infinito Primeiro",
        lbl_pNormal = "Fases Normais",
        sec_spawn = "Colocar Unidades", sec_upgrade = "Melhorar Unidades",
        lbl_autospawn = "Auto Colocar", lbl_autoupgrade = "Auto Melhorar",
        lbl_autosell = "Vender Fracos", lbl_maxupg = "Melhoria Máxima",
        sec_daily = "Recompensas Diárias", sec_quests = "Missões",
        sec_bp = "Battle Pass", sec_events = "Eventos",
        lbl_claimall = "Pegar Todas Recomp.", lbl_claimdaily = "Recomp. Diária",
        lbl_claimquest = "Pegar Missões", lbl_claimbp = "Pegar Battle Pass",
        lbl_claimevents = "Pegar Eventos", lbl_claimindex = "Pegar Índice",
        lbl_claimmilestone = "Marcos", lbl_claimgroup = "Recomp. Grupo",
        lbl_autoredeem = "Auto Pegar", btn_claimall = "PEGAR TUDO",
        sec_language = "Idioma", sec_ui = "Config UI",
        lbl_lang = "Idioma", lbl_theme = "Tema", lbl_uiscale = "Escala UI",
        lbl_keybind = "Atalho Toggle",
        sec_kitchen = "Cozinha", lbl_autocook = "Cozinhar Auto", lbl_cooktype = "Tipo Comida",
        status_idle = "Parado", status_farming = "Farmando...",
        status_claiming = "Pegando recomp...", status_waiting = "Aguardando jogo...",
        status_autoplay = "AutoPlay ativo",
        ver_label = "Versão", game_label = "Jogo", player_label = "Jogador", disc_label = "Discord",
        on_text = "LIGADO", off_text = "DESLIGADO", saved = "Salvo!",
    },
    DE = {
        tab_farm = "Farm", tab_units = "Einheiten", tab_rewards = "Belohnungen",
        tab_settings = "Einst.", tab_info = "Info",
        sec_autoplay = "Auto Spielen", sec_farm = "Farm-Einst.", sec_priority = "Priorität",
        sec_antiafk = "Anti-AFK", lbl_autoplay = "Auto Spielen", lbl_autofarm = "Auto Farm",
        lbl_skipwave = "Welle überspringen", lbl_antiafk = "Anti-AFK",
        lbl_autostart = "Spiel auto starten", lbl_rejoinin = "Unbegr. Beitreten",
        lbl_priority = "Prioritätsmodus", lbl_pEvent = "Events zuerst",
        lbl_pRaid = "Raids zuerst", lbl_pInfinite = "Endlos zuerst",
        lbl_pNormal = "Normale Karten",
        sec_spawn = "Einh. platzieren", sec_upgrade = "Einh. verbessern",
        lbl_autospawn = "Auto platzieren", lbl_autoupgrade = "Auto verbessern",
        lbl_autosell = "Schwache verkaufen", lbl_maxupg = "Max verbessern",
        sec_daily = "Tägliche Belohn.", sec_quests = "Quests",
        sec_bp = "Battle Pass", sec_events = "Events",
        lbl_claimall = "Alle Belohn. holen", lbl_claimdaily = "Tägl. Belohnung",
        lbl_claimquest = "Quests holen", lbl_claimbp = "Battle Pass holen",
        lbl_claimevents = "Events holen", lbl_claimindex = "Index holen",
        lbl_claimmilestone = "Meilensteine", lbl_claimgroup = "Gruppen-Belohn.",
        lbl_autoredeem = "Auto holen", btn_claimall = "ALLES HOLEN",
        sec_language = "Sprache", sec_ui = "UI-Einst.",
        lbl_lang = "Sprache", lbl_theme = "Thema", lbl_uiscale = "UI-Skalierung",
        lbl_keybind = "Toggle-Taste",
        sec_kitchen = "Küche", lbl_autocook = "Auto kochen", lbl_cooktype = "Kochtyp",
        status_idle = "Inaktiv", status_farming = "Am farmen...",
        status_claiming = "Belohn. holen...", status_waiting = "Warte auf Spiel...",
        status_autoplay = "AutoPlay läuft",
        ver_label = "Version", game_label = "Spiel", player_label = "Spieler", disc_label = "Discord",
        on_text = "AN", off_text = "AUS", saved = "Gespeichert!",
    },
    FR = {
        tab_farm = "Farm", tab_units = "Unités", tab_rewards = "Récomp.",
        tab_settings = "Paramètres", tab_info = "Info",
        sec_autoplay = "Auto Jouer", sec_farm = "Paramètres Farm", sec_priority = "Priorité",
        sec_antiafk = "Anti-AFK", lbl_autoplay = "Auto Jouer", lbl_autofarm = "Auto Farm",
        lbl_skipwave = "Passer vague", lbl_antiafk = "Anti-AFK",
        lbl_autostart = "Démarrer auto", lbl_rejoinin = "Rejoindre infini",
        lbl_priority = "Mode priorité", lbl_pEvent = "Événements d'abord",
        lbl_pRaid = "Raids d'abord", lbl_pInfinite = "Infini d'abord",
        lbl_pNormal = "Maps normales",
        sec_spawn = "Placer unités", sec_upgrade = "Améliorer unités",
        lbl_autospawn = "Auto placer", lbl_autoupgrade = "Auto améliorer",
        lbl_autosell = "Vendre faibles", lbl_maxupg = "Amél. maximale",
        sec_daily = "Récomp. quotid.", sec_quests = "Quêtes",
        sec_bp = "Battle Pass", sec_events = "Événements",
        lbl_claimall = "Tout récupérer", lbl_claimdaily = "Récomp. quotid.",
        lbl_claimquest = "Récup. quêtes", lbl_claimbp = "Récup. Battle Pass",
        lbl_claimevents = "Récup. événements", lbl_claimindex = "Récup. index",
        lbl_claimmilestone = "Jalons", lbl_claimgroup = "Récomp. groupe",
        lbl_autoredeem = "Auto récupérer", btn_claimall = "TOUT RÉCUPÉRER",
        sec_language = "Langue", sec_ui = "Paramètres UI",
        lbl_lang = "Langue", lbl_theme = "Thème", lbl_uiscale = "Échelle UI",
        lbl_keybind = "Touche toggle",
        sec_kitchen = "Cuisine", lbl_autocook = "Auto cuisiner", lbl_cooktype = "Type cuisine",
        status_idle = "Inactif", status_farming = "En train de farmer...",
        status_claiming = "Récup. récomp...", status_waiting = "Attente jeu...",
        status_autoplay = "AutoPlay actif",
        ver_label = "Version", game_label = "Jeu", player_label = "Joueur", disc_label = "Discord",
        on_text = "ON", off_text = "OFF", saved = "Sauvegardé!",
    },
    JP = {
        tab_farm = "ファーム", tab_units = "ユニット", tab_rewards = "報酬",
        tab_settings = "設定", tab_info = "情報",
        sec_autoplay = "オートプレイ", sec_farm = "ファーム設定", sec_priority = "優先度",
        sec_antiafk = "AFK対策", lbl_autoplay = "オートプレイ", lbl_autofarm = "オートファーム",
        lbl_skipwave = "ウェーブスキップ", lbl_antiafk = "AFK対策",
        lbl_autostart = "ゲーム自動開始", lbl_rejoinin = "無限リジョイン",
        lbl_priority = "優先モード", lbl_pEvent = "イベント優先",
        lbl_pRaid = "レイド優先", lbl_pInfinite = "無限優先",
        lbl_pNormal = "通常ステージ",
        sec_spawn = "ユニット配置", sec_upgrade = "ユニット強化",
        lbl_autospawn = "自動配置", lbl_autoupgrade = "自動強化",
        lbl_autosell = "弱いの売却", lbl_maxupg = "最大強化",
        sec_daily = "デイリー報酬", sec_quests = "クエスト",
        sec_bp = "バトルパス", sec_events = "イベント",
        lbl_claimall = "全報酬受取", lbl_claimdaily = "デイリー報酬",
        lbl_claimquest = "クエスト受取", lbl_claimbp = "バトルパス受取",
        lbl_claimevents = "イベント受取", lbl_claimindex = "インデックス受取",
        lbl_claimmilestone = "マイルストーン", lbl_claimgroup = "グループ報酬",
        lbl_autoredeem = "自動受取", btn_claimall = "全部もらう",
        sec_language = "言語", sec_ui = "UI設定",
        lbl_lang = "言語", lbl_theme = "テーマ", lbl_uiscale = "UIスケール",
        lbl_keybind = "トグルキー",
        sec_kitchen = "キッチン", lbl_autocook = "自動料理", lbl_cooktype = "料理タイプ",
        status_idle = "待機中", status_farming = "ファーム中...",
        status_claiming = "報酬受取中...", status_waiting = "ゲーム待機...",
        status_autoplay = "オートプレイ中",
        ver_label = "バージョン", game_label = "ゲーム", player_label = "プレイヤー", disc_label = "Discord",
        on_text = "ON", off_text = "OFF", saved = "保存完了!",
    },
}

-- Auto-detect language from Roblox LocalizationService
local function detectLanguage()
    local ok, locale = pcall(function()
        local ls = game:GetService("LocalizationService")
        return ls.RobloxLocaleId
    end)
    if not ok or not locale then return "EN" end
    locale = tostring(locale):lower()
    if locale:find("^tr") then return "TR"
    elseif locale:find("^pt") then return "PT"
    elseif locale:find("^de") then return "DE"
    elseif locale:find("^fr") then return "FR"
    elseif locale:find("^ja") then return "JP"
    else return "EN"
    end
end

-- ════════════════════════════════════════════════════
--  CONFIG / STATE
-- ════════════════════════════════════════════════════
local Config = {
    language    = detectLanguage(),
    -- Farm
    autoPlay    = false,
    autoFarm    = false,
    skipWave    = false,
    antiAFK     = false,
    autoStart   = false,
    rejoinInfinite = false,
    priorityMode = "Event",   -- "Event" | "Raid" | "Infinite" | "Normal"
    -- Units
    autoSpawn   = false,
    autoUpgrade = false,
    autoSell    = false,
    maxUpgrade  = true,
    -- Rewards
    autoRedeem  = false,
    claimDaily  = true,
    claimQuests = true,
    claimBP     = true,
    claimEvents = true,
    claimIndex  = true,
    claimMilestone = true,
    claimGroup  = true,
    -- Kitchen
    autoCook    = false,
    cookType    = "SAO",
    -- UI
    guiKey      = Enum.KeyCode.RightControl,
    guiVisible  = true,
}

local function L(key)
    local lang = LANGS[Config.language] or LANGS.EN
    return lang[key] or (LANGS.EN[key] or key)
end

-- ════════════════════════════════════════════════════
--  COLORS / THEME
-- ════════════════════════════════════════════════════
local C = {
    bg          = Color3.fromRGB(13, 15, 25),
    sidebar     = Color3.fromRGB(18, 20, 35),
    panel       = Color3.fromRGB(20, 23, 40),
    card        = Color3.fromRGB(26, 30, 52),
    cardHover   = Color3.fromRGB(32, 37, 62),
    accent      = Color3.fromRGB(66, 135, 245),
    accentDark  = Color3.fromRGB(40, 90, 190),
    accentGlow  = Color3.fromRGB(100, 170, 255),
    togOn       = Color3.fromRGB(50, 160, 100),
    togOff      = Color3.fromRGB(55, 60, 85),
    togThumb    = Color3.fromRGB(240, 245, 255),
    text        = Color3.fromRGB(220, 225, 245),
    textDim     = Color3.fromRGB(130, 140, 175),
    textAccent  = Color3.fromRGB(100, 170, 255),
    sectionHdr  = Color3.fromRGB(66, 135, 245),
    border      = Color3.fromRGB(40, 50, 80),
    divider     = Color3.fromRGB(35, 40, 65),
    statusOk    = Color3.fromRGB(50, 200, 100),
    statusWarn  = Color3.fromRGB(220, 160, 50),
    statusErr   = Color3.fromRGB(220, 70, 70),
    iconActive  = Color3.fromRGB(100, 170, 255),
    iconInactive = Color3.fromRGB(80, 90, 130),
    tabActiveBg = Color3.fromRGB(66, 135, 245),
    tabInactiveBg = Color3.fromRGB(0,0,0,0),
    white       = Color3.fromRGB(255, 255, 255),
    btnBlue     = Color3.fromRGB(50, 110, 220),
    btnGreen    = Color3.fromRGB(40, 160, 90),
    btnRed      = Color3.fromRGB(180, 60, 60),
}

-- ════════════════════════════════════════════════════
--  UI HELPERS
-- ════════════════════════════════════════════════════
local function newInstance(cls, props, parent)
    local obj = Instance.new(cls)
    for k,v in pairs(props) do obj[k] = v end
    if parent then obj.Parent = parent end
    return obj
end

local function corner(r, parent)
    return newInstance("UICorner", {CornerRadius = UDim.new(0, r)}, parent)
end

local function stroke(t, c, parent)
    return newInstance("UIStroke", {Thickness=t, Color=c, ApplyStrokeMode=Enum.ApplyStrokeMode.Border}, parent)
end

local function padding(t,b,l,r, parent)
    return newInstance("UIPadding",{
        PaddingTop=UDim.new(0,t), PaddingBottom=UDim.new(0,b),
        PaddingLeft=UDim.new(0,l), PaddingRight=UDim.new(0,r)
    }, parent)
end

local function listLayout(dir, pad, align, parent)
    return newInstance("UIListLayout",{
        FillDirection = dir or Enum.FillDirection.Vertical,
        Padding = UDim.new(0, pad or 6),
        HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, parent)
end

local function tween(obj, goals, t, style, dir)
    local info = TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out)
    TweenService:Create(obj, info, goals):Play()
end

-- ════════════════════════════════════════════════════
--  BUILD PILL TOGGLE
-- ════════════════════════════════════════════════════
local toggleRefs = {}

local function buildToggle(parent, configKey, labelText, onChange)
    local row = newInstance("Frame", {
        BackgroundColor3 = C.card,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundTransparency = 0,
    }, parent)
    corner(8, row)

    local lbl = newInstance("TextLabel", {
        Text = labelText,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = C.text,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 10, 0, 0),
        Size = UDim2.new(1, -60, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    -- Pill container
    local pillBg = newInstance("Frame", {
        Size = UDim2.new(0, 44, 0, 22),
        Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = Config[configKey] and C.togOn or C.togOff,
    }, row)
    corner(11, pillBg)

    local thumb = newInstance("Frame", {
        Size = UDim2.new(0, 18, 0, 18),
        Position = Config[configKey] and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9),
        BackgroundColor3 = C.togThumb,
    }, pillBg)
    corner(9, thumb)

    local function setState(val)
        Config[configKey] = val
        tween(pillBg, {BackgroundColor3 = val and C.togOn or C.togOff})
        tween(thumb, {Position = val and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9)})
        if onChange then onChange(val) end
    end

    local btn = newInstance("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
    }, row)
    btn.MouseButton1Click:Connect(function()
        setState(not Config[configKey])
    end)

    -- Hover
    btn.MouseEnter:Connect(function()
        tween(row, {BackgroundColor3 = C.cardHover})
    end)
    btn.MouseLeave:Connect(function()
        tween(row, {BackgroundColor3 = C.card})
    end)

    toggleRefs[configKey] = {bg=pillBg, thumb=thumb, setState=setState, lbl=lbl}
    return row, setState
end

-- ════════════════════════════════════════════════════
--  SECTION HEADER
-- ════════════════════════════════════════════════════
local function buildSectionHeader(parent, text)
    local hdr = newInstance("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 24),
    }, parent)

    newInstance("TextLabel", {
        Text = text:upper(),
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = C.sectionHdr,
        BackgroundTransparency = 1,
        Size = UDim2.new(0.6, 0, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, hdr)

    local line = newInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = C.divider,
    }, hdr)

    return hdr
end

-- ════════════════════════════════════════════════════
--  ACTION BUTTON
-- ════════════════════════════════════════════════════
local function buildButton(parent, text, color, onClick)
    color = color or C.btnBlue
    local btn = newInstance("TextButton", {
        Text = text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextColor3 = C.white,
        BackgroundColor3 = color,
        Size = UDim2.new(1, 0, 0, 34),
        AutoButtonColor = false,
    }, parent)
    corner(8, btn)

    btn.MouseButton1Click:Connect(function()
        tween(btn, {BackgroundColor3 = Color3.fromRGB(
            math.clamp(color.R*255 - 20, 0, 255)/255,
            math.clamp(color.G*255 - 20, 0, 255)/255,
            math.clamp(color.B*255 - 20, 0, 255)/255
        )})
        task.delay(0.15, function()
            tween(btn, {BackgroundColor3 = color})
        end)
        if onClick then onClick() end
    end)
    btn.MouseEnter:Connect(function()
        tween(btn, {BackgroundColor3 = Color3.fromRGB(
            math.clamp(color.R*255 + 15, 0, 255)/255,
            math.clamp(color.G*255 + 15, 0, 255)/255,
            math.clamp(color.B*255 + 15, 0, 255)/255
        )})
    end)
    btn.MouseLeave:Connect(function()
        tween(btn, {BackgroundColor3 = color})
    end)
    return btn
end

-- ════════════════════════════════════════════════════
--  STATUS BAR
-- ════════════════════════════════════════════════════
local statusLabel = nil

local function setStatus(text, color)
    if statusLabel then
        statusLabel.Text = text
        statusLabel.TextColor3 = color or C.statusOk
    end
end

-- ════════════════════════════════════════════════════
--  MAIN GUI CONSTRUCTION
-- ════════════════════════════════════════════════════
-- Remove old instance
-- Remove old
pcall(function()
    local old = player.PlayerGui:FindFirstChild("MaysuLoader")
    if old then old:Destroy() end
end)
pcall(function()
    local old = game:GetService("CoreGui"):FindFirstChild("MaysuLoader")
    if old then old:Destroy() end
end)

-- Try CoreGui first (Delta), fallback to PlayerGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MaysuLoader"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 999

local guiParented = false
pcall(function()
    ScreenGui.Parent = game:GetService("CoreGui")
    guiParented = true
end)
if not guiParented then
    ScreenGui.Parent = player.PlayerGui
end

-- ── MAIN WINDOW ──────────────────────────────────────
local W, H = 540, 420
local Window = newInstance("Frame", {
    Name = "Window",
    Size = UDim2.new(0, W, 0, H),
    Position = UDim2.new(0.5, -W/2, 0.5, -H/2),
    BackgroundColor3 = C.bg,
    ClipsDescendants = true,
}, ScreenGui)
corner(14, Window)
stroke(1.5, C.border, Window)

-- Drop shadow (safe)
pcall(function()
    local shadow = newInstance("ImageLabel", {
        Size = UDim2.new(1, 40, 1, 40),
        Position = UDim2.new(0, -20, 0, -20),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0,0,0),
        ImageTransparency = 0.5,
        ZIndex = -1,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49,49,450,450),
    }, Window)
end)

-- ── TITLE BAR ────────────────────────────────────────
local TitleBar = newInstance("Frame", {
    Name = "TitleBar",
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = C.sidebar,
    ZIndex = 2,
}, Window)

pcall(function()
    newInstance("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, C.accentDark),
            ColorSequenceKeypoint.new(0.5, C.sidebar),
            ColorSequenceKeypoint.new(1, C.sidebar),
        }),
        Rotation = 90,
    }, TitleBar)
end)

-- Logo dot
local logoDot = newInstance("Frame", {
    Size = UDim2.new(0, 10, 0, 10),
    Position = UDim2.new(0, 14, 0.5, -5),
    BackgroundColor3 = C.accent,
}, TitleBar)
corner(5, logoDot)

local titleText = newInstance("TextLabel", {
    Text = "MAYSU LOADER",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = C.white,
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 32, 0, 0),
    Size = UDim2.new(0, 180, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
}, TitleBar)

local subTitle = newInstance("TextLabel", {
    Text = "Anime Crusaders X",
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = C.textDim,
    BackgroundTransparency = 1,
    Position = UDim2.new(0, 32, 0, 0),
    Size = UDim2.new(0, 180, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
}, TitleBar)
-- Offset subtitle below title
subTitle.Position = UDim2.new(0, 32, 0.52, 0)
titleText.Position = UDim2.new(0, 32, -0.05, 0)

-- Status indicator in titlebar
statusLabel = newInstance("TextLabel", {
    Text = "● "..L("status_idle"),
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    TextColor3 = C.statusOk,
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -180, 0, 0),
    Size = UDim2.new(0, 150, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Right,
}, TitleBar)

-- Close button
local closeBtn = newInstance("TextButton", {
    Text = "✕",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = C.textDim,
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 40, 1, 0),
    Position = UDim2.new(1, -44, 0, 0),
}, TitleBar)
closeBtn.MouseButton1Click:Connect(function()
    tween(Window, {Size = UDim2.new(0, W, 0, 0), Position = UDim2.new(0.5,-W/2,0.5,0)}, 0.25)
    task.delay(0.26, function() Config.guiVisible = false; Window.Visible = false end)
end)
closeBtn.MouseEnter:Connect(function() tween(closeBtn, {TextColor3 = C.statusErr}) end)
closeBtn.MouseLeave:Connect(function() tween(closeBtn, {TextColor3 = C.textDim}) end)

-- Minimize button
local minBtn = newInstance("TextButton", {
    Text = "─",
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = C.textDim,
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 36, 1, 0),
    Position = UDim2.new(1, -82, 0, 0),
}, TitleBar)
minBtn.MouseButton1Click:Connect(function()
    -- minimal stub
end)

-- ── DRAG ─────────────────────────────────────────────
do
    local dragging, dragInput, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Window.Position
        end
    end)
    TitleBar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or
            input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Window.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ── BODY (sidebar + panel) ───────────────────────────
local Body = newInstance("Frame", {
    Name = "Body",
    Size = UDim2.new(1, 0, 1, -44),
    Position = UDim2.new(0, 0, 0, 44),
    BackgroundTransparency = 1,
}, Window)

-- LEFT SIDEBAR
local SIDEBAR_W = 56
local Sidebar = newInstance("Frame", {
    Name = "Sidebar",
    Size = UDim2.new(0, SIDEBAR_W, 1, 0),
    BackgroundColor3 = C.sidebar,
}, Body)

local sideList = newInstance("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 2),
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, Sidebar)
padding(8, 8, 0, 0, Sidebar)

-- Sidebar divider line
local sideDiv = newInstance("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = C.divider,
}, Sidebar)

-- RIGHT CONTENT PANEL
local Panel = Instance.new("ScrollingFrame")
Panel.Name = "Panel"
Panel.Size = UDim2.new(1, -SIDEBAR_W, 1, 0)
Panel.Position = UDim2.new(0, SIDEBAR_W, 0, 0)
Panel.BackgroundColor3 = C.panel
Panel.BorderSizePixel = 0
Panel.ScrollBarThickness = 3
Panel.ScrollBarImageColor3 = C.accent
Panel.CanvasSize = UDim2.new(0, 0, 2, 0)
Panel.ClipsDescendants = true
pcall(function() Panel.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
Panel.Parent = Body
padding(10, 10, 12, 12, Panel)
listLayout(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, Panel)

-- ── TAB DEFINITIONS ──────────────────────────────────
local TABS = {
    { key="farm",     icon="⚔",  label="tab_farm"     },
    { key="units",    icon="👾",  label="tab_units"    },
    { key="rewards",  icon="🎁",  label="tab_rewards"  },
    { key="settings", icon="⚙",  label="tab_settings" },
    { key="info",     icon="ℹ",  label="tab_info"     },
}

local tabPages = {}
local sideButtons = {}
local activeTab = "farm"

local function switchTab(key)
    activeTab = key
    for _, pg in pairs(tabPages) do pg.Visible = false end
    for k, btn in pairs(sideButtons) do
        local isActive = (k == key)
        tween(btn.bg, {BackgroundColor3 = isActive and C.tabActiveBg or Color3.fromRGB(0,0,0)})
        tween(btn.bg, {BackgroundTransparency = isActive and 0 or 1})
        btn.lbl.TextColor3 = isActive and C.white or C.iconInactive
        btn.ico.TextColor3 = isActive and C.white or C.iconInactive
    end
    if tabPages[key] then tabPages[key].Visible = true end
end

-- Build sidebar icon buttons
for i, tab in ipairs(TABS) do
    local bg = newInstance("Frame", {
        Size = UDim2.new(0, 44, 0, 48),
        BackgroundColor3 = C.tabActiveBg,
        BackgroundTransparency = 1,
        LayoutOrder = i,
    }, Sidebar)
    corner(10, bg)

    local ico = newInstance("TextLabel", {
        Text = tab.icon,
        Font = Enum.Font.GothamBold,
        TextSize = 18,
        TextColor3 = C.iconInactive,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0.55, 0),
        Position = UDim2.new(0, 0, 0, 4),
        TextXAlignment = Enum.TextXAlignment.Center,
    }, bg)

    local lbl = newInstance("TextLabel", {
        Text = L(tab.label),
        Font = Enum.Font.Gotham,
        TextSize = 8,
        TextColor3 = C.iconInactive,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0.4, 0),
        Position = UDim2.new(0, 0, 0.55, 0),
        TextXAlignment = Enum.TextXAlignment.Center,
    }, bg)

    local hitbox = newInstance("TextButton", {
        Size = UDim2.new(1,0,1,0),
        BackgroundTransparency = 1,
        Text = "",
    }, bg)
    hitbox.MouseButton1Click:Connect(function() switchTab(tab.key) end)

    sideButtons[tab.key] = {bg=bg, ico=ico, lbl=lbl}
end

-- ── PAGE CONTAINER HELPER ────────────────────────────
local function newPage(key)
    local pg = Instance.new("Frame")
    pg.Name = "Page_"..key
    pg.Size = UDim2.new(1, 0, 0, 2000)
    pg.BackgroundTransparency = 1
    pg.Visible = false
    pcall(function() pg.AutomaticSize = Enum.AutomaticSize.Y end)
    pg.Parent = Panel
    listLayout(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Left, pg)
    tabPages[key] = pg
    return pg
end

-- ════════════════════════════════════════════════════
--  TAB: FARM
-- ════════════════════════════════════════════════════
local farmPage = newPage("farm")

buildSectionHeader(farmPage, L("sec_autoplay"))
buildToggle(farmPage, "autoPlay", L("lbl_autoplay"), function(v)
    if v then
        invoke("auto_play_start")
        setStatus("● "..L("status_autoplay"), C.statusOk)
    else
        invoke("auto_play_stop")
        setStatus("● "..L("status_idle"), C.statusOk)
    end
end)
buildToggle(farmPage, "autoStart", L("lbl_autostart"))
buildToggle(farmPage, "rejoinInfinite", L("lbl_rejoinin"))

buildSectionHeader(farmPage, L("sec_farm"))
buildToggle(farmPage, "autoFarm", L("lbl_autofarm"), function(v)
    setStatus(v and ("● "..L("status_farming")) or ("● "..L("status_idle")),
              v and C.statusOk or C.textDim)
end)
buildToggle(farmPage, "skipWave", L("lbl_skipwave"))
buildToggle(farmPage, "antiAFK", L("lbl_antiafk"))

buildSectionHeader(farmPage, L("sec_priority"))

-- Priority selector
local priFrame = newInstance("Frame", {
    BackgroundColor3 = C.card,
    Size = UDim2.new(1, 0, 0, 100),
}, farmPage)
corner(8, priFrame)
padding(8, 8, 8, 8, priFrame)

local priList = newInstance("UIListLayout", {
    FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 4),
    HorizontalAlignment = Enum.HorizontalAlignment.Left,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, priFrame)

local PRIORITY_OPTIONS = {
    {"Event",    "lbl_pEvent"},
    {"Raid",     "lbl_pRaid"},
    {"Infinite", "lbl_pInfinite"},
    {"Normal",   "lbl_pNormal"},
}

local priButtons = {}
local function updatePriButtons()
    for _, pb in pairs(priButtons) do
        local active = (Config.priorityMode == pb.val)
        tween(pb.btn, {BackgroundColor3 = active and C.accent or C.cardHover})
        pb.txt.TextColor3 = active and C.white or C.textDim
    end
end

for _, opt in ipairs(PRIORITY_OPTIONS) do
    local row = newInstance("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundTransparency = 1,
    }, priFrame)

    local radio = newInstance("Frame", {
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 0, 0.5, -7),
        BackgroundColor3 = Config.priorityMode == opt[1] and C.accent or C.cardHover,
    }, row)
    corner(7, radio)

    local txt = newInstance("TextLabel", {
        Text = L(opt[2]),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Config.priorityMode == opt[1] and C.white or C.textDim,
        BackgroundTransparency = 1,
        Position = UDim2.new(0, 20, 0, 0),
        Size = UDim2.new(1, -20, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local hitbox = newInstance("TextButton", {Size=UDim2.new(1,0,1,0), BackgroundTransparency=1, Text=""}, row)
    hitbox.MouseButton1Click:Connect(function()
        Config.priorityMode = opt[1]
        updatePriButtons()
    end)

    priButtons[opt[1]] = {btn=radio, txt=txt, val=opt[1]}
end

-- ════════════════════════════════════════════════════
--  TAB: UNITS
-- ════════════════════════════════════════════════════
local unitsPage = newPage("units")

buildSectionHeader(unitsPage, L("sec_spawn"))
buildToggle(unitsPage, "autoSpawn", L("lbl_autospawn"))

buildSectionHeader(unitsPage, L("sec_upgrade"))
buildToggle(unitsPage, "autoUpgrade", L("lbl_autoupgrade"))
buildToggle(unitsPage, "maxUpgrade", L("lbl_maxupg"))
buildToggle(unitsPage, "autoSell", L("lbl_autosell"))

buildSectionHeader(unitsPage, L("sec_kitchen"))
buildToggle(unitsPage, "autoCook", L("lbl_autocook"))

-- Kitchen food type buttons
local cookFrame = newInstance("Frame", {
    BackgroundColor3 = C.card,
    Size = UDim2.new(1, 0, 0, 44),
}, unitsPage)
corner(8, cookFrame)
padding(6,6,8,8, cookFrame)

newInstance("TextLabel", {
    Text = L("lbl_cooktype")..":",
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = C.textDim,
    BackgroundTransparency = 1,
    Size = UDim2.new(0, 80, 0, 32),
    TextXAlignment = Enum.TextXAlignment.Left,
}, cookFrame)

local cookTypes = {"SAO","CG","Doldrey","Auto"}
local cookBtnFrame = newInstance("Frame", {
    Size = UDim2.new(1, -88, 0, 32),
    Position = UDim2.new(0, 84, 0, 0),
    BackgroundTransparency = 1,
}, cookFrame)
local cookBtnList = newInstance("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, cookBtnFrame)

for _, ct in ipairs(cookTypes) do
    local btn = newInstance("TextButton", {
        Text = ct,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Config.cookType == ct and C.white or C.textDim,
        BackgroundColor3 = Config.cookType == ct and C.accent or C.cardHover,
        Size = UDim2.new(0, 54, 0, 28),
    }, cookBtnFrame)
    corner(6, btn)
    btn.MouseButton1Click:Connect(function()
        Config.cookType = ct
        -- update all cook buttons
        for _, c in ipairs(cookBtnFrame:GetChildren()) do
            if c:IsA("TextButton") then
                tween(c, {BackgroundColor3 = c.Text == ct and C.accent or C.cardHover})
                c.TextColor3 = c.Text == ct and C.white or C.textDim
            end
        end
    end)
end

-- ════════════════════════════════════════════════════
--  TAB: REWARDS
-- ════════════════════════════════════════════════════
local rewardsPage = newPage("rewards")

buildSectionHeader(rewardsPage, L("sec_daily"))
buildToggle(rewardsPage, "claimDaily", L("lbl_claimdaily"))

buildSectionHeader(rewardsPage, L("sec_quests"))
buildToggle(rewardsPage, "claimQuests", L("lbl_claimquest"))
buildToggle(rewardsPage, "autoRedeem", L("lbl_autoredeem"))

buildSectionHeader(rewardsPage, L("sec_bp"))
buildToggle(rewardsPage, "claimBP", L("lbl_claimbp"))

buildSectionHeader(rewardsPage, L("sec_events"))
buildToggle(rewardsPage, "claimEvents", L("lbl_claimevents"))
buildToggle(rewardsPage, "claimIndex", L("lbl_claimindex"))
buildToggle(rewardsPage, "claimMilestone", L("lbl_claimmilestone"))
buildToggle(rewardsPage, "claimGroup", L("lbl_claimgroup"))

-- Claim All button
local claimSpacer = newInstance("Frame", {Size=UDim2.new(1,0,0,4), BackgroundTransparency=1}, rewardsPage)
buildButton(rewardsPage, L("btn_claimall"), C.btnGreen, function()
    setStatus("● "..L("status_claiming"), C.statusWarn)
    task.spawn(function()
        if Config.claimDaily    then invoke("claim_daily_reward") task.wait(0.3) end
        if Config.claimQuests   then invoke("redeem_all_quests") task.wait(0.3) end
        if Config.claimBP       then invoke("claim_battlepass_rewards") task.wait(0.3) end
        if Config.claimEvents   then invoke("events_claim") task.wait(0.3) end
        if Config.claimEvents   then invoke("event_pass_claim") task.wait(0.3) end
        if Config.claimIndex    then invoke("claim_all_index") task.wait(0.3) end
        if Config.claimMilestone then invoke("ClaimMilestone") task.wait(0.3) end
        if Config.claimGroup    then invoke("ClaimGroupRewards") task.wait(0.3) end
        invoke("claim_free_rewards") task.wait(0.2)
        invoke("login_rewards_claim") task.wait(0.2)
        invoke("claim_guidebook") task.wait(0.2)
        invoke("claim_release_rewards") task.wait(0.2)
        setStatus("● "..L("status_idle"), C.statusOk)
    end)
end)

-- ════════════════════════════════════════════════════
--  TAB: SETTINGS
-- ════════════════════════════════════════════════════
local settingsPage = newPage("settings")

buildSectionHeader(settingsPage, L("sec_language"))

-- Language selector grid
local langFrame = newInstance("Frame", {
    BackgroundColor3 = C.card,
    Size = UDim2.new(1, 0, 0, 68),
}, settingsPage)
corner(8, langFrame)
padding(8,8,8,8, langFrame)

local langGrid = newInstance("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
}, langFrame)
local uiGrid = newInstance("UIGridLayout", {
    CellSize = UDim2.new(0, 68, 0, 24),
    CellPaddingSize = UDim2.new(0, 4, 0, 4),
    HorizontalAlignment = Enum.HorizontalAlignment.Left,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, langGrid)

local langFlags = {EN="🇬🇧", TR="🇹🇷", PT="🇧🇷", DE="🇩🇪", FR="🇫🇷", JP="🇯🇵"}
local langBtns = {}

local function updateLangButtons()
    for lk, btn in pairs(langBtns) do
        local active = (Config.language == lk)
        tween(btn, {BackgroundColor3 = active and C.accent or C.cardHover})
        btn.TextColor3 = active and C.white or C.textDim
    end
end

for _, lk in ipairs({"EN","TR","PT","DE","FR","JP"}) do
    local btn = newInstance("TextButton", {
        Text = (langFlags[lk] or "") .. " " .. lk,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Config.language == lk and C.white or C.textDim,
        BackgroundColor3 = Config.language == lk and C.accent or C.cardHover,
    }, langGrid)
    corner(5, btn)
    btn.MouseButton1Click:Connect(function()
        Config.language = lk
        updateLangButtons()
        -- Update all visible labels would require a full rebuild;
        -- for simplicity we just notify user
        setStatus("● Lang: "..lk, C.accentGlow)
    end)
    langBtns[lk] = btn
end

buildSectionHeader(settingsPage, L("sec_ui"))

-- Keybind display
local kbFrame = newInstance("Frame", {
    BackgroundColor3 = C.card,
    Size = UDim2.new(1, 0, 0, 36),
}, settingsPage)
corner(8, kbFrame)
padding(0,0,10,10, kbFrame)

newInstance("TextLabel", {
    Text = L("lbl_keybind")..":",
    Font = Enum.Font.GothamMedium,
    TextSize = 12,
    TextColor3 = C.text,
    BackgroundTransparency = 1,
    Size = UDim2.new(0.6, 0, 1, 0),
    TextXAlignment = Enum.TextXAlignment.Left,
}, kbFrame)

local kbDisplay = newInstance("TextButton", {
    Text = "RCtrl",
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = C.accent,
    BackgroundColor3 = C.card,
    Size = UDim2.new(0, 70, 0, 24),
    Position = UDim2.new(1, -78, 0.5, -12),
}, kbFrame)
corner(5, kbDisplay)
stroke(1, C.accent, kbDisplay)

local listeningForKey = false
kbDisplay.MouseButton1Click:Connect(function()
    listeningForKey = true
    kbDisplay.Text = "..."
    kbDisplay.TextColor3 = C.statusWarn
end)

UserInputService.InputBegan:Connect(function(input, gp)
    if listeningForKey and not gp then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            Config.guiKey = input.KeyCode
            kbDisplay.Text = input.KeyCode.Name:sub(1,8)
            kbDisplay.TextColor3 = C.accent
            listeningForKey = false
        end
    end
end)

-- ════════════════════════════════════════════════════
--  TAB: INFO
-- ════════════════════════════════════════════════════
local infoPage = newPage("info")

local function infoRow(parent, label, value, valueColor)
    local row = newInstance("Frame", {
        BackgroundColor3 = C.card,
        Size = UDim2.new(1, 0, 0, 32),
    }, parent)
    corner(6, row)
    padding(0,0,10,10, row)

    newInstance("TextLabel", {
        Text = label,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = C.textDim,
        BackgroundTransparency = 1,
        Size = UDim2.new(0.45, 0, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    newInstance("TextLabel", {
        Text = value,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = valueColor or C.text,
        BackgroundTransparency = 1,
        Size = UDim2.new(0.55, 0, 1, 0),
        Position = UDim2.new(0.45, 0, 0, 0),
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)
    return row
end

buildSectionHeader(infoPage, "MAYSU LOADER")
infoRow(infoPage, L("ver_label"),    "v3.0",             C.accentGlow)
infoRow(infoPage, L("game_label"),   "Anime Crusaders X",C.text)
infoRow(infoPage, L("player_label"), player.Name,         C.textAccent)
infoRow(infoPage, L("disc_label"),   "Maysu Hub",         C.textDim)

buildSectionHeader(infoPage, "CREDITS")
infoRow(infoPage, "Script By",   "Maysu",   C.accentGlow)
infoRow(infoPage, "Scanner By",  "Maysu",   C.text)
infoRow(infoPage, "Remotes",     "696 found", C.statusOk)

local spacer2 = newInstance("Frame", {Size=UDim2.new(1,0,0,4), BackgroundTransparency=1}, infoPage)

-- Copy script link button
buildButton(infoPage, "📋 Copy Loader URL", C.btnBlue, function()
    local url = "loadstring(game:HttpGet('https://raw.githubusercontent.com/Pusat331/maysu-loader/main/Maysu_ACX_v3.lua'))()"
    if setclipboard then setclipboard(url) end
    setStatus("● URL Copied!", C.statusOk)
end)

-- ════════════════════════════════════════════════════
--  ACTIVATE DEFAULT TAB
-- ════════════════════════════════════════════════════
switchTab("farm")

-- ════════════════════════════════════════════════════
--  OPEN ANIMATION
-- ════════════════════════════════════════════════════
Window.Size = UDim2.new(0, W, 0, 0)
Window.Position = UDim2.new(0.5, -W/2, 0.5, 0)
task.defer(function()
    tween(Window, {
        Size = UDim2.new(0, W, 0, H),
        Position = UDim2.new(0.5, -W/2, 0.5, -H/2),
    }, 0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end)

-- ════════════════════════════════════════════════════
--  TOGGLE KEYBIND
-- ════════════════════════════════════════════════════
UserInputService.InputBegan:Connect(function(input, gp)
    if gp or listeningForKey then return end
    if input.KeyCode == Config.guiKey then
        Config.guiVisible = not Config.guiVisible
        Window.Visible = Config.guiVisible
        if Config.guiVisible then
            tween(Window, {
                Size = UDim2.new(0, W, 0, H),
                Position = UDim2.new(0.5, -W/2, 0.5, -H/2),
            }, 0.25, Enum.EasingStyle.Back)
        end
    end
end)

-- ════════════════════════════════════════════════════
--  GAME LOGIC — SERVER EVENT LISTENERS
-- ════════════════════════════════════════════════════
listen("game_finished", function()
    task.wait(1.5)
    if Config.autoRedeem then
        invoke("redeem_all_quests")
        invoke("claim_daily_reward")
        task.wait(0.3)
    end
    if Config.autoFarm and Config.autoStart then
        task.wait(2)
        if Config.priorityMode == "Event" then
            invoke("playhub_enter_event")
        elseif Config.priorityMode == "Raid" then
            invoke("request_start_dungeon")
        elseif Config.priorityMode == "Infinite" then
            invoke("request_start_infinite_tower")
        else
            invoke("request_start_game")
        end
    end
end)

listen("wave_started", function(waveData)
    if Config.skipWave then
        task.wait(0.5)
        invoke("vote_wave_skip")
    end
end)

listen("boss_wave", function()
    -- Don't skip boss waves — just let it play
end)

-- ════════════════════════════════════════════════════
--  AUTO-UPGRADE LOOP
-- ════════════════════════════════════════════════════
-- Anti-AFK loop (her 60 sn)
task.spawn(function()
    while true do
        task.wait(60)
        if Config.antiAFK then
            pcall(function()
                local VU = game:GetService("VirtualUser")
                VU:CaptureController()
                VU:ClickButton2(Vector2.new(0,0))
            end)
            pcall(function()
                local char = player.Character
                if char then
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    if hum then hum.Jump = true end
                end
            end)
        end
    end
end)

-- Auto-upgrade on a slower loop
task.spawn(function()
    while true do
        task.wait(5)
        if Config.autoUpgrade then
            local units = workspace:FindFirstChild("_UNITS")
            if units then
                for _, unit in ipairs(units:GetChildren()) do
                    if unit.Name ~= "" then
                        invoke("upgrade_unit_ingame", unit.Name)
                        task.wait(0.1)
                    end
                end
            end
        end
        -- Auto cook
        if Config.autoCook then
            local cookGui = player.PlayerGui:FindFirstChild("CookingHud")
            if cookGui then
                local burnBtn = cookGui:FindFirstChild("Burn", true)
                if burnBtn and burnBtn:IsA("TextButton") then
                    local ok = pcall(function() burnBtn.MouseButton1Click:Fire() end)
                end
            end
        end
    end
end)

-- ════════════════════════════════════════════════════
--  NOTIFICATION
-- ════════════════════════════════════════════════════
pcall(function()
    StarterGui:SetCore("SendNotification", {
        Title = "Maysu Loader v3.0",
        Text = "Loaded! Press RCtrl to toggle.",
        Duration = 4,
    })
end)

setStatus("● "..L("status_idle"), C.statusOk)

print("[Maysu Loader v3.0] Loaded — Language: "..Config.language)
print("[Maysu Loader v3.0] Toggle key: "..Config.guiKey.Name)
