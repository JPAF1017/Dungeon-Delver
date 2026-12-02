@tool
extends EditorScript

const MONSTERS_DIR: String = "res://data/monsters"
const WEAPONS_DIR: String = "res://data/weapons"
const POTIONS_DIR: String = "res://data/potions"
const DECK_CONFIG_PATH: String = "res://data/dungeon_deck_default.tres"

const BEAST_NAMES: Array[String] = [
	"Cave Rat",
	"Tunnel Spider",
	"Rabid Hound",
	"Goblin Scout",
	"Cavern Boar",
	"Dire Wolf",
	"Stone Gargoyle",
	"Bog Troll",
	"Ironclad Orc",
	"Cave Minotaur",
	"Venom Wyvern",
	"Abyssal Behemoth",
	"Elder Dragon",
]

const UNDEAD_NAMES: Array[String] = [
	"Restless Skull",
	"Rotting Thrall",
	"Crypt Skeleton",
	"Grave Ghoul",
	"Hollow Cultist",
	"Barrow Wight",
	"Cursed Phantom",
	"Bone Knight",
	"Crypt Banshee",
	"Blood Vampire",
	"Dread Revenant",
	"Death Lord",
	"Arch Lich",
]

const WEAPON_DEFS: Array[Dictionary] = [
	{"name": "Rusty Shiv", "class": WeaponData.WeaponClass.DAGGER},
	{"name": "Bone Dagger", "class": WeaponData.WeaponClass.DAGGER},
	{"name": "Iron Shortsword", "class": WeaponData.WeaponClass.SWORD},
	{"name": "Spiked Mace", "class": WeaponData.WeaponClass.MACE},
	{"name": "Steel Spear", "class": WeaponData.WeaponClass.SPEAR},
	{"name": "Tempered Longsword", "class": WeaponData.WeaponClass.SWORD},
	{"name": "Cleaving Battleaxe", "class": WeaponData.WeaponClass.AXE},
	{"name": "Silver Halberd", "class": WeaponData.WeaponClass.SPEAR},
	{"name": "Runeblade Greatsword", "class": WeaponData.WeaponClass.GREATSWORD},
]

const POTION_DEFS: Array[Dictionary] = [
	{"name": "Cracked Dropper", "tier": PotionData.PotionTier.MINOR},
	{"name": "Herb Vial", "tier": PotionData.PotionTier.MINOR},
	{"name": "Bitter Tonic", "tier": PotionData.PotionTier.MINOR},
	{"name": "Healing Draught", "tier": PotionData.PotionTier.STANDARD},
	{"name": "Crimson Flask", "tier": PotionData.PotionTier.STANDARD},
	{"name": "Alchemist Brew", "tier": PotionData.PotionTier.STANDARD},
	{"name": "Greater Elixir", "tier": PotionData.PotionTier.GREATER},
	{"name": "Vitality Chalice", "tier": PotionData.PotionTier.GREATER},
	{"name": "Grand Elixir", "tier": PotionData.PotionTier.GRAND},
]


func _run() -> void:
	_ensure_dir(MONSTERS_DIR)
	_ensure_dir(WEAPONS_DIR)
	_ensure_dir(POTIONS_DIR)

	var config: DungeonDeckConfig = DungeonDeckConfig.new()

	_generate_monster_faction(config, MonsterData.Faction.BEAST, "beast", BEAST_NAMES)
	_generate_monster_faction(config, MonsterData.Faction.UNDEAD, "undead", UNDEAD_NAMES)
	_generate_weapons(config)
	_generate_potions(config)

	var save_err: Error = ResourceSaver.save(config, DECK_CONFIG_PATH)
	if save_err != OK:
		push_error("GenerateDefaultDeck: Failed saving deck config (error %d)." % save_err)
		return

	var errors: PackedStringArray = config.validate()
	if errors.is_empty():
		print("GenerateDefaultDeck: Saved %d encounters to '%s' (0 validation errors)." % [config.get_total_count(), DECK_CONFIG_PATH])
	else:
		push_error("GenerateDefaultDeck: Validation failed:\n- " + "\n- ".join(errors))

	EditorInterface.get_resource_filesystem().scan()


func _ensure_dir(res_path: String) -> void:
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	DirAccess.make_dir_recursive_absolute(abs_path)


func _generate_monster_faction(
	config: DungeonDeckConfig,
	faction: MonsterData.Faction,
	prefix: String,
	names: Array[String]
) -> void:
	for i: int in range(names.size()):
		var power: int = MonsterData.MIN_POWER + i
		var monster: MonsterData = MonsterData.new()
		monster.id = StringName("%s_%02d" % [prefix, power])
		monster.display_name = names[i]
		monster.power_value = power
		monster.faction = faction
		monster.flavor_text = "Placeholder %s monster (Power %d)." % [prefix, power]

		var path: String = "%s/%s.tres" % [MONSTERS_DIR, monster.id]
		var err: Error = ResourceSaver.save(monster, path)
		if err != OK:
			push_error("GenerateDefaultDeck: Failed saving '%s' (error %d)." % [path, err])
			continue

		var loaded: MonsterData = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE) as MonsterData
		config.monsters.append(loaded)


func _generate_weapons(config: DungeonDeckConfig) -> void:
	for i: int in range(WEAPON_DEFS.size()):
		var power: int = WeaponData.MIN_POWER + i
		var def: Dictionary = WEAPON_DEFS[i]
		var weapon: WeaponData = WeaponData.new()
		weapon.id = StringName("weapon_%02d" % power)
		weapon.display_name = String(def["name"])
		weapon.power_value = power
		weapon.weapon_class = def["class"] as WeaponData.WeaponClass
		weapon.flavor_text = "Placeholder weapon (Attack %d)." % power

		var path: String = "%s/%s.tres" % [WEAPONS_DIR, weapon.id]
		var err: Error = ResourceSaver.save(weapon, path)
		if err != OK:
			push_error("GenerateDefaultDeck: Failed saving '%s' (error %d)." % [path, err])
			continue

		var loaded: WeaponData = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE) as WeaponData
		config.weapons.append(loaded)


func _generate_potions(config: DungeonDeckConfig) -> void:
	for i: int in range(POTION_DEFS.size()):
		var power: int = PotionData.MIN_POWER + i
		var def: Dictionary = POTION_DEFS[i]
		var potion: PotionData = PotionData.new()
		potion.id = StringName("potion_%02d" % power)
		potion.display_name = String(def["name"])
		potion.power_value = power
		potion.potion_tier = def["tier"] as PotionData.PotionTier
		potion.flavor_text = "Placeholder potion (Heal %d)." % power

		var path: String = "%s/%s.tres" % [POTIONS_DIR, potion.id]
		var err: Error = ResourceSaver.save(potion, path)
		if err != OK:
			push_error("GenerateDefaultDeck: Failed saving '%s' (error %d)." % [path, err])
			continue

		var loaded: PotionData = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REPLACE) as PotionData
		config.potions.append(loaded)
