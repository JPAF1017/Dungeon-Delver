# Project Structure & Progress Map

> **Last verified:** 2026-12-03 (Milestone M1 / Phase 2 complete)  
> **Companion doc:** `GAME_ROADMAP.md` (design plan & full feature specs)  
> **Engine:** Godot 4 (Mobile renderer, Portrait) · **Main scene:** `scenes/main.tscn`  
> **Autoloads (`project.godot`):** `EventBus`, `GameState`, `RunData`, `SaveManager`  
> **Excluded from this index:** `.godot/`, `.git/`, `*.uid`, `*.import`.

---

## Directory Tree

```text
scoundrel-mobile/
├── project.godot
├── GAME_ROADMAP.md             # Full feature specs, phases, and milestones
├── PROJECT_STRUCTURE.md        # This file: scene/script/asset index
├── PROGRESS.md                 # Honest session-by-session snapshot
├── scenes/
│   ├── main.tscn               # Root scene switcher (Title <-> DungeonRun)
│   ├── menus/
│   │   ├── title_screen.tscn   # Play, Seeded Run, High Scores, Settings/Credits
│   │   ├── settings_modal.tscn # Audio, Haptics, Classic (<) vs Relaxed (<=) toggle
│   │   └── high_scores.tscn    # Local top-10 leaderboard & run stats
│   ├── game/
│   │   ├── dungeon_run.tscn    # Main gameplay scene composing all logic components
│   │   ├── encounter_tile.tscn # Illustrated Monster / Weapon / Potion tile UI
│   │   ├── weapon_tray.tscn    # Equipped weapon + slain monster trophy stack
│   │   └── combat_prompt.tscn  # Choice popup: Fight with Weapon vs Barehanded
│   └── ui/
│       ├── hud.tscn            # Top bar (HP, Deck count, Room count, Pause)
│       ├── victory_screen.tscn # Score + Overheal Bonus breakdown
│       └── defeat_screen.tscn  # Tombstone + remaining monster penalty breakdown
├── scripts/
│   ├── Main.gd                 # Root scene entry point & Phase 0 smoke check
│   ├── autoload/
│   │   ├── EventBus.gd
│   │   ├── GameState.gd
│   │   ├── RunData.gd
│   │   └── SaveManager.gd
│   ├── resources/
│   │   ├── EncounterData.gd
│   │   ├── MonsterData.gd
│   │   ├── WeaponData.gd
│   │   ├── PotionData.gd
│   │   └── DungeonDeckConfig.gd
│   ├── tools/
│   │   └── GenerateDefaultDeck.gd # One-shot EditorScript generating the 44 .tres assets
│   ├── components/
│   │   ├── DungeonDeckComponent.gd
│   │   ├── RoomManagerComponent.gd
│   │   ├── HealthComponent.gd
│   │   ├── WeaponSlotComponent.gd
│   │   ├── PotionLimiterComponent.gd
│   │   ├── CombatResolverComponent.gd
│   │   └── ScoringComponent.gd
│   ├── game/
│   │   ├── DungeonRun.gd       # Orchestrates components and UI scenes
│   │   ├── EncounterTile.gd    # Renders Monster/Weapon/Potion art & handles tap
│   │   └── WeaponTray.gd       # Visualizes equipped weapon & degradation cap
│   └── ui/
│       ├── HUD.gd
│       ├── CombatPrompt.gd
│       ├── VictoryScreen.gd
│       └── DefeatScreen.gd
├── data/
│   ├── dungeon_deck_default.tres   # Master 44-encounter DungeonDeckConfig
│   ├── monsters/                   # 26 MonsterData .tres files (Power 2–14)
│   ├── weapons/                    # 9 WeaponData .tres files (Power 2–10)
│   └── potions/                    # 9 PotionData .tres files (Power 2–10)
├── assets/
│   ├── illustrations/
│   │   ├── monsters/               # Custom monster art (26 unique or tiered sprites)
│   │   ├── weapons/                # Custom weapon art (9 sprites)
│   │   ├── potions/                # Custom potion art (9 sprites)
│   │   └── frames/                 # Tile borders, backgrounds, dungeon table art
│   ├── icons/                      # HP heart, sword, skull, potion, flee boot
│   ├── audio/
│   │   ├── sfx/                    # Slash, hit, gulp, equip, deal, flee
│   │   └── music/                  # Ambient dungeon loop
│   └── fonts/                      # Mobile-legible UI fonts
└── tests/
    ├── test_runner.tscn            # Headless/isolated validation runner
    ├── TestRunner.gd               # Zero-dependency assertion harness
    ├── DeckValidation.gd
    ├── RoomValidation.gd
    ├── HealthValidation.gd
    ├── WeaponDegradationValidation.gd
    ├── PotionLimiterValidation.gd
    ├── CombatResolverValidation.gd
    └── ScoringValidation.gd
```

