# taiwan-phonetics · 臺灣華語注音與拼音

Mandarin as written and spoken in Taiwan: zhuyin, Hanyu Pinyin, Tongyong Pinyin, Wade–Giles,
MPS II, and tone sandhi. Taiwan only.

臺灣華語的注音跟拼音：注音、漢語拼音、通用拼音、威妥瑪拼音、注音二式，還有變調。只做臺灣。

**English** · [中文](#中文)

## English

Taiwan writes readings in zhuyin. Learners, passports, signs and software often need Hanyu Pinyin
or one of the romanizations Taiwan used before it. And the tones people say are not always the
tones the dictionary gives: 一, 不 and third tones change before other syllables. This gem
converts readings between the five systems, reads the forms people actually type, and gives every
syllable both its dictionary tone and its spoken tone. Pure Ruby, no dependencies.

### Install

```ruby
gem "taiwan-phonetics"
```

```sh
npm install taiwan-phonetics
```

The gem needs Ruby 3.4 or later. The npm package, in [`js/`](js), needs Node 24 or later or a
current browser. Both editions share the same tables and test cases.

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
```

`syllable` and `syllables` return frozen `TaiwanPhonetics::Syllable` values: `tone` is 1 to 4, 5
for the neutral tone, `nil` for none. `to_zhuyin`, `to_pinyin(numbered:)` and
`spell(system, tones:)` spell a syllable, `with(**changes)` changes it, and `to_s` is its zhuyin.

All of these give `"ㄋㄧˇ ㄏㄠˇ"`:

```ruby
["nǐ hǎo", "Nǐhǎo", "ni3 hao3", "ni3hao3", "NI3 HAO3", "ni³ hao³", "nĭ hăo", "ｎｉ３ｈａｏ３",
 "ㄋㄧˇㄏㄠˇ", "ㄋ一ˇㄏㄠˇ"].map { |text| TaiwanPhonetics.to_zhuyin(text) }.uniq
# => ["ㄋㄧˇ ㄏㄠˇ"]
```

Punctuation, numbers and spacing pass through unchanged. Zhuyin may be written without spaces;
the longest syllable is read first, as in pinyin written without apostrophes. In pinyin with tone
marks, an unmarked syllable is neutral (`xièxie`); pinyin with no tones at all stays toneless
(`ni hao` → `ㄋㄧ ㄏㄠ`). `unmarked: :notation` or `unmarked: :toneless` forces one reading or the
other.

### Errors

Input that cannot be read raises `TaiwanPhonetics::Error`. The message says what is wrong; `kind`
is one of these symbols, listed in `TaiwanPhonetics::Error::KINDS`:

| `kind`                      | Raised when                                                                                          |
| --------------------------- | ---------------------------------------------------------------------------------------------------- |
| `:not_a_string`             | the text, or a word or reading given to `sandhi`, is not a String                                    |
| `:invalid_encoding`         | the text is not valid Unicode                                                                        |
| `:han_character`            | the text contains a Han character                                                                    |
| `:unknown_system`           | `to:` or `from:` names no supported system                                                           |
| `:invalid_option`           | `tones:`, `unmarked:`, or the `tone` or `erhua` of a `Syllable`, has a value it cannot take          |
| `:foreign_bopomofo`         | a Bopomofo letter for another language, such as ㄪ or ㆠ                                             |
| `:tone_digits_after_zhuyin` | digits right after zhuyin (`ㄋㄧ3`)                                                                  |
| `:mixed_tone_notation`      | tone marks and tone digits in one text                                                               |
| `:missing_tone_digit`       | numbered pinyin with a syllable that has no digit (`ni3 hao`)                                        |
| `:ambiguous`                | a spelling that stands for two syllables in the named system (Wade–Giles `lo`)                       |
| `:no_spelling`              | the target system has no spelling for the syllable or for its erhua                                  |
| `:not_in_inventory`         | not one of the 418 syllables, or a tone or erhua the syllable cannot take                            |
| `:wrong_script`             | the text is not in the system named by `from:`                                                       |
| `:toneless_sandhi`          | a reading given to `sandhi` has a syllable without a tone                                            |
| `:sandhi_shape`             | `sandhi` input is not phrases of `[text, reading]` pairs, or characters and syllables do not pair up |
| `:malformed`                | anything else that cannot be read                                                                    |

### Systems

| System          | `to:` / `from:` | 中文       | Where you see it in Taiwan                                                     |
| --------------- | --------------- | ---------- | ------------------------------------------------------------------------------ |
| Zhuyin          | `:zhuyin`       | 注音       | Schools, dictionaries, the keyboard                                            |
| Hanyu Pinyin    | `:pinyin`       | 漢語拼音   | Official since 2009: road and MRT signs, one of the four passport name systems |
| Tongyong Pinyin | `:tongyong`     | 通用拼音   | Official 2002–2008; signs in Kaohsiung and the south                           |
| Wade–Giles      | `:wade_giles`   | 威妥瑪拼音 | Many personal names in passports, older place names                            |
| MPS II          | `:mps2`         | 注音二式   | Official 1986–2002; some names                                                 |

`tones:` is `:marks` (the default; Wade–Giles has no marks and defaults to `:numbers`), `:numbers`
or `:none`. `from:` may be left out for zhuyin and Hanyu Pinyin; the other systems must be named,
because their spellings overlap. A system may also be named in Chinese, as in the table, or as
拼音, 威妥瑪 or 國語注音符號第二式. Everyday spellings such as Taipei and Taichung are Wade–Giles
without apostrophes and tones, so they do not convert back: `Taipei` reads as ㄉㄞ ㄅㄟ.

### Tone sandhi

```ruby
TaiwanPhonetics.sandhi([[["我", "ㄨㄛˇ"], ["很好", "ㄏㄣˇ ㄏㄠˇ"]]]).map { |t| t.surface.to_zhuyin }
# => ["ㄨㄛˇ", "ㄏㄣˊ", "ㄏㄠˇ"]
TaiwanPhonetics.sandhi([[["一起", "yī qǐ"], ["去", "qù"]], [["不要", "bù yào"]]]).map { |t| t.surface.to_pinyin }
# => ["yì", "qǐ", "qù", "bú", "yào"]
TaiwanPhonetics.sandhi([[["不要", "ㄅㄨˋ ㄧㄠˋ"]]]).map(&:changed?)  # => [true, false]
```

The input is a list of phrases, each a list of words, each word a pair of characters and reading.
Each token carries the `text`, the `underlying` syllable, the `surface` syllable and `changed?`,
true when the two tones differ. No rule crosses a phrase boundary.

1. 一 is tone 2 before a fourth tone and tone 4 before the others. It keeps tone 1 at the end of a
   phrase or of a longer word (唯一), after 第, next to a numeral, and in dates (一月一日).
2. 不 is tone 2 before a fourth tone and tone 4 otherwise.
3. Before a neutral syllable, 一 and 不 keep a second or fourth tone written in the reading and
   otherwise take tone 4; 個 counts as the fourth tone it has underneath (一個 yí ge). A 一 or 不
   written neutral stays neutral.
4. A third tone becomes second before a third tone: first inside each word, then across words from
   right to left.

Grouping decides rule 4: 我｜很好 gives 3-2-3, as in careful speech; the whole phrase as one word,
我很好, gives 2-2-3, as in fast speech.

### What it does not do

- Taiwan only: no conventions of China, Singapore or elsewhere, no simplified characters.
- It does not read Han characters or choose between readings: the caller supplies the reading.
- It does not split text into words; the caller supplies the grouping for sandhi.
- It accepts only the 418 syllables of the CNS 11643 inventory; ㄎㄟ and ㄊㄟ, for example, are
  refused. Tongyong, Wade–Giles and MPS II have no spelling for ㄍㄨㄜ, bare ㄑ or erhua;
  Wade–Giles and MPS II also have none for ㄝ.

Developed and maintained in Taipei, Taiwan by Den Patin 丁丹旭 (<hi@dpat.in>), independent researcher, linguist and software engineer.

### License

MIT — see [LICENSE](LICENSE). The syllable inventory comes from 數位發展部，CNS11643中文標準交換碼
全字庫網站，<https://www.cns11643.gov.tw>; the tests also check the passport table of the Bureau of
Consular Affairs. See [NOTICES.md](NOTICES.md).

## 中文

在臺灣，字音是用注音標的。不過學華語的外國人、護照、路牌跟很多程式，要的常常是漢語拼音，或是臺灣以前用過
的其他拼音。而且字典上的聲調跟實際說出來的不一定一樣：「一」、「不」跟三聲碰到後面的字會變調。這個 gem
可以在這五種系統之間互轉，看得懂大家實際打出來的各種寫法，每個音節也會同時給出字典上的聲調跟實際念的聲調。
純 Ruby，沒有相依套件。

### 安裝

```ruby
gem "taiwan-phonetics"
```

```sh
npm install taiwan-phonetics
```

gem 需要 Ruby 3.4 以上。npm 套件在 [`js/`](js)，需要 Node 24 以上，或是現行的瀏覽器。兩個版本用的是
同一份表格，也跑同一套測試案例。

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
```

`syllable` 跟 `syllables` 回傳的是不能修改的 `TaiwanPhonetics::Syllable`：`tone` 是 1 到 4，輕聲是
5，沒有聲調是 `nil`。`to_zhuyin`、`to_pinyin(numbered:)` 跟 `spell(system, tones:)` 會把音節拼出來，
`with(**changes)` 可以換掉其中幾個欄位，`to_s` 就是注音。

下面這些寫法都會得到 `"ㄋㄧˇ ㄏㄠˇ"`：

```ruby
["nǐ hǎo", "Nǐhǎo", "ni3 hao3", "ni3hao3", "NI3 HAO3", "ni³ hao³", "nĭ hăo", "ｎｉ３ｈａｏ３",
 "ㄋㄧˇㄏㄠˇ", "ㄋ一ˇㄏㄠˇ"].map { |text| TaiwanPhonetics.to_zhuyin(text) }.uniq
# => ["ㄋㄧˇ ㄏㄠˇ"]
```

標點符號、數字跟空白都照原樣保留。注音可以連著寫、不加空格，會從最長的音節開始讀，跟拼音沒加隔音符號時
一樣。拼音裡只要有標聲調符號，沒標的音節就當輕聲（`xièxie`）；整段都沒標聲調的拼音，就全部當作沒有聲調
（`ni hao` → `ㄋㄧ ㄏㄠ`）。要指定哪一種，可以用 `unmarked: :notation` 或 `unmarked: :toneless`。

### 錯誤

讀不懂的輸入會丟出 `TaiwanPhonetics::Error`。錯誤訊息會說哪裡有問題，`kind` 是下面其中一個 symbol，
完整清單在 `TaiwanPhonetics::Error::KINDS`：

| `kind`                      | 什麼時候會出現                                                       |
| --------------------------- | -------------------------------------------------------------------- |
| `:not_a_string`             | 文字，或是給 `sandhi` 的字、讀音不是 String                          |
| `:invalid_encoding`         | 文字不是有效的 Unicode                                               |
| `:han_character`            | 文字裡有漢字                                                         |
| `:unknown_system`           | `to:` 或 `from:` 不是支援的系統                                      |
| `:invalid_option`           | `tones:`、`unmarked:`，或 `Syllable` 的 `tone`、`erhua` 的值不能用   |
| `:foreign_bopomofo`         | 用了標其他語言的注音符號，像是 ㄪ 或 ㆠ                              |
| `:tone_digits_after_zhuyin` | 注音後面直接接數字（`ㄋㄧ3`）                                        |
| `:mixed_tone_notation`      | 同一段文字裡聲調符號跟數字混用                                       |
| `:missing_tone_digit`       | 用數字標調的拼音裡，有音節沒標數字（`ni3 hao`）                      |
| `:ambiguous`                | 這個拼法在指定的系統裡對到兩個音節（威妥瑪拼音的 `lo`）              |
| `:no_spelling`              | 目標系統沒有這個音節或它的兒化拼法                                   |
| `:not_in_inventory`         | 不是 418 個音節之一，或這個音節不能有這個聲調、不能兒化              |
| `:wrong_script`             | 文字不是 `from:` 指定的系統                                          |
| `:toneless_sandhi`          | 給 `sandhi` 的讀音裡有音節沒標聲調                                   |
| `:sandhi_shape`             | 給 `sandhi` 的不是一串由 `[字, 讀音]` 組成的短語，或字跟音節對不起來 |
| `:malformed`                | 其他讀不懂的情況                                                     |

### 拼音系統

| 系統       | `to:` / `from:` | 在臺灣哪裡看得到                                                |
| ---------- | --------------- | --------------------------------------------------------------- |
| 注音       | `:zhuyin`       | 學校、字典、鍵盤                                                |
| 漢語拼音   | `:pinyin`       | 2009 年起的官方拼音：路牌、捷運站名，也是護照姓名的四種拼法之一 |
| 通用拼音   | `:tongyong`     | 2002–2008 年的官方拼音；高雄跟南部的路牌                        |
| 威妥瑪拼音 | `:wade_giles`   | 很多護照上的姓名、舊地名                                        |
| 注音二式   | `:mps2`         | 1986–2002 年的官方拼音；部分人名                                |

`tones:` 可以是 `:marks`（預設；威妥瑪拼音沒有聲調符號，預設是 `:numbers`）、`:numbers` 或 `:none`。
注音跟漢語拼音可以不寫 `from:`；其他系統的拼法會互相重疊，一定要指定。系統名稱也可以直接寫中文，像
`to: "通用拼音"`；除了表格裡的名稱，也認得「拼音」、「威妥瑪」跟「國語注音符號第二式」。平常看到的
Taipei、Taichung 這類拼法，是把威妥瑪拼音的送氣符號跟聲調拿掉，所以轉不回原來的音：`Taipei` 會讀成
ㄉㄞ ㄅㄟ。

### 變調

```ruby
TaiwanPhonetics.sandhi([[["我", "ㄨㄛˇ"], ["很好", "ㄏㄣˇ ㄏㄠˇ"]]]).map { |t| t.surface.to_zhuyin }
# => ["ㄨㄛˇ", "ㄏㄣˊ", "ㄏㄠˇ"]
TaiwanPhonetics.sandhi([[["一起", "yī qǐ"], ["去", "qù"]], [["不要", "bù yào"]]]).map { |t| t.surface.to_pinyin }
# => ["yì", "qǐ", "qù", "bú", "yào"]
TaiwanPhonetics.sandhi([[["不要", "ㄅㄨˋ ㄧㄠˋ"]]]).map(&:changed?)  # => [true, false]
```

輸入是一串短語；每個短語是一串詞，每個詞是一組「字、讀音」。回傳的每個結果都有字（`text`）、字典上的音節
（`underlying`）、實際念的音節（`surface`），還有 `changed?`：聲調有變就是 true。變調不會跨過短語。

1. 「一」在四聲前念二聲，在其他聲調前念四聲；在短語最後、多字詞的最後（唯一）、「第」後面、數字旁邊，還有
   日期裡（一月一日），維持一聲。
2. 「不」在四聲前念二聲，其他時候念四聲。
3. 「一」、「不」後面接輕聲的時候，讀音寫的是二聲或四聲就照寫的念，其他都念四聲；「個」照它原本的四聲算
   （一個 yí ge）。「一」、「不」本身寫成輕聲的，就維持輕聲。
4. 三聲在三聲前面變二聲：先處理每個詞裡面，再從右到左處理詞跟詞之間。

第 4 條的結果要看怎麼斷詞：分成「我｜很好」是 3-2-3，像說得慢、說得清楚的時候；整句當成一個詞「我很好」是
2-2-3，像平常講得比較快的時候。

### 不做的事

- 只做臺灣：不處理中國、新加坡或其他地區的用法，也不處理簡體字。
- 不讀漢字，也不幫你判斷破音字怎麼念：讀音要自己給。
- 不做斷詞；變調要用的詞界要自己給。
- 只接受全字庫的 418 個音節，像 ㄎㄟ、ㄊㄟ 就不接受。通用拼音、威妥瑪拼音跟注音二式沒有 ㄍㄨㄜ、單獨的
  ㄑ 跟兒化的拼法；威妥瑪拼音跟注音二式也沒有 ㄝ。

由 Den Patin 丁丹旭（<hi@dpat.in>）在臺灣臺北開發與維護。獨立研究者，做語言學跟軟體工程。

### 授權條款

MIT，詳見 [LICENSE](LICENSE)。音節清單來自數位發展部，CNS11643中文標準交換碼全字庫網站，
<https://www.cns11643.gov.tw>；測試也拿外交部領事事務局的護照外文姓名拼音對照表來比對。詳見
[NOTICES.md](NOTICES.md)。
