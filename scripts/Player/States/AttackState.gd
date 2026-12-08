extends Node
class_name AttackState

@export var attack_duration: float = 0.5
@export var recovery_duration: float = 0.3

var attack_timer: float = 0.0
var in_recovery: bool = false

func enter() -> void:
    animation_name = "Attack 1"
    super.enter()
    attack_timer = attack_duration
    in_recovery = false


func physics_update(delta: float) -> void:
    attack_time -= delta

    if attack_time <= 0.0 and not in_recovery:
        in_recovery = true
        attack_timer = recovery_duration
    elif attack_time <= 0.0 and in_recovery:
        state_machine.transition_to("Idle")
    
    player.velocity.y += player.get_player_gravity().y * delta
    player.move_and_slide()