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
const EVENT_KEYS := ["skill", "frame"]
const EVENT_TEXT := ["当按下技能键（Skill）", "当每帧（AI/自动时每帧）"]
const COND_KEYS := ["always", "stage", "not_stage", "opp_score_ge", "own_score_lt", "own_score_ge", "ball_own", "ball_enemy", "ball_high", "ball_low", "ball_speed_ge", "ball_hit_ge", "ball_hit_eq", "on_floor", "in_air", "can_spike", "can_dash", "st_ge", "ball_dist_lt", "is_servicer", "random"]
const COND_TEXT := ["总是", "仅闯关模式", "非闯关模式", "对手分数 ≥ N", "己方分数 < N", "己方分数 ≥ N", "球在本方半场", "球在对方半场", "球高于网", "球低于网", "球速 ≥ N", "触球次数 ≥ N", "触球次数 = N", "我在地面", "我在空中", "我可以扣球", "我可以冲刺", "体力 ≥ N%", "离球距离 < N", "我是发球者", "随机概率 < N%"]
const COND_DEFAULT := {"opp_score_ge": 23, "own_score_lt": 25, "own_score_ge": 25, "ball_speed_ge": 1000, "ball_hit_ge": 2, "ball_hit_eq": 2, "st_ge": 50, "ball_dist_lt": 150, "random": 50}
const COND_NEEDS := ["opp_score_ge", "own_score_lt", "own_score_ge", "ball_speed_ge", "ball_hit_ge", "ball_hit_eq", "st_ge", "ball_dist_lt", "random"]
const ACTION_KEYS := ["set_score", "add_score", "set_score_opp_plus", "set_opp_score", "set_target", "move_left", "move_right", "move_stop", "move_to", "move_under_ball", "move_default", "move_defend", "jump", "dash_left", "dash_right", "dash_up", "dash_down", "dash_ball", "dash_target", "defend_on", "defend_off", "atk_soft", "atk_heavy", "pass", "dig_atk", "dig_defend", "dig_drop", "serve", "cancel_jump", "skill_cd_clear", "heal_st"]
const ACTION_TEXT := ["己方分数设为 N", "己方分数 + N", "己方分数设为 对手 + N", "对方分数设为 N", "关卡目标分设为 N", "向左移动（持续）", "向右移动（持续）", "停下", "移动到 X 坐标 N", "跑到球下方（偏移 N）", "回默认位置（偏移 N）", "防守站位", "跳跃", "向左冲刺", "向右冲刺", "向上冲刺", "向下冲刺", "冲向球", "冲向落点", "张臂防守", "放下手臂", "平扣（Normal）", "重扣（Kill）", "传球（PassBall）", "进攻接球（Atk）", "防守接球（Defend）", "吊球/放小球（DropBall）", "发球（service）", "取消跳跃", "技能冷却清零", "体力回满"]
const ACTION_DEFAULT := {"set_score": 25, "add_score": 1, "set_score_opp_plus": 2, "set_opp_score": 0, "set_target": 5, "move_to": 0, "move_under_ball": 0, "move_default": 0}
const ACTION_NEEDS := ["set_score", "add_score", "set_score_opp_plus", "set_opp_score", "set_target", "move_to", "move_under_ball", "move_default"]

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
var _block_controls: Array = []
var _advanced_check: CheckBox
var _script_edit: TextEdit
var _import_readme: TextEdit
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
var _device_code := ""
var _device_user_code := ""
var _device_interval := 5.0
var _device_next_poll := 0.0
var _device_http: HTTPRequest
var _https: HTTPRequest
var _upload_after_login := false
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
	parent.add_child(_label(text, size, color))


func _open_main() -> void:
	if is_instance_valid(_layer):
		_show_home()
		_layer.visible = true
		return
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
	new_row.add_child(_btn("＋ 新建球员（空）", _new_empty_player, 200, 44))
	new_row.add_child(_btn("＋ 新建球员（Getter 模板）", _new_getter_player, 250, 44))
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
	_new_player("", false)


func _new_getter_player() -> void:
	_new_player("Getter", true)


