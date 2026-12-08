extends Resource
class_name ItemData

enum Rarity { COMMON = 1, UNCOMMON, RARE, EPIC, LEGENDARY }

@export var id: StringName
@export var fallback_name: String
@export_multiline var fallback_description: String
@export var icon: Texture2D
@export var rarity: Rarity = Rarity.COMMON
@export var weight: float = 0.1
@export var max_stack_size: int = 99
@export var base_value: int = 10

func get_localized_name() -> String:
	var data = LoadTextFromJson.get_entry(id)
	if data is Dictionary and data.has("name"):
		return data["name"]
	
	return fallback_name if not fallback_name.is_empty() else String(id)


func get_localized_description() -> String:
	var data = LoadTextFromJson.get_entry(id)
	if data is Dictionary and data.has("description"):
		return data["description"]
	return fallback_description


func use(user: Node) -> bool:
	push_warning("Use method not implemented for item: %s" % get_localized_name())
	return false
