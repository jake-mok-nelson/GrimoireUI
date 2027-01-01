local _, NS = ...
local P = NS.Palette

---------------------------------------------------------------------------
-- 16001 Engine Safety Primitives
---------------------------------------------------------------------------

function NS.IsSecret(v)
    return issecretvalue ~= nil and issecretvalue(v)
end

function NS.GetBackdropTemplate()
    return BackdropTemplateMixin and "BackdropTemplate" or nil
end

function NS.IsSafeObject(obj)
    if not obj then
        return false
    end
    if obj.IsForbidden then
        local fb = obj:IsForbidden()
        if NS.IsSecret(fb) or fb then
            return false
        end
    end
    return true
end

function NS.SafeIsShown(obj, defaultIfSecret)
    if not NS.IsSafeObject(obj) or type(obj.IsShown) ~= "function" then
        return false
    end
    local shown = obj:IsShown()
    if NS.IsSecret(shown) then
        return defaultIfSecret and true or false
    end
    return shown and true or false
end

function NS.SafeString(v)
    if v == nil or NS.IsSecret(v) then
        return ""
    end
    return tostring(v)
end

local function WrapHook(label, cb)
    return function(...)
        local ok, err = pcall(cb, ...)
        if not ok and NS.RecordError then
            NS.RecordError(label, err)
        end
    end
end

function NS.SafeHook(target, methodOrFn, fn)
    if type(target) == "string" then
        if type(_G[target]) == "function" and type(methodOrFn) == "function" then
            hooksecurefunc(target, WrapHook(target, methodOrFn))
            return true
        end
        return false
    end
    if type(target) == "table" and type(methodOrFn) == "string" and type(fn) == "function" then
        if type(target[methodOrFn]) == "function" then
            hooksecurefunc(target, methodOrFn, WrapHook(methodOrFn, fn))
            return true
        end
    end
    return false
end

---------------------------------------------------------------------------
-- Shared Gothic Chrome Constants & Flat Helpers
---------------------------------------------------------------------------

NS.WHITE_TEX = "Interface\\Buttons\\WHITE8x8"
local slotBgs = setmetatable({}, { __mode = "k" })

function NS.AddCornerTicks(parent, color, len, alpha)
    if not NS.IsSafeObject(parent) or parent._grimoireTicks then
        return
    end
    parent._grimoireTicks = true
    local r, g, b, a = NS.UnpackColor(color or P.amethyst, alpha or 0.78)
    local sz = math.max(12, len or 18)
    local corners = {
        { p = "TOPLEFT",     ox = 1,  oy = -1, tc = { 0, 1, 0, 1 } },
        { p = "TOPRIGHT",    ox = -1, oy = -1, tc = { 1, 0, 0, 1 } },
        { p = "BOTTOMLEFT",  ox = 1,  oy = 1,  tc = { 0, 1, 1, 0 } },
        { p = "BOTTOMRIGHT", ox = -1, oy = 1,  tc = { 1, 0, 1, 0 } },
    }
    for i = 1, #corners do
        local c = corners[i]
        local t = parent:CreateTexture(nil, "OVERLAY", nil, 3)
        t:SetTexture(NS.Media.CornerOrnament)
        t:SetTexCoord(c.tc[1], c.tc[2], c.tc[3], c.tc[4])
        t:SetVertexColor(r, g, b, a)
        t:SetSize(sz, sz)
        t:SetPoint(c.p, parent, c.p, c.ox, c.oy)
    end
end

