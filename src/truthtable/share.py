"""Strip a results file down to what's safe and useful to publish: no transcripts, no usage details.

    python -m truthtable.share results/my-agent_c0.jsonl answers/my-agent_c0.jsonl [suites/medicare/story.yaml]

Given a story file, its redact pattern is masked too (for Medicare, provider IDs). Read the output before you publish it.
"""
import json
import re
import sys
from pathlib import Path

import yaml

KEEP = ["phrasing", "id", "question", "model", "context", "run", "pass", "reason", "error", "sql", "answer_text", "steps", "seconds"]


def strip(r, redact=None):
    return {k: re.sub(redact, "[removed]", v) if redact and isinstance(v, str) else v for k in KEEP for v in [r.get(k)]}


def main():
    src, dst, *story = sys.argv[1:]
    redact = yaml.safe_load(Path(story[0]).read_text(encoding="utf-8")).get("redact") if story else None
    rows = [strip(json.loads(line), redact) for line in Path(src).read_text(encoding="utf-8").splitlines()]
    Path(dst).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf-8")
    print(f"{dst}: {len(rows)} answers, {sum('[removed]' in json.dumps(r) for r in rows)} with something masked")


if __name__ == "__main__":
    main()
