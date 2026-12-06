import { readFileSync, writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

export const SOURCE = new URL("../../data/syllables.json", import.meta.url);
export const TARGET = new URL("../tables.js", import.meta.url);

const PATTERN = /^([ㄅ-ㄙ])?([ㄧㄨㄩ])?([ㄚ-ㄦ])?$/u;
const SPELLED = ["pinyin", "tongyong", "wade_giles", "mps2"];
const MARKED = ["pinyin", "tongyong", "mps2"];
const ABSENT = "-";

function check(entry) {
  const match = PATTERN.exec(entry.zhuyin);
  const parts = match && [match[1] ?? null, match[2] ?? null, match[3] ?? null];
  if (
    !parts ||
    entry.zhuyin === "" ||
    parts.join(",") !== [entry.initial, entry.medial, entry.final].join(",")
  ) {
    throw new Error(`components of ${entry.zhuyin} do not match the zhuyin`);
  }
  for (const system of SPELLED) {
    const spelling = entry[system];
    if (
      spelling !== null &&
      (typeof spelling !== "string" || !/^[^\s-]+$/u.test(spelling))
    ) {
      throw new Error(
        `${system} spelling of ${entry.zhuyin} cannot be stored: ${spelling}`,
      );
    }
  }
  for (const system of MARKED) {
    const index = entry[`${system}_mark_index`];
    const spelled = entry[system] !== null;
    const markable = Number.isInteger(index) && index >= 0 && index < 10;
    if (
      spelled
        ? !(markable || (index === null && entry.neutral_only))
        : index !== undefined
    ) {
      throw new Error(
        `${system} mark index of ${entry.zhuyin} cannot be stored: ${index}`,
      );
    }
  }
}

const literal = (value) =>
  JSON.stringify(value).replace(
    /\p{M}/gu,
    (mark) =>
      `\\u${mark.codePointAt(0).toString(16).toUpperCase().padStart(4, "0")}`,
  );

export function render(data) {
  const { systems, syllables, pinyin_variants: variants } = data;
  syllables.forEach(check);
  const column = (key) =>
    syllables.map((entry) => entry[key] ?? ABSENT).join(" ");
  const marks = (system) =>
    syllables.map((entry) => entry[`${system}_mark_index`] ?? ABSENT).join("");
  const letters = (select) =>
    syllables
      .filter(select)
      .map((entry) => entry.zhuyin)
      .join(" ");
  return [
    `export const systems = ${literal(systems)};`,
    `export const zhuyin = ${literal(column("zhuyin"))};`,
    "export const spellings = {",
    ...SPELLED.map((system) => `  ${system}: ${literal(column(system))},`),
    "};",
    "export const markIndexes = {",
    ...MARKED.map((system) => `  ${system}: ${literal(marks(system))},`),
    "};",
    `export const absent = ${literal(ABSENT)};`,
    `export const neutralOnly = ${literal(letters((entry) => entry.neutral_only))};`,
    `export const withoutErhua = ${literal(letters((entry) => !entry.erhua))};`,
    `export const pinyinVariants = ${literal(variants)};`,
    "",
  ].join("\n");
}

export const generate = () => render(JSON.parse(readFileSync(SOURCE, "utf8")));

if (process.argv[1] === fileURLToPath(import.meta.url))
  writeFileSync(TARGET, generate());
