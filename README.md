# 模组工坊（BetterModMaker）v6.1.1（适配 0.73.x：0.73.0–0.73.2）

《赛博排球》游戏内的**类型化本地 Mod 工坊**：从游戏实际资源加载器出发，按 Mod 类型制作——球员/角色、**装扮/饰品（新增饰品/粒子尾迹/飘带）**、**关卡/挑战（新增可玩关卡）**、本地工具/脚本。全部**纯本机、单机、无需服务器**；内接 BYOK AI，按当前类型的 API/资源规范生成草稿，校验、预览后由你确认应用。

- 入口：**设置 → Mod → 「模组工坊（BetterModMaker）」**
- 作者：CPY
- 版本：**6.1.1**（2026-12-31）
- 适配：**赛博排球 0.73.x（0.73.0–0.73.2）**，不做 0.72 及更早兼容；0.73.0 在真实 Steam 实测（v6.1.0 历史），**0.73.2 本轮用官方 Godot 4.6 运行 `cybervolley0732_pc` 隔离副本实测**；0.73.1 仅静态/随 0.73.2 回归覆盖，未单独跑 0.73.1 运行时。
- 只做本机单机可用的 Mod；不做服务器端/联机同步 Mod。

> v6.0 方向修正：不再把已有 mod 换个皮当新类型。v5 的 7 个模板保留为“本地工具/脚本”类但不再是主卖点；主能力改为真正新增游戏对象的**装扮/饰品**与**关卡/挑战**。4.x 球员功能与旧项目保留兼容。

---

## 零、v6.1.1：0.73.1/0.73.2 兼容回归（当前版本，patch）

> 触发：GitHub 最新 APK v0.73.2（2026-12-28），本机 Steam 仍 0.73.1。核对 `release_0.73.2_recon.md`、`cybervolley0732` 与 `cybervolley0732_pc`，按用户要求只读原始恢复源；测试用自建隔离副本 `cybervolley-collection/_bmm0732_proj` → `_bmm0732_run/_bmm0732_main/{Roaming,Local,Home}`，不碰真实 C 盘 appdata/其它 mod。旧 6.1.0 源+zip 备份 `mods/_archive/BetterModMaker_6.1.0_pre_0.73.2_20261231/`（12 文件；源 SHA-256 `9124981b…2d3417` 与 mirror 原版一致，zip SHA-256 `ebe511cb…5e3334b4`）。

### 0.1 0.73.2 变化核对结论（无新 API 硬依赖）

- **装饰透明度**：0.73.2 `PlayerManager.SelfAccessoryAlpha`/`OtherAccessoryAlpha` + `get_accessory_alpha_for(player)`；`AccessoryNode.refresh_alpha()` 只写节点 `modulate.a = _hit_alpha_factor × 官方透明度`。BMM 生成物只产出 `AccessoryConfig`（含可调 `base_alpha`、`color`）、`.res` 贴图与解锁/Ace 键脚本，**不引用、不写入** `AccessoryAlpha`/`SelfAccessoryAlpha`/`OtherAccessoryAlpha`/`accessory_node.modulate`；生成饰品的 `base_alpha`/颜色只落在 `Accessory` 内部 `sprite.modulate.a`/`self_modulate`，位于官方 `AccessoryNode` 透明度乘数之下，因此二者是相乘共存而不是互相覆盖。实测见 0.2。
- **弹反规则**：0.73.2 `PARRY_MIN_BALL_SPEED 1500→2000`、`is_parry_ball()`/`is_parry_forbidden()`、`Team.is_in_no_parry_zone()`、`MatchSettings.no_parry_zone_percent`（默认 0，-100..100）。BMM 是 Mod 生成器而非战斗/弹反逻辑，全文件没有被删除/改名的旧弹反符号硬引用；**生成物中的关卡/目标分只通过 `Game.request_match_settings` 写 `regular_set_score`/`final_set_score` 两个键**，不会重放旧 `DEFAULTS`、不会把新字段清掉。因此用户在进入前设置的 `no_parry_zone_percent`（含 ±20）及其它 0.73.2 新设置按原值保留；`match_settings.replace()` 用 `parse_patch` 局部合并，未知/未提交键不变。目标分模板只在离线允许场景修改目标分，恢复时也只回写 regular/final，不碰 no_parry。实测见 0.2。
- **其它**：`Game/Game.gd` 0.73.2 仅版本号；`ModLoader`、`AccessoryConfig`、`UnlockedAccessory`、内置 Accessory 脚本、`LevelManager`、`action_node.gd`（相对 0.73.1 同哈希）、`player_atk_add_force` 事件签名、`BaseLevel` 均未改；BMM 的 `PlayerConfig.description`、Ace/LevelName 翻译、`atk_force`/`dash_jump` 等 0.73.0/0.73.1 对齐继续有效。0.73.2 测试源 `Game.version="0.73.2"`、`SelfAccessoryAlpha` 存在、默认 `no_parry=0`。

### 0.2 本轮修复与实测（D 隔离，官方 Godot 4.6-stable `--headless --fixed-fps 60`）

