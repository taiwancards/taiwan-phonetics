# Changelog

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
