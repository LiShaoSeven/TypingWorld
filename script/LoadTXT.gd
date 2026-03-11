extends Node

var CUSTOM_FILE_PATH = "user://TypingSentence.txt"
var TRANSLATE_FILE_PATH = "user://Translate.txt"  # 翻译文件路径
var WORDCOLOR_PATH = "user://color.txt"
var custom_sentences = []
var translate_sentences = []  # 翻译文本数组（和原文数组一一对应）
var is_file_exist = false
var need_check_undefine_words = true
var need_check_too_long_lines = true

func _ready():
	# 修复1：先获取exe目录（改路径），再加载文件
	get_exe_directory()
	load_custom_text()
	get_parent().get_node("Label").modulate = scan_files_by_extension(get_exe_directory()+"/Sentence")
	load_translate_text()  # 加载翻译文本
	print("当前目录："+CUSTOM_FILE_PATH)

func get_exe_directory():
	var exe_full_path = OS.get_executable_path()
	var exe_dir = exe_full_path.get_base_dir()
	var sentence_folder = exe_dir + "/Sentence"
	var err = DirAccess.make_dir_absolute(sentence_folder)
	CUSTOM_FILE_PATH = sentence_folder + "/Sentence.txt"
	TRANSLATE_FILE_PATH = sentence_folder + "/Translate.txt"
	if OS.get_name() == "Windows":
		sentence_folder = sentence_folder.replace("/", "\\")
		CUSTOM_FILE_PATH = CUSTOM_FILE_PATH.replace("/", "\\")
		TRANSLATE_FILE_PATH = TRANSLATE_FILE_PATH.replace("/", "\\")
	return exe_dir
	
const MAX_FILE_SIZE = 180 * 1024 * 1024  # 180MB（对应82字符/行的200万行）

func load_custom_text():
	is_file_exist = FileAccess.file_exists(CUSTOM_FILE_PATH)
	if not is_file_exist:
		return

	# 检测文件大小，超限拒绝加载
	var file_size = get_file_size(CUSTOM_FILE_PATH)
	if file_size > MAX_FILE_SIZE:
		OS.alert("文件大小超过上限，无法加载")
		return

	var file = FileAccess.open(CUSTOM_FILE_PATH, FileAccess.READ)
	if not file:
		return

	custom_sentences.clear()
	while not file.eof_reached():
		var line = file.get_line().strip_edges()
		if line == "":
			continue
		
		if line.length() > 108 and need_check_too_long_lines:
			OS.alert("
                您的自定义输入文本中含有过长的行\n
                每行超过 108 字符可能导致显示不正确\n
                如果你不愿意出现这种情况，请修改自定义文本
			")
		
		var valid_line = ""
		if need_check_undefine_words:
			valid_line = validate_text(line)
			
		if valid_line != "":
			custom_sentences.append(valid_line)
			
		if line == "<DISABLELONGLINECHECK>":
			need_check_too_long_lines = false
			
		if line == "<DISABLECHECKUNDEFINECHAR>":
			need_check_undefine_words = false
	
	if custom_sentences.is_empty():
		is_file_exist = false
	file.close()

# 你原有的加载翻译文本函数（完全未改）
func load_translate_text():
	# 清空原有翻译数组
	translate_sentences.clear()
	
	# 检查翻译文件是否存在
	var is_trans_file_exist = FileAccess.file_exists(TRANSLATE_FILE_PATH)
	if not is_trans_file_exist:
		print("翻译文件不存在：", TRANSLATE_FILE_PATH)
		# 修复：用循环填充空字符串，保持数组长度一致
		translate_sentences.clear()
		for i in range(custom_sentences.size()):
			translate_sentences.append("")
		return

	# 检测翻译文件大小
	var trans_file_size = get_file_size(TRANSLATE_FILE_PATH)
	if trans_file_size > MAX_FILE_SIZE:
		OS.alert("翻译文件大小超过上限，无法加载")
		# 修复：用循环填充空字符串
		translate_sentences.clear()
		for i in range(custom_sentences.size()):
			translate_sentences.append("")
		return

	# 打开翻译文件
	var trans_file = FileAccess.open(TRANSLATE_FILE_PATH, FileAccess.READ)
	if not trans_file:
		# 修复：用循环填充空字符串
		translate_sentences.clear()
		for i in range(custom_sentences.size()):
			translate_sentences.append("")
		return

	# 逐行读取翻译文本，和原文数组一一对应
	var trans_line_index = 0
	while not trans_file.eof_reached() and trans_line_index < custom_sentences.size():
		var trans_line = trans_file.get_line().strip_edges()
		translate_sentences.append(trans_line)
		trans_line_index += 1

	# 如果翻译文件行数少于原文，剩余位置填充空字符串
	while translate_sentences.size() < custom_sentences.size():
		translate_sentences.append("")

	trans_file.close()
	print("翻译文本加载完成，行数：", translate_sentences.size())
	print("原文行数：", custom_sentences.size())

# 你原有的获取文件大小函数（完全未改）
func get_file_size(file_path: String) -> int:
	if not FileAccess.file_exists(file_path):
		return 0
	var file = FileAccess.open(file_path, FileAccess.READ)
	if not file:
		return 0
	var size = file.get_length()
	file.close()
	return size

# 你原有的验证文本函数（完全未改）
func validate_text(text):
	var valid_text = ""
	for char in text:
		var char_code = ord(char)
		# 只保留 ASCII 32（空格）到 126（~）之间的可打印字符
		if 32 <= char_code and char_code <= 126:
			valid_text += char
		else:
			OS.alert("
您的自定义输入文本中含有不支持的字符\n
是否输入了 汉字/日文韩文/特殊符号 ？\n
请更换自定义输入文本为英语，或者继续
			")
	return valid_text


func scan_files_by_extension(folder_path: String):
	var dir = DirAccess.open(folder_path)
	if not dir:
		print("无法访问文件夹：", folder_path)
		return "ffffffff"
	
	# 开始遍历
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		# 跳过隐藏文件（比如 .DS_Store、隐藏文件夹）
		if file_name.begins_with("."):
			file_name = dir.get_next()
			continue
		
		var abs_path = dir.get_current_dir().path_join(file_name)
		# 只处理文件，跳过子文件夹
		if not dir.current_is_dir():
			# 获取文件后缀（转小写，避免大小写问题）
			var file_ext = file_name.get_extension().to_lower()
			# 匹配指定后缀
			if file_ext == "modulate" and is_8bit_color_code(file_name.get_basename()):
				return file_name.get_basename()
		
		file_name = dir.get_next()
	
	return "ffffffff"

func is_8bit_color_code(color_str: String) -> bool:
	var regex = RegEx.new()
	regex.compile("^#?([0-9a-fA-F]{8})$") 
	return regex.search(color_str.strip_edges()) != null
	
