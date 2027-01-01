#!/usr/bin/env python3
"""Automated off-client verifier for GrimoireUI (WoW Forever 16001)."""
import os
import re
import struct
import sys
from PIL import Image

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDON_DIR = sys.argv[1] if len(sys.argv) > 1 else os.path.join(REPO_ROOT, "GrimoireUI")

EXPECTED_TGAS = {
    "GothicBorder.tga":       (512, 64,  True),
    "GothicBorderAccent.tga": (512, 64,  True),
    "GrimoireBg.tga":         (256, 256, False),
    "EndCap_Left.tga":        (256, 256, True),
    "EndCap_Right.tga":       (256, 256, True),
    "ButtonFrame.tga":        (128, 128, True),
    "ButtonFrameAccent.tga":  (128, 128, True),
    "ButtonPlate.tga":        (128, 32,  False),
    "ButtonGlow.tga":         (128, 128, True),
    "CornerOrnament.tga":     (64,  64,  True),
    "Divider.tga":            (256, 16,  True),
    "CastBarFinial.tga":      (128, 64,  True),
    "CastBarEnergy.tga":      (256, 32,  False),
    "CastBarSpark.tga":       (64,  64,  True),
    "CastBarRunes.tga":       (256, 32,  True),
    "MinimapRing.tga":        (512, 512, True),
    "MinimapRunes.tga":       (512, 512, True),
    "UnitFrameRing.tga":      (256, 256, True),
    "UnitFrameRingGems.tga":  (256, 256, True),
    "EliteWings.tga":         (256, 256, True),
    "StatusBar.tga":           (256, 32,  False),
    "CloseBtn.tga":            (64,  64,  True),
    "MinimapIcon.tga":         (128, 128, True),
    "Portrait_Imp.tga":        (128, 128, True),
    "Portrait_Voidwalker.tga": (128, 128, True),
    "Portrait_Succubus.tga":   (128, 128, True),
    "Portrait_Felhunter.tga":  (128, 128, True),
    "Portrait_FelDemon.tga":   (128, 128, True),
    "Portrait_Infernal.tga":   (128, 128, True),
}

EXPECTED_FONTS = ["GothicHeader.ttf", "GothicBody.ttf"]

failures = []


def check(cond, msg):
    if not cond:
        failures.append(msg)
        print(f"FAIL: {msg}")
    else:
        print(f"OK:   {msg}")


def verify_tgas():
    tex_dir = os.path.join(ADDON_DIR, "Media", "Textures")
    actual = sorted(f for f in os.listdir(tex_dir) if not f.startswith("."))
    check(set(actual) == set(EXPECTED_TGAS.keys()), f"Texture folder exact match ({len(actual)} files)")
    for name, (ew, eh, needs_alpha) in EXPECTED_TGAS.items():
        p = os.path.join(tex_dir, name)
        if not os.path.isfile(p):
            check(False, f"{name} exists")
            continue
        raw = open(p, "rb").read()
        img_type = raw[2]
        bpp = raw[16]
        check(img_type == 2 and bpp == 32, f"{name} uncompressed 32-bit TGA (type={img_type}, bpp={bpp})")
        im = Image.open(p)
        check(im.mode == "RGBA" and im.size == (ew, eh), f"{name} size {im.size} mode {im.mode} (expected {ew}x{eh} RGBA)")
        a = im.split()[3]
        amin, amax = a.getextrema()
        if needs_alpha:
            check(amin < 255 and amax > 200, f"{name} alpha range ({amin}..{amax})")
        else:
            check(amax > 200, f"{name} opaque range ({amin}..{amax})")

        # Green chroma-key residue check
        px = im.load()
        bad_green = 0
        for y in range(im.height):
            for x in range(im.width):
                r, g, b, al = px[x, y]
                if g > 200 and r < 80 and b < 80 and al > 40:
                    bad_green += 1
        check(bad_green == 0, f"{name} zero green chroma residue (found {bad_green})")

        # Exact WoW BackdropTemplate 8-slice orientation check for GothicBorder.tga:
        # Tiles 0 & 2 must be vertical-left (mean_x < 0.45); Tiles 1 & 3 vertical-right (mean_x > 0.55).
        if name == "GothicBorder.tga":
            tw = im.height
            means = []
            for ti in range(4):
                tile_a = im.crop((ti * tw, 0, (ti + 1) * tw, tw)).split()[3]
                tpx = tile_a.load()
                xs = [x / (tw - 1) for y in range(tw) for x in range(tw) if tpx[x, y] > 128]
                means.append(sum(xs) / len(xs) if xs else -1.0)
            check(means[0] < 0.49 and means[2] < 0.49 and means[1] > 0.51 and means[3] > 0.51 and abs(means[0] - means[2]) < 0.001 and abs(means[1] - means[3]) < 0.001,
                  f"GothicBorder 8-slice vertical edge orientation (mean_x={[round(m, 3) for m in means]})")


