import unicodedata
from functools import cache
from typing import TYPE_CHECKING, Final, Literal

from ._errors import TaiwanPhoneticsError, show
from ._inventory import LETTERS, NEUTRAL
from ._tables import (
    ERHUA_SUFFIX,
    NEUTRAL_PREFIX,
    NOTATIONS,
    SYLLABLES,
    ZHUYIN_TONE_MARKS,
)

if TYPE_CHECKING:
    from ._syllable import Syllable

type Tones = Literal["marks", "numbers", "none"]

TONE_OPTIONS: Final[tuple[Tones, ...]] = ("marks", "numbers", "none")
NAMES: Final = ("zhuyin", "pinyin", "tongyong", "wade_giles", "mps2")
LABELS: Final = {
    "pinyin": "Hanyu Pinyin",
    "tongyong": "Tongyong Pinyin",
    "wade_giles": "Wade–Giles",
    "mps2": "MPS II",
}
CHINESE_NAMES: Final = {
    "注音": "zhuyin",
    "漢語拼音": "pinyin",
    "拼音": "pinyin",
    "通用拼音": "tongyong",
    "威妥瑪": "wade_giles",
    "威妥瑪拼音": "wade_giles",
    "注音二式": "mps2",
    "國語注音符號第二式": "mps2",
}


def resolve(name: object) -> str:
    match name:
        case str() if name in NAMES:
            return name
        case str() if name in CHINESE_NAMES:
            return CHINESE_NAMES[name]
        case _:
            message = f"unknown system {show(name)}; use one of {', '.join(NAMES)}"
            raise TaiwanPhoneticsError(message, "unknown_system")


def tones_option(value: object) -> Tones | None:
    match value:
        case None:
            return None
        case "marks":
            return "marks"
        case "numbers":
            return "numbers"
        case "none":
            return "none"
        case _:
            message = (
                f"tones must be one of {', '.join(TONE_OPTIONS)}, got {show(value)}"
            )
            raise TaiwanPhoneticsError(message, "invalid_option")


def check_tones(system: str, tones: object) -> Tones | None:
    if tones is None:
        return None
    if system == "zhuyin":
        allowed: tuple[Tones, ...] = ("marks", "none")
    else:
        allowed = tuple(
            o for o in TONE_OPTIONS if system != "wade_giles" or o != "marks"
        )
    if tones not in allowed:
        message = (
            f"tones for {system} must be one of {', '.join(allowed)}, got {show(tones)}"
        )
        raise TaiwanPhoneticsError(message, "invalid_option")
    return tones_option(tones)


@cache
def spellings(system: str) -> dict[str, str]:
    return {
        entry.zhuyin: spelling
        for entry in SYLLABLES
        if (spelling := getattr(entry, system)) is not None
    }


@cache
def mark_indexes(system: str) -> dict[str, int]:
    return {
        entry.zhuyin: index
        for entry in SYLLABLES
        if (index := getattr(entry, f"{system}_mark_index", None)) is not None
    }


def zhuyin(syllable: Syllable, letters: str, tones: object) -> str:
    if tones not in {None, "marks", "none"}:
        message = "zhuyin writes tones as marks; tones must be marks or none"
        raise TaiwanPhoneticsError(message, "invalid_option")
    tone = syllable.tone
    if tones == "none" or tone is None:
        body = letters
    elif tone == NEUTRAL:
        body = NEUTRAL_PREFIX + letters
    else:
        body = letters + ZHUYIN_TONE_MARKS[tone]
    return body + ERHUA_SUFFIX if syllable.erhua else body


def marked(system: str, letters: str, spelling: str, tone: int) -> str:
    notation = NOTATIONS[system]
    if not notation.marked_tones:
        message = f"{LABELS[system]} writes tones as numbers, not marks"
        raise TaiwanPhoneticsError(message, "invalid_option")
    if tone == NEUTRAL and notation.neutral_suffix:
        return spelling + notation.neutral_suffix
    if tone not in notation.marked_tones:
        return spelling
    at = mark_indexes(system)[letters] + 1
    mark = notation.mark_characters[tone]
    return unicodedata.normalize("NFC", spelling[:at] + mark + spelling[at:])


def spell(syllable: Syllable, system: str, tones: object) -> str:
    letters = LETTERS[syllable.initial, syllable.medial, syllable.final]
    if system == "zhuyin":
        return zhuyin(syllable, letters, tones)
    notation = NOTATIONS[system]
    chosen = tones_option(tones) or ("marks" if notation.marked_tones else "numbers")
    spelling = spellings(system).get(letters)
    if spelling is None:
        message = f"{letters} has no spelling in {LABELS[system]}"
        raise TaiwanPhoneticsError(message, "no_spelling")
    if syllable.erhua:
        if not notation.erhua_suffix:
            message = f"{LABELS[system]} has no erhua spelling"
            raise TaiwanPhoneticsError(message, "no_spelling")
        spelling += notation.erhua_suffix
    tone = syllable.tone
    if chosen == "none" or tone is None:
        return spelling
    if chosen == "numbers":
        return f"{spelling}{tone}"
    return marked(system, letters, spelling, tone)
