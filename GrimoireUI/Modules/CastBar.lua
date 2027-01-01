local _, NS = ...
local P = NS.Palette

local BAR_W, BAR_H = 320, 22
local INNER_PAD = 2
local INNER_W = BAR_W - INNER_PAD * 2
local INNER_H = BAR_H - INNER_PAD * 2
local SHIELD_GOLD = { 0.949, 0.867, 0.615, 1.0 } -- #F2DD9D pale ivory-gold (CVD-safe vs fel)
local DEFAULT_ICON = "Interface\\Icons\\Spell_Shadow_ShadowBolt"
local ICON_MASK = "Interface\\CharacterFrame\\TempPortraitAlphaMask"
local CHANNEL_TICK_COUNT = 5

local state = {
    active = false,
    preview = false,
    unlocked = false,
    channeling = false,
    notInterruptible = false,
    startTime = 0,
    endTime = 0,
    duration = 1,
    lastTickIdx = 0,
    finishing = false,
    finishTimer = 0,
    finishKind = nil,
}

local ui = nil

local function SafeNumber(v)
    if NS.IsSecret(v) or type(v) ~= "number" then
        return nil
    end
    return v
end

local function SafeStr(v)
    if NS.IsSecret(v) or type(v) ~= "string" then
        return nil
    end
    return v
end

local function SafeBool(v)
    if NS.IsSecret(v) then
        return false
    end
    return v and true or false
end

local function MakeWisp(parent, delay, dx, dy, dur)
    local t = parent:CreateTexture(nil, "OVERLAY", nil, 5)
    t:SetSize(8, 8)
    t:SetTexture(NS.Media.CastBarSpark)
    t:SetBlendMode("ADD")
    t:SetPoint("CENTER", parent, "CENTER", 0, 0)
    t:SetAlpha(0)
    if not parent.CreateAnimationGroup then
        return t, nil
    end
    local ag = parent:CreateAnimationGroup()
    ag:SetLooping("REPEAT")
    local mv = ag:CreateAnimation("Translation")
    mv:SetTarget(t)
    mv:SetOrder(1)
    mv:SetStartDelay(delay)
    mv:SetOffset(dx, dy)
    mv:SetDuration(dur)
    mv:SetSmoothing("OUT")
    local a1 = ag:CreateAnimation("Alpha")
    a1:SetTarget(t)
    a1:SetOrder(1)
    a1:SetStartDelay(delay)
    a1:SetFromAlpha(0)
    a1:SetToAlpha(0.85)
    a1:SetDuration(dur * 0.28)
    local a2 = ag:CreateAnimation("Alpha")
    a2:SetTarget(t)
    a2:SetOrder(1)
    a2:SetStartDelay(delay + dur * 0.28)
    a2:SetFromAlpha(0.85)
    a2:SetToAlpha(0)
    a2:SetDuration(dur * 0.72)
    return t, ag
end

local function ApplyChromeTint(notInt, interrupted)
    if not ui then
        return
    end
    local railCol = interrupted and P.crimson or (notInt and SHIELD_GOLD or P.silverEdge)
    local fillCol = interrupted and P.crimson or P.amethyst
    local sparkCol = interrupted and P.crimson or P.rippleColor
    local gemCol = interrupted and P.crimson or (notInt and SHIELD_GOLD or P.amethyst)

    if ui.frame.SetBackdropBorderColor then
        ui.frame:SetBackdropBorderColor(NS.UnpackColor(railCol, interrupted and 1.0 or 0.92))
    end
    ui.leftFinial:SetVertexColor(NS.UnpackColor(railCol, 0.95))
    ui.rightFinial:SetVertexColor(NS.UnpackColor(railCol, 0.95))
    ui.medallionRing:SetVertexColor(NS.UnpackColor(railCol, 0.98))
    ui.medallionGems:SetVertexColor(NS.UnpackColor(gemCol, 1.0))
    ui.energyTex:SetVertexColor(NS.UnpackColor(fillCol, 0.96))
    ui.litRunes:SetVertexColor(NS.UnpackColor(sparkCol, 0.85))
    ui.emptyRunes:SetVertexColor(NS.UnpackColor(fillCol, 0.24))
    ui.spark:SetVertexColor(NS.UnpackColor(sparkCol, 1.0))
    ui.flashOverlay:SetVertexColor(NS.UnpackColor(interrupted and P.crimson or sparkCol, 1.0))
    ui.ripple:SetVertexColor(NS.UnpackColor(sparkCol, 1.0))
    for i = 1, #ui.wisps do
        ui.wisps[i].tex:SetVertexColor(NS.UnpackColor(sparkCol, 1.0))
    end
