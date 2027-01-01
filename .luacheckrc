-- Luacheck config for GrimoireUI (WoW Forever ## Interface: 16001 / Lua 5.1)
std = "lua51"
max_line_length = false

ignore = {
    "212", -- unused argument (common in WoW event/hook callbacks)
}

globals = {
    "GrimoireUI",
    "GrimoireUIDB",
    "SLASH_GRIMOIREUI1",
    "SLASH_GRIMOIREUI2",
    "SlashCmdList",
}

read_globals = {
    -- Core WoW globals & utilities
    "BackdropTemplateMixin", "C_AddOns", "C_Timer", "CreateFrame",
    "EnumerateFrames", "EventUtil", "GameTooltip", "GetCursorPosition",
    "GetMinimapShape", "GetMouseFoci", "GetMouseFocus", "GetTime", "InCombatLockdown",
    "IsAddOnLoaded", "ReloadUI", "UIParent", "UISpecialFrames",
    "UnitCastingInfo", "UnitChannelInfo", "UnitClassification", "UnitCreatureFamily", "UnitExists", "UnitGUID",
    "UnitIsUnit", "UnitName", "hooksecurefunc", "issecretvalue",
    "strsplit", "strtrim", "tinsert", "RANGE_INDICATOR", "MICRO_BUTTONS",
    "DEFAULT_CHAT_FRAME", "NORMAL_FONT_COLOR", "GameFontNormal",
    "GameFontNormalLarge", "GameFontHighlight", "GameFontHighlightSmall",
    "QuestInfoTitleHeader", "QuestInfoDescriptionHeader",
    "QuestInfoObjectivesHeader", "QuestInfoRewardsFrame",
    "ZoneTextFont", "SubZoneTextFont",
    -- Commonly referenced Blizzard frames
    "ActionButton1", "BagsBar", "CharacterFrame", "ContainerFrameCombinedBags",
    "DebuffFrame", "BuffFrame", "EditModeManagerFrame", "ExhaustionLevelFillBar",
    "ExhaustionTick", "FocusFrame", "FocusFrameToT", "GossipFrame",
    "ItemTextFrame", "ItemTextNextPageButton", "ItemTextPageText",
    "ItemTextPrevPageButton", "ItemTextScrollFrame", "MainActionBar",
    "MainMenuBar", "MainMenuBarArtFrame", "MainMenuBarArtFrameBackground",
    "MainMenuBarLeftEndCap", "MainMenuBarPageNumber", "MainMenuBarRightEndCap",
    "MainMenuExpBar", "MicroButtonAndBagsBar", "MicroButtonPortrait",
    "MicroMenu", "MicroMenuContainer", "Minimap", "MinimapCluster",
    "MinimapZoneText", "ObjectiveTrackerFrame", "PetFrame", "PlayerFrame",
    "QuestFrame", "QuestLogCount", "QuestLogPopupDetailFrame", "QuestMapFrame",
    "ReputationWatchBar", "StatusTrackingBarManager", "TargetFrame",
    "TargetFrameToT", "TimeManagerClockButton", "TimeManagerClockTicker",
    "WorldMapFrame", "Menu",
}