function NS.StyleFlatButton(btn, borderColor, bgColor, hoverBorder)
    if not NS.IsSafeObject(btn) or btn._grimoireFlatBtn then
        return
    end
    btn._grimoireFlatBtn = true
    local name = btn.GetName and btn:GetName()
    for _, part in ipairs({ "Left", "Middle", "Right", "TopLeft", "TopRight", "BottomLeft", "BottomRight", "LeftSeparator", "RightSeparator" }) do
        if NS.IsSafeObject(btn[part]) and btn[part].SetAlpha then
            btn[part]:SetAlpha(0)
        end
        if name and NS.IsSafeObject(_G[name .. part]) and _G[name .. part].SetAlpha then
            _G[name .. part]:SetAlpha(0)
        end
    end
    for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
        if type(btn[m]) == "function" then
            local t = btn[m](btn)
            if NS.IsSafeObject(t) and t.SetAlpha then
                t:SetAlpha(0)
            end
        end
    end
    local bc = borderColor or P.silverEdge
    local hc = hoverBorder or P.amethyst
    local bg = bgColor or NS.PaneBg
    local plate = CreateFrame("Frame", nil, btn, NS.GetBackdropTemplate())
    plate:SetAllPoints(btn)
    plate:SetFrameLevel(math.max(0, (btn:GetFrameLevel() or 2) - 1))
    plate:EnableMouse(false)
    if plate.SetBackdrop then
        plate:SetBackdrop({ bgFile = NS.Media.ButtonPlate, edgeFile = NS.WHITE_TEX, edgeSize = 1 })
        plate:SetBackdropColor(NS.UnpackColor(bg))
        plate:SetBackdropBorderColor(NS.UnpackColor(bc, 0.85))
    end
    btn._grimoirePlate = plate
    local fs = btn.Text or (btn.GetFontString and btn:GetFontString())
    if NS.IsSafeObject(fs) then
        if fs.SetTextColor then
            fs:SetTextColor(NS.UnpackColor(P.boneText))
        end
        if fs.SetFont then
            local _, sz, fl = fs:GetFont()
            local safeSz = (not NS.IsSecret(sz) and type(sz) == "number") and sz or 12
            pcall(fs.SetFont, fs, NS.Media.Fonts.Body, safeSz, fl or "")
        end
    end
    btn:HookScript("OnEnter", function()
        if plate.SetBackdropBorderColor then
            plate:SetBackdropBorderColor(NS.UnpackColor(hc, 1.0))
            plate:SetBackdropColor(NS.UnpackColor(P.btnHoverBg))
        end
    end)
    btn:HookScript("OnLeave", function()
        if plate.SetBackdropBorderColor then
            plate:SetBackdropBorderColor(NS.UnpackColor(bc, 0.85))
            plate:SetBackdropColor(NS.UnpackColor(bg))
        end
    end)
end

---------------------------------------------------------------------------
-- Texture & Region Primitives
---------------------------------------------------------------------------

function NS.DesaturateAndTint(tex, color)
    if not NS.IsSafeObject(tex) then
        return false
    end
    if not (tex.GetObjectType and tex:GetObjectType() == "Texture") then
        return false
    end
    if tex.SetDesaturated then
        pcall(tex.SetDesaturated, tex, true)
    end
    if tex.SetVertexColor then
        tex:SetVertexColor(NS.UnpackColor(color or P.ironTint))
    end
    return true
end

local NINESLICE_PARTS = {
    "TopLeftCorner", "TopRightCorner", "BottomLeftCorner", "BottomRightCorner",
    "TopEdge", "BottomEdge", "LeftEdge", "RightEdge", "Center",
}

function NS.MuteNineSlice(ns)
    if not NS.IsSafeObject(ns) then
        return
    end
    for i = 1, #NINESLICE_PARTS do
        local piece = ns[NINESLICE_PARTS[i]]
        if NS.IsSafeObject(piece) and piece.SetAlpha then
            piece:SetAlpha(0)
        end
    end
end

function NS.MuteLegacyBorders(frame)
    if not NS.IsSafeObject(frame) or not frame.GetRegions then
        return
    end
    local regions = { frame:GetRegions() }
    for i = 1, #regions do
        local r = regions[i]
        if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
            local layer = r.GetDrawLayer and r:GetDrawLayer()
            if layer == "BACKGROUND" or layer == "BORDER" then
                r:SetAlpha(0)
            end
        end
    end
end

