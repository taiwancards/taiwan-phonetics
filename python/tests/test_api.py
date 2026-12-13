import copy
import dataclasses
import json
import re
import tomllib
from pathlib import Path
from typing import TYPE_CHECKING, Any, cast

import pytest

import taiwan_phonetics
from taiwan_phonetics import (
    Phrases,
    Syllable,
    TaiwanPhoneticsError,
    convert,
    sandhi,
    syllable,
    syllables,
    to_pinyin,
    to_zhuyin,
    valid,
)

if TYPE_CHECKING:
    from collections.abc import Callable

ROOT = Path(__file__).resolve().parents[2]


def fails(kind: str, run: Callable[[], object]) -> None:
    with pytest.raises(TaiwanPhoneticsError) as raised:
        run()
    assert raised.value.kind == kind, str(raised.value)


class TestModule:
    def test_exports_exactly_the_documented_names(self) -> None:
        assert sorted(taiwan_phonetics.__all__) == [
            "ErrorKind",
            "Phrases",
            "Syllable",
            "TaiwanPhoneticsError",
            "Token",
            "Tones",
            "Unmarked",
            "__version__",
            "convert",
            "sandhi",
            "syllable",
            "syllables",
            "to_pinyin",
            "to_zhuyin",
            "valid",
        ]

    def test_version_matches_the_other_editions_and_the_changelog(self) -> None:
        project = tomllib.loads(
            (ROOT / "python" / "pyproject.toml").read_text(encoding="utf-8")
        )
        package = json.loads((ROOT / "js" / "package.json").read_text(encoding="utf-8"))
        gem = (ROOT / "lib" / "taiwan_phonetics" / "version.rb").read_text(
            encoding="utf-8"
        )
        changelog = (ROOT / "CHANGELOG.md").read_text(encoding="utf-8")
        version = taiwan_phonetics.__version__
        assert project["project"]["version"] == version
        assert package["version"] == version
        assert f'VERSION = "{version}"' in gem
        assert re.search(r"^## (\S+)", changelog, re.MULTILINE)[1] == version  # type: ignore[index]


