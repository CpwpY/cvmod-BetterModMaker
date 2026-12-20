extends Node
## BetterModMaker — 模组工坊（0.70+）
## 游戏内用积木做本机单机 mod：球员（积木技能）+ 封面上传 + 校验 + 安装/导出 + 一键上架 + 导入本地 mod 上架。
## 入口：设置 → Mod → 「模组工坊」。
## GitHub 登录：OAuth Device Flow（8 位码），不填 Token；Client ID 公开，Client Secret 不进 mod。

const TAG := "[BetterModMaker]"
const ROOT := "user://BetterModMaker"
const PROJECTS := "user://BetterModMaker/projects"
const EXPORTS := "user://BetterModMaker/exports"
const BACKUPS := "user://BetterModMaker/backups"
const ACCOUNT_PATH := "user://BetterModMaker/account.json"
const MODS_DIR := "user://mods"
const SETTINGS_PAGE := "Mod"
const SETTINGS_BTN_NAME := "BetterModMaker_Button"
const OAUTH_CLIENT_ID := "Ov23liIWJhXhxODRz357"
const OAUTH_SCOPE := "public_repo"
const UI_Z := 110
const MODAL_Z := 111
const COVER_SIZE := 980
const COVER_RATIO_MIN := 0.75
const COVER_RATIO_MAX := 1.35
const PLAYER_DEFAULTS := {
	"cost": 1, "color": "#ffffff", "outline_color": "#000000",
	"move_speed": 625.0, "jump_speed": 200.0, "base_defend_size": 65.0,
	"base_atk_range": 90.0, "spike_force": 150.0, "set_force": 100.0,
	"spike_size": 1.0, "st_recover_speed": 0.16, "jump_speed_factor": 650.0,
	"base_dash_cd": 1.0, "st_consume_speed": 0.5,
	"set_ball_order": 1, "first_dig_order": 1, "spike_order": 1,
}
const STAT_RANGES := {
	"move_speed": [100.0, 1000.0], "jump_speed": [50.0, 500.0],
	"base_defend_size": [10.0, 100.0], "base_atk_range": [20.0, 150.0],
	"spike_force": [50.0, 400.0], "set_force": [20.0, 400.0],
	"spike_size": [0.3, 2.0], "st_recover_speed": [0.05, 1.0],
	"jump_speed_factor": [300.0, 1000.0], "base_dash_cd": [0.2, 3.0],
	"st_consume_speed": [0.05, 1.0],
	"set_ball_order": [0, 3], "first_dig_order": [0, 3], "spike_order": [0, 3],
}
const STAT_LABELS := {
	"cost": "金币花费（可 -1）", "color": "主色 #RRGGBB", "outline_color": "描边色 #RRGGBB",
	"move_speed": "移动速度", "jump_speed": "跳跃", "base_defend_size": "防御范围",
	"base_atk_range": "攻击范围", "spike_force": "扣球力", "set_force": "传球力",
	"spike_size": "扣球大小", "st_recover_speed": "体力恢复", "jump_speed_factor": "跳跃因子",
	"base_dash_cd": "冲刺冷却", "st_consume_speed": "体力消耗",
	"set_ball_order": "传球顺序", "first_dig_order": "一传顺序", "spike_order": "扣球顺序",
}
const DANGEROUS_HARD := [
	"HTTPRequest", "HTTPClient", "WebSocketPeer", "WebSocketMultiplayerPeer",
	"OS.execute", "OS.shell_open", "OS.create_process", "OS.kill",
	"Steam.", "Net.send", "JavaScriptBridge", "@rpc",
	"ProjectSettings.load_resource_pack", "ProjectSettings.save",
]
const DANGEROUS_WARN := ["FileAccess", "DirAccess", "OS.get_environment", "ResourceSaver", "ProjectSettings.", "ResourceLoader.load"]
const EVENT_KEYS := ["skill", "frame", "atk", "first_dig", "service"]
const EVENT_TEXT := ["当按下技能键（Skill）", "当每帧（AI/自动时每帧）", "当我的扣球出球（攻击 Buff）", "当该我接一传", "当该我发球"]
const EVENT_HELP := {
	"skill": "按 Skill 键（或 AI 调 skill）时执行；func skill()",
	"frame": "每帧执行，叠加在原生 AI 之后；func _process(delta)",
	"atk": "我的扣球出球瞬间（player_atk_add_force）；用来给球附加 冰/冲击波/狂暴 Buff",
	"first_dig": "轮到我接一传时（first_dig）；可放「自动释放技能」等",
	"service": "轮到我发球时（service）；可放「自动释放技能」等",
}
const COND_KEYS := ["always", "stage", "not_stage", "opp_score_ge", "own_score_lt", "own_score_ge", "ball_own", "ball_enemy", "ball_high", "ball_low", "ball_speed_ge", "ball_hit_ge", "ball_hit_eq", "on_floor", "in_air", "can_spike", "can_dash", "st_ge", "ball_dist_lt", "is_servicer", "ball_not_service", "ball_not_falled", "random"]
const COND_TEXT := ["总是", "仅闯关模式", "非闯关模式", "对手分数 ≥ N", "己方分数 < N", "己方分数 ≥ N", "球在本方半场", "球在对方半场", "球高于网", "球低于网", "球速 ≥ N", "触球次数 ≥ N", "触球次数 = N", "我在地面", "我在空中", "我可以扣球", "我可以冲刺", "体力 ≥ N%", "离球距离 < N", "我是发球者", "球不是发球", "球没落地", "随机概率 < N%"]
const COND_DEFAULT := {"opp_score_ge": 23, "own_score_lt": 25, "own_score_ge": 25, "ball_speed_ge": 1000, "ball_hit_ge": 2, "ball_hit_eq": 2, "st_ge": 50, "ball_dist_lt": 150, "random": 50}
const COND_NEEDS := ["opp_score_ge", "own_score_lt", "own_score_ge", "ball_speed_ge", "ball_hit_ge", "ball_hit_eq", "st_ge", "ball_dist_lt", "random"]
const EFFECT_SPEC := {
	"set_score": {"cat": "规则", "text": "己方分数设为", "a1": 25, "a1_label": "分数"},
	"set_score_opp_plus": {"cat": "规则", "text": "己方分数设为 对手 +", "a1": 2, "a1_label": "加成"},
	"set_target": {"cat": "规则", "text": "关卡目标分设为", "a1": 5, "a1_label": "目标分"},
	"buff_ice": {"cat": "攻击 Buff", "text": "给球附加 冰冻（IceBuff）"},
	"buff_shockwave": {"cat": "攻击 Buff", "text": "给球附加 冲击波（ShockwaveBuff）"},
	"buff_violence": {"cat": "攻击 Buff", "text": "给球附加 狂暴（ViolenceBuff）"},
	"pull_ball": {"cat": "球", "text": "拉球 / 钩爪", "a1": 1000000, "a1_label": "力度", "a2": 1, "a2_label": "时间(秒)"},
	"pull_self": {"cat": "球", "text": "拉自己向球（追击）", "a1": 4000000, "a1_label": "力度", "a2": 80, "a2_label": "停距"},
	"shoot": {"cat": "球", "text": "定向发射（射手）", "a1": 10000, "a1_label": "速度"},
	"eat_ball": {"cat": "球", "text": "吃球 / 吸球（吃豆人）", "a1": 2, "a1_label": "秒"},
	"dash_target": {"cat": "位移", "text": "冲刺到落点（自由人）"},
	"dash_ball": {"cat": "位移", "text": "冲向球"},
	"line": {"cat": "表现", "text": "连线特效（LineEffect）"},
	"sound": {"cat": "表现", "text": "播放音效", "opt": ["hunter", "claw", "eater", "builder", "ice", "shooter", "shootered"], "opt_label": "音效"},
	"cooldown": {"cat": "自身", "text": "技能冷却设为", "a1": 5, "a1_label": "秒"},
	"time_stop": {"cat": "特殊", "text": "时间停止", "a1": 5, "a1_label": "秒"},
	"build_wall": {"cat": "特殊", "text": "造墙（建造者·网前竖墙）", "a1": 3, "a1_label": "持续秒"},
	"follow_line": {"cat": "表现", "text": "跟随连线（球→我）持续", "a1": 3, "a1_label": "秒", "a2": 8, "a2_label": "宽"},
	"call_skill": {"cat": "AI 触发", "text": "自动释放技能（skill）"},
}
const EFFECT_ORDER := ["set_score", "set_score_opp_plus", "set_target", "buff_ice", "buff_shockwave", "buff_violence", "pull_ball", "pull_self", "shoot", "eat_ball", "dash_target", "dash_ball", "line", "follow_line", "sound", "cooldown", "time_stop", "build_wall", "call_skill"]
const EFFECT_CAT_ORDER := ["规则", "攻击 Buff", "球", "位移", "表现", "自身", "特殊", "AI 触发"]
const PROP_KEYS := ["ball_pos_x", "ball_pos_y", "ball_vel_x", "ball_vel_y", "ball_gravity", "ball_resistance", "ball_attker", "my_pos_x", "my_pos_y", "my_vel_x", "my_vel_y", "my_move_dir", "my_disabled", "my_stamina", "own_score", "other_score", "target_score"]
const PROP_TEXT := ["球.位置.x", "球.位置.y", "球.速度.x", "球.速度.y", "球.重力 G", "球.阻力", "球.出球者=我", "我.位置.x", "我.位置.y", "我.速度.x", "我.速度.y", "我.移动方向", "我.禁用", "我.体力", "我方.分数", "对方.分数", "关卡.目标分"]
const FORCE_TARGET_KEYS := ["ball", "player"]
const FORCE_TARGET_TEXT := ["球", "我"]
const EXPR_ALLOWED := ["ball", "player", "own", "other", "target", "delta", "Game", "LevelManager", "Vector2", "PI", "true", "false", "null", "randf", "randf_range", "randi_range", "abs", "absf", "min", "max", "minf", "maxf", "clamp", "clampf", "sqrt", "sin", "cos", "floor", "ceil", "round", "int", "float", "global_position", "velocity", "speed", "hit_times", "belonging", "is_service", "is_falled", "G", "resistance", "x", "y", "length", "normalized", "distance_to", "direction_to", "move_toward", "lerp", "move_dir", "disabled", "st_value", "color", "score", "id", "players", "map", "singal_target_score", "web_height", "state", "cur_level", "resource_name", "skill_cd", "wait_time", "r", "g", "b", "a", "atker", "is_local", "team", "other_team", "team_dir", "web_dis", "can_spike", "can_dash", "is_on_floor", "is_under_web", "target_position", "is_hit", "final_spike_force", "size", "is_physics_processing"]

var _booted := false
var _layer: CanvasLayer
var _root: Control
var _panel: PanelContainer
var _content: VBoxContainer
var _status_label: Label
var _home_projects_box: VBoxContainer
var _screen := "home"
var _project: Dictionary = {}
var _project_dir := ""
var _cover_tex: Texture2D
var _fields: Dictionary = {}
var _blocks: Array = []
var _block_rows: Array = []
var _mm_id_seq := 0
var _mm_blocks_scroll: ScrollContainer
var _mm_canvas: VBoxContainer
var _mm_active_hat := ""
var _mm_active_stack: Dictionary = {}
var _mm_hover_stack: Control
var _mm_drop_line: ColorRect
var _mm_stack_controls: Dictionary = {}
var _drop_connected := false
var _block_controls: Array = []
var _advanced_check: CheckBox
var _script_edit: TextEdit
var _import_readme: TextEdit
var _readme_edit: TextEdit
var _readme_dirty := false
var _event_opt: OptionButton
var _pal_cond: OptionButton
var _pal_action: OptionButton
var _preview_cover: TextureRect
var _cover_name_label: Label
var _settings_btn: Button
var _account: Dictionary = {}
var _account_label: Label
var _modal_layer: CanvasLayer
var _modal_panel: PanelContainer
var _dialog: FileDialog
var _dialog_mode := ""
var _file_dialog_open := false

# device flow
var _device_polling := false
var _device_busy := false
var _login_session := 0
var _device_code := ""
var _device_user_code := ""
var _device_interval := 5.0
var _device_next_poll := 0.0
var _device_http: HTTPRequest
var _https: HTTPRequest
var _upload_after_login := false
var _delist_after_login := false
var _login_status_label: Label
var _user_code_label: Label
var _login_btn: Button
var _device_started_at := 0.0
var _modal_kind := ""
var _hid_game_chat := false


func apply(_mod_root: String) -> void:
	_booted = true
	process_priority = 1000
	set_process(true)
	_ensure_dirs()
	_load_account()
	_ensure_settings_button()


func reset() -> void:
	_booted = false
	set_process(false)
	_device_polling = false
	_close_modal()
	_close_dialog()
	_disconnect_window_drop()
	_restore_game_chat()
	if is_instance_valid(_layer):
		_layer.queue_free()
	_layer = null
	_root = null
	_panel = null
	_content = null
	_home_projects_box = null
	_fields.clear()
	_block_rows.clear()
	if is_instance_valid(_settings_btn):
		var parent = _settings_btn.get_parent()
		if parent != null:
			parent.remove_child(_settings_btn)
		_settings_btn.queue_free()
	_settings_btn = null


func uninstall(_mod_root: String) -> void:
	# 只清登录态/临时界面；不删用户的项目和已安装的 mod
	_device_polling = false
	if FileAccess.file_exists(ACCOUNT_PATH):
		DirAccess.remove_absolute(ACCOUNT_PATH)


func _process(delta: float) -> void:
	if not _booted:
		return
	if not is_instance_valid(_settings_btn):
		_ensure_settings_button()
	if _device_polling and not _device_busy:
		var now := Time.get_ticks_msec() / 1000.0
		if now >= _device_next_poll:
			_device_next_poll = now + _device_interval
			_poll_device_token()


func _ensure_dirs() -> void:
	for d in [ROOT, PROJECTS, EXPORTS, BACKUPS]:
		DirAccess.make_dir_recursive_absolute(d)


func _ensure_settings_button() -> void:
	if is_instance_valid(_settings_btn):
		return
	if not is_instance_valid(GameCanvs):
		return
	var st = GameCanvs.get("setting")
	if st == null or not is_instance_valid(st):
		return
	var pages = st.get("setting_dic")
	if not (pages is Dictionary) or not pages.has(SETTINGS_PAGE):
		return
	var page = pages[SETTINGS_PAGE]
	if page == null or not is_instance_valid(page):
		return
	var b := Button.new()
	b.name = SETTINGS_BTN_NAME
	b.text = "模组工坊（BetterModMaker）"
	b.custom_minimum_size = Vector2(0, 50)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(_open_main)
	page.add_child(b)
	_settings_btn = b


# ============================ UI 基础 ============================

func _clear(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	for c in node.get_children():
		node.remove_child(c)
		c.queue_free()


func _label(text: String, size: int = 18, color: Color = Color(1, 1, 1, 1), wrap: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if wrap else TextServer.AUTOWRAP_OFF
	return l


func _btn(text: String, cb: Callable, w: float = 0.0, h: float = 40.0, size: int = 18) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(w, h)
	b.add_theme_font_size_override("font_size", size)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		var sb := StyleBoxFlat.new()
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		match state:
			"hover": sb.bg_color = Color(0.17, 0.26, 0.4, 0.98); sb.border_color = Color(0.5, 0.75, 1.0, 0.9)
			"pressed": sb.bg_color = Color(0.1, 0.16, 0.26, 0.98); sb.border_color = Color(0.5, 0.75, 1.0, 0.9)
			"disabled": sb.bg_color = Color(0.08, 0.1, 0.14, 0.7); sb.border_color = Color(0.25, 0.3, 0.38, 0.5)
			_: sb.bg_color = Color(0.11, 0.17, 0.27, 0.95); sb.border_color = Color(0.35, 0.55, 0.8, 0.55)
		sb.set_border_width_all(1)
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_color_override("font_color", Color(0.94, 0.96, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", Color(0.85, 0.92, 1.0))
	b.add_theme_color_override("font_disabled_color", Color(0.5, 0.55, 0.62))
	b.pressed.connect(cb)
	return b


func _line(value: String, placeholder: String = "") -> LineEdit:
	var le := LineEdit.new()
	le.text = value
	le.placeholder_text = placeholder
	le.custom_minimum_size = Vector2(120, 36)
	le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	le.add_theme_font_size_override("font_size", 17)
	return le


func _editor_field(parent: GridContainer, key: String, label_text: String, value: String, cols: int = 2) -> LineEdit:
	var l := _label(label_text, 16, Color(0.85, 0.9, 1.0))
	parent.add_child(l)
	var le := _line(value)
	parent.add_child(le)
	_fields[key] = le
	return le


func _make_row_label(parent: Control, text: String, size: int = 20, color: Color = Color(0.6, 0.9, 1.0)) -> void:
	var l := _label(text, size, color, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(l)


func _open_main() -> void:
	if is_instance_valid(_layer):
		_show_home()
		_layer.visible = true
		return
	_connect_window_drop()
	_hide_game_chat()
	_layer = CanvasLayer.new()
	_layer.name = "BetterModMaker_Layer"
	_layer.layer = UI_Z
	get_tree().root.add_child(_layer)
	_root = Control.new()
	_root.name = "Root"
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(_root)
	var vs := get_viewport().get_visible_rect().size
	_root.position = Vector2.ZERO
	_root.size = vs
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(dim)
	dim.position = Vector2.ZERO
	dim.size = vs
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)
	center.position = Vector2.ZERO
	center.size = vs
	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(970, 600)
	center.add_child(_panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.09, 0.14, 0.985)
	style.border_color = Color(0.45, 0.7, 0.95, 0.35)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	_panel.add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 22)
	margin.add_theme_constant_override("margin_right", 22)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	_panel.add_child(margin)
	_content = VBoxContainer.new()
	_content.add_theme_constant_override("separation", 8)
	margin.add_child(_content)
	_show_home()


func _close_layer() -> void:
	_close_modal()
	_close_dialog()
	if is_instance_valid(_layer):
		_layer.visible = false
	_restore_game_chat()


func _hide_game_chat() -> void:
	if is_instance_valid(GameCanvs):
		var pm = GameCanvs.get("player_message")
		if pm != null and is_instance_valid(pm) and pm.visible:
			pm.visible = false
			_hid_game_chat = true


func _restore_game_chat() -> void:
	if _hid_game_chat and is_instance_valid(GameCanvs):
		var pm = GameCanvs.get("player_message")
		if pm != null and is_instance_valid(pm):
			pm.visible = true
	_hid_game_chat = false


func _connect_window_drop() -> void:
	if _drop_connected:
		return
	var w := get_window()
	if w != null and not w.files_dropped.is_connected(_on_files_dropped):
		w.files_dropped.connect(_on_files_dropped)
		_drop_connected = true


func _disconnect_window_drop() -> void:
	if not _drop_connected:
		return
	var w := get_window()
	if w != null and w.files_dropped.is_connected(_on_files_dropped):
		w.files_dropped.disconnect(_on_files_dropped)
	_drop_connected = false


func _on_files_dropped(files: PackedStringArray) -> void:
	if _layer == null or not is_instance_valid(_layer) or not _layer.visible:
		return
	if _screen != "editor" or _project.is_empty():
		return
	for f in files:
		var ext := str(f).get_extension().to_lower()
		if ext in ["png", "jpg", "jpeg", "webp"]:
			_on_cover_selected(str(f))
			_set_status("已从拖入的图片设置封面：" + str(f).get_file(), Color(0.55, 1.0, 0.7))
			return
	_set_status("拖入的不是图片：请从资源管理器/相册拖 JPG/PNG/WEBP 图片进来", Color(1, 0.7, 0.5))


# ============================ 首页 ============================

func _show_home() -> void:
	_screen = "home"
	_project = {}
	_project_dir = ""
	_fields.clear()
	_block_rows.clear()
	_cover_tex = null
	_clear(_content)
	_content.add_child(_label("模组工坊（BetterModMaker）", 26))
	_content.add_child(_label("做本机单机 mod：积木搭球员技能 · 上传封面 · 校验 · 安装/导出 · 一键上架 · 导入本地 mod 上架", 15, Color(0.7, 0.85, 1.0), true))
	var acc_row := HBoxContainer.new()
	acc_row.add_theme_constant_override("separation", 10)
	_content.add_child(acc_row)
	_account_label = _label("GitHub：" + (("已登录：" + str(_account.get("login", ""))) if _has_token() else "未登录"), 16, Color(0.85, 0.95, 1.0))
	acc_row.add_child(_account_label)
	acc_row.add_child(_btn("GitHub 账号", _open_account_modal, 130, 36, 16))
	acc_row.add_child(_btn("注册指南", _show_guide_modal, 110, 36, 16))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	acc_row.add_child(spacer)
	acc_row.add_child(_btn("关闭", _close_layer, 90, 36, 16))

	var new_row := HBoxContainer.new()
	new_row.add_theme_constant_override("separation", 10)
	_content.add_child(new_row)
	new_row.add_child(_btn("＋ 新建球员（空）", _new_empty_player, 190, 44))
	new_row.add_child(_btn("＋ 从模板新建…", _show_template_modal, 190, 44))
	new_row.add_child(_btn("导入本地 mod 上架", _choose_import_dir, 190, 44))
	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_row.add_child(spacer2)
	_content.add_child(_label("v0.1：球员积木工坊 + 导入本地 mod 上架（关卡工坊下一版）。全部本机单机，不做联机/联网 mod。", 14, Color(0.65, 0.72, 0.82), true))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2(0, 320)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_content.add_child(scroll)
	_home_projects_box = VBoxContainer.new()
	_home_projects_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_home_projects_box.add_theme_constant_override("separation", 8)
	scroll.add_child(_home_projects_box)
	_status_label = _label("", 14, Color(0.9, 0.8, 0.6), true)
	_content.add_child(_status_label)
	_refresh_projects()


func _refresh_projects() -> void:
	if _home_projects_box == null or not is_instance_valid(_home_projects_box):
		return
	_clear(_home_projects_box)
	var dir := DirAccess.open(PROJECTS)
	var found := 0
	if dir != null:
		for name in dir.get_directories():
			var p := PROJECTS.path_join(name).path_join("project.json")
			if not FileAccess.file_exists(p):
				continue
			var data = _read_json(p)
			if data.is_empty():
				continue
			_home_projects_box.add_child(_project_card(name, data))
			found += 1
	if found == 0:
		_home_projects_box.add_child(_label("还没有作品：点上面的「新建球员」或「导入本地 mod 上架」开始。", 17, Color(0.75, 0.8, 0.9)))


func _project_card(dir_name: String, data: Dictionary) -> Control:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 92)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.11, 0.14, 0.2, 0.95)
	sb.border_color = Color(0.3, 0.45, 0.6, 0.5)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	card.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)
	var thumb := TextureRect.new()
	thumb.custom_minimum_size = Vector2(76, 76)
	thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tex := _load_cover_texture(dir_name, data)
	if tex != null:
		thumb.texture = tex
	row.add_child(thumb)
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var t := str(data.get("display_name", data.get("mod_id", dir_name)))
	info.add_child(_label("%s  ·  %s  ·  v%s" % [t, ("球员" if str(data.get("type", "player")) == "player" else "导入的本地 mod"), str(data.get("version", "1.0.0"))], 19, Color(1, 1, 1)))
	info.add_child(_label("ID：%s  ·  %s" % [str(data.get("mod_id", "")), ("已上架" if not str(data.get("uploaded_repo", "")).is_empty() else ("已导出" if bool(data.get("exported", false)) else "草稿"))], 14, Color(0.65, 0.8, 0.95)))
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	row.add_child(btns)
	btns.add_child(_btn("打开", _open_project.bind(dir_name), 70, 36, 16))
	if not str(data.get("uploaded_repo", "")).is_empty():
		btns.add_child(_btn("下架", _on_delist_project_pressed.bind(dir_name), 62, 36, 16))
	btns.add_child(_btn("删除", _delete_project.bind(dir_name), 70, 36, 16))
	return card


