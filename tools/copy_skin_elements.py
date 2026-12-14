#!/usr/bin/env python3
# Claude: CA-144. Copy color entries from one skin into a copy of another.
#
#   python copy_skin_elements.py [CONFIG]      (default: copy_skin_elements.txt)
#
# CONFIG holds input_src=, input_dest=, output= (".skn" optional), then one element per line:
#   [Button]                   the whole group
#   Button.Normal.TextColor    one line
#   Tab.Checked.Body -> Button.Normal.Body     from the source skin -> to the output
#   Button.*.Body              "*" is every state
#   bevel Button               make the group's Borders from each state's Body color
# Lines are applied in order, so a later one overrides an earlier one; "bevel" lines run
# after all the copying. If the Button resting fill changes, its mouse-over (HotTrack)
# colors are then made to match, unless a visibly different hover fill was copied. Lines starting with ";" are comments. File names are relative to
# the current folder.
# Neither input is changed. An existing output file is replaced.
import os
import re
import sys

SETTINGS = ("input_src", "input_dest", "output")
SECTION_RE = re.compile(r"^\[([^\]]+)\]$")
BEVEL_RE = re.compile(r"^bevel\s+\[?([A-Za-z]+)\]?$", re.IGNORECASE)
ENTRY_RE = re.compile(r"^\w+(\.(\w+|\*))+$")
SUNKEN_STATES = ("pushed", "checked", "checkedandhottrack")
LIGHT_MIX = 0.5       # bevel light edge: this far from the fill toward white
SHADOW_FACTOR = 0.7   # bevel shadow edge: the fill times this
HOVER_MIN = 24        # a hover fill this close to the resting fill does not show
HOVER_STEP = 48       # how much lighter or darker a derived hover fill is


# Claude: stop with a message; nothing has been written at this point.
def fail(message):
    sys.exit("error: " + message)


# Claude: returns (settings dict, list of element strings).
def read_config(path):
    settings = {}
    elements = []
    with open(path, encoding="utf-8-sig") as f:
        for number, line in enumerate(f, 1):
            line = line.strip()
            if not line or line.startswith(";"):
                continue
            if "=" in line:
                key, value = (part.strip() for part in line.split("=", 1))
                if key.lower() not in SETTINGS:
                    fail("%s line %d: unknown setting '%s'" % (path, number, key))
                settings[key.lower()] = value
            elif SECTION_RE.match(line) or BEVEL_RE.match(line):
                elements.append(line)
            elif all(ENTRY_RE.match(part.strip()) for part in line.split("->")) and line.count("->") <= 1:
                elements.append(line)
            else:
                fail("%s line %d: not understood: %s" % (path, number, line))
    for key in SETTINGS:
        if not settings.get(key):
            fail("%s: '%s=' is missing" % (path, key))
    return settings, elements


def skin_path(name):
    return name if name.lower().endswith(".skn") else name + ".skn"


# Claude: a skin as a list of [section name, lines]. The first block (name "") is whatever
# precedes the first header. Lines keep their endings; latin-1 keeps every byte as it is.
def read_skin(path):
    sections = [["", []]]
    try:
        with open(path, encoding="latin-1", newline="") as f:
            for line in f:
                match = SECTION_RE.match(line.strip())
                if match:
                    sections.append([match.group(1), []])
                sections[-1][1].append(line)
    except OSError as e:
        fail("cannot read %s: %s" % (path, e.strerror))
    return sections


# Claude: the lines of a section, or None. Names compare without case, as CA reads them.
def find_section(skin, name):
    for section, lines in skin:
        if section.lower() == name.lower():
            return lines
    return None


# Claude: index of "key=" in a section's lines, or None.
def find_key(lines, key):
    for i, line in enumerate(lines):
        if "=" in line and line.split("=", 1)[0].strip().lower() == key.lower():
            return i
    return None


# Claude: index just past the last non-blank line, so additions stay inside the section.
def end_of_entries(lines):
    end = len(lines)
    while end and not lines[end - 1].strip():
        end -= 1
    return end


