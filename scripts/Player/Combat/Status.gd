extends Node
class_name Status

@export var max_health: float = 100.0
@export var current_health: float = 100.0
@export var health_regen_rate: float = 0.0 # Health regeneration rate per second

@export var max_mana: float = 50.0
@export var current_mana: float = 50.0
@export var mana_regen_rate: float = 0.5 # Mana regeneration rate per

@export var max_stamina: float = 100.0
@export var current_stamina: float = 100.0
@export var stamina_regen_rate: float = 15.0 # Stamina regeneration rate per second
@export var stamina_exhausted: bool = false
@export var stamina_porcentage: float = 0.6 # Stamina % value at which the player is no longer exhausted
var stamina_recovery_threshold: float 

@export var invincible: bool = false
@export var invincibility_duration: float = 1.0 # Duration of invincibility in seconds after taking damage

@export var speed_buff_amount: float = 1.5 # Multiplier for speed buff
@export var speed_buff_duration: float = 5.0 # Duration of speed buff in
@export var speed_buff_timer: float = 0.0 # Timer for speed buff duration
@export var speed_buff_active: bool = true # Flag to indicate if speed buff is active
@export var walk_speed: float = 4.0
@export var run_speed: float = 7.0
@export var dodge_speed: float = 15.0
@export var jump_speed: float = 3.5
@export var exhausted_speed: float = 2.0

func _ready() -> void:
	current_health = max_health
	current_mana = max_mana
	current_stamina = max_stamina
	stamina_recovery_threshold = max_stamina * stamina_porcentage


func update(delta: float) -> void:
	if speed_buff_active:
		speed_buff_timer += delta
		if speed_buff_timer >= speed_buff_duration:
			speed_buff_active = false
			speed_buff_timer = 0.0

func heal(amount: float) -> void:
	current_health = min(current_health + amount, max_health)

func restore_mana(amount: float) -> void:
	current_mana = min(current_mana + amount, max_mana)

func restore_stamina(amount: float) -> void:
	current_stamina = min(current_stamina + amount, max_stamina)
	if stamina_exhausted and current_stamina >= stamina_recovery_threshold:
		stamina_exhausted = false

func reduce_stamina(amount: float) -> void:
	current_stamina = max(current_stamina - amount, 0)
	if current_stamina <= 0:
		stamina_exhausted = true

func regenerate_stamina(delta: float) -> void:
	current_stamina = min(current_stamina + stamina_regen_rate * delta, max_stamina)
	if stamina_exhausted and current_stamina >= stamina_recovery_threshold:
		stamina_exhausted = false

func has_enough_stamina(cost: float) -> bool:
	return current_stamina >= cost

func regenerate_mana(delta: float) -> void:
	current_mana = min(current_mana + mana_regen_rate * delta, max_mana)

func regenerate_health(delta: float) -> void:
	current_health = min(current_health + health_regen_rate * delta, max_health)


func apply_speed_buff(amount: float, duration: float) -> void:
	speed_buff_amount = amount
	speed_buff_duration = duration
	speed_buff_timer = 0.0
	speed_buff_active = true

func get_speed_boosted() -> bool:
	return speed_buff_active

func get_speed(state: String) -> float:
	var speed_buff_multiplier := speed_buff_amount if speed_buff_active else 1.0
	var speed := walk_speed

	match state:
		"Walk":
			speed = walk_speed
		"Run":
			speed = run_speed
		"Dodge":
			speed = dodge_speed
		"Jump":
			speed = jump_speed
		"Exhausted":
			speed = exhausted_speed
	return speed * speed_buff_multiplier
