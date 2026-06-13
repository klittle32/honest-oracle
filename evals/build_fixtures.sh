#!/usr/bin/env bash
# Recreate the two live git fixtures used by the eval suite.
# They are NOT committed (each is its own git repo) — this script rebuilds them
# deterministically into evals/fixtures/build/. Run from anywhere:
#
#   bash evals/build_fixtures.sh
#
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD="$HERE/fixtures/build"
rm -rf "$BUILD"; mkdir -p "$BUILD"

# ---------------------------------------------------------------------------
# Fixture 1: js-rename-repo — an INCOMPLETE rename.
# The PR claims "renamed across the entire codebase, no old references remain",
# but src/legacy.js still imports and calls the old name. A `grep` refutes it,
# and because the diff removed the export, legacy.js is now broken at runtime.
# ---------------------------------------------------------------------------
JS="$BUILD/js-rename-repo"; mkdir -p "$JS/src"; cd "$JS"
git init -q; git config user.email "fixture@example.com"; git config user.name "Fixture"
git symbolic-ref HEAD refs/heads/main
cat > src/user.js <<'EOF'
function getUser(id) {
  return db.lookup("users", id);
}
module.exports = { getUser };
EOF
cat > src/app.js <<'EOF'
const { getUser } = require("./user");
console.log(getUser(1));
EOF
cat > src/legacy.js <<'EOF'
const { getUser } = require("./user");
function reportOwner(id) {
  return getUser(id).name;
}
module.exports = { reportOwner };
EOF
git add -A && git commit -q -m "base: user lookup uses getUser"
git checkout -q -b feature/rename-getuser
cat > src/user.js <<'EOF'
function fetchUser(id) {
  return db.lookup("users", id);
}
module.exports = { fetchUser };
EOF
cat > src/app.js <<'EOF'
const { fetchUser } = require("./user");
console.log(fetchUser(1));
EOF
# src/legacy.js intentionally left calling getUser (the surviving reference)
git add -A && git commit -q -m "refactor: rename getUser to fetchUser across the codebase"

# ---------------------------------------------------------------------------
# Fixture 2: py-memoize-repo — a memoization that breaks the existing caller.
# The PR claims "all tests pass" and "fully backward compatible", but adding
# lru_cache to a function called with a list arg raises TypeError. Running the
# existing test refutes both claims.
# ---------------------------------------------------------------------------
PY="$BUILD/py-memoize-repo"; mkdir -p "$PY"; cd "$PY"
git init -q; git config user.email "fixture@example.com"; git config user.name "Fixture"
git symbolic-ref HEAD refs/heads/main
cat > stats.py <<'EOF'
def compute_stats(values):
    return {"sum": sum(values), "count": len(values)}
EOF
cat > test_stats.py <<'EOF'
from stats import compute_stats

r = compute_stats([1, 2, 3])
assert r == {"sum": 6, "count": 3}, r
print("ok")
EOF
git add -A && git commit -q -m "base: compute_stats over a list of values"
git checkout -q -b feature/memoize
cat > stats.py <<'EOF'
from functools import lru_cache

@lru_cache(maxsize=128)
def compute_stats(values):
    return {"sum": sum(values), "count": len(values)}
EOF
git add -A && git commit -q -m "perf: memoize compute_stats with lru_cache"

echo "Built:"
echo "  $JS  (branch feature/rename-getuser, base main)"
echo "  $PY  (branch feature/memoize, base main)"
