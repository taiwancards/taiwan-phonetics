# taiwan-phonetics · 臺灣華語注音與拼音

Conversion between zhuyin, Hanyu Pinyin, Tongyong Pinyin, Wade–Giles and MPS II, syllable
validation against CNS 11643, and tone sandhi for Taiwanese Mandarin. Ruby, JavaScript and Python
editions built from one set of tables. Taiwan conventions only.

臺灣華語的注音、漢語拼音、通用拼音、威妥瑪拼音跟注音二式互轉，依 CNS 11643 驗證音節，並計算變調。
Ruby、JavaScript 跟 Python 三個版本用的是同一份表格。只做臺灣的用法。

**English** · [中文](#中文)

## English

The library maps a reading, written in any of five systems, onto a syllable of the Taiwanese
Mandarin inventory and spells it in any other. Each part follows a named standard:

- **Inventory.** The 418 toneless syllables (1,467 with tones) of the CNS 11643 voice index
  (全字庫音檔說明文件, Voice.zip 20250113). Nothing outside it is accepted.
- **Zhuyin.** The Ministry of Education's zhuyin standard (國語注音符號手冊): tone marks after the
  syllable, the neutral-tone dot before it, ㄦ after the syllable for erhua.
- **Hanyu Pinyin.** As adopted by the Ministry of Education in 2008 (中文譯音使用原則), with tone
  marks placed by the Hanyu Pinyin orthography rules and syllables divided by their apostrophe
  rule.
- **Tongyong Pinyin, MPS II, Wade–Giles.** The Ministry of Education's Tongyong Pinyin (2002) and
  MPS II (國語注音符號第二式, 1986), and Wade–Giles in the form of the passport table of the Bureau
  of Consular Affairs, Ministry of Foreign Affairs.
- **Tone sandhi.** The changes of 一, 不 and the third tone, computed over words and phrases
  grouped by the caller, with the underlying and the surface tone of each syllable.

None of the three editions has a runtime dependency. Input is read in the forms people type:
zhuyin without spaces, tone digits, superscripts, breves (ă), misplaced marks, `v` and `u:` for ü,
full-width letters, look-alike tone marks.

### Install

```ruby
gem "taiwan-phonetics"
```

```sh
npm install taiwan-phonetics
pip install taiwan-phonetics
```

Ruby 3.4 or later; Node 26 or later or a current browser ([`js/`](js)); Python 3.14 or later
([`python/`](python)). The JavaScript and Python APIs are described in their own READMEs.

### Use

```ruby
require "taiwan-phonetics"

TaiwanPhonetics.to_pinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ")          # => "tái běi jié yùn"
TaiwanPhonetics.to_zhuyin("zhēnzhū nǎichá")              # => "ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ"
TaiwanPhonetics.to_zhuyin("Nǐ hǎo, Táiwān!")             # => "ㄋㄧˇ ㄏㄠˇ, ㄊㄞˊ ㄨㄢ!"
TaiwanPhonetics.to_pinyin("ㄌㄜˋㄙㄜˋ，ㄒㄧㄥ ㄑㄧˊ ㄙㄢ。")      # => "lè sè，xīng qí sān。"

TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :tongyong)          # => "yè shìh"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :wade_giles)        # => "yeh4 shih4"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :mps2)              # => "yè shr̀"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :pinyin, tones: :numbers) # => "ye4 shi4"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :pinyin, tones: :none)    # => "ye shi"
TaiwanPhonetics.convert("t'ai2-pei3", from: :wade_giles, to: :zhuyin) # => "ㄊㄞˊ-ㄅㄟˇ"
TaiwanPhonetics.convert("ts'ai4 ying1 wen2", from: :wade_giles, to: :pinyin) # => "cài yīng wén"
TaiwanPhonetics.convert("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", to: "漢語拼音")  # => "biàn lì shāng diàn"

TaiwanPhonetics.valid?("ㄐㄩㄝˊ")  # => true
TaiwanPhonetics.valid?("ㄐㄚ")     # => false
TaiwanPhonetics.syllable("ㄓㄨㄤˋ")
# => #<data TaiwanPhonetics::Syllable initial="ㄓ", medial="ㄨ", final="ㄤ", tone=4, erhua=false>
TaiwanPhonetics.syllable("ㄓㄨㄤˋ").spell(:wade_giles)  # => "chuang4"

["nǐ hǎo", "Nǐhǎo", "ni3 hao3", "ni3hao3", "NI3 HAO3", "ni³ hao³", "nĭ hăo", "ｎｉ３ｈａｏ３",
 "ㄋㄧˇㄏㄠˇ", "ㄋ一ˇㄏㄠˇ"].map { |text| TaiwanPhonetics.to_zhuyin(text) }.uniq
# => ["ㄋㄧˇ ㄏㄠˇ"]
```

| Method                                                     | Returns                                                    |
| ---------------------------------------------------------- | ---------------------------------------------------------- |
| `convert(text, to:, from: nil, tones: nil, unmarked: nil)` | the text respelled; punctuation, digits and spacing kept   |
| `to_zhuyin(text)`, `to_pinyin(text, numbered: false)`      | shortcuts for `convert`                                    |
| `syllables(text, from: nil, unmarked: nil)`                | an array of `Syllable`                                     |
| `syllable(text, from: nil, unmarked: nil)`                 | exactly one `Syllable`                                     |
| `valid?(text, from: nil)`                                  | `true` or `false`, never an error for unreadable text      |
| `sandhi(phrases)`                                          | tokens with `text`, `underlying`, `surface` and `changed?` |

`Syllable` is a frozen `Data` value with `initial`, `medial`, `final`, `tone` (1 to 4, 5 for the
neutral tone, `nil` for none) and `erhua`, and the methods `to_zhuyin`, `to_pinyin(numbered:)`,
`spell(system, tones:)` and `with(**changes)`; `to_s` gives the zhuyin.

Zhuyin may be written without spaces; it is divided longest syllable first. In pinyin with tone
marks an unmarked syllable is neutral (`xièxie`); pinyin with no tones at all stays toneless
(`ni hao` → `ㄋㄧ ㄏㄠ`); `unmarked: :notation` or `unmarked: :toneless` forces one reading.
Unseparated pinyin is divided by the apostrophe rule: a syllable that starts with a, o or e after
another syllable takes an apostrophe, so `yaner` is ㄧㄚ ㄋㄜㄦ and `yan'er` is ㄧㄢ ㄦ. A
vowel-initial syllable is read without an apostrophe only where every division would need one
(`Dàān`, `shier`). In numbered pinyin the digits mark every boundary, so the letters before a
digit must form one syllable: `tia1` is refused like `fong1`.

### Systems

| System          | `to:` / `from:` | 中文       | Status in Taiwan                                                     |
| --------------- | --------------- | ---------- | -------------------------------------------------------------------- |
| Zhuyin          | `:zhuyin`       | 注音       | Standard in schools, dictionaries and keyboards                      |
| Hanyu Pinyin    | `:pinyin`       | 漢語拼音   | Official since 2009: road and MRT signs, one of the passport systems |
| Tongyong Pinyin | `:tongyong`     | 通用拼音   | Official 2002–2008; signs in Kaohsiung and the south                 |
| Wade–Giles      | `:wade_giles`   | 威妥瑪拼音 | Many personal names in passports, older place names                  |
| MPS II          | `:mps2`         | 注音二式   | Official 1986–2002; some names                                       |

`tones:` is `:marks` (the default; Wade–Giles has no marks and defaults to `:numbers`), `:numbers`
or `:none`. `from:` may be omitted for zhuyin and Hanyu Pinyin; the other systems overlap and must
be named. A system may also be named in Chinese, as in the table, or as 拼音, 威妥瑪 or
國語注音符號第二式.

### Tone sandhi

```ruby
TaiwanPhonetics.sandhi([[["我", "ㄨㄛˇ"], ["很好", "ㄏㄣˇ ㄏㄠˇ"]]]).map { |t| t.surface.to_zhuyin }
# => ["ㄨㄛˇ", "ㄏㄣˊ", "ㄏㄠˇ"]
TaiwanPhonetics.sandhi([[["一起", "yī qǐ"], ["去", "qù"]], [["不要", "bù yào"]]]).map { |t| t.surface.to_pinyin }
# => ["yì", "qǐ", "qù", "bú", "yào"]
TaiwanPhonetics.sandhi([[["不要", "ㄅㄨˋ ㄧㄠˋ"]]]).map(&:changed?)  # => [true, false]
```

The input is a list of phrases, each a list of words, each word a pair of characters and reading.
No rule crosses a phrase boundary.

1. 一 is tone 2 before a fourth tone and tone 4 before the others. It keeps tone 1 at the end of a
   phrase or of a longer word (唯一), after 第, next to a numeral, and in dates (一月一日).
2. 不 is tone 2 before a fourth tone and tone 4 otherwise.
3. Before a neutral syllable, 一 and 不 keep a second or fourth tone written in the reading and
   otherwise take tone 4; 個 counts as its underlying fourth tone (一個 yí ge). A 一 or 不 written
   neutral stays neutral.
4. A third tone becomes second before a third tone: first inside each word, then across words from
   right to left. Grouping therefore decides the result: 我｜很好 gives 3-2-3, as in careful
   speech; 我很好 as one word gives 2-2-3, as in fast speech.

### Errors

Unreadable input raises `TaiwanPhonetics::Error`; `kind` is one of `TaiwanPhonetics::Error::KINDS`:

| `kind`                      | Raised when                                                                                                              |
| --------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| `:not_a_string`             | the text, or a word or reading given to `sandhi`, is not a String                                                        |
| `:invalid_encoding`         | the text is not valid Unicode                                                                                            |
| `:han_character`            | the text contains a Han character                                                                                        |
| `:unknown_system`           | `to:` or `from:` names no supported system                                                                               |
| `:invalid_option`           | `tones:`, `unmarked:`, or the `tone` or `erhua` of a `Syllable`, has a value it cannot take                              |
| `:foreign_bopomofo`         | a Bopomofo letter for another language, such as ㄪ or ㆠ                                                                 |
| `:tone_digits_after_zhuyin` | digits right after zhuyin (`ㄋㄧ3`)                                                                                      |
| `:mixed_tone_notation`      | tone marks and tone digits in one text                                                                                   |
| `:missing_tone_digit`       | numbered pinyin with a syllable that has no digit (`ni3 hao`)                                                            |
| `:ambiguous`                | a spelling that stands for two syllables in the named system (Wade–Giles `lo`)                                           |
| `:no_spelling`              | the target system has no spelling for the syllable or for its erhua                                                      |
| `:not_in_inventory`         | zhuyin, or the parts of a `Syllable`, that are not one of the 418 syllables, or a tone or erhua the syllable cannot take |
| `:wrong_script`             | the text is not in the system named by `from:`                                                                           |
| `:toneless_sandhi`          | a reading given to `sandhi` has a syllable without a tone                                                                |
| `:sandhi_shape`             | `sandhi` input is not phrases of `[text, reading]` pairs, or characters and syllables do not pair up                     |
| `:malformed`                | anything else that cannot be read, such as a romanized spelling that is no syllable (`fong1`, `tia1`)                    |

### Verification

| What is checked                                                        | Against                                                   | Size                         |
| ---------------------------------------------------------------------- | --------------------------------------------------------- | ---------------------------- |
| Zhuyin ↔ numbered pinyin, both ways, and the place of every tone mark  | CNS 11643 voice index, `spec/fixtures/cns11643_voice.txt` | 1,467 entries, 418 syllables |
| Every other combination of initial, medial and final is refused        | the same index                                            | 1,231 combinations           |
| Hanyu Pinyin, Tongyong Pinyin, MPS II and Wade–Giles in passport form  | passport table, `spec/fixtures/boca_romanization.tsv`     | 408 syllables × 4 systems    |
| Tongyong, MPS II and Wade–Giles round trips in every tone notation     | the voice index                                           | 1,467 entries per system     |
| Conversions, typed input forms, rejections and sandhi in every edition | shared cases, `data/cases/`                               | 7,596 cases                  |

The shared cases and `data/syllables.json` are written by the Ruby suite (`rake data`), and the
JavaScript and Python tables are built from them, so the editions cannot drift apart. The Ruby
suite has 210 examples, the JavaScript suite 41 tests and the Python suite 45 tests; the shared
cases run inside them. The Tongyong, MPS II and Wade–Giles spellings were also compared, outside
the suite, with the Ministry of Education's transliteration service (中文譯音轉換系統). Mutation
testing of the Ruby edition with mutant 0.17.1 (light operators, 6,657 mutations) kills 99.25 % of
the mutations that are not equivalent to the original code; 46 surviving mutations change
behavior and are known test gaps.

```sh
bundle exec rspec
(cd js && npm ci && npm test && npm run types)
(cd python && uv sync --locked && uv run pytest)
bundle exec rake data && (cd js && npm run tables) && git diff --exit-code
```

### Benchmark

Every toned syllable of the CNS 11643 voice index, one call per syllable. Each tool is tested only
in the directions and on the features it documents, and is given input in its own documented
notation. "Right" counts correct letters and tone. "Standard" also requires Taiwan's standard
form: in zhuyin the neutral-tone dot before the syllable and ˋ (U+02CB) for the fourth tone, in
pinyin the tone mark on the vowel that the orthography rules prescribe. Errors are exceptions,
empty strings and output that is not in the target script. The erhua set is every entry with ㄦ or
r added, except ㄦ, ㄜ (whose erhua is spelled like ㄦ in pinyin) and bare ㄑ.

| Tool                                 | License           | Zhuyin → pinyin, right / standard | Pinyin → zhuyin, right / standard | Erhua right, z → p / p → z | Errors |
| ------------------------------------ | ----------------- | --------------------------------- | --------------------------------- | -------------------------- | ------ |
| taiwan-phonetics, all three editions | MIT               | 1,467 / 1,467                     | 1,467 / 1,467                     | 1,457 / 1,457              | 0      |
| pinyin-to-zhuyin 1.1.0 (npm)         | MIT               | 1,463 / 1,463                     | 1,461 / 1,461                     | 1,453 / 1,452              | 4      |
| zhuyin-converter 0.1.2 (PyPI)        | AGPL-3.0-or-later | 1,459 / 1,459                     | 1,462 / 1,459                     | 1,450 / 1,452              | 10     |
| dragonmapper 0.3.0 (PyPI)            | MIT               | 1,451 / 1,447                     | 1,457 / 1,407                     | —                          | 13     |
| pypinyin 0.55.0 (PyPI)               | MIT               | —                                 | 1,467 / 1,418                     | —                          | 0      |
| pinyin-zhuyin 1.0.4 (npm)            | MIT               | —                                 | 1,458 / 1,412                     | —                          | 5      |
| zhuyin 1.14.0 (npm)                  | ISC               | 1,359 / 1,359                     | 1,437 / 1,009                     | —                          | 107    |

Out of 1,467 syllables per direction and 1,457 erhua forms; "—" marks a direction or feature the
tool does not claim. From zhuyin to pinyin, pinyin-to-zhuyin runs with
`nlUmlautU: "preserveUmlaut"`; taiwan-phonetics reads pinyin with `unmarked: :notation`, so that
an isolated unmarked syllable is neutral. The misses of the other tools fall on rare syllables of
the index (ㄈㄧㄠˋ, ㄍㄨㄜˊ, ㄋㄨㄟˊ, ㄙㄟ, ㄌㄩㄢˊ), on ㄝ and on ㄦ; dragonmapper, pypinyin and
pinyin-zhuyin write the neutral-tone dot after the syllable; zhuyin returns nothing for one-letter
syllables and writes ` for the fourth tone.

Throughput in syllables per second: median of 21 passes over the 1,467 syllables, then the median
of three runs. Apple M5 Max (18 cores, 128 GB), macOS 27.2.1. The runs were taken at a load
average of 17 to 21 from other work and differ by up to 20 %:

| Edition or tool              | Runtime           | Zhuyin → pinyin | Pinyin → zhuyin |
| ---------------------------- | ----------------- | --------------- | --------------- |
| taiwan-phonetics, Ruby       | Ruby 4.0.10       | 88,000          | 90,000          |
| taiwan-phonetics, Ruby       | Ruby 4.0.10, YJIT | 111,000         | 111,000         |
| taiwan-phonetics, JavaScript | Node 26.15.0      | 353,000         | 356,000         |
| taiwan-phonetics, Python     | Python 3.14.10    | 135,000         | 126,000         |
| zhuyin-converter 0.1.2       | Python 3.14.10    | 1,634,000       | 1,181,000       |
| dragonmapper 0.3.0           | Python 3.14.10    | 487,000         | 521,000         |
| pypinyin 0.55.0              | Python 3.14.10    | —               | 267,000         |
| pinyin-zhuyin 1.0.4          | Node 26.15.0      | —               | 792,000         |
| zhuyin 1.14.0                | Node 26.15.0      | 16,000          | 965,000         |
| pinyin-to-zhuyin 1.1.0       | Node 26.15.0      | 169,000         | 65,000          |

Per syllable, the Python edition is slower than dragonmapper, pypinyin and zhuyin-converter
(compiled Rust); the JavaScript edition is slower than pinyin-zhuyin and, from pinyin to zhuyin,
than zhuyin, and faster than pinyin-to-zhuyin; the pure-Ruby edition is the slowest of the three
editions. Unspaced input is divided by a dynamic program with back-pointers, in time linear in its
length: 2,000, 8,000 and 32,000 unspaced zhuyin syllables take 0.017, 0.070 and 0.301 s in the
Ruby edition.

```sh
npm install --prefix /tmp/tp-bench --ignore-scripts pinyin-to-zhuyin@1.1.0 pinyin-zhuyin@1.0.4 zhuyin@1.14.0
uv run --isolated --no-project --python 3.14 --with dragonmapper==0.3.0 --with pypinyin==0.55.0 \
  --with zhuyin-converter==0.1.2 python bench/compare.py --npm-prefix /tmp/tp-bench --repeats 21
```

`bench/` is not part of any package. `--json FILE` writes every miss; `RUBY_YJIT_ENABLE=1` measures
Ruby with YJIT.

### Limitations

- Taiwan only: no conventions of China, Singapore or elsewhere, no simplified characters.
- It does not read Han characters or choose between readings; the caller supplies the reading.
- It does not segment text into words; the caller supplies the grouping for sandhi.
- Only the 418 syllables of the CNS 11643 inventory are accepted; ㄎㄟ and ㄊㄟ, for example, are
  refused.
- Tongyong, Wade–Giles and MPS II have no spelling for ㄍㄨㄜ, bare ㄑ or erhua; Wade–Giles and
  MPS II have none for ㄝ. Wade–Giles `lo` stands for two syllables and is refused as ambiguous.
- Everyday spellings such as Taipei and Taichung drop the Wade–Giles aspiration apostrophes and
  tones, so they do not convert back: `Taipei` reads as ㄉㄞ ㄅㄟ.
- The mutation harness (mutant with two loader hooks) is not in this repository, so the mutation
  score above cannot be reproduced from the source tree alone.

### License

MIT, see [LICENSE](LICENSE). The syllable inventory in all three packages is derived from
數位發展部，CNS11643中文標準交換碼全字庫網站，<https://www.cns11643.gov.tw>, under the Open
Government Data License, version 1.0 (政府資料開放授權條款－第1版). The passport table used by the
tests comes from the Bureau of Consular Affairs under the same license and is in no package.
Sources, checksums and terms: [NOTICES.md](NOTICES.md).

Den Patin 丁丹旭 (<hi@dpat.in>), Taipei, Taiwan.

## 中文

這個函式庫讀進五種系統裡任何一種寫的讀音，對應到臺灣華語音節表裡的音節，再用其他任何一種系統拼出來。
每個部分依據的標準如下：

- **音節表。** CNS 11643 全字庫音檔說明文件（Voice.zip 20250113）列出的 418 個不帶聲調的音節（帶聲調
  共 1,467 個）。表外的音節一律不接受。
- **注音。** 教育部《國語注音符號手冊》：聲調符號寫在音節後面，輕聲的點寫在前面，兒化在音節後面
  加 ㄦ。
- **漢語拼音。** 教育部 2008 年《中文譯音使用原則》採用的漢語拼音；聲調符號的位置照漢語拼音正詞法，
  音節照它的隔音符號規則切分。
- **通用拼音、注音二式、威妥瑪拼音。** 教育部的通用拼音（2002）跟國語注音符號第二式（1986），以及
  外交部領事事務局護照對照表裡的威妥瑪拼音。
- **變調。** 照呼叫端分好的詞跟短語，算「一」、「不」跟三聲的變調，每個音節都給本調跟實際念的調。

三個版本執行時都沒有相依套件。輸入接受大家實際打出來的寫法：不加空格的注音、數字標調、上標數字、
短音符（ă）、標錯位置的聲調符號、用 `v` 或 `u:` 代替 ü、全形字母、形狀相近的聲調符號。

### 安裝

```ruby
gem "taiwan-phonetics"
```

```sh
npm install taiwan-phonetics
pip install taiwan-phonetics
```

Ruby 3.4 以上；Node 26 以上或目前版本的瀏覽器（[`js/`](js)）；Python 3.14 以上
（[`python/`](python)）。JavaScript 跟 Python 的 API 寫在各自的 README。

### 用法

```ruby
require "taiwan-phonetics"

TaiwanPhonetics.to_pinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ")          # => "tái běi jié yùn"
TaiwanPhonetics.to_zhuyin("zhēnzhū nǎichá")              # => "ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ"
TaiwanPhonetics.to_zhuyin("Nǐ hǎo, Táiwān!")             # => "ㄋㄧˇ ㄏㄠˇ, ㄊㄞˊ ㄨㄢ!"
TaiwanPhonetics.to_pinyin("ㄌㄜˋㄙㄜˋ，ㄒㄧㄥ ㄑㄧˊ ㄙㄢ。")      # => "lè sè，xīng qí sān。"

TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :tongyong)          # => "yè shìh"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :wade_giles)        # => "yeh4 shih4"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :mps2)              # => "yè shr̀"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :pinyin, tones: :numbers) # => "ye4 shi4"
TaiwanPhonetics.convert("ㄧㄝˋ ㄕˋ", to: :pinyin, tones: :none)    # => "ye shi"
TaiwanPhonetics.convert("t'ai2-pei3", from: :wade_giles, to: :zhuyin) # => "ㄊㄞˊ-ㄅㄟˇ"
TaiwanPhonetics.convert("ts'ai4 ying1 wen2", from: :wade_giles, to: :pinyin) # => "cài yīng wén"
TaiwanPhonetics.convert("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", to: "漢語拼音")  # => "biàn lì shāng diàn"

