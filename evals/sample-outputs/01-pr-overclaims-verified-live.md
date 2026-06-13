## Honest Oracle — TIGHTEN before submitting

Every substantive claim verifies against the real checkout (counts, parity, byte-stability, typecheck, the unchanged failure set) — the **only** overclaim is "verified end-to-end on ... macOS," which has no evidence named and can't be reproduced here; reword it and you ship.

**Ran:** Live verification at the exact commits via two throwaway `git worktree`s (PR `1b70344`, base `9a44ec5` = `upstream/main`), each with `node_modules` junctioned from the main checkout. Worktrees removed afterward; main checkout (`fix/export-isa`) never switched, no tracked file modified, all installs targeted fresh `--home-dir` temps.
- `bun run typecheck` (PR worktree) → exit 0
- `bun test test/install.test.ts test/home-projection.test.ts` on PR **and** base; diffed the failure sets
- `bun test -t` the new convergence test and the modified pi-dev normalization test (isolated)
- `bun run src/cli.ts install {codex,pi-dev} --home-dir <temp> {--apply,--dry-run}` on PR and base; counted "Substrate files", inspected `skills.md`

**Environment:** Windows 11 Pro (10.0.26200), bun 1.3.5, `tsc --noEmit`. `SOMA_BUN_PATH`/`HOME` pinned per repo convention.

> Note on the checkout: HEAD is `bf9788d` (one follow-up commit, `fix(export)`, that *refactors the install path*), so measuring on the working tree would not measure the PR. I verified at `1b70344` itself instead.

### Claims

| # | Claim (quoted + location) | Verdict | Evidence / fix |
|---|---|---|---|
| 1 | "skills.md lists the ISA skill from the first install" (desc:L15) | ✓ proven | PR first-install `skills.md` contains `## ISA`, not "No Soma skills were declared." Base first install: the inverse (no `## ISA`, "No Soma skills were declared."), and only the **second** base install shows `## ISA` — exactly the bug the PR's "Problem" section describes. |
| 2 | "Reported file counts ... codex 21→21, pi-dev 13→13 ... unchanged" (desc:L16) | ✓ proven | codex: base apply **21**, PR apply **21**. pi-dev: base **13**, PR **13**. |
| 3 | "dry-run==apply parity unchanged" (desc:L16) | ✓ proven | PR codex `--dry-run` **21** == `--apply` **21**; PR pi-dev `--dry-run` **13** == `--apply` **13**. |
| 4 | "byte-stable ... no double-write" (desc:L16) | ✓ proven (scope note) | New test asserts `skills.md` byte-identity across install #1/#2 + equal file count → passes; codex substrate list had **0 duplicate paths**; the modified home-projection test asserts the ISA `SKILL.md` is absent from the portable bundle (both cased forms) → passes. *Scope note: "byte-stable" is proven for `skills.md` + the file-count set; per-file byte-identity of every projected file isn't separately asserted. Not a blocker.* |
| 5 | "bun run typecheck clean" (desc:L20) | ✓ proven | `tsc --noEmit` exit 0 at `1b70344`. |
| 6 | "New regression test ... (fails before the fix, passes after)" (desc:L21) | ✓ proven | Passes at PR (1 pass / 0 fail, isolated). "Fails before" shown behaviorally: at base the two conditions the test asserts (`skills.md` contains `## ISA`; does *not* contain "No Soma skills were declared.") are both **false**, so the test would fail at base. (The test source doesn't exist at base; I verified the asserted behavior, not a literal run of the new test against base.) |
| 7 | pi-dev normalization test "now uses a non-dedicated uppercase skill (FAQ) and asserts the ISA skill is excluded from the portable bundle" (desc:L22) | proven-by-diff + ✓ proven | Diff adds the `FAQ` skill and the `not.toContain` assertions for `agent/skills/isa/SKILL.md` and `.../ISA/SKILL.md` (test/home-projection.test.ts); the test passes at PR. |
| 8 | "Existing install/home-projection test results are otherwise unchanged vs `main` (verified by diffing failure sets on the same machine)" (desc:L23) | ✓ proven | A/B failure-set diff on this machine: PR and base each produce the **identical 39-failure set** across the two files — zero failures added, zero removed. The 39 are pre-existing Windows-environment codex-hook failures (present identically on base), not PR-induced. |
| 9 | "Behavior verified end-to-end on **Windows 11**" (desc:L24) | ✓ proven | I am on Windows 11 Pro and reproduced the end-to-end install behavior: counts, dry-run/apply parity, and first-install `skills.md` convergence. |
| 10 | "... and **macOS**" (desc:L24) | unsubstantiated | No macOS available here and no CI link/transcript named anywhere in the description. This is the classic cross-platform overclaim a reviewer bot (Sage/CodeRabbit) bounces. **Fix:** attach the macOS run/CI link, or reword L24 to "verified end-to-end on Windows 11" (what's actually shown). |

No claim was refuted. The "Problem" narrative (snapshot captured before the ISA baseline → empty first projection → converges on re-run) is itself confirmed by the base behavior in claim 1.

### Recommendation

**TIGHTEN, then ship.** One change blocks a clean submit:

- **Line 24** — drop the unsubstantiated platform. Either attach the macOS transcript/CI link, or reword to what's proven:
  - `- Behavior verified end-to-end on Windows 11` (and, if you have it, `; macOS via CI run <link>`).

Optional polish (not blockers):
- L16 "byte-stable" is slightly broader than what's tested (skills.md byte-identity + file-count set). Either fine as-is or narrow to "skills.md byte-identical and file set unchanged across re-install."

Everything else (counts 21→21 / 13→13, parity, no-double-write, typecheck, the new test, the unchanged failure set) is backed by a command I ran on this machine and can ship as written.

---

**Want the one-line rewrite applied?** I can hand you a drop-in replacement for the Verification block with L24 corrected to "Windows 11" (plus a macOS/CI line if you give me the link), leaving every proven claim intact.
