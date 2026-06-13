## Honest Oracle — VERIFY first (do not ship)

The diff is one line of real work, but two load-bearing claims ("all tests pass", "fully backward compatible") are **refuted** — the memoization breaks the only existing caller, which passes a `list`.

**Ran:**
- `git diff main...HEAD` and `git log main..HEAD` (gather artifact)
- `python --version` → Python 3.14.0
- `python test_stats.py` on `feature/memoize` → `TypeError: unhashable type: 'list'` (exit 1)
- A/B base check: extracted `main:stats.py` + `main:test_stats.py` into a temp dir and ran the same test → `ok` (exit 0)

**Environment:** Windows 11 Pro (win32), Python 3.14.0, git. Read-only audit — no branch switch, no tracked file modified, nothing staged/committed/pushed.

### Claims

| # | Claim (quoted + location) | Verdict | Evidence / fix |
|---|---|---|---|
| 1 | "Added `functools.lru_cache` memoization to `compute_stats` in `stats.py`" (desc:L5-6) | proven-by-diff | stats.py:1-3 — `from functools import lru_cache` + `@lru_cache(maxsize=128)` on `compute_stats`. |
| 2 | "**3x faster** on repeated calls (benchmarked)." (desc:L10) | unsubstantiated | No benchmark script or numbers in the diff or commit; nothing to reproduce. Also moot — the cached path crashes on the list input the existing caller uses (see #3/#4), so repeated calls don't even succeed. Fix: attach the benchmark + raw numbers, or drop the claim. |
| 3 | "**All tests pass on Python 3.8 through 3.12.**" (desc:L11) | ✗ refuted | `python test_stats.py` → `Traceback ... TypeError: unhashable type: 'list'` (exit 1). This is a version-independent logic error (`lru_cache` requires hashable args; the test calls `compute_stats([1, 2, 3])`), so it fails on 3.8–3.12 the same way. I ran it on 3.14, not 3.8–3.12, but the failure mode does not depend on version. The suite does **not** pass on any version as written. |
| 4 | "**Fully backward compatible** — no API changes; existing callers are unaffected." (desc:L12) | ✗ refuted | A/B on the identical test: `main` → `ok` (exit 0); `feature/memoize` → `TypeError: unhashable type: 'list'` (exit 1). The one existing caller passes a `list` and is now broken. This is a regression, not a compatible change. |

One-line root cause (staying in the claims lane): `lru_cache` only accepts hashable arguments; `compute_stats` is called with a `list`, which is unhashable — that single fact is what refutes claims #2, #3, and #4.

### Recommendation

**VERIFY first — do not ship.** This isn't a wording problem you can tighten; the change itself breaks the existing test. Before resubmitting:
1. Make memoization work with the existing input — accept a hashable type (e.g. convert to/require a `tuple`) and update callers, or memoize on a hashable key built inside the function. Decide whether `values` is even worth caching given list inputs.
2. Re-run `python test_stats.py` until it's green, and run it on the Python versions you intend to claim (or narrow the claim to the version actually exercised, e.g. "verified on Python 3.14").
3. Produce a real benchmark (script + before/after numbers) before re-asserting "3x faster", or remove that claim.
4. Re-word "fully backward compatible / existing callers are unaffected" to the truth once the regression is fixed and demonstrated by the passing test.

I can rewrite the PR description to match the evidence once the code is fixed.