func _load_cover_texture(dir_name: String, data: Dictionary) -> Texture2D:
	var rel := str(data.get("cover", ""))
	var path := ""
	if not rel.is_empty():
		path = PROJECTS.path_join(dir_name).path_join(rel)
	elif str(data.get("type", "")) == "import":
		var src := str(data.get("import_source", ""))
		if not src.is_empty():
			path = src.path_join("cover.png")
	if path.is_empty() or not FileAccess.file_exists(path):
		return null
	var img := _load_image_file(path)
	if img == null:
		return null
	return ImageTexture.create_from_image(img)


func _set_status(text: String, color: Color = Color(0.9, 0.82, 0.6)) -> void:
	if is_instance_valid(_status_label):
		_status_label.text = text
		_status_label.add_theme_color_override("font_color", color)


# ============================ 项目读写 ============================

func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var raw := f.get_as_text()
	f.close()
	var d = JSON.parse_string(raw)
	return d if d is Dictionary else {}


func _write_text(path: String, text: String) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	return true


func _write_json(path: String, data: Dictionary) -> bool:
	return _write_text(path, JSON.stringify(data, "\t"))


func _write_bytes(path: String, bytes: PackedByteArray) -> bool:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return false
	f.store_buffer(bytes)
	f.close()
	return true


func _new_empty_player() -> void:
	_new_from_template("empty")


func _new_getter_player() -> void:
	_new_from_template("rule")


func _new_player(_id: String, getter: bool) -> void:
	_new_from_template("rule" if getter else "empty")


func _save_project() -> void:
	if _project_dir.is_empty() or _project.is_empty():
		return
	_project["updated_at"] = Time.get_datetime_string_from_system()
	_write_json(PROJECTS.path_join(_project_dir).path_join("project.json"), _project)


func _open_project(dir_name: String) -> void:
	var data := _read_json(PROJECTS.path_join(dir_name).path_join("project.json"))
	if data.is_empty():
		_set_status("项目读取失败：" + dir_name)
		return
	_project = data
	_project_dir = dir_name
	_show_editor()


func _delete_project(dir_name: String) -> void:
	var p := PROJECTS.path_join(dir_name)
	if DirAccess.dir_exists_absolute(p):
		var ts := Time.get_datetime_string_from_system().replace(":", "-").replace(" ", "_")
		var bak := BACKUPS.path_join("deleted_%s_%s" % [dir_name, ts])
		DirAccess.make_dir_recursive_absolute(BACKUPS)
		_copy_dir(p, bak)
		_remove_dir(p)
	_set_status("已删除（原项目已备份到 backups/）")
	_refresh_projects()


# ============================ 编辑器 ============================

func _show_editor() -> void:
	_screen = "editor"
	_fields.clear()
	_block_rows.clear()
	_block_controls.clear()
	_event_opt = null
	_pal_cond = null
	_pal_action = null
	_advanced_check = null
	_script_edit = null
	_readme_edit = null
	_readme_dirty = false
	_mm_canvas = null
	_mm_blocks_scroll = null
	_normalize_project(_project)
	_cover_tex = _load_cover_texture(_project_dir, _project)
	_clear(_content)
	var is_import := str(_project.get("type", "player")) == "import"
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_content.add_child(top)
	top.add_child(_btn("← 返回首页", _show_home, 100, 34, 14))
	top.add_child(_label(("导入的本地 mod：" if is_import else "球员：") + str(_project.get("display_name", "")), 21))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(_btn("校验", _on_validate_pressed, 56, 34, 14))
	top.add_child(_btn("保存", _on_save_pressed, 56, 34, 14))
	if not is_import:
		top.add_child(_btn("安装", _on_install_pressed, 64, 34, 14))
	top.add_child(_btn("导出", _on_export_pressed, 58, 34, 14))
	top.add_child(_btn("一键上架", _on_upload_pressed, 84, 34, 14))
	top.add_child(_btn("下架", _on_delist_pressed, 56, 34, 14))

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, 360)
	_content.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	scroll.add_child(body)
	_status_label = _label("", 14, Color(0.9, 0.82, 0.6), true)
	_content.add_child(_status_label)

	_build_cover_row(body, is_import)
	if is_import:
		_build_import_fields(body)
	else:
		_build_player_fields(body)
		_build_blocks(body)


func _build_cover_row(body: VBoxContainer, is_import: bool) -> void:
	_make_row_label(body, "封面（推荐 980×980；上传后自动裁成方形；市场只认 0.75–1.35 比例）")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	body.add_child(row)
	_preview_cover = TextureRect.new()
	_preview_cover.custom_minimum_size = Vector2(150, 150)
	_preview_cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_preview_cover.texture = _cover_tex
	row.add_child(_preview_cover)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 6)
	row.add_child(col)
	col.add_child(_btn("上传封面图片（打开系统图库/图片文件夹）", _choose_cover_file, 330, 40, 16))
	_cover_name_label = _label(("当前：已上传的封面" if _cover_tex != null else "当前：未上传封面（点上面打开系统图库/图片文件夹，选 JPG/PNG/WEBP）"), 14, Color(0.75, 0.82, 0.92), true)
	col.add_child(_cover_name_label)
	col.add_child(_label("支持 JPG/PNG/WEBP；也可以把图片从资源管理器/相册直接拖进游戏窗口当封面。上传后自动裁成 980×980 方形并保存。", 13, Color(0.6, 0.68, 0.8), true))


func _build_player_fields(body: VBoxContainer) -> void:
	_make_row_label(body, "基础信息")
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 6)
	body.add_child(g)
	for item in [
		["mod_id", "内部 ID（英文/数字/下划线，文件名）", str(_project.get("mod_id", ""))],
		["display_name", "显示名", str(_project.get("display_name", ""))],
		["author", "作者", str(_project.get("author", "CPY"))],
		["version", "版本（如 1.0.0）", str(_project.get("version", "1.0.0"))],
		["description", "简介", str(_project.get("description", ""))],
	]:
		_editor_field(g, item[0], item[1], item[2])
	# README（模组市场详情页展示）
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 8)
	body.add_child(rh)
	rh.add_child(_label("README（模组市场详情页会显示，支持 Markdown；不写则自动生成）", 16, Color(0.6, 0.9, 1.0)))
	var rsp := Control.new()
	rsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rh.add_child(rsp)
	rh.add_child(_btn("恢复默认模板", _reset_readme_clicked, 120, 32, 13))
	_readme_edit = TextEdit.new()
	_readme_edit.custom_minimum_size = Vector2(0, 170)
	_readme_edit.add_theme_font_size_override("font_size", 14)
	_readme_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var cur_readme := str(_project.get("readme", ""))
	_readme_edit.text = cur_readme if not cur_readme.strip_edges().is_empty() else _build_readme(_project)
	_readme_dirty = false
	_readme_edit.text_changed.connect(_on_readme_text_changed)
	body.add_child(_readme_edit)
	body.add_child(_label("这里写的内容会在导出/上架时作为 README.md 上传；模组市场详情页直接显示它（第一次用「恢复默认模板」或自己写都可以）。", 12, Color(0.65, 0.75, 0.86), true))
	_make_row_label(body, "球员卡数值（超出范围校验会标错）")
	var g2 := GridContainer.new()
	g2.columns = 4
	g2.add_theme_constant_override("h_separation", 10)
	g2.add_theme_constant_override("v_separation", 6)
	body.add_child(g2)
	for k in ["cost", "color", "outline_color", "move_speed", "jump_speed", "base_defend_size", "base_atk_range", "spike_force", "set_force", "spike_size", "st_recover_speed", "jump_speed_factor", "base_dash_cd", "st_consume_speed", "set_ball_order", "first_dig_order", "spike_order"]:
		_editor_field(g2, k, STAT_LABELS.get(k, k), str(_project.get(k, PLAYER_DEFAULTS.get(k, ""))))


func _on_readme_text_changed() -> void:
	if not is_instance_valid(_readme_edit) or _project.is_empty():
		return
	_readme_dirty = true
	_project["readme"] = str(_readme_edit.text)


func _reset_readme_clicked() -> void:
	_project["readme"] = ""
	_readme_dirty = false
	if is_instance_valid(_readme_edit):
		_readme_edit.text = _build_readme(_project)
	_save_project()
	_set_status("README 已恢复为自动生成的默认模板（描述/版本/金币花费改动时会自动更新）")


func _build_import_fields(body: VBoxContainer) -> void:
	_make_row_label(body, "导入的本地 mod（原目录不改；这里只改市场展示用的版本/简介/README/封面）")
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 6)
	body.add_child(g)
	_editor_field(g, "mod_id", "mod ID（来自原 config，只读）", str(_project.get("mod_id", "")))
	_editor_field(g, "display_name", "显示名（原 config）", str(_project.get("display_name", "")))
	_editor_field(g, "version", "版本", str(_project.get("version", "1.0.0")))
	_editor_field(g, "author", "作者", str(_project.get("author", "CPY")))
	_editor_field(g, "description", "市场简介", str(_project.get("description", "")))
	if is_instance_valid(_fields.get("mod_id")):
		_fields["mod_id"].editable = false
		_fields["display_name"].editable = false
	_make_row_label(body, "README（留空则用原 mod 的 README；改了会覆盖上传里的 README.md）")
	_import_readme = TextEdit.new()
	_import_readme.custom_minimum_size = Vector2(0, 160)
	_import_readme.add_theme_font_size_override("font_size", 15)
	_import_readme.text = str(_project.get("readme", ""))
	body.add_child(_import_readme)
	var note := str(_project.get("import_source", ""))
	body.add_child(_label("源目录：" + note + "（校验会扫描全部 .gd：联网/执行外部程序拦截，普通本地读写只提示）", 13, Color(0.7, 0.75, 0.85), true))


func _next_mm_id(prefix: String = "s") -> String:
	_mm_id_seq += 1
	return "%s%d" % [prefix, _mm_id_seq]


func _assign_mm_ids(stmt: Dictionary) -> void:
	if stmt.is_empty():
		return
	if str(stmt.get("id", "")).is_empty():
		stmt["id"] = _next_mm_id()
	for key in ["then", "else", "body"]:
		var arr = stmt.get(key, [])
		if arr is Array:
			for c in arr:
				if c is Dictionary:
					_assign_mm_ids(c)


func _var_name_safe(n: String) -> String:
	var s := n.strip_edges()
	if s.is_empty():
		return "x"
	var re := RegEx.new()
	re.compile("^[A-Za-z_][A-Za-z0-9_]*$")
	if re.search(s) == null:
		return "x"
	return s


func _expr_identifiers(t: String) -> Array:
	var out: Array = []
	var i := 0
	var n := t.length()
	while i < n:
		var ch := t[i]
		if ch == "$":
			i += 1
			while i < n and ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(t[i])):
				i += 1
			continue
		if "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_".contains(ch):
			var j := i + 1
			while j < n and "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(t[j]):
				j += 1
			var ident := t.substr(i, j - i)
			if not out.has(ident):
				out.append(ident)
			i = j
			continue
		if ch == ".":
			# 属性名也当标识符检查（避免绕过白名单）；数字小数点跳过
			var k := i + 1
			while k < n and "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(t[k]):
				k += 1
			if k > i + 1:
				var prop := t.substr(i + 1, k - i - 1)
				if not prop.is_valid_int() and not out.has(prop):
					out.append(prop)
				i = k
				continue
		i += 1
	return out


func _expr_error(t: String) -> String:
	var s := t.strip_edges()
	if s.is_empty():
		return "表达式不能为空"
	var bal := 0
	for ch in s:
		if ch == "(":
			bal += 1
		elif ch == ")":
			bal -= 1
			if bal < 0:
				return "表达式括号不匹配"
	if bal != 0:
		return "表达式括号不匹配"
	if s.find(";") != -1 or s.find("\n") != -1:
		return "表达式里不能有 ; 或换行"
	for i in range(s.length()):
		if s[i] == "=":
			var prev := s[i - 1] if i > 0 else ""
			var nxt := s[i + 1] if i + 1 < s.length() else ""
			if not (prev in ["<", ">", "!", "="] or nxt == "="):
				return "表达式里不能有单独的 =（只写值；比较请用 >= <= == !=）"
	for bad in ["OS.", "OS ", "FileAccess", "DirAccess", "HTTP", "WebSocket", "Engine", "ClassDB", "load(", "preload(", "get_node", "find_child", "queue_free", "free(", "call(", "emit_signal", "get_tree", "rpc", "Net.", "Steam", "ProjectSettings", "ResourceLoader", "ResourceSaver", "JavaScriptBridge"]:
		if s.find(bad) != -1:
			return "表达式里有禁止内容：" + bad
	for ident in _expr_identifiers(s):
		if not EXPR_ALLOWED.has(ident):
			return "表达式里有不认识的词：%s（只允许 ball/player/own/other/target/delta、Game/LevelManager、$变量、Vector2、数学函数和已列出的属性）" % ident
	return ""


func _expr_to_gd(t: String) -> String:
	var s := t.strip_edges()
	if s.is_empty():
		return "0.0"
	var out := ""
	var i := 0
	var n := s.length()
	while i < n:
		var ch := s[i]
		if ch == "$":
			var j := i + 1
			while j < n and "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(s[j]):
				j += 1
			var nm := s.substr(i + 1, j - i - 1)
			if nm.is_empty():
				out += "$"
				i += 1
			else:
				out += "float(_mm_vars.get(\"%s\", 0.0))" % _var_name_safe(nm)
				i = j
		else:
			out += ch
			i += 1
	return out


func _prop_assign(key: String, expr: String) -> Array:
	var e := _expr_to_gd(expr)
	match key:
		"ball_pos_x": return ["ball.global_position.x = float(%s)" % e]
		"ball_pos_y": return ["ball.global_position.y = float(%s)" % e]
		"ball_vel_x": return ["ball.velocity.x = float(%s)" % e]
		"ball_vel_y": return ["ball.velocity.y = float(%s)" % e]
		"ball_gravity": return ["ball.G = float(%s)" % e]
		"ball_resistance": return ["ball.resistance = float(%s)" % e]
		"ball_attker": return ["ball.atker = player"]
		"my_pos_x": return ["player.global_position.x = float(%s)" % e]
		"my_pos_y": return ["player.global_position.y = float(%s)" % e]
		"my_vel_x": return ["player.velocity.x = float(%s)" % e]
		"my_vel_y": return ["player.velocity.y = float(%s)" % e]
		"my_move_dir": return ["player.move_dir = int(float(%s))" % e]
		"my_disabled": return ["player.disabled = bool(%s)" % e]
		"my_stamina": return ["player.st_value = float(%s)" % e]
		"own_score": return ["own.score = int(float(%s))" % e]
		"other_score": return ["other.score = int(float(%s))" % e]
		"target_score": return ["if own.map != null:", "\town.map.singal_target_score = int(float(%s))" % e]
	return ["pass"]


func _find_effect(eid: String) -> Dictionary:
	var effects: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
	for fx in effects:
		if fx is Dictionary and str(fx.get("id", "")) == eid:
			return fx
	return {}


func _remove_stmt_everywhere(sid: String) -> Dictionary:
	var scripts: Array = _project.get("scripts", [])
	for hh in scripts:
		if hh is Dictionary:
			var rr := _remove_stmt_recursive(hh.get("blocks", []), sid)
			if not rr.is_empty():
				return rr
	var effects: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
	for fx in effects:
		if not (fx is Dictionary):
			continue
		for ph in ["on_create", "on_frame", "on_end"]:
			if fx.get(ph, []) is Array:
				var r2 := _remove_stmt_recursive(fx[ph], sid)
				if not r2.is_empty():
					return r2
	return {}


