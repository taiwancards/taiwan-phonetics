import json
from pathlib import Path
from typing import TYPE_CHECKING, Any, cast

import pytest

from taiwan_phonetics import (
    Phrases,
    TaiwanPhoneticsError,
    Tones,
    Unmarked,
    convert,
    sandhi,
    syllable,
    syllables,
    valid,
)

if TYPE_CHECKING:
    from collections.abc import Callable

CASES = Path(__file__).resolve().parents[2] / "data" / "cases"
FILES = sorted(path.name for path in CASES.glob("*.json"))


def load(name: str) -> list[dict[str, Any]]:
    return cast(
        "list[dict[str, Any]]", json.loads((CASES / name).read_text(encoding="utf-8"))
    )


def outcome(run: Callable[[], object]) -> dict[str, object]:
    try:
        return {"expected": run()}
    except TaiwanPhoneticsError as error:
        return {"error": error.kind}


def tokens(phrases: object) -> dict[str, list[object]]:
    found = sandhi(cast("Phrases", phrases))
    return {
        "text": [token.text for token in found],
        "underlying": [token.underlying.tone for token in found],
        "surface": [token.surface.tone for token in found],
    }


def call(function: str, value: object, options: dict[str, str]) -> object:
    text = cast("str", value)
    from_ = options.get("from")
    unmarked = cast("Unmarked | None", options.get("unmarked"))
    match function:
        case "syllable":
            return syllable(text, from_=from_, unmarked=unmarked).to_zhuyin()
        case "syllables":
            return [
                str(found) for found in syllables(text, from_=from_, unmarked=unmarked)
            ]
        case "valid?":
            return valid(value, from_=from_)
        case _:
            found = sandhi(cast("Phrases", value))
            return [
                [token.text, token.underlying.tone, token.surface.tone]
                for token in found
            ]


def converted(entry: dict[str, Any]) -> str:
    options = cast("dict[str, str]", entry["options"])
    return convert(
        cast("str", entry["input"]),
        to=cast("str", entry["to"]),
        from_=cast("str | None", entry["from"]),
        tones=cast("Tones | None", options.get("tones")),
        unmarked=cast("Unmarked | None", options.get("unmarked")),
    )


def result(entry: dict[str, Any]) -> dict[str, object]:
    if "function" in entry:
        return outcome(
            lambda: call(entry["function"], entry["input"], entry["options"])
        )
    if "phrases" in entry:
        return outcome(lambda: tokens(entry["phrases"]))
    return outcome(lambda: converted(entry))


def test_finds_the_shared_cases() -> None:
    assert FILES == [
        "arguments.json",
        "canonical.json",
        "pinyin_input.json",
        "rejections.json",
        "sandhi.json",
        "systems.json",
        "text.json",
        "zhuyin_input.json",
    ]


def test_counts_the_shared_cases() -> None:
    assert sum(len(load(name)) for name in FILES) == 7596


@pytest.mark.parametrize("name", FILES)
def test_passes_every_case(name: str) -> None:
    entries = load(name)
    assert entries, f"{name} holds no cases"
    failures: list[tuple[dict[str, Any], dict[str, object]]] = []
    for entry in entries:
        wanted = (
            {"error": entry["error"]}
            if "error" in entry
            else {"expected": entry["expected"]}
        )
        got = result(entry)
        if got != wanted:
            failures.append((entry, got))
    assert failures == []