func _new_player(id: String, getter: bool) -> void:
	var pid := id
	if pid.is_empty():
		pid = "MyPlayer"
		var n := 2
		while DirAccess.dir_exists_absolute(PROJECTS.path_join(pid)):
			pid = "MyPlayer%d" % n
			n += 1
	var p := {
		"type": "player", "mod_id": pid, "display_name": ("Getter" if getter else pid),
		"author": "CPY", "version": "1.0.0", "description": ("闯关模式专用球员 Getter（BetterModMaker 生成）" if getter else "用 BetterModMaker 做的球员"),
		"cover": "", "advanced": false, "uploaded_repo": "", "installed": false, "exported": false,
		"event": "skill",
		"blocks": ([{"cond": "stage", "c1": 0, "action": "set_score", "a1": 25}, {"cond": "opp_score_ge", "c1": 23, "action": "set_score_opp_plus", "a1": 2}] if getter else []),
		"script": "",
	}
	for k in PLAYER_DEFAULTS.keys():
		p[k] = PLAYER_DEFAULTS[k]
	if getter:
		p["cost"] = -1
		p["color"] = "#ffd15c"
		p["outline_color"] = "#5a3300"
	p["script"] = _generate_action_script(p)
	_project = p
	_project_dir = pid
	DirAccess.make_dir_recursive_absolute(PROJECTS.path_join(pid))
	_save_project()
	_show_editor()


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
	_normalize_project(_project)
	_cover_tex = _load_cover_texture(_project_dir, _project)
	_clear(_content)
	var is_import := str(_project.get("type", "player")) == "import"
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_content.add_child(top)
	top.add_child(_btn("← 返回首页", _show_home, 105, 34, 15))
	top.add_child(_label(("导入的本地 mod：" if is_import else "球员：") + str(_project.get("display_name", "")), 21))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(_btn("校验", _on_validate_pressed, 64, 34, 15))
	top.add_child(_btn("保存", _on_save_pressed, 64, 34, 15))
	if not is_import:
		top.add_child(_btn("安装到本机", _on_install_pressed, 100, 34, 15))
	top.add_child(_btn("导出 zip", _on_export_pressed, 86, 34, 15))
	top.add_child(_btn("一键上架", _on_upload_pressed, 92, 34, 15))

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
	col.add_child(_btn("上传封面图片...", _choose_cover_file, 190, 40))
	_cover_name_label = _label(("当前：已上传的封面" if _cover_tex != null else "当前：未上传封面（点左边上传 PNG/JPG/WEBP）"), 14, Color(0.75, 0.82, 0.92), true)
	col.add_child(_cover_name_label)
	col.add_child(_label("上传后会裁剪成 980×980 方形并保存；封面会随 mod 一起导出/上架。", 13, Color(0.6, 0.68, 0.8), true))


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
	_make_row_label(body, "球员卡数值（超出范围校验会标错）")
	var g2 := GridContainer.new()
	g2.columns = 4
	g2.add_theme_constant_override("h_separation", 10)
	g2.add_theme_constant_override("v_separation", 6)
	body.add_child(g2)
	for k in ["cost", "color", "outline_color", "move_speed", "jump_speed", "base_defend_size", "base_atk_range", "spike_force", "set_force", "spike_size", "st_recover_speed", "jump_speed_factor", "base_dash_cd", "st_consume_speed", "set_ball_order", "first_dig_order", "spike_order"]:
		_editor_field(g2, k, STAT_LABELS.get(k, k), str(_project.get(k, PLAYER_DEFAULTS.get(k, ""))))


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


func _normalize_project(p: Dictionary) -> void:
	if p.is_empty():
		return
	if not p.has("event") or not EVENT_KEYS.has(str(p.get("event", "skill"))):
		p["event"] = "skill"
	var raw: Array = p.get("blocks", []) if p.get("blocks", []) is Array else []
	var out: Array = []
	for b in raw:
		if not (b is Dictionary):
			continue
		var cond := str(b.get("cond", "always"))
		if cond == "opp_ge":
			cond = "opp_score_ge"
		if not COND_KEYS.has(cond):
			cond = "always"
		var act := str(b.get("action", b.get("effect", "set_score")))
		if act == "none":
			act = "set_score"
		if not ACTION_KEYS.has(act):
			act = "set_score"
		var c1 := int(b.get("c1", b.get("cond_val", COND_DEFAULT.get(cond, 0))))
		var a1 := int(b.get("a1", b.get("value", ACTION_DEFAULT.get(act, 0))))
		out.append({"cond": cond, "c1": c1, "action": act, "a1": a1})
	p["blocks"] = out


func _cond_label(cond: String, c1: int) -> String:
	var idx := COND_KEYS.find(cond)
	if idx < 0:
		return cond
	var t := str(COND_TEXT[idx])
	if COND_NEEDS.has(cond):
		t = t.replace("N", str(c1))
	return t


