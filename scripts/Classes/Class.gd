extends Node
class_name Class

@export var character_class_name: String

@export var name: StringName
@export var description: String

# Base stats for the character class
@export var base_health: int
@export var base_stamina: int
@export var base_mana: int
@export var base_weight: int

func _ready() -> void:
    # Get the owner class name and find the corresponding class resource
    var owner_class_name = get_owner().get_class()
    var class_resource_path = "res://scripts/Classes/%s.gd" % owner_class_name
    var class_resource = load(class_resource_path)
    character_class_name = class_resource.name
