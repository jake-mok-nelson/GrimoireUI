#!/usr/bin/env python3
"""Off-client static verifier for GrimoireUI (WoW Forever 16001, stdlib only)."""
import os
import re
import struct
import sys
import xml.etree.ElementTree as ET

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ADDON_DIR = os.path.abspath(sys.argv[1]) if len(sys.argv) > 1 else os.path.join(REPO_ROOT, "GrimoireUI")
ADDON_NAME = os.path.basename(ADDON_DIR)

ALLOWED_EXTS = {".toc", ".lua", ".xml", ".tga", ".blp", ".ttf", ".otf"}
ALLOWED_EXTRA_NAMES = {"OFL.txt", "LICENSE", "LICENSE.txt", "LICENSE.md"}
REQUIRED_GLYPHS = ["•", "·", "—", "–", "…", "×", "’", "‘", "“", "”"]
# Glyphs intentionally matched (never rendered) in Lua to replace missing font glyphs
ALLOWED_MATCH_ONLY_GLYPHS = {"●"}

EXPECTED_TGAS = {
    "GothicBorder.tga":       (512, 64,  True),
    "GothicBorderAccent.tga": (512, 64,  True),
    "GrimoireBg.tga":         (256, 256, False),
    "EndCap_Left.tga":        (256, 256, True),
    "EndCap_Eyes.tga":        (256, 256, True),
    "ButtonFrame.tga":        (128, 128, True),
    "ButtonFrameAccent.tga":  (128, 128, True),
    "ButtonPlate.tga":        (128, 32,  False),
    "ButtonGlow.tga":         (128, 128, True),
    "CornerOrnament.tga":     (64,  64,  True),
    "Divider.tga":            (256, 16,  True),
    "HeaderCrest.tga":        (128, 32,  True),
    "VignetteGlow.tga":       (256, 256, True),
    "CastBarFinial.tga":      (128, 64,  True),
    "CastBarEnergy.tga":      (256, 32,  False),
    "CastBarSpark.tga":       (64,  64,  True),
    "CastBarRunes.tga":       (256, 32,  True),
    "MinimapRing.tga":        (512, 512, True),
    "MinimapRunes.tga":       (512, 512, True),
    "UnitFrameRing.tga":      (256, 256, True),
    "UnitFrameRingGems.tga":  (256, 256, True),
    "EliteWings.tga":         (256, 256, True),
    "StatusBar.tga":          (256, 32,  False),
    "CloseBtn.tga":           (64,  64,  True),
    "MinimapIcon.tga":        (128, 128, True),
    "Portrait_Imp.tga":       (128, 128, True),
    "Portrait_Voidwalker.tga":(128, 128, True),
    "Portrait_Succubus.tga":  (128, 128, True),
    "Portrait_Felhunter.tga": (128, 128, True),
    "Portrait_FelDemon.tga":  (128, 128, True),
    "Portrait_Infernal.tga":  (128, 128, True),
}

failures = []


def check(cond, msg):
    if not cond:
        failures.append(msg)
        print(f"FAIL: {msg}")
    else:
        print(f"OK:   {msg}")


def read_utf8(path, label):
    try:
        with open(path, "rb") as fh:
            raw = fh.read()
        return raw.decode("utf-8"), raw
    except UnicodeDecodeError as exc:
        check(False, f"{label} is valid UTF-8 ({exc})")
        return None, None


def has_exact_case_path(base_dir, rel_path):
    parts = [p for p in rel_path.split("/") if p]
    cur = base_dir
    for part in parts:
        try:
            entries = os.listdir(cur)
        except OSError:
            return False
        if part not in entries:
            return False
        cur = os.path.join(cur, part)
    return os.path.isfile(cur)