func _action_label(act: String, a1: int) -> String:
	var idx := ACTION_KEYS.find(act)
	if idx < 0:
		return act
	var t := str(ACTION_TEXT[idx])
	if ACTION_NEEDS.has(act):
		t = t.replace("N", str(a1))
	return t


func _block_summary(b: Dictionary) -> String:
	var cond := str(b.get("cond", "always"))
	var act := str(b.get("action", "set_score"))
	var cl := _cond_label(cond, int(b.get("c1", 0)))
	var al := _action_label(act, int(b.get("a1", 0)))
	if cond == "always":
		return "总是 → %s" % al
	return "如果 %s，就 %s" % [cl, al]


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
		"random": return "randf() * 100.0 < %d" % c1
	return ""


func _action_lines(act: String, a1: int) -> Array:
	match act:
		"set_score": return ["own.score = %d" % a1]
		"add_score": return ["own.score = int(own.score) + %d" % a1]
		"set_score_opp_plus": return ["own.score = int(other.score) + %d" % a1]
		"set_opp_score": return ["other.score = %d" % a1]
		"set_target": return ["if own.map != null:", "\town.map.singal_target_score = %d" % a1]
		"move_left": return ["player.move_dir = -1"]
		"move_right": return ["player.move_dir = 1"]
		"move_stop": return ["player.move_dir = 0"]
		"move_to": return ["move(%d)" % a1]
		"move_under_ball": return ["move_under_ball(%d)" % a1]
		"move_default": return ["move_default(%d)" % a1]
		"move_defend": return ["move_defend()"]
		"jump": return ["jump(player.jump_force)"]
		"dash_left": return ["dash(Vector2(-1, 0))"]
		"dash_right": return ["dash(Vector2(1, 0))"]
		"dash_up": return ["up_dash()"]
		"dash_down": return ["down_dash()"]
		"dash_ball": return ["dash_ball()"]
		"dash_target": return ["dash_target_ball()"]
		"defend_on": return ["is_defend = true", "player.is_defend_change = true"]
		"defend_off": return ["is_defend = false", "player.is_defend_change = true"]
		"atk_soft": return ["player.atk_rpc(Player.AtkType.Normal)"]
		"atk_heavy": return ["player.atk_rpc(Player.AtkType.Kill)"]
		"pass": return ["dig(Player.DigType.PassBall)"]
		"dig_atk": return ["dig(Player.DigType.Atk)"]
		"dig_defend": return ["dig(Player.DigType.Defend)"]
		"dig_drop": return ["dig(Player.DigType.DropBall)"]
		"serve": return ["service()"]
		"cancel_jump": return ["player.cancel_jump()"]
		"skill_cd_clear": return ["player.skill_cd.stop()"]
		"heal_st": return ["player.st_value = 1.0"]
	return ["pass"]


