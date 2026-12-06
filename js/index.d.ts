export type ZhuyinName = "zhuyin" | "注音";

export type WadeGilesName = "wade_giles" | "威妥瑪" | "威妥瑪拼音";

export type MarkedName =
  | "pinyin"
  | "tongyong"
  | "mps2"
  | "漢語拼音"
  | "拼音"
  | "通用拼音"
  | "注音二式"
  | "國語注音符號第二式";

export type SystemName = ZhuyinName | WadeGilesName | MarkedName;

export type Tones = "marks" | "numbers" | "none";

export type Unmarked = "toneless" | "notation";

export type Tone = 1 | 2 | 3 | 4 | 5;

export type ErrorKind =
  | "not_a_string"
  | "invalid_encoding"
  | "han_character"
  | "unknown_system"
  | "invalid_option"
  | "foreign_bopomofo"
  | "tone_digits_after_zhuyin"
  | "mixed_tone_notation"
  | "missing_tone_digit"
  | "ambiguous"
  | "no_spelling"
  | "not_in_inventory"
  | "wrong_script"
  | "toneless_sandhi"
  | "sandhi_shape"
  | "malformed";

interface Conversion<To extends SystemName, Allowed extends Tones> {
  to: To;
  from?: SystemName | null;
  tones?: Allowed | null;
  unmarked?: Unmarked | null;
}

export type ConvertOptions =
  | Conversion<ZhuyinName, "marks" | "none">
  | Conversion<WadeGilesName, "numbers" | "none">
  | Conversion<MarkedName, Tones>
  | Conversion<SystemName, "none">;

export interface ReadOptions {
  from?: SystemName | null;
  unmarked?: Unmarked | null;
}

export interface SyllableFields {
  initial?: string | null;
  medial?: string | null;
  final?: string | null;
  tone?: Tone | null;
  erhua?: boolean;
}

export declare class Syllable {
  constructor(fields?: SyllableFields);
  readonly initial: string | null;
  readonly medial: string | null;
  readonly final: string | null;
  readonly tone: Tone | null;
  readonly erhua: boolean;
  spell(
    system?: ZhuyinName,
    options?: { tones?: "marks" | "none" | null },
  ): string;
  spell(
    system: WadeGilesName,
    options?: { tones?: "numbers" | "none" | null },
  ): string;
  spell(system: MarkedName, options?: { tones?: Tones | null }): string;
  spell(system: SystemName, options?: { tones?: "none" | null }): string;
  toZhuyin(): string;
  toPinyin(options?: { numbered?: boolean }): string;
  with(changes: SyllableFields): Syllable;
  toString(): string;
}

export interface SandhiToken {
  readonly text: string;
  readonly underlying: Syllable;
  readonly surface: Syllable;
  readonly changed: boolean;
}

export type Word = readonly [text: string, reading: string];

export type Phrase = readonly Word[];

export declare class TaiwanPhoneticsError extends Error {
  constructor(message: string, kind: ErrorKind);
  readonly name: "TaiwanPhoneticsError";
  readonly kind: ErrorKind;
}

export declare const VERSION: string;

export declare function convert(text: string, options: ConvertOptions): string;

export declare function toZhuyin(text: string): string;

export declare function toPinyin(
  text: string,
  options?: { numbered?: boolean },
): string;

export declare function syllables(
  text: string,
  options?: ReadOptions,
): Syllable[];

export declare function syllable(text: string, options?: ReadOptions): Syllable;

export declare function isValid(
  text: unknown,
  options?: { from?: SystemName | null },
): boolean;

export declare function sandhi(phrases: readonly Phrase[]): SandhiToken[];
