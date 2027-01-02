# GrimoireUI

Gothic dark Warlock UI reskin for **World of Warcraft Forever** (`## Interface: 16001`) using the **Shadow / Soul Shard** palette, custom `.tga` textures, and bundled static gothic `.ttf` fonts.

Scopes strictly to Blizzard UI elements (third-party addons like `Auctionator` and `Questie` are left untouched).

## Features
- **Gothic Typography** — Bundled static `GothicHeader.ttf` & `GothicBody.ttf` with bone/ash text and semantic/rarity colors preserved.
- **Action Bars & End-Caps** — Wrought-iron button borders, amethyst hover/active glow, custom horned gargoyle end-caps muting Blizzard's gold gryphons, readable monochrome bone Micro Menu icons, and high-contrast amethyst XP / moonlit-blue Rested XP bars.
- **Unit Frames & Demon Portraits** — Custom rune portrait rings, `EliteWings`, emerald HP fallbacks (including Target-of-Target), and gothic Warlock pet portraits (`Imp`, `Voidwalker`, `Succubus`/`Sayaad`, `Felhunter`/`Observer`, `Felguard`/`Doomguard`, `Infernal`).
- **Minimap** — Cathedral rune ring with subtle GPU-only idle breathing pulse, visible Soul Shard settings button, and emanating hover shockwaves radiating across the map.
- **Reading Panels, Map & Bags** — Neutral pewter-iron frames, obsidian slate backgrounds, recessed header strips, framed close buttons, flat gothic buttons, violet scrollbar thumbs, dark-ink inline color lifting on `GossipFrame` / `QuestFrame`, cleaned-up `WorldMapFrame` & `QuestMapFrame`, and opaque combined/individual bags.
- **Config Popup (`/grimoire`)** — Grouped gothic toggles with custom amethyst gem pips, `Esc` support, dirty-state `Reload UI *` indicator, and `Blizzard Castbar` auto/on/off cycling.

## Slash Commands
- `/grimoire` or `/gui` — Open/close the settings popup (includes **Theme** selector & **Upper Action-Bar Tray** toggle)
- `/grimoire theme <shadow|fel|ember|blood>` — Switch palette (`/reload` applies)
- `/grimoire toggle <module>` — Toggle a module (`fonts`, `actionBars`, `endCaps`, `upperBarTray`, `unitFrames`, `demonPortraits`, `minimap`, `tooltips`, `chat`, `panels`, `castBar`)
- `/grimoire inspect` — Inspect the frame under the cursor
- `/grimoire bars` — Dump action-bar parent & end-cap diagnostics
- `/grimoire errors` — Show deduplicated hook errors
- `/grimoire test` — Run built-in assert-based unit tests

## Install & Develop
```bash
make test      # Run off-client static checks (python3 + Pillow) and luacheck if installed
make install   # Verify and sync GrimoireUI/ to WoW Forever AddOns directory
make build     # Verify and package dist/GrimoireUI-<version>.zip
make clean     # Remove dist/ and __pycache__/

# Override target directory (DEST must end in .../GrimoireUI — install.sh uses rsync --delete)
make install DEST="/path/to/Interface/AddOns/GrimoireUI"
# Or pass the parent AddOns folder via env var (appends /GrimoireUI automatically)
WOW_ADDONS_DIR="/path/to/Interface/AddOns" make install

# Optional Lua 5.1 static linting (Ubuntu/Debian)
sudo apt install -y lua-check lua5.1
```

- **Default install path assumption:** `make install` defaults to Linux + Steam Proton (`~/.local/share/Steam/steamapps/compatdata/3174032565/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_/Interface/AddOns/GrimoireUI`). Pass `DEST` or `WOW_ADDONS_DIR` on other setups or different Steam compatdata IDs.
- Editing `.lua` files only requires `/reload` in-game.
- Adding or modifying `.tga`, `.ttf`, or `.toc` files requires a full WoW client restart.

## Repo Layout
- `GrimoireUI/` — Clean shipping addon folder (`.toc`, `.lua`, `.tga`, `.ttf` only)
- `Makefile` — Test, install, package (`dist/`), and clean targets
- `.luacheckrc` — Lua 5.1 + WoW Forever lint config (auto-run by `make test` when `luacheck` is installed)
- `AGENTS.md` — Repo rules, architecture, and WoW Forever `16001` constraints
- `scripts/install.sh` — Cleanly syncs `GrimoireUI/` into `Interface/AddOns/GrimoireUI`
- `scripts/verify_addon.py` — Checks TGA format/alpha/8-slice orientation, static TTF headers, glyph coverage, folder cleanliness, TOC case sensitivity, and `16001` Lua guardrails
- `.github/workflows/ci-release.yml` — Runs `make test` + headless `wowless` (`wowf` / `16001`) on pushes/PRs; on unreleased `## Version:` or `v*` tag push, resolves the CurseForge Project ID from `vars.CF_PROJECT_ID` or `## X-Curse-Project-ID:` in `GrimoireUI.toc` and publishes via `BigWigsMods/packager@v2.7.0`
