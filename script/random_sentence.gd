extends Node


# ===================== 1. 分类型词库（可自行扩展） =====================
# 名词（人/物）
var nouns = [
	"cat", "dog", "bird", "fish", "mouse", "horse", "cow", "pig", "sheep", "goat",
	"chicken", "duck", "rabbit", "fox", "bear", "tiger", "lion", "elephant", "monkey", "giraffe",
	"zebra", "penguin", "snake", "frog", "butterfly", "ant", "bee", "spider", "turtle", "whale",
	"dolphin", "shark", "octopus", "crab", "starfish", "tree", "flower", "grass", "rock", "mountain",
	"river", "ocean", "lake", "island", "cloud", "sun", "moon", "star", "rainbow", "wind",
	"book", "pen", "pencil", "paper", "desk", "chair", "door", "window", "table", "phone",
	"computer", "tv", "car", "bicycle", "bus", "train", "plane", "ship", "ball", "doll",
	"robot", "house", "school", "hospital", "store", "park", "city", "village", "forest", "desert",
	"beach", "castle", "bridge", "road", "key", "lock", "clock", "watch", "cup", "plate",
	"knife", "fork", "spoon", "hat", "shirt", "shoe", "sock", "bag", "apple", "banana"
]
# 动词（行为）
var verbs = [
	"eat", "drink", "sleep", "run", "walk", "jump", "swim", "fly", "climb", "crawl",
	"sing", "dance", "play", "work", "study", "read", "write", "draw", "paint", "build",
	"break", "fix", "open", "close", "push", "pull", "lift", "carry", "throw", "catch",
	"kick", "hit", "bite", "lick", "smell", "listen", "hear", "see", "look", "watch",
	"talk", "say", "tell", "ask", "answer", "think", "dream", "hope", "fear", "love",
	"hate", "like", "dislike", "want", "need", "have", "give", "take", "make", "create",
	"destroy", "grow", "shrink", "change", "stay", "leave", "come", "go", "stop", "start",
	"continue", "finish", "begin", "end", "win", "lose", "try", "fail", "succeed", "learn",
	"teach", "help", "hurt", "heal", "protect", "attack", "defend", "hide", "find", "search",
	"follow", "lead", "wait", "hurry", "slow", "fast", "cook", "clean", "wash", "dry"
]
# 形容词
var adjectives = [
	"happy", "sad", "angry", "calm", "excited", "bored", "tired", "awake", "asleep", "hungry",
	"full", "thirsty", "strong", "weak", "fast", "slow", "big", "small", "tall", "short",
	"long", "wide", "narrow", "thick", "thin", "heavy", "light", "hard", "soft", "hot",
	"cold", "warm", "cool", "wet", "dry", "new", "old", "young", "old", "good",
	"bad", "nice", "mean", "kind", "cruel", "brave", "scared", "shy", "bold", "smart",
	"stupid", "clever", "foolish", "beautiful", "ugly", "pretty", "handsome", "cute", "ugly", "colorful",
	"red", "blue", "green", "yellow", "purple", "pink", "black", "white", "gray", "brown",
	"bright", "dark", "shiny", "dull", "loud", "quiet", "noisy", "silent", "busy", "lazy",
	"active", "passive", "friendly", "unfriendly", "funny", "serious", "playful", "boring", "interesting", "exciting",
	"boring", "important", "trivial", "easy", "hard", "simple", "complex", "free", "expensive", "cheap"
]
# 代词（主语）
var pronouns = [
	"I", "you", "he", "she", "it", "we", "they", "me", "him", "her",
	"us", "them", "my", "your", "his", "its", "our", "their", "mine", "yours",
	"his", "hers", "ours", "theirs", "this", "that", "these", "those", "who", "whom",
	"whose", "which", "what", "some", "any", "each", "every", "either", "neither", "both",
	"few", "many", "most", "several", "all", "none", "one", "two", "three", "other",
	"another", "such", "same", "own", "nobody", "somebody", "anybody", "everybody", "something", "anything",
	"everything", "nothing", "someone", "anyone", "everyone", "noone", "eachother", "oneanother", "myself", "yourself",
	"himself", "herself", "itself", "ourselves", "yourselves", "themselves", "that", "which", "who", "whom",
	"whose", "where", "when", "why", "how", "what", "whatever", "whoever", "whomever", "whichever",
	"this", "that", "these", "those", "such", "same", "other", "another", "either", "neither"
]

