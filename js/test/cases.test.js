import assert from "node:assert/strict";
import { readdirSync, readFileSync } from "node:fs";
import { test } from "node:test";
import {
  convert,
  isValid,
  sandhi,
  syllable,
  syllables,
  TaiwanPhoneticsError,
} from "../index.js";

const directory = new URL("../../data/cases/", import.meta.url);

const outcome = (run) => {
  try {
    return { expected: run() };
  } catch (error) {
    if (error instanceof TaiwanPhoneticsError) return { error: error.kind };
    throw error;
  }
};

const FUNCTIONS = {
  syllable: (input, options) => syllable(input, options).toZhuyin(),
  syllables: (input, options) => syllables(input, options).map(String),
  "valid?": (input, options) => isValid(input, options),
  sandhi: (input) =>
    sandhi(input).map((token) => [
      token.text,
      token.underlying.tone,
      token.surface.tone,
    ]),
};

const result = (entry) => {
  if ("function" in entry)
    return outcome(() => FUNCTIONS[entry.function](entry.input, entry.options));
  if ("phrases" in entry) {
    return outcome(() => {
      const tokens = sandhi(entry.phrases);
      return {
        text: tokens.map((token) => token.text),
        underlying: tokens.map((token) => token.underlying.tone),
        surface: tokens.map((token) => token.surface.tone),
      };
    });
  }
  return outcome(() =>
    convert(entry.input, { to: entry.to, from: entry.from, ...entry.options }),
  );
};

const files = readdirSync(directory)
  .filter((name) => name.endsWith(".json"))
  .sort();

test("finds the shared cases", () => {
  assert.deepEqual(files, [
    "arguments.json",
    "canonical.json",
    "pinyin_input.json",
    "rejections.json",
    "sandhi.json",
    "systems.json",
    "text.json",
    "zhuyin_input.json",
  ]);
});

for (const name of files) {
  test(`passes every case in ${name}`, (context) => {
    const entries = JSON.parse(readFileSync(new URL(name, directory), "utf8"));
    assert.ok(entries.length > 0, `${name} holds no cases`);
    const failures = entries.flatMap((entry) => {
      const wanted =
        "error" in entry
          ? { error: entry.error }
          : { expected: entry.expected };
      const got = result(entry);
      return JSON.stringify(got) === JSON.stringify(wanted)
        ? []
        : [{ entry, got }];
    });
    context.diagnostic(
      `${entries.length - failures.length}/${entries.length} cases passed`,
    );
    assert.deepEqual(failures, []);
  });
}