end

local function StopLiveAnims()
    if not ui then
        return
    end
    if ui.scrollAg then
        ui.scrollAg:Stop()
    end
    for i = 1, #ui.wisps do
        if ui.wisps[i].ag then
            ui.wisps[i].ag:Stop()
        end
        ui.wisps[i].tex:SetAlpha(0)
    end
end

local function StartLiveAnims()
    if not ui or not NS.IsModuleEnabled("animations") then
        return
    end
    if ui.scrollAg then
        ui.scrollAg:Play()
    end
    for i = 1, #ui.wisps do
        if ui.wisps[i].ag then
            ui.wisps[i].ag:Play()
        end
    end
end

local function SetProgress(p, remainSec, totalSec)
    if not ui then
        return
    end
    p = math.max(0, math.min(1, p or 0))
    local fw = math.max(1, INNER_W * p)
    ui.fillClip:SetWidth(fw)
    if not ui.clipsChildren then
        ui.litRunes:SetTexCoord(0, p, 0, 1)
    end
    ui.sparkAnchor:ClearAllPoints()
    ui.sparkAnchor:SetPoint("CENTER", ui.fillClip, "LEFT", fw, 0)
    ui.spark:SetShown(p > 0.01 and p < 0.999)
    if NS.IsModuleEnabled("animations") then
        local hot = (not state.channeling and p > 0.75) and 1.15 or 1.0
        ui.spark:SetSize(52 * hot, 54 * hot)
    end
    if remainSec and totalSec then
        ui.timer:SetText(string.format("%.1f / %.1fs", math.max(0, remainSec), totalSec))
    end
end

local function ShowChannelTicks(show)
    if not ui then
        return
    end
    for i = 1, #ui.ticks do
        ui.ticks[i].base:SetShown(show)
        ui.ticks[i].flash:SetAlpha(0)
    end
end

local function HideBar()
    if not ui then
        return
    end
    state.active = false
    state.preview = false
    state.finishing = false
    state.finishKind = nil
    StopLiveAnims()
    ui.frame:EnableMouse(false)
    ui.frame:SetScript("OnUpdate", nil)
    ui.frame:Hide()
end

local function OnBarUpdate(_, elapsed)
    local now = GetTime()
    if state.finishing then
        state.finishTimer = state.finishTimer + (elapsed or 0.016)
        local dur = (state.finishKind == "interrupt") and 0.34 or 0.30
        local t = math.min(1, state.finishTimer / dur)
        ui.frame:SetAlpha(1 - t)
        if t >= 1 then
            ui.frame:SetAlpha(1)
            HideBar()
        end
        return
    end

    if not state.active then
        HideBar()
        return
    end

    local dur = math.max(0.05, state.duration)
    local remain
    local progress
    if state.channeling then
        remain = state.endTime - now
        progress = remain / dur
        -- Flash carved tick notch as draining edge crosses it
        local idx = math.floor(math.max(0, math.min(1, progress)) * (CHANNEL_TICK_COUNT + 1))
        if idx < state.lastTickIdx and idx >= 1 and idx <= CHANNEL_TICK_COUNT then
            state.lastTickIdx = idx
            local tick = ui.ticks[idx]
            if tick and tick.flashAg and NS.IsModuleEnabled("animations") then
                tick.flashAg:Stop()
                tick.flashAg:Play()
            end
        end
    else
        local spent = now - state.startTime
        remain = state.endTime - now
        progress = spent / dur
    end

    if state.preview and now >= state.endTime then
        if state.preview == "interrupt" then
            ui.timer:SetText("Interrupted")
            state.finishing = true
            state.finishTimer = 0
            state.finishKind = "interrupt"
            StopLiveAnims()
            ApplyChromeTint(false, true)
            if NS.IsModuleEnabled("animations") then
                if ui.flashAg then ui.flashAg:Stop(); ui.flashAg:Play() end
                if ui.shakeAg then ui.shakeAg:Stop(); ui.shakeAg:Play() end
            end
        else
            SetProgress(state.channeling and 0 or 1, 0, dur)
            state.finishing = true
            state.finishTimer = 0
            state.finishKind = "complete"
            StopLiveAnims()
            if NS.IsModuleEnabled("animations") then
                if ui.flashAg then ui.flashAg:Stop(); ui.flashAg:Play() end
                if ui.rippleAg then ui.rippleAg:Stop(); ui.rippleAg:Play() end
            end
        end
        return
    end

    if now >= state.endTime then
        SetProgress(state.channeling and 0 or 1, 0, dur)
        state.finishing = true
        state.finishTimer = 0
        state.finishKind = "complete"
        StopLiveAnims()
        if NS.IsModuleEnabled("animations") then
            if ui.flashAg then ui.flashAg:Stop(); ui.flashAg:Play() end
            if ui.rippleAg then ui.rippleAg:Stop(); ui.rippleAg:Play() end
        end
        return
    end

    SetProgress(progress, remain, dur)
