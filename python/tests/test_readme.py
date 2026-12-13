import doctest
import re
from pathlib import Path

README = Path(__file__).resolve().parents[1] / "README.md"
BLOCK = re.compile(r"```python\n(.*?)```", re.DOTALL)


def test_readme_examples_give_the_output_shown() -> None:
    blocks = BLOCK.findall(README.read_text(encoding="utf-8"))
    test = doctest.DocTestParser().get_doctest(
        "\n".join(blocks), {}, "README", str(README), 0
    )
    runner = doctest.DocTestRunner()
    runner.run(test)
    assert runner.summarize(verbose=False) == doctest.TestResults(failed=0, attempted=5)
