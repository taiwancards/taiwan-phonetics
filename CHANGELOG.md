# Changelog

## 1.0.0 — 2026-12-13

- Long zhuyin written without spaces no longer overflows the stack. The division was recursive, one
  level per syllable: Ruby raised `SystemStackError` above 1,282 syllables on the main thread and
  above 179 inside a `Thread`, and JavaScript threw `RangeError` above about 3,100, outside the
  library's own error. It is now an iterative dynamic program that chooses the same division in
  every case, checked against the old code on 200,000 random and malformed strings in both editions
- Romanizations written without separators are divided with back-pointers instead of copying the
  path at every position, so time grows linearly with the length of the word. 16,000 unspaced
  syllables: Hanyu Pinyin to zhuyin takes 0.14 s in Ruby (was 4.8 s) and 0.04 s in Node (was
  1.0 s); zhuyin to Hanyu Pinyin takes 0.17 s in Ruby and 0.04 s in Node (both used to fail)
- The Python package of the same name in `python/`: the same API in Python (`convert`,
  `to_zhuyin`, `to_pinyin`, `syllables`, `syllable`, `valid`, `sandhi`), typed, no dependencies,
  tested against the same cases; `rake data` also writes its tables
- The npm package needs Node 26 or later (was 24)
- `syllable` and `valid?` normalize the encoding before they look for spaces. Invalid UTF-8 raised a
  raw `ArgumentError` and UTF-16 text `Encoding::CompatibilityError`; now UTF-16 text is read,
  invalid text raises the error kind `:invalid_encoding`, and `valid?` returns false. In
  JavaScript and Python, a lone surrogate in text with a space is now `invalid_encoding` instead of
  `malformed`
- In numbered pinyin, letters before one digit that make no syllable are refused as `malformed`,
  like `fong1`. `tia1`, `bia1`, `buo1` and `shier4` used to be split before the vowel (ti + a1) and
  reported as `missing_tone_digit`. A split before a, o or e stands in for a missing apostrophe;
  in numbered pinyin the digits already mark every boundary, so the split is no longer tried there.
  `ni3hao3`, `shi2er4` and pinyin with tone marks or no tones are read as before
- More tests in all three editions; the shared cases now include `yaner` (ㄧㄚ ㄋㄜㄦ) next to
  `yan'er` (ㄧㄢ ㄦ), `tia1` and `anhao3`

## 0.1.0 — 2026-12-07

Initial release.

- Conversion between zhuyin, Hanyu Pinyin, Tongyong Pinyin, Wade–Giles and MPS II, in both
  directions, with tone marks, tone numbers or no tones (`TaiwanPhonetics.convert`,
  `.to_zhuyin`, `.to_pinyin`); system names accepted as symbols or in Chinese
- Reading of the forms people type: zhuyin without spaces, look-alike tone marks, 一 for ㄧ, ㄭ;
  pinyin with digits, superscripts, breves, misplaced marks, v and u: for ü, passport spellings,
  uncontracted finals, full-width and script letters, any apostrophe; punctuation and spacing kept
- Syllables with an unknown tone, for pinyin written without tones
- Validation against the 418 syllables of the CNS 11643 voice index (`.valid?`, `.syllable`,
  `.syllables`, `TaiwanPhonetics::Syllable`)
- Tone sandhi of 一, 不 and third tones over caller-grouped words and phrases, with underlying and
  surface tones (`.sandhi`)
- Shared data for other implementations: `data/syllables.json` and conversion and sandhi cases in
  `data/cases/`, written by `rake data`
- RBS signatures under `sig/`
- The npm package of the same name in `js/`: the same API in JavaScript (`convert`, `toZhuyin`,
  `toPinyin`, `syllables`, `syllable`, `isValid`, `sandhi`), ESM with TypeScript types, tested
  against the same cases
