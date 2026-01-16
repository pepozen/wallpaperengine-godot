class_name WEScene


var json: JSON
var package: Package

var objects: Array[WEObject] = []


func load_object_files() -> void:
	for obj in objects:
		obj.load_files(package)


func load_data(_package: Package, file: String):
	package = _package
	if file.get_extension() == "json":
		_load_data_json(file)


func _load_data_json(file: String) -> void:
	for entry: Package.Entry in package.entries:
		if entry.full_path.get_file() == file and entry.is_json():
			json = JSONUtil.parse(entry.data.get_string_from_utf8())
	
	assert(json != null, "unable to parse %s" % file)
	
	for object in json.data["objects"]:
		objects.append(WEObject.from_json(object))
