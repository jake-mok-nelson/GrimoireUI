local _, NS = ...
local P = NS.Palette

local BAR_PREFIXES = {
    "ActionButton",
    "MultiBarBottomLeftButton",
    "MultiBarBottomRightButton",
    "MultiBarRightButton",
    "MultiBarLeftButton",
    "MultiBar5Button",
    "MultiBar6Button",
    "MultiBar7Button",
}

local endCapSet = {}
local endCapNames = {}
local xpProtected = setmetatable({}, { __mode = "k" })
local xpBackings = setmetatable({}, { __mode = "k" })
local xpHooked = setmetatable({}, { __mode = "k" })
local bottomPlinth
local upperTrays = {}

local function SafeMeasure(obj, method)
    if not NS.IsSafeObject(obj) or type(obj[method]) ~= "function" then
        return nil
    end
    local ok, val = pcall(obj[method], obj)
    if not ok or NS.IsSecret(val) or type(val) ~= "number" then
        return nil
    end
    return val
end

local function SyncEndCapOverlay(tex)
    if not NS.IsSafeObject(tex) then
        return
    end
    tex._grimoireLock = true
    tex:SetAlpha(0)
    tex._grimoireLock = false
    local cap = tex._grimoireCap
    if NS.IsSafeObject(cap) then
        local show = NS.IsModuleEnabled("endCaps") and NS.SafeIsShown(tex, true)
        cap:SetShown(show)
    end
end

local function LockEndCapTexture(tex)
    for _, method in ipairs({ "SetAlpha", "SetAtlas", "SetTexture", "Show", "Hide" }) do
        if type(tex[method]) == "function" then
            hooksecurefunc(tex, method, function(self)
                if self._grimoireLock then
                    return
                end
                SyncEndCapOverlay(self)
            end)
        end
    end
end

