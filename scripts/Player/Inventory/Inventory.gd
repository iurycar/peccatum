extends Node
class_name Inventory

signal inventory_updated

@export var max_slots: int = 40
@export var max_weight: float = 100.0
@export var selected_slot_index: int = 0
@export var equipped_weapon_type: String = "DAGGER"

var slots: Array[InventorySlot] = []
var current_weight: float = 0.0

func _ready() -> void:
    # Initialize the inventory with empty slots
    slots.resize(max_slots)
    for i in range(max_slots):
        slots[i] = InventorySlot.new()


func add_item(data: ItemData, amount: int = 1) -> int:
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

                if remaining == 0:
                    break
    
    _recalculate_weight()
    inventory_updated.emit()
    return remaining


func remove_item(item_id: String, amount: int) -> bool:
    var remaining := amount

    for slot in slots:
        if not slot.is_empty() and slot.item_data.id == item_id:
            var to_remove := mini(remaining, slot.quantity)
            slot.quantity -= to_remove
            remaining -= to_remove

            if slot.quantity <= 0:
                slot.item_data = null
                slot.quantity = 0
                slot.current_durability = -1
                slot.is_equipped = false
        
            if remaining == 0:
                break
    
    _recalculate_weight()
    inventory_updated.emit()

    if remaining > 0:
        print("Not enough items in inventory to remove.")
        return false
    return true


func swap_slots(index_a: int, index_b: int) -> void:
    if index_a < 0 or index_a >= max_slots or index_b < 0 or index_b >= max_slots:
        return
    
    var temp := slots[index_a]
    slots[index_a] = slots[index_b]
    slots[index_b] = temp
    inventory_updated.emit()


func has_item(item_id: String) -> bool:
    for slot in slots:
        if not slot.is_empty() and slot.item_data.id == item_id:
            return true
    return false


func use_item_at_slot(slot_index: int, user: Node) -> void:
    if slot_index < 0 or slot_index >= max_slots:
        return
    
    var slot: InventorySlot = slots[slot_index]
    if slot.is_empty():
        return
    
    var item: ItemData = slot.item_data
    var was_consumed: bool = item.use(user)

    if was_consumed:
        slot.quantity -= 1
        if slot.quantity <= 0:
            slot.clear()
        
        _recalculate_weight()
        inventory_updated.emit()

    elif item is WeaponData:
        slot.is_equipped = not slot.is_equipped
        inventory_updated.emit()


func _recalculate_weight() -> void:
    current_weight = 0.0
    for slot in slots:
        if not slot.is_empty():
            current_weight += slot.item_data.weight * slot.quantity


func get_inventory_weight() -> float:
    return current_weight