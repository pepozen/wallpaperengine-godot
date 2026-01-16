class_name JSONUtil


static func parse(text: String) -> JSON:
	var json = JSON.new()
	var result = json.parse(text, true)
	match result:
		OK:
			return json
		_:
			assert(false, json.get_error_message())
	return


static func decode_vector3(text: String) ->  Vector3:
	var split = text.split(" ")
	var x = float(split[0])
	var y = float(split[1])
	var z = float(split[2])
	return Vector3(x, y, z)


static func decode_vector2(text: String) -> Vector2:
	var split = text.split(" ")
	var x = float(split[0])
	var y = float(split[1])
	return Vector2(x, y)