end

local function BeginCast(label, texture, startSec, endSec, isChannel, notInt, previewMode)
    if not ui then
        return
    end
    local dur = math.max(0.05, endSec - startSec)
    state.active = true
    state.preview = previewMode or false
    state.channeling = isChannel and true or false
    state.notInterruptible = notInt and true or false
    state.startTime = startSec
    state.endTime = endSec
    state.duration = dur
    state.lastTickIdx = CHANNEL_TICK_COUNT + 1
    state.finishing = false
    state.finishTimer = 0
    state.finishKind = nil

    if ui.shakeAg then ui.shakeAg:Stop() end
    if ui.flashAg then ui.flashAg:Stop() end
    if ui.rippleAg then ui.rippleAg:Stop() end
    ui.flashOverlay:SetAlpha(0)
    ui.ripple:SetAlpha(0)
    ui.frame:SetAlpha(1)
    ui.frame:EnableMouse(state.preview and true or false)
    ui.spellName:SetText(label or "Casting...")
    ui.icon:SetTexture(texture or DEFAULT_ICON)

    ApplyChromeTint(state.notInterruptible, false)
    ShowChannelTicks(state.channeling)
    SetProgress(state.channeling and 1 or 0, dur, dur)
    ui.frame:Show()

    if NS.IsModuleEnabled("animations") and ui.showAg then
        ui.showAg:Stop()
        ui.showAg:Play()
    end
    StartLiveAnims()
    ui.frame:SetScript("OnUpdate", OnBarUpdate)
end

local function FinishCast(kind)
    if not ui or not state.active or state.finishing then
        return
    end
    state.finishing = true
    state.finishTimer = 0
    state.finishKind = kind
    StopLiveAnims()
    if kind == "interrupt" then
        ApplyChromeTint(false, true)
        ui.timer:SetText("Interrupted")
        if NS.IsModuleEnabled("animations") then
            if ui.flashAg then ui.flashAg:Stop(); ui.flashAg:Play() end
            if ui.shakeAg then ui.shakeAg:Stop(); ui.shakeAg:Play() end
        end
    else
        SetProgress(state.channeling and 0 or 1, 0, state.duration)
        if NS.IsModuleEnabled("animations") then
            if ui.flashAg then ui.flashAg:Stop(); ui.flashAg:Play() end
            if ui.rippleAg then ui.rippleAg:Stop(); ui.rippleAg:Play() end
        end
    end
end

