# Out of Office 🎯

A casual, low-pressure microgame for office workers seeking a 2–3 minute mental break.

> **Emotional Tone**: Relaxed, slightly playful. The player should feel like they're mentally checking out — not competing.

## 🎮 Gameplay

**Paper Toss** — Your first (and only, for now) minigame:
- Drag to aim and set throw power
- Avoid a fan obstacle that pushes your paper
- Land in the trash bin to score
- Track your high score

## ✨ Features

- ✅ **Instant playability** — 2 seconds to start playing (no loading screens)
- ✅ **Browser-ready** — Web export via Godot's HTML5 renderer
- ✅ **No backend, no accounts** — Pure client-side, ConfigFile persistence
- ✅ **Programmatic visuals** — No art assets required; ready for replacement
- ✅ **Smooth transitions** — 0.4s fade effects between scenes
- ✅ **Physics-driven** — RigidBody2D trajectory with fan wind obstacles
- ✅ **Save system** — High scores persist via IndexedDB (web) or local config

## 🛠️ Tech Stack

| Component | Choice | Reason |
|-----------|--------|--------|
| **Engine** | Godot 4.3+ | Lightweight, web-native, GDScript |
| **Language** | GDScript only | Single-language codebase, no C# complexity |
| **Export** | HTML5 (gl_compatibility) | Chrome/Firefox compatible, minimal footprint |
| **Persistence** | ConfigFile → IndexedDB | No server needed, works offline |
| **Visuals** | Programmatic (ColorRect, Polygon2D) | Fast iteration, easy art swap |

## 📁 Project Structure

```
Out of Office/
├── README.md                           ← You are here
├── PROJECT_CONTEXT.md                  ← Detailed architecture & design rules
├── project.godot                        ← Godot manifest + autoload registrations
├── export_presets.cfg                   ← Web export config
│
├── scenes/
│   ├── main.tscn                        ← Root shell (permanent)
│   ├── office/
│   │   └── office_scene.tscn            ← Hub with character & trash bin
│   ├── minigames/
│   │   └── paper_toss.tscn              ← Paper Toss game scene
│   └── ui/
│       ├── hud.tscn                     ← Score/result overlay
│       └── transition.tscn              ← Fade effect overlay
│
├── scripts/
│   ├── managers/
│   │   ├── game_manager.gd              ← Scene lifecycle (office ↔ minigame)
│   │   ├── minigame_manager.gd          ← Launch/teardown minigames
│   │   ├── save_manager.gd              ← High score persistence
│   │   ├── audio_manager.gd             ← SFX/music (placeholder)
│   │   └── logger.gd                    ← Debug logging utility
│   ├── objects/
│   │   ├── character.gd                 ← Office character idle animation
│   │   ├── trash_bin_interactable.gd    ← Clickable trash bin
│   │   ├── paper_ball.gd                ← Drag input, arc preview, physics
│   │   └── fan_obstacle.gd              ← Rotation + wind force Area2D
│   └── ui/
│       ├── hud.gd                       ← Score display, result panel
│       └── transition.gd                ← Fade in/out tween
│
├── assets/
│   ├── audio/                           ← (empty at MVP — .ogg files go here)
│   └── fonts/                           ← (empty at MVP — .ttf files go here)
│
└── build/                               ← Web export output (not in repo)
```

## 🚀 Quick Start

