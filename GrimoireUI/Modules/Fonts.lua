local _, NS = ...
local P = NS.Palette

local HEADER_FONTS = {
    "GameFontNormalHuge",
    "GameFontNormalLarge",
    "QuestTitleFont",
    "QuestTitleFontBlackShadow",
    "QuestFont_Huge",
    "QuestFont_Large",
    "QuestFont_Super_Huge",
    "QuestFont_Shadow_Huge",
    "ZoneTextFont",
    "SubZoneTextFont",
    "PVPInfoTextFont",
    "BossEmoteNormalHuge",
    "GameTooltipHeaderText",
    "SystemFont_Shadow_Large",
    "SystemFont_Shadow_Large2",
    "SystemFont_Huge1",
    "Fancy22Font",
    "Fancy24Font",
}

local BODY_FONTS = {
    "GameFontNormal",
    "GameFontNormalSmall",
    "GameFontNormalMed3",
    "GameFontHighlight",
    "GameFontHighlightSmall",
    "GameFontHighlightMedium",
    "GameFontDisable",
    "ChatFontNormal",
    "NumberFontNormal",
    "NumberFontNormalSmall",
    "NumberFontNormalLarge",
    "Tooltip_Med",
    "Tooltip_Small",
    "SystemFont_Med1",
    "SystemFont_Small",
    "QuestFont",
    "QuestFontNormalSmall",
    "QuestFont_Shadow_Small",
    "ItemTextFontNormal",
    "MailTextFontNormal",
    "InvoiceTextFontNormal",
}

-- Only replace Blizzard's default yellow-gold / dark-parchment font objects (never semantic green/red/rarity).
local RECOLOR_TO_BONE = {
    "GameFontNormalHuge",
    "GameFontNormalLarge",
    "GameFontNormalMed3",
    "GameFontNormal",
    "GameFontNormalSmall",
    "QuestTitleFont",
    "QuestTitleFontBlackShadow",
    "QuestFont_Huge",
    "QuestFont_Large",
    "QuestFont_Super_Huge",
    "QuestFont_Shadow_Huge",
    "DialogButtonNormalText",
    "GameTooltipHeaderText",
}

local RECOLOR_TO_ASH = {
    "QuestFont",
    "QuestFontNormalSmall",
    "QuestFont_Shadow_Small",
    "ItemTextFontNormal",
    "MailTextFontNormal",
    "InvoiceTextFontNormal",
}

local function SwapFont(objName, fontPath)
    local fo = _G[objName]
    if not fo or type(fo) ~= "table" or not fo.GetFont or not fo.SetFont then
        return
    end
    local _, size, flags = fo:GetFont()
    if size and size > 0 then
        pcall(fo.SetFont, fo, fontPath, size, flags or "")
    end
end

NS:RegisterModule("fonts", function()
    local headerPath = NS.Media.Fonts.Header
    local bodyPath = NS.Media.Fonts.Body

    for i = 1, #HEADER_FONTS do
        SwapFont(HEADER_FONTS[i], headerPath)
    end
    for i = 1, #BODY_FONTS do
        SwapFont(BODY_FONTS[i], bodyPath)
    end

    local br, bg, bb = NS.UnpackColor(P.boneText)
    for i = 1, #RECOLOR_TO_BONE do
        local fo = _G[RECOLOR_TO_BONE[i]]
        if fo and fo.SetTextColor then
            pcall(fo.SetTextColor, fo, br, bg, bb)
            if fo.SetShadowColor then
                pcall(fo.SetShadowColor, fo, 0, 0, 0, 0.9)
                pcall(fo.SetShadowOffset, fo, 1, -1)
            end
        end
    end

    local ar, ag, ab = NS.UnpackColor(P.ashText)
    for i = 1, #RECOLOR_TO_ASH do
        local fo = _G[RECOLOR_TO_ASH[i]]
        if fo and fo.SetTextColor then
            pcall(fo.SetTextColor, fo, ar, ag, ab)
            if fo.SetShadowColor then
                pcall(fo.SetShadowColor, fo, 0, 0, 0, 0.9)
                pcall(fo.SetShadowOffset, fo, 1, -1)
            end
        end
    end

    if ZoneTextFont and ZoneTextFont.SetTextColor then
        pcall(ZoneTextFont.SetTextColor, ZoneTextFont, br, bg, bb)
    end
    if SubZoneTextFont and SubZoneTextFont.SetTextColor then
        pcall(SubZoneTextFont.SetTextColor, SubZoneTextFont, NS.UnpackColor(P.amethyst))
    end
end)
