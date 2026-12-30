local _, NS = ...
local P = NS.Palette

local portraitRings = setmetatable({}, { __mode = "k" })
local demonOverlays = setmetatable({}, { __mode = "k" })
local eliteWings    = setmetatable({}, { __mode = "k" })
local auraBorders   = setmetatable({}, { __mode = "k" })
local castBarsDone  = setmetatable({}, { __mode = "k" })

local function OverlayPortraitRing(portrait, sizeScale)
    if not NS.IsSafeObject(portrait) or portraitRings[portrait] then
        return
    end
    local parent = portrait.GetParent and portrait:GetParent()
    if not NS.IsSafeObject(parent) then
        return
    end
    local ring = parent:CreateTexture(nil, "OVERLAY", nil, 4)
    ring:SetTexture(NS.Media.UnitFrameRing)
    ring:SetPoint("CENTER", portrait, "CENTER", 0, 0)
    local pw, ph = portrait:GetSize()
    local sc = sizeScale or 1.24
    if pw and pw > 8 then
        ring:SetSize(pw * sc, ph * sc)
    else
        ring:SetSize(64, 64)
    end
    portraitRings[portrait] = ring
end

local function StyleBarText(fs, size)
    if NS.IsSafeObject(fs) and fs.SetFont then
        pcall(fs.SetFont, fs, NS.Media.Fonts.Body, size or 10, "OUTLINE")
        if fs.SetTextColor then
            fs:SetTextColor(NS.UnpackColor(P.boneText))
        end
    end
end

local function EnforceEmeraldHealth(bar)
    if not NS.IsSafeObject(bar) or not bar.GetStatusBarColor or not bar.SetStatusBarColor then
        return
    end
    local r, g, b = bar:GetStatusBarColor()
    if NS.IsSecret(r) or NS.IsSecret(g) or NS.IsSecret(b) then
        return
    end
    if type(r) == "number" and type(g) == "number" and type(b) == "number" and r > 0.94 and g > 0.94 and b > 0.94 then
        bar:SetStatusBarColor(NS.UnpackColor(P.healthGreen))
    end
end

local function ApplyUnitChrome(frame, opts)
    if not NS.IsSafeObject(frame) then
        return
    end
    opts = opts or {}
    local hpFallback = opts.friendlyHP ~= false and P.healthGreen or nil

    -- 12.0 container textures
    local tc = frame.TargetFrameContainer or frame.PlayerFrameContainer
    if NS.IsSafeObject(tc) then
        NS.DesaturateAndTint(tc.FrameTexture, P.ironTint)
        NS.DesaturateAndTint(tc.FrameFlash, P.amethyst)
        NS.DesaturateAndTint(tc.AlternatePowerFrameTexture, P.ironTint)
    end

    -- 12.0 health/mana bars
    local hc = frame.TargetFrameContent or frame.PlayerFrameContent
    if NS.IsSafeObject(hc) and NS.IsSafeObject(hc.TargetFrameContentMain or hc.PlayerFrameContentMain) then
        local main = hc.TargetFrameContentMain or hc.PlayerFrameContentMain
        if main.HealthBarsContainer and main.HealthBarsContainer.HealthBar then
            local hb = main.HealthBarsContainer.HealthBar
            NS.SkinStatusBar(hb, hpFallback)
            StyleBarText(hb.TextString, 10)
            StyleBarText(hb.LeftText, 10)
            StyleBarText(hb.RightText, 10)
        end
        if main.ManaBarArea and main.ManaBarArea.ManaBar then
            local mb = main.ManaBarArea.ManaBar
            NS.SkinStatusBar(mb)
            StyleBarText(mb.TextString, 10)
            StyleBarText(mb.LeftText, 10)
            StyleBarText(mb.RightText, 10)
        end
        if main.Name and main.Name.SetTextColor then
            main.Name:SetTextColor(NS.UnpackColor(P.boneText))
        end
    end

    -- Classic fallback textures & bars
    local name = frame.GetName and frame:GetName()
    if name then
        for _, suffix in ipairs({ "Texture", "TextureFrameTexture", "FrameTexture", "Border" }) do
            local tex = _G[name .. suffix]
            if NS.IsSafeObject(tex) then
                NS.DesaturateAndTint(tex, P.ironTint)
            end
        end
        local hb = _G[name .. "HealthBar"]
        if hb then
            NS.SkinStatusBar(hb, hpFallback)
            StyleBarText(_G[name .. "HealthBarText"], opts.fontSize or 10)
            StyleBarText(hb.TextString, opts.fontSize or 10)
        end
        local mb = _G[name .. "ManaBar"]
        if mb then
            NS.SkinStatusBar(mb)
            StyleBarText(_G[name .. "ManaBarText"], opts.fontSize or 10)
            StyleBarText(mb.TextString, opts.fontSize or 10)
        end
        local nm = _G[name .. "Name"] or _G[name .. "TextureFrameName"]
        if NS.IsSafeObject(nm) and nm.SetTextColor then
            nm:SetTextColor(NS.UnpackColor(P.boneText))
        end
    end

    if frame.healthbar then
        NS.SkinStatusBar(frame.healthbar, hpFallback)
        StyleBarText(frame.healthbar.TextString, opts.fontSize or 10)
    end
    if frame.HealthBar then
        NS.SkinStatusBar(frame.HealthBar, hpFallback)
        StyleBarText(frame.HealthBar.TextString, opts.fontSize or 10)
    end
    if frame.manabar then
        NS.SkinStatusBar(frame.manabar)
        StyleBarText(frame.manabar.TextString, opts.fontSize or 10)
    end
    if frame.ManaBar then
        NS.SkinStatusBar(frame.ManaBar)
        StyleBarText(frame.ManaBar.TextString, opts.fontSize or 10)
    end

    local portrait = frame.portrait or (name and _G[name .. "Portrait"])
    if portrait and opts.ring ~= false then
        OverlayPortraitRing(portrait, opts.ringScale or 1.24)
    end
