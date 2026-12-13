import dataclasses
import unicodedata
from bisect import bisect_right
from typing import Final

from ._errors import TaiwanPhoneticsError

HAN: Final = (
    (0x2E80, 0x2E99),
    (0x2E9B, 0x2EF3),
    (0x2F00, 0x2FD5),
    (0x3005, 0x3005),
    (0x3007, 0x3007),
    (0x3021, 0x3029),
    (0x3038, 0x303B),
    (0x3400, 0x4DBF),
    (0x4E00, 0x9FFF),
    (0xF900, 0xFA6D),
    (0xFA70, 0xFAD9),
    (0x16FE2, 0x16FE3),
    (0x16FF0, 0x16FF6),
    (0x20000, 0x2A6DF),
    (0x2A700, 0x2B81D),
    (0x2B820, 0x2CEAD),
    (0x2CEB0, 0x2EBE0),
    (0x2EBF0, 0x2EE5D),
    (0x2F800, 0x2FA1D),
    (0x30000, 0x3134A),
    (0x31350, 0x33479),
)
HAN_STARTS: Final = tuple(start for start, _ in HAN)
WHITE_SPACE: Final = frozenset(
    map(chr, [*range(0x09, 0x0E), 0x20, 0x85, 0xA0, 0x1680, *range(0x2000, 0x200B)])
) | frozenset(map(chr, [0x2028, 0x2029, 0x202F, 0x205F, 0x3000]))
FULL_WIDTH: Final = (
    range(0xFF10, 0xFF1A),
    range(0xFF21, 0xFF3B),
    range(0xFF41, 0xFF5B),
)
FULL_WIDTH_APOSTROPHE: Final = 0xFF07
FULL_WIDTH_OFFSET: Final = 0xFEE0
TONE_LETTERS: Final = "ˉˊˇˋ˙"
LOOK_ALIKES: Final = "´`｀^·・•‧一丨︱"
APOSTROPHES: Final = "'’ʼ`‘"
NUMERALS: Final = frozenset("0123456789⁰¹²³⁴⁵")
LATIN_EXTRA: Final = NUMERALS | {"˚"}


@dataclasses.dataclass(frozen=True, slots=True)
class Word:
    text: str
    zhuyin: bool


type Token = Word | str


def han(char: str) -> bool:
    code = ord(char)
    index = bisect_right(HAN_STARTS, code) - 1
    return index >= 0 and code <= HAN[index][1]


def zhuyin_core(char: str) -> bool:
    return "ㄅ" <= char <= "ㄯ" or "ㆠ" <= char <= "ㆿ" or char in TONE_LETTERS


def zhuyin_char(char: str) -> bool:
    return zhuyin_core(char) or char in LOOK_ALIKES


def latin_char(char: str) -> bool:
    if zhuyin_core(char) or han(char):
        return False
    return char in LATIN_EXTRA or unicodedata.category(char)[0] in "LM"


def folded(char: str) -> str:
    code = ord(char)
    if code == FULL_WIDTH_APOSTROPHE or any(code in block for block in FULL_WIDTH):
        return chr(code - FULL_WIDTH_OFFSET)
    return char


def continues(text: str, at: int) -> bool:
    char = text[at]
    if latin_char(char):
        return True
    if char in APOSTROPHES:
        return at + 1 < len(text) and latin_char(text[at + 1])
    return (char == ":" and text[at - 1] in "uU") or (
        char == "^" and text[at - 1] in "eE"
    )


def latin_end(text: str, start: int) -> int:
    end = start + 1
    while end < len(text) and continues(text, end):
        end += 1
    return end


def zhuyin_end(text: str, start: int) -> tuple[int, bool]:
    end = start
    core = False
    while end < len(text) and zhuyin_char(text[end]):
        core = core or zhuyin_core(text[end])
        end += 1
    return end, core


def latin(found: list[Token], text: str) -> Token:
    if not all(char in NUMERALS for char in text):
        return Word(text, zhuyin=False)
    if found and isinstance(found[-1], Word) and found[-1].zhuyin:
        message = f"tone digits after zhuyin are not a zhuyin notation: {text}"
        raise TaiwanPhoneticsError(message, "tone_digits_after_zhuyin")
    return text


def others(text: str) -> list[Token]:
    for char in text:
        if han(char):
            message = f"{char} is a Han character; convert readings, not characters"
            raise TaiwanPhoneticsError(message, "han_character")
    return list(text)


def expect_unicode(text: str) -> None:
    if any("\ud800" <= char <= "\udfff" for char in text):
        message = "text is not valid Unicode"
        raise TaiwanPhoneticsError(message, "invalid_encoding")


def tokens(text: object) -> list[Token]:
    if not isinstance(text, str):
        message = f"expected a str, got {type(text).__name__}"
        raise TaiwanPhoneticsError(message, "not_a_string")
    expect_unicode(text)
    source = "".join(map(folded, text))
    found: list[Token] = []
    position = 0
    while position < len(source):
        end, core = zhuyin_end(source, position)
        if core:
            found.append(Word(source[position:end], zhuyin=True))
        elif latin_char(source[position]):
            end = latin_end(source, position)
            found.append(latin(found, source[position:end]))
        else:
            end = max(end, position + 1)
            found.extend(others(source[position:end]))
        position = end
    return found