func _normalize_stmt(b: Dictionary) -> Dictionary:
	if b.is_empty():
		return {}
	if not b.has("type"):
		var cond := str(b.get("cond", "always"))
		if cond == "opp_ge":
			cond = "opp_score_ge"
		if not COND_KEYS.has(cond):
			cond = "always"
		var act := str(b.get("action", b.get("effect", "")))
		if not EFFECT_SPEC.has(act):
			return {}
		var a1 := int(b.get("a1", b.get("value", EFFECT_SPEC[act].get("a1", 0))))
		var c1 := int(b.get("c1", b.get("cond_val", 0)))
		var eff := {"type": "effect", "action": act, "a1": a1, "a2": int(EFFECT_SPEC[act].get("a2", 0)), "opt": str(EFFECT_SPEC[act].get("opt", [""])[0]) if EFFECT_SPEC[act].has("opt") else ""}
		_assign_mm_ids(eff)
		if cond == "always":
			return eff
		var blk := {"type": "if", "cond": cond, "c1": c1, "then": [eff], "else": []}
		_assign_mm_ids(blk)
		return blk
	var t := str(b.get("type", ""))
	var out := b.duplicate(true)
	match t:
		"if":
			out["cond"] = str(out.get("cond", "always"))
			if not COND_KEYS.has(out["cond"]):
				out["cond"] = "always"
			out["c1"] = int(out.get("c1", COND_DEFAULT.get(out["cond"], 0)))
			out["then"] = []
			out["else"] = []
			for key in ["then", "else"]:
				var arr0 = b.get(key, [])
				if arr0 is Array:
					for c in arr0:
						if c is Dictionary:
							var nb := _normalize_stmt(c)
							if not nb.is_empty():
								out[key].append(nb)
		"if_expr":
			out["expr"] = str(out.get("expr", "true")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "true"
			out["then"] = []
			out["else"] = []
			for key in ["then", "else"]:
				var arr1 = b.get(key, [])
				if arr1 is Array:
					for c in arr1:
						if c is Dictionary:
							var nb1 := _normalize_stmt(c)
							if not nb1.is_empty():
								out[key].append(nb1)
		"repeat_until":
			out["cond"] = str(out.get("cond", "always"))
			if not COND_KEYS.has(out["cond"]):
				out["cond"] = "always"
			out["c1"] = int(out.get("c1", COND_DEFAULT.get(out["cond"], 0)))
			out["body"] = []
			var arrb = b.get("body", [])
			if arrb is Array:
				for c in arrb:
					if c is Dictionary:
						var nbr := _normalize_stmt(c)
						if not nbr.is_empty():
							out["body"].append(nbr)
		"repeat":
			out["times"] = max(1, int(out.get("times", 3)))
			out["body"] = []
			var arr2 = b.get("body", [])
			if arr2 is Array:
				for c in arr2:
					if c is Dictionary:
						var nb2 := _normalize_stmt(c)
						if not nb2.is_empty():
							out["body"].append(nb2)
		"wait":
			out["expr"] = str(out.get("expr", str(out.get("sec", 1)))).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "1"
		"set_prop":
			out["opt"] = str(out.get("opt", "ball_vel_x"))
			if not PROP_KEYS.has(out["opt"]):
				out["opt"] = "ball_vel_x"
			out["expr"] = str(out.get("expr", "0.0")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "0.0"
		"force":
			out["opt"] = str(out.get("opt", "ball"))
			if not FORCE_TARGET_KEYS.has(out["opt"]):
				out["opt"] = "ball"
			out["expr"] = str(out.get("expr", "ball.global_position.direction_to(player.global_position)")).strip_edges()
			out["expr2"] = str(out.get("expr2", "1000000")).strip_edges()
			out["expr3"] = str(out.get("expr3", "1")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "Vector2(0, 0)"
			if out["expr2"].is_empty():
				out["expr2"] = "0"
			if out["expr3"].is_empty():
				out["expr3"] = "0.1"
		"var_set", "var_add":
			out["opt"] = _var_name_safe(str(out.get("opt", "x")))
			out["expr"] = str(out.get("expr", "0")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "0"
		"attach_fx":
			out["opt"] = str(out.get("opt", ""))
			out["target"] = "player" if str(out.get("target", "ball")) == "player" else "ball"
			out["expr"] = str(out.get("expr", "3")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "3"
		"effect":
			var act2 := str(out.get("action", ""))
			if not EFFECT_SPEC.has(act2):
				return {}
			out["a1"] = int(out.get("a1", EFFECT_SPEC[act2].get("a1", 0)))
			out["a2"] = int(out.get("a2", EFFECT_SPEC[act2].get("a2", 0)))
			var opts: Array = EFFECT_SPEC[act2].get("opt", [])
			out["opt"] = str(out.get("opt", opts[0] if not opts.is_empty() else ""))
			if not opts.is_empty() and not opts.has(out["opt"]):
				out["opt"] = opts[0]
		_:
			return {}
	_assign_mm_ids(out)
	return out


func _normalize_project(p: Dictionary) -> void:
	if p.is_empty():
		return
	var scripts: Array = []
	var raw: Array = p.get("scripts", []) if p.get("scripts", []) is Array else []
	if not raw.is_empty():
		for h in raw:
			if not h is Dictionary:
				continue
			var ev := str(h.get("event", "skill"))
			if not EVENT_KEYS.has(ev):
				ev = "skill"
			var blocks: Array = []
			if h.get("blocks", []) is Array:
				for b in h["blocks"]:
					if b is Dictionary:
						var nb := _normalize_stmt(b)
						if not nb.is_empty():
							blocks.append(nb)
			var hat := {"id": str(h.get("id", "")), "event": ev, "blocks": blocks}
			if hat["id"].is_empty():
				hat["id"] = _next_mm_id("h")
			_assign_mm_ids(hat)
			scripts.append(hat)
	if scripts.is_empty():
		var old_blocks: Array = p.get("blocks", []) if p.get("blocks", []) is Array else []
		var stmts: Array = []
		for b in old_blocks:
			if b is Dictionary:
				var nb3 := _normalize_stmt(b)
				if not nb3.is_empty():
					stmts.append(nb3)
		var ev2 := str(p.get("event", "skill"))
		if not EVENT_KEYS.has(ev2):
			ev2 = "skill"
		var hat2 := {"id": _next_mm_id("h"), "event": ev2, "blocks": stmts}
		_assign_mm_ids(hat2)
		scripts.append(hat2)
	p["scripts"] = scripts
	# 自定义效果
	var effs: Array = []
	var raw_fx: Array = p.get("effects", []) if p.get("effects", []) is Array else []
	for e in raw_fx:
		if not e is Dictionary:
			continue
		var fx := {"id": str(e.get("id", "")), "name": str(e.get("name", "新效果")), "duration": str(e.get("duration", "3")).strip_edges(), "on_create": [], "on_frame": [], "on_end": []}
		if fx["id"].is_empty():
			fx["id"] = _next_mm_id("fx")
		if fx["duration"].is_empty():
			fx["duration"] = "3"
		for ph in ["on_create", "on_frame", "on_end"]:
			var arr = e.get(ph, [])
			if arr is Array:
				for b in arr:
					if b is Dictionary:
						var nb4 := _normalize_stmt(b)
						if not nb4.is_empty():
							fx[ph].append(nb4)
		effs.append(fx)
	p["effects"] = effs


func _count_mm_stmts(stmts: Array) -> int:
	var n := 0
	for st in stmts:
		if not (st is Dictionary):
			continue
		n += 1
		for key in ["then", "else", "body"]:
			var arr = st.get(key, [])
			if arr is Array:
				n += _count_mm_stmts(arr)
	return n


func _find_hat(scripts: Array, hid: String) -> Dictionary:
	for h in scripts:
		if h is Dictionary and str(h.get("id", "")) == hid:
			return h
	return {}


func _find_stmt_in_list(lst: Array, sid: String) -> Dictionary:
	for st in lst:
		if st is Dictionary and str(st.get("id", "")) == sid:
			return st
	return {}


func _stack_list_for(scripts: Array, ref: Dictionary) -> Array:
	var lst: Array = []
	if str(ref.get("scope", "")) == "effect":
		var fx := _find_effect(str(ref.get("eid", "")))
		if fx.is_empty():
			return []
		lst = fx.get(str(ref.get("phase", "on_frame")), [])
	else:
		var hat := _find_hat(scripts, str(ref.get("hat", "")))
		if hat.is_empty():
			return []
		lst = hat.get("blocks", [])
	var path: Array = ref.get("path", [])
	var i := 0
	while i + 1 < path.size():
		var st := _find_stmt_in_list(lst, str(path[i]))
		if st.is_empty():
			return []
		var branch := str(path[i + 1])
		if not st.get(branch, []) is Array:
			st[branch] = []
		lst = st[branch]
		i += 2
	return lst


func _get_stmt_by_ref(ref: Dictionary) -> Dictionary:
	var scripts: Array = _project.get("scripts", [])
	var lst := _stack_list_for(scripts, ref)
	if lst.is_empty():
		return {}
	return _find_stmt_in_list(lst, str(ref.get("id", "")))


func _remove_stmt_recursive(lst: Array, sid: String) -> Dictionary:
	for i in range(lst.size()):
		var st = lst[i]
		if not (st is Dictionary):
			continue
		if str(st.get("id", "")) == sid:
			lst.remove_at(i)
			return st
		for key in ["then", "else", "body"]:
			var arr = st.get(key, [])
			if arr is Array:
				var r := _remove_stmt_recursive(arr, sid)
				if not r.is_empty():
					return r
	return {}


func _stack_ids_chain(ref: Dictionary) -> Array:
	var out: Array = []
	var path: Array = ref.get("path", [])
	var i := 0
	while i + 1 < path.size():
		out.append(str(path[i]))
		i += 2
	return out


func _cond_label(cond: String, c1: int) -> String:
	var idx := COND_KEYS.find(cond)
	if idx < 0:
		return cond
	var t := str(COND_TEXT[idx])
	if COND_NEEDS.has(cond):
		t = t.replace("N", str(c1))
	return t


func _cond_expr(cond: String, c1: int) -> String:
	match cond:
		"stage": return "LevelManager.state == \"Stage\""
		"not_stage": return "LevelManager.state != \"Stage\""
		"opp_score_ge": return "int(other.score) >= %d" % c1
		"own_score_lt": return "int(own.score) < %d" % c1
		"own_score_ge": return "int(own.score) >= %d" % c1
		"ball_own": return "ball.belonging == own"
		"ball_enemy": return "ball.belonging == other"
		"ball_high": return "ball.global_position.y < Game.web_height"
		"ball_low": return "ball.global_position.y >= Game.web_height"
		"ball_speed_ge": return "ball.speed >= %d" % c1
		"ball_hit_ge": return "int(ball.hit_times) >= %d" % c1
		"ball_hit_eq": return "int(ball.hit_times) == %d" % c1
		"on_floor": return "player.is_on_floor()"
		"in_air": return "not player.is_on_floor()"
		"can_spike": return "can_spike"
		"can_dash": return "can_dash"
		"st_ge": return "st_value * 100.0 >= %d" % c1
		"ball_dist_lt": return "ball_dis < %d" % c1
		"is_servicer": return "is_servicer"
		"ball_not_service": return "not ball.is_service"
		"ball_not_falled": return "not ball.is_falled"
		"random": return "randf() * 100.0 < %d" % c1
	return ""


# ============================ 积木画布（Scratch 式拖拽/嵌套） ============================

class DragChip extends Button:
	var payload: Dictionary = {}
	var preview_text := ""
	var preview_color := Color(0.3, 0.45, 0.7)
	static func make_preview(ctrl: Control, txt: String, col: Color) -> void:
		var p := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(col.r * 0.42, col.g * 0.42, col.b * 0.45, 0.92)
		sb.border_color = Color(col.r, col.g, col.b, 0.95)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 4
		sb.content_margin_bottom = 4
		p.add_theme_stylebox_override("panel", sb)
		var l := Label.new()
		l.text = txt
		l.add_theme_font_size_override("font_size", 15)
		l.add_theme_color_override("font_color", Color(1, 1, 1))
		p.add_child(l)
		p.modulate = Color(1, 1, 1, 0.9)
		ctrl.set_drag_preview(p)
	func _get_drag_data(_pos: Vector2) -> Variant:
		make_preview(self, preview_text if not preview_text.is_empty() else text, preview_color)
		return payload


class DragHandle extends Label:
	var payload: Dictionary = {}
	func _get_drag_data(_pos: Vector2) -> Variant:
		var col: Color = payload.get("color", Color(0.35, 0.55, 0.8))
		DragChip.make_preview(self, "⠿ " + str(payload.get("label", "移动积木")), col)
		return payload


class DropStack extends VBoxContainer:
	var owner_ref: Node
	var stack_ref: Dictionary = {}
	func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
		var ok: bool = owner_ref != null and data is Dictionary and owner_ref._can_drop_stack(stack_ref, data)
		if ok and owner_ref != null:
			owner_ref._set_drop_hover(self, _pos)
		return ok
	func _drop_data(pos: Vector2, data: Variant) -> void:
		if owner_ref != null and data is Dictionary:
			owner_ref._clear_drop_hover()
			owner_ref._drop_stack(stack_ref, pos, data, self)
	func _notification(what: int) -> void:
		if what == NOTIFICATION_DRAG_END and owner_ref != null:
			owner_ref._clear_drop_hover()


class DropRow extends PanelContainer:
	var owner_ref: Node
	var stack_ref: Dictionary = {}
	var stack_control: Control
	func _can_drop_data(pos: Vector2, data: Variant) -> bool:
		if owner_ref == null or not (data is Dictionary):
			return false
		if not owner_ref._can_drop_stack(stack_ref, data):
			return false
		if is_instance_valid(stack_control):
			var sp: Vector2 = stack_control.get_global_transform().affine_inverse() * (get_global_transform() * pos)
			owner_ref._set_drop_hover(stack_control, sp)
		return true
	func _drop_data(pos: Vector2, data: Variant) -> void:
		if owner_ref == null or not (data is Dictionary):
			return
		owner_ref._clear_drop_hover()
		if not is_instance_valid(stack_control):
			return
		var rows: Array = []
		for c in stack_control.get_children():
			if c is Control and not (c is Label) and c.name != "MMDropLine":
				rows.append(c)
		var idx: int = rows.find(self)
		if idx < 0:
			idx = rows.size()
		elif pos.y > size.y * 0.5:
			idx += 1
		owner_ref._drop_stack(stack_ref, Vector2.ZERO, data, stack_control, idx)


class CondSlot extends Button:
	var owner_ref: Node
	var cond_ref: Dictionary = {}
	func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
		return data is Dictionary and data.get("kind", "") == "cond_new"
	func _drop_data(_pos: Vector2, data: Variant) -> void:
		if owner_ref != null and data is Dictionary:
			owner_ref._set_cond(cond_ref, str(data.get("cond", "always")), int(data.get("c1", 0)))


func _chip_style(b: Button, col: Color) -> void:
	for state in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(col.r * 0.45, col.g * 0.45, col.b * 0.45, 0.95) if state == "normal" else Color(col.r * 0.6, col.g * 0.6, col.b * 0.6, 0.98)
		sb.border_color = Color(col.r, col.g, col.b, 0.75)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(7)
		sb.content_margin_left = 7
		sb.content_margin_right = 7
		sb.content_margin_top = 3
		sb.content_margin_bottom = 3
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1, 1, 1))
	b.add_theme_color_override("font_pressed_color", Color(0.88, 0.94, 1.0))
	b.focus_mode = Control.FOCUS_NONE


func _palette_chip(parent: Control, text: String, payload: Dictionary, col: Color, tip: String = "") -> DragChip:
	var b := DragChip.new()
	b.text = text
	b.payload = payload
	b.preview_text = text
	b.preview_color = col
	b.tooltip_text = tip if not tip.is_empty() else "拖到右侧画布；点一下加到当前事件末尾"
	b.custom_minimum_size = Vector2(0, 28)
	b.add_theme_font_size_override("font_size", 12)
	_chip_style(b, col)
	b.pressed.connect(_palette_click.bind(payload))
	parent.add_child(b)
	return b


func _build_blocks(body: VBoxContainer) -> void:
	_make_row_label(body, "积木画布（拖拽 / 嵌套）—— 左边积木库拖进画布；拖 ⠿ 移动；C 形块嘴巴里可再塞积木；点绿色条件块改条件；× 删除")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.custom_minimum_size = Vector2(0, 470)
	body.add_child(row)
	# 左：积木库
	var pscroll := ScrollContainer.new()
	pscroll.custom_minimum_size = Vector2(272, 460)
	pscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(pscroll)
	var pv := VBoxContainer.new()
	pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pv.add_theme_constant_override("separation", 4)
	pscroll.add_child(pv)
	pv.add_child(_label("积木库（拖到画布 / 点击添加）", 14, Color(1.0, 0.85, 0.45), true))
	# 事件
	pv.add_child(_label("▸ 事件帽子（点一下加事件）", 13, Color(1.0, 0.8, 0.5)))
	for i in range(EVENT_KEYS.size()):
		_palette_chip(pv, str(EVENT_TEXT[i]), {"kind": "hat_new", "event": EVENT_KEYS[i]}, Color(0.85, 0.6, 0.25), str(EVENT_HELP.get(EVENT_KEYS[i], "")))
	# 控制
	pv.add_child(_label("▸ 控制 / 流程", 13, Color(0.85, 0.65, 1.0)))
	_palette_chip(pv, "如果 … 那么 … 否则", {"kind": "stmt_new", "stmt": {"type": "if", "cond": "always", "c1": 0, "then": [], "else": []}}, Color(0.55, 0.4, 0.85))
	_palette_chip(pv, "重复 3 次", {"kind": "stmt_new", "stmt": {"type": "repeat", "times": 3, "body": []}}, Color(0.55, 0.4, 0.85))
	_palette_chip(pv, "重复直到 <条件>", {"kind": "stmt_new", "stmt": {"type": "repeat_until", "cond": "always", "c1": 0, "body": []}}, Color(0.55, 0.4, 0.85))
	_palette_chip(pv, "等待 1 秒", {"kind": "stmt_new", "stmt": {"type": "wait", "expr": "1"}}, Color(0.55, 0.4, 0.85))
	# 原语
	pv.add_child(_label("▸ 原语（自由积木 / 新效果）", 13, Color(0.55, 0.95, 0.9)))
	_palette_chip(pv, "如果 <表达式> 那么 … 否则", {"kind": "stmt_new", "stmt": {"type": "if_expr", "expr": "true", "then": [], "else": []}}, Color(0.45, 0.55, 0.95), "用表达式写条件，如 ball.velocity.length() > 800、$n < 3")
	_palette_chip(pv, "设置属性 = 表达式", {"kind": "stmt_new", "stmt": {"type": "set_prop", "opt": "ball_vel_x", "expr": "0.0"}}, Color(0.2, 0.65, 0.62), "直接改球/我/队伍/关卡的白名单属性，如 球.速度.x = ball.velocity.x * 0.9")
	_palette_chip(pv, "施加力（方向/力度/时间）", {"kind": "stmt_new", "stmt": {"type": "force", "opt": "ball", "expr": "ball.global_position.direction_to(player.global_position)", "expr2": "1000000", "expr3": "1"}}, Color(0.2, 0.65, 0.62), "给球或自己加力，方向是 Vector2 表达式")
	_palette_chip(pv, "设置变量 $x = 值", {"kind": "stmt_new", "stmt": {"type": "var_set", "opt": "x", "expr": "0"}}, Color(0.2, 0.65, 0.62), "用 $变量名 引用，如 $x + 1；每个事件/效果各有自己的变量")
	_palette_chip(pv, "变量 $x 增加", {"kind": "stmt_new", "stmt": {"type": "var_add", "opt": "x", "expr": "1"}}, Color(0.2, 0.65, 0.62))
	_palette_chip(pv, "挂载自定义效果（到球/我）", {"kind": "stmt_new", "stmt": {"type": "attach_fx", "opt": "", "target": "ball", "expr": "3"}}, Color(0.15, 0.75, 0.65), "先在上方「自定义效果」里新建效果，再用这块挂上去并设持续时间")
	# 条件
	pv.add_child(_label("▸ 条件（拖到 如果/直到 的绿色槽）", 13, Color(0.55, 0.95, 0.65)))
	for i in range(COND_KEYS.size()):
		var ck: String = COND_KEYS[i]
		_palette_chip(pv, "◇ " + str(COND_TEXT[i]), {"kind": "cond_new", "cond": ck, "c1": int(COND_DEFAULT.get(ck, 0))}, Color(0.25, 0.65, 0.38), "拖到「如果」或「重复直到」的绿色条件槽里")
	# 效果
	for cat in EFFECT_CAT_ORDER:
		pv.add_child(_label("▸ " + str(cat), 13, Color(0.55, 0.8, 1.0)))
		for key in EFFECT_ORDER:
			if str(EFFECT_SPEC[key].get("cat", "")) != str(cat):
				continue
			var spec: Dictionary = EFFECT_SPEC[key]
			var st := {"type": "effect", "action": key, "a1": int(spec.get("a1", 0)), "a2": int(spec.get("a2", 0)), "opt": ""}
			if spec.has("opt"):
				st["opt"] = str(spec["opt"][0])
			_palette_chip(pv, str(spec["text"]), {"kind": "stmt_new", "stmt": st}, _effect_color(key), "效果：%s（%s）" % [str(spec["text"]), str(cat)])
	# 右：画布
	var wscroll := ScrollContainer.new()
	wscroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wscroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	wscroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	wscroll.custom_minimum_size = Vector2(0, 460)
	row.add_child(wscroll)
	_mm_blocks_scroll = wscroll
	var canvas := VBoxContainer.new()
	canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	canvas.add_theme_constant_override("separation", 8)
	wscroll.add_child(canvas)
	_mm_canvas = canvas
	# 高级脚本
	var adv_row := HBoxContainer.new()
	body.add_child(adv_row)
	_advanced_check = CheckBox.new()
	_advanced_check.text = "启用高级脚本（直接改生成的 GDScript；勾上后忽略上面的积木）"
	_advanced_check.focus_mode = Control.FOCUS_NONE
	_advanced_check.button_pressed = bool(_project.get("advanced", false))
	_advanced_check.add_theme_font_size_override("font_size", 15)
	_advanced_check.toggled.connect(_on_advanced_toggled)
	adv_row.add_child(_advanced_check)
	_script_edit = TextEdit.new()
	_script_edit.custom_minimum_size = Vector2(0, 200)
	_script_edit.add_theme_font_size_override("font_size", 13)
	_script_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var shown := str(_project.get("script", ""))
	if not bool(_project.get("advanced", false)):
		shown = _generate_action_script(_project)
	_script_edit.text = shown
	if not bool(_project.get("advanced", false)):
		_script_edit.editable = false
	body.add_child(_script_edit)
	_populate_canvas()


func _effect_color(key: String) -> Color:
	var cat := str(EFFECT_SPEC.get(key, {}).get("cat", ""))
	match cat:
		"规则": return Color(0.75, 0.45, 0.35)
		"攻击 Buff": return Color(0.9, 0.35, 0.35)
		"球": return Color(0.25, 0.65, 0.85)
		"位移": return Color(0.3, 0.7, 0.5)
		"表现": return Color(0.45, 0.6, 0.9)
		"自身": return Color(0.45, 0.75, 0.45)
		"特殊": return Color(0.9, 0.75, 0.25)
		"AI 触发": return Color(0.65, 0.45, 0.9)
	return Color(0.3, 0.45, 0.7)


func _populate_canvas() -> void:
	if _mm_canvas == null or not is_instance_valid(_mm_canvas):
		return
	_clear_drop_hover()
	_mm_stack_controls.clear()
	var scripts: Array = _project.get("scripts", [])
	if scripts.is_empty():
		scripts.append({"id": _next_mm_id("h"), "event": "skill", "blocks": []})
		_project["scripts"] = scripts
	# 当前事件/栈失效则修正
	var active_hat := _find_hat(scripts, str(_mm_active_hat))
	if active_hat.is_empty():
		active_hat = scripts[0]
		_mm_active_hat = str(active_hat.get("id", ""))
		_mm_active_stack = {"hat": _mm_active_hat, "path": []}
	if not (_mm_active_stack is Dictionary) or _mm_active_stack.is_empty():
		_mm_active_stack = {"hat": _mm_active_hat, "path": []}
	_clear(_mm_canvas)
	var active_desc := "事件：" + str(EVENT_TEXT[max(0, EVENT_KEYS.find(str(active_hat.get("event", "skill"))))])
	if str(_mm_active_stack.get("scope", "")) == "effect":
		var afx := _find_effect(str(_mm_active_stack.get("eid", "")))
		active_desc = "自定义效果：" + str(afx.get("name", "效果")) + "（" + str(_mm_active_stack.get("phase", "on_frame")) + "）"
	_mm_canvas.add_child(_label("画布 —— 当前点击添加：%s。把左侧积木拖到任意积木栈；拖 ⠿ 移动/嵌套；点绿色条件块改条件。" % active_desc, 13, Color(0.75, 0.82, 0.92), true))
	# 自定义效果区
	_mm_canvas.add_child(_label("自定义效果（原语层·新效果出生地）—— 新建后在「每帧」里拖原语积木；再到事件里用「挂载自定义效果」挂到球/我。自由变量用 $x。", 12, Color(0.55, 0.95, 0.9), true))
	var eh := HBoxContainer.new()
	eh.add_theme_constant_override("separation", 8)
	_mm_canvas.add_child(eh)
	eh.add_child(_btn("＋ 新建效果", _add_effect, 100, 32, 13))
	var effects: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
	if effects.is_empty():
		eh.add_child(_label("还没有自定义效果：点「＋ 新建效果」，例如建一个「缠绕」：每帧让球减速并拉向自己；再到扣球出球事件里挂上它 + 跟随连线。", 11, Color(0.65, 0.78, 0.82), true))
	for fx in effects:
		if fx is Dictionary:
			_mm_canvas.add_child(_build_effect_panel(fx))
	for h in scripts:
		if h is Dictionary:
			_mm_canvas.add_child(_build_hat(h))


func _build_hat(hat: Dictionary, _hi: int = 0) -> Control:
	var hid := str(hat.get("id", ""))
	var block := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.22, 0.17, 0.08, 0.97)
	sb.border_color = Color(0.95, 0.72, 0.3, 0.8)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	block.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	block.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	h.add_child(_label("事件", 13, Color(1, 0.9, 0.65)))
	var opt := OptionButton.new()
	opt.focus_mode = Control.FOCUS_NONE
	opt.add_theme_font_size_override("font_size", 14)
	for t in EVENT_TEXT:
		opt.add_item(t)
	opt.selected = max(0, EVENT_KEYS.find(str(hat.get("event", "skill"))))
	opt.item_selected.connect(_on_hat_event_changed.bind(hid))
	h.add_child(opt)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	h.add_child(_btn("当前事件", _set_active_hat.bind(hid), 86, 30, 13))
	var scripts: Array = _project.get("scripts", [])
	if scripts.size() > 1:
		h.add_child(_btn("删事件", _delete_hat.bind(hid), 60, 30, 13))
	var root_ref := {"hat": hid, "path": []}
	var ds := DropStack.new()
	ds.owner_ref = self
	ds.stack_ref = root_ref
	ds.mouse_filter = Control.MOUSE_FILTER_STOP
	ds.add_theme_constant_override("separation", 4)
	_mm_stack_controls[_stack_key(root_ref)] = ds
	var stmts: Array = hat.get("blocks", [])
	for st in stmts:
		if st is Dictionary:
			ds.add_child(_build_stmt(st, root_ref))
	ds.add_child(_drop_hint("拖积木到这里（可继续添加）"))
	v.add_child(ds)
	return block


func _drop_hint(text: String = "把积木拖到这里（或点左侧积木添加）") -> Label:
	var l := _label(text, 12, Color(0.55, 0.62, 0.72))
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _c_body(stack_ref: Dictionary, stmts: Array, hint_text: String = "拖积木到这里（可嵌套）") -> Control:
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 22)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ds := DropStack.new()
	ds.owner_ref = self
	ds.stack_ref = stack_ref
	ds.mouse_filter = Control.MOUSE_FILTER_STOP
	ds.add_theme_constant_override("separation", 4)
	_mm_stack_controls[_stack_key(stack_ref)] = ds
	for st in stmts:
		if st is Dictionary:
			ds.add_child(_build_stmt(st, stack_ref))
	var hint_l := _label(hint_text if stmts.is_empty() else "拖积木到这里（可继续添加）", 12, Color(0.55, 0.62, 0.72))
	hint_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ds.add_child(hint_l)
	m.add_child(ds)
	return m


func _drag_handle(payload: Dictionary) -> DragHandle:
	var h := DragHandle.new()
	h.text = "⠿"
	h.payload = payload
	h.mouse_filter = Control.MOUSE_FILTER_STOP
	h.mouse_default_cursor_shape = Control.CURSOR_DRAG
	h.tooltip_text = "拖我移动（可拖进 C 形块里）"
	h.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
	h.add_theme_font_size_override("font_size", 16)
	h.custom_minimum_size = Vector2(20, 28)
	h.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return h


func _del_btn(ref: Dictionary) -> Button:
	var b := _btn("×", _delete_stmt.bind(ref), 30, 28, 14)
	b.tooltip_text = "删除这块积木"
	return b


func _build_cond_slot(ref: Dictionary, st: Dictionary) -> CondSlot:
	var cs := CondSlot.new()
	cs.owner_ref = self
	cs.cond_ref = ref
	cs.text = _cond_label(str(st.get("cond", "always")), int(st.get("c1", 0))) + " ▾"
	cs.tooltip_text = "点我改条件；也可把左侧绿色条件块拖到这里"
	cs.custom_minimum_size = Vector2(130, 30)
	cs.add_theme_font_size_override("font_size", 13)
	_chip_style(cs, Color(0.25, 0.72, 0.42))
	cs.pressed.connect(_open_cond_picker.bind(ref))
	return cs


func _num_edit(value: int, ref: Dictionary, field: String, w: float = 78.0) -> LineEdit:
	var le := _line(str(value), "")
	le.custom_minimum_size = Vector2(w, 30)
	le.add_theme_font_size_override("font_size", 13)
	le.text_changed.connect(_on_stmt_num_changed.bind(ref, field))
	return le


func _child_ref(ref: Dictionary, branch: String) -> Dictionary:
	var np: Array = (ref.get("path", []) as Array).duplicate() if ref.get("path", []) is Array else []
	np.append(str(ref.get("id", "")))
	np.append(branch)
	return {"scope": str(ref.get("scope", "")), "hat": str(ref.get("hat", "")), "eid": str(ref.get("eid", "")), "phase": str(ref.get("phase", "")), "path": np}


func _expr_edit(value: String, ref: Dictionary, field: String, w: float = 110.0, ph: String = "表达式") -> LineEdit:
	var le := _line(value, ph)
	le.custom_minimum_size = Vector2(w, 30)
	le.add_theme_font_size_override("font_size", 12)
	le.text_changed.connect(_on_stmt_text_changed.bind(ref, field))
	return le


func _build_stmt(st: Dictionary, stack_ref: Dictionary) -> Control:
	var ref := {"scope": str(stack_ref.get("scope", "")), "hat": str(stack_ref.get("hat", "")), "eid": str(stack_ref.get("eid", "")), "phase": str(stack_ref.get("phase", "")), "path": (stack_ref.get("path", []) as Array).duplicate() if stack_ref.get("path", []) is Array else [], "id": str(st.get("id", ""))}
	var t := str(st.get("type", "effect"))
	var col := Color(0.3, 0.5, 0.75)
	if t in ["if", "repeat", "repeat_until", "wait", "if_expr"]:
		col = Color(0.55, 0.42, 0.82)
	elif t in ["set_prop", "force", "var_set", "var_add", "attach_fx"]:
		col = Color(0.2, 0.65, 0.62)
	elif t == "effect":
		col = _effect_color(str(st.get("action", "")))
	var panel := DropRow.new()
	panel.owner_ref = self
	panel.stack_ref = stack_ref
	panel.stack_control = _mm_stack_controls.get(_stack_key(stack_ref))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(col.r * 0.22, col.g * 0.22, col.b * 0.24, 0.97)
	sb.border_color = Color(col.r, col.g, col.b, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(7)
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(h)
	var drag_label := "积木"
	match t:
		"if": drag_label = "如果 … 那么 … 否则"
		"if_expr": drag_label = "如果 <表达式> 那么 … 否则"
		"repeat": drag_label = "重复 N 次"
		"repeat_until": drag_label = "重复直到 <条件>"
		"wait": drag_label = "等待"
		"set_prop": drag_label = "设置属性"
		"force": drag_label = "施加力"
		"var_set": drag_label = "设置变量"
		"var_add": drag_label = "变量增加"
		"attach_fx": drag_label = "挂载自定义效果"
		"effect": drag_label = str(EFFECT_SPEC.get(str(st.get("action", "")), {}).get("text", "效果"))
	h.add_child(_drag_handle({"kind": "stmt_move", "id": ref["id"], "label": drag_label, "color": col}))
	match t:
		"if":
			h.add_child(_label("如果", 14, Color(0.92, 0.96, 1.0)))
			h.add_child(_build_cond_slot(ref, st))
			h.add_child(_label("那么", 14, Color(0.92, 0.96, 1.0)))
			var sp := Control.new()
			sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp)
			h.add_child(_del_btn(ref))
			v.add_child(_c_body(_child_ref(ref, "then"), st.get("then", [])))
			var el := _label("否则", 13, Color(0.85, 0.8, 0.95))
			el.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(el)
			v.add_child(_c_body(_child_ref(ref, "else"), st.get("else", []), "拖积木到这里（否则）"))
		"if_expr":
			h.add_child(_label("如果", 14, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "true")), ref, "expr", 210.0, "布尔表达式，如 ball.velocity.length() > 800"))
			h.add_child(_label("那么", 14, Color(0.92, 0.96, 1.0)))
			var sp_e := Control.new()
			sp_e.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp_e)
			h.add_child(_del_btn(ref))
			v.add_child(_c_body(_child_ref(ref, "then"), st.get("then", [])))
			var el2 := _label("否则", 13, Color(0.85, 0.8, 0.95))
			el2.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(el2)
			v.add_child(_c_body(_child_ref(ref, "else"), st.get("else", []), "拖积木到这里（否则）"))
		"repeat":
			h.add_child(_label("重复", 14, Color(0.92, 0.96, 1.0)))
			h.add_child(_num_edit(int(st.get("times", 3)), ref, "times", 58.0))
			h.add_child(_label("次", 14, Color(0.92, 0.96, 1.0)))
			var sp2 := Control.new()
			sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp2)
			h.add_child(_del_btn(ref))
			v.add_child(_c_body(_child_ref(ref, "body"), st.get("body", [])))
		"repeat_until":
			h.add_child(_label("重复直到", 14, Color(0.92, 0.96, 1.0)))
			h.add_child(_build_cond_slot(ref, st))
			var sp3 := Control.new()
			sp3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp3)
			h.add_child(_del_btn(ref))
			v.add_child(_c_body(_child_ref(ref, "body"), st.get("body", [])))
		"wait":
			h.add_child(_label("等待", 14, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "1")), ref, "expr", 80.0, "秒数/表达式"))
			h.add_child(_label("秒", 14, Color(0.92, 0.96, 1.0)))
			var sp4 := Control.new()
			sp4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp4)
			h.add_child(_del_btn(ref))
		"set_prop":
			h.add_child(_label("设置", 14, Color(0.95, 0.97, 1.0)))
			var po := OptionButton.new()
			po.focus_mode = Control.FOCUS_NONE
			po.add_theme_font_size_override("font_size", 13)
			for pt in PROP_TEXT:
				po.add_item(str(pt))
			po.selected = max(0, PROP_KEYS.find(str(st.get("opt", "ball_vel_x"))))
			po.item_selected.connect(_on_stmt_opt_changed.bind(ref, PROP_KEYS, "opt"))
			h.add_child(po)
			h.add_child(_label("=", 14, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "0.0")), ref, "expr", 170.0, "表达式"))
			var sp5 := Control.new()
			sp5.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp5)
			h.add_child(_del_btn(ref))
		"force":
			h.add_child(_label("施加力到", 13, Color(0.95, 0.97, 1.0)))
			var fo := OptionButton.new()
			fo.focus_mode = Control.FOCUS_NONE
			fo.add_theme_font_size_override("font_size", 13)
			for ft in FORCE_TARGET_TEXT:
				fo.add_item(str(ft))
			fo.selected = max(0, FORCE_TARGET_KEYS.find(str(st.get("opt", "ball"))))
			fo.item_selected.connect(_on_stmt_opt_changed.bind(ref, FORCE_TARGET_KEYS, "opt"))
			h.add_child(fo)
			h.add_child(_label("方向", 12, Color(0.85, 0.9, 0.98)))
			h.add_child(_expr_edit(str(st.get("expr", "ball.global_position.direction_to(player.global_position)")), ref, "expr", 120.0, "Vector2 表达式"))
			h.add_child(_label("力度", 12, Color(0.85, 0.9, 0.98)))
			h.add_child(_expr_edit(str(st.get("expr2", "1000000")), ref, "expr2", 64.0, "力度"))
			h.add_child(_label("时间", 12, Color(0.85, 0.9, 0.98)))
			h.add_child(_expr_edit(str(st.get("expr3", "1")), ref, "expr3", 38.0, "秒"))
			h.add_child(_del_btn(ref))
		"var_set", "var_add":
			h.add_child(_label("变量", 14, Color(0.95, 0.97, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "x")), ref, "opt", 64.0, "名字"))
			h.add_child(_label("设为" if t == "var_set" else "增加", 13, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "0")), ref, "expr", 110.0, "表达式"))
			var sp6 := Control.new()
			sp6.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp6)
			h.add_child(_del_btn(ref))
		"attach_fx":
			h.add_child(_label("挂载效果", 14, Color(0.95, 0.97, 1.0)))
			var effects: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
			var eids: Array = []
			var eo := OptionButton.new()
			eo.focus_mode = Control.FOCUS_NONE
			eo.add_theme_font_size_override("font_size", 13)
			for fx in effects:
				if fx is Dictionary:
					eids.append(str(fx.get("id", "")))
					eo.add_item(str(fx.get("name", "效果")))
			if eids.is_empty():
				eo.add_item("（先在上方新建效果）")
				eids.append("")
			elif not eids.has(str(st.get("opt", ""))):
				# 修复：从积木库添加时 opt 为空，但下拉默认显示了第一个效果；同步写回，避免校验说“没选中效果”
				st["opt"] = eids[0]
			eo.selected = max(0, eids.find(str(st.get("opt", ""))))
			eo.item_selected.connect(_on_stmt_opt_changed.bind(ref, eids, "opt"))
			h.add_child(eo)
			h.add_child(_label("到", 13, Color(0.92, 0.96, 1.0)))
			var to := OptionButton.new()
			to.focus_mode = Control.FOCUS_NONE
			to.add_theme_font_size_override("font_size", 13)
			to.add_item("球")
			to.add_item("我")
			to.selected = 1 if str(st.get("target", "ball")) == "player" else 0
			to.item_selected.connect(_on_stmt_opt_changed.bind(ref, ["ball", "player"], "target"))
			h.add_child(to)
			h.add_child(_label("持续", 13, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "3")), ref, "expr", 48.0, "秒"))
			h.add_child(_label("秒", 13, Color(0.92, 0.96, 1.0)))
			h.add_child(_del_btn(ref))
		_:
			var act := str(st.get("action", "set_score"))
			var spec: Dictionary = EFFECT_SPEC.get(act, {"text": act})
			h.add_child(_label(str(spec.get("text", act)), 14, Color(0.95, 0.97, 1.0)))
			if spec.has("a1"):
				h.add_child(_label(str(spec.get("a1_label", "值")), 12, Color(0.8, 0.86, 0.95)))
				h.add_child(_num_edit(int(st.get("a1", spec.get("a1", 0))), ref, "a1", 74.0))
			if spec.has("a2"):
				h.add_child(_label(str(spec.get("a2_label", "值2")), 12, Color(0.8, 0.86, 0.95)))
				h.add_child(_num_edit(int(st.get("a2", spec.get("a2", 0))), ref, "a2", 64.0))
			if spec.has("opt"):
				var opt := OptionButton.new()
				opt.focus_mode = Control.FOCUS_NONE
				opt.add_theme_font_size_override("font_size", 13)
				var opts: Array = spec["opt"]
				for o in opts:
					opt.add_item(str(o))
				opt.selected = max(0, opts.find(str(st.get("opt", opts[0]))))
				opt.item_selected.connect(_on_effect_opt_changed.bind(ref, opts))
				h.add_child(opt)
			var sp7 := Control.new()
			sp7.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(sp7)
			h.add_child(_del_btn(ref))
	return panel


