import json
from typing import Final, Literal, Self, get_args, override

type ErrorKind = Literal[
    "not_a_string",
    "invalid_encoding",
    "han_character",
    "unknown_system",
    "invalid_option",
    "foreign_bopomofo",
    "tone_digits_after_zhuyin",
    "mixed_tone_notation",
    "missing_tone_digit",
    "ambiguous",
    "no_spelling",
    "not_in_inventory",
    "wrong_script",
    "toneless_sandhi",
    "sandhi_shape",
    "malformed",
]

KINDS: Final[tuple[ErrorKind, ...]] = get_args(ErrorKind.__value__)


class TaiwanPhoneticsError(Exception):
    KINDS: Final = KINDS

    kind: ErrorKind

    def __init__(self, message: str, kind: ErrorKind) -> None:
        if kind not in KINDS:
            unknown = f"unknown error kind {kind!r}"
            raise ValueError(unknown)
        super().__init__(message)
        self.kind = kind

    @override
    def __reduce__(self) -> tuple[type[Self], tuple[str, ErrorKind]]:
        return (type(self), (str(self), self.kind))


def show(value: object) -> str:
    if isinstance(value, str):
        return json.dumps(value, ensure_ascii=False)
    return repr(value)