- **实际修复（v6.1.1）**：v6.1.0 的 `_normalize_accessory_project` / `_acc_saving_config` / `_acc_asset_state_text` 用 `p.get("assets", {}) is Dictionary` 判断，再索引 `p["assets"]`。在无自定义贴图的饰品工程里，第一次规范化会 `erase("assets")`，再进编辑器/校验/生成时缺键，0.73.2 实测重复规范化刷 **21 条 `SCRIPT ERROR: Invalid access to property or key 'assets'`**（虽然文件仍导出，但日志不干净，属真实缺陷）。v6.1.1 改为 `p.get("assets") is Dictionary` 正确缺键短路；重跑生成/安装/导出**日志 `SCRIPT ERROR`/`Parse Error`/`Invalid access` 为 0**。修复后用 `game.out` 与生成文件复验。
- **过时声明**：源码头、AI prompts（球员/本地/饰品/关卡）、生成 ActionNode 头部、Accessory 解锁脚本头、Level 辅助脚本头、生成 README 的版本/兼容声明由 `v6.1.0 / 仅 0.73.0` 更新为 **`v6.1.1 / 适配 0.73.x`**；`local_target_score` 模板的说明/描述文案改述 MatchSettings 与 no_parry 保持（模板代码在 6.1.0 已是 MatchSettings 版本）。旧工程导入/JSON 字段/项目结构/类型参数默认未改；旧 `project.json` 可被 `_normalize_project` 读取。
- **真实 0.73.2 生成**（`_bmm0732_gen.gd`）：Dress `MyHaloCharm`（参数 `alpha=0.72`、`color=#ffb347`，程序化贴图）、Tail `MyStarTrail`（自定义 PNG → `.res`）、LineTail `MyRibbonTail`、关卡 `MyCustomStage`、球员模板 `MyIce`、`MyV41Demo` 全部校验 0 错 → 安装 → 导出 zip；非法颜色/base_size 与 target_score 反例仍被拒；类型列表仍 4 类、本地模板仍 7 个。
- **饰品与透明度（0.73.2 运行时）**：3 个生成饰品 `AccessoryConfig` 全部可加载/实例化/贴图非空，`Ace` 译文分别「我的光环挂件/我的星屑尾迹/我的飘带拖尾」且 `UnlockedAccessory` 已解锁；解锁脚本加载无错。用游戏真实 `LevelManager.load_new_player` 在真实 `base_map` 上加载本地 `MainAtker`（置 `Player.State.Player`）与其他 `SubAtker`，挂 `MyHaloCharm`+`MyStarTrail` 到自己、`MyRibbonTail` 到其他：自己/其他节点初始 alpha **0.400/0.900**；只改 Other→0.3 得 **0.400/0.300**；只改 Self→0.65 得 **0.650/0.300**；自己受击压暗 `set_hit_dimmed(true)` 得 **0.130**、其他仍 0.300、饰品自身 `sprite.modulate.a` 始终 **0.720**（生成时 base_alpha 未被官方或挂件脚本覆盖）；恢复后 0.650。生成饰品 RGB `self_modulate=(1,1,1,1)`、颜色/贴图正常，用户透明度与受击压暗由官方乘在外层。**结论：可与 0.73.2 自己/其他装饰透明度及受击压暗共存，生成物不覆盖用户透明度。**
- **关卡与 no_parry / 其他比赛设置（0.73.2 运行时）**：进入前用官方 API 设 `regular_set_score=21, final_set_score=13, no_parry_zone_percent=20, court_size_factor=1.25, net_height_factor=0.9, ball_size_factor=1.2, match_count=3, serve_rotation=true, back_row_count=1, back_row_line_percent=35`。`await MyCustomStage.start()` 后：地图目标 `15`、regular/final=15/15；**no_parry=20 及其余 8 项用户设置全部保持原值**，`apply_match_settings_to_map` 无报错。第一局自己 14 分不结束，到 15 分记局 `total_score=1, score_list=[15]`，记局后目标仍 15、no_parry 仍 20；第二局让对方赢（系列 1:1，未触发通关离开），目标仍 15，regular/final=15/15，no_parry=20、场地/网高/球大小/轮转/后排等均未丢。调用关卡辅助脚本的离场恢复处理后面板 regular/final 回原值 21/13，**no_parry=20、场地1.25、网高0.9、球1.2、match_count3、轮转、后排1/线35 全部保持**。再把 `no_parry` 改为 **-20** 重新进入：目标再次同步 15/15，**-20 与其它设置保持**；记局后目标仍 15、no_parry 仍 -20；离开恢复 21/13，**-20 仍保持**；`reset` 后移除 `LevelName` 译文而 -20/其他值不动。**结论：0.73.2 的 no_parry ±20 和新设置字段不会导致生成关卡报错、丢失或被覆盖。**
- **模板/原语编译（0.73.2）**：安装后的 `MyIce.gd`（7,435B，含 `func player_atk_add_force(type: Player.AtkType, force: BaseForce)`）与 `MyV41Demo.gd`（13,453B，含 `player_atk_add_force`/AI 等）`GDScript.reload()` 均 **err=0**，头部为 v6.1.1；`PlayerConfig.description` 31/114 字非空。另用 BMM `_generate_action_script()` 对 v41 工程追加 `native atk` 与 `native dash_jump` 积木（不落盘安装），生成 **13,505B** 脚本同时含 `player.atk_rpc(Player.AtkType.Normal)`、`func player_atk_add_force(...)`、`dash_jump()`，新建 `GDScript.reload()` **err=0**。`local_target_score` 模板校验 0 错，生成 2,390B，含 `Game.request_match_settings`/`Game.apply_match_settings_to_map`，编译通过。1500→2000 弹反门槛变更不触及这些模板代码（无旧阈值硬编码），无需改模板；本轮不声称验证了实际弹反手感/禁区内行为，那是游戏/战斗 mod 范围。
- **0.73.0/0.73.1 说明**：6.1.0 已在真实 Steam 0.73.0 完成饰品/关卡/模板/本地工具/AI mock 回归（见 `bettermodmaker.md` 6.1.0 节与 `_bmm0732` 不覆盖历史证据）；6.1.1 是缺陷修复+声明更新，不改 0.73.0/0.73.1 接口行为。0.73.1 无单独运行时（Steam 仍 0.73.1 但本机现已在0.73.2工程回归；0.73.1→0.73.2 相关文件已核对，静态兼容）。**未测**：Android 0.73.2 真机/触屏、真实 Steam 0.73.2（本机 Steam 仍 0.73.1，0.73.2 是官方 Godot 跑恢复源 PC 副本，非官方可执行包）、真实线上模型、真实联机/房间、完整一局手动操作与弹反体验、自定义贴图 JPG/WEBP 本轮未重测（6.1.0 仅 PNG）。

### 历史基线：v6.1.0 的 0.73.0 适配

> 用户拍板只适配 0.73.0、不做旧版兼容。旧 v6.0.0 源码/发布包备份在 `mods/_archive/BetterModMaker_6.0.0_pre_0.73_20261223/`。功能集合与默认行为保持 v6.0；以下是对齐 0.73 源码变化的必要改动。

1. **角色/物品本地化与说明**
   - `Unit/Player/player_config.gd:12` 新增 `@export_multiline var description`，0.73 `CardControl._player_description()` 优先显示它（非空），否则查 `PlayerDesc<player_name>` 翻译键。BMM 生成的 `Player/Configs/<id>.json` 现写入 `description = 项目简介`（仍由 `display_name` 显示自定义名）；实测装后角色卡配置可读到说明 114 字。道具/配饰名仍走游戏 `tr` 键。
   - 装扮：0.73 `OneAccessoryButton.display_name` 仍为 `tr("Ace"+value)`。v6.0 直接把中文显示名写进 `AccessoryConfig.display_name` 会显示成 `Ace霓虹光环`。v6.1 配置 `display_name` 改存内部 ID（`mod_id`），由生成的 `<id>.gd` 在 `apply` 时给 `Ace<id>` 注册 en/zh_CN/zh_TW/ja 四语言译文（内容=项目显示名）；`uninstall/reset` 移除。实测 0.73 运行时 `TranslationServer.translate("AceMyHaloCharm")="我的光环挂件"`，界面接到的就是该译文，不再带前缀。
   - 关卡：0.73 `BaseLevel.get_display_name()` 查 `LevelName_<resource_name>`。v6.1 关卡现在同时导出辅助脚本 `<id>.gd`（`aux_script`），`apply` 注册 `LevelName_<mod_id>` 四语言译文为项目显示名；实测 `Tr` 返回「我的挑战关卡」。游戏 `BaseLevel` 数据格式其余不变（自动从 21 个内置变 22 条并找到 `MyCustomStage`）。
