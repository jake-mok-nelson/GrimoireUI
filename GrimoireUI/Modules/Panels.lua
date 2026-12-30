local _, NS = ...
local P = NS.Palette

local CORE_PANELS = {
    "CharacterFrame",
    "FriendsFrame",
    "WorldMapFrame",
    "QuestLogPopupDetailFrame",
    "QuestFrame",
    "GossipFrame",
    "MerchantFrame",
    "MailFrame",
    "OpenMailFrame",
    "BankFrame",
    "ContainerFrameCombinedBags",
    "LootFrame",
    "TradeFrame",
    "DressUpFrame",
    "ItemTextFrame",
    "GameMenuFrame",
    "SettingsPanel",
    "PVEFrame",
}

local LOD_PANELS = {
    Blizzard_PlayerSpells   = { "PlayerSpellsFrame" },
    Blizzard_Professions    = { "ProfessionsFrame" },
    Blizzard_AuctionHouseUI = { "AuctionHouseFrame" },
    Blizzard_TrainerUI      = { "ClassTrainerFrame" },
    Blizzard_InspectUI      = { "InspectFrame" },
    Blizzard_MacroUI        = { "MacroFrame" },
    Blizzard_Collections    = { "CollectionsJournal" },
    Blizzard_Communities    = { "CommunitiesFrame" },
    Blizzard_EncounterJournal = { "EncounterJournal" },
    Blizzard_Calendar       = { "CalendarFrame" },
    Blizzard_TradeSkillUI   = { "TradeSkillFrame" },
    Blizzard_CraftUI        = { "CraftFrame" },
}

local function EnsureOpaqueBacking(frame)
    if not NS.IsSafeObject(frame) or frame._grimoireSolidBg then
        return
    end
    local solid = frame:CreateTexture(nil, "BACKGROUND", nil, -8)
    solid:SetPoint("TOPLEFT", frame, "TOPLEFT", -4, 8)
    solid:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", 4, -4)
    solid:SetColorTexture(NS.UnpackColor(P.slotBg, 0.97))
    frame._grimoireSolidBg = solid
end

local function SkinBagSlots(bagFrame)
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    if not NS.IsSafeObject(bagFrame) then
        return
    end
    if bagFrame.EnumerateValidItems then
        for _, itemBtn in bagFrame:EnumerateValidItems() do
            if NS.IsSafeObject(itemBtn) and not itemBtn._grimoireSlot then
                itemBtn._grimoireSlot = true
                for _, field in ipairs({ "ItemSlotBackground", "Background", "SlotBackground" }) do
                    if NS.IsSafeObject(itemBtn[field]) then
                        NS.DesaturateAndTint(itemBtn[field], { 0.30, 0.26, 0.38, 0.85 })
                    end
                end
                if itemBtn.GetNormalTexture then
                    NS.DesaturateAndTint(itemBtn:GetNormalTexture(), { 0.36, 0.31, 0.45, 0.85 })
                end
                local border = itemBtn:CreateTexture(nil, "OVERLAY", nil, 1)
                border:SetTexture(NS.Media.ButtonFrame)
                border:SetAllPoints(itemBtn)
                border:SetVertexColor(NS.UnpackColor(P.silverEdge, 0.72))
            end
        end
    end
end

local WHITE_TEX = NS.WHITE_TEX
local READING_BORDER_IRON = NS.BorderIron
local READING_BG_SLATE = NS.BgSlate
local READING_PANE_BG = NS.PaneBg
local READING_PANE_EDGE = NS.PaneEdge
local SECTION_HEADER_COLOR = NS.SectionHeader

local READING_PANELS = {
    QuestFrame = true,
    GossipFrame = true,
    QuestLogPopupDetailFrame = true,
    ItemTextFrame = true,
}

local function DecorateReadingHeader(frame)
    local bg = frame._grimoireBg
    if not NS.IsSafeObject(bg) or bg._grimoireHeaderStrip then
        return
    end
    local host = frame._grimoireSolidBg and frame or bg
    local stripLayer, stripSub = frame._grimoireSolidBg and "BACKGROUND" or "ARTWORK", frame._grimoireSolidBg and -7 or 1
    local ruleLayer, ruleSub = frame._grimoireSolidBg and "BACKGROUND" or "OVERLAY", frame._grimoireSolidBg and -6 or 2

    local strip = host:CreateTexture(nil, stripLayer, nil, stripSub)
    strip:SetColorTexture(NS.UnpackColor(P.headerStrip))
    strip:SetPoint("TOPLEFT", bg, "TOPLEFT", 5, -5)
    strip:SetPoint("TOPRIGHT", bg, "TOPRIGHT", -5, -5)
    strip:SetHeight(26)
    bg._grimoireHeaderStrip = strip

    local rule = host:CreateTexture(nil, ruleLayer, nil, ruleSub)
    rule:SetHeight(1)
    rule:SetPoint("TOPLEFT", strip, "BOTTOMLEFT", 4, 0)
    rule:SetPoint("TOPRIGHT", strip, "BOTTOMRIGHT", -4, 0)
    rule:SetColorTexture(NS.UnpackColor(P.voidViolet, 0.85))
    bg._grimoireHeaderRule = rule

    local name = frame.GetName and frame:GetName()
    local title = (frame.TitleContainer and frame.TitleContainer.TitleText)
        or frame.TitleText
        or (name and _G[name .. "TitleText"])
    if NS.IsSafeObject(title) then
        local hasPortrait = NS.IsSafeObject(frame.PortraitContainer) or (name and NS.IsSafeObject(_G[name .. "Portrait"]))
        local xShift = hasPortrait and 16 or 0
        title:ClearAllPoints()
        title:SetPoint("CENTER", strip, "CENTER", xShift, 0)
        if title.SetShadowColor then
            title:SetShadowColor(0, 0, 0, 0.95)
            title:SetShadowOffset(1, -1)
        end
    end

    local close = frame.CloseButton or (name and _G[name .. "CloseButton"])
    if NS.IsSafeObject(close) then
        close:ClearAllPoints()
        close:SetPoint("TOPRIGHT", bg, "TOPRIGHT", -8, -8)
        close:SetSize(20, 20)
        if not close._grimoirePlate then
            local plate = CreateFrame("Frame", nil, close, NS.GetBackdropTemplate())
            plate:SetPoint("TOPLEFT", close, "TOPLEFT", 0, 0)
            plate:SetPoint("BOTTOMRIGHT", close, "BOTTOMRIGHT", 0, 0)
            plate:SetFrameLevel(math.max(0, (close:GetFrameLevel() or 2) - 1))
            plate:EnableMouse(false)
            if plate.SetBackdrop then
                plate:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
                plate:SetBackdropColor(NS.UnpackColor(P.closePlateBg))
                plate:SetBackdropBorderColor(NS.UnpackColor(P.silverEdge, 0.65))
            end
            close._grimoirePlate = plate
        end
    end
end

local function NudgeFrameOffset(f, dx, dy)
    if not NS.IsSafeObject(f) or f._grimoireNudged or not f.GetPoint then
        return
    end
    local pt, rel, rpt, ox, oy = f:GetPoint(1)
    if pt and rel and rpt and type(ox) == "number" and type(oy) == "number" then
        f._grimoireNudged = true
        f:ClearAllPoints()
        f:SetPoint(pt, rel, rpt, ox + dx, oy + dy)
    end
end

