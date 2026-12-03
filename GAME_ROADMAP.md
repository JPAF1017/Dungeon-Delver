# Dungeon Delver (Working Title) — Mobile Roguelike · Core Game Plan

> **Engine:** Godot 4 (Mobile renderer, Portrait 9:16)  
> **Genre:** Single-player turn-based roguelike dungeon crawler  
> **Mechanical Inspiration:** *Scoundrel* (2011) by Zach Gage & Kurt Bieg  
> **Design Axiom:** Zero playing-card visuals. Every card mechanic maps 1:1 to a custom-illustrated dungeon entity (**Monsters**, **Weapons**, and **Potions**).

---

## Visual & Mechanical Conversion Principles

| *Scoundrel* Tabletop Rule | This Game (Illustrated Mobile) |
|---|---|
| Spades (♠) & Clubs (♣), 2–A (26 cards) | **26 Illustrated Monsters** (Power `2`–`14`, split across 2 enemy factions/families) |
| Diamonds (♦), 2–10 (9 cards) | **9 Illustrated Weapons** (Attack `2`–`10`, e.g., Rusty Dagger → Greatsword) |
| Hearts (♥), 2–10 (9 cards) | **9 Illustrated Potions** (Heal `2`–`10`, e.g., Small Vial → Grand Elixir) |
| 44-card stripped poker deck | **44-Encounter Dungeon Deck** (shuffled at run start) |
| 4 face-up cards in a row | **4-Slot Dungeon Room** (2×2 grid or 4-slot portrait layout) |
| Stacking slain monsters on a weapon | **Weapon Trophy Stack** (shows equipped weapon + last slain monster's power cap) |
| Scoop 4 cards to bottom of deck | **Flee / Retreat Button** (cycles all 4 room encounters to the bottom of the deck) |

---

## Status Legend

Use these four words consistently across phase headings, milestones, and script headers:

| Status | Meaning |
|---|---|
| `TODO` | Planned; scene or script not yet created |
| `IN_PROGRESS` | Built partially, or missing tests/polish |
| `DONE` | Built, verified in-engine, and wired into the live game |
| `BLOCKED` | Waiting on an asset, decision, or dependency |

---

## Milestone Tracker

| Milestone | Target Phases | Scope & Deliverables | Tag | Status |
|---|---|---|---|---|
| **M0: Foundations & Components** | 0, 0.5 | Godot 4 mobile project, autoloads, data resources, core logic components | `v0.0.1` | `IN_PROGRESS` |
| **M1: Playable Core Loop** | 1, 2 | 44-encounter deck, 4-slot room, flee rule, barehanded & weapon combat, degradation, potion cap | `v0.1.0` | `TODO` |
| **M2: Illustrated Mobile UI** | 3 | Custom Monster/Weapon/Potion illustrations, portrait HUD, touch tap/drag UX, animations | `v0.2.0` | `TODO` |
| **M3: Scoring & Meta Loop** | 4 | Win/Loss scoring, Overheal Bonus (max 30), Tombstone/Victory screens, local high scores, seeded runs | `v0.3.0` | `TODO` |
| **M4: Audio, Juice & Polish** | 5 | SFX, haptics, hit-stop, particles, difficulty toggle (`<` vs `<=`), credits screen | `v0.4.0` | `TODO` |
| **M5: Mobile Export & Ship** | 6 | Android/iOS export presets, touch QA across aspect ratios, balancing, release build | `v1.0.0` | `TODO` |

---

## Phase 0 — Foundation & Mobile Setup: `DONE`

**Goal:** Establish the Godot 4 project scaffolding, portrait mobile viewport, global autoloads, and typed `Resource` data layer.

### 0.1 — Project & Mobile Viewport Setup — `DONE`
- Configure Godot 4 with the **Mobile** renderer.
- Set portrait base resolution (e.g., `1080×1920` or `720×1280`) with `canvas_items` stretch mode and `expand` aspect to support modern tall phones.
- Enable touch-from-mouse emulation for rapid desktop testing.
- Set up clean folder structure (`scenes/`, `scripts/`, `data/`, `assets/`, `tests/`).

### 0.2 — Global Autoloads — `DONE`
- `EventBus.gd`: Strictly decoupled signal bus for room transitions, combat events, health changes, and game-over triggers.
- `GameState.gd`: Tracks high-level app state (`MENU`, `PLAYING`, `PAUSED`, `VICTORY`, `DEFEAT`).
- `RunData.gd`: Holds active run state (current seed, turn count, avoided-last-room flag, potion-used-this-turn flag, difficulty ruleset).
- `SaveManager.gd`: Persists high scores, run history, and settings (sound, haptics, strict `<` vs `<=` weapon rule) to `user://`.

### 0.3 — Core Data Resources (`scripts/resources/`) — `DONE`
- `EncounterData.gd` (`Resource` base class): `id`, `display_name`, `encounter_type` (`MONSTER`, `WEAPON`, `POTION`), `power_value` (`int`), `illustration` (`Texture2D`), `flavor_text`.
- `MonsterData.gd` (extends `EncounterData`): `faction` (`BEAST` / `UNDEAD` — replaces Spades/Clubs), `attack_sfx`.
- `WeaponData.gd` (extends `EncounterData`): `weapon_class` (dagger, sword, axe, etc.), `equip_sfx`, `slash_sfx`.
- `PotionData.gd` (extends `EncounterData`): `potion_tier`, `drink_sfx`.
- `DungeonDeckConfig.gd`: Holds the full 44-encounter roster (`26 Monsters`, `9 Weapons`, `9 Potions`) so art and names can be swapped without touching code.

**Done when:** Project launches in portrait mode on desktop/mobile, autoloads initialize cleanly, and a 44-item `DungeonDeckConfig` resource loads without errors.

---

## Phase 0.5 — Component Library (Building Blocks): `IN_PROGRESS`

**Goal:** Build every reusable, self-contained logic node *before* assembling the main game scene. Components communicate via signals and never hardcode UI paths.

### Rules for Every Component
- **One job each:** Deck shuffling, room drafting, health tracking, weapon degradation, and scoring live in separate nodes.
- **Logic is UI-agnostic:** Every component can be unit-tested in `tests/` without rendering sprites or animations.

### Core Gameplay Components (`scripts/components/`)

#### `DungeonDeckComponent` (Node) — `DONE`
Manages the 44-encounter draw pile and discard pile.
- **Methods:** `initialize_deck(config: DungeonDeckConfig, rng_seed: int)`, `draw(count: int) -> Array[EncounterData]`, `put_on_bottom(encounters: Array[EncounterData])`, `discard(encounter: EncounterData)`, `get_remaining_count() -> int`, `get_remaining_monsters() -> Array[MonsterData]`
- **Signals:** `deck_initialized(total_count)`, `cards_drawn(encounters)`, `deck_emptied()`

#### `RoomManagerComponent` (Node) — `DONE`
Controls the active 4-slot Dungeon Room and turn progression.
- **State:** `slots: Array[EncounterData]` (size 4), `resolved_this_turn: int`, `can_flee: bool`, `fled_last_turn: bool`
- **Methods:** `deal_room()`, `flee_room() -> bool`, `resolve_slot(slot_index: int)`, `is_room_complete() -> bool`
- **Signals:** `room_dealt(slots)`, `room_fled()`, `slot_resolved(slot_index, encounter)`, `room_completed(carryover_encounter)`
- **Rules enforced:**
  - Cannot flee if `fled_last_turn == true` or if any encounter in the current room has already been resolved.
  - Resolving 3 of 4 slots ends the turn and carries the 4th encounter into the next room.
  - On the final room (deck empty), all remaining encounters must be resolved.

#### `HealthComponent` (Node) — `DONE`
Single source of truth for player vitality.
- **Exports:** `max_hp: int = 20`, `current_hp: int = 20`
- **Methods:** `take_damage(amount: int)`, `heal(amount: int) -> int`, `reset()`
- **Signals:** `health_changed(current, max)`, `damaged(amount)`, `healed(amount)`, `died()`
- **Notes:** Strictly clamps healing at `max_hp` (20).

#### `WeaponSlotComponent` (Node) — `DONE`
Manages the player's equipped Weapon and its slain Monster trophy stack.
- **State:** `equipped_weapon: WeaponData`, `slain_monsters: Array[MonsterData]`
- **Exports:** `strict_descending: bool = true` (`true` = `<` original rule; `false` = `<=` relaxed toggle)
- **Methods:** `equip(weapon: WeaponData)`, `can_attack_monster(monster: MonsterData) -> bool`, `get_last_slain_power() -> int`, `record_kill(monster: MonsterData)`, `clear()`
- **Signals:** `weapon_equipped(weapon, discarded_items)`, `monster_stacked(monster, new_power_cap)`
- **Rules enforced:** Equipping a new weapon immediately discards the old weapon and all monsters stacked on it.

#### `PotionLimiterComponent` (Node) — `DONE`
Enforces the one-potion-per-room healing cap.
- **State:** `used_potion_this_turn: bool`
- **Methods:** `attempt_drink(potion: PotionData, health: HealthComponent) -> int`, `reset_turn()`
- **Signals:** `potion_healed(potion, amount_healed)`, `potion_wasted(potion)`
- **Rules enforced:** First potion heals up to `max_hp`; any additional potion selected in the same room is discarded with `0` healing.

#### `CombatResolverComponent` (Node) — `TODO`
Pure combat calculation node bridging `WeaponSlotComponent` and `HealthComponent`.
- **Methods:** `preview_damage(monster: MonsterData, use_weapon: bool) -> int`, `fight_barehanded(monster: MonsterData)`, `fight_with_weapon(monster: MonsterData) -> bool`
- **Signals:** `combat_resolved(monster, damage_taken, used_weapon)`
- **Formula:**
  - Barehanded: `damage = monster.power_value`
  - Armed: `damage = max(0, monster.power_value - weapon.power_value)`

#### `ScoringComponent` (Node) — `TODO`
Calculates final run score on Victory or Defeat.
- **Methods:** `calculate_defeat_score(final_hp: int, remaining_monsters: Array[MonsterData]) -> int`, `calculate_victory_score(final_hp: int, last_resolved: EncounterData) -> int`
- **Rules enforced:**
  - Defeat: `final_hp - sum(remaining_monster_powers)`
  - Standard Victory: `final_hp` (`1`–`20`)
  - Overheal Bonus Victory: If `final_hp == 20` and `last_resolved` was a Potion, score is `20 + last_resolved.power_value` (max `30`).

**Done when:** All 7 components exist, have isolated validation scripts in `tests/`, and pass edge-case checks (consecutive flee block, weapon degradation `<`, second potion waste, overheal score 30).

---

## Phase 1 — Core Dungeon Loop: `TODO`

**Goal:** Assemble the components into a playable, greybox dungeon run from Encounter 1 to Encounter 44.

- Wire `DungeonDeckComponent` and `RoomManagerComponent` inside `scenes/game/dungeon_run.tscn`.
- Implement Room dealing (4 on turn 1; 1 carryover + 3 drawn on subsequent turns).
- Wire the **Flee Room** button (disabled after fleeing once or after interacting with any slot in the current room).
- Handle end-of-deck edge cases (fewer than 3 encounters left in the draw pile; clearing the final room).

**Done when:** You can play through an entire 44-encounter run using placeholder buttons/labels without soft-locks.

---

## Phase 2 — Combat, Weapons & Potions: `TODO`

**Goal:** Wire full tactical decision-making for Monsters, Weapons, and Potions.

- **Monster Interaction:** When tapping a Monster while holding a valid Weapon, give the player a clear choice: **Fight with Weapon** (shows reduced damage preview) or **Fight Barehanded** (shows full damage preview). If the Monster's power violates the weapon's degradation cap, lock the weapon option with a clear visual reason.
- **Weapon Interaction:** Tapping a Weapon immediately equips it and discards the previous weapon + trophy stack.
- **Potion Interaction:** Tapping a Potion heals HP (capped at 20). If a potion was already used this room, show a warning indicator ("Already healed this room — will be wasted!") before or on tap.

**Done when:** Every *Scoundrel* rule is playable and verifiable against the ruleset.

---

## Phase 3 — Custom Illustrated Visuals & Mobile UI: `TODO`

**Goal:** Replace greybox placeholders with your custom **Monster**, **Weapon**, and **Potion** illustrations and mobile-first portrait layout.

### 3.1 — Custom Art Pipeline (`assets/illustrations/`) — `TODO`
- **26 Monsters (Power 2–14):** Illustrated creature portraits with clear power badges (e.g., Goblin, Skeleton, Orc, Mimic, Lich, Dragon).
- **9 Weapons (Power 2–10):** Illustrated arms/gear with attack badges (e.g., Shiv, Short Sword, Battleaxe, Runeblade).
- **9 Potions (Power 2–10):** Illustrated flasks/elixirs with heal badges (e.g., Dropper, Tonic, Crimson Flask, Elixir).
- Distinct silhouettes, color-coded borders, and iconography so players instantly distinguish Monsters (red/dark), Weapons (steel/amber), and Potions (emerald/crimson) without ever thinking about playing-card suits.

### 3.2 — Portrait Mobile Layout (`scenes/ui/`) — `TODO`
- **Top Bar:** Player HP bar (`current / 20`), Dungeon Deck counter (`remaining / 44`), Turn/Room counter, Pause/Settings button.
- **Center Arena:** 2×2 illustrated **Room Grid** with generous touch targets (minimum `48×48 dp` equivalent).
- **Bottom Tray:**
  - **Equipped Weapon Slot** + staggered **Slain Monster Trophy Stack** showing the current max-power cap.
  - **Flee Room** button (with clear cooldown/disabled state).
  - **Potion Status Indicator** (shows whether this room's heal is still available).

### 3.3 — Touch UX & Animations — `TODO`
- Tap-to-inspect / tap-to-act (or drag-to-player / drag-to-weapon gestures).
- Smooth `Tween` animations for dealing encounters into the room, fleeing (sweeping back to the deck), equipping weapons, and slashing monsters.

**Done when:** The game is visually complete with custom illustrations and feels natural to play one-handed on a phone.

---

## Phase 4 — End-of-Game, Scoring & Persistence: `TODO`

**Goal:** Complete the roguelike run loop with replayability and stat tracking.

- **Victory Screen:** Displays final HP, Overheal Bonus breakdown (if earned), final score, and "New Run" / "Replay Seed" buttons.
- **Defeat (Tombstone) Screen:** Displays killer Monster illustration, remaining monsters' total power, negative score breakdown, and quick-restart button.
- **Local Leaderboard & Stats:** Top 10 scores, win rate, highest score (tracking toward 30), and total monsters slain via `SaveManager`.
- **Seeded Runs:** Allow players to view/copy a run seed or enter a custom seed to replay a tough dungeon.
- **Credits & Attribution:** Include *"Inspired by the card game Scoundrel by Zach Gage & Kurt Bieg"* in the Settings/About screen.

**Done when:** Runs cleanly loop from Title → Dungeon → Victory/Defeat → Title, and high scores persist across app restarts.

---

## Phase 5 — Audio, Juice & Polish: `TODO`

- **Audio:** Weapon clang, monster hit/death SFX, potion gulp, room-deal whoosh, flee footsteps, victory fanfare, defeat chime, and ambient dungeon loop.
- **Game Feel:** Brief hit-stop (`0.05s`) on heavy monster hits, subtle camera shake on taking damage, floating damage/heal numbers, and particle bursts (sparks, heal sparkles).
- **Mobile Haptics:** Light vibration (`Input.vibrate_handheld()`) on combat hits, weapon breaks/swaps, and death (toggleable in Settings).
- **Difficulty Toggle:** Optional setting to switch Weapon Degradation between **Classic (`<`)** and **Relaxed (`<=`)**.

---

## Phase 6 — Mobile Export & Ship: `TODO`

- Configure Android (`.aab` / `.apk`) and/or iOS export templates in Godot 4.
- Test safe areas (notches, rounded corners, home-bar insets) using `DisplayServer.get_display_safe_area()`.
- Profile frame times and memory usage on a physical mid-range phone.
- Playtest 20+ full runs to verify zero UI clipping, zero rule bugs, and smooth touch responsiveness.