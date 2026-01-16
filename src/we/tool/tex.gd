# thanks to https://github.com/notscuffed/repkg - MIT
class_name Tex


const EXTENSION = "tex"
const DOT_EXTENSION = "."+EXTENSION
const RENDER_TEXTURE_PREFIX = "_rt_"
const MAXIMUM_IMAGE_COUNT = 100
const MAXIMUM_MIPMAP_COUNT = 32
const MAXIMUM_MIPMAP_BYTE_COUNT = 1_000_000_000
const MAXIMUM_FRAME_COUNT = 100_000


var magic1: String
var magic2: String
var header: TexHeader
var container: TexImageContainer
var frame_info: TexFrameInfoContainer

var is_gif: bool
var is_video: bool
var first_image: TexImage


class TexHeader:
	var format: TexFormat
	var flags: TexFlags
	var texture_width: int
	var texture_height: int
	var image_width: int
	var image_height: int
	var unk_int: int


class TexImageContainer:
	var magic: String
	var image_format: FreeImageFormat
	var images: Array[TexImage]
	var version: TexImageContainerVersion


class TexFrameInfoContainer:
	var magic: String
	var frames: Array[TexFrameInfo]
	var gif_width: int
	var gif_height: int


class TexImage:
	var mipmaps: Array[TexMipmap]
	var first_mipmap: TexMipmap


class TexMipmap:
	var bytes: PackedByteArray
	var width: int
	var height: int
	var decompressed_bytes_count: int
	var is_lz4_compressed: bool
	var format: MipmapFormat


class TexFrameInfo:
	var image_id: int
	var frametime: float
	var x: float
	var y: float
	var width: float
	var width_y: float
	var height_x: float
	var height: float


class ImageResult:
	var bytes: PackedByteArray
	var format: MipmapFormat


enum TexFlags {
	NONE = 0,
	NO_INTERPOLATION = 1,
	CLAMP_UVS = 2,
	IS_GIF = 4,
	# placeholders
	UNK3 = 8,
	UNK4 = 16,
	IS_VIDEO_TEXTURE = 32,
	UNK6 = 64,
	UNK7 = 128,
}

enum TexImageContainerVersion {
	Invalid = 0,
	VERSION_1 = 1,
	VERSION_2 = 2,
	VERSION_3 = 3,
	VERSION_4 = 4,
}

enum TexFormat {
	RGBA8888 = 0,
	DXT5 = 4,
	DXT3 = 6,
	DXT1 = 7,
	RG88 = 8,
	R8 = 9,
}

enum FreeImageFormat {
	FIF_UNKNOWN = -1,
	FIF_BMP = 0,
	FIF_ICO = 1,
	FIF_JPEG = 2,
	FIF_JNG = 3,
	FIF_KOALA = 4,
	FIF_LBM = 5,
	FIF_IFF = 5,
	FIF_MNG = 6,
	FIF_PBM = 7,
	FIF_PBMRAW = 8,
	FIF_PCD = 9,
	FIF_PCX = 10,
	FIF_PGM = 11,
	FIF_PGMRAW = 12,
	FIF_PNG = 13,
	FIF_PPM = 14,
	FIF_PPMRAW = 15,
	FIF_RAS = 16,
	FIF_TARGA = 17,
	FIF_TIFF = 18,
	FIF_WBMP = 19,
	FIF_PSD = 20,
	FIF_CUT = 21,
	FIF_XBM = 22,
	FIF_XPM = 23,
	FIF_DDS = 24,
	FIF_GIF = 25,
	FIF_HDR = 26,
	FIF_FAXG3 = 27,
	FIF_SGI = 28,
	FIF_EXR = 29,
	FIF_J2K = 30,
	FIF_JP2 = 31,
	FIF_PFM = 32,
	FIF_PICT = 33,
	FIF_RAW = 34,
	FIF_MP4 = 35,
}