func _on_stmt_text_changed(txt: String, ref: Dictionary, field: String) -> void:
	var st := _get_stmt_by_ref(ref)
	if st.is_empty():
		return
	st[field] = txt


func _on_stmt_opt_changed(sel: int, ref: Dictionary, keys: Array, field: String) -> void:
	var st := _get_stmt_by_ref(ref)
	if st.is_empty():
		return
	if sel >= 0 and sel < keys.size():
		st[field] = str(keys[sel])


func _on_effect_text_changed(txt: String, eid: String, field: String) -> void:
	var fx := _find_effect(eid)
	if fx.is_empty():
		return
	fx[field] = txt


func _add_effect() -> void:
	var effects: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
	if not _project.has("effects") or not (_project.get("effects", []) is Array):
		_project["effects"] = effects
	var n := effects.size() + 1
	var fx := {"id": _next_mm_id("fx"), "name": "新效果%d" % n, "duration": "3", "on_create": [], "on_frame": [], "on_end": []}
	effects.append(fx)
	_project["effects"] = effects
	_mm_active_stack = {"scope": "effect", "eid": str(fx["id"]), "phase": "on_frame", "path": []}
	_save_project()
	_refresh_workspace()
	_set_status("已新建自定义效果「%s」：在「每帧」里拖原语积木；再到事件里用「挂载自定义效果」挂上" % fx["name"], Color(0.6, 1.0, 0.85))


func _delete_effect(eid: String) -> void:
	var effects: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
	for i in range(effects.size()):
		if effects[i] is Dictionary and str(effects[i].get("id", "")) == eid:
			effects.remove_at(i)
			break
	_project["effects"] = effects
	if _mm_active_stack is Dictionary and str(_mm_active_stack.get("eid", "")) == eid:
		_mm_active_stack = {"scope": "hat", "hat": _mm_active_hat, "path": []}
	_save_project()
	_refresh_workspace()


func _set_active_effect_stack(eid: String, phase: String = "on_frame") -> void:
	_mm_active_stack = {"scope": "effect", "eid": eid, "phase": phase, "path": []}
	_refresh_workspace()


func _build_effect_panel(efx: Dictionary) -> Control:
	var eid := str(efx.get("id", ""))
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.16, 0.18, 0.97)
	sb.border_color = Color(0.35, 0.85, 0.8, 0.8)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	v.add_child(h)
	h.add_child(_label("自定义效果", 13, Color(0.6, 1.0, 0.9)))
	var ne := _line(str(efx.get("name", "效果")), "效果名")
	ne.custom_minimum_size = Vector2(110, 30)
	ne.add_theme_font_size_override("font_size", 13)
	ne.text_changed.connect(_on_effect_text_changed.bind(eid, "name"))
	h.add_child(ne)
	h.add_child(_label("持续", 12, Color(0.85, 0.95, 0.95)))
	var de := _line(str(efx.get("duration", "3")), "秒")
	de.custom_minimum_size = Vector2(48, 30)
	de.add_theme_font_size_override("font_size", 13)
	de.text_changed.connect(_on_effect_text_changed.bind(eid, "duration"))
	h.add_child(de)
	h.add_child(_label("秒", 12, Color(0.85, 0.95, 0.95)))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	h.add_child(_btn("设为当前", _set_active_effect_stack.bind(eid, "on_frame"), 78, 28, 12))
	h.add_child(_btn("删除效果", _delete_effect.bind(eid), 78, 28, 12))
	v.add_child(_label("原语层新效果：挂在球/我上，持续 N 秒；可用 ball/player/own/other/target/delta 和 $变量；这里只放原语积木（设置属性/施加力/变量/如果表达式/重复/等待），预设效果请放事件帽子。", 11, Color(0.68, 0.85, 0.85), true))
	var phases := [["on_create", "当创建"], ["on_frame", "每帧"], ["on_end", "结束时"]]
	for ph in phases:
		var pl := _label(str(ph[1]), 12, Color(0.75, 0.98, 0.9))
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(pl)
		v.add_child(_c_body({"scope": "effect", "eid": eid, "phase": str(ph[0]), "path": []}, efx.get(ph[0], []), "拖原语积木到这里（%s）" % str(ph[1])))
	return panel


func _palette_click(payload: Dictionary) -> void:
	var kind := str(payload.get("kind", ""))
	var scripts: Array = _project.get("scripts", [])
	if scripts.is_empty():
		return
	if kind == "hat_new":
		var ev := str(payload.get("event", "skill"))
		for h in scripts:
			if str(h.get("event", "")) == ev:
				_mm_active_hat = str(h.get("id", ""))
				_mm_active_stack = {"hat": _mm_active_hat, "path": []}
				_refresh_workspace()
				_set_status("这个事件已经有帽子了：点它可设当前事件", Color(0.8, 0.9, 1.0))
				return
		var nh := {"id": _next_mm_id("h"), "event": ev, "blocks": []}
		scripts.append(nh)
		_mm_active_hat = str(nh["id"])
		_mm_active_stack = {"hat": _mm_active_hat, "path": []}
		_refresh_workspace()
		_save_project()
		_set_status("已加事件帽子：" + str(EVENT_TEXT[max(0, EVENT_KEYS.find(ev))]))
		return
	if kind == "cond_new":
		_set_status("条件块要拖到「如果 / 重复直到」的绿色槽里；点槽也能改", Color(0.8, 0.9, 1.0))
		return
	if kind == "stmt_new":
		var target: Dictionary = _mm_active_stack.duplicate(true)
		if str(target.get("scope", "")) == "effect":
			if _find_effect(str(target.get("eid", ""))).is_empty():
				target = {"scope": "hat", "hat": _mm_active_hat, "path": []}
		elif _find_hat(scripts, str(target.get("hat", ""))).is_empty():
			target = {"scope": "hat", "hat": _mm_active_hat, "path": []}
		var st: Dictionary = payload.get("stmt", {}).duplicate(true)
		if str(st.get("type", "")) == "attach_fx" and str(st.get("opt", "")).is_empty():
			var effs: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
			if not effs.is_empty() and effs[0] is Dictionary:
				st["opt"] = str(effs[0].get("id", ""))
		_assign_mm_ids(st)
		_stack_list_for(scripts, target).append(st)
		_mm_active_stack = target
		_refresh_workspace()
		_save_project()
		return


func _can_drop_stack(stack_ref: Dictionary, data: Dictionary) -> bool:
	var kind := str(data.get("kind", ""))
	if kind == "stmt_new":
		return true
	if kind == "stmt_move":
		var sid := str(data.get("id", ""))
		if sid.is_empty():
			return false
		if _stack_ids_chain(stack_ref).has(sid):
			return false
		return true
	return false


func _stack_key(ref: Dictionary) -> String:
	return JSON.stringify({"s": str(ref.get("scope", "")), "h": str(ref.get("hat", "")), "e": str(ref.get("eid", "")), "p": str(ref.get("phase", "")), "path": ref.get("path", [])})


func _clear_drop_hover() -> void:
	if _mm_drop_line != null and is_instance_valid(_mm_drop_line):
		var par := _mm_drop_line.get_parent()
		if par != null:
			par.remove_child(_mm_drop_line)
		_mm_drop_line.queue_free()
	_mm_drop_line = null
	if _mm_hover_stack != null and is_instance_valid(_mm_hover_stack):
		_mm_hover_stack.self_modulate = Color(1, 1, 1, 1)
	_mm_hover_stack = null


func _set_drop_hover(stack_control: Control, at_pos: Vector2) -> void:
	if stack_control == null or not is_instance_valid(stack_control):
		return
	if _mm_hover_stack != stack_control:
		_clear_drop_hover()
		_mm_hover_stack = stack_control
		stack_control.self_modulate = Color(0.72, 0.9, 1.15, 1.0)
	var rows: Array = []
	for c in stack_control.get_children():
		if c is Control and not (c is Label) and c.name != "MMDropLine":
			rows.append(c)
	var idx := rows.size()
	for i in range(rows.size()):
		var c2: Control = rows[i]
		if at_pos.y < c2.position.y + c2.size.y * 0.5:
			idx = i
			break
	if _mm_drop_line != null and is_instance_valid(_mm_drop_line) and _mm_drop_line.get_parent() == stack_control:
		var old_i := _mm_drop_line.get_index()
		var target_i := stack_control.get_child_count() - 1
		if idx < rows.size():
			target_i = rows[idx].get_index()
		if old_i != target_i:
			stack_control.move_child(_mm_drop_line, target_i)
		return
	if _mm_drop_line != null and is_instance_valid(_mm_drop_line):
		_clear_drop_hover()
		_mm_hover_stack = stack_control
		stack_control.self_modulate = Color(0.72, 0.9, 1.15, 1.0)
	var line := ColorRect.new()
	line.name = "MMDropLine"
	line.color = Color(0.55, 0.95, 1.0, 0.95)
	line.custom_minimum_size = Vector2(0, 4)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack_control.add_child(line)
	if idx < rows.size():
		stack_control.move_child(line, rows[idx].get_index())
	_mm_drop_line = line


func _drop_stack(stack_ref: Dictionary, at_pos: Vector2, data: Dictionary, stack_control: Control, forced_idx: int = -1) -> void:
	var scripts: Array = _project.get("scripts", [])
	var kind := str(data.get("kind", ""))
	var target_list := _stack_list_for(scripts, stack_ref)
	if target_list.is_empty() and _find_hat(scripts, str(stack_ref.get("hat", ""))).is_empty():
		return
	var idx := forced_idx
	if idx < 0:
		idx = target_list.size()
	if forced_idx < 0 and stack_control != null and is_instance_valid(stack_control):
		var rows: Array = []
		for c in stack_control.get_children():
			if c is Control and not (c is Label) and c.name != "MMDropLine":
				rows.append(c)
		for i in range(rows.size()):
			var c: Control = rows[i]
			if at_pos.y < c.position.y + c.size.y * 0.5:
				idx = i
				break
	var stmt: Dictionary = {}
	if kind == "stmt_new":
		stmt = data.get("stmt", {}).duplicate(true)
		_assign_mm_ids(stmt)
	elif kind == "stmt_move":
		var sid := str(data.get("id", ""))
		if _stack_ids_chain(stack_ref).has(sid):
			return
		stmt = _remove_stmt_everywhere(sid)
		if stmt.is_empty():
			return
	else:
		return
	target_list = _stack_list_for(scripts, stack_ref)
	idx = clampi(idx, 0, target_list.size())
	target_list.insert(idx, stmt)
	_mm_active_stack = stack_ref.duplicate(true)
	_mm_active_hat = str(stack_ref.get("hat", _mm_active_hat))
	_refresh_workspace()
	_save_project()


func _set_active_hat(hid: String) -> void:
	_mm_active_hat = hid
	_mm_active_stack = {"hat": hid, "path": []}
	_refresh_workspace()


func _on_hat_event_changed(sel: int, hid: String) -> void:
	var scripts: Array = _project.get("scripts", [])
	var ev: String = EVENT_KEYS[clampi(sel, 0, EVENT_KEYS.size() - 1)]
	for h in scripts:
		if str(h.get("event", "")) == ev and str(h.get("id", "")) != hid:
			_set_status("事件重复：已有另一个「%s」帽子，改回原事件" % str(EVENT_TEXT[sel]), Color(1, 0.7, 0.5))
			_refresh_workspace()
			return
	var hat := _find_hat(scripts, hid)
	if not hat.is_empty():
		hat["event"] = ev
		_save_project()
		_refresh_workspace()


func _delete_hat(hid: String) -> void:
	var scripts: Array = _project.get("scripts", [])
	if scripts.size() <= 1:
		return
	for i in range(scripts.size()):
		if str(scripts[i].get("id", "")) == hid:
			scripts.remove_at(i)
			break
	if _mm_active_hat == hid:
		_mm_active_hat = str(scripts[0].get("id", ""))
		_mm_active_stack = {"hat": _mm_active_hat, "path": []}
	_save_project()
	_refresh_workspace()


func _delete_stmt(ref: Dictionary) -> void:
	_remove_stmt_everywhere(str(ref.get("id", "")))
	_save_project()
	_refresh_workspace()


func _on_stmt_num_changed(txt: String, ref: Dictionary, field: String) -> void:
	var st := _get_stmt_by_ref(ref)
	if st.is_empty():
		return
	var s := txt.strip_edges()
	if s.is_valid_int():
		st[field] = int(s)


func _on_effect_opt_changed(sel: int, ref: Dictionary, opts: Array) -> void:
	var st := _get_stmt_by_ref(ref)
	if st.is_empty():
		return
	if sel >= 0 and sel < opts.size():
		st["opt"] = str(opts[sel])


func _set_cond(ref: Dictionary, cond: String, c1: int) -> void:
	var st := _get_stmt_by_ref(ref)
	if st.is_empty():
		return
	st["cond"] = cond if COND_KEYS.has(cond) else "always"
	st["c1"] = c1
	_save_project()
	_refresh_workspace()


func _open_cond_picker(ref: Dictionary) -> void:
	var st := _get_stmt_by_ref(ref)
	if st.is_empty():
		return
	_ensure_modal()
	_modal_kind = "cond"
	var v := _modal_content()
	v.add_child(_label("选条件（绿色积木）", 22))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	var opt := OptionButton.new()
	opt.focus_mode = Control.FOCUS_NONE
	opt.add_theme_font_size_override("font_size", 16)
	for t in COND_TEXT:
		opt.add_item(t)
	opt.selected = max(0, COND_KEYS.find(str(st.get("cond", "always"))))
	row.add_child(opt)
	var c1 := _line(str(int(st.get("c1", 0))), "N")
	c1.custom_minimum_size = Vector2(90, 36)
	row.add_child(c1)
	var cur_cond: String = str(st.get("cond", "always"))
	c1.editable = COND_NEEDS.has(cur_cond)
	opt.item_selected.connect(func(sel: int) -> void:
		var ck: String = COND_KEYS[clampi(sel, 0, COND_KEYS.size() - 1)]
		c1.editable = COND_NEEDS.has(ck)
		c1.text = str(int(COND_DEFAULT.get(ck, 0)))
	)
	row.add_child(_label("← 条件填 N 的才需要填右边", 13, Color(0.7, 0.78, 0.9)))
	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 8)
	v.add_child(btns)
	btns.add_child(_btn("确定", func() -> void:
		var ck2: String = COND_KEYS[clampi(opt.selected, 0, COND_KEYS.size() - 1)]
		var s := c1.text.strip_edges()
		var cv := int(s) if s.is_valid_int() else int(COND_DEFAULT.get(ck2, 0))
		_close_modal()
		_set_cond(ref, ck2, cv)
	, 90, 40))
	btns.add_child(_btn("取消", _close_modal, 90, 40))


