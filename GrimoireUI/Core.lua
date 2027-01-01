local ADDON_NAME, NS = ...
GrimoireUI = NS
NS.Name = ADDON_NAME or "GrimoireUI"
local metaVersion = C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(NS.Name, "Version")
NS.Version = (type(metaVersion) == "string" and metaVersion ~= "") and metaVersion or "dev"

---------------------------------------------------------------------------
-- Theme Registry (Zero new TGAs required — switches cleanly on /reload)
---------------------------------------------------------------------------

NS.ThemeOrder = { "shadow", "fel", "ember", "blood" }

-- Mutable accent slots retain legacy shadow names: `amethyst` = primary accent, `voidViolet` = deep accent.
NS.Themes = {
    shadow = {
        label                  = "Shadow / Soul Shard",
        bgPrimary              = { 0.051, 0.039, 0.071, 0.94 }, -- #0D0A12
        bgInset                = { 0.114, 0.094, 0.153, 0.90 }, -- #1D1827
        ironTint               = { 0.227, 0.200, 0.278, 1.00 }, -- #3A3347
        silverEdge             = { 0.427, 0.384, 0.490, 1.00 }, -- #6D627D
        amethyst               = { 0.653, 0.418, 0.941, 1.00 }, -- #A76BF0 (primary accent, AA on stone)
        voidViolet             = { 0.370, 0.170, 0.594, 1.00 }, -- #5E2B97 (deep accent)
        boneText               = { 0.902, 0.863, 0.941, 1.00 }, -- #E6DCF0
        ashText                = { 0.808, 0.780, 0.839, 1.00 }, -- #CEC7D6
        smokeText              = { 0.579, 0.542, 0.633, 1.00 }, -- #948AA1 (AA on dark surfaces)
        crimson                = { 0.952, 0.247, 0.300, 1.00 }, -- #F33F4C (danger/debuff/interrupt)
        healthGreen            = { 0.161, 0.639, 0.361, 1.00 }, -- #29A35C
        borderIron             = { 0.620, 0.575, 0.680, 1.00 }, -- cool pewter on neutral GothicBorder.tga
        bgSlate                = { 1.000, 1.000, 1.000, 0.96 }, -- preserves GrimoireBg.tga
        paneBg                 = { 0.114, 0.094, 0.153, 0.94 },
        paneEdge               = { 0.360, 0.300, 0.440, 0.80 },
        sectionHeader          = { 0.768, 0.607, 0.959, 1.00 },
        headerStrip            = { 0.145, 0.118, 0.196, 0.94 },
        closePlateBg           = { 0.110, 0.085, 0.160, 0.92 },
        btnHoverBg             = { 0.145, 0.105, 0.210, 0.96 },
        btnDirtyBg             = { 0.180, 0.100, 0.280, 0.96 },
        slotBg                 = { 0.055, 0.042, 0.082, 0.82 },
        plinthBg               = { 0.082, 0.067, 0.118, 0.90 },
        plinthEdge             = { 0.427, 0.384, 0.490, 0.72 },
        trayBg                 = { 0.055, 0.042, 0.082, 0.52 },
        xpFill                 = { 0.353, 0.271, 0.820, 1.00 }, -- #5A45D1 indigo XP (clear of accent & rested)
        xpRested               = { 0.322, 0.759, 0.964, 0.78 }, -- #52C2F6 bright sky (CVD-safe vs XP)
        buffBorder             = { 0.780, 0.750, 0.850, 0.90 },
        tooltipBorderSecondary = { 0.560, 0.680, 0.480, 1.00 },
        haloColor              = { 0.653, 0.380, 0.980, 1.00 },
        pulseColor             = { 0.620, 0.340, 0.960, 1.00 },
        rippleColor            = { 0.740, 0.440, 1.000, 1.00 },
        rippleAltColor         = { 0.600, 0.250, 0.960, 1.00 },
        ringRestTint           = { 0.880, 0.720, 1.000, 1.00 },
        ringHoverTint          = { 1.000, 0.860, 1.000, 1.00 },
        recolorMinimapIcon     = false,
    },
    fel = {
        label                  = "Fel / Affliction",
        -- 60% charcoal obsidian substrate, 30% weathered iron/brass, 10% chartreuse-fel emission
        bgPrimary              = { 0.055, 0.059, 0.057, 0.94 }, -- #0E0F0E
        bgInset                = { 0.110, 0.122, 0.114, 0.90 }, -- #1C1F1D
        ironTint               = { 0.240, 0.248, 0.242, 1.00 },
        silverEdge             = { 0.440, 0.435, 0.415, 1.00 },
        amethyst               = { 0.431, 0.819, 0.156, 1.00 }, -- #6ED128 chartreuse fel (tamed from L 81%)
        voidViolet             = { 0.094, 0.427, 0.098, 1.00 }, -- #186D19 deep fel jade
        boneText               = { 0.929, 0.902, 0.847, 1.00 }, -- #EDE6D8 warm parchment bone
        ashText                = { 0.812, 0.796, 0.761, 1.00 },
        smokeText              = { 0.571, 0.561, 0.530, 1.00 }, -- #928F87 (AA on dark surfaces)
        crimson                = { 0.952, 0.247, 0.300, 1.00 }, -- #F33F4C (danger/debuff/interrupt)
        healthGreen            = { 0.161, 0.639, 0.361, 1.00 },
        borderIron             = { 0.600, 0.585, 0.550, 1.00 }, -- neutral-warm aged iron
        bgSlate                = { 0.910, 0.920, 0.905, 0.96 }, -- stone slate, no mint wash
        paneBg                 = { 0.110, 0.122, 0.114, 0.94 },
        paneEdge               = { 0.360, 0.350, 0.320, 0.80 },
        sectionHeader          = { 0.832, 0.701, 0.422, 1.00 }, -- aged brass secondary accent
        headerStrip            = { 0.141, 0.153, 0.145, 0.94 },
        closePlateBg           = { 0.105, 0.112, 0.107, 0.92 },
        btnHoverBg             = { 0.115, 0.175, 0.110, 0.96 },
        btnDirtyBg             = { 0.130, 0.225, 0.115, 0.96 },
        slotBg                 = { 0.055, 0.059, 0.057, 0.82 },
        plinthBg               = { 0.082, 0.090, 0.085, 0.90 },
        plinthEdge             = { 0.440, 0.435, 0.415, 0.72 },
        trayBg                 = { 0.055, 0.059, 0.057, 0.52 },
        xpFill                 = { 0.555, 0.327, 0.821, 1.00 }, -- #8E53D1 soul-violet XP (clear of HP & fel)
        xpRested               = { 0.322, 0.759, 0.964, 0.78 }, -- #52C2F6 bright sky (CVD-safe vs XP)
        buffBorder             = { 0.760, 0.745, 0.710, 0.90 },
        tooltipBorderSecondary = { 0.740, 0.630, 0.380, 1.00 },
        haloColor              = { 0.420, 0.850, 0.180, 1.00 },
        pulseColor             = { 0.400, 0.830, 0.160, 1.00 },
        rippleColor            = { 0.520, 0.920, 0.280, 1.00 },
        rippleAltColor         = { 0.240, 0.680, 0.160, 1.00 },
        ringRestTint           = { 0.680, 0.920, 0.600, 1.00 },
        ringHoverTint          = { 0.860, 1.000, 0.780, 1.00 },
        recolorMinimapIcon     = true,
    },
    ember = {
        label                  = "Ember / Destruction",
        -- 60% volcanic soot substrate, 30% forged iron/gold, 10% molten ember emission
        bgPrimary              = { 0.060, 0.055, 0.054, 0.94 }, -- #0F0E0E
        bgInset                = { 0.122, 0.110, 0.106, 0.90 }, -- #1F1C1B
        ironTint               = { 0.255, 0.238, 0.230, 1.00 },
        silverEdge             = { 0.465, 0.430, 0.405, 1.00 },
        amethyst               = { 0.986, 0.481, 0.158, 1.00 }, -- #FB7B28 molten ember
        voidViolet             = { 0.537, 0.173, 0.068, 1.00 }, -- #892C11 burnt rust
        boneText               = { 0.929, 0.902, 0.847, 1.00 }, -- #EDE6D8 warm parchment bone
        ashText                = { 0.820, 0.792, 0.753, 1.00 },
        smokeText              = { 0.585, 0.556, 0.527, 1.00 }, -- #958E86 (AA on dark surfaces)
        crimson                = { 0.941, 0.207, 0.363, 1.00 }, -- #F0355D carmine danger (distinct from ember)
        healthGreen            = { 0.161, 0.639, 0.361, 1.00 },
        borderIron             = { 0.625, 0.585, 0.555, 1.00 }, -- smoked forged iron
        bgSlate                = { 0.920, 0.895, 0.880, 0.96 }, -- soot slate, no salmon wash
        paneBg                 = { 0.122, 0.110, 0.106, 0.94 },
        paneEdge               = { 0.390, 0.345, 0.315, 0.80 },
        sectionHeader          = { 0.896, 0.763, 0.495, 1.00 }, -- pale amber-gold secondary accent
        headerStrip            = { 0.153, 0.137, 0.133, 0.94 },
        closePlateBg           = { 0.118, 0.106, 0.100, 0.92 },
        btnHoverBg             = { 0.210, 0.125, 0.085, 0.96 },
        btnDirtyBg             = { 0.270, 0.145, 0.080, 0.96 },
        slotBg                 = { 0.062, 0.055, 0.052, 0.82 },
        plinthBg               = { 0.090, 0.082, 0.078, 0.90 },
        plinthEdge             = { 0.465, 0.430, 0.405, 0.72 },
        trayBg                 = { 0.062, 0.055, 0.052, 0.52 },
        xpFill                 = { 0.882, 0.722, 0.271, 1.00 }, -- #E1B845 antique gold XP
        xpRested               = { 0.300, 0.710, 0.968, 0.78 }, -- #4CB5F7 bright sky
        buffBorder             = { 0.775, 0.745, 0.710, 0.90 },
        tooltipBorderSecondary = { 0.780, 0.660, 0.420, 1.00 },
        haloColor              = { 0.986, 0.481, 0.158, 1.00 },
        pulseColor             = { 0.960, 0.440, 0.140, 1.00 },
        rippleColor            = { 1.000, 0.580, 0.260, 1.00 },
        rippleAltColor         = { 0.860, 0.320, 0.120, 1.00 },
        ringRestTint           = { 0.980, 0.780, 0.600, 1.00 },
        ringHoverTint          = { 1.000, 0.880, 0.740, 1.00 },
        recolorMinimapIcon     = true,
    },
    blood = {
        label                  = "Blood / Crimson",
        -- 60% obsidian slate substrate, 30% wrought iron/gold, 10% scarlet blood emission
        bgPrimary              = { 0.060, 0.054, 0.057, 0.94 }, -- #0F0E0F
        bgInset                = { 0.122, 0.106, 0.114, 0.90 }, -- #1F1B1D
        ironTint               = { 0.252, 0.232, 0.240, 1.00 },
        silverEdge             = { 0.460, 0.420, 0.432, 1.00 },
        amethyst               = { 0.918, 0.252, 0.376, 1.00 }, -- #EA4060 blood crimson (AA on stone)
        voidViolet             = { 0.506, 0.059, 0.169, 1.00 }, -- #810F2B dark wine
        boneText               = { 0.929, 0.902, 0.847, 1.00 }, -- #EDE6D8 warm parchment bone
        ashText                = { 0.816, 0.788, 0.761, 1.00 },
        smokeText              = { 0.582, 0.555, 0.540, 1.00 }, -- #948E8A (AA on dark surfaces)
        crimson                = { 1.000, 0.516, 0.230, 1.00 }, -- #FF843B flame-amber danger (distinct from blood)
        healthGreen            = { 0.161, 0.639, 0.361, 1.00 },
        borderIron             = { 0.615, 0.575, 0.585, 1.00 }, -- cold wrought iron
        bgSlate                = { 0.915, 0.890, 0.895, 0.96 }, -- obsidian slate, no pink wash
        paneBg                 = { 0.122, 0.106, 0.114, 0.94 },
        paneEdge               = { 0.380, 0.335, 0.350, 0.80 },
        sectionHeader          = { 0.835, 0.714, 0.484, 1.00 }, -- tarnished gold secondary accent
        headerStrip            = { 0.153, 0.133, 0.141, 0.94 },
        closePlateBg           = { 0.118, 0.100, 0.107, 0.92 },
        btnHoverBg             = { 0.210, 0.100, 0.125, 0.96 },
        btnDirtyBg             = { 0.270, 0.110, 0.145, 0.96 },
        slotBg                 = { 0.062, 0.054, 0.057, 0.82 },
        plinthBg               = { 0.090, 0.078, 0.084, 0.90 },
        plinthEdge             = { 0.460, 0.420, 0.432, 0.72 },
        trayBg                 = { 0.062, 0.054, 0.057, 0.52 },
        xpFill                 = { 0.549, 0.312, 0.803, 1.00 }, -- #8C50CD royal violet XP
        xpRested               = { 0.322, 0.759, 0.964, 0.78 }, -- #52C2F6 bright sky (CVD-safe vs XP)
        buffBorder             = { 0.770, 0.740, 0.745, 0.90 },
        tooltipBorderSecondary = { 0.760, 0.650, 0.440, 1.00 },
        haloColor              = { 0.920, 0.240, 0.370, 1.00 },
        pulseColor             = { 0.900, 0.220, 0.350, 1.00 },
        rippleColor            = { 0.980, 0.360, 0.470, 1.00 },
        rippleAltColor         = { 0.720, 0.140, 0.260, 1.00 },
        ringRestTint           = { 0.960, 0.720, 0.780, 1.00 },
        ringHoverTint          = { 1.000, 0.840, 0.880, 1.00 },
        recolorMinimapIcon     = true,
    },
}