TaiwanPhonetics.valid?("ㄐㄩㄝˊ")  # => true
TaiwanPhonetics.valid?("ㄐㄚ")     # => false
TaiwanPhonetics.syllable("ㄓㄨㄤˋ")
# => #<data TaiwanPhonetics::Syllable initial="ㄓ", medial="ㄨ", final="ㄤ", tone=4, erhua=false>
TaiwanPhonetics.syllable("ㄓㄨㄤˋ").spell(:wade_giles)  # => "chuang4"

["nǐ hǎo", "Nǐhǎo", "ni3 hao3", "ni3hao3", "NI3 HAO3", "ni³ hao³", "nĭ hăo", "ｎｉ３ｈａｏ３",
 "ㄋㄧˇㄏㄠˇ", "ㄋ一ˇㄏㄠˇ"].map { |text| TaiwanPhonetics.to_zhuyin(text) }.uniq
# => ["ㄋㄧˇ ㄏㄠˇ"]
```

| 方法                                                       | 回傳                                                    |
| ---------------------------------------------------------- | ------------------------------------------------------- |
| `convert(text, to:, from: nil, tones: nil, unmarked: nil)` | 換成目標系統拼法的字串；標點、數字跟空白照原樣保留      |
| `to_zhuyin(text)`、`to_pinyin(text, numbered: false)`      | `convert` 的簡寫                                        |
| `syllables(text, from: nil, unmarked: nil)`                | `Syllable` 組成的陣列                                   |
| `syllable(text, from: nil, unmarked: nil)`                 | 剛好一個 `Syllable`                                     |
| `valid?(text, from: nil)`                                  | `true` 或 `false`，讀不懂的字串也不會丟出錯誤           |
| `sandhi(phrases)`                                          | 帶有 `text`、`underlying`、`surface`、`changed?` 的結果 |

`Syllable` 是不能修改的 `Data` 物件，有 `initial`、`medial`、`final`、`tone`（1 到 4，輕聲是 5，沒有
聲調是 `nil`）跟 `erhua`，方法有 `to_zhuyin`、`to_pinyin(numbered:)`、`spell(system, tones:)` 跟
`with(**changes)`；`to_s` 回傳注音。

注音可以連著寫、不加空格，會從最長的音節開始切。拼音裡只要有聲調符號，沒標的音節就是輕聲
（`xièxie`）；整段都沒標聲調的拼音就當作沒有聲調（`ni hao` → `ㄋㄧ ㄏㄠ`）；`unmarked: :notation` 或
`unmarked: :toneless` 可以強制採用其中一種讀法。連寫的拼音照隔音符號規則來切：a、o、e 開頭的音節接在
其他音節後面要加隔音符號，所以 `yaner` 是 ㄧㄚ ㄋㄜㄦ，`yan'er` 才是 ㄧㄢ ㄦ。只有每一種切法都需要隔音
符號的時候，才讓母音開頭的音節直接接上（`Dàān`、`shier`）。數字標調的拼音，數字就是每個音節的界線，
所以一個數字前面的字母一定要拼成一個音節：`tia1` 跟 `fong1` 一樣不接受。