def verify_cleanliness_and_toc():
    stray = []
    symlinks = []
    has_fonts = False
    has_font_license = False
    for root, dirs, files in os.walk(ADDON_DIR, followlinks=False):
        for d in list(dirs):
            dp = os.path.join(root, d)
            if os.path.islink(dp):
                symlinks.append(os.path.relpath(dp, ADDON_DIR))
                dirs.remove(d)
        for f in sorted(files):
            fp = os.path.join(root, f)
            rel = os.path.relpath(fp, ADDON_DIR)
            if os.path.islink(fp):
                symlinks.append(rel)
                continue
            ext = os.path.splitext(f)[1].lower()
            if ext in (".ttf", ".otf"):
                has_fonts = True
            if f in ALLOWED_EXTRA_NAMES:
                has_font_license = True
            if ext not in ALLOWED_EXTS and f not in ALLOWED_EXTRA_NAMES:
                stray.append(rel)
    check(len(symlinks) == 0, f"Shipping folder has no symlinks (found={symlinks})")
    check(len(stray) == 0, f"Shipping folder clean (stray={stray})")
    if has_fonts:
        check(has_font_license, "Bundled fonts include license text (OFL.txt / LICENSE)")

    toc_path = os.path.join(ADDON_DIR, f"{ADDON_NAME}.toc")
    check(os.path.isfile(toc_path), f"{ADDON_NAME}.toc exists")
    if not os.path.isfile(toc_path):
        return
    text, raw = read_utf8(toc_path, f"{ADDON_NAME}.toc")
    if text is None:
        return
    check(b"\r\n" not in raw, f"{ADDON_NAME}.toc uses LF line endings")
    lines = [ln.strip() for ln in text.splitlines() if ln.strip()]
    iface_lines = [ln for ln in lines if ln.startswith("## Interface:")]
    check(len(iface_lines) == 1 and re.match(r"^## Interface:\s+\d+(?:\s*,\s*\d+)*$", iface_lines[0]) is not None,
          f"TOC declares single numeric Interface with space (found: {iface_lines!r})")
    ver_lines = [ln for ln in lines if ln.startswith("## Version:")]
    check(len(ver_lines) == 1 and re.match(r"^## Version:\s+\d+\.\d+\.\d+$", ver_lines[0]) is not None,
          f"TOC declares single semver Version with space (found: {ver_lines!r})")
    for ln in lines:
        if ln.startswith("#"):
            continue
        entry = re.sub(r"\s*\[[^\]]+\]\s*$", "", ln).replace("\\", "/")
        check(not entry.startswith("/") and ".." not in entry.split("/"),
              f"TOC entry is safe relative path: {ln}")
        check(has_exact_case_path(ADDON_DIR, entry), f"TOC entry exact-case exists: {ln}")


def verify_xml():
    for root, _, files in os.walk(ADDON_DIR):
        for f in sorted(files):
            if not f.lower().endswith(".xml"):
                continue
            fp = os.path.join(root, f)
            rel = os.path.relpath(fp, ADDON_DIR)
            src, _ = read_utf8(fp, rel)
            if src is None:
                continue
            try:
                ET.fromstring(src)
                check(True, f"{rel} well-formed XML")
            except ET.ParseError as exc:
                check(False, f"{rel} well-formed XML ({exc})")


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
        if len(raw) < 18:
            check(False, f"{name} valid TGA header")
            continue
        id_len, cmap_type, img_type = raw[0], raw[1], raw[2]
        w, h = struct.unpack_from("<HH", raw, 12)
        bpp = raw[16]
        off = 18 + id_len
        expected_len = off + (w * h * 4)
        check(cmap_type == 0 and img_type == 2 and bpp == 32,
              f"{name} uncompressed 32-bit TGA (cmap={cmap_type}, type={img_type}, bpp={bpp})")
        check((w, h) == (ew, eh), f"{name} size {w}x{h} (expected {ew}x{eh})")
        check(len(raw) >= expected_len, f"{name} pixel data length ({len(raw)} >= {expected_len})")
        if len(raw) < expected_len:
            continue

        # Parse raw BGRA pixels (stdlib only)
        amin, amax = 255, 0
        bad_green = 0
        for idx in range(off, expected_len, 4):
            b, g, r, a = raw[idx], raw[idx + 1], raw[idx + 2], raw[idx + 3]
            if a < amin:
                amin = a
            if a > amax:
                amax = a
            if g > 200 and r < 80 and b < 80 and a > 40:
                bad_green += 1

        if needs_alpha:
            check(amin < 255 and amax > 200, f"{name} alpha range ({amin}..{amax})")
        else:
            check(amax > 200, f"{name} opaque range ({amin}..{amax})")
        check(bad_green == 0, f"{name} zero green chroma residue (found {bad_green})")

        # Exact WoW BackdropTemplate 8-slice orientation check for GothicBorder.tga (tiles 0/2 left, 1/3 right)
        if name == "GothicBorder.tga":
            tw = h
            means = []
            for ti in range(4):
                sum_x, count = 0.0, 0
                for y in range(tw):
                    row_off = off + y * w * 4
                    for x in range(tw):
                        if raw[row_off + (ti * tw + x) * 4 + 3] > 128:
                            sum_x += x / (tw - 1)
                            count += 1
                means.append(sum_x / count if count else -1.0)
            check(means[0] < 0.49 and means[2] < 0.49 and means[1] > 0.51 and means[3] > 0.51
                  and abs(means[0] - means[2]) < 0.001 and abs(means[1] - means[3]) < 0.001,
                  f"GothicBorder 8-slice vertical edge orientation (mean_x={[round(m, 3) for m in means]})")


