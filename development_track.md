

# Mechanics

## Texts
Objects that contain text must have a `text_name`, which will be used to retrieve the `text_content` in the language specified in the settings.
Even itens `descriptions`, `missions titles`, etc.
UI will work with CSV.

## Classes
* Have a "class" parent script: Class.gd or Role.gd
  - Role.gd would load json data
* Child scripts (Warrior, Monk, Mage, Rogue, Tourist, etc.) that extend Role
  - these would load json data specific to the class, and update or override data from Role
* Actor scripts (Player.gd, Enemy.gd, etc.) that use an instantiated Role sub-class (Mage, for example)
* A separate character creation script would instantiate the class and pass it to the actor

## Inventory
The invetory has 40 slots, and the last 4 is the equipped item:
36 -> First Weapon/Tool
37 -> Second Weapon/Tool
38 -> Shield
39 -> Small Tool (lamp, etc.)

### Double jump and gliding
In `FallState`, it's possible to add a double jump ability and a gliding mechanics. Checking if the player is on fall state and it's holding a item or has a class ability.

### Analog stick pressure
Determine the speed of the player based in the analog stick pressure. In file `InputController`.