local function EnsureUI()
    if ui then
        return ui
    end
    local bt = NS.GetBackdropTemplate and NS.GetBackdropTemplate() or nil
    local f = CreateFrame("Frame", "GrimoireCastBar", UIParent, bt)
    f:SetSize(BAR_W, BAR_H)
    local pos = GrimoireUIDB and GrimoireUIDB.castBarPos
    if type(pos) == "table" and pos.point and pos.relPoint and type(pos.x) == "number" and type(pos.y) == "number" then
        f:SetPoint(pos.point, UIParent, pos.relPoint, pos.x, pos.y)
    else
        f:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 175)
    end
    f:SetFrameStrata("MEDIUM")
    f:SetFrameLevel(10)
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self)
        if state.preview or state.unlocked then
            self:StartMoving()
        end
    end)
    f:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local pt, _, rpt, x, y = self:GetPoint()
        if GrimoireUIDB and pt and rpt and type(x) == "number" and type(y) == "number" then
            local rx, ry = math.floor(x + 0.5), math.floor(y + 0.5)
            GrimoireUIDB.castBarPos = { point = pt, relPoint = rpt, x = rx, y = ry }
            NS.Print(string.format("Cast bar position saved (%s, %d, %d)", tostring(pt), rx, ry))
        end
    end)
    f:EnableMouse(false)
    if f.SetBackdrop then
        f:SetBackdrop({
            bgFile = NS.Media.GrimoireBg,
            edgeFile = NS.WHITE_TEX,
            edgeSize = 1,
            insets = { left = 1, right = 1, top = 1, bottom = 1 },
        })
        f:SetBackdropColor(NS.UnpackColor(NS.BgSlate))
        f:SetBackdropBorderColor(NS.UnpackColor(P.silverEdge, 0.92))
    end
    f:Hide()

    -- Sculpted bat-wing spearpoint finials extending left & right
    local leftFinial = f:CreateTexture(nil, "OVERLAY", nil, 2)
    leftFinial:SetSize(56, 28)
    leftFinial:SetPoint("RIGHT", f, "LEFT", 4, 0)
    leftFinial:SetTexture(NS.Media.CastBarFinial)
    leftFinial:SetTexCoord(1, 0, 0, 1)

    local rightFinial = f:CreateTexture(nil, "OVERLAY", nil, 2)
    rightFinial:SetSize(56, 28)
    rightFinial:SetPoint("LEFT", f, "RIGHT", -4, 0)
    rightFinial:SetTexture(NS.Media.CastBarFinial)

    -- Etched empty track runes (visible ahead of the liquid fill)
    local emptyRunes = f:CreateTexture(nil, "ARTWORK", nil, 1)
    emptyRunes:SetPoint("TOPLEFT", f, "TOPLEFT", INNER_PAD, -INNER_PAD)
    emptyRunes:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -INNER_PAD, INNER_PAD)
    emptyRunes:SetTexture(NS.Media.CastBarRunes)

    -- Clipped fill container so scrolling energy & lit runes clip crisply at progress edge
    local fillClip = CreateFrame("Frame", nil, f)
    fillClip:SetPoint("TOPLEFT", f, "TOPLEFT", INNER_PAD, -INNER_PAD)
    fillClip:SetHeight(INNER_H)
    fillClip:SetWidth(1)
    local clips = false
    if fillClip.SetClipsChildren then
        fillClip:SetClipsChildren(true)
        clips = true
    end

    -- 2x-wide seamless scrolling liquid energy texture
    local energyTex = fillClip:CreateTexture(nil, "ARTWORK", nil, 2)
    energyTex:SetHeight(INNER_H)
    energyTex:SetWidth(INNER_W * 2)
    energyTex:SetPoint("TOPLEFT", fillClip, "TOPLEFT", 0, 0)
    energyTex:SetTexture(NS.Media.CastBarEnergy)
    energyTex:SetHorizTile(true)
    local scrollAg = nil
    if fillClip.CreateAnimationGroup then
        scrollAg = fillClip:CreateAnimationGroup()
        scrollAg:SetLooping("REPEAT")
        local mv = scrollAg:CreateAnimation("Translation")
        mv:SetTarget(energyTex)
        mv:SetOffset(-INNER_W, 0)
        mv:SetDuration(2.2)
    end

    -- Bright lit runes sliding inside the filled clip
    local litRunes = fillClip:CreateTexture(nil, "OVERLAY", nil, 1)
    litRunes:SetPoint("TOPLEFT", f, "TOPLEFT", INNER_PAD, -INNER_PAD)
    litRunes:SetSize(INNER_W, INNER_H)
    litRunes:SetTexture(NS.Media.CastBarRunes)
    litRunes:SetBlendMode("ADD")

    -- Channel tick notches carved vertically across the rail
    local ticks = {}
    local stepW = INNER_W / (CHANNEL_TICK_COUNT + 1)
    for i = 1, CHANNEL_TICK_COUNT do
        local tx = INNER_PAD + stepW * i
        local base = f:CreateTexture(nil, "OVERLAY", nil, 3)
        base:SetSize(1, INNER_H)
        base:SetPoint("LEFT", f, "LEFT", tx, 0)
        base:SetColorTexture(NS.UnpackColor(P.boneText, 0.45))
        base:Hide()

        local flash = f:CreateTexture(nil, "OVERLAY", nil, 4)
        flash:SetSize(5, INNER_H + 8)
        flash:SetPoint("CENTER", base, "CENTER", 0, 0)
        flash:SetTexture(NS.Media.CastBarSpark)
        flash:SetBlendMode("ADD")
        flash:SetAlpha(0)
        local fag = nil
        if f.CreateAnimationGroup then
            fag = f:CreateAnimationGroup()
            local a = fag:CreateAnimation("Alpha")
            a:SetTarget(flash)
            a:SetFromAlpha(1)
            a:SetToAlpha(0)
            a:SetDuration(0.32)
            a:SetSmoothing("OUT")
        end
        ticks[i] = { base = base, flash = flash, flashAg = fag }
    end

    -- Leading-edge comet spark + 3 staggered GPU wisps
    local sparkAnchor = CreateFrame("Frame", nil, f)
    sparkAnchor:SetSize(1, 1)
    sparkAnchor:SetPoint("CENTER", fillClip, "LEFT", 0, 0)
    sparkAnchor:SetFrameLevel(f:GetFrameLevel() + 4)

    local spark = sparkAnchor:CreateTexture(nil, "OVERLAY", nil, 5)
    spark:SetSize(52, 54)
    spark:SetPoint("CENTER", sparkAnchor, "CENTER", 0, 0)
    spark:SetTexture(NS.Media.CastBarSpark)
    spark:SetBlendMode("ADD")

    local wisps = {}
    local w1t, w1a = MakeWisp(sparkAnchor, 0.0, -24, 18, 0.95)
    local w2t, w2a = MakeWisp(sparkAnchor, 0.3, -18, 22, 1.05)
    local w3t, w3a = MakeWisp(sparkAnchor, 0.6, -28, 13, 0.88)
    wisps[1] = { tex = w1t, ag = w1a }
    wisps[2] = { tex = w2t, ag = w2a }
    wisps[3] = { tex = w3t, ag = w3a }

    -- End-to-end shockwave flash overlay (completion / interrupt)
    local flashOverlay = f:CreateTexture(nil, "OVERLAY", nil, 6)
    flashOverlay:SetPoint("TOPLEFT", f, "TOPLEFT", INNER_PAD, -INNER_PAD)
    flashOverlay:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -INNER_PAD, INNER_PAD)
    flashOverlay:SetColorTexture(1, 1, 1, 1)
    flashOverlay:SetBlendMode("ADD")
    flashOverlay:SetAlpha(0)
    local flashAg = nil
    if f.CreateAnimationGroup then
        flashAg = f:CreateAnimationGroup()
        local a = flashAg:CreateAnimation("Alpha")
        a:SetTarget(flashOverlay)
        a:SetFromAlpha(0.75)
        a:SetToAlpha(0)
        a:SetDuration(0.24)
        a:SetSmoothing("OUT")
    end

    -- Left circular spell medallion nested in UnitFrameRing + breathing gems
    local med = CreateFrame("Frame", nil, f)
    med:SetSize(50, 50)
    med:SetPoint("CENTER", f, "LEFT", 0, 0)
    med:SetFrameLevel(f:GetFrameLevel() + 5)

    local icon = med:CreateTexture(nil, "ARTWORK", nil, 1)
    icon:SetSize(38, 38)
    icon:SetPoint("CENTER", med, "CENTER", 0, 0)
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    if med.CreateMaskTexture and icon.AddMaskTexture then
        local mask = med:CreateMaskTexture()
        mask:SetTexture(ICON_MASK, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    local medRing = med:CreateTexture(nil, "OVERLAY", nil, 2)
    medRing:SetSize(52, 52)
    medRing:SetPoint("CENTER", med, "CENTER", 0, 0)
    medRing:SetTexture(NS.Media.UnitFrameRing)

    local medGems = med:CreateTexture(nil, "OVERLAY", nil, 3)
    medGems:SetAllPoints(medRing)
    medGems:SetTexture(NS.Media.UnitFrameRingGems)
    NS.AttachBreathe(med, medGems, 0.35, 1.0, 2.0)

    -- Medallion completion ripple ring
    local ripple = med:CreateTexture(nil, "OVERLAY", nil, 4)
    ripple:SetSize(48, 48)
    ripple:SetPoint("CENTER", med, "CENTER", 0, 0)
    ripple:SetTexture(NS.Media.UnitFrameRing)
    ripple:SetBlendMode("ADD")
    ripple:SetAlpha(0)
    local rippleAg = nil
    if med.CreateAnimationGroup then
        rippleAg = med:CreateAnimationGroup()
        local sc = rippleAg:CreateAnimation("Scale")
        sc:SetTarget(ripple)
        sc:SetOrder(1)
        sc:SetDuration(0.28)
        sc:SetSmoothing("OUT")
        if sc.SetOrigin then sc:SetOrigin("CENTER", 0, 0) end
        if sc.SetScaleFrom and sc.SetScaleTo then
            sc:SetScaleFrom(1.0, 1.0)
            sc:SetScaleTo(2.1, 2.1)
        elseif sc.SetScale then
            sc:SetScale(2.1, 2.1)
        end
        local ra = rippleAg:CreateAnimation("Alpha")
        ra:SetTarget(ripple)
        ra:SetOrder(1)
        ra:SetFromAlpha(0.9)
        ra:SetToAlpha(0)
        ra:SetDuration(0.28)
        ra:SetSmoothing("OUT")
    end

    -- Crisp Gothic spell name & tabular timer floating cleanly above rail
    local spellName = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    spellName:SetPoint("BOTTOMLEFT", f, "TOPLEFT", 30, 3)
    spellName:SetFont(NS.Media.Fonts.Header, 14, "")
    spellName:SetTextColor(NS.UnpackColor(P.boneText))
    spellName:SetShadowColor(0, 0, 0, 0.95)
    spellName:SetShadowOffset(1, -1)

    local timer = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    timer:SetPoint("BOTTOMRIGHT", f, "TOPRIGHT", -4, 4)
    timer:SetFont(NS.Media.Fonts.Body, 11, "")
    timer:SetTextColor(NS.UnpackColor(P.ashText))
    timer:SetShadowColor(0, 0, 0, 0.95)
    timer:SetShadowOffset(1, -1)

    -- Open pop-in & interrupt micro-shake AnimationGroups
    local showAg, shakeAg = nil, nil
    if f.CreateAnimationGroup then
        showAg = f:CreateAnimationGroup()
        local sa = showAg:CreateAnimation("Alpha")
        sa:SetFromAlpha(0)
        sa:SetToAlpha(1)
        sa:SetDuration(0.12)
        sa:SetSmoothing("OUT")

        shakeAg = f:CreateAnimationGroup()
        local offsets = { -4, 8, -7, 5, -2 }
        for i = 1, #offsets do
            local tr = shakeAg:CreateAnimation("Translation")
            tr:SetOrder(i)
            tr:SetOffset(offsets[i], 0)
            tr:SetDuration(0.04)
        end
    end

    ui = {
        frame = f,
        leftFinial = leftFinial,
        rightFinial = rightFinial,
        emptyRunes = emptyRunes,
        fillClip = fillClip,
        clipsChildren = clips,
        energyTex = energyTex,
        scrollAg = scrollAg,
        litRunes = litRunes,
        ticks = ticks,
        sparkAnchor = sparkAnchor,
        spark = spark,
        wisps = wisps,
        flashOverlay = flashOverlay,
        flashAg = flashAg,
        medallion = med,
        icon = icon,
        medallionRing = medRing,
        medallionGems = medGems,
        ripple = ripple,
        rippleAg = rippleAg,
        spellName = spellName,
        timer = timer,
        showAg = showAg,
        shakeAg = shakeAg,
    }
    ApplyChromeTint(false, false)
    return ui
end

local function SyncCastFromUnit(isChannel)
    local name, texture, startMS, endMS, notInt
    if isChannel then
        name, _, texture, startMS, endMS, _, notInt = UnitChannelInfo("player")
    else
        name, _, texture, startMS, endMS, _, _, notInt = UnitCastingInfo("player")
    end
    local sMS = SafeNumber(startMS)
    local eMS = SafeNumber(endMS)
    if not sMS or not eMS or eMS <= sMS then
        return false
    end
    BeginCast(SafeStr(name) or (isChannel and "Channeling..." or "Casting..."), texture, sMS / 1000, eMS / 1000, isChannel, SafeBool(notInt), false)
    return true
end

local suppressingBars = setmetatable({}, { __mode = "k" })

local function ForceHiddenAlpha(bar)
    if suppressingBars[bar] then
        return
    end
    suppressingBars[bar] = true
    bar:SetAlpha(0)
    suppressingBars[bar] = nil
end

local function SuppressBlizzardCastBar()
    for _, barName in ipairs({
        "PlayerCastingBarFrame",
        "CastingBarFrame",
        "OverlayPlayerCastingBarFrame",
        "GamepadPlayerCastingBarFrame",
    }) do
        local bar = _G[barName]
        if NS.IsSafeObject(bar) then
            ForceHiddenAlpha(bar)
            if bar.HookScript then
                bar:HookScript("OnShow", ForceHiddenAlpha)
            end
            if hooksecurefunc and bar.SetAlpha then
                hooksecurefunc(bar, "SetAlpha", function(self, a)
                    if not suppressingBars[self] and not NS.IsSecret(a) and type(a) == "number" and a > 0 then
                        ForceHiddenAlpha(self)
                    end
                end)
            end
        end
    end
end

-- Public preview & positioning controls (/grimoire casttest | /grimoire castbar move|lock|reset)
function NS.IsCastBarUnlocked()
    return state.unlocked and true or false
end

function NS.SetCastBarUnlocked(unlock)
    EnsureUI()
    if unlock then
        state.unlocked = true
        state.preview = false
        state.active = false
        state.finishing = false
        state.finishKind = nil
        ui.frame:SetScript("OnUpdate", nil)
        ui.frame:SetAlpha(1)
        ui.frame:EnableMouse(true)
        ui.spellName:SetText("Drag Cast Bar")
        ui.timer:SetText("Unlocked")
        ui.icon:SetTexture(DEFAULT_ICON)
        ApplyChromeTint(false, false)
        ShowChannelTicks(false)
        SetProgress(0.65, nil, nil)
        ui.frame:Show()
        StartLiveAnims()
    else
        state.unlocked = false
        HideBar()
    end
end

function NS.ResetCastBarPosition()
    if GrimoireUIDB then
        GrimoireUIDB.castBarPos = nil
    end
    EnsureUI()
    ui.frame:ClearAllPoints()
    ui.frame:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 175)
    NS.Print("Cast bar position reset to default.")