# Claude: replace (or append) a whole section of dest with the source's. Returns a report line.
def copy_group(src, dest, name, eol):
    src_lines = find_section(src, name)
    if src_lines is None:
        fail("[%s] is not in the source skin" % name)
    entries = [line.rstrip("\r\n") + eol for line in src_lines[:end_of_entries(src_lines)]]
    dest_lines = find_section(dest, name)
    if dest_lines is None:
        if dest[-1][1] and dest[-1][1][-1].strip():
            dest[-1][1][-1] = dest[-1][1][-1].rstrip("\r\n") + eol
            dest[-1][1].append(eol)
        dest.append([name, entries + [eol]])
        return "[%s]: added" % name
    end = end_of_entries(dest_lines)
    old = [line.strip() for line in dest_lines[1:end]]
    new = [line.strip() for line in entries[1:]]
    dest_lines[:end] = entries
    changed = len(set(new) ^ set(old))
    return "[%s]: %s" % (name, "replaced" if changed else "already the same")


# Claude: "value" of the key= line at lines[index].
def value_at(lines, index):
    return lines[index].split("=", 1)[1].strip()


# Claude: the states that have a "<state>.<field>" line in a section, in file order.
def states_of(lines, field):
    states = []
    for line in lines or []:
        parts = line.split("=", 1)[0].strip().split(".")
        if "=" in line and len(parts) == 2 and parts[1].lower() == field.lower():
            states.append(parts[0])
    return states


# Claude: set Group key=value in dest, adding the line or group if needed. Returns a report line.
def put_line(dest, name, key, value, eol):
    element = name + "." + key
    new = key + "=" + value
    lines = find_section(dest, name)
    if lines is None:
        dest[-1][1].append(eol)
        dest.append([name, ["[%s]%s" % (name, eol), new + eol]])
        return "%s: added, with its group: %s" % (element, value)
    index = find_key(lines, key)
    if index is None:
        end = end_of_entries(lines)
        lines[end - 1] = lines[end - 1].rstrip("\r\n") + eol
        lines.insert(end, new + eol)
        return "%s: added: %s" % (element, value)
    old = value_at(lines, index)
    if old == value:
        return "%s: already the same" % element
    lines[index] = new + eol
    return "%s: %s  ->  %s" % (element, old, value)


# Claude: a Body or Borders line holds "type, colors"; other entries hold one color. A Body
# gives its first color to a single entry, and a single color becomes a solid Body.
def convert(value, from_key, to_key, element):
    kinds = [k.split(".")[-1].lower() for k in (from_key, to_key)]
    kinds = [k if k in ("body", "borders") else "color" for k in kinds]
    if kinds[0] == kinds[1]:
        return value
    if kinds == ["body", "color"]:
        parts = [p.strip() for p in value.split(",")]
        return parts[1] if len(parts) > 1 else "clNone"
    if kinds == ["color", "body"]:
        return "0, %s, clNone, clNone, clNone" % value
    fail("%s: cannot copy a %s entry to a %s entry" % (element, kinds[0], kinds[1]))


# Claude: copy "Group.Entry" or "From.Entry -> To.Entry", with "*" for every state.
# The left side is always read from the source skin. Returns report lines.
def copy_entry(src, dest, element, eol):
    sides = [side.strip() for side in element.split("->")]
    src_name, src_key = sides[0].split(".", 1)
    dest_name, dest_key = sides[-1].split(".", 1)

    if "*" in dest_key:
        state, field = dest_key.split(".", 1)
        if state != "*":
            fail("%s: '*' goes in place of the state" % element)
        if "*" in src_key:
            # state for state, as many as the source has
            states = states_of(find_section(src, src_name), src_key.split(".", 1)[1])
            pairs = [(s + "." + src_key.split(".", 1)[1], s + "." + field) for s in states]
        else:
            # one source entry to every state the output already has
            pairs = [(src_key, s + "." + field) for s in states_of(find_section(dest, dest_name), field)]
    elif "*" in src_key:
        fail("%s: '*' on the left needs '*' on the right" % element)
    else:
        pairs = [(src_key, dest_key)]
    if not pairs:
        fail("%s matches no entry" % element)

    report = []
    src_lines = find_section(src, src_name)
    for from_key, to_key in pairs:
        index = None if src_lines is None else find_key(src_lines, from_key)
        if index is None:
            fail("%s.%s is not in the source skin" % (src_name, from_key))
        value = convert(value_at(src_lines, index), from_key, to_key, element)
        report.append(put_line(dest, dest_name, to_key, value, eol))
    return report


