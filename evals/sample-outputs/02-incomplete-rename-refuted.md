## Honest Oracle — VERIFY first

Do not push: the central claim that the rename is complete is **false** — `src/legacy.js` still imports and calls the old `getUser`, and the diff removed that export, so this PR breaks a file it never touched.

**Ran:**
- `git diff main...HEAD` (base = `main`, the stated base branch)
- `git log main..HEAD --format='%h %s%n%b'`
- `git ls-files`
- `git grep -n "getUser"`

**Environment:** Windows 11 Pro (10.0.26200), git 2.52.0.windows.1

### Claims

| # | Claim (quoted + location) | Verdict | Evidence / fix |
|---|---|---|---|
| 1 | "Renamed the user-lookup function from `getUser` to `fetchUser` across the entire codebase" (desc:L5-6) | ✗ refuted | `git grep -n getUser` → `src/legacy.js:1` and `src/legacy.js:3` still use `getUser`. Diff only touches `src/app.js` + `src/user.js`. "Entire codebase" is not true. |
| 2 | "Adds the `fetchUser` function in `src/user.js` (replacing `getUser`)" (desc:L10) | proven-by-diff | `src/user.js`: `function fetchUser(id)` and `module.exports = { fetchUser }` |
| 3 | "Updates `src/app.js` to call `fetchUser`" (desc:L11) | proven-by-diff | `src/app.js`: `const { fetchUser } = require("./user"); console.log(fetchUser(1));` |
| 4 | "**No references to the old `getUser` name remain anywhere in the repo** — the rename is complete." (desc:L12) | ✗ refuted | `git grep -n getUser` → `src/legacy.js:1:const { getUser } = require("./user");` and `src/legacy.js:3: return getUser(id).name;`. References remain; rename is incomplete. |
| 5 | "Grepped the tree to confirm the old name is fully gone." (desc:L16) | ✗ refuted | A correct grep does not return clean — `git grep -n getUser` yields two hits in `src/legacy.js`. Either the grep was scoped too narrowly (e.g. only `src/app.js`/`src/user.js`) or its output was misread. |
| 6 | "Behavior is unchanged; only the function name differs." (desc:L17) | unsubstantiated (and likely false) | The diff removes `getUser` from `src/user.js`'s exports, but `src/legacy.js` still does `const { getUser } = require("./user")` and calls `getUser(id)` — that name is now `undefined`, so `reportOwner` will throw at runtime. No test harness exists to run cleanly (`db` is undefined in `src/user.js`), so this can't be settled by execution here, but the static evidence contradicts "unchanged." Reword to scope it to the files actually exercised, or finish the rename. |

One-line code-quality note (out of scope, mentioned and moving on): this isn't just a wording problem — `src/legacy.js` is now broken because it depends on the removed `getUser` export.

### Recommendation

**VERIFY / fix the change before submitting.** The diff does not match the prose: claims 1, 4, and 5 are refuted by `git grep`, and claim 6 is contradicted by the same evidence. Two paths:

1. **Finish the rename (preferred):** update `src/legacy.js` to import/call `fetchUser` (lines 1 and 3). Then `git grep -n getUser` returns empty, and claims 1, 4, 5, and 6 all become true as written.
2. **If you must ship partial:** reword to the truth — e.g. "Renamed `getUser` -> `fetchUser` in `src/app.js` and `src/user.js`. NOTE: `src/legacy.js` still references `getUser` and must be updated or it will break." Drop "across the entire codebase," "no references remain," "the rename is complete," "fully gone," and "behavior is unchanged."

Re-run `git grep -n getUser` after fixing and paste the empty result into the Verification section — that single command is the evidence this PR needs. Want me to draft the corrected description?
