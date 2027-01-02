# AGENTS.md

Instructions for coding agents working on **GrimoireUI**, a standalone Gothic Dark Warlock UI reskin (**Shadow / Soul Shard** palette) for **World of Warcraft Forever (`## Interface: 16001`)**.

## Repository Structure
- `GrimoireUI/` — **Clean shipping addon folder.** Contains **only** `.toc`, `.lua`, `.tga`, and `.ttf` files. Never place scripts, docs, PNGs, JPGs, or scratch files inside `GrimoireUI/`.
  - `GrimoireUI.toc` — Load order (`## Interface: 16001`, `SavedVariables: GrimoireUIDB`).
  - `Core.lua` — `NS.Themes` (`shadow`, `fel`, `ember`, `blood`), in-place `NS.ApplyTheme`, `NS.ColorHex`, `NS.FormatTitle`, `NS.ShouldSkinCastBar`, media paths, defaults, pure helpers, combat deferral queue, deduplicated `NS.RecordError`, `/grimoire` config popup, slash commands (`/grimoire theme`, `toggle`, `castbar`, `casttest`, `inspect`, `bars`, `errors`, `test`).
  - `SkinHelpers.lua` — Shared `16001`-safe primitives (`IsSecret`, `IsSafeObject`, `SafeIsShown`, `SafeString`, `SafeHook`, `DesaturateAndTint`, `ApplyGothicBackdrop` with `HeaderCrest` & `VignetteGlow`, `SkinWindow` with taint-safe open settle fade, `SkinCloseButton`, `SkinStatusBar`, `SkinActionButton` with recessed `slotBg` sockets & desaturated hover/checked/pushed glow tinting, `FixHotKeyGlyph`, `StyleFlatButton`, `AddCornerTicks`, theme-specific `AttachBreathe`) and `NS.WHITE_TEX`.
  - `Modules/Fonts.lua` — Static gothic font swaps & bone/ash recoloring on `FontObject`s.
  - `Modules/ActionBars.lua` — Action bar buttons, unified bottom gothic plinth rail (`GrimoireUIBottomPlinth`) with ambient scrolling `CastBarEnergy` top strip, toggleable upper-bar backing trays (`upperBarTray`), inward-anchored mute+overlay gargoyle end-caps with breathing `EndCap_Eyes.tga` mask (right side mirrors `EndCap_Left.tga` via `SetTexCoord(1, 0, 0, 1)`), readable bone Micro Menu icons, XP / Rested XP styling & protection, `EditMode` hooks, `/grimoire bars`.
  - `Modules/UnitFrames.lua` — Unit/pet frames, emerald HP fallbacks (including ToT), 6 classic Warlock demon portraits (`Imp`, `Voidwalker`, `Succubus`, `Felhunter`, `FelDemon`, `Infernal`), `EliteWings`, aura borders.
  - `Modules/CastBar.lua` — Toggleable animated Soulforge Rite cast bar (registers `"castBar"`, independent of `"unitFrames"`), suppresses all 4 WoW Forever cast bar frames (`PlayerCastingBarFrame`, `CastingBarFrame`, `OverlayPlayerCastingBarFrame`, `GamepadPlayerCastingBarFrame`) via `OnShow` + re-entrancy-guarded `hooksecurefunc(bar, "SetAlpha", ...)`, draggable anchor persisted in `GrimoireUIDB.castBarPos` (`IsCastBarUnlocked`, `SetCastBarUnlocked`, `ResetCastBarPosition`), `/grimoire castbar [move|lock|reset]`, `/grimoire casttest [cast|channel|interrupt]`.
  - `Modules/Minimap.lua` — `MinimapRing` rune-breath idle pulse, visible Soul Shard settings button, GPU-only emanating hover ripples & rune surge (gated by `animations` with static hover fallback).
  - `Modules/TooltipsAndChat.lua` — Tooltips, chat editboxes/tabs, `StaticPopup1..4`, `DropDownList1..3`, `Blizzard_Menu`.
  - `Modules/Panels.lua` — Reading panels (`QuestFrame`, `GossipFrame`, `QuestLogPopupDetailFrame`, `ItemTextFrame`), shared `TintBtnStateTextures`, semantic `SkinReadingButton` variants (`"danger"`/`"secondary"`/`"primary"` on `QuestMapFrame.DetailsFrame` & `QuestLogPopupDetailFrame`), inline dark-ink lifting, `WorldMapFrame` & `QuestMapFrame`, bags (`ContainerFrameCombinedBags` / `ContainerFrame1..13`), `ObjectiveTrackerFrame`, LOD panels.
  - `Media/Fonts/` — Static SIL OFL 1.1 TTFs (`GothicHeader.ttf` Almendra, `GothicBody.ttf` Alegreya Sans Medium) + `OFL.txt`.
  - `Media/Textures/` — 31 uncompressed 32-bit RGBA `.tga` textures (power-of-two, neutral grayscale / white alpha masks for theme tinting, exact Linux case).
