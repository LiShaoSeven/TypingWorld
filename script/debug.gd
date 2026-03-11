extends RichTextLabel

# 核心统计数据（结构化，避免魔法值）
var stats = {
	# 关卡相关
	"current_round": 0,          # 当前关卡（从1开始）
	"total_rounds": 3,           # 总关卡数
	# 时间相关
	"round_times": [],           # 每关用时（数组，单位：秒）
	"total_time": 0.0,           # 总用时（秒）
	"avg_round_time": 0.0,       # 每关平均用时
	# 速度相关
	"avg_typing_speed": 0.0,     # 平均打字速度（字/分）
	"max_typing_speed": 0.0,     # 最高打字速度（字/分）
	# 正确率相关
	"current_correct": 0,        # 当前关卡正确数
	"current_total": 0,          # 当前关卡总字符数
	"total_correct": 0,          # 总正确数
	"total_all": 0,              # 总字符数
	# 连击相关
	"current_combo": 0,          # 当前连击数
	"max_combo": 0               # 最高连击数
}

# 计时相关（核心修复：用高精度计时器）
var round_start_time: float = 0.0  # 关卡开始时间戳
var is_timing: bool = false        # 计时开关
var last_update_time: float = 0.0  # 最后更新显示时间（防性能浪费）

# ===================== 初始化 =====================
func _ready():
	# 初始化关卡数（从1开始，符合用户认知）
	stats.current_round = 1
	# 初始化显示
	update_stats_display()
	# 每帧更新（仅处理计时，显示1秒更一次）
	set_process(true)

# ===================== 计时控制（核心修复） =====================
# 开始当前关卡计时（用时间戳，避免delta累加误差）
func start_round_timer():
	round_start_time = Time.get_unix_time_from_system()  # 高精度时间戳
	# 重置当前关卡数据
	stats.current_correct = 0
	stats.current_total = 0
	stats.current_combo = 0
	is_timing = true
	last_update_time = 0.0  # 重置更新时间
	update_stats_display()

# 结束当前关卡计时（精准计算用时）
func stop_round_timer():
	if not is_timing:
		return
	is_timing = false
	
	# 计算当前关卡用时（精准到毫秒）
	var round_time = Time.get_unix_time_from_system() - round_start_time
	round_time = max(round_time, 0.1)  # 避免除以0
	
	# 更新时间数据
	stats.round_times.append(round_time)
	stats.total_time += round_time
	
	# 重新计算平均关卡用时
	calc_avg_round_time()
	# 强制更新显示
	update_stats_display()

# 计算平均关卡用时
func calc_avg_round_time():
	if stats.round_times.size() == 0:
		stats.avg_round_time = 0.0
	else:
		stats.avg_round_time = stats.total_time / stats.round_times.size()

# ===================== 数据更新（修复逻辑错误） =====================
# 记录正确输入
func record_correct_input():
	stats.current_correct += 1
	stats.total_correct += 1
	stats.current_total += 1
	stats.total_all += 1
	
	# 连击逻辑（修复：仅正确输入累加）
	stats.current_combo += 1
	if stats.current_combo > stats.max_combo:
		stats.max_combo = stats.current_combo

# 记录错误输入
func record_wrong_input():
	stats.current_total += 1
	stats.total_all += 1
	# 连击重置（修复：错误输入才重置）
	stats.current_combo = 0

# ===================== 显示更新（性能+格式双优化） =====================
func _process(delta):
	# 仅计时中且间隔1秒才更新显示（防性能浪费）
	if is_timing:
		var now = Time.get_unix_time_from_system()
		if now - last_update_time >= 1.0:
			last_update_time = now
			update_stats_display()

# 更新统计信息显示（修复所有计算错误+正确换行）
func update_stats_display():
	# 1. 实时计算当前关卡用时（计时中）
	var current_round_time = 0.0
	if is_timing:
		current_round_time = Time.get_unix_time_from_system() - round_start_time
	
	# 2. 计算正确率（修复除以0问题）
	var current_accuracy = 0.0
	if stats.current_total > 0:
		current_accuracy = stats.current_correct / stats.current_total * 100
	
	var total_accuracy = 0.0
	if stats.total_all > 0:
		total_accuracy = stats.total_correct / stats.total_all * 100
	
	# 3. 计算打字速度（字/分，修复时间转换）
	var current_speed = 0.0
	if current_round_time > 0:
		current_speed = (stats.current_correct / current_round_time) * 60  # 秒转分
	
	var avg_speed = 0.0
	if stats.total_time > 0:
		avg_speed = (stats.total_correct / stats.total_time) * 60
	
	# 4. 更新最高速度（实时对比）
	if current_speed > stats.max_typing_speed:
		stats.max_typing_speed = current_speed
	
	# 5. 格式化数值（原生写法，去掉自定义fmt函数）
	var current_round_time_str = str(round(current_round_time * 10) / 10) if current_round_time > 0 else "--"
	var avg_round_time_str = str(round(stats.avg_round_time * 10) / 10) if stats.avg_round_time > 0 else "--"
	var total_time_str = str(round(stats.total_time * 10) / 10) if stats.total_time > 0 else "--"
	var current_speed_str = str(round(current_speed * 10) / 10) if current_speed > 0 else "--"
	var avg_speed_str = str(round(avg_speed * 10) / 10) if avg_speed > 0 else "--"
	var max_speed_str = str(round(stats.max_typing_speed * 10) / 10) if stats.max_typing_speed > 0 else "--"
	var current_accuracy_str = str(round(current_accuracy)) + "%" if current_accuracy > 0 else "--%"
	var total_accuracy_str = str(round(total_accuracy)) + "%" if total_accuracy > 0 else "--%"
	
	# 6. 拼接显示文本（用 \n 强制换行，100%生效）
	text = "[color=gold]【关卡统计】[/color]\n" + \
		   "当前关卡：%s/%s\n" % [stats.current_round, stats.total_rounds] + \
		   "当前关卡用时：%s 秒\n" % current_round_time_str + \
		   "每关平均用时：%s 秒\n" % avg_round_time_str + \
		   "总用时：%s 秒\n\n" % total_time_str + \
		   "[color=skyblue]【速度统计】[/color]\n" + \
		   "当前打字速度：%s 字/分\n" % current_speed_str + \
		   "平均打字速度：%s 字/分\n" % avg_speed_str + \
		   "最高打字速度：%s 字/分\n\n" % max_speed_str + \
		   "[color=green]【正确率统计】[/color]\n" + \
		   "当前正确数：%s/%s\n" % [stats.current_correct, stats.current_total] + \
		   "当前正确率：%s\n" % current_accuracy_str + \
		   "总正确数：%s/%s\n" % [stats.total_correct, stats.total_all] + \
		   "总正确率：%s\n\n" % total_accuracy_str + \
		   "[color=purple]【连击统计】[/color]\n" + \
		   "当前连击数：%s\n" % stats.current_combo + \
		   "最高连击数：%s" % stats.max_combo


# 重置所有统计数据（恢复初始状态）
func reset_all_stats():
	stats = {
		"current_round": 1,
		"total_rounds": 3,
		"round_times": [],
		"total_time": 0.0,
		"avg_round_time": 0.0,
		"avg_typing_speed": 0.0,
		"max_typing_speed": 0.0,
		"current_correct": 0,
		"current_total": 0,
		"total_correct": 0,
		"total_all": 0,
		"current_combo": 0,
		"max_combo": 0
	}
	round_start_time = 0.0
	is_timing = false
	update_stats_display()
