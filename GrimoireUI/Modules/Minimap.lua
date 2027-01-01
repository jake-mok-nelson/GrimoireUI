local _, NS = ...
local P = NS.Palette

local function IsSquareMinimap()
    return GetMinimapShape and GetMinimapShape() == "SQUARE"
end

local function PositionMinimapButton(btn, angleDeg)
    local mm = _G.Minimap
    if not mm then
        return
    end
    local rad = math.rad(angleDeg or 225)
    local cosA, sinA = math.cos(rad), math.sin(rad)
    local r = (mm:GetWidth() * 0.5) + 8
    local x, y
    if IsSquareMinimap() then
        local half = r
        x = math.max(-half, math.min(half, cosA * half * 1.42))
        y = math.max(-half, math.min(half, sinA * half * 1.42))
    else
        x = cosA * r
        y = sinA * r
    end
    btn:ClearAllPoints()
    btn:SetPoint("CENTER", mm, "CENTER", x, y)
end

local function MakeEmanatingWave(parent, size, color, duration)
    local tex = parent:CreateTexture(nil, "OVERLAY", nil, 2)
    tex:SetSize(size, size)
    tex:SetPoint("CENTER", parent, "CENTER", 0, 0)
    tex:SetTexture(NS.Media.UnitFrameRing)
    tex:SetBlendMode("ADD")
    tex:SetVertexColor(color[1], color[2], color[3], 1)
    tex:SetAlpha(0)

    if not parent.CreateAnimationGroup then
        return tex, nil
    end

    local ag = parent:CreateAnimationGroup()
    ag:SetLooping("REPEAT")

    local sc = ag:CreateAnimation("Scale")
    sc:SetTarget(tex)
    sc:SetOrder(1)
    sc:SetDuration(duration)
    sc:SetSmoothing("OUT")
    if sc.SetOrigin then
        sc:SetOrigin("CENTER", 0, 0)
    end
    if sc.SetScaleFrom and sc.SetScaleTo then
        sc:SetScaleFrom(0.85, 0.85)
        sc:SetScaleTo(7.5, 7.5)
    elseif sc.SetScale then
        sc:SetScale(7.5, 7.5)
    end

    local al = ag:CreateAnimation("Alpha")
    al:SetTarget(tex)
    al:SetOrder(1)
    al:SetFromAlpha(0.90)
    al:SetToAlpha(0)
    al:SetDuration(duration)
    al:SetSmoothing("OUT")

    return tex, ag
end

