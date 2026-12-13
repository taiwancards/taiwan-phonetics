import dataclasses
import re
import unicodedata
from functools import cache
from typing import TYPE_CHECKING, Final, Literal

from ._errors import TaiwanPhoneticsError, show
from ._inventory import NEUTRAL, NEUTRAL_ONLY, PARTS, WITHOUT_ERHUA
from ._spelling import LABELS, spellings
from ._syllable import Syllable
from ._tables import NOTATIONS, PINYIN_VARIANTS, Notation

if TYPE_CHECKING:
    from collections.abc import Mapping

type Mode = Literal["marks", "numbers", "plain"]
type Unmarked = Literal["toneless", "notation"]
type Score = tuple[int, int, int, int]

TONE_MARKS: Final = {"̄": 1, "́": 2, "̌": 3, "̀": 4}
MODIFIERS: Final = {"̈": {"u": "ü"}, "̂": {"e": "ê"}}
DIGITS: Final = {
    "0": 5,
    "1": 1,
    "2": 2,
    "3": 3,
    "4": 4,
    "5": 5,
    "⁰": 5,
    "¹": 1,
    "²": 2,
    "³": 3,
    "⁴": 4,
    "⁵": 5,
}
DIGIT: Final = re.compile("[0-9⁰¹²³⁴⁵]")
APOSTROPHES: Final = "'’ʼ`‘"
VOWEL_START: Final = re.compile("[aeêo]")
DIACRITICS: Final = re.compile("[̂̈]")
LOWER_LATIN: Final = frozenset("abcdefghijklmnopqrstuvwxyz")
BREVE_TO_CARON: Final = (("̆", "̌"),)


@dataclasses.dataclass(frozen=True, slots=True)
class Entry:
    letters: str
    erhua: bool
    variant: bool


@dataclasses.dataclass(frozen=True, slots=True)
class Item:
    kind: Literal["letter", "split", "ending"]
    letter: str = ""
    tone: int | None = None


@dataclasses.dataclass(frozen=True, slots=True)
class Group:
    letters: tuple[Item, ...]
    ending: int | None


@dataclasses.dataclass(frozen=True, slots=True, kw_only=True)
class Rules:
    markable: str = "aeêiouü"
    replacements: tuple[tuple[str, str], ...] = BREVE_TO_CARON
    apostrophe_letter: bool = False
    numbered_unmarked: int | None = None
    aliases: tuple[tuple[str, str], ...] = ()
    plain: bool = False


RULES: Final = {
    "pinyin": Rules(
        aliases=tuple(PINYIN_VARIANTS.items()),
        replacements=(
            ("u:", "ü"),
            ("v", "ü"),
            ("ŋ", "ng"),
            ("e^", "ê"),
            ("ẑ", "zh"),
            ("ĉ", "ch"),
            ("ŝ", "sh"),
            *BREVE_TO_CARON,
        ),
    ),
    "tongyong": Rules(),
    "wade_giles": Rules(
        apostrophe_letter=True,
        numbered_unmarked=1,
        plain=True,
        aliases=(("ko", "ㄍㄜ"), ("k'o", "ㄎㄜ"), ("ho", "ㄏㄜ"), ("yi", "ㄧ")),
        replacements=(("u:", "ü"), ("̆", "")),
    ),
    "mps2": Rules(markable="aeêioruz"),
}


class Index:
    def __init__(self, system: str, rules: Rules) -> None:
        self.tokens: dict[str, Entry] = {}
        self.ambiguous: dict[str, tuple[Entry, ...]] = {}
        erhua = NOTATIONS[system].erhua_suffix
        for letters, spelling in spellings(system).items():
            self.add(spelling, Entry(letters, erhua=False, variant=False))
            if erhua and letters not in WITHOUT_ERHUA:
                self.add(spelling + erhua, Entry(letters, erhua=True, variant=True))
        for spelling, letters in rules.aliases:
            self.tokens.setdefault(spelling, Entry(letters, erhua=False, variant=True))
        if rules.plain:
            self.add_plain(system)

    def add(self, spelling: str, entry: Entry) -> None:
        known = self.tokens.get(spelling)
        if known is not None and known != entry:
            self.ambiguous[spelling] = (*self.ambiguous.get(spelling, (known,)), entry)
        else:
            self.tokens[spelling] = entry

    def add_plain(self, system: str) -> None:
        bare: dict[str, list[str]] = {}
        for letters, spelling in spellings(system).items():
            decomposed = DIACRITICS.sub("", unicodedata.normalize("NFD", spelling))
            stripped = unicodedata.normalize("NFC", decomposed)
            if stripped != spelling:
                bare.setdefault(stripped, []).append(letters)
        for spelling, readings in bare.items():
            if spelling in self.tokens or spelling in self.ambiguous:
                continue
            entries = tuple(
                Entry(letters, erhua=False, variant=True)
                for letters in dict.fromkeys(readings)
            )
            if len(entries) == 1:
                self.tokens[spelling] = entries[0]
            else:
                self.ambiguous[spelling] = entries


