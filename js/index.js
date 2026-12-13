import {
  absent,
  markIndexes,
  neutralOnly,
  pinyinVariants,
  spellings,
  systems,
  withoutErhua,
  zhuyin,
} from "./tables.js";

export const VERSION = "1.0.0";

export class TaiwanPhoneticsError extends Error {
  constructor(message, kind) {
    super(message);
    this.name = "TaiwanPhoneticsError";
    this.kind = kind;
  }
}

const fail = (kind, message) => {
  throw new TaiwanPhoneticsError(message, kind);
};

const show = (value) => {
  try {
    return JSON.stringify(value) ?? String(value);
  } catch {
    return typeof value;
  }
};

const expectString = (value) => {
  if (typeof value !== "string")
    fail(
      "not_a_string",
      `expected a string, got ${value === null ? "null" : typeof value}`,
    );
};

const options = (given, allowed) => {
  if (given === undefined || given === null) return {};
  if (typeof given !== "object" || Array.isArray(given))
    fail("invalid_option", `options must be an object, got ${show(given)}`);
  for (const key of Object.keys(given)) {
    if (!allowed.includes(key))
      fail(
        "invalid_option",
        `unknown option ${show(key)}; use ${allowed.join(", ")}`,
      );
  }
  return given;
};

const INVENTORY = zhuyin.split(" ");
const LETTERS = new Set(INVENTORY);
const NEUTRAL_ONLY = new Set(neutralOnly.split(" "));
const WITHOUT_ERHUA = new Set(withoutErhua.split(" "));
const PATTERN = /^([ㄅ-ㄙ])?([ㄧㄨㄩ])?([ㄚ-ㄦ])?$/u;
const NEUTRAL_MARK = systems.zhuyin.neutral_prefix;
const ERHUA = systems.zhuyin.erhua_suffix;
const ZHUYIN_TONES = { ˉ: 1, ˊ: 2, ˇ: 3, ˋ: 4 };
const NEUTRAL = 5;
const FIELDS = ["initial", "medial", "final", "tone", "erhua"];

const components = (letters) => {
  const match = PATTERN.exec(letters);
  return match && [match[1] ?? null, match[2] ?? null, match[3] ?? null];
};

const lettersOf = (initial, medial, final) => {
  const parts = [initial, medial, final];
  if (!parts.every((part) => part === null || typeof part === "string"))
    return undefined;
  const letters = parts.join("");
  const found = LETTERS.has(letters) && components(letters);
  return found && found.every((part, index) => part === parts[index])
    ? letters
    : undefined;
};

const toneless = (syllable) =>
  [syllable.initial, syllable.medial, syllable.final].join("");

export class Syllable {
  constructor(fields) {
    const {
      initial = null,
      medial = null,
      final = null,
      tone = 1,
      erhua = false,
    } = options(fields, FIELDS);
    const letters = lettersOf(initial, medial, final);
    if (letters === undefined) {
      const shown = [initial, medial, final].map((part) =>
        typeof part === "string" ? part : part === null ? "" : show(part),
      );
      fail(
        "not_in_inventory",
        `not a syllable of the inventory: ${shown.join("")}`,
      );
    }
    if (tone !== null && !(Number.isInteger(tone) && tone >= 1 && tone <= 5)) {
      fail(
        "invalid_option",
        `tone must be an integer from 1 to 5 or null, got ${show(tone)}`,
      );
    }
    if (tone !== null && tone !== NEUTRAL && NEUTRAL_ONLY.has(letters))
      fail("not_in_inventory", `${letters} carries only the neutral tone`);
    if (typeof erhua !== "boolean")
      fail("invalid_option", `erhua must be true or false, got ${show(erhua)}`);
    if (erhua && WITHOUT_ERHUA.has(letters))
      fail("not_in_inventory", `${letters} takes no erhua suffix`);
    this.initial = initial;
    this.medial = medial;
    this.final = final;
    this.tone = tone;
    this.erhua = erhua;
    Object.freeze(this);
  }

  spell(system = "zhuyin", settings) {
    return spell(this, resolve(system), options(settings, ["tones"]).tones);
  }

  toZhuyin() {
    return this.spell("zhuyin");
  }

  toPinyin(settings) {
    return this.spell("pinyin", {
      tones: options(settings, ["numbered"]).numbered ? "numbers" : "marks",
    });
  }

