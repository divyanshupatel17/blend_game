# AGENTS.md — Blend Game

Single source of truth for AI agents working in this repository. If any
other document conflicts with this file, this file wins.

## Repository overview

"Blend" is an original premium-quality 2D **portrait mobile game** for
Android (codename). The eventual game is a camouflage/hiding puzzle.
Development happens in phases; **do not build future phases** (new
gameplay systems, hunter AI changes, additional levels, shop, ads, login,
leaderboards, monetization, progression) **unless explicitly requested.**

Current status: **Phase 2** — one playable vertical slice: Home → Bedroom
(hide, camouflage by copying surface colors, timer/READY, hunter scan,
deterministic 0–100 score) → Result (local save of best/attempts/survives).
No ads/IAP/backend/multi-level yet.

Repository name: `blend_game` (all lowercase, snake_case). Single Godot
project, single git repository — do not create nested projects or repos.

## Architecture

See [docs/architecture.md](docs/architecture.md) for engine version,
autoloads, scoring system, and the current vertical slice. Read it before
making structural changes.

## Folder responsibilities

```
blend_game/
├── game/            Godot project root — open game/project.godot in Godot
│   ├── android/     Godot-generated Android export scaffolding (gitignored, regenerable)
│   ├── assets/      art/ audio/ fonts/ shaders/ — original assets only
│   ├── resources/   Shared .tres resources
│   ├── scenes/      boot/ ui/ game/ components/
│   ├── scripts/     core/ (autoloads, scoring) game/ (gameplay) ui/
│   ├── project.godot
│   ├── export_presets.cfg
│   ├── icon.svg / icon.svg.import
│
├── design/          Project IP — never delete without explicit confirmation
│   ├── identity/          Logos, brand marks
│   ├── app-icons/         Store/app icon source + exported PNG (icon.png)
│   ├── play-store/        Feature graphic and other store graphics (feature.png)
│   ├── screenshots/raw/   Unedited device captures
│   ├── screenshots/final/ Curated/cropped screenshots ready for the store listing
│   ├── mockups/           Design mockups
│   └── references/        Reference art/inspiration
│
├── docs/            architecture.md, release.md, privacy-policy.md (internal)
│   └── site/        Published to Pages: index.html -> /, privacy/ -> /privacy
├── .local/          Machine-local only — archive/ notes/ reports/ temp/ (gitignored, never pushed)
├── .github/         publish-site.yml — Pages publish only, never builds the game
├── AGENTS.md        This file
├── CLAUDE.md        Pointer to this file
├── README.md
├── LICENSE
└── .gitignore
```

## Godot version

**Godot 4.7 stable (Standard edition).** GDScript only — no C#, no external
frameworks, plugins, addons, Firebase, backend services, or third-party
dependencies without explicit approval. Compatibility (GL) renderer only.

## Export / build workflow

Full step-by-step process, signing checklist, and store-listing copy live in
[docs/release.md](docs/release.md). Summary: export a signed `.aab` (never a
debug `.apk`) from the Android preset in `game/export_presets.cfg`, increment
`version/code` every upload, and never commit build binaries — they belong
in `.local/archive/` locally, not in git.

## Coding conventions

- **Typed GDScript** wherever practical: typed vars, parameters, return
  types, `@onready var x: Label = ...`.
- Naming: `snake_case` files/functions/variables, `PascalCase`
  classes/nodes, `ALL_CAPS` constants. Scene file name matches its root
  script.
- One focused script per scene/component; avoid giant scripts.
- Reusable UI goes in `game/scenes/components/` + `game/scripts/ui/` with a
  `class_name`; don't duplicate widget logic across scenes.
- Avoid autoloads/singletons beyond `Game` and `Sfx` unless there is a
  proven cross-scene need.
- No hardcoded absolute paths in game logic — `res://` and `user://` only.
- Comments only where they explain non-obvious decisions.

## Mobile performance rules

- No unnecessary `_process`/`_physics_process` loops — prefer signals,
  tweens, and event-driven updates (e.g. react to `size_changed`, don't
  poll).
- Keep draw calls and overdraw low; no heavy particle systems in UI.
- Keep node counts lean; free temporary nodes when finished.

## Scene organization

- `game/scenes/boot/` — Phase 1 device-test scene (kept for debug builds).
- `game/scenes/ui/` — Home, Result, and other UI-only screens.
- `game/scenes/game/` — Bedroom level, hunter, player character.
- `game/scenes/components/` — Reusable widgets shared across scenes.
- Matching scripts live under the parallel path in `game/scripts/`.

## Asset organization

- `game/assets/` holds only original, in-engine assets (art, audio, fonts,
  shaders) actually imported by the Godot project.
- `design/` holds project IP not directly imported by Godot: source/export
  app icons, Play Store graphics, screenshots, mockups, and references.
  Treat everything here as valuable — never delete without explicit
  confirmation that it's an exact duplicate.
- Do not include image dimensions in filenames (`icon.png`, `feature.png`,
  `home-screen.jpg` — not `icon-512.png`).

## Naming conventions

- Repository, folders, and scripts: `snake_case`.
- Godot nodes and classes: `PascalCase`.
- Constants: `ALL_CAPS`.
- Design asset filenames: short, descriptive, no size suffixes (see Asset
  organization above).

## Important repository rules

- Keep only one Godot project and one git repository.
- Validate after every change: run the headless parse/import and boot
  checks in [docs/architecture.md](docs/architecture.md#validation-commands)
  and fix all script errors and broken resource paths before finishing.
- Never silently ignore errors — investigate and report them.
- Do not download or use copyrighted/random external assets; UI is built
  from Godot primitives or original assets.
- Do not claim Android testing succeeded unless the app actually launched
  on the connected device.
- Keep documentation minimal: only `README.md`, `docs/architecture.md`,
  `docs/release.md`, `docs/privacy-policy.md` are long-term
  documentation. Don't create new top-level docs files — extend an existing
  one instead.
- Inspect existing files before changing them; never delete working files
  without a clear reason.

## Things AI agents should never modify automatically

- **`.local/`** — machine-local workspace (archive/notes/reports/temp).
  Gitignored on purpose; never assume its contents are backed up, and never
  move project source or design IP into it without explicit instruction.
- **`design/`** — never delete or overwrite a design asset unless it is a
  confirmed exact duplicate; when in doubt, ask before removing.
- **`game/export_presets.cfg`** signing/package/version fields — bump
  `version/code` only as part of an explicit release task, never as a
  side effect of an unrelated change.
- **`.github/workflows/`** — CI configuration; changes affect the live
  GitHub Pages site publish (docs/site/). Confirm before editing.
- **`LICENSE`** — proprietary, all-rights-reserved by default; do not
  relicense or add open-source license text without explicit instruction.
- Do not re-introduce future-phase gameplay systems (see Repository
  overview) without an explicit request.
