# 模组工坊（BetterModMaker）v5.0.0

《赛博排球》游戏内的**通用本地 Mod 工坊**：既能做球员 Mod，也能做聊天、快捷短语、背景、界面 HUD、本地音乐、离线目标分规则与任意单机本地 GDScript 工具。全部**纯本机、单机、无需服务器**；内接 BYOK AI 助手（默认 DeepSeek，兼容 OpenAI / OpenRouter / 任意 OpenAI 兼容接口），用中文对话生成草稿，校验、编译、预览后由你确认应用。

- 入口：**设置 → Mod → 「模组工坊（BetterModMaker）」**
- 作者：CPY
- 版本：**5.0.0**（2026-12-22）
- 适配：赛博排球 0.70+；本版在 **0.72.10（Godot 4.6）隔离环境**完成实测（详见文末“验证记录”）
- 只做本机单机可用的 Mod；不做服务器端/联机同步 Mod。

> 4.2 及更早的“AI 只做球员”已成为历史；v5.0 起 AI 与导出/安装/上架同时覆盖**球员**与**通用本地扩展**。4.0–4.2 的球员功能、模板和旧项目仍兼容保留。

---

## 一、v5.0 新增：从“只能做角色”到通用本地 Mod 工坊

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
| 版本 | **5.0.0**（通用本地 Mod 工坊：球员 + 7 类本地扩展 + 多类型 AI） |
| 日期 | 2026-12-22 |
| 适配 | 赛博排球 0.70+（5.0.0 于 0.72.10 / Godot 4.6 隔离实测；4.2 曾于 0.72.3 实测） |

> 历史版本（4.2 BYOK AI 球员助手、4.1 原语/六类自由度、4.0 积木画布/模板原语层、4.0.1 GitHub 登录修复、4.0.2 C 形块/挂载修复、4.0.3 README 编辑/下架）的功能已在 5.0.0 保留并纳入回归；上述验证记录未逐项重跑的历史项目仍以原说明和实际测试为准。