enum MipmapFormat {
	Invalid = 0,
	RGBA8888 = 1,
	R8 = 2,
	RG88 = 3,
	CompressedDXT5,
	CompressedDXT3,
	CompressedDXT1,
	VideoMp4,
	# Keep '= 1000' because MipmapFormatExtensions.IsImage uses this to check if format is an image format
	ImageBMP = 1000,
	ImageICO,
	ImageJPEG,
	ImageJNG,
	ImageKOALA,
	ImageLBM,
	ImageIFF,
	ImageMNG,
	ImagePBM,
	ImagePBMRAW,
	ImagePCD,
	ImagePCX,
	ImagePGM,
	ImagePGMRAW,
	ImagePNG,
	ImagePPM,
	ImagePPMRAW,
	ImageRAS,
	ImageTARGA,
	ImageTIFF,
	ImageWBMP,
	ImagePSD,
	ImageCUT,
	ImageXBM,
	ImageXPM,
	ImageDDS,
	ImageGIF,
	ImageHDR,
	ImageFAXG3,
	ImageSGI,
	ImageEXR,
	ImageJ2K,
	ImageJP2,
	ImagePFM,
	ImagePICT,
	ImageRAW,
}


static func from(data: PackedByteArray) -> Tex:
	var tex = Tex.new()
	var buffer = Bytes.buffer(data)
	
	tex.magic1 = buffer.read_n_string(16)
	tex.magic2 = buffer.read_n_string(16)
	
	tex._load_header_from(buffer)
	tex._load_container_from(buffer, tex.header.format)
	
	tex.is_gif = (tex.header.flags & TexFlags.IS_GIF) == TexFlags.IS_GIF
	tex.is_video = (tex.header.flags & TexFlags.IS_VIDEO_TEXTURE) == TexFlags.IS_VIDEO_TEXTURE
	tex.first_image = tex.container.images.get(0)
	
	if tex.is_gif:
		tex.frame_info = tex._load_info_container_from(buffer)
	
	return tex


func to_texture() -> ImageTexture:
	return ImageTexture.create_from_image(to_gd_image())


func to_gd_image() -> Image:
	var img = to_image()
	var ret = Image.create_empty(header.image_width, header.image_height, false, Image.FORMAT_RGBA8)
	match img.format:
		MipmapFormat.ImageBMP:
			ret.load_bmp_from_buffer(img.bytes)
		MipmapFormat.ImageDDS:
			ret.load_dds_from_buffer(img.bytes)
		MipmapFormat.ImageJPEG:
			ret.load_jpg_from_buffer(img.bytes)
		MipmapFormat.ImagePNG:
			ret.load_png_from_buffer(img.bytes)
		MipmapFormat.ImageTARGA:
			ret.load_tga_from_buffer(img.bytes)
	return ret


func to_image() -> ImageResult:
	#print("converting tex to image...")
	if is_gif:
		# gif is not supported by godot so we just return a still image
		print("tex file is gif")
	var source_mipmap: TexMipmap = first_image.first_mipmap;
	var result = ImageResult.new()
	
	if is_video:
		print("tex file is video")
		assert(source_mipmap.bytes.size() < 12, "expected mp4 magic header")
		var mp4_magic = source_mipmap.bytes.slice(4, 8).get_string_from_ascii()
		assert(mp4_magic.to_lower() in ["ftypisom", "ftypmsnv", "ftypmp42"], "expected mp4 magic header")
		
		result.bytes = source_mipmap.bytes
		result.format = MipmapFormat.VideoMp4
		return result
	
	#print("mipmap format: ", MipmapFormat.find_key(source_mipmap.format), \
	   #" | is_raw: ", _is_raw_format(source_mipmap.format), \
	   #" | is_compressed: ", _is_compressed(source_mipmap.format))
	
	if _is_raw_format(source_mipmap.format):
		var image = _image_from_raw_format(source_mipmap)
		
		if source_mipmap.width != header.image_width or\
		   source_mipmap.height != header.image_height:
			if not image.is_compressed():
				image.crop(header.image_width, header.image_height)
		
		result.bytes = image.save_png_to_buffer()
		result.format = MipmapFormat.ImagePNG
		return result
	
	if _is_compressed(source_mipmap.format):
		var image = _image_from_compressed(source_mipmap)
		
		if source_mipmap.width != header.image_width or\
		   source_mipmap.height != header.image_height:
			if not image.is_compressed():
				image.crop(header.image_width, header.image_height)
		
		result.bytes = image.save_png_to_buffer()
		result.format = MipmapFormat.ImagePNG
		return result
	
	result.bytes = source_mipmap.bytes
	result.format = source_mipmap.format
	return result