class TestReadmeExamples:
    def test_conversions(self) -> None:
        assert to_pinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ") == "tái běi jié yùn"
        assert to_zhuyin("zhēnzhū nǎichá") == "ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ"
        assert to_zhuyin("Nǐ hǎo, Táiwān!") == "ㄋㄧˇ ㄏㄠˇ, ㄊㄞˊ ㄨㄢ!"
        assert to_pinyin("ㄌㄜˋㄙㄜˋ，ㄒㄧㄥ ㄑㄧˊ ㄙㄢ。") == "lè sè，xīng qí sān。"
        assert convert("ㄧㄝˋ ㄕˋ", to="tongyong") == "yè shìh"
        assert convert("ㄧㄝˋ ㄕˋ", to="wade_giles") == "yeh4 shih4"
        assert convert("ㄧㄝˋ ㄕˋ", to="mps2") == "yè shr̀"
        assert convert("ㄧㄝˋ ㄕˋ", to="pinyin", tones="numbers") == "ye4 shi4"
        assert convert("ㄧㄝˋ ㄕˋ", to="pinyin", tones="none") == "ye shi"
        assert convert("t'ai2-pei3", from_="wade_giles", to="zhuyin") == "ㄊㄞˊ-ㄅㄟˇ"
        assert (
            convert("ts'ai4 ying1 wen2", from_="wade_giles", to="pinyin")
            == "cài yīng wén"
        )
        assert (
            convert("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", to="漢語拼音") == "biàn lì shāng diàn"
        )
        assert convert("Taipei", from_="wade_giles", to="zhuyin") == "ㄉㄞ ㄅㄟ"
        assert (
            to_pinyin("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", numbered=True)
            == "bian4 li4 shang1 dian4"
        )
        assert to_zhuyin("Gāoxióng, Dànshuǐ") == "ㄍㄠ ㄒㄩㄥˊ, ㄉㄢˋ ㄕㄨㄟˇ"
        assert to_pinyin("ㄐㄧㄚㄧˋ") == "jiā yì"
        assert convert("ㄐㄧ ㄌㄨㄥˊ", to="wade_giles") == "chi1 lung2"
        assert convert("ㄏㄨㄚ ㄌㄧㄢˊ", to="通用拼音") == "hua lián"
        assert convert("Kao1-hsiung2", from_="wade_giles", to="pinyin") == "gāo-xióng"

    def test_validation_and_syllables(self) -> None:
        assert valid("ㄐㄩㄝˊ") is True
        assert valid("ㄐㄚ") is False
        assert syllable("ㄓㄨㄤˋ") == Syllable(
            initial="ㄓ", medial="ㄨ", final="ㄤ", tone=4
        )
        assert repr(syllable("ㄓㄨㄤˋ")) == (
            "Syllable(initial='ㄓ', medial='ㄨ', final='ㄤ', tone=4, erhua=False)"
        )
        assert str(syllable("ㄓㄨㄤˋ")) == "ㄓㄨㄤˋ"
        assert syllable("ㄓㄨㄤˋ").spell("wade_giles") == "chuang4"

    def test_forms_people_type(self) -> None:
        typed = [
            "nǐ hǎo",
            "Nǐhǎo",
            "ni3 hao3",
            "ni3hao3",
            "NI3 HAO3",
            "ni³ hao³",
            "nĭ hăo",
            "ｎｉ３ｈａｏ３",
            "ㄋㄧˇㄏㄠˇ",
            "ㄋ一ˇㄏㄠˇ",
        ]
        assert {to_zhuyin(text) for text in typed} == {"ㄋㄧˇ ㄏㄠˇ"}
        assert to_zhuyin("xièxie") == "ㄒㄧㄝˋ ˙ㄒㄧㄝ"
        assert to_zhuyin("ni hao") == "ㄋㄧ ㄏㄠ"
        assert convert("ma", to="zhuyin", unmarked="notation") == "˙ㄇㄚ"
        assert convert("xièxie", to="zhuyin", unmarked="toneless") == "ㄒㄧㄝˋ ㄒㄧㄝ"

    def test_tone_sandhi(self) -> None:
        def surface(phrases: Phrases, system: str = "zhuyin") -> list[str]:
            return [token.surface.spell(system) for token in sandhi(phrases)]

        assert surface([[["我", "ㄨㄛˇ"], ["很好", "ㄏㄣˇ ㄏㄠˇ"]]]) == [
            "ㄨㄛˇ",
            "ㄏㄣˊ",
            "ㄏㄠˇ",
        ]
        assert surface([[["我很好", "ㄨㄛˇ ㄏㄣˇ ㄏㄠˇ"]]]) == [
            "ㄨㄛˊ",
            "ㄏㄣˊ",
            "ㄏㄠˇ",
        ]
        assert surface(
            [[["一起", "yī qǐ"], ["去", "qù"]], [["不要", "bù yào"]]], "pinyin"
        ) == [
            "yì",
            "qǐ",
            "qù",
            "bú",
            "yào",
        ]
        assert [token.changed for token in sandhi([[["不要", "ㄅㄨˋ ㄧㄠˋ"]]])] == [
            True,
            False,
        ]