func _build_blocks(body: VBoxContainer) -> void:
	_make_row_label(body, "技能积木 —— 选触发事件；从积木库添加积木；行内改条件/动作/数值；↑↓ 调顺序；× 删除")
	var ev_row := HBoxContainer.new()
	ev_row.add_theme_constant_override("separation", 8)
	body.add_child(ev_row)
	ev_row.add_child(_label("触发事件：", 15, Color(0.85, 0.9, 1.0)))
	_event_opt = OptionButton.new()
	_event_opt.focus_mode = Control.FOCUS_NONE
	_event_opt.add_theme_font_size_override("font_size", 15)
	for t in EVENT_TEXT:
		_event_opt.add_item(t)
	_event_opt.selected = max(0, EVENT_KEYS.find(str(_project.get("event", "skill"))))
	_event_opt.item_selected.connect(_on_event_changed)
	ev_row.add_child(_event_opt)
	var esp := Control.new()
	esp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ev_row.add_child(esp)
	ev_row.add_child(_btn("积木库 / 可用代码说明", _show_blocks_help, 210, 34, 15))
	var pal1 := HBoxContainer.new()
	pal1.add_theme_constant_override("separation", 8)
	body.add_child(pal1)
	pal1.add_child(_label("条件：", 15, Color(0.85, 0.9, 1.0)))
	_pal_cond = OptionButton.new()
	_pal_cond.focus_mode = Control.FOCUS_NONE
	_pal_cond.add_theme_font_size_override("font_size", 15)
	for t in COND_TEXT:
		_pal_cond.add_item(t)
	_pal_cond.select(0)
	pal1.add_child(_pal_cond)
	pal1.add_child(_label("动作/效果：", 15, Color(0.85, 0.9, 1.0)))
	_pal_action = OptionButton.new()
	_pal_action.focus_mode = Control.FOCUS_NONE
	_pal_action.add_theme_font_size_override("font_size", 15)
	for t in ACTION_TEXT:
		_pal_action.add_item(t)
	_pal_action.select(0)
	pal1.add_child(_pal_action)
	pal1.add_child(_btn("＋ 添加积木", _add_from_palette, 120, 36, 15))
	var pal2 := HBoxContainer.new()
	pal2.add_theme_constant_override("separation", 8)
	body.add_child(pal2)
	pal2.add_child(_label("快捷：", 15, Color(0.85, 0.9, 1.0)))
	pal2.add_child(_btn("＋ 仅闯关：己方=25", _add_block.bind({"cond": "stage", "c1": 0, "action": "set_score", "a1": 25}), 180, 34, 14))
	pal2.add_child(_btn("＋ 对手≥23：己方=对手+2", _add_block.bind({"cond": "opp_score_ge", "c1": 23, "action": "set_score_opp_plus", "a1": 2}), 220, 34, 14))
	pal2.add_child(_btn("＋ 张臂防守", _add_block.bind({"cond": "always", "c1": 0, "action": "defend_on", "a1": 0}), 140, 34, 14))
	pal2.add_child(_btn("＋ 重扣", _add_block.bind({"cond": "always", "c1": 0, "action": "atk_heavy", "a1": 0}), 100, 34, 14))
	_blocks = []
	for b in _project.get("blocks", []):
		if b is Dictionary:
			_blocks.append({"cond": str(b.get("cond", "always")), "c1": int(b.get("c1", 0)), "action": str(b.get("action", "set_score")), "a1": int(b.get("a1", 0))})
	_block_rows.clear()
	_block_controls.clear()
	if _blocks.is_empty():
		body.add_child(_label("还没有积木：用上面的条件 + 动作选好后点「＋ 添加积木」，或点快捷按钮。", 14, Color(0.7, 0.75, 0.85), true))
	for i in range(_blocks.size()):
		body.add_child(_make_block_row(i))
	var adv_row := HBoxContainer.new()
	adv_row.add_theme_constant_override("separation", 10)
	body.add_child(adv_row)
	_advanced_check = CheckBox.new()
	_advanced_check.text = "启用高级脚本（直接改生成的 GDScript；勾上后忽略上面的积木）"
	_advanced_check.focus_mode = Control.FOCUS_NONE
	_advanced_check.button_pressed = bool(_project.get("advanced", false))
	_advanced_check.add_theme_font_size_override("font_size", 15)
	_advanced_check.toggled.connect(_on_advanced_toggled)
	adv_row.add_child(_advanced_check)
	_script_edit = TextEdit.new()
	_script_edit.custom_minimum_size = Vector2(0, 220)
	_script_edit.add_theme_font_size_override("font_size", 14)
	_script_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var shown_script := str(_project.get("script", ""))
	if not bool(_project.get("advanced", false)):
		shown_script = _generate_action_script(_project)
	_script_edit.text = shown_script
	if not bool(_project.get("advanced", false)):
		_script_edit.editable = false
	body.add_child(_script_edit)