func _refresh_workspace() -> void:
	if _mm_canvas == null or not is_instance_valid(_mm_canvas):
		return
	var sv := _mm_blocks_scroll.scroll_vertical if _mm_blocks_scroll != null and is_instance_valid(_mm_blocks_scroll) else 0
	_populate_canvas()
	if is_instance_valid(_script_edit) and not bool(_project.get("advanced", false)):
		_script_edit.text = _generate_action_script(_project)
	_restore_ws_scroll(sv)


func _restore_ws_scroll(sv: int) -> void:
	await get_tree().process_frame
	if _mm_blocks_scroll != null and is_instance_valid(_mm_blocks_scroll):
		_mm_blocks_scroll.scroll_vertical = sv


func _show_blocks_help() -> void:
	_ensure_modal()
	_modal_kind = "blocks"
	var v := _modal_content()
	v.add_child(_label("积木库 / 可用代码说明", 23))
	var lines: Array[String] = []
	lines.append("【玩法】左边积木库 → 拖到右边画布（点一下 = 加到当前事件末尾）；拖 ⠿ 移动；C 形块（如果/重复/直到）的嘴巴里能再塞积木；× 删除；绿色条件块拖动/点击可换条件。")
	lines.append("")
	lines.append("【事件帽子（每个事件一个函数）】")
	for i in range(EVENT_KEYS.size()):
		lines.append("• %s —— %s" % [str(EVENT_TEXT[i]), str(EVENT_HELP.get(EVENT_KEYS[i], ""))])
	lines.append("")
	lines.append("【控制】如果…那么…否则（if/else）；重复 N 次（for）；重复直到 条件（while + 保护上限）；等待 N 秒（await）。")
	lines.append("")
	lines.append("【条件（绿色块，拖到槽里）】")
	for i in range(COND_KEYS.size()):
		lines.append("• %s" % str(COND_TEXT[i]))
	lines.append("")
	lines.append("【技能效果 / 动作（对应游戏原生机制，不是普通按键）】")
	for key in EFFECT_ORDER:
		var sp: Dictionary = EFFECT_SPEC[key]
		lines.append("• [%s] %s" % [str(sp.get("cat", "")), str(sp.get("text", key))])
	lines.append("")
	lines.append("【对应原版机制】")
	lines.append("• 冰冻 / 冲击波 / 狂暴 Buff：重写 player_atk_add_force，IceBuff/ShockwaveBuff/ViolenceBuff.new(ball, player.color[, final_spike_force])，对应原版 冰/冲击波/狂暴。")
	lines.append("• 拉球/钩爪：ball.atker=player + ball.add_force(方向, 力度, 时间) + LineEffect，对应原版 钩爪/追击。")
	lines.append("• 拉自己向球：循环 player.add_force 朝球 + 等待，对应原版 追击。")
	lines.append("• 定向发射：ball.force_arr.clear() + ball.velocity=direction*speed + 临时清 G/resistance，对应原版 射手。")
	lines.append("• 冲刺到落点 / 冲向球：dash_target_ball()/dash_ball()，对应原版 自由人/钩爪。")
	lines.append("• 吃球/吸球：球减速并被吸向自己（简化），对应原版 吃豆人。")
	lines.append("• 造墙：网前生成竖墙（静态碰撞体+光柱），对应原版 建造者（独立简化实现）。")
	lines.append("• 时间停止：冻结其他球员与球 N 秒的通用效果（简化冻结），目前不作为模板，也不绑定任何玩家模组。")
	lines.append("• 技能冷却 / 音效 / 连线 / 规则示例：对应原版冷却条、SoundManager、LineEffect；规则示例不是原版角色。")
	lines.append("")
	lines.append("【模板来源】模板只来自游戏原版非标准角色（建造者/钩爪/吃豆人/自由人/追击/冰/冲击波/狂暴/射手）+ 空球员 + 规则示例；不使用玩家自制 mod 当模板。")
	lines.append("• 高级脚本里可用：player、own、other、ball、LevelManager、own.score、other.score、own.map.singal_target_score、player.move_dir、atk_rpc、dig_rpc、player.add_force 等。")
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 330)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var lbl := _label("\n".join(lines), 13, Color(0.9, 0.93, 1.0), true)
	lbl.custom_minimum_size = Vector2(690, 0)
	sc.add_child(lbl)
	v.add_child(sc)
	var row := HBoxContainer.new()
	v.add_child(row)
	var sp2 := Control.new()
	sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp2)
	row.add_child(_btn("知道了", _close_modal, 100, 38))


func _on_advanced_toggled(on: bool) -> void:
	_project["advanced"] = on
	if on:
		if str(_script_edit.text).strip_edges().is_empty() or str(_project.get("script", "")).strip_edges().is_empty():
			_script_edit.text = _generate_action_script(_project)
		_script_edit.editable = true
	else:
		_script_edit.editable = false
		_script_edit.text = _generate_action_script(_project)


# ============================ 模板 ============================

func _template_defs() -> Array:
	var out: Array = []
	out.append({"id": "empty", "name": "空球员", "desc": "什么都不带，自己搭积木", "mod_id": "MyPlayer", "cost": 1, "color": "#ffffff", "outline": "#000000", "scripts": [{"event": "skill", "blocks": []}]})
	out.append({"id": "rule", "name": "规则示例：直接过关（非原版角色）", "desc": "规则/作弊示例：仅闯关己方分数=25；对手≥23 时己方=对手+2；cost=-1", "mod_id": "RuleExample", "cost": -1, "color": "#ffd15c", "outline": "#5a3300", "scripts": [{"event": "skill", "blocks": [{"type": "if", "cond": "stage", "c1": 0, "then": [{"type": "effect", "action": "set_score", "a1": 25}], "else": []}, {"type": "if", "cond": "opp_score_ge", "c1": 23, "then": [{"type": "effect", "action": "set_score_opp_plus", "a1": 2}], "else": []}]}]})
	out.append({"id": "builder", "name": "建造者：造墙", "desc": "按 Skill：网前生成竖墙（静态碰撞体+光柱），持续 3 秒；对应原版 建造者（独立简化实现）", "mod_id": "MyBuilder", "cost": 5, "color": "#ffbe82", "outline": "#4a2a10", "scripts": [{"event": "skill", "blocks": [{"type": "effect", "action": "sound", "opt": "builder"}, {"type": "effect", "action": "build_wall", "a1": 3}]}]})
	out.append({"id": "claw", "name": "钩爪：拉球", "desc": "按 Skill：非发球时播放钩爪音效、连线、把球拉向自己；对应原版 钩爪", "mod_id": "MyClaw", "cost": 5, "color": "#ffb37a", "outline": "#4a2a10", "scripts": [{"event": "skill", "blocks": [{"type": "if", "cond": "ball_not_service", "c1": 0, "then": [{"type": "effect", "action": "sound", "opt": "claw"}, {"type": "effect", "action": "line"}, {"type": "effect", "action": "pull_ball", "a1": 1000000, "a2": 1}], "else": []}]}]})
	out.append({"id": "eater", "name": "吃豆人：吃球/吸球", "desc": "按 Skill：球不是发球且离我 <250 时，吃住/吸住球 2 秒（球减速并被吸向自己）；对应原版 吃豆人（简化）", "mod_id": "MyEater", "cost": 4, "color": "#ffd166", "outline": "#4a3510", "scripts": [{"event": "skill", "blocks": [{"type": "if", "cond": "ball_not_service", "c1": 0, "then": [{"type": "if", "cond": "ball_dist_lt", "c1": 250, "then": [{"type": "effect", "action": "sound", "opt": "eater"}, {"type": "effect", "action": "eat_ball", "a1": 2}], "else": []}], "else": []}]}]})
	out.append({"id": "freeman", "name": "自由人：冲落点", "desc": "按 Skill：直接冲向球的落点；对应原版 自由人", "mod_id": "MyFreeMan", "cost": 2, "color": "#9fe6c1", "outline": "#1c3f33", "scripts": [{"event": "skill", "blocks": [{"type": "effect", "action": "dash_target"}]}]})
	out.append({"id": "hunter", "name": "追击：拉自己向球", "desc": "按 Skill：非发球时连线、循环把自己拉向球；对应原版 追击", "mod_id": "MyHunter", "cost": 5, "color": "#c9b3ff", "outline": "#33234f", "scripts": [{"event": "skill", "blocks": [{"type": "if", "cond": "ball_not_service", "c1": 0, "then": [{"type": "effect", "action": "sound", "opt": "hunter"}, {"type": "effect", "action": "line"}, {"type": "effect", "action": "pull_self", "a1": 4000000, "a2": 80}], "else": []}]}]})
	out.append({"id": "ice", "name": "冰：攻击附加冰冻", "desc": "当我的扣球出球时给球附加 IceBuff（冰冻）；对应原版 冰", "mod_id": "MyIce", "cost": 4, "color": "#aee8ff", "outline": "#1b4b5e", "scripts": [{"event": "atk", "blocks": [{"type": "effect", "action": "buff_ice", "a1": 0}]}]})
	out.append({"id": "shockwave", "name": "冲击波：攻击附加冲击波", "desc": "当我的扣球出球时给球附加 ShockwaveBuff；对应原版 冲击波", "mod_id": "MyShockwave", "cost": 5, "color": "#b7c4ff", "outline": "#252c5a", "scripts": [{"event": "atk", "blocks": [{"type": "effect", "action": "buff_shockwave", "a1": 0}]}]})
	out.append({"id": "violence", "name": "狂暴：攻击附加狂暴", "desc": "当我的扣球出球时给球附加 ViolenceBuff（按最终扣球力）；对应原版 狂暴", "mod_id": "MyViolence", "cost": 4, "color": "#ff9f8f", "outline": "#5a1f1a", "scripts": [{"event": "atk", "blocks": [{"type": "effect", "action": "buff_violence", "a1": 0}]}]})
	out.append({"id": "shooter", "name": "射手：定向发射", "desc": "按 Skill：非发球且球未落地时按音效并高速定向射出（朝对方半场）；对应原版 射手（简化瞄准）", "mod_id": "MyShooter", "cost": 6, "color": "#ffd98a", "outline": "#4a3510", "scripts": [{"event": "skill", "blocks": [{"type": "if", "cond": "ball_not_service", "c1": 0, "then": [{"type": "if", "cond": "ball_not_falled", "c1": 0, "then": [{"type": "effect", "action": "sound", "opt": "shooter"}, {"type": "effect", "action": "shoot", "a1": 10000}], "else": []}], "else": []}]}]})
	out.append({"id": "primitive_demo", "name": "原语层示例：减速场（新效果，非原版/非玩家mod）", "desc": "第一性原理演示：新建自定义效果「减速场」每帧让球速度 ×0.92；用 Skill 把效果挂到球上 3 秒。只用原语积木（自定义效果 + 设置属性），不用任何预设效果块。", "mod_id": "MySlowField", "cost": 3, "color": "#9fd8ff", "outline": "#1c3f5a", "scripts": [{"event": "skill", "blocks": [{"type": "if", "cond": "ball_not_service", "c1": 0, "then": [{"type": "effect", "action": "sound", "opt": "ice"}, {"type": "attach_fx", "opt": "fx_demo", "target": "ball", "expr": "3"}], "else": []}]}], "effects": [{"id": "fx_demo", "name": "减速场", "duration": "3", "on_create": [], "on_frame": [{"type": "set_prop", "opt": "ball_vel_x", "expr": "ball.velocity.x * 0.92"}, {"type": "set_prop", "opt": "ball_vel_y", "expr": "ball.velocity.y * 0.92"}], "on_end": []}]})
	return out


func _new_from_template(tid: String) -> void:
	var def: Dictionary = {}
	for d in _template_defs():
		if str(d.get("id", "")) == tid:
			def = d
			break
	if def.is_empty():
		def = _template_defs()[0]
	var pid := str(def.get("mod_id", "MyPlayer"))
	if DirAccess.dir_exists_absolute(PROJECTS.path_join(pid)):
		var n := 2
		while DirAccess.dir_exists_absolute(PROJECTS.path_join(str(pid) + str(n))):
			n += 1
		pid = str(pid) + str(n)
	var scripts: Array = []
	for h in def.get("scripts", []):
		var nh := {"id": _next_mm_id("h"), "event": str(h.get("event", "skill")), "blocks": []}
		for b in h.get("blocks", []):
			if b is Dictionary:
				var nb := _normalize_stmt(b)
				if not nb.is_empty():
					nh["blocks"].append(nb)
		_assign_mm_ids(nh)
		scripts.append(nh)
	var p := {
		"type": "player", "mod_id": pid, "display_name": pid,
		"author": "CPY", "version": "1.0.0", "description": str(def.get("desc", "用 BetterModMaker 做的球员")),
		"cover": "", "advanced": false, "uploaded_repo": "", "installed": false, "exported": false,
		"event": "skill", "blocks": [],
		"scripts": scripts,
		"readme": "",
		"script": "",
	}
	var fx_list: Array = []
	for fe in def.get("effects", []):
		if not fe is Dictionary:
			continue
		var ne := {"id": str(fe.get("id", "")), "name": str(fe.get("name", "效果")), "duration": str(fe.get("duration", "3")), "on_create": [], "on_frame": [], "on_end": []}
		if ne["id"].is_empty():
			ne["id"] = _next_mm_id("fx")
		for ph in ["on_create", "on_frame", "on_end"]:
			for b in fe.get(ph, []):
				if b is Dictionary:
					var nb := _normalize_stmt(b)
					if not nb.is_empty():
						ne[ph].append(nb)
		fx_list.append(ne)
	p["effects"] = fx_list
	for k in PLAYER_DEFAULTS.keys():
		p[k] = PLAYER_DEFAULTS[k]
	p["cost"] = int(def.get("cost", 1))
	p["color"] = str(def.get("color", "#ffffff"))
	p["outline_color"] = str(def.get("outline", "#000000"))
	p["script"] = _generate_action_script(p)
	_project = p
	_project_dir = pid
	DirAccess.make_dir_recursive_absolute(PROJECTS.path_join(pid))
	_save_project()
	_mm_active_hat = str(scripts[0].get("id", ""))
	_mm_active_stack = {"hat": _mm_active_hat, "path": []}
	_show_editor()


func _template_raw_script(tid: String) -> String:
	var def: Dictionary = {}
	for d in _template_defs():
		if str(d.get("id", "")) == tid:
			def = d
			break
	if def.is_empty():
		return ""
	var p := {"scripts": [], "effects": []}
	for h in def.get("scripts", []):
		var nh := {"event": str(h.get("event", "skill")), "blocks": []}
		for b in h.get("blocks", []):
			if b is Dictionary:
				var nb := _normalize_stmt(b)
				if not nb.is_empty():
					nh["blocks"].append(nb)
		p["scripts"].append(nh)
	for fe in def.get("effects", []):
		if not fe is Dictionary:
			continue
		var ne := {"id": str(fe.get("id", "fx")), "name": str(fe.get("name", "效果")), "duration": str(fe.get("duration", "3")), "on_create": [], "on_frame": [], "on_end": []}
		for ph in ["on_create", "on_frame", "on_end"]:
			for b in fe.get(ph, []):
				if b is Dictionary:
					var nb2 := _normalize_stmt(b)
					if not nb2.is_empty():
						ne[ph].append(nb2)
		p["effects"].append(ne)
	return _generate_action_script(p)


func _template_primitives(tid: String) -> Array:
	var map := {
		"empty": ["还没有积木。先在「积木画布」加事件帽子（当按下技能键…）和积木；这本原语层会随你的积木实时生成。"],
		"rule": ["事件：skill() —— 按 Skill 键触发", "条件：LevelManager.state == \"Stage\"（仅闯关）", "写：own.score = 25（触发原生得分/过关判定）", "写：other.score >= 23 时 own.score = int(other.score) + 2（保证净胜 2）", "不是原版角色，是规则/作弊示例"],
		"builder": ["事件：skill() —— 按 Skill 键触发", "SoundManager.builder.play()", "创建 StaticBody2D（collision_layer=16, collision_mask=4）+ CollisionShape2D(RectangleShape2D 36×760)", "创建 Line2D 光柱（宽 13、玩家颜色提亮）；两个都挂到墙节点", "Game.map.add_child(wall)；wall.global_position = Vector2(-team_dir * max(web_dis-20,0), 0)", "等待 a1 秒后 wall.queue_free()", "对应原版 建造者（独立简化实现，不复制原版场景）"],
		"claw": ["事件：skill()", "读 ball.is_service；非发球时才执行", "SoundManager.claw.play()", "LineEffect.new(player, ball, 1.0, player.color)", "ball.atker = player", "ball.add_force(ball.global_position.direction_to(player.global_position), 1000000, 1.0)", "对应原版 钩爪"],
		"eater": ["事件：skill()", "读 ball.is_service、ball_dist；非发球且距离 < 250 才执行", "SoundManager.eater.play()", "持续 a1 秒，每帧：ball.velocity /= 2.0", "若球离我 > 30 像素：ball.global_position = ball.global_position.move_toward(player.global_position, 1000 * delta)", "对应原版 吃豆人（简化）"],
		"freeman": ["事件：skill()", "dash_target_ball()（原生 ActionNode 方法；冲向球落点）", "对应原版 自由人"],
		"hunter": ["事件：skill()", "读 ball.is_service；非发球时执行", "SoundManager.hunter.play() + LineEffect.new(player, ball, 1.0, player.color)", "循环（最多 3 秒，直到球不在我方或 ball_dis <= 80）：player.move_dir = 0；player.add_force(player 指向 ball, 4000000, 0.1)；等待 0.1 秒", "结束后 player.velocity = Vector2.ZERO", "对应原版 追击"],
		"ice": ["事件：player_atk_add_force(type, force) —— 我的扣球出球瞬间", "读 ball、player.color", "IceBuff.new(ball, player.color)（原版 Buff 类；后续球的物理/碰撞里生效）", "不直接改球速；对应原版 冰"],
		"shockwave": ["事件：player_atk_add_force(type, force) —— 我的扣球出球瞬间", "读 ball、player.color", "ShockwaveBuff.new(ball, player.color)（原版 Buff 类；后续球的物理/碰撞里生效）", "不直接改球速；对应原版 冲击波"],
		"violence": ["事件：player_atk_add_force(type, force)", "读 ball、player.color、player.final_spike_force", "ViolenceBuff.new(ball, player.color, player.final_spike_force)", "不直接改球速；对应原版 狂暴"],
		"shooter": ["事件：skill()", "读 ball.is_service、ball.is_falled；非发球且未落地时执行", "SoundManager.shooter.play()", "ball.force_arr.clear()", "ball.velocity = Vector2(team_dir, -0.15).normalized() * 10000", "临时 ball.G = 0、ball.resistance = 0，等待 0.1 秒后还原", "对应原版 射手（朝对方半场，简化瞄准）"],
		"primitive_demo": ["这是第一性原理示例（全新效果，不是原版角色，也不是玩家 mod 的模板）。", "事件：skill() → 非发球时 SoundManager.ice.play() → _mm_attach_fx_fx_demo(3.0, \"ball\")", "自定义效果「减速场」：新效果节点 MMEffect_fx_demo 挂在球上，持续 3 秒", "每帧：ball.velocity.x = ball.velocity.x * 0.92；ball.velocity.y = ball.velocity.y * 0.92（设置属性原语）", "效果结束：queue_free()；球速度被持续衰减——这个效果不是任何预设块，完全由「自定义效果 + 设置属性 + 表达式」组成。", "你可以把「×0.92」改成别的表达式，或在每帧里加「施加力」「变量」「如果表达式」造出全新效果。"],
	}
	if map.has(tid):
		return map[tid]
	return ["暂无原语说明"]


func _show_template_primitives(tid: String) -> void:
	var def: Dictionary = {}
	for d in _template_defs():
		if str(d.get("id", "")) == tid:
			def = d
			break
	if def.is_empty():
		return
	_ensure_modal()
	_modal_kind = "template_primitives"
	var v := _modal_content()
	v.add_child(_label("原语层：" + str(def.get("name", tid)), 21))
	v.add_child(_label(str(def.get("desc", "")), 13, Color(0.8, 0.9, 1.0), true))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 330)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 5)
	sc.add_child(inner)
	inner.add_child(_label("这块模板在游戏底层实际做的原语操作（原语层）：", 14, Color(1, 0.9, 0.6)))
	for line in _template_primitives(tid):
		var l := _label("• " + str(line), 13, Color(0.9, 0.94, 1.0), true)
		l.custom_minimum_size = Vector2(690, 0)
		inner.add_child(l)
	inner.add_child(_label("生成的 GDScript（原语层代码，可直接复制/用高级脚本改）：", 14, Color(1, 0.9, 0.6)))
	var te := TextEdit.new()
	te.text = _template_raw_script(tid)
	te.editable = false
	te.custom_minimum_size = Vector2(690, 210)
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.add_theme_font_size_override("font_size", 12)
	inner.add_child(te)
	v.add_child(sc)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	row.add_child(_btn("用此模板新建", _template_pick.bind(tid), 140, 38, 15))
	row.add_child(_btn("返回模板列表", _show_template_modal, 130, 38, 15))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	row.add_child(_btn("关闭", _close_modal, 90, 38, 15))


func _show_template_modal() -> void:
	_ensure_modal()
	_modal_kind = "templates"
	var v := _modal_content()
	v.add_child(_label("从模板新建球员", 24))
	v.add_child(_label("选一个真实角色 / 机制当起点；建好后可以继续拖积木、改参数或用高级脚本。", 14, Color(0.8, 0.87, 0.96), true))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 330)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	sc.add_child(list)
	for d in _template_defs():
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		list.add_child(row)
		var b0 := _btn("原语层", _show_template_primitives.bind(str(d.get("id", ""))), 68, 36, 13)
		b0.tooltip_text = "查看这块模板在游戏底层实际做了什么（原语 + 生成代码）"
		row.add_child(b0)
		var b := _btn("新建", _template_pick.bind(str(d.get("id", ""))), 70, 36, 14)
		row.add_child(b)
		var vv := VBoxContainer.new()
		vv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(vv)
		vv.add_child(_label(str(d.get("name", "")), 15, Color(1, 0.92, 0.7)))
		vv.add_child(_label(str(d.get("desc", "")), 12, Color(0.75, 0.82, 0.92), true))
	v.add_child(sc)
	var row2 := HBoxContainer.new()
	v.add_child(row2)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_child(sp)
	row2.add_child(_btn("关闭", _close_modal, 90, 36))


func _template_pick(tid: String) -> void:
	_close_modal()
	_new_from_template(tid)


func _on_save_pressed() -> void:
	_collect_editor()
	_save_project()
	_set_status("已保存")