local function ApplyEndCap(tex, isRight, show)
    if not NS.IsSafeObject(tex) then
        return
    end
    local parent = tex.GetParent and tex:GetParent()
    if not NS.IsSafeObject(parent) then
        return
    end

    local cap = tex._grimoireCap
    if not cap then
        cap = parent:CreateTexture(nil, "OVERLAY", nil, 4)
        cap:SetTexture(NS.Media.EndCapLeft)
        cap:SetTexCoord(isRight and 1 or 0, isRight and 0 or 1, 0, 1)
        cap:SetVertexColor(1, 1, 1, 1)
        local h = SafeMeasure(tex, "GetHeight")
        local size = (h and h > 40)
            and math.max(118, math.min(144, math.floor(h * 1.32)))
            or 128
        cap:SetSize(size, size)
        cap:SetPoint("BOTTOM", tex, "BOTTOM", isRight and -22 or 22, -2)
        tex._grimoireCap = cap
        endCapSet[cap] = true -- prevent TintFrameRegions / scanners from tinting our gargoyle

        local eyes = parent:CreateTexture(nil, "OVERLAY", nil, 5)
        eyes:SetTexture(NS.Media.EndCapEyes)
        eyes:SetAllPoints(cap)
        eyes:SetTexCoord(isRight and 1 or 0, isRight and 0 or 1, 0, 1)
        eyes:SetBlendMode("ADD")
        eyes:SetVertexColor(NS.UnpackColor(P.amethyst, 0.95))
        tex._grimoireCapEyes = eyes
        endCapSet[eyes] = true
        NS.AttachBreathe(parent, eyes, 0.35, 1.0, 2.2)
    end
    cap:SetTexture(NS.Media.EndCapLeft)
    cap:SetTexCoord(isRight and 1 or 0, isRight and 0 or 1, 0, 1)
    cap:SetVertexColor(1, 1, 1, 1)
    local eyes = tex._grimoireCapEyes
    if eyes then
        eyes:SetTexCoord(isRight and 1 or 0, isRight and 0 or 1, 0, 1)
        eyes:SetVertexColor(NS.UnpackColor(P.amethyst, 0.95))
    end

    if not endCapSet[tex] then
        endCapSet[tex] = true
        local tname = (tex.GetAtlas and tex:GetAtlas()) or (tex.GetName and tex:GetName()) or "<unnamed>"
        endCapNames[#endCapNames + 1] = tostring(tname)
        -- Mute Blizzard's atlas-backed gold gryphons permanently while syncing our overlay visibility
        LockEndCapTexture(tex)
    end

    tex._grimoireLock = true
    tex:SetAlpha(0)
    tex._grimoireLock = false
    local capShown = show and NS.SafeIsShown(tex, true)
    cap:SetShown(capShown)
    if eyes then
        eyes:SetShown(capShown)
    end
end

local function CollectActionButtonParents()
    local parents = {}
    local seen = {}
    local btn = _G.ActionButton1
    local cur = NS.IsSafeObject(btn) and btn.GetParent and btn:GetParent()
    local hops = 0
    while NS.IsSafeObject(cur) and cur ~= _G.UIParent and hops < 3 do
        if not seen[cur] then
            seen[cur] = true
            parents[#parents + 1] = cur
        end
        cur = cur.GetParent and cur:GetParent()
        hops = hops + 1
    end
    return parents
end

local function SkinEndCaps()
    local show = NS.IsModuleEnabled("endCaps")
    -- String-name iteration avoids Lua ipairs nil-hole truncation
    for _, barName in ipairs({ "MainActionBar", "MainMenuBar", "MainMenuBarArtFrame" }) do
        local bar = _G[barName]
        if NS.IsSafeObject(bar) then
            if NS.IsSafeObject(bar.EndCaps) then
                ApplyEndCap(bar.EndCaps.LeftEndCap, false, show)
                ApplyEndCap(bar.EndCaps.RightEndCap, true, show)
            end
            ApplyEndCap(bar.LeftEndCap, false, show)
            ApplyEndCap(bar.RightEndCap, true, show)
        end
    end
    -- Dynamic discovery via ActionButton1 parent chain
    local dynParents = CollectActionButtonParents()
    for i = 1, #dynParents do
        local bar = dynParents[i]
        if NS.IsSafeObject(bar.EndCaps) then
            ApplyEndCap(bar.EndCaps.LeftEndCap, false, show)
            ApplyEndCap(bar.EndCaps.RightEndCap, true, show)
        end
        ApplyEndCap(bar.LeftEndCap, false, show)
        ApplyEndCap(bar.RightEndCap, true, show)
    end
    -- Classic fallbacks
    ApplyEndCap(_G.MainMenuBarLeftEndCap, false, show)
    ApplyEndCap(_G.MainMenuBarRightEndCap, true, show)
end

local function TintFrameRegions(frame, color, skipSet)
    if not NS.IsSafeObject(frame) or not frame.GetRegions then
        return
    end
    local regs = { frame:GetRegions() }
    for i = 1, #regs do
        local r = regs[i]
        if NS.IsSafeObject(r) and not (skipSet and skipSet[r]) and not xpProtected[r] and r.GetObjectType and r:GetObjectType() == "Texture" then
            NS.DesaturateAndTint(r, color)
        end
    end
end

local function SkinMicroButtonChrome(btn)
    if not NS.IsSafeObject(btn) then
        return
    end
    for _, field in ipairs({ "Background", "PushedBackground", "FlashContent", "Border" }) do
        local tex = btn[field]
        if NS.IsSafeObject(tex) then
            NS.DesaturateAndTint(tex, P.ironTint)
        end
    end
    local name = btn.GetName and btn:GetName()
    if name then
        for _, suffix in ipairs({ "Background", "Border" }) do
            local tex = _G[name .. suffix]
            if NS.IsSafeObject(tex) then
                NS.DesaturateAndTint(tex, P.ironTint)
            end
        end
    end
    -- Keep micro menu glyphs crisp bone/silver instead of crushing them to dark iron
    local iconStates = {
        { method = "GetNormalTexture",   field = "NormalTexture",   color = P.boneText },
        { method = "GetPushedTexture",   field = "PushedTexture",   color = P.ashText },
        { method = "GetDisabledTexture", field = "DisabledTexture", color = P.smokeText },
    }
    for i = 1, #iconStates do
        local s = iconStates[i]
        local tex = (type(btn[s.method]) == "function" and btn[s.method](btn)) or btn[s.field]
        if NS.IsSafeObject(tex) then
            NS.DesaturateAndTint(tex, s.color)
        end
    end
    for _, field in ipairs({ "Icon", "icon", "Portrait", "TabardBackground", "TabardEmblem" }) do
        local tex = btn[field]
        if NS.IsSafeObject(tex) then
            NS.DesaturateAndTint(tex, P.boneText)
        end
    end
    if name == "CharacterMicroButton" and NS.IsSafeObject(_G.MicroButtonPortrait) then
        NS.DesaturateAndTint(_G.MicroButtonPortrait, P.boneText)
    end
end

local SKIP_PREFIXES = {
    "ActionButton",
    "MultiBar",
    "PetActionButton",
    "StanceButton",
    "CharacterBag",
    "MainMenuBarBackpackButton",
    "KeyRingButton",
}

local function ShouldSkipArtChild(frame)
    if not NS.IsSafeObject(frame) then
        return true
    end
    local otype = frame.GetObjectType and frame:GetObjectType()
    if otype == "StatusBar" then
        return true
    end
    local name = frame.GetName and frame:GetName()
    if type(name) == "string" and not NS.IsSecret(name) then
        if name == "MicroMenu" or name:sub(-11) == "MicroButton" or name == "ExhaustionTick" then
            return true
        end
        for i = 1, #SKIP_PREFIXES do
            if name:sub(1, #SKIP_PREFIXES[i]) == SKIP_PREFIXES[i] then
                return true
            end
        end
    end
    return false
end

local function ScanBarArtTree(root, depth)
    if not NS.IsSafeObject(root) or (depth or 0) > 6 or ShouldSkipArtChild(root) then
        return
    end
    local showCaps = NS.IsModuleEnabled("endCaps")
    local midX = (_G.UIParent and _G.UIParent.GetWidth and _G.UIParent:GetWidth() or 1920) * 0.5
    local rootName = NS.SafeString(root.GetName and root:GetName())
    if root.GetRegions then
        local regs = { root:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" and not endCapSet[r] and not xpProtected[r] then
                local atlas = NS.SafeString(r.GetAtlas and r:GetAtlas())
                local rname = NS.SafeString(r.GetName and r:GetName())
                local rawTex = r.GetTexture and r:GetTexture()
                local tex = NS.SafeString(rawTex)
                local combined = (atlas .. " " .. rname .. " " .. tex .. " " .. rootName):lower()
                local isCapKey = (root.LeftEndCap == r) or (root.RightEndCap == r)
                if isCapKey or NS.IsEndCapTextureMatch(atlas, rname, rawTex, rootName) then
                    local isRight = (root.RightEndCap == r) or combined:find("right", 1, true)
                    local isLeft = (root.LeftEndCap == r) or combined:find("left", 1, true)
                    if not isRight and not isLeft then
                        local cx = SafeMeasure(r, "GetCenter")
                        isRight = (cx and cx > midX) or false
                    end
                    ApplyEndCap(r, isRight, showCaps)
                else
                    NS.DesaturateAndTint(r, P.ironTint)
                end
            end
        end
    end
    if root.GetChildren then
        local kids = { root:GetChildren() }
        for i = 1, #kids do
            ScanBarArtTree(kids[i], (depth or 0) + 1)
        end
    end
end

local EXCLUDE_SIBLING_PATTERNS = {
    "chatframe", "generaldockmanager", "playerframe", "targetframe", "petframe",
    "focusframe", "nameplate", "grimoireui", "questie", "levelmate", "polestar", "warlockkit",
    "mobspotter", "lightdamage", "whispermessenger", "gearquest", "atlasloot",
    "auctionator", "rxp", "tomtom", "wardrobe", "threatwall", "opulent",
}

local function IsExcludedSibling(nameLower)
    for i = 1, #EXCLUDE_SIBLING_PATTERNS do
        if nameLower:find(EXCLUDE_SIBLING_PATTERNS[i], 1, true) then
            return true
        end
    end
    return false
end

local function ScanAllFramesForEndCaps()
    if (InCombatLockdown and InCombatLockdown()) or type(EnumerateFrames) ~= "function" then
        return
    end
    local showCaps = NS.IsModuleEnabled("endCaps")
    local midX = (SafeMeasure(_G.UIParent, "GetWidth") or 1920) * 0.5
    local discoveredParents = {}

    local f = EnumerateFrames()
    while f do
        if NS.IsSafeObject(f) and not ShouldSkipArtChild(f) then
            local fname = NS.SafeString(f.GetName and f:GetName())
            if not IsExcludedSibling(fname:lower()) and f.GetRegions then
                local regs = { f:GetRegions() }
                for i = 1, #regs do
                    local r = regs[i]
                    if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" and not endCapSet[r] and not xpProtected[r] then
                        local atlas = NS.SafeString(r.GetAtlas and r:GetAtlas())
                        local rname = NS.SafeString(r.GetName and r:GetName())
                        local rawTex = r.GetTexture and r:GetTexture()
                        local isCapKey = (f.LeftEndCap == r) or (f.RightEndCap == r)
                        local matchedSide = nil

                        if isCapKey or NS.IsEndCapTextureMatch(atlas, rname, rawTex, fname) then
                            local combined = (atlas .. " " .. rname .. " " .. NS.SafeString(rawTex) .. " " .. fname):lower()
                            local isRight = (f.RightEndCap == r) or combined:find("right", 1, true)
                            local isLeft = (f.LeftEndCap == r) or combined:find("left", 1, true)
                            if not isRight and not isLeft then
                                local cx = SafeMeasure(r, "GetCenter")
                                isRight = (cx and cx > midX) or false
                            end
                            matchedSide = isRight and "right" or "left"
                        end

                        if matchedSide then
                            ApplyEndCap(r, matchedSide == "right", showCaps)
                            discoveredParents[f] = true
                        end
                    end
                end
            end
        end
        f = EnumerateFrames(f)
    end

    for pf in pairs(discoveredParents) do
        TintFrameRegions(pf, P.ironTint, endCapSet)
    end
end

local function ScanBottomUIParentSiblings()
    local up = _G.UIParent
    if not NS.IsSafeObject(up) or not up.GetChildren then
        return
    end
    local kids = { up:GetChildren() }
    for i = 1, #kids do
        local f = kids[i]
        if NS.SafeIsShown(f, false) then
            local nm = NS.SafeString(f.GetName and f:GetName()):lower()
            if not IsExcludedSibling(nm) then
                local nameMatch = nm:find("actionbar", 1, true) or nm:find("mainmenu", 1, true)
                    or nm:find("endcap", 1, true) or nm:find("micro", 1, true)
                    or nm:find("bagsbar", 1, true) or nm:find("statustracking", 1, true)
                    or nm:find("expbar", 1, true) or nm:find("reputation", 1, true)
                    or nm:find("hud", 1, true) or nm:find("classic", 1, true)
                local b = SafeMeasure(f, "GetBottom")
                local t = SafeMeasure(f, "GetTop")
                local geomMatch = b and t and b <= 140 and t <= 260
                if nameMatch or geomMatch then
                    ScanBarArtTree(f, 0)
                end
            end
        end
    end
end

local function SkinBarChrome()
    local bar = _G.MainActionBar
    if NS.IsSafeObject(bar) then
        if NS.IsSafeObject(bar.BorderArt) then
            NS.DesaturateAndTint(bar.BorderArt, P.ironTint)
        end
        if NS.IsSafeObject(bar.ActionBarPageNumber) and bar.ActionBarPageNumber.Text then
            bar.ActionBarPageNumber.Text:SetTextColor(NS.UnpackColor(P.boneText))
        end
    end

    -- Unified Shadowlands / Forever bar frames (skip EndCaps so gargoyles stay full-color)
    local artBg = _G.MainMenuBarArtFrameBackground
    if NS.IsSafeObject(artBg) then
        TintFrameRegions(artBg, P.ironTint, endCapSet)
        if NS.IsSafeObject(artBg.BackgroundLarge) then
            NS.DesaturateAndTint(artBg.BackgroundLarge, P.ironTint)
        end
        if NS.IsSafeObject(artBg.BackgroundSmall) then
            NS.DesaturateAndTint(artBg.BackgroundSmall, P.ironTint)
        end
    end
    TintFrameRegions(_G.MainMenuBarArtFrame, P.ironTint, endCapSet)
    TintFrameRegions(_G.MainMenuBar, P.ironTint, endCapSet)

    local mbBar = _G.MicroButtonAndBagsBar
    if NS.IsSafeObject(mbBar) then
        TintFrameRegions(mbBar, P.ironTint, endCapSet)
        if NS.IsSafeObject(mbBar.MicroBagBar) then
            NS.DesaturateAndTint(mbBar.MicroBagBar, P.ironTint)
        end
    end

    -- Classic fallback textures
    for _, name in ipairs({
        "MainMenuBarTexture0", "MainMenuBarTexture1", "MainMenuBarTexture2", "MainMenuBarTexture3",
        "MainMenuMaxLevelBar0", "MainMenuMaxLevelBar1", "MainMenuMaxLevelBar2", "MainMenuMaxLevelBar3",
        "MainMenuBarTextureExtender", "MainMenuBarOverlayFrame",
        "SlidingActionBarTexture0", "SlidingActionBarTexture1",
        "StanceBarLeft", "StanceBarMiddle", "StanceBarRight",
        "PossessBackground1", "PossessBackground2",
    }) do
        local tex = _G[name]
        if NS.IsSafeObject(tex) and not endCapSet[tex] then
            NS.DesaturateAndTint(tex, P.ironTint)
        end
    end

    -- Page arrows & page number
    for _, arrowName in ipairs({ "ActionBarUpButton", "ActionBarDownButton" }) do
        local ab = _G[arrowName]
        if NS.IsSafeObject(ab) then
            for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
                if type(ab[m]) == "function" then
                    NS.DesaturateAndTint(ab[m](ab), P.silverEdge)
                end
            end
        end
    end
    if NS.IsSafeObject(_G.MainMenuBarPageNumber) and _G.MainMenuBarPageNumber.SetTextColor then
        _G.MainMenuBarPageNumber:SetTextColor(NS.UnpackColor(P.boneText))
    end

    -- XP / Reputation StatusTrackingBarManager (12.0) & Classic fallbacks
    local function ProtectAndStyleXPContainer(c)
        if not NS.IsSafeObject(c) then
            return
        end
        if NS.IsSafeObject(c.BarFrameTexture) then
            xpProtected[c.BarFrameTexture] = true
            NS.DesaturateAndTint(c.BarFrameTexture, P.silverEdge)
        end
        local bars = type(c.bars) == "table" and c.bars or nil
        if bars then
            for _, sb in ipairs(bars) do
                if NS.IsSafeObject(sb) then
                    local sbar = sb.StatusBar
                    if NS.IsSafeObject(sbar) then
                        NS.SkinStatusBar(sbar, P.xpFill)
                        if not xpBackings[sbar] and sbar.CreateTexture then
                            local bg = sbar:CreateTexture(nil, "BACKGROUND", nil, -2)
                            bg:SetAllPoints(sbar)
                            bg:SetColorTexture(NS.UnpackColor(P.slotBg, 0.88))
                            xpBackings[sbar] = bg
                        end
                    end
                    local fill = sb.ExhaustionLevelFillBar
                    if NS.IsSafeObject(fill) then
                        xpProtected[fill] = true
                        local ot = fill.GetObjectType and fill:GetObjectType()
                        if ot == "StatusBar" then
                            NS.SkinStatusBar(fill, P.xpRested)
                        else
                            NS.DesaturateAndTint(fill, P.xpRested)
                        end
                    end
                    local tick = sb.ExhaustionTick
                    if NS.IsSafeObject(tick) then
                        xpProtected[tick] = true
                        for _, m in ipairs({ "GetNormalTexture", "GetHighlightTexture" }) do
                            if type(tick[m]) == "function" then
                                local tt = tick[m](tick)
                                if NS.IsSafeObject(tt) then
                                    xpProtected[tt] = true
                                    NS.DesaturateAndTint(tt, P.boneText)
                                end
                            end
                        end
                    end
                    if NS.IsSafeObject(sb.OverlayFrame) and NS.IsSafeObject(sb.OverlayFrame.Text) then
                        local fs = sb.OverlayFrame.Text
                        if fs.SetTextColor then
                            fs:SetTextColor(NS.UnpackColor(P.boneText))
                        end
                        if fs.SetFont then
                            pcall(fs.SetFont, fs, NS.Media.Fonts.Body, 11, "OUTLINE")
                        end
                    end
                    if not xpHooked[sb] and type(sb.Update) == "function" then
                        xpHooked[sb] = true
                        NS.SafeHook(sb, "Update", function()
                            ProtectAndStyleXPContainer(c)
                        end)
                    end
                end
            end
        end
        TintFrameRegions(c, P.silverEdge, endCapSet)
    end

    local function SkinXPAndRepBars()
        local stm = _G.StatusTrackingBarManager
        if NS.IsSafeObject(stm) and type(stm.barContainers) == "table" then
            for i = 1, #stm.barContainers do
                ProtectAndStyleXPContainer(stm.barContainers[i])
            end
        end
        for _, containerName in ipairs({ "MainStatusTrackingBarContainer", "SecondaryStatusTrackingBarContainer" }) do
            ProtectAndStyleXPContainer(_G[containerName])
        end
        local expBar = _G.MainMenuExpBar
        if NS.IsSafeObject(expBar) then
            NS.SkinStatusBar(expBar, P.xpFill)
            if not xpBackings[expBar] and expBar.CreateTexture then
                local bg = expBar:CreateTexture(nil, "BACKGROUND", nil, -2)
                bg:SetAllPoints(expBar)
                bg:SetColorTexture(NS.UnpackColor(P.slotBg, 0.88))
                xpBackings[expBar] = bg
            end
        end
        if NS.IsSafeObject(_G.ExhaustionLevelFillBar) then
            xpProtected[_G.ExhaustionLevelFillBar] = true
            NS.DesaturateAndTint(_G.ExhaustionLevelFillBar, P.xpRested)
        end
        if NS.IsSafeObject(_G.ExhaustionTick) then
            xpProtected[_G.ExhaustionTick] = true
            for _, m in ipairs({ "GetNormalTexture", "GetHighlightTexture" }) do
                if type(_G.ExhaustionTick[m]) == "function" then
                    local tt = _G.ExhaustionTick[m](_G.ExhaustionTick)
                    if NS.IsSafeObject(tt) then
                        xpProtected[tt] = true
                        NS.DesaturateAndTint(tt, P.boneText)
                    end
                end
            end
        end
        if _G.ReputationWatchBar and _G.ReputationWatchBar.StatusBar then
            NS.SkinStatusBar(_G.ReputationWatchBar.StatusBar, P.healthGreen)
        end
    end

    SkinXPAndRepBars()
    local stmRef = _G.StatusTrackingBarManager
    if NS.IsSafeObject(stmRef) and not xpHooked[stmRef] then
        xpHooked[stmRef] = true
        NS.SafeHook(stmRef, "UpdateBarsShown", SkinXPAndRepBars)
    end

    -- Walk Forever/12.0 action bar chrome trees to catch atlas-named end-caps & borders
    -- String-name iteration avoids Lua ipairs nil-hole truncation
    for _, rootName in ipairs({
        "MainMenuBar",
        "MainActionBar",
        "MainMenuBarArtFrame",
        "MainMenuBarArtFrameBackground",
        "MicroButtonAndBagsBar",
        "MicroMenuContainer",
        "StatusTrackingBarManager",
    }) do
        ScanBarArtTree(_G[rootName], 0)
    end
    local dynParents = CollectActionButtonParents()
    for i = 1, #dynParents do
        ScanBarArtTree(dynParents[i], 0)
    end
    ScanBottomUIParentSiblings()
    ScanAllFramesForEndCaps()

    -- Classic bag slots
    for _, bagName in ipairs({
        "MainMenuBarBackpackButton",
        "CharacterBag0Slot", "CharacterBag1Slot", "CharacterBag2Slot", "CharacterBag3Slot",
        "KeyRingButton",
    }) do
        local b = _G[bagName]
        if NS.IsSafeObject(b) then
            NS.SkinActionButton(b, { noGlow = true })
        end
    end

    -- MicroMenu & BagsBar border tinting (leave click targets untouched)
    local micro = _G.MicroMenu
    if NS.IsSafeObject(micro) and micro.GetChildren then
        local kids = { micro:GetChildren() }
        for i = 1, #kids do
            SkinMicroButtonChrome(kids[i])
        end
    end
    local microNames = _G.MICRO_BUTTONS or {
        "CharacterMicroButton", "SpellbookMicroButton", "TalentMicroButton",
        "QuestLogMicroButton", "SocialsMicroButton", "LFGMicroButton",
        "MainMenuMicroButton", "HelpMicroButton", "GuildMicroButton",
        "CollectionsMicroButton", "EJMicroButton", "StoreMicroButton",
        "AchievementMicroButton",
    }
    if type(microNames) == "table" then
        for i = 1, #microNames do
            SkinMicroButtonChrome(_G[microNames[i]])
        end
    end

    local bagsBar = _G.BagsBar
    if NS.IsSafeObject(bagsBar) then
        TintFrameRegions(bagsBar, P.ironTint, endCapSet)
        if bagsBar.GetChildren then
            local kids = { bagsBar:GetChildren() }
            for i = 1, #kids do
                local b = kids[i]
                if NS.IsSafeObject(b) and b.GetObjectType and b:GetObjectType() == "CheckButton" then
                    NS.SkinActionButton(b, { noGlow = true })
                    if b.GetRegions then
                        local regs = { b:GetRegions() }
                        for r = 1, #regs do
                            local tex = regs[r]
                            if NS.IsSafeObject(tex) and tex.GetObjectType and tex:GetObjectType() == "Texture" then
                                local layer = tex.GetDrawLayer and tex:GetDrawLayer()
                                if layer == "BACKGROUND" or layer == "BORDER" then
                                    NS.DesaturateAndTint(tex, P.ironTint)
                                end
                            end
                        end
                    end
                elseif NS.IsSafeObject(b) and b.SlotBackground then
                    NS.DesaturateAndTint(b.SlotBackground, P.ironTint)
                end
            end
        end
    end
    -- Desaturate any remaining warm bronze frame textures on MicroMenuContainer / MicroMenu
    for _, nm in ipairs({ "MicroMenuContainer", "MicroMenu", "MicroButtonAndBagsBar" }) do
        local f = _G[nm]
        if NS.IsSafeObject(f) then
            TintFrameRegions(f, P.ironTint, endCapSet)
        end
    end
end

local function CreateGothicRailFrame(name)
    local f = CreateFrame("Frame", name, _G.UIParent, NS.GetBackdropTemplate())
    f:SetFrameStrata("BACKGROUND")
    f:SetFrameLevel(1)
    f:EnableMouse(false)
    if f.SetBackdrop then
        f:SetBackdrop({ bgFile = NS.WHITE_TEX, edgeFile = NS.WHITE_TEX, edgeSize = 1 })
        f:SetBackdropColor(NS.UnpackColor(P.plinthBg))
        f:SetBackdropBorderColor(NS.UnpackColor(P.plinthEdge))
    end
    return f
end

local function BuildBottomBarPlinth()
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    if not bottomPlinth then
        bottomPlinth = CreateGothicRailFrame("GrimoireUIBottomPlinth")
        local topAccent = bottomPlinth:CreateTexture(nil, "OVERLAY", nil, 2)
        topAccent:SetHeight(1)
        topAccent:SetPoint("TOPLEFT", bottomPlinth, "TOPLEFT", 1, -1)
        topAccent:SetPoint("TOPRIGHT", bottomPlinth, "TOPRIGHT", -1, -1)
        topAccent:SetColorTexture(NS.UnpackColor(P.voidViolet, 0.85))

        -- Subtle ambient energy strip along the top edge (GPU-only, gated by `animations`)
        local stripClip = CreateFrame("Frame", nil, bottomPlinth)
        stripClip:SetHeight(2)
        stripClip:SetPoint("TOPLEFT", bottomPlinth, "TOPLEFT", 1, -1)
        stripClip:SetPoint("TOPRIGHT", bottomPlinth, "TOPRIGHT", -1, -1)
        if stripClip.SetClipsChildren then
            stripClip:SetClipsChildren(true)
        end
        local energy = stripClip:CreateTexture(nil, "OVERLAY", nil, 3)
        energy:SetTexture(NS.Media.CastBarEnergy)
        energy:SetHorizTile(true)
        energy:SetBlendMode("ADD")
        energy:SetVertexColor(NS.UnpackColor(P.amethyst, 0.38))
        energy:SetPoint("TOPLEFT", stripClip, "TOPLEFT", 0, 0)
        energy:SetHeight(2)
        energy:SetWidth(1280)
        if NS.IsModuleEnabled("animations") and stripClip.CreateAnimationGroup then
            local sag = stripClip:CreateAnimationGroup()
            sag:SetLooping("REPEAT")
            local mv = sag:CreateAnimation("Translation")
            mv:SetTarget(energy)
            mv:SetOffset(-256, 0)
            mv:SetDuration(6.5)
            sag:Play()
            NS.AttachBreathe(stripClip, energy, 0.22, 0.45, 3.0)
        end
        bottomPlinth._grimoireEnergy = energy
    end

    local anchors = {
        _G.ActionBarUpButton,
        _G.ActionButton1,
        _G.ActionButton12,
        _G.MicroMenuContainer,
        _G.MicroMenu,
        _G.BagsBar,
    }
    local minL, maxR, minB, maxT
    for i = 1, #anchors do
        local obj = anchors[i]
        if NS.SafeIsShown(obj, false) then
            local l = SafeMeasure(obj, "GetLeft")
            local r = SafeMeasure(obj, "GetRight")
            local b = SafeMeasure(obj, "GetBottom")
            local t = SafeMeasure(obj, "GetTop")
            if l and r and b and t and b < 140 then
                if not minL or l < minL then minL = l end
                if not maxR or r > maxR then maxR = r end
                if not minB or b < minB then minB = b end
                if not maxT or t > maxT then maxT = t end
            end
        end
    end
    if minL and maxR and minB and maxT and maxR > minL then
        bottomPlinth:ClearAllPoints()
        bottomPlinth:SetPoint("BOTTOMLEFT", _G.UIParent, "BOTTOMLEFT", minL - 6, math.max(0, minB - 4))
        bottomPlinth:SetSize((maxR - minL) + 12, (maxT - minB) + 8)
        bottomPlinth:Show()
    else
        bottomPlinth:Hide()
    end
end

local UPPER_BAR_PREFIXES = {
    "MultiBarBottomLeftButton",
    "MultiBarBottomRightButton",
    "MultiBar5Button",
    "MultiBar6Button",
    "MultiBar7Button",
}

local function BuildUpperBarTrays()
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    local enabled = NS.IsModuleEnabled("upperBarTray")
    for p = 1, #UPPER_BAR_PREFIXES do
        local prefix = UPPER_BAR_PREFIXES[p]
        local tray = upperTrays[prefix]
        if not enabled then
            if tray then tray:Hide() end
        else
            local minL, maxR, minB, maxT
            local count = 0
            for i = 1, 12 do
                local btn = _G[prefix .. i]
                if NS.SafeIsShown(btn, false) then
                    local l = SafeMeasure(btn, "GetLeft")
                    local r = SafeMeasure(btn, "GetRight")
                    local b = SafeMeasure(btn, "GetBottom")
                    local t = SafeMeasure(btn, "GetTop")
                    if l and r and b and t then
                        count = count + 1
                        if not minL or l < minL then minL = l end
                        if not maxR or r > maxR then maxR = r end
                        if not minB or b < minB then minB = b end
                        if not maxT or t > maxT then maxT = t end
                    end
                end
            end
            -- Draw a subtle connecting tray only for horizontal stacked bars near the bottom
            if count >= 2 and minL and maxR and minB and maxT and (maxR - minL) > (maxT - minB) and minB < 260 then
                if not tray then
                    tray = CreateGothicRailFrame(nil)
                    if tray.SetBackdropColor then
                        tray:SetBackdropColor(NS.UnpackColor(P.trayBg))
                        tray:SetBackdropBorderColor(NS.UnpackColor(P.plinthEdge, 0.55))
                    end
                    upperTrays[prefix] = tray
                end
                tray:ClearAllPoints()
                tray:SetPoint("BOTTOMLEFT", _G.UIParent, "BOTTOMLEFT", minL - 4, minB - 3)
                tray:SetSize((maxR - minL) + 8, (maxT - minB) + 6)
                tray:Show()
            elseif tray then
                tray:Hide()
            end
        end
    end
end

local function SkinAllButtons()
    for p = 1, #BAR_PREFIXES do
        local prefix = BAR_PREFIXES[p]
        for i = 1, 12 do
            local btn = _G[prefix .. i]
            if btn then
                NS.SkinActionButton(btn)
            end
        end
    end
    for i = 1, 10 do
        local pet = _G["PetActionButton" .. i]
        if pet then
            NS.SkinActionButton(pet)
        end
        local st = _G["StanceButton" .. i]
        if st then
            NS.SkinActionButton(st)
        end
    end
end

local function ReapplyEndCapsDeferred()
    NS:RunOutOfCombat("actionBarEndCaps", function()
        SkinEndCaps()
        SkinBarChrome()
        BuildBottomBarPlinth()
        BuildUpperBarTrays()
    end)
end

function NS.DumpActionBarDebug()
    local chain = {}
    local dynParents = CollectActionButtonParents()
    for i = 1, #dynParents do
        local p = dynParents[i]
        chain[#chain + 1] = tostring((p.GetName and p:GetName()) or "<unnamed>")
    end
    local caps = #endCapNames > 0 and table.concat(endCapNames, ", ") or "<none>"

    local bottomSibs = {}
    if _G.UIParent and _G.UIParent.GetChildren then
        local kids = { _G.UIParent:GetChildren() }
        for i = 1, #kids do
            local f = kids[i]
            if NS.SafeIsShown(f, false) then
                local b = SafeMeasure(f, "GetBottom")
                local t = SafeMeasure(f, "GetTop")
                if b and t and b < 160 and t < 260 then
                    local nm = NS.SafeString(f.GetName and f:GetName())
                    if nm == "" then nm = "<unnamed>" end
                    if not IsExcludedSibling(nm:lower()) then
                        bottomSibs[#bottomSibs + 1] = nm
                    end
                end
            end
        end
    end

    local mabSample = {}
    if NS.IsSafeObject(_G.MainActionBar) and _G.MainActionBar.GetRegions then
        local regs = { _G.MainActionBar:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if #mabSample < 3 and NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                local atlas = r.GetAtlas and r:GetAtlas()
                local rn = r.GetName and r:GetName()
                mabSample[#mabSample + 1] = tostring(atlas or rn or (r.GetTexture and r:GetTexture()) or "?")
            end
        end
    end

    local bottomTex = {}
    if type(EnumerateFrames) == "function" then
        local f = EnumerateFrames()
        while f and #bottomTex < 6 do
            if NS.SafeIsShown(f, false) and not ShouldSkipArtChild(f) then
                local fname = NS.SafeString(f.GetName and f:GetName())
                if fname == "" then fname = "<unnamed>" end
                if not IsExcludedSibling(fname:lower()) and f.GetRegions then
                    local regs = { f:GetRegions() }
                    for i = 1, #regs do
                        local r = regs[i]
                        if #bottomTex < 6 and NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" and NS.SafeIsShown(r, false) then
                            local a = r.GetAlpha and r:GetAlpha()
                            local visible = true
                            if not NS.IsSecret(a) and type(a) == "number" then
                                visible = a > 0.05
                            end
                            if visible then
                                local l = SafeMeasure(r, "GetLeft")
                                local rgt = SafeMeasure(r, "GetRight")
                                local b = SafeMeasure(r, "GetBottom")
                                local t = SafeMeasure(r, "GetTop")
                                if l and rgt and b and t then
                                    local w, h = rgt - l, t - b
                                    if b <= 45 and w >= 60 and h >= 60 then
                                        local atlas = NS.SafeString(r.GetAtlas and r:GetAtlas())
                                        local tx = atlas ~= "" and atlas or NS.SafeString(r.GetTexture and r:GetTexture())
                                        if tx == "" then tx = "?" end
                                        bottomTex[#bottomTex + 1] = string.format("%s(%s@%d,%d,%dx%d)", fname, tx, math.floor(l), math.floor(b), math.floor(w), math.floor(h))
                                    end
                                end
                            end
                        end
                    end
                end
            end
            f = EnumerateFrames(f)
        end
    end

    NS.Print("Bars: parents=[" .. table.concat(chain, " -> ") .. "] | endCaps(" .. #endCapNames .. ")=[" .. caps .. "]")
    NS.Print("Bottom sibs: [" .. table.concat(bottomSibs, ", ") .. "] | MainActionBar tex: [" .. table.concat(mabSample, ", ") .. "]")
    NS.Print("Bottom tex: [" .. table.concat(bottomTex, " | ") .. "]")
end

NS:RegisterModule("actionBars", function()
    SkinAllButtons()
    SkinEndCaps()
    SkinBarChrome()
    BuildBottomBarPlinth()
    BuildUpperBarTrays()

    NS.SafeHook("MainActionBar_UpdateEndCaps", ReapplyEndCapsDeferred)
    NS.SafeHook("MainMenuBar_UpdateEndCaps", ReapplyEndCapsDeferred)
    NS.SafeHook("ActionBarController_UpdateAll", ReapplyEndCapsDeferred)
    if _G.MainActionBar then
        NS.SafeHook(_G.MainActionBar, "UpdateEndCaps", ReapplyEndCapsDeferred)
    end
    if _G.EditModeManagerFrame then
        NS.SafeHook(_G.EditModeManagerFrame, "UpdateLayoutInfo", ReapplyEndCapsDeferred)
        NS.SafeHook(_G.EditModeManagerFrame, "ExitEditMode", ReapplyEndCapsDeferred)
    end
    local function FixBtnHotKey(btn)
        if not NS.IsSafeObject(btn) or not (NS._skinnedButtons and NS._skinnedButtons[btn]) then
            return
        end
        local name = btn.GetName and btn:GetName()
        NS.FixHotKeyGlyph(btn.HotKey or (name and _G[name .. "HotKey"]))
    end
    NS.SafeHook("ActionButton_UpdateHotkeys", FixBtnHotKey)
    NS.SafeHook("ActionButton_Update", function(btn)
        if not NS.IsSafeObject(btn) or not (NS._skinnedButtons and NS._skinnedButtons[btn]) then
            return
        end
        if NS.IsSafeObject(btn.NormalTexture) and btn.NormalTexture.SetAlpha then
            btn.NormalTexture:SetAlpha(0)
        end
        if btn.GetNormalTexture then
            local nt = btn:GetNormalTexture()
            if NS.IsSafeObject(nt) and nt.SetAlpha then
                nt:SetAlpha(0)
            end
        end
        FixBtnHotKey(btn)
    end)

    if C_Timer and C_Timer.After then
        C_Timer.After(0.5, ReapplyEndCapsDeferred)
        C_Timer.After(2.0, ReapplyEndCapsDeferred)
    end

    local ev = CreateFrame("Frame")
    ev:RegisterEvent("PLAYER_ENTERING_WORLD")
    ev:SetScript("OnEvent", function()
        ReapplyEndCapsDeferred()
        if C_Timer and C_Timer.After then
            C_Timer.After(0.5, ReapplyEndCapsDeferred)
            C_Timer.After(2.0, ReapplyEndCapsDeferred)
        end
    end)
end)
