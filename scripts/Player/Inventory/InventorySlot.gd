extends RefCounted
class_name InventorySlot

var item_data: ItemData = null
var quantity: int = 0
var current_durability: float = -1.0
var is_equipped: bool = false

func is_empty() -> bool:
    return item_data == null or quantity <= 0

func can_stack_with(data: ItemData) -> bool:
    return not is_empty() and item_data == data and quantity < item_data.max_stack_size