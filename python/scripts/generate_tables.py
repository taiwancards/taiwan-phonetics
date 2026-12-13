import json
import re
import unicodedata
from pathlib import Path
from typing import Any, cast

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "data" / "syllables.json"
TARGET = ROOT / "python" / "src" / "taiwan_phonetics" / "_tables.py"

PATTERN = re.compile(r"^([ㄅ-ㄙ])?([ㄧㄨㄩ])?([ㄚ-ㄦ])?$")
SPELLED = ("pinyin", "tongyong", "wade_giles", "mps2")
MARKED = ("pinyin", "tongyong", "mps2")
FIELDS = (
    "zhuyin",
    "initial",
    "medial",
    "final",
    "neutral_only",
    "erhua",
    "pinyin",
    "pinyin_mark_index",
    "tongyong",
    "tongyong_mark_index",
    "wade_giles",
    "mps2",
    "mps2_mark_index",
)

HEADER = """from typing import NamedTuple


class Notation(NamedTuple):
    marked_tones: tuple[int, ...]
    mark_characters: dict[int, str]
    neutral_suffix: str | None
    unmarked_tone: int
    erhua_suffix: str | None


class Entry(NamedTuple):
    zhuyin: str
    initial: str | None
    medial: str | None
    final: str | None
    neutral_only: bool
    erhua: bool
    pinyin: str | None
    pinyin_mark_index: int | None
    tongyong: str | None
    tongyong_mark_index: int | None
    wade_giles: str | None
    mps2: str | None
    mps2_mark_index: int | None
"""


def check(entry: dict[str, Any]) -> None:
    zhuyin = entry["zhuyin"]
    found = PATTERN.match(zhuyin)
    expected = [entry["initial"], entry["medial"], entry["final"]]
    if not found or not zhuyin or list(found.groups()) != expected:
        message = f"components of {zhuyin} do not match the zhuyin"
        raise ValueError(message)
    for system in SPELLED:
        spelling = entry[system]
        if spelling is not None and not (
            isinstance(spelling, str) and re.fullmatch(r"\S+", spelling)
        ):
            message = f"{system} spelling of {zhuyin} cannot be stored: {spelling}"
            raise ValueError(message)
    for system in MARKED:
        index = entry.get(f"{system}_mark_index", ...)
        if entry[system] is None:
            valid = index is ...
        else:
            valid = (isinstance(index, int) and not isinstance(index, bool)) or (
                index is None and entry["neutral_only"]
            )
        if not valid:
            message = f"{system} mark index of {zhuyin} cannot be stored: {index}"
            raise ValueError(message)


def text(value: str) -> str:
    quoted = json.dumps(value, ensure_ascii=False)
    return "".join(
        f"\\u{ord(char):04X}" if unicodedata.category(char).startswith("M") else char
        for char in quoted
    )


def literal(value: object) -> str:
    match value:
        case None | bool() | int():
            return repr(value)
        case str():
            return text(value)
        case tuple():
            items = [literal(item) for item in cast("tuple[object, ...]", value)]
            return f"({items[0]},)" if len(items) == 1 else f"({', '.join(items)})"
        case dict():
            pairs = cast("dict[object, object]", value).items()
            return (
                "{"
                + ", ".join(f"{literal(key)}: {literal(item)}" for key, item in pairs)
                + "}"
            )
        case _:
            message = f"cannot write {value!r}"
            raise TypeError(message)


def notation(system: dict[str, Any]) -> str:
    return "Notation({}, {}, {}, {}, {})".format(
        literal(tuple(system["marked_tones"])),
        literal({int(tone): mark for tone, mark in system["mark_characters"].items()}),
        literal(system["neutral_suffix"]),
        literal(system["unmarked_tone"]),
        literal(system["erhua_suffix"]),
    )


def render(data: dict[str, Any]) -> str:
    systems = data["systems"]
    syllables = data["syllables"]
    for entry in syllables:
        check(entry)
    zhuyin = systems["zhuyin"]
    lines = [
        HEADER,
        "",
        "ZHUYIN_TONE_MARKS: dict[int, str] = "
        + literal({int(tone): mark for tone, mark in zhuyin["tone_marks"].items()}),
        f"NEUTRAL_PREFIX = {literal(zhuyin['neutral_prefix'])}",
        f"ERHUA_SUFFIX = {literal(zhuyin['erhua_suffix'])}",
        "NOTATIONS: dict[str, Notation] = {",
        *(
            f"    {literal(name)}: {notation(system)},"
            for name, system in systems.items()
            if name != "zhuyin"
        ),
        "}",
        "SYLLABLES: tuple[Entry, ...] = (",
        *(
            "    Entry({}),".format(
                ", ".join(literal(entry.get(field)) for field in FIELDS)
            )
            for entry in syllables
        ),
        ")",
        "PINYIN_VARIANTS: dict[str, str] = {",
        *(
            f"    {literal(spelling)}: {literal(letters)},"
            for spelling, letters in data["pinyin_variants"].items()
        ),
        "}",
        "",
    ]
    return "\n".join(lines)


def generate() -> str:
    return render(json.loads(SOURCE.read_text(encoding="utf-8")))


if __name__ == "__main__":
    TARGET.write_text(generate(), encoding="utf-8")