local function SkinNamedPanel(name)
    local f = _G[name]
    if not NS.IsSafeObject(f) then
        return
    end
    local opts = {}
    if name == "GameMenuFrame" then
        opts.headerOffset = -30
    elseif name == "WorldMapFrame" then
        opts.headerLine = false
        opts.bg = READING_BG_SLATE
        opts.border = READING_BORDER_IRON
        opts.edgeSize = 14
        opts.inset = 4
        opts.pad = 4
    elseif name == "ContainerFrameCombinedBags" then
        opts.bg = { 1.0, 1.0, 1.0, 0.98 }
        opts.border = READING_BORDER_IRON
        opts.edgeSize = 14
        opts.inset = 4
        opts.padL = 6
        opts.padR = 6
        opts.padT = 10
        opts.padB = 6
        opts.headerLine = false
    elseif READING_PANELS[name] then
        opts.bg = READING_BG_SLATE
        opts.border = READING_BORDER_IRON
        opts.edgeSize = 14
        opts.inset = 4
        opts.padL = 6
        opts.padR = 10
        opts.padT = 10
        opts.padB = 15
        opts.headerLine = false
    end
    NS.SkinWindow(f, opts)
    if READING_PANELS[name] then
        DecorateReadingHeader(f)
    end

    -- Also skin inner container/bag slots cleanly
    if name == "ContainerFrameCombinedBags" then
        EnsureOpaqueBacking(f)
        DecorateReadingHeader(f)
        NudgeFrameOffset(f.PortraitContainer, 5, 7)
        SkinBagSlots(f)
        NS.SafeHook(f, "UpdateItems", SkinBagSlots)
    end
end

local function HookLOD(addonName, frameNames)
    local function apply()
        for i = 1, #frameNames do
            SkinNamedPanel(frameNames[i])
        end
    end
    if EventUtil and EventUtil.ContinueOnAddOnLoaded then
        EventUtil.ContinueOnAddOnLoaded(addonName, apply)
    else
        local loaded = C_AddOns and C_AddOns.IsAddOnLoaded and C_AddOns.IsAddOnLoaded(addonName)
        if loaded then
            apply()
        else
            local f = CreateFrame("Frame")
            f:RegisterEvent("ADDON_LOADED")
            f:SetScript("OnEvent", function(self, _, name)
                if name == addonName then
                    self:UnregisterAllEvents()
                    apply()
                end
            end)
        end
    end
end

