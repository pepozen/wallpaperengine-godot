class_name WEMaterial


var passes: Array[Pass]


static func from_json(package: Package, data: Variant) -> WEMaterial:
	var mat = WEMaterial.new()
	for pazz in data["passes"]:
		mat.passes.append(Pass.from_json(package, pazz))
	return mat


class Pass:
	var blending: String
	var cullmode: String
	#var depthtest: bool
	#var depthwrite: bool
	var shader: String
	var textures: Array[ImageTexture] = []
	
	
	static func from_json(package: Package, data: Variant) -> Pass:
		var pazz = Pass.new()
		pazz.blending = data["blending"]
		pazz.cullmode = data["cullmode"]
		pazz.shader = data["shader"]
		for texture_file in data["textures"]:
			var tex = package.get_tex_entry(texture_file, "materials")
			pazz.textures.append(tex.to_texture())
		
		return pazz
