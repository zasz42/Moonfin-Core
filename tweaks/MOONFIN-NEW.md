# Moonfin-Core: New Context / Audit Procedure

This is the repeatable procedure for a new work session. Read the standing rules and the single feature reference before making project changes.

1. Read `https://github.com/zasz42/Moonfin-Core/tree/beta.2/tweaks/MOONFIN-CORE.md`.
2. Read `https://github.com/zasz42/Moonfin-Core/tree/beta.2/tweaks/TWEAKS.md`. It contains the current feature inventory, implementation files, cross-feature boundaries, validation notes, and removal procedures. There is no separate feature-removal guide.
3. Run `git branch --show-current` and confirm it matches the active beta branch in `MOONFIN-CORE.md`. Stop and ask if it does not.
4. Fetch remote refs, then compare the checked-out beta branch with `origin/main` using `git log --oneline origin/main..HEAD`, `git diff --name-status origin/main...HEAD`, and focused source inspection.
5. For each beta-only modification, summarize its purpose, touched files, and owning feature or maintenance section. Identify merge commits separately from beta-only implementation commits.
6. Compare every beta-only source/test/workflow change with `TWEAKS.md`. Report anything not documented. Do not assume that a file is covered merely because another feature touches it.
7. Verify documented behavior against the current implementation, settings, preferences, tests, and workflow. Correct stale claims and distinguish implemented behavior from desired behavior, known regressions, and unverified device/CI checks.
8. Keep `TWEAKS.md` as the one authoritative project record. Update its implementation and removal sections together. Do not recreate a separate removal-guide file.
9. Do not change application code during a documentation-only audit unless the user explicitly requests an implementation fix. Do not commit or push unless explicitly asked.

If a named file is missing, report exactly which path was checked rather than searching unrelated locations.
