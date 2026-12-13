# taiwan-phonetics · 臺灣華語注音與拼音

For Taiwanese Mandarin: conversion between zhuyin, Hanyu Pinyin, Tongyong Pinyin, Wade–Giles and
MPS II; syllable validation against CNS 11643; tone sandhi. This is the Python edition.

臺灣華語的注音、漢語拼音、通用拼音、威妥瑪拼音跟注音二式互轉，依 CNS 11643 驗證音節，並套用變調規則。
這是 Python 版。

**English** · [中文](#中文)

## English

Requires Python 3.14 or later; fully typed, no dependencies. It is built from the same tables as
the Ruby gem and the npm package of the same name and passes the same 7,596 shared test cases. Only
the 418 syllables in the CNS 11643 voice index are accepted. Zhuyin follows the Ministry of
Education standard; Hanyu Pinyin follows its orthography rules for tone marks and apostrophes;
Tongyong Pinyin, MPS II and Wade–Giles follow the Ministry of Education and passport tables.
Verification and the comparison with other converters are described in the
[repository README](https://github.com/taiwancards/taiwan-phonetics#verification).

```sh
pip install taiwan-phonetics
```

```python
>>> from taiwan_phonetics import convert, sandhi, to_pinyin, to_zhuyin
>>> to_pinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ")
'tái běi jié yùn'
>>> to_zhuyin("Gāoxióng, Dànshuǐ")
'ㄍㄠ ㄒㄩㄥˊ, ㄉㄢˋ ㄕㄨㄟˇ'
>>> convert("ㄐㄧ ㄌㄨㄥˊ", to="wade_giles")
'chi1 lung2'
>>> [t.surface.to_pinyin() for t in sandhi([[("一起", "yī qǐ"), ("去", "qù")]])]
['yì', 'qǐ', 'qù']
```

| Function                                                                  | Returns                                                         |
| ------------------------------------------------------------------------- | --------------------------------------------------------------- |
| `convert(text, *, to, from_=None, tones=None, unmarked=None)`             | the text respelled; punctuation, digits and spacing kept        |
| `to_zhuyin(text)`, `to_pinyin(text, *, numbered=False)`                   | shortcuts for `convert`                                         |
| `syllables(text, *, from_=None, unmarked=None)`                           | a list of `Syllable`                                            |
| `syllable(text, *, from_=None, unmarked=None)`                            | exactly one `Syllable`                                          |
| `valid(text, *, from_=None)`                                              | `True` or `False`, never an error for unreadable text           |
| `sandhi(phrases)`                                                         | `Token`s with `text`, `underlying`, `surface` and `changed`     |
| `Syllable(*, initial=None, medial=None, final=None, tone=1, erhua=False)` | frozen; `spell(system, *, tones)`, `to_zhuyin()`, `to_pinyin()` |

Systems are `"zhuyin"`, `"pinyin"`, `"tongyong"`, `"wade_giles"` and `"mps2"`, or their Chinese
names (注音, 漢語拼音, 通用拼音, 威妥瑪拼音, 注音二式); `from_` may be omitted for zhuyin and Hanyu
Pinyin. `tones` is `"marks"`, `"numbers"` or `"none"`; `unmarked` is `"notation"` or `"toneless"`.
Unreadable text raises `TaiwanPhoneticsError`, whose `kind` is one of `TaiwanPhoneticsError.KINDS`.
Input forms, sandhi rules, error kinds and limits are described in the
[repository README](https://github.com/taiwancards/taiwan-phonetics#readme).

The 45 tests cover the 7,596 shared cases, the examples above and the built tables;
`uv sync --locked && uv run pytest` reproduces them, and `uv run mypy` and `uv run pyright` check the
types in strict mode. On an Apple M5 Max under Python 3.14.10, it converts about 130,000 syllables
per second at one call per syllable; the measurement and the comparison with other converters are
in the repository README.

MIT License. The syllable inventory in `_tables.py` is derived from
數位發展部，CNS11643中文標準交換碼全字庫網站，<https://www.cns11643.gov.tw>, under the Open Government
Data License, version 1.0 (政府資料開放授權條款－第1版); see
[NOTICES.md](https://github.com/taiwancards/taiwan-phonetics/blob/main/python/NOTICES.md). Den Patin
丁丹旭 (<hi@dpat.in>), Taipei, Taiwan.

## 中文

需要 Python 3.14 以上，有完整的型別標註，沒有相依套件。
這一版跟同名的 Ruby gem、npm 套件用同一份表格建置，也通過同一批 7,596 個共用測試案例。
只接受 CNS 11643 音檔說明文件裡的 418 個音節。
注音照教育部的標準，漢語拼音的聲調符號跟隔音符號照正詞法，
通用拼音、注音二式跟威妥瑪拼音照教育部跟護照的對照表。
怎麼驗證、跟其他轉換工具比起來怎麼樣，都寫在[專案的 README](https://github.com/taiwancards/taiwan-phonetics#驗證)。

```sh
pip install taiwan-phonetics
```

```pycon
>>> from taiwan_phonetics import convert, sandhi, to_pinyin, to_zhuyin
>>> to_pinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ")
'tái běi jié yùn'
>>> to_zhuyin("Gāoxióng, Dànshuǐ")
'ㄍㄠ ㄒㄩㄥˊ, ㄉㄢˋ ㄕㄨㄟˇ'
>>> convert("ㄐㄧ ㄌㄨㄥˊ", to="wade_giles")
'chi1 lung2'
>>> [t.surface.to_pinyin() for t in sandhi([[("一起", "yī qǐ"), ("去", "qù")]])]
['yì', 'qǐ', 'qù']
```

| 函式                                                                      | 回傳                                                                 |
| ------------------------------------------------------------------------- | -------------------------------------------------------------------- |
| `convert(text, *, to, from_=None, tones=None, unmarked=None)`             | 換成目標系統拼法的字串；標點、數字跟空白照原樣保留                   |
| `to_zhuyin(text)`、`to_pinyin(text, *, numbered=False)`                   | `convert` 的簡寫                                                     |
| `syllables(text, *, from_=None, unmarked=None)`                           | `Syllable` 組成的 list                                               |
| `syllable(text, *, from_=None, unmarked=None)`                            | 剛好一個 `Syllable`                                                  |
| `valid(text, *, from_=None)`                                              | `True` 或 `False`，讀不懂的字串也不會丟出錯誤                        |
| `sandhi(phrases)`                                                         | 帶有 `text`、`underlying`、`surface`、`changed` 的 `Token`           |
| `Syllable(*, initial=None, medial=None, final=None, tone=1, erhua=False)` | 不能修改；有 `spell(system, *, tones)`、`to_zhuyin()`、`to_pinyin()` |

系統名稱是 `"zhuyin"`、`"pinyin"`、`"tongyong"`、`"wade_giles"`、`"mps2"`，
也可以用中文名稱（注音、漢語拼音、通用拼音、威妥瑪拼音、注音二式）；注音跟漢語拼音可以不寫 `from_`。
`tones` 可以是 `"marks"`、`"numbers"` 或 `"none"`；`unmarked` 可以是 `"notation"` 或 `"toneless"`。
讀不懂的字串會丟出 `TaiwanPhoneticsError`，它的 `kind` 是 `TaiwanPhoneticsError.KINDS` 其中之一。
支援的輸入寫法、變調規則、錯誤種類跟限制，都寫在[專案的 README](https://github.com/taiwancards/taiwan-phonetics#中文)。

45 個測試涵蓋 7,596 個共用案例、上面的範例跟建置出來的表格；
用 `uv sync --locked && uv run pytest` 就能重現，`uv run mypy` 跟 `uv run pyright` 用 strict 模式檢查型別。
在 Apple M5 Max、Python 3.14.10 上，一次呼叫轉一個音節，每秒大約 130,000 個音節；
量測方式，還有跟其他轉換工具的比較，都寫在專案的 README。

MIT 授權。`_tables.py` 裡的音節表衍生自數位發展部，CNS11643中文標準交換碼全字庫網站，
<https://www.cns11643.gov.tw>，依政府資料開放授權條款－第1版使用；
詳見 [NOTICES.md](https://github.com/taiwancards/taiwan-phonetics/blob/main/python/NOTICES.md)。
Den Patin 丁丹旭（<hi@dpat.in>），臺灣臺北。