func raw_bytes() -> PackedByteArray:
	return first_image.first_mipmap.bytes;


static func _image_from_raw_format(map: TexMipmap, width: int = map.width, height: int = map.height, bytes: PackedByteArray = map.bytes) -> Image:
	match map.format:
		MipmapFormat.R8:
			if bytes.is_empty():
				return Image.create_empty(width, height, false, Image.FORMAT_L8)
			else:
				return Image.create_from_data(width, height, false, Image.FORMAT_L8, bytes)
		MipmapFormat.RG88:
			if bytes.is_empty():
				return Image.create_empty(width, height, false, Image.FORMAT_RGB8)
			else:
				return Image.create_from_data(width, height, false, Image.FORMAT_RGB8, bytes)
		MipmapFormat.RGBA8888:
			if bytes.is_empty():
				return Image.create_empty(width, height, false, Image.FORMAT_RGBA8)
			else:
				return _compresss_RGBA8888(width, height, bytes)
		_:	
			assert(false, "mipmap format: %s is not supported" % map.format)
	return


static func _image_from_compressed(map: TexMipmap, width: int = map.width, height: int = map.height, bytes: PackedByteArray = map.bytes) -> Image:
	match map.format:
		MipmapFormat.CompressedDXT5:
			if bytes == null:
				return Image.create_empty(width, height, false, Image.FORMAT_DXT5)
			else:
				return Image.create_from_data(width, height, true, Image.FORMAT_DXT5, bytes)
		MipmapFormat.CompressedDXT3:
			if bytes == null:
				return Image.create_empty(width, height, false, Image.FORMAT_DXT3)
			else:
				return Image.create_from_data(width, height, true, Image.FORMAT_DXT3, bytes)
		MipmapFormat.CompressedDXT1:
			if bytes == null:
				return Image.create_empty(width, height, false, Image.FORMAT_DXT1)
			else:
				return Image.create_from_data(width, height, true, Image.FORMAT_DXT1, bytes)
		_:
			assert(false, "mipmap format: %s is not supported" % map.format)
	return


func _load_header_from(buffer: Bytes.Buffer):
	header = TexHeader.new()
	
	header.format = buffer.read_int() as TexFormat
	header.flags = buffer.read_int() as TexFlags
	header.texture_width = buffer.read_int()
	header.texture_height = buffer.read_int()
	header.image_width = buffer.read_int()
	header.image_height = buffer.read_int()
	header.unk_int = buffer.read_uint()


