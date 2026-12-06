import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { generate, render, TARGET } from "../scripts/generate-tables.js";

test("tables.js is generated from the current data/syllables.json", () => {
  assert.equal(readFileSync(TARGET, "utf8"), generate(), "run npm run tables");
});

test("the generator refuses data it cannot store", () => {
  const data = () => ({
    systems: {},
    pinyin_variants: {},
    syllables: [
      {
        zhuyin: "ㄇㄚ",
        initial: "ㄇ",
        medial: null,
        final: "ㄚ",
        neutral_only: false,
        erhua: true,
        pinyin: "ma",
        pinyin_mark_index: 1,
        tongyong: "ma",
        tongyong_mark_index: 1,
        wade_giles: "ma",
        mps2: "ma",
        mps2_mark_index: 1,
      },
    ],
  });
  assert.match(render(data()), /zhuyin = "ㄇㄚ"/u);
  const wrongParts = data();
  wrongParts.syllables[0].initial = "ㄅ";
  assert.throws(() => render(wrongParts), /components/u);
  const spaced = data();
  spaced.syllables[0].wade_giles = "m a";
  assert.throws(() => render(spaced), /cannot be stored/u);
  const unmarked = data();
  delete unmarked.syllables[0].mps2_mark_index;
  assert.throws(() => render(unmarked), /mark index/u);
});