def read_font_codepoints(data):
    if len(data) < 12:
        return set()
    nt = struct.unpack_from(">H", data, 4)[0]
    cmap_off = None
    for i in range(nt):
        base = 12 + i * 16
        if base + 16 > len(data):
            break
        tag, _, offset, _ = struct.unpack_from(">4sIII", data, base)
        if tag == b"cmap":
            cmap_off = offset
            break
    if cmap_off is None or cmap_off + 4 > len(data):
        return set()
    _, num_tables = struct.unpack_from(">HH", data, cmap_off)
    cps = set()
    for i in range(num_tables):
        base = cmap_off + 4 + i * 8
        if base + 8 > len(data):
            break
        pid, eid, sub_off = struct.unpack_from(">HHI", data, base)
        if (pid, eid) not in ((3, 1), (3, 10), (0, 3), (0, 4)):
            continue
        p = cmap_off + sub_off
        if p + 2 > len(data):
            continue
        fmt = struct.unpack_from(">H", data, p)[0]
        if fmt == 4 and p + 16 <= len(data):
            seg_count = struct.unpack_from(">H", data, p + 6)[0] // 2
            ends_off = p + 14
            starts_off = ends_off + 2 * seg_count + 2
            deltas_off = starts_off + 2 * seg_count
            id_range_off = deltas_off + 2 * seg_count
            if id_range_off + 2 * seg_count > len(data):
                continue
            ends = struct.unpack_from(f">{seg_count}H", data, ends_off)
            starts = struct.unpack_from(f">{seg_count}H", data, starts_off)
            deltas = struct.unpack_from(f">{seg_count}h", data, deltas_off)
            id_ranges = struct.unpack_from(f">{seg_count}H", data, id_range_off)
            for s in range(seg_count):
                start, end, delta, ro = starts[s], ends[s], deltas[s], id_ranges[s]
                if start == 0xFFFF:
                    continue
                for cp in range(start, end + 1):
                    if ro == 0:
                        gid = (cp + delta) & 0xFFFF
                    else:
                        gid_pos = id_range_off + 2 * s + ro + 2 * (cp - start)
                        if gid_pos + 2 > len(data):
                            continue
                        gid = struct.unpack_from(">H", data, gid_pos)[0]
                        if gid != 0:
                            gid = (gid + delta) & 0xFFFF
                    if gid != 0:
                        cps.add(cp)
        elif fmt == 12 and p + 16 <= len(data):
            num_groups = struct.unpack_from(">I", data, p + 12)[0]
            gbase = p + 16
            for g in range(num_groups):
                off = gbase + g * 12
                if off + 12 > len(data):
                    break
                start_cp, end_cp, start_gid = struct.unpack_from(">III", data, off)
                if start_gid != 0 or end_cp >= start_cp:
                    for cp in range(start_cp, min(end_cp, 0x10FFFF) + 1):
                        cps.add(cp)
    return cps