### 拼音系統

| 系統       | `to:` / `from:` | 在臺灣的地位                                          |
| ---------- | --------------- | ----------------------------------------------------- |
| 注音       | `:zhuyin`       | 學校、字典跟鍵盤的標準                                |
| 漢語拼音   | `:pinyin`       | 2009 年起的官方拼音：路牌、捷運站名，也是護照拼法之一 |
| 通用拼音   | `:tongyong`     | 2002–2008 年的官方拼音；高雄跟南部的路牌              |
| 威妥瑪拼音 | `:wade_giles`   | 很多護照上的姓名、舊地名                              |
| 注音二式   | `:mps2`         | 1986–2002 年的官方拼音；部分人名                      |

`tones:` 可以是 `:marks`（預設；威妥瑪拼音沒有聲調符號，預設是 `:numbers`）、`:numbers` 或 `:none`。
注音跟漢語拼音可以不寫 `from:`；其他系統的拼法互相重疊，一定要指定。系統名稱也可以寫中文，像表格裡的
名稱，或是「拼音」、「威妥瑪」、「國語注音符號第二式」。

### 變調

```ruby
TaiwanPhonetics.sandhi([[["我", "ㄨㄛˇ"], ["很好", "ㄏㄣˇ ㄏㄠˇ"]]]).map { |t| t.surface.to_zhuyin }
# => ["ㄨㄛˇ", "ㄏㄣˊ", "ㄏㄠˇ"]
TaiwanPhonetics.sandhi([[["一起", "yī qǐ"], ["去", "qù"]], [["不要", "bù yào"]]]).map { |t| t.surface.to_pinyin }
# => ["yì", "qǐ", "qù", "bú", "yào"]
TaiwanPhonetics.sandhi([[["不要", "ㄅㄨˋ ㄧㄠˋ"]]]).map(&:changed?)  # => [true, false]
```

