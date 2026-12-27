#!/usr/bin/env python3
"""Export the repository's JIS Kanata keymap for keymap-drawer."""

import argparse
import json
import re
import sys
from pathlib import Path


ROOT = Path(__file__).resolve().parents[3]
KANATA_DIR = ROOT / "config" / "kanata"
SOURCE_ROWS = [
    "esc f1 f2 f3 f4 f5 f6 f7 f8 f9 f10 f11 f12",
    "grv 1 2 3 4 5 6 7 8 9 0 - = ¥ bspc",
    "tab q w e r t y u i o p lbrc rbrc ret",
    "caps a s d f g h j k l scln apo bksl",
    "lsft z x c v b n m comm . / ro rsft",
    "lctl lmet lalt muhenkan spc henkan kana ralt rmet menu rctl",
]
SOURCE_KEYS = [key for row in SOURCE_ROWS for key in row.split()]

KEYCODES = {
    "esc": "KC_ESC", "grv": "KC_GRV", "-": "KC_MINS", "=": "KC_EQL",
    "¥": "KC_INT3", "yen": "KC_INT3", "bspc": "KC_BSPC",
    "tab": "KC_TAB", "lbrc": "KC_LBRC", "rbrc": "KC_RBRC",
    "ret": "KC_ENT", "caps": "KC_CAPS", "scln": "KC_SCLN",
    "apo": "KC_QUOT", "bksl": "KC_BSLS", "lsft": "KC_LSFT",
    "rsft": "KC_RSFT", "comm": "KC_COMM", ".": "KC_DOT",
    "/": "KC_SLSH", "ro": "KC_INT1", "lctl": "KC_LCTL",
    "lmet": "KC_LGUI", "lalt": "KC_LALT", "muhenkan": "KC_INT5",
    "spc": "KC_SPC", "henkan": "KC_INT4", "kana": "KC_INT2",
    "ralt": "KC_RALT", "rmet": "KC_RGUI", "menu": "KC_APP",
    "rctl": "KC_RCTL", "home": "KC_HOME", "end": "KC_END",
    "pgup": "KC_PGUP", "pgdn": "KC_PGDN", "left": "KC_LEFT",
    "down": "KC_DOWN", "up": "KC_UP", "right": "KC_RGHT",
    "del": "KC_DEL", "+": "KC_PPLS", "mlft": "KC_BTN1",
    "mrgt": "KC_BTN2",
}
KEYCODES.update({key: f"KC_{key.upper()}" for key in "abcdefghijklmnopqrstuvwxyz0123456789"})
KEYCODES.update({f"f{i}": f"KC_F{i}" for i in range(1, 25)})
MODIFIERS = {"C": "C", "S": "S", "A": "A", "M": "G"}


class ConversionError(ValueError):
    """The input cannot be represented safely by this exporter."""


def parse_sexpressions(text):
    tokens = re.findall(r";;[^\n]*|#\||\|#|[()]|[^\s();]+|;", text)
    roots, stack = [], []
    block_depth = 0
    for token in tokens:
        if block_depth:
            if token == "#|":
                block_depth += 1
            elif token == "|#":
                block_depth -= 1
            continue
        if token == "#|":
            block_depth = 1
        elif token == "|#":
            raise ConversionError("unexpected block comment terminator")
        elif token.startswith(";;"):
            continue
        elif token == "(":
            form = []
            (stack[-1] if stack else roots).append(form)
            stack.append(form)
        elif token == ")":
            if not stack:
                raise ConversionError("unexpected closing parenthesis")
            stack.pop()
        elif stack:
            stack[-1].append(token)
        else:
            raise ConversionError(f"unexpected top-level token: {token}")
    if stack or block_depth:
        raise ConversionError("unclosed parenthesis or block comment")
    return roots


