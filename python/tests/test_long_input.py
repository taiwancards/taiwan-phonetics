from concurrent.futures import ThreadPoolExecutor
from typing import TYPE_CHECKING

import pytest

from taiwan_phonetics import (
    TaiwanPhoneticsError,
    syllables,
    to_pinyin,
    to_zhuyin,
    valid,
)

if TYPE_CHECKING:
    from collections.abc import Callable


def in_thread[T](run: Callable[[], T]) -> T:
    with ThreadPoolExecutor(max_workers=1) as pool:
        return pool.submit(run).result()


def test_divides_20000_unspaced_zhuyin_syllables_inside_a_thread() -> None:
    expected = " ".join(["zhēn zhū nǎi chá"] * 5000)
    assert in_thread(lambda: to_pinyin("ㄓㄣㄓㄨㄋㄞˇㄔㄚˊ" * 5000)) == expected
    assert in_thread(lambda: len(syllables("ㄊㄞˊㄅㄟˇ" * 10000))) == 20000


def test_divides_20000_pinyin_syllables_without_separators_inside_a_thread() -> None:
    expected = " ".join(["ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ"] * 5000)
    assert in_thread(lambda: to_zhuyin("zhēnzhūnǎichá" * 5000)) == expected
    assert in_thread(lambda: len(syllables("taibei" * 10000))) == 20000


@pytest.mark.parametrize(
    ("text", "convert"),
    [("ㄇㄚ" * 20000 + "ㄐㄚ", to_pinyin), ("zhēnzhūnǎichá" * 5000 + "x", to_zhuyin)],
)
def test_refuses_long_input_it_cannot_divide_with_its_own_error(
    text: str, convert: Callable[[str], str]
) -> None:
    assert in_thread(lambda: valid(text)) is False
    with pytest.raises(TaiwanPhoneticsError) as raised:
        in_thread(lambda: convert(text))
    assert raised.value.kind == "malformed"


def test_reads_long_runs_of_look_alike_marks_in_linear_time() -> None:
    assert to_pinyin("·" * 20000 + " ㄇㄚ") == "·" * 20000 + " mā"