function NS.ApplyGothicBackdrop(frame, opts)
    if not NS.IsSafeObject(frame) then
        return nil
    end
    opts = opts or {}
    local bg = frame._grimoireBg
    if not bg then
        bg = CreateFrame("Frame", nil, frame, NS.GetBackdropTemplate())
        bg:EnableMouse(false)
        if bg.SetPropagateMouseClicks then
            bg:SetPropagateMouseClicks(true)
        end
        frame._grimoireBg = bg
    end

    local pad = opts.pad or 0
    local padL = opts.padL or pad
    local padR = opts.padR or pad
    local padT = opts.padT or pad
    local padB = opts.padB or pad
    bg:ClearAllPoints()
    bg:SetPoint("TOPLEFT", frame, "TOPLEFT", -padL, padT)
    bg:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", padR, -padB)
    if opts.strata then
        bg:SetFrameStrata(opts.strata)
    end
    local lvl = frame.GetFrameLevel and frame:GetFrameLevel() or 1
    bg:SetFrameLevel(math.max(0, lvl + (opts.levelOffset or -1)))

    if bg.SetBackdrop then
        local usesGothicEdge = (not opts.edgeFile) or (opts.edgeFile == NS.Media.GothicBorder)
        local edgeSz = opts.edgeSize or (usesGothicEdge and 18 or 1)
        if opts.edgeFile or opts.bgFile then
            bg:SetBackdrop({
                bgFile = opts.bgFile or NS.Media.GrimoireBg,
                edgeFile = opts.edgeFile or NS.Media.GothicBorder,
                edgeSize = edgeSz,
                insets = { left = opts.inset or 0, right = opts.inset or 0, top = opts.inset or 0, bottom = opts.inset or 0 },
            })
        else
            bg:SetBackdrop(NS.BuildBackdropSpec(edgeSz, opts.inset or 4))
        end
        bg:SetBackdropColor(NS.UnpackColor(opts.bg or NS.BgSlate, opts.bgAlpha))
        bg:SetBackdropBorderColor(NS.UnpackColor(opts.border or NS.BorderIron, opts.borderAlpha))

        -- Synchronized theme-tinted accent mask (inlay & corner gems) on GothicBorder frames
        if usesGothicEdge then
            local acc = bg._grimoireAccent
            if not acc then
                acc = CreateFrame("Frame", nil, bg, NS.GetBackdropTemplate())
                acc:EnableMouse(false)
                if acc.SetPropagateMouseClicks then
                    acc:SetPropagateMouseClicks(true)
                end
                bg._grimoireAccent = acc
            end
            acc:ClearAllPoints()
            acc:SetAllPoints(bg)
            acc:SetFrameLevel((bg.GetFrameLevel and bg:GetFrameLevel() or 0) + 1)
            if acc.SetBackdrop then
                acc:SetBackdrop({
                    edgeFile = NS.Media.GothicBorderAccent,
                    edgeSize = edgeSz,
                })
                acc:SetBackdropBorderColor(NS.UnpackColor(opts.accent or P.amethyst, opts.accentAlpha or 0.90))
            end
            acc:Show()
            if opts.animate and not acc._grimoireBreathe then
                acc._grimoireBreathe = NS.AttachBreathe(acc, acc, 0.40, 1.0, 2.6)
            end
        elseif bg._grimoireAccent then
            bg._grimoireAccent:Hide()
        end
    end

    if opts.headerLine then
        if not bg._grimoireRule then
            local rule = bg:CreateTexture(nil, "OVERLAY")
            rule:SetHeight(10)
            rule:SetPoint("LEFT", bg, "TOPLEFT", 12, opts.headerOffset or -26)
            rule:SetPoint("RIGHT", bg, "TOPRIGHT", -12, opts.headerOffset or -26)
            rule:SetTexture(NS.Media.Divider)
            rule:SetVertexColor(NS.UnpackColor(opts.headerColor or P.amethyst, 0.85))
            bg._grimoireRule = rule

            local crest = bg:CreateTexture(nil, "OVERLAY", nil, 1)
            crest:SetSize(72, 18)
            crest:SetPoint("CENTER", rule, "CENTER", 0, 0)
            crest:SetTexture(NS.Media.HeaderCrest)
            crest:SetVertexColor(NS.UnpackColor(opts.headerColor or P.amethyst, 0.92))
            bg._grimoireHeaderCrest = crest
            if opts.animate then
                NS.AttachBreathe(bg, crest, 0.45, 1.0, 2.4)
            end
        end
        bg._grimoireRule:Show()
        if bg._grimoireHeaderCrest then
            bg._grimoireHeaderCrest:Show()
        end
    end

    if opts.vignette and not bg._grimoireVignette then
        local vig = bg:CreateTexture(nil, "ARTWORK", nil, 0)
        vig:SetTexture(NS.Media.VignetteGlow)
        vig:SetBlendMode("ADD")
        vig:SetPoint("TOPLEFT", bg, "TOPLEFT", 6, -4)
        vig:SetPoint("TOPRIGHT", bg, "TOPRIGHT", -6, -4)
        vig:SetHeight(72)
        vig:SetVertexColor(NS.UnpackColor(opts.accent or P.amethyst, 0.09))
        bg._grimoireVignette = vig
    end

    return bg
