# BetterModMaker 更新日志

## 6.1.1（2026-12-31）— 0.73.2 兼容回归 / 修复 / 声明更新

- 适配范围声明更新为《赛博排球》0.73.x（0.73.0–0.73.2），源码头、AI 各类型提示词、生成 ActionNode 头部、Accessory 解锁脚本头、Level 辅助脚本头、生成 README、界面无版本硬编码、config/cover 同步为 v6.1.1。
- 修复：无自定义贴图的饰品工程在重复规范化/校验/生成时，`assets` 缺键导致 0.73.2 刷 `Invalid access to property or key 'assets'` 脚本错误。改为安全的缺键判断后，0.73.2 生成/安装/导出日志 0 个 SCRIPT/PARSE 错误。
- 确认无新 API 硬依赖：不引用 0.73.2 拆分的 `SelfAccessoryAlpha`/`OtherAccessoryAlpha`/`get_accessory_alpha_for`，生成饰品与官方透明度+受击压暗相乘共存；生成关卡/离线目标分只更新 `regular_set_score`/`final_set_score`，不碰 `no_parry_zone_percent` 及场地/网高/球大小/轮转/后排等其它设置。
- 真实 0.73.2（D 隔离 PC 恢复源副本，Godot 4.6 headless）：饰品加载/解锁/装备/透明度 20 项与关卡/设置/模板 16 项合计 **36 PASS / 0 FAIL**；详见 README 第零节与 `mod_projects/BetterModMaker_6.1.1_evidence/`。
- 旧工程格式、JSON 字段、类型默认参数与已有功能保持不变；`local_target_score` 说明文案更新为 MatchSettings 口径（模板代码仍为 6.1.0 迁移后的实现）。

## 6.1.0（2026-12-23）— 0.73.0 适配

- 生成 `PlayerConfig.description`；饰品 `AccessoryConfig.display_name` 用内部键并注册 `Ace<id>` 四语言译文；关卡辅助脚本注册 `LevelName_<id>` 译文并离线临时同步 MatchSettings 目标分、离开恢复。
- 离线目标分模板迁移 `Game.request_match_settings`/`apply_match_settings_to_map`；ActionNode 生成头/提示词对齐后排进攻拦截、`is_block` 门控、AI 完美拦网、0.15s dig 锁与 Glow modulate 反馈；新增可选原生 `atk_force`（单机显式无视后排规则）与 `dash_jump`。
- 真实 Steam 0.73.0 实测通过；资产备份 `_archive/BetterModMaker_6.0.0_pre_0.73_20261223/`。

## 6.0.0（2026-12-22）— 类型化类型系统

- 新增装扮/饰品（Dress/Tail/LineTail，AccessoryConfig + `.res` 贴图 + 自动解锁）与关卡/挑战（BaseLevel JSON）类型；按类型组织编辑器、校验、预览、AI 提示词、安装/导出/上架；保留球员积木/原语/ActionNode 与 v5 本地工具模板。
