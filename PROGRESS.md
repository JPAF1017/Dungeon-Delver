# Progress

> Last verified: 2026-12-03 (Phase 0 complete — portrait viewport, autoloads, 44-encounter deck config, and F5 smoke test verified)

## Current build state

| Works today | Missing |
|---|---|
| Godot 4.7 Mobile renderer, portrait viewport (`1080×1920`, `540×960` desktop preview), touch emulation (`project.godot`) | Core gameplay logic components & unit tests (Phase 0.5) |
| Global autoloads (`EventBus`, `SaveManager`, `GameState`, `RunData`) + JSON persistence (`user://save_data.json`) | Playable greybox dungeon loop & combat UI (Phases 1–2) |
| Typed `EncounterData` resources + 44 generated `.tres` encounters & validated `dungeon_deck_default.tres` | Custom Monster, Weapon, and Potion illustrations (Phase 3) |
| Minimal `scenes/main.tscn` bootstrap passing all Phase 0 runtime checks | Scoring screens, audio/juice, and mobile export (Phases 4–6) |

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
│   └── main.tscn                         # Root bootstrap scene (Phase 0 smoke test)
└── scripts/
    ├── Main.gd                           # Root entry point & Phase 0 startup verification
    ├── autoload/
    │   ├── EventBus.gd
    │   ├── GameState.gd
    │   ├── RunData.gd
    │   └── SaveManager.gd
    ├── resources/
    │   ├── EncounterData.gd
    │   ├── MonsterData.gd
    │   ├── WeaponData.gd
    │   ├── PotionData.gd
    │   └── DungeonDeckConfig.gd
    └── tools/
        └── GenerateDefaultDeck.gd        # EditorScript generating the 44 placeholder .tres files
```

## Known gaps and shortcuts

- Art assets will use simple colored placeholder panels with power numbers during M0 and M1 so the full 44-encounter gameplay loop can be verified before illustrating all 44 custom sprites.

## Next three tasks

1. **Phase 0.5 (Deck & Room):** Build and unit-test `DungeonDeckComponent` and `RoomManagerComponent` (44-card shuffle, 3-of-4 resolution, consecutive flee lock).
2. **Phase 0.5 (Vitality & Gear):** Build and unit-test `HealthComponent`, `WeaponSlotComponent` (strict `<` degradation), and `PotionLimiterComponent` (1-per-room cap).
3. **Phase 0.5 (Combat & Scoring):** Build and unit-test `CombatResolverComponent` and `ScoringComponent` (defeat penalty + max-30 overheal victory bonus), completing Milestone `M0`.

## Blockers

None.