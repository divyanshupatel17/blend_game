# Release Guide

How to build, sign, and publish a Blend release to Google Play.

## Current release configuration

Verify these in `game/export_presets.cfg` before every export:

- Package name: `com.divyanshupatel.blend`
- App name: `Blend Game`
- Version name: `0.1.0`
- Version code: `1`

## Build, sign, and export

1. Open `game/project.godot` in Godot 4.7 stable.
2. Go to `Project > Export` and select the Android preset.
3. Confirm the release keystore (not the debug keystore) is configured for signing.
4. Increase `version/code` before every upload; update `version/name` only for a visible version change.
5. Export a signed Android App Bundle (`.aab`) — not an `.apk` — to `.local/archive/`.
6. Confirm the project runs headless without script or resource errors before a final store build (see [architecture.md](architecture.md#validation-commands)).

## Signing checklist

Before exporting:

- The package name matches the published app.
- The release keystore and key alias are selected (never the debug keystore).
- `version/code` is higher than the last uploaded build.
- The export target is `.aab`, not `.apk`.

## What to upload to Google Play

Upload to the Production track in Google Play Console:

- The signed `.aab` file.
- App icon — `design/app-icons/icon.png`.
- Feature graphic — `design/play-store/feature.png`.
- Phone screenshots (2–8) — `design/screenshots/raw/` or curated versions in `design/screenshots/final/`.
- Privacy policy URL — publish [privacy-policy.html](privacy-policy.html) via GitHub Pages; keep [privacy-policy.md](privacy-policy.md) as the editable source.
- Release notes for the current version.

Never upload a debug `.apk`, unsigned export output, or a bundle with a stale `version/code`.

## Store listing copy

- App name: `Blend: Hide & Camouflage`
  - Alternatives: `Blend: Camouflage Puzzle`, `Blend: Hide in Plain Sight`, `Blend: Color Hide Puzzle`
- Short description: "Hide in plain sight, match your surroundings, and outsmart the hunter in a stylish camouflage puzzle game."
- Long description opening: "Blend is a portrait mobile puzzle game where you hide by copying the colors around you. Match surfaces, stay still, and survive the hunter scan in a clean, premium, mobile-first experience."
- Keyword themes: camouflage puzzle, hide in plain sight, portrait mobile game, color matching puzzle, hunter scan, stealth puzzle.
- Release note template: "Initial release of Blend: hide in plain sight, match your surroundings, and survive the hunter scan in a portrait mobile puzzle experience."

## App content declarations

For the current project state, the safest baseline is:

- No ads
- No sign-in
- No backend account system
- No data collection unless a future feature adds it

## Pre-upload checklist

1. Run the app once and confirm the main scene opens.
2. Build the signed `.aab` release.
3. Confirm the package name and `version/code` are correct.
4. Confirm store listing assets under `design/` are ready.
5. Verify the privacy policy URL is live.
6. Review the Data Safety form against what the app actually collects.
7. Upload the bundle to the Production track and roll out only after the listing, content, and data safety sections are complete.
