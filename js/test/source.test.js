import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";

const INVISIBLE = /[\p{M}\p{Cf}\p{Zl}\p{Zp}]|(?! )\p{Zs}/u;

for (const name of [
  "index.js",
  "tables.js",
  "index.d.ts",
  "scripts/generate-tables.js",
]) {
  test(`${name} writes combining and invisible characters as \\u escapes`, () => {
    const found = readFileSync(new URL(`../${name}`, import.meta.url), "utf8")
      .split("\n")
      .flatMap((line, index) => {
        const match = INVISIBLE.exec(line);
        return match
          ? [
              `line ${index + 1}: U+${match[0].codePointAt(0).toString(16).toUpperCase().padStart(4, "0")}`,
            ]
          : [];
      });
    assert.deepEqual(found, []);
  });
}