@dataclasses.dataclass(frozen=True, slots=True)
class Scheme:
    label: str
    rules: Rules
    notation: Notation
    tokens: Mapping[str, Entry]
    ambiguous: Mapping[str, tuple[Entry, ...]]
    longest: int

    def mode(self, words: list[str]) -> Mode:
        marks = any(self.marks(word) for word in words)
        numbers = any(DIGIT.search(word) for word in words)
        if marks and numbers:
            message = "tone marks and tone digits mixed in one text"
            raise TaiwanPhoneticsError(message, "mixed_tone_notation")
        return "numbers" if numbers else "marks" if marks else "plain"

    def syllables(
        self, word: str, mode: Mode, unmarked: Unmarked | None
    ) -> list[Syllable]:
        found: list[Syllable] = []
        erhua = self.notation.erhua_suffix
        for group in self.groups(self.read(self.normalize(word), word)):
            if (
                erhua
                and group.ending is None
                and found
                and not found[-1].erhua
                and "".join(item.letter for item in group.letters) == erhua
            ):
                found[-1] = found[-1].replace(erhua=True)
            else:
                found.extend(self.group(group, mode, unmarked, word))
        return found

    def marks(self, word: str) -> bool:
        text = self.normalize(word)
        suffix = self.notation.neutral_suffix
        return any(mark in text for mark in TONE_MARKS) or (
            suffix is not None and suffix in text
        )

    def normalize(self, word: str) -> str:
        text = (
            unicodedata.normalize("NFD", word)
            .lower()
            .replace("ɑ", "a")
            .replace("ɡ", "g")
        )
        for old, new in self.rules.replacements:
            text = text.replace(old, new)
        return text

    def item(
        self, char: str, last: Item | None, word: str
    ) -> tuple[Item | None, Item | None]:
        apostrophe = char in APOSTROPHES
        if char in LOWER_LATIN or (self.rules.apostrophe_letter and apostrophe):
            return None, Item("letter", "'" if apostrophe else char)
        if apostrophe:
            return None, Item("split")
        if char in TONE_MARKS:
            if last is None or not self.markable(last):
                message = f"stray tone mark in {show(word)}"
                raise TaiwanPhoneticsError(message, "malformed")
            return dataclasses.replace(last, tone=TONE_MARKS[char]), None
        if (
            last is not None
            and last.kind == "letter"
            and last.letter in MODIFIERS.get(char, {})
        ):
            return dataclasses.replace(last, letter=MODIFIERS[char][last.letter]), None
        if char in DIGITS:
            return None, Item("ending", tone=DIGITS[char])
        if char == self.notation.neutral_suffix:
            return None, Item("ending", tone=NEUTRAL)
        shown = show(unicodedata.normalize("NFC", char))
        message = f"unexpected {shown} in {self.label} {show(word)}"
        raise TaiwanPhoneticsError(message, "malformed")

    def markable(self, item: Item) -> bool:
        return (
            item.kind == "letter"
            and item.letter in self.rules.markable
            and item.tone is None
        )

    def read(self, text: str, word: str) -> list[Item]:
        items: list[Item] = []
        for char in text:
            changed, added = self.item(char, items[-1] if items else None, word)
            if changed is not None:
                items[-1] = changed
            if added is not None:
                items.append(added)
        return items

    @staticmethod
    def groups(items: list[Item]) -> list[Group]:
        groups: list[Group] = []
        letters: list[Item] = []
        for item in items:
            match item.kind:
                case "letter":
                    letters.append(item)
                case "split":
                    if letters:
                        groups.append(Group(tuple(letters), None))
                    letters = []
                case "ending":
                    if not letters:
                        message = "a tone digit or mark without a syllable"
                        raise TaiwanPhoneticsError(message, "malformed")
                    groups.append(Group(tuple(letters), item.tone))
                    letters = []
        if letters:
            groups.append(Group(tuple(letters), None))
        return groups

    def group(
        self, group: Group, mode: Mode, unmarked: Unmarked | None, word: str
    ) -> list[Syllable]:
        plain = "".join(item.letter for item in group.letters)
        marked = [0 if item.tone is None else 1 for item in group.letters]
        if plain in self.tokens and sum(marked) <= 1:
            tokens = [plain]
        else:
            tokens = self.segment(
                plain, marked, word, digits=self.digits(mode, unmarked)
            )
        found: list[Syllable] = []
        offset = 0
        for position, token in enumerate(tokens):
            letters = group.letters[offset : offset + len(token)]
            tone = next((item.tone for item in letters if item.tone is not None), None)
            offset += len(token)
            if position == len(tokens) - 1 and group.ending is not None:
                if tone is not None:
                    message = f"two tones on {show(token)} in {show(word)}"
                    raise TaiwanPhoneticsError(message, "malformed")
                tone = group.ending
            if tone is None:
                tone = self.unmarked_tone(mode, unmarked, token, word)
            found.append(self.build(token, tone, word))
        return found

    def unmarked_tone(
        self, mode: Mode, unmarked: Unmarked | None, token: str, word: str
    ) -> int | None:
        match unmarked, mode:
            case "toneless", _:
                return None
            case ("notation", _) | (_, "marks"):
                return self.notation.unmarked_tone
            case (_, "plain"):
                return None
            case _ if self.rules.numbered_unmarked is not None:
                return self.rules.numbered_unmarked
            case _:
                message = (
                    f"every syllable needs a tone digit in {show(word)}, "
                    f"{show(token)} has none"
                )
                raise TaiwanPhoneticsError(message, "missing_tone_digit")

    def digits(self, mode: Mode, unmarked: Unmarked | None) -> bool:
        return (
            mode == "numbers"
            and unmarked is None
            and self.rules.numbered_unmarked is None
        )

    def score(self, token: str, base: Score, *, orphan: bool) -> Score:
        entry = self.tokens.get(token)
        return (
            base[0] + orphan,
            base[1] + (entry is not None and entry.erhua),
            base[2] + (entry is not None and entry.variant),
            base[3] + 1,
        )

    def segment(
        self, plain: str, marked: list[int], word: str, *, digits: bool
    ) -> list[str]:
        best: list[tuple[Score, int] | None] = [None] * (len(plain) + 1)
        best[0] = ((0, 0, 0, 0), 0)
        for start in range(len(plain)):
            base = best[start]
            if base is None:
                continue
            for length in range(min(self.longest, len(plain) - start), 0, -1):
                token = plain[start : start + length]
                if sum(marked[start : start + length]) > 1 or not self.segmentable(
                    token
                ):
                    continue
                orphan = start > 0 and VOWEL_START.match(token) is not None
                if orphan and digits:
                    continue
                score = self.score(token, base[0], orphan=orphan)
                known = best[start + length]
                if known is None or score < known[0]:
                    best[start + length] = (score, start)
        tokens: list[str] = []
        stop = len(plain)
        while stop > 0:
            choice = best[stop]
            if choice is None:
                message = (
                    f"cannot divide {show(plain)} into {self.label} syllables "
                    f"in {show(word)}"
                )
                raise TaiwanPhoneticsError(message, "malformed")
            tokens.append(plain[choice[1] : stop])
            stop = choice[1]
        tokens.reverse()
        return tokens

    def segmentable(self, token: str) -> bool:
        entry = self.tokens.get(token)
        if entry is None and token in self.ambiguous:
            entry = self.ambiguous[token][0]
        return entry is not None and entry.letters not in NEUTRAL_ONLY

    def build(self, token: str, tone: int | None, word: str) -> Syllable:
        choices = self.ambiguous.get(token)
        if choices is not None:
            readings = " or ".join(entry.letters for entry in choices)
            message = (
                f"{show(token)} in {show(word)} is ambiguous in {self.label}: "
                f"{readings}"
            )
            raise TaiwanPhoneticsError(message, "ambiguous")
        entry = self.tokens[token]
        initial, medial, final = PARTS[entry.letters]
        return Syllable(
            initial=initial, medial=medial, final=final, tone=tone, erhua=entry.erhua
        )


@cache
def scheme(system: str) -> Scheme:
    rules = RULES[system]
    index = Index(system, rules)
    return Scheme(
        label=LABELS[system],
        rules=rules,
        notation=NOTATIONS[system],
        tokens=index.tokens,
        ambiguous=index.ambiguous,
        longest=max(len(token) for token in index.tokens),
    )