-- Mutable table kept at a single reference so every module's `local P = NS.Palette` stays live.
NS.Palette = {}

function NS.ResolveThemeKey(raw)
    if type(raw) ~= "string" then
        return "shadow"
    end
    local key = raw:lower():gsub("[%s_%-]", "")
    if NS.Themes[key] then
        return key
    end
    return "shadow"
end

function NS.ApplyTheme(rawKey)
    local key = NS.ResolveThemeKey(rawKey)
    local src = NS.Themes[key]
    for k, v in pairs(src) do
        NS.Palette[k] = v
    end
    NS.ActiveTheme = key
    -- Keep shared SkinHelpers aliases synchronized with the active theme
    NS.BorderIron = NS.Palette.borderIron
    NS.BgSlate = NS.Palette.bgSlate
    NS.PaneBg = NS.Palette.paneBg
    NS.PaneEdge = NS.Palette.paneEdge
    NS.SectionHeader = NS.Palette.sectionHeader
    return key
end

function NS.ColorHex(c)
    if type(c) ~= "table" then
        return "|cffffffff"
    end
    local function byte(v)
        local n = math.floor((tonumber(v) or 0) * 255 + 0.5)
        if n < 0 then n = 0 elseif n > 255 then n = 255 end
        return n
    end
    return string.format("|cff%02x%02x%02x", byte(c[1]), byte(c[2]), byte(c[3]))
end

function NS.FormatTitle()
    return NS.ColorHex(NS.Palette.amethyst) .. "Grimoire|r" .. NS.ColorHex(NS.Palette.boneText) .. "UI|r"
end

NS.ApplyTheme("shadow")