  with(changes) {
    const { initial, medial, final, tone, erhua } = this;
    return new Syllable({
      initial,
      medial,
      final,
      tone,
      erhua,
      ...options(changes, FIELDS),
    });
  }

  toString() {
    return this.toZhuyin();
  }
}

const TONE_MARKS = new Map([
  ["\u0304", 1],
  ["\u0301", 2],
  ["\u030C", 3],
  ["\u0300", 4],
]);
const TONE_MARK = /[\u0304\u0301\u030C\u0300]/u;
const MODIFIERS = { "\u0308": { u: "ü" }, "\u0302": { e: "ê" } };
const DIGITS = {
  0: 5,
  1: 1,
  2: 2,
  3: 3,
  4: 4,
  5: 5,
  "⁰": 5,
  "¹": 1,
  "²": 2,
  "³": 3,
  "⁴": 4,
  "⁵": 5,
};
const DIGIT = /[0-9⁰¹²³⁴⁵]/u;
const APOSTROPHES = "'’ʼ`‘";
const VOWEL_START = /^[aeêo]/u;
const TONE_OPTIONS = ["marks", "numbers", "none"];
const DIACRITICS = /[\u0302\u0308]/gu;

const columnOf = (values) =>
  new Map(
    INVENTORY.flatMap((letters, index) =>
      values[index] === absent || values[index] === undefined
        ? []
        : [[letters, values[index]]],
    ),
  );

const less = (left, right) => {
  for (let index = 0; index < left.length; index += 1) {
    if (left[index] !== right[index]) return left[index] < right[index];
  }
  return false;
};

class Scheme {
  constructor(name, label, rules = {}) {
    const notation = systems[name];
    this.label = label;
    this.spellings = columnOf(spellings[name].split(" "));
    this.markIndexes = columnOf(
      [...(markIndexes[name] ?? "")].map((index) =>
        index === absent ? absent : Number(index),
      ),
    );
    this.marked = notation.marked_tones;
    this.markCharacters = notation.mark_characters;
    this.unmarked = notation.unmarked_tone;
    this.suffix = notation.neutral_suffix;
    this.erhua = notation.erhua_suffix;
    this.defaultTones = this.marked.length === 0 ? "numbers" : "marks";
    this.markable = rules.markable ?? /[aeêiouü]/u;
    this.replacements = rules.replacements ?? [];
    this.apostropheLetter = rules.apostropheLetter ?? false;
    this.numberedUnmarked = rules.numberedUnmarked ?? null;
    this.index(rules.aliases ?? [], rules.plain ?? false);
  }

  index(aliases, plain) {
    const tokens = new Map();
    const ambiguous = new Map();
    const add = (spelling, entry) => {
      const known = tokens.get(spelling);
      if (
        known &&
        (known.letters !== entry.letters ||
          known.erhua !== entry.erhua ||
          known.variant !== entry.variant)
      ) {
        ambiguous.set(spelling, [
          ...(ambiguous.get(spelling) ?? [known]),
          entry,
        ]);
      } else {
        tokens.set(spelling, entry);
      }
    };
    for (const [letters, spelling] of this.spellings) {
      add(spelling, { letters, erhua: false, variant: false });
      if (this.erhua && !WITHOUT_ERHUA.has(letters))
        add(spelling + this.erhua, { letters, erhua: true, variant: true });
    }
    for (const [spelling, letters] of aliases) {
      if (!tokens.has(spelling))
        tokens.set(spelling, { letters, erhua: false, variant: true });
    }
    if (plain) {
      const bare = new Map();
      for (const [letters, spelling] of this.spellings) {
        const stripped = spelling
          .normalize("NFD")
          .replace(DIACRITICS, "")
          .normalize("NFC");
        if (stripped !== spelling)
          bare.set(stripped, [...(bare.get(stripped) ?? []), letters]);
      }
      for (const [spelling, readings] of bare) {
        if (tokens.has(spelling) || ambiguous.has(spelling)) continue;
        const entries = [...new Set(readings)].map((letters) => ({
          letters,
          erhua: false,
          variant: true,
        }));
        if (entries.length === 1) tokens.set(spelling, entries[0]);
        else ambiguous.set(spelling, entries);
      }
    }
    this.tokens = tokens;
    this.ambiguous = ambiguous;
    this.longest = Math.max(...[...tokens.keys()].map((token) => token.length));
  }