2. **0.73 MatchSettings / 目标分对齐（重点）**
   - 0.73 新增 `Game.match_settings`（`Game/MatchSettings.gd`）；`Game.on_set_score_recorded()` → `apply_match_settings_to_map()` 在每局得分后按 `current_set_target_score()`（regular/final_set_score）重写 `map.singal_target_score`。v6.0 只写 `map.singal_target_score` 的关卡/规则会在下一局被默认 25 覆盖。
   - **关卡辅助脚本**：仅当 `LevelManager.cur_level.resource_name == 本关 id` 且离线（非联机、非房间）时，临时把 `regular_set_score` 与 `final_set_score` 同步为本关 `target_score`（用官方 `Game.request_match_settings`，保留场地/网高/球大小/后排等其它设置），首次启动及 `on_start_game`、`on_back_title`/`reset` 处理；离开关卡或停用恢复进入前的 regular/final 值。联机房间/在线不改设置。实测真实 0.73：`MyCustomStage`（target15）`start()` 后 `target=15, regular=15, final=15`；t1 得分 14 未结束；到 15 得分记局 `total=1, score_list=[15]`，**记局后目标仍为 15**；调用辅助脚本 `reset` 后 `regular=25`（原值）且 `LevelName` 翻译键已撤销。`final` 默认原值就是 15，恢复正常。
   - **本地工具 `local_target_score`（离线目标分规则）**：模板从直接写地图分迁移到 `Game.request_match_settings({"regular_set_score":TARGET, "final_set_score":TARGET})` + 在需要时 `Game.apply_match_settings_to_map()`；仅离线、遵守 `STAGE_ONLY`；离开允许模式/`reset` 恢复原值。实测真实 0.73 运行时：标题 Stage 规则生效 `map_target=15`，reset 回 25，重新 apply 再回 15。仍只改离线本地，不作用于房间/联机/回放。
   - 默认行为：不改游戏全局默认 MatchSettings（仍 25/15/无限等）；只有安装并启用关卡/规则时在适用离线场景生效，停用/卸载恢复。
3. **0.73 球员/AI/动作语义对齐**
   - `atk_rpc` 新增后排拦截（`player.gd:669-715` `is_back_row_attack_blocked()`）：违规后排起跳被静默 return 并播 error 音。BMM 原有 `native atk` 仍生成 `player.atk_rpc(Player.AtkType.X)`，默认遵守官方规则、不绕过；新增可选 `native atk_force`（`player.atk(type, true)`，仅单机离线明确要无视后排规则时使用，联机勿用）。`is_block` 受 `can_block_by_rule()` 门控（后排可能 false），AI 完美拦网由官方 `can_open_perfect_block_ai` 管；`dash_jump()` 是 0.73 新增 ActionNode AI 后排助跑冲刺跳方法，已作为 optional native `dash_jump` 暴露并给 AI 提示词。完美格挡 `dash` 仍只位移；AI 提示词/文档将 dig 锁从旧 0.6s 更正为 **0.15s**（`ball.gd:45`），并注明默认 Glow 成功反馈走 `defend.modulate` 2.6→淡出而不是 `perfect_outline`。
   - 已实测真实 0.73 编译：`player.atk(Player.AtkType.Normal, true)` + `dash_jump()` 自定义 ActionNode 脚本编译 0 错；v6.1 生成头部/球员脚本编译 0 错。旧 `v41_demo` 生成并安装后，`PlayerConfig.get_all_configs()` 读到 `MyV41Demo`，`description` 114 字，`load()` Action 脚本 `can_instantiate()=true`。AI mock 玩家积木+进阶脚本在 0.73 下校验/编译/应用/重置通过。
   - 未实测完整后排规则对局（真实多局触发 atk_rpc 拦截/新人机 AI 助跑战术、复杂技能 `is_block`/完美拦网连段）；静态源码+编译+加载已验证，需真机/完整对局验收。
4. **设置/菜单/接口与 0.73 其它变化检查**
   - `Scene/Setting/setting.gd` 与 0.72.10 字节相同；`GameCanvs` 设置页仍 `["音量","游戏","显示","操作","按键","音乐库","字体库","Mod"]`（实测 0.73 启动探测）。0.73 `GameCanvs` 新增比赛设置面板 / 暂停接管 / 回放处理逻辑，BMM 的 aux 脚本仍正常加载；BMM 无 `is_stop`/暂停接管依赖。`ModLoader` 仅错误文案改 `TranslationServer.translate`、接口未变；3 个 Accessory 内置脚本、`accessory_config.gd`、`accessory.gd`、`one_accessory_button.gd`、`accessory_control.gd` 与 0.72.10 字节相同；`LevelName`/`PlayerConfig.description` 是唯一需要内容改变的新接口。shortcut/quick chat 默认消息改为 `MsgQuickChat*` 键，BMM `local_quick_replies` 的用户短语为自定义文本，`tr(自定义)` 返回原文，实测装后 5 个按钮文本/消息与 reset 回游戏默认 5 个 `MsgQuickChat*` 键均正确；无硬编码旧默认中文。语音/新动作/Buff 资源/回放/皮肤整替/服务器同步仍未做，边界同下。
5. **0.73 实测清单（真实 Steam `game.exe --headless --fixed-fps 60`，D 盘隔离 appdata，无 SCRIPT/Parse ERROR）**
   - 版本探测：`game_version=0.73.0 engine=4.6-stable (official) bmm=true bmm_booted=true`。
   - `_bmm6_probe.gd` 安装/导出：Dress `MyHaloCharm`、Tail `MyStarTrail`、LineTail `MyRibbonTail`、关卡 `MyCustomStage`（现在 6 文件含 `.gd`）、`v41_demo` 球员（`MyV41Demo`）全部校验 0 错、安装并导出 zip。
   - `_bmm61_runtime.gd` 二次启动：3 饰品 `type=0/2/3, config_display=<id>, tr_label=中文显示名, tex_load=true, inst=true, has_tex=true, unlocked=true`；关卡 `display=我的挑战关卡, aux=true`，启动/记局/复位实测如上；球员配置 `description_len=114, action_load=true, can_inst=true`。
   - `_bmm5_local_probe.gd` + `_bmm5_runtime_probe.gd`：7 个本地工具/聊天/快捷/背景/HUD/BGM（合成/WAV/OGG/MP3）/目标规则/自定义脚本在 0.73 全链路通过；快捷还原为 `MsgQuickChat*` 键正确；目标规则更正为标题 `map_target=15`、reset 25、reapply 15（初跑标题 5 是早期模板未在设置变化后主动 apply map，已补 `Game.apply_match_settings_to_map()` 并复测；记录 `_bmm5_runtime_probe` 的 `orig` 打印为旧变量名 `<null>` 属探针旧字段，非功能失败）。
   - AI mock 0.73：`_bmm6_ai_probe.gd` 装扮 Dress→Tail 切换/应用、关卡生成/应用/预览含 `.gd` 全部通过（提示词 4443/2110 字符含 0.73 说明）；旧球员 `_bmm_ai_probe2.gd` 草稿校验/应用通过。
   - 限制：真实线上模型未验；Android 0.73 APK 真机/触屏布局未验（本机 Steam 已为 0.73.0，实测是真实 Steam Windows 运行时，非恢复项目/模拟器）；完整后排规则对局、所有角色 Glow/AI 拦网/助跑组合、多人联机、旧版兼容未测/不做。

---

## 〇、v6.0 类型地图与新增真实类型（历史基线，0.73 适配见上）

### 1. 本地 Mod 类型地图（0.72.10 源码依据）

