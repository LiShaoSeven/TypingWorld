extends Control

var pic = ["res://art/ocean/ocean1.png",
	"res://art/ocean/ocean2.png",
	"res://art/ocean/ocean3.png"]
var now_pl = 0;
var define_extention = [
	"png","jpg","jpeg","bmp","tga","webp","svg"]
var using_u = false
var wait_time_u = 1
var modulate_a = "ffffff64"

func _ready() -> void:
	fit_to_screen()
	var exe_full_path = OS.get_executable_path()
	var exe_dir = exe_full_path.get_base_dir()
	var pic_u = dir_contents(exe_dir)
	if !pic_u.is_empty():
		pic = pic_u
		using_u = true
	$Timer.wait_time = float(wait_time_u)
	$Sprite2D.modulate = Color(modulate_a)
	_start_timing()

func _on_timer_timeout() -> void:
	if using_u:
		$Sprite2D.texture = load_external_texture(pic[now_pl])
	else:
		$Sprite2D.texture = load(pic[now_pl])
	if now_pl >= pic.size()-1:
		now_pl = 0
	else:
		now_pl += 1

func _start_timing():
	if using_u:
		$Sprite2D.texture = load_external_texture(pic[now_pl])
	else:
		$Sprite2D.texture = load(pic[now_pl])
	if now_pl >= pic.size():
		now_pl = 0
	else:
		now_pl += 1
	$Timer.start(float(wait_time_u))


func dir_contents(path):
	var file_abs_paths = []
	var dir = DirAccess.open(path)
	if not dir:
		print("尝试访问路径时出错：", path)
		return file_abs_paths
	dir.make_dir("Background")
	dir.change_dir("Background")
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		var abs_path = dir.get_current_dir() + "/" + file_name
		if not dir.current_is_dir():
			if file_name.get_extension().to_lower() in define_extention:
				print("发现文件：", abs_path)
				file_abs_paths.append(abs_path) 
			elif file_name.get_extension().to_lower() == "waittime" and is_positive_float(file_name.get_basename()):
				wait_time_u = file_name.get_basename()
			elif file_name.get_extension().to_lower() == "modulate" and is_8bit_color_code(file_name.get_basename()):
				modulate_a = file_name.get_basename()
		file_name = dir.get_next()
	file_abs_paths.sort()
	dir.list_dir_end()
	return file_abs_paths


func load_external_texture(abs_path: String) -> Texture2D:
	var file = FileAccess.open(abs_path, FileAccess.READ)
	if not file:
		print("文件打开失败：", abs_path)
		return null
	var image_data = file.get_buffer(file.get_length())
	file.close()
	var image = Image.new()
	var err = image.load_png_from_buffer(image_data)  # 如果是其他格式，用对应的方法（如load_jpg_from_buffer）
	if err != OK:
		err = image.load_from_buffer(image_data, abs_path.get_extension())
		if err != OK:
			print("图片加载失败：", abs_path, " 错误码：", err)
			return null
	var texture = ImageTexture.create_from_image(image)
	return texture

func is_8bit_color_code(color_str: String) -> bool:
	var regex = RegEx.new()
	regex.compile("^#?([0-9a-fA-F]{8})$") 
	return regex.search(color_str.strip_edges()) != null
	
func is_positive_float(s: String) -> bool:
	return s != "" and s.to_float() > 0 and str(s.to_float()) == s
	

func fit_to_screen():
	if not $Sprite2D.texture:
		print("Sprite2D 没有设置纹理！")
		return
	
	# 1. 获取屏幕尺寸（视图大小）
	var screen_size = get_viewport_rect().size
	# 2. 获取纹理原始尺寸
	var tex_size = $Sprite2D.texture.get_size()
	
	# 3. 计算缩放比例（覆盖屏幕的最小比例）
	var scale_x = screen_size.x / tex_size.x
	var scale_y = screen_size.y / tex_size.y
	# 取较大值，确保完全覆盖屏幕（无黑边）
	var scale = max(scale_x, scale_y)
	
	# 4. 应用缩放（完全平铺）
	$Sprite2D.scale = Vector2(scale, scale)
	
	