func _load_container_from(buffer: Bytes.Buffer, tex_format: TexFormat):
	container = TexImageContainer.new()
	container.magic = buffer.read_n_string(16)
	
	var image_count = buffer.read_int()
	assert(image_count < MAXIMUM_IMAGE_COUNT, "image count too high %s/%s" % [image_count, MAXIMUM_IMAGE_COUNT])
	
	match container.magic:
		"TEXB0001":
			container.version = TexImageContainerVersion.VERSION_1
		"TEXB0002":
			container.version = TexImageContainerVersion.VERSION_2
		"TEXB0003":
			container.version = TexImageContainerVersion.VERSION_3
			container.image_format = buffer.read_int() as FreeImageFormat
		"TEXB0004":
			container.version = TexImageContainerVersion.VERSION_4
			var format = buffer.read_int()
			var is_video_mp4 = buffer.read_int() == 1
			if format ==FreeImageFormat.FIF_UNKNOWN and is_video_mp4:
				format =FreeImageFormat.FIF_MP4
			container.image_format = format as FreeImageFormat
		_:
			assert(false, "unknown magic string %s" % container.magic)
	
	if container.version == TexImageContainerVersion.VERSION_4 and container.image_format !=FreeImageFormat.FIF_MP4:
		container.version = TexImageContainerVersion.VERSION_3
	
	for n in range(0, image_count):
		container.images.append(load_image_from(buffer, tex_format))
	
	return container


func load_image_from(buffer: Bytes.Buffer, tex_format: TexFormat) -> TexImage:
	var image = TexImage.new()
	
	var mipmap_count = buffer.read_int()
	assert(mipmap_count < MAXIMUM_MIPMAP_COUNT, "mipmap count too high %s/%s" % [mipmap_count,MAXIMUM_MIPMAP_COUNT])
	
	var function = _mipmap_reader_for(container.version)
	var format = _get_mipmap_format_from(container.image_format, tex_format)
	
	for n in range(0, mipmap_count):
		var mipmap: TexMipmap = function.call(buffer)
		mipmap.format = format
		_decompress_mipmap(mipmap)
		image.mipmaps.append(mipmap)
	
	image.first_mipmap = image.mipmaps.get(0)
	return image


func _load_info_container_from(buffer: Bytes.Buffer):
	frame_info = TexFrameInfoContainer.new()
	
	frame_info.magic = buffer.read_n_string(16)
	
	var frame_count = buffer.read_int()
	assert(frame_count < MAXIMUM_FRAME_COUNT, "frame count too high %s/%s" % [frame_count,MAXIMUM_FRAME_COUNT])
	
	match frame_info.magic:
		"TEXS0001", "TEXS0002":
			print_debug("ignoring frame_info.magic first pass...")
		"TEXS0003":
			frame_info.gif_width = buffer.read_int()
			frame_info.gif_height = buffer.read_int()
		_:
			assert(false, "unknown frame_info.magic %s" % frame_info.magic)
	
	match frame_info.magic:
		"TEXS0001":
			for n in range(0, frame_count):
				var frame = TexFrameInfo.new()
				
				frame.image_id = buffer.read_int()
				frame.frametime = buffer.read_float()
				frame.x = buffer.read_int()
				frame.y = buffer.read_int()
				frame.width = buffer.read_int()
				frame.width_y = buffer.read_int()
				frame.height_x = buffer.read_int()
				frame.height = buffer.read_int()
				
				frame_info.frames.append(frame)
		"TEXS0002","TEXS0003":
			for n in range(0, frame_count):
				var frame = TexFrameInfo.new()
				
				frame.image_id = buffer.read_int()
				frame.frametime = buffer.read_float()
				frame.x = buffer.read_float()
				frame.y = buffer.read_float()
				frame.width = buffer.read_float()
				frame.width_y = buffer.read_float()
				frame.height_x = buffer.read_float()
				frame.height = buffer.read_float()
				
				frame_info.frames.append(frame)
		_:
			assert(false, "unknown frame_info.magic %s" % frame_info.magic)
	
	# TEXS0001 and TEXS0002 don't save gif width/height so we will get it from first frame
	if frame_info.gif_width == 0 or frame_info.gif_height == 0:
		var first_frame = (frame_info.frames[0] as TexFrameInfo)
		frame_info.gif_width = first_frame.width as int 
		frame_info.gif_height = first_frame.height as int


static func _read_mipmap_v1(buffer: Bytes.Buffer) -> TexMipmap:
	var mipmap = TexMipmap.new()
	mipmap.width = buffer.read_int()
	mipmap.height = buffer.read_int()
	mipmap.bytes = _read_mipmap_bytes(buffer)
	return mipmap