end

function NS.TriggerCastBarPreview(mode)
    EnsureUI()
    state.unlocked = false
    local m = (mode or "cast"):lower()
    if m ~= "channel" and m ~= "interrupt" then
        m = "cast"
    end
    local now = GetTime()
    if m == "channel" then
        BeginCast("Drain Soul", "Interface\\Icons\\Spell_Shadow_Haunting", now, now + 4.0, true, false, "channel")
    elseif m == "interrupt" then
        BeginCast("Chaos Bolt", "Interface\\Icons\\Spell_Shadow_SoulFire", now, now + 1.4, false, false, "interrupt")
    else
        BeginCast("Shadow Bolt", DEFAULT_ICON, now, now + 2.8, false, false, "cast")
    end
end

NS:RegisterModule("castBar", function()
    if not NS.ShouldSkinCastBar() then
        return
    end
    EnsureUI()
    SuppressBlizzardCastBar()

    local ev = CreateFrame("Frame")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_STOP", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_FAILED", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_INTERRUPTED", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_DELAYED", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_UPDATE", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_STOP", "player")
    ev:SetScript("OnEvent", function(_, event)
        if state.preview or state.unlocked then
            return
        end
        if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_DELAYED" then
            SyncCastFromUnit(false)
        elseif event == "UNIT_SPELLCAST_CHANNEL_START" or event == "UNIT_SPELLCAST_CHANNEL_UPDATE" then
            SyncCastFromUnit(true)
        elseif event == "UNIT_SPELLCAST_FAILED" or event == "UNIT_SPELLCAST_INTERRUPTED" then
            FinishCast("interrupt")
        elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
            FinishCast("complete")
        end
    end)
end)