end

local function UpdatePetDemonPortrait()
    local pf = _G.PetFrame
    if not NS.IsSafeObject(pf) then
        return
    end
    local portrait = _G.PetPortrait or pf.portrait
    if not NS.IsSafeObject(portrait) then
        return
    end

    local overlay = demonOverlays[pf]
    if not NS.IsModuleEnabled("demonPortraits") then
        if overlay then overlay:Hide() end
        portrait:SetAlpha(1)
        return
    end

    local ok, family = pcall(UnitCreatureFamily, "pet")
    local key = (ok and NS.ResolveDemonPortraitKey(family)) or nil
    if not key or not NS.Media[key] then
        if overlay then overlay:Hide() end
        portrait:SetAlpha(1)
        return
    end

    if not overlay then
        local parent = (portrait.GetParent and portrait:GetParent()) or pf
        overlay = parent:CreateTexture(nil, "ARTWORK", nil, 2)
        overlay:SetAllPoints(portrait)
        demonOverlays[pf] = overlay
    end
    overlay:SetTexture(NS.Media[key])
    overlay:SetTexCoord(0, 1, 0, 1)
    overlay:Show()
    portrait:SetAlpha(0)
end

local function UpdateEliteWings(frame)
    if not NS.IsSafeObject(frame) or not frame.unit then
        return
    end
    if NS.IsSecret(frame.unit) then
        return
    end
    local ok, class = pcall(UnitClassification, frame.unit)
    if not ok or NS.IsSecret(class) then
        return
    end

    local isElite = (class == "elite" or class == "worldboss")
    local isRare = (class == "rare" or class == "rareelite")

    -- Mute Blizzard's gold elite dragon overlay if present
    local tc = frame.TargetFrameContainer
    if NS.IsSafeObject(tc) and NS.IsSafeObject(tc.BossPortraitFrameTexture) and (isElite or isRare) then
        tc.BossPortraitFrameTexture:SetAlpha(0)
    end

    local wings = eliteWings[frame]
    if not isElite and not isRare then
        if wings then
            wings:Hide()
        end
        return
    end

    if not wings then
        local anchor = frame.portrait or frame
        local parent = (NS.IsSafeObject(tc) and tc) or frame
        wings = parent:CreateTexture(nil, "OVERLAY", nil, 6)
        wings:SetTexture(NS.Media.EliteWings)
        wings:SetSize(96, 96)
        wings:SetPoint("CENTER", anchor, "CENTER", 14, 0)
        wings:SetTexCoord(1, 0, 0, 1) -- orient wing arc outward around target portrait
        eliteWings[frame] = wings
    end

    if isElite then
        wings:SetVertexColor(NS.UnpackColor(P.amethyst))
    else
        wings:SetVertexColor(NS.UnpackColor(P.silverEdge))
    end
    wings:Show()
