class_name Bytes

const SIZE_U8 = 1
const SIZE_S32 = 4
const SIZE_FLOAT = 4

class Buffer:
	var bytes: PackedByteArray
	var offset: int = 0
	
	
	func get_bytes(from: int, length: int) -> PackedByteArray:
		var ret = bytes.slice(from, from + length)
		return ret
	
	func read(length: int) -> PackedByteArray:
		var ret = get_bytes(offset, length)
		offset += length
		return ret
	
	func read_char() -> String:
		var code = bytes.decode_u8(offset)
		offset += SIZE_U8
		
		if code == 0:
			return ""
		
		var c = String.chr(code)
		return c

	func read_int() -> int:
		var i = bytes.decode_s32(offset)
		offset += SIZE_S32
		return i
	
	func read_uint() -> int:
		var i = bytes.decode_u32(offset)
		offset += SIZE_S32
		return i
	
	func read_float() -> float:
		var f = bytes.decode_float(offset)
		offset += SIZE_FLOAT
		return f

	func read_i_string(max_length: int = 255) -> String:
		var size = min(read_int(), max_length)
		var slice = bytes.slice(offset, offset + size)
		offset += size
		return slice.get_string_from_utf8()
	
	func read_n_string(max_length: int = -1) -> String:
		var result = ""
		var chr = read_char()
		
		while chr != "" and (max_length == -1 or result.length() < max_length):
			result += chr
			chr = read_char()
			
		return result


static func buffer(array: PackedByteArray) -> Buffer:
	var ret = Buffer.new()
	ret.bytes = array
	return ret
