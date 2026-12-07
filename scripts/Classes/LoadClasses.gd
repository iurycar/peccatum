extends Node
class_name LoadClasses

func get_class_data(name_class: String) -> Dictionary:
    for class_data in classes:
        if class_data["name"] == name_class:
            return class_data
    return {}

@export var classes: Dictionary = {
    "warrior": {
        "name": "Warrior",
        "description": "A strong melee fighter with high health and defense.",
        "base_health": 150,
        "base_stamina": 100,
        "base_mana": 50,
        "base_weight": 80,
        "abilities": [
            {
                "name": "Aura Strike",
                "description": "A powerful strike with the weapon.",
                "stamina_cost": 10,
                "cooldown": 1.0,
                "damage": 25
            },
            {
                "name": "Shield Block",
                "description": "Defend against an incoming attack.",
                "stamina_cost": 20,
                "cooldown": 5.0,
                "damage_reduction": 50
            },
            {
                "name": "Berserk",
                "description": "Enter a state of rage, increasing damage but decreasing defense.",
                "stamina_cost": 30,
                "cooldown": 20.0,
                "duration": 10.0,
                "damage_multiplier": 1.5,
                "defense_multiplier": 0.5
            }
        ]
    },
    "mage": {
        "name": "Mage",
        "description": "A powerful spellcaster with high mana and ranged attacks.",
        "base_health": 80,
        "base_stamina": 60,
        "base_mana": 200,
        "base_weight": 70,
        "abilities": [
            {
                "name": "Fireball",
                "description": "A powerful fire spell that damages enemies in a small area.",
                "mana_cost": 20,
                "cooldown": 3.0,
                "damage": 40
            },
            {
                "name": "Ice Spike",
                "description": "A sharp spike of ice that pierces the target.",
                "mana_cost": 15,
                "cooldown": 2.0,
                "damage": 30
            },
            {
                "name": "Teleport",
                "description": "Instantly move to a different location.",
                "mana_cost": 50,
                "cooldown": 10.0
            }
        ]
    },
    "rogue": {
        "name": "Rogue",
        "description": "A stealthy and agile character with high critical damage.",
        "base_health": 100,
        "base_stamina": 120,
        "base_mana": 40,
        "base_weight": 65,
        "abilities": [
            {
                "name": "Backstab",
                "description": "Hidden attacks deals critical damage.",
                "stamina_cost": 20,
                "cooldown": 5.0,
                "damage_multiplier": 2.0
            },
            {
                "name": "Stealth",
                "description": "Become invisible and move undetected.",
                "stamina_cost": 10,
                "cooldown": 10.0,
                "duration": 5.0
            }
        ]
    }
}
