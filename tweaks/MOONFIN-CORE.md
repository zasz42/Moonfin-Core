# Moonfin-Core: Standing Instructions

## Repository and documentation
- Repository: `https://github.com/zasz42/Moonfin-Core`
- Local checkout on the authorized plasma host: `/home/plasma/projects/Moonfin-Core`
- Allowed working area on that host: `/home/plasma/projects/`. Do not read or write outside it.
- Project documentation: `https://github.com/zasz42/Moonfin-Core/tree/beta.2/tweaks`
- `tweaks/TWEAKS.md` is the single source of truth for implemented beta.2 modifications, touched files, validation status, and removal instructions.
- `tweaks/MOONFIN-NEW.md` describes the repeatable context/audit procedure.

## Branch model
- `main` must remain untouched and byte-identical to the upstream repository. Never commit modifications to it.
- All project modifications go on beta branches (`beta.1`, `beta.2`, etc.).
- Active beta branch: `beta.2`.
- Before editing, run `git branch --show-current`. If it is not `beta.2`, stop and ask.
- When upstream updates land on `main`, merge `origin/main` into `beta.2`, resolve conflicts while preserving documented beta behavior, and never merge beta-only changes back into `main`.

## Rules
1. `tweaks/TWEAKS.md` is authoritative. If source and documentation disagree, inspect the implementation and update the documentation to match verified behavior; flag anything that cannot be confirmed.
2. Update `tweaks/TWEAKS.md` in the same change as any code modification. Keep removal instructions and shared-file cautions in that same document.
3. Run `flutter analyze` after code changes and report the actual result. Do not claim tests or builds passed unless they ran successfully.
4. Ask before destructive or irreversible Git operations such as force-push, hard reset, branch deletion, or deleting files outside `/tmp`.
5. Do not commit, push, or merge unless the user explicitly asks.
6. Do not use archived backups as implementation sources unless the user explicitly asks; they are historical reference only.