  spell(syllable, tones) {
    tones ??= this.defaultTones;
    if (!TONE_OPTIONS.includes(tones))
      fail(
        "invalid_option",
        `tones must be one of ${TONE_OPTIONS.join(", ")}, got ${show(tones)}`,
      );
    const letters = toneless(syllable);
    let spelling =
      this.spellings.get(letters) ??
      fail("no_spelling", `${letters} has no spelling in ${this.label}`);
    if (syllable.erhua) {
      if (!this.erhua)
        fail("no_spelling", `${this.label} has no erhua spelling`);
      spelling += this.erhua;
    }
    const { tone } = syllable;
    if (tones === "none" || tone === null) return spelling;
    if (tones === "numbers") return `${spelling}${tone}`;
    if (this.marked.length === 0)
      fail(
        "invalid_option",
        `${this.label} writes tones as numbers, not marks`,
      );
    if (tone === NEUTRAL && this.suffix) return spelling + this.suffix;
    if (!this.marked.includes(tone)) return spelling;
    const at = this.markIndexes.get(letters) + 1;
    return (
      spelling.slice(0, at) +
      this.markCharacters[tone] +
      spelling.slice(at)
    ).normalize("NFC");
  }

  mode(words) {
    const marks = words.some((word) => this.marks(word));
    const numbers = words.some((word) => DIGIT.test(word));
    if (marks && numbers)
      fail(
        "mixed_tone_notation",
        "tone marks and tone digits mixed in one text",
      );
    return numbers ? "numbers" : marks ? "marks" : "plain";
  }

  syllables(word, mode, unmarked) {
    const found = [];
    for (const { letters, ending } of this.groups(
      this.read(this.normalize(word), word),
    )) {
      const last = found.at(-1);
      if (
        this.erhua &&
        ending === null &&
        last &&
        !last.erhua &&
        letters.map((item) => item.letter).join("") === this.erhua
      ) {
        found[found.length - 1] = last.with({ erhua: true });
      } else {
        found.push(...this.group(letters, ending, mode, unmarked, word));
      }
    }
    return found;
  }

  marks(word) {
    const text = this.normalize(word);
    return (
      TONE_MARK.test(text) ||
      (this.suffix !== null && text.includes(this.suffix))
    );
  }

  normalize(word) {
    const folded = word
      .normalize("NFD")
      .toLowerCase()
      .replace(/[ɑɡ]/gu, (letter) => (letter === "ɑ" ? "a" : "g"));
    return this.replacements.reduce(
      (text, [from, to]) => text.replaceAll(from, to),
      folded,
    );
  }

  read(text, word) {
    const items = [];
    for (const char of text) {
      const last = items.at(-1);
      const apostrophe = APOSTROPHES.includes(char);
      if (/^[a-z]$/u.test(char) || (this.apostropheLetter && apostrophe)) {
        items.push({
          type: "letter",
          letter: apostrophe ? "'" : char,
          tone: null,
        });
      } else if (apostrophe) {
        items.push({ type: "split" });
      } else if (TONE_MARKS.has(char)) {
        if (!(
          last?.type === "letter" &&
          this.markable.test(last.letter) &&
          last.tone === null
        )) {
          fail("malformed", `stray tone mark in ${show(word)}`);
        }
        last.tone = TONE_MARKS.get(char);
      } else if (last?.type === "letter" && MODIFIERS[char]?.[last.letter]) {
        last.letter = MODIFIERS[char][last.letter];
      } else if (Object.hasOwn(DIGITS, char)) {
        items.push({ type: "ending", tone: DIGITS[char] });
      } else if (char === this.suffix) {
        items.push({ type: "ending", tone: NEUTRAL });
      } else {
        fail(
          "malformed",
          `unexpected ${show(char.normalize("NFC"))} in ${this.label} ${show(word)}`,
        );
      }
    }
    return items;
  }

  groups(items) {
    const groups = [{ letters: [], ending: null }];
    for (const item of items) {
      if (item.type === "letter") {
        groups.at(-1).letters.push(item);
      } else if (item.type === "split") {
        groups.push({ letters: [], ending: null });
      } else {
        if (groups.at(-1).letters.length === 0)
          fail("malformed", "a tone digit or mark without a syllable");
        groups.at(-1).ending = item.tone;
        groups.push({ letters: [], ending: null });
      }
    }
    return groups.filter((group) => group.letters.length > 0);
  }