| 类型 | 游戏内部可改对象/加载约定（0.72.10） | 深度 | v6.0 状态 |
|---|---|---|---|
| 球员/角色 | `PlayerConfig`（`Player/Configs/*.json`）+ `ActionNode`（`Player/Actions/*.gd`） | 配置+脚本行为 | 已支持（原有） |
| **装扮/饰品/特效尾迹** | `AccessoryConfig` 扫描 mod 根 `Accessory/Configs/*.saving`（JSON）；`Accessory` 用内置 Dress/Tail/LineTail 脚本实例化，贴图由 `load()` 读取；`UnlockedAccessory`/`AccessoryNode` 管解锁与装备 | 新资源+新贴图+粒子/线带行为 | **v6.0 新增，已实测** |
| **关卡/挑战** | `BaseLevel.get_all_levels()` 扫描 mod 根 `Level/Levels/*.json`；可选 `Level/Scripts/<name>.gd`（MapScript） | 新关卡数据（队伍/等级/目标/奖励） | **v6.0 新增数据驱动关卡，已实测**；自定义地图场景/关卡脚本未交付 |
| 本地工具/脚本 | 官方 ModLoader `aux_script`、`keybinds`、`chat` 与运行期 UI/音频/规则 | 脚本行为/参数 | v5 的 7 个保留（见后文） |
| 整身角色皮肤/球皮肤 | 运行期替换 Player/Ball 贴图、动画帧/Atlas、描边（需按骨架/动作帧逐项绑定） | 深层资源替换 | 路线图；v6 用“饰品/贴图挂件”而不是假模型替代 |
| 地图几何/场景美术/新动作/Buff | `BaseMap`/场景资源/`ActionNode`/Buff 等 | 深层脚本+资源 | 部分经球员脚本/地图数据间接支持；独立地图/新 Buff 类型路线图 |
| UI主题/全局字体、回放增强、训练AI、语音 | 各对应系统 | 深层工具 | 路线图；不在 v6 冒充已支持 |

边界：只做客户端本地可见/本地可玩的内容；服务器权威规则、联机全端同步、在线语音等不做。装扮在联机时是否被其他玩家看到取决于对方是否也装同 mod/游戏同步；关卡只在本地离线关卡列表出现。

### 2. 装扮/饰品类型（`type="accessory"`，三种真实游戏饰品机制）

| kind | 游戏类型/脚本 | 能做什么 | 关键参数 |
|---|---|---|---|
| `dress` | `AccessoryConfig.Type.Dress=0` → `accessory_dress.gd` | 新增跟随球员的贴图挂件：头饰、光环、眼饰、徽章；支持单图/帧动画图集 | `style`（未附贴图时程序化：halo 光环/star 星芒/heart 爱心/emblem 菱形徽章）、`color`、`need_player_color`、`base_size`、`offset_x/y`、`sprite_offset_x/y`、`flip_h`、`z_index`、`h_frames/v_frames/fps`、`alpha` |
| `tail` | `AccessoryConfig.Type.Tail=2` → `accessory_tail.gd` + `GPUParticles2D` | 新增粒子尾迹/披风：星屑、光尘、爱心、气泡 | `style`（glow/star/heart/bubble）、`color`、`base_size`、`amount`、`life_time`、`x_range/y_range`、`scale_min/max`、`angle_min/max`、`emit_on_move`、`offset_x/y`、`z_index` |
| `linetail` | `AccessoryConfig.Type.LineTail=3` → `accessory_linetail.gd` + `Line2D` | 新增飘带/光带拖尾：可调长度、粗细、跟随、弯曲、重力摆动、抖动 | `style`（ribbon/comet/spectrum）、`color`、`base_size`、`width`、`tail_length`、`segment_length`、`follow_speed`、`curve_strength`、`gravity_effect`、`shake_offset/speed`、`default_pos_x/y`、`offset_x/y`、`z_index` |

- 每个饰品导出：`Accessory/Configs/<id>.saving`（AccessoryConfig JSON）、`Accessory/Textures/<id>.res`（贴图资源）、`<id>.gd`（自动解锁/卸载清理）、`config.json`/README/CHANGELOG/cover。
- **关键实测发现**：游戏 `Accessory` 用 `load(texture_path)`；把 PNG 放 `user://mods/...` 直接 `load()` 会报 `No loader found for resource`。因此工坊在打包时把“自定义贴图或程序化纹样”缩到 ≤512px 并用 `ResourceSaver` 转成 ImageTexture `.res`，再把 `texture_path` 指向 `user://mods/<mod_id>/Accessory/Textures/<id>.res`——实测 `load()`/`AccessoryConfig.instantiate()` 能拿到真实纹理。素材可选：不附加图片时用 style/color 生成程序化纹理；附加 PNG/JPG/WEBP 时用你的图片（会乘颜色参数，保留原色填 `#ffffff`）。
- **自动解锁**：游戏配饰界面只显示 `UnlockedAccessory` 列表；生成的解锁脚本在 `apply()` 调 `UnlockedAccessory.unlock_accessory(<id>)`，`uninstall()` 尝试从已解锁与保存配饰中移除。安装重启后即出现在游戏配饰/装扮界面，不必刷关解锁。
- **预览**：编辑器显示纹理/程序化贴图预览 + 将生成的 `.saving` 与解锁脚本只读预览；AI 草稿卡片同样预览将生成的 JSON/脚本。预览仅展示纹理，不模拟复杂粒子/飘带/游戏内最终位置，以游戏内为准。
- **不做**：整身角色贴图/球皮肤替换、3D 新模型、自定义新饰品脚本；联机只保证本机可见。

### 3. 关卡/挑战类型（`type="level"`，BaseLevel 数据驱动）

- 导出 `Level/Levels/<mod_id>.json` + config/README/CHANGELOG/cover。安装重启后 `BaseLevel.get_all_levels()` 自动扫描，在内置关卡之后出现（按 `index` 排序）。
- 参数：`target_score`（3–99，默认15）、`total_target_score`（总胜局数，2=BO3）、`difficulty`（-1红/0白/1橙/2天蓝）、`index`（默认100）、`opponents`（逗号分隔 `球员名[:等级1–5]`，1–6人；原版 SecondAtker/SubAtker/MainAtker 或已装角色 mod 的 mod_id）、`max_player_count`、`accessory_reward`（内置或已装配饰内部名，可空）。
- 编辑器实时预览将生成的 JSON；AI 提示词注入 BaseLevel 字段/对手规则/示例。**实测**：安装后 `BaseLevel.get_all_levels()` 总数 21→22 且找到 `MyCustomStage`，字段正确（index=100,target=15,BO3,difficulty=1,team三原版等级由参数生成）。
- **不做 / 边界**：只新增关卡数据条目，使用游戏现有地图场景/规则；不是新地图几何/美术场景，不含自定义 `MapScript`/剧情事件，不改变联机房间/服务器规则。关卡按钮显示内部 resource_name(=mod_id)；`difficulty` 目前用于关卡列表颜色/观感。自定义地图/脚本关卡列后续路线。

### 4. 类型化架构与 AI

- 项目 `type`：`player` / `accessory` / `level` / `local`（导入上架 `import` 保留）。首页新增「＋ 新建装扮饰品」「＋ 新建关卡挑战」「＋ 新建本地工具」；`AI 对话做 Mod` 先选四类类型，编辑器头部显示当前类型。
- 每种类型有独立 `kind/模板参数 → 资源生成 → 校验 → 预览 → 应用/撤销 → 导出/安装/上架` 路径；共享 BMM 的封面、README、快照、校验修复、发布链路。旧球员积木、v5 本地工具、导入上架保持。
- AI 提示词按 `type` 分流：球员注入 ActionNode/积木能力；`accessory` 注入三种饰品机制、程序化样式/贴图/自动解锁与范围边界；`level` 注入 BaseLevel 参数/对手名单/限制；`local` 注入 v5 模板/本地 GDScript API。`project` 字段按类型白名单合并，`params` 可局部更新，错误回喂修复，草稿卡片预览将生成的资源/脚本，应用前保存快照可撤销。AI 不生成二进制贴图，不自动上架。

