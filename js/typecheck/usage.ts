import {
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
  type ErrorKind,
  type Phrase,
  type SandhiToken,
  type SystemName,
  type Tone,
} from "taiwan-phonetics";

const version: string = VERSION;
const pinyin: string = toPinyin("ㄊㄞˊ ㄅㄟˇ ㄐㄧㄝˊ ㄩㄣˋ");
const numbered: string = toPinyin("ㄊㄞˊ", { numbered: true });
const zhuyin: string = toZhuyin("zhēnzhū nǎichá");
const tongyong: string = convert("ㄧㄝˋ ㄕˋ", { to: "tongyong" });
const wadeGiles: string = convert("t'ai2-pei3", {
  from: "wade_giles",
  to: "zhuyin",
  tones: "marks",
});
const chinese: string = convert("ㄊㄞˊ", {
  to: "漢語拼音",
  from: null,
  tones: null,
  unmarked: "notation",
});
const all: Syllable[] = syllables("xièxie", { unmarked: "toneless" });
const one: Syllable = syllable("ㄓㄨㄤˋ", { from: "zhuyin" });
const anySystem = (target: SystemName): string =>
  convert("ㄇㄚ", { to: target }) +
  convert("ㄇㄚ", { to: target, tones: "none" }) +
  one.spell(target);
const toneless: string =
  anySystem("mps2") +
  convert("ㄊㄞˊ", { to: "wade_giles", tones: "none" }) +
  convert("ma", { to: "注音", tones: "none" });
const valid: boolean = isValid(42);
const validFrom: boolean = isValid("jhih", { from: "通用拼音" });

const initial: string | null = one.initial;
const tone: Tone | null = one.tone;
const erhua: boolean = one.erhua;
const spelled: string =
  one.spell("mps2", { tones: "none" }) +
  one.spell() +
  one.toZhuyin() +
  one.toPinyin({ numbered: false });
const built: Syllable = new Syllable({
  initial: "ㄇ",
  final: "ㄚ",
  tone: null,
});
const changed: Syllable = built.with({ tone: 3, erhua: true });
const printed: string = `${changed}`;

const phrases: Phrase[] = [
  [
    ["我", "ㄨㄛˇ"],
    ["很好", "ㄏㄣˇ ㄏㄠˇ"],
  ],
];
const tokens: SandhiToken[] = sandhi(phrases);
const surfaces: string[] = sandhi([
  [
    ["一起", "yī qǐ"],
    ["去", "qù"],
  ],
  [["不要", "bù yào"]],
]).map((token) => token.surface.toPinyin());
const underlying: Syllable = tokens[0]!.underlying;
const shifted: boolean = tokens[1]!.changed;

try {
  syllable("ㄐㄚ");
} catch (error) {
  if (error instanceof TaiwanPhoneticsError) {
    const kind: ErrorKind = error.kind;
    const name: "TaiwanPhoneticsError" = error.name;
    const message: string = error.message;
    console.log(kind, name, message);
  }
}

// @ts-expect-error
convert("ㄇㄚ", {});
// @ts-expect-error
convert("ㄇㄚ", { to: "yale" });
// @ts-expect-error
convert("ㄇㄚ", { to: "pinyin", tones: "superscript" });
// @ts-expect-error
convert("ㄇㄚ", { to: "pinyin", unmarked: "first" });
// @ts-expect-error
convert("ma", { to: "zhuyin", tones: "numbers" });
// @ts-expect-error
convert("ㄇㄚ", { to: "威妥瑪", tones: "marks" });
// @ts-expect-error
one.spell("wade_giles", { tones: "marks" });
// @ts-expect-error
convert("ㄇㄚ", { to: "mps2" as SystemName, tones: "marks" });
// @ts-expect-error
toPinyin("ㄇㄚ", { tones: "numbers" });
// @ts-expect-error
new Syllable({ tone: 6 });
// @ts-expect-error
one.tone = 2;
// @ts-expect-error
tokens[0].text = "你";
// @ts-expect-error
sandhi([[["我"]]]);
// @ts-expect-error
const wrongKind: ErrorKind = "unknown";

console.log(
  toneless,
  version,
  pinyin,
  numbered,
  zhuyin,
  tongyong,
  wadeGiles,
  chinese,
  all,
  valid,
  validFrom,
);
console.log(
  initial,
  tone,
  erhua,
  spelled,
  printed,
  surfaces,
  underlying,
  shifted,
  wrongKind,
);
