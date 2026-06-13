Fixes #310

## Problem

A first `soma install <substrate>` rendered `skills.md` as "No Soma skills were declared." even though the ISA skill was installed alongside it; the skill only appeared on the second install. `bootstrapSomaHome` captures its context snapshot (which feeds `skills.md`) **before** `installSomaForSubstrate` writes the canonical ISA skill to `<somaHome>/skills/ISA`, so the first projection rendered from an empty skill list and only converged on re-run.

## Fix

Reload the Soma home context after the canonical ISA baseline is written, so the very first projection already lists the ISA skill: **install #1 == install #2**.

One subtlety: reloading puts the ISA skill into `profile.skills`, which would make the generic portable-skill file loop *also* emit the ISA skill's files — on top of its dedicated, managed projection (`installIsaSkillProjection`: baseline tracking, drift detection, `skillNameOverride`). That double-write is redundant (identical bytes) and would break the dry-run==apply parity and file-count contracts. So the ISA skill is now delegated: a shared `projectableSkillFiles()` filter excludes it from the portable file loop in the adapters that project skill files (codex, pi-dev), while `renderSkills` still lists it in `skills.md`. The ISA skill is projected exactly once, by its dedicated installer.

## Result

- `skills.md` lists the ISA skill from the first install
- Reported file counts and dry-run==apply parity unchanged (codex 21→21, pi-dev 13→13, byte-stable); no double-write

## Verification

- `bun run typecheck` clean
- New regression test: *"first install already converges: skills.md lists ISA and the file set matches a re-install"* (fails before the fix, passes after)
- `test/home-projection.test.ts`: the pi-dev normalization test now uses a non-dedicated uppercase skill (FAQ) and asserts the ISA skill is excluded from the portable bundle
- Existing `install`/`home-projection` test results are otherwise unchanged vs `main` (verified by diffing failure sets on the same machine)
- Behavior verified end-to-end on Windows 11 and macOS
