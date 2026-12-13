# Notices

Paths are those of the source repository, <https://github.com/taiwancards/taiwan-phonetics>. The
files under `spec/` are used by the tests only and are not part of the gem, the npm package or the
Python package.

## CNS 11643 voice index

`spec/fixtures/cns11643_voice.txt` is the voice index 全字庫音檔說明文件.txt from the open data
file Voice.zip, version 20250113, published at <https://data.cns11643.gov.tw/opendata/Voice.zip>.
The toneless syllable inventory in `lib/taiwan_phonetics/inventory.rb`, `data/syllables.json`,
`js/tables.js` and `python/src/taiwan_phonetics/_tables.py` is the set of syllables this index
lists.

Attribution: 數位發展部，CNS11643中文標準交換碼全字庫網站，<https://www.cns11643.gov.tw>

License: 政府資料開放授權條款－第1版 (Open Government Data License, version 1.0),
<https://data.gov.tw/license>

The only change is the conversion of CRLF line endings to LF and the addition of a final newline.

| File                                 | SHA-256                                                            |
| ------------------------------------ | ------------------------------------------------------------------ |
| Voice.zip, as downloaded             | `6e6793d532e800a75df423cf337adeb2bafe0ee4fee12813c00260102e0a9efa` |
| 全字庫音檔說明文件.txt, as extracted | `04878e82c0e7368d90f3778f2340b8b9987efb70751b2b03368772ee67ad0e7b` |
| `spec/fixtures/cns11643_voice.txt`   | `0da9c616b9cad1fbb6124e020cf2bb79725c67b53a99b33d6df6182d0bc22740` |

## Passport romanization table

`spec/fixtures/boca_romanization.tsv` holds the rows of 護照外文姓名拼音對照表 (zhuyin, Wade–Giles,
MPS II, Tongyong Pinyin, Hanyu Pinyin), retrieved on 2026-12-06 from
<https://www.boca.gov.tw/cp-2-4226-c0eff-1.html>. The table cells are copied unchanged into
tab-separated lines; the repeated header rows of the page are dropped.

Attribution: 外交部領事事務局全球資訊網，護照外文姓名拼音對照表，<https://www.boca.gov.tw>

License: the site's 政府網站資料開放宣告 (<https://www.boca.gov.tw/np-341-1.html>) releases its
content under 政府資料開放授權條款－第1版 (Open Government Data License, version 1.0).

| File                                  | SHA-256                                                            |
| ------------------------------------- | ------------------------------------------------------------------ |
| The page, as downloaded               | `52c18b8df30234a1c59b3a479ca7c93ff54a34469e51923ea1e5a8ff4149a92f` |
| `spec/fixtures/boca_romanization.tsv` | `e6abf551d12d3cc14c35450827324b880c099eabca1ebd50bebc993de7262c93` |

## Ministry of Education transliteration service

The Tongyong Pinyin, MPS II and Wade–Giles spellings and tone notations were also checked, outside
the test suite, against the Ministry of Education's 中文譯音轉換系統
(<https://crptransfer.moe.gov.tw/>, queried 2026-12-06) and its 漢語拼音與通用拼音對照表
(<https://crptransfer.moe.gov.tw/files/970918duizhao.pdf>, SHA-256
`c758913715229bf51634a874ab670e237cf54a81fe419d43497ddf26320c0c0a`). The site is marked
「版權所有」, so no part of it is distributed here.
