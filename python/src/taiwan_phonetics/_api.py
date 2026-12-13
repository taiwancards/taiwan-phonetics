from ._errors import TaiwanPhoneticsError, show
from ._schemes import Unmarked, scheme
from ._spelling import Tones, check_tones, resolve, spell
from ._syllable import Syllable
from ._text import WHITE_SPACE, Word, expect_unicode, tokens
from ._zhuyin import read_zhuyin

type Item = list[Syllable] | str


def unmarked_option(value: object) -> Unmarked | None:
    match value:
        case None:
            return None
        case "toneless":
            return "toneless"
        case "notation":
            return "notation"
        case _:
            message = f"unmarked must be None, toneless or notation, got {show(value)}"
            raise TaiwanPhoneticsError(message, "invalid_option")


def source(from_: object, unmarked: object) -> tuple[str | None, Unmarked | None]:
    mark = unmarked_option(unmarked)
    return (None if from_ is None else resolve(from_)), mark


def read(text: object, from_: object, unmarked: object) -> list[Item]:
    system, mark = source(from_, unmarked)
    found = tokens(text)
    latin = None if system == "zhuyin" else scheme(system or "pinyin")
    words = [token for token in found if isinstance(token, Word)]
    if system is not None:
        wrong = next(
            (word for word in words if word.zhuyin != (system == "zhuyin")), None
        )
        if wrong is not None:
            label = "zhuyin" if latin is None else latin.label
            message = f"{show(wrong.text)} is not {label}"
            raise TaiwanPhoneticsError(message, "wrong_script")
    mode = (
        latin.mode([word.text for word in words if not word.zhuyin])
        if latin
        else "plain"
    )
    items: list[Item] = []
    for token in found:
        match token:
            case str():
                items.append(token)
            case Word(text=word, zhuyin=True):
                items.append(read_zhuyin(word, toneless=mark == "toneless"))
            case Word(text=word):
                items.append((latin or scheme("pinyin")).syllables(word, mode, mark))
    return items


def flatten(items: list[Item]) -> list[Syllable]:
    return [syllable for item in items if isinstance(item, list) for syllable in item]


def convert(
    text: str,
    *,
    to: str,
    from_: str | None = None,
    tones: Tones | None = None,
    unmarked: Unmarked | None = None,
) -> str:
    system = resolve(to)
    chosen = check_tones(system, tones)
    output: list[str] = []
    previous_word = False
    for item in read(text, from_, unmarked):
        if isinstance(item, list):
            if previous_word:
                output.append(" ")
            output.append(
                " ".join(spell(syllable, system, chosen) for syllable in item)
            )
        else:
            output.append(item)
        previous_word = isinstance(item, list)
    return "".join(output)


def to_zhuyin(text: str) -> str:
    return convert(text, to="zhuyin")


def to_pinyin(text: str, *, numbered: bool = False) -> str:
    return convert(text, to="pinyin", tones="numbers" if numbered else "marks")


def syllables(
    text: str, *, from_: str | None = None, unmarked: Unmarked | None = None
) -> list[Syllable]:
    return flatten(read(text, from_, unmarked))


def one(text: object, from_: object, unmarked: object) -> Syllable:
    source(from_, unmarked)
    if not isinstance(text, str):
        message = f"expected a str, got {type(text).__name__}"
        raise TaiwanPhoneticsError(message, "not_a_string")
    expect_unicode(text)
    if any(char in WHITE_SPACE for char in text):
        message = f"expected one syllable, got {show(text)}"
        raise TaiwanPhoneticsError(message, "malformed")
    items = read(text, from_, unmarked)
    found = flatten(items)
    if len(found) != 1 or len(items) != 1:
        message = f"expected one syllable in {show(text)}, found {len(found)}"
        raise TaiwanPhoneticsError(message, "malformed")
    return found[0]


def syllable(
    text: str, *, from_: str | None = None, unmarked: Unmarked | None = None
) -> Syllable:
    return one(text, from_, unmarked)


def valid(text: object, *, from_: str | None = None) -> bool:
    source(from_, None)
    try:
        one(text, from_, None)
    except TaiwanPhoneticsError:
        return False
    return True
