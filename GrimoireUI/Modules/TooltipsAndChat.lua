local _, NS = ...
local P = NS.Palette

---------------------------------------------------------------------------
-- Tooltips
---------------------------------------------------------------------------

local TOOLTIP_BORDER_PRIMARY   = NS.BorderIron
local TOOLTIP_BORDER_SECONDARY = { 0.56, 0.68, 0.48, 1.0 }

local function SkinTooltip(tt, borderColor)
    if not NS.IsSafeObject(tt) then
        return
    end
    if tt.NineSlice then
        NS.MuteNineSlice(tt.NineSlice)
    end
    NS.ApplyGothicBackdrop(tt, {
        bg = NS.BgSlate,
        border = borderColor or TOOLTIP_BORDER_PRIMARY,
        edgeSize = 12,
        inset = 4,
        pad = 4,
        levelOffset = -1,
    })
end

NS:RegisterModule("tooltips", function()
    local list = {
        { frame = _G.GameTooltip,         border = TOOLTIP_BORDER_PRIMARY },
        { frame = _G.ItemRefTooltip,      border = TOOLTIP_BORDER_PRIMARY },
        { frame = _G.ShoppingTooltip1,    border = TOOLTIP_BORDER_SECONDARY },
        { frame = _G.ShoppingTooltip2,    border = TOOLTIP_BORDER_SECONDARY },
        { frame = _G.EmbeddedItemTooltip, border = TOOLTIP_BORDER_SECONDARY },
    }
    for i = 1, #list do
        local entry = list[i]
        if NS.IsSafeObject(entry.frame) then
            SkinTooltip(entry.frame, entry.border)
            entry.frame:HookScript("OnShow", function(self)
                SkinTooltip(self, entry.border)
            end)
        end
    end

    NS.SafeHook("SharedTooltip_SetBackdropStyle", function(tooltip)
        if tooltip == _G.GameTooltip or tooltip == _G.ItemRefTooltip then
            SkinTooltip(tooltip, TOOLTIP_BORDER_PRIMARY)
        elseif tooltip == _G.ShoppingTooltip1 or tooltip == _G.ShoppingTooltip2 or tooltip == _G.EmbeddedItemTooltip then
            SkinTooltip(tooltip, TOOLTIP_BORDER_SECONDARY)
        end
    end)
end)

---------------------------------------------------------------------------
-- Chat, Static Popups & Menus
---------------------------------------------------------------------------

local function SkinChatEditBox(eb)
    if not NS.IsSafeObject(eb) or eb._grimoireSkinned then
        return
    end
    eb._grimoireSkinned = true

    local name = eb.GetName and eb:GetName()
    if name then
        for _, suffix in ipairs({ "Left", "Mid", "Right", "FocusLeft", "FocusMid", "FocusRight" }) do
            local tex = _G[name .. suffix]
            if NS.IsSafeObject(tex) and tex.SetAlpha then
                tex:SetAlpha(0)
            end
        end
    end

    local bg = NS.ApplyGothicBackdrop(eb, {
        bgFile = NS.WHITE_TEX,
        edgeFile = NS.WHITE_TEX,
        bg = NS.PaneBg,
        border = NS.PaneEdge,
        edgeSize = 1,
        inset = 0,
        levelOffset = -1,
    })

    if bg and bg.SetBackdropBorderColor then
        eb:HookScript("OnEditFocusGained", function()
            bg:SetBackdropBorderColor(NS.UnpackColor(P.amethyst))
        end)
        eb:HookScript("OnEditFocusLost", function()
            bg:SetBackdropBorderColor(NS.UnpackColor(NS.PaneEdge))
        end)
    end
end

local function SkinChatTab(tab)
    if not NS.IsSafeObject(tab) or tab._grimoireChatTab then
        return
    end
    tab._grimoireChatTab = true
    local name = tab.GetName and tab:GetName()
    if name then
        for _, suffix in ipairs({ "Left", "Middle", "Right", "SelectedLeft", "SelectedMiddle", "SelectedRight", "HighlightLeft", "HighlightMiddle", "HighlightRight" }) do
            local tex = _G[name .. suffix]
            if NS.IsSafeObject(tex) then
                NS.DesaturateAndTint(tex, P.ironTint)
            end
        end
    end
    local fs = tab.Text or (tab.GetFontString and tab:GetFontString())
    if NS.IsSafeObject(fs) and fs.SetFont then
        pcall(fs.SetFont, fs, NS.Media.Fonts.Body, 12, "")
    end
end

local function SkinPopup(popup)
    if not NS.IsSafeObject(popup) or popup._grimoireSkinned then
        return
    end
    NS.SkinWindow(popup, {
        bg = NS.BgSlate,
        border = TOOLTIP_BORDER_PRIMARY,
        edgeSize = 14,
        inset = 4,
        pad = 3,
        headerLine = false,
    })
    local name = popup.GetName and popup:GetName()
    if name then
        for i = 1, 4 do
            local b = _G[name .. "Button" .. i]
            if NS.IsSafeObject(b) then
                NS.StyleFlatButton(b, P.silverEdge, NS.PaneBg, P.amethyst)
            end
        end
    end
end

NS:RegisterModule("chat", function()
    for i = 1, 10 do
        SkinChatTab(_G["ChatFrame" .. i .. "Tab"])
        SkinChatEditBox(_G["ChatFrame" .. i .. "EditBox"])
    end

    for _, btnName in ipairs({ "QuickJoinToastButton", "ChatFrameChannelButton", "ChatFrameMenuButton" }) do
        local btn = _G[btnName]
        if NS.IsSafeObject(btn) and btn.GetRegions then
            local regs = { btn:GetRegions() }
            for r = 1, #regs do
                local tex = regs[r]
                if NS.IsSafeObject(tex) and tex.GetObjectType and tex:GetObjectType() == "Texture" then
                    NS.DesaturateAndTint(tex, P.ironTint)
                end
            end
        end
    end

    for i = 1, 4 do
        SkinPopup(_G["StaticPopup" .. i])
    end

    -- Legacy DropDownList1..3
    for i = 1, 3 do
        local dd = _G["DropDownList" .. i .. "Backdrop"] or _G["DropDownList" .. i .. "MenuBackdrop"]
        if NS.IsSafeObject(dd) then
            if dd.NineSlice then
                NS.MuteNineSlice(dd.NineSlice)
            end
            NS.ApplyGothicBackdrop(dd, {
                bg = NS.BgSlate,
                border = NS.BorderIron,
                edgeSize = 14,
                inset = 3,
                levelOffset = -1,
            })
        end
    end

    -- 12.0 Blizzard_Menu manager hook
    if _G.Menu and _G.Menu.GetManager then
        local mgr = _G.Menu.GetManager()
        if mgr and mgr.RegisterCallback then
            pcall(mgr.RegisterCallback, mgr, "Menu.OnMenuOpened", function(_, owner)
                if not NS.IsSafeObject(owner) then
                    return
                end
                if owner.GetOpenMenu then
                    local menuFrame = owner:GetOpenMenu()
                    if NS.IsSafeObject(menuFrame) then
                        if menuFrame.NineSlice then
                            NS.MuteNineSlice(menuFrame.NineSlice)
                        end
                        NS.ApplyGothicBackdrop(menuFrame, {
                            bg = NS.BgSlate,
                            border = NS.BorderIron,
                            edgeSize = 14,
                            inset = 3,
                            levelOffset = -1,
                        })
                    end
                end
            end, NS)
        end
    end
end)