end

---------------------------------------------------------------------------
-- GPU-Only Animations (zero OnUpdate cost, gated by `animations` module)
---------------------------------------------------------------------------

local function AddAlphaStep(ag, target, order, fromA, toA, dur, smoothing, startDelay)
    local a = ag:CreateAnimation("Alpha")
    a:SetTarget(target)
    a:SetOrder(order)
    if startDelay and startDelay > 0 then
        a:SetStartDelay(startDelay)
    end
    a:SetFromAlpha(fromA)
    a:SetToAlpha(toA)
    a:SetDuration(dur)
    a:SetSmoothing(smoothing or "IN_OUT")
    return a
end

-- GPU-only breathing curves differentiated per theme (zero OnUpdate cost).
function NS.AttachBreathe(owner, target, fromAlpha, toAlpha, duration, startDelay)
    if not NS.IsModuleEnabled("animations") or not NS.IsSafeObject(owner) or not NS.IsSafeObject(target) or not owner.CreateAnimationGroup then
        return nil
    end
    local ag = owner:CreateAnimationGroup()
    ag:SetLooping("REPEAT")
    local theme = NS.ActiveTheme
    local d = math.max(0.4, duration or 2.4)
    local lo = fromAlpha or 0.4
    local hi = toAlpha or 1.0
    if theme == "fel" then
        -- Unstable rapid fel surge
        local sd = d * 0.62
        AddAlphaStep(ag, target, 1, lo, hi, sd * 0.45, "OUT", startDelay)
        AddAlphaStep(ag, target, 2, hi, lo + (hi - lo) * 0.22, sd * 0.25, "IN")
        AddAlphaStep(ag, target, 3, lo + (hi - lo) * 0.22, hi, sd * 0.20, "OUT")
        AddAlphaStep(ag, target, 4, hi, lo, sd * 0.45, "IN")
    elseif theme == "ember" then
        -- Warm candle-like dual flicker
        local mid = lo + (hi - lo) * 0.58
        AddAlphaStep(ag, target, 1, lo, hi, 0.42, "OUT", startDelay)
        AddAlphaStep(ag, target, 2, hi, mid, 0.28, "IN_OUT")
        AddAlphaStep(ag, target, 3, mid, hi * 0.94, 0.34, "OUT")
        AddAlphaStep(ag, target, 4, hi * 0.94, lo, 0.85, "IN_OUT")
    elseif theme == "blood" then
        -- Double-beat heartbeat pulse + rest
        local dip = lo + (hi - lo) * 0.25
        AddAlphaStep(ag, target, 1, lo, hi, 0.16, "OUT", startDelay)
        AddAlphaStep(ag, target, 2, hi, dip, 0.18, "IN")
        AddAlphaStep(ag, target, 3, dip, hi * 0.88, 0.16, "OUT")
        AddAlphaStep(ag, target, 4, hi * 0.88, lo, 0.42, "IN")
        AddAlphaStep(ag, target, 5, lo, lo, 1.05, "NONE")
    else
        -- Shadow: slow hypnotic void breath
        local sd = d * 1.25
        AddAlphaStep(ag, target, 1, lo, hi, sd, "IN_OUT", startDelay)
        AddAlphaStep(ag, target, 2, hi, lo, sd, "IN_OUT")
    end
    ag:Play()
    return ag