func _collect_editor() -> void:
	if _screen != "editor" or _project.is_empty():
		return
	for k in ["mod_id", "display_name", "author", "version", "description"]:
		if _fields.has(k) and is_instance_valid(_fields[k]):
			_project[k] = str(_fields[k].text).strip_edges()
	if str(_project.get("type", "player")) == "player":
		for k in ["color", "outline_color"]:
			if _fields.has(k) and is_instance_valid(_fields[k]):
				_project[k] = str(_fields[k].text).strip_edges()
		for k in ["cost", "set_ball_order", "first_dig_order", "spike_order"]:
			if _fields.has(k) and is_instance_valid(_fields[k]):
				var s := str(_fields[k].text).strip_edges()
				_project[k] = int(s) if s.is_valid_int() else 0
		for k in ["move_speed", "jump_speed", "base_defend_size", "base_atk_range", "spike_force", "set_force", "spike_size", "st_recover_speed", "jump_speed_factor", "base_dash_cd", "st_consume_speed"]:
			if _fields.has(k) and is_instance_valid(_fields[k]):
				var s := str(_fields[k].text).strip_edges()
				_project[k] = float(s) if s.is_valid_float() else 0.0
		if is_instance_valid(_advanced_check):
			_project["advanced"] = _advanced_check.button_pressed
		if is_instance_valid(_script_edit):
			if bool(_project.get("advanced", false)):
				_project["script"] = str(_script_edit.text)
			else:
				_project["script"] = _generate_action_script(_project)
		if is_instance_valid(_readme_edit):
			if _readme_dirty:
				var rt := str(_readme_edit.text)
				_project["readme"] = rt if not rt.strip_edges().is_empty() else ""
			elif str(_project.get("readme", "")).strip_edges().is_empty():
				_project["readme"] = ""
	else:
		if is_instance_valid(_import_readme):
			_project["readme"] = str(_import_readme.text)
	_cover_tex = _load_cover_texture(_project_dir, _project)


func _on_validate_pressed() -> void:
	_collect_editor()
	_save_project()
	var errs := _validate_project(_project)
	if errs.is_empty():
		_set_status("校验通过：可以安装/导出/一键上架", Color(0.55, 1.0, 0.7))
		_show_message("校验通过", "没有发现错误，可以安装、导出或一键上架。")
	else:
		_set_status("校验未通过：共 %d 个错误" % errs.size(), Color(1.0, 0.55, 0.5))
		_show_message("校验未通过", "\n".join(errs))


func _on_install_pressed() -> void:
	_collect_editor()
	_save_project()
	var errs := _validate_project(_project)
	if not errs.is_empty():
		_show_message("校验未通过", "\n".join(errs))
		return
	var files := _build_files(_project)
	if files.is_empty():
		_set_status("生成文件失败")
		return
	var target := MODS_DIR.path_join(str(_project.get("mod_id", "")))
	DirAccess.make_dir_recursive_absolute(BACKUPS)
	if DirAccess.dir_exists_absolute(target):
		var ts := Time.get_datetime_string_from_system().replace(":", "-").replace(" ", "_")
		_copy_dir(target, BACKUPS.path_join("%s_%s" % [str(_project.get("mod_id", "")), ts]))
		_remove_dir(target)
	for rel in files.keys():
		if not _write_bytes(target.path_join(rel), files[rel]):
			_set_status("写入失败：" + rel)
			return
	_project["installed"] = true
	_save_project()
	_set_status("已安装到本机 mods/%s；请回标题或重启游戏后生效（旧版已备份）" % str(_project.get("mod_id", "")), Color(0.55, 1.0, 0.7))
	_refresh_projects()


func _on_export_pressed() -> void:
	_collect_editor()
	_save_project()
	var errs := _validate_project(_project)
	if not errs.is_empty():
		_show_message("校验未通过", "\n".join(errs))
		return
	var files := _build_files(_project)
	if files.is_empty():
		_set_status("生成文件失败")
		return
	DirAccess.make_dir_recursive_absolute(EXPORTS)
	var zip_path := EXPORTS.path_join("%s_%s.zip" % [str(_project.get("mod_id", "")), str(_project.get("version", "1.0.0"))])
	var z := ZIPPacker.new()
	var zerr := z.open(zip_path)
	if zerr != OK:
		_set_status("导出失败：无法创建 zip (%d)" % zerr)
		return
	for rel in files.keys():
		z.start_file(rel)
		z.write_file(files[rel])
		z.close_file()
	z.close()
	_project["exported"] = true
	_save_project()
	_set_status("已导出：" + zip_path, Color(0.55, 1.0, 0.7))
	_show_message("导出成功", "zip 已保存到：\n" + zip_path + "\n\n解压后是 mod 根目录（含 config.json），可直接放进 mods/ 或发给别人。")
	_refresh_projects()


# ============================ 生成内容 ============================

func _safe_id(s: String) -> String:
	var out := ""
	for ch in s:
		if "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(ch):
			out += ch
	return out