### 5. v6.0 实测记录（隔离环境 0.72.10 / Godot 4.6）

- 装扮：`MyHaloCharm`（dress 程序化光环）、`MyStarTrail`（tail，附 PNG 自定义贴图验证转换）、`MyRibbonTail`（linetail 程序化丝带）逐一生成→校验 0 错→安装→导出；二次启动 `AccessoryConfig.get_all_configs()` 三个均 `cfg=true`、`load(.res)=true`、`instantiate()=true`、`has_tex=true`、类型分别 0/2/3、`UnlockedAccessory.is_unlocked=true` 且在已解锁配置表。→ 实际进游戏配饰栏/装备到球员的最终视觉位置仍需按你的美术微调 offset；`AccessoryConfig.instantiate()` 与游戏内置 `AccessoryNode.add_accessory` 使用同一路径。
- 关卡：`MyCustomStage` 生成/校验/安装/导出；二次启动 `BaseLevel.get_all_levels()` 找到且字段正确（见上）。
- AI mock 实测：选择装扮类型→提示词含 dress/tail/linetail 目录与限制→提议 `dress halo` 草稿通过、预览含 AccessoryConfig JSON→应用→build files 正确；再要求改 `tail` 星屑→kind/参数切换、校验通过并应用；新建关卡→提示词含 BaseLevel/边界→草稿通过并应用→生成 Level JSON。请求无 max_tokens、key 未触碰。
- 反例校验：饰品非法颜色 `red`、base_size 99 超限被拒；关卡 target_score=2 被拒。旧 v5 球员/本地工具路径未删，平台回归由既有测试覆盖；本轮未逐项重跑全部旧模导致兼容结论以静态+保留代码为准。
- 仍待验证：真实线上模型生成质量；实际游戏内配饰 UI 勾选/多饰品叠加的观感；附件 JPG/WEBP 饰品解码仅按 PNG 实测类推（PNG已实测）；关卡实际 `start()` 完整通关/奖励发放未逐项实测（加载与字段已实测）；Android 真机未测。

---

## 一、v5.0 保留：本地工具/脚本（历史里程碑，非 v6 主卖点）

### 1. 一次新建，两类项目

首页：

- **＋ 新建球员（空）**：原来的积木球员项目。
- **＋ 从模板新建…**：上半区是 13 个球员模板；下半区是 **7 个无需服务器的本地扩展模板**（每个都有“说明”可看参数和生成的代码）。
- **AI 对话做 Mod**：先选项目类型——
  - **球员 Mod**：技能 / 属性 / 特效 / 进阶 ActionNode 脚本；
  - **本地扩展**：聊天面板 / 快捷短语 / 背景 / HUD / 音乐 / 离线规则 / 自定义本地脚本。
- **导入本地 mod 上架**：原有功能保留（可导入任意本地 mod 上架，不限于工坊生成）。

球员编辑器仍是原来的积木画布 + 原语层 + 高级脚本。本地扩展进入新的参数化编辑器：基础信息、README、模板下拉、参数表单、可选素材槽、高级脚本框。

### 2. 已真正支持的本地扩展模板（7 个）

| 模板 id | 类型 | 作用 | 主要参数 / 素材 |
|---|---|---|---|
| `local_chat_panel` | 聊天/消息 | **聊天面板增强**：放大/缩小聊天窗口、历史行数、单条长度、字号，可改位置。只用游戏官方 ModLoader 的 `chat` 配置，不写脚本、不改聊天协议。 | `max_lines`(默认120)、`max_length`(200)、`font_size`(18，0=游戏默认)、`width`(520)、`height`(340)、`x`/`y`(-1=默认位置) |
| `local_quick_replies` | 聊天/消息 | **自定义快捷短语**：把聊天框旁的快捷发言按钮改成你的短语与颜色；点按钮或按数字键发送。 | `phrases`：用 `\|` 分隔 1–5 条，每条最多 5 个字符；`msg_color` |
| `local_bg_aurora` | 背景/外观 | **霓虹渐变背景**：在球场后方绘制动态渐变、氛围光、星点、透视网格；也可附加自己的图片作背景并自动压暗。背景在 layer -10、不拦截鼠标，停用自动移除。 | `top_color`、`bottom_color`、`accent_color`、`accent_color_2`、`dim`、`stars`、`animate`、`grid`；可选素材 `background_image`（PNG/JPG/JPEG/WEBP，≤24MB） |
| `local_hud_motto` | 界面/文字 | **屏幕标语 / 水印卡片**：在屏幕角落显示自定义标题+副标题彩色卡片，不拦截鼠标；可设快捷键显示/隐藏。适合战队口号、直播标语、个人水印。 | `title`、`subtitle`、`title_color`、`subtitle_color`、`accent_color`、`bg_color`、`opacity`、`font_size`、`subtitle_size`、`anchor`（左上/右上/左下/右下/上方居中）、`margin`、`width`、`toggle_key`（默认 F9，可空） |
| `local_bgm_loop` | 音效/音乐 | **本地背景音乐**：优先播放随 mod 打包的本地音乐文件（OGG/MP3/WAV）；没有附音频时按音符实时合成 8-bit 循环旋律。走 BGM 总线，默认暂停游戏原生 BGM，可设快捷键暂停/继续。 | 可选素材 `bgm_audio`（OGG/MP3/WAV，≤24MB）；`volume_db`、`mute_native`、`loop`、`tempo_bpm`、`wave`（sine/triangle/square/saw）、`notes`、`bass_notes`、`toggle_key`（默认 F8，可空） |
| `local_target_score` | 规则/计分 | **离线目标分规则**：只在本机离线对局生效，把当前地图的目标分改成你想要的分数（仍需净胜 2 分），例如 15 分快局。联机/房间/回放自动跳过并恢复；默认仅闯关 Stage。 | `target_score`（默认15，范围3–99）；`stage_only`（默认 true） |
| `local_custom_script` | 进阶/通用脚本 | **任意单机本地工具**：没有固定形态，用 GDScript 写 HUD、计时器、记分板、提示器等本地功能。内置可运行起步模板；AI 可按自然语言生成/修改完整脚本。 | 无固定参数；`advanced=true` + 完整 `script`（必须以 `extends Node` 开头），或直接编辑编辑器脚本框 |

外加原有 **13 个球员模板**（空球员、规则示例、9 个原版角色、减速场原语示例、4.1 原创示例）——模板总数 **20**。球员侧的积木、原语、代码生成、校验与导出流程完全保留。

> 每个本地模板的作用、参数范围、默认值与生成代码可在工坊里点模板的「说明」查看；源码模板位于本 mod 的 `templates/` 目录。

### 3. 本地素材（随 mod 打包）

背景与音乐模板支持可选素材槽：在编辑器点「选择文件…」附加，工坊复制到项目 `assets/` 并随导出/上架一起打包；可随时「移除素材」。