def has_fvar_table(data):
    if len(data) < 12:
        return False
    nt = struct.unpack_from(">H", data, 4)[0]
    for i in range(nt):
        base = 12 + i * 16
        if base + 4 <= len(data) and data[base:base + 4] == b"fvar":
            return True
    return False


def match_long_bracket(src, i):
    if i >= len(src) or src[i] != "[":
        return None
    j = i + 1
    while j < len(src) and src[j] == "=":
        j += 1
    if j < len(src) and src[j] == "[":
        return j - i - 1
    return None


def scan_lua(src):
    out, strings = [], []
    i, n = 0, len(src)
    while i < n:
        if src[i:i + 2] == "--":
            eq = match_long_bracket(src, i + 2)
            if eq is not None:
                close = "]" + ("=" * eq) + "]"
                end = src.find(close, i + 4 + eq)
                i = n if end == -1 else end + len(close)
            else:
                end = src.find("\n", i + 2)
                i = n if end == -1 else end
        elif src[i] in ('"', "'"):
            q = src[i]
            i += 1
            buf = []
            while i < n:
                if src[i] == "\\" and i + 1 < n:
                    buf.append(src[i:i + 2])
                    i += 2
                elif src[i] == q:
                    i += 1
                    break
                else:
                    buf.append(src[i])
                    i += 1
            strings.append("".join(buf))
            out.append('""')
        else:
            eq = match_long_bracket(src, i)
            if eq is not None:
                close = "]" + ("=" * eq) + "]"
                start = i + 2 + eq
                end = src.find(close, start)
                strings.append(src[start:n if end == -1 else end])
                i = n if end == -1 else end + len(close)
                out.append('""')
            else:
                out.append(src[i])
                i += 1
    return "".join(out), strings


def verify_fonts():
    font_dir = os.path.join(ADDON_DIR, "Media", "Fonts")
    body_cps = set()
    for name in ("GothicHeader.ttf", "GothicBody.ttf"):
        fp = os.path.join(font_dir, name)
        if not os.path.isfile(fp):
            check(False, f"{name} exists")
            continue
        data = open(fp, "rb").read()
        ok_size = len(data) > 20000
        ok_magic = data[:4] == b"\x00\x01\x00\x00"
        ok_static = not has_fvar_table(data)
        check(ok_size and ok_magic and ok_static,
              f"{name} static TTF ({len(data)} bytes, magic={data[:4]!r}, fvar={not ok_static})")
        cps = read_font_codepoints(data)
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
                src, _ = read_utf8(fp, rel)
                if src is None:
                    continue
                _, strings = scan_lua(src)
                for lit in strings:
                    for ch in lit:
                        if ord(ch) > 127 and ch not in ALLOWED_MATCH_ONLY_GLYPHS and ord(ch) not in body_cps:
                            bad.append(f"{rel}:{ch}({hex(ord(ch))})")
        check(len(bad) == 0, f"Lua non-ASCII string literals covered by GothicBody.ttf (missing={sorted(set(bad))})")


def check_mixed_secure_backdrop(raw_src):
    out = []
    i, n = 0, len(raw_src)
    while i < n:
        if raw_src[i:i + 2] == "--":
            eq = match_long_bracket(raw_src, i + 2)
            if eq is not None:
                close = "]" + ("=" * eq) + "]"
                end = raw_src.find(close, i + 4 + eq)
                i = n if end == -1 else end + len(close)
            else:
                end = raw_src.find("\n", i + 2)
                i = n if end == -1 else end
        else:
            out.append(raw_src[i])
            i += 1
    no_comments = "".join(out)
    for m in re.finditer(r"\bCreateFrame\s*\(", no_comments):
        depth, j = 1, m.end()
        while j < len(no_comments) and depth > 0:
            if no_comments[j] == "(":
                depth += 1
            elif no_comments[j] == ")":
                depth -= 1
            j += 1
        call = no_comments[m.start():j]
        if "SecureActionButtonTemplate" in call and "BackdropTemplate" in call:
            return False
    return True