end

local BUFF_BORDER_COLOR = { 0.78, 0.75, 0.85, 0.90 }

local function SyncAuraBorder(af, isDebuff)
    if not NS.IsSafeObject(af) then
        return
    end
    local icon = af.Icon
    local b = auraBorders[af]
    if not b then
        b = af:CreateTexture(nil, "OVERLAY", nil, 3)
        b:SetTexture(NS.Media.ButtonFrame)
        if NS.IsSafeObject(icon) then
            b:SetAllPoints(icon)
        else
            b:SetAllPoints(af)
        end
        b:SetVertexColor(NS.UnpackColor(isDebuff and P.crimson or BUFF_BORDER_COLOR))
        auraBorders[af] = b
    end

    local info = af.buttonInfo
    local isExample = false
    if info and not NS.IsSecret(info) and type(info) == "table" and not NS.IsSecret(info.isExample) then
        isExample = info.isExample and true or false
    end
    local hasTex = false
    local hasAlpha = false
    if NS.SafeIsShown(icon, true) then
        local tex = icon.GetTexture and icon:GetTexture()
        hasTex = NS.IsSecret(tex) or (tex ~= nil)
        local alpha = icon.GetAlpha and icon:GetAlpha()
        hasAlpha = NS.IsSecret(alpha) or (type(alpha) == "number" and alpha > 0.05)
    end
    local hasAura = (not isExample) and NS.SafeIsShown(af, true) and hasTex and hasAlpha

    b:SetShown(hasAura)
    if hasAura then
        b:SetVertexColor(NS.UnpackColor(isDebuff and P.crimson or BUFF_BORDER_COLOR))
        if icon.SetTexCoord then
            pcall(icon.SetTexCoord, icon, 0.07, 0.93, 0.07, 0.93)
        end
        if NS.IsSafeObject(af.Border) then
            af.Border:SetAlpha(0)
        end
    end
end

local function SkinAuraButtons()
    for _, name in ipairs({ "BuffFrame", "DebuffFrame" }) do
        local container = _G[name]
        if NS.IsSafeObject(container) and container.auraFrames then
            local isDebuff = (name == "DebuffFrame")
            for i = 1, #container.auraFrames do
                SyncAuraBorder(container.auraFrames[i], isDebuff)
            end
        end
    end
end

local function SkinCastBar()
    if not NS.ShouldSkinCastBar() then
        return
    end
    for _, barName in ipairs({ "PlayerCastingBarFrame", "CastingBarFrame" }) do
        local bar = _G[barName]
        if NS.IsSafeObject(bar) and not castBarsDone[bar] then
            castBarsDone[bar] = true
            NS.SkinStatusBar(bar)
            if bar.SetStatusBarColor then
                bar:SetStatusBarColor(NS.UnpackColor(P.amethyst))
            end
            if NS.IsSafeObject(bar.Border) then
                bar.Border:SetAlpha(0)
            end
            if NS.IsSafeObject(bar.BorderShield) then
                NS.DesaturateAndTint(bar.BorderShield, P.silverEdge)
            end
            NS.ApplyGothicBackdrop(bar, {
                bg = P.bgPrimary,
                border = P.silverEdge,
                edgeSize = 10,
                inset = 2,
                pad = 2,
                levelOffset = -1,
            })
            if NS.IsSafeObject(bar.Text) and bar.Text.SetTextColor then
                bar.Text:SetTextColor(NS.UnpackColor(P.boneText))
            end
        end
    end