- 背景：PNG / JPG / JPEG / WEBP（读取失败或未附加时回退到程序化渐变）。
- 音乐：OGG / MP3 / WAV（未附加时回退到参数化合成旋律）。
- 单个素材上限 **24 MB**；所有素材都是**可选**的，不附加也能生成完整可安装的 mod。
- 素材属于可选增强；AI 不会生成二进制图片/音频，也不会修改或删除你的素材文件。

### 4. 导出 / 安装 / 上架 / 下架统一支持多类型

两类项目共用同一套校验、打包、安装、发布链路：

- **导出**：`user://BetterModMaker/exports/<mod_id>_<version>.zip`（zip 根即 mod 根）。
- **安装到本机**：写入 `user://mods/<mod_id>/`，旧版自动备份到 `user://BetterModMaker/backups/`；回标题或重启游戏生效。
- **一键上架 / 更新 / 下架**：沿用 GitHub OAuth 登录与 `cvmod-<mod_id>` 仓库流程；本地扩展与球员一样可上传封面、校验、导出、安装、上架、下架。
- 本地扩展导出布局：
  - 通用：`config.json`、`cover.png`、`README.md`、`CHANGELOG.md`；
  - 非纯配置模板另有 `<mod_id>.gd`，`config.json` 的 `aux_script` 指向它；HUD/音乐带 `toggle_key` 时 config 里会生成官方 `keybinds`；
  - `local_chat_panel` 的 `config.json` 带官方 `chat` 字段，无脚本；
  - 附加素材时多出 `assets/<slot>.<ext>`。

### 5. 明确边界：哪些不做 / 游戏限制（不吹）

本版只承诺上表 7 类本地扩展 + 球员 Mod。以下需求**没有在当前版本实现**，AI 会被要求在提示词里如实说明并给替代方案，不会硬吹：

- **任何需要服务器、房主权威、联机全端同步的规则/计分/反作弊/匹配/房间逻辑**：游戏 Mod 市场是客户端本地加载，本工坊只生成本机扩展；联机房间/回放等模式下会影响对局的模板会自动跳过（例如目标分规则）。多人场景下各客户端本地 HUD/背景/音乐只影响自己，目标分等玩法规则不要当作联机同步规则使用。
- **聊天语音/麦克风采集/回声过滤/变声/在线语音**：需要权限、采集设备链路与复杂编解码，列入后续路线图；本版聊天类只做聊天面板配置、快捷短语等本地 UI/文本。
- **回放格式改写、录像深度增强、训练 AI/自动对手/自定义 Bot 策略**：需要侵入回放/训练内部流程，列后续路线图；本版不提供。
- **真正替换游戏全局字体/TTF、整套游戏主题换皮**：本版“界面/文字”只提供本地 HUD 标语卡片；字体资源替换列后续路线图。
- **深度修改角色战斗 AI、通用任意游戏 UI 重排、其他玩家 Mod 复刻**：不做。
- 原版 0.72.10 起完美格挡/冲刺/dig 锁等物理变化对**球员 Mod**的影响见球员章节与 0.72.10 说明。

后续类型路线图（未交付）：语音/麦克风增强、回放增强、训练辅助、全局字体/主题、更多 UI/快捷聊天布局、更多本地规则等——按用户需求与游戏 API 可行性逐项评估，不在 5.0.0 的可用清单内。

---

## 二、AI 助手（BYOK）：如何用于所有类型

入口：

- 首页 **AI 对话做 Mod** → 选「球员 Mod」或「本地扩展」→ 自动创建相应空/起步项目并打开 AI 助手；
- 已有项目：编辑器右上角 **AI 助手**（按当前项目类型自动切换球员/本地扩展提示词与校验逻辑）。

配置：AI 设置里选服务商（默认 DeepSeek：`https://api.deepseek.com` + `deepseek-chat`；OpenAI / OpenRouter / 自定义 OpenAI 兼容），填 Base URL、模型、你的 API key，保存后可测试连接。

### 本地扩展 AI 工作流

1. **内置模板优先**：AI 的系统提示词动态注入 7 个模板的 id、类型、作用、每个参数的名称/类型/默认值/范围/选项/提示，以及文件布局与真实游戏 API 速查。AI 从原型需求选模板并给参数（如聊天面板尺寸、快捷短语、背景配色、音符、目标分），工坊用确定性模板生成 GDScript/配置。
2. **模板参数只改需要的**：`project.params` 可只返回要改的键，工坊合并到当前/新模板默认值；其他顶层字段（显示名、版本、简介等）给完整新值。
3. **换模板**：同一本地项目可由 AI 把 `template` 从 HUD 换成背景、音乐、聊天等，参数按新模板归一化；应用前可预览脚本。
4. **通用本地 GDScript**：内置模板做不到、但纯本机 Node/UI 能做的（计时器、记分 HUD、提示器等），AI 可输出 `template:"local_custom_script"`、`advanced:true`、完整 `script`。系统提示词包含生命周期/文件布局、0.72.6/0.72.10 源码核对过的 API 速查、可运行起步脚本示例、硬性禁止清单与范围边界。
5. **校验/编译/修复**：模板参数做类型/范围/选项/长度校验；模板脚本与 AI 脚本都做 GDScript 编译检查（`reload()` + `can_instantiate()`）；AI 自定义脚本还做 `LOCAL_AI_HARD` 静态黑名单扫描。失败错误回喂模型自动修复（次数 0–5，默认 2）；仍失败不生成草稿。
6. **预览/应用/撤销**：草稿卡片显示回复、说明、改动摘要、风险提醒、生成脚本预览；点「应用到编辑器」才写入项目并保存快照，可「撤销上次 AI 修改」/「放弃草稿」；关闭 AI 层不会自动应用或上架。
7. **安全开关**：AI 设置里关闭「允许 AI 生成/修改进阶脚本」后，AI 仍可用内置本地模板，但 `advanced`/自定义脚本草稿会被拒绝；球员进阶 ActionNode 同样受该开关约束。
8. **AI 不自动上架**：AI 没有发布工具、不读取 GitHub token/API key；应用后仍由你上传封面、校验、安装/导出，并手动点一键上架。

### 本地脚本安全规则（AI 生成/修改自定义脚本时）

- 只允许 `extends Node`；禁止 `class_name`、`@tool`、`static var/func`。
- 禁止文件/资源/系统读写与反射：`FileAccess`、`DirAccess`、`ConfigFile`、`ResourceLoader`、`ResourceSaver`、`ProjectSettings`、`OS.`、`Engine.`、`ClassDB.`、`load(`、`preload(`、`get_script`、`JavaScriptBridge`。
- 禁止网络/联机/服务器：`HTTPRequest`、`HTTPClient`、`WebSocket*`、`StreamPeer*`、`UDPServer`、`PacketPeer*`、`Steam.`、`Net.`、`MirrorFetcher`、`Client.`、`ServerProcessor`、`@rpc`。
- 禁止读取/打印敏感配置：`account.json`、`ai_config.json`、`BetterModMaker`、`_account`、`ai_config`。
- **静态扫描不是沙箱**：它只做子串黑名单+编译检查，不能保证拦截一切恶意/错误逻辑。AI 生成的自定义脚本属于进阶/实验能力，务必先看草稿脚本预览，再在隔离环境测试；不要上架来源不明的脚本。内置模板的 GDScript 由工坊模板确定性生成，不经过模型写代码。
- 需要素材（背景图片/音乐文件）时由玩家在编辑器自行附加，不走 AI 文件生成。