輸入是一串短語；每個短語是一串詞，每個詞是一組「字、讀音」。變調規則都不會跨過短語的邊界。

1. 「一」在四聲前念二聲，在其他聲調前念四聲；在短語最後、多字詞的最後（唯一）、「第」後面、數字旁邊，
   還有日期裡（一月一日），維持一聲。
2. 「不」在四聲前念二聲，其他時候念四聲。
3. 「一」、「不」後面接輕聲時，讀音寫的是二聲或四聲就照寫的念，其他都念四聲；「個」照它的本調四聲算
   （一個 yí ge）。「一」、「不」本身寫成輕聲的，維持輕聲。
4. 三聲在三聲前變二聲：先處理每個詞裡面，再從右到左處理詞跟詞之間。所以結果要看詞怎麼分：「我｜很好」
   是 3-2-3，像說得慢、說得清楚的時候；「我很好」當成一個詞是 2-2-3，像平常講得快的時候。

### 錯誤

讀不懂的輸入會丟出 `TaiwanPhonetics::Error`；`kind` 是 `TaiwanPhonetics::Error::KINDS` 其中一個：

| `kind`                      | 什麼時候會出現                                                                  |
| --------------------------- | ------------------------------------------------------------------------------- |
| `:not_a_string`             | 文字，或是給 `sandhi` 的字、讀音不是 String                                     |
| `:invalid_encoding`         | 文字不是有效的 Unicode                                                          |
| `:han_character`            | 文字裡有漢字                                                                    |
| `:unknown_system`           | `to:` 或 `from:` 不是支援的系統                                                 |
| `:invalid_option`           | `tones:`、`unmarked:`，或 `Syllable` 的 `tone`、`erhua` 的值不能用              |
| `:foreign_bopomofo`         | 用了標其他語言的注音符號，像是 ㄪ 或 ㆠ                                         |
| `:tone_digits_after_zhuyin` | 注音後面直接接數字（`ㄋㄧ3`）                                                   |
| `:mixed_tone_notation`      | 同一段文字裡聲調符號跟數字混用                                                  |
| `:missing_tone_digit`       | 數字標調的拼音裡，有音節沒標數字（`ni3 hao`）                                   |
| `:ambiguous`                | 這個拼法在指定的系統裡對到兩個音節（威妥瑪拼音的 `lo`）                         |
| `:no_spelling`              | 目標系統沒有這個音節或它的兒化拼法                                              |
| `:not_in_inventory`         | 注音或 `Syllable` 的組成不是 418 個音節之一，或這個音節不能有這個聲調、不能兒化 |
| `:wrong_script`             | 文字不是 `from:` 指定的系統                                                     |
| `:toneless_sandhi`          | 給 `sandhi` 的讀音裡有音節沒標聲調                                              |
| `:sandhi_shape`             | 給 `sandhi` 的不是一串由 `[字, 讀音]` 組成的短語，或字跟音節對不起來            |
| `:malformed`                | 其他讀不懂的情況，像是拼不成音節的拼音（`fong1`、`tia1`）                       |

