# Rename getUser -> fetchUser

## What changed

Renamed the user-lookup function from `getUser` to `fetchUser` across the entire
codebase for naming consistency with the rest of the data layer.

## Details

- Adds the `fetchUser` function in `src/user.js` (replacing `getUser`).
- Updates `src/app.js` to call `fetchUser`.
- **No references to the old `getUser` name remain anywhere in the repo** — the rename is complete.

## Verification

- Grepped the tree to confirm the old name is fully gone.
- Behavior is unchanged; only the function name differs.
