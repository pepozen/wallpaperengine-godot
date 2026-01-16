class_name Loader
extends Node


const WE_STEAM_PATH = "steamapps/common/wallpaper_engine"
static var instance: Loader

var project_path: String
var steam_library: String
var we_project: WEProject
var we_scene: WEScene

@export var scene: Scene


func _init() -> void:
	instance = self


func _ready() -> void:
	_load_project(project_path)
	_load_scene(project_path)
	we_scene.load_object_files()
	scene.load_we(we_scene)


func _load_project(path: String):
	print("\n:: opening '", path, "'", "\n")
	we_project = WEProject.new();
	we_project.open(path)


func _load_scene(path: String):
	print("\n:: loading scene", "\n")
	var package = Package.extract(path)
	we_scene = WEScene.new()
	we_scene.load_data(package, we_project.file)


func load_common_asset_tex(path: String) -> Tex:
	var dir = _asset_path().path_join("materials")
	var file = dir.path_join(path) + Tex.DOT_EXTENSION
	if not FileAccess.file_exists(file):
		return
	var data = FileAccess.get_file_as_bytes(file)
	return Tex.from(data)


func load_common_asset_shader(path: String) -> String:
	var dir = _asset_path().path_join("shaders")
	var file = dir.path_join(path)
	if not FileAccess.file_exists(file):
		return ""
	return FileAccess.get_file_as_string(file)


func _asset_path() -> String:
	return steam_library.path_join(WE_STEAM_PATH).path_join("assets")