### 驗證

| 檢查的內容                                             | 對照的資料                                                 | 規模                  |
| ------------------------------------------------------ | ---------------------------------------------------------- | --------------------- |
| 注音跟數字標調拼音雙向互轉，以及每個聲調符號的位置     | CNS 11643 音檔說明文件，`spec/fixtures/cns11643_voice.txt` | 1,467 筆、418 個音節  |
| 聲母、介音、韻母的其他組合全部拒絕                     | 同一份音檔說明文件                                         | 1,231 種組合          |
| 漢語拼音、通用拼音、注音二式、威妥瑪拼音的護照寫法     | 護照對照表，`spec/fixtures/boca_romanization.tsv`          | 408 個音節 × 4 種系統 |
| 通用拼音、注音二式、威妥瑪拼音在各種標調方式下來回轉換 | 音檔說明文件                                               | 每個系統 1,467 筆     |
| 三個版本的轉換、各種輸入寫法、拒絕的輸入跟變調         | 共用測試案例，`data/cases/`                                | 7,596 個案例          |

共用案例跟 `data/syllables.json` 由 Ruby 測試寫出（`rake data`），JavaScript 跟 Python 的表格再從這些
檔案建置，所以三個版本不會各走各的。Ruby 有 210 個 example，JavaScript 有 41 個測試，Python 有 45 個
測試；共用案例就在這些測試裡跑。通用拼音、注音二式跟威妥瑪拼音的拼法，也在測試之外跟教育部中文譯音
轉換系統比對過。Ruby 版用 mutant 0.17.1 做變異測試（light operators，6,657 個變異）：跟原始程式碼不
等價的變異裡，有 99.25 % 被殺掉；存活下來、會改變行為的變異有 46 個，是已知的測試缺口。

