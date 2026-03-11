extends Control

var target_str = "The quick brown fox jumps over the lazy dog"
var target_tra = "敏捷的棕毛狐狸跃过懒狗。"
var process = 0
var round_count = 0
var target_round_count = 3
var fx = true

var TimingMode = true
var score = 0

var cfg_path: String
var music_db
var key_db

func _ready() -> void:
	cfg_path = OS.get_executable_path().get_base_dir().path_join("config.cfg")
	if Start.timing_m:
		TimingMode = true
	else:
		TimingMode = false
	score = 0
	if TimingMode:
		$Timer.show()
		$score.show()
		$SkipButton.disabled = true
	else:
		$Timer.hide()
		$score.hide()
		$SkipButton.disabled = false
	print(str(target_round_count))
	
	var config = ConfigFile.new()
	# 修复：用统一的cfg_path读取（原拼接路径可能和保存路径不一致）
	var err = config.load(cfg_path)

# 新增：读取失败（文件不存在/损坏）时，创建新配置文件
	if err != OK:
		# 1. 确保配置文件所目录存在（关键：避免路径不存在导致创建失败）
		var dir = DirAccess.open(cfg_path.get_base_dir())
		if not dir:
			DirAccess.make_dir_recursive_absolute(cfg_path.get_base_dir())
		
		# 2. 写入默认值并保存（创建新文件）
		config.set_value("Hide","Translate",true)  # Translate默认显示
		config.set_value("Hide","Debug",true)      # StatsLabel默认显示
		config.set_value("Hide","Fx",true)         # fx默认开启
		var save_err = config.save(cfg_path)
		if save_err == OK:
			print("新配置文件创建成功：", cfg_path)
		else:
			OS.alert("创建配置文件失败！"+str(save_err))
			print("创建失败路径：", cfg_path)

	# 核心修复：读取时取反（因为保存的是「显示状态」，配置项名叫Hide是命名问题）
	$Translate.visible = config.get_value("Hide","Translate",true)
	$StatsLabel.visible = config.get_value("Hide","Debug",true)
	fx = config.get_value("Hide","Fx",true)
	
	music_db = linear_0_100_to_db(config.get_value("Sounds","Music",50))
	key_db = linear_0_100_to_db(config.get_value("Sounds","Sound",50))
	$Sounds/Key.volume_db = key_db
	$Sounds/Music.volume_db = music_db
	
	start_new_sentence()
	
	
func _process(delta: float) -> void:
	if TimingMode:
		UpdateLabel()
	
func start_new_sentence():
	if $TXT.is_file_exist:
		var random_index = randi() % $TXT.custom_sentences.size()
		target_str = $TXT.custom_sentences[random_index]
		target_tra = $TXT.translate_sentences[random_index]
	else:
		target_str = $TG.generate_random_sentence()
		target_tra = ""
	$Label.text = target_str
	print(target_str)
	$Translate.text = target_tra
	$Translate.modulate = Color(1,1,1,1)
	skip_spaces()
	# 开始当前关卡计时
	$StatsLabel.start_round_timer()
	if TimingMode:
		$Timer/CountingTimer.start($TG.get_input_time(target_str,score))

func _input(event):
	if process >= target_str.length():
		return

	if event is InputEventKey and event.pressed:
		# 1. 获取当前要输入的目标字符
		var target_char = target_str[process]
		# 跳过空格（原有逻辑）
		if target_char == " ":
			process += 1
			skip_spaces()
			reload_w()
			return

		# 2. 解析目标字符需要的按键组合（基础键 + 是否需要Shift）
		var key_info = get_keycode_for_char(target_char)
		var target_keycode = key_info[0]
		var need_shift = key_info[1]
		if target_keycode == KEY_NONE:
			print("不支持的字符：", target_char)
			return

		# 3. 检测输入是否匹配（基础键正确 + Shift状态匹配）
		var pressed_keycode = event.keycode
		var is_shift_pressed = Input.is_key_pressed(KEY_SHIFT)
		
		# 排除功能键（原有逻辑）
		if pressed_keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_CAPSLOCK]:
			return
		
		if fx:
			label_shake()
		$Sounds/Key.play()
		
		# 4. 匹配判断
		if pressed_keycode != target_keycode or is_shift_pressed != need_shift:
			# 输入错误
			$StatsLabel.record_wrong_input()
			highlight_wrong()
			return
		else:
			# 输入正确
			$StatsLabel.record_correct_input()
			process += 1
			skip_spaces()
			reload_w()
			if process < target_str.length():
				print("打了一个字，当前进度：", process)
			else:
				finally_one_sentence()
func skip_spaces():
	while process < target_str.length() and target_str[process] == " ":
		process += 1

func highlight_wrong():
	var part1 = target_str.substr(0, process)
	var part2 = target_str.substr(process, 1)
	var part3 = target_str.substr(process + 1)
	$Label.text = "[color=lawn_green]" + part1 + "[/color]" + \
				  "[color=web_maroon]" + part2 + "[/color]" + part3