REQUIRED_GLYPHS = ["•", "·", "—", "–", "…", "×", "’", "‘", "“", "”"]
# Glyphs intentionally matched (never rendered) in Lua to replace missing font glyphs
ALLOWED_MATCH_ONLY_GLYPHS = {"●"}


def read_ttf_codepoints(data):
    nt = struct.unpack(">H", data[4:6])[0] if len(data) >= 6 else 0
    cmap_off = None
    for i in range(nt):
        base = 12 + i * 16
        if base + 16 > len(data):
            break
        tag, _, off, _ = struct.unpack(">4sIII", data[base:base + 16])
        if tag == b"cmap":
            cmap_off = off
            break
    if cmap_off is None:
        return set()
    _, nsub = struct.unpack(">HH", data[cmap_off:cmap_off + 4])
    cps = set()
    for i in range(nsub):
        _, _, soff = struct.unpack(">HHI", data[cmap_off + 4 + i * 8:cmap_off + 12 + i * 8])
        t = cmap_off + soff
        if t + 14 > len(data):
            continue
        fmt = struct.unpack(">H", data[t:t + 2])[0]
        if fmt == 4:
            segcount = struct.unpack(">H", data[t + 6:t + 8])[0] // 2
            end_codes = struct.unpack(f">{segcount}H", data[t + 14:t + 14 + 2 * segcount])
            start_codes = struct.unpack(f">{segcount}H", data[t + 16 + 2 * segcount:t + 16 + 4 * segcount])
            for s, e in zip(start_codes, end_codes):
                if s != 0xFFFF:
                    cps.update(range(s, e + 1))
    return cps


def verify_fonts():
    font_dir = os.path.join(ADDON_DIR, "Media", "Fonts")
    body_cps = set()
    for name in EXPECTED_FONTS:
        p = os.path.join(font_dir, name)
        if not os.path.isfile(p):
            check(False, f"{name} exists")
            continue
        data = open(p, "rb").read()
        ok_size = len(data) > 20000
        ok_magic = data[:4] == b"\x00\x01\x00\x00"
        nt = struct.unpack(">H", data[4:6])[0] if len(data) >= 6 else 0
        tags = [data[12 + i * 16:16 + i * 16] for i in range(nt) if 16 + i * 16 <= len(data)]
        ok_static = b"fvar" not in tags
        check(ok_size and ok_magic and ok_static, f"{name} static TTF ({len(data)} bytes, magic={data[:4]!r}, fvar={not ok_static})")
        cps = read_ttf_codepoints(data)
        missing = [ch for ch in REQUIRED_GLYPHS if ord(ch) not in cps]
        check(len(missing) == 0, f"{name} covers required glyphs (missing={missing})")
        if name == "GothicBody.ttf":
            body_cps = cps

    if body_cps:
        bad = []
        for root, _, files in os.walk(ADDON_DIR):
            for f in sorted(files):
                if not f.endswith(".lua"):
                    continue
                fp = os.path.join(root, f)
                rel = os.path.relpath(fp, ADDON_DIR)
                src = open(fp, encoding="utf-8").read()
                for m in re.finditer(r'(["\'])(?:\\.|(?!\1).)*\1', src):
                    lit = m.group(0)
                    for ch in lit[1:-1]:
                        if ord(ch) > 127 and ch not in ALLOWED_MATCH_ONLY_GLYPHS and ord(ch) not in body_cps:
                            bad.append(f"{rel}:{ch}({hex(ord(ch))})")
        check(len(bad) == 0, f"Lua non-ASCII string literals covered by GothicBody.ttf (missing={sorted(set(bad))})")


