# Claude Development Guide for Out of Office

> **READ THIS BEFORE STARTING ANY DEVELOPMENT WORK**

This file documents the project context, architecture decisions, and rules for future AI-assisted development.

---

## Project Overview

**Out of Office** is a casual, low-pressure Godot 4.3+ microgame for office workers seeking 2–3 minute mental breaks. The game is **browser-first**, client-only, and uses **programmatic visuals** (no art assets required).

**Current Status**: MVP complete with one minigame (Paper Toss), ready for playtesting and expansion.

---

## Core Design Philosophy

### MVP Scope (Intentionally Tiny)
- **One scene**: Office hub
- **One minigame**: Paper Toss
- **One obstacle**: Fan wind
- **One save**: High score per minigame

**DO NOT add features unless explicitly requested.** Future features are documented in `PROJECT_CONTEXT.md` but should NOT be implemented proactively.

### Emotional Tone
- Relaxed, slightly playful
- Player should feel like they're checking out — NOT competing
- Low-pressure UX: no timers, no fail states, no punishment for missing

### Constraints That Matter
1. **No backend, no accounts** — Keep lightweight, offline-capable
2. **Browser-first** — All features must work in HTML5 export (Chrome, Firefox)
3. **Programmatic visuals** — ColorRect and Polygon2D only; swap for Sprite2D when art ready
4. **Scene lifecycle** — Never call `change_scene_to_file()`; always use MinigameManager
5. **Signal-driven** — Clean separation via signals; avoid direct references between scenes

---

## Architecture at a Glance

### Autoloads (Singletons)
Order matters — this is how they're registered in `project.godot`:

| Name | Path | Responsibility |
|------|------|-----------------|
| `GameLogger` | `scripts/managers/logger.gd` | Debug logging (view via Godot output panel) |
| `SaveManager` | `scripts/managers/save_manager.gd` | High score persistence (ConfigFile → IndexedDB) |
| `AudioManager` | `scripts/managers/audio_manager.gd` | SFX/music playback (placeholder at MVP) |
| `MinigameManager` | `scripts/managers/minigame_manager.gd` | Minigame launch/teardown, signal wiring |
| `GameManager` | `scripts/managers/game_manager.gd` | Scene lifecycle (office ↔ minigame) |

**SaveManager and AudioManager must load BEFORE MinigameManager and GameManager.**

### Scene Structure
```
main.tscn (root, never reloaded)
├── TransitionLayer (CanvasLayer, layer=10)
│   └── Transition (fade in/out controller)
└── [Runtime: OfficeScene OR PaperToss]
```

- `main.tscn` is the **permanent shell** — never unloaded
- Office scene and minigame scenes are **added/removed at runtime**
- `TransitionLayer` always sits on top (layer 10) for fades

### Signal Flow Example: Enter Paper Toss

```
User clicks trash bin
  → TrashBin.interacted
    → MinigameManager.start_paper_toss()
      → Transition.fade_out()
      → OfficeScene.hide()
      → PaperToss instantiated
      → PaperToss.game_over(score)
        → SaveManager.set_high_score("paper_toss", score)
        → GameManager.return_to_office()
          → MinigameManager.cleanup_minigame()
            → Transition.fade_out()
            → PaperToss.queue_free()
            → OfficeScene.show()
            → Transition.fade_in()
```

---

## Critical Files & What They Do

| File | Role | Touches |
|------|------|--------|
| `project.godot` | Autoload registration, viewport size, export settings | **Only when adding new autoloads** |
| `PROJECT_CONTEXT.md` | Detailed architecture, design rules, dev log | **After every meaningful session** |
| `scripts/managers/game_manager.gd` | Office ↔ Minigame scene swaps | **When adding new minigames** |
| `scripts/managers/minigame_manager.gd` | Minigame instantiation, teardown, signal wiring | **When adding new minigames** |
| `scripts/managers/save_manager.gd` | High score get/set (works for any minigame key) | **Rarely — already generic** |
| `scenes/office/office_scene.tscn` | Office hub, interactable objects | **When adding desk mini-interactions** |
| `scenes/minigames/paper_toss.tscn` | Paper Toss game (self-contained) | **When tuning physics/feel** |

---

## Coding Standards (Enforce These)

### GDScript Style
- ✅ **Typed variables**: `var x: float = 0.0` (not `var x = 0.0`)
- ✅ **`@export` for all tuneable values** — No magic numbers in logic
- ✅ **Signal connections in `_ready()`** — Not via editor (for clarity)
- ✅ **Early returns** — Avoid deeply nested conditions
- ✅ **One responsibility per script** — Keep classes focused

### Comments
- ✅ **No comment** by default
- ✅ **Only comment non-obvious WHY** — Not WHAT the code does
- ✅ **Single-line comments only** — No multi-paragraph docstrings

### Physics & Visuals
- ✅ **RigidBody2D** for dynamic objects (paper balls)
- ✅ **StaticBody2D** for floor
- ✅ **Area2D** for triggers (wind, bins)
- ✅ **ColorRect/Polygon2D** for MVP visuals — will be replaced with Sprite2D

---

## Adding a New Minigame (Step-by-Step)

1. **Create the scene**
   - Path: `scenes/minigames/your_game.tscn`
   - Root node must emit: `signal game_over(score: int)`
   - Make it self-contained (no external references)

