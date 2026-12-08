extends Resource
class_name ItemData

enum Type { CONSUMABLE, WEAPON, MATERIAL, QUEST }
enum Rarity { COMMON = 1, UNCOMMON, RARE, EPIC, LEGENDARY }

@export var id: StringName
@export var name: String
@export_multiline var description: String
@export var icon: Texture2D
@export var type: Type = Type.MATERIAL
@export var rarity: Rarity = Rarity.COMMON
@export var weight: float = 0.1
@export var max_stack_size: int = 99
@export var max_durability: float = -1.0 # -1.0 indicate an indestru
@export var base_value: int = 10
@export var equippable: bool = false