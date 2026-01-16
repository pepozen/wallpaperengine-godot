class_name WEProject
extends Node


@export var title: String
@export var type: Type
@export var file: String


enum Type {
	SCENE,
	VIDEO,
	WEB,
}


func open(path: String) -> void:
	var project_file = FileAccess.open(path.path_join("project.json"), FileAccess.READ)
	var project_json = JSONUtil.parse(project_file.get_as_text())
	from_json(project_json.data)
	
	print("loaded project '", title, "'")


func from_json(json_data: Variant) -> void:
	title = json_data["title"]
	file = json_data["file"]
	match (json_data["type"] as String).to_lower():
		"scene":
			type = Type.SCENE
		"video":
			type = Type.VIDEO
		"web":
			type = Type.WEB
	
	assert(type == Type.SCENE, "project type is %s!" % json_data["type"])
