import re
from typing import Final

from ._tables import SYLLABLES

type Parts = tuple[str | None, str | None, str | None]

PATTERN: Final = re.compile(r"([ㄅ-ㄙ])?([ㄧㄨㄩ])?([ㄚ-ㄦ])?")
NEUTRAL: Final = 5
TONES: Final = frozenset(range(1, 6))

LETTERS: Final[dict[Parts, str]] = {
    (entry.initial, entry.medial, entry.final): entry.zhuyin for entry in SYLLABLES
}
PARTS: Final[dict[str, Parts]] = {letters: parts for parts, letters in LETTERS.items()}
INVENTORY: Final = frozenset(PARTS)
NEUTRAL_ONLY: Final = frozenset(
    entry.zhuyin for entry in SYLLABLES if entry.neutral_only
)
WITHOUT_ERHUA: Final = frozenset(entry.zhuyin for entry in SYLLABLES if not entry.erhua)


def components(letters: str) -> Parts | None:
    found = PATTERN.fullmatch(letters)
    if found is None:
        return None
    return (found.group(1), found.group(2), found.group(3))