- `scripts/verify_addon.py` — Stdlib-only off-client verifier (TGAs, 8-slice orientation, static TTFs, font glyph `cmap` coverage, clean folder, TOC case sensitivity, Lua balance & `16001` anti-patterns).
- `scripts/run_selftests.lua` — Lua 5.1 runner executing `NS:RunSelfTests()` plus theme invariants (`bgSlate` channel spread `<= 0.12`, `xpFill` distinct from `healthGreen`, `amethyst` vs `crimson` OKLab `ΔE_OK >= 0.12`, and WCAG AA `>= 4.5:1` for `smokeText`, `amethyst`, and `crimson` on rendered `GrimoireBg.tga`) across all 4 themes.
- `scripts/install.sh` — Syncs `GrimoireUI/` to WoW Forever `_forever_/Interface/AddOns/GrimoireUI` (supports path arg or `WOW_ADDONS_DIR`).
- `.github/workflows/ci-release.yml` — Runs `make test` + headless `wowless` (`wowf` / `16001`; matches `ADDON_LOADED` `true|false`). On `main` push with an unreleased `## Version:` (or manual `v*` tag push), resolves the CurseForge Project ID from `vars.CF_PROJECT_ID` (override) or `## X-Curse-Project-ID:` in `GrimoireUI.toc`, creates/pushes an annotated `v<version>` tag, and publishes via `BigWigsMods/packager` `v2.7.0`.
- `Makefile` — Entry point (`test`, `install`, `build`, `clean`).
- `.luacheckrc` — WoW Lua 5.1 lint config (auto-run by `make test` when `luacheck` is installed).
- `.pkgmeta` — Packaging config (ignores repo metadata/scripts; `GrimoireUI/` ships cleanly).

## Commands
```bash
make test      # Run verify_addon.py, run_selftests.lua (if lua5.1/lua installed), and luacheck (if installed)
make install   # Verify and sync GrimoireUI/ to WoW Forever AddOns dir
make build     # Verify and build dist/GrimoireUI-<version>.zip
make clean     # Remove dist/ and scripts/__pycache__
```
- **Reload vs restart:** `.lua`-only edits apply with `/reload` in-game. Adding/modifying `.tga`, `.ttf`, or `.toc` requires a **full WoW client restart**.
- **Verify after every change:** Always run `make test` (and `make install` when updating the live Proton client). Note explicitly if no host `lua`/`luacheck` binary is available so runtime checks remain in-game.

## Scope & Style
- **Blizzard UI only:** Leave third-party addons (`Auctionator`, `Questie`, `Bobber's Trail`, etc.) untouched unless explicitly asked.
- **Smallest complete change:** Reuse helpers/constants from `SkinHelpers.lua` instead of duplicating local colors or button chrome. Keep semantic colors (quest difficulty, item rarity, hostile red, rested blue, emerald health) intact.
- **Exact file casing:** Linux/Proton paths are case-sensitive; match `.toc` and `Media/` paths identically.
- **Keep `AGENTS.md` current:** Whenever you notice drift between `AGENTS.md` and the repo (files, asset counts, helpers, slash commands, rules, or CI), update `AGENTS.md` in the same change.

