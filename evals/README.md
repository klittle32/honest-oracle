# Eval suite

How `honest-oracle` was validated — and how you can reproduce or extend it.

The skill's value is judgment: does it catch the overclaims a reviewer would bounce, **without**
flooding an honest description with false positives? That's measurable, so it's measured here.

## The cases

| # | Name | Stack | What it tests |
|---|------|-------|---------------|
| 0 | `catches-description-overclaims` | TS (real PR) | Recall: a real PR description with unmeasured numbers + an unbacked cross-OS claim. Should flag/verify them. |
| 1 | `clean-description-no-false-positives` | TS (real PR) | Precision: the *corrected* version of the same PR. Should treat it as ready, not invent findings. |
| 2 | `live-repo-refutes-incomplete-rename` | JS | Live refute via search: a rename claimed "complete" with one call site left behind. |
| 3 | `cross-domain-python-perf-and-compat-overclaims` | Python | Generality + live refute via running: `lru_cache` on a list arg breaks the existing test, refuting "all tests pass" / "backward compatible". |

Cases 0–1 use the public diff from
[the-metafactory/soma#311](https://github.com/the-metafactory/soma/pull/311) plus a draft
description (the original overclaiming one, and the tightened one). Cases 2–3 use small
self-contained git fixtures built by `build_fixtures.sh`.

Definitions, prompts, and per-case assertions live in [`evals.json`](evals.json). Example
outputs the skill actually produced are in [`sample-outputs/`](sample-outputs/).

## Reproduce

```bash
# 1. build the two live fixtures (cases 2 & 3)
bash evals/build_fixtures.sh

# 2. scaffold a run workspace from evals.json
python evals/setup_workspace.py            # iteration-1, with_skill + without_skill
```

Then run each case's `prompt` (from `evals.json`) two ways — once with the skill loaded, once
without — saving each review to `<eval>/<config>/run-1/outputs/`, and grade against that case's
`expectations`. Any harness works; this skill was built and refined with
[Anthropic's `skill-creator`](https://github.com/anthropics/skills), which automates the
spawn → grade → benchmark → review loop. `setup_workspace.py` produces exactly the layout its
aggregator and viewer expect.

> **Windows note:** `skill-creator`'s viewer prints a Unicode banner that crashes the default
> cp1252 console — run it with `PYTHONUTF8=1` set.

## What the runs showed

- **Cases 2 & 3 (live):** the skill ran the project's own toolchain (`git grep`; `python`),
  reproduced the failure, and **refuted** the false claim with real command output — including a
  backward-compat break that a diff-only read misses (the broken file isn't in the diff).
- **Case 0 (live):** rather than just flagging the disputed file-count numbers, it located the
  checkout, verified them against the repo, and isolated the *one* genuinely unbacked claim (the
  macOS line).
- **Case 1 (clean):** it treated an evidence-naming description as ready instead of over-flagging
  — and still caught one real gap (a "fails before the fix" claim the cited transcript didn't
  actually demonstrate).

The honest caveat: a capable agent already catches *blatant* problems (case 2 needs only a grep).
The skill's lift is the disciplined claim-by-claim pass that catches the *subtle* overclaims —
unmeasured numbers, narrow-test-sold-as-broad, unscoped platform claims — and the rewrite that
makes the description match the evidence.