  group(letters, ending, mode, unmarked, word) {
    const plain = letters.map((item) => item.letter).join("");
    const marked = letters.map((item) => (item.tone === null ? 0 : 1));
    const tokens =
      this.tokens.has(plain) && marked.reduce((sum, mark) => sum + mark, 0) < 2
        ? [plain]
        : this.segment(plain, marked, word, this.digits(mode, unmarked));
    let offset = 0;
    return tokens.map((token, position) => {
      let tone =
        letters
          .slice(offset, offset + token.length)
          .find((item) => item.tone !== null)?.tone ?? null;
      offset += token.length;
      if (position === tokens.length - 1 && ending !== null) {
        if (tone !== null)
          fail("malformed", `two tones on ${show(token)} in ${show(word)}`);
        tone = ending;
      }
      return this.build(
        token,
        tone ?? this.unmarkedTone(mode, unmarked, token, word),
        word,
      );
    });
  }

  unmarkedTone(mode, unmarked, token, word) {
    if (unmarked === "toneless") return null;
    if (unmarked === "notation" || mode === "marks") return this.unmarked;
    if (mode === "plain") return null;
    if (this.numberedUnmarked !== null) return this.numberedUnmarked;
    return fail(
      "missing_tone_digit",
      `every syllable needs a tone digit in ${show(word)}, ${show(token)} has none`,
    );
  }

  digits(mode, unmarked) {
    return (
      mode === "numbers" &&
      (unmarked === undefined || unmarked === null) &&
      this.numberedUnmarked === null
    );
  }

  segment(plain, marked, word, digits) {
    const best = new Array(plain.length + 1).fill(null);
    best[0] = { score: [0, 0, 0, 0], start: null };
    for (let start = 0; start < plain.length; start += 1) {
      const base = best[start];
      if (!base) continue;
      for (
        let length = Math.min(this.longest, plain.length - start);
        length >= 1;
        length -= 1
      ) {
        const token = plain.slice(start, start + length);
        const marks = marked
          .slice(start, start + length)
          .reduce((sum, mark) => sum + mark, 0);
        if (marks >= 2 || !this.segmentable(token)) continue;
        const orphan = start > 0 && VOWEL_START.test(token);
        if (orphan && digits) continue;
        const entry = this.tokens.get(token);
        const cost = [
          orphan ? 1 : 0,
          entry?.erhua ? 1 : 0,
          entry?.variant ? 1 : 0,
          1,
        ];
        const score = base.score.map((value, index) => value + cost[index]);
        const stop = start + length;
        if (!best[stop] || less(score, best[stop].score))
          best[stop] = { score, start };
      }
    }
    if (!best[plain.length])
      fail(
        "malformed",
        `cannot divide ${show(plain)} into ${this.label} syllables in ${show(word)}`,
      );
    const tokens = [];
    for (let stop = plain.length; stop > 0; stop = best[stop].start)
      tokens.push(plain.slice(best[stop].start, stop));
    return tokens.reverse();
  }

  segmentable(token) {
    const entry = this.tokens.get(token) ?? this.ambiguous.get(token)?.[0];
    return entry !== undefined && !NEUTRAL_ONLY.has(entry.letters);
  }

  build(token, tone, word) {
    const choices = this.ambiguous.get(token);
    if (choices) {
      fail(
        "ambiguous",
        `${show(token)} in ${show(word)} is ambiguous in ${this.label}: ${choices.map((entry) => entry.letters).join(" or ")}`,
      );
    }
    const { letters, erhua } = this.tokens.get(token);
    const [initial, medial, final] = components(letters);
    return new Syllable({ initial, medial, final, tone, erhua });
  }
}

const SCHEMES = {
  pinyin: new Scheme("pinyin", "Hanyu Pinyin", {
    aliases: Object.entries(pinyinVariants),
    replacements: [
      ["u:", "u\u0308"],
      ["v", "u\u0308"],
      ["ŋ", "ng"],
      ["e^", "e\u0302"],
      ["z\u0302", "zh"],
      ["c\u0302", "ch"],
      ["s\u0302", "sh"],
      ["\u0306", "\u030C"],
    ],
  }),
  tongyong: new Scheme("tongyong", "Tongyong Pinyin", {
    replacements: [["\u0306", "\u030C"]],
  }),
  wade_giles: new Scheme("wade_giles", "Wade–Giles", {
    apostropheLetter: true,
    numberedUnmarked: 1,
    plain: true,
    aliases: [
      ["ko", "ㄍㄜ"],
      ["k'o", "ㄎㄜ"],
      ["ho", "ㄏㄜ"],
      ["yi", "ㄧ"],
    ],
    replacements: [
      ["u:", "u\u0308"],
      ["\u0306", ""],
    ],
  }),
  mps2: new Scheme("mps2", "MPS II", {
    markable: /[aeêioruz]/u,
    replacements: [["\u0306", "\u030C"]],
  }),
};