local function SkinObjectiveHeader(header, isTop)
    if not NS.IsSafeObject(header) then
        return
    end
    local tint = isTop and P.voidViolet or P.ironTint
    if NS.IsSafeObject(header.Background) then
        NS.DesaturateAndTint(header.Background, tint)
    end
    if header.GetRegions then
        local regs = { header:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                NS.DesaturateAndTint(r, tint)
            end
        end
    end
    local txt = header.Text or header.Title
    if NS.IsSafeObject(txt) and txt.SetTextColor then
        txt:SetTextColor(NS.UnpackColor(P.boneText))
        if txt.SetFont then
            local _, sz, fl = txt:GetFont()
            local safeSz = (not NS.IsSecret(sz) and type(sz) == "number") and math.max(13, sz) or 14
            pcall(txt.SetFont, txt, NS.Media.Fonts.Header, safeSz, fl or "")
        end
    end
    local minBtn = header.MinimizeButton
    if NS.IsSafeObject(minBtn) then
        for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetHighlightTexture" }) do
            if type(minBtn[m]) == "function" then
                NS.DesaturateAndTint(minBtn[m](minBtn), m == "GetHighlightTexture" and P.amethyst or P.silverEdge)
            end
        end
    end
end

local function SkinObjectiveTracker()
    local ot = _G.ObjectiveTrackerFrame
    if NS.IsSafeObject(ot) then
        SkinObjectiveHeader(ot.Header, true)
        SkinObjectiveHeader(ot.HeaderMenu, true)
        if type(ot.modules) == "table" then
            for i = 1, #ot.modules do
                local mod = ot.modules[i]
                if NS.IsSafeObject(mod) then
                    SkinObjectiveHeader(mod.Header, false)
                end
            end
        end
    end
    for _, name in ipairs({
        "QuestObjectiveTracker",
        "CampaignQuestObjectiveTracker",
        "ProfessionRecipeTracker",
        "BonusObjectiveTracker",
        "WorldQuestTracker",
        "AchievementObjectiveTracker",
        "ScenarioObjectiveTracker",
        "UIWidgetObjectiveTracker",
    }) do
        local tr = _G[name]
        if NS.IsSafeObject(tr) then
            SkinObjectiveHeader(tr.Header, false)
        end
    end
    local blocks = _G.ObjectiveTrackerBlocksFrame
    if NS.IsSafeObject(blocks) then
        for _, hdrName in ipairs({ "QuestHeader", "ProfessionHeader", "AchievementHeader", "BonusObjectiveHeader", "ScenarioHeader" }) do
            SkinObjectiveHeader(blocks[hdrName], false)
        end
    end
end

local PARCHMENT_FIELDS = {
    "Bg", "Background", "Material", "MaterialTopLeft", "MaterialTopRight",
    "MaterialBotLeft", "MaterialBotRight", "SealMaterialBG",
    "ParchmentMiddle", "ParchmentTop", "ParchmentBottom",
}

local PARCHMENT_SUFFIXES = {
    "Bg", "Background", "MaterialTopLeft", "MaterialTopRight",
    "MaterialBotLeft", "MaterialBotRight", "SealMaterialBG",
    "ParchmentMiddle", "ParchmentTop", "ParchmentBottom",
}

local function StripParchment(frame)
    if not NS.IsSafeObject(frame) then
        return
    end
    for i = 1, #PARCHMENT_FIELDS do
        local f = frame[PARCHMENT_FIELDS[i]]
        if NS.IsSafeObject(f) and f.SetAlpha then
            f:SetAlpha(0)
        end
    end
    local name = frame.GetName and frame:GetName()
    if name then
        for i = 1, #PARCHMENT_SUFFIXES do
            local r = _G[name .. PARCHMENT_SUFFIXES[i]]
            if NS.IsSafeObject(r) and r.SetAlpha then
                r:SetAlpha(0)
            end
        end
    end
    if frame.GetRegions then
        local regs = { frame:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                local layer = r.GetDrawLayer and r:GetDrawLayer()
                if layer == "BACKGROUND" or layer == "BORDER" then
                    local atlas = tostring((r.GetAtlas and r:GetAtlas()) or "")
                    local rname = tostring((r.GetName and r:GetName()) or "")
                    local tex = tostring((r.GetTexture and r:GetTexture()) or "")
                    local combined = (atlas .. " " .. rname .. " " .. tex):lower()
                    local w, h = r:GetSize()
                    local safeSize = (not NS.IsSecret(w) and not NS.IsSecret(h) and type(w) == "number" and type(h) == "number" and w >= 100 and h >= 100)
                    if combined:find("parchment", 1, true)
                        or combined:find("paper", 1, true)
                        or combined:find("stationery", 1, true)
                        or combined:find("material", 1, true)
                        or combined:find("questbg", 1, true)
                        or combined:find("quest-bg", 1, true)
                        or safeSize
                    then
                        r:SetAlpha(0)
                    end
                end
            end
        end
    end
end

local function SkinDarkButton(btn)
    if not NS.IsSafeObject(btn) then
        return
    end
    for _, field in ipairs({ "Left", "Middle", "Right", "LeftSeparator", "RightSeparator" }) do
        if NS.IsSafeObject(btn[field]) then
            NS.DesaturateAndTint(btn[field], P.ironTint)
        end
    end
    local name = btn.GetName and btn:GetName()
    if name then
        for _, suffix in ipairs({ "Left", "Middle", "Right" }) do
            local r = _G[name .. suffix]
            if NS.IsSafeObject(r) then
                NS.DesaturateAndTint(r, P.ironTint)
            end
        end
    end
    for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do
        if type(btn[m]) == "function" then
            NS.DesaturateAndTint(btn[m](btn), m == "GetHighlightTexture" and P.amethyst or P.ironTint)
        end
    end
    if btn.GetRegions then
        local regs = { btn:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                local layer = r.GetDrawLayer and r:GetDrawLayer()
                if layer == "BACKGROUND" or layer == "BORDER" then
                    NS.DesaturateAndTint(r, P.ironTint)
                end
            end
        end
    end
    local fs = btn.GetFontString and btn:GetFontString()
    if NS.IsSafeObject(fs) and fs.SetTextColor then
        fs:SetTextColor(NS.UnpackColor(P.boneText))
    end
end

local function LiftFontString(fs, targetColor)
    if not NS.IsSafeObject(fs) or not fs.SetTextColor then
        return
    end
    fs:SetTextColor(NS.UnpackColor(targetColor))
    if fs.SetShadowColor then
        fs:SetShadowColor(0, 0, 0, 0.9)
        fs:SetShadowOffset(1, -1)
    end
end

local function LiftInlineDarkInk(fs)
    if not NS.IsSafeObject(fs) or not fs.GetText or not fs.SetText then
        return
    end
    local txt = fs:GetText()
    if NS.IsSecret(txt) or type(txt) ~= "string" or not txt:find("|c", 1, true) then
        return
    end
    local changed = false
    local newTxt = txt:gsub("|c[fF][fF](%x%x)(%x%x)(%x%x)", function(rh, gh, bh)
        local r = tonumber(rh, 16) / 255
        local g = tonumber(gh, 16) / 255
        local b = tonumber(bh, 16) / 255
        if NS.IsDarkInkColor(r, g, b) then
            changed = true
            return NS.ColorHex(P.boneText)
        end
    end)
    if changed then
        pcall(fs.SetText, fs, newTxt)
    end
end

local function ReskinDarkInk(root, depth)
    if not NS.IsSafeObject(root) or (depth or 0) > 5 then
        return
    end
    if root.GetRegions then
        local regs = { root:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "FontString" then
                LiftInlineDarkInk(r)
                local cr, cg, cb = r:GetTextColor()
                if NS.IsDarkInkColor(cr, cg, cb) then
                    local _, sz = r:GetFont()
                    local isLarge = (not NS.IsSecret(sz) and type(sz) == "number" and sz >= 15)
                    LiftFontString(r, isLarge and P.boneText or P.ashText)
                end
            end
        end
    end
    if root.GetChildren then
        local kids = { root:GetChildren() }
        for i = 1, #kids do
            ReskinDarkInk(kids[i], (depth or 0) + 1)
        end
    end
end

local function SkinReadingButton(btn, variant)
    if not NS.IsSafeObject(btn) then
        return
    end
    for _, field in ipairs({ "Left", "Middle", "Right", "LeftSeparator", "RightSeparator" }) do
        if NS.IsSafeObject(btn[field]) and btn[field].SetAlpha then
            btn[field]:SetAlpha(0)
        end
    end
    local name = btn.GetName and btn:GetName()
    if name then
        for _, suffix in ipairs({ "Left", "Middle", "Right" }) do
            local r = _G[name .. suffix]
            if NS.IsSafeObject(r) and r.SetAlpha then
                r:SetAlpha(0)
            end
        end
    end
    for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do
        if type(btn[m]) == "function" then
            local tex = btn[m](btn)
            if NS.IsSafeObject(tex) and tex.SetAlpha then
                tex:SetAlpha(0)
            end
        end
    end
    if btn.GetRegions then
        local regs = { btn:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                local layer = r.GetDrawLayer and r:GetDrawLayer()
                if layer == "BACKGROUND" or layer == "BORDER" then
                    r:SetAlpha(0)
                end
            end
        end
    end

    local isPrimary = (variant == "primary")
    local isDanger = (variant == "danger")
    local baseBorder = isPrimary and { 0.56, 0.36, 0.80, 0.95 } or { 0.44, 0.39, 0.52, 0.88 }
    local hoverBorder = isDanger and P.crimson or P.amethyst
    local baseBg = isPrimary and { 0.14, 0.10, 0.22, 0.96 } or { 0.095, 0.075, 0.13, 0.95 }

    local bg = NS.ApplyGothicBackdrop(btn, {
        bgFile = WHITE_TEX,
        edgeFile = WHITE_TEX,
        bg = baseBg,
        border = baseBorder,
        edgeSize = 1,
        inset = 0,
        pad = 0,
        levelOffset = -1,
    })
    if bg and not bg._grimoireTopSheen then
        local sheen = bg:CreateTexture(nil, "ARTWORK")
        sheen:SetHeight(1)
        sheen:SetPoint("TOPLEFT", bg, "TOPLEFT", 1, -1)
        sheen:SetPoint("TOPRIGHT", bg, "TOPRIGHT", -1, -1)
        sheen:SetColorTexture(1, 1, 1, isPrimary and 0.14 or 0.07)
        bg._grimoireTopSheen = sheen
    end
    if bg and not btn._grimoireBtnHover then
        btn._grimoireBtnHover = true
        btn:HookScript("OnEnter", function()
            if bg.SetBackdropBorderColor then
                bg:SetBackdropBorderColor(NS.UnpackColor(hoverBorder, 1.0))
            end
        end)
        btn:HookScript("OnLeave", function()
            if bg.SetBackdropBorderColor then
                bg:SetBackdropBorderColor(NS.UnpackColor(baseBorder))
            end
        end)
    end

    local fs = btn.GetFontString and btn:GetFontString()
    if NS.IsSafeObject(fs) then
        if fs.SetFont then
            pcall(fs.SetFont, fs, NS.Media.Fonts.Body, 12, "")
        end
        LiftFontString(fs, isPrimary and P.boneText or P.ashText)
    end
end

local function SkinScrollBar(sb)
    if not NS.IsSafeObject(sb) then
        return
    end
    for _, field in ipairs({
        "Background", "Track", "Border", "Top", "Middle", "Bottom",
        "ScrollBarTop", "ScrollBarMiddle", "ScrollBarBottom",
    }) do
        local obj = sb[field]
        if NS.IsSafeObject(obj) then
            if obj.GetObjectType and obj:GetObjectType() == "Texture" then
                NS.DesaturateAndTint(obj, P.ironTint)
            elseif obj.GetRegions then
                local regs = { obj:GetRegions() }
                for i = 1, #regs do
                    local r = regs[i]
                    if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                        NS.DesaturateAndTint(r, P.ironTint)
                    end
                end
            end
        end
    end
    local sbName = sb.GetName and sb:GetName()
    local thumbs = {
        sb.ThumbTexture,
        sb.GetThumbTexture and sb:GetThumbTexture(),
        sb.GetThumb and sb:GetThumb(),
        sb.Thumb,
        sb.Track and sb.Track.Thumb,
        sbName and _G[sbName .. "ThumbTexture"],
    }
    for i = 1, 6 do
        local thumb = thumbs[i]
        if NS.IsSafeObject(thumb) then
            if thumb.GetObjectType and thumb:GetObjectType() == "Texture" then
                NS.DesaturateAndTint(thumb, P.voidViolet)
            else
                for _, part in ipairs({ "Begin", "Middle", "End", "Top", "Bottom" }) do
                    if NS.IsSafeObject(thumb[part]) then
                        NS.DesaturateAndTint(thumb[part], P.voidViolet)
                    end
                end
                if thumb.GetRegions then
                    local regs = { thumb:GetRegions() }
                    for r = 1, #regs do
                        local tex = regs[r]
                        if NS.IsSafeObject(tex) and tex.GetObjectType and tex:GetObjectType() == "Texture" then
                            NS.DesaturateAndTint(tex, P.voidViolet)
                        end
                    end
                end
            end
        end
    end
    for _, btn in ipairs({
        sb.ScrollUpButton or (sbName and _G[sbName .. "ScrollUpButton"]),
        sb.ScrollDownButton or (sbName and _G[sbName .. "ScrollDownButton"]),
        sb.Back,
        sb.Forward,
    }) do
        if NS.IsSafeObject(btn) then
            for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do
                if type(btn[m]) == "function" then
                    NS.DesaturateAndTint(btn[m](btn), m == "GetHighlightTexture" and P.amethyst or P.silverEdge)
                end
            end
            if btn.GetRegions then
                local regs = { btn:GetRegions() }
                for i = 1, #regs do
                    local r = regs[i]
                    if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                        NS.DesaturateAndTint(r, P.silverEdge)
                    end
                end
            end
        end
    end
    if not sb._grimoireTrackBg then
        local tbg = sb:CreateTexture(nil, "BACKGROUND", nil, -2)
        tbg:SetPoint("TOPLEFT", sb, "TOPLEFT", 2, -2)
        tbg:SetPoint("BOTTOMRIGHT", sb, "BOTTOMRIGHT", -2, 2)
        tbg:SetColorTexture(NS.UnpackColor(P.slotBg, 0.85))
        sb._grimoireTrackBg = tbg
    end
end

local function AddCornerTicks(bg, color, alpha)
    if not NS.IsSafeObject(bg) or bg._grimoireTicks then
        return
    end
    bg._grimoireTicks = true
    local len = 10
    local specs = {
        { "TOPLEFT",     2, -2,  len, 1 },
        { "TOPLEFT",     2, -2,  1, len },
        { "TOPRIGHT",   -2, -2,  len, 1 },
        { "TOPRIGHT",   -2, -2,  1, len },
        { "BOTTOMLEFT",  2,  2,  len, 1 },
        { "BOTTOMLEFT",  2,  2,  1, len },
        { "BOTTOMRIGHT",-2,  2,  len, 1 },
        { "BOTTOMRIGHT",-2,  2,  1, len },
    }
    for i = 1, #specs do
        local pt, ox, oy, w, h = specs[i][1], specs[i][2], specs[i][3], specs[i][4], specs[i][5]
        local t = bg:CreateTexture(nil, "OVERLAY", nil, 1)
        t:SetPoint(pt, bg, pt, ox, oy)
        t:SetSize(w, h)
        t:SetColorTexture(NS.UnpackColor(color, alpha))
    end
end

local function ApplyScrollBacking(sf)
    if not NS.IsSafeObject(sf) then
        return
    end
    StripParchment(sf)
    local bg = NS.ApplyGothicBackdrop(sf, {
        bgFile = WHITE_TEX,
        edgeFile = WHITE_TEX,
        bg = READING_PANE_BG,
        border = READING_PANE_EDGE,
        edgeSize = 1,
        inset = 0,
        pad = 5,
        levelOffset = -1,
    })
    AddCornerTicks(bg, P.amethyst, 0.42)

    local sfName = sf.GetName and sf:GetName()
    local sb = sf.ScrollBar or (sfName and _G[sfName .. "ScrollBar"])
    if sb then
        SkinScrollBar(sb)
    end
end

local sectionDividers = setmetatable({}, { __mode = "k" })

local function SyncSectionDivider(anchor, relPoint, offsetY, width)
    if not NS.IsSafeObject(anchor) then
        return
    end
    local parent = anchor.GetParent and anchor:GetParent()
    if not NS.IsSafeObject(parent) then
        return
    end
    local line = sectionDividers[anchor]
    if not line then
        line = parent:CreateTexture(nil, "OVERLAY", nil, 1)
        line:SetHeight(1)
        line:SetColorTexture(NS.UnpackColor(P.voidViolet, 0.72))
        sectionDividers[anchor] = line
    end
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT", anchor, relPoint or "TOPLEFT", 0, offsetY)
    line:SetWidth(width or 255)
    line:SetShown(NS.SafeIsShown(anchor, false))
end

local function SkinRewardButtonFrame(btn)
    if not NS.IsSafeObject(btn) then
        return
    end
    for _, field in ipairs({ "NameFrame", "Background", "Border", "IconBorder" }) do
        if NS.IsSafeObject(btn[field]) then
            NS.DesaturateAndTint(btn[field], P.ironTint)
        end
    end
    if btn.GetRegions then
        local regs = { btn:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r ~= btn.Icon and r ~= btn.icon and r.GetObjectType and r:GetObjectType() == "Texture" then
                local layer = r.GetDrawLayer and r:GetDrawLayer()
                local w = r.GetWidth and r:GetWidth()
                if (layer == "BACKGROUND" or layer == "BORDER") and not NS.IsSecret(w) and type(w) == "number" and w > 60 then
                    NS.DesaturateAndTint(r, P.ironTint)
                end
            end
        end
    end
    if NS.IsSafeObject(btn.Name) then
        LiftFontString(btn.Name, P.boneText)
    end
    if NS.IsSafeObject(btn.ValueText) then
        LiftFontString(btn.ValueText, P.boneText)
    end
    if NS.IsSafeObject(btn.ReceiveText) then
        LiftFontString(btn.ReceiveText, P.ashText)
    end
    local bname = btn.GetName and btn:GetName()
    if bname then
        local nf = _G[bname .. "NameFrame"]
        if NS.IsSafeObject(nf) then
            NS.DesaturateAndTint(nf, P.ironTint)
        end
        local nm = _G[bname .. "Name"]
        if NS.IsSafeObject(nm) then
            LiftFontString(nm, P.boneText)
        end
    end

    -- Subtle gothic card frame around icon-bearing reward rows (skip text-only XP lines)
    local icon = btn.Icon or btn.icon or (bname and _G[bname .. "IconTexture"])
    if NS.IsSafeObject(icon) then
        if NS.IsSafeObject(btn.NameFrame) and btn.NameFrame.SetAlpha then
            btn.NameFrame:SetAlpha(0)
        end
        if bname and NS.IsSafeObject(_G[bname .. "NameFrame"]) and _G[bname .. "NameFrame"].SetAlpha then
            _G[bname .. "NameFrame"]:SetAlpha(0)
        end
        if not btn._grimoireCard then
            btn._grimoireCard = true
            local card = CreateFrame("Frame", nil, btn, NS.GetBackdropTemplate())
            card:SetPoint("TOPLEFT", btn, "TOPLEFT", -2, 2)
            card:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 2, -2)
            card:SetFrameLevel(math.max(0, (btn:GetFrameLevel() or 2) - 1))
            card:EnableMouse(false)
            if card.SetBackdrop then
                card:SetBackdrop({ bgFile = WHITE_TEX, edgeFile = WHITE_TEX, edgeSize = 1 })
                card:SetBackdropColor(NS.UnpackColor(P.paneBg, 0.90))
                card:SetBackdropBorderColor(NS.UnpackColor(READING_PANE_EDGE, 0.78))
            end
            local icBorder = btn:CreateTexture(nil, "OVERLAY", nil, 3)
            icBorder:SetTexture(NS.Media.ButtonFrame)
            icBorder:SetAllPoints(icon)
            icBorder:SetVertexColor(NS.UnpackColor(P.silverEdge, 0.90))
        end
    end
end

local REWARDS_BG_FIELDS = {
    "Bg", "Background", "BackgroundTop", "BackgroundMiddle", "BackgroundBottom",
    "HeaderBackground", "RewardsHeader", "BackgroundTile", "Border",
}

local REWARDS_SUBFRAMES = {
    "XPFrame", "MoneyFrame", "HonorFrame", "ArtifactXPFrame",
    "SkillPointFrame", "TitleFrame", "PlayerTitleFrame", "SpellFrame",
}

local function SkinRewardsFrame(rw, addBackdrop)
    if not NS.IsSafeObject(rw) then
        return
    end
    for i = 1, #REWARDS_BG_FIELDS do
        local f = rw[REWARDS_BG_FIELDS[i]]
        if NS.IsSafeObject(f) and f.SetAlpha then
            f:SetAlpha(0)
        end
    end
    if rw.GetRegions then
        local regs = { rw:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                local layer = r.GetDrawLayer and r:GetDrawLayer()
                if layer == "BACKGROUND" or layer == "BORDER" then
                    r:SetAlpha(0)
                elseif layer == "ARTWORK" then
                    local w = r.GetWidth and r:GetWidth()
                    if not NS.IsSecret(w) and type(w) == "number" and w >= 140 then
                        local atlas = tostring((r.GetAtlas and r:GetAtlas()) or "")
                        local rname = tostring((r.GetName and r:GetName()) or "")
                        local tex = tostring((r.GetTexture and r:GetTexture()) or "")
                        local combined = (atlas .. " " .. rname .. " " .. tex):lower()
                        if combined:find("reward", 1, true)
                            or combined:find("parchment", 1, true)
                            or combined:find("paper", 1, true)
                            or combined:find("bg", 1, true)
                            or combined:find("background", 1, true)
                            or combined:find("questdetails", 1, true)
                            or combined:find("header", 1, true)
                            or combined:find("bar", 1, true)
                        then
                            r:SetAlpha(0)
                        end
                    end
                end
            end
        end
    end
    if addBackdrop then
        ApplyScrollBacking(rw)
    end
    LiftFontString(rw.Header, SECTION_HEADER_COLOR)
    for _, field in ipairs({ "ItemChooseText", "ItemReceiveText", "SpellLearnText", "PlayerTitleText" }) do
        LiftFontString(rw[field], P.boneText)
    end
    if NS.IsSafeObject(rw.XPFrame) then
        LiftFontString(rw.XPFrame.ReceiveText, P.ashText)
        LiftFontString(rw.XPFrame.ValueText, P.boneText)
    end
    if type(rw.RewardButtons) == "table" then
        for i = 1, #rw.RewardButtons do
            SkinRewardButtonFrame(rw.RewardButtons[i])
        end
    end
    for i = 1, #REWARDS_SUBFRAMES do
        SkinRewardButtonFrame(rw[REWARDS_SUBFRAMES[i]])
    end
    ReskinDarkInk(rw, 0)
end

local function StyleQuestInfoText()
    LiftFontString(_G.QuestInfoTitleHeader, P.boneText)
    SyncSectionDivider(_G.QuestInfoTitleHeader, "BOTTOMLEFT", -4, 260)

    local sectionHeaders = {
        _G.QuestInfoDescriptionHeader,
        _G.QuestInfoObjectivesHeader,
        _G.QuestInfoSpellObjectiveLearnLabel,
        _G.QuestInfoGroupSize,
        _G.QuestInfoRewardsFrame and _G.QuestInfoRewardsFrame.Header,
        _G.QuestInfoSpecialObjectivesFrame and _G.QuestInfoSpecialObjectivesFrame.Header,
    }
    for i = 1, 6 do
        LiftFontString(sectionHeaders[i], SECTION_HEADER_COLOR)
    end
    SyncSectionDivider(_G.QuestInfoObjectivesHeader, "TOPLEFT", 7, 255)
    SyncSectionDivider(_G.QuestInfoRewardsFrame and _G.QuestInfoRewardsFrame.Header, "TOPLEFT", 7, 255)

    local rewardLabels = {
        _G.QuestInfoRewardsFrame and _G.QuestInfoRewardsFrame.ItemChooseText,
        _G.QuestInfoRewardsFrame and _G.QuestInfoRewardsFrame.ItemReceiveText,
        _G.QuestInfoRewardsFrame and _G.QuestInfoRewardsFrame.SpellLearnText,
        _G.QuestInfoRewardsFrame and _G.QuestInfoRewardsFrame.PlayerTitleText,
        _G.QuestInfoRewardsFrame and _G.QuestInfoRewardsFrame.XPFrame and _G.QuestInfoRewardsFrame.XPFrame.ReceiveText,
    }
    for i = 1, 5 do
        LiftFontString(rewardLabels[i], P.boneText)
    end

    local bodies = {
        _G.QuestInfoDescriptionText,
        _G.QuestInfoObjectivesText,
        _G.QuestInfoRewardText,
        _G.QuestInfoQuestType,
        _G.QuestInfoRequiredMoneyText,
        _G.QuestInfoTimerText,
        _G.QuestInfoSealFrame and _G.QuestInfoSealFrame.Text,
    }
    for i = 1, 7 do
        local fs = bodies[i]
        LiftFontString(fs, P.ashText)
        if NS.IsSafeObject(fs) and fs.SetSpacing then
            pcall(fs.SetSpacing, fs, 2)
        end
    end

    local objFrame = _G.QuestInfoObjectivesFrame
    if NS.IsSafeObject(objFrame) and type(objFrame.Objectives) == "table" then
        for i = 1, #objFrame.Objectives do
            local fs = objFrame.Objectives[i]
            if NS.IsSafeObject(fs) then
                local cr, cg, cb = fs:GetTextColor()
                if NS.IsDarkInkColor(cr, cg, cb) then
                    LiftFontString(fs, P.ashText)
                elseif not NS.IsSecret(cr) and not NS.IsSecret(cg) and type(cr) == "number" and type(cg) == "number" and cg > cr + 0.1 then
                    LiftFontString(fs, P.healthGreen)
                end
            end
        end
    end

    SkinRewardsFrame(_G.QuestInfoRewardsFrame, false)
    SkinRewardsFrame(_G.MapQuestInfoRewardsFrame, true)
    local details = _G.QuestMapFrame and _G.QuestMapFrame.DetailsFrame
    if NS.IsSafeObject(details) then
        SkinRewardsFrame(details.RewardsFrame, true)
        if NS.IsSafeObject(details.RewardsFrameContainer) then
            SkinRewardsFrame(details.RewardsFrameContainer, false)
            SkinRewardsFrame(details.RewardsFrameContainer.RewardsFrame, true)
        end
    end
    SkinRewardButtonFrame(_G.QuestInfoXPFrame)
    SkinRewardButtonFrame(_G.MapQuestInfoRewardsFrameXPFrame)
    for i = 1, 10 do
        SkinRewardButtonFrame(_G["QuestInfoItem" .. i])
        SkinRewardButtonFrame(_G["QuestProgressItem" .. i])
    end

    ReskinDarkInk(_G.QuestInfoFrame, 0)
end

local function RefreshQuestAndGossipPanels()
    for _, subName in ipairs({
        "QuestFrameDetailPanel",
        "QuestFrameProgressPanel",
        "QuestFrameRewardPanel",
        "QuestFrameGreetingPanel",
    }) do
        local sub = _G[subName]
        if NS.IsSafeObject(sub) then
            StripParchment(sub)
            ReskinDarkInk(sub, 0)
        end
    end

    for _, sfName in ipairs({
        "QuestDetailScrollFrame",
        "QuestProgressScrollFrame",
        "QuestRewardScrollFrame",
        "QuestGreetingScrollFrame",
        "GossipGreetingScrollFrame",
    }) do
        local sf = _G[sfName]
        if NS.IsSafeObject(sf) then
            ApplyScrollBacking(sf)
            local child = sf.GetScrollChild and sf:GetScrollChild()
            if child then
                StripParchment(child)
                ReskinDarkInk(child, 0)
            end
        end
    end

    for _, hdrName in ipairs({
        "QuestProgressTitleText",
        "CurrentQuestsText",
        "AvailableQuestsText",
    }) do
        LiftFontString(_G[hdrName], P.boneText)
    end
    LiftFontString(_G.QuestProgressRequiredItemsText, SECTION_HEADER_COLOR)
    SyncSectionDivider(_G.QuestProgressRequiredItemsText, "TOPLEFT", 7, 255)
    for _, txtName in ipairs({ "GreetingText", "QuestProgressText", "GossipGreetingText" }) do
        local fs = _G[txtName]
        LiftFontString(fs, P.ashText)
        if NS.IsSafeObject(fs) and fs.SetSpacing then
            pcall(fs.SetSpacing, fs, 2)
        end
    end
    for i = 1, 32 do
        ReskinDarkInk(_G["QuestTitleButton" .. i], 0)
        ReskinDarkInk(_G["GossipTitleButton" .. i], 0)
    end

    local inCombat = InCombatLockdown and InCombatLockdown()
    -- QuestMapFrame.DetailsFrame & QuestLogPopupDetailFrame
    local details = _G.QuestMapFrame and _G.QuestMapFrame.DetailsFrame
    if NS.IsSafeObject(details) then
        StripParchment(details)
        if not inCombat then
            ApplyScrollBacking(details.ScrollFrame)
        end
        if NS.IsSafeObject(details.BackFrame) then
            details.BackFrame:SetAlpha(1)
            if details.BackFrame.GetRegions then
                local regs = { details.BackFrame:GetRegions() }
                for i = 1, #regs do
                    local r = regs[i]
                    if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                        local layer = r.GetDrawLayer and r:GetDrawLayer()
                        if layer == "BACKGROUND" or layer == "BORDER" then
                            NS.DesaturateAndTint(r, P.ironTint)
                        end
                    end
                end
            end
            SkinDarkButton(details.BackFrame.BackButton)
        end
        SkinDarkButton(details.BackButton)
        SkinDarkButton(details.AbandonButton)
        SkinDarkButton(details.ShareButton)
        SkinDarkButton(details.TrackButton)
        if NS.IsSafeObject(details.CompleteQuestFrame) then
            SkinDarkButton(details.CompleteQuestFrame.CompleteButton)
        end
        SkinRewardsFrame(details.RewardsFrame, not inCombat)
        if NS.IsSafeObject(details.RewardsFrameContainer) then
            SkinRewardsFrame(details.RewardsFrameContainer, false)
            SkinRewardsFrame(details.RewardsFrameContainer.RewardsFrame, not inCombat)
        end
        ReskinDarkInk(details, 0)
    end
    local popupDetail = _G.QuestLogPopupDetailFrame
    if NS.IsSafeObject(popupDetail) then
        StripParchment(popupDetail)
        ApplyScrollBacking(popupDetail.ScrollFrame)
        SkinReadingButton(popupDetail.AbandonButton or _G.QuestLogPopupDetailFrameAbandonButton, "danger")
        SkinReadingButton(popupDetail.ShareButton or _G.QuestLogPopupDetailFrameShareButton, "secondary")
        SkinReadingButton(popupDetail.TrackButton or _G.QuestLogPopupDetailFrameTrackButton, "primary")
        ReskinDarkInk(popupDetail, 0)
    end

    -- GossipFrame (12.0 ScrollBox + legacy)
    local gf = _G.GossipFrame
    if NS.IsSafeObject(gf) then
        StripParchment(gf)
        local gp = gf.GreetingPanel
        if NS.IsSafeObject(gp) then
            StripParchment(gp)
            local sb = gp.ScrollBox
            if NS.IsSafeObject(sb) then
                StripParchment(sb)
                ApplyScrollBacking(sb)
                if sb.ForEachFrame then
                    sb:ForEachFrame(function(f)
                        ReskinDarkInk(f, 0)
                    end)
                end
            end
            SkinScrollBar(gp.ScrollBar)
            SkinReadingButton(gp.GoodbyeButton, "secondary")
        end
    end

    -- ItemTextFrame (books / letters)
    local it = _G.ItemTextFrame
    if NS.IsSafeObject(it) then
        StripParchment(it)
        ApplyScrollBacking(_G.ItemTextScrollFrame)
        local pt = _G.ItemTextPageText
        if NS.IsSafeObject(pt) and pt.SetTextColor then
            pcall(pt.SetTextColor, pt, "P", NS.UnpackColor(P.ashText))
            pcall(pt.SetTextColor, pt, "H1", NS.UnpackColor(P.boneText))
            pcall(pt.SetTextColor, pt, "H2", NS.UnpackColor(P.boneText))
            pcall(pt.SetTextColor, pt, "H3", NS.UnpackColor(P.boneText))
        end
    end

    StyleQuestInfoText()
end

local function NudgeButtonY(btn, dy)
    if not NS.IsSafeObject(btn) or btn._grimoireNudged or not btn.GetPoint then
        return
    end
    local pt, rel, rpt, ox, oy = btn:GetPoint(1)
    if pt and rel and rpt and type(ox) == "number" and type(oy) == "number" then
        btn._grimoireNudged = true
        btn:ClearAllPoints()
        btn:SetPoint(pt, rel, rpt, ox, oy + dy)
    end
end

local function SkinArrowButton(btn)
    if not NS.IsSafeObject(btn) then
        return
    end
    for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture", "GetHighlightTexture" }) do
        if type(btn[m]) == "function" then
            NS.DesaturateAndTint(btn[m](btn), m == "GetHighlightTexture" and P.amethyst or P.silverEdge)
        end
    end
end

local function SkinQuestAndGossipPanels()
    SkinReadingButton(_G.QuestFrameAcceptButton, "primary")
    SkinReadingButton(_G.QuestFrameCompleteQuestButton, "primary")
    SkinReadingButton(_G.QuestFrameCompleteButton, "primary")
    SkinReadingButton(_G.QuestFrameDeclineButton, "danger")
    SkinReadingButton(_G.QuestFrameGoodbyeButton, "secondary")
    SkinReadingButton(_G.QuestFrameGreetingGoodbyeButton, "secondary")
    SkinReadingButton(_G.QuestLogPopupDetailFrameAbandonButton, "danger")
    SkinReadingButton(_G.QuestLogPopupDetailFrameShareButton, "secondary")
    SkinReadingButton(_G.QuestLogPopupDetailFrameTrackButton, "primary")
    SkinArrowButton(_G.ItemTextPrevPageButton)
    SkinArrowButton(_G.ItemTextNextPageButton)

    -- Center QuestFrame bottom buttons vertically inside the expanded footer strip
    for _, btnName in ipairs({
        "QuestFrameAcceptButton",
        "QuestFrameDeclineButton",
        "QuestFrameCompleteQuestButton",
        "QuestFrameCompleteButton",
        "QuestFrameGoodbyeButton",
        "QuestFrameGreetingGoodbyeButton",
    }) do
        NudgeButtonY(_G[btnName], -6)
    end

    RefreshQuestAndGossipPanels()

    -- Hook Blizzard's quest text-color setters so dark parchment ink never overwrites bone/ash
    NS.SafeHook("QuestFrame_SetTitleTextColor", function(fs)
        LiftFontString(fs, P.boneText)
    end)
    NS.SafeHook("QuestFrame_SetTextColor", function(fs)
        LiftFontString(fs, P.ashText)
    end)
    NS.SafeHook("QuestInfo_Display", function()
        StyleQuestInfoText()
        if C_Timer and C_Timer.After then
            C_Timer.After(0, StyleQuestInfoText)
        end
    end)

    for _, fnName in ipairs({
        "QuestFrameDetailPanel_OnShow",
        "QuestFrameProgressPanel_OnShow",
        "QuestFrameRewardPanel_OnShow",
        "QuestFrameGreetingPanel_OnShow",
    }) do
        NS.SafeHook(fnName, RefreshQuestAndGossipPanels)
    end
    NS.SafeHook("QuestMapFrame_UpdateAll", function()
        if InCombatLockdown and InCombatLockdown() then
            return
        end
        local details = _G.QuestMapFrame and _G.QuestMapFrame.DetailsFrame
        if NS.SafeIsShown(details, false) then
            RefreshQuestAndGossipPanels()
        end
    end)
    NS.SafeHook("QuestMapFrame_ShowQuestDetails", function()
        RefreshQuestAndGossipPanels()
        if C_Timer and C_Timer.After then
            C_Timer.After(0, RefreshQuestAndGossipPanels)
        end
    end)

    local gf = _G.GossipFrame
    if NS.IsSafeObject(gf) then
        gf:HookScript("OnShow", function()
            RefreshQuestAndGossipPanels()
            if C_Timer and C_Timer.After then
                C_Timer.After(0, RefreshQuestAndGossipPanels)
                C_Timer.After(0.05, RefreshQuestAndGossipPanels)
            end
        end)
        if NS.IsSafeObject(gf.GreetingPanel) and NS.IsSafeObject(gf.GreetingPanel.ScrollBox) then
            local gsb = gf.GreetingPanel.ScrollBox
            local function ScanGossipBox()
                if gsb.ForEachFrame then
                    gsb:ForEachFrame(function(f)
                        ReskinDarkInk(f, 0)
                    end)
                end
            end
            NS.SafeHook(gsb, "Update", ScanGossipBox)
            NS.SafeHook(gsb, "SetDataProvider", function()
                ScanGossipBox()
                if C_Timer and C_Timer.After then
                    C_Timer.After(0, ScanGossipBox)
                end
            end)
        end
    end

    local ev = CreateFrame("Frame")
    for _, evName in ipairs({
        "QUEST_DETAIL", "QUEST_PROGRESS", "QUEST_COMPLETE", "QUEST_GREETING",
        "GOSSIP_SHOW", "ITEM_TEXT_BEGIN", "ITEM_TEXT_READY",
    }) do
        ev:RegisterEvent(evName)
    end
    ev:SetScript("OnEvent", function()
        RefreshQuestAndGossipPanels()
        if C_Timer and C_Timer.After then
            C_Timer.After(0, RefreshQuestAndGossipPanels)
            C_Timer.After(0.05, RefreshQuestAndGossipPanels)
        end
    end)
end

local navStyled = setmetatable({}, { __mode = "k" })

local function SkinNavButton(btn)
    if not NS.IsSafeObject(btn) then
        return
    end
    local name = btn.GetName and btn:GetName()
    for _, part in ipairs({ "Left", "Middle", "Right", "left", "middle", "right" }) do
        local tex = btn[part] or (name and _G[name .. part])
        if NS.IsSafeObject(tex) then
            NS.DesaturateAndTint(tex, P.ironTint)
        end
    end
    if btn.GetRegions then
        local regs = { btn:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                NS.DesaturateAndTint(r, P.ironTint)
            end
        end
    end
    local arrow = btn.MenuArrowButton
    if NS.IsSafeObject(arrow) then
        for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
            if type(arrow[m]) == "function" then
                NS.DesaturateAndTint(arrow[m](arrow), P.silverEdge)
            end
        end
        if NS.IsSafeObject(arrow.Art) then
            NS.DesaturateAndTint(arrow.Art, P.silverEdge)
        end
    end
    local fs = btn.text or btn.Text or (btn.GetFontString and btn:GetFontString())
    if NS.IsSafeObject(fs) then
        if fs.SetTextColor then
            fs:SetTextColor(NS.UnpackColor(P.boneText))
        end
        if fs.SetFont then
            pcall(fs.SetFont, fs, NS.Media.Fonts.Body, 12, "")
        end
    end
end

local function SkinQuestLogHeader(hdr)
    if not NS.IsSafeObject(hdr) then
        return
    end
    local bt = hdr.ButtonText
    if NS.IsSafeObject(bt) then
        if bt.SetTextColor then
            bt:SetTextColor(NS.UnpackColor(SECTION_HEADER_COLOR))
        end
        if bt.SetFont then
            pcall(bt.SetFont, bt, NS.Media.Fonts.Header, 13, "")
        end
    end
    for _, field in ipairs({ "CollapseIcon", "ExpandIcon", "CollapseButton" }) do
        local obj = hdr[field]
        if NS.IsSafeObject(obj) then
            if obj.GetObjectType and obj:GetObjectType() == "Texture" then
                NS.DesaturateAndTint(obj, P.silverEdge)
            elseif obj.GetNormalTexture then
                NS.DesaturateAndTint(obj:GetNormalTexture(), P.silverEdge)
            end
        end
    end
    if hdr.GetNormalTexture then
        NS.DesaturateAndTint(hdr:GetNormalTexture(), P.ironTint)
    end
    if hdr.GetRegions then
        local regs = { hdr:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                NS.DesaturateAndTint(r, P.silverEdge)
            end
        end
    end
end

local function SkinQuestLogTitle(row)
    if not NS.IsSafeObject(row) then
        return
    end
    if NS.IsSafeObject(row.Check) then
        NS.DesaturateAndTint(row.Check, P.amethyst)
    end
    if NS.IsSafeObject(row.Checkbox) and NS.IsSafeObject(row.Checkbox.Check) then
        NS.DesaturateAndTint(row.Checkbox.Check, P.amethyst)
    end
    if row.GetRegions then
        local regs = { row:GetRegions() }
        for i = 1, #regs do
            local r = regs[i]
            if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "FontString" then
                if r ~= row.Text and r.GetTextColor then
                    local cr, cg, cb = r:GetTextColor()
                    if not NS.IsSecret(cr) and type(cr) == "number" and NS.IsDarkInkColor(cr, cg, cb) then
                        r:SetTextColor(NS.UnpackColor(P.ashText))
                    end
                end
            end
        end
    end
end

local function RefreshQuestLogRows()
    if InCombatLockdown and InCombatLockdown() then
        return
    end
    local qmf = _G.QuestMapFrame
    local qf = qmf and qmf.QuestsFrame
    if not NS.IsSafeObject(qf) then
        return
    end
    if qf.headerFramePool and qf.headerFramePool.EnumerateActive then
        for hdr in qf.headerFramePool:EnumerateActive() do
            SkinQuestLogHeader(hdr)
        end
    end
    if qf.titleFramePool and qf.titleFramePool.EnumerateActive then
        for row in qf.titleFramePool:EnumerateActive() do
            SkinQuestLogTitle(row)
        end
    end
    if qf.Contents and qf.Contents.GetChildren then
        local kids = { qf.Contents:GetChildren() }
        for i = 1, #kids do
            local k = kids[i]
            if NS.IsSafeObject(k) then
                if k.CollapseIcon or k.ExpandIcon or k.ButtonText then
                    SkinQuestLogHeader(k)
                elseif k.Check or k.Checkbox or k.questID then
                    SkinQuestLogTitle(k)
                end
            end
        end
    end
    if qf.Contents and NS.IsSafeObject(qf.Contents.StoryHeader) then
        SkinQuestLogHeader(qf.Contents.StoryHeader)
    end
    if NS.IsSafeObject(qf.SearchBox) then
        local sb = qf.SearchBox
        for _, part in ipairs({ "Left", "Middle", "Right" }) do
            if NS.IsSafeObject(sb[part]) and sb[part].SetAlpha then
                sb[part]:SetAlpha(0)
            end
        end
        if sb.SetTextColor then
            sb:SetTextColor(NS.UnpackColor(P.boneText))
        end
        if not navStyled[sb] then
            navStyled[sb] = true
            local sbg = NS.ApplyGothicBackdrop(sb, {
                bgFile = WHITE_TEX,
                edgeFile = WHITE_TEX,
                bg = { 0.058, 0.044, 0.082, 0.96 },
                border = READING_PANE_EDGE,
                edgeSize = 1,
                inset = 0,
                levelOffset = -1,
            })
            if sbg and sbg.SetBackdropBorderColor then
                sb:HookScript("OnEditFocusGained", function()
                    sbg:SetBackdropBorderColor(NS.UnpackColor(P.amethyst))
                end)
                sb:HookScript("OnEditFocusLost", function()
                    sbg:SetBackdropBorderColor(NS.UnpackColor(READING_PANE_EDGE))
                end)
            end
        end
    end
    local countFs = qf.QuestLogCount or (qmf.QuestsFrame and qmf.QuestsFrame.QuestLogCount) or _G.QuestLogCount
    if NS.IsSafeObject(countFs) then
        if countFs.SetTextColor then
            countFs:SetTextColor(NS.UnpackColor(P.ashText))
        end
        if countFs.SetFont then
            pcall(countFs.SetFont, countFs, NS.Media.Fonts.Body, 11, "")
        end
    end
    if NS.IsSafeObject(qf.ScrollBar) then
        SkinScrollBar(qf.ScrollBar)
    end
    if NS.IsSafeObject(qf.ScrollFrame) and NS.IsSafeObject(qf.ScrollFrame.ScrollBar) then
        SkinScrollBar(qf.ScrollFrame.ScrollBar)
    end
end

local function SkinWorldMapAndQuestLog()
    local wm = _G.WorldMapFrame
    if not NS.IsSafeObject(wm) then
        return
    end

    -- Mute Blizzard's inner metal BorderFrame so there are no double borders
    local bf = wm.BorderFrame
    if NS.IsSafeObject(bf) then
        if bf.NineSlice then
            NS.MuteNineSlice(bf.NineSlice)
        end
        for _, field in ipairs({ "Bg", "Background", "TitleBg", "TopTileStreaks" }) do
            if NS.IsSafeObject(bf[field]) and bf[field].SetAlpha then
                bf[field]:SetAlpha(0)
            end
        end
        local title = (bf.TitleContainer and bf.TitleContainer.TitleText) or bf.TitleText
        if NS.IsSafeObject(title) then
            title:SetTextColor(NS.UnpackColor(P.boneText))
            if title.SetFont then
                pcall(title.SetFont, title, NS.Media.Fonts.Header, 15, "")
            end
            if title.SetShadowColor then
                title:SetShadowColor(0, 0, 0, 0.95)
                title:SetShadowOffset(1, -1)
            end
        end
        if wm._grimoireBg and not wm._grimoireBg._grimoireMapHeader then
            local strip = wm._grimoireBg:CreateTexture(nil, "ARTWORK", nil, 1)
            strip:SetColorTexture(NS.UnpackColor(P.headerStrip))
            strip:SetPoint("TOPLEFT", wm._grimoireBg, "TOPLEFT", 5, -5)
            strip:SetPoint("TOPRIGHT", wm._grimoireBg, "TOPRIGHT", -5, -5)
            strip:SetHeight(24)
            local rule = wm._grimoireBg:CreateTexture(nil, "OVERLAY", nil, 2)
            rule:SetHeight(1)
            rule:SetPoint("TOPLEFT", strip, "BOTTOMLEFT", 4, 0)
            rule:SetPoint("TOPRIGHT", strip, "BOTTOMRIGHT", -4, 0)
            rule:SetColorTexture(NS.UnpackColor(P.voidViolet, 0.85))
            wm._grimoireBg._grimoireMapHeader = strip
        end
        if NS.IsSafeObject(bf.CloseButton) then
            NS.SkinCloseButton(bf.CloseButton)
        end
        local mmf = bf.MaximizeMinimizeFrame
        if NS.IsSafeObject(mmf) then
            for _, bname in ipairs({ "MaximizeButton", "MinimizeButton" }) do
                local b = mmf[bname]
                if NS.IsSafeObject(b) then
                    for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
                        if type(b[m]) == "function" then
                            NS.DesaturateAndTint(b[m](b), P.silverEdge)
                        end
                    end
                end
            end
        end
    end

    -- Hairline obsidian bezel framing the warm map parchment cleanly
    local sc = wm.ScrollContainer
    if NS.IsSafeObject(sc) and not navStyled[sc] then
        navStyled[sc] = true
        NS.ApplyGothicBackdrop(sc, {
            bgFile = WHITE_TEX,
            edgeFile = WHITE_TEX,
            bg = { 0.058, 0.044, 0.082, 0.0 },
            border = READING_PANE_EDGE,
            edgeSize = 1,
            inset = 0,
            pad = 1,
            levelOffset = 2,
        })
    end

    -- World | Continent | Zone NavBar (remove bright red/brown stone & yellow arrows)
    local nav = wm.NavBar
    if NS.IsSafeObject(nav) then
        if NS.IsSafeObject(nav.inset) then
            NS.MuteNineSlice(nav.inset.NineSlice)
            if NS.IsSafeObject(nav.inset.Bg) then nav.inset.Bg:SetAlpha(0) end
        end
        if NS.IsSafeObject(nav.overlay) then
            nav.overlay:SetAlpha(0)
        end
        if nav.GetRegions then
            local regs = { nav:GetRegions() }
            for i = 1, #regs do
                local r = regs[i]
                if NS.IsSafeObject(r) and r.GetObjectType and r:GetObjectType() == "Texture" then
                    NS.DesaturateAndTint(r, P.ironTint)
                end
            end
        end
        local function SkinAllNavButtons()
            if type(nav.navList) == "table" then
                for i = 1, #nav.navList do
                    SkinNavButton(nav.navList[i])
                end
            end
            if nav.home then SkinNavButton(nav.home) end
            if nav.overflow then SkinNavButton(nav.overflow) end
        end
        SkinAllNavButtons()
        if not navStyled[nav] then
            navStyled[nav] = true
            NS.SafeHook(nav, "Refresh", SkinAllNavButtons)
            NS.SafeHook("NavBar_AddButton", function(bar)
                if bar == nav then SkinAllNavButtons() end
            end)
        end
    end

    -- SidePanelToggle (bright yellow collapse/expand arrow on bottom-right of map)
    local spt = wm.SidePanelToggle
    if NS.IsSafeObject(spt) then
        for _, bname in ipairs({ "OpenButton", "CloseButton" }) do
            local b = spt[bname]
            if NS.IsSafeObject(b) then
                for _, m in ipairs({ "GetNormalTexture", "GetPushedTexture", "GetDisabledTexture" }) do
                    if type(b[m]) == "function" then
                        NS.DesaturateAndTint(b[m](b), P.silverEdge)
                    end
                end
            end
        end
    end

    -- Map filter/tracking dropdown buttons (leave Questie/third-party pins untouched)
    if type(wm.overlayFrames) == "table" then
        for i = 1, #wm.overlayFrames do
            local of = wm.overlayFrames[i]
            if NS.IsSafeObject(of) then
                for _, field in ipairs({ "Background", "Border", "Arrow" }) do
                    if NS.IsSafeObject(of[field]) then
                        NS.DesaturateAndTint(of[field], field == "Arrow" and P.silverEdge or P.ironTint)
                    end
                end
            end
        end
    end

    -- QuestMapFrame.QuestsFrame (right-side quest log panel)
    local qmf = _G.QuestMapFrame
    local qf = qmf and qmf.QuestsFrame
    if NS.IsSafeObject(qf) then
        StripParchment(qf)
        if qf.BorderFrame and qf.BorderFrame.NineSlice then
            NS.MuteNineSlice(qf.BorderFrame.NineSlice)
        end
        if NS.IsSafeObject(qf.Background) then
            qf.Background:SetAlpha(0)
        end
        if not navStyled[qf] then
            navStyled[qf] = true
            local qbg = NS.ApplyGothicBackdrop(qf, {
                bgFile = WHITE_TEX,
                edgeFile = WHITE_TEX,
                bg = READING_PANE_BG,
                border = READING_PANE_EDGE,
                edgeSize = 1,
                inset = 0,
                levelOffset = -1,
            })
            if qbg then
                local div = qbg:CreateTexture(nil, "OVERLAY", nil, 2)
                div:SetWidth(1)
                div:SetPoint("TOPLEFT", qbg, "TOPLEFT", 0, 0)
                div:SetPoint("BOTTOMLEFT", qbg, "BOTTOMLEFT", 0, 0)
                div:SetColorTexture(NS.UnpackColor(P.voidViolet, 0.70))
            end
            qf:HookScript("OnShow", RefreshQuestLogRows)
        end
        RefreshQuestLogRows()
        NS.SafeHook("QuestLogQuests_Update", RefreshQuestLogRows)
    end
    if NS.IsSafeObject(wm) and not navStyled[wm] then
        navStyled[wm] = true
        wm:HookScript("OnShow", function()
            RefreshQuestLogRows()
            if NS.IsSafeObject(wm.NavBar) then
                if type(wm.NavBar.navList) == "table" then
                    for i = 1, #wm.NavBar.navList do
                        SkinNavButton(wm.NavBar.navList[i])
                    end
                end
                if wm.NavBar.home then SkinNavButton(wm.NavBar.home) end
            end
        end)
    end
end

NS:RegisterModule("panels", function()
    -- Sync cached locals with active theme applied at PLAYER_LOGIN
    READING_BORDER_IRON = P.borderIron
    READING_BG_SLATE = P.bgSlate
    READING_PANE_BG = P.paneBg
    READING_PANE_EDGE = P.paneEdge
    SECTION_HEADER_COLOR = P.sectionHeader

    for i = 1, #CORE_PANELS do
        SkinNamedPanel(CORE_PANELS[i])
    end
    SkinWorldMapAndQuestLog()

    for i = 1, 13 do
        local bag = _G["ContainerFrame" .. i]
        if NS.IsSafeObject(bag) then
            NS.SkinWindow(bag, {
                bg = { 1.0, 1.0, 1.0, 0.98 },
                border = READING_BORDER_IRON,
                edgeSize = 14,
                inset = 4,
                padL = 6,
                padR = 6,
                padT = 10,
                padB = 6,
                headerLine = false,
            })
            EnsureOpaqueBacking(bag)
            DecorateReadingHeader(bag)
            NudgeFrameOffset(bag.PortraitContainer, 5, 7)
            SkinBagSlots(bag)
            NS.SafeHook(bag, "UpdateItems", SkinBagSlots)
        end
    end
    NS.SafeHook("ContainerFrame_Update", function(bag)
        SkinBagSlots(bag)
    end)

    SkinObjectiveTracker()
    if _G.ObjectiveTrackerFrame then
        NS.SafeHook(_G.ObjectiveTrackerFrame, "Update", SkinObjectiveTracker)
    end
    NS.SafeHook("ObjectiveTracker_Update", SkinObjectiveTracker)

    SkinQuestAndGossipPanels()

    for addonName, frameNames in pairs(LOD_PANELS) do
        HookLOD(addonName, frameNames)
    end
end)