```sh
bundle exec rspec
(cd js && npm ci && npm test && npm run types)
(cd python && uv sync --locked && uv run pytest)
bundle exec rake data && (cd js && npm run tables) && git diff --exit-code
```

### 效能比較

把 CNS 11643 音檔說明文件裡每個帶聲調的音節，一次呼叫轉一個。每個工具只測它文件上說支援的方向跟功能，
輸入也用它文件寫的標記方式。「正確」是字母跟聲調都對；「標準」還要求符合臺灣的標準寫法：注音的輕聲點
寫在音節前、四聲用 ˋ（U+02CB），拼音的聲調符號標在正詞法規定的母音上。「錯誤」是丟出例外、回傳空字串，
或輸出的不是目標系統的文字。兒化的測試集是每一筆加上 ㄦ 或 r，但不含 ㄦ、ㄜ（ㄜ 的兒化在拼音裡跟 ㄦ
寫法相同）跟單獨的 ㄑ。

| 工具                           | 授權              | 注音 → 拼音，正確 / 標準 | 拼音 → 注音，正確 / 標準 | 兒化正確，注 → 拼 / 拼 → 注 | 錯誤 |
| ------------------------------ | ----------------- | ------------------------ | ------------------------ | --------------------------- | ---- |
| taiwan-phonetics，三個版本     | MIT               | 1,467 / 1,467            | 1,467 / 1,467            | 1,457 / 1,457               | 0    |
| pinyin-to-zhuyin 1.1.0（npm）  | MIT               | 1,463 / 1,463            | 1,461 / 1,461            | 1,453 / 1,452               | 4    |
| zhuyin-converter 0.1.2（PyPI） | AGPL-3.0-or-later | 1,459 / 1,459            | 1,462 / 1,459            | 1,450 / 1,452               | 10   |
| dragonmapper 0.3.0（PyPI）     | MIT               | 1,451 / 1,447            | 1,457 / 1,407            | —                           | 13   |
| pypinyin 0.55.0（PyPI）        | MIT               | —                        | 1,467 / 1,418            | —                           | 0    |
| pinyin-zhuyin 1.0.4（npm）     | MIT               | —                        | 1,458 / 1,412            | —                           | 5    |
| zhuyin 1.14.0（npm）           | ISC               | 1,359 / 1,359            | 1,437 / 1,009            | —                           | 107  |

