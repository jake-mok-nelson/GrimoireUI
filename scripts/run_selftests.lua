-- Minimal Lua 5.1 runner for GrimoireUI's built-in NS:RunSelfTests()
local function noop() end

local function stubFrame()
    return {
        RegisterEvent = noop,
        SetScript = noop,
        HookScript = noop,
        CreateTexture = function() return stubFrame() end,
        CreateFontString = function() return stubFrame() end,
    }
end

_G.CreateFrame = function() return stubFrame() end
_G.DEFAULT_CHAT_FRAME = { AddMessage = function(_, msg) print(msg) end }
_G.SlashCmdList = {}
_G.UIParent = stubFrame()
_G.UISpecialFrames = {}
_G.strtrim = function(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end
_G.strsplit = function(sep, s, max)
    local out = {}
    local start = 1
    local count = 1
    while (not max or count < max) do
        local i, j = s:find(sep, start, true)
        if not i then break end
        out[#out + 1] = s:sub(start, i - 1)
        start = j + 1
        count = count + 1
    end
    out[#out + 1] = s:sub(start)
    return unpack(out)
end
_G.C_AddOns = { IsAddOnLoaded = function() return false end }

local NS = {}
for _, file in ipairs({ "GrimoireUI/Core.lua", "GrimoireUI/SkinHelpers.lua" }) do
    local chunk, err = loadfile(file)
    if not chunk then
        error("Failed to load " .. file .. ": " .. tostring(err))
    end
    chunk("GrimoireUI", NS)
end

-- Exercise self-tests under every theme so palette regressions fail CI immediately
local allOk = true
for _, tk in ipairs(NS.ThemeOrder) do
    NS.ApplyTheme(tk)
    local s = NS.Palette.bgSlate
    assert(math.max(s[1], s[2], s[3]) - math.min(s[1], s[2], s[3]) <= 0.12, tk .. " bgSlate too tinted")
    local h, x = NS.Palette.healthGreen, NS.Palette.xpFill
    assert(math.abs(h[1] - x[1]) + math.abs(h[2] - x[2]) + math.abs(h[3] - x[3]) >= 0.35, tk .. " xpFill too close to healthGreen")
    _G.GrimoireUIDB = { enabled = true, theme = tk, modules = {} }
    if not NS:RunSelfTests() then
        allOk = false
    end
end
if not allOk then
    os.exit(1)
end
print("SELFTESTS OK across " .. tostring(#NS.ThemeOrder) .. " themes")
