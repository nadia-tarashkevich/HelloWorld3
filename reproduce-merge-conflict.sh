#!/usr/bin/env bash
set -euo pipefail

echo "[INFO] Reproducing a Git merge conflict..."

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "[ERROR] This script must be run inside the repository root." >&2
  exit 1
fi

# Ensure we're on 'main'
current_branch="$(git branch --show-current 2>/dev/null || true)"
if [[ "${current_branch}" != "main" ]]; then
  # Rename current branch to main (works whether we're on master or a detached initial branch)
  git branch -M main
fi

echo "[INFO] Cleaning working tree..."
git reset --hard >/dev/null
git clean -fd >/dev/null

echo "[INFO] Preparing baseline commit on main..."
# Write a deterministic baseline to src/Main.java so re-runs are idempotent.
cat > src/Main.java <<'EOF'
//TIP To <b>Run</b> code, press <shortcut actionId="Run"/> or
// click the <icon src="AllIcons.Actions.Execute"/> icon in the gutter.
void main() {
    //TIP Press <shortcut actionId="ShowIntentionActions"/> with your caret at the highlighted text
    // to see how IntelliJ IDEA suggests fixing it.
    IO.println(String.format("Hello and welcome!"));

    for (int i = 1; i <= 5; i++) {
        //TIP Press <shortcut actionId="Debug"/> to start debugging your code. We have set one <icon src="AllIcons.Debugger.Db_set_breakpoint"/> breakpoint
        // for you, but you can always add more by pressing <shortcut actionId="ToggleLineBreakpoint"/>.
        IO.println("i = " + i);
    }
}
EOF

git add src/Main.java
if git diff --cached --quiet; then
  echo "[INFO] Baseline already up-to-date."
else
  git commit -m "baseline: Hello and welcome!" >/dev/null
fi

echo "[INFO] Creating feature branch with conflicting change..."
git checkout -B feature-a >/dev/null

# Change greeting to feature-a specific text
perl -0777 -pe 's/Hello and welcome!/Hello from feature-a!/g' -i src/Main.java
git commit -am "feature-a: change greeting" >/dev/null

echo "[INFO] Switching back to main and making a different conflicting change..."
git checkout main >/dev/null

# Ensure main has baseline before changing
perl -0777 -pe 's/Hello from feature-a!/Hello and welcome!/g' -i src/Main.java
perl -0777 -pe 's/Hello and welcome!/Hello from main!/g' -i src/Main.java
git commit -am "main: conflicting greeting" >/dev/null

echo "[INFO] Attempting to merge feature-a into main (expecting a conflict)..."
set +e
git merge feature-a
status=$?
set -e

if [[ $status -ne 0 ]]; then
  echo "[RESULT] Merge conflict reproduced successfully. See conflicts in src/Main.java."
  exit 0
else
  echo "[WARN] Merge did not conflict (this is unexpected)." >&2
  exit 1
fi