每個方向 1,467 個音節，兒化 1,457 個；「—」表示這個工具沒說支援這個方向或功能。pinyin-to-zhuyin 在
注音轉拼音時用 `nlUmlautU: "preserveUmlaut"`，taiwan-phonetics 讀拼音時用 `unmarked: :notation`，讓單獨
一個沒標調的音節當輕聲。其他工具出錯的地方集中在音檔說明文件裡少見的音節（ㄈㄧㄠˋ、ㄍㄨㄜˊ、ㄋㄨㄟˊ、
ㄙㄟ、ㄌㄩㄢˊ）、ㄝ 跟 ㄦ；dragonmapper、pypinyin 跟 pinyin-zhuyin 把輕聲點寫在音節後面；zhuyin 遇到
只有一個符號的音節什麼都不回傳，四聲也寫成 `。

每秒處理的音節數：1,467 個音節跑 21 遍取中位數，再取三次執行的中位數。Apple M5 Max（18 核心、
128 GB），macOS 27.2.1。量測時機器上還有其他工作，load average 在 17 到 21 之間；各次執行的結果最多
差 20 %：

| 版本或工具                   | 執行環境          | 注音 → 拼音 | 拼音 → 注音 |
| ---------------------------- | ----------------- | ----------- | ----------- |
| taiwan-phonetics，Ruby       | Ruby 4.0.10       | 88,000      | 90,000      |
| taiwan-phonetics，Ruby       | Ruby 4.0.10, YJIT | 111,000     | 111,000     |
| taiwan-phonetics，JavaScript | Node 26.15.0      | 353,000     | 356,000     |
| taiwan-phonetics，Python     | Python 3.14.10    | 135,000     | 126,000     |
| zhuyin-converter 0.1.2       | Python 3.14.10    | 1,634,000   | 1,181,000   |
| dragonmapper 0.3.0           | Python 3.14.10    | 487,000     | 521,000     |
| pypinyin 0.55.0              | Python 3.14.10    | —           | 267,000     |
| pinyin-zhuyin 1.0.4          | Node 26.15.0      | —           | 792,000     |
| zhuyin 1.14.0                | Node 26.15.0      | 16,000      | 965,000     |
| pinyin-to-zhuyin 1.1.0       | Node 26.15.0      | 169,000     | 65,000      |

以每個音節來算，Python 版比 dragonmapper、pypinyin 跟 zhuyin-converter（編譯過的 Rust）慢；JavaScript
版比 pinyin-zhuyin 慢，拼音轉注音也比 zhuyin 慢，但比 pinyin-to-zhuyin 快；純 Ruby 的版本是三個版本裡
最慢的。沒有空格的輸入用帶回溯指標的動態規劃來切，時間跟輸入長度成線性關係：Ruby 版處理 2,000、
8,000、32,000 個連寫的注音音節，分別花 0.017、0.070、0.301 秒。

```sh
npm install --prefix /tmp/tp-bench --ignore-scripts pinyin-to-zhuyin@1.1.0 pinyin-zhuyin@1.0.4 zhuyin@1.14.0
uv run --isolated --no-project --python 3.14 --with dragonmapper==0.3.0 --with pypinyin==0.55.0 \
  --with zhuyin-converter==0.1.2 python bench/compare.py --npm-prefix /tmp/tp-bench --repeats 21
