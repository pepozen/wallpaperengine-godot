# thanks to https://github.com/notscuffed/repkg - MIT
class_name Package

var string: String
var entries: Array[Entry]


class Entry:
	var full_path: String
	var extension: String
	var type: EntryType
	var offset: int
	var length: int
	var data: PackedByteArray
	
	
	func is_tex() -> bool:
		return type == EntryType.Tex
	
	func is_json() -> bool:
		return extension == "json"
	
	
	static func from(_full_path: String, _offset: int, _length: int) -> Entry:
		var entry = Entry.new()
		entry.full_path = _full_path
		entry.extension = _full_path.get_extension()
		entry.offset = _offset
		entry.length = _length
		entry.type = get_type(_full_path)
		return entry

	static func get_type(path: String):
		if path.get_extension() == Tex.EXTENSION:
			return EntryType.Tex
		return EntryType.Binary


enum EntryType {
	Binary,
	Tex
}


func get_json_entry(path: String) -> Variant:
	var entry = _get_entry(path)
	assert(entry.is_json(), "entry type is not json")
	return JSONUtil.parse(entry.data.get_string_from_utf8()).data


func get_tex_entry(path: String, base_dir: String = "") -> Tex:
	var entry = _get_entry(path, base_dir, Tex.DOT_EXTENSION)
	if entry == null:
		return
	assert(entry.is_tex(), "entry type is not tex")
	
	return Tex.from(entry.data)


func _get_entry(path: String, base_dir: String = "", ext: String = "") -> Package.Entry:
	for entry in entries:
		if not base_dir.is_empty():
			if entry.full_path == base_dir.path_join(path + ext):
				return entry
		else:
			if entry.full_path == path:
				return entry
	return


static func extract(dir_path: String) -> Package:
	for file in DirAccess.get_files_at(dir_path):
		if file.get_extension() == "pkg":
			return _extract(dir_path.path_join(file))
	return null


static func _extract(file: String) -> Package:
	print("extracting '", file, "'")
	
	var bytes = FileAccess.get_file_as_bytes(file)
	var buffer = Bytes.buffer(bytes)
	var package = Package.new()
	package.string = buffer.read_i_string(32)
	print("header: ", package.string)
	package.entries = _parse_entries(buffer)
	return package


static func _parse_entries(buffer: Bytes.Buffer) -> Array[Entry]:
	var count = buffer.read_int()
	print("entry count: ", count)
	print("parsing entries...")
	var list: Array[Entry] = []
	for n in range(0, count):
		var entry_path = buffer.read_i_string()
		var entry_offset = buffer.read_int()
		var entry_length = buffer.read_int()
		list.append(Entry.from(entry_path, entry_offset, entry_length))
	print("loading entries...")
	var start = buffer.offset
	for entry in list:
		entry.data = buffer.get_bytes(start + entry.offset, entry.length)
	return list