const NAMES = ["zhuyin", "pinyin", "tongyong", "wade_giles", "mps2"];
const CHINESE_NAMES = new Map([
  ["注音", "zhuyin"],
  ["漢語拼音", "pinyin"],
  ["拼音", "pinyin"],
  ["通用拼音", "tongyong"],
  ["威妥瑪", "wade_giles"],
  ["威妥瑪拼音", "wade_giles"],
  ["注音二式", "mps2"],
  ["國語注音符號第二式", "mps2"],
]);

const resolve = (name) => {
  if (NAMES.includes(name)) return name;
  return (
    CHINESE_NAMES.get(name) ??
    fail(
      "unknown_system",
      `unknown system ${show(name)}; use one of ${NAMES.join(", ")}`,
    )
  );
};

const checkTones = (system, tones) => {
  if (tones === undefined || tones === null) return;
  const allowed =
    system === "zhuyin"
      ? ["marks", "none"]
      : TONE_OPTIONS.filter(
          (option) => system !== "wade_giles" || option !== "marks",
        );
  if (!allowed.includes(tones))
    fail(
      "invalid_option",
      `tones for ${system} must be one of ${allowed.join(", ")}, got ${show(tones)}`,
    );
};

const spell = (syllable, system, tones) => {
  if (system !== "zhuyin") return SCHEMES[system].spell(syllable, tones);
  if (![undefined, null, "marks", "none"].includes(tones))
    fail(
      "invalid_option",
      "zhuyin writes tones as marks; tones must be marks or none",
    );
  const letters = toneless(syllable);
  const { tone } = syllable;
  const body =
    tones === "none" || tone === null
      ? letters
      : tone === NEUTRAL
        ? NEUTRAL_MARK + letters
        : letters + systems.zhuyin.tone_marks[tone];
  return syllable.erhua ? body + ERHUA : body;
};