### BYOK / 隐私（沿用并强化）

- key 只保存在本机 `user://BetterModMaker/ai_config.json`，输入框掩码；不内置、不共享任何 key，不发作者，不写入提示词/导出 zip/上架仓库/日志；可「清除 key」立刻从配置删除。停用/卸载 Mod 只清理登录态与 AI 配置，不删项目和已装 Mod。
- key 在本机文件中仍是本地存储：共享设备/云备份/被篡改的 Mod 仍可能读到，请用单独、设了消费上限的 key；不要在公用设备长期保存。
- 对话内容、需求与当前项目快照会发给所选的模型服务商；不要把不希望给第三方的隐私写进对话。模型商条款以其官网为准。
- 不设 token 上限（不传 `max_tokens`、不截断历史/输出），费用由模型商按量计；界面累计显示 usage（若模型商返回）。
- 进阶脚本安全免责：即使经过编译/静态检查，生成内容与运行后果仍由发布者确认；建议先本地安装试玩、隔离环境验证再上架。

---

## 三、球员 Mod（原有能力保留）

入口同样在「设置 → Mod → 模组工坊」。支持：

- **积木画布**：事件帽子（18 种：技能/帧/扣球/一传/发球/AI 钩子/触球/落地/分数/回合等）、23 种条件、19 个预设效果块、C 形块嵌套多块、拖拽插入/重排、模板 13 个。
- **原语层**：表达式白名单、变量、球/我/队伍/关卡属性读写、施加力、自定义效果 Buff（6 阶段回调 + 参数 + 挂点：球/我/对方/我方队伍/对方队伍）、原生动作（jump/dash/dash_target_ball/dash_ball/up_dash/down_dash/dash_team/atk_rpc/dig_rpc/high_atk/AI_*/move*/ready_order_atk/protect_akter/is_defend 等）、AI 钩子（ai/AI/first_dig/service/second_ball/enemy_third/AI_atk/AI_dig/AI_block/high_atk 等）、列表/对象变量/自定义函数、视觉节点（文字/矩形/线/圆）、音频（内置 SoundManager 音效或 `res://`/`user://` ogg/mp3/wav）。
- **高级脚本**：`extends ActionNode`，手写或 AI 生成；积木版由工坊确定性生成带 `MMTools` / `MMEffect_*` 的脚本。
- **AI 球员助手**：积木结构或完整进阶 ActionNode 脚本；自动校验+编译+修复；草稿预览/应用/撤销。提示词同步注明了 0.72.10 的物理行为变化。
- **球员卡与导出**：数值/配色/README/封面；导出 6 件 `config.json`、`cover.png`、`README.md`、`CHANGELOG.md`、`Player/Configs/<id>.json`、`Player/Actions/<id>.gd`；安装/导出/上架/下架。
- **0.72.10 注意事项（静态+实测说明）**：
  - 完美格挡只由 `Player.input()` 的 Jump 按下触发（需空中、防守姿态且满足拦挡条件）；`dash/up_dash/down_dash` 只做位移、不再开窗，BMM 的 `dash` 等原生动作/`native_ai` 不能程序化开格挡，真实玩家按 Jump 仍可触发。
  - 成功完美格挡后 0.6 秒内 `dig`/`dig_rpc` 会被游戏锁拦截（静默无效、不发 `on_player_dig`）；自建连段请等待 >0.6s 或等球落地/重发。
  - 成功完美格挡会恢复原生冷却（`_restore_action_cooldowns` 会 stop `skill_cd` 等）；BMM 技能若复用 `player.skill_cd` 做冷却，会被清空立即再放（原生新规则）。
  - 0.72.10 起 `Card.price = cost + level`，生成角色/规则模板的购买价会随等级增加（新档约等于 `cost`）；`cost=-1` 在升级后不再固定返 1 星。这是游戏全局规则。
  - 真实模型线上生成质量、Android 真机、0.72.10 外其他版本仍以各自实测为准（见文末）。

---

## 四、本地扩展的技术约定（给进阶作者 / AI 上下文）

- 安装根：`user://mods/<mod_id>/`；清单 `config.json`（`mod_name`、`display_name`、`version`、`author`、`description`，有脚本时 `aux_script`）。官方 ModLoader 从 `config.json` 读取 `keybinds`/`chat`/`aux_script`；`Player/Configs`、`Player/Actions` 用于球员 Mod。
- 脚本生命周期：`extends Node`；ModLoader `load(aux_script)` → `script.new()` → 挂到 `GameCanvs` 节点下 → `apply(mod_root: String)`；停用/重载先 `reset()` 再 `queue_free()`；卸载走 `uninstall(mod_root)`（可转调 reset）。`reset()` 必须清理自己创建的节点、连接、计时器/音频、恢复被改的原生状态（UI 属性、原生 BGM 暂停状态、目标分等），并幂等。
- 脚本可直接用自动加载单例：`Game`、`GameCanvs`、`LevelManager`、`RoundManager`、`SoundManager` 等；常用成员与源码行号见 AI 本地提示词（生成时注入）。
- 本地扩展示例与核心逻辑都是可读的 GDScript 源码，工坊提供只读预览；高级脚本框允许手动直接改（开启后忽略模板参数生成，改的是项目 `script`）。
- 纯配置 `local_chat_panel` 的值最终写入 `config.json` 的 `chat`：`max_lines`、`max_length`、`font_size`、`width`、`height`、可选 `x`/`y`；由游戏官方 ModLoader 应用并在停用时恢复默认。

---

## 五、验证记录（5.0.0）

环境：本机 Steam 游戏可执行文件副本 + **隔离 APPDATA**（`D:/dsh-data/cybervolley-collection/_bmm5_test` 等，不写用户真实 C 盘 appdata、不改已装 mod）；运行时 `Game.version == "0.72.10"`、Godot `4.6.stable`。AI 用本机 Python OpenAI 兼容 mock 服务；**未使用/未读取用户真实 API key**。

### 1. 生成/校验/安装（实际运行）

- 7 个本地模板逐一新建→编辑器收集参数→校验 **0 错误**→`_build_files`→`_on_install_pressed` 安装到隔离 `user://mods/`：`MyChatPanel`（4 文件，无脚本）、`MyQuickReplies`、`MyAuroraBg`、`MyHudMotto`、`MyBgmLoop`、`MyTargetRule`、`MyLocalTool`（各 5 文件）；全部成功。
- 素材打包变体：附加 PNG 背景 → 文件列表含 `assets/background_image.png`；附加 WAV / OGG / MP3 音乐 → 含对应 `assets/bgm_audio.<ext>`；校验均通过并可安装，导出 zip（含素材）成功。
- 反例：目标分 2（低于下限3）与布尔传字符串被校验拒绝；快捷短语超 5 字、非法颜色被校验拒绝（AI 修复流程会收到这些错误）。
- 球员旧项目回归：13 模板逻辑未改；旧 AI 流程测试（积木草稿、修复解析/校验失败、恶意脚本/语法错拦截、应用/撤销、`allow_advanced=false`、空 key、清除 key、reset）全部通过；生成脚本头更新为 v5.0.0。