## WoW Forever (`16001` / 12.0-Engine) Rules & Gotchas
1. **Never mutate Blizzard global tables/strings/colors.** Calling `NORMAL_FONT_COLOR:SetRGB(...)` or rewriting global strings (`RANGE_INDICATOR`, `NORMAL_QUEST_DISPLAY`) taints combat execution (e.g., `BuffFrame.lua:1437` secret-table error storm). Recolor `FontObject`s or rendered `FontString`s directly.
2. **No custom fields or `HookScript` on secure combat frames.** Store state for aura buttons, unit frames, `ActionButton*`, and XP bars in **local weak-keyed tables** (`setmetatable({}, { __mode = "k" })`). Route `hooksecurefunc` callbacks through `NS.SafeHook` (`pcall` → `NS.RecordError`).
3. **Guard every secret value & measurement.** Wrap `IsForbidden()`, `IsShown()`, `GetName()`, `GetAtlas()`, `GetTexture()`, `GetAlpha()`, `GetText()`, `GetStatusBarColor()`, and geometry calls with `NS.IsSecret` / `NS.SafeIsShown` / `NS.SafeString` / `pcall`-guarded `SafeMeasure`. Skip `EnumerateFrames()` scans and bag-slot skinning during `InCombatLockdown()`, and always exclude `"nameplate"`.
4. **Lua traps:** Never write `ipairs({ _G.Foo, _G.Bar })` (stops at first `nil`); iterate string names instead. Never write `cond and boolExpr or true` (`false or true == true`). Keep matching Y offsets on paired `TOPLEFT`/`TOPRIGHT` anchors when calling `SetHeight`.
5. **Action-bar end-caps & bar scans:** Blizzard's gold gryphons (`UI-HUD-ActionBar-Gryphon-Left`/`Right`, `154×94`) use a **mute + overlay** pattern (`SetAlpha(0)` locked + separate `1:1` square overlay in `endCapSet`). Always keep `MicroMenu`, `*MicroButton`, and `ExhaustionTick` skipped in `ShouldSkipArtChild`, and keep `ExhaustionLevelFillBar` / `BarFrameTexture` in `xpProtected`, or `ScanBarArtTree()` will crush them to dark `P.ironTint`.
6. **Atlas-backed `StatusBar`s:** Pre-colored 12.0 atlases report `(1, 1, 1)` vertex color and turn solid white under `StatusBar.tga`; `NS.SkinStatusBar(bar, fallback)` applies the theme fallback only when `r, g, b > 0.94`. Check both `.healthbar`/`.manabar` and `.HealthBar`/`.ManaBar`.
7. **Themes, textures & tint multiplication:**
   - `NS.RegisterModule(name, initFn)` overwrites existing handlers — `CastBar.lua` must register `"castBar"`, never `"unitFrames"`.
   - `BackdropTemplate` rotates `edgeFile` Tiles `2` (Top) & `3` (Bottom) 90° CW — store **all 4 edge tiles vertically**.
   - `SetBackdropColor` multiplies texture RGB; passing dark colors onto `GrimoireBg.tga` crushes it to `#000000`. Keep `bgSlate` near-neutral (`shadow` `{ 1, 1, 1, 0.96 }`, other themes `~0.90–0.92`, channel spread `<= 0.12`) for `GrimoireBg.tga`, use neutral/aged-iron `borderIron` on neutral grayscale `GothicBorder.tga`, or `NS.WHITE_TEX` for flat lifted slate fills (`NS.PaneBg`).
   - Follow a 60–30–10 palette hierarchy: charcoal obsidian substrate, weathered iron/warm bone chrome + secondary brass/gold `sectionHeader`, vivid theme accent reserved for small emissive details, and `xpFill` kept distinct from `healthGreen`. Keep `UnpackColor` self-test assertions against fixed `NS.Themes.shadow` values so non-`shadow` themes pass.
   - All `.tga` files must be uncompressed 32-bit RGBA (`type=2, bpp=32`), power-of-two, zero green chroma residue.
8. **Static TTF fonts & missing glyphs:** Addon fonts must be static TrueType (`\x00\x01\x00\x00`, no `fvar`). `GothicBody.ttf` and `GothicHeader.ttf` lack `●` (`U+25CF`, used by `RANGE_INDICATOR`) and `▸`/`◄`/`►` (`U+25B8`/`U+25C4`/`U+25BA`). Use `•` (`U+2022`) or `·` (`U+00B7`) instead — `verify_addon.py` enforces this.
9. **Panels, gossip, bags & animations:**
   - Lift inline dark hex escapes (`|cff000000...|r`) via `LiftInlineDarkInk` on `GossipFrame` / `QuestFrame` text.
   - Never hide interactive containers like `DetailsFrame.BackFrame`.
   - `MinimalScrollBar` thumbs live on `sb.Track.Thumb`.
   - `ItemTextPrevPageButton`/`ItemTextNextPageButton` are icon buttons (use `SkinArrowButton`, not `SkinReadingButton`).
   - Bags need opaque `"BACKGROUND"` sublevel `-8` backing on the bag frame itself (sublevels `-7`/`-6` for header strip/rule) to stop `ObjectiveTrackerFrame` bleed-through.
   - Prefer zero-CPU GPU-only `parentFrame:CreateAnimationGroup()` + `anim:SetTarget(tex)` (via `NS.AttachBreathe`, gated by `animations`) over `OnUpdate` scripts.
10. **Licensing note:** The addon code and custom textures currently have no `LICENSE` file (all rights reserved by default). Bundled fonts in `GrimoireUI/Media/Fonts/` are licensed under **SIL Open Font License 1.1**.
