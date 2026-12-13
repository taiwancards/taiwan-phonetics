import copy
import importlib.util
from pathlib import Path
from typing import TYPE_CHECKING, Any

import pytest

if TYPE_CHECKING:
    from types import ModuleType

SCRIPT = Path(__file__).resolve().parents[1] / "scripts" / "generate_tables.py"


def generator() -> ModuleType:
    spec = importlib.util.spec_from_file_location("generate_tables", SCRIPT)
    assert spec is not None
    assert spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_tables_are_generated_from_the_current_data() -> None:
    tables = generator()
    assert tables.TARGET.read_text(encoding="utf-8") == tables.generate(), (
        "run rake data or python scripts/generate_tables.py"
    )


def test_the_generator_refuses_data_it_cannot_store() -> None:
    tables = generator()
    data: dict[str, Any] = {
        "systems": {
            "zhuyin": {
                "tone_marks": {"1": ""},
                "neutral_prefix": "˙",
                "erhua_suffix": "ㄦ",
            }
        },
        "pinyin_variants": {},
        "syllables": [
            {
                "zhuyin": "ㄇㄚ",
                "initial": "ㄇ",
                "medial": None,
                "final": "ㄚ",
                "neutral_only": False,
                "erhua": True,
                "pinyin": "ma",
                "pinyin_mark_index": 1,
                "tongyong": "ma",
                "tongyong_mark_index": 1,
                "wade_giles": "ma",
                "mps2": "ma",
                "mps2_mark_index": 1,
            }
        ],
    }
    assert 'Entry("ㄇㄚ", "ㄇ", None, "ㄚ"' in tables.render(data)
    wrong_parts = copy.deepcopy(data)
    wrong_parts["syllables"][0]["initial"] = "ㄅ"
    with pytest.raises(ValueError, match="components"):
        tables.render(wrong_parts)
    spaced = copy.deepcopy(data)
    spaced["syllables"][0]["wade_giles"] = "m a"
    with pytest.raises(ValueError, match="cannot be stored"):
        tables.render(spaced)
    unmarked = copy.deepcopy(data)
    del unmarked["syllables"][0]["mps2_mark_index"]
    with pytest.raises(ValueError, match="mark index"):
        tables.render(unmarked)


def test_tables_write_combining_marks_as_escapes() -> None:
    text = generator().TARGET.read_text(encoding="utf-8")
    assert all(not 0x300 <= ord(char) <= 0x36F for char in text)