func _make_block_row(i: int) -> Control:
	var b: Dictionary = _blocks[i]
	var row := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.10, 0.16, 0.26, 0.95)
	sb.border_color = Color(0.35, 0.6, 0.9, 0.55)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(9)
	row.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	row.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	v.add_child(h)
	h.add_child(_label("%d" % (i + 1), 14, Color(0.6, 0.75, 0.9)))
	var cond := OptionButton.new()
	cond.focus_mode = Control.FOCUS_NONE
	cond.add_theme_font_size_override("font_size", 14)
	for t in COND_TEXT:
		cond.add_item(t)
	cond.selected = max(0, COND_KEYS.find(str(b.get("cond", "always"))))
	h.add_child(cond)
	var c1 := _line(str(int(b.get("c1", 0))), "条件值")
	c1.custom_minimum_size = Vector2(64, 32)
	c1.add_theme_font_size_override("font_size", 14)
	c1.editable = COND_NEEDS.has(str(b.get("cond", "always")))
	h.add_child(c1)
	h.add_child(_label("→", 16, Color(0.7, 0.8, 0.95)))
	var act := OptionButton.new()
	act.focus_mode = Control.FOCUS_NONE
	act.add_theme_font_size_override("font_size", 14)
	for t in ACTION_TEXT:
		act.add_item(t)
	act.selected = max(0, ACTION_KEYS.find(str(b.get("action", "set_score"))))
	h.add_child(act)
	var a1 := _line(str(int(b.get("a1", 0))), "数值")
	a1.custom_minimum_size = Vector2(60, 32)
	a1.add_theme_font_size_override("font_size", 14)
	a1.editable = ACTION_NEEDS.has(str(b.get("action", "set_score")))
	h.add_child(a1)
	h.add_child(_btn("↑", _move_block.bind(i, -1), 32, 32, 13))
	h.add_child(_btn("↓", _move_block.bind(i, 1), 32, 32, 13))
	h.add_child(_btn("×", _remove_block.bind(i), 32, 32, 13))
	var summary := _label(_block_summary(b), 13, Color(0.68, 0.82, 0.96), true)
	v.add_child(summary)
	_block_rows.append(row)
	_block_controls.append({"cond": cond, "c1": c1, "act": act, "a1": a1, "summary": summary})
	cond.item_selected.connect(_on_block_cond_changed.bind(i))
	c1.text_changed.connect(_on_block_c1_changed.bind(i))
	act.item_selected.connect(_on_block_action_changed.bind(i))
	a1.text_changed.connect(_on_block_a1_changed.bind(i))
	return row


func _update_block_summary(i: int) -> void:
	if i < 0 or i >= _block_controls.size():
		return
	var c: Dictionary = _block_controls[i]
	if is_instance_valid(c.get("summary")):
		c["summary"].text = _block_summary(_blocks[i])


func _on_block_cond_changed(sel: int, i: int) -> void:
	if i < 0 or i >= _blocks.size():
		return
	var cond: String = COND_KEYS[clampi(sel, 0, COND_KEYS.size() - 1)]
	_blocks[i]["cond"] = cond
	var c: Dictionary = _block_controls[i]
	if is_instance_valid(c.get("c1")):
		c["c1"].editable = COND_NEEDS.has(cond)
		if COND_NEEDS.has(cond) and not str(c["c1"].text).strip_edges().is_valid_int():
			c["c1"].text = str(int(COND_DEFAULT.get(cond, 0)))
			_blocks[i]["c1"] = int(COND_DEFAULT.get(cond, 0))
	_update_block_summary(i)


func _on_block_action_changed(sel: int, i: int) -> void:
	if i < 0 or i >= _blocks.size():
		return
	var act: String = ACTION_KEYS[clampi(sel, 0, ACTION_KEYS.size() - 1)]
	_blocks[i]["action"] = act
	var c: Dictionary = _block_controls[i]
	if is_instance_valid(c.get("a1")):
		c["a1"].editable = ACTION_NEEDS.has(act)
		if ACTION_NEEDS.has(act) and not str(c["a1"].text).strip_edges().is_valid_int():
			c["a1"].text = str(int(ACTION_DEFAULT.get(act, 0)))
			_blocks[i]["a1"] = int(ACTION_DEFAULT.get(act, 0))
	_update_block_summary(i)


func _on_block_c1_changed(_t: String, i: int) -> void:
	if i < 0 or i >= _blocks.size() or i >= _block_controls.size():
		return
	var c: Dictionary = _block_controls[i]
	if is_instance_valid(c.get("c1")):
		var s := str(c["c1"].text).strip_edges()
		if s.is_valid_int():
			_blocks[i]["c1"] = int(s)
	_update_block_summary(i)


func _on_block_a1_changed(_t: String, i: int) -> void:
	if i < 0 or i >= _blocks.size() or i >= _block_controls.size():
		return
	var c: Dictionary = _block_controls[i]
	if is_instance_valid(c.get("a1")):
		var s := str(c["a1"].text).strip_edges()
		if s.is_valid_int():
			_blocks[i]["a1"] = int(s)
	_update_block_summary(i)


func _read_blocks_from_rows() -> Array:
	var out: Array = []
	for i in range(_block_controls.size()):
		var c: Dictionary = _block_controls[i]
		if not is_instance_valid(c.get("cond")):
			continue
		var cond_i: int = clampi(c["cond"].selected, 0, COND_KEYS.size() - 1)
		var act_i: int = clampi(c["act"].selected, 0, ACTION_KEYS.size() - 1)
		var cond_key: String = COND_KEYS[cond_i]
		var act_key: String = ACTION_KEYS[act_i]
		var cval := 0
		var aval := 0
		if is_instance_valid(c.get("c1")):
			var s := str(c["c1"].text).strip_edges()
			cval = int(s) if s.is_valid_int() else int(COND_DEFAULT.get(cond_key, 0))
		if is_instance_valid(c.get("a1")):
			var s2 := str(c["a1"].text).strip_edges()
			aval = int(s2) if s2.is_valid_int() else int(ACTION_DEFAULT.get(act_key, 0))
		out.append({"cond": cond_key, "c1": cval, "action": act_key, "a1": aval})
	return out