# ===================== 2. 辅助函数 =====================
# 随机选一个词（通用工具函数）
func _random_choice(arr):
	return arr[randi() % arr.size()]

# ===================== 3. 5类句式生成函数 =====================
# 1. 陈述句：主语 + 动词 + 宾语
func _make_declarative():
	var subj = _random_choice(pronouns)
	var verb = _random_choice(verbs)
	var obj = _random_choice(nouns)
	# 动词单三变形（简单适配）
	if (subj == "He" || subj == "She") && !verb.ends_with("s"):
		verb += "s"
	return str(subj, " ", verb, " the ", obj)

# 2. 疑问句：助动词 + 主语 + 动词 + 宾语
func _make_interrogative():
	var use_does = _random_choice([true, false])
	var aux = "Does" if use_does else "Do"
	var subj = "he" if use_does else _random_choice(["you", "they", "we"])
	var verb = _random_choice(verbs)
	var obj = _random_choice(nouns)
	return str(aux, " ", subj, " ", verb, " the ", obj)

# 3. 反问句：陈述句 + 简短疑问尾句
func _make_rhetorical():
	var subj = _random_choice(pronouns)
	var verb = _random_choice(verbs)
	var obj = _random_choice(nouns)
	var tag = ""
	
	# 适配尾句
	if subj == "He":
		verb += "s"
		tag = "doesn't he"
	elif subj == "She":
		verb += "s"
		tag = "doesn't she"
	elif subj == "I":
		tag = "don't I"
	elif subj == "You":
		tag = "don't you"
	else:
		tag = "don't they"
	
	return str(subj, " ", verb, " the ", obj, ", ", tag)

# 4. 祈使句：动词 + 宾语
func _make_imperative():
	var verb = _random_choice(verbs)
	var obj = _random_choice(nouns)
	return str(verb.capitalize(), " the ", obj)

# 5. 感叹句：What/How + 形容词 + 名词
func _make_exclamatory():
	var adj = _random_choice(adjectives)
	var noun = _random_choice(nouns)
	# 随机选What/How结构
	if _random_choice([true, false]):
		return str("What a ", adj, " ", noun)
	else:
		return str("How ", adj, " the ", noun, " is")

# ===================== 4. 核心生成函数（对外调用） =====================
func generate_random_sentence():
	randomize()  # 初始化随机种子
	# 随机选一种句式
	var sentence_types = [
		_make_declarative,
		_make_interrogative,
		_make_rhetorical,
		_make_imperative,
		_make_exclamatory
	]
	var chosen_func = _random_choice(sentence_types)
	return chosen_func.call()


func get_input_time(text: String, score: int) -> int:
	# 直接统计文本总长度（不用isalpha，包含所有字符：字母/空格/标点）
	var char_count = text.length()

	# 基础时间（按总字符数定）
	var base_time: int
	if char_count <= 5:
		base_time = 5
	elif char_count <= 10:
		base_time = 8
	elif char_count <= 20:
		base_time = 12
	elif char_count <= 50:
		base_time = 12 + ((char_count - 20) / 10) * 5
	else:
		base_time = 30

	# 难度微调（不用isalnum/islower，直接加2秒，简化逻辑）
	var adjust_time = 2

	# 隐形难度曲线
	var difficulty_reduce = int(score * 0.8)
	var min_time = int((base_time + adjust_time) * 0.7)
	var final_time = max((base_time + adjust_time) - difficulty_reduce, min_time)

	# 最终保底
	return max(final_time, 5)
