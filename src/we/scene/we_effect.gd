class_name WEEffect


var file: String
var name: String
var group: String
var passes: Array[Pass] = [] # I'm extremely confused by this naming/file structure. Help
var effect_passes: Array[EffectPass]


static func from_json(package: Package, data: Variant) -> WEEffect:
	var effect = WEEffect.new()
	effect.file = data["file"]
	effect.name = effect.file.get_slice("/", 1)
	print("loaded effect ", effect.name)
	for pazz in data["passes"]:
		effect.passes.append(Pass.from_json(package, pazz))
	return effect


class Pass:
	var values: Dictionary
	var combos: Dictionary
	var textures: Array
	
	
	static func from_json(package: Package, data: Dictionary) -> Pass:
		var pazz = Pass.new()
		if data.has("constantshadervalues"):
			pazz.values = data["constantshadervalues"]
		if data.has("combos"):
			pazz.combos = data["combos"]
		if data.has("textures"):
			for texture in data["textures"]:
				if texture == null:
					pazz.textures.append(null)
					continue
				var tex = package.get_tex_entry(texture, "materials")
				if tex == null:
					tex = Loader.instance.load_common_asset_tex(texture)
				if tex == null and Tex.is_render_target(texture):
					pazz.textures.append(texture)
				if tex != null:
					pazz.textures.append(tex)
		return pazz


class EffectPass:
	var material: EffectMaterial


class EffectMaterial:
	var passes: Array[EffectMaterialPass]


class EffectMaterialPass:
	var shader: String
	var blending: String
	var depth_test: String
	var depth_write: String
	var cullmode: String
