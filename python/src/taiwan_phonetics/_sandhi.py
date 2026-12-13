import dataclasses
from collections.abc import Sequence
from typing import TYPE_CHECKING, Final, cast

from ._api import syllables
from ._errors import TaiwanPhoneticsError, show
from ._inventory import NEUTRAL

if TYPE_CHECKING:
    from ._syllable import Syllable

YI: Final = "一"
BU: Final = "不"
ORDINAL: Final = "第"
COUNTING: Final = frozenset("〇零一二三四五六七八九十")
MONTH: Final = "月"
DATE_DAYS: Final = frozenset("日號")
NEUTRAL_UNDERLYING: Final = {"個": 4}
ERHUA_CHARACTER: Final = "兒"
RISING: Final = 2
THIRD: Final = 3
FALLING: Final = 4
PAIR: Final = 2

type Phrases = Sequence[Sequence[Sequence[str]]]


@dataclasses.dataclass(frozen=True, slots=True)
class Token:
    text: str
    underlying: Syllable
    surface: Syllable

    @property
    def changed(self) -> bool:
        return self.underlying.tone != self.surface.tone


@dataclasses.dataclass(frozen=True, slots=True)
class Unit:
    text: str
    syllable: Syllable
    tone: int
    phrase: int
    word: int
    size: int


def sequence(value: object) -> Sequence[object] | None:
    if isinstance(value, list | tuple):
        return cast("Sequence[object]", value)
    return None


def align(text: str, reading: str) -> list[tuple[str, Syllable, int]]:
    characters = list(text)
    pieces: list[tuple[str, Syllable, int]] = []
    for found in syllables(reading):
        if found.tone is None:
            message = (
                f"{show(reading)} has a syllable without a tone; sandhi needs tones"
            )
            raise TaiwanPhoneticsError(message, "toneless_sandhi")
        if not characters:
            message = f"{show(reading)} has more syllables than {show(text)}"
            raise TaiwanPhoneticsError(message, "sandhi_shape")
        character = characters.pop(0)
        if found.erhua and characters[:1] == [ERHUA_CHARACTER]:
            character += characters.pop(0)
        pieces.append((character, found, found.tone))
    if characters:
        message = f"{show(text)} has more characters than {show(reading)}"
        raise TaiwanPhoneticsError(message, "sandhi_shape")
    return pieces


def words(phrase: object) -> Sequence[object]:
    entries = sequence(phrase)
    if entries is None:
        message = "a phrase must be a list of [text, reading] words"
        raise TaiwanPhoneticsError(message, "sandhi_shape")
    return entries


def pair(entry: object) -> tuple[str, str]:
    found = sequence(entry)
    if found is None or len(found) != PAIR:
        message = f"a word must be a [text, reading] pair, got {show(entry)}"
        raise TaiwanPhoneticsError(message, "sandhi_shape")
    match found:
        case [str() as text, str() as reading]:
            return text, reading
        case _:
            message = f"a word must be a pair of str, got {show(entry)}"
            raise TaiwanPhoneticsError(message, "not_a_string")


def layout(phrases: object) -> list[Unit]:
    entries = sequence(phrases)
    if entries is None:
        message = "phrases must be a list of phrases"
        raise TaiwanPhoneticsError(message, "sandhi_shape")
    units: list[Unit] = []
    word = -1
    for phrase_index, phrase in enumerate(entries):
        for entry in words(phrase):
            word += 1
            pieces = align(*pair(entry))
            units.extend(
                Unit(text, found, tone, phrase_index, word, len(pieces))
                for text, found, tone in pieces
            )
    return units


def same_phrase(units: list[Unit], index: int) -> bool:
    return index + 1 < len(units) and units[index + 1].phrase == units[index].phrase


def same_word(units: list[Unit], index: int) -> bool:
    return index + 1 < len(units) and units[index + 1].word == units[index].word


def word_end(units: list[Unit], index: int) -> bool:
    return units[index].size > 1 and not same_word(units, index)


def shifted(own: int, following: int | None) -> int:
    if following == FALLING:
        return RISING
    if following == NEUTRAL and own in {RISING, FALLING}:
        return own
    return FALLING


def following_tone(units: list[Unit], index: int) -> int | None:
    if not same_phrase(units, index):
        return None
    after = units[index + 1]
    return (
        NEUTRAL_UNDERLYING.get(after.text, after.tone)
        if after.tone == NEUTRAL
        else after.tone
    )


def plain_yi(units: list[Unit], index: int) -> bool:
    before = (
        None
        if index == 0 or not same_phrase(units, index - 1)
        else units[index - 1].text[-1]
    )
    after = units[index + 1].text[0]
    counted = before == ORDINAL or before in COUNTING or after in COUNTING
    dated = after == MONTH or (before == MONTH and after in DATE_DAYS)
    return counted or dated or word_end(units, index)


def yi_bu(units: list[Unit], tones: list[int]) -> None:
    for index, unit in enumerate(units):
        if unit.tone == NEUTRAL:
            continue
        following = following_tone(units, index)
        match unit.text:
            case "一" if following is None or plain_yi(units, index):
                tones[index] = 1
            case "一" | "不":
                tones[index] = shifted(unit.tone, following)
            case _:
                pass


def third_tone(units: list[Unit], tones: list[int]) -> None:
    def third(index: int) -> bool:
        return units[index].tone == THIRD and units[index].text not in {YI, BU}

    for index in range(len(units) - 1):
        if same_word(units, index) and third(index) and third(index + 1):
            tones[index] = RISING
    for index in reversed(range(len(units) - 1)):
        if same_word(units, index) or not same_phrase(units, index):
            continue
        if third(index) and tones[index + 1] == THIRD:
            tones[index] = RISING


def sandhi(phrases: Phrases) -> list[Token]:
    units = layout(phrases)
    tones = [unit.tone for unit in units]
    yi_bu(units, tones)
    third_tone(units, tones)
    return [
        Token(unit.text, unit.syllable, unit.syllable.replace(tone=tones[index]))
        for index, unit in enumerate(units)
    ]