class TestReturnedValues:
    def test_syllables_returns_a_fresh_list_of_syllables(self) -> None:
        found = syllables("ㄐㄧㄝˊ ㄩㄣˋ, jié yùn")
        assert isinstance(found, list)
        assert len(found) == 4
        assert all(isinstance(item, Syllable) for item in found)
        found.pop()
        assert len(syllables("ㄐㄧㄝˊ ㄩㄣˋ, jié yùn")) == 4
        assert syllables("tái wān") == syllables("ㄊㄞˊ ㄨㄢ")
        assert syllables("t'ai2-wan1", from_="wade_giles") == syllables("ㄊㄞˊㄨㄢ")

    def test_a_syllable_has_five_fields_and_no_others(self) -> None:
        found = syllable("ㄉㄧㄢˇㄦ")
        assert [field.name for field in dataclasses.fields(found)] == [
            "initial",
            "medial",
            "final",
            "tone",
            "erhua",
        ]
        assert dataclasses.asdict(found) == {
            "initial": "ㄉ",
            "medial": "ㄧ",
            "final": "ㄢ",
            "tone": 3,
            "erhua": True,
        }
        assert syllable("ma", unmarked="toneless").tone is None
        assert syllable("˙ㄇㄚ").tone == 5

    def test_sandhi_tokens_carry_text_underlying_surface_and_changed(self) -> None:
        tokens = sandhi([[["一點兒", "ㄧ ㄉㄧㄢˇㄦ"]]])
        assert [token.text for token in tokens] == ["一", "點兒"]
        assert [(token.underlying.tone, token.surface.tone) for token in tokens] == [
            (1, 4),
            (3, 3),
        ]
        assert [token.changed for token in tokens] == [True, False]
        assert sandhi(([("好", "ㄏㄠˇ")],))[0].surface == syllable("ㄏㄠˇ")

    def test_output_does_not_depend_on_earlier_calls(self) -> None:
        first = convert("ㄋㄧˇㄏㄠˇ", to="pinyin")
        fails("mixed_tone_notation", lambda: to_zhuyin("nǐ hao3"))
        fails("malformed", lambda: to_zhuyin("xyz"))
        assert convert("ㄋㄧˇㄏㄠˇ", to="pinyin") == first


class TestImmutability:
    def test_syllables_are_frozen_and_hashable(self) -> None:
        found = syllable("ㄇㄚˇ")
        with pytest.raises(dataclasses.FrozenInstanceError):
            cast("Any", found).tone = 2
        assert found.tone == 3
        assert {found, syllable("ㄇㄚˇ")} == {found}

    def test_replace_returns_a_new_syllable(self) -> None:
        found = syllable("ㄇㄚˇ")
        changed = found.replace(tone=2, erhua=True)
        assert changed is not found
        assert changed.to_pinyin() == "már"
        assert found.to_pinyin() == "mǎ"
        assert dataclasses.replace(found, tone=4).to_zhuyin() == "ㄇㄚˋ"
        fails("not_in_inventory", lambda: syllable("ㄜˋ").replace(erhua=True))
        with pytest.raises(TypeError):
            found.replace(**cast("Any", {"sound": 2}))

    def test_sandhi_tokens_are_frozen(self) -> None:
        token = sandhi([[["好", "ㄏㄠˇ"]]])[0]
        with pytest.raises(dataclasses.FrozenInstanceError):
            cast("Any", token).text = "你"


