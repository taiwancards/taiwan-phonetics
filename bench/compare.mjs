import { readFileSync } from "node:fs";
import { createRequire } from "node:module";
import { join } from "node:path";
import { pathToFileURL } from "node:url";
import * as ours from "../js/index.js";

const prefix = process.argv[2];
const tools = {};
const functions = {};

function describe(name, manifest, runtime) {
  const data = JSON.parse(readFileSync(manifest, "utf8"));
  tools[name] = { version: data.version, license: data.license, runtime };
}

const node = `Node ${process.versions.node}`;
describe(
  "taiwan-phonetics",
  new URL("../js/package.json", import.meta.url),
  node,
);
functions["taiwan-phonetics"] = {
  z2p: ours.toPinyin,
  p2z: (text) => ours.convert(text, { to: "zhuyin", unmarked: "notation" }),
};

if (prefix) {
  const require = createRequire(join(prefix, "/"));
  const load = async (name) =>
    import(pathToFileURL(require.resolve(name)).href);
  const manifest = (name) => join(prefix, "node_modules", name, "package.json");

  const fromPinyin = await load("pinyin-to-zhuyin");
  describe("pinyin-to-zhuyin", manifest("pinyin-to-zhuyin"), node);
  functions["pinyin-to-zhuyin"] = {
    z2p: (text) => fromPinyin.z2p(text, { nlUmlautU: "preserveUmlaut" }),
    p2z: (text) => fromPinyin.p2z(text, { inputHasToneMarks: true }),
  };

  const pinyinZhuyin = require("pinyin-zhuyin");
  describe("pinyin-zhuyin", manifest("pinyin-zhuyin"), node);
  functions["pinyin-zhuyin"] = { p2z: pinyinZhuyin.pinyinToZhuyin };

  const zhuyin = require("zhuyin");
  describe("zhuyin", manifest("zhuyin"), node);
  functions.zhuyin = {
    z2p: (text) => zhuyin.toPinyin(text).join(" "),
    p2z: (text) => zhuyin.fromPinyin(text).join(" "),
  };
}

function once(fn, inputs) {
  return inputs.map((text) => {
    try {
      return fn(text);
    } catch {
      return null;
    }
  });
}

function median(values) {
  const sorted = [...values].sort((a, b) => a - b);
  const middle = Math.floor(sorted.length / 2);
  return sorted.length % 2
    ? sorted[middle]
    : (sorted[middle - 1] + sorted[middle]) / 2;
}

const { repeats, jobs } = JSON.parse(readFileSync(0, "utf8"));
const results = [];
for (const { tool, direction, inputs } of jobs) {
  const fn = functions[tool]?.[direction.replace(/^e/, "")];
  if (!fn) continue;
  const outputs = once(fn, inputs);
  const timings = [];
  for (let run = 0; run < repeats; run += 1) {
    const start = process.hrtime.bigint();
    once(fn, inputs);
    timings.push(Number(process.hrtime.bigint() - start) / 1e9);
  }
  results.push({ tool, direction, outputs, seconds: median(timings) });
}

process.stdout.write(JSON.stringify({ tools, results }));
