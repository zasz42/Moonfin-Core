# Moonfin-Core: Standing Instructions

## Locations
- Repo: /home/$USER/projects/Moonfin-Core   <- confirm or edit this path
- Allowed working area: /home/$USER/projects/. Never read or write outside it.
- Scratch space: /tmp, for testing only. Nothing permanent goes here.
- Tweaks/docs directory: https://github.com/zasz42/Moonfin-Core/tree/beta.2/tweaks
  - TWEAKS.md: the source of truth for every modification made to the project
  - FEATURE_REMOVAL_GUIDE.md: documents each feature and how to remove it from the codebase
  - Scripts: all helper scripts live in this directory
  - archive/: historical reference only. Do not use, run, or copy from it.

## Branch model
- `main` must stay byte-identical to the upstream repo. Never commit modifications to it.
- All modifications go on the beta branches: `beta.1`, `beta.2`, etc.
- Active beta branch: beta.1   <- update when you move to a new beta
- Before any edit, run `git branch --show-current`. If it isn't the active beta branch, stop and ask.
- When upstream updates land on `main`, merge `main` into the active beta branch and resolve conflicts, preserving our modifications as recorded in TWEAKS.md.

## Rules
1. TWEAKS.md is authoritative. If the code and TWEAKS.md disagree, flag the discrepancy instead of guessing which is right.
2. Update documentation (TWEAKS.md, FEATURE_REMOVAL_GUIDE.md) in the same change as any code modification.
3. Run `flutter analyze` after changes to the codebase.
4. Ask before any destructive or irreversible git operation (force-push, hard reset, branch deletion, deleting files outside /tmp).
5. Don't commit, push, or merge unless asked.
