extends Node
class_name Settings

@export var language: String = "pt-br"

func change_language(new_language: String) -> void:
    language = new_language
    ProjectSettings.set_setting("application/config/language", new_language)
    ProjectSettings.save()