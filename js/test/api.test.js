import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { describe, test } from "node:test";
import * as phonetics from "../index.js";

const {
  convert,
  isValid,
  sandhi,
  Syllable,
  syllable,
  syllables,
  TaiwanPhoneticsError,
  toPinyin,
  toZhuyin,
  VERSION,
} = phonetics;

const fails = (kind, run) =>
  assert.throws(run, (error) => {
    assert.ok(
      error instanceof TaiwanPhoneticsError,
      `expected TaiwanPhoneticsError, got ${error}`,
    );
    assert.equal(error.kind, kind, error.message);
    return true;
  });

describe("module", () => {
  test("exports exactly the documented names", () => {
    assert.deepEqual(Object.keys(phonetics).sort(), [
      "Syllable",
      "TaiwanPhoneticsError",
      "VERSION",
      "convert",
      "isValid",
      "sandhi",
      "syllable",
      "syllables",
      "toPinyin",
      "toZhuyin",
    ]);
  });

  test("VERSION matches package.json", () => {
    assert.equal(
      VERSION,
      JSON.parse(
        readFileSync(new URL("../package.json", import.meta.url), "utf8"),
      ).version,
    );
  });
});

describe("README examples", () => {
  test("conversions", () => {
    assert.equal(toPinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ"), "tái běi jié yùn");
    assert.equal(toZhuyin("zhēnzhū nǎichá"), "ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ");
    assert.equal(toZhuyin("Nǐ hǎo, Táiwān!"), "ㄋㄧˇ ㄏㄠˇ, ㄊㄞˊ ㄨㄢ!");
    assert.equal(
      toPinyin("ㄌㄜˋㄙㄜˋ，ㄒㄧㄥ ㄑㄧˊ ㄙㄢ。"),
      "lè sè，xīng qí sān。",
    );
    assert.equal(convert("ㄧㄝˋ ㄕˋ", { to: "tongyong" }), "yè shìh");
    assert.equal(convert("ㄧㄝˋ ㄕˋ", { to: "wade_giles" }), "yeh4 shih4");
    assert.equal(convert("ㄧㄝˋ ㄕˋ", { to: "mps2" }), "yè shr̀");
    assert.equal(
      convert("ㄧㄝˋ ㄕˋ", { to: "pinyin", tones: "numbers" }),
      "ye4 shi4",
    );
    assert.equal(
      convert("ㄧㄝˋ ㄕˋ", { to: "pinyin", tones: "none" }),
      "ye shi",
    );
    assert.equal(
      convert("t'ai2-pei3", { from: "wade_giles", to: "zhuyin" }),
      "ㄊㄞˊ-ㄅㄟˇ",
    );
    assert.equal(
      convert("ts'ai4 ying1 wen2", { from: "wade_giles", to: "pinyin" }),
      "cài yīng wén",
    );
    assert.equal(
      convert("ㄅㄧㄢˋ ㄌㄧˋ ㄕㄤ ㄉㄧㄢˋ", { to: "漢語拼音" }),
      "biàn lì shāng diàn",
    );
    assert.equal(
      convert("Taipei", { from: "wade_giles", to: "zhuyin" }),
      "ㄉㄞ ㄅㄟ",
    );
  });

  test("validation and syllables", () => {
    assert.equal(isValid("ㄐㄩㄝˊ"), true);
    assert.equal(isValid("ㄐㄚ"), false);
    assert.deepEqual(
      { ...syllable("ㄓㄨㄤˋ") },
      { initial: "ㄓ", medial: "ㄨ", final: "ㄤ", tone: 4, erhua: false },
    );
    assert.equal(`${syllable("ㄓㄨㄤˋ")}`, "ㄓㄨㄤˋ");
    assert.equal(syllable("ㄓㄨㄤˋ").spell("wade_giles"), "chuang4");
  });

  test("forms people type", () => {
    const typed = [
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
    ];
    assert.deepEqual([...new Set(typed.map(toZhuyin))], ["ㄋㄧˇ ㄏㄠˇ"]);
    assert.equal(toZhuyin("xièxie"), "ㄒㄧㄝˋ ˙ㄒㄧㄝ");
    assert.equal(toZhuyin("ni hao"), "ㄋㄧ ㄏㄠ");
    assert.equal(
      convert("ma", { to: "zhuyin", unmarked: "notation" }),
      "˙ㄇㄚ",
    );
    assert.equal(
      convert("xièxie", { to: "zhuyin", unmarked: "toneless" }),
      "ㄒㄧㄝˋ ㄒㄧㄝ",
    );
  });

  test("tone sandhi", () => {
    assert.deepEqual(
      sandhi([
        [
          ["我", "ㄨㄛˇ"],
          ["很好", "ㄏㄣˇ ㄏㄠˇ"],
        ],
      ]).map((token) => token.surface.toZhuyin()),
      ["ㄨㄛˇ", "ㄏㄣˊ", "ㄏㄠˇ"],
    );
    assert.deepEqual(
      sandhi([[["我很好", "ㄨㄛˇ ㄏㄣˇ ㄏㄠˇ"]]]).map((token) =>
        token.surface.toZhuyin(),
      ),
      ["ㄨㄛˊ", "ㄏㄣˊ", "ㄏㄠˇ"],
    );
    assert.deepEqual(
      sandhi([
        [
          ["一起", "yī qǐ"],
          ["去", "qù"],
        ],
        [["不要", "bù yào"]],
      ]).map((token) => token.surface.toPinyin()),
      ["yì", "qǐ", "qù", "bú", "yào"],
    );
    assert.deepEqual(
      sandhi([[["不要", "ㄅㄨˋ ㄧㄠˋ"]]]).map((token) => token.changed),
      [true, false],
    );
  });
});

describe("returned values", () => {
  test("syllables returns a fresh array of Syllable instances", () => {
    const found = syllables("ㄐㄧㄝˊ ㄩㄣˋ, jié yùn");
    assert.ok(Array.isArray(found));
    assert.equal(found.length, 4);
    for (const item of found) assert.ok(item instanceof Syllable);
    found.pop();
    assert.equal(syllables("ㄐㄧㄝˊ ㄩㄣˋ, jié yùn").length, 4);
  });

  test("a syllable has five plain fields and no others", () => {
    const found = syllable("ㄉㄧㄢˇㄦ");
    assert.deepEqual(Object.keys(found), [
      "initial",
      "medial",
      "final",
      "tone",
      "erhua",
    ]);
    assert.deepEqual(JSON.parse(JSON.stringify(found)), {
      initial: "ㄉ",
      medial: "ㄧ",
      final: "ㄢ",
      tone: 3,
      erhua: true,
    });
    assert.equal(syllable("ma", { unmarked: "toneless" }).tone, null);
    assert.equal(syllable("˙ㄇㄚ").tone, 5);
  });

  test("sandhi tokens carry text, underlying, surface and changed", () => {
    const tokens = sandhi([[["一點兒", "ㄧ ㄉㄧㄢˇㄦ"]]]);
    assert.deepEqual(
      tokens.map((token) => Object.keys(token)),
      [
        ["text", "underlying", "surface", "changed"],
        ["text", "underlying", "surface", "changed"],
      ],
    );
    assert.deepEqual(
      tokens.map((token) => token.text),
      ["一", "點兒"],
    );
    assert.ok(
      tokens.every(
        (token) =>
          token.underlying instanceof Syllable &&
          token.surface instanceof Syllable,
      ),
    );
    assert.deepEqual(
      tokens.map((token) => [token.underlying.tone, token.surface.tone]),
      [
        [1, 4],
        [3, 3],
      ],
    );
    assert.deepEqual(
      tokens.map((token) => token.changed),
      [true, false],
    );
  });

  test("output does not depend on earlier calls", () => {
    const first = convert("ㄋㄧˇㄏㄠˇ", { to: "pinyin" });
    fails("mixed_tone_notation", () => toZhuyin("nǐ hao3"));
    fails("malformed", () => toZhuyin("xyz"));
    assert.equal(convert("ㄋㄧˇㄏㄠˇ", { to: "pinyin" }), first);
  });
});

describe("immutability", () => {
  test("syllables are frozen", () => {
    const found = syllable("ㄇㄚˇ");
    assert.ok(Object.isFrozen(found));
    assert.throws(() => {
      found.tone = 2;
    }, TypeError);
    assert.throws(() => {
      found.extra = true;
    }, TypeError);
    assert.equal(found.tone, 3);
  });

  test("with returns a new syllable and leaves the original alone", () => {
    const found = syllable("ㄇㄚˇ");
    const changed = found.with({ tone: 2, erhua: true });
    assert.notEqual(changed, found);
    assert.equal(changed.toPinyin(), "már");
    assert.equal(found.toPinyin(), "mǎ");
    fails("not_in_inventory", () => syllable("ㄜˋ").with({ erhua: true }));
    fails("invalid_option", () => found.with({ sound: 2 }));
  });

  test("sandhi tokens are frozen", () => {
    const [token] = sandhi([[["好", "ㄏㄠˇ"]]]);
    assert.ok(Object.isFrozen(token));
    assert.throws(() => {
      token.text = "你";
    }, TypeError);
  });
});

describe("Syllable", () => {
  test("constructs from components with the Ruby defaults", () => {
    const built = new Syllable({ initial: "ㄇ", final: "ㄚ" });
    assert.deepEqual(
      { ...built },
      { initial: "ㄇ", medial: null, final: "ㄚ", tone: 1, erhua: false },
    );
    assert.equal(
      new Syllable({ initial: "ㄇ", final: "ㄚ", tone: null }).toZhuyin(),
      "ㄇㄚ",
    );
    assert.equal(new Syllable({ medial: "ㄧ" }).toPinyin(), "yī");
  });

  test("refuses what the inventory does not hold", () => {
    fails(
      "not_in_inventory",
      () => new Syllable({ initial: "ㄐ", final: "ㄚ" }),
    );
    fails("not_in_inventory", () => new Syllable({ initial: "ㄇㄚ" }));
    fails("not_in_inventory", () => new Syllable({ initial: "", final: "ㄚ" }));
    fails("not_in_inventory", () => new Syllable());
    fails("not_in_inventory", () => new Syllable({ initial: "ㄑ", tone: 2 }));
    fails("not_in_inventory", () => new Syllable({ final: "ㄦ", erhua: true }));
    fails("invalid_option", () => new Syllable({ final: "ㄚ", tone: 6 }));
    fails("invalid_option", () => new Syllable({ final: "ㄚ", tone: "1" }));
    fails("invalid_option", () => new Syllable({ final: "ㄚ", erhua: 1 }));
    fails("invalid_option", () => new Syllable({ final: "ㄚ", tone: 1n }));
    fails("invalid_option", () => new Syllable({ final: "ㄚ", sound: 1 }));
    fails("invalid_option", () => new Syllable("ㄚ"));
  });

  test("spells itself in every system", () => {
    const found = syllable("ㄓˋ");
    assert.equal(found.spell(), "ㄓˋ");
    assert.equal(found.spell("zhuyin", { tones: "none" }), "ㄓ");
    assert.equal(found.spell("pinyin"), "zhì");
    assert.equal(found.spell("tongyong"), "jhìh");
    assert.equal(found.spell("wade_giles"), "chih4");
    assert.equal(found.spell("mps2"), "jr̀");
    assert.equal(found.spell("注音二式", { tones: "numbers" }), "jr4");
    assert.equal(found.toPinyin({ numbered: true }), "zhi4");
    assert.equal(String(found), "ㄓˋ");
  });

  test("refuses spellings a system does not have", () => {
    fails("unknown_system", () => syllable("ㄇㄚ").spell("yale"));
    fails("unknown_system", () => syllable("ㄇㄚ").spell(null));
    fails("invalid_option", () =>
      syllable("ㄇㄚ").spell("pinyin", { tones: "superscript" }),
    );
    fails("invalid_option", () =>
      syllable("ㄇㄚ").spell("zhuyin", { tones: "numbers" }),
    );
    fails("invalid_option", () =>
      syllable("ㄇㄚ").spell("wade_giles", { tones: "marks" }),
    );
    fails("no_spelling", () => syllable("ㄉㄧㄢˇㄦ").spell("mps2"));
    fails("no_spelling", () => syllable("ㄝˊ").spell("wade_giles"));
  });
});

describe("errors", () => {
  test("one error class with a kind", () => {
    try {
      toZhuyin("臺北");
      assert.fail("no error");
    } catch (error) {
      assert.ok(error instanceof TaiwanPhoneticsError);
      assert.ok(error instanceof Error);
      assert.equal(error.name, "TaiwanPhoneticsError");
      assert.equal(error.kind, "han_character");
      assert.match(error.message, /臺 is a Han character/u);
    }
  });

  test("text must be a well-formed string", () => {
    fails("not_a_string", () => toZhuyin(42));
    fails("not_a_string", () => convert(null, { to: "pinyin" }));
    fails("not_a_string", () => syllables(undefined));
    fails("invalid_encoding", () => toPinyin("ㄇㄚ\uD800"));
    fails("invalid_encoding", () => syllable("ㄇㄚ\uD800"));
    fails("invalid_encoding", () => syllable("ㄇ ㄚ\uDC00"));
    assert.equal(isValid("ㄇㄚ\uD800"), false);
    fails("not_a_string", () => syllable(42));
    fails("unknown_system", () => syllable(42, { from: "bogus" }));
    fails("malformed", () => syllable("ㄋㄧˇ ㄏㄠˇ"));
    fails("malformed", () => syllable("ㄏㄠˇ."));
    fails("malformed", () => toZhuyin("\u0300ma"));
    assert.equal(isValid(42), false);
    assert.equal(isValid("ㄋㄧˇ　"), false);
  });

  test("options are checked", () => {
    fails("unknown_system", () => convert("ㄇㄚ", {}));
    fails("unknown_system", () => convert("ㄇㄚ"));
    fails("unknown_system", () => convert("ㄇㄚ", { to: "ZHUYIN" }));
    fails("unknown_system", () => syllables("ma", { from: "hanyu" }));
    fails("invalid_option", () =>
      convert("ㄇㄚ", { to: "pinyin", tone: "numbers" }),
    );
    fails("invalid_option", () => convert("ㄇㄚ", "pinyin"));
    fails("invalid_option", () => toPinyin("ㄇㄚ", { tones: "numbers" }));
    fails("invalid_option", () => syllables("ma", { unmarked: "first" }));
    fails("invalid_option", () => isValid("ㄇㄚ", { unmarked: "toneless" }));
    fails("unknown_system", () => isValid("ㄇㄚ", { from: "yale" }));
    assert.equal(isValid("jhih", { from: "通用拼音" }), true);
    assert.equal(isValid("jhih"), false);
  });

  test("sandhi input must be phrases of [text, reading] pairs", () => {
    fails("sandhi_shape", () => sandhi("我很好"));
    fails("sandhi_shape", () => sandhi([["我", "ㄨㄛˇ"]]));
    fails("sandhi_shape", () => sandhi([[["我"]]]));
    fails("not_a_string", () => sandhi([[["我", 3]]]));
    fails("sandhi_shape", () => sandhi([[["我很", "ㄨㄛˇ"]]]));
    fails("sandhi_shape", () => sandhi([[["我", "ㄨㄛˇ ㄏㄣˇ"]]]));
    fails("toneless_sandhi", () => sandhi([[["夜市", "ye shi"]]]));
    fails("han_character", () => sandhi([[["我", "我"]]]));
    assert.deepEqual(sandhi([]), []);
  });
});

describe("dividing pinyin", () => {
  test("letters before one tone digit must make one syllable", () => {
    for (const text of ["tia1", "bia1", "buo1", "shier4", "fong1"])
      fails("malformed", () => toZhuyin(text));
    assert.equal(isValid("tia1"), false);
    fails("missing_tone_digit", () => toZhuyin("nihao3"));
    assert.equal(toZhuyin("shi2er4"), "ㄕˊ ㄦˋ");
    assert.equal(toZhuyin("tia"), "ㄊㄧ ㄚ");
    assert.equal(
      convert("tia1", { to: "zhuyin", unmarked: "notation" }),
      "˙ㄊㄧ ㄚ",
    );
  });

  test("a syllable starts with a, o or e only after an apostrophe", () => {
    assert.equal(toZhuyin("yaner"), "ㄧㄚ ㄋㄜㄦ");
    assert.equal(toZhuyin("yan'er"), "ㄧㄢ ㄦ");
  });
});

describe("long input", () => {
  test("divides 20,000 unspaced zhuyin syllables", () => {
    assert.equal(
      toPinyin("ㄓㄣㄓㄨㄋㄞˇㄔㄚˊ".repeat(5000)),
      Array(5000).fill("zhēn zhū nǎi chá").join(" "),
    );
    assert.equal(syllables("ㄊㄞˊㄅㄟˇ".repeat(10000)).length, 20000);
  });

  test("divides 20,000 pinyin syllables written without separators", () => {
    assert.equal(
      toZhuyin("zhēnzhūnǎichá".repeat(5000)),
      Array(5000).fill("ㄓㄣ ㄓㄨ ㄋㄞˇ ㄔㄚˊ").join(" "),
    );
    assert.equal(syllables("taibei".repeat(10000)).length, 20000);
  });

  test("refuses long input it cannot divide with its own error", () => {
    const zhuyin = `${"ㄇㄚ".repeat(20000)}ㄐㄚ`;
    const pinyin = `${"zhēnzhūnǎichá".repeat(5000)}x`;
    assert.equal(isValid(zhuyin), false);
    assert.equal(isValid(pinyin), false);
    fails("malformed", () => toPinyin(zhuyin));
    fails("malformed", () => toZhuyin(pinyin));
  });
});