def verify_toc_and_cleanliness():
    # Ensure no symlinks or stray PNG, JPG, PY, or scratch files exist in GrimoireUI
    ALLOWED_EXTRA = {os.path.join("Media", "Fonts", "OFL.txt")}
    stray = []
    symlinks = []
    for root, dirs, files in os.walk(ADDON_DIR, followlinks=False):
        for d in list(dirs):
            dp = os.path.join(root, d)
            if os.path.islink(dp):
                symlinks.append(os.path.relpath(dp, ADDON_DIR))
                dirs.remove(d)
        for f in files:
            fp = os.path.join(root, f)
            rel = os.path.relpath(fp, ADDON_DIR)
            if os.path.islink(fp):
                symlinks.append(rel)
                continue
            ext = os.path.splitext(f)[1].lower()
            if ext not in (".toc", ".lua", ".tga", ".ttf") and rel not in ALLOWED_EXTRA:
                stray.append(rel)
    check(len(symlinks) == 0, f"Shipping folder has no symlinks (found={symlinks})")
    check(len(stray) == 0, f"Shipping folder clean (stray={stray})")

    toc_path = os.path.join(ADDON_DIR, "GrimoireUI.toc")
    check(os.path.isfile(toc_path), "GrimoireUI.toc exists")
    toc_raw = open(toc_path, "rb").read()
    check(b"\r\n" not in toc_raw, "GrimoireUI.toc uses LF line endings")
    lines = [ln.strip() for ln in toc_raw.decode("utf-8").splitlines() if ln.strip()]
    check(any(ln == "## Interface: 16001" for ln in lines), "TOC declares ## Interface: 16001")
    ver_lines = [ln for ln in lines if ln.startswith("## Version:")]
    check(len(ver_lines) == 1 and re.match(r"^## Version:\s+\d+\.\d+\.\d+$", ver_lines[0]) is not None,
          f"TOC declares single semver Version with space (found: {ver_lines!r})")
    for ln in lines:
        if ln.startswith("#"):
            continue
        rel = ln.replace("\\", os.sep)
        full = os.path.join(ADDON_DIR, rel)
        check(os.path.isfile(full), f"TOC entry exact-case exists: {ln}")


def strip_lua_comments_and_strings(src):
    out = []
    i, n = 0, len(src)
    while i < n:
        ch = src[i]
        # Long comment --[[ ... ]]
        if src[i:i + 4] == "--[[":
            end = src.find("]]", i + 4)
            i = n if end == -1 else end + 2
            continue
        # Line comment --
        if src[i:i + 2] == "--":
            nl = src.find("\n", i + 2)
            i = n if nl == -1 else nl
            continue
        # Double/single quoted string
        if ch in ('"', "'"):
            q = ch
            i += 1
            while i < n:
                if src[i] == "\\":
                    i += 2
                    continue
                if src[i] == q:
                    i += 1
                    break
                i += 1
            out.append("''")
            continue
        out.append(ch)
        i += 1
    return "".join(out)


