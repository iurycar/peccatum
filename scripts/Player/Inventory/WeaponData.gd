extends ItemData
class_name WeaponData

enum Classes { WARRIOR, MAGE, ROGUE, CLERIC, RANGER, PALADIN, NECROMANCER, BERSERKER, MONK, DRUID }
enum WeaponCategory { SWORD, BOW, STAFF, DAGGER, AXE, MACE, SPEAR, HAMMER, PICKAXE }

@export var category: WeaponCategory = WeaponCategory.SWORD
@export var weapon_type: String = "ONEHANDED" # Options: "ONEHANDED", "TWOHANDED", "BOW", "STAFF", etc.
@export var weapon_class: Array[Classes] = [Classes.WARRIOR, Classes.ROGUE]
@export var damage: float = 10.0
@export var attack_speed: float = 1.0
@export var range_distance: float = 1.5
@export var max_durability: float = 100.0
@export var weapon_scene: PackedScene

func _init() -> void:
	max_stack_size = 1

func use(user: Node) -> bool:
	if user.has_method("toggle_equip_weapon"):
		user.toggle_equip_weapon(self)
		return false
	return false
