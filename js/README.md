# taiwan-phonetics · 臺灣華語注音與拼音

Conversion between zhuyin, Hanyu Pinyin, Tongyong Pinyin, Wade–Giles and MPS II, syllable
validation against CNS 11643, and tone sandhi for Taiwanese Mandarin. The JavaScript edition.

臺灣華語的注音、漢語拼音、通用拼音、威妥瑪拼音跟注音二式互轉，依 CNS 11643 驗證音節，並處理變調。
這是 JavaScript 版。

**English** · [中文](#中文)

## English

ESM with TypeScript types, no dependencies, 13 kB gzipped with all tables. It is built from the
same tables as the Ruby gem and the Python package of the same name and passes the same 7,596
shared cases. Only the 418 syllables of the CNS 11643 voice index are accepted. Zhuyin follows the
Ministry of Education's standard; Hanyu Pinyin follows its orthography rules for tone marks and
apostrophes; Tongyong Pinyin, MPS II and Wade–Giles follow the Ministry of Education and passport
tables. Verification and the comparison with other converters are described in the
[repository README](https://github.com/taiwancards/taiwan-phonetics#verification).

### Install

```sh
npm install taiwan-phonetics
```

Requires Node 26 or later, or a current browser. Without a build step:

```html
<script type="module">
  import { toPinyin } from "https://cdn.jsdelivr.net/npm/taiwan-phonetics/+esm";
  document.body.append(toPinyin("ㄊㄞˊ ㄅㄟˇ")); // tái běi
</script>
```

To pin a release, import the file itself:
`https://cdn.jsdelivr.net/npm/taiwan-phonetics@<version>/index.js`.

### Use

```js
import {
  convert,
  isValid,
  sandhi,
  syllable,
  toPinyin,
  toZhuyin,
} from "taiwan-phonetics";

toPinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ"); // "tái běi jié yùn"
toZhuyin("zhēnzhū nǎichá"); // "ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ"
toZhuyin("Nǐ hǎo, Táiwān!"); // "ㄋㄧˇ ㄏㄠˇ, ㄊㄞˊ ㄨㄢ!"
toPinyin("ㄌㄜˋㄙㄜˋ，ㄒㄧㄥ ㄑㄧˊ ㄙㄢ。"); // "lè sè，xīng qí sān。"

convert("ㄧㄝˋ ㄕˋ", { to: "tongyong" }); // "yè shìh"
convert("ㄧㄝˋ ㄕˋ", { to: "wade_giles" }); // "yeh4 shih4"
convert("ㄧㄝˋ ㄕˋ", { to: "mps2" }); // "yè shr̀"
convert("ㄧㄝˋ ㄕˋ", { to: "pinyin", tones: "numbers" }); // "ye4 shi4"
convert("ㄧㄝˋ ㄕˋ", { to: "pinyin", tones: "none" }); // "ye shi"
convert("t'ai2-pei3", { from: "wade_giles", to: "zhuyin" }); // "ㄊㄞˊ-ㄅㄟˇ"
convert("ts'ai4 ying1 wen2", { from: "wade_giles", to: "pinyin" }); // "cài yīng wén"
convert("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", { to: "漢語拼音" }); // "biàn lì shāng diàn"

isValid("ㄐㄩㄝˊ"); // true
isValid("ㄐㄚ"); // false
syllable("ㄓㄨㄤˋ");
// Syllable { initial: "ㄓ", medial: "ㄨ", final: "ㄤ", tone: 4, erhua: false }
syllable("ㄓㄨㄤˋ").spell("wade_giles"); // "chuang4"

sandhi([
  [
    ["一起", "yī qǐ"],
    ["去", "qù"],
  ],
  [["不要", "bù yào"]],
]).map((token) => token.surface.toPinyin());
// ["yì", "qǐ", "qù", "bú", "yào"]
```

| Function                                         | Returns                                                   |
| ------------------------------------------------ | --------------------------------------------------------- |
| `convert(text, { to, from, tones, unmarked })`   | the text respelled; punctuation, digits and spacing kept  |
| `toZhuyin(text)`, `toPinyin(text, { numbered })` | shortcuts for `convert`                                   |
| `syllables(text, { from, unmarked })`            | an array of `Syllable`                                    |
| `syllable(text, { from, unmarked })`             | exactly one `Syllable`                                    |
| `isValid(text, { from })`                        | `true` or `false`, never an error for unreadable text     |
| `sandhi(phrases)`                                | tokens with `text`, `underlying`, `surface` and `changed` |

`Syllable` is frozen. It has `initial`, `medial`, `final`, `tone` (1 to 4, 5 for the neutral tone,
`null` for none) and `erhua`, and the methods `toZhuyin()`, `toPinyin({ numbered })`,
`spell(system, { tones })` and `with(changes)`; it prints as zhuyin. Systems are `"zhuyin"`,
`"pinyin"`, `"tongyong"`, `"wade_giles"` and `"mps2"`, or their Chinese names (注音, 漢語拼音,
通用拼音, 威妥瑪拼音, 注音二式); `from` may be omitted for zhuyin and Hanyu Pinyin. `tones` is
`"marks"`, `"numbers"` or `"none"`; the default is `"marks"`, or `"numbers"` for Wade–Giles. In
pinyin with tone marks, an unmarked syllable is neutral; pinyin with no tones at all stays
toneless; `unmarked: "notation"` or `unmarked: "toneless"` forces one reading. The input forms,
the sandhi rules and the limits are described in the
[repository README](https://github.com/taiwancards/taiwan-phonetics#readme).

### Errors

Unreadable input throws `TaiwanPhoneticsError`; its `kind` is one of these strings, typed as
`ErrorKind`:

| `kind`                       | Thrown when                                                                                                                 |
| ---------------------------- | --------------------------------------------------------------------------------------------------------------------------- |
| `"not_a_string"`             | the text, or a word or reading given to `sandhi`, is not a string                                                           |
| `"invalid_encoding"`         | the text is not valid Unicode (a lone surrogate)                                                                            |
| `"han_character"`            | the text contains a Han character: `toZhuyin("臺北")`                                                                       |
| `"unknown_system"`           | `to` or `from` names no supported system                                                                                    |
| `"invalid_option"`           | an option has an unknown name, or `tones`, `unmarked`, or the `tone` or `erhua` of a `Syllable`, has a value it cannot take |
| `"foreign_bopomofo"`         | a Bopomofo letter for another language, such as ㄪ or ㆠ                                                                    |
| `"tone_digits_after_zhuyin"` | digits right after zhuyin (`ㄋㄧ3`)                                                                                         |
| `"mixed_tone_notation"`      | tone marks and tone digits in one text                                                                                      |
| `"missing_tone_digit"`       | numbered pinyin with a syllable that has no digit (`ni3 hao`)                                                               |
| `"ambiguous"`                | a spelling that stands for two syllables in the named system (Wade–Giles `lo`)                                              |
| `"no_spelling"`              | the target system has no spelling for the syllable or for its erhua                                                         |
| `"not_in_inventory"`         | zhuyin, or the parts of a `Syllable`, that are not one of the 418 syllables, or a tone or erhua the syllable cannot take    |
| `"wrong_script"`             | the text is not in the system named by `from`                                                                               |
| `"toneless_sandhi"`          | a reading given to `sandhi` has a syllable without a tone                                                                   |
| `"sandhi_shape"`             | `sandhi` input is not phrases of `[text, reading]` pairs, or characters and syllables do not pair up                        |
| `"malformed"`                | anything else that cannot be read, such as a romanized spelling that is no syllable (`fong1`, `tia1`)                       |

### Verification and speed

The 41 tests cover the 7,596 shared cases, the README examples and the built tables;
`npm test` and `npm run types` reproduce them. On an Apple M5 Max under Node 26.15.0, it converts
about 350,000 syllables per second in either direction, one call per syllable; the measurement and
the comparison with other converters are in the repository README.

### License

MIT, see [LICENSE](LICENSE). The syllable inventory in `tables.js` is derived from 數位發展部，
CNS11643中文標準交換碼全字庫網站，<https://www.cns11643.gov.tw>, under the Open Government Data
License, version 1.0 (政府資料開放授權條款－第1版); see
[NOTICES.md](https://github.com/taiwancards/taiwan-phonetics/blob/main/NOTICES.md).

Den Patin 丁丹旭 (<hi@dpat.in>), Taipei, Taiwan.

## 中文

ESM，附 TypeScript 型別，沒有相依套件，連同所有表格 gzip 後是 13 kB。跟同名的 Ruby gem、Python
套件用同一份表格建置，也通過同樣的 7,596 個共用測試案例。只接受 CNS 11643 音檔說明文件裡的 418 個
音節；注音照教育部的標準，漢語拼音的聲調符號跟隔音符號照正詞法，通用拼音、注音二式跟威妥瑪拼音照
教育部跟護照的對照表。怎麼驗證、跟其他轉換工具比起來如何，都寫在
[專案的 README](https://github.com/taiwancards/taiwan-phonetics#驗證)。

### 安裝

```sh
npm install taiwan-phonetics
```

需要 Node 26 以上，或新版的瀏覽器。不經建置也可以直接匯入：

```html
<script type="module">
  import { toPinyin } from "https://cdn.jsdelivr.net/npm/taiwan-phonetics/+esm";
  document.body.append(toPinyin("ㄊㄞˊ ㄅㄟˇ")); // tái běi
</script>
```

要固定版本的話，直接匯入檔案本身：
`https://cdn.jsdelivr.net/npm/taiwan-phonetics@<version>/index.js`。

### 用法

```js
import {
  convert,
  isValid,
  sandhi,
  syllable,
  toPinyin,
  toZhuyin,
} from "taiwan-phonetics";

toPinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ"); // "tái běi jié yùn"
toZhuyin("zhēnzhū nǎichá"); // "ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ"
toZhuyin("Nǐ hǎo, Táiwān!"); // "ㄋㄧˇ ㄏㄠˇ, ㄊㄞˊ ㄨㄢ!"
toPinyin("ㄌㄜˋㄙㄜˋ，ㄒㄧㄥ ㄑㄧˊ ㄙㄢ。"); // "lè sè，xīng qí sān。"

convert("ㄧㄝˋ ㄕˋ", { to: "tongyong" }); // "yè shìh"
convert("ㄧㄝˋ ㄕˋ", { to: "wade_giles" }); // "yeh4 shih4"
convert("ㄧㄝˋ ㄕˋ", { to: "mps2" }); // "yè shr̀"
convert("ㄧㄝˋ ㄕˋ", { to: "pinyin", tones: "numbers" }); // "ye4 shi4"
convert("ㄧㄝˋ ㄕˋ", { to: "pinyin", tones: "none" }); // "ye shi"
convert("t'ai2-pei3", { from: "wade_giles", to: "zhuyin" }); // "ㄊㄞˊ-ㄅㄟˇ"
convert("ts'ai4 ying1 wen2", { from: "wade_giles", to: "pinyin" }); // "cài yīng wén"
convert("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", { to: "漢語拼音" }); // "biàn lì shāng diàn"

isValid("ㄐㄩㄝˊ"); // true
isValid("ㄐㄚ"); // false
syllable("ㄓㄨㄤˋ");
// Syllable { initial: "ㄓ", medial: "ㄨ", final: "ㄤ", tone: 4, erhua: false }
syllable("ㄓㄨㄤˋ").spell("wade_giles"); // "chuang4"

sandhi([
  [
    ["一起", "yī qǐ"],
    ["去", "qù"],
  ],
  [["不要", "bù yào"]],
]).map((token) => token.surface.toPinyin());
// ["yì", "qǐ", "qù", "bú", "yào"]
```

| 函式                                             | 回傳                                                   |
| ------------------------------------------------ | ------------------------------------------------------ |
| `convert(text, { to, from, tones, unmarked })`   | 換成目標系統拼法的字串；標點、數字跟空白照原樣保留     |
| `toZhuyin(text)`、`toPinyin(text, { numbered })` | `convert` 的簡寫                                       |
| `syllables(text, { from, unmarked })`            | `Syllable` 組成的陣列                                  |
| `syllable(text, { from, unmarked })`             | 剛好一個 `Syllable`                                    |
| `isValid(text, { from })`                        | `true` 或 `false`，讀不懂的字串也不會丟出錯誤          |
| `sandhi(phrases)`                                | 帶有 `text`、`underlying`、`surface`、`changed` 的結果 |

`Syllable` 不能修改：有 `initial`、`medial`、`final`、`tone`（1 到 4，輕聲是 5，沒有聲調是 `null`）跟
`erhua`，方法有 `toZhuyin()`、`toPinyin({ numbered })`、`spell(system, { tones })` 跟
`with(changes)`；轉成字串就是注音。系統名稱是 `"zhuyin"`、`"pinyin"`、`"tongyong"`、`"wade_giles"`、
`"mps2"`，也可以寫中文名稱（注音、漢語拼音、通用拼音、威妥瑪拼音、注音二式）；注音跟漢語拼音可以不寫
`from`。`tones` 可以是 `"marks"`、`"numbers"` 或 `"none"`；預設是 `"marks"`，威妥瑪拼音預設
`"numbers"`。拼音裡只要有聲調符號，沒標的音節就是輕聲；整段都沒標聲調的拼音就當作沒有聲調；
`unmarked: "notation"` 或 `unmarked: "toneless"` 可以指定其中一種讀法。支援哪些輸入寫法、變調規則
跟限制，都寫在[專案的 README](https://github.com/taiwancards/taiwan-phonetics#中文)。

### 錯誤

讀不懂的輸入會丟出 `TaiwanPhoneticsError`；`kind` 是下面其中一個字串，型別是 `ErrorKind`：

| `kind`                       | 什麼時候會出現                                                                   |
| ---------------------------- | -------------------------------------------------------------------------------- |
| `"not_a_string"`             | 文字，或是給 `sandhi` 的字、讀音不是字串                                         |
| `"invalid_encoding"`         | 文字不是有效的 Unicode（有落單的 surrogate）                                     |
| `"han_character"`            | 文字裡有漢字，像 `toZhuyin("臺北")`                                              |
| `"unknown_system"`           | `to` 或 `from` 不是支援的系統                                                    |
| `"invalid_option"`           | 選項名稱不認得，或 `tones`、`unmarked`、`Syllable` 的 `tone`、`erhua` 的值不能用 |
| `"foreign_bopomofo"`         | 用了標其他語言的注音符號，像是 ㄪ 或 ㆠ                                          |
| `"tone_digits_after_zhuyin"` | 注音後面直接接數字（`ㄋㄧ3`）                                                    |
| `"mixed_tone_notation"`      | 同一段文字裡聲調符號跟數字混用                                                   |
| `"missing_tone_digit"`       | 數字標調的拼音裡，有音節沒標數字（`ni3 hao`）                                    |
| `"ambiguous"`                | 這個拼法在指定的系統裡對到兩個音節（威妥瑪拼音的 `lo`）                          |
| `"no_spelling"`              | 目標系統沒有這個音節或它的兒化拼法                                               |
| `"not_in_inventory"`         | 注音或 `Syllable` 的組成不是 418 個音節之一，或這個音節不能有這個聲調、不能兒化  |
| `"wrong_script"`             | 文字不是 `from` 指定的系統                                                       |
| `"toneless_sandhi"`          | 給 `sandhi` 的讀音裡有音節沒標聲調                                               |
| `"sandhi_shape"`             | 給 `sandhi` 的不是一串由 `[字, 讀音]` 組成的詞組，或字跟音節對不起來             |
| `"malformed"`                | 其他讀不懂的情況，像是拼不成音節的拼音（`fong1`、`tia1`）                        |

### 驗證跟速度

41 個測試涵蓋 7,596 個共用案例、README 的範例跟建置出來的表格；用 `npm test` 跟 `npm run types`
就能重現。在 Apple M5 Max、Node 26.15.0 上，一次呼叫轉一個音節，兩個方向每秒都大約 350,000 個音節；
量測方法，還有跟其他轉換工具的比較，都寫在專案的 README。

### 授權條款

MIT，詳見 [LICENSE](LICENSE)。`tables.js` 裡的音節表衍生自數位發展部，CNS11643中文標準交換碼全字庫網站，
<https://www.cns11643.gov.tw>，依政府資料開放授權條款－第1版使用；詳見
[NOTICES.md](https://github.com/taiwancards/taiwan-phonetics/blob/main/NOTICES.md)。

Den Patin 丁丹旭（<hi@dpat.in>），臺灣臺北。