static func _read_mipmap_v2(buffer: Bytes.Buffer) -> TexMipmap:
	var mipmap = TexMipmap.new()
	mipmap.width = buffer.read_int()
	mipmap.height = buffer.read_int()
	mipmap.is_lz4_compressed = buffer.read_int() == 1
	mipmap.decompressed_bytes_count = buffer.read_int()
	mipmap.bytes = _read_mipmap_bytes(buffer)
	return mipmap


static func _read_mipmap_v3(buffer: Bytes.Buffer) -> TexMipmap:
	return _read_mipmap_v2(buffer)


static func _read_mipmap_v4(buffer: Bytes.Buffer) -> TexMipmap:
	var mipmap = TexMipmap.new()
	
	# FIXME what is this for?
	var _param1 = buffer.read_int()
	var _param2 = buffer.read_int()
	var _condition_json = buffer.read_n_string()
	var _param3 = buffer.read_int()
	#
	
	mipmap.width = buffer.read_int()
	mipmap.height = buffer.read_int()
	mipmap.is_lz4_compressed = buffer.read_int() == 1
	mipmap.decompressed_bytes_count = buffer.read_int()
	mipmap.bytes = _read_mipmap_bytes(buffer)
	
	return mipmap


static func _read_mipmap_bytes(buffer: Bytes.Buffer):
	var count = buffer.read_int()
	assert(count < MAXIMUM_MIPMAP_BYTE_COUNT, "mipmap byte count too high %s/%s" % [count,MAXIMUM_MIPMAP_BYTE_COUNT])
	return buffer.read(count)


static func _mipmap_reader_for(version: TexImageContainerVersion) -> Callable:
	match version:
		TexImageContainerVersion.VERSION_1:
			return _read_mipmap_v1
		TexImageContainerVersion.VERSION_2:
			return _read_mipmap_v2
		TexImageContainerVersion.VERSION_3:
			return _read_mipmap_v3
		_:
			return _read_mipmap_v4


static func _decompress_mipmap(mipmap: TexMipmap) -> void:
	if mipmap.is_lz4_compressed:
		#print("decompressing lz4 mipmap")
		mipmap.bytes = _lz4_decompress(mipmap.bytes, mipmap.decompressed_bytes_count)
		mipmap.is_lz4_compressed = false


static func _lz4_decompress(bytes: PackedByteArray, count: int) -> PackedByteArray:
	return MoreCompression.decompress(bytes, count, MoreCompression.CompressionMode.COMPRESSION_LZ4)


static func _get_mipmap_format_from(image_format:FreeImageFormat, tex_format: TexFormat) -> MipmapFormat:
	if image_format !=FreeImageFormat.FIF_UNKNOWN:
		return _get_mipmap_format_from_fif(image_format)
	
	match tex_format:
		TexFormat.RGBA8888:
			return MipmapFormat.RGBA8888
		TexFormat.DXT5:
			return MipmapFormat.CompressedDXT5
		TexFormat.DXT3:
			return MipmapFormat.CompressedDXT3
		TexFormat.DXT1:
			return MipmapFormat.CompressedDXT1
		TexFormat.R8:
			return MipmapFormat.R8
		TexFormat.RG88:
			return MipmapFormat.RG88
		_:
			assert(false, "invalid tex_format %s" % tex_format)
	return MipmapFormat.Invalid


