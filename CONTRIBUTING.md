# Contributing

Bug reports, new agents and fixes are all welcome. You don't need to ask before opening a small pull request.

```bash
git clone https://github.com/DiazSk/truthtable.git && cd truthtable
uv run pytest -q               # a few seconds, no data or model needed
uv run truthtable demo         # the whole path, on made-up data
```

[Starter issues](https://github.com/DiazSk/truthtable/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22) say which file to open and how to
know you're done.

## Add your agent to the results

This is the most useful thing you can contribute. The agent can be a model, a product or something you wrote.

1. [Build the Medicare warehouse](README.md#build-the-medicare-warehouse). It needs about 10 GB of disk.
2. Run your agent. Results are saved as it goes, and running the command again picks up where it stopped.
   ```bash
   uv run truthtable run suites/medicare/questions.yaml medicare.duckdb results/my-agent_c0.jsonl --model my-agent --cmd "python my_agent.py"
   ```
   For the "with notes" column, add `--context c2` and write to `results/my-agent_c2.jsonl`.
3. Strip the transcripts and mask provider IDs. Then read the file, because everything in it will be public.
   ```bash
   uv run truthtable share results/my-agent_c0.jsonl answers/my-agent_c0.jsonl suites/medicare/story.yaml
   ```
4. Open a pull request with that file. Say what the agent is, its version and settings, and whether you work on it.

I'll grade it again on my copy of the warehouse, and grade the 8 unanswerable questions by the same rules as everyone else's. If a grade looks
wrong to you, say so: reading individual grades is how several scoring bugs were found.

Short on time or disk? The [NYC taxi suite](README.md#a-smaller-real-suite-nyc-taxi) is a 110 MB download and 24 items. Post your score in an
[agent result issue](https://github.com/DiazSk/truthtable/issues/new?template=agent-result.yml).

## Change the scoring or the failure labels

These decide what every score means, so:

- Add a test that fails without your change, in `tests/test_compare.py` (scoring) or `tests/test_classify.py` (labels).
- Grade the published answers again and list every grade that moved, in both directions. The command is under
  [Check the results yourself](README.md#check-the-results-yourself). No warehouse? Say so and I'll run it.
- A rule has to make sense for any dataset. Nothing in `src/` knows about Medicare.

## Style

Plain functions, few dependencies, and comments that say why. Ask before adding a dependency. CI runs the tests, the demo on Linux, macOS and Windows,
the taxi suite, and the dbt pipeline on made-up data.