def physical_layout():
    # Key widths and stagger approximate the compact JIS layout in defsrc.
    widths = [
        [1] * 13,
        [1] * 14 + [2],
        [1.5] + [1] * 12 + [1.5],
        [1.75] + [1] * 12,
        [2.25] + [1] * 11 + [1.75],
        [1.25, 1.25, 1.25, 1.25, 3.25, 1.25, 1.0, 1.0, 1.0, 1.0, 1.0],
    ]
    keys = []
    for row_index, row_widths in enumerate(widths):
        x = 0
        for column, width in enumerate(row_widths):
            entry = {"matrix": [row_index, column], "x": x, "y": row_index + (0.25 if row_index else 0)}
            if width != 1:
                entry["w"] = width
            keys.append(entry)
            x += width
            if row_index == 0 and column in (0, 4, 8):
                x += 0.25
    return {"layouts": {"LAYOUT_jis": {"layout": keys}}}


def convert(text):
    forms = parse_sexpressions(text)
    if any(not isinstance(form, list) or not form for form in forms):
        raise ConversionError("invalid top-level form")
    sources = [form[1:] for form in forms if form[0] == "defsrc"]
    if len(sources) != 1 or sources[0] != SOURCE_KEYS:
        raise ConversionError("defsrc does not match the supported 79-key JIS layout")

    aliases = {}
    layers = []
    chord_forms = []
    warnings = set()
    for form in forms:
        name = form[0]
        if name == "defalias":
            if len(form[1:]) % 2:
                raise ConversionError("defalias has an incomplete name/action pair")
            for alias, action in zip(form[1::2], form[2::2]):
                if not isinstance(alias, str) or alias in aliases:
                    raise ConversionError(f"invalid or duplicate alias: {alias}")
                aliases[alias] = action
        elif name == "deflayer":
            if len(form) < 2 or not isinstance(form[1], str):
                raise ConversionError("invalid deflayer")
            layers.append((form[1], form[2:]))
        elif name == "defchordsv2":
            chord_forms.append(form[1:])
        elif name not in ("defsrc", "defcfg", "defvar"):
            raise ConversionError(f"unsupported top-level form: {name}")
    layer_numbers = {name: index for index, (name, _) in enumerate(layers)}
    if not layers or len(layer_numbers) != len(layers):
        raise ConversionError("no layers or duplicate layer names")

    combos = []
    for entries in chord_forms:
        if len(entries) % 5:
            raise ConversionError("defchordsv2 has an incomplete chord")
        for offset in range(0, len(entries), 5):
            keys, chord_action, timeout, release, disabled = entries[offset:offset + 5]
            if not isinstance(keys, list) or not keys or not isinstance(disabled, list):
                raise ConversionError("invalid defchordsv2 keys or disabled layers")
            if any(key not in SOURCE_KEYS for key in keys):
                raise ConversionError(f"unknown chord key: {keys}")
            if any(layer not in layer_numbers for layer in disabled):
                raise ConversionError(f"unknown disabled chord layer: {disabled}")
            if (not isinstance(chord_action, list) or len(chord_action) != 2
                    or chord_action[0] != "layer-while-held"
                    or chord_action[1] not in layer_numbers
                    or not isinstance(timeout, str) or not timeout.isdecimal()
                    or release not in ("all-released", "first-release")):
                raise ConversionError(f"unsupported chord: {entries[offset:offset + 5]}")
            enabled = [f"L{i}" for name, i in layer_numbers.items() if name not in disabled]
            if not enabled:
                raise ConversionError("chord is disabled on every layer")
            combos.append({
                "p": [SOURCE_KEYS.index(key) for key in keys],
                "k": f"L{layer_numbers[chord_action[1]]}",
                "l": enabled,
            })
        warnings.add("chords are exported separately; their timing and release behavior are not visualized")

    def action(value, seen=()):
        if isinstance(value, str):
            if value.startswith("@"):
                name = value[1:]
                if name in seen:
                    raise ConversionError(f"cyclic alias: {name}")
                if name not in aliases:
                    raise ConversionError(f"unknown alias: {name}")
                return action(aliases[name], (*seen, name))
            if value in KEYCODES:
                return KEYCODES[value]
            match = re.fullmatch(r"((?:[CSAM]-)+)(.+)", value)
            if match:
                result = action(match.group(2), seen)
                for modifier in reversed(match.group(1).strip("-").split("-")):
                    result = f"{MODIFIERS[modifier]}({result})"
                return result
            raise ConversionError(f"unsupported key: {value}")

        if not value:
            raise ConversionError("empty action")
        name = value[0]
        if name == "layer-while-held" and len(value) == 2:
            target = value[1]
            if target not in layer_numbers:
                raise ConversionError(f"unknown layer: {target}")
            return f"MO({layer_numbers[target]})"
        if name == "tap-hold" and len(value) == 5:
            warnings.add("tap-hold timing and behavior are approximated by QMK layer-taps")
            tap = action(value[3], seen)
            hold = value[4]
            if isinstance(hold, list) and hold and hold[0] == "multi":
                if len(hold) != 3 or hold[1] != "lalt":
                    raise ConversionError(f"unsupported tap-hold multi action: {hold}")
                warnings.add("Alt+layer holds are shown as layer-taps; the held Alt is not represented")
                hold = hold[2]
            if hold == "rsft":
                warnings.add("right-shift tap-holds are shown as QMK mod-taps")
                return f"MT(MOD_RSFT,{tap})"
            if not isinstance(hold, list) or len(hold) != 2 or hold[0] != "layer-while-held":
                raise ConversionError(f"unsupported tap-hold action: {value}")
            target = hold[1]
            if target not in layer_numbers:
                raise ConversionError(f"unknown layer: {target}")
            return f"LT({layer_numbers[target]},{tap})"
        if name.startswith("movemouse-") and name in {
            "movemouse-up", "movemouse-down", "movemouse-left", "movemouse-right"
        } and len(value) == 3:
            warnings.add("mouse movement labels omit speed and are not executable QMK keycodes")
            return "MOUSE_" + name.removeprefix("movemouse-").upper()
        if name == "multi" and len(value) == 3:
            components = [action(part, seen) for part in value[1:]]
            if all(component.startswith("MOUSE_") for component in components):
                return "_".join([components[0], components[1].removeprefix("MOUSE_")])
        raise ConversionError(f"unsupported action: {value}")

    output_layers = []
    for layer_index, (name, values) in enumerate(layers):
        if len(values) != len(SOURCE_KEYS):
            raise ConversionError(f"layer {name} has {len(values)} keys; expected {len(SOURCE_KEYS)}")
        output_layers.append([
            action(source if value == "_" and layer_index == 0 else value)
            if value != "_" or layer_index == 0 else "KC_TRNS"
            for source, value in zip(SOURCE_KEYS, values)
        ])
    return {"layout": "LAYOUT_jis", "layers": output_layers}, list(layer_numbers), combos, sorted(warnings)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input", nargs="?", type=Path, default=KANATA_DIR / "kanata-jis.kbd")
    parser.add_argument("--keymap", type=Path, default=KANATA_DIR / "kanata-keymap.json")
    parser.add_argument("--layout", type=Path, default=KANATA_DIR / "kanata-layout.json")
    parser.add_argument("--combos", type=Path, default=KANATA_DIR / "kanata-combos.yaml")
    args = parser.parse_args()
    try:
        paths = [args.input.resolve(), args.keymap.resolve(), args.layout.resolve(), args.combos.resolve()]
        if len(set(paths)) != len(paths):
            raise ConversionError("input and output paths must be different")
        keymap, layers, combos, warnings = convert(args.input.read_text(encoding="utf-8"))
        for path, data in ((args.keymap, keymap), (args.layout, physical_layout())):
            path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
            print(f"Wrote {path}")
        combo_text = "combos: " + json.dumps(combos, ensure_ascii=False) + "\n"
        args.combos.write_text(combo_text, encoding="utf-8")
        print(f"Wrote {args.combos}")
        print("Layer names: " + ", ".join(f"L{i}={name}" for i, name in enumerate(layers)))
        for warning in warnings:
            print(f"Warning: {warning}", file=sys.stderr)
    except (OSError, ConversionError) as error:
        print(f"Error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