func _stash_blocks() -> void:
	if _block_controls.is_empty():
		return
	_blocks = _read_blocks_from_rows()


func _add_block(b: Dictionary) -> void:
	_collect_editor()
	_blocks.append(b.duplicate())
	_rebuild_editor_blocks()


func _add_from_palette() -> void:
	_collect_editor()
	if _pal_cond == null or _pal_action == null or not is_instance_valid(_pal_cond) or not is_instance_valid(_pal_action):
		return
	var cond: String = COND_KEYS[clampi(_pal_cond.selected, 0, COND_KEYS.size() - 1)]
	var act: String = ACTION_KEYS[clampi(_pal_action.selected, 0, ACTION_KEYS.size() - 1)]
	_blocks.append({"cond": cond, "c1": int(COND_DEFAULT.get(cond, 0)), "action": act, "a1": int(ACTION_DEFAULT.get(act, 0))})
	_rebuild_editor_blocks()


func _remove_block(i: int) -> void:
	_collect_editor()
	if i >= 0 and i < _blocks.size():
		_blocks.remove_at(i)
	_rebuild_editor_blocks()


func _move_block(i: int, dir: int) -> void:
	_collect_editor()
	var j := i + dir
	if i < 0 or j < 0 or i >= _blocks.size() or j >= _blocks.size():
		return
	var tmp = _blocks[i]
	_blocks[i] = _blocks[j]
	_blocks[j] = tmp
	_rebuild_editor_blocks()


func _on_event_changed(sel: int) -> void:
	_collect_editor()
	_project["event"] = EVENT_KEYS[clampi(sel, 0, EVENT_KEYS.size() - 1)]
	if not bool(_project.get("advanced", false)):
		_project["script"] = _generate_action_script(_project)
	_save_project()
	_show_editor()
	_set_status("触发事件已改为：" + str(EVENT_TEXT[clampi(sel, 0, EVENT_TEXT.size() - 1)]))


func _on_advanced_toggled(on: bool) -> void:
	_stash_blocks()
	_project["advanced"] = on
	if on:
		if str(_script_edit.text).strip_edges().is_empty() or str(_project.get("script", "")).strip_edges().is_empty():
			_script_edit.text = _generate_action_script(_project)
		_script_edit.editable = true
	else:
		_script_edit.editable = false
		_script_edit.text = _generate_action_script(_project)


func _rebuild_editor_blocks() -> void:
	# 重建整个编辑器（简单可靠；滚动回到顶部）
	_project["blocks"] = _blocks.duplicate(true)
	if not bool(_project.get("advanced", false)):
		_project["script"] = _generate_action_script(_project)
	_show_editor()
	_set_status("积木已更新（记得保存）")