### Prerequisites
- **Godot 4.3+** ([download](https://godotengine.org/))
- **Git** for version control

### Installation & Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/Leroyjd123/OOOGame.git
   cd OOOGame
   ```

2. **Open in Godot**
   - Launch Godot 4.3+
   - Select "Import" → navigate to `project.godot`
   - Click "Import & Edit"

3. **Verify autoloads** (Godot UI: Project → Project Settings → Autoload)
   - `GameLogger` → `res://scripts/managers/logger.gd`
   - `SaveManager` → `res://scripts/managers/save_manager.gd`
   - `AudioManager` → `res://scripts/managers/audio_manager.gd`
   - `MinigameManager` → `res://scripts/managers/minigame_manager.gd`
   - `GameManager` → `res://scripts/managers/game_manager.gd`

4. **Playtest**
   - Press `F5` (or click Play) to run from Godot
   - Drag a paper ball, throw it, try to land in the bin
   - Tune physics in `paper_ball.gd` `@export` variables as needed

### Web Export

1. **Install export template** (Godot UI: Project → Install Missing HTML5 Template)
2. **Export** (Project → Export → HTML5 → Export Project)
3. **Serve** — Use a local server (e.g., Python `http.server`)
   ```bash
   cd build
   python -m http.server 8000
   ```
4. **Visit** — Open `http://localhost:8000` in your browser

## 🎯 Design Philosophy

### MVP Scope (Intentionally Small)
- **One scene**: Office hub
- **One minigame**: Paper Toss
- **One obstacle**: Fan wind
- **One save**: High score per minigame

**Future features are documented but NOT implemented.**

### Core Principles

| Principle | Why |
|-----------|-----|
| **No backend** | Keeps project lightweight, playable offline |
| **No accounts** | Lower friction, instant play |
| **Low-pressure UX** | Mental break, not competition |
| **Programmatic visuals** | Fast iteration, easy art swap |
| **Browser-first** | Accessible, no install friction |
| **Signal-driven** | Clean scene separation, testable logic |

## 📝 Autoload Architecture

All persistent systems are **singletons** (autoloads) registered in `project.godot`:

| Manager | Responsibility |
|---------|-----------------|
| **SaveManager** | ConfigFile persistence, high score get/set |
| **AudioManager** | SFX and music playback (placeholder at MVP) |
| **MinigameManager** | Minigame instantiation, teardown, signal wiring |
| **GameManager** | Scene lifecycle (office ↔ minigame) |

**Registration order matters** — SaveManager and AudioManager must load before MinigameManager and GameManager.

## 🔄 Signal Flow: Enter Paper Toss

```
User clicks trash bin
  ↓
TrashBin.interacted signal
  ↓
MinigameManager.start_paper_toss()
  ↓
Transition.fade_out()
  ↓
OfficeScene.hide()
  ↓
PaperToss instantiated and added to root
  ↓
[Player throws papers]
  ↓
PaperToss emits game_over(score: int)
  ↓
SaveManager.set_high_score("paper_toss", score)
  ↓
GameManager.return_to_office()
  ↓
MinigameManager.cleanup_minigame()
  ↓
Transition.fade_out()
  ↓
PaperToss.queue_free()
  ↓
OfficeScene.show()
  ↓
Transition.fade_in()
```

## 🎨 Physics & Visuals

### Paper Ball Physics
- **Type**: RigidBody2D (can_sleep=false)
- **Launch**: `apply_central_impulse()` from drag distance
- **Trajectory Preview**: Euler integration (dt=0.05s, 24 steps) — intentionally approximate, fan excluded

### Fan Obstacle
- **Type**: Area2D with gravity override
- **Wind Force**: `gravity_direction = Vector2(1,0)`, `gravity = 220` (tunable)
- **Visuals**: Rotating blades (Polygon2D)

### Visuals Policy
All MVP visuals are **programmatic** (ColorRect, Polygon2D).  
When art assets are ready:
1. Replace Polygon2D/ColorRect nodes with Sprite2D nodes
2. Scene hierarchy remains unchanged
3. No script modifications needed

## 📋 Coding Standards

- ✅ **Typed GDScript** — `var x: float = 0.0` (not `var x = 0.0`)
- ✅ **`@export` for tuneables** — No magic numbers in logic
- ✅ **Signal connections in `_ready()`** — Not via editor inspector
- ✅ **One responsibility per script** — Keep classes focused
- ✅ **Early returns** — Avoid deeply nested conditions
- ✅ **Minimal comments** — Only non-obvious WHY, not WHAT

## 🧩 Adding New Minigames

Want to expand? Follow this pattern:

1. **Create scene** — `scenes/minigames/your_game.tscn`
   - Root node emits `signal game_over(score: int)`

2. **Add manager method** — In `minigame_manager.gd`
   ```gdscript
   var YourGame = preload("res://scenes/minigames/your_game.tscn")
   
   func start_your_game() -> void:
       # Same pattern as start_paper_toss()
       pass
   ```

3. **Add interactable** — Add a desk object in `office_scene.tscn`
   - Connect its `interacted` signal to `MinigameManager.start_your_game()`

4. **Track score** — Use the save system
   ```gdscript
   SaveManager.set_high_score("your_game_key", score)
   ```

No SaveManager changes needed — it handles any minigame key automatically.

## 🐛 Debugging

Enable verbose logging by checking the GameLogger output panel in Godot (View → Output).

Key log points:
- Minigame startup/teardown
- Score saves
- Scene transitions
- Signal connections

## 🔧 Tunable Values

All physics and gameplay feel are controlled via `@export` variables:

**paper_ball.gd**
- `launch_force_scale` — How far throw distance translates to velocity
- `arc_preview_steps` — Number of arc preview segments
- `arc_preview_dt` — Time step for arc preview calculation

**fan_obstacle.gd**
- `wind_force` — Area gravity strength
- `rotation_speed` — Blade rotation speed

**paper_toss.tscn**
- Floor Y position
- Bin position and size
- Fan position

Try adjusting these values during playtest to find the feel that works best.

## 📦 Distribution

### Building for Web

```bash
# In Godot UI
Project → Export → HTML5 → Export Project

# Deploy the build/ folder to any static host
```

The exported HTML5 build is:
- ✅ Standalone (no backend needed)
- ✅ Works offline (saves via IndexedDB)
- ✅ Minimal footprint (<10MB gzipped, typically)

## 📚 Documentation

- **[PROJECT_CONTEXT.md](PROJECT_CONTEXT.md)** — Detailed architecture, design rules, development log
- **README.md** — This file; quick start and overview

## 🤝 Contributing

This is a personal project, but if you'd like to fork and extend:

1. Read [PROJECT_CONTEXT.md](PROJECT_CONTEXT.md) for design rules
2. Follow the [Coding Standards](#coding-standards)
3. Keep MTV scope tight — resist feature creep
4. Update PROJECT_CONTEXT.md after meaningful changes

## 📜 License

[Add your preferred license here — e.g., MIT, GPL-3.0, etc.]

## 🙋 Support & Feedback

For issues, suggestions, or questions:
- 📧 Email: leroy.social@gmail.com
- 🐙 GitHub Issues: [Create an issue](https://github.com/Leroyjd123/OOOGame/issues)

---

**Happy relaxing! 🎮✨**

*Out of Office is a casual game designed for mental breaks. No pressure, no score anxiety — just a few minutes to check out.*
