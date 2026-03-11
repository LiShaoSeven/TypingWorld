extends Node2D

# 音频配置
var MusicList: Array = []  # 默认音频列表
var define_extention: Array = ["ogg","mp3","wav"]   # 支持的音频格式
var now_pl: int = 0                                 # 当前播放索引
var random_play: bool = false                       # 随机播放开关
var one_shot: bool = false                          # 单次播放开关
var is_playing: bool = false        
var show_now_playing = false  
var now_playing_color = "ffffffff"
var now_playing_style = "Now Playing: {name}"

# 关联场景中的音频/定时器节点
@onready var music_player: AudioStreamPlayer2D = $Music  # 你的$Music节点
@onready var timer: Timer = $Timer                     # 你的$Timer节点
@onready var key_sound_player: AudioStreamPlayer2D = $Key  # 新增：关联$Key节点

# ===================== 初始化 =====================
func _ready() -> void:
	# 1. 绑定音频结束信号
	music_player.finished.connect(_on_audio_finished)
	# 2. 绑定定时器信号（用于播放间隔/重试）
	timer.wait_time = 0.5  # 检测间隔，可自定义
	timer.timeout.connect(_on_timer_timeout)
	timer.stop()
	
	# 3. 扫描exe同级的Music目录，加载音频列表
	var music_dir = OS.get_executable_path().get_base_dir().path_join("Music")
	MusicList = dir_contents(music_dir)

	# 4. 新增：扫描Sounds文件夹并加载KeyPress音效
	load_key_press_sound()

	# 5. 有音频则自动开始播放
	if MusicList.size() > 0:
		play_current_audio()

# ===================== 新增：加载KeyPress音效 =====================
func load_key_press_sound() -> void:
	# 1. 定义Sounds文件夹路径（exe同级）
	var sounds_dir = OS.get_executable_path().get_base_dir().path_join("Sounds")
	# 2. 不存在则创建文件夹
	var dir = DirAccess.open(sounds_dir)
	if not dir:
		print("Sounds文件夹不存在，自动创建：", sounds_dir)
		DirAccess.make_dir_absolute(sounds_dir)
		return
	
	# 3. 扫描Sounds文件夹中的KeyPress音效
	dir.list_dir_begin()
	var file_name = dir.get_next()
	var key_press_path = ""
	while file_name != "":
		if file_name.begins_with("."):  # 跳过隐藏文件
			file_name = dir.get_next()
			continue
		
		# 匹配文件名（忽略后缀）
		var file_basename = file_name.get_basename().to_lower()
		var file_ext = file_name.get_extension().to_lower()
		if file_basename == "keypress" and file_ext in define_extention:
			key_press_path = dir.get_current_dir().path_join(file_name)
			break  # 找到后立即退出循环
		file_name = dir.get_next()
	dir.list_dir_end()
	
	# 4. 找到音效文件则加载并设置到$Key节点
	if key_press_path != "":
		var key_stream = load_audio(key_press_path)
		if key_stream:
			key_sound_player.stream = key_stream
			print("成功加载KeyPress音效：", key_press_path)
		else:
			print("加载KeyPress音效失败：", key_press_path)

# ===================== 目录扫描（仅加载音频） =====================
func dir_contents(path: String) -> Array:
	var file_abs_paths: Array = []
	var dir = DirAccess.open(path)
	
	if not dir:
		print("无法访问Music目录：", path)
		DirAccess.make_dir_absolute(path)  # 首次运行创建目录
		return file_abs_paths
	
	dir.list_dir_begin()
	var file_name = dir.get_next()
	while file_name != "":
		if file_name.begins_with("."):  # 跳过隐藏文件
			file_name = dir.get_next()
			continue
		
		var abs_path = dir.get_current_dir().path_join(file_name)
		if not dir.current_is_dir():
			var ext = file_name.get_extension().to_lower()
			# 加载支持的音频文件
			if ext in define_extention:
				file_abs_paths.append(abs_path)
			# 读取播放模式标记（直接放Music目录下的randomplay/oneshot文件）
			elif file_name.get_extension().to_lower() == "randomplay":
				random_play = true
			elif file_name.get_extension().to_lower() == "oneshot":
				one_shot = true
			elif file_name.get_extension().to_lower() == "shownowplaying":
				show_now_playing = true
			elif file_name.get_extension().to_lower() == "nowplayingcolor" and is_8bit_color_code(file_name.get_basename()):
				now_playing_color = file_name.get_basename()
			elif file_name.get_extension().to_lower() == "nowplaystyle":
				now_playing_style = file_name.get_basename()	
		file_name = dir.get_next()
	
	dir.list_dir_end()
	file_abs_paths.sort()
	print(file_abs_paths)
	return file_abs_paths

# ===================== 核心播放逻辑 =====================
# 播放当前索引的音频
func play_current_audio() -> void:
	if MusicList.size() == 0:
		print("无可用音频文件")
		return
	
	# 加载音频文件
	var audio_path = MusicList[now_pl]
	var audio_stream = load_audio(audio_path)
	if not audio_stream:
		print("加载音频失败：", audio_path)
		next_audio()  # 跳过错误文件，播放下一个
		return
	
	# 播放音频
	music_player.stream = audio_stream
	music_player.play()
	is_playing = true
	print("正在播放：", audio_path)
	if show_now_playing:
		await get_tree().create_timer(0.25).timeout
		print_now_playing(audio_path.get_file().get_basename())

# 切换到下一个音频
func next_audio() -> void:
	if MusicList.size() == 0:
		return
	
	# 随机播放：生成随机索引（避免和当前重复）
	if random_play:
		var new_idx = randi() % MusicList.size()
		while new_idx == now_pl and MusicList.size() > 1:
			new_idx = randi() % MusicList.size()
		now_pl = new_idx
	# 顺序播放：循环索引
	else:
		now_pl = (now_pl + 1) % MusicList.size()

# ===================== 信号回调 =====================
# 音频播放结束时触发
func _on_audio_finished() -> void:
	is_playing = false
	if one_shot:
		print("单次播放模式，已停止")
		return  # 单次播放：结束后不再播放
	
	# 顺序/随机播放下一首
	next_audio()
	timer.start()  # 短暂延迟后播放下一首（避免卡顿）

# 定时器超时：播放下一首
func _on_timer_timeout() -> void:
	timer.stop()
	play_current_audio()

func load_audio(audio_path: String) -> AudioStream:
	# 1. 处理 res:///user:// 路径（直接 load）
	if audio_path.begins_with("res://") or audio_path.begins_with("user://"):
		return load(audio_path) if ResourceLoader.exists(audio_path) else null
	
	# 2. 处理绝对路径（用 Godot 官方静态方法，自动解析参数）
	var ext = audio_path.get_extension().to_lower()
	match ext:
		"wav":
			return AudioStreamWAV.load_from_file(audio_path)
		"ogg", "oga":
			return AudioStreamOggVorbis.load_from_file(audio_path)
		"mp3":
			return AudioStreamMP3.load_from_file(audio_path)
		_:
			print("不支持的音频格式：", ext)
			return null

func print_now_playing(name:String = "Unnamed"):
	var paren = get_parent()
	var trans = paren.get_node("Translate")
	trans.modulate = now_playing_color
	trans.text = now_playing_style.format({"name": name})
	
func is_8bit_color_code(color_str: String) -> bool:
	var regex = RegEx.new()
	regex.compile("^#?([0-9a-fA-F]{8})$") 
	return regex.search(color_str.strip_edges()) != null