# 解析字符对应的按键码和是否需要Shift
func get_keycode_for_char(char):
	var lower_char = char.to_lower()
	var keycode = KEY_NONE
	var need_shift = false

	# 1. 普通字母（a-z）
	if lower_char >= "a" and lower_char <= "z":
		keycode = ord(lower_char) - ord("a") + KEY_A
		need_shift = false
	# 2. 数字（0-9）
	elif lower_char >= "0" and lower_char <= "9":
		var num_keycodes = [KEY_0, KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9]
		keycode = num_keycodes[ord(lower_char) - ord("0")]
		need_shift = false
	# 3. 常见特殊符号（按需扩展）
	elif char == "!":
		keycode = KEY_1
		need_shift = true
	elif char == "@":
		keycode = KEY_2
		need_shift = true
	elif char == "#":
		keycode = KEY_3
		need_shift = true
	elif char == "$":
		keycode = KEY_4
		need_shift = true
	elif char == "%":
		keycode = KEY_5
		need_shift = true
	elif char == "^":
		keycode = KEY_6
		need_shift = true
	elif char == "&":
		keycode = KEY_7
		need_shift = true
	elif char == "*":
		keycode = KEY_8
		need_shift = true
	elif char == "(":
		keycode = KEY_9
		need_shift = true
	elif char == ")":
		keycode = KEY_0
		need_shift = true
	elif char == "?":
		keycode = KEY_SLASH
		need_shift = true
	elif char == "!":
		keycode = KEY_1
		need_shift = true
	elif char == "+":
		keycode = KEY_EQUAL
		need_shift = true
	elif char == "-":
		keycode = KEY_MINUS
		need_shift = false
	elif char == "_":
		keycode = KEY_MINUS
		need_shift = true
	# 4. 标点符号
	elif char == ".":
		keycode = KEY_PERIOD
		need_shift = false
	elif char == ",":
		keycode = KEY_COMMA
		need_shift = false
	elif char == ":":
		keycode = KEY_SEMICOLON
		need_shift = true
	elif char == ";":
		keycode = KEY_SEMICOLON
		need_shift = false
	elif char == "'":
		keycode = KEY_APOSTROPHE
		need_shift = false
	return [keycode, need_shift]

func reload_w():
	var part1 = target_str.substr(0, process)          
	var part2 = target_str.substr(process, 1) if process < target_str.length() else ""
	var part3 = target_str.substr(process + 1) if process < target_str.length() else ""
	
	if process < target_str.length():
		$Label.text = "[color=lawn_green]" + part1 + "[/color]" + \
					  "[color=gold]" + part2 + "[/color]" + part3
	else:
		$Label.text = "[color=lawn_green]" + target_str + "[/color]"

func finally_one_sentence():
	if fx:
		$Label/label_disp.play("label_disp")
	process = 0
	$Label.text = "[color=lime_green]Goodjob![/color]"
	target_str = ""
	target_tra = ""
	# 结束当前关卡计时
	round_count += 1
	$Timer/CountingTimer.stop()
	
	if round_count == target_round_count and TimingMode:
		print("A")
		end()
		return
	else:
		# 更新统计脚本的关卡数
		$StatsLabel.stats.current_round_count = round_count

	await get_tree().create_timer(1.0).timeout
	start_new_sentence()

func end():
	round_count=0
	# 手动停止最后一关计时，确保数据完整
	$StatsLabel.stop_round_count_timer()
	# 修正关卡数为总关卡数（避免13/12）
	$StatsLabel.stats.current_round_count = target_round_count
	# 强制刷新显示
	$StatsLabel.update_stats_display()
	$Label.text = "[color=gold]LEVEL UP![/color]"
	await get_tree().create_timer(1.0).timeout
	score = score + 1
	start_new_sentence()


func _on_skip_button_button_down() -> void:
	process = 0
	start_new_sentence()

func label_shake():
	var lab = $Label
	var tween = create_tween()
	lab.position = Vector2(lab.position.x/2,lab.position.y/2)
	lab.position = Vector2(lab.position.x+randf_range(-10,10),lab.position.y+randf_range(-5,5))
	tween.tween_property(lab, "scale", Vector2(1.02, 1.02), 0.05)
	tween.tween_property(lab, "scale", Vector2(1.0, 1.0), 0.01)
	


func _on_counting_timer_timeout() -> void:
	if !TimingMode:
		return
	$Timer/CountingTimer.stop()
	target_str=""
	$Label.text = "[color=light_red]GAME OVER[/color]"
	await get_tree().create_timer(3.0).timeout
	get_tree().change_scene_to_file("res://scene/Main.tscn")

func UpdateLabel():
	$Timer.text = str(snapped($Timer/CountingTimer.time_left,0.1)) + "s"
	$score.text = str(score)



func _on_quit_button_button_up() -> void:
	$StatsLabel.reset_all_stats()
	get_tree().change_scene_to_file("res://scene/Main.tscn")

func linear_0_100_to_db(linear_value: float) -> float:
	# 先把 0~100 转成 0~1 的线性值
	var normalized = linear_value / 100.0
	
	# 避免除以0和对数计算异常
	if normalized <= 0.0:
		return -80.0  # 行业通用静音值（比 -inf 更稳定）
	
	# 音频分贝换算公式：dB = 20 * log10(线性值)
	return 20.0 * log(normalized) / log(10.0)
	
func _on_fx_button_button_up() -> void:
	fx = !fx
	_saved_all_setting()
	
func _on_translate_button_button_up() -> void:
	$Translate.visible = !$Translate.visible
	_saved_all_setting()
	
func _on_debug_button_button_up() -> void:
	$StatsLabel.visible = !$StatsLabel.visible
	_saved_all_setting()
	

func _saved_all_setting():
	var config = ConfigFile.new()
	config.load(cfg_path)
	config.set_value("Hide","Fx",fx)
	config.set_value("Hide","Debug",$StatsLabel.visible)
	config.set_value("Hide","Translate",$Translate.visible)
	config.save(cfg_path)
