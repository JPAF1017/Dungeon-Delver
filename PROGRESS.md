# Progress

> Last verified: 2026-12-04 (Phase 4A complete — `VictoryScreen`, `DefeatScreen`, seed copy/replay, and `SaveManager` run persistence working)

## Current build state

| Works today | Missing |
|---|---|
| Godot 4.7 Mobile renderer, portrait viewport (`1080×1920`, `540×960` desktop preview), touch emulation (`project.godot`) | Title screen, local Top-10 leaderboard, custom seed input, and Credits (Phase 4B) |
| Global autoloads (`EventBus`, `SaveManager`, `GameState`, `RunData`) + 44-encounter `DungeonDeckConfig` (`.tres`) | Custom Monster, Weapon, and Potion illustrations, portrait HUD, and animations (Phase 3) |
| All 7 Phase 0.5 logic components + `TestRunner` (7/7 suites passing) | Audio SFX/music, haptics, game feel, and Settings modal (Phase 5) |
| Complete playable greybox core loop (`M1`) + Victory/Defeat screens, seed copy/replay, and `SaveManager` persistence (Phase 4A) | Release signing, safe-area polish, and store-ready mobile export (Phase 6) |

## Present files

> Actual files currently in the repo (excludes `.git/`, `.godot/`, `*.import`, `*.uid`).  
> See `PROJECT_STRUCTURE.md` for the planned target layout. Update this tree whenever files are added, renamed, or removed.

```text
scoundrel/
├── .gitattributes
├── .gitignore
├── AGENTS.md
├── GAME_ROADMAP.md                       # Full feature specs, phases, and milestones
├── PROGRESS.md                           # This file: session-by-session snapshot & present file tree
├── PROJECT_STRUCTURE.md                  # Planned directory layout & component registry
├── README.md                             # GitHub project overview
├── icon.svg                              # Default Godot project icon
├── project.godot                         # Godot project configuration (Mobile, Portrait 1080x1920, Autoloads)
├── data/
│   ├── dungeon_deck_default.tres         # Master 44-encounter DungeonDeckConfig
│   ├── monsters/                         # 26 MonsterData .tres files (13 BEAST, 13 UNDEAD)
│   ├── weapons/                          # 9 WeaponData .tres files (Power 2-10)
│   └── potions/                          # 9 PotionData .tres files (Power 2-10)
├── scenes/
│   ├── main.tscn                         # Root scene switcher (Phase 0 check -> DungeonRun)
│   ├── game/
│   │   ├── combat_prompt.tscn            # Monster combat choice popup (Weapon vs Barehanded)
│   │   ├── dungeon_run.tscn              # Playable greybox dungeon loop (2x2 room + actions)
│   │   ├── encounter_tile.tscn           # Reusable Monster / Weapon / Potion greybox tile
│   │   └── weapon_tray.tscn              # Equipped weapon + trophy stack + degradation cap
│   └── ui/
│       ├── defeat_screen.tscn            # Tombstone killer info, remaining penalty, seed replay
│       └── victory_screen.tscn           # Victory score, Overheal bonus breakdown, seed replay
├── scripts/
│   ├── Main.gd                           # Root entry point, Phase 0 smoke check & screen host
│   ├── autoload/
│   │   ├── EventBus.gd
│   │   ├── GameState.gd
│   │   ├── RunData.gd
│   │   └── SaveManager.gd
│   ├── components/
│   │   ├── DungeonDeckComponent.gd       # 44-encounter seeded shuffle, draw, bottom-cycle, discard
│   │   ├── RoomManagerComponent.gd       # 4-slot room deal, 3-of-4 carryover, flee lock
│   │   ├── HealthComponent.gd            # Player HP (0-20), clamped damage/healing, death signal
│   │   ├── WeaponSlotComponent.gd        # Equipped weapon, trophy stack, < / <= degradation cap
│   │   ├── PotionLimiterComponent.gd     # 1-potion-per-room healing cap & waste detection
│   │   ├── CombatResolverComponent.gd    # Barehanded vs. weapon damage preview & execution
│   │   └── ScoringComponent.gd           # Defeat penalty, standard win, max-30 overheal bonus
│   ├── game/
│   │   ├── DungeonRun.gd                 # Orchestrates components, room grid, HUD, and autoloads
│   │   ├── EncounterTile.gd              # Renders Monster / Weapon / Potion tile & tap input
│   │   └── WeaponTray.gd                 # Visualizes equipped weapon & degradation cap
│   ├── resources/
│   │   ├── EncounterData.gd
│   │   ├── MonsterData.gd
│   │   ├── WeaponData.gd
│   │   ├── PotionData.gd
│   │   └── DungeonDeckConfig.gd
│   ├── tools/
│   │   └── GenerateDefaultDeck.gd        # EditorScript generating the 44 placeholder .tres files
│   └── ui/
│       ├── CombatPrompt.gd               # Modal Monster engagement choice UI
│       ├── DefeatScreen.gd               # Modal Defeat (Tombstone) summary & seed copy/replay
│       └── VictoryScreen.gd              # Modal Victory summary, Overheal breakdown & seed copy/replay
└── tests/
    ├── test_runner.tscn                  # Isolated component test scene (F6 / --headless)
    ├── TestRunner.gd                     # Zero-dependency assertion harness
    ├── DeckValidation.gd                 # DungeonDeckComponent unit tests
    ├── RoomValidation.gd                 # RoomManagerComponent unit tests
    ├── HealthValidation.gd               # HealthComponent unit tests
    ├── WeaponDegradationValidation.gd    # WeaponSlotComponent unit tests
    ├── PotionLimiterValidation.gd        # PotionLimiterComponent unit tests
    ├── CombatResolverValidation.gd       # CombatResolverComponent unit tests
    └── ScoringValidation.gd              # ScoringComponent unit tests
```

## Known gaps and shortcuts

- Art assets will use simple colored placeholder panels with power numbers during M0 and M1 so the full 44-encounter gameplay loop can be verified before illustrating all 44 custom sprites.

## Next three tasks

1. **Phase 4B (Title Screen, Leaderboard & Seeded Runs):** Build `title_screen.tscn`, `high_scores.tscn`, custom seed input, Credits, and `Main.gd` navigation (completing Milestone `M3`).
2. **Phase 3 (Illustrated Mobile UI):** Replace greybox placeholders with custom Monster/Weapon/Potion illustrations, portrait HUD, and `Tween` animations (Milestone `M2`).
3. **Phase 5 (Audio, Juice & Polish):** Add SFX/music, haptics, hit-stop, particles, and Settings modal with Classic (`<`) vs Relaxed (`<=`) toggle (Milestone `M4`).

## Blockers

None.