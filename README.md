# Blend (codename)

An original premium 2D portrait mobile game for Android, built with
**Godot 4.7** and **GDScript**. The eventual game is a camouflage/hiding
puzzle — currently in **Phase 2: playable vertical slice**.

## Status — Phase 2

- One playable vertical slice: Home → Bedroom (hide, camouflage by copying
  surface colors, timer/READY, hunter scan, deterministic 0–100 score) →
  Result (local save of best score, attempts, survives).
- Portrait-first, 1080 x 1920 reference resolution, scaling responsively
  across phone aspect ratios (Compatibility renderer).
- Safe-area-aware UI root (notches / punch-holes / gesture bars).
- No ads, IAP, backend, login, or multi-level content yet.

## Getting started

1. Install Godot 4.7 stable (Standard edition).
2. Open `game/project.godot` in the Godot Project Manager.
3. Press **F5** (Run Project) — the home screen should appear in a portrait
   window. Desktop mouse and Android touch input both work.

Debug builds: **F9** on the home screen opens the Phase 1 device-test scene,
**F12** resets save data, **F10** in the bedroom toggles the score debug
panel.

## Repository layout

| Path | Contents |
| --- | --- |
| `game/` | Godot project root (open `game/project.godot`) |
| `design/` | App icon, Play Store graphics, screenshots, mockups, references |
| `docs/` | Architecture notes, release/publishing guide, privacy policy source |
| `docs/site/` | Published to GitHub Pages: `/` and `/privacy` |
| `.local/` | Machine-local workspace — archive, reports, scratch, temp (gitignored) |

See [AGENTS.md](AGENTS.md) for the full architecture, coding conventions,
and rules AI agents must follow when working in this repository.