end

---------------------------------------------------------------------------
-- Close Button, StatusBar, Tabs, Titles & Windows
---------------------------------------------------------------------------

function NS.SkinCloseButton(btn)
    if not NS.IsSafeObject(btn) or btn._grimoireClose then
        return
    end
    btn._grimoireClose = true

    for _, method in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture", "GetDisabledTexture" }) do
        local getter = btn[method]
        if type(getter) == "function" then
            local tex = getter(btn)
            if NS.IsSafeObject(tex) and tex.SetAlpha then
                tex:SetAlpha(0)
            end
        end
    end
    if btn.GetRegions then
        local regions = { btn:GetRegions() }
        for i = 1, #regions do
            local r = regions[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                r:SetAlpha(0)
            end
        end
    end

    local x = btn:CreateTexture(nil, "OVERLAY")
    x:SetSize(12, 12)
    x:SetPoint("CENTER")
    x:SetTexture(NS.Media.CloseBtn)
    if x.SetDesaturated then pcall(x.SetDesaturated, x, true) end
    x:SetVertexColor(NS.UnpackColor(P.silverEdge))
    btn._grimoireCloseTex = x

    if not btn._grimoirePlate then
        local plate = CreateFrame("Frame", nil, btn, NS.GetBackdropTemplate())
        plate:SetAllPoints(btn)
        plate:SetFrameLevel(math.max(0, (btn:GetFrameLevel() or 2) - 1))
        plate:EnableMouse(false)
        if plate.SetBackdrop then
            plate:SetBackdrop({ bgFile = NS.WHITE_TEX, edgeFile = NS.WHITE_TEX, edgeSize = 1 })
            plate:SetBackdropColor(NS.UnpackColor(P.closePlateBg))
            plate:SetBackdropBorderColor(NS.UnpackColor(P.silverEdge, 0.65))
        end
        btn._grimoirePlate = plate
    end

    btn:HookScript("OnEnter", function()
        x:SetVertexColor(NS.UnpackColor(P.crimson))
        if btn._grimoirePlate and btn._grimoirePlate.SetBackdropBorderColor then
            btn._grimoirePlate:SetBackdropBorderColor(NS.UnpackColor(P.crimson, 0.9))
        end
    end)
    btn:HookScript("OnLeave", function()
        x:SetVertexColor(NS.UnpackColor(P.silverEdge))
        if btn._grimoirePlate and btn._grimoirePlate.SetBackdropBorderColor then
            btn._grimoirePlate:SetBackdropBorderColor(NS.UnpackColor(P.silverEdge, 0.65))
        end
    end)
end

function NS.SkinStatusBar(bar, fallbackColor)
    if not NS.IsSafeObject(bar) or not bar.SetStatusBarTexture then
        return
    end
    local r, g, b, a = 1, 1, 1, 1
    if bar.GetStatusBarColor then
        local cr, cg, cb, ca = bar:GetStatusBarColor()
        if not NS.IsSecret(cr) and not NS.IsSecret(cg) and not NS.IsSecret(cb)
            and type(cr) == "number" and type(cg) == "number" and type(cb) == "number" then
            r, g, b, a = cr, cg, cb, (not NS.IsSecret(ca) and type(ca) == "number") and ca or 1
        end
    end
    bar:SetStatusBarTexture(NS.Media.StatusBar)
    if fallbackColor and r > 0.94 and g > 0.94 and b > 0.94 then
        r, g, b, a = NS.UnpackColor(fallbackColor)
    end
    if bar.SetStatusBarColor then
        bar:SetStatusBarColor(r, g, b, a)
    end
end

function NS.SkinTab(tab)
    if not NS.IsSafeObject(tab) or tab._grimoireTab then
        return
    end
    tab._grimoireTab = true

    local parts = {
        "Left", "Middle", "Right",
        "LeftDisabled", "MiddleDisabled", "RightDisabled",
        "LeftActive", "MiddleActive", "RightActive",
        "LeftHighlight", "MiddleHighlight", "RightHighlight",
    }
    for i = 1, #parts do
        local p = tab[parts[i]]
        if NS.IsSafeObject(p) then
            NS.DesaturateAndTint(p, P.ironTint)
        end
    end
    local name = tab.GetName and tab:GetName()
    if name then
        for i = 1, #parts do
            local p = _G[name .. parts[i]]
            if NS.IsSafeObject(p) then
                NS.DesaturateAndTint(p, P.ironTint)
            end
        end
    end

    local fs = tab.Text or (tab.GetFontString and tab:GetFontString())
    if NS.IsSafeObject(fs) and fs.SetTextColor then
        fs:SetTextColor(NS.UnpackColor(P.ashText))
        if fs.SetFont then
            local _, sz, fl = fs:GetFont()
            pcall(fs.SetFont, fs, NS.Media.Fonts.Body, sz or 12, fl or "")
        end
    end
end

function NS.SkinTitle(frame)
    if not NS.IsSafeObject(frame) then
        return
    end
    local title = (frame.TitleContainer and frame.TitleContainer.TitleText)
        or frame.TitleText
        or (frame.GetName and frame:GetName() and _G[frame:GetName() .. "TitleText"])
    if NS.IsSafeObject(title) and title.SetTextColor then
        title:SetTextColor(NS.UnpackColor(P.boneText))
        if title.SetFont then
            local _, sz, fl = title:GetFont()
            local safeSz = (not NS.IsSecret(sz) and type(sz) == "number") and math.max(15, sz) or 16
            pcall(title.SetFont, title, NS.Media.Fonts.Header, safeSz, fl or "")
        end
    end
end

function NS.SkinWindow(frame, opts)
    if not NS.IsSafeObject(frame) or frame._grimoireSkinned then
        return
    end
    frame._grimoireSkinned = true
    opts = opts or {}

    if frame.NineSlice then
        NS.MuteNineSlice(frame.NineSlice)
    else
        NS.MuteLegacyBorders(frame)
    end

    if NS.IsSafeObject(frame.Bg) then
        frame.Bg:SetAlpha(0)
    end
    if NS.IsSafeObject(frame.Background) then
        frame.Background:SetAlpha(0)
    end
    if NS.IsSafeObject(frame.TitleBg) then
        frame.TitleBg:SetAlpha(0)
    end
    if NS.IsSafeObject(frame.TopTileStreaks) then
        frame.TopTileStreaks:SetAlpha(0)
    end

    local name = frame.GetName and frame:GetName()
    if name then
        for _, suffix in ipairs({ "Bg", "TitleBg", "TopTileStreaks", "PortraitFrame", "TopBorder", "BotLeftCorner", "BotRightCorner", "TopLeftCorner", "TopRightCorner", "LeftBorder", "RightBorder", "BottomBorder" }) do
            local reg = _G[name .. suffix]
            if NS.IsSafeObject(reg) and reg.SetAlpha then
                reg:SetAlpha(0)
            end
        end
    end

    if NS.IsSafeObject(frame.Inset) then
        if frame.Inset.NineSlice then
            NS.MuteNineSlice(frame.Inset.NineSlice)
        end
        if NS.IsSafeObject(frame.Inset.Bg) then
            frame.Inset.Bg:SetAlpha(0)
        end
        NS.ApplyGothicBackdrop(frame.Inset, {
            bgFile = NS.WHITE_TEX,
            edgeFile = NS.WHITE_TEX,
            bg = NS.PaneBg,
            border = NS.PaneEdge,
            edgeSize = 1,
            inset = 0,
            levelOffset = -1,
        })
    end

    NS.ApplyGothicBackdrop(frame, {
        bg = opts.bg or NS.BgSlate,
        border = opts.border or NS.BorderIron,
        bgFile = opts.bgFile,
        edgeFile = opts.edgeFile,
        edgeSize = opts.edgeSize or 14,
        inset = opts.inset or 4,
        pad = opts.pad or 0,
        padL = opts.padL,
        padR = opts.padR,
        padT = opts.padT,
        padB = opts.padB,
        headerLine = opts.headerLine ~= false,
        headerOffset = opts.headerOffset or -26,
        levelOffset = opts.levelOffset or -1,
        animate = opts.animate ~= false,
        vignette = opts.vignette ~= false,
    })

    -- Subtle GPU fade-in settle matching /grimoire popup (skip protected frames to stay taint-free)
    if NS.IsModuleEnabled("animations") and frame.CreateAnimationGroup and frame.HookScript and not frame._grimoireShowAnim then
        local isProt = frame.IsProtected and frame:IsProtected()
        local animTarget = (not isProt) and frame or frame._grimoireBg
        if NS.IsSafeObject(animTarget) then
            frame._grimoireShowAnim = true
            local showAg = frame:CreateAnimationGroup()
            local fade = showAg:CreateAnimation("Alpha")
            fade:SetTarget(animTarget)
            fade:SetFromAlpha(0)
            fade:SetToAlpha(1)
            fade:SetDuration(0.18)
            fade:SetSmoothing("OUT")
            frame:HookScript("OnShow", function()
                showAg:Stop()
                showAg:Play()
            end)
        end
    end

    NS.SkinTitle(frame)

    local close = frame.CloseButton or (name and _G[name .. "CloseButton"])
    if close then
        NS.SkinCloseButton(close)
    end

    -- Portrait ring tint if present
    local pc = frame.PortraitContainer
    if NS.IsSafeObject(pc) and NS.IsSafeObject(pc.portrait) and not pc._grimoireRing then
        local ring = pc:CreateTexture(nil, "OVERLAY", nil, 5)
        ring:SetTexture(NS.Media.UnitFrameRing)
        ring:SetPoint("CENTER", pc.portrait, "CENTER", 0, 0)
        local pw, ph = pc.portrait:GetSize()
        local rw, rh = (pw and pw > 10) and (pw * 1.24) or 74, (pw and pw > 10) and (ph * 1.24) or 74
        ring:SetSize(rw, rh)
        pc._grimoireRing = ring
        local gems = pc:CreateTexture(nil, "OVERLAY", nil, 6)
        gems:SetTexture(NS.Media.UnitFrameRingGems)
        gems:SetAllPoints(ring)
        gems:SetVertexColor(NS.UnpackColor(P.amethyst, 1.0))
        pc._grimoireRingGems = gems
        NS.AttachBreathe(pc, gems, 0.35, 1.0, 2.4)
    end

    -- Bottom/side tabs
    if frame.Tabs then
        for i = 1, #frame.Tabs do
            NS.SkinTab(frame.Tabs[i])
        end
    elseif name then
        for i = 1, 8 do
            local tab = _G[name .. "Tab" .. i]
            if tab then
                NS.SkinTab(tab)
            end
        end
    end
end

---------------------------------------------------------------------------
-- Taint-Safe Action / Bag / Aura Button Skin
-- NEVER alters attributes, size, anchors, Show/Hide, or SetScript.
---------------------------------------------------------------------------

NS._skinnedButtons = setmetatable({}, { __mode = "k" })

-- GothicBody.ttf lacks U+25CF ('●'), which WoW uses as RANGE_INDICATOR on unbound buttons.
function NS.FixHotKeyGlyph(hk)
    if not NS.IsSafeObject(hk) or not hk.GetText or not hk.SetText then
        return
    end
    local txt = hk:GetText()
    if NS.IsSecret(txt) or type(txt) ~= "string" then
        return
    end
    if txt == _G.RANGE_INDICATOR or txt == "●" then
        hk:SetText("•")
    end
end

function NS.SkinActionButton(btn, opts)
    if not NS.IsSafeObject(btn) or NS._skinnedButtons[btn] then
        return
    end
    opts = opts or {}

    local name = btn.GetName and btn:GetName()
    local icon = btn.icon or btn.Icon or (name and _G[name .. "Icon"])
    if NS.IsSafeObject(icon) and icon.SetTexCoord then
        pcall(icon.SetTexCoord, icon, 0.07, 0.93, 0.07, 0.93)
    end

    -- Mute gold stock borders without removing or replacing secure button textures
    local toMute = {
        btn.NormalTexture,
        btn.SlotBackground,
        btn.FloatingBG,
        btn.Border,
        btn.NewActionTexture,
        name and _G[name .. "NormalTexture"],
        name and _G[name .. "FloatingBG"],
        name and _G[name .. "Border"],
    }
    for i = 1, #toMute do
        local tex = toMute[i]
        if NS.IsSafeObject(tex) and tex.SetAlpha then
            tex:SetAlpha(0)
        end
    end
    if btn.GetNormalTexture then
        local nt = btn:GetNormalTexture()
        if NS.IsSafeObject(nt) and nt.SetAlpha then
            nt:SetAlpha(0)
        end
    end

    -- Recessed dark socket backing so empty slots never leave floating transparent holes
    if not slotBgs[btn] and btn.CreateTexture then
        local sbg = btn:CreateTexture(nil, "BACKGROUND", nil, -2)
        sbg:SetAllPoints(btn)
        sbg:SetColorTexture(NS.UnpackColor(P.slotBg))
        slotBgs[btn] = sbg
    end

    -- Non-interactive wrought-iron border overlay + theme accent mask
    local border = btn:CreateTexture(nil, "OVERLAY", nil, 2)
    border:SetTexture(NS.Media.ButtonFrame)
    border:SetAllPoints(btn)
    border:SetVertexColor(NS.UnpackColor(opts.borderColor or P.silverEdge))
    local accent = btn:CreateTexture(nil, "OVERLAY", nil, 3)
    accent:SetTexture(NS.Media.ButtonFrameAccent)
    accent:SetAllPoints(btn)
    accent:SetVertexColor(NS.UnpackColor(opts.accentColor or P.amethyst, 0.90))
    NS._skinnedButtons[btn] = border

    -- Theme-accent hover/active glow (desaturated first so Fel/Ember/Blood aren't tinted violet)
    if not opts.noGlow then
        if btn.SetHighlightTexture then
            btn:SetHighlightTexture(NS.Media.ButtonGlow)
            local ht = btn.GetHighlightTexture and btn:GetHighlightTexture()
            if NS.IsSafeObject(ht) then
                ht:SetAllPoints(btn)
                ht:SetBlendMode("ADD")
                if ht.SetDesaturated then pcall(ht.SetDesaturated, ht, true) end
                ht:SetVertexColor(NS.UnpackColor(P.amethyst, 0.85))
            end
        end
        if btn.SetCheckedTexture then
            btn:SetCheckedTexture(NS.Media.ButtonGlow)
            local ct = btn.GetCheckedTexture and btn:GetCheckedTexture()
            if NS.IsSafeObject(ct) then
                ct:SetAllPoints(btn)
                ct:SetBlendMode("ADD")
                if ct.SetDesaturated then pcall(ct.SetDesaturated, ct, true) end
                ct:SetVertexColor(NS.UnpackColor(P.amethyst, 0.95))
            end
        end
        if btn.SetPushedTexture then
            btn:SetPushedTexture(NS.Media.ButtonGlow)
            local pt = btn.GetPushedTexture and btn:GetPushedTexture()
            if NS.IsSafeObject(pt) then
                pt:SetAllPoints(btn)
                pt:SetBlendMode("ADD")
                if pt.SetDesaturated then pcall(pt.SetDesaturated, pt, true) end
                pt:SetVertexColor(NS.UnpackColor(P.rippleColor or P.amethyst, 1.0))
            end
        end
    end

    -- Clean gothic hotkey/count fonts
    local hk = btn.HotKey or (name and _G[name .. "HotKey"])
    if NS.IsSafeObject(hk) and hk.SetFont then
        pcall(hk.SetFont, hk, NS.Media.Fonts.Body, 11, "OUTLINE")
        if hk.SetTextColor then
            hk:SetTextColor(NS.UnpackColor(P.ashText))
        end
        NS.FixHotKeyGlyph(hk)
    end
    local cnt = btn.Count or (name and _G[name .. "Count"])
    if NS.IsSafeObject(cnt) and cnt.SetFont then
        pcall(cnt.SetFont, cnt, NS.Media.Fonts.Body, 12, "OUTLINE")
        if cnt.SetTextColor then
            cnt:SetTextColor(NS.UnpackColor(P.boneText))
        end
    end
end
