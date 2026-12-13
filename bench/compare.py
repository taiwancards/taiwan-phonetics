import argparse
import contextlib
import importlib
import importlib.metadata
import json
import os
import platform
import shutil
import statistics
import subprocess
import sys
import time
import tomllib
import unicodedata
from collections.abc import Callable
from dataclasses import dataclass, field
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
INDEX = ROOT / "spec" / "fixtures" / "cns11643_voice.txt"
HEADER = "bopomofo\t漢拼"
TONE_MARKS = {1: "̄", 2: "́", 3: "̌", 4: "̀"}
MARK_TONES = {mark: tone for tone, mark in TONE_MARKS.items()}
ZHUYIN_TONES = {"ˉ": 1, "ˊ": 2, "ˇ": 3, "ˋ": 4, "`": 4, "˙": 5}
DIRECTIONS = ("z2p", "p2z", "ez2p", "ep2z")


@dataclass(frozen=True)
class Case:
    zhuyin: str
    pinyin: str
    tone: int


@dataclass
class Tool:
    name: str
    runner: str
    directions: tuple[str, ...]
    zhuyin_input: str = "taiwan"
    version: str = "-"
    license: str = "-"
    outputs: dict[str, list[str | None]] = field(default_factory=dict)
    seconds: dict[str, float] = field(default_factory=dict)


def mark(body: str, tone: int) -> str:
    if tone == 5:
        return body
    if "a" in body:
        index = body.index("a")
    elif "e" in body or "ê" in body:
        index = max(body.find("e"), body.find("ê"))
    elif "ou" in body:
        index = body.index("o")
    else:
        index = max(i for i, letter in enumerate(body) if letter in "iouü")
    marked = body[: index + 1] + TONE_MARKS[tone] + body[index + 1 :]
    return unicodedata.normalize("NFC", marked)


def read_index() -> list[Case]:
    lines = INDEX.read_text(encoding="utf-8").splitlines()
    start = lines.index(HEADER) + 2
    cases = []
    for line in lines[start:]:
        if not line:
            continue
        zhuyin, name = line.split("\t")
        tone = int(name[-1]) if name[-1] in "2345" else 1
        body = name.rstrip("2345").replace("eh", "ê").replace("v", "ü")
        cases.append(Case(zhuyin, mark(body, tone), tone))
    return cases


def erhua(cases: list[Case]) -> list[Case]:
    return [
        Case(case.zhuyin + "ㄦ", case.pinyin + "r", case.tone)
        for case in cases
        if case.zhuyin.strip("ˊˇˋ˙") not in ("ㄦ", "ㄜ", "ㄑ")
    ]


def zhuyin_for(tool: Tool, zhuyin: str) -> str:
    if tool.zhuyin_input == "taiwan":
        return zhuyin
    moved = zhuyin[1:] + "˙" if zhuyin.startswith("˙") else zhuyin
    if tool.zhuyin_input == "backtick":
        moved = moved.replace("ˋ", "`")
    return moved


def is_bopomofo(char: str) -> bool:
    return 0x3105 <= ord(char) <= 0x312F


def read_zhuyin(text: str) -> tuple[str, int] | None:
    text = text.strip()
    if not any(is_bopomofo(char) for char in text):
        return None
    tone = 1
    for char in text:
        tone = ZHUYIN_TONES.get(char, tone)
    letters = "".join(
        char for char in text if char not in ZHUYIN_TONES and not char.isspace()
    )
    return letters, tone


def read_pinyin(text: str) -> tuple[str, int] | None:
    text = unicodedata.normalize("NFD", text.strip())
    if any(is_bopomofo(char) for char in text) or not any(
        char.isalpha() for char in text
    ):
        return None
    tone = 5
    for char in text:
        tone = MARK_TONES.get(char, tone)
    letters = "".join(char for char in text if char not in MARK_TONES)
    return unicodedata.normalize("NFC", letters), tone