class TestSyllable:
    def test_constructs_from_components_with_the_ruby_defaults(self) -> None:
        built = Syllable(initial="ㄇ", final="ㄚ")
        assert dataclasses.astuple(built) == ("ㄇ", None, "ㄚ", 1, False)
        assert Syllable(initial="ㄇ", final="ㄚ", tone=None).to_zhuyin() == "ㄇㄚ"
        assert Syllable(medial="ㄧ").to_pinyin() == "yī"

    def test_refuses_what_the_inventory_does_not_hold(self) -> None:
        fails("not_in_inventory", lambda: Syllable(initial="ㄐ", final="ㄚ"))
        fails("not_in_inventory", lambda: Syllable(initial="ㄇㄚ"))
        fails("not_in_inventory", lambda: Syllable(initial="", final="ㄚ"))
        fails("not_in_inventory", Syllable)
        fails("not_in_inventory", lambda: Syllable(initial="ㄑ", tone=2))
        fails("not_in_inventory", lambda: Syllable(final="ㄦ", erhua=True))
        fails(
            "not_in_inventory",
            lambda: Syllable(initial=cast("Any", ["ㄇ"]), final="ㄚ"),
        )
        fails("invalid_option", lambda: Syllable(final="ㄚ", tone=6))
        fails("invalid_option", lambda: Syllable(final="ㄚ", tone=cast("Any", "1")))
        flag: object = True
        fails("invalid_option", lambda: Syllable(final="ㄚ", tone=cast("Any", flag)))
        fails("invalid_option", lambda: Syllable(final="ㄚ", erhua=cast("Any", 1)))

    def test_spells_itself_in_every_system(self) -> None:
        found = syllable("ㄓˋ")
        assert found.spell() == "ㄓˋ"
        assert found.spell("zhuyin", tones="none") == "ㄓ"
        assert found.spell("pinyin") == "zhì"
        assert found.spell("tongyong") == "jhìh"
        assert found.spell("wade_giles") == "chih4"
        assert found.spell("mps2") == "jr̀"
        assert found.spell("注音二式", tones="numbers") == "jr4"
        assert found.to_pinyin(numbered=True) == "zhi4"
        assert str(found) == "ㄓˋ"

    def test_refuses_spellings_a_system_does_not_have(self) -> None:
        fails("unknown_system", lambda: syllable("ㄇㄚ").spell("yale"))
        fails("unknown_system", lambda: syllable("ㄇㄚ").spell(cast("Any", None)))
        fails(
            "invalid_option",
            lambda: syllable("ㄇㄚ").spell("pinyin", tones=cast("Any", "x")),
        )
        fails(
            "invalid_option", lambda: syllable("ㄇㄚ").spell("zhuyin", tones="numbers")
        )
        fails(
            "invalid_option",
            lambda: syllable("ㄇㄚ").spell("wade_giles", tones="marks"),
        )
        fails("no_spelling", lambda: syllable("ㄉㄧㄢˇㄦ").spell("mps2"))
        fails("no_spelling", lambda: syllable("ㄝˊ").spell("wade_giles"))


class TestValid:
    def test_accepts_attested_syllables_with_any_tone(self) -> None:
        texts = [
            "ㄓ",
            "ㄓˊ",
            "ㄓˇ",
            "ㄓˋ",
            "˙ㄓ",
            "ㄓ˙",
            "ㄓˉ",
            "ㄦ",
            "ㄧㄞˊ",
            "ㄌㄛ",
            "˙ㄑ",
        ]
        texts += ["ㄉㄧㄢˇㄦ", "yái", "lüè"]
        assert all(valid(text) for text in texts)

    def test_rejects_impossible_combinations_wrong_order_and_stray_marks(self) -> None:
        texts: list[object] = [
            "ㄐㄚ",
            "ㄍㄧ",
            "ㄚㄅ",
            "ㄅˊㄚ",
            "˙ㄇㄚˊ",
            "ㄇㄚˊˋ",
            "ㄑˊ",
        ]
        texts += ["ㄇㄚ ㄇㄚ", "", "jä", None, 3, b"ma", "ㄋㄧˇ　"]
        assert not any(valid(text) for text in texts)

    def test_accepts_a_syllable_of_a_named_romanization(self) -> None:
        assert valid("jhih", from_="通用拼音") is True
        assert valid("jhih", from_="tongyong") is True
        assert valid("jhih") is False


class TestDividingPinyin:
    def test_letters_before_one_tone_digit_must_make_one_syllable(self) -> None:
        for text in ["tia1", "bia1", "buo1", "shier4", "fong1"]:
            with pytest.raises(TaiwanPhoneticsError) as raised:
                to_zhuyin(text)
            assert raised.value.kind == "malformed", text
        assert valid("tia1") is False
        fails("missing_tone_digit", lambda: to_zhuyin("nihao3"))
        assert to_zhuyin("shi2er4") == "ㄕˊ ㄦˋ"
        assert to_zhuyin("tia") == "ㄊㄧ ㄚ"
        assert convert("tia1", to="zhuyin", unmarked="notation") == "˙ㄊㄧ ㄚ"

    def test_a_syllable_starts_with_a_o_or_e_only_after_an_apostrophe(self) -> None:
        assert to_zhuyin("yaner") == "ㄧㄚ ㄋㄜㄦ"
        assert to_zhuyin("yan'er") == "ㄧㄢ ㄦ"