### 2. 安装后的实际运行（第二次启动，由 ModLoader 真正加载）

- **聊天面板**：`GameCanvs.player_message` 实测 `max_lines=120, max_length=200, chat_font_size=18, size=(520,340)`。
- **快捷短语**：5 个按钮文本/消息均为配置短语、颜色 `#ffd166`、可见；`reset()` 后恢复原版 5 个按钮（🙏 我的 / 👍 好球 / ⚔️ 进攻 / ✋ 我来 / 👌 OK）；重新 `apply` 后再变回自定义短语。
- **霓虹背景**：无图片时 CanvasLayer layer -10、`BgCanvas` 1000×1000（headless 视口）、动态相位递增、无纹理；附 PNG 后 `tex=true`；进入隔离本地对局截图确认程序化渐变/星点/网格与图片背景均可见、不拦截鼠标；reset 后层被释放。
- **HUD 标语卡片**：CanvasLayer layer 100，卡片位置 (24,24)、大小 380×87，标签文本「模组工坊 / BetterModMaker · 本地扩展」，`mouse_filter=IGNORE`；官方 ModLoader 注册的 `MyHudMotto_toggle` action 存在；模拟 action 两次切换可见性 false→true；reset 清理。
- **本地音乐**：默认合成 `AudioStreamWAV`、22050Hz、10.0s、循环、在 BGM 总线、`playing=true`、原生 `SoundManager.bgm` 被暂停；`MyBgmLoop_toggle` action 可暂停/恢复；附 WAV/OGG/MP3 三种文件均加载为对应流、循环标志正确、长度约 0.35–0.4s（OGG/MP3 由 ffmpeg 生成的 440Hz 测试音）；reset 后停止、释放、恢复原生 BGM 暂停状态。**8-bit 合成的听感/长时间循环混音未做人工试听，音乐文件听感请以实际播放为准。**
- **离线目标分规则**：标题/`Stage` 下 `Game.map.singal_target_score` 从 25→15，`_orig_target=25`；在隔离 `Stage` 对局中把 1 队 `score` 设为 14 不结束，设为 15（对手 0、净胜≥2）后 `Team.total_score` 0→1、`score_list=[15]`、双方比分归零，验证胜利判定确实使用新目标分；切换 `Train` 后自动恢复 25；reset 恢复原值；再次 apply 重新设为 15。仅对局内目标值/赢局判定做了实测，未覆盖所有关卡/模式/联机（联机按设计跳过）。
- **通用本地脚本**：默认起步模板层 layer100、状态标签正确；reset 释放。AI mock 生成的自定义计时器脚本经编译/静态检查后可实际实例化挂载，标签从「已运行 8 秒」→「已运行 9 秒」实时更新，reset 后 layer 释放。

### 3. AI 多类型流程（本机 mock）

- 本地 AI 提示词约 12.4k 字符：包含 7 模板参数目录、文件布局/生命周期、API 速查、硬规则、起步示例；不含已清理的 `player.cost` 误导。
- Mock 场景通过：① 选择「本地扩展」新建；② 聊天模板切换+部分参数合并→校验通过→应用（写盘/界面刷新/关闭 AI 层/保存快照）→重开对话保留→撤销恢复原 HUD；③ 背景模板部分参数合并默认值→生成脚本含指定颜色→应用；④ 快捷短语先给超长短语→校验报错→自动回喂→AI 修正后草稿通过→应用；⑤ 自定义计时器脚本通过检查→应用→实际运行计时；⑥ 恶意读 `ai_config.json` 被多处拦截、草稿为空；⑦ 语法错误被编译检查拦；⑧ 需求超范围（联机规则）返回 `action=ask` 诚实说明；⑨ 关闭进阶开关：自定义脚本被拒、内置聊天模板仍可生成；⑩ BMM reset 清理 AI 层/状态。Mock 日志确认请求 `has_max_tokens=False`、Bearer key 校验正常。
- 球员旧 mock 场景全部回归通过（见 1）。
- **未验证**：真实 DeepSeek/OpenAI/OpenRouter 线上 key 与真实模型对本地模板/自定义脚本的生成质量、限流/超额/长对话；本机真实 `ai_config.json` 未读取未使用。

### 4. 其他未验证 / 已知限制

- Android 真机：软键盘、触控滚动、窄屏布局、真实网络与素材文件选择器未测；本版实测为桌面 Godot 4.6。
- 外部真实世界发布：GitHub OAuth 真实浏览器授权、真实上传/下架本轮发布本身会执行并另行回报；所有本地模板导出/安装已实测，安装后的 ModLoader 约定静态确认（字节未变）。
- 背景 JPG/WEBP 与音乐 OGG/MP3 加载路径使用 Godot 标准 API；本轮文件解码逐项验证了 PNG/WAV/OGG/MP3（见上），JPG/WEBP 背景未单独实测；建议优先 PNG。
- 同时启用多个背景/音乐/规则模板可能叠加或互相影响（例如两个 BGM 同时播放；多个目标分规则后加载者生效）；请按需只启用一个同类 Mod。多个 HUD 卡片可能重叠，请自行调整 anchor/margin。
- 本地扩展/自定义脚本只在本机生效，不提供联机一致性；游戏更新可能改变私有节点/信号，工坊模板会随版本维护，自写高级脚本需自行适配。
- 球员相关旧有限制仍在：复杂原语组合/AI 钩子多数只编译未逐个真机验证；长局稳定性、真实鼠标逐种拖拽与 Android 软键盘等见历史验证口径，不因 5.0 自动变成已验证。

---

## 六、文件与开发入口

- 主程序：`BetterModMaker.gd`（单文件，覆盖球员+本地扩展+AI+发布流程）。
- 本地模板源：`templates/*.gd.txt`（`local_quick_replies`、`local_bg_aurora`、`local_hud_motto`、`local_bgm_loop`、`local_target_score`、`local_custom_starter`）；随 mod 安装到 `user://mods/BetterModMaker/templates/`，工坊运行时读取并按参数渲染。
- 数据目录：项目 `user://BetterModMaker/projects/`、导出 `exports/`、安装备份 `backups/`、AI 撤销快照 `snapshots/`、登录态 `account.json`、AI 配置 `ai_config.json`（敏感，勿分享）。
- GitHub 注册/授权说明见 `BetterModMaker_GitHub注册指南.md`；OAuth Client Secret 从不保存/打包。

---

## 七、作者 / 版本

| 项 | 内容 |
|---|---|
| 名称 | 模组工坊（BetterModMaker） |
| 作者 | CPY |
| 版本 | **6.0.0**（类型化本地 Mod 工坊：球员 + 装扮/饰品 + 关卡/挑战 + 本地工具） |
| 日期 | 2026-12-22 |
| 适配 | 赛博排球 0.70+（6.0.0 于 0.72.10 / Godot 4.6 隔离实测；5.0/4.2 历史见上） |

> 历史版本（4.2 BYOK AI 球员助手、4.1 原语/六类自由度、4.0 积木画布/模板原语层、4.0.1 GitHub 登录修复、4.0.2 C 形块/挂载修复、4.0.3 README 编辑/下架）的功能已在 5.0.0 保留并纳入回归；上述验证记录未逐项重跑的历史项目仍以原说明和实际测试为准。