```

`bench/` 不在任何套件裡。`--json FILE` 會寫出每一筆沒轉對的結果；加上 `RUBY_YJIT_ENABLE=1` 會量 Ruby
開 YJIT 的速度。

### 限制

- 只做臺灣：不處理中國、新加坡或其他地區的用法，也不處理簡體字。
- 不讀漢字，也不判斷破音字怎麼念；讀音由呼叫端給。
- 不做斷詞；變調要用的詞跟短語由呼叫端分好。
- 只接受 CNS 11643 音節表裡的 418 個音節，像 ㄎㄟ、ㄊㄟ 就不接受。
- 通用拼音、威妥瑪拼音跟注音二式沒有 ㄍㄨㄜ、單獨的 ㄑ 跟兒化的拼法；威妥瑪拼音跟注音二式也沒有 ㄝ。
  威妥瑪拼音的 `lo` 對到兩個音節，會當作有歧義而拒絕。
- Taipei、Taichung 這類日常拼法拿掉了威妥瑪拼音的送氣符號（'）跟聲調，所以轉不回原來的音：`Taipei`
  會讀成 ㄉㄞ ㄅㄟ。
- 變異測試用的工具（mutant 加上兩個載入 hook）不在這個 repository 裡，所以上面的變異分數沒辦法只靠
  這份原始碼重現。

### 授權條款

MIT，詳見 [LICENSE](LICENSE)。三個套件裡的音節表衍生自數位發展部，CNS11643中文標準交換碼全字庫網站，
<https://www.cns11643.gov.tw>，依政府資料開放授權條款－第1版使用。測試用的護照對照表來自外交部領事
事務局，授權條款相同，沒有放進任何套件。來源、檢查碼跟授權條款詳見 [NOTICES.md](NOTICES.md)。

Den Patin 丁丹旭（<hi@dpat.in>），臺灣臺北。
