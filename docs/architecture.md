# Architecture

## Engine and project

- **Godot 4.7 stable (Standard edition)**, GDScript only, Compatibility (GL)
  renderer for broad Android support.
- Project root: `game/project.godot`.
- Reference design resolution **1080 x 1920** (portrait), stretch mode
  `canvas_items`, aspect `expand` — layouts tolerate 18:9 to 21:9 phones and
  tablets.

## Autoloads

Two autoloads only:

- **`Game`** — save data, last round result, fade scene transitions.
- **`Sfx`** — audio event + haptic hooks; silent when no `.ogg` files exist
  in `game/assets/audio/`.

Avoid adding further autoloads/singletons unless there is a proven
cross-scene need.

## Scoring

Camouflage scoring lives in `game/scripts/core/camo_score.gd` — deterministic
0–100 score, formula documented in-file.

## Current vertical slice

Home → Bedroom (hide, camouflage by copying surface colors, timer/READY,
hunter scan, deterministic score) → Result (local save of best score,
attempts, survives). The Phase 1 device-test scene remains at
`game/scenes/boot/boot_screen.tscn` (debug builds: F9 on the home screen; F12
resets save data; F10 in the bedroom toggles the score debug panel).

## Folder responsibilities

```
game/
  android/     Godot-generated Android export scaffolding (gitignored)
  assets/      art/ audio/ fonts/ shaders/ — original assets only
  resources/   Shared .tres resources
  scenes/      boot/ (debug device test)  ui/  game/  components/
  scripts/     core/ (autoloads, scoring)  game/ (gameplay)  ui/
```

- Reusable UI goes in `game/scenes/components/` + `game/scripts/ui/` with a
  `class_name`; don't duplicate widget logic across scenes.
- One focused script per scene/component; avoid giant scripts.
- No hardcoded absolute paths in game logic — `res://` and `user://` only.

## Validation commands

```powershell
$godot = "C:\APPS\Godot_v4.7-stable_win64.exe\Godot_v4.7-stable_win64.exe"
& $godot --path D:\Projects\Blend_game\game --headless --import        # reimport + surface resource errors
& $godot --path D:\Projects\Blend_game\game --headless --quit-after 3  # boot main scene, surface runtime errors
```

Run these after every change and fix all script errors and broken resource
paths before finishing.
