import re
from typing import Final

from ._errors import TaiwanPhoneticsError, show
from ._inventory import INVENTORY, NEUTRAL, PARTS, Parts, components
from ._syllable import Syllable
from ._tables import ERHUA_SUFFIX, NEUTRAL_PREFIX

FOREIGN: Final = re.compile("[ㄪㄫㄬㄮㄯㆠ-ㆿ]")
LOOK_ALIKES: Final = {
    "´": "ˊ",
    "`": "ˋ",
    "｀": "ˋ",
    "^": "ˇ",
    "·": "˙",
    "・": "˙",
    "•": "˙",
    "‧": "˙",
    "一": "ㄧ",
    "丨": "ㄧ",
    "︱": "ㄧ",
}
LOOK_ALIKE: Final = re.compile("|".join(map(re.escape, LOOK_ALIKES)))
EMPTY_RIME: Final = re.compile("(.?)ㄭ")
EMPTY_RIME_INITIALS: Final = ("ㄓ", "ㄔ", "ㄕ", "ㄖ", "ㄗ", "ㄘ", "ㄙ")
TONES: Final = {"ˉ": 1, "ˊ": 2, "ˇ": 3, "ˋ": 4}

type Ending = tuple[int | None, bool, int]
type Candidate = tuple[Syllable, int]


def attempt(parts: Parts, tone: int | None, *, erhua: bool) -> Syllable | None:
    initial, medial, final = parts
    try:
        return Syllable(
            initial=initial, medial=medial, final=final, tone=tone, erhua=erhua
        )
    except TaiwanPhoneticsError:
        return None


def single(text: str) -> Syllable:
    neutral = text.startswith(NEUTRAL_PREFIX)
    rest = text.removeprefix(NEUTRAL_PREFIX)
    if rest.endswith(NEUTRAL_PREFIX):
        if neutral:
            message = f"two neutral tone marks in {show(text)}"
            raise TaiwanPhoneticsError(message, "malformed")
        neutral = True
        rest = rest[:-1]
    erhua = len(rest) > 1 and rest.endswith(ERHUA_SUFFIX)
    if erhua:
        rest = rest[:-1]
    tone = TONES.get(rest[-1:])
    if tone is not None:
        rest = rest[:-1]
    if tone is not None and neutral:
        message = f"neutral and full tone marked in {show(text)}"
        raise TaiwanPhoneticsError(message, "malformed")
    parts = components(rest)
    if parts is None or not rest:
        message = f"malformed zhuyin syllable {show(text)}"
        raise TaiwanPhoneticsError(message, "malformed")
    initial, medial, final = parts
    return Syllable(
        initial=initial,
        medial=medial,
        final=final,
        tone=NEUTRAL if neutral else tone or 1,
        erhua=erhua,
    )


def endings(text: str, at: int, *, lead: bool) -> list[Ending]:
    tone = None if lead else TONES.get(text[at : at + 1])
    after = at if tone is None else at + 1
    found: list[Ending] = [(NEUTRAL if lead else tone, False, after)]
    if text[after : after + 1] == ERHUA_SUFFIX:
        found.append((NEUTRAL if lead else tone, True, after + 1))
    if lead:
        return found
    trailing: list[Ending] = [
        (NEUTRAL, erhua, stop + 1)
        for own, erhua, stop in found
        if own is None
        and text[stop : stop + 1] == NEUTRAL_PREFIX
        and stop + 1 == len(text)
    ]
    return found + trailing


def candidates(text: str, start: int, *, toneless: bool) -> list[Candidate]:
    lead = text[start] == NEUTRAL_PREFIX
    first = start + 1 if lead else start
    found: list[Candidate] = []
    for length in (3, 2, 1):
        piece = text[first : first + length]
        if len(piece) != length or piece not in INVENTORY:
            continue
        for tone, erhua, stop in endings(text, first + length, lead=lead):
            chosen = 1 if tone is None and not toneless else tone
            syllable = attempt(PARTS[piece], chosen, erhua=erhua)
            if syllable is not None:
                found.append((syllable, stop))
    found.sort(key=lambda candidate: -candidate[1])
    return found


def divide(text: str, *, toneless: bool) -> list[Syllable] | None:
    size = len(text)
    reached = [False] * (size + 1)
    reached[0] = True
    options: list[list[Candidate]] = [[] for _ in range(size)]
    for start in range(size):
        if reached[start]:
            options[start] = candidates(text, start, toneless=toneless)
            for _, stop in options[start]:
                reached[stop] = True
    choices: list[Candidate | None] = [None] * size
    for start in reversed(range(size)):
        choices[start] = next(
            (
                option
                for option in options[start]
                if option[1] == size or choices[option[1]] is not None
            ),
            None,
        )
    found: list[Syllable] = []
    start = 0
    while start < size:
        choice = choices[start]
        if choice is None:
            return None
        found.append(choice[0])
        start = choice[1]
    return found


def normalize(word: str) -> str:
    foreign = FOREIGN.search(word)
    if foreign:
        letter = foreign[0]
        message = (
            f"{letter} in {show(word)} is a Bopomofo letter "
            "for a language other than Mandarin"
        )
        raise TaiwanPhoneticsError(message, "foreign_bopomofo")

    def empty_rime(found: re.Match[str]) -> str:
        initial = found[1]
        if initial not in EMPTY_RIME_INITIALS:
            message = f"ㄭ follows only {''.join(EMPTY_RIME_INITIALS)}, in {show(word)}"
            raise TaiwanPhoneticsError(message, "malformed")
        return initial

    return EMPTY_RIME.sub(
        empty_rime, LOOK_ALIKE.sub(lambda found: LOOK_ALIKES[found[0]], word)
    )


def read_zhuyin(word: str, *, toneless: bool) -> list[Syllable]:
    text = normalize(word)
    found = divide(text, toneless=toneless)
    if found is None:
        single(text)
        message = f"cannot divide {show(word)} into zhuyin syllables"
        raise TaiwanPhoneticsError(message, "malformed")
    return found