local function CreateMinimapButton(ringAnimCtl)
    if _G.GrimoireUIMinimapButton then
        return
    end
    local mm = _G.Minimap
    if not NS.IsSafeObject(mm) then
        return
    end

    local mmLevel = mm:GetFrameLevel() or 2
    local btn = CreateFrame("Button", "GrimoireUIMinimapButton", mm)
    btn:SetSize(34, 34)
    btn:SetFrameStrata("MEDIUM")
    btn:SetFrameLevel(mmLevel + 10)
    btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    btn:RegisterForDrag("LeftButton")

    -- Soft theme-accent aura behind the button so it stands out immediately on dark stone
    local bgHalo = btn:CreateTexture(nil, "BACKGROUND", nil, 0)
    bgHalo:SetSize(34, 34)
    bgHalo:SetPoint("CENTER")
    bgHalo:SetTexture(NS.Media.MinimapIcon)
    bgHalo:SetBlendMode("ADD")
    if P.recolorMinimapIcon and bgHalo.SetDesaturated then pcall(bgHalo.SetDesaturated, bgHalo, true) end
    bgHalo:SetVertexColor(NS.UnpackColor(P.haloColor, 1))
    bgHalo:SetAlpha(0.32)

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetSize(26, 26)
    icon:SetPoint("CENTER")
    icon:SetTexture(NS.Media.MinimapIcon)
    if P.recolorMinimapIcon then
        if icon.SetDesaturated then pcall(icon.SetDesaturated, icon, true) end
        icon:SetVertexColor(NS.UnpackColor(P.ringRestTint, 1))
    end

    -- GPU-only Soul Shard glint (zero OnUpdate / Lua CPU cost)
    local iconGlow = btn:CreateTexture(nil, "ARTWORK", nil, 1)
    iconGlow:SetSize(26, 26)
    iconGlow:SetPoint("CENTER")
    iconGlow:SetTexture(NS.Media.MinimapIcon)
    iconGlow:SetBlendMode("ADD")
    if P.recolorMinimapIcon and iconGlow.SetDesaturated then pcall(iconGlow.SetDesaturated, iconGlow, true) end
    iconGlow:SetVertexColor(NS.UnpackColor(P.rippleColor, 1))
    iconGlow:SetAlpha(0)
    local animOn = NS.IsModuleEnabled("animations")
    local ig = nil
    if animOn and btn.CreateAnimationGroup then
        ig = btn:CreateAnimationGroup()
        ig:SetLooping("REPEAT")
        local aIn = ig:CreateAnimation("Alpha")
        aIn:SetTarget(iconGlow)
        aIn:SetOrder(1)
        aIn:SetStartDelay(8)
        aIn:SetFromAlpha(0)
        aIn:SetToAlpha(0.72)
        aIn:SetDuration(1.2)
        aIn:SetSmoothing("IN_OUT")
        local aOut = ig:CreateAnimation("Alpha")
        aOut:SetTarget(iconGlow)
        aOut:SetOrder(2)
        aOut:SetFromAlpha(0.72)
        aOut:SetToAlpha(0)
        aOut:SetDuration(1.6)
        aOut:SetSmoothing("IN_OUT")
        ig:Play()
    end

    local ring = btn:CreateTexture(nil, "OVERLAY")
    ring:SetSize(38, 38)
    ring:SetPoint("CENTER")
    ring:SetTexture(NS.Media.UnitFrameRing)
    ring:SetVertexColor(NS.UnpackColor(P.ringRestTint, 1))
    local ringGems = btn:CreateTexture(nil, "OVERLAY", nil, 1)
    ringGems:SetAllPoints(ring)
    ringGems:SetTexture(NS.Media.UnitFrameRingGems)
    ringGems:SetVertexColor(NS.UnpackColor(P.amethyst, 1))
    NS.AttachBreathe(btn, ringGems, 0.58, 1.0, 3.2)

    -- Emanating hover ripples anchored to the button, rendered below neighboring icons
    local rippleLayer = CreateFrame("Frame", nil, mm)
    rippleLayer:SetAllPoints(btn)
    rippleLayer:SetFrameStrata("MEDIUM")
    rippleLayer:SetFrameLevel(mmLevel + 4)
    rippleLayer:EnableMouse(false)

    local wave1Tex, wave1Anim
    local wave2Tex, wave2Anim
    if animOn then
        wave1Tex, wave1Anim = MakeEmanatingWave(rippleLayer, 36, P.rippleColor, 1.8)
        wave2Tex, wave2Anim = MakeEmanatingWave(rippleLayer, 36, P.rippleAltColor, 1.8)
    end
    local hoverGen = 0

    btn:SetScript("OnEnter", function(self)
        hoverGen = hoverGen + 1
        local gen = hoverGen
        if ig then
            ig:Stop()
        end
        bgHalo:SetAlpha(0.72)
        iconGlow:SetAlpha(0.55)
        ring:SetVertexColor(NS.UnpackColor(P.ringHoverTint, 1))
        if wave1Anim then
            wave1Anim:Play()
        end
        if wave2Anim then
            if C_Timer and C_Timer.After then
                C_Timer.After(0.9, function()
                    if gen == hoverGen then
                        wave2Anim:Play()
                    end
                end)
            else
                wave2Anim:Play()
            end
        end
        if ringAnimCtl and ringAnimCtl.setHover then
            ringAnimCtl.setHover(true)
        end
        if GameTooltip then
            GameTooltip:SetOwner(self, "ANCHOR_LEFT")
            GameTooltip:SetText(NS.FormatTitle())
            GameTooltip:AddLine("Left-Click: Open settings", NS.UnpackColor(P.ashText))
            GameTooltip:AddLine("Right-Click: Inspect mouseover frame", NS.UnpackColor(P.smokeText))
            GameTooltip:AddLine("Drag: Move button", NS.UnpackColor(P.smokeText))
            GameTooltip:Show()
        end
    end)
    btn:SetScript("OnLeave", function()
        hoverGen = hoverGen + 1
        bgHalo:SetAlpha(0.32)
        iconGlow:SetAlpha(0)
        ring:SetVertexColor(NS.UnpackColor(P.ringRestTint, 1))
        if ig then
            ig:Play()
        end
        if wave1Anim then
            wave1Anim:Stop()
        end
        if wave2Anim then
            wave2Anim:Stop()
        end
        if wave1Tex then wave1Tex:SetAlpha(0) end
        if wave2Tex then wave2Tex:SetAlpha(0) end
        if ringAnimCtl and ringAnimCtl.setHover then
            ringAnimCtl.setHover(false)
        end
        if GameTooltip then
            GameTooltip:Hide()
        end
    end)
    btn:SetScript("OnClick", function(_, button)
        if button == "RightButton" then
            NS:InspectMouseover()
        else
            NS:ToggleConfigFrame()
        end
    end)

    btn:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function()
            local cx, cy = GetCursorPosition()
            local scale = mm:GetEffectiveScale() or 1
            local mx, my = mm:GetCenter()
            if mx and my then
                local angle = math.deg(math.atan2((cy / scale) - my, (cx / scale) - mx))
                GrimoireUIDB.minimapAngle = angle
                PositionMinimapButton(self, angle)
            end
        end)
    end)
    btn:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)

    PositionMinimapButton(btn, GrimoireUIDB.minimapAngle or 225)
