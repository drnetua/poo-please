# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

**Poo, Please.** — a 3D, first-person, fixed-workstation **clicker + idle** game in **Godot 4** (GDScript), desktop/Steam. The player works one workstation across five "Grades" (levels/ranks), each a self-contained shift that starts from a zero balance.

As of this writing the repo is **design-only**: `docs/` holds the canon, and **no Godot project (`project.godot`) has been scaffolded yet**. A playtest build of Grade 01 exists but lives outside this repo. When you create code, follow the architecture the design docs already pin down (below) rather than inventing new structure.

**Author's standing mandate:** clean code, **short scripts**, easy to fix and extend. Prefer small single-purpose nodes/resources and data-driven config over long scripts and special-casing per grade.

## The docs are the source of truth

Read these before implementing anything; they override assumptions. When design and code disagree, design wins — change the code or raise the conflict, don't quietly diverge.

| File | Authority |
|---|---|
| `docs/design/glossary.md` | **Shared rules + the canonical code naming conventions.** Start here. Wins over grade docs on shared rules. |
| `docs/design/mvp.md` | Exact MVP scope and the suggested build order. |
| `docs/design/room-feel.md` | Camera, mouse and scoop feel with the real numeric values. **Wins over `level-1-room.md` on feel.** |
| `docs/design/style-and-music.md` | Per-grade visual style, music and sound. |
| `docs/design/level-{1..5}-*.md` | Per-grade (Place) specifics. |
| `docs/design/english-canon.md` | Fixed English wording / translation table. English is the source language. |
| `docs/story/story-bible.md` | Canon. `game-story.md`, `side-lines.md`, cutscene/scene files are the narrative. |

## Intended architecture (from `glossary.md` → "Godot naming")

One **`Gameplay`** scene renders **any** grade — grades are data, not separate scenes. Keep it that way.

- **Scenes:** `Boot`, `MainMenu`, `Gameplay`, `Cutscene`. The shop is part of room W, **not** an overlay.
- **Static data (`*Def`, `extends Resource`, `.tres`):** `GradeDef`, `RoomDef`, `ProductDef`, `SourceDef`, `UpgradeDef`, `BranchDef`, `BeatDef`. The word `Resource` is reserved for Godot's base class — never use it for a game concept.
- **Runtime state (two, keep them separate):**
  - `GradeState` — the current shift; **reset every grade**: tokens, stock, bought upgrade steps.
  - `ProfileState` — permanent: grades completed, shift counts, story scenes seen, secret pieces found.
- Numbers are GDScript 64-bit `float`; no big-number type — just a formatter (K, M, B…).
- Steam via **GodotSteam** (achievements, cloud saves).

### Invariants that shape the code (from `glossary.md` shared rules)

These are load-bearing; a change that breaks one is a design change, not a refactor:

- **Three rooms by compass:** Center/N = work, Left/W = shop (purchasing), Right/E = hand-in/dispatch. Navigation turns between them (right: N→E→S→W; left: N→W→S→E); missing rooms are skipped.
- **Commit is a lever** in room E — hand-in/dispatch/send is a lever pull, never a button.
- **Everything the player understands comes through the Visor** (bought in-game): balance, readings, Management's/PATCH's messages, all conversation text. **Before the Visor there is no HUD.** Nobody speaks in words (Management & PATCH mumble; the player reads meaning on the Visor); the player never speaks and has no reply choices.
- **Tokens** are the only currency — a word in text and a number on the Visor, never a physical object, never explained.
- Each grade: learn → improve → struggle → master → **key upgrade** (the most expensive buy, which ends the grade and triggers a Classification). ~36–40 purchases per grade; upgrades change how the place *looks*, not just numbers.
- Earlier grades don't keep running; **offline progress is minimal** by design.

## Tooling in this repo

### Controlling Godot — `godot-mcp` server (already configured)

90 tools, two tiers:

- **File-based tools work with no editor running** — `godot_write_scene`, `godot_write_script`, `godot_write_resource`, shaders, input map, audio buses, navigation, UI generation, procedural gen. Use these to build `.tscn`/`.gd`/`.tres` directly.
- **Live editor tools (`godot_editor_*`, runtime automation) require the AI Bridge addon enabled in a running Godot editor, then `godot_connect`** (port 6550). Currently **not connected** — nothing to attach to until the project is scaffolded and the editor is launched with the bridge.
- `godot_help` lists categories/workflows; `godot_connection_status` checks the live link.

### Local skills (`.claude/skills/`)

A full family of Godot skills is installed and auto-loads by topic — consult the matching one before non-trivial work in that area: `godot-nodes-scenes`, `godot-gdscript`, `godot-3d-essentials`, `godot-physics`, `godot-ui-control`, `godot-animation`, `godot-shaders`, `godot-resources`, `godot-signals-groups`, `godot-audio`, `godot-tilemap`, `godot-2d-movement`, `godot-export`, `godot-gdscript-headless-testing`. Plus `find-skills` for discovering more.

## Commands

> These apply once `project.godot` exists. Assumes `godot` (Godot 4) on PATH.

```bash
godot -e --path .                     # open the editor on this project
godot --path .                        # run the game
godot --path . scenes/Boot.tscn       # run a specific scene

# Headless tests — see the godot-gdscript-headless-testing skill for the runner;
# the runner must exit non-zero on failure so CI can gate. Typical shape:
godot --headless --path . -s res://tests/run_tests.gd
godot --headless --path . -s res://tests/run_tests.gd -- <test_name>   # single test

# Export (see the godot-export skill for presets / templates)
godot --headless --path . --export-release "Windows Desktop" build/poo-please.exe
```

There is no separate lint step; `godot_validate_script` / `godot_validate_scene` (MCP) check for errors — run them before wiring things up.
