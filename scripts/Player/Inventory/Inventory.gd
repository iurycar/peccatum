extends Node
class_name Inventory

signal inventory_updated

@export var max_slots: int = 36
@export var max_weight: float = 100.0

var slots: Array[InventorySlot] = []
var current_weight: float = 0.0

func _ready() -> void:
    # Initialize the inventory with empty slots
    slots.resize(max_slots)
    for i in range(max_slots):
        slots[i] = InventorySlot.new()


func add_item(data: ItemData, amount: int = 1) -> bool:
    var remaining := amount

    if data.max_stack_size > 1:
        for slot in slots:
            if slot.can_stack_with(data):
                var space := data.max_stack_size - slot.quantity
                var to_add := mini(remaining, space)
                slot.quantity += to_add
                remaining -= to_add
                if remaining == 0:
                    break
    
    if remaining > 0:
        for slot in slots:
            if slot.is_empty():
                var to_add := mini(remaining, data.max_stack_size)
                slot.item_data = data
                slot.quantity = to_add
                slot.current_durability = data.max_durability
                remaining -= to_add
                if remaining == 0
                    break
    
    _recalculate_weight()
    inventory_updated.emit()
    return remaining


func remove_item(item_id: String, quantity: int) -> bool:
    if has_item(item_id):
        pass


func has_item(item_id: String) -> bool:
    pass


func _recalculate_weight() -> avoid:
    current_weight = 0.0
    for slot in slots:
        if not slot.is_empty():
            current_weight += slot.item_data.weight * slot.quantity


func get_inventory_weight() -> float:
    return current_weight