static func _get_mipmap_format_from_fif(image_format:FreeImageFormat) -> MipmapFormat:
	match image_format:
		FreeImageFormat.FIF_BMP:
			return MipmapFormat.ImageBMP
		FreeImageFormat.FIF_ICO:
			return MipmapFormat.ImageICO
		FreeImageFormat.FIF_JPEG:
			return MipmapFormat.ImageJPEG
		FreeImageFormat.FIF_JNG:
			return MipmapFormat.ImageJNG
		FreeImageFormat.FIF_KOALA:
			return MipmapFormat.ImageKOALA
		FreeImageFormat.FIF_LBM:
			return MipmapFormat.ImageLBM
		FreeImageFormat.FIF_MNG:
			return MipmapFormat.ImageMNG
		FreeImageFormat.FIF_PBM:
			return MipmapFormat.ImagePBM
		FreeImageFormat.FIF_PBMRAW:
			return MipmapFormat.ImagePBMRAW
		FreeImageFormat.FIF_PCD:
			return MipmapFormat.ImagePCD
		FreeImageFormat.FIF_PCX:
			return MipmapFormat.ImagePCX
		FreeImageFormat.FIF_PGM:
			return MipmapFormat.ImagePGM
		FreeImageFormat.FIF_PGMRAW:
			return MipmapFormat.ImagePGMRAW
		FreeImageFormat.FIF_PNG:
			return MipmapFormat.ImagePNG
		FreeImageFormat.FIF_PPM:
			return MipmapFormat.ImagePPM
		FreeImageFormat.FIF_PPMRAW:
			return MipmapFormat.ImagePPMRAW
		FreeImageFormat.FIF_RAS:
			return MipmapFormat.ImageRAS
		FreeImageFormat.FIF_TARGA:
			return MipmapFormat.ImageTARGA
		FreeImageFormat.FIF_TIFF:
			return MipmapFormat.ImageTIFF
		FreeImageFormat.FIF_WBMP:
			return MipmapFormat.ImageWBMP
		FreeImageFormat.FIF_PSD:
			return MipmapFormat.ImagePSD
		FreeImageFormat.FIF_CUT:
			return MipmapFormat.ImageCUT
		FreeImageFormat.FIF_XBM:
			return MipmapFormat.ImageXBM
		FreeImageFormat.FIF_XPM:
			return MipmapFormat.ImageXPM
		FreeImageFormat.FIF_DDS:
			return MipmapFormat.ImageDDS
		FreeImageFormat.FIF_GIF:
			return MipmapFormat.ImageGIF
		FreeImageFormat.FIF_HDR:
			return MipmapFormat.ImageHDR
		FreeImageFormat.FIF_FAXG3:
			return MipmapFormat.ImageFAXG3
		FreeImageFormat.FIF_SGI:
			return MipmapFormat.ImageSGI
		FreeImageFormat.FIF_EXR:
			return MipmapFormat.ImageEXR
		FreeImageFormat.FIF_J2K:
			return MipmapFormat.ImageJ2K
		FreeImageFormat.FIF_JP2:
			return MipmapFormat.ImageJP2
		FreeImageFormat.FIF_PFM:
			return MipmapFormat.ImagePFM
		FreeImageFormat.FIF_PICT:
			return MipmapFormat.ImagePICT
		FreeImageFormat.FIF_RAW:
			return MipmapFormat.ImageRAW
		FreeImageFormat.FIF_MP4:
			return MipmapFormat.VideoMp4
		FreeImageFormat.FIF_UNKNOWN,_:
			assert(false, "unsupported free image format %s" % image_format)
			return MipmapFormat.Invalid


static func _compresss_RGBA8888(width: int, height: int, bytes: PackedByteArray) -> Image:
	# TODO
	var img = Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, bytes)
	img.compress(Image.COMPRESS_ETC2)
	return img


static func is_render_target(name: String) -> bool:
	return name.begins_with(Tex.RENDER_TEXTURE_PREFIX)

static func _is_image(format: MipmapFormat) -> bool:
	return format >= 1000

static func _is_raw_format(format: MipmapFormat) -> bool:
	return format in range(1,4)

static func _is_compressed(format: MipmapFormat) -> bool:
	return format in [MipmapFormat.CompressedDXT5, MipmapFormat.CompressedDXT3, MipmapFormat.CompressedDXT1]