def lua_block_depth(code):
    tokens = re.findall(r"\b(?:function|if|for|while|do|repeat|end|until)\b", code)
    depth, await_loop_do = 0, False
    for tok in tokens:
        if tok in ("for", "while"):
            depth += 1
            await_loop_do = True
        elif tok == "do":
            if await_loop_do:
                await_loop_do = False
            else:
                depth += 1
        elif tok in ("function", "if", "repeat"):
            depth += 1
        elif tok in ("end", "until"):
            depth -= 1
    return depth


def verify_lua():
    lua_files = []
    for root, _, files in os.walk(ADDON_DIR):
        for f in sorted(files):
            if f.endswith(".lua"):
                lua_files.append(os.path.join(root, f))
    check(len(lua_files) == 9, f"Expected 9 Lua files, found {len(lua_files)}")

    for fp in lua_files:
        rel = os.path.relpath(fp, ADDON_DIR)
        src, _ = read_utf8(fp, rel)
        if src is None:
            continue
        code, _ = scan_lua(src)

        for m in re.finditer(r"Interface\\\\AddOns\\\\GrimoireUI\\\\([A-Za-z0-9_\\\\.-]+)", src):
            sub = m.group(1).replace("\\\\", os.sep)
            candidate = os.path.join(ADDON_DIR, sub)
            if not sub.endswith(".ttf") and not sub.endswith(".tga"):
                candidate += ".tga"
            if sub.endswith(os.sep):
                check(os.path.isdir(os.path.join(ADDON_DIR, sub)), f"{rel} dir path valid: {sub}")
            else:
                check(os.path.isfile(candidate), f"{rel} asset resolves: {sub}")

        for m in re.finditer(r'FormatTexturePath\("([^"]+)"\)', src):
            nm = m.group(1)
            nm_base = nm[:-4] if nm.endswith(".tga") else nm
            check(os.path.isfile(os.path.join(ADDON_DIR, "Media", "Textures", nm_base + ".tga")),
                  f"{rel} FormatTexturePath target exists: {nm_base}.tga")

        check(re.search(r"(?<!:)\bSetRaidTarget\s*\(", code) is None, f"{rel} has no SetRaidTarget")
        check(re.search(r"\bipairs\s*\(\s*\{\s*_G\.", code) is None, f"{rel} has no ipairs({{_G...}}) nil-hole trap")
        check(check_mixed_secure_backdrop(src),
              f"{rel} does not mix SecureActionButtonTemplate and BackdropTemplate in one CreateFrame")
        if re.search(r"\bGetMouseFocus\b", code):
            check(re.search(r"\bGetMouseFoci\b", code) is not None, f"{rel} guards GetMouseFocus with GetMouseFoci")

        pairs = {"(": ")", "[": "]", "{": "}"}
        stack = []
        balanced = True
        for ch in code:
            if ch in pairs:
                stack.append(pairs[ch])
            elif ch in pairs.values():
                if not stack or stack.pop() != ch:
                    balanced = False
                    break
        check(balanced and not stack, f"{rel} brackets balanced")

        depth = lua_block_depth(code)
        check(depth == 0, f"{rel} Lua block depth == 0 (got {depth})")


def main():
    print(f"Verifying addon: {ADDON_NAME} ({ADDON_DIR})")
    verify_cleanliness_and_toc()
    verify_xml()
    verify_tgas()
    verify_fonts()
    verify_lua()
    if failures:
        print(f"\nVERIFICATION FAILED: {len(failures)} issue(s)")
        sys.exit(1)
    print("\nALL AUTOMATED CHECKS PASSED")


if __name__ == "__main__":
    main()
