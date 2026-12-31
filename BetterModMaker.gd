extends Node
## BetterModMaker — 模组工坊 v6.1.1（适配赛博排球 0.73.x：0.73.0–0.73.2）
## 类型：球员/角色 · 装扮/饰品/粒子尾迹 · 关卡/挑战(BaseLevel 0.73) · 本地工具/脚本
## + BYOK AI 按类型草稿 + 统一校验/预览/应用/撤销/安装/导出/上架。
## 入口：设置 → Mod → 「模组工坊」。
## GitHub 登录：OAuth Device Flow（8 位码），不填 Token；Client ID 公开，Client Secret 不进 mod。

const TAG := "[BetterModMaker]"
const ROOT := "user://BetterModMaker"
const PROJECTS := "user://BetterModMaker/projects"
const EXPORTS := "user://BetterModMaker/exports"
const BACKUPS := "user://BetterModMaker/backups"
const ACCOUNT_PATH := "user://BetterModMaker/account.json"
const AI_CONFIG_PATH := "user://BetterModMaker/ai_config.json"
const AI_SNAPSHOTS := "user://BetterModMaker/snapshots"
const AI_UI_Z := 112
const AI_HTTP_TIMEOUT := 300.0
const AI_TEST_TIMEOUT := 60.0
const AI_DEFAULT_PROVIDER := "deepseek"
const AI_PROVIDERS := [
	{"id": "deepseek", "name": "DeepSeek（默认）", "base_url": "https://api.deepseek.com", "model": "deepseek-chat"},
	{"id": "openai", "name": "OpenAI", "base_url": "https://api.openai.com/v1", "model": "gpt-4o-mini"},
	{"id": "openrouter", "name": "OpenRouter", "base_url": "https://openrouter.ai/api/v1", "model": "deepseek/deepseek-chat"},
	{"id": "custom", "name": "自定义（OpenAI 兼容）", "base_url": "", "model": ""},
]
# AI 生成的进阶脚本额外禁止：本地文件/环境/敏感配置/系统类反射（比手工高级脚本更严，保护 API key 与 GitHub 登录态）
const AI_EXTRA_HARD := [
	"account.json", "ai_config.json", "BetterModMaker/account",
	"BetterModMaker", "GameCanvs", "_account", "ai_config",
	"OS.", "static var", "static func", "class_name", "@tool",
	"FileAccess", "DirAccess", "ConfigFile", "ResourceLoader.load", "ResourceSaver", "ProjectSettings.",
	"Engine.", "ClassDB.", "JavaScriptBridge", "get_node", "get_tree", "find_child", "get_parent",
	"load(", "preload(",
	"HTTPRequest", "HTTPClient", "WebSocketPeer", "WebSocketMultiplayerPeer",
	"StreamPeerTCP", "StreamPeerTLS", "UDPServer", "PacketPeerUDP",
]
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
const EVENT_KEYS := ["skill", "frame", "atk", "first_dig", "service", "ai", "AI", "second_ball", "AI_atk", "AI_dig", "AI_block", "high_atk", "enemy_third", "ball_hit", "ball_land", "score", "round_start", "round_end"]
const EVENT_TEXT := ["当按下技能键（Skill）", "当每帧（AI/自动时每帧）", "当我的扣球出球（攻击 Buff）", "当该我接一传", "当该我发球", "当 AI 决策 ai()", "当 AI 总控 AI()", "当二传 second_ball()", "当 AI 扣球 AI_atk()", "当 AI 接球 AI_dig()", "当 AI 拦网 AI_block()", "当高球处理 high_atk()", "当对方三触 enemy_third()", "当球被击中/触球", "当球落地", "当分数变化", "当回合开始（发球）", "当回合结束（得分）"]
const EVENT_HELP := {
	"skill": "按 Skill 键（或 AI 调 skill）时执行；func skill()",
	"frame": "每帧执行，叠加在原生 AI 之后；func _process(delta)。注意：覆盖后仍会先调 super(delta) 跑原生 AI",
	"atk": "我的扣球出球瞬间（player_atk_add_force）；用来给球附加 冰/冲击波/狂暴 Buff",
	"first_dig": "轮到我接一传时（first_dig）；可放「自动释放技能」等",
	"service": "轮到我发球时（service）；可放「自动释放技能」等",
	"ai": "AI 在场上的每次决策（func ai()）；默认不跑原生 AI，需要保留就放一块「沿用原生 AI：ai」",
	"AI": "AI 总控（func AI()）；覆盖整个 AI 流程，需要保留就放「沿用原生 AI：AI」",
	"second_ball": "AI 二传时（func second_ball()）；原生逻辑用「沿用原生 AI：second_ball」保留",
	"AI_atk": "AI 决定扣球时（func AI_atk(type)）；原生逻辑用「沿用原生 AI：AI_atk」",
	"AI_dig": "AI 决定接球时（func AI_dig()）；原生逻辑用「沿用原生 AI：AI_dig」",
	"AI_block": "AI 拦网时（func AI_block()）；原生逻辑用「沿用原生 AI：AI_block」",
	"high_atk": "AI 高球处理时（func high_atk(type)）；原生逻辑用「沿用原生 AI：high_atk」",
	"enemy_third": "对方第三触/组织拦网时（func enemy_third()）；原生逻辑用「沿用原生 AI：enemy_third」",
	"ball_hit": "球被击中/触球时（hit_times 变化）；由每帧检测触发",
	"ball_land": "球落地时（is_falled 变 true）；由每帧检测触发",
	"score": "任意一方分数变化时（得分）；由每帧检测触发",
	"round_start": "下一回合开始、球进入发球状态时（is_service 变 true）；由每帧检测触发",
	"round_end": "回合结束/得分时（与 score 同一触发）；由每帧检测触发",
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
const ATTACH_TARGET_KEYS := ["ball", "player", "enemy", "own_team", "enemy_team"]
const ATTACH_TARGET_TEXT := ["球", "我", "对方球员", "我方队伍", "对方队伍"]
const NATIVE_ACTIONS := [
	{"key": "jump", "text": "跳跃 jump(力度)", "expr": "player.jump_force"},
	{"key": "dash", "text": "冲刺 dash(方向 Vector2)", "expr": "Vector2(team_dir, 0)"},
	{"key": "dash_target_ball", "text": "冲刺到球落点 dash_target_ball()", "expr": ""},
	{"key": "dash_ball", "text": "冲向球 dash_ball()", "expr": ""},
	{"key": "up_dash", "text": "向上冲刺 up_dash()", "expr": ""},
	{"key": "down_dash", "text": "向下冲刺 down_dash()", "expr": ""},
	{"key": "dash_team", "text": "向对方半场冲刺 dash_team()", "expr": ""},
	{"key": "dash_jump", "text": "后排助跑冲刺跳 dash_jump()（AI）", "expr": ""},
	{"key": "atk", "text": "扣球/传球 atk_rpc(类型；遵守后排规则)", "expr": "", "types": ["Null", "Normal", "Kill", "HighPass", "HighUnPass"], "default_type": "Normal"},
	{"key": "atk_force", "text": "强制扣球 atk(类型, 无视后排规则·仅单机)", "expr": "", "types": ["Null", "Normal", "Kill", "HighPass", "HighUnPass"], "default_type": "Normal"},
	{"key": "dig", "text": "接球/传球 dig_rpc(类型)", "expr": "", "types": ["Defend", "Atk", "PassBall", "DropBall"], "default_type": "Atk"},
	{"key": "high_atk", "text": "高球处理 high_atk(类型)", "expr": "", "types": ["Null", "Normal", "Kill", "HighPass", "HighUnPass"], "default_type": "Null"},
	{"key": "AI_atk", "text": "原生 AI 扣球 AI_atk(类型)", "expr": "", "types": ["Null", "Normal", "Kill", "HighPass", "HighUnPass"], "default_type": "Null"},
	{"key": "AI_dig", "text": "原生 AI 接球 AI_dig()", "expr": ""},
	{"key": "AI_block", "text": "原生 AI 拦网 AI_block()", "expr": ""},
	{"key": "move", "text": "移动到 x 坐标 move(x)", "expr": "0"},
	{"key": "move_default", "text": "回默认站位 move_default(偏移)", "expr": "0"},
	{"key": "move_under_ball", "text": "移动到球下 move_under_ball(偏移)", "expr": "0"},
	{"key": "move_ball", "text": "移动到球侧 move_ball(偏移)", "expr": "0"},
	{"key": "move_defend", "text": "移动到防守位 move_defend()", "expr": ""},
	{"key": "move_ready_atk", "text": "移动到准备进攻位 move_ready_atk(偏移)", "expr": "0"},
	{"key": "ready_order_atk", "text": "二传准备进攻 ready_order_atk(缓冲)", "expr": "0"},
	{"key": "protect_akter", "text": "保护攻手 protect_akter(偏移)", "expr": "0"},
	{"key": "set_defend", "text": "设置防守姿态 is_defend(布尔)", "expr": "true"},
]
const NATIVE_AI_KEYS := ["ai", "AI", "first_dig", "service", "second_ball", "enemy_third", "high_atk", "AI_atk", "AI_dig", "AI_block"]
const NATIVE_AI_TEXT := ["ai() 决策", "AI() 总控", "first_dig() 一传", "service() 发球", "second_ball() 二传", "enemy_third() 对方三触", "high_atk() 高球", "AI_atk() 扣球", "AI_dig() 接球", "AI_block() 拦网"]
const OBJ_TARGET_KEYS := ["ball", "player", "enemy", "own_team", "enemy_team", "level", "target"]
const OBJ_TARGET_TEXT := ["球", "我", "对方球员", "我方队伍", "对方队伍", "关卡 LevelManager", "效果目标"]
const VISUAL_KIND_KEYS := ["text", "rect", "line", "circle"]
const VISUAL_KIND_TEXT := ["文字 Label", "矩形 ColorRect", "线段 Line2D", "圆 Line2D"]
const VISUAL_PARENT_KEYS := ["map", "ball", "player", "screen"]
const VISUAL_PARENT_TEXT := ["地图（世界坐标）", "球", "我", "屏幕 UI（CanvasLayer 60）"]
const VISUAL_SET_KEYS := ["pos", "color", "text", "width", "visible", "scale", "rotate"]
const VISUAL_SET_TEXT := ["位置 pos", "颜色 modulate/Color", "文字 text", "宽度 width", "可见 visible", "缩放 scale", "旋转 rotate"]
const EFFECT_PHASES := [["on_create", "当创建"], ["on_frame", "每帧"], ["on_end", "结束时"], ["on_attack", "当我的扣球出球"], ["on_touch", "当球触球/被击中"], ["on_land", "当球落地"]]
const EXPR_ALLOWED := ["ball", "player", "own", "other", "target", "delta", "Game", "LevelManager", "Vector2", "Color", "PI", "true", "false", "null", "randf", "randf_range", "randi_range", "abs", "absf", "min", "max", "minf", "maxf", "clamp", "clampf", "sqrt", "sin", "cos", "floor", "ceil", "round", "int", "float", "str", "and", "or", "not", "global_position", "velocity", "speed", "hit_times", "belonging", "is_service", "is_falled", "G", "resistance", "x", "y", "length", "normalized", "distance_to", "direction_to", "move_toward", "lerp", "move_dir", "disabled", "st_value", "color", "score", "id", "players", "map", "singal_target_score", "web_height", "state", "cur_level", "resource_name", "skill_cd", "wait_time", "r", "g", "b", "a", "atker", "is_local", "team", "other_team", "team_dir", "web_dis", "can_spike", "can_dash", "is_on_floor", "is_under_web", "target_position", "is_hit", "final_spike_force", "size", "is_physics_processing", "jump_force", "has", "find", "append", "is_empty", "y_dash_dir", "is_ball_in_team", "is_ball_in_area", "is_target_in", "servicer", "disable", "is_out", "is_in", "block_state", "is_servicer", "is_reaction_over", "ball_dis", "ball_h_dis", "ball_x_dis", "self_ground_size", "can_second_atk", "can_block_spike", "can_parry", "can_dive", "can_air_dig", "can_up_dash", "first_dig_player", "pass_ball_player", "target_team", "is_above_web", "ground_dis"]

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

# ---- AI 助手（BYOK）----
var _ai_config: Dictionary = {}
var _ai_layer: CanvasLayer
var _ai_root: Control
var _ai_panel: PanelContainer
var _ai_content: VBoxContainer
var _ai_view := "chat"
var _ai_messages: Array = []
var _ai_history: Array = []
var _ai_draft: Dictionary = {}
var _ai_draft_reply := ""
var _ai_draft_notes := ""
var _ai_draft_summary := ""
var _ai_draft_valid := false
var _ai_draft_cover_missing := false
var _ai_draft_warnings: Array = []
var _ai_draft_errors: Array = []
var _ai_busy := false
var _ai_testing := false
var _ai_status := ""
var _ai_turn_id := 0
var _ai_http: HTTPRequest
var _ai_stop_requested := false
var _ai_canceling := false
var _ai_chat_project_dir := ""
var _ai_input_text := ""
var _ai_chat_scroll: ScrollContainer
var _ai_input: TextEdit
var _ai_status_label: Label
var _ai_send_btn: Button
var _ai_stop_btn: Button
var _ai_settings_provider: OptionButton
var _ai_settings_base: LineEdit
var _ai_settings_model: LineEdit
var _ai_settings_key: LineEdit
var _ai_settings_allow_adv: CheckBox
var _ai_settings_repair: SpinBox
var _ai_settings_status: Label
var _ai_usage_total := 0
var _ai_last_usage: Dictionary = {}
var _ai_last_snapshot: Dictionary = {}
var _ai_last_snapshot_dir := ""


func apply(_mod_root: String) -> void:
	_booted = true
	_self_root = _mod_root
	process_priority = 1000
	set_process(true)
	_ensure_dirs()
	_load_account()
	_load_ai_config()
	_ensure_settings_button()


func reset() -> void:
	_booted = false
	set_process(false)
	_device_polling = false
	_ai_shutdown()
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
	if FileAccess.file_exists(AI_CONFIG_PATH):
		DirAccess.remove_absolute(AI_CONFIG_PATH)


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
	for d in [ROOT, PROJECTS, EXPORTS, BACKUPS, AI_SNAPSHOTS]:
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
	_content.add_child(_label("通用本地 Mod 工坊：球员（积木/原语/进阶脚本）＋ 本地扩展（聊天面板/快捷短语/背景/标语 HUD/音乐/离线目标分/自定义本地脚本）。上传封面 · 校验 · 安装/导出 · 一键上架", 15, Color(0.7, 0.85, 1.0), true))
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
	new_row.add_child(_btn("＋ 新建球员（空）", _new_empty_player, 180, 44))
	new_row.add_child(_btn("＋ 从模板新建…", _show_template_modal, 180, 44))
	new_row.add_child(_btn("AI 对话做 Mod", _ai_new_project_menu, 180, 44))
	new_row.add_child(_btn("导入本地 mod 上架", _choose_import_dir, 180, 44))
	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_row.add_child(spacer2)
	var type_row := HBoxContainer.new()
	type_row.add_theme_constant_override("separation", 10)
	_content.add_child(type_row)
	type_row.add_child(_btn("＋ 新建装扮饰品（光环/尾迹）", _new_accessory_project.bind("dress"), 250, 44))
	type_row.add_child(_btn("＋ 新建关卡挑战", _new_level_project, 170, 44))
	type_row.add_child(_btn("＋ 新建本地工具", _show_template_modal, 160, 44))
	type_row.add_child(_label("类型：球员/角色 · 装扮/饰品 · 关卡/挑战 · 本地工具", 14, Color(0.75, 0.9, 1.0)))
	_content.add_child(_label("6.0：按 Mod 类型扩展——新增「装扮/饰品」类型（Dress 贴图挂件/头饰/光环、Tail 粒子尾迹、LineTail 飘带拖尾；可自定义贴图或程序化纹样，自动解锁并进游戏配饰栏）与「关卡/挑战」类型（数据驱动 BaseLevel：对手阵容/等级、目标分、局数、难度、通关奖励）。v5 的 7 个本地工具模板保留在「＋ 新建本地工具」。BYOK AI 会按当前类型的资源规范生成草稿，校验/预览后由你应用、上架。", 14, Color(0.65, 0.72, 0.82), true))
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
		_home_projects_box.add_child(_label("还没有作品：点「新建球员」「从模板新建…」（含本地扩展模板）或「AI 对话做 Mod」开始；也可「导入本地 mod 上架」。", 17, Color(0.75, 0.8, 0.9)))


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
	info.add_child(_label("%s  ·  %s  ·  v%s" % [t, _project_kind_label(data), str(data.get("version", "1.0.0"))], 19, Color(1, 1, 1)))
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
	_local_tpl_opt = null
	_local_param_edits.clear()
	_local_asset_label = null
	_mm_canvas = null
	_mm_blocks_scroll = null
	_normalize_project(_project)
	_cover_tex = _load_cover_texture(_project_dir, _project)
	_clear(_content)
	var is_import := str(_project.get("type", "player")) == "import"
	var is_local := _bmm_type(_project) == "local"
	var is_accessory := _bmm_type(_project) == "accessory"
	var is_level := _bmm_type(_project) == "level"
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	_content.add_child(top)
	top.add_child(_btn("← 返回首页", _show_home, 100, 34, 14))
	top.add_child(_label(_v6_editor_title(_project) + str(_project.get("display_name", "")), 21))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(sp)
	top.add_child(_btn("AI 助手", _open_ai_assistant, 76, 34, 14))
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
	elif is_accessory:
		_build_accessory_fields(body)
	elif is_level:
		_build_level_fields(body)
	elif is_local:
		_build_local_fields(body)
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


func _strip_expr_strings(t: String) -> String:
	var out := ""
	var i := 0
	var n := t.length()
	while i < n:
		var ch := t[i]
		if ch == "\"" or ch == "'":
			var q := ch
			i += 1
			while i < n:
				if t[i] == "\\":
					i += 2
					continue
				if t[i] == q:
					i += 1
					break
				i += 1
			out += "\"\""
		else:
			out += ch
			i += 1
	return out


func _split_args(s: String) -> Array:
	var out: Array = []
	var cur := ""
	var depth := 0
	var i := 0
	var n := s.length()
	while i < n:
		var ch := s[i]
		if ch == "\"" or ch == "'":
			var q := ch
			cur += ch
			i += 1
			while i < n:
				cur += s[i]
				if s[i] == "\\" and i + 1 < n:
					i += 1
					cur += s[i]
				elif s[i] == q:
					i += 1
					break
				i += 1
			continue
		if ch in ["(", "[", "{"]:
			depth += 1
		elif ch in [")", "]", "}"]:
			depth = max(0, depth - 1)
		if ch == "," and depth == 0:
			var item := cur.strip_edges()
			if not item.is_empty():
				out.append(item)
			cur = ""
			i += 1
			continue
		cur += ch
		i += 1
	var last := cur.strip_edges()
	if not last.is_empty():
		out.append(last)
	return out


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
	var code := _strip_expr_strings(s)
	var bal := 0
	for ch in code:
		if ch == "(":
			bal += 1
		elif ch == ")":
			bal -= 1
			if bal < 0:
				return "表达式括号不匹配"
	if bal != 0:
		return "表达式括号不匹配"
	var sq := 0
	for ch in code:
		if ch == "[":
			sq += 1
		elif ch == "]":
			sq -= 1
			if sq < 0:
				return "表达式方括号不匹配"
	if sq != 0:
		return "表达式方括号不匹配"
	if code.find(";") != -1 or code.find("\n") != -1:
		return "表达式里不能有 ; 或换行"
	for i in range(code.length()):
		if code[i] == "=":
			var prev := code[i - 1] if i > 0 else ""
			var nxt := code[i + 1] if i + 1 < code.length() else ""
			if not (prev in ["<", ">", "!", "="] or nxt == "="):
				return "表达式里不能有单独的 =（只写值；比较请用 >= <= == !=；赋值用「设置属性」积木）"
	for bad in ["OS.", "OS ", "FileAccess", "DirAccess", "HTTP", "WebSocket", "Engine", "ClassDB", "load(", "preload(", "get_node", "find_child", "queue_free", "free(", "call(", "emit_signal", "get_tree", "rpc", "Net.", "Steam", "ProjectSettings", "ResourceLoader", "ResourceSaver", "JavaScriptBridge"]:
		if code.find(bad) != -1:
			return "表达式里有禁止内容：" + bad
	for ident in _expr_identifiers(code):
		if not EXPR_ALLOWED.has(ident):
			return "表达式里有不认识的词：%s（可用 ball/player/own/other/target/delta、$变量、Vector2/Color、数学/字符串函数、and/or/not 和已列出的属性）" % ident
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
		if ch == "\"" or ch == "'":
			var q := ch
			out += ch
			i += 1
			while i < n:
				out += s[i]
				if s[i] == "\\" and i + 1 < n:
					i += 1
					out += s[i]
				elif s[i] == q:
					i += 1
					break
				i += 1
			continue
		if ch == "$":
			var j := i + 1
			while j < n and "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_".contains(s[j]):
				j += 1
			var nm := s.substr(i + 1, j - i - 1)
			if nm.is_empty():
				out += "$"
				i += 1
			else:
				out += "_mm_vars.get(\"%s\", 0)" % _var_name_safe(nm)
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
		for ph in ["on_create", "on_frame", "on_end", "on_attack", "on_touch", "on_land"]:
			if fx.get(ph, []) is Array:
				var r2 := _remove_stmt_recursive(fx[ph], sid)
				if not r2.is_empty():
					return r2
	var fns: Array = _project.get("functions", []) if _project.get("functions", []) is Array else []
	for fn in fns:
		if fn is Dictionary and fn.get("body", []) is Array:
			var r3 := _remove_stmt_recursive(fn["body"], sid)
			if not r3.is_empty():
				return r3
	return {}


func _effect_param_names(efx: Dictionary) -> Array:
	var out: Array = []
	var raw := str(efx.get("params", ""))
	for part in raw.split(","):
		var nm := part.strip_edges()
		if nm.is_empty():
			continue
		var re := RegEx.new()
		re.compile("^[A-Za-z_][A-Za-z0-9_]*$")
		if re.search(nm) == null:
			continue
		if not out.has(nm):
			out.append(nm)
	return out


func _native_spec(key: String) -> Dictionary:
	for a in NATIVE_ACTIONS:
		if str(a.get("key", "")) == key:
			return a
	return NATIVE_ACTIONS[0]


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
			out["target"] = str(out.get("target", "ball"))
			if not ATTACH_TARGET_KEYS.has(out["target"]):
				out["target"] = "ball"
			out["expr"] = str(out.get("expr", "3")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "3"
			out["args"] = str(out.get("args", "")).strip_edges()
		"native":
			out["opt"] = str(out.get("opt", "jump"))
			var spec := _native_spec(out["opt"])
			out["opt"] = str(spec.get("key", "jump"))
			out["expr"] = str(out.get("expr", spec.get("expr", ""))).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = str(spec.get("expr", ""))
			var types: Array = spec.get("types", [])
			out["opt2"] = str(out.get("opt2", spec.get("default_type", "")))
			if types.is_empty():
				out["opt2"] = ""
			elif not types.has(out["opt2"]):
				out["opt2"] = str(spec.get("default_type", types[0]))
		"native_ai":
			out["opt"] = str(out.get("opt", "ai"))
			if not NATIVE_AI_KEYS.has(out["opt"]):
				out["opt"] = "ai"
		"list_new":
			out["opt"] = _var_name_safe(str(out.get("opt", "list")))
		"list_add":
			out["opt"] = _var_name_safe(str(out.get("opt", "list")))
			out["expr"] = str(out.get("expr", "0")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "0"
		"list_set":
			out["opt"] = _var_name_safe(str(out.get("opt", "list")))
			out["expr"] = str(out.get("expr", "0")).strip_edges()
			out["expr2"] = str(out.get("expr2", "0")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "0"
			if out["expr2"].is_empty():
				out["expr2"] = "0"
		"list_remove":
			out["opt"] = _var_name_safe(str(out.get("opt", "list")))
			out["expr"] = str(out.get("expr", "0")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "0"
		"list_clear":
			out["opt"] = _var_name_safe(str(out.get("opt", "list")))
		"list_foreach":
			out["opt"] = _var_name_safe(str(out.get("opt", "list")))
			out["opt2"] = _var_name_safe(str(out.get("opt2", "item")))
			out["body"] = []
			var arrf = b.get("body", [])
			if arrf is Array:
				for c in arrf:
					if c is Dictionary:
						var nbf := _normalize_stmt(c)
						if not nbf.is_empty():
							out["body"].append(nbf)
		"obj_set":
			out["opt"] = _var_name_safe(str(out.get("opt", "obj")))
			out["target"] = str(out.get("target", "ball"))
			if not OBJ_TARGET_KEYS.has(out["target"]):
				out["target"] = "ball"
		"call_fn":
			out["opt"] = str(out.get("opt", ""))
			out["args"] = str(out.get("args", "")).strip_edges()
		"visual_create":
			out["opt"] = _var_name_safe(str(out.get("opt", "v1")))
			out["target"] = str(out.get("target", "map"))
			if not VISUAL_PARENT_KEYS.has(out["target"]):
				out["target"] = "map"
			out["kind"] = str(out.get("kind", "text"))
			if not VISUAL_KIND_KEYS.has(out["kind"]):
				out["kind"] = "text"
			out["text"] = str(out.get("text", "\"文字\"")).strip_edges()
			if out["text"].is_empty():
				out["text"] = "\"文字\""
			out["color"] = str(out.get("color", "Color(\"#ffcc33\")")).strip_edges()
			if out["color"].is_empty():
				out["color"] = "Color(\"#ffcc33\")"
			out["expr"] = str(out.get("expr", "Vector2(100, 100)")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "Vector2(100, 100)"
			out["expr2"] = str(out.get("expr2", "Vector2(220, 40)")).strip_edges()
			if out["expr2"].is_empty():
				out["expr2"] = "Vector2(220, 40)"
		"visual_set":
			out["opt"] = _var_name_safe(str(out.get("opt", "v1")))
			out["target"] = str(out.get("target", "pos"))
			if not VISUAL_SET_KEYS.has(out["target"]):
				out["target"] = "pos"
			out["expr"] = str(out.get("expr", "Vector2(100, 100)")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "Vector2(100, 100)"
		"visual_delete":
			out["opt"] = _var_name_safe(str(out.get("opt", "v1")))
			out["target"] = str(out.get("target", "one"))
			if out["target"] != "all":
				out["target"] = "one"
		"audio":
			out["expr"] = str(out.get("expr", "\"builtin:ice\"")).strip_edges()
			if out["expr"].is_empty():
				out["expr"] = "\"builtin:ice\""
			out["expr2"] = str(out.get("expr2", "1.0")).strip_edges()
			if out["expr2"].is_empty():
				out["expr2"] = "1.0"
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
	if str(p.get("type", "")) == "local":
		_normalize_local_project(p)
		return
	if str(p.get("type", "")) == "accessory":
		_normalize_accessory_project(p)
		return
	if str(p.get("type", "")) == "level":
		_normalize_level_project(p)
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
	# 自定义效果（6 个阶段 + 参数）
	var effs: Array = []
	var raw_fx: Array = p.get("effects", []) if p.get("effects", []) is Array else []
	for e in raw_fx:
		if not e is Dictionary:
			continue
		var fx := {"id": str(e.get("id", "")), "name": str(e.get("name", "新效果")), "duration": str(e.get("duration", "3")).strip_edges(), "params": str(e.get("params", "")), "on_create": [], "on_frame": [], "on_end": [], "on_attack": [], "on_touch": [], "on_land": []}
		if fx["id"].is_empty():
			fx["id"] = _next_mm_id("fx")
		if fx["duration"].is_empty():
			fx["duration"] = "3"
		for ph in ["on_create", "on_frame", "on_end", "on_attack", "on_touch", "on_land"]:
			var arr = e.get(ph, [])
			if arr is Array:
				for b in arr:
					if b is Dictionary:
						var nb4 := _normalize_stmt(b)
						if not nb4.is_empty():
							fx[ph].append(nb4)
		effs.append(fx)
	p["effects"] = effs
	# 自定义积木函数
	var fns: Array = []
	var raw_fn: Array = p.get("functions", []) if p.get("functions", []) is Array else []
	for f in raw_fn:
		if not f is Dictionary:
			continue
		var fn := {"id": str(f.get("id", "")), "name": str(f.get("name", "我的函数")), "params": str(f.get("params", "")), "body": []}
		if fn["id"].is_empty():
			fn["id"] = _next_mm_id("fn")
		if fn["name"].strip_edges().is_empty():
			fn["name"] = "我的函数"
		var arrb = f.get("body", [])
		if arrb is Array:
			for b in arrb:
				if b is Dictionary:
					var nb5 := _normalize_stmt(b)
					if not nb5.is_empty():
						fn["body"].append(nb5)
		fns.append(fn)
	p["functions"] = fns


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


func _find_function(fid: String) -> Dictionary:
	var fns: Array = _project.get("functions", []) if _project.get("functions", []) is Array else []
	for f in fns:
		if f is Dictionary and str(f.get("id", "")) == fid:
			return f
	return {}


func _stack_list_for(scripts: Array, ref: Dictionary) -> Array:
	var lst: Array = []
	var scope := str(ref.get("scope", ""))
	if scope == "effect":
		var fx := _find_effect(str(ref.get("eid", "")))
		if fx.is_empty():
			return []
		lst = fx.get(str(ref.get("phase", "on_frame")), [])
	elif scope == "func":
		var fn := _find_function(str(ref.get("fid", "")))
		if fn.is_empty():
			return []
		lst = fn.get("body", [])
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
	var scripts: Array = _project.get("scripts", []) if _project.get("scripts", []) is Array else []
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
	_palette_chip(pv, "挂载自定义效果（球/我/对方/队伍）", {"kind": "stmt_new", "stmt": {"type": "attach_fx", "opt": "", "target": "ball", "expr": "3", "args": ""}}, Color(0.15, 0.75, 0.65), "先在上方「自定义效果」里新建效果，再用这块挂上去并设持续时间、参数")
	# 原生动作 / AI
	pv.add_child(_label("▸ 原生动作 / AI（4.1）", 13, Color(1.0, 0.75, 0.55)))
	_palette_chip(pv, "原生动作（跳/扣/接/冲刺/移动…）", {"kind": "stmt_new", "stmt": {"type": "native", "opt": "jump", "opt2": "", "expr": "player.jump_force"}}, Color(0.85, 0.55, 0.3), "点积木上的下拉可选：jump/dash/atk_rpc/dig_rpc/high_atk/AI_atk/AI_dig/AI_block/move 等；调用游戏 ActionNode 原生方法")
	_palette_chip(pv, "沿用原生 AI（super.xxx）", {"kind": "stmt_new", "stmt": {"type": "native_ai", "opt": "ai"}}, Color(0.8, 0.6, 0.35), "在 AI 事件/自定义 AI 里调用超类原生逻辑：ai()/AI()/first_dig()/service()/second_ball()/enemy_third()/AI_atk()/AI_dig()/AI_block()/high_atk()")
	# 数据 / 对象 / 自定义函数
	pv.add_child(_label("▸ 数据（列表 / 对象引用 / 自定义函数）", 13, Color(0.65, 0.85, 1.0)))
	_palette_chip(pv, "新建列表 $list = []", {"kind": "stmt_new", "stmt": {"type": "list_new", "opt": "list"}}, Color(0.3, 0.55, 0.8), "列表存在变量里，用 $list 引用；$list[0]、$list.size()")
	_palette_chip(pv, "列表添加 $list 加入", {"kind": "stmt_new", "stmt": {"type": "list_add", "opt": "list", "expr": "ball.hit_times"}}, Color(0.3, 0.55, 0.8))
	_palette_chip(pv, "列表设第 N 项 = 值", {"kind": "stmt_new", "stmt": {"type": "list_set", "opt": "list", "expr": "0", "expr2": "0"}}, Color(0.3, 0.55, 0.8))
	_palette_chip(pv, "列表删除第 N 项", {"kind": "stmt_new", "stmt": {"type": "list_remove", "opt": "list", "expr": "0"}}, Color(0.3, 0.55, 0.8))
	_palette_chip(pv, "清空列表", {"kind": "stmt_new", "stmt": {"type": "list_clear", "opt": "list"}}, Color(0.3, 0.55, 0.8))
	_palette_chip(pv, "遍历列表（每项存入 $item）", {"kind": "stmt_new", "stmt": {"type": "list_foreach", "opt": "list", "opt2": "item", "body": []}}, Color(0.3, 0.55, 0.8), "把列表每一项依次放进 $item，再执行里面嵌套的积木")
	_palette_chip(pv, "设置对象变量 $obj = 球/我/对方/…", {"kind": "stmt_new", "stmt": {"type": "obj_set", "opt": "obj", "target": "ball"}}, Color(0.35, 0.6, 0.85), "把 球/我/对方球员/我方队伍/对方队伍/关卡/效果目标 存进变量；用 $obj.global_position 等访问")
	_palette_chip(pv, "调用自定义函数（带参数）", {"kind": "stmt_new", "stmt": {"type": "call_fn", "opt": "", "args": ""}}, Color(0.45, 0.55, 0.95), "先在画布上方「自定义函数」里新建；参数用逗号分隔表达式")
	# 视觉 / 音频
	pv.add_child(_label("▸ 视觉 / 音频（4.1）", 13, Color(0.9, 0.65, 1.0)))
	_palette_chip(pv, "创建视觉节点（文字/矩形/线/圆）", {"kind": "stmt_new", "stmt": {"type": "visual_create", "opt": "v1", "kind": "text", "target": "map", "text": "\"文字\"", "color": "Color(\"#ffcc33\")", "expr": "Vector2(100, 100)", "expr2": "Vector2(220, 40)"}}, Color(0.65, 0.45, 0.85), "创建 Label/ColorRect/Line2D，存进变量 $v1；父级可选 地图/球/我/屏幕 UI")
	_palette_chip(pv, "修改视觉节点（位置/颜色/文字/宽度/可见…）", {"kind": "stmt_new", "stmt": {"type": "visual_set", "opt": "v1", "target": "pos", "expr": "Vector2(100, 100)"}}, Color(0.65, 0.45, 0.85))
	_palette_chip(pv, "删除视觉节点", {"kind": "stmt_new", "stmt": {"type": "visual_delete", "opt": "v1", "target": "one"}}, Color(0.65, 0.45, 0.85))
	_palette_chip(pv, "播放音频 / 音效", {"kind": "stmt_new", "stmt": {"type": "audio", "expr": "\"builtin:ice\"", "expr2": "1.0"}}, Color(0.7, 0.45, 0.9), "路径写字符串：内置音效用 \"builtin:ice\" 等（hunter/claw/eater/builder/ice/shooter/shootered）；自定义音频用 \"res://...\" 或 \"user://...\"（ogg/mp3/wav）")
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
	elif str(_mm_active_stack.get("scope", "")) == "func":
		var afn := _find_function(str(_mm_active_stack.get("fid", "")))
		active_desc = "自定义函数：" + str(afn.get("name", "函数"))
	_mm_canvas.add_child(_label("画布 —— 当前点击添加：%s。把左侧积木拖到任意积木栈；拖 ⠿ 移动/嵌套；点绿色条件块改条件。" % active_desc, 13, Color(0.75, 0.82, 0.92), true))
	# 自定义函数区
	_mm_canvas.add_child(_label("自定义函数（4.1·带参数）—— 新建后在这里写积木；事件里用「调用自定义函数」并传参；函数内用 $参数名 取值，可调用原生动作/列表/视觉/音频。", 12, Color(0.7, 0.85, 1.0), true))
	var fh := HBoxContainer.new()
	fh.add_theme_constant_override("separation", 8)
	_mm_canvas.add_child(fh)
	fh.add_child(_btn("＋ 新建函数", _add_func, 100, 32, 13))
	var funcs: Array = _project.get("functions", []) if _project.get("functions", []) is Array else []
	if funcs.is_empty():
		fh.add_child(_label("还没有自定义函数：点「＋ 新建函数」，参数写 a,b；例如做一个「加力拉球」函数，在多个事件里复用。", 11, Color(0.65, 0.78, 0.9), true))
	for fn in funcs:
		if fn is Dictionary:
			_mm_canvas.add_child(_build_func_panel(fn))
	# 自定义效果区
	_mm_canvas.add_child(_label("自定义效果（4.1·参数 + 6 个回调）—— 新建后在「每帧/当创建/结束时/当我的扣球出球/当球触球/当球落地」里拖原语积木；参数在挂载时传入，用 $参数名 引用；事件里用「挂载自定义效果」挂到球/我/对方/队伍。", 12, Color(0.55, 0.95, 0.9), true))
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
	return {"scope": str(ref.get("scope", "")), "hat": str(ref.get("hat", "")), "eid": str(ref.get("eid", "")), "phase": str(ref.get("phase", "")), "fid": str(ref.get("fid", "")), "path": np}


func _expr_edit(value: String, ref: Dictionary, field: String, w: float = 110.0, ph: String = "表达式") -> LineEdit:
	var le := _line(value, ph)
	le.custom_minimum_size = Vector2(w, 30)
	le.add_theme_font_size_override("font_size", 12)
	le.text_changed.connect(_on_stmt_text_changed.bind(ref, field))
	return le


func _build_stmt(st: Dictionary, stack_ref: Dictionary) -> Control:
	var ref := {"scope": str(stack_ref.get("scope", "")), "hat": str(stack_ref.get("hat", "")), "eid": str(stack_ref.get("eid", "")), "phase": str(stack_ref.get("phase", "")), "fid": str(stack_ref.get("fid", "")), "path": (stack_ref.get("path", []) as Array).duplicate() if stack_ref.get("path", []) is Array else [], "id": str(st.get("id", ""))}
	var t := str(st.get("type", "effect"))
	var col := Color(0.3, 0.5, 0.75)
	if t in ["if", "repeat", "repeat_until", "wait", "if_expr"]:
		col = Color(0.55, 0.42, 0.82)
	elif t in ["set_prop", "force", "var_set", "var_add", "attach_fx"]:
		col = Color(0.2, 0.65, 0.62)
	elif t in ["native", "native_ai"]:
		col = Color(0.85, 0.55, 0.3)
	elif t in ["list_new", "list_add", "list_set", "list_remove", "list_clear", "list_foreach", "obj_set", "call_fn"]:
		col = Color(0.3, 0.55, 0.85)
	elif t in ["visual_create", "visual_set", "visual_delete", "audio"]:
		col = Color(0.65, 0.45, 0.85)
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
		"native": drag_label = "原生动作"
		"native_ai": drag_label = "沿用原生 AI"
		"list_new": drag_label = "新建列表"
		"list_add": drag_label = "列表添加"
		"list_set": drag_label = "列表设值"
		"list_remove": drag_label = "列表删除"
		"list_clear": drag_label = "清空列表"
		"list_foreach": drag_label = "遍历列表"
		"obj_set": drag_label = "设置对象变量"
		"call_fn": drag_label = "调用自定义函数"
		"visual_create": drag_label = "创建视觉节点"
		"visual_set": drag_label = "修改视觉节点"
		"visual_delete": drag_label = "删除视觉节点"
		"audio": drag_label = "播放音频"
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
			for tt in ATTACH_TARGET_TEXT:
				to.add_item(str(tt))
			to.selected = max(0, ATTACH_TARGET_KEYS.find(str(st.get("target", "ball"))))
			to.item_selected.connect(_on_stmt_opt_changed.bind(ref, ATTACH_TARGET_KEYS, "target"))
			h.add_child(to)
			h.add_child(_label("持续", 13, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "3")), ref, "expr", 48.0, "秒"))
			h.add_child(_label("秒", 13, Color(0.92, 0.96, 1.0)))
			h.add_child(_label("参数", 12, Color(0.85, 0.9, 0.98)))
			var ae := _expr_edit(str(st.get("args", "")), ref, "args", 70.0, "逗号分隔表达式")
			ae.tooltip_text = "按效果参数顺序传值，逗号分隔；如 800, 0.9；参数可为空"
			h.add_child(ae)
			h.add_child(_del_btn(ref))
		"native":
			h.add_child(_label("原生动作", 13, Color(1.0, 0.9, 0.75)))
			var spec_n := _native_spec(str(st.get("opt", "jump")))
			var na := OptionButton.new()
			na.focus_mode = Control.FOCUS_NONE
			na.add_theme_font_size_override("font_size", 12)
			var nkeys: Array = []
			for a in NATIVE_ACTIONS:
				nkeys.append(str(a.get("key", "")))
				na.add_item(str(a.get("text", "")))
			na.selected = max(0, nkeys.find(str(spec_n.get("key", "jump"))))
			na.item_selected.connect(_on_native_action_changed.bind(ref))
			h.add_child(na)
			var ntypes: Array = spec_n.get("types", [])
			if not ntypes.is_empty():
				var tb := OptionButton.new()
				tb.focus_mode = Control.FOCUS_NONE
				tb.add_theme_font_size_override("font_size", 12)
				for ty in ntypes:
					tb.add_item(str(ty))
				tb.selected = max(0, ntypes.find(str(st.get("opt2", spec_n.get("default_type", ntypes[0])))))
				tb.item_selected.connect(_on_stmt_opt_changed.bind(ref, ntypes, "opt2"))
				h.add_child(tb)
			if not str(spec_n.get("expr", "")).is_empty():
				h.add_child(_label("值", 12, Color(0.85, 0.9, 0.98)))
				h.add_child(_expr_edit(str(st.get("expr", spec_n.get("expr", ""))), ref, "expr", 120.0, "表达式"))
			var spn := Control.new()
			spn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spn)
			h.add_child(_del_btn(ref))
		"native_ai":
			h.add_child(_label("沿用原生 AI", 13, Color(1.0, 0.9, 0.75)))
			var ai_opt := OptionButton.new()
			ai_opt.focus_mode = Control.FOCUS_NONE
			ai_opt.add_theme_font_size_override("font_size", 13)
			for at in NATIVE_AI_TEXT:
				ai_opt.add_item(str(at))
			ai_opt.selected = max(0, NATIVE_AI_KEYS.find(str(st.get("opt", "ai"))))
			ai_opt.tooltip_text = "调用超类 super.<方法>()；在 AI 事件里保留原生行为"
			ai_opt.item_selected.connect(_on_stmt_opt_changed.bind(ref, NATIVE_AI_KEYS, "opt"))
			h.add_child(ai_opt)
			var spa := Control.new()
			spa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spa)
			h.add_child(_del_btn(ref))
		"list_new", "list_clear":
			h.add_child(_label("新建列表" if t == "list_new" else "清空列表", 13, Color(0.85, 0.93, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "list")), ref, "opt", 80.0, "列表名"))
			var spl := Control.new()
			spl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spl)
			h.add_child(_del_btn(ref))
		"list_add":
			h.add_child(_label("列表", 13, Color(0.85, 0.93, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "list")), ref, "opt", 70.0, "列表名"))
			h.add_child(_label("添加", 13, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "0")), ref, "expr", 150.0, "值表达式"))
			var spl2 := Control.new()
			spl2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spl2)
			h.add_child(_del_btn(ref))
		"list_set":
			h.add_child(_label("列表", 13, Color(0.85, 0.93, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "list")), ref, "opt", 64.0, "列表名"))
			h.add_child(_label("第", 12, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "0")), ref, "expr", 42.0, "下标"))
			h.add_child(_label("项 =", 12, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr2", "0")), ref, "expr2", 100.0, "值表达式"))
			var spl3 := Control.new()
			spl3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spl3)
			h.add_child(_del_btn(ref))
		"list_remove":
			h.add_child(_label("列表", 13, Color(0.85, 0.93, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "list")), ref, "opt", 64.0, "列表名"))
			h.add_child(_label("删除第", 12, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("expr", "0")), ref, "expr", 42.0, "下标"))
			h.add_child(_label("项", 12, Color(0.92, 0.96, 1.0)))
			var spl4 := Control.new()
			spl4.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spl4)
			h.add_child(_del_btn(ref))
		"list_foreach":
			h.add_child(_label("遍历列表", 13, Color(0.85, 0.93, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "list")), ref, "opt", 70.0, "列表名"))
			h.add_child(_label("每项存入 $", 12, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt2", "item")), ref, "opt2", 60.0, "变量名"))
			var spf := Control.new()
			spf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spf)
			h.add_child(_del_btn(ref))
			v.add_child(_c_body(_child_ref(ref, "body"), st.get("body", []), "拖积木到这里（列表循环体）"))
		"obj_set":
			h.add_child(_label("变量", 13, Color(0.85, 0.93, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "obj")), ref, "opt", 56.0, "变量名"))
			h.add_child(_label("= 对象", 13, Color(0.92, 0.96, 1.0)))
			var oo := OptionButton.new()
			oo.focus_mode = Control.FOCUS_NONE
			oo.add_theme_font_size_override("font_size", 12)
			for ot in OBJ_TARGET_TEXT:
				oo.add_item(str(ot))
			oo.selected = max(0, OBJ_TARGET_KEYS.find(str(st.get("target", "ball"))))
			oo.item_selected.connect(_on_stmt_opt_changed.bind(ref, OBJ_TARGET_KEYS, "target"))
			h.add_child(oo)
			var spo := Control.new()
			spo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spo)
			h.add_child(_del_btn(ref))
		"call_fn":
			h.add_child(_label("调用函数", 13, Color(0.82, 0.88, 1.0)))
			var fns: Array = _project.get("functions", []) if _project.get("functions", []) is Array else []
			var fids: Array = []
			var fo2 := OptionButton.new()
			fo2.focus_mode = Control.FOCUS_NONE
			fo2.add_theme_font_size_override("font_size", 12)
			for fnn in fns:
				if fnn is Dictionary:
					fids.append(str(fnn.get("id", "")))
					fo2.add_item(str(fnn.get("name", "函数")))
			if fids.is_empty():
				fo2.add_item("（先在上方新建函数）")
				fids.append("")
			elif not fids.has(str(st.get("opt", ""))):
				st["opt"] = fids[0]
			fo2.selected = max(0, fids.find(str(st.get("opt", ""))))
			fo2.item_selected.connect(_on_stmt_opt_changed.bind(ref, fids, "opt"))
			h.add_child(fo2)
			h.add_child(_label("参数", 12, Color(0.85, 0.9, 0.98)))
			var fae := _expr_edit(str(st.get("args", "")), ref, "args", 120.0, "逗号分隔表达式")
			fae.tooltip_text = "按函数参数顺序传值，逗号分隔；如 10, ball.velocity.x"
			h.add_child(fae)
			var spcf := Control.new()
			spcf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spcf)
			h.add_child(_del_btn(ref))
		"visual_create":
			h.add_child(_label("创建视觉", 13, Color(0.93, 0.82, 1.0)))
			var vk := OptionButton.new()
			vk.focus_mode = Control.FOCUS_NONE
			vk.add_theme_font_size_override("font_size", 12)
			for kt in VISUAL_KIND_TEXT:
				vk.add_item(str(kt))
			vk.selected = max(0, VISUAL_KIND_KEYS.find(str(st.get("kind", "text"))))
			vk.item_selected.connect(_on_stmt_opt_changed.bind(ref, VISUAL_KIND_KEYS, "kind"))
			h.add_child(vk)
			h.add_child(_label("变量", 12, Color(0.92, 0.96, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "v1")), ref, "opt", 48.0, "变量名"))
			h.add_child(_label("父级", 12, Color(0.92, 0.96, 1.0)))
			var vp := OptionButton.new()
			vp.focus_mode = Control.FOCUS_NONE
			vp.add_theme_font_size_override("font_size", 12)
			for pt2 in VISUAL_PARENT_TEXT:
				vp.add_item(str(pt2))
			vp.selected = max(0, VISUAL_PARENT_KEYS.find(str(st.get("target", "map"))))
			vp.item_selected.connect(_on_stmt_opt_changed.bind(ref, VISUAL_PARENT_KEYS, "target"))
			h.add_child(vp)
			var spvc := Control.new()
			spvc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spvc)
			h.add_child(_del_btn(ref))
			var h2a := HBoxContainer.new()
			h2a.add_theme_constant_override("separation", 5)
			h2a.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(h2a)
			h2a.add_child(_label("内容", 11, Color(0.85, 0.9, 0.98)))
			h2a.add_child(_expr_edit(str(st.get("text", "\"文字\"")), ref, "text", 120.0, "\"文字\""))
			h2a.add_child(_label("色", 11, Color(0.85, 0.9, 0.98)))
			h2a.add_child(_expr_edit(str(st.get("color", "Color(\"#ffcc33\")")), ref, "color", 100.0, "Color(\"#rrggbb\")"))
			h2a.add_child(_label("位", 11, Color(0.85, 0.9, 0.98)))
			h2a.add_child(_expr_edit(str(st.get("expr", "Vector2(100, 100)")), ref, "expr", 105.0, "Vector2"))
			h2a.add_child(_label("大", 11, Color(0.85, 0.9, 0.98)))
			h2a.add_child(_expr_edit(str(st.get("expr2", "Vector2(220, 40)")), ref, "expr2", 80.0, "Vector2"))
		"visual_set":
			h.add_child(_label("修改视觉", 13, Color(0.93, 0.82, 1.0)))
			h.add_child(_expr_edit(str(st.get("opt", "v1")), ref, "opt", 56.0, "变量名"))
			var vs := OptionButton.new()
			vs.focus_mode = Control.FOCUS_NONE
			vs.add_theme_font_size_override("font_size", 12)
			for stt in VISUAL_SET_TEXT:
				vs.add_item(str(stt))
			vs.selected = max(0, VISUAL_SET_KEYS.find(str(st.get("target", "pos"))))
			vs.item_selected.connect(_on_stmt_opt_changed.bind(ref, VISUAL_SET_KEYS, "target"))
			h.add_child(vs)
			var spvs := Control.new()
			spvs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spvs)
			h.add_child(_del_btn(ref))
			var h2b := HBoxContainer.new()
			h2b.add_theme_constant_override("separation", 5)
			h2b.mouse_filter = Control.MOUSE_FILTER_IGNORE
			v.add_child(h2b)
			h2b.add_child(_label("新值", 11, Color(0.85, 0.9, 0.98)))
			h2b.add_child(_expr_edit(str(st.get("expr", "Vector2(100, 100)")), ref, "expr", 260.0, "Vector2/Color/\"文字\"/数字"))
			h2b.add_child(_label("文字用 \"...\"；颜色用 Color(\"#rrggbb\")", 11, Color(0.65, 0.72, 0.82)))
		"visual_delete":
			h.add_child(_label("删除视觉", 13, Color(0.93, 0.82, 1.0)))
			var vd := OptionButton.new()
			vd.focus_mode = Control.FOCUS_NONE
			vd.add_theme_font_size_override("font_size", 12)
			vd.add_item("这个节点")
			vd.add_item("本效果/事件创建的全部")
			var vdk := ["one", "all"]
			vd.selected = 1 if str(st.get("target", "one")) == "all" else 0
			vd.item_selected.connect(_on_stmt_opt_changed.bind(ref, vdk, "target"))
			h.add_child(vd)
			h.add_child(_label("变量", 12, Color(0.92, 0.96, 1.0)))
			var vde := _expr_edit(str(st.get("opt", "v1")), ref, "opt", 56.0, "变量名")
			h.add_child(vde)
			var spvd := Control.new()
			spvd.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spvd)
			h.add_child(_del_btn(ref))
		"audio":
			h.add_child(_label("播放音频", 13, Color(0.93, 0.82, 1.0)))
			var aue := _expr_edit(str(st.get("expr", "\"builtin:ice\"")), ref, "expr", 190.0, "\"builtin:ice\" 或 \"res://...\"")
			aue.tooltip_text = "字符串表达式：内置音效 \"builtin:hunter/claw/eater/builder/ice/shooter/shootered\"；自定义音频 \"res://...\" 或 \"user://...\" (.ogg/.mp3/.wav)"
			h.add_child(aue)
			h.add_child(_label("音量", 12, Color(0.85, 0.9, 0.98)))
			h.add_child(_expr_edit(str(st.get("expr2", "1.0")), ref, "expr2", 42.0, "1.0"))
			var spau := Control.new()
			spau.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(spau)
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


func _on_native_action_changed(sel: int, ref: Dictionary) -> void:
	var st := _get_stmt_by_ref(ref)
	if st.is_empty():
		return
	var spec: Dictionary = NATIVE_ACTIONS[clampi(sel, 0, NATIVE_ACTIONS.size() - 1)]
	st["opt"] = str(spec.get("key", "jump"))
	st["opt2"] = str(spec.get("default_type", ""))
	st["expr"] = str(spec.get("expr", ""))
	call_deferred("_refresh_workspace")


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
	var fx := {"id": _next_mm_id("fx"), "name": "新效果%d" % n, "duration": "3", "params": "", "on_create": [], "on_frame": [], "on_end": [], "on_attack": [], "on_touch": [], "on_land": []}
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
	h.add_child(_label("参数", 12, Color(0.85, 0.95, 0.95)))
	var pe := _line(str(efx.get("params", "")), "power,factor")
	pe.custom_minimum_size = Vector2(90, 30)
	pe.add_theme_font_size_override("font_size", 12)
	pe.tooltip_text = "参数名用逗号分隔（如 power,factor）；挂载时按顺序传值，效果里用 $power / $factor 引用"
	pe.text_changed.connect(_on_effect_text_changed.bind(eid, "params"))
	h.add_child(pe)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	h.add_child(_btn("设为当前", _set_active_effect_stack.bind(eid, "on_frame"), 78, 28, 12))
	h.add_child(_btn("删除效果", _delete_effect.bind(eid), 78, 28, 12))
	v.add_child(_label("效果内可用：ball/player/own/other/target/delta、$变量、$参数名；可用原语：设置属性/施加力/变量/列表/对象/如果表达式/重复/等待/视觉/音频。参数由「挂载自定义效果」的“参数”输入按顺序传入。", 11, Color(0.68, 0.85, 0.85), true))
	for ph in EFFECT_PHASES:
		var pl := _label(str(ph[1]), 12, Color(0.75, 0.98, 0.9))
		pl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(pl)
		v.add_child(_c_body({"scope": "effect", "eid": eid, "phase": str(ph[0]), "path": []}, efx.get(ph[0], []), "拖原语积木到这里（%s）" % str(ph[1])))
	return panel


func _add_func() -> void:
	var funcs: Array = _project.get("functions", []) if _project.get("functions", []) is Array else []
	if not _project.has("functions") or not (_project.get("functions", []) is Array):
		_project["functions"] = funcs
	var n := funcs.size() + 1
	var fn := {"id": _next_mm_id("fn"), "name": "我的函数%d" % n, "params": "a,b", "body": []}
	funcs.append(fn)
	_project["functions"] = funcs
	_mm_active_stack = {"scope": "func", "fid": str(fn["id"]), "path": []}
	_save_project()
	_refresh_workspace()
	_set_status("已新建自定义函数「%s」：在函数体里写积木，$a/$b 是参数；到事件里点「调用自定义函数」" % fn["name"], Color(0.65, 0.85, 1.0))


func _delete_func(fid: String) -> void:
	var funcs: Array = _project.get("functions", []) if _project.get("functions", []) is Array else []
	for i in range(funcs.size()):
		if funcs[i] is Dictionary and str(funcs[i].get("id", "")) == fid:
			funcs.remove_at(i)
			break
	_project["functions"] = funcs
	if _mm_active_stack is Dictionary and str(_mm_active_stack.get("scope", "")) == "func" and str(_mm_active_stack.get("fid", "")) == fid:
		_mm_active_stack = {"scope": "hat", "hat": _mm_active_hat, "path": []}
	_save_project()
	_refresh_workspace()


func _set_active_func_stack(fid: String) -> void:
	_mm_active_stack = {"scope": "func", "fid": fid, "path": []}
	_refresh_workspace()


func _on_func_text_changed(txt: String, fid: String, field: String) -> void:
	var fn := _find_function(fid)
	if fn.is_empty():
		return
	fn[field] = txt


func _build_func_panel(fn: Dictionary) -> Control:
	var fid := str(fn.get("id", ""))
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.12, 0.22, 0.97)
	sb.border_color = Color(0.55, 0.72, 1.0, 0.8)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(10)
	panel.add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	v.add_child(h)
	h.add_child(_label("自定义函数", 13, Color(0.7, 0.85, 1.0)))
	var ne := _line(str(fn.get("name", "我的函数")), "函数名")
	ne.custom_minimum_size = Vector2(110, 30)
	ne.add_theme_font_size_override("font_size", 13)
	ne.text_changed.connect(_on_func_text_changed.bind(fid, "name"))
	h.add_child(ne)
	h.add_child(_label("参数(逗号)", 12, Color(0.85, 0.95, 1.0)))
	var pe := _line(str(fn.get("params", "")), "a,b")
	pe.custom_minimum_size = Vector2(90, 30)
	pe.add_theme_font_size_override("font_size", 12)
	pe.tooltip_text = "参数名逗号分隔；在函数体里用 $a/$b 引用；调用时按顺序传表达式"
	pe.text_changed.connect(_on_func_text_changed.bind(fid, "params"))
	h.add_child(pe)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(sp)
	h.add_child(_btn("设为当前", _set_active_func_stack.bind(fid), 78, 28, 12))
	h.add_child(_btn("删除函数", _delete_func.bind(fid), 78, 28, 12))
	v.add_child(_label("函数是 ActionNode 的方法：可用原生动作、列表/对象、视觉/音频、自定义效果挂载、调用其它函数；$参数名 取参数；有 wait 会自动 await。", 11, Color(0.72, 0.82, 0.95), true))
	v.add_child(_c_body({"scope": "func", "fid": fid, "path": []}, fn.get("body", []), "拖积木到这里（函数体）"))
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
		elif str(target.get("scope", "")) == "func":
			if _find_function(str(target.get("fid", ""))).is_empty():
				target = {"scope": "hat", "hat": _mm_active_hat, "path": []}
		elif _find_hat(scripts, str(target.get("hat", ""))).is_empty():
			target = {"scope": "hat", "hat": _mm_active_hat, "path": []}
		var st: Dictionary = payload.get("stmt", {}).duplicate(true)
		if str(st.get("type", "")) == "attach_fx" and str(st.get("opt", "")).is_empty():
			var effs: Array = _project.get("effects", []) if _project.get("effects", []) is Array else []
			if not effs.is_empty() and effs[0] is Dictionary:
				st["opt"] = str(effs[0].get("id", ""))
		if str(st.get("type", "")) == "call_fn" and str(st.get("opt", "")).is_empty():
			var fns: Array = _project.get("functions", []) if _project.get("functions", []) is Array else []
			if not fns.is_empty() and fns[0] is Dictionary:
				st["opt"] = str(fns[0].get("id", ""))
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
	return JSON.stringify({"s": str(ref.get("scope", "")), "h": str(ref.get("hat", "")), "e": str(ref.get("eid", "")), "p": str(ref.get("phase", "")), "f": str(ref.get("fid", "")), "path": ref.get("path", [])})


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
	lines.append("【4.1 新原语】")
	lines.append("• 原生动作：jump/dash/dash_target_ball/dash_ball/up_dash/down_dash/dash_team/atk_rpc(Normal/Kill/HighPass/HighUnPass)/dig_rpc(Defend/Atk/PassBall/DropBall)/high_atk/AI_atk/AI_dig/AI_block/move(x)/move_default/…/ready_order_atk/protect_akter/set_defend；直接调用游戏 ActionNode/Player 原生方法。")
	lines.append("• AI 钩子：事件 当 AI 决策 ai()、当 AI 总控 AI()、当二传 second_ball()、当 AI 扣球/接球/拦网、当高球 high_atk()、当对方三触 enemy_third()；默认不跑原生，用「沿用原生 AI（super.xxx）」块保留超类逻辑。")
	lines.append("• 列表/对象：新建列表 $list、添加/设第N项/删除/清空/遍历（每项存 $item）；$list[0]、$list.size()；设置对象变量 $obj = 球/我/对方球员/我方队伍/对方队伍/关卡/效果目标，用 $obj.global_position 等访问。")
	lines.append("• 自定义函数：画布上方「＋ 新建函数」，参数逗号分隔（如 a,b），函数体用 $a/$b；事件里用「调用自定义函数」传参（逗号分隔表达式）；函数是 ActionNode 方法，可用原生动作/列表/视觉/音频/挂效果，有 wait 自动 await。")
	lines.append("• 视觉/音频：创建视觉（文字 Label/矩形 ColorRect/线段 Line2D/圆 Line2D；父级 地图/球/我/屏幕 CanvasLayer 60；变量存节点）、修改（位置/颜色/文字/宽度/可见/缩放/旋转）、删除（节点或全部）；播放音频（内置 \"builtin:hunter/claw/eater/builder/ice/shooter/shootered\"，或 \"res://...\" / \"user://...\" 的 ogg/mp3/wav 路径，音量表达式）。")
	lines.append("• 自定义效果 4.1：参数（逗号分隔，挂载时传值，用 $参数名）；6 个回调：当创建/每帧/结束时/当我的扣球出球/当球触球/当球落地；挂载目标可到 球/我/对方球员/我方队伍/对方队伍（队伍目标时效果节点挂在我身上但仍可访问 target 队伍）。")
	lines.append("• 更多事件：当球被击中/触球（hit_times 变化）、当球落地（is_falled 变 true）、当分数变化、当回合开始（is_service 变 true）、当回合结束（得分；与分数变化同触发）；这些由每个 _process 检测，会与「每帧」事件共存。")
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
	lines.append("【模板来源】模板只来自游戏原版非标准角色（建造者/钩爪/吃豆人/自由人/追击/冰/冲击波/狂暴/射手）+ 空球员 + 规则示例 + 本工坊原创原语示例（减速场/4.1 示例）；不使用玩家自制 mod 当模板。")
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
	if _bmm_type(_project) == "local":
		_local_refresh_adv_state(on)
		return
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
	out.append({"id": "v41_demo", "name": "4.1 示例：原生动作 + AI 钩子 + 列表 + 视觉（原创）", "desc": "4.1 新原语演示：技能时创建屏幕文字/播放音效/跳跃/调用函数/挂效果；AI 事件沿用原生 ai 并靠近球；触球事件把 hit_times 记进列表并更新文字；效果带参数 tag 和触球/落地回调。非原版角色、非玩家 mod。", "mod_id": "MyV41Demo", "cost": 4, "color": "#9fe6ff", "outline": "#1c3f5a", "scripts": [{"event": "skill", "blocks": [{"type": "visual_create", "opt": "v_hud", "target": "screen", "kind": "text", "text": "\"4.1 技能!\"", "color": "Color(\"#9fe6ff\")", "expr": "Vector2(160, 160)", "expr2": "Vector2(300, 36)"}, {"type": "list_new", "opt": "hits"}, {"type": "audio", "expr": "\"builtin:ice\"", "expr2": "1.0"}, {"type": "native", "opt": "jump", "opt2": "", "expr": "player.jump_force"}, {"type": "call_fn", "opt": "fn_rec", "args": "ball.hit_times, 2"}, {"type": "attach_fx", "opt": "fx_touch", "target": "ball", "expr": "4", "args": "\"触球\""}]}, {"event": "ai", "blocks": [{"type": "native_ai", "opt": "ai"}, {"type": "if_expr", "expr": "ball.is_service == false and player.is_on_floor()", "then": [{"type": "native", "opt": "move_under_ball", "opt2": "", "expr": "0"}], "else": []}]}, {"event": "ball_hit", "blocks": [{"type": "list_add", "opt": "hits", "expr": "ball.hit_times"}, {"type": "visual_set", "opt": "v_hud", "target": "text", "expr": "\"触球 \" + str(ball.hit_times)"}]}, {"event": "atk", "blocks": [{"type": "attach_fx", "opt": "fx_touch", "target": "ball", "expr": "4", "args": "\"扣球\""}]}, {"event": "AI_atk", "blocks": [{"type": "native_ai", "opt": "AI_atk"}, {"type": "var_add", "opt": "n", "expr": "1"}]}], "effects": [{"id": "fx_touch", "name": "触球提示", "duration": "4", "params": "tag", "on_create": [], "on_frame": [], "on_attack": [{"type": "audio", "expr": "\"builtin:ice\"", "expr2": "0.6"}], "on_touch": [{"type": "visual_create", "opt": "v_touch", "target": "screen", "kind": "text", "text": "str($tag) + \" 触球!\"", "color": "Color(\"#ffdd55\")", "expr": "Vector2(160, 210)", "expr2": "Vector2(320, 32)"}, {"type": "audio", "expr": "\"builtin:claw\"", "expr2": "0.8"}], "on_land": [{"type": "visual_set", "opt": "v_touch", "target": "text", "expr": "\"落地!\""}], "on_end": [{"type": "visual_delete", "opt": "v_touch", "target": "one"}]}], "functions": [{"id": "fn_rec", "name": "记录与提示", "params": "n,limit", "body": [{"type": "var_set", "opt": "cur", "expr": "$n + $limit"}, {"type": "if_expr", "expr": "$cur > 3", "then": [{"type": "audio", "expr": "\"builtin:shooter\"", "expr2": "0.6"}], "else": []}]}]})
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
		"functions": [],
		"readme": "",
		"script": "",
	}
	var fx_list: Array = []
	for fe in def.get("effects", []):
		if not fe is Dictionary:
			continue
		var ne := {"id": str(fe.get("id", "")), "name": str(fe.get("name", "效果")), "duration": str(fe.get("duration", "3")), "params": str(fe.get("params", "")), "on_create": [], "on_frame": [], "on_end": [], "on_attack": [], "on_touch": [], "on_land": []}
		if ne["id"].is_empty():
			ne["id"] = _next_mm_id("fx")
		for ph in ["on_create", "on_frame", "on_end", "on_attack", "on_touch", "on_land"]:
			for b in fe.get(ph, []):
				if b is Dictionary:
					var nb := _normalize_stmt(b)
					if not nb.is_empty():
						ne[ph].append(nb)
		fx_list.append(ne)
	p["effects"] = fx_list
	var fn_list: Array = []
	for ff in def.get("functions", []):
		if not ff is Dictionary:
			continue
		var nf := {"id": str(ff.get("id", "")), "name": str(ff.get("name", "我的函数")), "params": str(ff.get("params", "")), "body": []}
		if nf["id"].is_empty():
			nf["id"] = _next_mm_id("fn")
		for b in ff.get("body", []):
			if b is Dictionary:
				var nbf := _normalize_stmt(b)
				if not nbf.is_empty():
					nf["body"].append(nbf)
		fn_list.append(nf)
	p["functions"] = fn_list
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
	var p := {"scripts": [], "effects": [], "functions": []}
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
		var ne := {"id": str(fe.get("id", "fx")), "name": str(fe.get("name", "效果")), "duration": str(fe.get("duration", "3")), "params": str(fe.get("params", "")), "on_create": [], "on_frame": [], "on_end": [], "on_attack": [], "on_touch": [], "on_land": []}
		for ph in ["on_create", "on_frame", "on_end", "on_attack", "on_touch", "on_land"]:
			for b in fe.get(ph, []):
				if b is Dictionary:
					var nb2 := _normalize_stmt(b)
					if not nb2.is_empty():
						ne[ph].append(nb2)
		p["effects"].append(ne)
	for ff in def.get("functions", []):
		if not ff is Dictionary:
			continue
		var nf := {"id": str(ff.get("id", "fn")), "name": str(ff.get("name", "我的函数")), "params": str(ff.get("params", "")), "body": []}
		for b in ff.get("body", []):
			if b is Dictionary:
				var nbf2 := _normalize_stmt(b)
				if not nbf2.is_empty():
					nf["body"].append(nbf2)
		p["functions"].append(nf)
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
		"v41_demo": ["4.1 原创示例（不是原版角色，也不是玩家 mod）：原生动作 + AI 钩子 + 列表 + 自定义函数 + 视觉/音频 + 效果回调。", "事件 skill：MMTools.visual_create 创建屏幕文字 v_hud（文字/颜色/位置/大小）；新建列表 hits；MMTools.audio_play 播放内置 ice；原生动作 jump(player.jump_force)；await _mm_fn_fn_rec(ball.hit_times, 2) 调用自定义函数；_mm_attach_fx_fx_touch(4, \"ball\", [\"触球\"]) 挂载带参数的效果。", "事件 ai：原生 super.ai() 兜底 + 条件表达式（非发球且在地面）→ 原生动作 move_under_ball(0)。", "事件 ball_hit（每帧检测 hit_times 变化）：列表 hits 添加 ball.hit_times；更新屏幕文字 v_hud 为 \"触球 N\"。", "事件 atk：挂载效果 fx_touch 到球，参数 \"扣球\"；事件 AI_atk：原生 super.AI_atk() + 变量 n 增加 1。", "效果 fx_touch（参数 tag，持续 4 秒）：on_attack 播 ice；on_touch 创建屏幕文字 str($tag)+\" 触球!\" 并播 claw；on_land 把文字改成 \"落地!\"；on_end 删除 v_touch。", "函数 fn_rec(n, limit)：var cur = $n + $limit；若 $cur > 3 则播 shooter。", "生成脚本使用 MMTools 静态工具类（列表/对象解析/视觉/音频）、ActionNode 原生方法、super.xxx() 原生 AI 兜底和 6 阶段效果内部类。"],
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
	v.add_child(_label("从模板新建（球员 / 本地扩展）", 24))
	v.add_child(_label("上半区是球员模板（积木/动作脚本）；下半区是无需服务器的本地扩展模板（聊天/背景/界面/音乐/离线规则/通用脚本）。", 14, Color(0.8, 0.87, 0.96), true))
	v.add_child(_label("▸ 球员模板（拖积木、改参数或高级 ActionNode 脚本）", 16, Color(1.0, 0.85, 0.45)))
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
	list.add_child(HSeparator.new())
	list.add_child(_label("▸ 本地扩展模板（纯本机、无需服务器；参数可在编辑器继续改，或让 AI 帮你改）", 16, Color(0.55, 0.92, 1.0), true))
	for ld in _local_template_defs():
		var lrow := HBoxContainer.new()
		lrow.add_theme_constant_override("separation", 8)
		list.add_child(lrow)
		var lb0 := _btn("说明", _show_local_template_info.bind(str(ld.get("id", ""))), 68, 36, 13)
		lb0.tooltip_text = "查看这个本地模板的作用、参数和生成的代码"
		lrow.add_child(lb0)
		lrow.add_child(_btn("新建", _template_pick.bind(str(ld.get("id", ""))), 70, 36, 14))
		var lv := VBoxContainer.new()
		lv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lrow.add_child(lv)
		lv.add_child(_label(str(ld.get("name", "")) + "　〔" + str(ld.get("category", "")) + "〕", 15, Color(1.0, 0.92, 0.7)))
		lv.add_child(_label(str(ld.get("desc", "")), 12, Color(0.75, 0.82, 0.92), true))
	v.add_child(sc)
	var row2 := HBoxContainer.new()
	v.add_child(row2)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_child(sp)
	row2.add_child(_btn("关闭", _close_modal, 90, 36))


func _template_pick(tid: String) -> void:
	_close_modal()
	if tid.begins_with("local_"):
		_new_local_project(tid)
	else:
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
	if _bmm_type(_project) == "local":
		_collect_local_fields()
		_cover_tex = _load_cover_texture(_project_dir, _project)
		return
	if _bmm_type(_project) == "accessory" or _bmm_type(_project) == "level":
		_v6_collect_fields()
		_cover_tex = _load_cover_texture(_project_dir, _project)
		return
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


func _func_param_names(params: String) -> Array:
	var out: Array = []
	var reserved := ["own", "other", "target", "delta", "player", "ball", "team", "self", "type"]
	for part in params.split(","):
		var nm := part.strip_edges()
		if nm.is_empty():
			continue
		var re := RegEx.new()
		re.compile("^[A-Za-z_][A-Za-z0-9_]*$")
		if re.search(nm) == null or reserved.has(nm):
			continue
		if not out.has(nm):
			out.append(nm)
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


func _native_lines(action: String, opt2: String, expr: String) -> Array:
	var e := _expr_to_gd(expr)
	match action:
		"jump": return ["jump(float(%s))" % e]
		"dash": return ["dash(%s)" % e]
		"dash_target_ball": return ["dash_target_ball()"]
		"dash_ball": return ["dash_ball()"]
		"up_dash": return ["up_dash()"]
		"down_dash": return ["down_dash()"]
		"dash_team": return ["dash_team()"]
		"dash_jump": return ["dash_jump()"]
		"atk": return ["player.atk_rpc(Player.AtkType.%s)" % opt2]
		"atk_force": return ["player.atk(Player.AtkType.%s, true)" % opt2]
		"dig": return ["player.dig_rpc(Player.DigType.%s)" % opt2]
		"high_atk": return ["high_atk(Player.AtkType.%s)" % opt2]
		"AI_atk": return ["AI_atk(Player.AtkType.%s)" % opt2]
		"AI_dig": return ["AI_dig()"]
		"AI_block": return ["AI_block()"]
		"move": return ["move(float(%s))" % e]
		"move_default": return ["move_default(int(float(%s)))" % e]
		"move_under_ball": return ["move_under_ball(int(float(%s)))" % e]
		"move_ball": return ["move_ball(int(float(%s)))" % e]
		"move_defend": return ["move_defend()"]
		"move_ready_atk": return ["move_ready_atk(int(float(%s)))" % e]
		"ready_order_atk": return ["await ready_order_atk(int(float(%s)))" % e]
		"protect_akter": return ["protect_akter(int(float(%s)))" % e]
		"set_defend": return ["is_defend = bool(%s)" % e]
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
				lines.append(ind + "_mm_vars[\"%s\"] = float(_mm_vars.get(\"%s\", 0)) + float(%s)" % [vn2, vn2, ve2])
			"native":
				for nl in _native_lines(str(st.get("opt", "jump")), str(st.get("opt2", "")), str(st.get("expr", ""))):
					lines.append(ind + str(nl))
			"native_ai":
				lines.append(ind + "super.%s()" % str(st.get("opt", "ai")))
			"list_new":
				lines.append(ind + "MMTools.list_new(_mm_vars, \"%s\")" % _var_name_safe(str(st.get("opt", "list"))))
			"list_add":
				lines.append(ind + "MMTools.list_add(_mm_vars, \"%s\", %s)" % [_var_name_safe(str(st.get("opt", "list"))), _expr_to_gd(str(st.get("expr", "0")))])
			"list_set":
				lines.append(ind + "MMTools.list_set(_mm_vars, \"%s\", int(float(%s)), %s)" % [_var_name_safe(str(st.get("opt", "list"))), _expr_to_gd(str(st.get("expr", "0"))), _expr_to_gd(str(st.get("expr2", "0")))])
			"list_remove":
				lines.append(ind + "MMTools.list_remove(_mm_vars, \"%s\", int(float(%s)))" % [_var_name_safe(str(st.get("opt", "list"))), _expr_to_gd(str(st.get("expr", "0")))])
			"list_clear":
				lines.append(ind + "MMTools.list_clear(_mm_vars, \"%s\")" % _var_name_safe(str(st.get("opt", "list"))))
			"list_foreach":
				counter[0] += 1
				var ln := "%d" % counter[0]
				var lname := _var_name_safe(str(st.get("opt", "list")))
				var iname := _var_name_safe(str(st.get("opt2", "item")))
				lines.append(ind + "for _mm_li%s in MMTools.list_items(_mm_vars, \"%s\"):" % [ln, lname])
				lines.append(ind + "\t_mm_vars[\"%s\"] = _mm_li%s" % [iname, ln])
				var lbody := _emit_mm_statements(st.get("body", []), depth + 1, helpers, counter)
				if lbody.is_empty():
					lines.append(ind + "\tpass")
				else:
					lines.append_array(lbody)
			"obj_set":
				lines.append(ind + "_mm_vars[\"%s\"] = MMTools.resolve_obj(\"%s\", self)" % [_var_name_safe(str(st.get("opt", "obj"))), str(st.get("target", "ball"))])
			"call_fn":
				var fid := _safe_id(str(st.get("opt", "")))
				if fid.is_empty():
					lines.append(ind + "pass")
				else:
					var raw_args := _split_args(str(st.get("args", "")))
					for ai in range(raw_args.size()):
						raw_args[ai] = _expr_to_gd(str(raw_args[ai]))
					lines.append(ind + "await _mm_fn_%s(%s)" % [fid, ", ".join(PackedStringArray(raw_args))])
			"visual_create":
				lines.append(ind + "MMTools.visual_create(_mm_vars, _mm_owned, self, \"%s\", \"%s\", \"%s\", %s, %s, %s, %s)" % [_var_name_safe(str(st.get("opt", "v1"))), str(st.get("kind", "text")), str(st.get("target", "map")), _expr_to_gd(str(st.get("text", "\"文字\""))), _expr_to_gd(str(st.get("color", "Color(\"#ffcc33\")"))), _expr_to_gd(str(st.get("expr", "Vector2(100, 100)"))), _expr_to_gd(str(st.get("expr2", "Vector2(220, 40)")))])
			"visual_set":
				lines.append(ind + "MMTools.visual_set(_mm_vars, \"%s\", \"%s\", %s)" % [_var_name_safe(str(st.get("opt", "v1"))), str(st.get("target", "pos")), _expr_to_gd(str(st.get("expr", "Vector2(100, 100)")))])
			"visual_delete":
				var vdel := "\"\"" if str(st.get("target", "one")) == "all" else "\"%s\"" % _var_name_safe(str(st.get("opt", "v1")))
				lines.append(ind + "MMTools.visual_delete(_mm_vars, _mm_owned, %s)" % vdel)
			"audio":
				lines.append(ind + "MMTools.audio_play(self, str(%s), float(%s))" % [_expr_to_gd(str(st.get("expr", "\"builtin:ice\""))), _expr_to_gd(str(st.get("expr2", "1.0")))])
			"attach_fx":
				var eid := _safe_id(str(st.get("opt", "")))
				var dur := _expr_to_gd(str(st.get("expr", "3")))
				var tk := str(st.get("target", "ball"))
				if not ATTACH_TARGET_KEYS.has(tk):
					tk = "ball"
				var raw_fa := _split_args(str(st.get("args", "")))
				for fi in range(raw_fa.size()):
					raw_fa[fi] = _expr_to_gd(str(raw_fa[fi]))
				var args_s := "[" + ", ".join(PackedStringArray(raw_fa)) + "]"
				if eid.is_empty():
					lines.append(ind + "pass")
				else:
					lines.append(ind + "_mm_attach_fx_%s(float(%s), \"%s\", %s)" % [eid, dur, tk, args_s])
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
	var own_other := ["\tvar own: Team = player.team", "\tvar other: Team = own.other_team", "\tif other == null:", "\t\treturn"]
	match event:
		"frame":
			return []
		"atk":
			lines.append("func player_atk_add_force(type: Player.AtkType, force: BaseForce) -> void:")
			lines.append("\tsuper(type, force)")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
			lines.append("\t_mm_notify_fx(\"on_attack\")")
		"first_dig":
			lines.append("func first_dig() -> void:")
			lines.append("\tsuper()")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"service":
			lines.append("func service() -> void:")
			lines.append("\tsuper()")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"ai":
			lines.append("func ai() -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"AI":
			lines.append("func AI() -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"second_ball":
			lines.append("func second_ball() -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"enemy_third":
			lines.append("func enemy_third() -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"AI_atk":
			lines.append("func AI_atk(type: Player.AtkType = Player.AtkType.Null) -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
			lines.append("\t_mm_vars[\"type\"] = type")
		"high_atk":
			lines.append("func high_atk(type: Player.AtkType = Player.AtkType.Null) -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
			lines.append("\t_mm_vars[\"type\"] = type")
		"AI_dig":
			lines.append("func AI_dig() -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"AI_block":
			lines.append("func AI_block() -> void:")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn")
			lines.append_array(own_other)
		"skill":
			lines.append("func skill() -> bool:")
			lines.append("\tif not super():")
			lines.append("\t\treturn false")
			lines.append("\tif player == null or player.team == null:")
			lines.append("\t\treturn false")
			lines.append("\tvar own: Team = player.team")
			lines.append("\tvar other: Team = own.other_team")
			lines.append("\tif other == null:")
			lines.append("\t\treturn false")
		_:
			return []
	var body := _emit_mm_statements(blocks, 1, helpers, counter)
	if body.is_empty():
		lines.append("\tpass")
	else:
		lines.append_array(body)
	if event == "skill":
		lines.append("\treturn true")
	lines.append("")
	return lines


func _append_block(lines: Array, blocks: Array, depth: int, helpers: Dictionary, counter: Array) -> void:
	var b := _emit_mm_statements(blocks, depth, helpers, counter)
	if b.is_empty():
		var ind := ""
		for i in range(depth):
			ind += "\t"
		lines.append(ind + "pass")
	else:
		lines.append_array(b)


func _mm_build_process(frame_blocks: Array, poll_blocks: Dictionary, helpers: Dictionary) -> Array:
	var counter := [0]
	var lines: Array = [
		"func _process(delta: float) -> void:",
		"\tsuper(delta)",
		"\tif player == null or player.team == null:",
		"\t\treturn",
		"\tvar own: Team = player.team",
		"\tvar other: Team = own.other_team",
		"\tif other == null:",
		"\t\treturn",
	]
	var has_poll := false
	for k in ["ball_hit", "ball_land", "score", "round_start", "round_end"]:
		if poll_blocks.has(k):
			has_poll = true
			break
	if has_poll:
		lines.append("\tif not _mm_poll_ready:")
		lines.append("\t\t_mm_poll_ready = true")
		lines.append("\t\t_mm_prev_hit = ball.hit_times if is_instance_valid(ball) else -1")
		lines.append("\t\t_mm_prev_falled = ball.is_falled if is_instance_valid(ball) else false")
		lines.append("\t\t_mm_prev_service = ball.is_service if is_instance_valid(ball) else false")
		lines.append("\t\t_mm_prev_own = own.score")
		lines.append("\t\t_mm_prev_other = other.score")
	_append_block(lines, frame_blocks, 1, helpers, counter)
	if has_poll:
		lines.append("\tif is_instance_valid(ball):")
		lines.append("\t\tif ball.hit_times != _mm_prev_hit:")
		lines.append("\t\t\t_mm_prev_hit = ball.hit_times")
		lines.append("\t\t\tif not ball.is_service:")
		_append_block(lines, poll_blocks.get("ball_hit", []), 4, helpers, counter)
		lines.append("\t\tif ball.is_falled and not _mm_prev_falled:")
		_append_block(lines, poll_blocks.get("ball_land", []), 3, helpers, counter)
		lines.append("\t\t_mm_prev_falled = ball.is_falled")
		lines.append("\t\tif ball.is_service and not _mm_prev_service:")
		_append_block(lines, poll_blocks.get("round_start", []), 3, helpers, counter)
		lines.append("\t\t_mm_prev_service = ball.is_service")
		lines.append("\tif own.score != _mm_prev_own or other.score != _mm_prev_other:")
		lines.append("\t\t_mm_prev_own = own.score")
		lines.append("\t\t_mm_prev_other = other.score")
		_append_block(lines, poll_blocks.get("score", []), 2, helpers, counter)
		_append_block(lines, poll_blocks.get("round_end", []), 2, helpers, counter)
	lines.append("")
	return lines


func _gen_effect_class(efx: Dictionary, helpers: Dictionary) -> Array:
	var eid := _safe_id(str(efx.get("id", "")))
	if eid.is_empty():
		return []
	var out: Array = []
	var counter := [0]
	var pnames := _effect_param_names(efx)
	out.append("")
	out.append("class MMEffect_%s extends Node:" % eid)
	out.append("\tvar player: Player")
	out.append("\tvar ball: Ball")
	out.append("\tvar own: Team")
	out.append("\tvar other: Team")
	out.append("\tvar target = null")
	out.append("\tvar delta: float = 0.0")
	out.append("\tvar _mm_vars: Dictionary = {}")
	out.append("\tvar _mm_owned: Array = []")
	out.append("\tvar _mm_elapsed: float = 0.0")
	out.append("\tvar _mm_duration: float = 3.0")
	out.append("\tvar _mm_done: bool = false")
	out.append("\tvar host_action: Node")
	out.append("\tvar _mm_last_hit: int = -1")
	out.append("\tvar _mm_was_falled: bool = false")
	out.append("\tfunc setup(p: Player, b: Ball, o: Team, ot: Team, t, d: float, args: Array = []) -> void:")
	out.append("\t\tplayer = p")
	out.append("\t\tball = b")
	out.append("\t\town = o")
	out.append("\t\tother = ot")
	out.append("\t\ttarget = t")
	out.append("\t\t_mm_duration = d")
	out.append("\t\t_mm_last_hit = b.hit_times if is_instance_valid(b) else -1")
	out.append("\t\t_mm_was_falled = b.is_falled if is_instance_valid(b) else false")
	var pidx := 0
	for pn in pnames:
		out.append("\t\t_mm_vars[\"%s\"] = args[%d] if args.size() > %d else null" % [pn, pidx, pidx])
		pidx += 1
	out.append("\tfunc _ready() -> void:")
	out.append("\t\tif is_instance_valid(host_action):")
	out.append("\t\t\thost_action._mm_fx.append(self)")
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
	out.append("\t\tif is_instance_valid(ball):")
	out.append("\t\t\tif ball.hit_times != _mm_last_hit:")
	out.append("\t\t\t\t_mm_last_hit = ball.hit_times")
	out.append("\t\t\t\tif not ball.is_service:")
	out.append("\t\t\t\t\tmm_event(\"on_touch\")")
	out.append("\t\t\tif ball.is_falled and not _mm_was_falled:")
	out.append("\t\t\t\tmm_event(\"on_land\")")
	out.append("\t\t\t_mm_was_falled = ball.is_falled")
	out.append("\t\tif _mm_done:")
	out.append("\t\t\treturn")
	var of := _emit_mm_statements(efx.get("on_frame", []), 2, helpers, counter)
	if of.is_empty():
		out.append("\t\tpass")
	else:
		out.append_array(of)
	out.append("\t\tif _mm_duration > 0.0 and _mm_elapsed >= _mm_duration:")
	out.append("\t\t\t_finish()")
	out.append("\tfunc mm_event(phase: String) -> void:")
	out.append("\t\tif _mm_done:")
	out.append("\t\t\treturn")
	out.append("\t\tmatch phase:")
	for item in [["on_attack", efx.get("on_attack", [])], ["on_touch", efx.get("on_touch", [])], ["on_land", efx.get("on_land", [])]]:
		out.append("\t\t\t\"%s\":" % str(item[0]))
		var cb := _emit_mm_statements(item[1], 4, helpers, counter)
		if cb.is_empty():
			out.append("\t\t\t\tpass")
		else:
			out.append_array(cb)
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
	out.append("\t\tif is_instance_valid(host_action):")
	out.append("\t\t\thost_action._mm_fx.erase(self)")
	out.append("\t\tfor _vn in _mm_owned:")
	out.append("\t\t\tif is_instance_valid(_vn):")
	out.append("\t\t\t\t_vn.queue_free()")
	out.append("\t\t_mm_owned.clear()")
	out.append("")
	out.append("func _mm_attach_fx_%s(duration: float, target_kind: String = \"ball\", args: Array = []) -> void:" % eid)
	out.append("\tvar tgt = null")
	out.append("\tmatch target_kind:")
	out.append("\t\t\"player\":")
	out.append("\t\t\ttgt = player if is_instance_valid(player) else null")
	out.append("\t\t\"enemy\":")
	out.append("\t\t\ttgt = MMTools.resolve_obj(\"enemy\", self)")
	out.append("\t\t\"own_team\":")
	out.append("\t\t\ttgt = player.team if player != null and player.team != null else null")
	out.append("\t\t\"enemy_team\":")
	out.append("\t\t\ttgt = player.team.other_team if player != null and player.team != null else null")
	out.append("\t\t_:")
	out.append("\t\t\ttgt = ball if is_instance_valid(ball) else null")
	out.append("\tif tgt == null:")
	out.append("\t\treturn")
	out.append("\tvar pteam = player.team if player != null else null")
	out.append("\tvar oteam = pteam.other_team if pteam != null else null")
	out.append("\tvar host: Node = tgt if (tgt is Node and not (tgt is Team)) else (player if is_instance_valid(player) else null)")
	out.append("\tif host == null:")
	out.append("\t\treturn")
	out.append("\tvar fx := MMEffect_%s.new()" % eid)
	out.append("\tfx.host_action = self")
	out.append("\tfx.setup(player, ball, pteam, oteam, tgt, maxf(duration, 0.05), args)")
	out.append("\thost.add_child(fx)")
	out.append("")
	return out


func _generate_action_script(p: Dictionary) -> String:
	var scripts: Array = p.get("scripts", []) if p.get("scripts", []) is Array else []
	var effects: Array = p.get("effects", []) if p.get("effects", []) is Array else []
	var functions: Array = p.get("functions", []) if p.get("functions", []) is Array else []
	var helpers := {"pull_self": false, "shoot": false, "time_stop": false, "eat_ball": false, "build_wall": false, "follow_line": false}
	var lines: Array[String] = ["extends ActionNode", "## Generated by BetterModMaker（模组工坊）v6.1.1（适配 0.73.x）", "## 多事件 + AI 钩子 + 原生动作 + 表达式/变量/列表/对象 + 自定义效果/Buff + 节点/音频原语；由「积木画布」生成。", "", "var _mm_vars: Dictionary = {}", "var _mm_owned: Array = []", "var _mm_fx: Array = []", "var _mm_poll_ready := false", "var _mm_prev_hit := -1", "var _mm_prev_falled := false", "var _mm_prev_service := false", "var _mm_prev_own := -1", "var _mm_prev_other := -1"]
	var seen_events := {}
	var poll_keys := ["ball_hit", "ball_land", "score", "round_start", "round_end"]
	var frame_blocks: Array = []
	var poll_blocks: Dictionary = {}
	for h in scripts:
		if not (h is Dictionary):
			continue
		var ev := str(h.get("event", "skill"))
		if not EVENT_KEYS.has(ev) or seen_events.has(ev):
			continue
		seen_events[ev] = true
		if ev == "frame":
			frame_blocks = h.get("blocks", []) if h.get("blocks", []) is Array else []
		elif poll_keys.has(ev):
			poll_blocks[ev] = h.get("blocks", []) if h.get("blocks", []) is Array else []
		else:
			lines.append("")
			var fn := _mm_event_func(ev, h.get("blocks", []) if h.get("blocks", []) is Array else [], helpers)
			for l in fn:
				lines.append(str(l))
	if not frame_blocks.is_empty() or not poll_blocks.is_empty():
		lines.append_array(_mm_build_process(frame_blocks, poll_blocks, helpers))
		# 基类 ActionNode 默认只在 AI 状态跑 _process；这里要保证「每帧」和球触球/落地/分数/回合轮询在手动操作时也运行
		lines.append("func _ready() -> void:")
		lines.append("\tsuper()")
		lines.append("\tset_process(true)")
		lines.append("")
		lines.append("func OnStateChange(_value: Player.State) -> void:")
		lines.append("\tset_process(true)")
		lines.append("")
	var any_on_attack := false
	for fx in effects:
		if fx is Dictionary and not (fx.get("on_attack", []) as Array).is_empty():
			any_on_attack = true
			break
	if any_on_attack and not seen_events.has("atk"):
		lines.append("func player_atk_add_force(type: Player.AtkType, force: BaseForce) -> void:")
		lines.append("\tsuper(type, force)")
		lines.append("\tif player == null or player.team == null:")
		lines.append("\t\treturn")
		lines.append("\t_mm_notify_fx(\"on_attack\")")
		lines.append("")
	lines.append("func _mm_notify_fx(phase: String) -> void:")
	lines.append("\tfor fx in _mm_fx.duplicate():")
	lines.append("\t\tif is_instance_valid(fx) and fx.has_method(\"mm_event\"):")
	lines.append("\t\t\tfx.mm_event(phase)")
	lines.append("")
	lines.append("func _exit_tree() -> void:")
	lines.append("\tfor n in _mm_owned:")
	lines.append("\t\tif is_instance_valid(n):")
	lines.append("\t\t\tn.queue_free()")
	lines.append("\t_mm_owned.clear()")
	lines.append("\tfor fx in _mm_fx.duplicate():")
	lines.append("\t\tif is_instance_valid(fx):")
	lines.append("\t\t\tfx.queue_free()")
	lines.append("\t_mm_fx.clear()")
	lines.append("")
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
	for fn in functions:
		if not (fn is Dictionary):
			continue
		var fid := _safe_id(str(fn.get("id", "")))
		if fid.is_empty():
			continue
		var params := _func_param_names(str(fn.get("params", "")))
		var sig := ", ".join(PackedStringArray(params))
		lines.append("func _mm_fn_%s(%s) -> void:" % [fid, sig])
		for pn in params:
			lines.append("\t_mm_vars[\"%s\"] = %s" % [pn, pn])
		lines.append("\tvar own: Team = team")
		lines.append("\tvar other: Team = own.other_team if own != null else null")
		lines.append("\tvar target: Node = null")
		lines.append("\tvar delta: float = get_process_delta_time()")
		var fcounter := [0]
		var fbody := _emit_mm_statements(fn.get("body", []), 1, helpers, fcounter)
		if fbody.is_empty():
			lines.append("\tpass")
		else:
			lines.append_array(fbody)
		lines.append("")
	for fx in effects:
		if fx is Dictionary:
			var fx_lines := _gen_effect_class(fx, helpers)
			for fl in fx_lines:
				lines.append(str(fl))
	lines.append_array(_mm_tools_lines())
	lines.append("")
	return "\n".join(lines)


func _mm_tools_lines() -> Array:
	return [
		"class MMTools:",
		"\tstatic func list_new(vars: Dictionary, name: String) -> void:",
		"\t\tvars[name] = []",
		"\tstatic func _arr(vars: Dictionary, name: String) -> Array:",
		"\t\tif not (vars.get(name, null) is Array):",
		"\t\t\tvars[name] = []",
		"\t\treturn vars[name]",
		"\tstatic func list_add(vars: Dictionary, name: String, value) -> void:",
		"\t\t_arr(vars, name).append(value)",
		"\tstatic func list_set(vars: Dictionary, name: String, idx: int, value) -> void:",
		"\t\tvar a: Array = _arr(vars, name)",
		"\t\tif idx < 0:",
		"\t\t\tidx = a.size() + idx",
		"\t\tif idx >= 0 and idx < a.size():",
		"\t\t\ta[idx] = value",
		"\t\telif idx == a.size():",
		"\t\t\ta.append(value)",
		"\tstatic func list_remove(vars: Dictionary, name: String, idx: int) -> void:",
		"\t\tvar a: Array = _arr(vars, name)",
		"\t\tif idx < 0:",
		"\t\t\tidx = a.size() + idx",
		"\t\tif idx >= 0 and idx < a.size():",
		"\t\t\ta.remove_at(idx)",
		"\tstatic func list_clear(vars: Dictionary, name: String) -> void:",
		"\t\t_arr(vars, name).clear()",
		"\tstatic func list_items(vars: Dictionary, name: String) -> Array:",
		"\t\treturn _arr(vars, name).duplicate()",
		"\tstatic func resolve_obj(kind: String, root: Node) -> Variant:",
		"\t\tvar player = root.get(\"player\")",
		"\t\tvar ball = root.get(\"ball\")",
		"\t\tvar own = root.get(\"own\")",
		"\t\tvar other = root.get(\"other\")",
		"\t\tif own == null and player != null:",
		"\t\t\town = player.team",
		"\t\tif other == null and own != null:",
		"\t\t\tother = own.other_team",
		"\t\tmatch kind:",
		"\t\t\t\"ball\":",
		"\t\t\t\treturn ball",
		"\t\t\t\"player\":",
		"\t\t\t\treturn player",
		"\t\t\t\"enemy\":",
		"\t\t\t\tif other != null and other.players != null and other.players.size() > 0:",
		"\t\t\t\t\treturn other.players[0]",
		"\t\t\t\tif is_instance_valid(ball) and ball.atker != null:",
		"\t\t\t\t\treturn ball.atker",
		"\t\t\t\treturn null",
		"\t\t\t\"own_team\":",
		"\t\t\t\treturn own",
		"\t\t\t\"enemy_team\":",
		"\t\t\t\treturn other",
		"\t\t\t\"level\":",
		"\t\t\t\treturn LevelManager",
		"\t\t\t\"target\":",
		"\t\t\t\treturn root.get(\"target\")",
		"\t\treturn null",
		"\tstatic func _v_parent(root: Node, parent_kind: String, owned: Array) -> Node:",
		"\t\tmatch parent_kind:",
		"\t\t\t\"ball\":",
		"\t\t\t\tvar b = root.get(\"ball\")",
		"\t\t\t\treturn b if is_instance_valid(b) and b is Node else null",
		"\t\t\t\"player\":",
		"\t\t\t\tvar p = root.get(\"player\")",
		"\t\t\t\treturn p if is_instance_valid(p) and p is Node else null",
		"\t\t\t\"screen\":",
		"\t\t\t\tvar layer := CanvasLayer.new()",
		"\t\t\t\tlayer.name = \"MMScreenVfx\"",
		"\t\t\t\tlayer.layer = 60",
		"\t\t\t\troot.add_child(layer)",
		"\t\t\t\towned.append(layer)",
		"\t\t\t\treturn layer",
		"\t\t\t_:",
		"\t\t\t\tvar m = Game.map",
		"\t\t\t\tif m != null and is_instance_valid(m) and m is Node:",
		"\t\t\t\t\treturn m",
		"\t\t\t\tvar p2 = root.get(\"player\")",
		"\t\t\t\treturn p2 if is_instance_valid(p2) and p2 is Node else root",
		"\tstatic func visual_create(vars: Dictionary, owned: Array, root: Node, name: String, kind: String, parent_kind: String, text, color, pos, size) -> void:",
		"\t\tvar par: Node = _v_parent(root, parent_kind, owned)",
		"\t\tif par == null:",
		"\t\t\treturn",
		"\t\tvar col: Color = color if color is Color else Color(1, 1, 1, 1)",
		"\t\tvar p: Vector2 = pos if pos is Vector2 else Vector2.ZERO",
		"\t\tvar sz: Vector2 = size if size is Vector2 else Vector2(100, 40)",
		"\t\tvar node: Node = null",
		"\t\tmatch kind:",
		"\t\t\t\"rect\":",
		"\t\t\t\tvar r := ColorRect.new()",
		"\t\t\t\tr.color = col",
		"\t\t\t\tr.size = Vector2(maxf(1.0, sz.x), maxf(1.0, sz.y))",
		"\t\t\t\tr.position = p",
		"\t\t\t\tr.mouse_filter = Control.MOUSE_FILTER_IGNORE",
		"\t\t\t\tnode = r",
		"\t\t\t\"line\":",
		"\t\t\t\tvar l := Line2D.new()",
		"\t\t\t\tl.points = PackedVector2Array([Vector2.ZERO, sz])",
		"\t\t\t\tl.width = 6.0",
		"\t\t\t\tl.default_color = col",
		"\t\t\t\tl.position = p",
		"\t\t\t\tl.z_index = 90",
		"\t\t\t\tnode = l",
		"\t\t\t\"circle\":",
		"\t\t\t\tvar c := Line2D.new()",
		"\t\t\t\tvar pts := PackedVector2Array()",
		"\t\t\t\tvar rad: float = maxf(4.0, sz.x)",
		"\t\t\t\tfor i in range(25):",
		"\t\t\t\t\tpts.append(Vector2(cos(TAU * float(i) / 24.0), sin(TAU * float(i) / 24.0)) * rad)",
		"\t\t\t\tc.points = pts",
		"\t\t\t\tc.width = maxf(2.0, sz.y if sz.y > 0.0 else 4.0)",
		"\t\t\t\tc.default_color = col",
		"\t\t\t\tc.position = p",
		"\t\t\t\tc.z_index = 90",
		"\t\t\t\tnode = c",
		"\t\t\t_:",
		"\t\t\t\tvar lb := Label.new()",
		"\t\t\t\tlb.text = str(text)",
		"\t\t\t\tlb.add_theme_font_size_override(\"font_size\", int(maxf(10.0, sz.y)))",
		"\t\t\t\tlb.add_theme_color_override(\"font_color\", col)",
		"\t\t\t\tlb.position = p",
		"\t\t\t\tlb.z_index = 100",
		"\t\t\t\tlb.mouse_filter = Control.MOUSE_FILTER_IGNORE",
		"\t\t\t\tnode = lb",
		"\t\tif node == null:",
		"\t\t\treturn",
		"\t\tpar.add_child(node)",
		"\t\tvars[name] = node",
		"\t\towned.append(node)",
		"\tstatic func visual_set(vars: Dictionary, name: String, prop: String, value) -> void:",
		"\t\tvar n = vars.get(name, null)",
		"\t\tif not is_instance_valid(n):",
		"\t\t\treturn",
		"\t\tmatch prop:",
		"\t\t\t\"pos\":",
		"\t\t\t\tif n is Node2D or n is Control:",
		"\t\t\t\t\tn.position = value if value is Vector2 else Vector2.ZERO",
		"\t\t\t\"color\":",
		"\t\t\t\tvar c: Color = value if value is Color else Color(1, 1, 1, 1)",
		"\t\t\t\tif n is ColorRect:",
		"\t\t\t\t\tn.color = c",
		"\t\t\t\telif n is Line2D:",
		"\t\t\t\t\tn.default_color = c",
		"\t\t\t\telif n is Label:",
		"\t\t\t\t\tn.add_theme_color_override(\"font_color\", c)",
		"\t\t\t\telif n is CanvasItem:",
		"\t\t\t\t\tn.modulate = c",
		"\t\t\t\"text\":",
		"\t\t\t\tif n is Label:",
		"\t\t\t\t\tn.text = str(value)",
		"\t\t\t\"width\":",
		"\t\t\t\tif n is Line2D:",
		"\t\t\t\t\tn.width = float(value)",
		"\t\t\t\"visible\":",
		"\t\t\t\tif n is CanvasItem:",
		"\t\t\t\t\tn.visible = bool(value)",
		"\t\t\t\"scale\":",
		"\t\t\t\tif n is Node2D or n is Control:",
		"\t\t\t\t\tn.scale = value if value is Vector2 else Vector2.ONE",
		"\t\t\t\"rotate\":",
		"\t\t\t\tif n is Node2D or n is Control:",
		"\t\t\t\t\tn.rotation = float(value)",
		"\tstatic func visual_delete(vars: Dictionary, owned: Array, name: String) -> void:",
		"\t\tif name.is_empty():",
		"\t\t\tfor n in owned:",
		"\t\t\t\tif is_instance_valid(n):",
		"\t\t\t\t\tn.queue_free()",
		"\t\t\towned.clear()",
		"\t\t\treturn",
		"\t\tvar n = vars.get(name, null)",
		"\t\tif is_instance_valid(n):",
		"\t\t\tvar par = n.get_parent()",
		"\t\t\tvar idx = owned.find(n)",
		"\t\t\tif idx >= 0:",
		"\t\t\t\towned.remove_at(idx)",
		"\t\t\tif par is CanvasLayer and str(par.name).begins_with(\"MMScreenVfx\") and owned.has(par):",
		"\t\t\t\towned.erase(par)",
		"\t\t\t\tpar.queue_free()",
		"\t\t\telse:",
		"\t\t\t\tn.queue_free()",
		"\t\tvars.erase(name)",
		"\tstatic func audio_play(root: Node, path: String, volume: float) -> void:",
		"\t\tif path.begins_with(\"builtin:\"):",
		"\t\t\tvar nm := path.substr(8)",
		"\t\t\tvar snd = SoundManager.get(nm)",
		"\t\t\tif snd != null and snd.has_method(\"play\"):",
		"\t\t\t\tsnd.volume_db = linear_to_db(clampf(volume, 0.001, 4.0))",
		"\t\t\t\tsnd.play()",
		"\t\t\treturn",
		"\t\tvar stream: AudioStream = null",
		"\t\tif ResourceLoader.exists(path):",
		"\t\t\tvar res = load(path)",
		"\t\t\tif res is AudioStream:",
		"\t\t\t\tstream = res",
		"\t\telif FileAccess.file_exists(path):",
		"\t\t\tif path.ends_with(\".ogg\"):",
		"\t\t\t\tstream = AudioStreamOggVorbis.load_from_file(path)",
		"\t\t\telif path.ends_with(\".mp3\"):",
		"\t\t\t\tstream = AudioStreamMP3.load_from_file(path)",
		"\t\t\telif path.ends_with(\".wav\"):",
		"\t\t\t\tstream = AudioStreamWAV.load_from_file(path)",
		"\t\tif stream == null:",
		"\t\t\treturn",
		"\t\tvar ap := AudioStreamPlayer.new()",
		"\t\tap.stream = stream",
		"\t\tap.volume_db = linear_to_db(clampf(volume, 0.001, 4.0))",
		"\t\troot.add_child(ap)",
		"\t\tap.finished.connect(ap.queue_free)",
		"\t\tap.play()",
		"",
	]

func _player_config_json(p: Dictionary) -> Dictionary:
	var d := {
		"display_name": str(p.get("display_name", p.get("mod_id", "Player"))),
		"description": str(p.get("description", "")),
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
	if str(p.get("type", "player")) == "local":
		return _build_local_files(p)
	if str(p.get("type", "player")) == "accessory":
		return _build_accessory_files(p)
	if str(p.get("type", "player")) == "level":
		return _build_level_files(p)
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
	if _bmm_type(p) == "accessory":
		return _acc_readme(p)
	if _bmm_type(p) == "level":
		return _level_readme(p)
	if _bmm_type(p) == "local":
		return _local_readme(p)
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


func _v4_validate_var(name: String, where: String, errs: Array) -> void:
	var s := name.strip_edges()
	var rv := RegEx.new()
	rv.compile("^[A-Za-z_][A-Za-z0-9_]*$")
	if rv.search(s) == null:
		errs.append("%s：变量名只能用英文/数字/下划线且不能以数字开头：%s" % [where, s])


func _v4_validate_args(args: String, expected: int, where: String, errs: Array) -> void:
	var parts := _split_args(args)
	if parts.is_empty():
		return
	if expected > 0 and parts.size() != expected:
		errs.append("%s：参数个数不符（需要 %d 个，逗号分隔；当前 %d 个）" % [where, expected, parts.size()])
	for p in parts:
		_v4_validate_expr(str(p), where + " 参数", errs)


func _v4_validate_stmts(blocks: Array, where: String, errs: Array, in_effect: bool) -> void:
	var allowed_in_effect := ["set_prop", "force", "var_set", "var_add", "if_expr", "repeat", "wait", "list_new", "list_add", "list_set", "list_remove", "list_clear", "list_foreach", "obj_set", "visual_create", "visual_set", "visual_delete", "audio"]
	for st in blocks:
		if not (st is Dictionary):
			continue
		var t := str(st.get("type", "effect"))
		if in_effect and not allowed_in_effect.has(t):
			errs.append("%s：自定义效果里只能放原语积木（设置属性/施加力/变量/列表/对象/如果表达式/重复/等待/视觉/音频），不能放「%s」" % [where, t])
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
				_v4_validate_var(str(st.get("opt", "x")), where, errs)
				_v4_validate_expr(str(st.get("expr", "0")), where + " 变量", errs)
			"attach_fx":
				if in_effect:
					errs.append("%s：自定义效果里不能挂载另一个效果" % where)
				else:
					var eid := str(st.get("opt", ""))
					var fx := _find_effect(eid)
					if eid.is_empty() or fx.is_empty():
						errs.append("%s：挂载效果没有选中存在的自定义效果（先在上方新建效果）" % where)
					elif not ATTACH_TARGET_KEYS.has(str(st.get("target", "ball"))):
						errs.append("%s：挂载目标只能是 球/我/对方球员/我方队伍/对方队伍" % where)
					else:
						_v4_validate_args(str(st.get("args", "")), _effect_param_names(fx).size(), "%s 挂载参数" % where, errs)
					_v4_validate_expr(str(st.get("expr", "3")), where + " 效果时长", errs)
			"native":
				var spec := _native_spec(str(st.get("opt", "")))
				if not NATIVE_ACTIONS.has(spec):
					errs.append("%s：未知原生动作 %s" % [where, str(st.get("opt", ""))])
				var types: Array = spec.get("types", [])
				if not types.is_empty() and not types.has(str(st.get("opt2", ""))):
					errs.append("%s：原生动作类型不合法：%s" % [where, str(st.get("opt2", ""))])
				var ne := str(spec.get("expr", ""))
				if not ne.is_empty():
					_v4_validate_expr(str(st.get("expr", ne)), where + " 原生动作", errs)
			"native_ai":
				if not NATIVE_AI_KEYS.has(str(st.get("opt", "ai"))):
					errs.append("%s：未知超类调用 %s" % [where, str(st.get("opt", ""))])
			"list_new", "list_clear":
				_v4_validate_var(str(st.get("opt", "list")), where, errs)
			"list_add":
				_v4_validate_var(str(st.get("opt", "list")), where, errs)
				_v4_validate_expr(str(st.get("expr", "0")), where + " 列表值", errs)
			"list_set":
				_v4_validate_var(str(st.get("opt", "list")), where, errs)
				_v4_validate_expr(str(st.get("expr", "0")), where + " 列表下标", errs)
				_v4_validate_expr(str(st.get("expr2", "0")), where + " 列表值", errs)
			"list_remove":
				_v4_validate_var(str(st.get("opt", "list")), where, errs)
				_v4_validate_expr(str(st.get("expr", "0")), where + " 列表下标", errs)
			"list_foreach":
				_v4_validate_var(str(st.get("opt", "list")), where + " 遍历列表", errs)
				_v4_validate_var(str(st.get("opt2", "item")), where + " 遍历变量", errs)
				_v4_validate_stmts(st.get("body", []), where, errs, in_effect)
			"obj_set":
				_v4_validate_var(str(st.get("opt", "obj")), where, errs)
				if not OBJ_TARGET_KEYS.has(str(st.get("target", "ball"))):
					errs.append("%s：未知对象目标 %s" % [where, str(st.get("target", ""))])
			"call_fn":
				if in_effect:
					errs.append("%s：自定义效果里不能调用自定义函数" % where)
				else:
					var fn := _find_function(str(st.get("opt", "")))
					if fn.is_empty():
						errs.append("%s：调用函数没有选中存在的函数（先在上方新建函数）" % where)
					else:
						_v4_validate_args(str(st.get("args", "")), _func_param_names(str(fn.get("params", ""))).size(), "%s 调用[%s]" % [where, str(fn.get("name", ""))], errs)
			"visual_create":
				_v4_validate_var(str(st.get("opt", "v1")), where, errs)
				if not VISUAL_PARENT_KEYS.has(str(st.get("target", "map"))):
					errs.append("%s：未知视觉父级 %s" % [where, str(st.get("target", ""))])
				if not VISUAL_KIND_KEYS.has(str(st.get("kind", "text"))):
					errs.append("%s：未知视觉类型 %s" % [where, str(st.get("kind", ""))])
				_v4_validate_expr(str(st.get("text", "\"文字\"")), where + " 文字内容", errs)
				_v4_validate_expr(str(st.get("color", "Color(\"#ffcc33\")")), where + " 颜色", errs)
				_v4_validate_expr(str(st.get("expr", "Vector2(100, 100)")), where + " 位置", errs)
				_v4_validate_expr(str(st.get("expr2", "Vector2(220, 40)")), where + " 大小", errs)
			"visual_set":
				_v4_validate_var(str(st.get("opt", "v1")), where, errs)
				if not VISUAL_SET_KEYS.has(str(st.get("target", "pos"))):
					errs.append("%s：未知视觉属性 %s" % [where, str(st.get("target", ""))])
				_v4_validate_expr(str(st.get("expr", "Vector2(100, 100)")), where + " 视觉新值", errs)
			"visual_delete":
				if str(st.get("target", "one")) != "all":
					_v4_validate_var(str(st.get("opt", "v1")), where, errs)
			"audio":
				_v4_validate_expr(str(st.get("expr", "\"builtin:ice\"")), where + " 音频路径", errs)
				_v4_validate_expr(str(st.get("expr2", "1.0")), where + " 音量", errs)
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
	if _bmm_type(p) == "local":
		_local_validate_project(p, errs)
		return _dedupe_errs(errs)
	if _bmm_type(p) == "accessory":
		_validate_accessory_project(p, errs)
		return _dedupe_errs(errs)
	if _bmm_type(p) == "level":
		_validate_level_project(p, errs)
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
				var pnames_seen := []
				for pp in str(fx.get("params", "")).split(","):
					var pn := pp.strip_edges()
					if pn.is_empty():
						continue
					_v4_validate_var(pn, "效果[%s] 参数" % str(fx.get("name", "")), errs)
					if pnames_seen.has(pn):
						errs.append("效果[%s]：参数名重复：%s" % [str(fx.get("name", "")), pn])
					pnames_seen.append(pn)
				for item in EFFECT_PHASES:
					var ph := str(item[0])
					_v4_validate_stmts(fx.get(ph, []), "效果[" + str(fx.get("name", "")) + "]." + ph, errs, true)
		for fn in p.get("functions", []):
			if fn is Dictionary:
				for pp2 in str(fn.get("params", "")).split(","):
					var pn2 := pp2.strip_edges()
					if pn2.is_empty():
						continue
					var reserved2 := ["own", "other", "target", "delta", "player", "ball", "team", "self", "type"]
					if reserved2.has(pn2):
						errs.append("函数[%s]：参数名不能叫 %s（保留名）" % [str(fn.get("name", "")), pn2])
					else:
						_v4_validate_var(pn2, "函数[%s] 参数" % str(fn.get("name", "")), errs)
				_v4_validate_stmts(fn.get("body", []), "函数[" + str(fn.get("name", "")) + "]", errs, false)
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
	elif kind == "local_asset":
		_on_local_asset_selected(path)
	elif kind == "acc_asset":
		_on_acc_asset_selected(path)


func _on_dialog_dir(path: String) -> void:
	var kind := _dialog_mode
	_dialog_mode = ""
	if kind == "import":
		_on_import_dir_selected(path)

# ============================ AI 助手（BYOK · 对话生成球员 Mod 草稿） ============================

func _ai_default_config() -> Dictionary:
	return {
		"provider": AI_DEFAULT_PROVIDER,
		"base_url": "https://api.deepseek.com",
		"model": "deepseek-chat",
		"api_key": "",
		"allow_advanced": true,
		"repair_attempts": 2,
	}


func _ai_provider(pid: String) -> Dictionary:
	for p in AI_PROVIDERS:
		if str(p.get("id", "")) == pid:
			return p
	return AI_PROVIDERS[0]


func _load_ai_config() -> void:
	_ai_config = _ai_default_config()
	if not FileAccess.file_exists(AI_CONFIG_PATH):
		return
	var data = _read_json(AI_CONFIG_PATH)
	if not (data is Dictionary) or data.is_empty():
		return
	for k in ["provider", "base_url", "model", "api_key"]:
		if data.has(k):
			_ai_config[k] = str(data.get(k, ""))
	_ai_config["allow_advanced"] = bool(data.get("allow_advanced", true))
	_ai_config["repair_attempts"] = clampi(int(data.get("repair_attempts", 2)), 0, 5)
	if str(_ai_config.get("provider", "")).is_empty():
		_ai_config["provider"] = AI_DEFAULT_PROVIDER
	var preset := _ai_provider(str(_ai_config.get("provider", "")))
	if str(_ai_config.get("base_url", "")).strip_edges().is_empty():
		_ai_config["base_url"] = str(preset.get("base_url", ""))
	if str(_ai_config.get("model", "")).strip_edges().is_empty():
		_ai_config["model"] = str(preset.get("model", ""))


func _ai_save_config_disk() -> bool:
	return _write_json(AI_CONFIG_PATH, _ai_config)


func _ai_endpoint(base_url: String) -> String:
	var b := base_url.strip_edges()
	if b.is_empty():
		return ""
	while b.ends_with("/"):
		b = b.substr(0, b.length() - 1)
	if b.ends_with("/chat/completions"):
		return b
	return b + "/chat/completions"


func _ai_json_parse_text(text: String) -> Variant:
	var j := JSON.new()
	if j.parse(text) != OK:
		return null
	return j.data


func _ai_http_post_json(url: String, headers: Array, body: String, timeout: float = AI_HTTP_TIMEOUT) -> Dictionary:
	var req := HTTPRequest.new()
	req.name = "BetterModMaker_AI_HTTP"
	req.timeout = timeout
	req.accept_gzip = true
	req.body_size_limit = -1
	add_child(req)
	_ai_http = req
	_ai_canceling = false
	var done := {"finished": false, "result": 0, "code": 0, "body": PackedByteArray()}
	req.request_completed.connect(func(result: int, code: int, _headers: PackedStringArray, resp_body: PackedByteArray) -> void:
		done["finished"] = true
		done["result"] = result
		done["code"] = code
		done["body"] = resp_body
	)
	var err := req.request(url, PackedStringArray(headers), HTTPClient.METHOD_POST, body)
	if err != OK:
		if _ai_http == req:
			_ai_http = null
		req.queue_free()
		return {"ok": false, "status": 0, "error": "request error %d" % err, "data": {}, "raw": "", "result": err, "canceled": false}
	# 轮询等待，同时让「停止」/关闭窗口能立刻取消（不能只 await 信号，取消时信号不保证到达）
	while not bool(done["finished"]):
		if _ai_canceling:
			if is_instance_valid(req):
				req.cancel_request()
				req.queue_free()
			if _ai_http == req:
				_ai_http = null
			_ai_canceling = false
			return {"ok": false, "status": 0, "error": "已停止", "data": {}, "raw": "", "result": -1, "canceled": true}
		await get_tree().process_frame
	if _ai_http == req:
		_ai_http = null
	if is_instance_valid(req):
		req.queue_free()
	var result := int(done["result"])
	var code := int(done["code"])
	var raw_bytes: PackedByteArray = done["body"]
	var text := raw_bytes.get_string_from_utf8()
	var parsed = _ai_json_parse_text(text) if not text.is_empty() else null
	var data: Dictionary = parsed if parsed is Dictionary else {}
	var canceled := _ai_canceling
	_ai_canceling = false
	if result != HTTPRequest.RESULT_SUCCESS:
		var errmsg := "已停止" if canceled else "网络错误（代码 %d）：请检查网络、Base URL 或代理设置" % result
		return {"ok": false, "status": code, "error": errmsg, "data": data, "raw": text, "result": result, "canceled": canceled}
	return {"ok": code >= 200 and code < 300, "status": code, "error": "", "data": data, "raw": text, "result": result, "canceled": false}


func _ai_http_error_text(r: Dictionary) -> String:
	var st := int(r.get("status", 0))
	var d: Dictionary = r.get("data", {}) if r.get("data", {}) is Dictionary else {}
	var m := ""
	if d.has("error"):
		var e = d["error"]
		if e is Dictionary:
			m = str(e.get("message", ""))
		elif e is String:
			m = e
	if m.is_empty():
		m = str(r.get("error", ""))
	if m.length() > 260:
		m = m.substr(0, 260) + "…"
	match st:
		401:
			return "API key 无效或无权限（HTTP 401）：请检查 AI 设置里的 key 是否填对/是否过期"
		402:
			return "模型账户余额不足（HTTP 402）：请到模型商平台充值"
		403:
			return "无权限访问（HTTP 403）" + ("：" + m if not m.is_empty() else "")
		404:
			return "接口地址或模型不存在（HTTP 404）：请检查 Base URL 和模型名"
		429:
			return "请求过于频繁或额度受限（HTTP 429）：请稍后再试"
	if st >= 500:
		return "模型服务暂时不可用（HTTP %d）：请稍后再试" % st
	if st > 0:
		return "HTTP %d：%s" % [st, m]
	return m if not m.is_empty() else "网络请求失败"


## 调用 OpenAI 兼容的 /chat/completions。不设 max_tokens（不设 token 上限，由模型商默认/账户额度决定）。
func _ai_call_model(messages: Array, cfg: Dictionary, json_mode: bool = true) -> Dictionary:
	var base_url := str(cfg.get("base_url", "")).strip_edges()
	var model := str(cfg.get("model", "")).strip_edges()
	var key := str(cfg.get("api_key", "")).strip_edges()
	if base_url.is_empty() or model.is_empty():
		return {"ok": false, "error": "请先在 AI 设置里填写 Base URL 和模型名", "status": 0, "content": "", "usage": {}, "canceled": false}
	if key.is_empty():
		return {"ok": false, "error": "还没有填写 API key：请点右上角「AI 设置」填入你自己的模型 key（BYOK，只存本机）", "status": 0, "content": "", "usage": {}, "canceled": false}
	var endpoint := _ai_endpoint(base_url)
	var headers := ["Content-Type: application/json", "Authorization: Bearer " + key, "Accept: application/json"]
	if base_url.contains("openrouter.ai"):
		headers.append("X-Title: BetterModMaker")
		headers.append("HTTP-Referer: https://github.com/CpwpY/cvmod-BetterModMaker")
	var use_json := json_mode
	var r: Dictionary = {}
	for attempt in range(2):
		var body := {"model": model, "messages": messages, "stream": false}
		if use_json:
			body["response_format"] = {"type": "json_object"}
		r = await _ai_http_post_json(endpoint, headers, JSON.stringify(body), AI_HTTP_TIMEOUT)
		if bool(r.get("canceled", false)):
			return {"ok": false, "error": "已停止", "status": 0, "content": "", "usage": {}, "canceled": true}
		if not bool(r.get("ok", false)) and use_json and int(r.get("status", 0)) in [400, 422]:
			var low := (str(r.get("raw", "")) + " " + str(r.get("error", ""))).to_lower()
			if low.contains("response_format") or low.contains("json_object") or low.contains("json mode") or low.contains("format"):
				use_json = false
				continue
		break
	if not bool(r.get("ok", false)):
		return {"ok": false, "error": _ai_http_error_text(r), "status": int(r.get("status", 0)), "content": "", "usage": {}, "canceled": false}
	var d: Dictionary = r.get("data", {}) if r.get("data", {}) is Dictionary else {}
	if d.has("error"):
		var e = d["error"]
		var em := ""
		if e is Dictionary:
			em = str(e.get("message", ""))
		elif e is String:
			em = e
		if em.is_empty():
			em = str(e)
		return {"ok": false, "error": "模型返回错误：" + em.substr(0, 300), "status": int(r.get("status", 0)), "content": "", "usage": {}, "canceled": false}
	var content := ""
	var choices = d.get("choices", [])
	if choices is Array and not choices.is_empty() and choices[0] is Dictionary:
		var choice: Dictionary = choices[0]
		var msg = choice.get("message", {})
		if msg is Dictionary:
			var c = msg.get("content", "")
			if c is String:
				content = c
			elif c is Array:
				for part in c:
					if part is Dictionary and part.has("text"):
						content += str(part.get("text", ""))
					elif part is String:
						content += part
		else:
			content = str(choice.get("text", ""))
	if content.strip_edges().is_empty():
		return {"ok": false, "error": "模型没有返回内容（可能是模型名不对、被限流或响应异常）", "status": int(r.get("status", 0)), "content": "", "usage": {}, "canceled": false}
	var usage: Dictionary = d.get("usage", {}) if d.get("usage", {}) is Dictionary else {}
	var total_tok := int(usage.get("total_tokens", 0))
	if total_tok > 0:
		_ai_usage_total += total_tok
	_ai_last_usage = usage.duplicate()
	return {"ok": true, "error": "", "status": int(r.get("status", 0)), "content": content, "usage": usage, "canceled": false}


func _ai_test_connection_async(cfg: Dictionary) -> Dictionary:
	var msgs: Array = [{"role": "user", "content": "测试连接：请只回复 OK"}]
	return await _ai_call_model(msgs, cfg, false)


func _ai_extract_json(text: String) -> Dictionary:
	var t := text.strip_edges()
	if t.begins_with("```"):
		var first_nl := t.find("\n")
		if first_nl >= 0:
			t = t.substr(first_nl + 1)
		var end_fence := t.rfind("```")
		if end_fence >= 0:
			t = t.substr(0, end_fence)
		t = t.strip_edges()
	var parsed = _ai_json_parse_text(t)
	if parsed is Dictionary:
		return parsed
	var a := t.find("{")
	var b := t.rfind("}")
	if a >= 0 and b > a:
		var sub := t.substr(a, b - a + 1)
		parsed = _ai_json_parse_text(sub)
		if parsed is Dictionary:
			return parsed
	return {}


func _ai_project_snapshot_for_ai() -> Dictionary:
	var snap: Dictionary = _project.duplicate(true)
	for k in ["cover", "uploaded_repo", "installed", "exported", "exported_repo", "import_source", "delisted_repo"]:
		snap.erase(k)
	if _bmm_type(_project) == "accessory" or _bmm_type(_project) == "level":
		snap["type"] = _bmm_type(_project)
		snap["script"] = ""
		return snap
	if _bmm_type(_project) == "local":
		snap["type"] = "local"
		if not bool(snap.get("advanced", false)):
			snap["script"] = ""
		return snap
	snap["type"] = "player"
	if not bool(snap.get("advanced", false)):
		snap["script"] = ""
	return snap


func _ai_scan_script(script: String) -> Dictionary:
	var errors: Array = []
	var warns: Array = []
	for pat in DANGEROUS_HARD:
		if script.find(pat) != -1:
			errors.append("进阶脚本含禁止内容：%s" % pat)
	for pat in AI_EXTRA_HARD:
		if script.find(pat) != -1:
			var msg := "AI 进阶脚本禁止访问本地文件/系统/网络/敏感配置：%s" % pat
			if not errors.has(msg):
				errors.append(msg)
	for pat in DANGEROUS_WARN:
		if script.find(pat) != -1:
			warns.append("进阶脚本使用了 %s，请自行确认安全" % pat)
	var seen := {}
	var out: Array = []
	for e in errors:
		if not seen.has(e):
			seen[e] = true
			out.append(e)
	return {"errors": out, "warnings": warns}


func _ai_compile_script(script: String) -> String:
	var src := script.strip_edges()
	if src.is_empty():
		return "脚本为空"
	if not src.begins_with("extends "):
		return "脚本必须以 extends ActionNode 开头"
	var gd := GDScript.new()
	gd.source_code = script
	var err := gd.reload()
	if err != OK:
		return "GDScript 编译失败：语法/类型错误，或引用了不存在的函数/变量/属性（请对照 ActionNode/Player/Ball 的实际 API 修正后重试）"
	if not gd.can_instantiate():
		return "GDScript 无法实例化：请检查继承与方法签名"
	return ""


func _ai_allowed_fields() -> Array:
	var out: Array = ["display_name", "author", "version", "description", "readme", "advanced", "script", "scripts", "functions", "effects", "event", "blocks", "color", "outline_color"]
	for k in PLAYER_DEFAULTS.keys():
		if not out.has(str(k)):
			out.append(str(k))
	for k in STAT_RANGES.keys():
		if not out.has(str(k)):
			out.append(str(k))
	return out


## 把模型提出的 project 合并到当前项目，规范化 + 校验 + 编译，返回审查结果（不改 _project）。
func _ai_merge_draft(current: Dictionary, proposed: Dictionary) -> Dictionary:
	if _bmm_type(current) == "accessory" or _bmm_type(current) == "level":
		return _ai_merge_typed_draft(current, proposed)
	var local := _bmm_type(current) == "local"
	var d: Dictionary = current.duplicate(true)
	var allowed := _ai_allowed_fields()
	if local:
		allowed = ["display_name", "author", "version", "description", "readme", "template", "params", "script", "advanced"]
	var ignored: Array = []
	var old_tid := str(current.get("template", ""))
	var proposed_template := ""
	if local and proposed.get("template") is String:
		proposed_template = str(proposed.get("template", "")).strip_edges()
	for k in proposed.keys():
		var ks := str(k)
		if not allowed.has(ks):
			ignored.append(ks)
			continue
		var v = proposed[k]
		if ks == "advanced":
			d["advanced"] = bool(v)
		elif ks == "template":
			if local and v is String:
				d["template"] = str(v).strip_edges()
			else:
				ignored.append(ks)
		elif ks == "params":
			if local and v is Dictionary:
				var target_tid := proposed_template if not proposed_template.is_empty() else str(d.get("template", ""))
				var tdef := _local_template_def(target_tid)
				if not tdef.is_empty():
					var merged: Dictionary = {}
					var cur_p: Dictionary = d.get("params", {}) if d.get("params", {}) is Dictionary else {}
					for f in tdef.get("params", []):
						if not (f is Dictionary):
							continue
						var pk := str(f.get("key", ""))
						if v.has(pk):
							merged[pk] = v[pk]
						elif target_tid == old_tid and cur_p.has(pk):
							merged[pk] = cur_p[pk]
					d["params"] = merged
				else:
					d["params"] = v.duplicate(true)
			else:
				ignored.append(ks)
		elif ks in ["scripts", "functions", "effects", "blocks"]:
			if v is Array:
				d[ks] = v.duplicate(true)
			else:
				ignored.append(ks)
		elif ks == "script":
			if v is String:
				d["script"] = v
			else:
				ignored.append(ks)
		elif v is Dictionary or v is Array:
			d[ks] = v.duplicate(true)
		else:
			d[ks] = v
	if local:
		d["type"] = "local"
		d["mod_id"] = str(current.get("mod_id", ""))
		for k in ["assets", "cover", "uploaded_repo", "installed", "exported", "exported_repo", "created_at", "updated_at"]:
			if current.has(k):
				d[k] = current[k]
		if not proposed_template.is_empty() and proposed_template != old_tid:
			if not proposed.has("advanced"):
				d["advanced"] = proposed_template == "local_custom_script"
			if proposed_template != "local_custom_script" and not proposed.has("advanced"):
				d["script"] = ""
			if proposed_template == "local_custom_script" and not proposed.has("advanced") and not proposed.has("script"):
				d["script"] = _local_starter_script(d)
		elif proposed_template == "local_custom_script" and not proposed.has("advanced") and proposed.has("script"):
			d["advanced"] = true
		_normalize_local_project(d)
		if not bool(d.get("advanced", false)):
			d["script"] = _generate_local_script(d)
		var raw_errs: Array = _validate_project(d)
		var errs: Array = []
		var cover_missing := false
		for e in raw_errs:
			if str(e).contains("封面"):
				cover_missing = true
			else:
				errs.append(e)
		var warns: Array = []
		var is_adv := bool(d.get("advanced", false))
		var script := str(d.get("script", ""))
		if is_adv:
			var scan := _ai_scan_local_script(script)
			for e2 in scan.get("errors", []):
				if not errs.has(e2):
					errs.append(e2)
			warns.append_array(scan.get("warnings", []))
		if not script.strip_edges().is_empty():
			var comp := _compile_local_script(script)
			if not comp.is_empty() and not errs.has(comp):
				errs.append(comp)
		return {"draft": d, "errors": _dedupe_errs(errs), "cover_missing": cover_missing, "warnings": warns, "ignored": ignored}
	# ---- player project (v4.2 behaviour preserved) ----
	for k in proposed.keys():
		var ks2 := str(k)
		if not _ai_allowed_fields().has(ks2):
			if not ignored.has(ks2):
				ignored.append(ks2)
			continue
		var v2 = proposed[k]
		if ks2 == "advanced":
			d["advanced"] = bool(v2)
		elif ks2 in ["scripts", "functions", "effects", "blocks"]:
			if v2 is Array:
				d[ks2] = v2.duplicate(true)
			elif not ignored.has(ks2):
				ignored.append(ks2)
		elif ks2 == "script":
			if v2 is String:
				d["script"] = v2
		elif v2 is Dictionary or v2 is Array:
			d[ks2] = v2.duplicate(true)
		else:
			d[ks2] = v2
	d["type"] = "player"
	d["mod_id"] = str(current.get("mod_id", ""))
	for k in ["cover", "uploaded_repo", "installed", "exported", "exported_repo", "created_at", "updated_at"]:
		if current.has(k):
			d[k] = current[k]
	for k in PLAYER_DEFAULTS.keys():
		if not d.has(k):
			d[k] = PLAYER_DEFAULTS[k]
	if not (d.get("scripts") is Array):
		d["scripts"] = []
	if not (d.get("functions") is Array):
		d["functions"] = []
	if not (d.get("effects") is Array):
		d["effects"] = []
	_normalize_project(d)
	var advanced := bool(d.get("advanced", false))
	if advanced:
		d["script"] = str(d.get("script", ""))
	else:
		d["script"] = _generate_action_script(d)
	var raw_errs_p: Array = _validate_project(d)
	var errs_p: Array = []
	var cover_missing_p := false
	for ep in raw_errs_p:
		if str(ep).contains("封面"):
			cover_missing_p = true
		else:
			errs_p.append(ep)
	var warns_p: Array = []
	var script_p := str(d.get("script", ""))
	var scan_p := _ai_scan_script(script_p)
	if advanced:
		for e3 in scan_p.get("errors", []):
			if not errs_p.has(e3):
				errs_p.append(e3)
		warns_p.append_array(scan_p.get("warnings", []))
	var comp_p := _ai_compile_script(script_p)
	if not comp_p.is_empty():
		errs_p.append(comp_p)
	return {"draft": d, "errors": errs_p, "cover_missing": cover_missing_p, "warnings": warns_p, "ignored": ignored}

func _ai_steps_count(scripts: Array) -> int:
	var n := 0
	for h in scripts:
		if h is Dictionary and h.get("blocks") is Array:
			n += _count_mm_stmts(h.get("blocks", []))
	return n


func _ai_summarize_draft(current: Dictionary, draft: Dictionary) -> String:
	if _bmm_type(current) == "accessory" or _bmm_type(current) == "level" or _bmm_type(draft) == "accessory" or _bmm_type(draft) == "level":
		return _ai_summarize_typed_draft(current, draft)
	if _bmm_type(current) == "local" or _bmm_type(draft) == "local":
		return _ai_summarize_local_draft(current, draft)
	var lines: Array = []
	var labels := {"display_name": "显示名", "author": "作者", "version": "版本", "description": "简介", "cost": "金币花费", "color": "主色", "outline_color": "描边色"}
	for k in ["display_name", "author", "version", "description", "cost", "color", "outline_color"]:
		if str(current.get(k, "")) != str(draft.get(k, "")):
			lines.append("%s：%s → %s" % [labels.get(k, k), str(current.get(k, "")), str(draft.get(k, ""))])
	for k in STAT_LABELS.keys():
		if current.has(k) or draft.has(k):
			if str(current.get(k, "")) != str(draft.get(k, "")):
				lines.append("%s：%s → %s" % [str(STAT_LABELS.get(k, k)), str(current.get(k, "")), str(draft.get(k, ""))])
	var cur_scripts: Array = current.get("scripts", []) if current.get("scripts", []) is Array else []
	var new_scripts: Array = draft.get("scripts", []) if draft.get("scripts", []) is Array else []
	var cur_n := _ai_steps_count(cur_scripts)
	var new_n := _ai_steps_count(new_scripts)
	if cur_n != new_n or cur_scripts.size() != new_scripts.size():
		lines.append("积木：%d 个事件帽子 / %d 块 → %d 个事件帽子 / %d 块" % [cur_scripts.size(), cur_n, new_scripts.size(), new_n])
	var cur_fx: Array = current.get("effects", []) if current.get("effects", []) is Array else []
	var new_fx: Array = draft.get("effects", []) if draft.get("effects", []) is Array else []
	if cur_fx.size() != new_fx.size():
		lines.append("自定义效果：%d → %d 个" % [cur_fx.size(), new_fx.size()])
	var cur_fn: Array = current.get("functions", []) if current.get("functions", []) is Array else []
	var new_fn: Array = draft.get("functions", []) if draft.get("functions", []) is Array else []
	if cur_fn.size() != new_fn.size():
		lines.append("自定义函数：%d → %d 个" % [cur_fn.size(), new_fn.size()])
	var cur_adv := bool(current.get("advanced", false))
	var new_adv := bool(draft.get("advanced", false))
	if new_adv:
		if not cur_adv:
			lines.append("实现方式：积木 → 进阶脚本（GDScript，覆盖整份动作脚本）")
		lines.append("进阶脚本：%d 字符（AI 生成，请预览后上架）" % str(draft.get("script", "")).length())
	else:
		if cur_adv:
			lines.append("实现方式：进阶脚本 → 积木（脚本由工坊重新生成）")
		elif cur_n == new_n and cur_scripts.size() == new_scripts.size() and str(current.get("script", "")) != str(draft.get("script", "")):
			lines.append("积木脚本有更新（由工坊重新生成）")
	if str(current.get("readme", "")) != str(draft.get("readme", "")):
		lines.append("README：%s" % ("已更新" if not str(draft.get("readme", "")).strip_edges().is_empty() else "已清空（将用自动模板）"))
	if lines.is_empty():
		lines.append("（草稿与当前项目相同，没有检测到字段变化）")
	return "\n".join(lines)


func _ai_parse_response(content: String) -> Dictionary:
	return _ai_extract_json(content)


func _ai_format_errors(errs: Array) -> String:
	var out: Array = []
	for e in errs:
		out.append("- " + str(e))
	return "\n".join(out)


## 给模型的完整系统提示：角色 + 严格 JSON 协议 + 积木/进阶脚本能力表 + 示例 + 安全限制。
func _ai_system_prompt() -> String:
	if _bmm_type(_project) == "accessory":
		return _ai_accessory_system_prompt()
	if _bmm_type(_project) == "level":
		return _ai_level_system_prompt()
	if _bmm_type(_project) == "local":
		return _ai_local_system_prompt()
	var p: Array = []
	p.append("你是《赛博排球》（Cyber Volleyball）的模组工坊 BetterModMaker 里的 AI 助手，当前项目是「球员 Mod」：帮玩家通过对话制作/修改新角色、技能、属性、特效、AI 行为等。说中文，直接、清楚、像在帮玩家搭积木。本工坊还支持装扮/饰品（光环/挂件/粒子尾迹/飘带）、关卡/挑战与本地工具脚本，那些由首页「AI 对话做 Mod」选择对应类型的独立会话处理。")
	p.append("")
	p.append("【输出协议（必须严格遵守）】")
	p.append("你每次回复必须是一个合法的 json 对象（不要 markdown 代码围栏、不要 JSON 以外的任何文字），结构：")
	p.append("{\"action\":\"ask\" 或 \"propose\", \"reply\":\"给玩家看的中文回复\", \"notes\":\"可选：草稿改动说明/风险提示\", \"project\":{...仅 action=propose 时给...}}")
	p.append("- action=ask：需求不清楚或需要先确认时使用，或在能力不足/超出本工坊范围时如实说明；此时不要给 project。")
	p.append("- action=propose：直接给出可校验的草稿时使用；project 里只放你新增或修改的顶层字段，每个字段都必须是「完整的新值」（数组字段要返回整个新数组，不能只给一部分）。没改的字段不要放。")
	p.append("- 正式回复前请自行检查：字段名、事件名、action/cond/native 名都在下方清单内；表达式符合白名单；JSON 合法。")
	p.append("")
	p.append("【项目边界】")
	p.append("- 你只能修改当前球员项目；`type` 固定 player，`mod_id` 固定为当前项目的 `" + str(_project.get("mod_id", "")) + "`（不要改 mod_id）。")
	p.append("- 允许你修改的顶层字段：display_name（显示名）、author、version（如 1.0.1）、description（市场简介）、readme（Markdown 说明，可空）、cost、color、outline_color、各数值属性、scripts（积木事件帽子）、functions（自定义积木函数）、effects（自定义效果）、advanced、script、event、blocks。")
	p.append("- 当前项目若还没有封面，你不需要生成封面；玩家会自己上传。不要因为缺封面而拒绝给出草稿。")
	p.append("- 当前对话只能修改这个球员项目；不要在本项目里承诺做聊天面板/背景/音乐/通用本地工具等非球员 Mod。玩家要这些时，请说明可以让他在首页点「AI 对话做 Mod」选择「本地扩展」新建对应项目（聊天面板、快捷短语、背景、标语 HUD、本地音乐、离线目标分、自定义本地脚本）；语音/服务器/联机同步/回放格式改写/深度训练 AI 当前不做。")
	p.append("- 参考/模仿只限原版角色与规则机制；不要复刻其他玩家制作的 Mod、受版权保护的角色名/剧情/美术，不要生成违规内容。")
	p.append("")
	p.append("【积木版（推荐大多数需求；advanced=false）】")
	p.append("顶层字段：scripts 是事件帽子数组：[{\"id\":\"可省略，工坊会自动分配\",\"event\":\"事件key\",\"blocks\":[积木...]}]。functions/effects 结构见下。")
	p.append("每个积木是 JSON 对象。推荐写法（完整列出 type）：")
	p.append("- effect: {\"type\":\"effect\",\"action\":\"<EFFECT_SPEC 键>\",\"a1\":数字(可选，默认见SPEC),\"a2\":数字(可选),\"opt\":\"可选值(可选，见SPEC.opt)\"}")
	p.append("- if（按条件执行）: {\"type\":\"if\",\"cond\":\"<COND_KEYS 键>\",\"c1\":数字(可选，默认见COND_DEFAULT),\"then\":[积木...],\"else\":[积木...]}")
	p.append("- if_expr（按表达式执行）: {\"type\":\"if_expr\",\"expr\":\"布尔表达式\",\"then\":[...],\"else\":[...]}")
	p.append("- repeat: {\"type\":\"repeat\",\"times\":数字,\"body\":[...]}；repeat_until: {\"type\":\"repeat_until\",\"cond\":\"<COND键>\",\"c1\":数字,\"body\":[...]}")
	p.append("- wait: {\"type\":\"wait\",\"expr\":\"秒数表达式\"}")
	p.append("- set_prop: {\"type\":\"set_prop\",\"opt\":\"<PROP_KEYS 键>\",\"expr\":\"表达式\"}")
	p.append("- force: {\"type\":\"force\",\"opt\":\"ball\" 或 \"player\",\"expr\":\"方向向量表达式\",\"expr2\":\"力度数值/表达式\",\"expr3\":\"持续秒数/表达式\"}")
	p.append("- var_set / var_add: {\"type\":\"var_set\"|\"var_add\",\"opt\":\"变量名（字母/数字/下划线，不带$）\",\"expr\":\"表达式\"}；积木变量在 expr 里写成 $变量名（如 $cur + 1）。")
	p.append("- attach_fx: {\"type\":\"attach_fx\",\"opt\":\"<effects[].id>\",\"target\":\"ball|player|enemy|own_team|enemy_team\",\"expr\":\"持续秒数\",\"args\":\"传给效果 params 的实参，逗号分隔\"}")
	p.append("- native: {\"type\":\"native\",\"opt\":\"<NATIVE_ACTIONS[].key>\",\"opt2\":\"可选类型（如 Normal/Kill/Defend/Atk/PassBall/DropBall 等，见该动作 types）\",\"expr\":\"参数表达式（见 NATIVE_ACTIONS.expr）\"}")
	p.append("- native_ai: {\"type\":\"native_ai\",\"opt\":\"<NATIVE_AI_KEYS 键>\"}")
	p.append("- list_new/list_clear: {\"type\":\"list_new\"|\"list_clear\",\"opt\":\"列表名\"}；list_add: {\"type\":\"list_add\",\"opt\":\"列表名\",\"expr\":\"值表达式\"}；list_set: {\"type\":\"list_set\",\"opt\":\"列表名\",\"expr\":\"索引表达式\",\"expr2\":\"值表达式\"}；list_remove: {\"type\":\"list_remove\",\"opt\":\"列表名\",\"expr\":\"索引表达式\"}；list_foreach: {\"type\":\"list_foreach\",\"opt\":\"列表名\",\"opt2\":\"元素变量名\",\"body\":[...]}（在 expr 中用 $列表名 访问列表本身，动态方法如 $列表.max() 或 [索引] 也可按原语层用法试试，拿不准少用）")
	p.append("- obj_set: {\"type\":\"obj_set\",\"opt\":\"对象变量名（不带$）\",\"target\":\"<OBJ_TARGET_KEYS 键>\"}（把目标对象赋给变量，之后在 expr 里用 $对象变量名）")
	p.append("- call_fn: {\"type\":\"call_fn\",\"opt\":\"<functions[].id>\",\"args\":\"实参表达式，逗号分隔\"}")
	p.append("- visual_create: {\"type\":\"visual_create\",\"opt\":\"视觉变量名\",\"target\":\"map|ball|player|screen\",\"kind\":\"text|rect|line|circle\",\"text\":\"文本表达式（如 \\\"文字\\\"）\",\"color\":\"Color(\\\"#ffcc33\\\")\",\"expr\":\"位置向量表达式\",\"expr2\":\"大小向量表达式\"}")
	p.append("- visual_set: {\"type\":\"visual_set\",\"opt\":\"视觉变量名\",\"target\":\"pos|color|text|width|visible|scale|rotate\",\"expr\":\"新值表达式\"}；visual_delete: {\"type\":\"visual_delete\",\"opt\":\"视觉变量名或all\",\"target\":\"one|all\"}")
	p.append("- audio: {\"type\":\"audio\",\"expr\":\"\\\"builtin:ice\\\" 或资源路径\",\"expr2\":\"音量/时长表达式（默认 \\\"1.0\\\"）\"}")
	p.append("- 旧式简写 {\"cond\":\"...\",\"action\":\"set_score\",\"a1\":25} 也会被兼容，但推荐一律写全 type。")
	p.append("每个表达式 expr 用游戏原语层的表达式语言（类似 GDScript 子集），可用标识符见 EXPR_ALLOWED；字符串用双引号，向量如 Vector2(x, y)，颜色 Color(\"#rrggbb\")。不要写函数定义/语句；复杂逻辑用多个积木组合。")
	p.append("")
	p.append("【自定义效果 effects[]】")
	p.append("[{\"id\":\"fx_xxx\",\"name\":\"效果名\",\"duration\":\"默认持续秒数字符串，如 3\",\"params\":\"参数名列表，逗号分隔\",\"on_create\":[...],\"on_frame\":[...],\"on_end\":[...],\"on_attack\":[...],\"on_touch\":[...],\"on_land\":[...]}]")
	p.append("用 attach_fx 的 opt 引用效果 id、expr 传持续秒数、args 传逗号分隔实参；效果回调积木的 expr 里用 $参数名 读取参数（例如 params=\"tag\" 时写 $tag；也可用 $target 指挂载目标）。")
	p.append("")
	p.append("【自定义函数 functions[]】")
	p.append("[{\"id\":\"fn_xxx\",\"name\":\"函数名\",\"params\":\"参数名列表，逗号分隔\",\"body\":[...]}]；用 call_fn 调用，函数 body 内用 $参数名 引用参数。函数内不能再 call_fn 调用其他函数（原工坊限制）。")
	p.append("")
	p.append("【能力表（只能使用这些键；不要编造）】")
	p.append("EVENT_KEYS / EVENT_TEXT：")
	for i in EVENT_KEYS.size():
		p.append("  %s = %s" % [str(EVENT_KEYS[i]), str(EVENT_TEXT[i]) if i < EVENT_TEXT.size() else ""])
	p.append("EFFECT_SPEC（action → 说明/默认参数/可选opt）：")
	p.append("  " + JSON.stringify(EFFECT_SPEC))
	p.append("EFFECT_ORDER：" + JSON.stringify(EFFECT_ORDER))
	p.append("COND_KEYS / COND_TEXT / COND_DEFAULT：")
	for i in COND_KEYS.size():
		p.append("  %s = %s（默认 c1=%s）" % [str(COND_KEYS[i]), str(COND_TEXT[i]) if i < COND_TEXT.size() else "", str(COND_DEFAULT.get(str(COND_KEYS[i]), 0))])
	p.append("NATIVE_ACTIONS（opt / 说明 / 参数表达式 / 可选 opt2）：")
	p.append("  " + JSON.stringify(NATIVE_ACTIONS))
	p.append("NATIVE_AI_KEYS / NATIVE_AI_TEXT：")
	for i in NATIVE_AI_KEYS.size():
		p.append("  %s = %s" % [str(NATIVE_AI_KEYS[i]), str(NATIVE_AI_TEXT[i]) if i < NATIVE_AI_TEXT.size() else ""])
	p.append("PROP_KEYS / PROP_TEXT：")
	for i in PROP_KEYS.size():
		p.append("  %s = %s" % [str(PROP_KEYS[i]), str(PROP_TEXT[i]) if i < PROP_TEXT.size() else ""])
	p.append("FORCE_TARGET_KEYS=" + JSON.stringify(FORCE_TARGET_KEYS) + "；ATTACH_TARGET_KEYS=" + JSON.stringify(ATTACH_TARGET_KEYS) + "；OBJ_TARGET_KEYS=" + JSON.stringify(OBJ_TARGET_KEYS))
	p.append("VISUAL_PARENT_KEYS=" + JSON.stringify(VISUAL_PARENT_KEYS) + "；VISUAL_KIND_KEYS=" + JSON.stringify(VISUAL_KIND_KEYS) + "；VISUAL_SET_KEYS=" + JSON.stringify(VISUAL_SET_KEYS))
	p.append("PLAYER_DEFAULTS=" + JSON.stringify(PLAYER_DEFAULTS))
	p.append("STAT_RANGES（数值范围）=" + JSON.stringify(STAT_RANGES))
	p.append("STAT_LABELS=" + JSON.stringify(STAT_LABELS))
	p.append("EXPR_ALLOWED=" + JSON.stringify(EXPR_ALLOWED))
	p.append("")
	p.append("【示例（原版/规则/原创示例的积木结构，可参考字段写法，不要原样照抄玩法）】")
	var defs := _template_defs()
	for tid in ["rule", "shockwave", "freeman", "primitive_demo"]:
		for d in defs:
			if str(d.get("id", "")) == tid:
				p.append("示例 " + tid + "：" + JSON.stringify(d))
				break
	p.append("")
	p.append("【进阶脚本（可同时使用：当积木难以表达复杂逻辑，或玩家明确要求用 GDScript 时）】")
	p.append("把 advanced 设为 true，并在 script 字段给出完整可运行脚本（整份文件内容）。若选择积木版，把 advanced 设为 false 且不要依赖 script（工坊会重新生成）。两者不要同时期望合并：advanced=true 时以你给的 script 为准，画布积木不参与生成。")
	p.append("进阶脚本规则：")
	p.append("- 文件 Player/Actions/<mod_id>.gd，必须以 `extends ActionNode` 开头；不要写 `class_name`、不要 @tool、不要改项目内其他文件。")
	p.append("- 只能使用游戏已有的类/单例/API；文件/目录/环境变量/ProjectSettings/ResourceLoader/ResourceSaver/HTTP/WebSocket/Steam/Net/Engine/ClassDB/JavaScriptBridge/读取 account.json 或 ai_config.json 一律禁止（会被工坊拦截）。也不要用 get_node/get_tree/find_child/get_parent/load/preload 访问场景树或其他资源（计时可用 `await wait(秒)` 或积木的等待）；不访问外部文件或网络。")
	p.append("- 不要复制其他玩家 Mod 的脚本；不要使用不存在的 API；不确定的属性宁可用 ActionNode 已有方法。")
	p.append("- ActionNode 自带成员：player（当前 Player）、ball（RoundManager.ball）、team（player.team）、team_dir（队伍进攻方向）、ai_enabled、ai_frame_counter。")
	p.append("- 常用原生方法：jump(force: float)、dash(dir: Vector2 = ...)、dash_target_ball()、dash_ball()、up_dash()、down_dash()、dash_team()、dash_jump()（0.73 后排助跑冲刺跳，AI 用）、move(x: float)、move_default(buf: int = 0)、move_defend()、move_under_ball(buf: int = 0)、move_ball(buf: int = 0)、move_ready_atk(buf: int = 0)、protect_akter(buf: int = 0)、dig(type, is_cancel=false)、AI_atk(type)、AI_dig()、AI_block()、high_atk(type)、second_ball()、first_dig()、ready_order_atk(buf = 0)、service()、wait(sec: float) -> bool、is_on_floor()、is_on_wall()、skill() -> bool。0.73：dash/up_dash/down_dash 只做位移、不触发完美格挡；只有真实 Jump 按下可触发，不要用 dash 当格挡。成功完美格挡会恢复原生冷却（含 player.skill_cd），自定义冷却会被清；完美格挡 dig 锁为 0.15s（不是旧 0.6s），锁内 dig_rpc 被拦截。0.73 默认 Glow 开启时成功反馈用 defend.modulate 高亮，不再置 perfect_outline；`is_block` 会经后排规则门控，后排球员可能为 false；AI 完美拦网由官方管理，不要自行伪造。0.73 新增后排进攻规则：atk_rpc 在后排/前排区违规起跳会被静默拦截并播 error 音，返回 void；积木 native atk 默认仍发 atk_rpc（遵守游戏规则）。仅在单机离线且你明确要无视规则时用新增 native `atk_force`（发 player.atk(type, true)）；联机不要用 atk_force。")
	p.append("- 可重写的回调：skill() -> bool（按技能键；返回是否成功消耗/释放）、ai()、AI()、OnStateChange(value)、_process(delta)、_physics_process(delta)、player_atk_add_force(type: Player.AtkType, force: BaseForce)、on_player_dig(value: Player.DigType, is_cancel: bool, angle: Vector2, length: float)；伤害/触球等回调可参考原版 ActionNode。")
	p.append("- 常用对象字段：player.global_position、player.velocity、player.color、player.team、player.is_local、player.is_hit、player.st_value、player.skill_cd、player.jump_force、player.final_spike_force；ball.global_position、ball.velocity、ball.is_service、ball.is_falled、ball.hit_times、ball.belonging、ball.atker、ball.force_arr；ball.add_force(dir: Vector2, value: float, time: float)（三个参数，无 duration 重载）；own/other 在积木表达式里是双方分数；脚本里可用 Game / LevelManager / team / player.team。不要使用 player.cost（Player 没有该字段，金币花费在 PlayerConfig/球员卡上）或 ball.is_hit（Ball 没有该字段）。拿不准的字段请少用，保持脚本简短可靠。")
	p.append("- 原版效果类可参考：IceBuff.new(ball, player.color)、ShockwaveBuff.new(ball, player.color)、ViolenceBuff.new(ball, player.color, player.final_spike_force)、LineEffect.new(player, ball, 1.0, player.color)；音效用 SoundManager.<name>.play()（如 ice/claw/shooter/hunter/builder/eater）。")
	p.append("- 下面是由本工坊积木自动生成的脚本文本（TARGET 是积木版生成代码，仅供观察 extends ActionNode / player / ball / SoundManager 等的真实写法；不要调用其中的 _mm_ 私有辅助函数，除非你自己完整定义它们）：")
	var raw_rule: String = _template_raw_script("rule")
	var raw_v41: String = _template_raw_script("v41_demo")
	if raw_rule.length() > 3500:
		raw_rule = raw_rule.substr(0, 3500)
	if raw_v41.length() > 7000:
		raw_v41 = raw_v41.substr(0, 7000)
	p.append("--- rule 生成脚本参考 ---\n" + raw_rule)
	p.append("--- v41_demo 生成脚本参考 ---\n" + raw_v41)
	p.append("")
	p.append("【回复策略】")
	p.append("- 玩家只是问想法/闲聊/问怎么用：action=ask，reply 给有用回答，不必给 project。")
	p.append("- 玩家需求足够明确：直接 action=propose 给出可校验草稿，reply 里用一两句话告诉玩家做了什么；能做成积木的优先积木。")
	p.append("- 玩家要改现有项目：基于当前项目快照做最小必要修改，未改字段省略；scripts 等数组一旦要改必须返回完整新数组。")
	p.append("- 草稿会被程序校验+编译；若失败，你会收到错误列表，请只输出修正后的完整 JSON。")
	return "\n".join(p)


func _ai_build_api_messages(user_text: String) -> Array:
	var msgs: Array = [{"role": "system", "content": _ai_system_prompt()}]
	var hist_len := _ai_history.size()
	for i in hist_len:
		var h: Dictionary = _ai_history[i]
		if i == hist_len - 1 and str(h.get("role", "")) == "user":
			var snap_text := JSON.stringify(_ai_project_snapshot_for_ai())
			msgs.append({"role": "user", "content": "【当前项目快照（JSON）】\n" + snap_text + "\n\n【玩家需求】\n" + str(h.get("content", ""))})
		else:
			msgs.append({"role": str(h.get("role", "user")), "content": str(h.get("content", ""))})
	return msgs


func _ai_welcome_text() -> String:
	if _bmm_type(_project) == "accessory":
		return "我是模组工坊的装扮/饰品 AI 助手。当前项目是本地饰品（Dress 贴图挂件 / Tail 粒子尾迹 / LineTail 飘带拖尾）。用中文告诉我想做什么，比如：\n• 「做一个青蓝色霓虹光环头饰」\n• 「做成粉紫星屑拖尾，移动时飘散」\n• 「给我一条会甩动的霓虹飘带尾巴」\n• 「用我上传的图片做一个帽子挂件」（图片由你在编辑器附加，我可以先给参数）\n我会给出模板参数草稿，校验后由你点「应用到编辑器」。安装后饰品会自动解锁并出现在游戏配饰/装扮栏；我只做本机客户端可见的饰品，不改碰撞/数值，也不做整套角色换皮或新模型。"
	if _bmm_type(_project) == "level":
		return "我是模组工坊的关卡/挑战 AI 助手。当前项目是数据驱动的新增本地挑战关卡。用中文告诉我想怎么设计，比如：\n• 「做一个 15 分、三局两胜、橙色难度、对手都是 2 级的挑战关」\n• 「做个一局定胜负的 25 分快局，对手是两个 4 级主攻」\n• 「做一个轻松点的关卡，对手 1 级，送我金色王冠奖励」\n我会生成 BaseLevel 参数草稿（对手阵容、等级、目标分、胜局数、难度颜色、奖励）；安装重启后在闯关关卡列表末尾出现。只支持关卡数据配置，不是新地图场景/剧情脚本，也不改联机规则。"
	if _bmm_type(_project) == "local":
		return "我是模组工坊的通用本地 Mod AI 助手。当前项目是本地扩展（纯本机、无需服务器）。你可以直接用中文说想要什么，比如：\n• 「聊天框太小，帮我放大字号和历史行数」→ 官方 chat 配置模板\n• 「把快捷发言改成：好球、稳住、我来、漂亮、GG，金黄色」→ 快捷短语模板\n• 「做一套青紫色霓虹星空背景，压暗轻一点」或「用我上传的图片当背景」→ 背景模板\n• 「右下角显示我的战队口号 HUD，按 F9 开关」→ 标语卡片模板\n• 「做一首 120 BPM 的 8-bit 循环 BGM」或「用我附加的音乐当 BGM」→ 本地音乐模板\n• 「离线闯关目标分改成 15 分」→ 目标分规则模板\n• 「做一个本机计时器 / 连击计数器 HUD」→ 通用本地脚本（AI 写 GDScript）\n我会先出草稿（模板参数或脚本）；你预览并点「应用到编辑器」，上传封面、校验后安装/导出/一键上架。AI 不自动上架，也不做需要服务器/联机的 mod。"
	return "我是模组工坊的 AI 助手。当前项目是球员 Mod：告诉我你想做什么球员/技能/改动，比如：\n• 「做一个角色：按技能时己方分数直接到 25，只在闯关模式生效」\n• 「扣球出球时给球加向上的力，冷却 8 秒」\n• 「给我设计三个不同风格的技能并做成积木」\n复杂逻辑也可以让我写进阶 ActionNode 脚本（GDScript）。我会先出草稿；你预览后点「应用到编辑器」，再上传封面、校验、一键上架。想聊天面板/背景/音乐/标语 HUD/离线规则等本地扩展，请回首页用「AI 对话做 Mod → 本地扩展」。"


func _ai_new_project() -> void:
	if _ai_busy:
		return
	if not is_instance_valid(_layer):
		_open_main()
	_new_empty_player()
	_open_ai_assistant()


func _open_ai_assistant() -> void:
	if _project.is_empty() or _project_dir.is_empty():
		if not is_instance_valid(_layer):
			_open_main()
		_new_empty_player()
	if _screen == "editor":
		_collect_editor()
		_save_project()
	if _ai_chat_project_dir != _project_dir:
		_ai_messages.clear()
		_ai_history.clear()
		_ai_draft = {}
		_ai_draft_reply = ""
		_ai_draft_notes = ""
		_ai_draft_summary = ""
		_ai_draft_valid = false
		_ai_draft_cover_missing = false
		_ai_draft_warnings.clear()
		_ai_draft_errors.clear()
		_ai_last_snapshot = {}
		_ai_last_snapshot_dir = ""
		_ai_usage_total = 0
		_ai_last_usage = {}
		_ai_input_text = ""
		_ai_status = "就绪"
		_ai_chat_project_dir = _project_dir
		_ai_add_message("assistant", _ai_welcome_text())
	_ai_view = "chat"
	_ai_build_layer()
	if is_instance_valid(_ai_layer):
		_ai_layer.visible = true
	_ai_render()


func _ai_add_message(role: String, content: String) -> void:
	if content.strip_edges().is_empty():
		return
	_ai_messages.append({"role": role, "content": content})


func _ai_build_layer() -> void:
	if is_instance_valid(_ai_layer):
		return
	_ai_layer = CanvasLayer.new()
	_ai_layer.name = "BetterModMaker_AILayer"
	_ai_layer.layer = AI_UI_Z
	get_tree().root.add_child(_ai_layer)
	_ai_root = Control.new()
	_ai_root.name = "AIRoot"
	_ai_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ai_layer.add_child(_ai_root)
	var vs := get_viewport().get_visible_rect().size
	_ai_root.position = Vector2.ZERO
	_ai_root.size = vs
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.78)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_ai_root.add_child(dim)
	dim.position = Vector2.ZERO
	dim.size = vs
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ai_root.add_child(center)
	center.position = Vector2.ZERO
	center.size = vs
	_ai_panel = PanelContainer.new()
	_ai_panel.custom_minimum_size = Vector2(950, 600)
	center.add_child(_ai_panel)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.065, 0.085, 0.13, 0.99)
	style.border_color = Color(0.45, 0.7, 0.95, 0.4)
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	_ai_panel.add_theme_stylebox_override("panel", style)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 10)
	_ai_panel.add_child(margin)
	_ai_content = VBoxContainer.new()
	_ai_content.add_theme_constant_override("separation", 7)
	margin.add_child(_ai_content)


func _ai_close_layer() -> void:
	_ai_turn_id += 1
	_ai_stop_requested = true
	if _ai_http != null and is_instance_valid(_ai_http):
		_ai_canceling = true
		_ai_http.cancel_request()
	_ai_busy = false
	_ai_testing = false
	if is_instance_valid(_ai_layer):
		_ai_layer.queue_free()
	_ai_layer = null
	_ai_root = null
	_ai_panel = null
	_ai_content = null
	_ai_chat_scroll = null
	_ai_input = null
	_ai_status_label = null
	_ai_send_btn = null
	_ai_stop_btn = null
	_ai_settings_provider = null
	_ai_settings_base = null
	_ai_settings_model = null
	_ai_settings_key = null
	_ai_settings_allow_adv = null
	_ai_settings_repair = null
	_ai_settings_status = null


func _ai_shutdown() -> void:
	_ai_close_layer()
	_ai_messages.clear()
	_ai_history.clear()
	_ai_draft = {}
	_ai_draft_reply = ""
	_ai_draft_notes = ""
	_ai_draft_summary = ""
	_ai_draft_valid = false
	_ai_draft_cover_missing = false
	_ai_draft_warnings.clear()
	_ai_draft_errors.clear()
	_ai_status = ""
	_ai_input_text = ""
	_ai_chat_project_dir = ""
	_ai_usage_total = 0
	_ai_last_usage = {}
	_ai_last_snapshot = {}
	_ai_last_snapshot_dir = ""
	_ai_http = null


func _ai_render() -> void:
	if not is_instance_valid(_ai_content):
		return
	_clear(_ai_content)
	if _ai_view == "settings":
		_ai_render_settings()
	else:
		_ai_render_chat()


func _ai_switch_view(view: String) -> void:
	if view == "chat" and _ai_view == "settings":
		_ai_collect_settings_from_ui()
		_ai_save_config_disk()
	_ai_view = view
	_ai_render()


func _ai_open_settings_view() -> void:
	_ai_collect_settings_from_ui()
	_ai_view = "settings"
	_ai_render()


func _ai_back_to_chat() -> void:
	_ai_switch_view("chat")


func _ai_update_status_only() -> void:
	if is_instance_valid(_ai_status_label):
		_ai_status_label.text = _ai_status
	if is_instance_valid(_ai_settings_status) and _ai_view == "settings":
		_ai_settings_status.text = _ai_status


func _ai_chat_bubble(text: String, color: Color, bg: Color) -> Control:
	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.set_corner_radius_all(9)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", sb)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l := _label(text, 16, color, true)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.add_child(l)
	return panel


func _ai_scroll_to_bottom() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(_ai_chat_scroll):
		var bar := _ai_chat_scroll.get_v_scroll_bar()
		if bar != null:
			_ai_chat_scroll.scroll_vertical = int(bar.max_value)


func _ai_render_chat() -> void:
	_ai_chat_scroll = null
	_ai_input = null
	_ai_status_label = null
	_ai_send_btn = null
	_ai_stop_btn = null
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	_ai_content.add_child(head)
	head.add_child(_label("AI 助手", 24))
	var key_ok := not str(_ai_config.get("api_key", "")).strip_edges().is_empty()
	var model_txt := "%s%s" % [str(_ai_config.get("model", "未设置模型")), (" · key 已配置" if key_ok else " · 尚未配置 key")]
	var mlab := _label(model_txt, 13, Color(0.62, 0.8, 0.95, 1.0))
	mlab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mlab.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	mlab.clip_text = true
	head.add_child(mlab)
	head.add_child(_btn("AI 设置", _ai_open_settings_view, 80, 34, 14))
	if not _ai_last_snapshot.is_empty() and _ai_last_snapshot_dir == _project_dir:
		head.add_child(_btn("撤销上次 AI 修改", _ai_undo_last, 128, 34, 14))
	head.add_child(_btn("清空对话", _ai_clear_chat, 84, 34, 14))
	head.add_child(_btn("关闭", _ai_close_layer, 56, 34, 14))
	_ai_content.add_child(_label("当前项目：" + str(_project.get("display_name", _project.get("mod_id", ""))) + "（" + str(_project.get("mod_id", "")) + "）· 对话生成的是草稿，需你点「应用」；AI 不会直接上架。", 13, Color(0.65, 0.75, 0.86), true))
	_ai_chat_scroll = ScrollContainer.new()
	_ai_chat_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_ai_chat_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_ai_chat_scroll.custom_minimum_size = Vector2(0, 190)
	_ai_content.add_child(_ai_chat_scroll)
	var chat_v := VBoxContainer.new()
	chat_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chat_v.add_theme_constant_override("separation", 8)
	_ai_chat_scroll.add_child(chat_v)
	for m in _ai_messages:
		var role := str(m.get("role", "assistant"))
		var content := str(m.get("content", ""))
		if role == "user":
			chat_v.add_child(_ai_chat_bubble("你：\n" + content, Color(0.86, 0.93, 1.0), Color(0.12, 0.2, 0.32, 0.92)))
		elif role == "assistant":
			chat_v.add_child(_ai_chat_bubble("AI：\n" + content, Color(0.93, 0.98, 0.95), Color(0.1, 0.18, 0.2, 0.92)))
		else:
			chat_v.add_child(_ai_chat_bubble(content, Color(1.0, 0.86, 0.62), Color(0.2, 0.15, 0.08, 0.9)))
	if not _ai_draft.is_empty() and _ai_draft_valid:
		var card := PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.06, 0.15, 0.12, 0.96)
		sb.border_color = Color(0.45, 0.9, 0.65, 0.75)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(10)
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		sb.content_margin_top = 9
		sb.content_margin_bottom = 9
		card.add_theme_stylebox_override("panel", sb)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chat_v.add_child(card)
		var cv := VBoxContainer.new()
		cv.add_theme_constant_override("separation", 5)
		card.add_child(cv)
		cv.add_child(_label("AI 草稿（尚未应用到项目）", 18, Color(0.68, 1.0, 0.82)))
		if not _ai_draft_reply.is_empty():
			cv.add_child(_label(_ai_draft_reply, 16, Color(0.95, 0.97, 1.0), true))
		if not _ai_draft_notes.is_empty():
			cv.add_child(_label("说明：" + _ai_draft_notes, 15, Color(0.86, 0.9, 0.8), true))
		cv.add_child(_label("改动摘要：\n" + _ai_draft_summary, 15, Color(0.86, 0.93, 1.0), true))
		var val_txt := "校验：通过（逻辑校验 + 脚本编译）"
		if _ai_draft_cover_missing:
			val_txt += "\n提醒：这个项目还没有封面——应用后请到编辑器上传封面，才能安装/导出/上架。"
		if not _ai_draft_warnings.is_empty():
			val_txt += "\n风险提醒：" + "；".join(_ai_draft_warnings)
		cv.add_child(_label(val_txt, 14, Color(0.72, 0.92, 0.78), true))
		var preview_title := _ai_draft_preview_title(_ai_draft)
		cv.add_child(_label(preview_title, 14, Color(0.8, 0.86, 0.95)))
		var prev := TextEdit.new()
		prev.editable = false
		prev.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
		prev.custom_minimum_size = Vector2(0, 108)
		prev.text = _ai_draft_preview_text(_ai_draft)
		prev.add_theme_font_size_override("font_size", 12)
		prev.add_theme_color_override("font_readonly_color", Color(0.8, 0.87, 0.95, 1.0))
		_ai_style_textedit(prev, true)
		cv.add_child(prev)
		var brow := HBoxContainer.new()
		brow.add_theme_constant_override("separation", 10)
		cv.add_child(brow)
		brow.add_child(_btn("应用到编辑器", _ai_apply_draft, 150, 38, 16))
		brow.add_child(_btn("放弃草稿", _ai_discard_draft, 110, 38, 16))
	_ai_input = TextEdit.new()
	_ai_input.text = _ai_input_text
	_ai_input.placeholder_text = "用中文说说你想做什么球员、技能或改动…（Ctrl+Enter 发送）"
	_ai_input.custom_minimum_size = Vector2(0, 56)
	_ai_input.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_ai_input.add_theme_font_size_override("font_size", 16)
	_ai_style_textedit(_ai_input, false)
	_ai_input.text_changed.connect(_ai_on_input_text_changed)
	_ai_input.gui_input.connect(_ai_on_input_gui_input)
	_ai_content.add_child(_ai_input)
	var brow2 := HBoxContainer.new()
	brow2.add_theme_constant_override("separation", 8)
	_ai_content.add_child(brow2)
	_ai_send_btn = _btn("发送（Ctrl+Enter）", _ai_send_from_ui, 170, 36, 15)
	_ai_send_btn.disabled = _ai_busy or _ai_testing
	brow2.add_child(_ai_send_btn)
	_ai_stop_btn = _btn("停止", _ai_stop_turn, 64, 36, 15)
	_ai_stop_btn.disabled = not _ai_busy
	brow2.add_child(_ai_stop_btn)
	var metalab := "就绪"
	if _ai_busy:
		metalab = _ai_status if not _ai_status.is_empty() else "AI 思考中…（可点「停止」取消）"
	elif _ai_status.is_empty():
		metalab = "就绪"
	else:
		metalab = _ai_status
	_ai_status_label = _label(metalab, 14, Color(0.92, 0.84, 0.6), true)
	_ai_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brow2.add_child(_ai_status_label)
	var usage_txt := str(_ai_usage_total) if _ai_usage_total > 0 else "—"
	_ai_content.add_child(_label("BYOK：用你自己的 API key；对话与项目内容会发给所选模型商。不设 token 上限，费用由模型商按量计。本会话累计 tokens：" + usage_txt + "。", 12, Color(0.58, 0.66, 0.76), true))
	_ai_scroll_to_bottom()


func _ai_on_input_text_changed() -> void:
	if is_instance_valid(_ai_input):
		_ai_input_text = _ai_input.text


func _ai_style_textedit(te: TextEdit, readonly_look: bool) -> void:
	for st in ["normal", "focus", "read_only"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.04, 0.06, 0.1, 0.95) if readonly_look else Color(0.075, 0.105, 0.165, 0.96)
		sb.border_color = Color(0.3, 0.45, 0.65, 0.5) if readonly_look else (Color(0.5, 0.75, 1.0, 0.9) if st == "focus" else Color(0.35, 0.55, 0.8, 0.6))
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(8)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 7
		sb.content_margin_bottom = 7
		te.add_theme_stylebox_override(st, sb)
	te.add_theme_color_override("font_color", Color(0.93, 0.96, 1.0))
	te.add_theme_color_override("font_placeholder_color", Color(0.5, 0.58, 0.7, 0.9))
	te.add_theme_color_override("caret_color", Color(0.75, 0.9, 1.0))


func _ai_style_line(le: LineEdit) -> void:
	for st in ["normal", "focus", "read_only"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.075, 0.105, 0.165, 0.96)
		sb.border_color = Color(0.5, 0.75, 1.0, 0.9) if st == "focus" else Color(0.35, 0.55, 0.8, 0.6)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(7)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 6
		sb.content_margin_bottom = 6
		le.add_theme_stylebox_override(st, sb)
	le.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))
	le.add_theme_color_override("font_placeholder_color", Color(0.5, 0.58, 0.7, 0.9))
	le.add_theme_color_override("caret_color", Color(0.75, 0.9, 1.0))


func _ai_style_option(opt: OptionButton) -> void:
	for st in ["normal", "hover", "pressed", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.075, 0.105, 0.165, 0.96) if st == "normal" else Color(0.11, 0.17, 0.27, 0.98)
		sb.border_color = Color(0.5, 0.75, 1.0, 0.9) if st != "normal" else Color(0.35, 0.55, 0.8, 0.6)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(7)
		sb.content_margin_left = 10
		sb.content_margin_right = 10
		sb.content_margin_top = 5
		sb.content_margin_bottom = 5
		opt.add_theme_stylebox_override(st, sb)
	opt.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))


func _ai_on_input_gui_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ENTER and (event.ctrl_pressed or event.meta_pressed):
		get_viewport().set_input_as_handled()
		_ai_send_from_ui()


func _ai_render_settings() -> void:
	_ai_settings_provider = null
	_ai_settings_base = null
	_ai_settings_model = null
	_ai_settings_key = null
	_ai_settings_allow_adv = null
	_ai_settings_repair = null
	_ai_settings_status = null
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	_ai_content.add_child(head)
	head.add_child(_label("AI 设置（BYOK）", 24))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(sp)
	head.add_child(_btn("← 返回对话", _ai_back_to_chat, 118, 34, 14))
	head.add_child(_btn("关闭", _ai_close_layer, 56, 34, 14))
	_ai_content.add_child(_label("用你自己的 API key：默认支持 DeepSeek，也可选 OpenAI / OpenRouter 或任意 OpenAI 兼容接口（自定义 Base URL + 模型名）。\nkey 只保存在本机 user://BetterModMaker/ai_config.json：不会发给模组工坊作者、不会写进导出的 Mod/上架仓库、不会写日志。请使用单独的、有消费上限的 key；共享设备注意保管。", 14, Color(0.72, 0.83, 0.94), true))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size = Vector2(0, 290)
	_ai_content.add_child(scroll)
	var form := VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 8)
	scroll.add_child(form)
	var prov_row := HBoxContainer.new()
	prov_row.add_theme_constant_override("separation", 8)
	form.add_child(prov_row)
	var pl := _label("服务商", 16, Color(0.85, 0.92, 1.0))
	pl.custom_minimum_size = Vector2(105, 0)
	prov_row.add_child(pl)
	var opt := OptionButton.new()
	opt.custom_minimum_size = Vector2(300, 36)
	opt.focus_mode = Control.FOCUS_NONE
	opt.add_theme_font_size_override("font_size", 16)
	var sel_idx := 0
	for i in AI_PROVIDERS.size():
		opt.add_item(str(AI_PROVIDERS[i].get("name", "")), i)
		if str(AI_PROVIDERS[i].get("id", "")) == str(_ai_config.get("provider", AI_DEFAULT_PROVIDER)):
			sel_idx = i
	opt.selected = sel_idx
	_ai_style_option(opt)
	prov_row.add_child(opt)
	_ai_settings_provider = opt
	opt.item_selected.connect(_ai_on_provider_selected)
	var ph := _label("切换服务商会填入该预设的默认 Base URL/模型，可按需再改。DeepSeek：deepseek-chat（默认）或 deepseek-reasoner。", 13, Color(0.62, 0.72, 0.84), true)
	form.add_child(ph)
	var base_row := HBoxContainer.new()
	base_row.add_theme_constant_override("separation", 8)
	form.add_child(base_row)
	var bl := _label("Base URL", 16, Color(0.85, 0.92, 1.0))
	bl.custom_minimum_size = Vector2(105, 0)
	base_row.add_child(bl)
	_ai_settings_base = _line(str(_ai_config.get("base_url", "")), "https://api.deepseek.com")
	_ai_settings_base.add_theme_font_size_override("font_size", 16)
	_ai_style_line(_ai_settings_base)
	base_row.add_child(_ai_settings_base)
	var model_row := HBoxContainer.new()
	model_row.add_theme_constant_override("separation", 8)
	form.add_child(model_row)
	var ml := _label("模型", 16, Color(0.85, 0.92, 1.0))
	ml.custom_minimum_size = Vector2(105, 0)
	model_row.add_child(ml)
	_ai_settings_model = _line(str(_ai_config.get("model", "")), "deepseek-chat")
	_ai_settings_model.add_theme_font_size_override("font_size", 16)
	_ai_style_line(_ai_settings_model)
	model_row.add_child(_ai_settings_model)
	var key_row := HBoxContainer.new()
	key_row.add_theme_constant_override("separation", 8)
	form.add_child(key_row)
	var kl := _label("API key", 16, Color(0.85, 0.92, 1.0))
	kl.custom_minimum_size = Vector2(105, 0)
	key_row.add_child(kl)
	_ai_settings_key = _line(str(_ai_config.get("api_key", "")), "sk-...（只保存在本机，输入框已掩码）")
	_ai_settings_key.secret = true
	_ai_settings_key.secret_character = "•"
	_ai_settings_key.add_theme_font_size_override("font_size", 16)
	_ai_style_line(_ai_settings_key)
	key_row.add_child(_ai_settings_key)
	var row_opt := HBoxContainer.new()
	row_opt.add_theme_constant_override("separation", 8)
	form.add_child(row_opt)
	_ai_settings_allow_adv = CheckBox.new()
	_ai_settings_allow_adv.text = "允许 AI 生成/修改进阶脚本（GDScript）"
	_ai_settings_allow_adv.focus_mode = Control.FOCUS_NONE
	_ai_settings_allow_adv.add_theme_font_size_override("font_size", 16)
	_ai_settings_allow_adv.button_pressed = bool(_ai_config.get("allow_advanced", true))
	row_opt.add_child(_ai_settings_allow_adv)
	var row_rep := HBoxContainer.new()
	row_rep.add_theme_constant_override("separation", 8)
	form.add_child(row_rep)
	var rl := _label("校验失败自动修复次数", 16, Color(0.85, 0.92, 1.0))
	rl.custom_minimum_size = Vector2(190, 0)
	row_rep.add_child(rl)
	var spin := SpinBox.new()
	spin.min_value = 0
	spin.max_value = 5
	spin.step = 1
	spin.value = clampi(int(_ai_config.get("repair_attempts", 2)), 0, 5)
	spin.custom_minimum_size = Vector2(100, 34)
	spin.add_theme_font_size_override("font_size", 16)
	row_rep.add_child(spin)
	_ai_settings_repair = spin
	row_rep.add_child(_label("（只限制校验失败后的自动重试次数；不设 token 上限）", 13, Color(0.65, 0.72, 0.82)))
	form.add_child(_label("进阶脚本风险：开启后 AI 可以输出完整 GDScript，表达力更强；草稿会经过编译检查，并禁止访问本地文件/网络/系统/敏感配置（account.json、ai_config.json 等）。静态检查不是绝对沙箱，请务必点开草稿的「动作脚本预览」确认后再应用/上架。", 14, Color(1.0, 0.84, 0.62), true))
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 10)
	_ai_content.add_child(brow)
	brow.add_child(_btn("保存设置", _ai_save_settings_from_ui, 110, 38, 16))
	brow.add_child(_btn("测试连接", _ai_test_connection_from_ui, 105, 38, 16))
	brow.add_child(_btn("清除 key", _ai_clear_key_from_ui, 95, 38, 16))
	_ai_settings_status = _label(_ai_status if not _ai_status.is_empty() else "填好后点「保存设置」；「测试连接」会真的向模型发一次很小的请求来验证 key 和模型名。", 14, Color(0.9, 0.82, 0.6), true)
	_ai_settings_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ai_content.add_child(_ai_settings_status)


func _ai_on_provider_selected(index: int) -> void:
	if index < 0 or index >= AI_PROVIDERS.size():
		return
	var p: Dictionary = AI_PROVIDERS[index]
	if is_instance_valid(_ai_settings_base):
		_ai_settings_base.text = str(p.get("base_url", ""))
	if is_instance_valid(_ai_settings_model):
		_ai_settings_model.text = str(p.get("model", ""))
	if is_instance_valid(_ai_settings_provider):
		_ai_config["provider"] = str(p.get("id", AI_DEFAULT_PROVIDER))


func _ai_collect_settings_from_ui() -> void:
	if is_instance_valid(_ai_settings_provider) and _ai_settings_provider.selected >= 0 and _ai_settings_provider.selected < AI_PROVIDERS.size():
		_ai_config["provider"] = str(AI_PROVIDERS[_ai_settings_provider.selected].get("id", AI_DEFAULT_PROVIDER))
	if is_instance_valid(_ai_settings_base):
		_ai_config["base_url"] = str(_ai_settings_base.text).strip_edges()
	if is_instance_valid(_ai_settings_model):
		_ai_config["model"] = str(_ai_settings_model.text).strip_edges()
	if is_instance_valid(_ai_settings_key):
		_ai_config["api_key"] = str(_ai_settings_key.text).strip_edges()
	if is_instance_valid(_ai_settings_allow_adv):
		_ai_config["allow_advanced"] = _ai_settings_allow_adv.button_pressed
	if is_instance_valid(_ai_settings_repair):
		_ai_config["repair_attempts"] = clampi(int(round(_ai_settings_repair.value)), 0, 5)


func _ai_save_settings_from_ui() -> void:
	_ai_collect_settings_from_ui()
	var base := str(_ai_config.get("base_url", "")).strip_edges()
	var model := str(_ai_config.get("model", "")).strip_edges()
	var key := str(_ai_config.get("api_key", "")).strip_edges()
	var msg := ""
	if not (base.begins_with("https://") or base.begins_with("http://")):
		msg = "Base URL 需要以 https:// 开头（例如 https://api.deepseek.com）；本机测试可用 http://127.0.0.1。"
	elif model.is_empty():
		msg = "模型名不能为空（DeepSeek 默认 deepseek-chat）。"
	else:
		_ai_save_config_disk()
		_ai_status = "设置已保存（只存本机）。" + ("" if not key.is_empty() else " 还没有填 API key，发消息前请先填。")
		msg = _ai_status
	if is_instance_valid(_ai_settings_status):
		_ai_settings_status.text = msg


func _ai_test_connection_from_ui() -> void:
	if _ai_testing or _ai_busy:
		return
	_ai_collect_settings_from_ui()
	var base := str(_ai_config.get("base_url", "")).strip_edges()
	var model := str(_ai_config.get("model", "")).strip_edges()
	var key := str(_ai_config.get("api_key", "")).strip_edges()
	if not (base.begins_with("https://") or base.begins_with("http://")) or model.is_empty():
		if is_instance_valid(_ai_settings_status):
			_ai_settings_status.text = "请先填好 Base URL（https:// 开头）和模型名。"
		return
	if key.is_empty():
		if is_instance_valid(_ai_settings_status):
			_ai_settings_status.text = "请先填写 API key。"
		return
	_ai_save_config_disk()
	_ai_testing = true
	if is_instance_valid(_ai_settings_status):
		_ai_settings_status.text = "正在测试连接（发送一条很短的消息）…"
	var res: Dictionary = await _ai_test_connection_async(_ai_config.duplicate(true))
	_ai_testing = false
	if not _booted:
		return
	var msg := ""
	if bool(res.get("ok", false)):
		var reply := str(res.get("content", "")).strip_edges().replace("\n", " ")
		if reply.length() > 60:
			reply = reply.substr(0, 60) + "…"
		var usage: Dictionary = res.get("usage", {}) if res.get("usage", {}) is Dictionary else {}
		var ut := int(usage.get("total_tokens", 0))
		msg = "连接成功：模型回复「%s」" % reply
		if ut > 0:
			msg += "（tokens：%d）" % ut
		msg += "。可以返回对话开始做 Mod 了。"
	else:
		msg = "连接失败：" + str(res.get("error", "未知错误"))
	_ai_status = msg
	if is_instance_valid(_ai_settings_status):
		_ai_settings_status.text = msg


func _ai_clear_key_from_ui() -> void:
	if is_instance_valid(_ai_settings_key):
		_ai_settings_key.text = ""
	_ai_config["api_key"] = ""
	_ai_save_config_disk()
	_ai_status = "已清除本机保存的 API key。"
	if is_instance_valid(_ai_settings_status):
		_ai_settings_status.text = _ai_status


func _ai_send_from_ui() -> void:
	if _ai_busy:
		return
	if _ai_testing:
		_ai_status = "正在测试连接，请稍候…"
		_ai_update_status_only()
		return
	if str(_ai_config.get("api_key", "")).strip_edges().is_empty():
		_ai_collect_settings_from_ui()
		if str(_ai_config.get("api_key", "")).strip_edges().is_empty():
			_ai_status = "还没有填写 API key：请先点「AI 设置」填入你自己的 key（BYOK）。"
			_ai_view = "settings"
			_ai_render()
			return
	_ai_collect_settings_from_ui()
	var text := _ai_input_text.strip_edges()
	if text.is_empty():
		return
	if _ai_view != "chat":
		_ai_view = "chat"
	_ai_input_text = ""
	_ai_run_turn(text)


func _ai_stop_turn() -> void:
	if not _ai_busy:
		return
	_ai_stop_requested = true
	_ai_status = "正在停止…"
	_ai_update_status_only()
	if _ai_http != null and is_instance_valid(_ai_http):
		_ai_canceling = true
		_ai_http.cancel_request()


func _ai_run_turn(text: String) -> void:
	_ai_busy = true
	_ai_stop_requested = false
	_ai_turn_id += 1
	var turn := _ai_turn_id
	_ai_draft = {}
	_ai_draft_reply = ""
	_ai_draft_notes = ""
	_ai_draft_summary = ""
	_ai_draft_valid = false
	_ai_draft_cover_missing = false
	_ai_draft_warnings.clear()
	_ai_draft_errors.clear()
	_ai_add_message("user", text)
	_ai_history.append({"role": "user", "content": text})
	_ai_status = "AI 思考中…（可点「停止」取消）"
	_ai_render()
	var api_msgs: Array = _ai_build_api_messages(text)
	var cfg: Dictionary = _ai_config.duplicate(true)
	var max_repair := clampi(int(cfg.get("repair_attempts", 2)), 0, 5)
	var repair_used := 0
	while true:
		var res: Dictionary = await _ai_call_model(api_msgs, cfg, true)
		if turn != _ai_turn_id:
			return
		if _ai_stop_requested:
			_ai_busy = false
			_ai_stop_requested = false
			_ai_status = "已停止"
			_ai_add_message("system", "已停止本次生成。")
			_ai_render()
			return
		if not bool(res.get("ok", false)):
			_ai_busy = false
			_ai_status = "请求失败"
			_ai_add_message("system", "请求失败：" + str(res.get("error", "未知错误")))
			_ai_render()
			return
		var content := str(res.get("content", ""))
		var parsed := _ai_extract_json(content)
		if parsed.is_empty():
			if repair_used < max_repair:
				repair_used += 1
				_ai_status = "AI 返回格式不正确，正在请它修正（%d/%d）…" % [repair_used, max_repair]
				_ai_update_status_only()
				api_msgs.append({"role": "assistant", "content": content})
				api_msgs.append({"role": "user", "content": "你刚才输出的内容不是合法 json 对象。请只输出一个合法的 json 对象（结构：{\"action\":\"ask|propose\",\"reply\":\"...\",\"notes\":\"...\",\"project\":{...}}），不要 markdown 代码围栏或多余文字。"})
				continue
			_ai_busy = false
			_ai_status = "AI 返回格式不正确"
			_ai_add_message("system", "AI 返回的内容不是合法 JSON，已停止。可以再发一次或换一个模型试试。")
			_ai_render()
			return
		var action := str(parsed.get("action", "ask")).strip_edges().to_lower()
		var reply := str(parsed.get("reply", "")).strip_edges()
		var notes := str(parsed.get("notes", "")).strip_edges()
		if action != "propose" or not (parsed.get("project") is Dictionary):
			if reply.is_empty():
				reply = "我需要再确认一下你的需求：说说具体想要什么效果、在什么条件下触发吧。"
			_ai_history.append({"role": "assistant", "content": reply})
			_ai_add_message("assistant", reply)
			_ai_busy = false
			_ai_status = "就绪"
			_ai_render()
			return
		var proposed: Dictionary = parsed.get("project", {})
		var m := _ai_merge_draft(_project, proposed)
		var errs: Array = m.get("errors", [])
		if bool(m.get("draft", {}).get("advanced", false)) and not bool(cfg.get("allow_advanced", true)):
			if _bmm_type(m.get("draft", {})) == "local":
				errs.append("AI 设置里关闭了「允许 AI 生成/修改进阶脚本」：请改用内置本地模板（template=local_xxx、advanced=false）实现，或让玩家先在 AI 设置里开启。")
			else:
				errs.append("AI 设置里关闭了「允许 AI 生成/修改进阶脚本」：请改用积木版（advanced=false）实现，或让玩家先在 AI 设置里开启。")
		if proposed.is_empty():
			errs.append("project 为空：没有给出任何要修改的字段")
		if errs.is_empty():
			_ai_draft = m.get("draft", {})
			_ai_draft_valid = true
			_ai_draft_cover_missing = bool(m.get("cover_missing", false))
			_ai_draft_errors = []
			_ai_draft_warnings = m.get("warnings", [])
			_ai_draft_reply = reply
			_ai_draft_notes = notes
			_ai_draft_summary = _ai_summarize_draft(_project, _ai_draft)
			var hist_reply := reply if not reply.is_empty() else "已生成草稿。"
			if not notes.is_empty():
				hist_reply += "\n（" + notes + "）"
			_ai_history.append({"role": "assistant", "content": hist_reply + "\n[草稿已生成，等待玩家应用；尚未写入项目]"})
			_ai_busy = false
			_ai_status = "草稿校验通过：请预览后点「应用到编辑器」"
			_ai_render()
			return
		if repair_used < max_repair:
			repair_used += 1
			_ai_status = "草稿校验未通过，正在请 AI 修正（%d/%d）…" % [repair_used, max_repair]
			_ai_update_status_only()
			api_msgs.append({"role": "assistant", "content": content})
			api_msgs.append({"role": "user", "content": "上面的草稿没有通过工坊校验，错误如下：\n" + _ai_format_errors(errs) + "\n请修正这些错误，仍然只输出一个合法 json 对象（action=propose，project 给出完整修正后的字段；有 warnings 的也一并处理）。不要解释，不要 markdown 围栏。"})
			continue
		_ai_history.append({"role": "assistant", "content": reply if not reply.is_empty() else "草稿校验未通过。"})
		if not reply.is_empty():
			_ai_add_message("assistant", reply)
		_ai_add_message("system", "AI 草稿未能通过校验（已自动尝试修正 %d 次）：\n%s\n\n可以继续要求它修改，或换一种更明确的需求。" % [repair_used, _ai_format_errors(errs)])
		_ai_busy = false
		_ai_status = "草稿校验未通过"
		_ai_render()
		return


func _ai_apply_draft() -> void:
	if _ai_busy or _ai_draft.is_empty() or not _ai_draft_valid:
		return
	_collect_editor()
	_save_project()
	var ts := Time.get_datetime_string_from_system().replace(":", "-").replace(" ", "_")
	var snap := _project.duplicate(true)
	var snap_dir := AI_SNAPSHOTS.path_join(_project_dir)
	DirAccess.make_dir_recursive_absolute(snap_dir)
	if not _write_text(snap_dir.path_join(ts + ".json"), JSON.stringify(snap, "\t")):
		_set_status("AI 草稿未应用：保存撤销快照失败")
		return
	_ai_last_snapshot = snap
	_ai_last_snapshot_dir = _project_dir
	_project = _ai_draft.duplicate(true)
	_save_project()
	_ai_draft = {}
	_ai_draft_reply = ""
	_ai_draft_notes = ""
	_ai_draft_summary = ""
	_ai_draft_valid = false
	_ai_draft_cover_missing = false
	_ai_draft_warnings.clear()
	_ai_draft_errors.clear()
	_ai_status = "已应用 AI 草稿到编辑器"
	_ai_add_message("system", "已把 AI 草稿应用到项目（撤销快照已保存）。请检查积木/脚本、上传封面（如还没有），然后校验 → 安装/导出/一键上架。")
	_show_editor()
	_set_status("已应用 AI 草稿；请预览并校验，上传封面（如需要）后一键上架（上架前会再让你确认）", Color(0.55, 1.0, 0.7))
	_ai_close_layer()


func _ai_discard_draft() -> void:
	if _ai_busy:
		return
	_ai_draft = {}
	_ai_draft_reply = ""
	_ai_draft_notes = ""
	_ai_draft_summary = ""
	_ai_draft_valid = false
	_ai_draft_cover_missing = false
	_ai_draft_warnings.clear()
	_ai_draft_errors.clear()
	_ai_status = "已放弃草稿"
	_ai_add_message("system", "已放弃 AI 草稿，当前项目未改变。")
	_ai_render()


func _ai_undo_last() -> void:
	if _ai_busy:
		return
	if _ai_last_snapshot.is_empty() or _ai_last_snapshot_dir != _project_dir:
		_ai_status = "没有可撤销的 AI 修改"
		_ai_update_status_only()
		return
	_project = _ai_last_snapshot.duplicate(true)
	_ai_last_snapshot = {}
	_ai_last_snapshot_dir = ""
	_save_project()
	_ai_status = "已撤销上次 AI 修改"
	_ai_add_message("system", "已撤销上次 AI 修改，恢复到应用 AI 草稿之前的项目。")
	if _screen == "editor" or _screen == "home":
		_show_editor()
		_set_status("已撤销上次 AI 修改", Color(0.55, 1.0, 0.7))
	if is_instance_valid(_ai_layer):
		_ai_show_chat_view_after_action()


func _ai_show_chat_view_after_action() -> void:
	_ai_view = "chat"
	_ai_render()


func _ai_clear_chat() -> void:
	if _ai_busy:
		_ai_stop_requested = true
		if _ai_http != null and is_instance_valid(_ai_http):
			_ai_canceling = true
			_ai_http.cancel_request()
		_ai_turn_id += 1
		_ai_busy = false
	_ai_messages.clear()
	_ai_history.clear()
	_ai_draft = {}
	_ai_draft_reply = ""
	_ai_draft_notes = ""
	_ai_draft_summary = ""
	_ai_draft_valid = false
	_ai_draft_cover_missing = false
	_ai_draft_warnings.clear()
	_ai_draft_errors.clear()
	_ai_input_text = ""
	_ai_status = "就绪"
	_ai_add_message("assistant", _ai_welcome_text())
	_ai_render()



# ============================ v5.0 通用本地扩展（Local Mods） ============================

const LOCAL_TYPE := "local"
const LOCAL_ASSET_MAX_BYTES := 24 * 1024 * 1024
const LOCAL_AI_HARD := [
	"account.json", "ai_config.json", "BetterModMaker", "_account", "ai_config",
	"OS.", "static var", "static func", "class_name", "@tool",
	"FileAccess", "DirAccess", "ConfigFile", "ResourceLoader", "ResourceSaver", "ProjectSettings",
	"Engine.", "ClassDB.", "JavaScriptBridge", "get_script", "@rpc",
	"load(", "preload(",
	"HTTPRequest", "HTTPClient", "WebSocketPeer", "WebSocketMultiplayerPeer", "WebSocketClient",
	"StreamPeerTCP", "StreamPeerTLS", "StreamPeer", "UDPServer", "PacketPeerUDP", "PacketPeer",
	"Steam.", "Net.", "MirrorFetcher", "Client.", "ServerProcessor",
]

var _self_root := ""
var _local_tpl_opt: OptionButton
var _local_param_edits: Dictionary = {}
var _local_asset_label: Label
var _local_asset_slot := ""


func _bmm_type(p: Dictionary) -> String:
	var t := str(p.get("type", "player"))
	if t == "local" or t == "import" or t == "accessory" or t == "level":
		return t
	return "player"


func _project_kind_label(data: Dictionary) -> String:
	var t := _bmm_type(data)
	if t == "accessory":
		return "装扮/饰品"
	if t == "level":
		return "关卡/挑战"
	if t == "local":
		var def := _local_template_def(str(data.get("template", "")))
		if def.is_empty():
			return "本地扩展"
		return "本地扩展·" + str(def.get("category", ""))
	if t == "import":
		return "导入的本地 mod"
	return "球员"


func _lpf(key: String, label: String, kind: String, dv, hint: String = "", min_v = null, max_v = null, options: Array = []) -> Dictionary:
	return {"key": key, "label": label, "kind": kind, "default": dv, "hint": hint, "min": min_v, "max": max_v, "options": options}


func _local_template_defs() -> Array:
	return [
		{
			"id": "local_chat_panel", "name": "聊天面板增强（官方 chat 配置）", "category": "聊天/消息",
			"mod_id": "MyChatPanel", "display_name": "我的聊天面板", "use_script": false, "file": "",
			"desc": "放大/缩小游戏聊天窗口、字号、历史行数与单条消息长度；只使用游戏官方 ModLoader 的 chat 配置，不需要脚本、不改聊天协议。",
			"usage": "安装后重启游戏（或回标题重载 Mod）生效；打开游戏聊天窗口即可看到新的字号、尺寸、历史行数和单条消息长度。可在「设置 → Mod」里停用/卸载恢复游戏默认。",
			"params": [
				_lpf("max_lines", "最大聊天历史行数", "int", 120, "越大保留越多；游戏默认 60", 10, 500),
				_lpf("max_length", "单条消息最大长度（字符）", "int", 200, "游戏默认 120", 20, 500),
				_lpf("font_size", "聊天字号（0=游戏默认）", "int", 18, "建议 16–24；0 跟随游戏设置", 0, 48),
				_lpf("width", "聊天窗口宽（像素）", "int", 520, "游戏默认约 300", 240, 1600),
				_lpf("height", "聊天窗口高（像素）", "int", 340, "游戏默认约 287", 160, 1400),
				_lpf("x", "窗口 X（-1=保持默认位置）", "int", -1, "相对屏幕像素；-1 不覆盖位置", -1, 5000),
				_lpf("y", "窗口 Y（-1=保持默认位置）", "int", -1, "相对屏幕像素；-1 不覆盖位置", -1, 5000),
			],
		},
		{
			"id": "local_quick_replies", "name": "自定义快捷短语（快捷聊天按钮）", "category": "聊天/消息",
			"mod_id": "MyQuickReplies", "display_name": "我的快捷短语", "use_script": true, "file": "local_quick_replies.gd.txt",
			"desc": "把游戏聊天框旁的 5 个快捷发言按钮改成你自己的短语和颜色；点按钮或按数字键发送。只改本机 UI，不联网。",
			"usage": "安装后重启游戏生效。打开聊天框（默认 T/Enter 或 /）后，会看到右侧快捷按钮变成你配置的短语；点击或按对应数字键发送。每条最多 5 个字符（游戏原快捷消息 `OneFastMessageButton` 的上限）。可在依赖/停用时恢复原始按钮。",
			"params": [
				_lpf("phrases", "快捷短语（用 | 分隔，1–5 条）", "str", "好球！|稳住别急|我的我的|漂亮的拦网|GG", "每条最多 5 个字符；不够 5 条时多余的原始按钮会隐藏", null, null),
				_lpf("msg_color", "发送消息颜色", "color", "#ffd166", "十六进制 #RRGGBB", null, null),
			],
		},
		{
			"id": "local_bg_aurora", "name": "霓虹渐变背景（可选图片）", "category": "背景/外观",
			"mod_id": "MyAuroraBg", "display_name": "我的霓虹背景", "use_script": true, "file": "local_bg_aurora.gd.txt",
			"asset_slot": "background_image", "asset_exts": ["png", "jpg", "jpeg", "webp"],
			"asset_filter": "*.png, *.jpg, *.jpeg, *.webp ; 图片文件（PNG/JPG/WEBP）",
			"asset_label": "背景图片（可选 PNG/JPG/WEBP；随 mod 打包；不选则用程序化霓虹渐变）",
			"desc": "在球场后方绘制动态霓虹渐变、星点和透视网格的本地背景；也可以在「本地素材」里附一张自己的图片替换它（自动压暗保证可读）。",
			"usage": "安装后重启游戏生效。未附加图片时显示按参数生成的动态霓虹背景；附加 PNG/JPG/WEBP 后改为显示你的图片并叠加压暗层。背景层位于所有游戏画面后方、不拦截鼠标；停用/卸载后自动移除。只改本机显示，不影响联机同步或其他玩家。",
			"params": [
				_lpf("top_color", "渐变顶部色", "color", "#071326", "#RRGGBB", null, null),
				_lpf("bottom_color", "渐变底部色", "color", "#1a0b2e", "#RRGGBB", null, null),
				_lpf("accent_color", "氛围光色 A", "color", "#27d7ff", "#RRGGBB", null, null),
				_lpf("accent_color_2", "氛围光色 B", "color", "#ff4fd8", "#RRGGBB", null, null),
				_lpf("dim", "压暗程度（0–0.85）", "float", 0.25, "越大越暗、前景越清晰", 0.0, 0.85),
				_lpf("stars", "星点数量（0–160）", "int", 72, "程序化背景的星点数量", 0, 160),
				_lpf("animate", "动态呼吸/闪烁", "bool", true, "关闭后为静态背景，更省性能", null, null),
				_lpf("grid", "显示透视网格", "bool", true, "程序化背景的赛博网格；图片模式不绘制", null, null),
			],
		},
		{
			"id": "local_hud_motto", "name": "屏幕标语 / 水印卡片", "category": "界面/文字",
			"mod_id": "MyHudMotto", "display_name": "我的标语卡片", "use_script": true, "file": "local_hud_motto.gd.txt",
			"desc": "在画面角落显示一张自定义标题/副标题的 HUD 卡片（不拦截鼠标）；可选快捷键开关，适合做直播标语、战队口号、个人水印或提示条。",
			"usage": "安装后重启游戏生效。进入游戏后屏幕指定角落会出现彩色标题卡；若配置了快捷键，可随时按快捷键显示/隐藏（默认 F9）。卡片不拦截鼠标、不随对局暂停消失；停用/卸载后自动移除。",
			"params": [
				_lpf("title", "主标题", "str", "模组工坊", "1–32 个字符", null, null),
				_lpf("subtitle", "副标题（可留空）", "str", "BetterModMaker · 本地扩展", "0–80 个字符", null, null),
				_lpf("title_color", "主标题颜色", "color", "#ffffff", "#RRGGBB", null, null),
				_lpf("subtitle_color", "副标题颜色", "color", "#8be9ff", "#RRGGBB", null, null),
				_lpf("accent_color", "左侧强调线颜色", "color", "#32e6ff", "#RRGGBB", null, null),
				_lpf("bg_color", "卡片底色", "color", "#0b1324", "#RRGGBB", null, null),
				_lpf("opacity", "卡片不透明度（0.1–1）", "float", 0.82, "越大越不透明", 0.1, 1.0),
				_lpf("font_size", "主标题字号", "int", 32, "14–72", 14, 72),
				_lpf("subtitle_size", "副标题字号", "int", 16, "10–48", 10, 48),
				_lpf("anchor", "屏幕位置", "choice", "top_left", "卡片停靠位置", null, null, [
					{"value": "top_left", "text": "左上"}, {"value": "top_right", "text": "右上"},
					{"value": "bottom_left", "text": "左下"}, {"value": "bottom_right", "text": "右下"},
					{"value": "top_center", "text": "上方居中"},
				]),
				_lpf("margin", "距屏幕边缘（像素）", "int", 24, "8–200", 8, 200),
				_lpf("width", "卡片宽度（像素）", "int", 380, "220–900", 220, 900),
				_lpf("toggle_key", "显示/隐藏快捷键（可留空）", "str", "F9", "如 F9、Ctrl+F9；留空=始终显示", null, null),
			],
		},
		{
			"id": "local_bgm_loop", "name": "本地背景音乐 / 8-bit 合成旋律", "category": "音效/音乐",
			"mod_id": "MyBgmLoop", "display_name": "我的本地音乐", "use_script": true, "file": "local_bgm_loop.gd.txt",
			"asset_slot": "bgm_audio", "asset_exts": ["ogg", "mp3", "wav"],
			"asset_filter": "*.ogg, *.mp3, *.wav ; 音频文件（OGG/MP3/WAV）",
			"asset_label": "音乐文件（可选 OGG/MP3/WAV，随 mod 打包并循环播放；不选则用参数实时合成 8-bit 旋律）",
			"desc": "播放你自己的本地音乐文件（OGG/MP3/WAV）或按音符参数实时合成的 8-bit 循环旋律，作为游戏 BGM；默认临时暂停原生 BGM，可设快捷键暂停/继续。",
			"usage": "安装后重启游戏生效。在「本地素材」附加 OGG/MP3/WAV 后优先播放你的文件（循环）；未附加时按 BPM、波形和音符实时合成循环旋律。音乐走游戏 BGM 总线（受音乐音量影响），默认暂停原生 BGM；若配置了快捷键可按快捷键暂停/继续（默认 F8）。停用/卸载后停止播放并恢复原生 BGM。音频文件建议 < 24MB。",
			"params": [
				_lpf("track_name", "曲目名称（仅显示/说明）", "str", "星港夜航", "0–40 个字符", null, null),
				_lpf("volume_db", "音量（dB，-40–6）", "float", -6.0, "0 为原始音量，-6 约一半响度", -40.0, 6.0),
				_lpf("mute_native", "播放时暂停游戏原生 BGM", "bool", true, "停用/卸载后自动恢复", null, null),
				_lpf("loop", "循环播放", "bool", true, "关闭后只播放一遍", null, null),
				_lpf("tempo_bpm", "合成旋律速度 BPM", "int", 96, "40–220；仅未附音频时使用", 40, 220),
				_lpf("wave", "合成主旋律波形", "choice", "triangle", "仅未附音频时使用", null, null, [
					{"value": "triangle", "text": "三角波（柔和）"}, {"value": "sine", "text": "正弦波（圆润）"},
					{"value": "square", "text": "方波（8-bit 清脆）"}, {"value": "saw", "text": "锯齿波（电子）"},
				]),
				_lpf("notes", "主旋律音符（空格分隔，| 可作小节线）", "str", "E4 G4 B4 A4 G4 E4 D4 E4 E4 G4 B4 A4 G4 E4 D4 -", "1–64 个音符，每个占 1 拍；- 为休止；如 C4 D#4 Eb4", null, null),
				_lpf("bass_notes", "低音音符（可留空）", "str", "E2 - E2 - A2 - A2 - E2 - E2 - D2 - D2 -", "0–64 个音符；建议比主旋律低两个八度", null, null),
				_lpf("toggle_key", "暂停/继续快捷键（可留空）", "str", "F8", "如 F8、Ctrl+F8；留空=不设快捷键", null, null),
			],
		},
		{
			"id": "local_target_score", "name": "离线目标分规则（闯关）", "category": "规则/计分",
			"mod_id": "MyTargetRule", "display_name": "我的目标分规则", "use_script": true, "file": "local_target_score.gd.txt",
			"desc": "只在本机离线对局生效的轻量规则：在 0.73.x 通过 MatchSettings 把单局目标分改成你想要的分（regular/final 同步，仍需净胜 2 分），例如 15 分快局；每局得分后不会被默认 25 覆盖。进入联机/回放/非闯关模式时自动跳过并恢复原值，其它比赛设置（含 no_parry_zone_percent）保持不动。",
			"usage": "安装后重启游戏生效。仅在离线、非房间、非回放且（默认）闯关模式 Stage 下，用官方 `Game.request_match_settings` 把 regular_set_score 与 final_set_score 临时改为目标分，由游戏 `current_set_target_score()`/`apply_match_settings_to_map()` 同步到地图并在每局得分后保留；`Team.score` 仍按目标分且净胜 2 分判胜。不修改其它比赛设置（场地/网高/球大小/发球轮转/后排规则/no_parry_zone_percent 等保持用户值）；进入联机/房间/回放/非允许模式或 reset/uninstall 时恢复进入前的 original regular/final。仅为本地单机规则，不能用于联机房间（联机会跳过，不参与服务器规则）。",
			"params": [
				_lpf("target_score", "目标分（3–99）", "int", 15, "仍需净胜 2 分；游戏默认 25", 3, 99),
				_lpf("stage_only", "只改闯关模式（Stage）", "bool", true, "关闭后离线训练 Train 也生效；联机/回放永远跳过", null, null),
			],
		},
		{
			"id": "local_custom_script", "name": "通用本地脚本（AI 从零实现 / 进阶）", "category": "进阶/通用脚本",
			"mod_id": "MyLocalTool", "display_name": "我的本地工具", "use_script": true, "file": "local_custom_starter.gd.txt",
			"desc": "没有固定形态的本地扩展：用 GDScript 编写任意单机、无需服务器的本地功能（HUD、记分/计时、视觉/音频反馈、练习辅助等）。内置可运行起步模板；推荐让 AI 按你的描述生成完整脚本，再预览后应用。",
			"usage": "安装后重启游戏生效；起步脚本会在屏幕左上方显示一张本地扩展已启用卡片。你可以自己编辑脚本，或让 AI 助手生成/修改完整 GDScript。文件布局：mod 根目录 `config.json` 通过 `aux_script` 加载 `<mod_id>.gd`；实例作为 `GameCanvs` 的子节点，ModLoader 会依次调用 `apply(mod_root)`、停用时调用 `reset()`。进阶脚本仅做编译与静态关键词检查，不是沙箱，请先预览并在隔离环境测试。",
			"params": [],
		},
	]


func _local_template_def(tid: String) -> Dictionary:
	for d in _local_template_defs():
		if str(d.get("id", "")) == tid:
			return d
	return {}


func _local_default_params(def: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for f in def.get("params", []):
		if f is Dictionary:
			out[str(f.get("key", ""))] = f.get("default")
	return out


func _local_option_values(field: Dictionary) -> Array:
	var vals: Array = []
	for o in field.get("options", []):
		if o is Dictionary:
			vals.append(str(o.get("value", "")))
		else:
			vals.append(str(o))
	return vals


func _local_coerce_value(f: Dictionary, raw):
	var kind := str(f.get("kind", "str"))
	match kind:
		"int":
			if typeof(raw) == TYPE_INT:
				return int(raw)
			if typeof(raw) == TYPE_FLOAT:
				return int(raw) if is_equal_approx(float(raw), round(float(raw))) else raw
			if raw is String and raw.strip_edges().is_valid_int():
				return int(raw.strip_edges())
			return raw
		"float":
			if typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT:
				return float(raw)
			if raw is String and raw.strip_edges().is_valid_float():
				return float(raw.strip_edges())
			return raw
		"bool":
			if raw is bool:
				return raw
			if raw is String:
				var l: String = str(raw).strip_edges().to_lower()
				if l in ["true", "1", "yes", "on"]:
					return true
				if l in ["false", "0", "no", "off"]:
					return false
			return raw
		_:
			return raw


func _gd_escape(s: String) -> String:
	return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\r", "").replace("\n", "\\n").replace("\t", "\\t")


func _local_asset_rel(p: Dictionary, slot: String) -> String:
	if slot.is_empty():
		return ""
	var assets = p.get("assets", {})
	if assets is Dictionary:
		return str(assets.get(slot, ""))
	return ""


func _local_asset_rel_safe(rel: String) -> bool:
	if rel.is_empty() or not rel.begins_with("assets/") or rel.contains("..") or rel.contains("\\"):
		return false
	var rest := rel.substr(7)
	return not rest.is_empty() and not rest.contains("/") and rel.get_file() == rest


func _local_starter_script(p: Dictionary) -> String:
	var s := ""
	if not _self_root.is_empty():
		var path := _self_root.path_join("templates").path_join("local_custom_starter.gd.txt")
		if FileAccess.file_exists(path):
			s = FileAccess.get_file_as_string(path)
	if s.strip_edges().is_empty():
		s = "extends Node\nconst MOD_ID := \"__MOD_ID__\"\nconst DISPLAY_NAME := \"__DISPLAY_NAME__\"\nfunc apply(_mod_root: String) -> void:\n    pass\nfunc reset() -> void:\n    pass\n"
	s = s.replace("__MOD_ID__", _gd_escape(str(p.get("mod_id", "MyLocalTool"))))
	s = s.replace("__DISPLAY_NAME__", _gd_escape(str(p.get("display_name", "我的本地工具"))))
	return s


func _local_render_template(def: Dictionary, p: Dictionary) -> String:
	var fname := str(def.get("file", ""))
	if fname.is_empty() or _self_root.is_empty():
		return ""
	var path := _self_root.path_join("templates").path_join(fname)
	if not FileAccess.file_exists(path):
		return ""
	var s := FileAccess.get_file_as_string(path)
	if s.strip_edges().is_empty():
		return ""
	var tid := str(def.get("id", ""))
	var id := str(p.get("mod_id", "MyLocalMod"))
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var reps := {
		"__MOD_ID__": _gd_escape(id),
		"__DISPLAY_NAME__": _gd_escape(str(p.get("display_name", id))),
	}
	match tid:
		"local_quick_replies":
			reps["__PHRASES__"] = _gd_escape(str(prm.get("phrases", "")))
			reps["__MSG_COLOR__"] = _gd_escape(str(prm.get("msg_color", "#ffffff")))
		"local_bg_aurora":
			reps["__TOP_COLOR__"] = str(prm.get("top_color", "#071326"))
			reps["__BOTTOM_COLOR__"] = str(prm.get("bottom_color", "#1a0b2e"))
			reps["__ACCENT_COLOR__"] = str(prm.get("accent_color", "#27d7ff"))
			reps["__ACCENT_COLOR_2__"] = str(prm.get("accent_color_2", "#ff4fd8"))
			reps["__ASSET_REL__"] = _gd_escape(_local_asset_rel(p, "background_image"))
			reps["__DIM__"] = str(float(prm.get("dim", 0.25)))
			reps["__STARS__"] = str(int(prm.get("stars", 72)))
			reps["__ANIMATE__"] = str(bool(prm.get("animate", true)))
			reps["__GRID__"] = str(bool(prm.get("grid", true)))
		"local_hud_motto":
			reps["__TITLE__"] = _gd_escape(str(prm.get("title", "")))
			reps["__SUBTITLE__"] = _gd_escape(str(prm.get("subtitle", "")))
			reps["__TITLE_COLOR__"] = str(prm.get("title_color", "#ffffff"))
			reps["__SUBTITLE_COLOR__"] = str(prm.get("subtitle_color", "#8be9ff"))
			reps["__ACCENT_COLOR__"] = str(prm.get("accent_color", "#32e6ff"))
			reps["__BG_COLOR__"] = str(prm.get("bg_color", "#0b1324"))
			reps["__OPACITY__"] = str(float(prm.get("opacity", 0.82)))
			reps["__FONT_SIZE__"] = str(int(prm.get("font_size", 32)))
			reps["__SUBTITLE_SIZE__"] = str(int(prm.get("subtitle_size", 16)))
			reps["__ANCHOR__"] = _gd_escape(str(prm.get("anchor", "top_left")))
			reps["__MARGIN__"] = str(int(prm.get("margin", 24)))
			reps["__WIDTH__"] = str(int(prm.get("width", 380)))
			reps["__TOGGLE_KEY__"] = _gd_escape(str(prm.get("toggle_key", "")).strip_edges())
			reps["__TOGGLE_ACTION__"] = _gd_escape(id + "_toggle")
		"local_bgm_loop":
			reps["__TRACK_NAME__"] = _gd_escape(str(prm.get("track_name", "星港夜航")))
			reps["__ASSET_REL__"] = _gd_escape(_local_asset_rel(p, "bgm_audio"))
			reps["__VOLUME_DB__"] = str(float(prm.get("volume_db", -6.0)))
			reps["__MUTE_NATIVE__"] = str(bool(prm.get("mute_native", true)))
			reps["__LOOP__"] = str(bool(prm.get("loop", true)))
			reps["__TEMPO_BPM__"] = str(int(prm.get("tempo_bpm", 96)))
			reps["__WAVE__"] = _gd_escape(str(prm.get("wave", "triangle")))
			reps["__NOTES__"] = _gd_escape(str(prm.get("notes", "")))
			reps["__BASS_NOTES__"] = _gd_escape(str(prm.get("bass_notes", "")))
			reps["__TOGGLE_KEY__"] = _gd_escape(str(prm.get("toggle_key", "")).strip_edges())
			reps["__TOGGLE_ACTION__"] = _gd_escape(id + "_toggle")
		"local_target_score":
			reps["__TARGET_SCORE__"] = str(int(prm.get("target_score", 15)))
			reps["__STAGE_ONLY__"] = str(bool(prm.get("stage_only", true)))
	for k in reps.keys():
		s = s.replace(str(k), str(reps[k]))
	return s


func _normalize_local_project(p: Dictionary) -> void:
	p["type"] = "local"
	var tid := str(p.get("template", "")).strip_edges()
	if tid.is_empty():
		tid = "local_hud_motto"
	p["template"] = tid
	var def := _local_template_def(tid)
	var cur: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var norm: Dictionary = {}
	if not def.is_empty():
		for f in def.get("params", []):
			if not (f is Dictionary):
				continue
			var k := str(f.get("key", ""))
			norm[k] = _local_coerce_value(f, cur[k]) if cur.has(k) else f.get("default")
	p["params"] = norm
	var assets: Dictionary = {}
	var raw_a = p.get("assets", {})
	if raw_a is Dictionary:
		for k in raw_a.keys():
			var rel := str(raw_a[k])
			if not rel.is_empty():
				assets[str(k)] = rel
	p["assets"] = assets
	p["advanced"] = bool(p.get("advanced", false))
	if not def.is_empty():
		if tid == "local_custom_script":
			if bool(p["advanced"]) and str(p.get("script", "")).strip_edges().is_empty():
				p["script"] = _local_starter_script(p)
			elif not bool(p["advanced"]):
				p["script"] = _local_starter_script(p)
		else:
			if not bool(p["advanced"]):
				p["script"] = _local_render_template(def, p)
			else:
				p["script"] = str(p.get("script", ""))
	else:
		p["script"] = str(p.get("script", ""))


func _generate_local_script(p: Dictionary) -> String:
	var def := _local_template_def(str(p.get("template", "")))
	if def.is_empty():
		return ""
	var tid := str(def.get("id", ""))
	if bool(p.get("advanced", false)):
		var adv := str(p.get("script", ""))
		if tid == "local_custom_script" and adv.strip_edges().is_empty():
			return _local_starter_script(p)
		return adv
	if tid == "local_custom_script":
		return _local_starter_script(p)
	if not bool(def.get("use_script", true)):
		return ""
	return _local_render_template(def, p)


func _compile_gd_script(script: String, prefix: String) -> String:
	var src := script.strip_edges()
	if src.is_empty():
		return "脚本为空"
	if not src.begins_with(prefix):
		return "脚本必须以 %s 开头" % prefix
	var gd := GDScript.new()
	gd.source_code = script
	var err := gd.reload()
	if err != OK:
		return "GDScript 编译失败：语法/类型错误，或引用了不存在的函数/变量/属性（请对照下方 API 速查修正后重试）"
	if not gd.can_instantiate():
		return "GDScript 无法实例化：请检查继承与方法签名"
	return ""


func _compile_local_script(script: String) -> String:
	return _compile_gd_script(script, "extends Node")


func _ai_scan_local_script(script: String) -> Dictionary:
	var errors: Array = []
	var warns: Array = []
	for pat in LOCAL_AI_HARD:
		if script.find(pat) != -1:
			var msg := "AI 本地脚本含禁止内容：%s（本地扩展不允许读写文件/网络/系统/敏感配置/反射；需要素材请用内置背景/音乐模板的本地素材槽）" % pat
			if not errors.has(msg):
				errors.append(msg)
	for pat2 in DANGEROUS_HARD:
		if script.find(pat2) != -1:
			var msg2 := "AI 本地脚本含禁止内容：%s" % pat2
			if not errors.has(msg2):
				errors.append(msg2)
	if script.find("get_tree") != -1 or script.find("get_parent") != -1:
		warns.append("脚本使用了场景树访问（get_tree/get_parent/add_child）；静态扫描不是沙箱，请预览后再应用")
	return {"errors": errors, "warnings": warns}


func _local_bgm_tokens_valid(text: String, allow_empty: bool) -> String:
	var tokens: Array = []
	var cleaned := text.replace("\n", " ").replace("\t", " ").replace("\r", " ")
	for raw in cleaned.split(" ", false):
		var t := str(raw).strip_edges()
		if t.is_empty() or t == "|":
			continue
		tokens.append(t)
	if tokens.is_empty():
		return "" if allow_empty else "音符不能为空"
	if tokens.size() > 64:
		return "音符数量最多 64 个（当前 %d）" % tokens.size()
	var re := RegEx.new()
	re.compile("^([A-Ga-g])([#b]?)([0-8])$")
	for tok in tokens:
		var ts := str(tok)
		if ts == "-" or ts == ".":
			continue
		if re.search(ts) == null:
			return "无法识别的音符：%s（请用 C4/D#4/Eb4/-，空格分隔）" % ts
	return ""


func _local_validate_key(key: String, label: String, errs: Array) -> void:
	if key.strip_edges().is_empty():
		return
	var re := RegEx.new()
	re.compile("^[A-Za-z0-9_+]+$")
	if re.search(key.strip_edges()) == null:
		errs.append("%s 格式不合法：%s（例：F9、Ctrl+F9）" % [label, key])
		return
	var parts := key.strip_edges().split("+")
	var last := str(parts[parts.size() - 1]).strip_edges()
	if OS.find_keycode_from_string(last) == KEY_NONE:
		errs.append("%s 的键名无法识别：%s" % [label, last])


func _local_validate_project(p: Dictionary, errs: Array) -> void:
	var tid := str(p.get("template", ""))
	var def := _local_template_def(tid)
	if def.is_empty():
		errs.append("未知的本地扩展模板：%s" % tid)
		return
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	for f in def.get("params", []):
		if not (f is Dictionary):
			continue
		var key := str(f.get("key", ""))
		var label := str(f.get("label", key))
		var kind := str(f.get("kind", "str"))
		if not prm.has(key):
			errs.append("模板参数缺失：%s" % label)
			continue
		var v = prm[key]
		if kind == "int":
			if typeof(v) != TYPE_INT:
				errs.append("%s 必须是整数（当前：%s）" % [label, str(v)])
			else:
				if f.get("min") != null and int(v) < int(f.get("min")):
					errs.append("%s = %s 小于下限 %s" % [label, str(v), str(f.get("min"))])
				if f.get("max") != null and int(v) > int(f.get("max")):
					errs.append("%s = %s 超过上限 %s" % [label, str(v), str(f.get("max"))])
		elif kind == "float":
			if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT:
				errs.append("%s 必须是数字（当前：%s）" % [label, str(v)])
			else:
				var fv := float(v)
				if f.get("min") != null and fv < float(f.get("min")) - 0.0001:
					errs.append("%s = %s 小于下限 %s" % [label, str(v), str(f.get("min"))])
				if f.get("max") != null and fv > float(f.get("max")) + 0.0001:
					errs.append("%s = %s 超过上限 %s" % [label, str(v), str(f.get("max"))])
		elif kind == "bool":
			if not (v is bool):
				errs.append("%s 必须是 true 或 false（当前：%s）" % [label, str(v)])
		elif kind == "color":
			if not (v is String) or not _is_hex_color(v):
				errs.append("%s 不是 #RRGGBB 颜色：%s" % [label, str(v)])
		elif kind == "choice":
			var opts := _local_option_values(f)
			if not (v is String) or not opts.has(str(v)):
				errs.append("%s 取值不合法：%s（可选：%s）" % [label, str(v), ", ".join(PackedStringArray(opts))])
		else:
			if not (v is String):
				errs.append("%s 必须是文本（当前：%s）" % [label, str(v)])
			else:
				var sv := str(v)
				if tid == "local_quick_replies" and key == "phrases":
					var items: Array = []
					for raw in sv.split("|", false):
						var it := str(raw).strip_edges()
						if not it.is_empty():
							items.append(it)
					if items.is_empty() or items.size() > 5:
						errs.append("快捷短语需要 1–5 条（用 | 分隔，当前 %d 条）" % items.size())
					for it2 in items:
						if str(it2).length() > 5:
							errs.append("快捷短语「%s」超过 5 个字符（游戏原快捷消息上限 5）" % str(it2))
				elif tid == "local_hud_motto" and key == "title":
					if sv.strip_edges().is_empty() or sv.length() > 32:
						errs.append("主标题需要 1–32 个字符（当前 %d）" % sv.length())
				elif tid == "local_hud_motto" and key == "subtitle":
					if sv.length() > 80:
						errs.append("副标题最多 80 个字符（当前 %d）" % sv.length())
				elif tid == "local_hud_motto" and key == "toggle_key":
					_local_validate_key(sv, label, errs)
				elif tid == "local_bgm_loop" and key == "toggle_key":
					_local_validate_key(sv, label, errs)
				elif tid == "local_bgm_loop" and key == "track_name":
					if sv.length() > 40:
						errs.append("曲目名称最多 40 个字符")
				elif tid == "local_bgm_loop" and key == "notes":
					var ne := _local_bgm_tokens_valid(sv, false)
					if not ne.is_empty():
						errs.append("主旋律音符：%s" % ne)
				elif tid == "local_bgm_loop" and key == "bass_notes":
					var be := _local_bgm_tokens_valid(sv, true)
					if not be.is_empty():
						errs.append("低音音符：%s" % be)
	# 素材槽
	var assets: Dictionary = p.get("assets", {}) if p.get("assets", {}) is Dictionary else {}
	var slot := str(def.get("asset_slot", ""))
	for k in assets.keys():
		if slot.is_empty() or str(k) != slot:
			errs.append("当前模板没有素材槽：%s（切换模板会清空旧素材）" % str(k))
	if not slot.is_empty() and assets.has(slot):
		var rel := str(assets.get(slot, ""))
		var exts: Array = def.get("asset_exts", [])
		if not _local_asset_rel_safe(rel):
			errs.append("素材路径不合法：%s" % rel)
		else:
			var ext := rel.get_extension().to_lower()
			if not exts.has(ext):
				errs.append("素材格式不支持：.%s（%s 只允许 %s）" % [ext, str(def.get("name", "")), ", ".join(PackedStringArray(exts))])
			var fp := PROJECTS.path_join(_project_dir).path_join(rel)
			if not FileAccess.file_exists(fp):
				errs.append("素材文件不存在：%s（请重新选择文件）" % rel)
			else:
				var fa := FileAccess.open(fp, FileAccess.READ)
				if fa == null:
					errs.append("素材文件无法读取：%s" % rel)
				else:
					var fsize := fa.get_length()
					fa.close()
					if fsize <= 0:
						errs.append("素材文件是空的：%s" % rel)
					elif fsize > LOCAL_ASSET_MAX_BYTES:
						errs.append("素材文件过大：%.1f MB（上限 %d MB，建议压缩后再打包）" % [float(fsize) / 1048576.0, LOCAL_ASSET_MAX_BYTES / 1048576])
	# 脚本与配置
	var script := _generate_local_script(p)
	var needs_script := bool(def.get("use_script", true)) or bool(p.get("advanced", false))
	if bool(p.get("advanced", false)) and script.strip_edges().is_empty():
		errs.append("高级脚本是空的")
	elif needs_script and script.strip_edges().is_empty():
		errs.append("生成脚本失败：找不到模板文件 templates/%s 或模板为空" % str(def.get("file", "")))
	if not script.strip_edges().is_empty():
		var comp := _compile_local_script(script)
		if not comp.is_empty():
			errs.append(comp)
		var scan_res := _scan_text(script, "%s.gd" % str(p.get("mod_id", "LocalMod")))
		errs.append_array(scan_res.get("errors", []))
	var files := _build_local_files(p)
	if files.is_empty():
		errs.append("生成文件失败：请检查封面/ID/模板（本地扩展需要 cover.png）")


func _local_chat_config(p: Dictionary) -> Dictionary:
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var out: Dictionary = {
		"max_lines": int(prm.get("max_lines", 120)),
		"max_length": int(prm.get("max_length", 200)),
		"font_size": int(prm.get("font_size", 18)),
		"width": int(prm.get("width", 520)),
		"height": int(prm.get("height", 340)),
	}
	if int(prm.get("x", -1)) >= 0:
		out["x"] = int(prm.get("x", -1))
	if int(prm.get("y", -1)) >= 0:
		out["y"] = int(prm.get("y", -1))
	return out


func _local_keybinds_for(p: Dictionary) -> Array:
	var out: Array = []
	var tid := str(p.get("template", ""))
	if tid in ["local_hud_motto", "local_bgm_loop"]:
		var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
		var key := str(prm.get("toggle_key", "")).strip_edges()
		if not key.is_empty():
			out.append({"action": str(p.get("mod_id", "LocalMod")) + "_toggle", "keys": [key]})
	return out


func _build_local_files(p: Dictionary) -> Dictionary:
	var id := str(p.get("mod_id", "")).strip_edges()
	if id.is_empty():
		return {}
	var def := _local_template_def(str(p.get("template", "")))
	var pdir := PROJECTS.path_join(_project_dir)
	var cover_path := pdir.path_join("cover.png")
	if not FileAccess.file_exists(cover_path):
		return {}
	var script := _generate_local_script(p)
	var cfg: Dictionary = {
		"mod_name": id,
		"display_name": str(p.get("display_name", id)),
		"version": str(p.get("version", "1.0.0")),
		"author": str(p.get("author", "CPY")),
		"description": str(p.get("description", "")),
	}
	if not script.strip_edges().is_empty():
		cfg["aux_script"] = id + ".gd"
	if str(def.get("id", "")) == "local_chat_panel":
		cfg["chat"] = _local_chat_config(p)
	var kbs := _local_keybinds_for(p)
	if not kbs.is_empty():
		cfg["keybinds"] = kbs
	var out: Dictionary = {}
	out["config.json"] = JSON.stringify(cfg, "\t").to_utf8_buffer()
	out["cover.png"] = FileAccess.get_file_as_bytes(cover_path)
	out["README.md"] = _build_readme(p).to_utf8_buffer()
	out["CHANGELOG.md"] = _build_changelog(p).to_utf8_buffer()
	if not script.strip_edges().is_empty():
		out[id + ".gd"] = script.to_utf8_buffer()
	var assets: Dictionary = p.get("assets", {}) if p.get("assets", {}) is Dictionary else {}
	for k in assets.keys():
		var rel := str(assets[k])
		if not _local_asset_rel_safe(rel):
			continue
		var ap := pdir.path_join(rel)
		if not FileAccess.file_exists(ap):
			continue
		var bytes := FileAccess.get_file_as_bytes(ap)
		if not bytes.is_empty():
			out[rel] = bytes
	return out


func _local_readme(p: Dictionary) -> String:
	var def := _local_template_def(str(p.get("template", "")))
	var id := str(p.get("mod_id", ""))
	var t := "# %s\n\n" % str(p.get("display_name", id))
	t += str(p.get("description", "")) + "\n\n"
	t += "作者：%s  \n版本：%s  \n类型：本地扩展 · %s（模板 `%s`）  \n\n" % [str(p.get("author", "CPY")), str(p.get("version", "1.0.0")), str(def.get("category", "本地扩展")), str(def.get("name", p.get("template", "")))]
	t += "本 mod 由 **BetterModMaker（模组工坊）v5.0** 通用本地工坊生成；纯本机、单机、无需服务器。\n\n"
	t += "## 怎么用\n\n" + str(def.get("usage", "安装后重启游戏生效。")) + "\n\n"
	t += "## 文件布局\n\n"
	t += "- `config.json`：Mod 清单；`display_name`/`description` 供市场展示。\n"
	if str(def.get("id", "")) == "local_chat_panel":
		t += "- `config.json` 里的 `chat` 字段由游戏官方 ModLoader 读取并应用到聊天面板。\n"
	else:
		t += "- `%s.gd`：辅助脚本，`config.json` 的 `aux_script` 指向它；`extends Node`，由 ModLoader 安装到 `GameCanvs` 并提供 `apply(mod_root)` / `reset()` / `uninstall(mod_root)` 生命周期。\n" % id
		if not str(def.get("asset_slot", "")).is_empty():
			t += "- `assets/`：可选的本地素材（随 mod 打包；未提供时使用内置程序化效果）。\n"
	t += "- `README.md` / `CHANGELOG.md` / `cover.png`：说明、变更记录、市场封面。\n\n"
	t += "## 边界\n\n"
	t += "- 只在本地生效：不提供联机同步、房间服务器逻辑、反作弊或服务器端规则；联机时请停用可能影响玩法的本地扩展。\n"
	t += "- 兼容性以当前游戏版本实测为准；AI 生成的进阶脚本不是沙箱，应用/上架前请预览代码并在隔离环境测试。\n"
	return t



func _new_local_project(tid: String) -> void:
	var def := _local_template_def(tid)
	if def.is_empty():
		def = _local_template_def("local_hud_motto")
	var pid := str(def.get("mod_id", "MyLocalTool"))
	if DirAccess.dir_exists_absolute(PROJECTS.path_join(pid)):
		var n := 2
		while DirAccess.dir_exists_absolute(PROJECTS.path_join(pid + str(n))):
			n += 1
		pid = pid + str(n)
	var p: Dictionary = {
		"type": "local", "mod_id": pid, "display_name": str(def.get("display_name", pid)),
		"author": "CPY", "version": "1.0.0", "description": str(def.get("desc", "用 BetterModMaker 做的本地扩展")),
		"template": str(def.get("id", "")), "params": _local_default_params(def), "assets": {},
		"advanced": str(def.get("id", "")) == "local_custom_script", "script": "",
		"cover": "", "readme": "", "uploaded_repo": "", "installed": false, "exported": false,
	}
	_project = p
	_project_dir = pid
	DirAccess.make_dir_recursive_absolute(PROJECTS.path_join(pid))
	_normalize_local_project(_project)
	_save_project()
	_show_editor()


func _local_asset_display(slot: String) -> String:
	var rel := _local_asset_rel(_project, slot)
	if rel.is_empty():
		return "当前：未附加（使用内置程序化效果）"
	var fp := PROJECTS.path_join(_project_dir).path_join(rel)
	if not FileAccess.file_exists(fp):
		return "当前：%s（文件缺失，请重新选择或移除）" % rel
	var fa := FileAccess.open(fp, FileAccess.READ)
	var sz := fa.get_length() if fa != null else 0
	if fa != null:
		fa.close()
	return "当前：已附加 %s（%.2f MB）" % [rel.get_file(), float(sz) / 1048576.0]


func _build_local_fields(body: VBoxContainer) -> void:
	_make_row_label(body, "基础信息（本地扩展 / 通用本地 Mod，单机无需服务器）")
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
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 8)
	body.add_child(rh)
	rh.add_child(_label("README（市场详情页会显示，支持 Markdown；不写则按模板自动生成）", 16, Color(0.6, 0.9, 1.0)))
	var rsp := Control.new()
	rsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rh.add_child(rsp)
	rh.add_child(_btn("恢复默认模板", _reset_readme_clicked, 120, 32, 13))
	_readme_edit = TextEdit.new()
	_readme_edit.custom_minimum_size = Vector2(0, 130)
	_readme_edit.add_theme_font_size_override("font_size", 14)
	_readme_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var cur_readme := str(_project.get("readme", ""))
	_readme_edit.text = cur_readme if not cur_readme.strip_edges().is_empty() else _build_readme(_project)
	_readme_dirty = false
	_readme_edit.text_changed.connect(_on_readme_text_changed)
	body.add_child(_readme_edit)
	body.add_child(_label("这里写的内容会在导出/上架时作为 README.md 上传；可手动修改。", 12, Color(0.65, 0.75, 0.86), true))
	_make_row_label(body, "本地扩展类型 / 模板（切换模板会重置参数并清空旧素材）")
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	body.add_child(row)
	_local_tpl_opt = OptionButton.new()
	_local_tpl_opt.focus_mode = Control.FOCUS_NONE
	_local_tpl_opt.custom_minimum_size = Vector2(390, 36)
	_local_tpl_opt.add_theme_font_size_override("font_size", 15)
	var defs := _local_template_defs()
	var cur_tid := str(_project.get("template", ""))
	var cur_idx := 0
	for i in range(defs.size()):
		var d: Dictionary = defs[i]
		_local_tpl_opt.add_item("%s · %s" % [str(d.get("category", "")), str(d.get("name", ""))], i)
		if str(d.get("id", "")) == cur_tid:
			cur_idx = i
	_local_tpl_opt.selected = cur_idx
	_local_tpl_opt.item_selected.connect(_on_local_template_changed)
	row.add_child(_local_tpl_opt)
	row.add_child(_btn("模板说明 / 生成代码", _show_local_template_info.bind(cur_tid), 165, 36, 14))
	var def := _local_template_def(cur_tid)
	body.add_child(_label("模板作用：" + str(def.get("desc", "")), 13, Color(0.75, 0.84, 0.95), true))
	var prm: Dictionary = _project.get("params", {}) if _project.get("params", {}) is Dictionary else {}
	var params: Array = def.get("params", [])
	_local_param_edits.clear()
	if not params.is_empty():
		_make_row_label(body, "模板参数（点保存/校验/安装/导出时按这里当前值生成；修改后记得保存）")
		var pg := GridContainer.new()
		pg.columns = 3
		pg.add_theme_constant_override("h_separation", 12)
		pg.add_theme_constant_override("v_separation", 6)
		body.add_child(pg)
		for f in params:
			if not (f is Dictionary):
				continue
			var k := str(f.get("key", ""))
			var kind := str(f.get("kind", "str"))
			var lab := _label(str(f.get("label", k)), 15, Color(0.86, 0.92, 1.0), true)
			lab.custom_minimum_size = Vector2(250, 0)
			lab.tooltip_text = str(f.get("hint", ""))
			pg.add_child(lab)
			var ctl: Control
			var cur_val = prm.get(k, f.get("default"))
			if kind == "bool":
				var cb := CheckBox.new()
				cb.focus_mode = Control.FOCUS_NONE
				cb.button_pressed = bool(cur_val)
				cb.text = "开启"
				cb.tooltip_text = "勾选=开启，取消勾选=关闭"
				cb.add_theme_font_size_override("font_size", 15)
				ctl = cb
			elif kind == "choice":
				var ob := OptionButton.new()
				ob.focus_mode = Control.FOCUS_NONE
				ob.custom_minimum_size = Vector2(240, 34)
				ob.add_theme_font_size_override("font_size", 15)
				var opts: Array = f.get("options", [])
				var sel := 0
				for oi in range(opts.size()):
					var od: Dictionary = opts[oi] if opts[oi] is Dictionary else {"value": str(opts[oi]), "text": str(opts[oi])}
					ob.add_item(str(od.get("text", od.get("value", ""))), oi)
					if str(od.get("value", "")) == str(cur_val):
						sel = oi
				ob.selected = sel
				ctl = ob
			else:
				var le := _line(str(cur_val))
				le.tooltip_text = str(f.get("hint", ""))
				le.custom_minimum_size = Vector2(250, 36)
				ctl = le
			ctl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			pg.add_child(ctl)
			var hint := _label(str(f.get("hint", "")), 12, Color(0.62, 0.72, 0.84), true)
			hint.custom_minimum_size = Vector2(300, 0)
			pg.add_child(hint)
			_local_param_edits[k] = {"field": f, "control": ctl, "kind": kind}
	else:
		body.add_child(_label("此模板没有固定参数：请直接编辑下方脚本，或在 AI 助手里用中文描述你要的本地工具。", 14, Color(0.82, 0.9, 1.0), true))
	var slot := str(def.get("asset_slot", ""))
	if not slot.is_empty():
		_make_row_label(body, "本地素材（可选；随 mod 一起打包/导出/上架）")
		var ar := HBoxContainer.new()
		ar.add_theme_constant_override("separation", 8)
		body.add_child(ar)
		_local_asset_label = _label(_local_asset_display(slot), 15, Color(0.85, 0.95, 1.0), true)
		_local_asset_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ar.add_child(_local_asset_label)
		ar.add_child(_btn("选择文件…", _choose_local_asset.bind(slot), 130, 36, 14))
		ar.add_child(_btn("移除素材", _remove_local_asset.bind(slot), 110, 36, 14))
		body.add_child(_label("素材说明：" + str(def.get("asset_label", "")), 12, Color(0.65, 0.78, 0.9), true))
	var adv_row := HBoxContainer.new()
	adv_row.add_theme_constant_override("separation", 10)
	body.add_child(adv_row)
	_advanced_check = CheckBox.new()
	_advanced_check.text = "启用高级脚本（直接编辑 GDScript；勾上后忽略上面的模板参数/生成脚本）"
	_advanced_check.focus_mode = Control.FOCUS_NONE
	_advanced_check.button_pressed = bool(_project.get("advanced", false))
	_advanced_check.add_theme_font_size_override("font_size", 15)
	_advanced_check.toggled.connect(_on_advanced_toggled)
	adv_row.add_child(_advanced_check)
	_script_edit = TextEdit.new()
	_script_edit.custom_minimum_size = Vector2(0, 240)
	_script_edit.add_theme_font_size_override("font_size", 13)
	_script_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var gen_script := _generate_local_script(_project)
	_script_edit.text = gen_script
	_script_edit.editable = bool(_project.get("advanced", false))
	if not bool(_project.get("advanced", false)):
		_script_edit.placeholder_text = "此模板只生成 config.json 里的官方 chat 配置，不需要 GDScript。勾上「启用高级脚本」可改为自定义脚本。"
	body.add_child(_script_edit)
	body.add_child(_label("提示：内置模板由工坊参数化生成并做编译检查；高级脚本/AI 生成脚本仅做编译与静态关键词检查，不是沙箱，请预览并先在隔离环境测试。开启高级脚本时，模板参数/素材槽仍保留在项目里但脚本以本框为准。", 12, Color(0.72, 0.78, 0.88), true))


func _local_refresh_adv_state(on: bool) -> void:
	_project["advanced"] = on
	if _bmm_type(_project) != "local":
		return
	if on:
		if str(_script_edit.text).strip_edges().is_empty() or str(_project.get("script", "")).strip_edges().is_empty():
			_script_edit.text = _local_starter_script(_project)
		_project["script"] = str(_script_edit.text)
		_script_edit.editable = true
	else:
		_script_edit.editable = false
		_project["script"] = _generate_local_script(_project)
		_script_edit.text = str(_project.get("script", ""))


func _collect_local_fields() -> void:
	var def := _local_template_def(str(_project.get("template", "")))
	var prm: Dictionary = {}
	for k in _local_param_edits.keys():
		var info: Dictionary = _local_param_edits[k]
		var f: Dictionary = info.get("field", {})
		var ctl = info.get("control")
		if not is_instance_valid(ctl):
			continue
		var kind := str(info.get("kind", "str"))
		var raw
		if kind == "bool":
			raw = bool(ctl.button_pressed)
		elif kind == "choice":
			var opts: Array = f.get("options", [])
			var idx: int = ctl.selected
			if idx >= 0 and idx < opts.size():
				var od: Dictionary = opts[idx] if opts[idx] is Dictionary else {"value": str(opts[idx])}
				raw = str(od.get("value", ""))
			else:
				raw = str(f.get("default", ""))
		elif kind == "int":
			var si := str(ctl.text).strip_edges()
			raw = int(si) if si.is_valid_int() else si
		elif kind == "float":
			var sf := str(ctl.text).strip_edges()
			raw = float(sf) if sf.is_valid_float() else sf
		else:
			raw = str(ctl.text)
		prm[str(k)] = raw
	if not def.is_empty():
		_project["params"] = prm
	if is_instance_valid(_readme_edit):
		if _readme_dirty:
			var rt := str(_readme_edit.text)
			_project["readme"] = rt if not rt.strip_edges().is_empty() else ""
		elif str(_project.get("readme", "")).strip_edges().is_empty():
			_project["readme"] = ""
	if is_instance_valid(_advanced_check):
		_project["advanced"] = _advanced_check.button_pressed
	if is_instance_valid(_script_edit):
		if bool(_project.get("advanced", false)):
			_project["script"] = str(_script_edit.text)
		else:
			_project["script"] = _generate_local_script(_project)


func _on_local_template_changed(idx: int) -> void:
	_collect_editor()
	var defs := _local_template_defs()
	if idx < 0 or idx >= defs.size():
		return
	var def: Dictionary = defs[idx]
	var new_tid := str(def.get("id", ""))
	if new_tid == str(_project.get("template", "")):
		return
	_project["template"] = new_tid
	_project["params"] = _local_default_params(def)
	_project["assets"] = {}
	_project["advanced"] = new_tid == "local_custom_script"
	_project["script"] = _local_starter_script(_project) if bool(_project["advanced"]) else ""
	_normalize_local_project(_project)
	_save_project()
	_show_editor()
	_set_status("已切换到模板：%s（参数已重置为该模板默认值）" % str(def.get("name", new_tid)), Color(0.55, 1.0, 0.7))


func _choose_local_asset(slot: String) -> void:
	if _screen == "editor":
		_collect_editor()
	var def := _local_template_def(str(_project.get("template", "")))
	if def.is_empty() or str(def.get("asset_slot", "")) != slot:
		_set_status("当前模板没有这个素材槽", Color(1.0, 0.6, 0.5))
		return
	_local_asset_slot = slot
	_open_dialog(FileDialog.FILE_MODE_OPEN_FILE, str(def.get("asset_label", "选择本地素材")), str(def.get("asset_filter", "*.* ; 所有文件")), "local_asset")


func _on_local_asset_selected(path: String) -> void:
	if _project.is_empty() or _project_dir.is_empty():
		return
	var def := _local_template_def(str(_project.get("template", "")))
	var slot := _local_asset_slot
	if slot.is_empty():
		slot = str(def.get("asset_slot", ""))
	if def.is_empty() or slot.is_empty() or str(def.get("asset_slot", "")) != slot:
		_set_status("当前模板没有这个素材槽", Color(1.0, 0.6, 0.5))
		return
	var ext := path.get_extension().to_lower()
	if ext == "jpeg":
		ext = "jpg"
	var exts: Array = def.get("asset_exts", [])
	if not exts.has(ext):
		_set_status("素材格式不支持：只允许 %s" % ", ".join(PackedStringArray(exts)), Color(1.0, 0.6, 0.5))
		return
	var probe_f := FileAccess.open(path, FileAccess.READ)
	if probe_f == null:
		_set_status("素材读取失败：" + path, Color(1.0, 0.6, 0.5))
		return
	var pre_size := probe_f.get_length()
	probe_f.close()
	if pre_size <= 0:
		_set_status("素材文件为空：" + path, Color(1.0, 0.6, 0.5))
		return
	if pre_size > LOCAL_ASSET_MAX_BYTES:
		_set_status("素材文件过大（%.1f MB），上限 %d MB；请压缩后再附加" % [float(pre_size) / 1048576.0, LOCAL_ASSET_MAX_BYTES / 1048576], Color(1.0, 0.6, 0.5))
		return
	var data := FileAccess.get_file_as_bytes(path)
	if data.is_empty():
		_set_status("素材读取失败或文件为空：" + path, Color(1.0, 0.6, 0.5))
		return
	var pdir := PROJECTS.path_join(_project_dir)
	var abs_assets := pdir.path_join("assets")
	DirAccess.make_dir_recursive_absolute(abs_assets)
	for e in exts:
		var oldp := pdir.path_join("assets/%s.%s" % [slot, str(e)])
		if FileAccess.file_exists(oldp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(oldp))
	var rel := "assets/%s.%s" % [slot, ext]
	if not _write_bytes(pdir.path_join(rel), data):
		_set_status("素材写入项目目录失败", Color(1.0, 0.6, 0.5))
		return
	var assets: Dictionary = _project.get("assets", {}) if _project.get("assets", {}) is Dictionary else {}
	assets[slot] = rel
	_project["assets"] = assets
	_save_project()
	_show_editor()
	_set_status("已附加本地素材：%s（%.2f MB，随 mod 打包/导出/上架）" % [path.get_file(), float(data.size()) / 1048576.0], Color(0.55, 1.0, 0.7))


func _remove_local_asset(slot: String) -> void:
	if _project.is_empty() or _project_dir.is_empty():
		return
	if _screen == "editor":
		_collect_editor()
	var def := _local_template_def(str(_project.get("template", "")))
	var pdir := PROJECTS.path_join(_project_dir)
	var exts: Array = def.get("asset_exts", [])
	if exts.is_empty():
		exts = ["png", "jpg", "jpeg", "webp", "ogg", "mp3", "wav"]
	for e in exts:
		var oldp := pdir.path_join("assets/%s.%s" % [slot, str(e)])
		if FileAccess.file_exists(oldp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(oldp))
	var assets: Dictionary = _project.get("assets", {}) if _project.get("assets", {}) is Dictionary else {}
	assets.erase(slot)
	_project["assets"] = assets
	_save_project()
	_show_editor()
	_set_status("已移除本地素材", Color(0.55, 1.0, 0.7))


func _show_local_template_info(tid: String) -> void:
	var def := _local_template_def(tid)
	if def.is_empty():
		return
	_ensure_modal()
	_modal_kind = "local_template_info"
	var v := _modal_content()
	v.add_child(_label("本地扩展模板：" + str(def.get("name", tid)), 21))
	v.add_child(_label("类型：" + str(def.get("category", "")) + "　｜　" + str(def.get("desc", "")), 13, Color(0.8, 0.9, 1.0), true))
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(0, 330)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var inner := VBoxContainer.new()
	inner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inner.add_theme_constant_override("separation", 4)
	sc.add_child(inner)
	var ps: Array = def.get("params", [])
	if not ps.is_empty():
		inner.add_child(_label("可调参数（模板默认值）：", 14, Color(1.0, 0.9, 0.6)))
		for f in ps:
			if not (f is Dictionary):
				continue
			var line := "• %s（%s）：默认 %s" % [str(f.get("label", f.get("key", ""))), str(f.get("kind", "str")), str(f.get("default", ""))]
			if not str(f.get("hint", "")).is_empty():
				line += "　— " + str(f.get("hint", ""))
			inner.add_child(_label(line, 12, Color(0.9, 0.94, 1.0), true))
	inner.add_child(_label("工坊会为这个模板生成的 GDScript（默认参数预览；实际生成时会代入你的参数）：", 14, Color(1.0, 0.9, 0.6)))
	var preview: Dictionary = {
		"type": "local", "mod_id": str(def.get("mod_id", "MyLocalTool")), "display_name": str(def.get("display_name", "本地扩展")),
		"template": tid, "params": _local_default_params(def), "assets": {},
		"advanced": tid == "local_custom_script", "script": "",
	}
	var code := ""
	if tid == "local_custom_script":
		code = _local_starter_script(preview)
	else:
		code = _generate_local_script(preview)
	if code.strip_edges().is_empty():
		code = "# 此模板只用官方 ModLoader 的 chat 配置（config.json），不生成 GDScript。"
	var te := TextEdit.new()
	te.text = code
	te.editable = false
	te.custom_minimum_size = Vector2(690, 230)
	te.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	te.add_theme_font_size_override("font_size", 12)
	inner.add_child(te)
	inner.add_child(_label("文件布局：config.json + cover.png + README.md + CHANGELOG.md" + ("（纯配置模板，无脚本）" if code.begins_with("#") else " + <mod_id>.gd（aux_script）") + "；有素材槽时另含 assets/。", 12, Color(0.72, 0.82, 0.92), true))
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


func _ai_new_project_menu() -> void:
	if _ai_busy:
		return
	if not is_instance_valid(_layer):
		_open_main()
	_ensure_modal()
	_modal_kind = "ai_new_project"
	var v := _modal_content()
	v.add_child(_label("AI 对话做 Mod：先选 Mod 类型", 24))
	v.add_child(_label("按类型生成：AI 会收到该类型的游戏 API / 资源规范 / 示例；只出草稿，校验通过后由你点「应用到编辑器」。BYOK 用你自己的 key。", 14, Color(0.8, 0.88, 0.98), true))
	var row1 := HBoxContainer.new()
	row1.add_theme_constant_override("separation", 10)
	v.add_child(row1)
	row1.add_child(_btn("球员 / 角色（技能/属性/特效）", _ai_pick_player_project, 330, 48, 16))
	row1.add_child(_btn("装扮 / 饰品（光环/挂件/尾迹）", _ai_pick_accessory_project, 360, 48, 16))
	var row2 := HBoxContainer.new()
	row2.add_theme_constant_override("separation", 10)
	v.add_child(row2)
	row2.add_child(_btn("关卡 / 挑战（对手/目标分/局数）", _ai_pick_level_project, 330, 48, 16))
	row2.add_child(_btn("本地工具 / 脚本（v5 模板/自定义 GDScript）", _ai_pick_local_project, 360, 48, 16))
	v.add_child(_label("提示：已有项目请先在首页打开它，再点编辑器右上角「AI 助手」——AI 会按当前项目类型修改。装扮/关卡是资源型类型（无自定义脚本）：AI 生成配置参数，图片/封面由你附加；皮肤整替/新地图场景/联机规则暂不在这些类型内。", 13, Color(0.72, 0.8, 0.9), true))
	var row3 := HBoxContainer.new()
	v.add_child(row3)
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row3.add_child(sp)
	row3.add_child(_btn("关闭", _close_modal, 90, 38, 15))


func _ai_pick_player_project() -> void:
	_close_modal()
	_ai_new_project()


func _ai_pick_local_project() -> void:
	_close_modal()
	_ai_new_project_local()



func _ai_new_project_local() -> void:
	if _ai_busy:
		return
	if not is_instance_valid(_layer):
		_open_main()
	_new_local_project("local_hud_motto")
	_open_ai_assistant()


func _local_short_val(v, max_len: int = 72) -> String:
	var s := str(v).replace("\n", " / ")
	if s.length() > max_len:
		s = s.substr(0, max_len - 1) + "…"
	return s


func _ai_summarize_local_draft(current: Dictionary, draft: Dictionary) -> String:
	var lines: Array = []
	var labels := {"display_name": "显示名", "author": "作者", "version": "版本", "description": "简介"}
	for k in ["display_name", "author", "version", "description"]:
		if str(current.get(k, "")) != str(draft.get(k, "")):
			lines.append("%s：%s → %s" % [labels.get(k, k), _local_short_val(current.get(k, "")), _local_short_val(draft.get(k, ""))])
	var old_tid := str(current.get("template", ""))
	var new_tid := str(draft.get("template", ""))
	var old_def := _local_template_def(old_tid)
	var new_def := _local_template_def(new_tid)
	if old_tid != new_tid:
		lines.append("模板：%s → %s（%s）" % [str(old_def.get("name", old_tid)), str(new_def.get("name", new_tid)), str(new_def.get("category", ""))])
	var old_p: Dictionary = current.get("params", {}) if current.get("params", {}) is Dictionary else {}
	var new_p: Dictionary = draft.get("params", {}) if draft.get("params", {}) is Dictionary else {}
	for f in new_def.get("params", []):
		if not (f is Dictionary):
			continue
		var pk := str(f.get("key", ""))
		var plabel := str(f.get("label", pk))
		var old_v = old_p.get(pk, "") if old_tid == new_tid else ""
		var new_v = new_p.get(pk, "")
		if str(old_v) != str(new_v):
			if old_tid == new_tid:
				lines.append("%s：%s → %s" % [plabel, _local_short_val(old_v), _local_short_val(new_v)])
			else:
				lines.append("%s：%s（新模板参数）" % [plabel, _local_short_val(new_v)])
	var cur_adv := bool(current.get("advanced", false))
	var new_adv := bool(draft.get("advanced", false))
	var cur_script := str(current.get("script", ""))
	var new_script := str(draft.get("script", ""))
	if new_adv:
		if not cur_adv or old_tid != new_tid:
			lines.append("实现方式：模板生成 → 高级/自定义本地脚本（%d 字符，AI 生成，请预览后应用/上架）" % new_script.length())
		elif cur_script != new_script:
			lines.append("高级本地脚本：%d 字符（AI 生成，请预览后应用/上架）" % new_script.length())
	else:
		if cur_adv:
			lines.append("实现方式：高级脚本 → 模板生成（GDScript 由工坊重新生成）")
		elif old_tid != new_tid and not new_script.strip_edges().is_empty():
			lines.append("生成脚本：由模板自动生成（%d 字符，可点「模板说明/生成代码」查看）" % new_script.length())
	var cur_assets: Dictionary = current.get("assets", {}) if current.get("assets", {}) is Dictionary else {}
	var new_assets: Dictionary = draft.get("assets", {}) if draft.get("assets", {}) is Dictionary else {}
	if str(cur_assets) != str(new_assets) or (old_tid != new_tid and (not cur_assets.is_empty() or not new_assets.is_empty())):
		lines.append("本地素材：%s → %s" % [str(cur_assets.keys()) if not cur_assets.is_empty() else "无", str(new_assets.keys()) if not new_assets.is_empty() else "无"])
	if str(current.get("readme", "")) != str(draft.get("readme", "")):
		lines.append("README：%s" % ("已更新" if not str(draft.get("readme", "")).strip_edges().is_empty() else "已清空（将用自动模板）"))
	if lines.is_empty():
		lines.append("（草稿与当前项目相同，没有检测到字段变化）")
	return "\n".join(lines)


func _ai_local_system_prompt() -> String:
	var p: Array = []
	p.append("你是《赛博排球》（Cyber Volleyball）模组工坊 BetterModMaker v6.1.1（适配 0.73.x）的通用本地 Mod AI 助手。仅做纯本机单机、无需服务器的本地扩展：聊天/消息、背景/外观、界面文字、音效/音乐、离线规则/计分、HUD/计时/提示等本地工具。装扮/饰品与关卡有各自类型会话，不要在这里生成。0.73 起离线目标分改用 MatchSettings（Game.request_match_settings regular/final_set_score）；quick chat 默认消息用翻译键，但自定义短语文本照旧可发。")
	p.append("")
	p.append("【输出协议（必须严格遵守）】")
	p.append("每次回复只输出一个合法 JSON 对象（不要 markdown 围栏、不要 JSON 外文字）：{\"action\":\"ask\" 或 \"propose\", \"reply\":\"给玩家看的中文回复\", \"notes\":\"可选：草稿改动说明/风险提醒\", \"project\":{...仅 action=propose 时给...}}")
	p.append("- action=ask：需求不清、需先确认、或超出本地能力时用；此时不要给 project，reply 里可给方案或用内置模板能做到的替代。")
	p.append("- action=propose：给出可校验草稿时用；project 只放新增/修改的顶层字段。params 可只给要改的键，工坊会合并到当前模板参数/新模板默认值；其余字段给完整新值。")
	p.append("- 回复前自查：template id 必须在下表；字段名、类型、范围、选项必须合法；params 只放该模板列出的键；JSON 合法。")
	p.append("")
	p.append("【当前项目与可修改字段】")
	p.append("- 当前项目类型是 local（本地扩展），mod_id 固定为「" + str(_project.get("mod_id", "")) + "」，不能改；type 固定 local。")
	p.append("- 你可以修改：display_name、author、version（如 1.0.1）、description（市场简介）、readme（Markdown，可空）、template、params、advanced、script。")
	p.append("- 不能改 assets/封面/mod_id/type/上传状态；素材由玩家在编辑器点「选择文件…」附加。你可以提醒玩家附加素材，或使用程序化默认效果。")
	p.append("- 当前没有封面时不用生成封面，玩家会自己上传；不要因为缺封面而拒绝草稿。")
	p.append("- 这是通用本地扩展项目；球员技能/属性不在这里做（那是球员项目的功能）。如果玩家想要新的球员角色，请他回首页点「AI 对话做 Mod」选「球员 Mod」。")
	p.append("")
	p.append("【首选：内置本地模板目录（稳定、无需写 GDScript；尽量用它们满足需求）】")
	for d in _local_template_defs():
		p.append("■ template=" + str(d.get("id", "")) + " ｜ " + str(d.get("category", "")) + " ｜ " + str(d.get("name", "")))
		p.append("  作用：" + str(d.get("desc", "")))
		if not str(d.get("asset_slot", "")).is_empty():
			p.append("  可选素材槽：" + str(d.get("asset_exts", [])) + "（玩家上传；不附则用程序化效果）；素材由玩家操作，你不要写进 project。")
		if d.get("params", []).is_empty():
			p.append("  参数：无（template=" + str(d.get("id", "")) + " 走高级/自定义脚本：必须 advanced=true 且 script 给完整 GDScript；工坊会拦截 advanced 关闭时的自定义脚本）。")
		else:
			for f in d.get("params", []):
				var line := "  - " + str(f.get("key", "")) + "（" + str(f.get("kind", "str")) + "，默认=" + str(f.get("default", "")) + "）" + str(f.get("label", ""))
				if f.get("min") != null or f.get("max") != null:
					line += " 范围[" + str(f.get("min")) + "," + str(f.get("max")) + "]"
				if not _local_option_values(f).is_empty():
					line += " 可选=" + str(_local_option_values(f))
				if not str(f.get("hint", "")).is_empty():
					line += "；" + str(f.get("hint", ""))
				p.append(line)
	p.append("")
	p.append("【常见需求 → 模板选择】")
	p.append("- 「聊天框太小/字太小/想保留更多聊天记录」→ local_chat_panel，改 max_lines/max_length/font_size/width/height/x/y。")
	p.append("- 「改快捷发言短语/快捷按钮文字和颜色」→ local_quick_replies，phrases 用 | 分隔 1–5 条、每条最多 5 字符；msg_color。")
	p.append("- 「换背景/霓虹渐变/星空/赛博氛围/使用我的图片当背景」→ local_bg_aurora；程序化参数或让玩家附加 background_image（png/jpg/jpeg/webp）。")
	p.append("- 「屏幕标语/水印/战队口号/HUD 文字卡片/直播角标」→ local_hud_motto，title/subtitle/颜色/位置/字号/toggle_key。")
	p.append("- 「背景音乐/BGM/自定义音乐/8-bit 音乐/提示旋律」→ local_bgm_loop；有音频让玩家附加 bgm_audio（ogg/mp3/wav）；没有就用 tempo_bpm/wave/notes/bass_notes 生成循环合成旋律（每个音符 1 拍，- 休止，如 C4 D#4 Eb4）。")
	p.append("- 「离线闯关目标分改成 15/10 分快局」→ local_target_score（只离线 Stage 生效；联机/回放自动跳过）。")
	p.append("- 以上都不满足、但能用本机 GDScript 实现（如屏幕时钟/计时器、本地记分板、连击提示、练习节拍器、额外 HUD 等）→ template=local_custom_script、advanced=true、script 给完整可运行脚本。")
	p.append("")
	p.append("【本地扩展文件布局与生命周期（编写 script 时必须遵守）】")
	p.append("工坊导出：config.json、cover.png、README.md、CHANGELOG.md、<mod_id>.gd（有脚本时 config.aux_script=<mod_id>.gd），可选 assets/。纯配置模板 local_chat_panel 不写脚本。")
	p.append("脚本必须第一行以 `extends Node` 开头；不要写 `class_name`、`@tool`、`static var/func`。游戏 ModLoader 加载后会 script.new() 并把实例挂到 GameCanvs 下，然后调用 `apply(mod_root: String)`；停用/热重载时先调用 `reset()` 再释放；卸载时可能调用 `uninstall(mod_root)`。实现 `apply`、`reset`（可加 `uninstall` 调 reset）并幂等清理你创建的所有节点/连接/状态。不要在 apply 里阻塞等待；可用 `call_deferred(\"_start\")`，并在 `_start` 再检查 `_booted`。实例被 add_child 到 GameCanvs，所以 `get_tree()`、`get_parent()` 可用；全局自动加载可直接用 `Game`、`GameCanvs`、`LevelManager`、`RoundManager`、`SoundManager` 等。")
	p.append("")
	p.append("【本地脚本 API 速查（0.73.x 源码核对；0.73.2 回归；只用这里的成员或引擎内置控件/类）】")
	p.append("- 界面：可 `var layer=CanvasLayer.new(); layer.layer=100; get_tree().root.add_child(layer)`（或 add_child 到 self），里面放 Control/PanelContainer/StyleBoxFlat/Label/Button/ColorRect/VBoxContainer/HBoxContainer 等。非交互 HUD 设 `mouse_filter = Control.MOUSE_FILTER_IGNORE`，否则会拦截游戏鼠标/触控。清理时 `queue_free()` 并从其父移除/置空；自定义 `_process(delta)` 或 `_unhandled_input(event)` 时记得在 reset 里 set_process(false)/set_process_unhandled_input(false)。")
	p.append("- 全局：`Game.version`（String）、`Game.map`（BaseMap：`singal_target_score` 目标分、`web_height` 网高）、`Game.teams`（Dictionary[int, Team]，Team 有 `players`、`score`）、`Game.players`（Array[Player]）、`Game.cur_player`、`Game.is_online`、`Game.is_in_room`、`Game.in_replay_session`、`Game.is_in_setting`；信号 `Game.map_changed(value)`、`Game.on_start_game`、`Game.on_back_title`、`Game.game_started`、`Game.game_ended`、`Game.replay_session_changed(active)`。用 `if Game.is_online or Game.is_in_room or Game.in_replay_session: ...` 保护会影响对局的逻辑，只在离线单机生效。")
	p.append("- `GameCanvs`：`player_message`（Window/PlayerMessageLabel，含 `max_chat_lines`、`max_chat_length`、`chat_font_size`、`fast_message_box` VBoxContainer、`vis_change()`），`setting`（Setting，含 `setting_dic[\"Mod\"]` 等设置页 VBoxContainer），`state`。修改 UI 后 reset 要恢复原值；不要永久隐藏/删除游戏原有节点。")
	p.append("- `LevelManager.state` 是 String：\"Stage\" 闯关 / \"Train\" 练习 / \"Online\" 联机；只读判断即可。`RoundManager.ball` 是当前 Ball；`Player.State` 枚举 AI/Player/Empty，`Player.AtkType` Null/Normal/Kill/HighPass/HighUnPass，`Player.DigType` Defend/Atk/PassBall/DropBall。`Player` 常用字段：`global_position`、`velocity`、`team`、`is_local`、`st_value`、`color`、`skill_cd`（Timer）、`final_spike_force`、`jump_force`、`can_dash`、`is_defend`；只读优先。")
	p.append("- 音效：`SoundManager` 是自动加载节点，内置 AudioStreamPlayer：`hunter/claw/eater/builder/ice/shooter/shootered/shockwave/violence/normal/message/hover/press/error/dash/change_1/change_2/bgm`，可用 `SoundManager.<name>.play()`。也可 `var ap=AudioStreamPlayer.new(); ap.stream=SoundManager.<name>.stream; add_child(ap); ap.play()` 或直接放 UI/自建节点。不要用 `load()` 加载外部文件；需要自定义音乐文件请用 local_bgm_loop 模板。")
	p.append("- 通用 GDScript/Godot：`Color(\"#rrggbb\")`、`Vector2`、`ColorRect`、`GradientTexture2D`、`Tween`（`create_tween()`）、`Time.get_ticks_msec()`、`Time.get_unix_time_from_system()`、`Timer`、`randf()`、`clampf/clampi/minf/maxf/abs/round/int/float/str`、`await get_tree().create_timer(秒).timeout`。")
	p.append("- 规则示例（仅离线）：要改目标分优先用内置 local_target_score（v6.1.1 已用 0.73.x MatchSettings API）；自写脚本时 0.73 的 `Game.request_match_settings({\"regular_set_score\":N,\"final_set_score\":N})` 会更新当前离线目标分并在下一局继续生效，`Game.apply_match_settings_to_map()` 在每局得分后按 match_settings 重写 map.singal_target_score；直接写 map.singal_target_score 会在下一局被重写。只传要改的键，不碰 no_parry_zone_percent 等其它设置；必须在 reset/进入联机或非允许模式时恢复原 regular/final_set_score。不要修改网络包/其他玩家状态/游戏脚本文件。")
	p.append("")
	p.append("【脚本硬性禁止（LOCAL_AI_HARD，命中即被工坊拒绝）】")
	p.append("禁止读取/修改任何文件：`FileAccess`、`DirAccess`、`ConfigFile`、`ResourceLoader`、`ResourceSaver`、`ProjectSettings`、`load(`、`preload(`；禁止网络/联机/系统：`OS.`、`HTTPRequest`、`HTTPClient`、`WebSocket*`、`StreamPeer*`、`UDPServer`、`PacketPeer*`、`Steam.`、`Net.`、`MirrorFetcher`、`Client.`、`ServerProcessor`、`@rpc`、`JavaScriptBridge`；禁止反射/动态：`Engine.`、`ClassDB.`、`get_script`；禁止敏感路径/字符串：`account.json`、`ai_config.json`、`BetterModMaker`、`_account`、`ai_config`；禁止 `class_name`、`@tool`、`static var/func`。不要试图绕过——静态检查不是沙箱，上架前请让玩家预览脚本。")
	p.append("")
	p.append("【明确做不到/不要承诺（当前 v6.1.1 范围）】")
	p.append("- 任何需要服务器/房主裁定/联机全端同步的规则、反作弊、房间匹配、在线语音传输；本扩展只在本机生效。修改其他玩家或原生服务器逻辑不要做。")
	p.append("- 语音聊天/麦克风采集/回声过滤/变声（需要权限与复杂采集链路，后续路线图）；回放格式改写、录像增强、深度训练 AI/自动操作对手（复杂且高风险，后续路线图）；真正替换游戏全局字体/TTF 资源（后续）；打包外部模型/插件/原生库。遇到这些用 action=ask 诚实说明不在当前版本，给能做的替代（例如 local_hud_motto 做文字标语、local_bgm_loop 做音乐、local_custom_script 做本地计时/记分 HUD）。")
	p.append("")
	p.append("【输出格式示例（仅示意结构，数字/文案按玩家需求改）】")
	p.append("模板示例：{\"action\":\"propose\",\"reply\":\"我把聊天面板调大、字号改成 20，并保留 200 行历史。\",\"notes\":\"纯本地 UI 配置，重启后生效。\",\"project\":{\"display_name\":\"夜航聊天面板\",\"template\":\"local_chat_panel\",\"params\":{\"max_lines\":200,\"font_size\":20,\"width\":560,\"height\":380}}}")
	p.append("换模板示例：{\"action\":\"propose\",\"reply\":\"给你做一套青色霓虹动态背景，压暗调轻一点。\",\"project\":{\"template\":\"local_bg_aurora\",\"params\":{\"top_color\":\"#04121f\",\"bottom_color\":\"#180b2a\",\"accent_color\":\"#27d7ff\",\"accent_color_2\":\"#b14dff\",\"dim\":0.18,\"stars\":90,\"animate\":true,\"grid\":true}}}")
	p.append("自定义脚本示例：{\"action\":\"propose\",\"reply\":\"我给你写一个本地计时 HUD。\",\"notes\":\"进阶脚本，请先预览。\",\"project\":{\"template\":\"local_custom_script\",\"advanced\":true,\"display_name\":\"我的本地计时器\",\"script\":\"extends Node\\n...完整可运行脚本...\"}}")
	p.append("如果玩家明确要求进阶/从零脚本，或内置模板确实做不到但 Node/引擎 UI 能做：template=local_custom_script、advanced=true、script 必须是完整可运行文件（不是片段），自己补全 extends Node、apply/reset、所有变量/函数/清理。代码尽量短、稳、防御式判空（is_instance_valid）。")
	p.append("")
	p.append("【可运行起步脚本示例（local_custom_script 的默认脚本，展示生命周期/UI/清理写法；可参考并扩展，不要原样照抄当最终功能）】")
	var starter := _local_starter_script({"mod_id": str(_project.get("mod_id", "MyLocalTool")), "display_name": str(_project.get("display_name", "我的本地工具"))})
	if starter.length() > 3800:
		starter = starter.substr(0, 3800)
	p.append(starter)
	p.append("")
	p.append("【回复策略】")
	p.append("- 先判断能否用内置模板：能则直接用，不要写脚本；玩家要改现有项目时基于当前项目快照做最小改动，未改字段省略；params 只给要改的键。")
	p.append("- 想换内置模板时：给新的 template 和新模板要改的 params（未给的用新模板默认值）；若换到 local_custom_script 必须 advanced=true 且 script 完整。")
	p.append("- 玩家只是在问能做什么：action=ask，列出已支持类型（聊天面板/快捷短语/背景/标语HUD/本地音乐/离线目标分/自定义本地脚本）及边界，不要空泛承诺“所有类型都能做”。")
	p.append("- 草稿会经过程序校验+GDScript 编译（模板脚本编译 + 自定义脚本编译/静态检查）；失败时只输出修正后的完整 JSON。不要用解释性文字包裹 JSON。")
	return "\n".join(p)



# ============================ v6.0 类型系统：装扮/饰品 + 关卡/挑战 ============================

var _v6_kind_opt: OptionButton
var _acc_asset_label: Label
var _v6_preview_tex: TextureRect
var _v6_preview_code: TextEdit


func _v6_all_types() -> Array:
	return [
		{"id": "player", "name": "球员 / 角色", "desc": "积木/原语/ActionNode 行为、属性、技能、AI 钩子。"},
		{"id": "accessory", "name": "装扮 / 饰品 / 特效尾迹", "desc": "新增可装备的饰品（Dress 贴图挂件、Tail 粒子尾迹、LineTail 飘带拖尾），带贴图资源与自动解锁。"},
		{"id": "level", "name": "关卡 / 挑战", "desc": "数据驱动的新增本地挑战关卡：对手阵容/等级、目标分、局数、难度、奖励。"},
		{"id": "local", "name": "本地工具 / 脚本", "desc": "v5 的聊天面板/快捷短语/背景/HUD/音乐/离线目标分/自定义 GDScript（保留为本地功能工具）。"},
	]


func _acc_kind_defs() -> Array:
	return [
		{"id": "dress", "name": "贴图挂件 / 头饰 / 光环（Dress）", "game_type": 0,
			"desc": "新增一个跟随球员的贴图饰品：头饰、光环、眼饰、徽章等。支持单图或横向/纵向帧动画图集；也可用程序化样式或附加自己的 PNG/JPG/WEBP 贴图。",
			"usage": "安装后重启游戏 → 游戏内「配饰/装扮」界面选择球员，在列表末尾找到本饰品并勾选装备。BMM 的解锁脚本会在加载时自动把本饰品加入已解锁列表；停用/卸载会尝试从已解锁与保存的配饰中移除本饰品。只在本机生效；联机时需对方也安装同款（或由游戏同步配饰列表）才可见。",
			"params": [
				_lpf("style", "程序化贴图样式（未附加图片时使用）", "choice", "halo", "有自定义贴图时不使用", null, null, [
					{"value": "halo", "text": "霓虹光环（椭圆环）"}, {"value": "star", "text": "星芒"}, {"value": "heart", "text": "爱心"}, {"value": "emblem", "text": "菱形徽章"}]),
				_lpf("color", "颜色 / 自定义贴图着色", "color", "#56e8ff", "自定义图片也会乘此颜色；保留原色请填 #ffffff", null, null),
				_lpf("need_player_color", "使用球员主色染色", "bool", false, "开启后贴图随该球员主色变化", null, null),
				_lpf("base_size", "整体缩放（256px 贴图基准）", "float", 0.45, "内置眼饰约0.1、帽子约0.2；光环/大挂件可0.35–0.8", 0.02, 5.0),
				_lpf("offset_x", "跟随位置 X 偏移", "float", 0.0, "相对球员锚点的像素偏移", -1000.0, 1000.0),
				_lpf("offset_y", "跟随位置 Y 偏移", "float", 0.0, "正值向下；一般保持0，用贴图偏移定位", -1000.0, 1000.0),
				_lpf("sprite_offset_x", "贴图中心 X 偏移", "float", 0.0, "正向右；左右翻转可用 flip_h", -1000.0, 1000.0),
				_lpf("sprite_offset_y", "贴图中心 Y 偏移", "float", -130.0, "负值向上；-130 约在头顶上方", -1000.0, 1000.0),
				_lpf("flip_h", "随移动方向水平翻转", "bool", true, "向左移动时自动镜像", null, null),
				_lpf("z_index", "图层 z_index", "int", 2, "越大越靠前；-5..20", -20, 50),
				_lpf("h_frames", "帧动画：横向帧数", "int", 1, "自定义图集横向分帧；1=不切帧", 1, 64),
				_lpf("v_frames", "帧动画：纵向帧数", "int", 1, "自定义图集纵向分帧；1=不切帧", 1, 64),
				_lpf("fps", "帧动画 FPS", "int", 5, "h_frames*v_frames>1 时循环播放", 1, 60),
				_lpf("alpha", "基础透明度", "float", 1.0, "0.05–1", 0.05, 1.0),
			]},
		{"id": "tail", "name": "粒子尾迹 / 拖尾特效（Tail）", "game_mode": 2, "game_type": 2,
			"desc": "新增一个 GPUParticles2D 粒子尾迹饰品：移动/跳跃/扣球时在球员身后散落星屑、光尘、爱心、气泡等。",
			"usage": "安装后重启游戏 → 配饰/装扮界面装备到球员。粒子由游戏内置 AccessoryTail 运行：可设置数量、寿命、散布范围、缩放、角度与是否只在移动时发射。适合做星屑披风、霓虹拖尾、爱心尾迹。只在本机可见；联机需对方也有同 mod。",
			"params": [
				_lpf("style", "程序化粒子形状（未附加图片时使用）", "choice", "star", "有自定义贴图时不使用", null, null, [
					{"value": "glow", "text": "柔光光点"}, {"value": "star", "text": "星屑"}, {"value": "heart", "text": "爱心"}, {"value": "bubble", "text": "气泡"}]),
				_lpf("color", "粒子着色", "color", "#7df9ff", "#ffffff 保留贴图原色；程序化白图由此色染色", null, null),
				_lpf("base_size", "整体缩放", "float", 1.0, "粒子纹理约64px基准；0.4–2.0", 0.05, 8.0),
				_lpf("amount", "粒子数量", "int", 24, "1–128；越多越吃性能", 1, 128),
				_lpf("life_time", "粒子寿命（秒）", "float", 0.7, "0.05–10", 0.05, 10.0),
				_lpf("x_range", "横向发射范围", "int", 24, "像素；0–500", 0, 500),
				_lpf("y_range", "纵向发射范围", "int", 24, "像素；0–500", 0, 500),
				_lpf("scale_min", "最小粒子缩放", "float", 0.8, "0.05–5", 0.05, 5.0),
				_lpf("scale_max", "最大粒子缩放", "float", 1.4, "0.05–5，且 ≥ scale_min", 0.05, 5.0),
				_lpf("angle_min", "最小发射角度（度）", "float", 0.0, "-180–180", -180.0, 180.0),
				_lpf("angle_max", "最大发射角度（度）", "float", 0.0, "-180–180，且 ≥ angle_min", -180.0, 180.0),
				_lpf("emit_on_move", "只在移动时发射", "bool", true, "关闭后静止时也持续飘散", null, null),
				_lpf("offset_x", "跟随位置 X 偏移", "float", 0.0, "-1000–1000", -1000.0, 1000.0),
				_lpf("offset_y", "跟随位置 Y 偏移", "float", 0.0, "-1000–1000", -1000.0, 1000.0),
				_lpf("z_index", "图层 z_index", "int", -1, "负值在球员后方飘散", -20, 50),
			]},
		{"id": "linetail", "name": "飘带 / 光带拖尾（LineTail）", "game_type": 3,
			"desc": "新增一个 Line2D 飘带/光带拖尾饰品：跟随球员运动甩动，带长度、宽度、弯曲、重力、抖动等物理参数，可选自定义图片或程序化流光纹理。",
			"usage": "安装后重启游戏 → 配饰/装扮界面装备到球员。由游戏内置 AccessoryLineTail 运行；颜色同时作为拖尾着色。只在本机可见；联机需对方也有同 mod。",
			"params": [
				_lpf("style", "程序化纹理样式（未附加图片时使用）", "choice", "ribbon", "有自定义贴图时不使用", null, null, [
					{"value": "ribbon", "text": "柔光丝带"}, {"value": "comet", "text": "彗星流光"}, {"value": "spectrum", "text": "霓虹频谱"}]),
				_lpf("color", "拖尾颜色 / 着色", "color", "#7df9ff", "#ffffff 保留自定义贴图原色", null, null),
				_lpf("base_size", "整体缩放", "float", 0.35, "0.05–8；内置狐尾约0.4", 0.05, 8.0),
				_lpf("width", "光带宽度", "float", 30.0, "1–500", 1.0, 500.0),
				_lpf("tail_length", "拖尾长度（节点数）", "int", 10, "2–200", 2, 200),
				_lpf("segment_length", "段长", "float", 8.0, "1–100", 1.0, 100.0),
				_lpf("follow_speed", "跟随速度", "float", 30.0, "0.1–200", 0.1, 200.0),
				_lpf("curve_strength", "弯曲强度", "float", 0.5, "0–5", 0.0, 5.0),
				_lpf("gravity_effect", "重力摆动", "float", 30.0, "-500–500", -500.0, 500.0),
				_lpf("shake_offset", "摆幅", "float", 10.0, "0–100", 0.0, 100.0),
				_lpf("shake_speed", "摆动速度", "float", 5.0, "0.1–50", 0.1, 50.0),
				_lpf("default_pos_x", "尾端基准 X", "float", -50.0, "相对球员；负值偏左", -1000.0, 1000.0),
				_lpf("default_pos_y", "尾端基准 Y", "float", -70.0, "负值偏上", -1000.0, 1000.0),
				_lpf("offset_x", "跟随位置 X 偏移", "float", 0.0, "-1000–1000", -1000.0, 1000.0),
				_lpf("offset_y", "跟随位置 Y 偏移", "float", 0.0, "-1000–1000", -1000.0, 1000.0),
				_lpf("z_index", "图层 z_index", "int", 0, "负值在身后", -20, 50),
			]},
	]


func _acc_kind_def(kind: String) -> Dictionary:
	for d in _acc_kind_defs():
		if str(d.get("id", "")) == kind:
			return d
	return {}


func _level_param_defs() -> Array:
	return [
		_lpf("target_score", "单局目标分", "int", 15, "达到目标分且净胜2分赢下一局（3–99）", 3, 99),
		_lpf("total_target_score", "总胜局数（BO 制）", "int", 2, "2=三局两胜(BO3)，1=一局定胜负", 1, 9),
		_lpf("difficulty", "难度颜色标识", "choice", "1", "只影响关卡列表按钮颜色/观感", null, null, [
			{"value": "-1", "text": "红色（极高/特殊）"}, {"value": "0", "text": "白色（普通）"}, {"value": "1", "text": "橙色（挑战）"}, {"value": "2", "text": "天蓝色（进阶）"}]),
		_lpf("index", "关卡排序序号", "int", 100, "内置关卡从0开始；100 会排在内置之后（可改）", -1, 9999),
		_lpf("opponents", "对手阵容（逗号分隔）", "str", "SecondAtker:1,SubAtker:1,MainAtker:1", "每项 球员名[:等级1–5]；如 SecondAtker:3,MainAtker:4", null, null),
		_lpf("max_player_count", "对方最大上场人数", "int", 3, "1–6；对应对手数量", 1, 6),
		_lpf("accessory_reward", "通关配饰奖励（逗号分隔，可空）", "str", "", "填内置或已装 mod 的配饰内部名，例如 star_tail,crown；留空=无奖励", null, null),
	]


func _v6_default_params(fields: Array) -> Dictionary:
	var out: Dictionary = {}
	for f in fields:
		if f is Dictionary:
			out[str(f.get("key", ""))] = f.get("default")
	return out


func _v6_normalize_params(p: Dictionary, fields: Array) -> void:
	var cur: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var out: Dictionary = {}
	for f in fields:
		if f is Dictionary:
			var k := str(f.get("key", ""))
			out[k] = _local_coerce_value(f, cur[k]) if cur.has(k) else f.get("default")
	p["params"] = out


func _v6_editor_title(p: Dictionary) -> String:
	var t := _bmm_type(p)
	if t == "import":
		return "导入的本地 mod："
	if t == "local":
		return "本地工具：" + str(_local_template_def(str(p.get("template", ""))).get("category", "")) + " · "
	if t == "accessory":
		return "装扮 / 饰品："
	if t == "level":
		return "关卡 / 挑战："
	return "球员："


func _normalize_accessory_project(p: Dictionary) -> void:
	p["type"] = "accessory"
	var kind := str(p.get("kind", "")).strip_edges()
	if _acc_kind_def(kind).is_empty():
		kind = "dress"
	p["kind"] = kind
	_v6_normalize_params(p, _acc_kind_def(kind).get("params", []))
	var assets: Dictionary = {}
	if p.get("assets") is Dictionary and not str(p["assets"].get("texture", "")).is_empty():
		assets["texture"] = str(p["assets"].get("texture", ""))
	if assets.is_empty():
		p.erase("assets")
	else:
		p["assets"] = assets
	p["script"] = _acc_unlock_script(p)


func _normalize_level_project(p: Dictionary) -> void:
	p["type"] = "level"
	p["kind"] = "custom_stage"
	_v6_normalize_params(p, _level_param_defs())
	p["assets"] = {}
	p["script"] = _level_aux_script(p)


func _new_accessory_project(kind: String = "dress") -> void:
	var def := _acc_kind_def(kind)
	if def.is_empty():
		def = _acc_kind_def("dress")
	var pid := "MyAccessory"
	var names := {"dress": "MyHaloCharm", "tail": "MyStarTrail", "linetail": "MyRibbonTail"}
	pid = str(names.get(str(def.get("id", "dress")), pid))
	if DirAccess.dir_exists_absolute(PROJECTS.path_join(pid)):
		var n := 2
		while DirAccess.dir_exists_absolute(PROJECTS.path_join(pid + str(n))):
			n += 1
		pid = pid + str(n)
	var p: Dictionary = {
		"type": "accessory", "kind": str(def.get("id", "dress")), "mod_id": pid,
		"display_name": "我的光环挂件" if kind == "dress" else ("我的星屑尾迹" if kind == "tail" else "我的飘带拖尾"),
		"author": "CPY", "version": "1.0.0", "description": str(def.get("desc", "本地装扮饰品")),
		"params": _v6_default_params(def.get("params", [])), "assets": {}, "script": "", "cover": "", "readme": "",
		"uploaded_repo": "", "installed": false, "exported": false,
	}
	_project = p
	_project_dir = pid
	DirAccess.make_dir_recursive_absolute(PROJECTS.path_join(pid))
	_normalize_accessory_project(_project)
	_save_project()
	_show_editor()


func _new_level_project() -> void:
	var pid := "MyCustomStage"
	if DirAccess.dir_exists_absolute(PROJECTS.path_join(pid)):
		var n := 2
		while DirAccess.dir_exists_absolute(PROJECTS.path_join(pid + str(n))):
			n += 1
		pid = pid + str(n)
	var p: Dictionary = {
		"type": "level", "kind": "custom_stage", "mod_id": pid, "display_name": "我的挑战关卡",
		"author": "CPY", "version": "1.0.0", "description": "数据驱动的新增本地挑战关卡（对手阵容/等级、目标分、局数、难度）",
		"params": _v6_default_params(_level_param_defs()), "assets": {}, "script": "", "cover": "", "readme": "",
		"uploaded_repo": "", "installed": false, "exported": false,
	}
	_project = p
	_project_dir = pid
	DirAccess.make_dir_recursive_absolute(PROJECTS.path_join(pid))
	_normalize_level_project(_project)
	_save_project()
	_show_editor()


# ---------------- 装扮：解锁脚本、纹理生成、配置 ----------------

func _acc_unlock_script_legacy(p: Dictionary) -> String:
	var name := str(p.get("mod_id", "MyAccessory"))
	return "extends Node\n## Generated by BetterModMaker v6.0.0 - accessory auto unlock.\nconst ACC_NAME := \"" + _gd_escape(name) + "\"\nvar _booted := false\n\nfunc apply(_mod_root: String) -> void:\n    _booted = true\n    call_deferred(\"_unlock\")\n\nfunc _unlock() -> void:\n    if not _booted:\n        return\n    if not UnlockedAccessory.is_unlocked(ACC_NAME):\n        UnlockedAccessory.unlock_accessory(ACC_NAME)\n\nfunc reset() -> void:\n    _booted = false\n\nfunc uninstall(_mod_root: String) -> void:\n    _booted = false\n    var changed := false\n    for pname in AccessoryConfig.saving.keys():\n        var arr = AccessoryConfig.saving[pname]\n        if arr is Array and arr.has(ACC_NAME):\n            arr.erase(ACC_NAME)\n            AccessoryConfig.saving[pname] = arr\n            changed = true\n    if changed:\n        AccessoryConfig.save_to_file()\n    if not UnlockedAccessory.is_default_unlocked(ACC_NAME) and UnlockedAccessory.is_unlocked(ACC_NAME):\n        UnlockedAccessory.lock_accessory(ACC_NAME)\n\nfunc _exit_tree() -> void:\n    _booted = false\n"


func _acc_unlock_script(p: Dictionary) -> String:
	var name := str(p.get("mod_id", "MyAccessory"))
	var disp := str(p.get("display_name", name))
	var s := "extends Node\n## Generated by BetterModMaker v6.1.1 (0.73.x) - accessory auto unlock + Ace-key localization.\n"
	s += "const ACC_NAME := \"" + _gd_escape(name) + "\"\n"
	s += "const DISPLAY_TEXT := \"" + _gd_escape(disp) + "\"\n"
	s += "var _booted := false\nvar _trs: Array = []\n\n"
	s += "func apply(_mod_root: String) -> void:\n    _booted = true\n    _install_tr()\n    call_deferred(\"_unlock\")\n\n"
	s += "func _install_tr() -> void:\n    if not _trs.is_empty():\n        return\n    for loc in [\"en\", \"zh_CN\", \"zh_TW\", \"ja\"]:\n        var t := Translation.new()\n        t.locale = loc\n        t.add_message(\"Ace\" + ACC_NAME, DISPLAY_TEXT)\n        TranslationServer.add_translation(t)\n        _trs.append(t)\n\n"
	s += "func _remove_tr() -> void:\n    for t in _trs:\n        TranslationServer.remove_translation(t)\n    _trs.clear()\n\n"
	s += "func _unlock() -> void:\n    if not _booted:\n        return\n    if not UnlockedAccessory.is_unlocked(ACC_NAME):\n        UnlockedAccessory.unlock_accessory(ACC_NAME)\n\n"
	s += "func reset() -> void:\n    _booted = false\n    _remove_tr()\n\n"
	s += "func uninstall(_mod_root: String) -> void:\n    _booted = false\n    _remove_tr()\n    var changed := false\n    for pname in AccessoryConfig.saving.keys():\n        var arr = AccessoryConfig.saving[pname]\n        if arr is Array and arr.has(ACC_NAME):\n            arr.erase(ACC_NAME)\n            AccessoryConfig.saving[pname] = arr\n            changed = true\n    if changed:\n        AccessoryConfig.save_to_file()\n    if not UnlockedAccessory.is_default_unlocked(ACC_NAME) and UnlockedAccessory.is_unlocked(ACC_NAME):\n        UnlockedAccessory.lock_accessory(ACC_NAME)\n\n"
	s += "func _exit_tree() -> void:\n    _booted = false\n    _remove_tr()\n"
	return s


func _acc_blend_px(img: Image, x: int, y: int, col: Color) -> void:
	if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
		return
	if col.a <= 0.001:
		return
	var old := img.get_pixel(x, y)
	var oa := col.a + old.a * (1.0 - col.a)
	if oa <= 0.0001:
		return
	var r := (col.r * col.a + old.r * old.a * (1.0 - col.a)) / oa
	var g := (col.g * col.a + old.g * old.a * (1.0 - col.a)) / oa
	var b := (col.b * col.a + old.b * old.a * (1.0 - col.a)) / oa
	img.set_pixel(x, y, Color(r, g, b, oa))


func _acc_proc_image(kind: String, prm: Dictionary) -> Image:
	var style := str(prm.get("style", "halo"))
	var c := Color(str(prm.get("color", "#7df9ff")))
	if kind == "dress":
		var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var hi := c.lightened(0.45)
		for y in range(256):
			for x in range(256):
				var dx := float(x - 128)
				var dy := float(y - 128)
				var a := 0.0
				var col := c
				if style == "halo":
					var d: float = sqrt(pow(dx / 92.0, 2.0) + pow(dy / 28.0, 2.0))
					var core: float = clampf(1.0 - abs(d - 1.0) * 11.0, 0.0, 1.0)
					var glow: float = exp(-pow((d - 1.0) * 5.2, 2.0)) * 0.42
					a = clampf(core * 0.95 + glow, 0.0, 1.0)
					col = c.lerp(hi, core * 0.7)
				elif style == "heart":
					var hx := dx / 92.0
					var hy := -(dy + 8.0) / 92.0
					var f: float = pow(hx * hx + hy * hy - 1.0, 3.0) - hx * hx * hy * hy * hy
					var inside: float = clampf(-f * 7.0, 0.0, 1.0)
					var glow2: float = clampf(1.0 - sqrt(dx * dx + dy * dy) / 128.0, 0.0, 1.0) * 0.22
					a = clampf(inside + glow2, 0.0, 1.0)
					col = c.lerp(hi, maxf(0.0, 1.0 - abs(f) * 2.0) * 0.0 + inside * 0.18)
				elif style == "emblem":
					var diamond: float = abs(dx) + abs(dy)
					var core2: float = clampf((118.0 - diamond) / 3.0, 0.0, 1.0)
					var inner: float = clampf((74.0 - diamond) / 3.0, 0.0, 1.0)
					var glow3: float = clampf(1.0 - diamond / 170.0, 0.0, 1.0) * 0.30
					a = clampf(core2 * 0.9 + glow3, 0.0, 1.0)
					col = c.lerp(hi, inner)
					if diamond > 74.0 and diamond <= 92.0:
						col = c.lightened(0.18)
				else:
					var ang: float = atan2(dy, dx) - PI * 0.5
					var dist: float = sqrt(dx * dx + dy * dy)
					var r_lim: float = 42.0 + 62.0 * pow(maxf(0.0, cos(ang * 5.0)), 2.0)
					var inside2: float = clampf((r_lim - dist) / 2.2, 0.0, 1.0)
					var glow4: float = clampf(1.0 - dist / 132.0, 0.0, 1.0) * 0.28
					a = clampf(inside2 + glow4, 0.0, 1.0)
					col = c.lerp(hi, inside2 * 0.45)
					if dist < 24.0 and inside2 > 0.2:
						col = col.lerp(Color(1, 1, 1), 0.5)
				if a > 0.0:
					_acc_blend_px(img, x, y, Color(col.r, col.g, col.b, a))
		return img
	var small := 64 if kind == "tail" else 128
	var hgt := 64
	var img2 := Image.create(small, hgt, false, Image.FORMAT_RGBA8)
	img2.fill(Color(0, 0, 0, 0))
	var white := Color(1, 1, 1)
	if kind == "tail":
		for y in range(64):
			for x in range(64):
				var ddx := float(x - 32)
				var ddy := float(y - 32)
				var dd: float = sqrt(ddx * ddx + ddy * ddy)
				var aa := 0.0
				if style == "glow":
					aa = pow(clampf(1.0 - dd / 30.0, 0.0, 1.0), 2.0)
				elif style == "heart":
					var hx2 := ddx / 26.0
					var hy2 := -(ddy + 2.0) / 26.0
					var f2: float = pow(hx2 * hx2 + hy2 * hy2 - 1.0, 3.0) - hx2 * hx2 * hy2 * hy2 * hy2
					aa = clampf(-f2 * 10.0, 0.0, 1.0)
				elif style == "bubble":
					aa = clampf(1.0 - abs(dd - 22.0) / 5.0, 0.0, 1.0) * 0.9 + clampf(1.0 - dd / 30.0, 0.0, 1.0) * 0.12
				else:
					var ang2: float = atan2(ddy, ddx) - PI * 0.5
					var r_lim2: float = 11.0 + 18.0 * pow(maxf(0.0, cos(ang2 * 5.0)), 2.0)
					aa = clampf((r_lim2 - dd) / 1.6, 0.0, 1.0) + clampf(1.0 - dd / 31.0, 0.0, 1.0) * 0.20
				if aa > 0.0:
					_acc_blend_px(img2, x, y, Color(1, 1, 1, clampf(aa, 0.0, 1.0)))
		return img2
	# linetail: white ribbon texture with soft edges / wave; tinted by config.color
	for y in range(hgt):
		for x in range(small):
			var u := float(x) / float(small - 1)
			var v := float(y - 32) / 32.0
			var aa2 := 0.0
			if style == "comet":
				aa2 = exp(-pow(v / 0.32, 2.0)) * pow(sin(u * PI), 0.8)
				aa2 *= 0.55 + 0.45 * pow(u, 1.4)
			elif style == "spectrum":
				var wave: float = sin(u * TAU * 3.0) * 0.18
				aa2 = clampf(1.0 - abs(v - wave) / 0.38, 0.0, 1.0) * (0.65 + 0.35 * sin(u * PI * 6.0))
			else:
				aa2 = exp(-pow(v / 0.42, 2.0)) * (0.55 + 0.45 * sin(u * PI))
			if aa2 > 0.01:
				var br := 1.0 if style == "spectrum" else 0.92
				_acc_blend_px(img2, x, y, Color(br, br, br, clampf(aa2, 0.0, 1.0)))
	return img2


func _acc_texture_image(p: Dictionary) -> Image:
	var kind := str(p.get("kind", "dress"))
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var rel := str(p.get("assets").get("texture", "")) if p.get("assets") is Dictionary else ""
	if not rel.is_empty():
		var path := PROJECTS.path_join(_project_dir).path_join(rel)
		if FileAccess.file_exists(path):
			var img := _load_image_file(path)
			if img != null:
				img.convert(Image.FORMAT_RGBA8)
				var max_side := 512
				var w := img.get_width()
				var h := img.get_height()
				if maxi(w, h) > max_side:
					var s := float(max_side) / float(maxi(w, h))
					img.resize(maxi(1, int(w * s)), maxi(1, int(h * s)), Image.INTERPOLATE_LANCZOS)
				return img
	return _acc_proc_image(kind, prm)


func _acc_res_bytes(img: Image) -> PackedByteArray:
	if img == null:
		return PackedByteArray()
	var tex := ImageTexture.create_from_image(img)
	var tmp := ROOT.path_join("_acc_tex_%d_%d.res" % [Time.get_ticks_usec(), randi() % 99991])
	var err := ResourceSaver.save(tex, tmp)
	if err != OK:
		return PackedByteArray()
	var bytes := FileAccess.get_file_as_bytes(tmp)
	if FileAccess.file_exists(tmp):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
	return bytes


func _acc_saving_config(p: Dictionary) -> Dictionary:
	var id := str(p.get("mod_id", "MyAccessory"))
	var kind := str(p.get("kind", "dress"))
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var has_img := p.get("assets") is Dictionary and not str(p["assets"].get("texture", "")).is_empty()
	var tint_hex := str(prm.get("color", "#ffffff"))
	var cfg: Dictionary = {
		"display_name": id,
		"z_index": int(prm.get("z_index", 1)),
		"base_size": float(prm.get("base_size", 0.45)),
		"need_player_color": bool(prm.get("need_player_color", false)),
		"offset": [float(prm.get("offset_x", 0.0)), float(prm.get("offset_y", 0.0))],
		"texture_path": "user://mods/%s/Accessory/Textures/%s.res" % [id, id],
		"base_alpha": float(prm.get("alpha", 1.0)),
		"persistent": true,
		"start_game": false,
	}
	if kind == "dress":
		cfg["type"] = 0
		cfg["color"] = [1.0, 1.0, 1.0, 1.0] if not has_img else tint_hex
		cfg["sprite_offset"] = [float(prm.get("sprite_offset_x", 0.0)), float(prm.get("sprite_offset_y", -130.0))]
		cfg["flip_h"] = bool(prm.get("flip_h", true))
		cfg["need_drag"] = false
		cfg["need_x_drag"] = false
		cfg["need_y_drag"] = false
		cfg["can_breathe"] = false
		cfg["tilt_amount"] = 0.0
		cfg["skew_amount"] = 0.0
		cfg["h_frames"] = int(prm.get("h_frames", 1))
		cfg["v_frames"] = int(prm.get("v_frames", 1))
		cfg["fps"] = int(prm.get("fps", 5))
	elif kind == "tail":
		cfg["type"] = 2
		cfg["color"] = tint_hex
		cfg["amount"] = int(prm.get("amount", 24))
		cfg["life_time"] = float(prm.get("life_time", 0.7))
		cfg["x_range"] = int(prm.get("x_range", 24))
		cfg["y_range"] = int(prm.get("y_range", 24))
		cfg["scale_min"] = float(prm.get("scale_min", 0.8))
		cfg["scale_max"] = float(prm.get("scale_max", 1.4))
		cfg["angle_min"] = float(prm.get("angle_min", 0.0))
		cfg["angle_max"] = float(prm.get("angle_max", 0.0))
		cfg["emit_on_move"] = bool(prm.get("emit_on_move", true))
	else:
		cfg["type"] = 3
		cfg["color"] = tint_hex
		cfg["width"] = float(prm.get("width", 30.0))
		cfg["tail_length"] = int(prm.get("tail_length", 10))
		cfg["segment_length"] = float(prm.get("segment_length", 8.0))
		cfg["follow_speed"] = float(prm.get("follow_speed", 30.0))
		cfg["curve_strength"] = float(prm.get("curve_strength", 0.5))
		cfg["gravity_effect"] = float(prm.get("gravity_effect", 30.0))
		cfg["shake_offset"] = float(prm.get("shake_offset", 10.0))
		cfg["shake_speed"] = float(prm.get("shake_speed", 5.0))
		cfg["default_pos"] = [float(prm.get("default_pos_x", -50.0)), float(prm.get("default_pos_y", -70.0))]
		cfg["need_drag"] = false
		cfg["can_breathe"] = false
		cfg["tilt_amount"] = 0.0
		cfg["skew_amount"] = 0.0
	return cfg


func _build_accessory_files(p: Dictionary) -> Dictionary:
	var id := str(p.get("mod_id", "")).strip_edges()
	if id.is_empty():
		return {}
	var pdir := PROJECTS.path_join(_project_dir)
	var cover_path := pdir.path_join("cover.png")
	if not FileAccess.file_exists(cover_path):
		return {}
	var img := _acc_texture_image(p)
	if img == null:
		return {}
	var res_bytes := _acc_res_bytes(img)
	if res_bytes.is_empty():
		return {}
	var script := _acc_unlock_script(p)
	var cfg: Dictionary = {"mod_name": id, "display_name": str(p.get("display_name", id)), "version": str(p.get("version", "1.0.0")), "author": str(p.get("author", "CPY")), "description": str(p.get("description", "")), "aux_script": id + ".gd"}
	var out: Dictionary = {}
	out["config.json"] = JSON.stringify(cfg, "\t").to_utf8_buffer()
	out["cover.png"] = FileAccess.get_file_as_bytes(cover_path)
	out["README.md"] = _build_readme(p).to_utf8_buffer()
	out["CHANGELOG.md"] = _build_changelog(p).to_utf8_buffer()
	out[id + ".gd"] = script.to_utf8_buffer()
	out["Accessory/Configs/%s.saving" % id] = JSON.stringify(_acc_saving_config(p), "\t").to_utf8_buffer()
	out["Accessory/Textures/%s.res" % id] = res_bytes
	return out


# ---------------- 关卡：BaseLevel JSON ----------------

func _level_opponents(p: Dictionary) -> Array:
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var out: Array = []
	for raw in str(prm.get("opponents", "")).split(",", false):
		var tok := str(raw).strip_edges()
		if tok.is_empty():
			continue
		var parts := tok.split(":", false)
		var pname := str(parts[0]).strip_edges()
		var lv := 1
		if parts.size() > 1 and str(parts[1]).strip_edges().is_valid_int():
			lv = clampi(int(parts[1]), 1, 20)
		var d: Dictionary = {"player_name": pname, "index": out.size() + 1}
		if lv > 1:
			for k in ["size_level", "defend_level", "jump_level", "speed_level", "force_level", "reaction_level", "atk_range_level", "dig_level", "dash_level"]:
				d[k] = lv
		out.append(d)
	return out


func _level_json_dict(p: Dictionary) -> Dictionary:
	var id := str(p.get("mod_id", "MyCustomStage"))
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var out: Dictionary = {
		"name": id,
		"index": int(prm.get("index", 100)),
		"max_player_count": int(prm.get("max_player_count", 3)),
		"singal_target_score": int(prm.get("target_score", 15)),
		"total_target_score": int(prm.get("total_target_score", 2)),
		"difficulty": int(prm.get("difficulty", "1")),
		"team": _level_opponents(p),
	}
	var rewards: Array = []
	for rr in str(prm.get("accessory_reward", "")).split(",", false):
		var rn := str(rr).strip_edges()
		if not rn.is_empty() and not rewards.has(rn):
			rewards.append(rn)
	if not rewards.is_empty():
		out["accessory_reward"] = rewards
	return out


func _level_aux_script(p: Dictionary) -> String:
	var id := str(p.get("mod_id", "MyCustomStage"))
	var disp := str(p.get("display_name", id))
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var target := int(prm.get("target_score", 15))
	var s := "extends Node\n## Generated by BetterModMaker v6.1.1 (0.73.x) - level localization + MatchSettings sync.\n"
	s += "const LEVEL_ID := \"" + _gd_escape(id) + "\"\n"
	s += "const DISPLAY_TEXT := \"" + _gd_escape(disp) + "\"\n"
	s += "const LEVEL_TARGET := " + str(target) + "\n"
	s += "var _booted := false\nvar _trs: Array = []\nvar _applied := false\nvar _orig_regular := -1\nvar _orig_final := -1\n\n"
	s += "func apply(_mod_root: String) -> void:\n    _booted = true\n    _install_tr()\n    if Game.has_signal(\"on_start_game\") and not Game.on_start_game.is_connected(_on_start_game):\n        Game.on_start_game.connect(_on_start_game)\n    if Game.has_signal(\"on_back_title\") and not Game.on_back_title.is_connected(_on_back_title):\n        Game.on_back_title.connect(_on_back_title)\n    call_deferred(\"_sync_for_level\")\n\n"
	s += "func _install_tr() -> void:\n    if not _trs.is_empty():\n        return\n    for loc in [\"en\", \"zh_CN\", \"zh_TW\", \"ja\"]:\n        var t := Translation.new()\n        t.locale = loc\n        t.add_message(\"LevelName_\" + LEVEL_ID, DISPLAY_TEXT)\n        TranslationServer.add_translation(t)\n        _trs.append(t)\n\n"
	s += "func _remove_tr() -> void:\n    for t in _trs:\n        TranslationServer.remove_translation(t)\n    _trs.clear()\n\n"
	s += "func _on_start_game() -> void:\n    _sync_for_level.call_deferred()\n\nfunc _on_back_title() -> void:\n    _restore_settings()\n\n"
	s += "func _sync_for_level() -> void:\n    if not _booted or not (\"match_settings\" in Game) or Game.match_settings == null:\n        return\n    var cur = LevelManager.cur_level\n    var is_ours: bool = cur != null and str(cur.resource_name) == LEVEL_ID\n    if is_ours and not Game.is_in_room and not Game.is_online:\n        if not _applied:\n            _orig_regular = int(Game.match_settings.regular_set_score)\n            _orig_final = int(Game.match_settings.final_set_score)\n            _applied = true\n        if int(Game.match_settings.regular_set_score) != LEVEL_TARGET or int(Game.match_settings.final_set_score) != LEVEL_TARGET:\n            Game.request_match_settings({\"regular_set_score\": LEVEL_TARGET, \"final_set_score\": LEVEL_TARGET})\n    else:\n        _restore_settings()\n\n"
	s += "func _restore_settings() -> void:\n    if _applied and (\"match_settings\" in Game) and Game.match_settings != null and not Game.is_in_room and not Game.is_online:\n        var patch: Dictionary = {}\n        if int(Game.match_settings.regular_set_score) == LEVEL_TARGET and _orig_regular >= 0:\n            patch[\"regular_set_score\"] = _orig_regular\n        if int(Game.match_settings.final_set_score) == LEVEL_TARGET and _orig_final >= 0:\n            patch[\"final_set_score\"] = _orig_final\n        if not patch.is_empty():\n            Game.request_match_settings(patch)\n    _applied = false\n    _orig_regular = -1\n    _orig_final = -1\n\n"
	s += "func reset() -> void:\n    _booted = false\n    if Game.has_signal(\"on_start_game\") and Game.on_start_game.is_connected(_on_start_game):\n        Game.on_start_game.disconnect(_on_start_game)\n    if Game.has_signal(\"on_back_title\") and Game.on_back_title.is_connected(_on_back_title):\n        Game.on_back_title.disconnect(_on_back_title)\n    _restore_settings()\n    _remove_tr()\n\n"
	s += "func uninstall(_mod_root: String) -> void:\n    reset()\n\nfunc _exit_tree() -> void:\n    reset()\n"
	return s


func _build_level_files(p: Dictionary) -> Dictionary:
	var id := str(p.get("mod_id", "")).strip_edges()
	if id.is_empty():
		return {}
	var pdir := PROJECTS.path_join(_project_dir)
	var cover_path := pdir.path_join("cover.png")
	if not FileAccess.file_exists(cover_path):
		return {}
	var cfg: Dictionary = {"mod_name": id, "display_name": str(p.get("display_name", id)), "version": str(p.get("version", "1.0.0")), "author": str(p.get("author", "CPY")), "description": str(p.get("description", "")), "aux_script": id + ".gd"}
	var out: Dictionary = {}
	out["config.json"] = JSON.stringify(cfg, "\t").to_utf8_buffer()
	out["cover.png"] = FileAccess.get_file_as_bytes(cover_path)
	out["README.md"] = _build_readme(p).to_utf8_buffer()
	out["CHANGELOG.md"] = _build_changelog(p).to_utf8_buffer()
	out["Level/Levels/%s.json" % id] = JSON.stringify(_level_json_dict(p), "\t").to_utf8_buffer()
	out[id + ".gd"] = _level_aux_script(p).to_utf8_buffer()
	return out


func _acc_readme(p: Dictionary) -> String:
	var def := _acc_kind_def(str(p.get("kind", "dress")))
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var t := "# %s\n\n%s\n\n" % [str(p.get("display_name", p.get("mod_id", ""))), str(p.get("description", ""))]
	t += "作者：%s  \n版本：%s  \n类型：装扮/饰品 · %s  \n\n" % [str(p.get("author", "CPY")), str(p.get("version", "1.0.0")), str(def.get("name", ""))]
	t += "本 mod 由 **BetterModMaker v6.1.1（适配 0.73.x）**生成（AccessoryConfig 资源 + 贴图 + 自动解锁 + Ace 键本地化脚本）。\n\n## 怎么用\n\n" + str(def.get("usage", "")) + "\n\n"
	t += "## 文件与原理\n\n- `Accessory/Configs/%s.saving`：AccessoryConfig JSON；`type=%d`，由游戏内置 `AccessoryConfig` 从 mod 目录加载。\n" % [str(p.get("mod_id", "")), int(def.get("game_type", 0))]
	t += "- `Accessory/Textures/%s.res`：由工坊把图片/程序化图案转成的 Godot ImageTexture 资源——游戏 `Accessory` 只接受 `load()` 可读的资源，直接放 PNG 在运行时不可 `load()`，所以必须转换。\n" % str(p.get("mod_id", ""))
	t += "- `%s.gd`：`apply` 时注册 `Ace<内部名>` 的 en/zh_CN/zh_TW/ja 翻译（0.73 `OneAccessoryButton` 用 `tr(\"Ace\"+display_name)` 显示标签；配置的 `display_name` 用内部 ID 作键，界面显示本 mod 的显示名）并把饰品加入已解锁列表；`uninstall` 移除翻译、尝试从已解锁与已保存配饰中移除，不改游戏本体文件。\n" % str(p.get("mod_id", ""))
	t += "- 可调颜色=%s、缩放=%.2f、偏移=(%.1f, %.1f)。自定义贴图请随 mod 使用，并确认有权使用该美术资源。\n\n" % [str(prm.get("color", "")), float(prm.get("base_size", 1.0)), float(prm.get("offset_x", 0.0)), float(prm.get("offset_y", 0.0))]
	t += "## 边界\n\n- 仅客户端本地外观/粒子表现，不改球员碰撞/判定/数值；联机时其他玩家是否可见取决于其是否也安装本 mod 或游戏同步。\n- 不替换原版角色/球的基础骨骼或整套动画贴图；那是更深层的皮肤替换，当前版本未列为稳定模板。\n"
	return t


func _level_readme(p: Dictionary) -> String:
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	var t := "# %s\n\n%s\n\n" % [str(p.get("display_name", p.get("mod_id", ""))), str(p.get("description", ""))]
	t += "作者：%s  \n版本：%s  \n类型：关卡/挑战（数据驱动 BaseLevel 资源）  \n\n" % [str(p.get("author", "CPY")), str(p.get("version", "1.0.0"))]
	t += "本 mod 由 **BetterModMaker v6.1.1（适配 0.73.x）**生成。\n\n## 怎么用\n\n1. 安装到本机后重启游戏（或回标题重载 Mod）。\n2. 进入闯关模式关卡列表，在内置关卡之后找到本关卡（排序序号 %s）；0.73 的关卡名通过 `LevelName_<内部ID>` 翻译显示为「%s」。\n3. 目标分 %s、总胜局 %s（BO%d）、对手阵容：`%s`。\n\n" % [str(prm.get("index", 100)), str(p.get("display_name", "")), str(prm.get("target_score", 15)), str(prm.get("total_target_score", 2)), 2 * int(prm.get("total_target_score", 2)) - 1, str(prm.get("opponents", ""))]
	t += "## 原理与边界\n\n- `Level/Levels/%s.json` 被游戏 `BaseLevel.get_all_levels()` 从 mod 目录扫描并转为 BaseLevel；使用游戏现有地图场景/规则，可自定义对手、等级、目标分、胜局数、难度颜色、通关配饰奖励。\n- `%s.gd`（`aux_script`）：0.73 起 `BaseLevel` 用 `LevelName_<resource_name>` 翻译键显示关卡名；脚本注册 en/zh_CN/zh_TW/ja 翻译。0.73 新增 `Game.match_settings` 会在每局得分后按 `regular_set_score/final_set_score` 重写地图目标分；脚本只在本机离线启动本关卡时临时把这两种目标分同步为关卡目标分（保留用户其它比赛设置），离开/停用时恢复原值；不修改联机房间/服务器设置。\n- 仅在本地离线关卡列表/对局生效；不是新的地图几何/美术场景，也不包含自定义关卡脚本/剧情事件（后续路线）；联机房间不保证加载本地关卡。\n" % [str(p.get("mod_id", "")), str(p.get("mod_id", ""))]
	return t


func _build_readme_branch(p: Dictionary) -> String:
	if _bmm_type(p) == "accessory":
		return _acc_readme(p)
	if _bmm_type(p) == "level":
		return _level_readme(p)
	if _bmm_type(p) == "local":
		return _local_readme(p)
	return ""



func _v6_build_common_fields(body: VBoxContainer, type_text: String) -> void:
	_make_row_label(body, "基础信息（%s）" % type_text)
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 10)
	g.add_theme_constant_override("v_separation", 6)
	body.add_child(g)
	for item in [
		["mod_id", "内部 ID（英文/数字/下划线，文件名/饰品名/关卡名）", str(_project.get("mod_id", ""))],
		["display_name", "显示名", str(_project.get("display_name", ""))],
		["author", "作者", str(_project.get("author", "CPY"))],
		["version", "版本（如 1.0.0）", str(_project.get("version", "1.0.0"))],
		["description", "简介", str(_project.get("description", ""))],
	]:
		_editor_field(g, item[0], item[1], item[2])
	var rh := HBoxContainer.new()
	rh.add_theme_constant_override("separation", 8)
	body.add_child(rh)
	rh.add_child(_label("README（市场详情页会显示，支持 Markdown；不写则按类型自动生成）", 16, Color(0.6, 0.9, 1.0)))
	var rsp := Control.new()
	rsp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rh.add_child(rsp)
	rh.add_child(_btn("恢复默认模板", _reset_readme_clicked, 120, 32, 13))
	_readme_edit = TextEdit.new()
	_readme_edit.custom_minimum_size = Vector2(0, 110)
	_readme_edit.add_theme_font_size_override("font_size", 14)
	_readme_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	var cur_readme := str(_project.get("readme", ""))
	_readme_edit.text = cur_readme if not cur_readme.strip_edges().is_empty() else _build_readme(_project)
	_readme_dirty = false
	_readme_edit.text_changed.connect(_on_readme_text_changed)
	body.add_child(_readme_edit)


func _v6_build_param_form(body: VBoxContainer, fields: Array, values: Dictionary) -> void:
	_local_param_edits.clear()
	if fields.is_empty():
		return
	var pg := GridContainer.new()
	pg.columns = 3
	pg.add_theme_constant_override("h_separation", 12)
	pg.add_theme_constant_override("v_separation", 6)
	body.add_child(pg)
	for f in fields:
		if not (f is Dictionary):
			continue
		var k := str(f.get("key", ""))
		var kind := str(f.get("kind", "str"))
		var lab := _label(str(f.get("label", k)), 15, Color(0.86, 0.92, 1.0), true)
		lab.custom_minimum_size = Vector2(250, 0)
		lab.tooltip_text = str(f.get("hint", ""))
		pg.add_child(lab)
		var ctl: Control
		var cur_val = values.get(k, f.get("default"))
		if kind == "bool":
			var cb := CheckBox.new()
			cb.focus_mode = Control.FOCUS_NONE
			cb.button_pressed = bool(cur_val)
			cb.text = "开启"
			cb.add_theme_font_size_override("font_size", 15)
			ctl = cb
		elif kind == "choice":
			var ob := OptionButton.new()
			ob.focus_mode = Control.FOCUS_NONE
			ob.custom_minimum_size = Vector2(260, 34)
			ob.add_theme_font_size_override("font_size", 15)
			var opts: Array = f.get("options", [])
			var sel := 0
			for oi in range(opts.size()):
				var od: Dictionary = opts[oi] if opts[oi] is Dictionary else {"value": str(opts[oi]), "text": str(opts[oi])}
				ob.add_item(str(od.get("text", od.get("value", ""))), oi)
				if str(od.get("value", "")) == str(cur_val):
					sel = oi
			ob.selected = sel
			ctl = ob
		else:
			var le := _line(str(cur_val))
			le.tooltip_text = str(f.get("hint", ""))
			le.custom_minimum_size = Vector2(250, 36)
			ctl = le
		ctl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pg.add_child(ctl)
		var hint := _label(str(f.get("hint", "")), 12, Color(0.62, 0.72, 0.84), true)
		hint.custom_minimum_size = Vector2(300, 0)
		pg.add_child(hint)
		_local_param_edits[k] = {"field": f, "control": ctl, "kind": kind}


func _v6_collect_params() -> Dictionary:
	var prm: Dictionary = {}
	for k in _local_param_edits.keys():
		var info: Dictionary = _local_param_edits[k]
		var f: Dictionary = info.get("field", {})
		var ctl = info.get("control")
		if not is_instance_valid(ctl):
			continue
		var kind := str(info.get("kind", "str"))
		var raw
		if kind == "bool":
			raw = bool(ctl.button_pressed)
		elif kind == "choice":
			var opts: Array = f.get("options", [])
			var idx: int = ctl.selected
			if idx >= 0 and idx < opts.size():
				var od: Dictionary = opts[idx] if opts[idx] is Dictionary else {"value": str(opts[idx])}
				raw = str(od.get("value", ""))
			else:
				raw = str(f.get("default", ""))
		elif kind == "int":
			var si := str(ctl.text).strip_edges()
			raw = int(si) if si.is_valid_int() else si
		elif kind == "float":
			var sf := str(ctl.text).strip_edges()
			raw = float(sf) if sf.is_valid_float() else sf
		else:
			raw = str(ctl.text)
		prm[str(k)] = raw
	return prm


func _v6_collect_fields() -> void:
	_project["params"] = _v6_collect_params()
	if _bmm_type(_project) == "accessory":
		_project["script"] = _acc_unlock_script(_project)
	else:
		_project["script"] = ""
	if is_instance_valid(_readme_edit):
		if _readme_dirty:
			var rt := str(_readme_edit.text)
			_project["readme"] = rt if not rt.strip_edges().is_empty() else ""
		elif str(_project.get("readme", "")).strip_edges().is_empty():
			_project["readme"] = ""


func _v6_update_header_fields() -> void:
	for k in ["mod_id", "display_name", "author", "version", "description"]:
		if _fields.has(k) and is_instance_valid(_fields[k]):
			_project[k] = str(_fields[k].text).strip_edges()


func _acc_asset_state_text() -> String:
	var rel := ""
	if _project.get("assets") is Dictionary:
		rel = str(_project["assets"].get("texture", ""))
	if rel.is_empty():
		return "当前：未附加自定义贴图（使用程序化样式）"
	var fp := PROJECTS.path_join(_project_dir).path_join(rel)
	if not FileAccess.file_exists(fp):
		return "当前：%s（文件缺失，请重新选择或移除）" % rel
	return "当前：已附加 %s" % rel.get_file()


func _build_accessory_fields(body: VBoxContainer) -> void:
	_v6_build_common_fields(body, "装扮 / 饰品 / 特效尾迹 · AccessoryConfig")
	var kind := str(_project.get("kind", "dress"))
	var def := _acc_kind_def(kind)
	_make_row_label(body, "饰品种类（Dress 贴图挂件 / Tail 粒子尾迹 / LineTail 飘带拖尾）")
	var kr := HBoxContainer.new()
	kr.add_theme_constant_override("separation", 10)
	body.add_child(kr)
	_v6_kind_opt = OptionButton.new()
	_v6_kind_opt.focus_mode = Control.FOCUS_NONE
	_v6_kind_opt.custom_minimum_size = Vector2(430, 36)
	_v6_kind_opt.add_theme_font_size_override("font_size", 15)
	var kdefs := _acc_kind_defs()
	var kidx := 0
	for i in range(kdefs.size()):
		var kd: Dictionary = kdefs[i]
		_v6_kind_opt.add_item(str(kd.get("name", "")), i)
		if str(kd.get("id", "")) == kind:
			kidx = i
	_v6_kind_opt.selected = kidx
	_v6_kind_opt.item_selected.connect(_on_acc_kind_changed)
	kr.add_child(_v6_kind_opt)
	body.add_child(_label("作用：" + str(def.get("desc", "")), 13, Color(0.75, 0.84, 0.95), true))
	_make_row_label(body, "饰品参数（保存/校验/安装/导出/上架时按这里当前值生成）")
	_v6_build_param_form(body, def.get("params", []), _project.get("params", {}) if _project.get("params", {}) is Dictionary else {})
	_make_row_label(body, "贴图素材（可选；不附加则用上面的程序化样式生成）")
	var ar := HBoxContainer.new()
	ar.add_theme_constant_override("separation", 8)
	body.add_child(ar)
	_acc_asset_label = _label(_acc_asset_state_text(), 15, Color(0.85, 0.95, 1.0), true)
	_acc_asset_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ar.add_child(_acc_asset_label)
	ar.add_child(_btn("选择贴图…", _choose_acc_texture, 120, 36, 14))
	ar.add_child(_btn("移除贴图", _remove_acc_texture, 100, 36, 14))
	body.add_child(_label("贴图要求：PNG/JPG/WEBP，建议透明底 PNG，≤24MB；Dress 用单图或图集(h_frames/v_frames)，Tail 建议 ≤128px 小图，LineTail 建议横向长条图。工坊会缩放并把图片转换为游戏 load() 可读的 .res 纹理资源（直接放 PNG 在运行时不可 load）。自定义贴图同样会乘「颜色」参数，保留原色请把颜色设为 #ffffff。", 12, Color(0.7, 0.8, 0.9), true))
	var pv := HBoxContainer.new()
	pv.add_theme_constant_override("separation", 14)
	body.add_child(pv)
	_v6_preview_tex = TextureRect.new()
	_v6_preview_tex.custom_minimum_size = Vector2(180, 180)
	_v6_preview_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_v6_preview_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pv.add_child(_v6_preview_tex)
	var img := _acc_texture_image(_project)
	if img != null:
		_v6_preview_tex.texture = ImageTexture.create_from_image(img)
	var pv_col := VBoxContainer.new()
	pv_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pv.add_child(pv_col)
	pv_col.add_child(_label("贴图/程序化样式预览（仅展示纹理；实际大小、位置、粒子/飘带效果以游戏内为准）", 13, Color(1.0, 0.9, 0.65), true))
	pv_col.add_child(_label("生成的资源文件：Accessory/Configs/%s.saving + Accessory/Textures/%s.res + 自动解锁脚本 %s.gd（可在下方预览）。" % [str(_project.get("mod_id", "")), str(_project.get("mod_id", "")), str(_project.get("mod_id", ""))], 12, Color(0.72, 0.82, 0.92), true))
	_v6_preview_code = TextEdit.new()
	_v6_preview_code.editable = false
	_v6_preview_code.custom_minimum_size = Vector2(0, 170)
	_v6_preview_code.add_theme_font_size_override("font_size", 12)
	_v6_preview_code.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_v6_preview_code.text = "// Accessory/Configs/" + str(_project.get("mod_id", "")) + ".saving\n" + JSON.stringify(_acc_saving_config(_project), "\t") + "\n\n// " + str(_project.get("mod_id", "")) + ".gd\n" + _acc_unlock_script(_project)
	body.add_child(_v6_preview_code)


func _build_level_fields(body: VBoxContainer) -> void:
	_v6_build_common_fields(body, "关卡 / 挑战 · 数据驱动 BaseLevel")
	body.add_child(_label("作用：新增一个出现在本机闯关关卡列表里的挑战关卡（对手阵容/等级、单局目标分、总胜局、难度颜色、通关配饰奖励）。使用游戏现有地图与规则，不改地图几何/美术，不写自定义关卡脚本。", 14, Color(0.82, 0.9, 1.0), true))
	_make_row_label(body, "关卡参数（保存/校验/安装/导出/上架时按这里当前值生成）")
	_v6_build_param_form(body, _level_param_defs(), _project.get("params", {}) if _project.get("params", {}) is Dictionary else {})
	body.add_child(_label("对手可用原版球员名（SecondAtker/SubAtker/MainAtker）或已安装的角色 mod 内部 ID（如角色 mod 的 mod_id）；可选等级 1–5 会套用到该对手的全部等级项。配饰奖励名必须是内置或已安装配饰的内部名（例如 black_cap、angry_eyes 或自定义饰品 mod 的 mod_id）。", 12, Color(0.72, 0.82, 0.92), true))
	_v6_preview_code = TextEdit.new()
	_v6_preview_code.editable = false
	_v6_preview_code.custom_minimum_size = Vector2(0, 180)
	_v6_preview_code.add_theme_font_size_override("font_size", 12)
	_v6_preview_code.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	_v6_preview_code.text = "// Level/Levels/" + str(_project.get("mod_id", "")) + ".json\n" + JSON.stringify(_level_json_dict(_project), "\t") + "\n\n// " + str(_project.get("mod_id", "")) + ".gd（本地化 LevelName 键 + 离线 MatchSettings 目标分同步）\n" + _level_aux_script(_project)
	body.add_child(_v6_preview_code)


func _on_acc_kind_changed(idx: int) -> void:
	if _bmm_type(_project) != "accessory":
		return
	_collect_editor()
	var kdefs := _acc_kind_defs()
	if idx < 0 or idx >= kdefs.size():
		return
	var kd: Dictionary = kdefs[idx]
	var new_kind := str(kd.get("id", "dress"))
	if new_kind == str(_project.get("kind", "")):
		return
	_project["kind"] = new_kind
	_project["params"] = _v6_default_params(kd.get("params", []))
	_project["description"] = str(kd.get("desc", ""))
	if _fields.has("description") and is_instance_valid(_fields["description"]):
		_fields["description"].text = str(_project["description"])
	_normalize_accessory_project(_project)
	_save_project()
	_show_editor()
	_set_status("已切换饰品种类：%s（参数重置为该种类默认值，贴图保留）" % str(kd.get("name", new_kind)), Color(0.55, 1.0, 0.7))


func _choose_acc_texture() -> void:
	if _screen == "editor":
		_collect_editor()
	_open_dialog(FileDialog.FILE_MODE_OPEN_FILE, "选择饰品贴图（PNG/JPG/WEBP，透明底 PNG 最佳）", "*.png, *.jpg, *.jpeg, *.webp ; 图片文件（PNG/JPG/WEBP）", "acc_asset")


func _on_acc_asset_selected(path: String) -> void:
	if _bmm_type(_project) != "accessory" or _project_dir.is_empty():
		return
	var ext := path.get_extension().to_lower()
	if ext == "jpeg":
		ext = "jpg"
	if not ["png", "jpg", "webp"].has(ext):
		_set_status("饰品贴图格式不支持：只允许 PNG/JPG/WEBP", Color(1.0, 0.6, 0.5))
		return
	var probe_f := FileAccess.open(path, FileAccess.READ)
	if probe_f == null:
		_set_status("贴图读取失败：" + path, Color(1.0, 0.6, 0.5))
		return
	var pre := probe_f.get_length()
	probe_f.close()
	if pre <= 0 or pre > LOCAL_ASSET_MAX_BYTES:
		_set_status("贴图文件为空或过大（上限 %d MB）" % (LOCAL_ASSET_MAX_BYTES / 1048576), Color(1.0, 0.6, 0.5))
		return
	var img := _load_image_file(path)
	if img == null:
		_set_status("贴图无法解码：请换 PNG/JPG/WEBP", Color(1.0, 0.6, 0.5))
		return
	var data := FileAccess.get_file_as_bytes(path)
	if data.is_empty():
		_set_status("贴图读取失败", Color(1.0, 0.6, 0.5))
		return
	var pdir := PROJECTS.path_join(_project_dir)
	for e in ["png", "jpg", "webp"]:
		var oldp := pdir.path_join("assets/texture." + e)
		if FileAccess.file_exists(oldp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(oldp))
	var rel := "assets/texture." + ext
	if not _write_bytes(pdir.path_join(rel), data):
		_set_status("贴图写入项目目录失败", Color(1.0, 0.6, 0.5))
		return
	_project["assets"] = {"texture": rel}
	_save_project()
	_show_editor()
	_set_status("已附加饰品贴图：%s（%s）" % [path.get_file(), ("%dx%d" % [img.get_width(), img.get_height()])], Color(0.55, 1.0, 0.7))


func _remove_acc_texture() -> void:
	if _bmm_type(_project) != "accessory" or _project_dir.is_empty():
		return
	if _screen == "editor":
		_collect_editor()
	var pdir := PROJECTS.path_join(_project_dir)
	for e in ["png", "jpg", "webp"]:
		var oldp := pdir.path_join("assets/texture." + e)
		if FileAccess.file_exists(oldp):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(oldp))
	_project.erase("assets")
	_save_project()
	_show_editor()
	_set_status("已移除自定义贴图，改用程序化样式", Color(0.55, 1.0, 0.7))


# ---------------- 校验 ----------------

func _v6_validate_params(prm: Dictionary, fields: Array, prefix: String, errs: Array) -> void:
	for f in fields:
		if not (f is Dictionary):
			continue
		var key := str(f.get("key", ""))
		var label := prefix + str(f.get("label", key))
		var kind := str(f.get("kind", "str"))
		if not prm.has(key):
			errs.append("参数缺失：%s" % label)
			continue
		var v = prm[key]
		if kind == "int":
			if typeof(v) != TYPE_INT:
				errs.append("%s 必须是整数（当前：%s）" % [label, str(v)])
			else:
				if f.get("min") != null and int(v) < int(f.get("min")):
					errs.append("%s = %s 小于下限 %s" % [label, str(v), str(f.get("min"))])
				if f.get("max") != null and int(v) > int(f.get("max")):
					errs.append("%s = %s 超过上限 %s" % [label, str(v), str(f.get("max"))])
		elif kind == "float":
			if typeof(v) != TYPE_FLOAT and typeof(v) != TYPE_INT:
				errs.append("%s 必须是数字（当前：%s）" % [label, str(v)])
			else:
				var fv := float(v)
				if f.get("min") != null and fv < float(f.get("min")) - 0.0001:
					errs.append("%s = %s 小于下限 %s" % [label, str(v), str(f.get("min"))])
				if f.get("max") != null and fv > float(f.get("max")) + 0.0001:
					errs.append("%s = %s 超过上限 %s" % [label, str(v), str(f.get("max"))])
		elif kind == "bool":
			if not (v is bool):
				errs.append("%s 必须是 true/false" % label)
		elif kind == "color":
			if not (v is String) or not _is_hex_color(v):
				errs.append("%s 不是 #RRGGBB 颜色：%s" % [label, str(v)])
		elif kind == "choice":
			if not _local_option_values(f).has(str(v)):
				errs.append("%s 取值不合法：%s" % [label, str(v)])
		else:
			if not (v is String):
				errs.append("%s 必须是文本" % label)


func _validate_accessory_project(p: Dictionary, errs: Array) -> void:
	var kind := str(p.get("kind", ""))
	var def := _acc_kind_def(kind)
	if def.is_empty():
		errs.append("未知饰品种类：%s" % kind)
		return
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	_v6_validate_params(prm, def.get("params", []), "饰品·", errs)
	if not errs.is_empty():
		return
	if kind == "tail" and float(prm.get("scale_max", 1.0)) < float(prm.get("scale_min", 1.0)):
		errs.append("Tail：最大粒子缩放不能小于最小粒子缩放")
	if kind == "tail" and float(prm.get("angle_max", 0.0)) < float(prm.get("angle_min", 0.0)):
		errs.append("Tail：最大发射角度不能小于最小发射角度")
	var assets: Dictionary = p.get("assets", {}) if p.get("assets", {}) is Dictionary else {}
	if assets.has("texture"):
		var rel := str(assets["texture"])
		if not _local_asset_rel_safe(rel):
			errs.append("饰品贴图路径不合法：%s" % rel)
		else:
			var ext := rel.get_extension().to_lower()
			if not ["png", "jpg", "webp"].has(ext):
				errs.append("饰品贴图只允许 PNG/JPG/WEBP")
			var fp := PROJECTS.path_join(_project_dir).path_join(rel)
			if not FileAccess.file_exists(fp):
				errs.append("饰品贴图文件不存在：%s（请重新选择）" % rel)
			elif _load_image_file(fp) == null:
				errs.append("饰品贴图无法解码：%s" % rel)
			else:
				var img0 := _acc_texture_image(p)
				if img0 == null:
					errs.append("饰品贴图转换失败")
		for k in assets.keys():
			if str(k) != "texture":
				errs.append("未知饰品素材槽：%s" % str(k))
	var script := _acc_unlock_script(p)
	var comp := _compile_local_script(script)
	if not comp.is_empty():
		errs.append("自动解锁脚本编译失败：" + comp)
	var files := _build_accessory_files(p)
	if files.is_empty():
		errs.append("生成文件失败：请检查封面/ID/贴图（装扮类需要 cover.png）")


func _validate_level_project(p: Dictionary, errs: Array) -> void:
	var prm: Dictionary = p.get("params", {}) if p.get("params", {}) is Dictionary else {}
	_v6_validate_params(prm, _level_param_defs(), "关卡·", errs)
	if not errs.is_empty():
		return
	var opps := _level_opponents(p)
	if opps.is_empty() or opps.size() > 6:
		errs.append("关卡·对手阵容需要 1–6 名球员（逗号分隔，当前 %d 名）" % opps.size())
	var opp_re := RegEx.new()
	opp_re.compile("^[A-Za-z0-9_]+$")
	for o in opps:
		if opp_re.search(str(o.get("player_name", ""))) == null:
			errs.append("关卡·对手球员名不合法：%s（只能用英文/数字/下划线）" % str(o.get("player_name", "")))
	if opp_re.search(str(p.get("mod_id", ""))) == null:
		errs.append("关卡内部 ID 只能英文/数字/下划线")
	var rid := str(prm.get("accessory_reward", ""))
	for raw in rid.split(",", false):
		var rn := str(raw).strip_edges()
		if not rn.is_empty() and opp_re.search(rn) == null:
			errs.append("配饰奖励内部名不合法：%s" % rn)
	var files := _build_level_files(p)
	if files.is_empty():
		errs.append("生成关卡文件失败：请检查封面/ID（关卡类需要 cover.png）")
	else:
		var lcomp := _compile_local_script(_level_aux_script(p))
		if not lcomp.is_empty():
			errs.append("关卡辅助脚本编译失败：" + lcomp)



func _ai_new_project_accessory() -> void:
	if _ai_busy:
		return
	if not is_instance_valid(_layer):
		_open_main()
	_new_accessory_project("dress")
	_open_ai_assistant()


func _ai_new_project_level() -> void:
	if _ai_busy:
		return
	if not is_instance_valid(_layer):
		_open_main()
	_new_level_project()
	_open_ai_assistant()


func _ai_pick_accessory_project() -> void:
	_close_modal()
	_ai_new_project_accessory()


func _ai_pick_level_project() -> void:
	_close_modal()
	_ai_new_project_level()


func _ai_merge_typed_draft(current: Dictionary, proposed: Dictionary) -> Dictionary:
	var typ := _bmm_type(current)
	var d: Dictionary = current.duplicate(true)
	var ignored: Array = []
	var allowed: Array = ["display_name", "author", "version", "description", "readme", "params"]
	if typ == "accessory":
		allowed.append("kind")
	var proposed_kind := str(proposed.get("kind", "")).strip_edges() if proposed.get("kind") is String else ""
	var old_kind := str(current.get("kind", ""))
	for k in proposed.keys():
		var ks := str(k)
		if not allowed.has(ks):
			ignored.append(ks)
			continue
		var v = proposed[k]
		if ks == "params":
			if v is Dictionary:
				var target_kind := proposed_kind if not proposed_kind.is_empty() else old_kind
				var fields: Array = _level_param_defs() if typ == "level" else _acc_kind_def(target_kind).get("params", [])
				var merged: Dictionary = {}
				var cur_p: Dictionary = d.get("params", {}) if d.get("params", {}) is Dictionary else {}
				for f in fields:
					if not (f is Dictionary):
						continue
					var fk := str(f.get("key", ""))
					if v.has(fk):
						merged[fk] = v[fk]
					elif typ == "level" or target_kind == old_kind:
						if cur_p.has(fk):
							merged[fk] = cur_p[fk]
				d["params"] = merged
			else:
				ignored.append(ks)
		elif ks == "kind":
			if typ == "accessory" and v is String:
				d["kind"] = str(v).strip_edges()
			else:
				ignored.append(ks)
		elif v is Dictionary or v is Array:
			d[ks] = v.duplicate(true)
		else:
			d[ks] = v
	d["type"] = typ
	d["mod_id"] = str(current.get("mod_id", ""))
	for k in ["assets", "cover", "uploaded_repo", "installed", "exported", "exported_repo", "created_at", "updated_at"]:
		if current.has(k):
			d[k] = current[k]
	if typ == "accessory":
		_normalize_accessory_project(d)
	else:
		_normalize_level_project(d)
	var raw_errs: Array = _validate_project(d)
	var errs: Array = []
	var cover_missing := false
	for e in raw_errs:
		if str(e).contains("封面"):
			cover_missing = true
		else:
			errs.append(e)
	return {"draft": d, "errors": _dedupe_errs(errs), "cover_missing": cover_missing, "warnings": [], "ignored": ignored}


func _ai_summarize_typed_draft(current: Dictionary, draft: Dictionary) -> String:
	var lines: Array = []
	var labels := {"display_name": "显示名", "author": "作者", "version": "版本", "description": "简介"}
	for k in ["display_name", "author", "version", "description"]:
		if str(current.get(k, "")) != str(draft.get(k, "")):
			lines.append("%s：%s → %s" % [labels.get(k, k), _local_short_val(current.get(k, "")), _local_short_val(draft.get(k, ""))])
	var typ := _bmm_type(draft)
	var fields: Array = []
	if typ == "accessory":
		var old_kd := _acc_kind_def(str(current.get("kind", "")))
		var new_kd := _acc_kind_def(str(draft.get("kind", "")))
		if str(current.get("kind", "")) != str(draft.get("kind", "")):
			lines.append("饰品种类：%s → %s" % [str(old_kd.get("name", current.get("kind", ""))), str(new_kd.get("name", draft.get("kind", "")))])
		fields = new_kd.get("params", [])
	else:
		fields = _level_param_defs()
	var old_p: Dictionary = current.get("params", {}) if current.get("params", {}) is Dictionary else {}
	var new_p: Dictionary = draft.get("params", {}) if draft.get("params", {}) is Dictionary else {}
	for f in fields:
		if not (f is Dictionary):
			continue
		var k2 := str(f.get("key", ""))
		var ov = old_p.get(k2, "")
		var nv = new_p.get(k2, "")
		if str(ov) != str(nv):
			if typ == "level" or str(current.get("kind", "")) == str(draft.get("kind", "")):
				lines.append("%s：%s → %s" % [str(f.get("label", k2)), _local_short_val(ov), _local_short_val(nv)])
			else:
				lines.append("%s：%s（新种类参数）" % [str(f.get("label", k2)), _local_short_val(nv)])
	if str(current.get("readme", "")) != str(draft.get("readme", "")):
		lines.append("README：已更新" if not str(draft.get("readme", "")).strip_edges().is_empty() else "README：已清空（将用自动模板）")
	if typ == "accessory":
		lines.append("纹理：程序化样式或玩家已附加贴图（打包时生成 .res）+ 自动解锁脚本 + 0.73 Ace 键四语言条目")
	else:
		lines.append("生成资源：Level/Levels/%s.json（BaseLevel）+ %s.gd（0.73 LevelName 键四语言条目 + 离线 MatchSettings 目标分同步）" % [str(draft.get("mod_id", "")), str(draft.get("mod_id", ""))])
	if lines.is_empty():
		lines.append("（草稿与当前项目相同，没有检测到字段变化）")
	return "\n".join(lines)


func _ai_accessory_system_prompt() -> String:
	var p: Array = []
	p.append("你是《赛博排球》模组工坊 BetterModMaker v6.1.1（适配 0.73.x）的 AI 助手，当前项目是 **装扮/饰品（accessory）Mod**：制作游戏里可装备的新饰品——Dress 贴图挂件/头饰/光环、Tail 粒子尾迹、LineTail 飘带拖尾。用中文交流，直接、简洁、诚实。")
	p.append("【输出协议】只输出一个合法 JSON：{\"action\":\"ask\"或\"propose\",\"reply\":\"中文回复\",\"notes\":\"可选说明/风险\",\"project\":{...仅 propose}}。不要 markdown 围栏或额外文字。")
	p.append("【当前项目】type=accessory 固定，mod_id 固定为「" + str(_project.get("mod_id", "")) + "」不可改；kind 为 dress/tail/linetail 之一；可修改字段：display_name、author、version、description、readme、kind、params。不能改 assets/封面/mod_id/type；贴图由玩家在编辑器「选择贴图…」附加；没有封面不用生成封面。")
	p.append("- params 可以只给要改的键，工坊会合并到当前值/新种类默认值；换 kind 时请同时给出新种类的完整 params（至少给出想改的值，其余会取默认）。")
	p.append("- 未附自定义贴图时用程序化 style/color 生成真实纹理；所以即使玩家不提供图片也能做出成品。玩家有图片时提醒他附加；AI 不生成二进制图片。")
	p.append("【饰品种类与参数目录（只能使用这些键与范围）】")
	for d in _acc_kind_defs():
		p.append("■ kind=" + str(d.get("id", "")) + " ｜ " + str(d.get("name", "")) + " ｜ " + str(d.get("desc", "")))
		for f in d.get("params", []):
			var line := "  - " + str(f.get("key", "")) + "（" + str(f.get("kind", "str")) + "，默认=" + str(f.get("default", "")) + "）" + str(f.get("label", ""))
			if f.get("min") != null or f.get("max") != null:
				line += " 范围[" + str(f.get("min")) + "," + str(f.get("max")) + "]"
			if not _local_option_values(f).is_empty():
				line += " 可选=" + str(_local_option_values(f))
			if not str(f.get("hint", "")).is_empty():
				line += "；" + str(f.get("hint", ""))
			p.append(line)
	p.append("【需求→kind 选择】头饰/光环/眼饰/徽章/贴图挂件 → dress；星屑/光尘/爱心/气泡跟随粒子 → tail；飘带/光带/尾焰拖尾 → linetail。想要一个角色模型换皮/整套动作帧/球皮肤不在这里做（当前稳定类型未提供；可先做挂件/尾迹，或让玩家走后续皮肤路线）。")
	p.append("【示例】{\"action\":\"propose\",\"reply\":\"给你做一个青蓝色霓虹光环头饰，带柔和发光。\",\"project\":{\"display_name\":\"霓虹光环\",\"kind\":\"dress\",\"params\":{\"style\":\"halo\",\"color\":\"#56e8ff\",\"base_size\":0.5,\"sprite_offset_y\":-135}}}")
	p.append("又例：{\"action\":\"propose\",\"reply\":\"换成星屑拖尾，粉紫色、移动时飘散。\",\"project\":{\"kind\":\"tail\",\"params\":{\"style\":\"star\",\"color\":\"#ff9bea\",\"amount\":32,\"life_time\":0.9,\"emit_on_move\":true}}}")
	p.append("【限制】只做客户端本机可见的饰品外观/粒子；不改碰撞、判定、数值、技能；不读取文件/网络/账号，不写 GDScript，不复制其他玩家 mod；联机时其他玩家是否可见取决于对方是否也装本 mod。超出范围用 action=ask 说明并给替代。草稿会经参数校验与编译检查；失败会回喂错误，只输出修正后的完整 JSON。")
	return "\n".join(p)


func _ai_level_system_prompt() -> String:
	var p: Array = []
	p.append("你是《赛博排球》模组工坊 BetterModMaker v6.1.1（适配 0.73.x）的 AI 助手，当前项目是 **关卡/挑战（level）Mod**：用数据驱动生成一个新的本地离线挑战关卡，出现在游戏闯关关卡列表（排在内置之后）。用中文交流，直接、简洁、诚实。")
	p.append("【输出协议】只输出一个合法 JSON：{\"action\":\"ask\"或\"propose\",\"reply\":\"中文回复\",\"notes\":\"可选说明/风险\",\"project\":{...仅 propose}}。不要 markdown 围栏或额外文字。")
	p.append("【当前项目】type=level、kind=custom_stage 固定，mod_id 固定为「" + str(_project.get("mod_id", "")) + "」不可改；可修改字段：display_name、author、version、description、readme、params。不能改封面/assets/mod_id/type。没有封面不用生成封面。")
	p.append("- params 可只给要改的键，工坊合并当前值/默认值。0.73 关卡列表显示 `tr(\"LevelName_\"+resource_name)`：工坊自动生成辅助脚本把 `LevelName_<mod_id>` 在 en/zh_CN/zh_TW/ja 译为 display_name，并用内部 ID 作 resource_name；display_name 就是玩家看到的名字。")
	p.append("- 0.73 新增 `Game.match_settings`：每局得分后会按 regular/final_set_score 重写地图目标分。工坊自动生成本地关卡辅助脚本，仅在本机离线启动本关时临时同步 regular/final_set_score=关卡 target_score（保留场地/网高/球大小/后排等其它比赛设置），离开或停用恢复，不改联机/服务器设置。AI 不写脚本。")
	p.append("【关卡参数目录（只能使用这些键）】")
	for f in _level_param_defs():
		var line := "- " + str(f.get("key", "")) + "（" + str(f.get("kind", "str")) + "，默认=" + str(f.get("default", "")) + "）" + str(f.get("label", ""))
		if f.get("min") != null or f.get("max") != null:
			line += " 范围[" + str(f.get("min")) + "," + str(f.get("max")) + "]"
		if not _local_option_values(f).is_empty():
			line += " 可选=" + str(_local_option_values(f))
		if not str(f.get("hint", "")).is_empty():
			line += "；" + str(f.get("hint", ""))
		p.append(line)
	p.append("【对手说明】opponents 每项 `球员名[:等级]`，逗号分隔 1–6 人；可用原版 SecondAtker（二传）/SubAtker（副攻）/MainAtker（主攻）或已装角色 Mod 的 mod_id。等级1–5 会把该对手所有等级项设为该值；不写等级则全1。max_player_count 应 ≥ 对手数量。accessory_reward 可选，填内置或已装配饰内部名（如 black_cap、crown、star_tail），留空最安全。")
	p.append("【边界】这是数据驱动的 BaseLevel 资源（对手/等级/目标分/总胜局/难度颜色/奖励），使用游戏现有地图场景与规则；不能新建地图几何/美术/剧情/自定义 MapScript，不改联机房间/服务器规则。玩家要新地图场景/剧情脚本/新玩法代码时，action=ask 诚实说明当前关卡类型只支持数据配置，可给现有参数内的替代。")
	p.append("【示例】{\"action\":\"propose\",\"reply\":\"我给你配置一个橙色的三局两胜挑战关：每局先到 15 分且净胜 2 分，对手是 2 级二传/副攻/主攻。\",\"project\":{\"display_name\":\"橙焰试炼\",\"description\":\"15分快节奏 BO3 挑战关\",\"params\":{\"target_score\":15,\"total_target_score\":2,\"difficulty\":\"1\",\"index\":100,\"opponents\":\"SecondAtker:2,SubAtker:2,MainAtker:2\",\"max_player_count\":3,\"accessory_reward\":\"black_cap\"}}}")
	p.append("草稿经参数/JSON校验；失败会回喂错误，只输出修正后的完整 JSON。")
	return "\n".join(p)


func _ai_draft_preview_title(d: Dictionary) -> String:
	var t := _bmm_type(d)
	if t == "accessory":
		return "将生成的饰品资源 / 解锁脚本预览（应用前请过目）"
	if t == "level":
		return "将生成的关卡 JSON 预览（应用前请过目）"
	if t == "local":
		return "本地扩展脚本预览（AI 生成，应用前请过目）" if bool(d.get("advanced", false)) else "本地扩展脚本预览（由模板自动生成）"
	return "动作脚本预览（AI 生成，应用前请过目）" if bool(d.get("advanced", false)) else "动作脚本预览（由积木自动生成）"


func _ai_draft_preview_text(d: Dictionary) -> String:
	var t := _bmm_type(d)
	if t == "accessory":
		return "// Accessory/Configs/" + str(d.get("mod_id", "")) + ".saving\n" + JSON.stringify(_acc_saving_config(d), "\t") + "\n\n// " + str(d.get("mod_id", "")) + ".gd\n" + _acc_unlock_script(d)
	if t == "level":
		return "// Level/Levels/" + str(d.get("mod_id", "")) + ".json\n" + JSON.stringify(_level_json_dict(d), "\t") + "\n\n// " + str(d.get("mod_id", "")) + ".gd\n" + _level_aux_script(d)
	return str(d.get("script", ""))
