extends ItemData
class_name ConsumableData

enum EffectType { HEAL, RESTORE_MANA, SPEED_BUFF }

@export var effect_type: EffectType = EffectType.HEAL
@export var effect_amount: float = 50.0
@export var duration: float = 0.0 # 0 = instant effect, >0 = duration in seconds
@export var cooldown: float = 1.0 # Time in seconds before the item can be used again

func use(user: Node) -> bool:
	var status = user.get_node_or_null("Status")
	if status == null:
		push_warning("User does not have a Status node.")
		return false
	
	match effect_type:
		EffectType.HEAL:
			if status.has_method("heal"):
				status.heal(effect_amount)
				return true
		EffectType.RESTORE_MANA:
			if status.has_method("restore_mana"):
				status.restore_mana(effect_amount)
				return true
		EffectType.SPEED_BUFF:
			if status.has_method("apply_speed_buff"):
				status.apply_speed_buff(effect_amount, duration)
				return true
	return false
