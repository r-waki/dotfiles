import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parents[1] / "scripts"
sys.path.insert(0, str(SCRIPT_DIR))

from kanata_to_qmk import (
    ConversionError,
    ROOT,
    SOURCE_KEYS,
    convert,
    parse_sexpressions,
    physical_layout,
)


class KanataToQmkTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.text = (ROOT / "config/kanata/kanata-jis.kbd").read_text(encoding="utf-8")
        cls.keymap, cls.names, cls.combos, cls.warnings = convert(cls.text)

    def key(self, layer, physical_key):
        return self.keymap["layers"][self.names.index(layer)][SOURCE_KEYS.index(physical_key)]

    def test_jis_layout_and_layer_lengths(self):
        layout = physical_layout()["layouts"]["LAYOUT_jis"]["layout"]
        self.assertEqual(len(layout), 79)
        self.assertEqual([len(layer) for layer in self.keymap["layers"]], [79] * len(self.names))
        self.assertEqual(self.keymap["layout"], "LAYOUT_jis")
        self.assertEqual(self.key("base", "ro"), "KC_INT1")
        self.assertEqual(self.key("base", "¥"), "KC_INT3")

    def test_tap_hold_and_modifiers(self):
        shift = self.names.index("shift_cmd")
        self.assertEqual(self.key("base", "muhenkan"), f"LT({shift},KC_INT5)")
        self.assertEqual(self.key("base", "henkan"), f"LT({shift},KC_INT4)")
        self.assertEqual(self.key("base", "/"), "MT(MOD_RSFT,KC_SLSH)")
        self.assertEqual(self.key("shift_cmd", "h"), "S(KC_LEFT)")
        self.assertEqual(self.key("ctrl_shift_cmd", "h"), "C(S(KC_LEFT))")
        self.assertEqual(self.key("symbols", "c"), "S(KC_INT1)")
        self.assertEqual(self.key("symbols", "u"), "S(KC_LBRC)")
        self.assertEqual(self.key("ctrl_cmd", "comm"), "C(KC_PPLS)")
        self.assertEqual(self.key("cmd1", "f1"), "KC_TRNS")

    def test_mouse_and_chord_positions(self):
        self.assertEqual(self.key("mouse", "u"), "MOUSE_UP_LEFT")
        self.assertEqual(self.key("mouse", "."), "MOUSE_DOWN_RIGHT")
        self.assertEqual(self.key("mouse", "comm"), "KC_BTN1")
        self.assertEqual(self.key("mouse", "n"), "KC_BTN2")
        positions = [combo["p"] for combo in self.combos]
        self.assertEqual(positions, [
            [SOURCE_KEYS.index("s"), SOURCE_KEYS.index("d")],
            [SOURCE_KEYS.index("k"), SOURCE_KEYS.index("l")],
        ])
        self.assertTrue(all(combo["k"] == f"L{self.names.index('ctrl_shift_cmd')}" for combo in self.combos))
        self.assertNotIn(f"L{self.names.index('shift_cmd')}", self.combos[0]["l"])
        self.assertTrue(any("timing" in warning for warning in self.warnings))
        self.assertTrue(any("Alt" in warning for warning in self.warnings))

    def test_unsupported_changes_fail_explicitly(self):
        with self.assertRaisesRegex(ConversionError, "unsupported key"):
            convert(self.text.replace("S-ro S-/", "unknown-key S-/"))
        with self.assertRaisesRegex(ConversionError, "79-key"):
            convert(self.text.replace("esc   f1", "f1   esc", 1))
        with self.assertRaisesRegex(ConversionError, "unknown alias"):
            convert(self.text.replace("@mouse_up_left", "@missing", 1))
        with self.assertRaisesRegex(ConversionError, "unclosed"):
            parse_sexpressions("(defsrc a")

    def test_command_writes_three_outputs(self):
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory)
            command = [
                sys.executable, str(ROOT / "config/kanata/scripts/kanata_to_qmk.py"),
                "--keymap", str(path / "keymap.json"),
                "--layout", str(path / "layout.json"),
                "--combos", str(path / "combos.yaml"),
            ]
            result = subprocess.run(command, capture_output=True, text=True, check=True)
            self.assertEqual(json.loads((path / "keymap.json").read_text()), self.keymap)
            self.assertEqual(json.loads((path / "layout.json").read_text()), physical_layout())
            self.assertTrue((path / "combos.yaml").read_text().startswith("combos: ["))
            self.assertIn("L0=base", result.stdout)
            self.assertIn("Warning:", result.stderr)

    def test_default_paths_use_kanata_directory(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            script_dir = root / "config" / "kanata" / "scripts"
            kanata_dir = root / "config" / "kanata"
            script_dir.mkdir(parents=True)
            script = script_dir / "kanata_to_qmk.py"
            script.write_bytes((ROOT / "config/kanata/scripts/kanata_to_qmk.py").read_bytes())
            (kanata_dir / "kanata-jis.kbd").write_text(self.text, encoding="utf-8")
            subprocess.run([sys.executable, str(script)], cwd="/", capture_output=True, text=True, check=True)
            self.assertEqual(json.loads((kanata_dir / "kanata-keymap.json").read_text()), self.keymap)
            self.assertEqual(json.loads((kanata_dir / "kanata-layout.json").read_text()), physical_layout())
            self.assertTrue((kanata_dir / "kanata-combos.yaml").read_text().startswith("combos: ["))
            self.assertFalse((root / "config/kanata-keymap.json").exists())


if __name__ == "__main__":
    unittest.main()