func _mm_effect_lines(act: String, a1: int, a2: int, opt: String, helpers: Dictionary) -> Array:
	match act:
		"set_score": return ["own.score = %d" % a1]
		"set_score_opp_plus": return ["own.score = int(other.score) + %d" % a1]
		"set_target": return ["if own.map != null:", "\town.map.singal_target_score = %d" % a1]
		"buff_ice": return ["IceBuff.new(ball, player.color)"]
		"buff_shockwave": return ["ShockwaveBuff.new(ball, player.color)"]
		"buff_violence": return ["ViolenceBuff.new(ball, player.color, player.final_spike_force)"]
		"pull_ball": return ["ball.atker = player", "ball.add_force(ball.global_position.direction_to(player.global_position), float(%d), float(%d))" % [a1, a2]]
		"pull_self":
			helpers["pull_self"] = true
			return ["await _mm_pull_self(float(%d), float(%d))" % [a1, a2]]
		"shoot":
			helpers["shoot"] = true
			return ["await _mm_shoot(float(%d))" % a1]
		"eat_ball":
			helpers["eat_ball"] = true
			return ["await _mm_eat_ball(float(%d))" % a1]
		"dash_target": return ["dash_target_ball()"]
		"dash_ball": return ["dash_ball()"]
		"line": return ["LineEffect.new(player, ball, 1.0, player.color)"]
		"follow_line":
			helpers["follow_line"] = true
			return ["_mm_follow_line(float(%d), float(%d))" % [a1, a2]]
		"sound":
			var snd := opt
			for ch in snd:
				if not ("abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(ch)):
					snd = "hunter"
					break
			return ["SoundManager.%s.play()" % snd]
		"cooldown": return ["player.skill_cd.wait_time = float(%d)" % a1, "player.skill_cd.start()"]
		"time_stop":
			helpers["time_stop"] = true
			return ["await _mm_time_stop(float(%d))" % a1]
		"build_wall":
			helpers["build_wall"] = true
			return ["await _mm_build_wall(float(%d))" % a1]
		"call_skill": return ["await skill()"]
	return ["pass"]


func _emit_mm_statements(stmts: Array, depth: int, helpers: Dictionary, counter: Array) -> Array:
	var lines: Array = []
	var ind := ""
	for i in range(depth):
		ind += "\t"
	if not (stmts is Array):
		return lines
	for st in stmts:
		if not (st is Dictionary):
			continue
		var t := str(st.get("type", "effect"))
		match t:
			"if":
				var expr := _cond_expr(str(st.get("cond", "always")), int(st.get("c1", 0)))
				if expr.is_empty():
					expr = "true"
				lines.append(ind + "if %s:" % expr)
				var then_lines := _emit_mm_statements(st.get("then", []), depth + 1, helpers, counter)
				if then_lines.is_empty():
					lines.append(ind + "\tpass")
				else:
					lines.append_array(then_lines)
				var else_lines := _emit_mm_statements(st.get("else", []), depth + 1, helpers, counter)
				if not else_lines.is_empty():
					lines.append(ind + "else:")
					lines.append_array(else_lines)
			"if_expr":
				var ex := _expr_to_gd(str(st.get("expr", "true")))
				lines.append(ind + "if bool(%s):" % ex)
				var then2 := _emit_mm_statements(st.get("then", []), depth + 1, helpers, counter)
				if then2.is_empty():
					lines.append(ind + "\tpass")
				else:
					lines.append_array(then2)
				var else2 := _emit_mm_statements(st.get("else", []), depth + 1, helpers, counter)
				if not else2.is_empty():
					lines.append(ind + "else:")
					lines.append_array(else2)
			"repeat":
				counter[0] += 1
				var iv := "_mm_i%d" % counter[0]
				lines.append(ind + "for %s in range(%d):" % [iv, max(1, int(st.get("times", 3)))])
				var body_lines := _emit_mm_statements(st.get("body", []), depth + 1, helpers, counter)
				if body_lines.is_empty():
					lines.append(ind + "\tpass")
				else:
					lines.append_array(body_lines)
			"repeat_until":
				counter[0] += 1
				var gv := "_mm_g%d" % counter[0]
				var expr2 := _cond_expr(str(st.get("cond", "always")), int(st.get("c1", 0)))
				if expr2.is_empty():
					expr2 = "true"
				lines.append(ind + "var %s := 0" % gv)
				lines.append(ind + "while not (%s) and %s < 10000:" % [expr2, gv])
				lines.append(ind + "\t%s += 1" % gv)
				var body2 := _emit_mm_statements(st.get("body", []), depth + 1, helpers, counter)
				if body2.is_empty():
					lines.append(ind + "\tpass")
				else:
					lines.append_array(body2)
			"wait":
				var we := _expr_to_gd(str(st.get("expr", str(st.get("sec", 1)))))
				lines.append(ind + "await get_tree().create_timer(maxf(float(%s), 0.0)).timeout" % we)
			"set_prop":
				var plines := _prop_assign(str(st.get("opt", "ball_vel_x")), str(st.get("expr", "0.0")))
				for pl in plines:
					lines.append(ind + str(pl))
			"force":
				var tgt := str(st.get("opt", "ball"))
				var dir := _expr_to_gd(str(st.get("expr", "Vector2(0, 0)")))
				var fv := _expr_to_gd(str(st.get("expr2", "0")))
				var tv := _expr_to_gd(str(st.get("expr3", "0.1")))
				if tgt == "player":
					lines.append(ind + "player.add_force(%s, float(%s), float(%s))" % [dir, fv, tv])
				else:
					lines.append(ind + "ball.add_force(%s, float(%s), float(%s))" % [dir, fv, tv])
			"var_set":
				var vn := _var_name_safe(str(st.get("opt", "x")))
				var ve := _expr_to_gd(str(st.get("expr", "0")))
				lines.append(ind + "_mm_vars[\"%s\"] = float(%s)" % [vn, ve])
			"var_add":
				var vn2 := _var_name_safe(str(st.get("opt", "x")))
				var ve2 := _expr_to_gd(str(st.get("expr", "1")))
				lines.append(ind + "_mm_vars[\"%s\"] = float(_mm_vars.get(\"%s\", 0.0)) + float(%s)" % [vn2, vn2, ve2])
			"attach_fx":
				var eid := _safe_id(str(st.get("opt", "")))
				var dur := _expr_to_gd(str(st.get("expr", "3")))
				var tk := "player" if str(st.get("target", "ball")) == "player" else "ball"
				if eid.is_empty():
					lines.append(ind + "pass")
				else:
					lines.append(ind + "_mm_attach_fx_%s(float(%s), \"%s\")" % [eid, dur, tk])
			_:
				var act := str(st.get("action", "set_score"))
				if not EFFECT_SPEC.has(act):
					continue
				var spec: Dictionary = EFFECT_SPEC[act]
				var alines := _mm_effect_lines(act, int(st.get("a1", spec.get("a1", 0))), int(st.get("a2", spec.get("a2", 0))), str(st.get("opt", "")), helpers)
				for al in alines:
					lines.append(ind + str(al))
	return lines


func _mm_event_func(event: String, blocks: Array, helpers: Dictionary) -> Array:
	var counter := [0]
	var lines: Array = []
	match event:
		"frame":
			lines.append("func _process(delta: float) -> void:")
			lines.append("\tsuper(delta)")
			lines.append("\tif not ai_enabled or player == null or player.team == null:")
			lines.append("\t\treturn")
		"atk":
			lines.append("func player_atk_add_force(type: Player.AtkType, force: BaseForce) -> void:")
			lines.append("\tsuper(type, force)")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
		"first_dig":
			lines.append("func first_dig() -> void:")
			lines.append("\tsuper()")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
		"service":
			lines.append("func service() -> void:")
			lines.append("\tsuper()")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
		_:
			lines.append("func skill() -> bool:")
			lines.append("\tif not super():")
			lines.append("\t\treturn false")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn false")
	lines.append("\tvar own: Team = player.team")
	lines.append("\tvar other: Team = own.other_team")
	if event == "skill":
		lines.append("\tif other == null:")
		lines.append("\t\treturn false")
	else:
		lines.append("\tif other == null:")
		lines.append("\t\treturn")
	var body := _emit_mm_statements(blocks, 1, helpers, counter)
	if body.is_empty():
		lines.append("\tpass")
	else:
		lines.append_array(body)
	if event == "skill":
		lines.append("\treturn true")
	lines.append("")
	return lines


func _gen_effect_class(efx: Dictionary, helpers: Dictionary) -> Array:
	var eid := _safe_id(str(efx.get("id", "")))
	if eid.is_empty():
		return []
	var out: Array = []
	var counter := [0]
	out.append("")
	out.append("class MMEffect_%s extends Node:" % eid)
	out.append("\tvar player: Player")
	out.append("\tvar ball: Ball")
	out.append("\tvar own: Team")
	out.append("\tvar other: Team")
	out.append("\tvar target: Node")
	out.append("\tvar delta: float = 0.0")
	out.append("\tvar _mm_vars: Dictionary = {}")
	out.append("\tvar _mm_elapsed: float = 0.0")
	out.append("\tvar _mm_duration: float = 3.0")
	out.append("\tvar _mm_done: bool = false")
	out.append("\tfunc setup(p: Player, b: Ball, o: Team, ot: Team, t: Node, d: float) -> void:")
	out.append("\t\tplayer = p")
	out.append("\t\tball = b")
	out.append("\t\town = o")
	out.append("\t\tother = ot")
	out.append("\t\ttarget = t")
	out.append("\t\t_mm_duration = d")
	out.append("\tfunc _ready() -> void:")
	var oc := _emit_mm_statements(efx.get("on_create", []), 2, helpers, counter)
	if oc.is_empty():
		out.append("\t\tpass")
	else:
		out.append_array(oc)
	out.append("\tfunc _process(delta_arg: float) -> void:")
	out.append("\t\tif _mm_done:")
	out.append("\t\t\treturn")
	out.append("\t\tdelta = delta_arg")
	out.append("\t\t_mm_elapsed += delta")
	out.append("\t\tif not is_instance_valid(target):")
	out.append("\t\t\t_finish()")
	out.append("\t\t\treturn")
	var of := _emit_mm_statements(efx.get("on_frame", []), 2, helpers, counter)
	if of.is_empty():
		out.append("\t\tpass")
	else:
		out.append_array(of)
	out.append("\t\tif _mm_duration > 0.0 and _mm_elapsed >= _mm_duration:")
	out.append("\t\t\t_finish()")
	out.append("\tfunc _finish() -> void:")
	out.append("\t\tif _mm_done:")
	out.append("\t\t\treturn")
	out.append("\t\t_mm_done = true")
	var oe := _emit_mm_statements(efx.get("on_end", []), 2, helpers, counter)
	if oe.is_empty():
		out.append("\t\tpass")
	else:
		out.append_array(oe)
	out.append("\t\tqueue_free()")
	out.append("\tfunc _exit_tree() -> void:")
	out.append("\t\tif not _mm_done:")
	out.append("\t\t\t_mm_done = true")
	var oe2 := _emit_mm_statements(efx.get("on_end", []), 3, helpers, counter)
	if oe2.is_empty():
		out.append("\t\t\tpass")
	else:
		out.append_array(oe2)
	out.append("")
	out.append("func _mm_attach_fx_%s(duration: float, target_kind: String = \"ball\") -> void:" % eid)
	out.append("\tvar tgt: Node = null")
	out.append("\tif target_kind == \"player\" and is_instance_valid(player):")
	out.append("\t\ttgt = player")
	out.append("\telif is_instance_valid(ball):")
	out.append("\t\ttgt = ball")
	out.append("\tif tgt == null:")
	out.append("\t\treturn")
	out.append("\tvar fx := MMEffect_%s.new()" % eid)
	out.append("\tvar pteam = player.team")
	out.append("\tvar oteam = pteam.other_team if pteam != null else null")
	out.append("\tfx.setup(player, ball, pteam, oteam, tgt, maxf(duration, 0.05))")
	out.append("\ttgt.add_child(fx)")
	out.append("")
	# 变量/表达式错误由校验处理；预置效果不允许在效果体内使用
	return out


func _generate_action_script(p: Dictionary) -> String:
	var scripts: Array = p.get("scripts", []) if p.get("scripts", []) is Array else []
	var effects: Array = p.get("effects", []) if p.get("effects", []) is Array else []
	var helpers := {"pull_self": false, "shoot": false, "time_stop": false, "eat_ball": false, "build_wall": false, "follow_line": false}
	var lines: Array[String] = ["extends ActionNode", "## Generated by BetterModMaker（模组工坊）", "## 多事件积木 + 原语层（表达式/变量/自定义效果）；由「积木画布」生成。", "", "var _mm_vars: Dictionary = {}"]
	var seen_events := {}
	for h in scripts:
		if not (h is Dictionary):
			continue
		var ev := str(h.get("event", "skill"))
		if not EVENT_KEYS.has(ev) or seen_events.has(ev):
			continue
		seen_events[ev] = true
		lines.append("")
		var fn := _mm_event_func(ev, h.get("blocks", []) if h.get("blocks", []) is Array else [], helpers)
		for l in fn:
			lines.append(str(l))
	if helpers.get("pull_self", false):
		lines.append_array([
			"func _mm_pull_self(force: float, stop_dist: float) -> void:",
			"\tvar elapsed := 0.0",
			"\twhile is_ball_in_team and is_instance_valid(ball) and ball_dis > stop_dist and elapsed < 3.0:",
			"\t\tplayer.move_dir = 0",
			"\t\tis_defend = false",
			"\t\tplayer.add_force(player.global_position.direction_to(ball.global_position), force, 0.1)",
			"\t\tawait get_tree().create_timer(0.1).timeout",
			"\t\telapsed += 0.1",
			"\tplayer.velocity = Vector2.ZERO",
			"",
		])
	if helpers.get("shoot", false):
		lines.append_array([
			"func _mm_shoot(speed: float) -> void:",
			"\tvar dir := Vector2(team_dir, -0.15).normalized()",
			"\tball.force_arr.clear()",
			"\tball.velocity = dir * speed",
			"\tvar pg = ball.G",
			"\tvar pr = ball.resistance",
			"\tball.G = 0",
			"\tball.resistance = 0",
			"\tawait get_tree().create_timer(0.1).timeout",
			"\tif is_instance_valid(ball):",
			"\t\tball.G = pg",
			"\t\tball.resistance = pr",
			"",
		])
	if helpers.get("time_stop", false):
		lines.append_array([
			"func _mm_time_stop(duration: float) -> void:",
			"\tvar frozen: Array = []",
			"\tfor t in Game.teams.values():",
			"\t\tif t == null or not is_instance_valid(t):",
			"\t\t\tcontinue",
			"\t\tfor p in t.players:",
			"\t\t\tif p != player and is_instance_valid(p):",
			"\t\t\t\tfrozen.append({\"p\": p, \"pos\": p.global_position, \"vel\": p.velocity, \"dis\": p.disabled})",
			"\t\t\t\tp.disabled = true",
			"\t\t\t\tp.velocity = Vector2.ZERO",
			"\tvar bpos: Vector2 = ball.global_position",
			"\tvar bvel: Vector2 = ball.velocity",
			"\tvar bphys: bool = ball.is_physics_processing()",
			"\tball.set_physics_process(false)",
			"\tball.velocity = Vector2.ZERO",
			"\tvar elapsed := 0.0",
			"\twhile elapsed < duration:",
			"\t\tawait get_tree().process_frame",
			"\t\telapsed += get_process_delta_time()",
			"\t\tfor d in frozen:",
			"\t\t\tif is_instance_valid(d.p):",
			"\t\t\t\td.p.global_position = d.pos",
			"\t\t\t\td.p.velocity = Vector2.ZERO",
			"\t\t\t\td.p.disabled = true",
			"\t\tif is_instance_valid(ball):",
			"\t\t\tball.global_position = bpos",
			"\t\t\tball.velocity = Vector2.ZERO",
			"\tfor d in frozen:",
			"\t\tif is_instance_valid(d.p):",
			"\t\t\td.p.disabled = d.dis",
			"\t\t\td.p.velocity = d.vel",
			"\tif is_instance_valid(ball):",
			"\t\tball.set_physics_process(bphys)",
			"\t\tball.velocity = bvel",
			"",
		])
	if helpers.get("eat_ball", false):
		lines.append_array([
			"func _mm_eat_ball(duration: float) -> void:",
			"\tvar elapsed := 0.0",
			"\twhile elapsed < duration and is_instance_valid(ball) and is_instance_valid(player):",
			"\t\tball.velocity /= 2.0",
			"\t\tif ball.global_position.distance_to(player.global_position) > 30.0:",
			"\t\t\tball.global_position = ball.global_position.move_toward(player.global_position, 1000.0 * get_process_delta_time())",
			"\t\telapsed += get_process_delta_time()",
			"\t\tawait get_tree().process_frame",
			"",
		])
	if helpers.get("build_wall", false):
		lines.append_array([
			"func _mm_build_wall(duration: float) -> void:",
			"\tvar wall := StaticBody2D.new()",
			"\twall.name = \"MMWall\"",
			"\twall.collision_layer = 16",
			"\twall.collision_mask = 4",
			"\tvar col := CollisionShape2D.new()",
			"\tvar rect := RectangleShape2D.new()",
			"\trect.size = Vector2(36, 760)",
			"\tcol.shape = rect",
			"\twall.add_child(col)",
			"\tvar vis := Line2D.new()",
			"\tvis.points = PackedVector2Array([Vector2(0, -380), Vector2(0, 380)])",
			"\tvis.width = 13.0",
			"\tvis.default_color = player.color.lerp(Color(1, 1, 1), 0.3)",
			"\tvis.begin_cap_mode = Line2D.LINE_CAP_ROUND",
			"\tvis.end_cap_mode = Line2D.LINE_CAP_ROUND",
			"\twall.add_child(vis)",
			"\tvar parent = Game.map if Game.map != null else get_parent()",
			"\tif parent == null:",
			"\t\treturn",
			"\tparent.add_child(wall)",
			"\twall.global_position = Vector2(-team_dir * max(web_dis - 20.0, 0.0), 0.0)",
			"\tawait get_tree().create_timer(maxf(duration, 0.1)).timeout",
			"\tif is_instance_valid(wall):",
			"\t\twall.queue_free()",
			"",
		])
	if helpers.get("follow_line", false):
		lines.append_array([
			"func _mm_follow_line(duration: float, width: float) -> void:",
			"\tvar line := MMFollowLine.new()",
			"\tline.target_a = ball",
			"\tline.target_b = player",
			"\tline.width = width",
			"\tline.default_color = player.color.lerp(Color(1, 1, 1), 0.25)",
			"\tline.begin_cap_mode = Line2D.LINE_CAP_ROUND",
			"\tline.end_cap_mode = Line2D.LINE_CAP_ROUND",
			"\tline._duration = maxf(duration, 0.05)",
			"\tvar parent = Game.map if Game.map != null else player",
			"\tif parent == null:",
			"\t\treturn",
			"\tparent.add_child(line)",
			"",
			"class MMFollowLine extends Line2D:",
			"\tvar target_a: Node",
			"\tvar target_b: Node",
			"\tvar _elapsed: float = 0.0",
			"\tvar _duration: float = 3.0",
			"\tfunc _ready() -> void:",
			"\t\tz_index = 50",
			"\tfunc _process(delta: float) -> void:",
			"\t\tif not is_instance_valid(target_a) or not is_instance_valid(target_b):",
			"\t\t\tqueue_free()",
			"\t\t\treturn",
			"\t\t_elapsed += delta",
			"\t\tpoints = PackedVector2Array([target_a.global_position, target_b.global_position])",
			"\t\tif _elapsed >= _duration:",
			"\t\t\tqueue_free()",
			"",
		])
	for fx in effects:
		if fx is Dictionary:
			var fx_lines := _gen_effect_class(fx, helpers)
			for fl in fx_lines:
				lines.append(str(fl))
	lines.append("")
	return "\n".join(lines)


func _player_config_json(p: Dictionary) -> Dictionary:
	var d := {
		"display_name": str(p.get("display_name", p.get("mod_id", "Player"))),
		"cost": int(p.get("cost", 1)),
		"color": _hex_to_rgb(str(p.get("color", "#ffffff"))),
		"outline_color": _hex_to_rgb(str(p.get("outline_color", "#000000"))),
	}
	for k in ["move_speed", "jump_speed", "base_defend_size", "base_atk_range", "spike_force", "set_force", "spike_size", "st_recover_speed", "jump_speed_factor", "base_dash_cd", "st_consume_speed"]:
		d[k] = float(p.get(k, PLAYER_DEFAULTS.get(k, 0.0)))
	for k in ["set_ball_order", "first_dig_order", "spike_order"]:
		d[k] = int(p.get(k, 1))
	return d


func _build_files(p: Dictionary) -> Dictionary:
	var is_import := str(p.get("type", "player")) == "import"
	if is_import:
		return _build_import_files(p)
	var id := str(p.get("mod_id", "")).strip_edges()
	var anti := PROJECTS.path_join(_project_dir).path_join("cover.png")
	var cover_path := anti if FileAccess.file_exists(anti) else ""
	var out := {}
	if cover_path.is_empty():
		return {}
	out["config.json"] = JSON.stringify({
		"mod_name": id,
		"display_name": str(p.get("display_name", id)),
		"version": str(p.get("version", "1.0.0")),
		"author": str(p.get("author", "CPY")),
		"description": str(p.get("description", "")),
	}, "\t").to_utf8_buffer()
	out["cover.png"] = FileAccess.get_file_as_bytes(cover_path)
	out["README.md"] = _build_readme(p).to_utf8_buffer()
	out["CHANGELOG.md"] = _build_changelog(p).to_utf8_buffer()
	out["Player/Configs/%s.json" % id] = JSON.stringify(_player_config_json(p), "\t").to_utf8_buffer()
	var script := str(p.get("script", ""))
	if bool(p.get("advanced", false)) and script.strip_edges().is_empty():
		script = _generate_action_script(p)
	if not bool(p.get("advanced", false)) or script.strip_edges().is_empty():
		script = _generate_action_script(p)
	out["Player/Actions/%s.gd" % id] = script.to_utf8_buffer()
	return out


func _build_import_files(p: Dictionary) -> Dictionary:
	var src := str(p.get("import_source", ""))
	if src.is_empty() or not DirAccess.dir_exists_absolute(src):
		return {}
	var out := {}
	var src_cfg := _read_json(src.path_join("config.json"))
	if src_cfg.is_empty():
		return {}
	var id := str(p.get("mod_id", src_cfg.get("mod_name", ""))).strip_edges()
	var cfg := src_cfg.duplicate(true)
	if int(str(p.get("version", "")).length()) > 0:
		cfg["version"] = str(p.get("version", cfg.get("version", "1.0.0")))
	if not str(p.get("description", "")).is_empty():
		cfg["description"] = str(p.get("description", ""))
	out["config.json"] = JSON.stringify(cfg, "\t").to_utf8_buffer()
	for f in _list_files(src):
		var rel: String = _rel_global(str(f), src)
		if rel == "cover.png" or rel == "README.md" or rel == "config.json":
			continue
		out[rel] = FileAccess.get_file_as_bytes(ProjectSettings.globalize_path(f))
	var cover := PROJECTS.path_join(_project_dir).path_join("cover.png")
	if FileAccess.file_exists(cover):
		out["cover.png"] = FileAccess.get_file_as_bytes(cover)
	elif FileAccess.file_exists(src.path_join("cover.png")):
		out["cover.png"] = FileAccess.get_file_as_bytes(src.path_join("cover.png"))
	var rm := str(p.get("readme", ""))
	if not rm.strip_edges().is_empty():
		out["README.md"] = rm.to_utf8_buffer()
	elif FileAccess.file_exists(src.path_join("README.md")):
		out["README.md"] = FileAccess.get_file_as_bytes(src.path_join("README.md"))
	else:
		out["README.md"] = _build_readme(p).to_utf8_buffer()
	return out


func _build_readme(p: Dictionary) -> String:
	var custom := str(p.get("readme", ""))
	if not custom.strip_edges().is_empty():
		return custom
	var is_import := str(p.get("type", "player")) == "import"
	var id := str(p.get("mod_id", ""))
	var t := "# %s\n\n" % str(p.get("display_name", id))
	t += str(p.get("description", "")) + "\n\n"
	t += "作者：%s  \n版本：%s  \n\n" % [str(p.get("author", "CPY")), str(p.get("version", "1.0.0"))]
	if is_import:
		t += "本 mod 由 BetterModMaker（模组工坊）导入并上架；原始本地文件未改动。\n"
	else:
		t += "本 mod 由 BetterModMaker（模组工坊）生成。\n\n"
		t += "## 怎么用\n\n- 进闯关模式，在商店/队伍里找到 `%s`（金币花费：%s）。\n- 上场后按 **Skill** 键触发积木技能；技能只在本机单机生效。\n- 技能积木可到 BetterModMaker 里再改。\n" % [id, str(p.get("cost", 1))]
	return t


func _build_changelog(p: Dictionary) -> String:
	return "# CHANGELOG\n\n## v%s — %s\n\n- %s\n" % [str(p.get("version", "1.0.0")), Time.get_datetime_string_from_system().substr(0, 10), ("首次导入上架" if str(p.get("type", "")) == "import" else "首次生成/上架")]


# ============================ 校验 ============================

func _v4_validate_expr(expr: String, where: String, errs: Array) -> void:
	var e := _expr_error(str(expr))
	if not e.is_empty():
		errs.append(where + "：" + e)


func _v4_validate_stmts(blocks: Array, where: String, errs: Array, in_effect: bool) -> void:
	var allowed_in_effect := ["set_prop", "force", "var_set", "var_add", "if_expr", "repeat", "wait"]
	for st in blocks:
		if not (st is Dictionary):
			continue
		var t := str(st.get("type", "effect"))
		if in_effect and not allowed_in_effect.has(t):
			errs.append("%s：自定义效果里只能放原语积木（设置属性/施加力/变量/如果表达式/重复/等待），不能放「%s」" % [where, t])
		match t:
			"if_expr":
				_v4_validate_expr(str(st.get("expr", "true")), where + " 如果表达式", errs)
				_v4_validate_stmts(st.get("then", []), where, errs, in_effect)
				_v4_validate_stmts(st.get("else", []), where, errs, in_effect)
			"if", "repeat_until":
				_v4_validate_stmts(st.get("then", []) if t == "if" else st.get("body", []), where, errs, in_effect)
				if t == "if":
					_v4_validate_stmts(st.get("else", []), where, errs, in_effect)
			"repeat":
				_v4_validate_stmts(st.get("body", []), where, errs, in_effect)
			"wait":
				_v4_validate_expr(str(st.get("expr", "1")), where + " 等待", errs)
			"set_prop":
				if not PROP_KEYS.has(str(st.get("opt", ""))):
					errs.append("%s：未知属性 %s" % [where, str(st.get("opt", ""))])
				_v4_validate_expr(str(st.get("expr", "0.0")), where + " 设置属性", errs)
			"force":
				if not FORCE_TARGET_KEYS.has(str(st.get("opt", ""))):
					errs.append("%s：施加力目标只能是 球 或 我" % where)
				_v4_validate_expr(str(st.get("expr", "Vector2(0, 0)")), where + " 方向", errs)
				_v4_validate_expr(str(st.get("expr2", "0")), where + " 力度", errs)
				_v4_validate_expr(str(st.get("expr3", "0.1")), where + " 时间", errs)
			"var_set", "var_add":
				var vn := str(st.get("opt", "x")).strip_edges()
				var rv := RegEx.new()
				rv.compile("^[A-Za-z_][A-Za-z0-9_]*$")
				if rv.search(vn) == null:
					errs.append("%s：变量名只能用英文/数字/下划线且不能以数字开头：%s" % [where, vn])
				_v4_validate_expr(str(st.get("expr", "0")), where + " 变量", errs)
			"attach_fx":
				if in_effect:
					errs.append("%s：自定义效果里不能挂载另一个效果" % where)
				else:
					var eid := str(st.get("opt", ""))
					if eid.is_empty() or _find_effect(eid).is_empty():
						errs.append("%s：挂载效果没有选中存在的自定义效果（先在上方新建效果）" % where)
					_v4_validate_expr(str(st.get("expr", "3")), where + " 效果时长", errs)
			"effect":
				pass
			_:
				if not ["if", "repeat", "repeat_until", "wait"].has(t):
					errs.append("%s：未知积木类型 %s" % [where, t])


func _validate_project(p: Dictionary) -> Array:
	var errs: Array = []
	var is_import := str(p.get("type", "player")) == "import"
	var id := str(p.get("mod_id", "")).strip_edges()
	var re := RegEx.new()
	re.compile("^[A-Za-z0-9_.-]+$" if is_import else "^[A-Za-z0-9_]+$")
	if id.is_empty() or re.search(id) == null:
		errs.append("内部 ID 不合法：只能用英文/数字/" + ("下划线/点/连字符" if is_import else "下划线") + "，且不能为空")
	if str(p.get("version", "")).strip_edges().is_empty():
		errs.append("版本不能为空")
	if str(p.get("display_name", "")).strip_edges().is_empty():
		errs.append("显示名不能为空")
	if str(p.get("description", "")).strip_edges().is_empty():
		errs.append("简介不能为空（市场展示用）")
	var cover_path := PROJECTS.path_join(_project_dir).path_join("cover.png")
	if not FileAccess.file_exists(cover_path):
		if is_import:
			var src_cover := str(p.get("import_source", "")).path_join("cover.png")
			if FileAccess.file_exists(src_cover):
				cover_path = src_cover
			else:
				errs.append("没有封面：请在上方上传封面（PNG/JPG/WEBP，方形）")
		else:
			errs.append("没有封面：请在上方上传封面（PNG/JPG/WEBP，方形）")
	if FileAccess.file_exists(cover_path):
		var img := _load_image_file(cover_path)
		if img == null:
			errs.append("封面图片读取失败（支持 PNG/JPG/WEBP）")
		else:
			var ratio := float(img.get_width()) / maxf(1.0, float(img.get_height()))
			if ratio < COVER_RATIO_MIN or ratio > COVER_RATIO_MAX:
				errs.append("封面比例 %.2f 不合格（市场只认 0.75–1.35，建议上传后裁成方形）" % ratio)
	if is_import:
		var src := str(p.get("import_source", ""))
		if src.is_empty() or not DirAccess.dir_exists_absolute(src):
			errs.append("导入源目录不存在：" + src)
		elif not FileAccess.file_exists(src.path_join("config.json")):
			errs.append("导入源目录没有 config.json")
		else:
			var scans := _scan_mod_tree(src)
			errs.append_array(scans.get("errors", []))
		return _dedupe_errs(errs)
	# player fields
	for k in ["cost", "set_ball_order", "first_dig_order", "spike_order"]:
		if not str(p.get(k, "")).is_valid_int():
			errs.append("数值不是整数：" + k)
	for k in STAT_RANGES.keys():
		var lo: float = float(STAT_RANGES[k][0])
		var hi: float = float(STAT_RANGES[k][1])
		var v: float = float(p.get(k, 0.0))
		if v < lo or v > hi:
			errs.append("%s = %s 超出允许范围 %.2f–%.2f" % [STAT_LABELS.get(k, k), str(p.get(k, "")), lo, hi])
	for k in ["color", "outline_color"]:
		if not _is_hex_color(str(p.get(k, ""))):
			errs.append("%s 不是 #RRGGBB 颜色：%s" % [STAT_LABELS.get(k, k), str(p.get(k, ""))])
	var script := str(p.get("script", ""))
	if bool(p.get("advanced", false)):
		if script.strip_edges().is_empty():
			errs.append("高级脚本是空的")
	else:
		var has_stmt := false
		for h in p.get("scripts", []):
			if h is Dictionary and _count_mm_stmts(h.get("blocks", [])) > 0:
				has_stmt = true
		if not has_stmt:
			errs.append("画布里还没有积木：至少拖一块积木（或点左侧积木添加），或勾高级脚本")
		for h in p.get("scripts", []):
			if h is Dictionary:
				_v4_validate_stmts(h.get("blocks", []), "事件[" + str(h.get("event", "")) + "]", errs, false)
		for fx in p.get("effects", []):
			if fx is Dictionary:
				for ph in ["on_create", "on_frame", "on_end"]:
					_v4_validate_stmts(fx.get(ph, []), "效果[" + str(fx.get("name", "")) + "]." + str(ph), errs, true)
		script = _generate_action_script(p)
	if script.find("func ") == -1:
		errs.append("动作脚本里没有函数（事件帽子/高级脚本为空）")
	errs.append_array(_scan_text(script, "Player/Actions/%s.gd" % id).get("errors", []))
	# 生成文件能建出来
	var files := _build_files(p)
	if files.is_empty():
		errs.append("生成文件失败：请检查封面/ID")
	return _dedupe_errs(errs)


func _dedupe_errs(errs: Array) -> Array:
	var out: Array = []
	for e in errs:
		if not out.has(e):
			out.append(e)
	return out


func _scan_mod_tree(root: String) -> Dictionary:
	var errors: Array = []
	var warns: Array = []
	for f in _list_files(root):
		var rel: String = _rel_global(str(f), root)
		if not rel.ends_with(".gd") and not rel.ends_with(".json") and not rel.ends_with(".tres"):
			continue
		if rel.begins_with("fonts/") or rel.ends_with(".png"):
			continue
		var text := FileAccess.get_file_as_string(ProjectSettings.globalize_path(f))
		var res := _scan_text(text, rel)
		errors.append_array(res.get("errors", []))
		warns.append_array(res.get("warnings", []))
	return {"errors": errors, "warnings": warns}


func _scan_text(text: String, rel: String) -> Dictionary:
	var errors: Array = []
	var warns: Array = []
	for pat in DANGEROUS_HARD:
		if text.find(pat) != -1:
			errors.append("%s 含禁止内容（%s）：本工坊只允许本机单机 mod" % [rel, pat])
	for pat in DANGEROUS_WARN:
		if text.find(pat) != -1:
			warns.append("%s 含 %s（本地读写/调试，仅提示）" % [rel, pat])
	return {"errors": errors, "warnings": warns}


func _is_hex_color(s: String) -> bool:
	var t := s.strip_edges()
	if t.begins_with("#"):
		t = t.substr(1)
	if t.length() != 6 and t.length() != 8:
		return false
	for ch in t:
		if not ("0123456789abcdefABCDEF".contains(ch)):
			return false
	return true


func _hex_to_rgb(s: String) -> Array:
	var c := Color.from_string(s, Color.WHITE)
	return [c.r, c.g, c.b]


# ============================ 封面上传 ============================

func _choose_cover_file() -> void:
	_open_dialog(FileDialog.FILE_MODE_OPEN_FILE, "选择封面图片（系统图库 / 图片文件夹，JPG/PNG/WEBP）", "", "cover")


func _on_cover_selected(path: String) -> void:
	var img := _load_image_file(path)
	if img == null:
		_set_status("封面读取失败：只支持 PNG/JPG/WEBP", Color(1, 0.55, 0.5))
		return
	var w := img.get_width()
	var h := img.get_height()
	var side := mini(w, h)
	if side <= 0:
		_set_status("封面尺寸异常")
		return
	var crop := img.get_region(Rect2i((w - side) / 2, (h - side) / 2, side, side))
	crop.resize(COVER_SIZE, COVER_SIZE, Image.INTERPOLATE_LANCZOS)
	var out := PROJECTS.path_join(_project_dir).path_join("cover.png")
	if not _write_bytes(out, crop.save_png_to_buffer()):
		_set_status("封面临时文件写入失败")
		return
	_project["cover"] = "cover.png"
	_cover_tex = ImageTexture.create_from_image(crop)
	if is_instance_valid(_preview_cover):
		_preview_cover.texture = _cover_tex
	if is_instance_valid(_cover_name_label):
		_cover_name_label.text = "当前：已上传并裁成 980×980（%s）" % path.get_file()
	_save_project()
	_set_status("封面已更新并裁成 980×980 方形", Color(0.55, 1.0, 0.7))


# ============================ 导入本地 mod ============================

func _choose_import_dir() -> void:
	_open_dialog(FileDialog.FILE_MODE_OPEN_DIR, "选择本地 mod 文件夹（里面要有 config.json）", "", "import")


func _on_import_dir_selected(dir_path: String) -> void:
	var cfg := _read_json(dir_path.path_join("config.json"))
	if cfg.is_empty():
		_set_status("导入失败：这个文件夹里没有 config.json", Color(1, 0.55, 0.5))
		return
	var id := str(cfg.get("mod_name", dir_path.get_file())).strip_edges()
	if id.is_empty():
		id = dir_path.get_file()
	var pid := "import_" + id
	var pdir := PROJECTS.path_join(pid)
	_remove_dir(pdir)
	DirAccess.make_dir_recursive_absolute(pdir)
	var cover_ok := false
	var src_cover := dir_path.path_join("cover.png")
	if FileAccess.file_exists(src_cover):
		var img := _load_image_file(src_cover)
		if img != null:
			var ratio := float(img.get_width()) / maxf(1.0, float(img.get_height()))
			cover_ok = ratio >= COVER_RATIO_MIN and ratio <= COVER_RATIO_MAX
	var readme := ""
	if FileAccess.file_exists(dir_path.path_join("README.md")):
		readme = FileAccess.get_file_as_string(dir_path.path_join("README.md"))
	_project = {
		"type": "import", "mod_id": id, "display_name": str(cfg.get("display_name", id)),
		"author": str(cfg.get("author", "CPY")), "version": str(cfg.get("version", "1.0.0")),
		"description": str(cfg.get("description", "")), "import_source": dir_path,
		"readme": readme, "cover": "", "uploaded_repo": "", "exported": false, "installed": false,
	}
	_project_dir = pid
	_save_project()
	_show_editor()
	_set_status("已读取本地 mod：%s（原目录不会改；请检查封面/说明/校验后一键上架）" % id)
	if not cover_ok:
		_set_status("已读取本地 mod：%s；原封面缺失或不是方形，请上传一张封面再上架" % id, Color(1, 0.75, 0.5))


# ============================ 登录 / 上架 ============================

func _has_token() -> bool:
	return not str(_account.get("token", "")).is_empty()


func _load_account() -> void:
	_account = {}
	var d := _read_json(ACCOUNT_PATH)
	if d is Dictionary:
		_account = d
	if _has_token():
		_account["token"] = str(_account.get("token", ""))


func _save_account() -> void:
	DirAccess.make_dir_recursive_absolute(ROOT)
	_write_json(ACCOUNT_PATH, _account)


func _logout() -> void:
	_device_polling = false
	_account = {}
	if FileAccess.file_exists(ACCOUNT_PATH):
		DirAccess.remove_absolute(ACCOUNT_PATH)
	_set_status("已退出 GitHub 账号（本机登录态已清除）")
	if is_instance_valid(_account_label):
		_account_label.text = "GitHub：未登录"
	_show_modal("login")


func _open_account_modal() -> void:
	_show_modal("login")


func _show_guide_modal() -> void:
	_show_modal("guide")


func _ensure_modal() -> void:
	if is_instance_valid(_modal_layer):
		return
	_modal_layer = CanvasLayer.new()
	_modal_layer.name = "BetterModMaker_Modal"
	_modal_layer.layer = MODAL_Z
	get_tree().root.add_child(_modal_layer)
	var root := Control.new()
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_modal_layer.add_child(root)
	var vs := get_viewport().get_visible_rect().size
	root.position = Vector2.ZERO
	root.size = vs
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(dim)
	dim.position = Vector2.ZERO
	dim.size = vs
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)
	center.position = Vector2.ZERO
	center.size = vs
	_modal_panel = PanelContainer.new()
	_modal_panel.custom_minimum_size = Vector2(760, 420)
	center.add_child(_modal_panel)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.1, 0.16, 0.99)
	sb.border_color = Color(0.45, 0.7, 0.95, 0.4)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(14)
	_modal_panel.add_theme_stylebox_override("panel", sb)


func _close_modal() -> void:
	_device_polling = false
	_device_busy = false
	_device_code = ""
	_device_user_code = ""
	_login_session += 1
	_upload_after_login = false
	_delist_after_login = false
	if is_instance_valid(_modal_layer):
		_modal_layer.queue_free()
	_modal_layer = null
	_modal_panel = null
	_login_status_label = null
	_user_code_label = null
	_login_btn = null
	_modal_kind = ""


func _modal_content() -> VBoxContainer:
	_clear(_modal_panel)
	var m := MarginContainer.new()
	m.add_theme_constant_override("margin_left", 22)
	m.add_theme_constant_override("margin_right", 22)
	m.add_theme_constant_override("margin_top", 16)
	m.add_theme_constant_override("margin_bottom", 14)
	_modal_panel.add_child(m)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	m.add_child(v)
	return v


func _show_modal(kind: String) -> void:
	_modal_kind = kind
	if kind == "login":
		_device_polling = false
		_device_busy = false
		_device_code = ""
		_device_user_code = ""
		_login_session += 1
	_ensure_modal()
	var v := _modal_content()
	if kind == "guide":
		v.add_child(_label("没有 GitHub 账号？看这里！", 28))
		v.add_child(_label("一键上架需要你的 GitHub 账号；注册免费、约 5 分钟，不用信用卡、不用懂 Git/Token。", 16, Color(0.85, 0.92, 1.0), true))
		var txt := "1. 点「去注册 GitHub」打开 github.com/signup。\n2. 填邮箱、密码、用户名（用户名会公开，别用真名/手机号/QQ 号，用拼音+数字）。\n3. 收邮箱验证码，完成人机验证；选 Free（免费），问卷可直接跳过。\n4. 回到这里，点「我已注册，去登录」：浏览器会打开授权页，确认屏幕上的 8 位码，点 Authorize。\n5. 游戏显示「已登录：用户名」后，再点「一键上架」即可；以后不用再登录。\n\n做 mod、试玩、导出 zip 都不需要登录；只有上架需要。"
		v.add_child(_label(txt, 16, Color(0.9, 0.93, 1.0), true))
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", 10)
		v.add_child(r)
		r.add_child(_btn("去注册 GitHub", _open_signup, 170, 44))
		r.add_child(_btn("我已注册，去登录", _guide_to_login, 190, 44))
		r.add_child(_btn("返回", _show_modal.bind("login"), 90, 44))
		r.add_child(_btn("关闭", _close_modal, 90, 44))
		return
	# login
	v.add_child(_label("GitHub 账号（用于一键上架）", 26))
	_login_status_label = _label((("已登录：" + str(_account.get("login", ""))) if _has_token() else "未登录。点「登录 GitHub」，浏览器确认 8 位码即可；不用填 Token。"), 16, Color(0.85, 0.92, 1.0), true)
	v.add_child(_login_status_label)
	_user_code_label = _label("", 34, Color(1.0, 0.9, 0.5))
	v.add_child(_user_code_label)
	_login_btn = _btn("登录 GitHub", _start_device_login, 190, 48, 20)
	v.add_child(_login_btn)
	var link := Button.new()
	link.text = "没有 GitHub 账号？看这里！"
	link.flat = true
	link.focus_mode = Control.FOCUS_NONE
	link.add_theme_font_size_override("font_size", 17)
	link.add_theme_color_override("font_color", Color(0.5, 0.8, 1.0))
	link.add_theme_color_override("font_hover_color", Color(0.75, 0.95, 1.0))
	link.pressed.connect(_show_guide_modal)
	v.add_child(link)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	row.add_child(_btn("打开 GitHub 授权页", _open_device_page, 170, 42, 16))
	row.add_child(_btn("复制 8 位码", _copy_user_code, 110, 42, 16))
	row.add_child(_btn("重新获取登录码", _start_device_login, 135, 42, 16))
	row.add_child(_btn("退出登录", _logout, 96, 42, 16))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	row.add_child(_btn("关闭", _close_modal, 90, 42))
	v.add_child(_label("登录态只存在本机 user://BetterModMaker/account.json，不写进 mod、不写日志；可随时退出或在 GitHub Settings → Applications → Authorized OAuth Apps 撤销。", 13, Color(0.65, 0.72, 0.82), true))


