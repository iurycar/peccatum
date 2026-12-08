extends Node

# This script is responsible for loading text files and storing their content in a dictionary.
# The text files should be in JSON format, with the following structure:
#   en-us.json:
#     {
#        If it's a dialogue, the structure should be:
#       "first_text": [
#           "Line 1",
#           "Line 2",
#           "Line 3"
#       ],
#       if it's a item description, the structure should be:
#       "basic_health_potion": {
#           "name": "Basic Health Potion",
#           "description": "Restores 10 health points.",
#       }
#     }

var files_path: String = "res://scripts/Texts"
var current_language: String = "en-us"
var text_dict: Dictionary = {}

signal language_changed(new_language: String)

func _ready() -> void:
	# Get language from the project settings and load the corresponding text file
	var saved_lang = ProjectSettings.get_setting("application/config/language", "en-us")
	set_language(saved_lang)


func set_language(language: String) -> void:
	var filename := "%s/%s.json" % [files_path, language]
	if not FileAccess.file_exists(filename):
		push_error("File '%s' not found" % filename)
		return
	
	var file := FileAccess.open(filename, FileAccess.READ)
	if not file:
		push_error("Failed to open file '%s'" % filename)
		return

	var parsed_data = JSON.parse_string(file.get_as_text())
	file.close()

	if typeof(parsed_data) != TYPE_DICTIONARY:
		push_error("Invalid JSON root in '%s'" % filename)
		return
	
	current_language = language
	text_dict = parsed_data
	language_changed.emit(current_language)


func get_entry(key: StringName) -> Variant:
	if not text_dict.has(key):
		push_warning("Key '%s' not found in text dictionary for language '%s'" % [key, current_language])
		return null
	return text_dict[String(key)]
