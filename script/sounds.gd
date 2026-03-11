extends Control

var cfg_path: String

func _ready() -> void:
	# 1. 正确拼接路径并打印（排查路径问题）
	cfg_path = OS.get_executable_path().get_base_dir().path_join("config.cfg")
	print("配置文件路径：", cfg_path)

	# 2. 初始化配置文件（确保所有分组都保留）
	var cfg = ConfigFile.new()
	var load_err = cfg.load(cfg_path)
	
	# 如果文件不存在，先创建空配置（避免首次保存覆盖）
	if load_err != OK:
		print("配置文件不存在，创建新文件")
		cfg.save(cfg_path)
	else:
		# 加载已有值到滑块（保留原有逻辑）
		$backmusic.value = float(cfg.get_value("Sounds", "Music", 50))
		$keyboard.value = float(cfg.get_value("Sounds", "Sound", 50))

# 退出按钮逻辑
func _on_quit_button_button_up() -> void:
	get_tree().change_scene_to_file("res://scene/Main.tscn")

# 保存音量（核心修复：先读全量配置，再修改）
func _on_backmusic_drag_ended(value_changed: bool) -> void:
	if not value_changed: return
	_update_config("Sounds", "Music", $backmusic.value)

func _on_keyboard_drag_ended(value_changed: bool) -> void:
	if not value_changed: return
	_update_config("Sounds", "Sound", $keyboard.value)

# 通用配置更新函数（解决覆盖的核心）
func _update_config(section: String, key: String, value: float) -> void:
	# 1. 新建ConfigFile，先加载【完整的现有配置】
	var cfg = ConfigFile.new()
	cfg.load(cfg_path)  # 关键：加载所有已有分组/值
	
	# 2. 只修改需要更新的字段，其他数据保持不变
	cfg.set_value(section, key, value)
	
	# 3. 保存（此时文件里会保留所有原有分组）
	var save_err = cfg.save(cfg_path)
