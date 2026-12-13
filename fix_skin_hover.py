#!/usr/bin/env python3
# Claude: CA-143. Give skin buttons a mouse-over (HotTrack) look that can be seen.
#
#   python fix_skin_hover.py [-w] [-q] [--only COMPONENT ...] [--min N] [--amount N] PATH...
#
# PATH is a .skn file, a folder, or a quoted wildcard. Without -w nothing is written.
# Where HotTrack is missing, the same as Normal, or too close to it, the HotTrack fill
# becomes the Normal fill made lighter (dark fills) or darker (light fills). The HotTrack
# frame is copied from Normal, so bevels stay. Line order and line endings are kept.
import argparse
import glob
import os
import re
import sys

NAMES = {"clblack": 0x000000, "clwhite": 0xFFFFFF, "clgray": 0x808080, "clsilver": 0xC0C0C0,
         "clbtnface": 0xC0C0C0, "clbtnshadow": 0x808080, "clbtnhighlight": 0xFFFFFF,
         "clbtntext": 0x000000, "clwindow": 0xFFFFFF, "clwindowtext": 0x000000}
KEY_RE = re.compile(r"^\s*([^=;\[\s][^=]*?)\s*=\s*(.*?)\s*$")


# Claude: a color as (red, green, blue), or None for clNone and names not listed above.
# In the file, "$00BBGGRR" has blue first.
def rgb(text):
    text = text.strip()
    if text.startswith("$"):
        value = int(text[1:], 16)
    else:
        value = NAMES.get(text.lower())
    if value is None:
        return None
    return (value & 0xFF, (value >> 8) & 0xFF, (value >> 16) & 0xFF)


def file_color(c):
    return "$00%02X%02X%02X" % (c[2], c[1], c[0])


# Claude: "type, c1, c2, c3, c4" -> (type, [four colors or None]). A missing line is all None.
def entry(value):
    parts = [p.strip() for p in (value or "0").split(",")]
    colors = [rgb(p) for p in parts[1:5]]
    return int(parts[0] or 0), colors + [None] * (4 - len(colors))


# Claude: only the colors that are really drawn. A Body uses 1, 2 or 4 colors depending on
# its type; Borders use all four, and none at all for types above 2.
def drawn(field, value):
    kind, colors = entry(value)
    if field == "Body":
        count = 1 if kind == 0 else 2 if kind in (1, 2) else 4
    else:
        count = 4 if kind <= 2 else 0
    return (colors[:count] + [None] * 4)[:4]


# Claude: the largest difference in any color channel between two entries (255 when a color
# is present on one side only).
def difference(field, a, b):
    worst = 0
    for x, y in zip(drawn(field, a), drawn(field, b)):
        if x is None and y is None:
            continue
        if x is None or y is None:
            return 255
        worst = max(worst, max(abs(p - q) for p, q in zip(x, y)))
    return worst


def brightness(c):
    return (299 * c[0] + 587 * c[1] + 114 * c[2]) / 1000