def score(
    direction: str, cases: list[Case], outputs: list[str | None]
) -> dict[str, int]:
    counts = {"right": 0, "exact": 0, "errors": 0, "total": len(cases)}
    to_pinyin = direction in ("z2p", "ez2p")
    for case, output in zip(cases, outputs, strict=True):
        if not output:
            counts["errors"] += 1
            continue
        if to_pinyin:
            parsed = read_pinyin(output)
            expected = read_pinyin(case.pinyin)
            exact = unicodedata.normalize("NFC", output.strip()) == case.pinyin
        else:
            parsed = read_zhuyin(output)
            expected = read_zhuyin(case.zhuyin)
            exact = output.strip() == case.zhuyin
        if parsed is None:
            counts["errors"] += 1
            continue
        counts["right"] += parsed == expected
        counts["exact"] += exact
    return counts


def python_functions() -> dict[str, dict[str, Callable[[str], str]]]:
    sys.path.insert(0, str(ROOT / "python" / "src"))
    functions: dict[str, dict[str, Callable[[str], str]]] = {}
    ours = importlib.import_module("taiwan_phonetics")
    functions["taiwan-phonetics"] = {
        "z2p": ours.to_pinyin,
        "p2z": lambda text: ours.convert(text, to="zhuyin", unmarked="notation"),
    }
    try:
        dragonmapper = importlib.import_module("dragonmapper.transcriptions")
        functions["dragonmapper"] = {
            "z2p": dragonmapper.zhuyin_to_pinyin,
            "p2z": dragonmapper.pinyin_to_zhuyin,
        }
    except ImportError:
        pass
    try:
        pypinyin = importlib.import_module("pypinyin")
        style = importlib.import_module("pypinyin.style")
        functions["pypinyin"] = {
            "p2z": lambda text: style.convert(
                text, pypinyin.Style.BOPOMOFO, strict=True
            ),
        }
    except ImportError:
        pass
    try:
        converter = importlib.import_module("zhuyin_converter")
        functions["zhuyin-converter"] = {
            "z2p": converter.zhuyin_to_pinyin,
            "p2z": converter.pinyin_to_zhuyin,
        }
    except ImportError:
        pass
    return functions


def run_python(
    function: Callable[[str], str], inputs: list[str], repeats: int
) -> tuple[list[str | None], float]:
    def once() -> list[str | None]:
        outputs: list[str | None] = []
        for text in inputs:
            output = None
            with contextlib.suppress(Exception):
                output = function(text)
            outputs.append(output)
        return outputs

    outputs = once()
    timings = []
    for _ in range(repeats):
        start = time.perf_counter_ns()
        once()
        timings.append((time.perf_counter_ns() - start) / 1e9)
    return outputs, statistics.median(timings)


def run_external(
    command: list[str], jobs: list[dict[str, object]], repeats: int
) -> dict[str, object]:
    payload = json.dumps({"repeats": repeats, "jobs": jobs}, ensure_ascii=False)
    result = subprocess.run(
        command, input=payload, capture_output=True, text=True, check=True
    )
    return json.loads(result.stdout)


def inputs_for(tool: Tool, direction: str, sets: dict[str, list[Case]]) -> list[str]:
    cases = sets[direction]
    if direction in ("z2p", "ez2p"):
        return [zhuyin_for(tool, case.zhuyin) for case in cases]
    return [case.pinyin for case in cases]


def python_metadata(tool: Tool) -> None:
    if tool.name == "taiwan-phonetics":
        project = tomllib.loads(
            (ROOT / "python" / "pyproject.toml").read_text(encoding="utf-8")
        )["project"]
        tool.version = project["version"]
        tool.license = project["license"]
        return
    distribution = importlib.metadata.metadata(tool.name)
    tool.version = distribution["Version"]
    tool.license = (
        distribution.get("License-Expression") or distribution.get("License") or "-"
    )


