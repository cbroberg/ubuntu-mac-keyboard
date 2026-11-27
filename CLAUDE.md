# ubuntu-mac-keyboard — operational schematics for cc

> This repo is onboarded into [cardmem](https://www.cardmem.com). This file is the operational layer cc reads on every session — conventions, reuse-first defaults, and the rules below. The live cardmem board + the plan-docs under `docs/features/` are the source of truth.

## Project layout

> **Fill this in for THIS repo.** Every cardmem-compatible repo MUST have a `## Project layout` section with the columns `Area | Path | Notes`. The cardmem Init flow (or the `feature` skill) populates it from the repo's actual structure — replace the example rows below.

| Area | Path | Notes |
|---|---|---|
| Scripts | `scripts/` | `install.sh` (patches `/usr/share/X11/xkb/symbols/dk` + GNOME gsettings), `verify.sh`, `uninstall.sh` — Bash, run on Ubuntu/GNOME |
| Docs | `docs/` | `troubleshooting.md`, `what-we-learned.md`; plan-docs in `docs/features/` |
| CI | `.github/` | Fleet secret-gate + security workflows, Dependabot |
| cardmem | `.claude/` | Fleet rules, decisions index, local settings |
| Readme | `README.md` | User-facing install/verify/uninstall guide |

## Fleet rules (cardmem-owned)

@.claude/fleet.md
@.claude/decisions-index.md