2. **Add to MinigameManager**
   ```gdscript
   var YourGame = preload("res://scenes/minigames/your_game.tscn")
   
   func start_your_game() -> void:
       MinigameManager.teardown_current_minigame()
       Transition.fade_out()
       OfficeScene.hide()
       var game = YourGame.instantiate()
       get_tree().root.add_child(game)
       game.game_over.connect(GameManager.return_to_office)
       Transition.fade_in()
   ```

3. **Wire up the trigger in OfficeScene**
   - Add a clickable object (e.g., a desk)
   - Connect its `interacted` signal to `MinigameManager.start_your_game()`

4. **Track the score**
   ```gdscript
   SaveManager.set_high_score("your_game_key", score)
   ```

---

## Web Export Checklist

Before marking a feature complete:

- [ ] Playtest in Godot (F5)
- [ ] Export to HTML5 (Project → Export → HTML5)
- [ ] Test in Chrome (web export)
- [ ] Test in Firefox (web export)
- [ ] Test on mobile browser (touch input if applicable)
- [ ] Verify saves persist (reload page)
- [ ] Check console for JS errors (F12 DevTools)

---

## Performance & Browser Compatibility

- **No heavy shaders** at MVP
- **No particle systems** at MVP
- **Minimal asset sizes** — No >100MB assets
- **gl_compatibility renderer** — Ensures broad browser support (not native)
- **IndexedDB for saves** — Works offline, respects storage quotas

---

## Debugging

### Enable Logging
```gdscript
GameLogger.log("your message")  # Appears in Godot Output panel
```

**Key logging points already in place:**
- Minigame startup/teardown
- Score saves
- Scene transitions
- Signal connections

### Test in Web
```bash
# In build/ folder after export
python -m http.server 8000

# Visit http://localhost:8000
# Open DevTools (F12) → Console for errors
```

---

## Physics Tuning

All physics are tunable via `@export` variables. Don't hardcode values.

**paper_ball.gd**
- `launch_force_scale` — Drag distance → velocity multiplier
- `arc_preview_steps` — Trajectory segments
- `arc_preview_dt` — Preview time step

**fan_obstacle.gd**
- `wind_force` — Area gravity strength (affects paper trajectory)
- `rotation_speed` — Blade rotation speed (visual feedback)

**Tested values (as of last session):**
- `launch_force_scale`: ~1.5–2.0
- `wind_force`: ~220
- `rotation_speed`: ~4–6 rad/s

---

## Deployment

### Web Export
1. File → Export Project → HTML5
2. Upload `build/` folder to static host (GitHub Pages, Netlify, etc.)
3. Saves work offline via IndexedDB

### Desktop Export (Future)
Godot can export to Windows/Mac/Linux if needed later.

---

## Documentation Maintenance

### After Every Session
Update `PROJECT_CONTEXT.md`:
1. Add a row to the Development Log table
2. Record what was completed
3. Record any user feedback that changed direction
4. Record architectural decisions and WHY
5. Update the "Pending Tasks" column

Format:
```markdown
| 2026-06-28 | Claude Haiku 4.5 | abc1234 | Feature X, feature Y | Feedback Z | Decision Q | Task 1, Task 2 |
```

---

## Rules: Do NOT Violate These

### Scope Rules
- ❌ Do NOT add backend systems, databases, or APIs
- ❌ Do NOT add multiplayer or networking
- ❌ Do NOT add monetization, ads, or IAP
- ❌ Do NOT add progression systems, currencies, or achievements (yet)
- ❌ Do NOT add mobile-specific input (touch) until explicitly requested
- ❌ Do NOT expand beyond the MVP scope without permission

### Architecture Rules
- ❌ Never call `change_scene_to_file()`
- ❌ Never directly reference scenes across minigames
- ❌ Never duplicate logic between singletons
- ❌ Never hardcode physics values (use `@export`)
- ❌ Never add heavy shaders or particles at MVP

### Browser Compatibility
- ❌ Never assume desktop-only features
- ❌ Never require more than 100MB memory
- ❌ Never use features unavailable in gl_compatibility renderer
- ❌ Test in Chrome and Firefox before marking done

---

## Quick Decisions & Tradeoffs (For Context)

| Decision | Why | Tradeoff |
|----------|-----|----------|
| Godot 4.3+ (not 3.x) | Modern, better web support | Harder to find beginner tutorials |
| GDScript (not C#) | Single language, simpler | Less external library ecosystem |
| Programmatic visuals (not art) | Fast iteration, instant playable | Needs artist swap later |
| ConfigFile (not SQLite) | No server, works offline | Smaller data capacity |
| IndexedDB (not localStorage) | Better persistence, larger quota | Cross-origin iframe edge cases |
| Show/hide scenes (not reload) | Faster transitions, state preservation | Needs careful signal cleanup |
| Autoloads (not service locator) | Simple, centralized | Risk of hidden dependencies |

---

## Resources

- **[README.md](README.md)** — Quick start, feature overview
- **[PROJECT_CONTEXT.md](PROJECT_CONTEXT.md)** — Detailed architecture, design rules
- **Godot Docs** — [godotengine.org](https://godotengine.org/)
- **GDScript Guide** — [docs.godotengine.org/gdscript](https://docs.godotengine.org/)

---

## Contact & Questions

- **Author**: Leroy Joyce Dsouza
- **Email**: leroy.social@gmail.com
- **GitHub**: [Leroyjd123/OOOGame](https://github.com/Leroyjd123/OOOGame)

---

**Last updated**: 2026-06-28  
**MVP Status**: Complete, ready for playtesting and expansion

---

*When in doubt, refer to this document first. If something isn't documented, it's probably out of scope.*