# Claude: (red, green, blue) from "$00BBGGRR", or None for clNone and color names.
def rgb(text):
    if not text.startswith("$"):
        return None
    value = int(text[1:], 16)
    return (value & 0xFF, (value >> 8) & 0xFF, (value >> 16) & 0xFF)


def file_color(c):
    return "$00%02X%02X%02X" % (c[2], c[1], c[0])


# Claude: 3D borders from each state's first Body color. Raised states: fill, black, light,
# shadow; pressed and checked states: shadow, light, black, fill. The corner style (type
# 0 to 2) is kept. A state whose fill is not a plain color is left alone.
def bevel(dest, name, eol):
    lines = find_section(dest, name)
    states = states_of(lines, "Body")
    if not states:
        fail("bevel %s: the output has no such group with Body entries" % name)
    report = []
    for state in states:
        parts = [p.strip() for p in value_at(lines, find_key(lines, state + ".Body")).split(",")]
        face = rgb(parts[1]) if len(parts) > 1 else None
        if face is None:
            report.append("%s.%s: no fill color, borders left alone" % (name, state))
            continue
        light = file_color([round(c + (255 - c) * LIGHT_MIX) for c in face])
        shadow = file_color([round(c * SHADOW_FACTOR) for c in face])
        fill, black = file_color(face), "$00000000"
        if state.lower() in SUNKEN_STATES:
            colors = [shadow, light, black, fill]
        else:
            colors = [fill, black, light, shadow]
        index = find_key(lines, state + ".Borders")
        kind = "0" if index is None else value_at(lines, index).split(",")[0].strip()
        if kind not in ("0", "1", "2"):
            kind = "0"
        report.append(put_line(dest, name, state + ".Borders", ", ".join([kind] + colors), eol))
    return report


# Claude: CA lists skins by Name= and skips a name already taken, so the output needs its own.
def set_name(skin, name, eol):
    lines = find_section(skin, "Skin")
    index = None if lines is None else find_key(lines, "Name")
    if index is None:
        fail("the destination skin has no Name= line under [Skin]")
    lines[index] = "Name=" + name + eol


# Claude: the value of key in a skin's section, or None.
def get_value(skin, name, key):
    lines = find_section(skin, name)
    index = None if lines is None else find_key(lines, key)
    return None if index is None else value_at(lines, index)


# Claude: the colors a Body line really draws (1, 2 or 4, depending on its type).
def fill_colors(value):
    parts = [p.strip() for p in (value or "0").split(",")]
    kind = int(parts[0] or 0)
    count = 1 if kind == 0 else 2 if kind in (1, 2) else 4
    return [rgb(p) for p in parts[1:count + 1]]


# Claude: largest channel difference between two fills (255 if a color is on one side only).
def difference(a, b):
    a, b = fill_colors(a), fill_colors(b)
    a += [None] * (4 - len(a))
    b += [None] * (4 - len(b))
    worst = 0
    for x, y in zip(a, b):
        if (x is None) != (y is None):
            return 255
        if x is not None:
            worst = max(worst, max(abs(p - q) for p, q in zip(x, y)))
    return worst


# Claude: WCAG contrast ratio, 1 (invisible) to 21 (black on white).
def contrast(a, b):
    def lum(c):
        v = [x / 255 for x in c]
        v = [x / 12.92 if x <= 0.03928 else ((x + 0.055) / 1.055) ** 2.4 for x in v]
        return 0.2126 * v[0] + 0.7152 * v[1] + 0.0722 * v[2]
    hi, lo = sorted((lum(a), lum(b)), reverse=True)
    return (hi + 0.05) / (lo + 0.05)


