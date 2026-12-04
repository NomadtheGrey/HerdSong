# HerdSong

A small, vulnerable alien survives a hostile planet by befriending
and riding massive, docile megafauna, using their natural behaviors
to ward off predators. Your power is borrowed.

Godot 4.7, GDScript, solo development. Working title — Adam may
revisit the name.

## Pinned rulings that govern this scaffold

- **First companion is Pupback-scale** — dog-sized or smaller.
- **Painterly low-poly savanna** for the visual direction.
- **Camera is overhead AND over-shoulder**, one keypress swaps.
- **Input: keyboard/mouse + gamepad + phone/touch.** Gamepad is a PC
  peripheral; touch is a phone input. No console build (re-pin,
  2026-12-04). All input goes through named actions in
  `project.godot` — no gameplay code reads raw keys.
- **Names rule:** every species, biome, predator, and rider name
  lives in `systems/game_names.gd`. A hard-coded name is a bug.
- **Main is wiring only.** `main.gd` holds refs, listeners, and
  composition — never game logic or world state.

## Layout

- `main.tscn` / `main.gd` — the main scene, wiring only.
- `player/` — the little alien and its controls.
- `creatures/` — megafauna: families, behaviors, trust.
- `world/` — the savanna, biomes, weather, camp.
- `ui/` — HUD, prompts, body-language UI.
- `systems/` — shared rules: names, saves, input helpers.

## How to run

Open the project in Godot 4.7 and run the main scene (F6), or
`Godot --headless --quit-after 90` for the headless boot check.
The scaffold boots to an empty lit scene — the greybox landings
build from here.

## Status

Scaffold only (2026-12-04). No repo yet — Adam creates it.
Greybox steps 2–7 (ground/sky, player, Pupback, kneel, predator)
are queued, not started.