const FOREIGN = /[ㄪㄫㄬㄮㄯㆠ-ㆿ]/u;
const LOOK_ALIKES = {
  "´": "ˊ",
  "`": "ˋ",
  "｀": "ˋ",
  "^": "ˇ",
  "·": "˙",
  "・": "˙",
  "•": "˙",
  "‧": "˙",
  一: "ㄧ",
  丨: "ㄧ",
  "︱": "ㄧ",
};
const LOOK_ALIKE = /[´`｀^·・•‧一丨︱]/gu;
const EMPTY_RIME_INITIALS = ["ㄓ", "ㄔ", "ㄕ", "ㄖ", "ㄗ", "ㄘ", "ㄙ"];

const attempt = (parts, tone, erhua) => {
  try {
    const [initial, medial, final] = parts;
    return new Syllable({ initial, medial, final, tone, erhua });
  } catch (error) {
    if (error instanceof TaiwanPhoneticsError) return null;
    throw error;
  }
};

const fromZhuyin = (text) => {
  let neutral = text.startsWith(NEUTRAL_MARK);
  let rest = neutral ? text.slice(1) : text;
  if (rest.endsWith(NEUTRAL_MARK)) {
    if (neutral) fail("malformed", `two neutral tone marks in ${show(text)}`);
    neutral = true;
    rest = rest.slice(0, -1);
  }
  const erhua = rest.length > 1 && rest.endsWith(ERHUA);
  if (erhua) rest = rest.slice(0, -1);
  const tone = ZHUYIN_TONES[rest.at(-1)] ?? null;
  if (tone) rest = rest.slice(0, -1);
  if (tone && neutral)
    fail("malformed", `neutral and full tone marked in ${show(text)}`);
  const parts = components(rest);
  if (!parts || rest === "")
    fail("malformed", `malformed zhuyin syllable ${show(text)}`);
  const [initial, medial, final] = parts;
  return new Syllable({
    initial,
    medial,
    final,
    tone: neutral ? NEUTRAL : (tone ?? 1),
    erhua,
  });
};

const endings = (text, at, lead) => {
  const tone = lead ? null : (ZHUYIN_TONES[text[at]] ?? null);
  const afterTone = tone ? at + 1 : at;
  const found = [[lead ? NEUTRAL : tone, false, afterTone]];
  if (text[afterTone] === ERHUA)
    found.push([lead ? NEUTRAL : tone, true, afterTone + 1]);
  if (lead) return found;
  const trailing = found.filter(
    ([own, , stop]) =>
      own === null && text[stop] === NEUTRAL_MARK && stop + 1 === text.length,
  );
  return [
    ...found,
    ...trailing.map(([, erhua, stop]) => [NEUTRAL, erhua, stop + 1]),
  ];
};

const candidates = (text, start, unmarked) => {
  const lead = text[start] === NEUTRAL_MARK;
  const from = lead ? start + 1 : start;
  const found = [];
  for (let length = 3; length >= 1; length -= 1) {
    const piece = text.slice(from, from + length);
    if (piece.length !== length || !LETTERS.has(piece)) continue;
    for (const [tone, erhua, stop] of endings(text, from + length, lead)) {
      const syllable = attempt(
        components(piece),
        tone ?? (unmarked ? null : 1),
        erhua,
      );
      if (syllable) found.push([syllable, stop]);
    }
  }
  return found.sort((left, right) => right[1] - left[1]);
};

const divide = (text, unmarked) => {
  const reached = new Array(text.length + 1).fill(false);
  reached[0] = true;
  const options = [];
  for (let start = 0; start < text.length; start += 1) {
    if (!reached[start]) continue;
    options[start] = candidates(text, start, unmarked);
    for (const [, stop] of options[start]) reached[stop] = true;
  }
  const choices = new Array(text.length).fill(null);
  for (let start = text.length - 1; start >= 0; start -= 1) {
    choices[start] =
      options[start]?.find(
        ([, stop]) => stop === text.length || choices[stop] !== null,
      ) ?? null;
  }
  const found = [];
  for (let start = 0; start < text.length;) {
    if (choices[start] === null) return null;
    const [syllable, stop] = choices[start];
    found.push(syllable);
    start = stop;
  }
  return found;
};

const readZhuyin = (word, unmarked) => {
  const foreign = FOREIGN.exec(word);
  if (foreign)
    fail(
      "foreign_bopomofo",
      `${foreign[0]} in ${show(word)} is a Bopomofo letter for a language other than Mandarin`,
    );
  const text = word
    .replace(LOOK_ALIKE, (char) => LOOK_ALIKES[char])
    .replace(/(.?)ㄭ/gu, (_, initial) => {
      if (!EMPTY_RIME_INITIALS.includes(initial))
        fail(
          "malformed",
          `ㄭ follows only ${EMPTY_RIME_INITIALS.join("")}, in ${show(word)}`,
        );
      return initial;
    });
  const found = divide(text, unmarked === "toneless");
  if (found) return found;
  fromZhuyin(text);
  return fail("malformed", `cannot divide ${show(word)} into zhuyin syllables`);
};

const ZHUYIN_CORE = "\u3105-\u312F\u31A0-\u31BF\u02C9\u02CA\u02C7\u02CB\u02D9";
const ZHUYIN_CHAR = `[${ZHUYIN_CORE}\u00B4\`\uFF40^\u00B7\u30FB\u2022\u2027\u4E00\u4E28\uFE31]`;
const LATIN_CHAR = `(?:(?![\\p{Script=Han}${ZHUYIN_CORE}])[\\p{L}\\p{M}0-9\u2070\u00B9\u00B2\u00B3\u2074\u2075\u02DA])`;
const TOKEN = new RegExp(
  `(${ZHUYIN_CHAR}*[${ZHUYIN_CORE}]${ZHUYIN_CHAR}*)` +
    `|(${LATIN_CHAR}(?:${LATIN_CHAR}|[${APOSTROPHES}](?=${LATIN_CHAR})|(?<=[uU]):|(?<=[eE])\\^)*)` +
    "|([^])",
  "gu",
);
const FULL_WIDTH = /[０-９Ａ-Ｚａ-ｚ＇]/gu;
const NUMBER = /^[0-9⁰¹²³⁴⁵]+$/u;
const HAN = /\p{Script=Han}/u;
const LONE_SURROGATE =
  /[\uD800-\uDBFF](?![\uDC00-\uDFFF])|(?<![\uD800-\uDBFF])[\uDC00-\uDFFF]/;

const expectUnicode = (text) => {
  if (LONE_SURROGATE.test(text))
    fail("invalid_encoding", "text is not valid Unicode");
};

const tokenize = (text) => {
  expectString(text);
  expectUnicode(text);
  const folded = text.replace(FULL_WIDTH, (char) =>
    String.fromCharCode(char.charCodeAt(0) - 0xfee0),
  );
  const list = [];
  for (const [, zhuyinWord, latinWord, other] of folded.matchAll(TOKEN)) {
    if (zhuyinWord !== undefined) {
      list.push({ text: zhuyinWord, zhuyin: true });
    } else if (latinWord !== undefined && !NUMBER.test(latinWord)) {
      list.push({ text: latinWord, zhuyin: false });
    } else if (latinWord !== undefined) {
      if (list.at(-1)?.zhuyin)
        fail(
          "tone_digits_after_zhuyin",
          `tone digits after zhuyin are not a zhuyin notation: ${latinWord}`,
        );
      list.push(latinWord);
    } else {
      if (HAN.test(other))
        fail(
          "han_character",
          `${other} is a Han character; convert readings, not characters`,
        );
      list.push(other);
    }
  }
  return list;
};

const source = (from, unmarked) => {
  if (![undefined, null, "toneless", "notation"].includes(unmarked)) {
    fail(
      "invalid_option",
      `unmarked must be toneless, notation or absent, got ${show(unmarked)}`,
    );
  }
  return from === undefined || from === null ? null : resolve(from);
};

const read = (text, from, unmarked) => {
  const system = source(from, unmarked);
  const tokens = tokenize(text);
  const latin =
    system === null
      ? SCHEMES.pinyin
      : system === "zhuyin"
        ? null
        : SCHEMES[system];
  const words = tokens.filter((token) => typeof token !== "string");
  const wrong =
    system !== null &&
    words.find((word) => word.zhuyin !== (system === "zhuyin"));
  if (wrong)
    fail(
      "wrong_script",
      `${show(wrong.text)} is not ${latin ? latin.label : "zhuyin"}`,
    );
  const mode = latin?.mode(
    words.filter((word) => !word.zhuyin).map((word) => word.text),
  );
  return tokens.map((token) => {
    if (typeof token === "string") return token;
    return token.zhuyin
      ? readZhuyin(token.text, unmarked)
      : latin.syllables(token.text, mode, unmarked);
  });
};

export function convert(text, conversion) {
  const { to, from, tones, unmarked } = options(conversion, [
    "to",
    "from",
    "tones",
    "unmarked",
  ]);
  const system = resolve(to);
  checkTones(system, tones);
  let output = "";
  let previousWord = false;
  for (const item of read(text, from, unmarked)) {
    const word = Array.isArray(item);
    if (word && previousWord) output += " ";
    output += word
      ? item.map((syllable) => spell(syllable, system, tones)).join(" ")
      : item;
    previousWord = word;
  }
  return output;
}

export function toZhuyin(text) {
  return convert(text, { to: "zhuyin" });
}

export function toPinyin(text, settings) {
  return convert(text, {
    to: "pinyin",
    tones: options(settings, ["numbered"]).numbered ? "numbers" : "marks",
  });
}

export function syllables(text, reading) {
  const { from, unmarked } = options(reading, ["from", "unmarked"]);
  return read(text, from, unmarked).filter(Array.isArray).flat();
}

export function syllable(text, reading) {
  const { from, unmarked } = options(reading, ["from", "unmarked"]);
  source(from, unmarked);
  expectString(text);
  expectUnicode(text);
  if (/\p{White_Space}/u.test(text))
    fail("malformed", `expected one syllable, got ${show(text)}`);
  const items = read(text, from, unmarked);
  const found = items.filter(Array.isArray).flat();
  if (found.length === 1 && items.length === 1) return found[0];
  return fail(
    "malformed",
    `expected one syllable in ${show(text)}, found ${found.length}`,
  );
}

export function isValid(text, reading) {
  const { from } = options(reading, ["from"]);
  source(from);
  try {
    syllable(text, { from });
    return true;
  } catch (error) {
    if (error instanceof TaiwanPhoneticsError) return false;
    throw error;
  }
}

const YI = "一";
const BU = "不";
const ORDINAL = "第";
const COUNTING = [..."〇零一二三四五六七八九十"];
const MONTH = "月";
const DATE_DAYS = ["日", "號"];
const NEUTRAL_UNDERLYING = new Map([["個", 4]]);
const ERHUA_CHARACTER = "兒";

const align = (text, reading) => {
  const characters = Array.from(text);
  const pieces = syllables(reading).map((found) => {
    if (found.tone === null)
      fail(
        "toneless_sandhi",
        `${show(reading)} has a syllable without a tone; sandhi needs tones`,
      );
    let character =
      characters.shift() ??
      fail(
        "sandhi_shape",
        `${show(reading)} has more syllables than ${show(text)}`,
      );
    if (found.erhua && characters[0] === ERHUA_CHARACTER)
      character += characters.shift();
    return [character, found];
  });
  if (characters.length > 0)
    fail(
      "sandhi_shape",
      `${show(text)} has more characters than ${show(reading)}`,
    );
  return pieces;
};

const layout = (phrases) => {
  if (!Array.isArray(phrases))
    fail("sandhi_shape", "phrases must be an array of phrases");
  const units = [];
  let word = -1;
  phrases.forEach((phrase, phraseIndex) => {
    if (!Array.isArray(phrase))
      fail(
        "sandhi_shape",
        "a phrase must be an array of [text, reading] words",
      );
    for (const entry of phrase) {
      word += 1;
      if (!(Array.isArray(entry) && entry.length === 2))
        fail(
          "sandhi_shape",
          `a word must be a [text, reading] pair, got ${show(entry)}`,
        );
      if (!entry.every((part) => typeof part === "string"))
        fail(
          "not_a_string",
          `a word must be a pair of strings, got ${show(entry)}`,
        );
      const pieces = align(entry[0], entry[1]);
      for (const [text, found] of pieces)
        units.push({
          text,
          syllable: found,
          phrase: phraseIndex,
          word,
          size: pieces.length,
        });
    }
  });
  return units;
};

const samePhrase = (units, index) =>
  units[index + 1] !== undefined &&
  units[index + 1].phrase === units[index].phrase;
const sameWord = (units, index) =>
  units[index + 1] !== undefined && units[index + 1].word === units[index].word;
const wordEnd = (units, index) =>
  units[index].size > 1 && !sameWord(units, index);

const shifted = (own, following) => {
  if (following === 4) return 2;
  if (following === NEUTRAL && (own === 2 || own === 4)) return own;
  return 4;
};

const followingTone = (units, base, index) => {
  if (!samePhrase(units, index)) return null;
  const tone = base[index + 1];
  return tone === NEUTRAL
    ? (NEUTRAL_UNDERLYING.get(units[index + 1].text) ?? tone)
    : tone;
};

const plainYi = (units, index) => {
  const before =
    index === 0 || !samePhrase(units, index - 1)
      ? null
      : Array.from(units[index - 1].text).at(-1);
  const after = Array.from(units[index + 1].text)[0];
  const counted =
    before === ORDINAL || COUNTING.includes(before) || COUNTING.includes(after);
  const dated =
    after === MONTH || (before === MONTH && DATE_DAYS.includes(after));
  return counted || dated || wordEnd(units, index);
};

const yiBu = (units, base, tones) => {
  units.forEach((unit, index) => {
    if (base[index] === NEUTRAL) return;
    const following = followingTone(units, base, index);
    if (unit.text === YI)
      tones[index] =
        following === null || plainYi(units, index)
          ? 1
          : shifted(base[index], following);
    else if (unit.text === BU) tones[index] = shifted(base[index], following);
  });
};

const thirdTone = (units, base, tones) => {
  const third = (index) =>
    base[index] === 3 && units[index].text !== YI && units[index].text !== BU;
  for (let index = 0; index < units.length - 1; index += 1) {
    if (sameWord(units, index) && third(index) && third(index + 1))
      tones[index] = 2;
  }
  for (let index = units.length - 2; index >= 0; index -= 1) {
    if (sameWord(units, index) || !samePhrase(units, index)) continue;
    if (third(index) && tones[index + 1] === 3) tones[index] = 2;
  }
};

export function sandhi(phrases) {
  const units = layout(phrases);
  const base = units.map((unit) => unit.syllable.tone);
  const tones = [...base];
  yiBu(units, base, tones);
  thirdTone(units, base, tones);
  return units.map((unit, index) =>
    Object.freeze({
      text: unit.text,
      underlying: unit.syllable,
      surface: unit.syllable.with({ tone: tones[index] }),
      changed: tones[index] !== unit.syllable.tone,
    }),
  );
}