local TEX_ROOT = "Interface\\AddOns\\GrimoireUI\\Media\\Textures\\"
local FONT_ROOT = "Interface\\AddOns\\GrimoireUI\\Media\\Fonts\\"

function NS.FormatTexturePath(name)
    local clean = tostring(name or ""):gsub("%.tga$", "")
    return TEX_ROOT .. clean
end

NS.Media = {
    GothicBorder       = NS.FormatTexturePath("GothicBorder"),
    GothicBorderAccent = NS.FormatTexturePath("GothicBorderAccent"),
    GrimoireBg         = NS.FormatTexturePath("GrimoireBg"),
    EndCapLeft         = NS.FormatTexturePath("EndCap_Left"),
    EndCapEyes         = NS.FormatTexturePath("EndCap_Eyes"),
    ButtonFrame        = NS.FormatTexturePath("ButtonFrame"),
    ButtonFrameAccent  = NS.FormatTexturePath("ButtonFrameAccent"),
    ButtonPlate        = NS.FormatTexturePath("ButtonPlate"),
    ButtonGlow         = NS.FormatTexturePath("ButtonGlow"),
    CornerOrnament     = NS.FormatTexturePath("CornerOrnament"),
    Divider            = NS.FormatTexturePath("Divider"),
    HeaderCrest        = NS.FormatTexturePath("HeaderCrest"),
    VignetteGlow       = NS.FormatTexturePath("VignetteGlow"),
    CastBarFinial      = NS.FormatTexturePath("CastBarFinial"),
    CastBarEnergy      = NS.FormatTexturePath("CastBarEnergy"),
    CastBarSpark       = NS.FormatTexturePath("CastBarSpark"),
    CastBarRunes       = NS.FormatTexturePath("CastBarRunes"),
    MinimapRing        = NS.FormatTexturePath("MinimapRing"),
    MinimapRunes       = NS.FormatTexturePath("MinimapRunes"),
    UnitFrameRing      = NS.FormatTexturePath("UnitFrameRing"),
    UnitFrameRingGems  = NS.FormatTexturePath("UnitFrameRingGems"),
    EliteWings         = NS.FormatTexturePath("EliteWings"),
    StatusBar          = NS.FormatTexturePath("StatusBar"),
    CloseBtn           = NS.FormatTexturePath("CloseBtn"),
    MinimapIcon        = NS.FormatTexturePath("MinimapIcon"),
    PortraitImp        = NS.FormatTexturePath("Portrait_Imp"),
    PortraitVoidwalker = NS.FormatTexturePath("Portrait_Voidwalker"),
    PortraitSuccubus   = NS.FormatTexturePath("Portrait_Succubus"),
    PortraitFelhunter  = NS.FormatTexturePath("Portrait_Felhunter"),
    PortraitFelDemon   = NS.FormatTexturePath("Portrait_FelDemon"),
    PortraitInfernal   = NS.FormatTexturePath("Portrait_Infernal"),
    Fonts = {
        Header = FONT_ROOT .. "GothicHeader.ttf",
        Body   = FONT_ROOT .. "GothicBody.ttf",
    },
}

---------------------------------------------------------------------------
-- Defaults & SavedVariables
---------------------------------------------------------------------------

NS.Defaults = {
    enabled = true,
    theme = "shadow",
    minimapAngle = 225,
    castBarPos = nil,
    modules = {
        fonts      = true,
        actionBars = true,
        unitFrames = true,
        minimap    = true,
        tooltips   = true,
        chat       = true,
        panels     = true,
        endCaps        = true,
        upperBarTray   = true,
        demonPortraits = true,
        animations     = true,
        castBar        = true,
    },
}

local CANONICAL_MODULES = {
    fonts      = "fonts",
    font       = "fonts",
    actionbars = "actionBars",
    actionbar  = "actionBars",
    bars       = "actionBars",
    unitframes = "unitFrames",
    unitframe  = "unitFrames",
    units      = "unitFrames",
    minimap    = "minimap",
    map        = "minimap",
    tooltips   = "tooltips",
    tooltip    = "tooltips",
    chat       = "chat",
    panels     = "panels",
    panel      = "panels",
    windows    = "panels",
    endcaps        = "endCaps",
    endcap         = "endCaps",
    gargoyles      = "endCaps",
    upperbartray   = "upperBarTray",
    bartray        = "upperBarTray",
    tray           = "upperBarTray",
    demonportraits = "demonPortraits",
    demons         = "demonPortraits",
    petportraits   = "demonPortraits",
    animations     = "animations",
    animation      = "animations",
    anim           = "animations",
    effects        = "animations",
    fx             = "animations",
    castbar        = "castBar",
}

---------------------------------------------------------------------------
-- Pure Helpers (Unit-Testable)
---------------------------------------------------------------------------

function NS.UnpackColor(c, alphaOverride)
    if type(c) ~= "table" then
        return 1, 1, 1, alphaOverride or 1
    end
    return c[1] or 1, c[2] or 1, c[3] or 1, alphaOverride or c[4] or 1
end

function NS.NormalizeToggleKey(raw)
    if type(raw) ~= "string" then
        return nil
    end
    local key = raw:lower():gsub("[%s_%-]", "")
    return CANONICAL_MODULES[key]
end

function NS.BuildBackdropSpec(edgeSize, inset)
    local es = tonumber(edgeSize) or 16
    local ins = tonumber(inset) or 4
    return {
        bgFile   = NS.Media.GrimoireBg,
        edgeFile = NS.Media.GothicBorder,
        tile     = true,
        tileSize = 256,
        edgeSize = es,
        insets   = { left = ins, right = ins, top = ins, bottom = ins },
    }
end

local DEMON_FAMILY_MAP = {
    imp        = "PortraitImp",
    ["fel imp"] = "PortraitImp",
    voidwalker = "PortraitVoidwalker",
    voidlord   = "PortraitVoidwalker",
    succubus   = "PortraitSuccubus",
    sayaad     = "PortraitSuccubus",
    incubus    = "PortraitSuccubus",
    shivarra   = "PortraitSuccubus",
    felhunter  = "PortraitFelhunter",
    observer   = "PortraitFelhunter",
    felguard   = "PortraitFelDemon",
    wrathguard = "PortraitFelDemon",
    doomguard  = "PortraitFelDemon",
    infernal   = "PortraitInfernal",
}

function NS.ResolveDemonPortraitKey(family)
    if type(family) ~= "string" then
        return nil
    end
    if issecretvalue ~= nil and issecretvalue(family) then
        return nil
    end
    local key = family:lower():gsub("^%s+", ""):gsub("%s+$", "")
    return DEMON_FAMILY_MAP[key]
end

function NS.IsDarkInkColor(r, g, b)
    if issecretvalue ~= nil and (issecretvalue(r) or issecretvalue(g) or issecretvalue(b)) then
        return false
    end
    if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then
        return false
    end
    return (0.299 * r + 0.587 * g + 0.114 * b) < 0.45
end

local ENDCAP_FILE_IDS = {
    [136409] = true, -- UI-MainMenuBar-EndCap-Dwarf
    [136410] = true, -- UI-MainMenuBar-EndCap-Human
}

function NS.IsEndCapTextureMatch(atlas, name, texVal, parentName)
    if issecretvalue ~= nil then
        if issecretvalue(atlas) or issecretvalue(name) or issecretvalue(texVal) or issecretvalue(parentName) then
            return false
        end
    end
    if type(texVal) == "number" and ENDCAP_FILE_IDS[texVal] then
        return true
    end
    local texStr = texVal ~= nil and tostring(texVal) or ""
    if texStr == "136409" or texStr == "136410" then
        return true
    end
    local combined = (tostring(atlas or "") .. " " .. tostring(name or "") .. " " .. texStr .. " " .. tostring(parentName or "")):lower()
    return combined:find("gryphon", 1, true) ~= nil
        or combined:find("wyvern", 1, true) ~= nil
        or combined:find("endcap", 1, true) ~= nil
        or combined:find("end-cap", 1, true) ~= nil
