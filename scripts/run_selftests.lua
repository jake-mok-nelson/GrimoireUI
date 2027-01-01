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

-- Perceptual helpers matching GrimoireBg.tga avg opaque RGB (0.097)
local function srgbToLin(c)
    if c <= 0.04045 then return c / 12.92 end
    return ((c + 0.055) / 1.055) ^ 2.4
end
local function relLum(c)
    return 0.2126 * srgbToLin(c[1]) + 0.7152 * srgbToLin(c[2]) + 0.0722 * srgbToLin(c[3])
end
local function wcag(a, b)
    local l1, l2 = relLum(a), relLum(b)
    if l1 < l2 then l1, l2 = l2, l1 end
    return (l1 + 0.05) / (l2 + 0.05)
end
local function toOKLab(c)
    local r, g, b = srgbToLin(c[1]), srgbToLin(c[2]), srgbToLin(c[3])
    local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
    local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
    local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
    return
        0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
        1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
        0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
end
local function deltaEOK(a, b)
    local l1, a1, b1 = toOKLab(a)
    local l2, a2, b2 = toOKLab(b)
    return math.sqrt((l1 - l2) ^ 2 + (a1 - a2) ^ 2 + (b1 - b2) ^ 2)
end

-- Exercise self-tests under every theme so palette regressions fail CI immediately
local allOk = true
for _, tk in ipairs(NS.ThemeOrder) do
    NS.ApplyTheme(tk)
    local p = NS.Palette
    local s = p.bgSlate
    assert(math.max(s[1], s[2], s[3]) - math.min(s[1], s[2], s[3]) <= 0.12, tk .. " bgSlate too tinted")
    local h, x = p.healthGreen, p.xpFill
    assert(math.abs(h[1] - x[1]) + math.abs(h[2] - x[2]) + math.abs(h[3] - x[3]) >= 0.35, tk .. " xpFill too close to healthGreen")
    local effBg = { s[1] * 0.097, s[2] * 0.097, s[3] * 0.097 }
    assert(deltaEOK(p.amethyst, p.crimson) >= 0.12, tk .. " amethyst too close to crimson")
    assert(wcag(p.smokeText, effBg) >= 4.5, tk .. " smokeText below AA on GrimoireBg")
    assert(wcag(p.smokeText, p.paneBg) >= 4.5, tk .. " smokeText below AA on paneBg")
    assert(wcag(p.smokeText, p.headerStrip) >= 4.5, tk .. " smokeText below AA on headerStrip")
    assert(wcag(p.amethyst, effBg) >= 4.5, tk .. " amethyst below AA on GrimoireBg")
    assert(wcag(p.crimson, effBg) >= 4.5, tk .. " crimson below AA on GrimoireBg")
    _G.GrimoireUIDB = { enabled = true, theme = tk, modules = {} }
    if not NS:RunSelfTests() then
        allOk = false
    end
end
if not allOk then
    os.exit(1)
end
print("SELFTESTS OK across " .. tostring(#NS.ThemeOrder) .. " themes")