end

NS:RegisterModule("unitFrames", function()
    ApplyUnitChrome(_G.PlayerFrame, { friendlyHP = true, fontSize = 11 })
    ApplyUnitChrome(_G.TargetFrame)
    ApplyUnitChrome(_G.FocusFrame)
    ApplyUnitChrome(_G.PetFrame, { friendlyHP = true, ringScale = 1.22, fontSize = 10 })
    ApplyUnitChrome(_G.TargetFrameToT, { ring = false })
    ApplyUnitChrome(_G.FocusFrameToT, { ring = false })

    local function EnforceToTHealth()
        local tot = _G.TargetFrameToT
        if NS.IsSafeObject(tot) then
            EnforceEmeraldHealth(tot.HealthBar)
            EnforceEmeraldHealth(tot.healthbar)
        end
        EnforceEmeraldHealth(_G.TargetFrameToTHealthBar)
    end

    NS.SafeHook("UnitFrameHealthBar_Update", function(statusbar)
        EnforceEmeraldHealth(statusbar)
    end)
    if _G.TargetFrameToT then
        NS.SafeHook(_G.TargetFrameToT, "Update", EnforceToTHealth)
    end
    NS.SafeHook("TargetofTarget_Update", EnforceToTHealth)

    UpdatePetDemonPortrait()
    NS.SafeHook("UnitFramePortrait_Update", function(frame)
        if frame == _G.PetFrame then
            UpdatePetDemonPortrait()
        end
    end)
    NS.SafeHook("PetFrame_Update", UpdatePetDemonPortrait)
    local petEv = CreateFrame("Frame")
    petEv:RegisterEvent("UNIT_PET")
    petEv:RegisterEvent("PLAYER_ENTERING_WORLD")
    petEv:RegisterUnitEvent("UNIT_PORTRAIT_UPDATE", "pet")
    petEv:SetScript("OnEvent", function(_, event, unit)
        if event == "UNIT_PET" and unit ~= "player" then
            return
        end
        UpdatePetDemonPortrait()
        if _G.PetFrame and _G.PetFrame.healthbar then
            EnforceEmeraldHealth(_G.PetFrame.healthbar)
        end
    end)

    local party = _G.PartyFrame
    if NS.IsSafeObject(party) then
        for i = 1, 4 do
            local m = party["MemberFrame" .. i] or _G["PartyMemberFrame" .. i]
            if m then
                ApplyUnitChrome(m, { ringScale = 1.26 })
            end
        end
    end

    if _G.TargetFrame then
        NS.SafeHook(_G.TargetFrame, "CheckClassification", function(self)
            UpdateEliteWings(self)
        end)
        UpdateEliteWings(_G.TargetFrame)
    end
    if _G.FocusFrame then
        NS.SafeHook(_G.FocusFrame, "CheckClassification", function(self)
            UpdateEliteWings(self)
        end)
        UpdateEliteWings(_G.FocusFrame)
    end
    NS.SafeHook("TargetFrame_CheckClassification", function(self)
        UpdateEliteWings(self)
    end)

    SkinAuraButtons()
    if _G.BuffFrame then
        NS.SafeHook(_G.BuffFrame, "UpdateAuraButtons", SkinAuraButtons)
        NS.SafeHook(_G.BuffFrame, "Update", SkinAuraButtons)
    end
    if _G.DebuffFrame then
        NS.SafeHook(_G.DebuffFrame, "UpdateAuraButtons", SkinAuraButtons)
        NS.SafeHook(_G.DebuffFrame, "Update", SkinAuraButtons)
    end
    local auraEv = CreateFrame("Frame")
    auraEv:RegisterUnitEvent("UNIT_AURA", "player")
    auraEv:SetScript("OnEvent", function()
        local ok, err = pcall(SkinAuraButtons)
        if not ok and NS.RecordError then
            NS.RecordError("UNIT_AURA", err)
        end
    end)

    SkinCastBar()
end)