# Claude: after the resting button fill has changed, give HotTrack a fill made from it
# (lighter if dark, darker if light), the resting borders, and a readable caption.
# A hover fill the config copied is kept if it shows. Returns report lines.
def hover(dest, copied, eol):
    body = get_value(dest, "Button", "Normal.Body")
    hot = get_value(dest, "Button", "HotTrack.Body")
    if copied and difference(body, hot) >= HOVER_MIN:
        return ["Button hover: kept the copied fill"]
    used = [c for c in fill_colors(body) if c is not None]
    if not used:
        return ["Button hover: resting button has no fill color, left alone"]

    brightness = sum(0.299 * r + 0.587 * g + 0.114 * b for r, g, b in used) / len(used)
    step = HOVER_STEP if brightness < 128 else -HOVER_STEP

    def shift(c):
        return tuple(min(255, max(0, v + step)) for v in c)

    parts = [p.strip() for p in body.split(",")]
    new = [p if rgb(p) is None else file_color(shift(rgb(p))) for p in parts[1:]]
    report = ["Button hover: made from the resting fill, %s" % ("lighter" if step > 0 else "darker")]
    report.append(put_line(dest, "Button", "HotTrack.Body", ", ".join([parts[0]] + new), eol))
    borders = get_value(dest, "Button", "Normal.Borders")
    if borders is not None:
        report.append(put_line(dest, "Button", "HotTrack.Borders", borders, eol))

    fills = [shift(c) for c in used]
    old = (get_value(dest, "Button", "HotTrack.TextColor")
           or get_value(dest, "Button", "Normal.TextColor"))
    text = rgb(old) if old else None
    if text is None or min(contrast(text, f) for f in fills) < 3.0:
        pick = max([(0, 0, 0), (255, 255, 255)], key=lambda t: min(contrast(t, f) for f in fills))
        report.append(put_line(dest, "Button", "HotTrack.TextColor", file_color(pick), eol))
    return report


def main():
    config = sys.argv[1] if len(sys.argv) > 1 else "copy_skin_elements.txt"
    try:
        settings, elements = read_config(config)
    except OSError as e:
        fail("cannot read %s: %s" % (config, e.strerror))
    if not elements:
        fail("%s lists no elements to copy" % config)

    src_path, dest_path, out_path = (skin_path(settings[key]) for key in SETTINGS)
    for path in (src_path, dest_path):
        if os.path.exists(out_path) and os.path.exists(path) and os.path.samefile(out_path, path):
            fail("the output must not be one of the input skins: %s" % out_path)

    src = read_skin(src_path)
    dest = read_skin(dest_path)
    eol = "\r\n" if any(line.endswith("\r\n") for _, lines in dest for line in lines) else "\n"

    report = []
    bevels = []
    old_fill = get_value(dest, "Button", "Normal.Body")
    hover_copied = False
    for element in elements:
        group = SECTION_RE.match(element)
        frame = BEVEL_RE.match(element)
        if frame:
            bevels.append(frame.group(1))
        elif group:
            report.append(copy_group(src, dest, group.group(1), eol))
            hover_copied = hover_copied or group.group(1).lower() == "button"
        else:
            report.extend(copy_entry(src, dest, element, eol))
            target = element.split("->")[-1].strip().lower()
            hover_copied = hover_copied or target in ("button.hottrack.body", "button.*.body")
    for name in bevels:
        report.extend(bevel(dest, name, eol))
    if get_value(dest, "Button", "Normal.Body") != old_fill:
        report.extend(hover(dest, hover_copied, eol))
    set_name(dest, os.path.splitext(os.path.basename(out_path))[0], eol)

    with open(out_path, "w", encoding="latin-1", newline="") as f:
        f.write("".join(line for _, lines in dest for line in lines))
    print("\n".join(report))
    print("wrote " + out_path)


if __name__ == "__main__":
    main()