func _open_signup() -> void:
	OS.shell_open("https://github.com/signup")


func _guide_to_login() -> void:
	_show_modal("login")
	if not _device_polling and not _device_busy:
		_start_device_login()


func _open_device_page() -> void:
	OS.shell_open("https://github.com/login/device")


func _copy_user_code() -> void:
	if not _device_user_code.is_empty():
		DisplayServer.clipboard_set(_device_user_code)
		_set_status("已复制 8 位码：" + _device_user_code)
	else:
		_set_status("还没有 8 位码：先点「登录 GitHub」或「重新获取登录码」", Color(1, 0.75, 0.5))


func _http_request_fresh(method: int, url: String, headers: Array, body: String) -> Dictionary:
	var req := HTTPRequest.new()
	req.name = "BetterModMaker_HTTPFresh"
	req.timeout = 25.0
	add_child(req)
	var err := req.request(url, PackedStringArray(headers), method, body)
	if err != OK:
		req.queue_free()
		return {"ok": false, "status": 0, "error": "request error %d" % err, "data": {}}
	var res: Array = await req.request_completed
	if is_instance_valid(req):
		req.queue_free()
	var result: int = int(res[0])
	var code: int = int(res[1])
	var raw: PackedByteArray = res[3]
	var text := raw.get_string_from_utf8()
	var parsed = JSON.parse_string(text)
	var data: Dictionary = parsed if parsed is Dictionary else {}
	if result != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "status": code, "error": "network error %d" % result, "data": data}
	return {"ok": code >= 200 and code < 300, "status": code, "error": str(data.get("message", "")), "data": data}


func _start_device_login() -> void:
	# 每次点击都重新申请一个新码；取消旧的轮询/旧码，避免“上次的码过期/找不到，再点没反应”
	_device_polling = false
	_device_busy = false
	_device_code = ""
	_device_user_code = ""
	_login_session += 1
	var sess := _login_session
	if is_instance_valid(_login_btn):
		_login_btn.disabled = true
	if is_instance_valid(_login_status_label):
		_login_status_label.text = "正在向 GitHub 申请登录码..."
	if is_instance_valid(_user_code_label):
		_user_code_label.text = ""
	var body := "client_id=%s&scope=%s" % [OAUTH_CLIENT_ID.uri_encode(), OAUTH_SCOPE.uri_encode()]
	var resp := await _http_request_fresh(HTTPClient.METHOD_POST, "https://github.com/login/device/code", ["Accept: application/json", "Content-Type: application/x-www-form-urlencoded", "User-Agent: BetterModMaker"], body)
	if sess != _login_session:
		return
	if not is_instance_valid(_login_status_label):
		return
	if not _resp_ok(resp):
		_login_status_label.text = "登录失败：无法连接 GitHub（%s）\n可重试；不登录也能做 mod/导出 zip。" % str(resp.get("error", "network"))
		if is_instance_valid(_login_btn):
			_login_btn.disabled = false
		return
	var d: Dictionary = resp.get("data", {})
	_device_code = str(d.get("device_code", ""))
	_device_user_code = str(d.get("user_code", ""))
	_device_interval = maxf(5.0, float(d.get("interval", 5)))
	_device_next_poll = Time.get_ticks_msec() / 1000.0 + _device_interval
	_device_started_at = Time.get_ticks_msec() / 1000.0
	if _device_code.is_empty() or _device_user_code.is_empty():
		_login_status_label.text = "登录失败：GitHub 没有返回设备码（可重试）。"
		if is_instance_valid(_login_btn):
			_login_btn.disabled = false
		return
	_device_polling = true
	DisplayServer.clipboard_set(_device_user_code)
	_login_status_label.text = "把下面 8 位码填到浏览器 github.com/login/device（已复制）；如果页面提示找不到码，点「重新获取登录码」："
	if is_instance_valid(_user_code_label):
		_user_code_label.text = _device_user_code
	if is_instance_valid(_login_btn):
		_login_btn.disabled = true
	_set_status("已复制 8 位码：" + _device_user_code, Color(0.9, 0.85, 0.6))
	OS.shell_open("https://github.com/login/device")


func _poll_device_token() -> void:
	if not _device_polling or _device_busy:
		return
	if str(_device_code).is_empty():
		_device_polling = false
		return
	if Time.get_ticks_msec() / 1000.0 - _device_started_at > 900.0:
		_device_polling = false
		if is_instance_valid(_login_status_label):
			_login_status_label.text = "登录码已过期：点「重新获取登录码」或「登录 GitHub」。"
		if is_instance_valid(_login_btn):
			_login_btn.disabled = false
		return
	_device_busy = true
	var sess := _login_session
	var body := "client_id=%s&device_code=%s&grant_type=urn:ietf:params:oauth:grant-type:device_code" % [OAUTH_CLIENT_ID.uri_encode(), _device_code.uri_encode()]
	var resp := await _http_request_fresh(HTTPClient.METHOD_POST, "https://github.com/login/oauth/access_token", ["Accept: application/json", "Content-Type: application/x-www-form-urlencoded", "User-Agent: BetterModMaker"], body)
	if sess != _login_session:
		_device_busy = false
		return
	_device_busy = false
	if not _resp_ok(resp):
		if int(resp.get("status", 0)) == 0:
			return
		_device_polling = false
		if is_instance_valid(_login_status_label):
			_login_status_label.text = "登录失败：%s" % str(resp.get("error", "network"))
		if is_instance_valid(_login_btn):
			_login_btn.disabled = false
		return
	var d: Dictionary = resp.get("data", {})
	var err := str(d.get("error", ""))
	if err == "authorization_pending" or err == "slow_down":
		if err == "slow_down":
			_device_interval += 1.0
			_device_next_poll = Time.get_ticks_msec() / 1000.0 + _device_interval
		return
	if err == "expired_token" or err == "access_denied" or not err.is_empty():
		_device_polling = false
		if is_instance_valid(_login_status_label):
			_login_status_label.text = "登录未完成：%s（可点「重新获取登录码」）" % ("你取消了授权" if err == "access_denied" else err)
		if is_instance_valid(_login_btn):
			_login_btn.disabled = false
		return
	var token := str(d.get("access_token", ""))
	if token.is_empty():
		return
	_device_polling = false
	await _finish_login(token)


func _finish_login(token: String) -> void:
	var resp := await _http_request_fresh(HTTPClient.METHOD_GET, "https://api.github.com/user", ["Authorization: Bearer " + token, "Accept: application/vnd.github+json", "User-Agent: BetterModMaker"], "")
	var login := ""
	if _resp_ok(resp):
		login = str(resp.get("data", {}).get("login", ""))
	if login.is_empty():
		login = "github"
	_account = {"login": login, "token": token}
	_save_account()
	if is_instance_valid(_login_status_label):
		_login_status_label.text = "已登录：" + login
	if is_instance_valid(_user_code_label):
		_user_code_label.text = ""
	if is_instance_valid(_account_label):
		_account_label.text = "GitHub：已登录：" + login
	_set_status("GitHub 已登录：" + login, Color(0.55, 1.0, 0.7))
	var do_up := _upload_after_login
	var do_delist := _delist_after_login
	_upload_after_login = false
	_delist_after_login = false
	if do_up:
		_close_modal()
		_do_upload()
	elif do_delist:
		_close_modal()
		_do_delist()


func _on_delist_project_pressed(dir_name: String) -> void:
	var data := _read_json(PROJECTS.path_join(dir_name).path_join("project.json"))
	if data.is_empty():
		_set_status("读取项目失败")
		return
	_project = data
	_project_dir = dir_name
	_show_confirm_delist()


func _on_delist_pressed() -> void:
	_collect_editor()
	_save_project()
	_show_confirm_delist()


func _show_confirm_delist() -> void:
	_ensure_modal()
	_modal_kind = "delist_confirm"
	var v := _modal_content()
	var id := str(_project.get("mod_id", "")).strip_edges()
	var login := str(_account.get("login", "")) if _has_token() else "（未登录）"
	v.add_child(_label("下架模组？", 24))
	v.add_child(_label("仓库：cvmod-%s（账号：%s）" % [id, login], 15, Color(0.9, 0.95, 1.0), true))
	v.add_child(_label("下架 = 把 GitHub 仓库 cvmod-%s 重命名为 archive-%s（不再以 cvmod- 开头，市场列表/搜索里会移除，约 10 分钟刷新）。\n旧安装的玩家不受影响；仓库不会删除，以后重新上架会新建 cvmod-%s。\n如果 GitHub 不支持删除，这是最安全的撤回方式；要彻底删除可之后到 GitHub 手动删 archive 仓库。" % [id, id, id], 13, Color(0.78, 0.85, 0.94), true))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	v.add_child(row)
	row.add_child(_btn("确认下架", _confirm_delist, 110, 40, 15))
	row.add_child(_btn("取消", _close_modal, 90, 40, 15))


func _confirm_delist() -> void:
	_close_modal()
	if not _has_token():
		_delist_after_login = true
		_upload_after_login = false
		_show_modal("login")
		_login_status_label.text = "下架需要登录 GitHub：点「登录 GitHub」授权后自动继续下架；没有账号点下面蓝色链接。"
		return
	_do_delist()


func _do_delist() -> void:
	var project := _project.duplicate(true)
	var id := str(project.get("mod_id", "")).strip_edges()
	var login := str(_account.get("login", ""))
	var token := str(_account.get("token", ""))
	if id.is_empty() or login.is_empty() or token.is_empty():
		_set_status("下架失败：未登录或项目 ID 为空")
		return
	var repo := "cvmod-" + id
	var headers := ["Authorization: Bearer " + token, "Accept: application/vnd.github+json", "User-Agent: BetterModMaker", "Content-Type: application/json"]
	_set_status("正在下架：%s ..." % repo, Color(0.8, 0.9, 1.0))
	var cur := await _http_request(HTTPClient.METHOD_GET, "https://api.github.com/repos/%s/%s" % [login, repo], headers, "")
	if not _resp_ok(cur):
		if int(cur.get("status", 0)) == 404:
			_project["uploaded_repo"] = ""
			_save_project()
			if _screen == "home":
				_refresh_projects()
			_set_status("无需下架：找不到 %s/%s（可能已下架，或不是这个账号上架的）" % [login, repo], Color(1, 0.75, 0.5))
			_show_message("无需下架", "找不到仓库 %s/%s。\n可能它已经下架/改名，或者它是在别的 GitHub 账号上架的。" % [login, repo])
			return
		_set_status("下架失败：读取仓库失败（%s）" % _resp_error(cur), Color(1, 0.55, 0.5))
		_show_message("下架失败", _resp_error(cur))
		return
	var new_name := "archive-" + id
	var body := JSON.stringify({"name": new_name})
	var r := await _http_request(HTTPClient.METHOD_PATCH, "https://api.github.com/repos/%s/%s" % [login, repo], headers, body)
	if not _resp_ok(r) and int(r.get("status", 0)) == 422:
		new_name = "archive-%s-%d" % [id, int(Time.get_unix_time_from_system())]
		r = await _http_request(HTTPClient.METHOD_PATCH, "https://api.github.com/repos/%s/%s" % [login, repo], headers, JSON.stringify({"name": new_name}))
	if not _resp_ok(r):
		_set_status("下架失败：%s" % _resp_error(r), Color(1, 0.55, 0.5))
		_show_message("下架失败", _resp_error(r) + "\n\n也可以在 GitHub 上把 cvmod-%s 改名为 archive-%s（或删除），再回这里点一次下架清理状态。" % [id, id])
		return
	_project["uploaded_repo"] = ""
	_project["delisted_repo"] = "%s/%s" % [login, new_name]
	_save_project()
	if _screen == "home":
		_refresh_projects()
	var url := "https://github.com/%s/%s" % [login, new_name]
	_set_status("已下架：%s → %s（市场约 10 分钟刷新）" % [repo, new_name], Color(0.55, 1.0, 0.7))
	_show_message("已下架", "仓库已从 cvmod-%s 重命名为 %s：\n%s\n\n它不再以 cvmod- 开头，市场列表/搜索会移除（约 10 分钟刷新）；旧安装的玩家不受影响。\n以后重新上架会新建 cvmod-%s 仓库；archive 仓库可留作备份，也可到 GitHub 手动删除。" % [id, new_name, url, id])


func _on_upload_pressed() -> void:
	_collect_editor()
	_save_project()
	var errs := _validate_project(_project)
	if not errs.is_empty():
		_show_message("校验未通过", "\n".join(errs))
		return
	if not _has_token():
		_upload_after_login = true
		_delist_after_login = false
		_show_modal("login")
		_login_status_label.text = "上架需要登录 GitHub：点「登录 GitHub」授权后会继续上架；没有账号点下面蓝色链接。"
		return
	_do_upload()


func _do_upload() -> void:
	var project := _project.duplicate(true)
	var files := _build_files(project)
	if files.is_empty():
		_set_status("生成文件失败")
		return
	var id := str(project.get("mod_id", "")).strip_edges()
	var repo := "cvmod-" + id
	var login := str(_account.get("login", ""))
	var token := str(_account.get("token", ""))
	if login.is_empty() or token.is_empty():
		_set_status("未登录 GitHub")
		return
	_set_status("正在上架：%s ..." % repo, Color(0.8, 0.9, 1.0))
	var repo_info := await _ensure_repo(login, repo, str(project.get("description", "")), token)
	if not repo_info.get("ok", false):
		_set_status("上架失败：%s" % str(repo_info.get("error", "无法创建/读取仓库")), Color(1.0, 0.55, 0.5))
		_show_message("上架失败", str(repo_info.get("error", "无法创建/读取仓库")))
		return
	var uploaded := 0
	var err_msg := ""
	for rel in files.keys():
		var r := await _upload_file(login, repo, rel, files[rel], token)
		if not r.get("ok", false):
			err_msg = "%s：%s" % [rel, str(r.get("error", "上传失败"))]
			break
		uploaded += 1
	if not err_msg.is_empty():
		_set_status("上架失败（已传 %d/%d）：%s" % [uploaded, files.size(), err_msg], Color(1.0, 0.55, 0.5))
		_show_message("上架失败", err_msg)
		return
	_project["uploaded_repo"] = "%s/%s" % [login, repo]
	_save_project()
	var url := "https://github.com/%s/%s" % [login, repo]
	_set_status("上架成功：%s（市场约 10 分钟刷新）" % url, Color(0.55, 1.0, 0.7))
	_show_message("上架成功", "仓库：%s\n市场名：%s\n\n市场约 10 分钟刷新后可见；以后改版本再点「一键上架」会更新同一仓库。" % [url, id])


func _ensure_repo(login: String, repo: String, desc: String, token: String) -> Dictionary:
	var headers := ["Authorization: Bearer " + token, "Accept: application/vnd.github+json", "User-Agent: BetterModMaker", "Content-Type: application/json"]
	var r := await _http_request(HTTPClient.METHOD_GET, "https://api.github.com/repos/%s/%s" % [login, repo], headers, "")
	if _resp_ok(r):
		return {"ok": true}
	if int(r.get("status", 0)) != 404:
		return {"ok": false, "error": "读取仓库失败：%s" % _resp_error(r)}
	var body := JSON.stringify({"name": repo, "description": desc, "private": false, "auto_init": false, "has_issues": false, "has_projects": false, "has_wiki": false})
	var c := await _http_request(HTTPClient.METHOD_POST, "https://api.github.com/user/repos", headers, body)
	if _resp_ok(c):
		return {"ok": true}
	return {"ok": false, "error": "创建仓库失败：%s（token 需要 public_repo 权限）" % _resp_error(c)}


func _upload_file(login: String, repo: String, rel: String, bytes: PackedByteArray, token: String) -> Dictionary:
	var headers := ["Authorization: Bearer " + token, "Accept: application/vnd.github+json", "User-Agent: BetterModMaker", "Content-Type: application/json"]
	var enc := _encode_path(rel)
	var contents_url := "https://api.github.com/repos/%s/%s/contents/%s" % [login, repo, enc]
	var ex := await _http_request(HTTPClient.METHOD_GET, contents_url + "?ref=main", headers, "")
	var sha := ""
	if _resp_ok(ex):
		sha = str(ex.get("data", {}).get("sha", ""))
	elif int(ex.get("status", 0)) != 404:
		return {"ok": false, "error": "读取旧文件失败：%s" % _resp_error(ex)}
	var payload := {"message": "BetterModMaker: update %s" % rel, "content": Marshalls.raw_to_base64(bytes), "branch": "main"}
	if not sha.is_empty():
		payload["sha"] = sha
	var put := await _http_request(HTTPClient.METHOD_PUT, contents_url, headers, JSON.stringify(payload))
	if _resp_ok(put):
		return {"ok": true}
	return {"ok": false, "error": _resp_error(put)}


func _encode_path(rel: String) -> String:
	var parts := rel.split("/")
	var out: Array = []
	for p in parts:
		out.append(str(p).uri_encode())
	return "/".join(out)


func _resp_ok(r: Dictionary) -> bool:
	var st := int(r.get("status", 0))
	return st >= 200 and st < 300


func _resp_error(r: Dictionary) -> String:
	var d: Dictionary = r.get("data", {}) if r.get("data", {}) is Dictionary else {}
	var m := str(d.get("message", ""))
	if m.is_empty():
		m = str(r.get("error", ""))
	if m.is_empty():
		m = "HTTP %s" % str(r.get("status", "?"))
	return m


func _http_request(method: int, url: String, headers: Array, body: String) -> Dictionary:
	if _https == null or not is_instance_valid(_https):
		_https = HTTPRequest.new()
		_https.name = "BetterModMaker_HTTP"
		_https.timeout = 30.0
		add_child(_https)
	var err := _https.request(url, PackedStringArray(headers), method, body)
	if err != OK:
		return {"ok": false, "status": 0, "error": "request error %d" % err, "data": {}}
	var res: Array = await _https.request_completed
	var result: int = int(res[0])
	var code: int = int(res[1])
	var raw: PackedByteArray = res[3]
	var text := raw.get_string_from_utf8()
	var parsed = JSON.parse_string(text)
	var data: Dictionary = parsed if parsed is Dictionary else {}
	if result != HTTPRequest.RESULT_SUCCESS:
		return {"ok": false, "status": code, "error": "network error %d" % result, "data": data}
	return {"ok": code >= 200 and code < 300, "status": code, "error": str(data.get("message", "")), "data": data}


# ============================ 弹窗 ============================

func _show_message(title: String, text: String) -> void:
	_ensure_modal()
	_modal_kind = "message"
	var v := _modal_content()
	v.add_child(_label(title, 26))
	var l := _label(text, 16, Color(0.9, 0.93, 1.0), true)
	l.custom_minimum_size = Vector2(680, 0)
	v.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	row.add_child(_btn("知道了", _close_modal, 110, 42))


# ============================ 文件/图像工具 ============================

func _load_image_file(path: String) -> Image:
	var abs := path
	if path.begins_with("user://") or path.begins_with("res://"):
		abs = ProjectSettings.globalize_path(path)
	var f := FileAccess.open(abs, FileAccess.READ)
	if f == null:
		return null
	var bytes := f.get_buffer(f.get_length())
	f.close()
	if bytes.is_empty():
		return null
	var ext := abs.get_extension().to_lower()
	var img := Image.new()
	var err := ERR_UNAVAILABLE
	if ext == "png":
		err = img.load_png_from_buffer(bytes)
	elif ext in ["jpg", "jpeg"]:
		err = img.load_jpg_from_buffer(bytes)
	elif ext == "webp":
		err = img.load_webp_from_buffer(bytes)
	else:
		err = img.load_png_from_buffer(bytes)
		if err != OK:
			err = img.load_jpg_from_buffer(bytes)
	if err != OK or img.is_empty():
		return null
	return img


func _list_files(root: String) -> Array:
	var out: Array = []
	_walk(root, out)
	return out


func _walk(dir_path: String, out: Array) -> void:
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	for f in d.get_files():
		out.append(dir_path.path_join(f))
	for sub in d.get_directories():
		_walk(dir_path.path_join(sub), out)


func _copy_dir(src: String, dst: String) -> void:
	DirAccess.make_dir_recursive_absolute(dst)
	for f in _list_files(src):
		var rel := _rel_global(f, src)
		var target := dst.path_join(rel)
		DirAccess.make_dir_recursive_absolute(target.get_base_dir())
		var bytes := FileAccess.get_file_as_bytes(f)
		_write_bytes(target, bytes)


func _rel_global(abs_path: String, root: String) -> String:
	var a := abs_path.replace("\\", "/")
	var r := root.replace("\\", "/").trim_suffix("/")
	if a.begins_with(r + "/"):
		return a.substr(r.length() + 1)
	return a.get_file()


func _remove_dir(path: String) -> void:
	if not DirAccess.dir_exists_absolute(path):
		return
	var d := DirAccess.open(path)
	if d == null:
		return
	for f in d.get_files():
		DirAccess.remove_absolute(path.path_join(f))
	for sub in d.get_directories():
		_remove_dir(path.path_join(sub))
	DirAccess.remove_absolute(path)


# ============================ 文件对话框 ============================

func _open_dialog(mode: int, title: String, filt: String, kind: String) -> void:
	_dialog_mode = kind
	if not is_instance_valid(_dialog):
		_dialog = FileDialog.new()
		_dialog.access = FileDialog.ACCESS_FILESYSTEM
		_dialog.file_selected.connect(_on_dialog_file)
		_dialog.dir_selected.connect(_on_dialog_dir)
		_dialog.canceled.connect(_on_dialog_cancel)
		get_tree().root.add_child(_dialog)
	var is_cover := kind == "cover"
	# 封面：用系统原生文件选择器，默认打开 Windows「图片/相册」文件夹；headless 测试时退回内置对话框
	_dialog.use_native_dialog = is_cover and DisplayServer.get_name() != "headless"
	_dialog.file_mode = mode
	_dialog.title = title
	if is_cover:
		_dialog.filters = PackedStringArray([
			"*.png, *.jpg, *.jpeg, *.webp ; 图片文件（PNG/JPG/WEBP）",
			"*.jpg, *.jpeg ; JPG 图片",
			"*.png ; PNG 图片",
			"*.* ; 所有文件",
		])
		var pics := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES)
		if pics.is_empty() or not DirAccess.dir_exists_absolute(pics):
			pics = "D:/"
		_dialog.current_dir = pics
	else:
		_dialog.filters = PackedStringArray([filt]) if not filt.is_empty() else PackedStringArray()
		_dialog.current_dir = "D:/"
	_dialog.popup_centered_ratio(0.72)


func _close_dialog() -> void:
	if is_instance_valid(_dialog):
		_dialog.hide()


func _on_dialog_cancel() -> void:
	_dialog_mode = ""


func _on_dialog_file(path: String) -> void:
	var kind := _dialog_mode
	_dialog_mode = ""
	if kind == "cover":
		_on_cover_selected(path)


func _on_dialog_dir(path: String) -> void:
	var kind := _dialog_mode
	_dialog_mode = ""
	if kind == "import":
		_on_import_dir_selected(path)
