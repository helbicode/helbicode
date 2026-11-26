# Project instructions

Helbi Code loads project instructions from the workspace root on every turn, so edits take
effect immediately without restarting the session.

## Files

| File | Purpose |
|---|---|
| `AGENTS.md` | How an agent should work in this repo: commands, architecture map, conventions, gotchas. Takes precedence for agent behaviour. |
| `HELBICODE.md` | What the product is: intent, stack, architecture, project direction. |

Both files are optional and are merged into the system prompt under "Project instructions",
with `AGENTS.md` first. Each file is truncated at 24 KB to keep the prompt lean.

## Recommended AGENTS.md

```markdown
# AGENTS.md

## Project
- One line describing the project.

## Commands
- Install:
- Dev:
- Build:
- Test:
- Lint / format:
- Type-check:

## Architecture
- Key directories and what each owns.
- Main entry points and data flow.

## Conventions
- Naming, structure, state, styling, error handling, testing.
- Persistent preferences ("always use X", "never do Y").

## Environment
- Required variables (names only, never values).

## Gotchas
- Flaky tests, migrations, generated files, known traps.
```

Keep it operational and under roughly 120 lines. Do not store progress there; use `TODO.md`.

## Recommended HELBICODE.md

```markdown
# Project Instructions

## What this is
- One paragraph about the product and its audience.

## Stack
- Language, framework, database, key libraries and versions.

## Layout
- Directory map and responsibilities.

## Conventions
- Coding and design conventions specific to this project.

## Boundaries
- Files not to edit, generated code, migration policy.
```

## Creating the files

```powershell
./helbicode.exe init
```

`init` writes both `AGENTS.md` and `HELBICODE.md` and never overwrites existing files.

## Precedence

If the two files conflict, `AGENTS.md` wins for agent conventions and operating rules.
Build and test commands from either file are merged.