---

## Status Header Convention (GDScript)

Add a short header at the top of every component script so progress stays synced with the code:

```gdscript
# Component: WeaponSlotComponent
# Status: TODO
# Phase: 0.5
# Tests: tests/WeaponDegradationValidation.gd
# Note: Tracks equipped weapon, trophy stack, and strict < degradation cap
```

---

## Component & Script Registry

### Autoloads (`scripts/autoload/`)

| Path | Role | Phase | Status |
|---|---|---|---|
| `scripts/autoload/EventBus.gd` | Global decoupled signal bus | 0.2 | `DONE` |
| `scripts/autoload/GameState.gd` | High-level app state machine | 0.2 | `DONE` |
| `scripts/autoload/RunData.gd` | Active run seed, turn flags, rule toggles | 0.2 | `DONE` |
| `scripts/autoload/SaveManager.gd` | Local high scores, stats, and settings (`user://`) | 0.2 | `DONE` |

### Data Resources (`scripts/resources/`)

| Path | Role | Phase | Status |
|---|---|---|---|
| `scripts/resources/EncounterData.gd` | Base resource for all 44 dungeon encounters | 0.3 | `DONE` |
| `scripts/resources/MonsterData.gd` | Monster power (`2`–`14`), faction, art, SFX | 0.3 | `DONE` |
| `scripts/resources/WeaponData.gd` | Weapon attack (`2`–`10`), art, SFX | 0.3 | `DONE` |
| `scripts/resources/PotionData.gd` | Potion heal (`2`–`10`), art, SFX | 0.3 | `DONE` |
| `scripts/resources/DungeonDeckConfig.gd` | Holds the 26 Monsters + 9 Weapons + 9 Potions | 0.3 | `DONE` |

### Core Logic Components (`scripts/components/` — Phase 0.5)

| Path | Role | Phase | Status |
|---|---|---|---|
| `scripts/components/DungeonDeckComponent.gd` | 44-encounter shuffle, draw, bottom-cycle, discard | 0.5 | `DONE` |
| `scripts/components/RoomManagerComponent.gd` | 4-slot room deal, 3-of-4 resolution, flee lock | 0.5 | `DONE` |
| `scripts/components/HealthComponent.gd` | Player HP (`0`–`20`), damage, clamped healing | 0.5 | `DONE` |
| `scripts/components/WeaponSlotComponent.gd` | Equipped weapon, trophy stack, `<` degradation | 0.5 | `DONE` |
| `scripts/components/PotionLimiterComponent.gd` | Enforces 1-potion-per-room healing cap | 0.5 | `DONE` |
| `scripts/components/CombatResolverComponent.gd` | Barehanded vs. Weapon damage preview & execution | 0.5 | `DONE` |
| `scripts/components/ScoringComponent.gd` | Defeat penalty, standard win, overheal bonus (30) | 0.5 | `DONE` |

### Gameplay Scripts (`scripts/game/` — Phases 1–2)

| Path | Role | Phase | Status |
|---|---|---|---|
| `scripts/game/DungeonRun.gd` | Orchestrates components, room grid, HUD, and autoloads | 1 | `DONE` |
| `scripts/game/EncounterTile.gd` | Renders Monster/Weapon/Potion tile & tap input | 1 | `DONE` |
| `scripts/game/WeaponTray.gd` | Visualizes equipped weapon & degradation cap | 2 | `DONE` |

### UI Scripts (`scripts/ui/` — Phases 2–4)

| Path | Role | Phase | Status |
|---|---|---|---|
| `scripts/ui/CombatPrompt.gd` | Monster combat choice popup (Weapon vs Barehanded) | 2 | `DONE` |
| `scripts/ui/HUD.gd` | Portrait top bar (HP, Deck, Room, Pause) | 3 | `TODO` |
| `scripts/ui/VictoryScreen.gd` | Victory score, Overheal bonus breakdown, seed replay | 4 | `TODO` |
| `scripts/ui/DefeatScreen.gd` | Tombstone killer info, remaining monster penalty, restart | 4 | `TODO` |

---

## Maintenance Rule

At the end of each milestone or work session, update **Last verified**, flip completed files from `TODO` → `IN_PROGRESS` → `DONE`, and update `PROGRESS.md` with what actually runs today.