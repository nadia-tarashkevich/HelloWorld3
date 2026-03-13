Reproducible Git merge conflict demo

This repository is a minimal example to reproduce a classic Git merge conflict. It contains:

- A tiny Java file: src/Main.java
- A ready-to-run script: reproduce-merge-conflict.sh

Quick start

1) Ensure you have Git installed.
2) From the repository root, run:

   ./reproduce-merge-conflict.sh

What the script does

- Resets the working tree to a clean state (stash/restore any local edits inside the script scope)
- Creates a feature branch (feature-a) that changes the same line edited on main
- Commits both changes on their respective branches
- Attempts to merge feature-a into main
- The merge stops with a conflict on src/Main.java

Manual steps (if you prefer to do it yourself)

1) Start from a clean working tree:

   git checkout main
   git reset --hard

2) Create feature branch and change a line:

   git checkout -b feature-a13111,
   # edit src/Main.java: change the greeting line to say "Hello from feature-a!"
   git commit -am "feature-a: change greeting"

3) Go back to main and make a different change to the same line:

   git checkout main
   # edit src/Main.java: change the greeting line to say "Hello from main!"
   git commit -am "main: conflicting greeting"

4) Attempt the merge:

   git merge feature-a

You should now see a merge conflict in src/Main.java. Resolve it by editing the file, then run:

   git add src/Main.java
   git commit

Notes

- This repository has been initialized with the appropriate commits so the script can run immediately.
- If you re-run the script multiple times, it will clean up and recreate the conflict deterministically.
