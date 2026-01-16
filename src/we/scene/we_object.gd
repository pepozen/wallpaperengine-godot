class_name WEObject


var id: int
var name: String
var image: String
var size: Vector2
var scale: Vector3
var origin: Vector3
var parallax_depth: Vector2
var material: WEMaterial
var effects: Array[WEEffect] = []
var _effects_json: Variant
# angles
# locktransforms
static func from_json(data: Variant) -> WEObject:
	var obj = WEObject.new()
	obj.id = data["id"]
	obj.name = data["name"]
	obj.image = data["image"]
	obj.size = JSONUtil.decode_vector2(data["size"])
	obj.scale = JSONUtil.decode_vector3(data["scale"])
	obj.origin = JSONUtil.decode_vector3(data["origin"])
	obj.parallax_depth = JSONUtil.decode_vector2(data["parallaxDepth"])
	obj._effects_json = data["effects"]
	return obj


func load_files(package: Package) -> void:
	var model = package.get_json_entry(image)
#	var model_autosize = model["autosize"]
	var model_material = model["material"]
	material = WEMaterial.from_json(package, package.get_json_entry(model_material))
	for effect in _effects_json:
		effects.append(WEEffect.from_json(package, effect))