def verify_lua_files():
    lua_files = []
    for root, _, files in os.walk(ADDON_DIR):
        for f in files:
            if f.endswith(".lua"):
                lua_files.append(os.path.join(root, f))
    lua_files.sort()
    check(len(lua_files) == 9, f"Expected 9 Lua files, found {len(lua_files)}")

    for path in lua_files:
        rel = os.path.relpath(path, ADDON_DIR)
        raw = open(path, encoding="utf-8").read()

        # Check asset path references resolve on disk (exact Linux case)
        for m in re.finditer(r"Interface\\\\AddOns\\\\GrimoireUI\\\\([A-Za-z0-9_\\\\.-]+)", raw):
            sub = m.group(1).replace("\\\\", os.sep)
            candidate = os.path.join(ADDON_DIR, sub)
            if not sub.endswith(".ttf") and not sub.endswith(".tga"):
                candidate += ".tga"
            # Skip directory prefix constants ending in slash
            if sub.endswith(os.sep):
                check(os.path.isdir(os.path.join(ADDON_DIR, sub)), f"{rel} dir path valid: {sub}")
            else:
                check(os.path.isfile(candidate), f"{rel} asset resolves: {sub}")

        # Also check FormatTexturePath("Name") calls in Core.lua
        for m in re.finditer(r'FormatTexturePath\("([^"]+)"\)', raw):
            nm = m.group(1)
            if nm.endswith(".tga"):
                # test case in Core.lua allowed if file exists
                nm_base = nm[:-4]
            else:
                nm_base = nm
            check(os.path.isfile(os.path.join(ADDON_DIR, "Media", "Textures", nm_base + ".tga")),
                  f"{rel} FormatTexturePath target exists: {nm_base}.tga")

        # Forbidden 16001 anti-patterns & Lua nil-hole trap
        cleaned = strip_lua_comments_and_strings(raw)
        check(re.search(r"(?<!:)\bSetRaidTarget\s*\(", cleaned) is None, f"{rel} has no SetRaidTarget")
        check(re.search(r"\bipairs\s*\(\s*\{\s*_G\.", cleaned) is None,
              f"{rel} has no ipairs({{_G...}}) nil-hole trap")
        mixed_ok = True
        for cm in re.finditer(r"\bCreateFrame\s*\(", raw):
            depth_p, j = 1, cm.end()
            while j < len(raw) and depth_p > 0:
                if raw[j] == "(":
                    depth_p += 1
                elif raw[j] == ")":
                    depth_p -= 1
                j += 1
            call = raw[cm.start():j]
            if "SecureActionButtonTemplate" in call and "BackdropTemplate" in call:
                mixed_ok = False
                break
        check(mixed_ok, f"{rel} does not mix SecureActionButtonTemplate and BackdropTemplate in one CreateFrame")
        if re.search(r"\bGetMouseFocus\b", cleaned):
            check(re.search(r"\bGetMouseFoci\b", cleaned) is not None, f"{rel} guards GetMouseFocus with GetMouseFoci")

        # Bracket balance
        pairs = {"(": ")", "[": "]", "{": "}"}
        stack = []
        balanced = True
        for ch in cleaned:
            if ch in pairs:
                stack.append(pairs[ch])
            elif ch in pairs.values():
                if not stack or stack.pop() != ch:
                    balanced = False
                    break
        check(balanced and not stack, f"{rel} brackets balanced")

        # Keyword block balance (function/if/for/while/do .. end, excluding elseif and repeat..until)
        tokens = re.findall(r"\b[A-Za-z_][A-Za-z0-9_]*\b", cleaned)
        opens = 0
        ends = 0
        i = 0
        while i < len(tokens):
            t = tokens[i]
            if t == "function":
                opens += 1
            elif t == "if":
                opens += 1
            elif t == "for":
                opens += 1
            elif t == "while":
                opens += 1
            elif t == "do":
                # do counts only if standalone (for/while already counted)
                prev = tokens[i - 1] if i > 0 else ""
                if prev in ("then", "else", "end", ";", ""):
                    opens += 1
            elif t == "end":
                ends += 1
            i += 1
        # Conservative check: for/while each followed by a single 'do', so track precisely by scanning lines
        # Re-run exact Lua block counter:
        depth = 0
        wait_do = 0
        for t in tokens:
            if t in ("function", "if"):
                depth += 1
            elif t in ("for", "while"):
                depth += 1
                wait_do += 1
            elif t == "do":
                if wait_do > 0:
                    wait_do -= 1
                else:
                    depth += 1
            elif t == "end":
                depth -= 1
        check(depth == 0, f"{rel} Lua block depth == 0 (got {depth})")


def main():
    verify_tgas()
    verify_fonts()
    verify_toc_and_cleanliness()
    verify_lua_files()
    if failures:
        print(f"\nVERIFICATION FAILED: {len(failures)} issue(s)")
        sys.exit(1)
    print("\nALL AUTOMATED CHECKS PASSED")


if __name__ == "__main__":
    main()