# Claude: WCAG contrast ratio, 1 (invisible) to 21 (black on white).
def contrast(a, b):
    def lum(c):
        v = [x / 255 for x in c]
        v = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in v]
        return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]
    hi, lo = sorted((lum(a), lum(b)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


# Claude: index of "key=" inside the [section] of a list of lines, plus the line after the
# section's last entry (where a new line goes). Either is -1 when not there.
def locate(lines, section, key):
    inside, found, end = False, -1, -1
    for i, line in enumerate(lines):
        if line.lstrip().startswith("["):
            inside = line.strip().lower() == "[%s]" % section.lower()
        if inside and line.strip():
            end = i + 1
            m = KEY_RE.match(line)
            if m and m.group(1).lower() == key.lower():
                found = i
    return found, end


def get(lines, section, key):
    i, _ = locate(lines, section, key)
    return KEY_RE.match(lines[i]).group(2) if i >= 0 else None


def put(lines, section, key, value):
    i, end = locate(lines, section, key)
    if i >= 0:
        lines[i] = "%s=%s" % (key, value)
    else:
        lines.insert(end, "%s=%s" % (key, value))


# Claude: fix one component in `lines` (changed in place). Returns a note for the report,
# or None when the hover already shows or the component is not in the file.
def fix(lines, comp, minimum, amount):
    if locate(lines, comp, "Normal.Body")[1] < 0:
        return None
    body = get(lines, comp, "Normal.Body")
    borders = get(lines, comp, "Normal.Borders")
    hot_body = get(lines, comp, "HotTrack.Body")
    hot_borders = get(lines, comp, "HotTrack.Borders")
    seen = max(difference("Body", body, hot_body), difference("Borders", borders, hot_borders))
    if seen >= minimum and (hot_body or hot_borders):
        return None
    kind, colors = entry(body)
    used = [c for c in drawn("Body", body) if c is not None]
    if not used:
        return "%s: skipped, Normal has no fill color to start from" % comp

    # Claude: one direction for all four colors, so a gradient keeps its shape.
    step = amount if sum(map(brightness, used)) / len(used) < 128 else -amount
    new = [None if c is None else tuple(min(255, max(0, v + step)) for v in c) for c in colors]
    put(lines, comp, "HotTrack.Body",
        ", ".join([str(kind)] + ["clNone" if c is None else file_color(c) for c in new]))
    if borders is not None:
        put(lines, comp, "HotTrack.Borders", borders)

    # Claude: keep the text color unless it would be hard to read on the new fill.
    fills = [tuple(min(255, max(0, v + step)) for v in c) for c in used]
    old = get(lines, comp, "HotTrack.TextColor") or get(lines, comp, "Normal.TextColor")
    text = rgb(old) if old else None
    if text is None or min(contrast(text, f) for f in fills) < 3.0:
        pick = max([(0, 0, 0), (255, 255, 255)], key=lambda t: min(contrast(t, f) for f in fills))
        put(lines, comp, "HotTrack.TextColor", file_color(pick))
    else:
        put(lines, comp, "HotTrack.TextColor", old)
    return "%s: hover %s by %d" % (comp, "lighter" if step > 0 else "darker", amount)


def files_of(path):
    if os.path.isdir(path):
        path = os.path.join(glob.escape(path), "*.skn")
    elif os.path.isfile(path):
        return [path]
    return sorted(p for p in glob.glob(path) if p.lower().endswith(".skn"))


def main():
    ap = argparse.ArgumentParser(description="Make skin buttons show a mouse-over change.")
    ap.add_argument("paths", nargs="+", metavar="PATH")
    ap.add_argument("-w", "--write", action="store_true", help="change the files")
    ap.add_argument("-q", "--quiet", action="store_true", help="only the final count")
    ap.add_argument("--only", nargs="+", default=["Button"], help="default: Button")
    ap.add_argument("--min", type=int, default=24, help="smallest change that counts (24)")
    ap.add_argument("--amount", type=int, default=48, help="how much lighter or darker (48)")
    args = ap.parse_args()

    files = [f for p in args.paths for f in files_of(p)]
    if not files:
        sys.exit("no .skn files found")
    changed = 0
    for name in files:
        if os.path.basename(name).lower() == "windows classic.skn":
            continue
        with open(name, "rb") as fh:
            data = fh.read().decode("latin-1")
        eol = "\r\n" if "\r\n" in data else "\n"
        lines = data.split(eol)
        before = list(lines)
        notes = [n for n in (fix(lines, c, args.min, args.amount) for c in args.only) if n]
        if not args.quiet:
            for note in notes:
                print("%s: %s" % (os.path.basename(name), note))
        if lines != before:
            changed += 1
            if args.write:
                with open(name, "wb") as fh:
                    fh.write(eol.join(lines).encode("latin-1"))
    print("%d of %d skins %s" % (changed, len(files), "changed" if args.write else
                                 "would change (add -w to write)"))


if __name__ == "__main__":
    main()