end

NS:RegisterModule("minimap", function()
    local mm = _G.Minimap
    local cluster = _G.MinimapCluster

    if NS.IsSafeObject(cluster) then
        if NS.IsSafeObject(cluster.BorderTop) then
            NS.DesaturateAndTint(cluster.BorderTop, P.ironTint)
        end
        if NS.IsSafeObject(cluster.ZoneTextButton) and cluster.ZoneTextButton.Text then
            cluster.ZoneTextButton.Text:SetTextColor(NS.UnpackColor(P.boneText))
            if cluster.ZoneTextButton.Text.SetFont then
                pcall(cluster.ZoneTextButton.Text.SetFont, cluster.ZoneTextButton.Text, NS.Media.Fonts.Header, 14, "OUTLINE")
            end
        end
    end

    -- Mute Blizzard gold minimap rings
    for _, name in ipairs({ "MinimapBorder", "MinimapBorderTop", "MinimapCompassTexture" }) do
        local tex = _G[name]
        if NS.IsSafeObject(tex) and tex.SetAlpha then
            tex:SetAlpha(0)
        end
    end
    if _G.MinimapZoneText then
        _G.MinimapZoneText:SetTextColor(NS.UnpackColor(P.boneText))
    end
    if _G.TimeManagerClockButton then
        local bg = _G.TimeManagerClockButton:GetRegions()
        if NS.IsSafeObject(bg) then
            NS.DesaturateAndTint(bg, P.ironTint)
        end
        if _G.TimeManagerClockTicker then
            _G.TimeManagerClockTicker:SetTextColor(NS.UnpackColor(P.ashText))
        end
    end

    -- Desaturate stray gold minimap chrome buttons/rings
    for _, btnName in ipairs({ "MinimapZoomIn", "MinimapZoomOut", "MiniMapWorldMapButton", "GameTimeFrame" }) do
        local btn = _G[btnName]
        if NS.IsSafeObject(btn) then
            for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
                if type(btn[m]) == "function" then
                    NS.DesaturateAndTint(btn[m](btn), P.silverEdge)
                end
            end
        end
    end
    if NS.IsSafeObject(_G.MiniMapTrackingButtonBorder) then
        NS.DesaturateAndTint(_G.MiniMapTrackingButtonBorder, P.ironTint)
    end

    local ringAnimCtl = nil
    if NS.IsSafeObject(mm) then
        if IsSquareMinimap() then
            NS.ApplyGothicBackdrop(mm, {
                bg = P.bgPrimary,
                border = P.silverEdge,
                edgeSize = 14,
                inset = 3,
                pad = 3,
                levelOffset = -1,
            })
        else
            local ring = mm:CreateTexture(nil, "OVERLAY", nil, 5)
            ring:SetTexture(NS.Media.MinimapRing)
            -- Desaturate base ring so carved runes stay neutral silver at rest on every theme (no purple clash)
            if ring.SetDesaturated then
                pcall(ring.SetDesaturated, ring, true)
            end
            ring:SetPoint("CENTER", mm, "CENTER", 0, 0)
            local w, h = mm:GetSize()
            local rw, rh = (w and w > 20) and (w * 1.72) or 306, (h and h > 20) and (h * 1.72) or 306
            -- MinimapRing inner cutout diameter is ~56.2% of canvas (spires extend outward)
            ring:SetSize(rw, rh)

            -- GPU-only rune-only mask overlay (zero OnUpdate / Lua CPU cost, stone spires stay neutral).
            -- BLEND tint preserves the active theme's exact hue instead of washing silver out toward white.
            local pulse = mm:CreateTexture(nil, "OVERLAY", nil, 6)
            pulse:SetTexture(NS.Media.MinimapRunes)
            pulse:SetPoint("CENTER", mm, "CENTER", 0, 0)
            pulse:SetSize(rw, rh)
            pulse:SetVertexColor(NS.UnpackColor(P.pulseColor, 1))
            pulse:SetAlpha(0)
            if NS.IsModuleEnabled("animations") and mm.CreateAnimationGroup then
                local ag = mm:CreateAnimationGroup()
                ag:SetLooping("REPEAT")
                local fadeIn = ag:CreateAnimation("Alpha")
                fadeIn:SetTarget(pulse)
                fadeIn:SetOrder(1)
                fadeIn:SetStartDelay(15)
                fadeIn:SetFromAlpha(0)
                fadeIn:SetToAlpha(0.55)
                fadeIn:SetDuration(1.8)
                fadeIn:SetSmoothing("IN_OUT")
                local fadeOut = ag:CreateAnimation("Alpha")
                fadeOut:SetTarget(pulse)
                fadeOut:SetOrder(2)
                fadeOut:SetFromAlpha(0.55)
                fadeOut:SetToAlpha(0)
                fadeOut:SetDuration(2.2)
                fadeOut:SetSmoothing("IN_OUT")
                ag:Play()

                -- Vivid theme-matched rune surge when hovering the settings button
                local hoverAg = mm:CreateAnimationGroup()
                hoverAg:SetLooping("REPEAT")
                local hIn = hoverAg:CreateAnimation("Alpha")
                hIn:SetTarget(pulse)
                hIn:SetOrder(1)
                hIn:SetFromAlpha(0.60)
                hIn:SetToAlpha(1.0)
                hIn:SetDuration(0.9)
                hIn:SetSmoothing("IN_OUT")
                local hOut = hoverAg:CreateAnimation("Alpha")
                hOut:SetTarget(pulse)
                hOut:SetOrder(2)
                hOut:SetFromAlpha(1.0)
                hOut:SetToAlpha(0.60)
                hOut:SetDuration(0.9)
                hOut:SetSmoothing("IN_OUT")

                ringAnimCtl = {
                    setHover = function(on)
                        if on then
                            ag:Stop()
                            pulse:SetVertexColor(NS.UnpackColor(P.rippleColor, 1))
                            hoverAg:Play()
                        else
                            hoverAg:Stop()
                            pulse:SetVertexColor(NS.UnpackColor(P.pulseColor, 1))
                            pulse:SetAlpha(0)
                            ag:Play()
                        end
                    end,
                }
            else
                ringAnimCtl = {
                    setHover = function(on)
                        pulse:SetVertexColor(NS.UnpackColor(on and P.rippleColor or P.pulseColor, 1))
                        pulse:SetAlpha(on and 0.75 or 0)
                    end,
                }
            end
        end
    end

    CreateMinimapButton(ringAnimCtl)
end)
