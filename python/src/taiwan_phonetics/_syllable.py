import dataclasses
from typing import Self, TypedDict, Unpack, override

from ._errors import TaiwanPhoneticsError, show
from ._inventory import LETTERS, NEUTRAL, NEUTRAL_ONLY, TONES, WITHOUT_ERHUA
from ._spelling import Tones, resolve, spell


class SyllableFields(TypedDict, total=False):
    initial: str | None
    medial: str | None
    final: str | None
    tone: int | None
    erhua: bool


def letters_of(parts: tuple[object, object, object]) -> str | None:
    match parts:
        case (str() | None as initial, str() | None as medial, str() | None as final):
            return LETTERS.get((initial, medial, final))
        case _:
            return None


def valid_tone(tone: object) -> bool:
    return tone is None or (
        isinstance(tone, int) and not isinstance(tone, bool) and tone in TONES
    )


def boolean(value: object) -> bool:
    return isinstance(value, bool)


def shown(parts: tuple[object, object, object]) -> str:
    return "".join(
        "" if part is None else part if isinstance(part, str) else show(part)
        for part in parts
    )


@dataclasses.dataclass(frozen=True, slots=True, kw_only=True)
class Syllable:
    initial: str | None = None
    medial: str | None = None
    final: str | None = None
    tone: int | None = 1
    erhua: bool = False

    def __post_init__(self) -> None:
        parts: tuple[object, object, object] = (self.initial, self.medial, self.final)
        letters = letters_of(parts)
        if letters is None:
            message = f"not a syllable of the inventory: {shown(parts)}"
            raise TaiwanPhoneticsError(message, "not_in_inventory")
        tone = self.tone
        if not valid_tone(tone):
            message = f"tone must be an int from 1 to 5 or None, got {show(tone)}"
            raise TaiwanPhoneticsError(message, "invalid_option")
        if tone is not None and tone != NEUTRAL and letters in NEUTRAL_ONLY:
            message = f"{letters} carries only the neutral tone"
            raise TaiwanPhoneticsError(message, "not_in_inventory")
        if not boolean(self.erhua):
            message = f"erhua must be True or False, got {show(self.erhua)}"
            raise TaiwanPhoneticsError(message, "invalid_option")
        if self.erhua and letters in WITHOUT_ERHUA:
            message = f"{letters} takes no erhua suffix"
            raise TaiwanPhoneticsError(message, "not_in_inventory")

    def spell(self, system: str = "zhuyin", *, tones: Tones | None = None) -> str:
        return spell(self, resolve(system), tones)

    def to_zhuyin(self) -> str:
        return self.spell("zhuyin")

    def to_pinyin(self, *, numbered: bool = False) -> str:
        return self.spell("pinyin", tones="numbers" if numbered else "marks")

    def replace(self, **changes: Unpack[SyllableFields]) -> Self:
        return dataclasses.replace(self, **changes)

    @override
    def __str__(self) -> str:
        return self.to_zhuyin()
