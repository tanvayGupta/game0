# Game-0

A minimalist, portrait-mode "Piano Tiles"-style arcade game built with **Godot 4**. Tiles fall down four lanes, and you tap each one before it leaves the screen. Tap closer to the hit line for bonus points. Miss a single tile and it's game over.

## Gameplay

- The board has **4 lanes**. A new tile spawns in a random lane every **0.82 s** and falls at **500 px/s**.
- **Tap / click a tile** to score it.
  - **+2 points** if the tile's centre is near the hit line (a "perfect" tap). The tile flashes antique white.
  - **+1 point** otherwise. The tile turns sky blue.
- If a tile reaches the bottom of the screen without being tapped, it's **game over**: the score resets and the scene reloads.
- Works with both mouse (left click) and touch input.

### Scoring detail

The hit line sits at **75%** of the viewport height. A tap scores 2 points if the distance between the tile's centre and the hit line is within **13%** of the viewport height; otherwise it scores 1.

## Project structure

```
res://
├── scenes/
│   ├── game.tscn      # Main scene: background, lanes, tile container, HUD
│   ├── tile.tscn      # A single falling tile (ColorRect)
│   └── hud.tscn       # Score panel at the top of the screen
└── scripts/
    ├── game.gd        # Spawns tiles on a timer, handles game over
    ├── tile.gd        # Falling, input handling, scoring, miss detection
    ├── hud.gd         # Updates the score label
    └── global.gd      # Autoload: score state and tunable constants
```

### Scene overview

**`game.tscn`** (root: `Control`, 720×1280)
- `Background`: full-screen `ColorRect`
- `Board/Lanes`: an `HBoxContainer` with four `ColorRect` lanes (alternating tints)
- `TileContainer`: container for tiles
- `Hud`: instance of `hud.tscn`, drawn on top (`z_index = 1`)

**`tile.tscn`** (root: `ColorRect`, 180×300)
Connects its own `gui_input` signal to `_on_gui_input`.

**`hud.tscn`** (root: `Control`)
A top `Panel` (100 px tall) with a gradient overlay and a centred `ScoreLabel`.

### Scripts

| Script | Responsibility |
| --- | --- |
| `game.gd` | Accumulates `delta` and spawns a tile every `spawn_interval`. Tiles are placed at `x = lane * 180`, `y = -300`. `game_over()` resets the score and reloads the scene. |
| `tile.gd` | Moves down each frame. On tap, marks itself clicked, computes accuracy, awards points and recolours itself. If it leaves the screen unclicked, calls `game_over()` on its parent. |
| `hud.gd` | Connects to `Global.score_changed` and updates the label text. |
| `global.gd` | Autoload singleton holding `score`, `hitZonerelative` (0.75) and `fall_speed` (500), plus `add_score()` / `reset_score()` and the `score_changed` signal. |

## Getting started

### Requirements

- [Godot 4.x](https://godotengine.org/download) (the scene files use format 3, so 4.4 or newer is recommended)

### Setup

1. Clone or download the project and open it in Godot.
2. Make sure the folder layout matches the paths above (`res://scenes/` and `res://scripts/`).
3. **Register the autoload:** go to *Project → Project Settings → Globals (Autoload)*, add `res://scripts/global.gd`, and name it **`Global`** (the name matters, since other scripts reference `Global` directly).
4. Set `res://scenes/game.tscn` as the main scene.
5. Under *Display → Window*, set the viewport size to **720 × 1280** and the stretch mode to your preference (e.g. `canvas_items`) for portrait play.
6. Press **F5** to run.

## Configuration

Gameplay can be tuned without touching the logic:

| Setting | Location | Default | Effect |
| --- | --- | --- | --- |
| `spawn_interval` | `game.gd` (exported) | `0.82` | Seconds between tile spawns |
| `fall_speed` | `global.gd` | `500.0` | Tile fall speed in px/s |
| `hitZonerelative` | `global.gd` | `0.75` | Vertical position of the hit line (fraction of screen height) |
| `accuracy_ratio` | `tile.gd` (exported) | `0.13` | Size of the "perfect" window (fraction of screen height) |

## Known limitations and ideas

- Lane width (`180`) and tile height (`300`) are hardcoded, so the game assumes a 720-wide viewport.
- The hit-zone visual in `game.gd` (`update_layout`) is commented out, so there is currently no on-screen marker for the hit line.
- Difficulty is constant. Possible extension: speed up `fall_speed` and shorten `spawn_interval` as the score grows.
- No high-score persistence, game-over screen, audio or particle feedback yet.
- A leftover `print(global_position.y)` debug line in `tile.gd` can be removed.

## License

None