func _show_blocks_help() -> void:
	_ensure_modal()
	_modal_kind = "blocks"
	var v := _modal_content()
	v.add_child(_label("积木库 / 可用代码说明", 24))
	var lines: Array[String] = []
	lines.append("【触发事件】")
	lines.append("• 当按下技能键（Skill）：按 Skill 键时执行下面的积木（默认）。")
	lines.append("• 当每帧（AI/自动时每帧）：每帧执行，会叠加在原生 AI 之后；慎用扣球/发球/传球（每帧连发）。")
	lines.append("")
	lines.append("【条件（每块积木先判断，再决定执不执行动作）】")
	for i in range(COND_KEYS.size()):
		lines.append("• %s" % str(COND_TEXT[i]))
	lines.append("")
	lines.append("【动作 / 效果】")
	for i in range(ACTION_KEYS.size()):
		lines.append("• %s" % str(ACTION_TEXT[i]))
	lines.append("")
	lines.append("【说明】")
	lines.append("• 条件填 N 的才需要填“条件值”；动作填 N 的才需要填“数值”。")
	lines.append("• 分数/目标分是直接改游戏原生分数，会触发原生过关判定；己方分数设为 25 就是最直接的过关。")
	lines.append("• 移动/冲刺/扣球/传球/接球/发球/张臂都调用游戏原生动作；张臂防守、发球等是否生效取决于当前球权/位置。")
	lines.append("• 高级脚本里可用：player、own、other、ball、LevelManager、own.score、other.score、own.map.singal_target_score、player.move_dir、atk_rpc、dig_rpc 等。")
	lines.append("• 想写积木没覆盖的逻辑，勾“启用高级脚本”直接写 GDScript（仍要过安全校验）。")
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 320)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var lbl := _label("\n".join(lines), 14, Color(0.9, 0.93, 1.0), true)
	lbl.custom_minimum_size = Vector2(690, 0)
	sc.add_child(lbl)
	v.add_child(sc)
	var row := HBoxContainer.new()
	v.add_child(row)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(sp)
	row.add_child(_btn("知道了", _close_modal, 100, 38))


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
		_stash_blocks()
		_project["blocks"] = _blocks.duplicate(true)
		if is_instance_valid(_event_opt):
			_project["event"] = EVENT_KEYS[clampi(_event_opt.selected, 0, EVENT_KEYS.size() - 1)]
		else:
			_project["event"] = str(_project.get("event", "skill"))
		if is_instance_valid(_advanced_check):
			_project["advanced"] = _advanced_check.button_pressed
		if is_instance_valid(_script_edit):
			if bool(_project.get("advanced", false)):
				_project["script"] = str(_script_edit.text)
			else:
				_project["script"] = _generate_action_script(_project)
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

func _generate_action_script(p: Dictionary) -> String:
	var blocks: Array = p.get("blocks", []) if p.get("blocks", []) is Array else []
	var event := str(p.get("event", "skill"))
	var lines: Array[String] = ["extends ActionNode", "## Generated by BetterModMaker（模组工坊）"]
	if event == "frame":
		lines.append("## 当每帧（AI/自动时每帧）触发；叠加在原生 AI 之后。")
		lines.append("")
		lines.append("func _process(delta: float) -> void:")
		lines.append("\tsuper(delta)")
		lines.append("\tif not ai_enabled or player == null or player.team == null:")
		lines.append("\t\treturn")
		lines.append("\tvar own: Team = player.team")
		lines.append("\tvar other: Team = own.other_team")
		lines.append("\tif other == null:")
		lines.append("\t\treturn")
	else:
		lines.append("## 当按下技能键（Skill）触发；只操作自己的队伍。")
		lines.append("")
		lines.append("func skill() -> bool:")
		lines.append("\tif not super():")
		lines.append("\t\treturn false")
		lines.append("\tif player == null or player.team == null:")
		lines.append("\t\treturn false")
		lines.append("\tvar own: Team = player.team")
		lines.append("\tvar other: Team = own.other_team")
		lines.append("\tif other == null:")
		lines.append("\t\treturn false")
	for b in blocks:
		if not (b is Dictionary):
			continue
		var cond := str(b.get("cond", "always"))
		var c1 := int(b.get("c1", 0))
		var act := str(b.get("action", "set_score"))
		var a1 := int(b.get("a1", 0))
		var expr := _cond_expr(cond, c1)
		var act_lines := _action_lines(act, a1)
		if expr.is_empty():
			for al in act_lines:
				lines.append("\t" + str(al))
		else:
			lines.append("\tif %s:" % expr)
			for al in act_lines:
				lines.append("\t\t" + str(al))
	if event != "frame":
		lines.append("\treturn true")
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
	if _blocks.is_empty() and not bool(p.get("advanced", false)):
		errs.append("技能积木是空的：至少加一块，或勾高级脚本自己写")
	var script := str(p.get("script", ""))
	if bool(p.get("advanced", false)):
		if script.strip_edges().is_empty():
			errs.append("高级脚本是空的")
	else:
		script = _generate_action_script(p)
	if script.find("func skill") == -1 and script.find("func _process") == -1:
		errs.append("动作脚本里没有 func skill() 或 func _process(delta)")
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
	_open_dialog(FileDialog.FILE_MODE_OPEN_FILE, "选择封面图片（PNG/JPG/WEBP）", "*.png,*.jpg,*.jpeg,*.webp ; 图片文件", "cover")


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
	row.add_child(_btn("打开 GitHub 授权页", _open_device_page, 200, 42))
	row.add_child(_btn("复制 8 位码", _copy_user_code, 140, 42))
	row.add_child(_btn("退出登录", _logout, 120, 42))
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


