extends Node
class_name LoadText

# This script is responsible for loading text files and storing their content in a dictionary.
# The text files should be in JSON format, with the following structure:
#   en-us.json:
#     {
#       "first_text": [
#           "Line 1",
#           "Line 2",
#           "Line 3"
#       ]
#     }

var files_path: String = "res://scripts/Texts"
var text_dict: Dictionary = {}

func _ready() -> void:
    # Get language from the project settings and load the corresponding text file
    var language: String = ProjectSettings.get_setting("application/config/language")
    load_text(language)

func load_text(language: String) -> void:
    var filename := files_path + "/" + language + ".json"
    if not FileAccess.file_exists(filename):
        push_error("File '%s' not found" % filename)
        return
    
    var file := FileAccess.open(filename, FileAccess.READ)
    if not file:
        push_error("Failed to open file '%s'" % filename)
        return
    
    var json_content := file.get_as_text()
    file.close()

    var parsed_data = JSON.parse_string(json_content)

    if typeof(parsed_data) != TYPE_DICTIONARY:
        push_error("Failed to parse JSON from file '%s'" % filename)
        return

    text_dict = parsed_data

func get_text(text_name: String, language: String) -> Array:
    var content: Dictionary = text_dict.get(text_name, {})

    if content.is_empty():
        push_error("Text name '%s' not found" % text_name)
        return []
        
    if not content.has(language):
        push_error("Language '%s' not found for text '%s'" % [language, text_name])
        return []
        
    return content[language]