def tools() -> list[Tool]:
    both = ("z2p", "p2z")
    every = DIRECTIONS
    return [
        Tool("taiwan-phonetics", "ruby", every),
        Tool("taiwan-phonetics", "node", every),
        Tool("taiwan-phonetics", "python", every),
        Tool("dragonmapper", "python", both, zhuyin_input="dot_after"),
        Tool("pypinyin", "python", ("p2z",)),
        Tool("zhuyin-converter", "python", every),
        Tool("pinyin-to-zhuyin", "node", every),
        Tool("pinyin-zhuyin", "node", ("p2z",)),
        Tool("zhuyin", "node", both, zhuyin_input="backtick"),
    ]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--npm-prefix", type=Path)
    parser.add_argument("--repeats", type=int, default=15)
    parser.add_argument("--json", type=Path)
    arguments = parser.parse_args()

    cases = read_index()
    sets = {"z2p": cases, "p2z": cases, "ez2p": erhua(cases), "ep2z": erhua(cases)}
    available = python_functions()
    selected = []
    for tool in tools():
        if tool.runner == "python":
            if tool.name not in available:
                continue
            python_metadata(tool)
            for direction in tool.directions:
                function = available[tool.name][direction.removeprefix("e")]
                outputs, seconds = run_python(
                    function, inputs_for(tool, direction, sets), arguments.repeats
                )
                tool.outputs[direction] = outputs
                tool.seconds[direction] = seconds
        selected.append(tool)

    node = shutil.which(os.environ.get("NODE", "node"))
    ruby = shutil.which(os.environ.get("RUBY", "ruby"))
    for runner, command in (
        (
            "node",
            [
                node,
                str(ROOT / "bench" / "compare.mjs"),
                str(arguments.npm_prefix or ""),
            ],
        ),
        ("ruby", [ruby, str(ROOT / "bench" / "compare.rb")]),
    ):
        group = [tool for tool in selected if tool.runner == runner]
        jobs = [
            {
                "tool": tool.name,
                "direction": direction,
                "inputs": inputs_for(tool, direction, sets),
            }
            for tool in group
            for direction in tool.directions
        ]
        reply = run_external(
            [part for part in command if part is not None], jobs, arguments.repeats
        )
        found = reply["tools"]
        for tool in list(group):
            if tool.name not in found:
                selected.remove(tool)
                continue
            tool.version = found[tool.name]["version"]
            tool.license = found[tool.name]["license"]
            tool.runner = found[tool.name]["runtime"]
        for result in reply["results"]:
            tool = next(
                tool
                for tool in group
                if tool.name == result["tool"] and tool in selected
            )
            tool.outputs[result["direction"]] = result["outputs"]
            tool.seconds[result["direction"]] = result["seconds"]

    report(selected, sets, arguments)


def runtime(tool: Tool) -> str:
    if tool.runner == "python":
        return f"Python {platform.python_version()}"
    return tool.runner


def report(
    selected: list[Tool], sets: dict[str, list[Case]], arguments: argparse.Namespace
) -> None:
    print(
        f"Machine: {platform.machine()}, {platform.platform()}, Python {platform.python_version()}"
    )
    print(
        f"Syllables: {len(sets['z2p'])}; erhua forms: {len(sets['ez2p'])}; repeats: {arguments.repeats}"
    )
    print()
    print(
        "| Tool | Version | License | Runtime | Direction | Right | Standard form | Errors | Syllables/s |"
    )
    print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    results = []
    for tool in selected:
        for direction in DIRECTIONS:
            if direction not in tool.outputs:
                continue
            counts = score(direction, sets[direction], tool.outputs[direction])
            rate = counts["total"] / tool.seconds[direction]
            cases = sets[direction]
            expected = [
                case.pinyin if direction in ("z2p", "ez2p") else case.zhuyin
                for case in cases
            ]
            misses = [
                [case.zhuyin, case.pinyin, output]
                for case, want, output in zip(
                    cases, expected, tool.outputs[direction], strict=True
                )
                if output is None or output.strip() != want
            ]
            results.append(
                {
                    "tool": tool.name,
                    "version": tool.version,
                    "runtime": runtime(tool),
                    "direction": direction,
                    "seconds": tool.seconds[direction],
                    **counts,
                    "misses": misses,
                }
            )
            print(
                f"| {tool.name} | {tool.version} | {tool.license} | {runtime(tool)} | {direction} "
                f"| {counts['right']}/{counts['total']} | {counts['exact']} | {counts['errors']} | {rate:,.0f} |"
            )
    if arguments.json:
        arguments.json.write_text(
            json.dumps(results, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
        )


if __name__ == "__main__":
    main()