func _start_device_login() -> void:
	if _device_polling or _device_busy:
		return
	_device_busy = true
	_login_status_label.text = "正在向 GitHub 申请登录码..."
	var body := "client_id=%s&scope=%s" % [OAUTH_CLIENT_ID.uri_encode(), OAUTH_SCOPE.uri_encode()]
	var resp := await _http_request(HTTPClient.METHOD_POST, "https://github.com/login/device/code", ["Accept: application/json", "Content-Type: application/x-www-form-urlencoded", "User-Agent: BetterModMaker"], body)
	_device_busy = false
	if not _resp_ok(resp):
		_login_status_label.text = "登录失败：无法连接 GitHub（%s）\n可重试；不登录也能做 mod/导出 zip。" % str(resp.get("error", "network"))
		_login_btn.disabled = false
		return
	var d: Dictionary = resp.get("data", {})
	_device_code = str(d.get("device_code", ""))
	_device_user_code = str(d.get("user_code", ""))
	_device_interval = maxf(5.0, float(d.get("interval", 5)))
	_device_next_poll = Time.get_ticks_msec() / 1000.0 + _device_interval
	_device_started_at = Time.get_ticks_msec() / 1000.0
	if _device_code.is_empty() or _device_user_code.is_empty():
		_login_status_label.text = "登录失败：GitHub 没有返回设备码。"
		return
	_device_polling = true
	DisplayServer.clipboard_set(_device_user_code)
	_login_status_label.text = "请在弹出的 GitHub 页面确认这个 8 位码（已复制）："
	_user_code_label.text = _device_user_code
	_login_btn.disabled = true
	OS.shell_open("https://github.com/login/device")


func _poll_device_token() -> void:
	if not _device_polling or _device_busy:
		return
	if str(_device_code).is_empty():
		_device_polling = false
		return
	if Time.get_ticks_msec() / 1000.0 - _device_started_at > 900.0:
		_device_polling = false
		_login_status_label.text = "登录码已过期，请重新点「登录 GitHub」。"
		_login_btn.disabled = false
		return
	_device_busy = true
	var body := "client_id=%s&device_code=%s&grant_type=urn:ietf:params:oauth:grant-type:device_code" % [OAUTH_CLIENT_ID.uri_encode(), _device_code.uri_encode()]
	var resp := await _http_request(HTTPClient.METHOD_POST, "https://github.com/login/oauth/access_token", ["Accept: application/json", "Content-Type: application/x-www-form-urlencoded", "User-Agent: BetterModMaker"], body)
	_device_busy = false
	if not _resp_ok(resp):
		# 网络抖动不算失败，下次再试
		if int(resp.get("status", 0)) == 0:
			return
		_device_polling = false
		_login_status_label.text = "登录失败：%s" % str(resp.get("error", "network"))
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
		_login_status_label.text = "登录未完成：%s（可重新点登录）" % ("你取消了授权" if err == "access_denied" else err)
		_login_btn.disabled = false
		return
	var token := str(d.get("access_token", ""))
	if token.is_empty():
		return
	_device_polling = false
	await _finish_login(token)


func _finish_login(token: String) -> void:
	var resp := await _http_request(HTTPClient.METHOD_GET, "https://api.github.com/user", ["Authorization: Bearer " + token, "Accept: application/vnd.github+json", "User-Agent: BetterModMaker"], "")
	var login := ""
	if _resp_ok(resp):
		login = str(resp.get("data", {}).get("login", ""))
	if login.is_empty():
		login = "github"
	_account = {"login": login, "token": token}
	_save_account()
	if is_instance_valid(_login_status_label):
		_login_status_label.text = "已登录：" + login
	if is_instance_valid(_account_label):
		_account_label.text = "GitHub：已登录：" + login
	_set_status("GitHub 已登录：" + login, Color(0.55, 1.0, 0.7))
	if _upload_after_login:
		_upload_after_login = false
		_close_modal()
		_do_upload()


func _on_upload_pressed() -> void:
	_collect_editor()
	_save_project()
	var errs := _validate_project(_project)
	if not errs.is_empty():
		_show_message("校验未通过", "\n".join(errs))
		return
	if not _has_token():
		_upload_after_login = true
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
		_dialog.use_native_dialog = false
		_dialog.file_selected.connect(_on_dialog_file)
		_dialog.dir_selected.connect(_on_dialog_dir)
		_dialog.canceled.connect(_on_dialog_cancel)
		get_tree().root.add_child(_dialog)
	_dialog.file_mode = mode
	_dialog.title = title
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