end

function NS.IsBottomEndCapGeometry(l, r, b, t, btn1Left, midX)
    if issecretvalue ~= nil and (issecretvalue(l) or issecretvalue(r) or issecretvalue(b) or issecretvalue(t) or issecretvalue(btn1Left) or issecretvalue(midX)) then
        return nil
    end
    if type(l) ~= "number" or type(r) ~= "number" or type(b) ~= "number" or type(t) ~= "number"
        or type(btn1Left) ~= "number" or type(midX) ~= "number" then
        return nil
    end
    local w = r - l
    local h = t - b
    if b < -40 or b > 45 then
        return nil
    end
    if w < 75 or w > 190 or h < 75 or h > 190 then
        return nil
    end
    local aspect = w / h
    if aspect < 0.65 or aspect > 1.55 then
        return nil
    end
    local cx = (l + r) * 0.5
    local halfSpan = midX - btn1Left
    if cx < midX and r >= btn1Left - 60 and r <= btn1Left + 45 then
        return "left"
    end
    if cx > midX and halfSpan > 100 and l >= (midX + halfSpan) - 80 and l <= (midX + halfSpan) + 120 then
        return "right"
    end
    return nil
end

function NS.QueuePush(queue, order, key, fn)
    if type(queue) ~= "table" or type(order) ~= "table" or key == nil or type(fn) ~= "function" then
        return false
    end
    if queue[key] == nil then
        order[#order + 1] = key
    end
    queue[key] = fn
    return true
end

function NS.IsModuleEnabled(name)
    if not GrimoireUIDB or not GrimoireUIDB.enabled then
        return false
    end
    local m = GrimoireUIDB.modules
    if not m then
        return false
    end
    local v = m[name]
    if v == nil then
        return false
    end
    return v ~= false
end

function NS.ShouldSkinCastBar()
    if not GrimoireUIDB or not GrimoireUIDB.enabled then
        return false
    end
    local m = GrimoireUIDB.modules
    return m ~= nil and m.castBar ~= nil and m.castBar ~= false
end

local function CopyDefaults(dst, src)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then
                dst[k] = {}
            end
            CopyDefaults(dst[k], v)
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

local function SafeText(val)
    if (NS.IsSecret and NS.IsSecret(val)) or (issecretvalue ~= nil and issecretvalue(val)) then
        return "<secret>"
    end
    return tostring(val)
end

function NS.Print(msg)
    local prefix = NS.FormatTitle() .. ": "
    if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
        DEFAULT_CHAT_FRAME:AddMessage(prefix .. SafeText(msg))
    end
end

NS._errors = {}
local errorSeen = {}
local errorSeenCount = 0

function NS.RecordError(source, err)
    local msg = SafeText(source or "hook") .. ": " .. SafeText(err)
    if not errorSeen[msg] then
        if errorSeenCount >= 50 then
            return
        end
        errorSeen[msg] = 1
        errorSeenCount = errorSeenCount + 1
        if #NS._errors < 10 then
            NS._errors[#NS._errors + 1] = msg
        end
        NS.Print(NS.ColorHex(NS.Palette.crimson) .. "Hook error|r (" .. msg .. ")")
    else
        errorSeen[msg] = errorSeen[msg] + 1
    end
end

---------------------------------------------------------------------------
-- Combat Lockdown Deferral Queue
---------------------------------------------------------------------------

local combatQueue = {}
local combatOrder = {}

function NS:RunOutOfCombat(key, fn)
    if InCombatLockdown and InCombatLockdown() then
        NS.QueuePush(combatQueue, combatOrder, key, fn)
        return false
    end
    local ok, err = pcall(fn)
    if not ok then
        NS.Print(NS.ColorHex(NS.Palette.crimson) .. "Error|r (" .. tostring(key) .. "): " .. tostring(err))
    end
    return ok
end

local function FlushCombatQueue()
    if #combatOrder == 0 then
        return
    end
    local keys = combatOrder
    local fns = combatQueue
    combatOrder = {}
    combatQueue = {}
    for i = 1, #keys do
        local k = keys[i]
        local fn = fns[k]
        if fn then
            local ok, err = pcall(fn)
            if not ok then
                NS.Print(NS.ColorHex(NS.Palette.crimson) .. "Deferred error|r (" .. tostring(k) .. "): " .. tostring(err))
            end
        end
    end
end

---------------------------------------------------------------------------
-- Module Registry
---------------------------------------------------------------------------

local modules = {}
local moduleOrder = {}

function NS:RegisterModule(name, initFn)
    if not modules[name] then
        moduleOrder[#moduleOrder + 1] = name
    end
    modules[name] = initFn
end

local function InitModules()
    for i = 1, #moduleOrder do
        local name = moduleOrder[i]
        local fn = modules[name]
        if fn and NS.IsModuleEnabled(name) then
            local ok, err = pcall(fn, NS)
            if not ok then
                NS.Print(NS.ColorHex(NS.Palette.crimson) .. "Module error|r [" .. tostring(name) .. "]: " .. tostring(err))
            end
        end
    end
end

---------------------------------------------------------------------------
-- Frame Inspector (/grimoire inspect)
---------------------------------------------------------------------------

local function GetMouseoverFrame()
    if GetMouseFoci then
        local foci = GetMouseFoci()
        if type(foci) == "table" and foci[1] then
            return foci[1]
        end
    end
    if GetMouseFocus then
        return GetMouseFocus()
    end
    return nil
end

function NS:InspectMouseover()
    local f = GetMouseoverFrame()
    if not f then
        NS.Print("No frame under cursor.")
        return
    end
    local isForbidden = f.IsForbidden and f:IsForbidden()
    if isForbidden then
        NS.Print("Cursor frame is forbidden.")
        return
    end
    local name = (f.GetName and f:GetName()) or "<unnamed>"
    local parent = f.GetParent and f:GetParent()
    local pname = (parent and not (parent.IsForbidden and parent:IsForbidden()) and parent.GetName and parent:GetName()) or "<none>"
    local otype = (f.GetObjectType and f:GetObjectType()) or "?"
    local hasNS = f.NineSlice ~= nil and "yes" or "no"
    local texCount = 0
    local sampleTex = {}
    if f.GetRegions then
        local regions = { f:GetRegions() }
        for i = 1, #regions do
            local r = regions[i]
            if r and r.GetObjectType and r:GetObjectType() == "Texture" then
                texCount = texCount + 1
                if #sampleTex < 2 then
                    local atlas = r.GetAtlas and r:GetAtlas()
                    local rn = r.GetName and r:GetName()
                    local tx = atlas or rn or tostring((r.GetTexture and r:GetTexture()) or "?")
                    sampleTex[#sampleTex + 1] = tostring(tx)
                end
            end
        end
    end
    local extra = #sampleTex > 0 and (" | sample=" .. table.concat(sampleTex, ", ")) or ""
    NS.Print(string.format("Inspect: %s (%s) | parent=%s | NineSlice=%s | textures=%d%s", tostring(name), tostring(otype), tostring(pname), hasNS, texCount, extra))
end

---------------------------------------------------------------------------
-- Self-Tests (/grimoire test)
---------------------------------------------------------------------------

function NS:RunSelfTests()
    local total, passed = 0, 0
    local function test(label, fn)
        total = total + 1
        local ok, err = pcall(fn)
        if ok then
            passed = passed + 1
        else
            NS.Print(NS.ColorHex(NS.Palette.crimson) .. "FAIL|r [" .. label .. "]: " .. tostring(err))
        end
    end

    test("UnpackColor returns RGBA", function()
        local r, g, b, a = NS.UnpackColor(NS.Themes.shadow.amethyst)
        assert(math.abs(r - 0.653) < 0.001 and math.abs(g - 0.418) < 0.001 and math.abs(b - 0.941) < 0.001 and a == 1.0)
        local _, _, _, ao = NS.UnpackColor(NS.Themes.shadow.bgPrimary, 0.5)
        assert(ao == 0.5)
    end)

    test("NormalizeToggleKey maps aliases", function()
        assert(NS.NormalizeToggleKey("action-bars") == "actionBars")
        assert(NS.NormalizeToggleKey("UnitFrames") == "unitFrames")
        assert(NS.NormalizeToggleKey("END CAPS") == "endCaps")
        assert(NS.NormalizeToggleKey("gargoyles") == "endCaps")
        assert(NS.NormalizeToggleKey("cast_bar") == "castBar")
        assert(NS.NormalizeToggleKey("anim") == "animations")
        assert(NS.NormalizeToggleKey("effects") == "animations")
        assert(NS.NormalizeToggleKey("nonexistent") == nil)
    end)

    test("FormatTexturePath strips .tga", function()
        local p = NS.FormatTexturePath("GothicBorder.tga")
        assert(p == "Interface\\AddOns\\GrimoireUI\\Media\\Textures\\GothicBorder", p)
        assert(NS.FormatTexturePath("CloseBtn") == "Interface\\AddOns\\GrimoireUI\\Media\\Textures\\CloseBtn")
    end)

    test("BuildBackdropSpec uses Grimoire assets", function()
        local spec = NS.BuildBackdropSpec(20, 5)
        assert(spec.bgFile == NS.Media.GrimoireBg)
        assert(spec.edgeFile == NS.Media.GothicBorder)
        assert(spec.edgeSize == 20 and spec.insets.left == 5 and spec.insets.bottom == 5)
        assert(spec.tile == true and spec.tileSize == 256)
    end)

    test("QueuePush deduplicates FIFO", function()
        local q, o = {}, {}
        local first = function() return 1 end
        local second = function() return 2 end
        assert(NS.QueuePush(q, o, "a", first) == true)
        assert(NS.QueuePush(q, o, "b", second) == true)
        assert(NS.QueuePush(q, o, "a", second) == true)
        assert(#o == 2 and o[1] == "a" and o[2] == "b")
        assert(q["a"]() == 2)
    end)

    test("ResolveDemonPortraitKey maps Warlock demons only", function()
        assert(NS.ResolveDemonPortraitKey("Imp") == "PortraitImp")
        assert(NS.ResolveDemonPortraitKey("Voidwalker") == "PortraitVoidwalker")
        assert(NS.ResolveDemonPortraitKey("Sayaad") == "PortraitSuccubus")
        assert(NS.ResolveDemonPortraitKey("Succubus") == "PortraitSuccubus")
        assert(NS.ResolveDemonPortraitKey("Incubus") == "PortraitSuccubus")
        assert(NS.ResolveDemonPortraitKey("Felhunter") == "PortraitFelhunter")
        assert(NS.ResolveDemonPortraitKey("Observer") == "PortraitFelhunter")
        assert(NS.ResolveDemonPortraitKey("Felguard") == "PortraitFelDemon")
        assert(NS.ResolveDemonPortraitKey("Infernal") == "PortraitInfernal")
        assert(NS.ResolveDemonPortraitKey("Wolf") == nil)
        assert(NS.ResolveDemonPortraitKey(nil) == nil)
    end)

    test("IsDarkInkColor detects parchment ink only", function()
        assert(NS.IsDarkInkColor(0.0, 0.0, 0.0) == true)
        assert(NS.IsDarkInkColor(0.18, 0.10, 0.04) == true)
        assert(NS.IsDarkInkColor(NS.UnpackColor(NS.Palette.boneText)) == false)
        assert(NS.IsDarkInkColor(NS.UnpackColor(NS.Palette.ashText)) == false)
        assert(NS.IsDarkInkColor(0.16, 0.78, 0.36) == false)
    end)

    test("IsEndCapTextureMatch matches FileDataIDs and keywords", function()
        assert(NS.IsEndCapTextureMatch(nil, nil, 136409, nil) == true)
        assert(NS.IsEndCapTextureMatch(nil, nil, 136410, nil) == true)
        assert(NS.IsEndCapTextureMatch("hud-MainMenuBar-gryphon", nil, nil, nil) == true)
        assert(NS.IsEndCapTextureMatch(nil, nil, nil, "EndCaps") == true)
        assert(NS.IsEndCapTextureMatch(nil, nil, "Interface\\Icons\\INV_Misc_Bag_08", nil) == false)
        assert(NS.IsEndCapTextureMatch(nil, nil, nil, nil) == false)
    end)

    test("IsBottomEndCapGeometry detects bottom flanking end-caps", function()
        local btn1Left, midX = 456, 960
        assert(NS.IsBottomEndCapGeometry(350, 478, 0, 128, btn1Left, midX) == "left")
        assert(NS.IsBottomEndCapGeometry(1442, 1570, 0, 128, btn1Left, midX) == "right")
        assert(NS.IsBottomEndCapGeometry(456, 492, 6, 42, btn1Left, midX) == nil)
        assert(NS.IsBottomEndCapGeometry(10, 410, 20, 220, btn1Left, midX) == nil)
        assert(NS.IsBottomEndCapGeometry(350, 478, 300, 428, btn1Left, midX) == nil)
    end)

    test("SafeIsShown and SafeString handle stubs and nil", function()
        assert(NS.SafeIsShown(nil, false) == false)
        assert(NS.SafeIsShown({ IsShown = function() return true end }, false) == true)
        assert(NS.SafeIsShown({ IsShown = function() return false end }, false) == false)
        assert(NS.SafeString(nil) == "")
        assert(NS.SafeString("EndCap") == "EndCap")
        assert(NS.SafeString(136409) == "136409")
    end)

    test("ResolveThemeKey and ColorHex handle valid and fallback inputs", function()
        assert(NS.ResolveThemeKey("fel") == "fel")
        assert(NS.ResolveThemeKey("EMBER") == "ember")
        assert(NS.ResolveThemeKey("blood") == "blood")
        assert(NS.ResolveThemeKey("unknown") == "shadow")
        assert(NS.ResolveThemeKey(nil) == "shadow")
        assert(NS.ColorHex({ 0.608, 0.365, 0.898, 1 }) == "|cff9b5de5")
        assert(NS.ColorHex({ 1, 0, 0.5, 1 }) == "|cffff0080")
    end)

    test("ShouldSkinCastBar respects castBar mode independently of unitFrames", function()
        local savedDB = GrimoireUIDB
        local ok, err = pcall(function()
            GrimoireUIDB = { enabled = true, modules = { unitFrames = false, castBar = true } }
            assert(NS.ShouldSkinCastBar() == true)
            GrimoireUIDB = { enabled = true, modules = { unitFrames = true, castBar = false } }
            assert(NS.ShouldSkinCastBar() == false)
            GrimoireUIDB = { enabled = false, modules = { unitFrames = true, castBar = true } }
            assert(NS.ShouldSkinCastBar() == false)
        end)
        GrimoireUIDB = savedDB
        if not ok then error(err) end
    end)

    NS.Print(string.format("PASS (%d/%d tests)", passed, total))
    return passed == total
end

---------------------------------------------------------------------------
-- Compact Gothic Config Popup (/grimoire)
---------------------------------------------------------------------------

local configFrame

local MODULE_GROUPS = {
    {
        header = "Typography & Chrome",
        items = {
            { key = "fonts",      label = "Gothic Fonts & Bone Text" },
            { key = "actionBars",   label = "Action Bars & Iron Borders" },
            { key = "endCaps",      label = "Gargoyle End-Caps" },
            { key = "upperBarTray", label = "Upper Action-Bar Tray" },
        },
    },
    {
        header = "Unit Frames & Map",
        items = {
            { key = "unitFrames",     label = "Unit Frames & Elite Wings" },
            { key = "castBar",        label = "Soulforge Cast Bar" },
            { key = "demonPortraits", label = "Gothic Demon Pet Avatars" },
            { key = "minimap",        label = "Minimap Gothic Ring" },
        },
    },
    {
        header = "UI & Panels",
        items = {
            { key = "tooltips",   label = "Tooltips" },
            { key = "chat",       label = "Chat & Popups" },
            { key = "panels",     label = "Blizzard Panels & Bags" },
            { key = "animations", label = "Subtle Animations & Effects" },
        },
    },
}

function NS:ToggleConfigFrame()
    if configFrame then
        if configFrame:IsShown() then
            configFrame:Hide()
        else
            configFrame:Show()
        end
        return
    end

    local P = NS.Palette
    local bt = NS.GetBackdropTemplate and NS.GetBackdropTemplate() or nil
    local f = CreateFrame("Frame", "GrimoireUIConfigFrame", UIParent, bt)
    f:SetSize(320, 564)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetClampedToScreen(true)
    if _G.UISpecialFrames then
        table.insert(_G.UISpecialFrames, "GrimoireUIConfigFrame")
    end

    if f.SetBackdrop then
        f:SetBackdrop(NS.BuildBackdropSpec(14, 4))
        f:SetBackdropColor(NS.UnpackColor(NS.BgSlate))
        f:SetBackdropBorderColor(NS.UnpackColor(NS.BorderIron))
        local fAcc = CreateFrame("Frame", nil, f, bt)
        fAcc:SetAllPoints(f)
        fAcc:SetFrameLevel((f:GetFrameLevel() or 2) + 1)
        fAcc:EnableMouse(false)
        fAcc:SetBackdrop({ edgeFile = NS.Media.GothicBorderAccent, edgeSize = 14 })
        fAcc:SetBackdropBorderColor(NS.UnpackColor(P.amethyst, 0.90))
        NS.AttachBreathe(fAcc, fAcc, 0.40, 1.0, 2.4)
    end

    if NS.IsModuleEnabled("animations") and f.CreateAnimationGroup then
        local showAg = f:CreateAnimationGroup()
        local fade = showAg:CreateAnimation("Alpha")
        fade:SetFromAlpha(0)
        fade:SetToAlpha(1)
        fade:SetDuration(0.18)
        fade:SetSmoothing("OUT")
        f:HookScript("OnShow", function()
            showAg:Stop()
            showAg:Play()
        end)
        showAg:Play()
    end

    -- Recessed gothic header strip matching reading panels
    local strip = f:CreateTexture(nil, "ARTWORK", nil, 1)
    strip:SetColorTexture(NS.UnpackColor(P.headerStrip))
    strip:SetPoint("TOPLEFT", f, "TOPLEFT", 5, -5)
    strip:SetPoint("TOPRIGHT", f, "TOPRIGHT", -5, -5)
    strip:SetHeight(34)

    local rule = f:CreateTexture(nil, "OVERLAY", nil, 2)
    rule:SetHeight(10)
    rule:SetPoint("LEFT", strip, "BOTTOMLEFT", 4, 0)
    rule:SetPoint("RIGHT", strip, "BOTTOMRIGHT", -4, 0)
    rule:SetTexture(NS.Media.Divider)
    rule:SetVertexColor(NS.UnpackColor(P.amethyst, 0.85))
    NS.AttachBreathe(f, rule, 0.40, 1.0, 2.4)

    local ruleCrest = f:CreateTexture(nil, "OVERLAY", nil, 3)
    ruleCrest:SetSize(84, 21)
    ruleCrest:SetPoint("CENTER", rule, "CENTER", 0, 0)
    ruleCrest:SetTexture(NS.Media.HeaderCrest)
    ruleCrest:SetVertexColor(NS.UnpackColor(P.amethyst, 0.92))
    NS.AttachBreathe(f, ruleCrest, 0.45, 1.0, 2.4)

    local crest = f:CreateTexture(nil, "OVERLAY", nil, 3)
    crest:SetSize(18, 18)
    crest:SetPoint("LEFT", strip, "LEFT", 12, 0)
    crest:SetTexture(NS.Media.MinimapIcon)

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("LEFT", crest, "RIGHT", 7, 0)
    title:SetFont(NS.Media.Fonts.Header, 18, "")
    title:SetShadowColor(0, 0, 0, 0.95)
    title:SetShadowOffset(1, -1)
    title:SetText(NS.FormatTitle())

    local close = CreateFrame("Button", nil, f)
    close:SetSize(20, 20)
    close:SetPoint("RIGHT", strip, "RIGHT", -8, 0)
    local closePlate = CreateFrame("Frame", nil, close, bt)
    closePlate:SetAllPoints(close)
    closePlate:SetFrameLevel(math.max(0, (close:GetFrameLevel() or 2) - 1))
    closePlate:EnableMouse(false)
    if closePlate.SetBackdrop then
        closePlate:SetBackdrop({ bgFile = NS.WHITE_TEX, edgeFile = NS.WHITE_TEX, edgeSize = 1 })
        closePlate:SetBackdropColor(NS.UnpackColor(P.closePlateBg))
        closePlate:SetBackdropBorderColor(NS.UnpackColor(P.silverEdge, 0.65))
    end
    local closeTex = close:CreateTexture(nil, "OVERLAY")
    closeTex:SetSize(12, 12)
    closeTex:SetPoint("CENTER")
    closeTex:SetTexture(NS.Media.CloseBtn)
    if closeTex.SetDesaturated then pcall(closeTex.SetDesaturated, closeTex, true) end
    closeTex:SetVertexColor(NS.UnpackColor(P.silverEdge))
    close:SetScript("OnEnter", function()
        closeTex:SetVertexColor(NS.UnpackColor(P.crimson))
        if closePlate.SetBackdropBorderColor then
            closePlate:SetBackdropBorderColor(NS.UnpackColor(P.crimson, 0.9))
        end
    end)
    close:SetScript("OnLeave", function()
        closeTex:SetVertexColor(NS.UnpackColor(P.silverEdge))
        if closePlate.SetBackdropBorderColor then
            closePlate:SetBackdropBorderColor(NS.UnpackColor(P.silverEdge, 0.65))
        end
    end)
    close:SetScript("OnClick", function() f:Hide() end)

    local sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    sub:SetPoint("TOPLEFT", f, "TOPLEFT", 18, -48)
    sub:SetFont(NS.Media.Fonts.Body, 11, "")
    sub:SetTextColor(NS.UnpackColor(P.smokeText))
    local activeLabel = (NS.Themes[NS.ActiveTheme] and NS.Themes[NS.ActiveTheme].label) or NS.ActiveTheme
    sub:SetText(activeLabel .. "  ·  v" .. NS.Version .. "  (reload applies)")

    -- Lifted slate pane with hairline border & amethyst corner L-ticks
    local pane = CreateFrame("Frame", nil, f, bt)
    pane:SetPoint("TOPLEFT", f, "TOPLEFT", 16, -68)
    pane:SetPoint("TOPRIGHT", f, "TOPRIGHT", -16, -68)
    pane:SetHeight(366)
    if pane.SetBackdrop then
        pane:SetBackdrop({ bgFile = NS.WHITE_TEX, edgeFile = NS.WHITE_TEX, edgeSize = 1 })
        pane:SetBackdropColor(NS.UnpackColor(NS.PaneBg))
        pane:SetBackdropBorderColor(NS.UnpackColor(NS.PaneEdge))
    end
    NS.AddCornerTicks(pane, P.amethyst, 18, 0.72)

    local dirty = false
    local reloadBtn, reloadLbl

    local function MarkDirty()
        dirty = true
        sub:SetTextColor(NS.UnpackColor(NS.SectionHeader))
        sub:SetText("Changes pending  ·  Click Reload UI to apply")
        local plate = reloadBtn and reloadBtn._grimoirePlate
        if plate and plate.SetBackdropBorderColor then
            plate:SetBackdropBorderColor(NS.UnpackColor(P.amethyst))
            plate:SetBackdropColor(NS.UnpackColor(P.btnDirtyBg))
        end
        if reloadLbl then
            reloadLbl:SetText("Reload UI *")
        end
    end

    local y = -10
    for g = 1, #MODULE_GROUPS do
        local group = MODULE_GROUPS[g]
        local hdr = pane:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        hdr:SetPoint("TOPLEFT", pane, "TOPLEFT", 12, y)
        hdr:SetFont(NS.Media.Fonts.Header, 12, "")
        hdr:SetTextColor(NS.UnpackColor(NS.SectionHeader))
        hdr:SetText(group.header)

        local sep = pane:CreateTexture(nil, "ARTWORK")
        sep:SetHeight(8)
        sep:SetPoint("TOPLEFT", pane, "TOPLEFT", 10, y - 12)
        sep:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -10, y - 12)
        sep:SetTexture(NS.Media.Divider)
        sep:SetVertexColor(NS.UnpackColor(P.amethyst, 0.65))
        y = y - 20

        for i = 1, #group.items do
            local info = group.items[i]
            local row = CreateFrame("Button", "GrimoireUICB_" .. info.key, pane)
            row:SetPoint("TOPLEFT", pane, "TOPLEFT", 8, y)
            row:SetPoint("TOPRIGHT", pane, "TOPRIGHT", -8, y)
            row:SetHeight(22)

            local hover = row:CreateTexture(nil, "BACKGROUND")
            hover:SetAllPoints(row)
            hover:SetColorTexture(NS.UnpackColor(P.amethyst, 0.12))
            hover:Hide()

            local box = CreateFrame("Frame", nil, row, bt)
            box:SetSize(14, 14)
            box:SetPoint("LEFT", row, "LEFT", 6, 0)
            box:EnableMouse(false)
            if box.SetBackdrop then
                box:SetBackdrop({ bgFile = NS.WHITE_TEX, edgeFile = NS.WHITE_TEX, edgeSize = 1 })
                box:SetBackdropColor(NS.UnpackColor(P.slotBg, 0.98))
            end

            -- Inner Soul Shard gem pip (zero font-glyph dependency)
            local pip = box:CreateTexture(nil, "OVERLAY")
            pip:SetSize(8, 8)
            pip:SetPoint("CENTER")
            pip:SetColorTexture(NS.UnpackColor(P.amethyst, 1.0))

            local lbl = row:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
            lbl:SetPoint("LEFT", box, "RIGHT", 9, 0)
            lbl:SetFont(NS.Media.Fonts.Body, 12, "")
            lbl:SetText(info.label)

            local function SyncRow(isHover)
                local on = GrimoireUIDB.modules[info.key] and true or false
                pip:SetShown(on)
                lbl:SetTextColor(NS.UnpackColor(on and P.boneText or P.smokeText))
                if box.SetBackdropBorderColor then
                    if isHover or on then
                        box:SetBackdropBorderColor(NS.UnpackColor(on and P.amethyst or P.silverEdge, isHover and 1.0 or 0.85))
                    else
                        box:SetBackdropBorderColor(NS.UnpackColor(P.silverEdge, 0.55))
                    end
                end
            end
            SyncRow(false)

            row:SetScript("OnEnter", function()
                hover:Show()
                SyncRow(true)
            end)
            row:SetScript("OnLeave", function()
                hover:Hide()
                SyncRow(false)
            end)
            row:SetScript("OnClick", function()
                GrimoireUIDB.modules[info.key] = not (GrimoireUIDB.modules[info.key] and true or false)
                SyncRow(true)
                MarkDirty()
            end)
            y = y - 22
        end
        y = y - 10
    end

    local function MakeFlatBtn(text, w, h, borderColor)
        local b = CreateFrame("Button", nil, f, bt)
        b:SetSize(w, h)
        local t = b:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        t:SetPoint("CENTER")
        t:SetFont(NS.Media.Fonts.Body, 12, "")
        t:SetText(text)
        b.Text = t
        NS.StyleFlatButton(b, borderColor or P.silverEdge, NS.PaneBg, P.amethyst)
        b:HookScript("OnLeave", function()
            if b == reloadBtn and dirty and b._grimoirePlate and b._grimoirePlate.SetBackdropBorderColor then
                b._grimoirePlate:SetBackdropBorderColor(NS.UnpackColor(P.amethyst, 0.85))
                b._grimoirePlate:SetBackdropColor(NS.UnpackColor(P.btnDirtyBg))
            end
        end)
        return b, t
    end

    -- Theme selector dropdown (reload applies)
    local themeBtn, themeLbl = MakeFlatBtn("", 288, 26, P.silverEdge)
    themeBtn:SetPoint("TOPLEFT", pane, "BOTTOMLEFT", 0, -10)
    local themeSwatch = themeBtn:CreateTexture(nil, "OVERLAY")
    themeSwatch:SetSize(10, 10)
    themeSwatch:SetPoint("LEFT", themeBtn, "LEFT", 10, 0)
    local themeChevron = themeBtn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    themeChevron:SetPoint("RIGHT", themeBtn, "RIGHT", -10, 0)
    themeChevron:SetFont(NS.Media.Fonts.Body, 11, "")
    themeChevron:SetTextColor(NS.UnpackColor(P.silverEdge))
    themeChevron:SetText("v")

    local themeMenu = CreateFrame("Frame", nil, themeBtn, bt)
    themeMenu:SetWidth(288)
    themeMenu:SetHeight(#NS.ThemeOrder * 24 + 8)
    themeMenu:SetPoint("TOPLEFT", themeBtn, "BOTTOMLEFT", 0, -2)
    themeMenu:SetFrameStrata("DIALOG")
    themeMenu:SetFrameLevel((f:GetFrameLevel() or 2) + 12)
    themeMenu:EnableMouse(true)
    if themeMenu.SetBackdrop then
        themeMenu:SetBackdrop({ bgFile = NS.WHITE_TEX, edgeFile = NS.WHITE_TEX, edgeSize = 1 })
        themeMenu:SetBackdropColor(NS.UnpackColor(P.bgPrimary, 0.98))
        themeMenu:SetBackdropBorderColor(NS.UnpackColor(P.amethyst, 0.85))
    end
    themeMenu:Hide()

    local themeRows = {}
    local function UpdateThemeLabel()
        local tk = NS.ResolveThemeKey(GrimoireUIDB.theme)
        local tdef = NS.Themes[tk]
        themeSwatch:SetColorTexture(NS.UnpackColor(tdef.amethyst, 1.0))
        themeLbl:SetText("Theme: " .. NS.ColorHex(tdef.amethyst) .. tdef.label .. "|r")
        for i = 1, #themeRows do
            local r = themeRows[i]
            local active = (r.key == tk)
            r.lbl:SetTextColor(NS.UnpackColor(active and P.boneText or P.ashText))
            r.mark:SetShown(active)
        end
    end

    for i = 1, #NS.ThemeOrder do
        local tk = NS.ThemeOrder[i]
        local tdef = NS.Themes[tk]
        local opt = CreateFrame("Button", nil, themeMenu)
        opt:SetSize(280, 24)
        opt:SetPoint("TOPLEFT", themeMenu, "TOPLEFT", 4, -4 - (i - 1) * 24)

        local hbg = opt:CreateTexture(nil, "BACKGROUND")
        hbg:SetAllPoints(opt)
        hbg:SetColorTexture(NS.UnpackColor(P.btnHoverBg, 0.90))
        hbg:Hide()

        local sw = opt:CreateTexture(nil, "OVERLAY")
        sw:SetSize(10, 10)
        sw:SetPoint("LEFT", opt, "LEFT", 8, 0)
        sw:SetColorTexture(NS.UnpackColor(tdef.amethyst, 1.0))

        local txt = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        txt:SetPoint("LEFT", sw, "RIGHT", 8, 0)
        txt:SetFont(NS.Media.Fonts.Body, 12, "")
        txt:SetText(tdef.label)

        local mark = opt:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        mark:SetPoint("RIGHT", opt, "RIGHT", -8, 0)
        mark:SetFont(NS.Media.Fonts.Body, 11, "")
        mark:SetTextColor(NS.UnpackColor(tdef.amethyst))
        mark:SetText("•")

        opt:SetScript("OnEnter", function() hbg:Show() end)
        opt:SetScript("OnLeave", function() hbg:Hide() end)
        opt:SetScript("OnClick", function()
            local prev = NS.ResolveThemeKey(GrimoireUIDB.theme)
            GrimoireUIDB.theme = tk
            UpdateThemeLabel()
            themeMenu:Hide()
            if tk ~= prev then
                MarkDirty()
            end
        end)
        themeRows[i] = { key = tk, lbl = txt, mark = mark }
    end

    UpdateThemeLabel()
    themeBtn:SetScript("OnClick", function()
        themeMenu:SetShown(not themeMenu:IsShown())
    end)
    f:HookScript("OnHide", function()
        themeMenu:Hide()
    end)

    -- Cast bar positioning row (Move/Lock + Reset)
    local moveCastBtn, moveCastLbl = MakeFlatBtn("", 198, 26, P.silverEdge)
    moveCastBtn:SetPoint("TOPLEFT", themeBtn, "BOTTOMLEFT", 0, -8)
    local function UpdateMoveCastLabel()
        local unlocked = NS.IsCastBarUnlocked and NS.IsCastBarUnlocked()
        moveCastLbl:SetText(unlocked and (NS.ColorHex(P.amethyst) .. "Lock Cast Bar|r") or "Move Cast Bar")
    end
    UpdateMoveCastLabel()
    f:HookScript("OnShow", UpdateMoveCastLabel)
    moveCastBtn:SetScript("OnClick", function()
        if not NS.SetCastBarUnlocked then
            NS.Print("CastBar module not loaded.")
            return
        end
        NS.SetCastBarUnlocked(not (NS.IsCastBarUnlocked and NS.IsCastBarUnlocked()))
        UpdateMoveCastLabel()
    end)

    local resetCastBtn = MakeFlatBtn("Reset", 84, 26, P.silverEdge)
    resetCastBtn:SetPoint("LEFT", moveCastBtn, "RIGHT", 6, 0)
    resetCastBtn:SetScript("OnClick", function()
        if NS.ResetCastBarPosition then
            NS.ResetCastBarPosition()
        end
    end)

    reloadBtn, reloadLbl = MakeFlatBtn("Reload UI", 139, 28, P.silverEdge)
    reloadBtn:SetPoint("BOTTOMLEFT", f, "BOTTOMLEFT", 16, 16)
    reloadBtn:SetScript("OnClick", function() ReloadUI() end)

    local testBtn = MakeFlatBtn("Run Tests", 139, 28, P.silverEdge)
    testBtn:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -16, 16)
    testBtn:SetScript("OnClick", function() NS:RunSelfTests() end)

    if UISpecialFrames then
        tinsert(UISpecialFrames, "GrimoireUIConfigFrame")
    end
    configFrame = f
    f:Show()
end

---------------------------------------------------------------------------
-- Slash Commands & Lifecycle Events
---------------------------------------------------------------------------

SLASH_GRIMOIREUI1 = "/grimoire"
SLASH_GRIMOIREUI2 = "/gui"
SlashCmdList["GRIMOIREUI"] = function(msg)
    local cmd, arg = strsplit(" ", strtrim(msg or ""), 2)
    cmd = (cmd or ""):lower()
    arg = strtrim(arg or "")

    if cmd == "" or cmd == "config" or cmd == "options" then
        NS:ToggleConfigFrame()
    elseif cmd == "test" then
        NS:RunSelfTests()
    elseif cmd == "inspect" then
        NS:InspectMouseover()
    elseif cmd == "bars" then
        if NS.DumpActionBarDebug then
            NS.DumpActionBarDebug()
        else
            NS.Print("ActionBars module not active.")
        end
    elseif cmd == "errors" then
        if #NS._errors == 0 then
            NS.Print("No GrimoireUI hook errors recorded.")
        else
            for i = 1, #NS._errors do
                NS.Print(i .. ". " .. NS._errors[i])
            end
        end
    elseif cmd == "theme" then
        local target = arg:lower():gsub("[%s_%-]", "")
        if target == "" or not NS.Themes[target] then
            NS.Print("Current theme: " .. NS.ActiveTheme .. ". Valid: " .. table.concat(NS.ThemeOrder, ", "))
            return
        end
        GrimoireUIDB.theme = target
        NS.Print("Theme set to " .. NS.ColorHex(NS.Themes[target].amethyst) .. NS.Themes[target].label .. "|r (type /reload to apply)")
    elseif cmd == "castbar" then
        local subcmd = arg:lower()
        if subcmd == "reset" and NS.ResetCastBarPosition then
            NS.ResetCastBarPosition()
        elseif (subcmd == "lock" or subcmd == "hide") and NS.SetCastBarUnlocked then
            NS.SetCastBarUnlocked(false)
            NS.Print("Cast bar locked.")
        elseif NS.SetCastBarUnlocked then
            local nextState = (subcmd == "move" or subcmd == "unlock") and true or not (NS.IsCastBarUnlocked and NS.IsCastBarUnlocked())
            NS.SetCastBarUnlocked(nextState)
            NS.Print(nextState and "Cast bar unlocked — drag to move, then /grimoire castbar lock." or "Cast bar locked.")
        else
            NS.Print("CastBar module not loaded.")
        end
    elseif cmd == "casttest" then
        if NS.TriggerCastBarPreview then
            NS.TriggerCastBarPreview(arg)
        else
            NS.Print("CastBar module not loaded.")
        end
    elseif cmd == "toggle" then
        local key = NS.NormalizeToggleKey(arg)
        if not key then
            NS.Print("Unknown module '" .. arg .. "'. Valid: fonts, actionBars, endCaps, upperBarTray, unitFrames, castBar, minimap, tooltips, chat, panels, animations.")
            return
        end
        GrimoireUIDB.modules[key] = not (GrimoireUIDB.modules[key] and true or false)
        NS.Print(key .. " = " .. tostring(GrimoireUIDB.modules[key]) .. " (type /reload to apply)")
    else
        NS.Print("Commands: /grimoire | /grimoire theme <name> | /grimoire toggle <module> | /grimoire castbar [move|lock|reset] | /grimoire casttest [cast|channel|interrupt] | /grimoire inspect | /grimoire bars | /grimoire errors | /grimoire test")
    end
end

local evtFrame = CreateFrame("Frame")
evtFrame:RegisterEvent("ADDON_LOADED")
evtFrame:RegisterEvent("PLAYER_LOGIN")
evtFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
evtFrame:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == NS.Name then
        if type(GrimoireUIDB) ~= "table" then
            GrimoireUIDB = {}
        end
        CopyDefaults(GrimoireUIDB, NS.Defaults)
        NS.ApplyTheme(GrimoireUIDB.theme)
    elseif event == "PLAYER_LOGIN" then
        if type(GrimoireUIDB) ~= "table" then
            GrimoireUIDB = {}
        end
        CopyDefaults(GrimoireUIDB, NS.Defaults)
        local active = NS.ApplyTheme(GrimoireUIDB.theme)
        InitModules()
        NS.Print("Loaded " .. NS.Themes[active].label .. " theme v" .. NS.Version .. " (/grimoire for options)")
    elseif event == "PLAYER_REGEN_ENABLED" then
        FlushCombatQueue()
    end
end)
