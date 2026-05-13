# Out of Office — Project Context

> **AI Agent Rule:** Read this entire document before performing any development work.  
> Update it after any meaningful change.

---

## Purpose & Philosophy

A casual browser-based microgame for office workers wanting a 2–3 minute mental break.  
Emotional tone: relaxed, slightly playful, low-pressure.  
The player should feel like they're mentally checking out — not competing.

**MVP scope is intentionally tiny.** One scene. One minigame. One obstacle. One save.  
Future features exist — do NOT implement them until explicitly requested.

---

## Tech Stack

- **Engine:** Godot 4.3+
- **Language:** GDScript only (no C#)
- **Export:** Web/HTML5 (renderer: gl_compatibility)
- **No backend, no multiplayer, no monetization, no accounts**

---

## Scene Architecture

```
Root (scenes/main.tscn)
├── TransitionLayer (CanvasLayer, layer=10)
│   └── Transition  [scripts/ui/transition.gd]
│
└── [GameManager adds at runtime:]
    └── OfficeScene  (scenes/office/office_scene.tscn)
        OR
    └── PaperToss    (scenes/minigames/paper_toss.tscn)
```

- `main.tscn` is the permanent shell — never reloaded
- Office scene and minigame scenes are added/removed as children of root at runtime
- `TransitionLayer` always sits on top (layer 10) for fade effects

---

## Autoloads (Singletons)

| Name | Path | Role |
|------|------|------|
| `SaveManager` | scripts/managers/save_manager.gd | ConfigFile persistence (IndexedDB on web) |
| `AudioManager` | scripts/managers/audio_manager.gd | SFX/music (placeholder at MVP) |
| `MinigameManager` | scripts/managers/minigame_manager.gd | Launch / teardown minigames |
| `GameManager` | scripts/managers/game_manager.gd | Owns scene lifecycle, initial office load |

Registration order matters — SaveManager and AudioManager must be registered before MinigameManager and GameManager.

---

## Signal Flow

```
TrashBin.interacted
  → MinigameManager.start_paper_toss()
    → Transition.fade_out()
    → OfficeScene.hide()
    → PaperToss instantiated → added to root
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

## Physics Design

| Object | Node Type | Notes |
|--------|-----------|-------|
| PaperBall | RigidBody2D | `can_sleep=false`, launched via `apply_central_impulse` |
| Fan wind | Area2D | `gravity_space_override=SPACE_OVERRIDE_COMBINE`, `gravity_direction=Vector2(1,0)`, `gravity=220` |
| Floor | StaticBody2D | WorldBoundaryShape2D at y=720 |
| Bin scoring | Area2D | `body_entered` signal checks if body is PaperBall |

Trajectory preview uses Euler integration (dt=0.05s, 24 steps) — intentionally approximate. Fan force excluded from preview by design.

---

## Save System

- **Backend:** `ConfigFile` → `user://save_data.cfg`
- **Web mapping:** Godot maps `user://` to IndexedDB in browser
- **Fallback:** JavaScriptBridge `localStorage` (for cross-origin iframe edge cases)
- **Keys stored:** `player/high_score_paper_toss` (int)
- No cloud save, no accounts

---

## Visuals Policy

All MVP visuals are **programmatic** — ColorRect, Polygon2D, ColorRect nodes only.  
No image files required to open or run the project.  
When art assets are ready, replace the Polygon2D/ColorRect nodes with Sprite2D nodes — the scene hierarchy stays the same.

---

## Adding New Minigames

1. Create scene in `scenes/minigames/` with `signal game_over(score: int)` on the root
2. Add a `preload()` and launch method in `minigame_manager.gd`
3. Add an interactable node in `office_scene.tscn` that emits `interacted` signal
4. Connect the interactable's `interacted` to the new launch method in `MinigameManager.register_office_scene()`
5. Use `SaveManager.set_high_score("your_minigame_key", score)` — no SaveManager code change needed

---

## File Map

```
project.godot                        — Project manifest, autoload registrations
PROJECT_CONTEXT.md                   — This file

scenes/
  main.tscn                          — Root shell with TransitionLayer
  office/
    office_scene.tscn                — Office hub scene
  minigames/
    paper_toss.tscn                  — Paper Toss minigame
  ui/
    hud.tscn                         — Score/throws/result overlay
    transition.tscn                  — Fade overlay

scripts/
  managers/
    game_manager.gd                  — Scene lifecycle
    minigame_manager.gd              — Minigame launch/teardown, signal wiring
    save_manager.gd                  — High score persistence
    audio_manager.gd                 — SFX/music (placeholder)
  objects/
    character.gd                     — Office character idle animation
    trash_bin_interactable.gd        — Hover + click → interacted signal
    paper_ball.gd                    — Drag input, arc preview, physics launch
    fan_obstacle.gd                  — Blade rotation + Area2D wind force
  ui/
    hud.gd                           — Score display, result panel
    transition.gd                    — Fade in/out tween

assets/
  audio/                             — (empty at MVP — add .ogg files here)
  fonts/                             — (empty at MVP — add .ttf files here)

export_presets.cfg                   — Web export configuration
build/                               — Web export output directory
```

---

# Rules

## 1. Scope Rules

- Do NOT add backend systems, databases, or APIs
- Do NOT add multiplayer or networking
- Do NOT add monetization, ads, or IAP
- Do NOT add progression systems, currencies, or achievements (yet)
- Do NOT add mobile-specific input (touch gestures) until explicitly requested
- MVP remains intentionally small — resist feature creep

## 2. Architecture Rules

- Desk objects must be self-contained interactable components with an `interacted` signal
- Minigames must be isolated scenes with a `game_over(score: int)` signal
- Singletons (autoloads) own their domain — do not duplicate logic across systems
- Scene transitions must go through `MinigameManager` — never call `change_scene_to_file()`
- `GameManager` owns scene lifetime; `MinigameManager` owns minigame logic
- Keep browser-first compatibility: test all features in web export

## 3. Coding Standards

- Use `@export` vars for all tuneable values — no magic numbers in logic
- Use typed GDScript: `var x: float = 0.0` not `var x = 0.0`
- Signal connections via `.connect()` in `_ready()` — not via editor inspector (for clarity)
- Keep scripts focused: one responsibility per script
- Avoid deeply nested conditions — use early returns
- Comment only non-obvious WHY, not what the code does

## 4. Design Rules

- Minimal animation — suggest state, don't over-animate
- Muted, soft color palette (see office_scene.tscn colors as reference)
- Transitions must be smooth (0.4s fade) — no abrupt cuts
- Prioritize tactile feel over visual complexity
- Clean visual hierarchy — game objects readable at a glance

## 5. UX Rules

- Game must be playable within 2 seconds of loading (no loading screens)
- Avoid modal menus — keep interruptions minimal
- Interactions must be immediately obvious (hover feedback required)
- Low-pressure tone: no countdown timers, no fail states with punishment
- "Drag to throw" hint visible on first throw only

## 6. Performance Rules

- Web export is the primary target — test on Chrome/Firefox
- No heavy shaders, no particle systems at MVP
- Keep asset sizes minimal
- Avoid `_process()` for things that can use signals

## 7. Documentation Rules

- Update `PROJECT_CONTEXT.md` after any meaningful implementation session
- Add a Development Log entry for every session (see table below)
- Record architectural decisions and their reasons
- Record user feedback that changed direction
- Keep "Pending Tasks" column current

---

## Development Log

| Date | AI Agent | Commit ID | Work Completed | User Feedback | Decisions Made | Pending Tasks |
|------|----------|-----------|----------------|---------------|----------------|---------------|
| 2026-05-13 | Claude Sonnet 4.6 | — | Full MVP implementation: project.godot, all GDScript files (4 managers, 4 objects, 2 UI), all .tscn scenes (main, office, paper_toss, hud, transition), PROJECT_CONTEXT.md, export_presets.cfg | None yet (first session) | ConfigFile for saves (IndexedDB on web); programmatic visuals (no art assets needed); Area2D gravity override for fan wind; RigidBody2D for paper ball; no scene reloads (show/hide pattern) | Open project in Godot 4.3+, verify autoload registrations, playtest throw feel, tune @export physics vars, add audio assets |