class TestErrors:
    def test_one_error_class_with_a_kind(self) -> None:
        with pytest.raises(
            TaiwanPhoneticsError, match="臺 is a Han character"
        ) as raised:
            to_zhuyin("臺北")
        assert raised.value.kind == "han_character"
        assert isinstance(raised.value, Exception)
        assert len(TaiwanPhoneticsError.KINDS) == 16
        assert raised.value.kind in TaiwanPhoneticsError.KINDS
        copied = copy.deepcopy(raised.value)
        assert (copied.kind, str(copied)) == ("han_character", str(raised.value))
        with pytest.raises(ValueError, match="unknown error kind"):
            TaiwanPhoneticsError("message", cast("Any", "bogus"))

    def test_text_must_be_a_well_formed_str(self) -> None:
        fails("not_a_string", lambda: to_zhuyin(cast("Any", 42)))
        fails("not_a_string", lambda: convert(cast("Any", None), to="pinyin"))
        fails("not_a_string", lambda: syllables(cast("Any", b"ma")))
        fails("invalid_encoding", lambda: to_pinyin("ㄇㄚ\ud800"))
        fails("invalid_encoding", lambda: syllable("ㄇㄚ\ud800"))
        fails("invalid_encoding", lambda: syllable("ㄇ ㄚ\udc00"))
        assert valid("ㄇㄚ\ud800") is False
        fails("not_a_string", lambda: syllable(cast("Any", 42)))
        fails("unknown_system", lambda: syllable(cast("Any", 42), from_="bogus"))
        fails("malformed", lambda: syllable("ㄋㄧˇ ㄏㄠˇ"))
        fails("malformed", lambda: syllable("ㄏㄠˇ."))
        fails("malformed", lambda: syllable("Dà'ān"))
        fails("malformed", lambda: to_zhuyin("̀ma"))

    def test_options_are_checked(self) -> None:
        fails("unknown_system", lambda: convert("ㄇㄚ", to="ZHUYIN"))
        fails("unknown_system", lambda: syllables("ma", from_="hanyu"))
        fails(
            "invalid_option",
            lambda: convert("ㄇㄚ", to="pinyin", tones=cast("Any", "superscript")),
        )
        fails("invalid_option", lambda: convert("ma1", to="zhuyin", tones="numbers"))
        fails(
            "invalid_option",
            lambda: convert("ma", to="zhuyin", unmarked=cast("Any", "first")),
        )
        fails("unknown_system", lambda: valid("ㄇㄚ", from_="yale"))

    def test_sandhi_input_must_be_phrases_of_text_reading_pairs(self) -> None:
        fails("sandhi_shape", lambda: sandhi("我很好"))
        fails("sandhi_shape", lambda: sandhi([cast("Any", ["我", "ㄨㄛˇ"])]))
        fails("sandhi_shape", lambda: sandhi([[["我"]]]))
        fails("not_a_string", lambda: sandhi([[cast("Any", ["我", 3])]]))
        fails("sandhi_shape", lambda: sandhi([[["我很", "ㄨㄛˇ"]]]))
        fails("sandhi_shape", lambda: sandhi([[["我", "ㄨㄛˇ ㄏㄣˇ"]]]))
        fails("toneless_sandhi", lambda: sandhi([[["夜市", "ye shi"]]]))
        fails("han_character", lambda: sandhi([[["我", "我"]]]))
        assert sandhi([]) == []
