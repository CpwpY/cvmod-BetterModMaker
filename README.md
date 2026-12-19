# 模组工坊（BetterModMaker）v0.2.0

游戏内 mod 制作工具：**像搭积木一样做本机单机球员 mod**——31 种动作/效果 + 21 种条件 + 2 种触发事件，上传封面、校验、安装到本机、导出 zip、**一键上架 mod 市场**，还能**导入本地已有 mod 直接上架**。

- 入口：**设置 → Mod → 「模组工坊（BetterModMaker）」**
- 适配：赛博排球 0.70+（0.70.3 实测）
- 作者：CPY
- 版本：0.2.0（2026-12-20）
- 只做本机单机可用的 mod；不碰联机/房间/服务器/网络协议。

## 怎么用

### 1. 做一个球员 mod

1. 打开设置 → Mod → 模组工坊 → **新建球员（空）** 或 **新建球员（Getter 模板）**；
2. 填显示名、内部 ID、金币花费、颜色、基础数值、简介；
3. **上传封面**：选 PNG/JPG/WEBP，自动裁剪成 980×980 方形（市场只认 0.75–1.35 比例）；
4. **拼技能积木**：
   - 先选 **触发事件**：`当按下技能键（Skill）`（默认）或 `当每帧（AI/自动时每帧）`；
   - 从积木库选 **条件 + 动作/效果**，点「＋ 添加积木」；行内再改条件/动作/数值；`↑ ↓` 调顺序，`×` 删除；
   - 每块积木 = **如果 [条件] 就 [动作/效果]**（条件选“总是”就是无条件）；行下有一句中文 summary；
   - 点「积木库 / 可用代码说明」看全部积木清单和说明；
5. **高级脚本**：勾选「启用高级脚本」后可直接改生成的 `ActionNode` 脚本（勾选后上面的积木被忽略）；
6. 点 **校验**：缺封面、ID 非法、数值超范围、颜色格式、积木/脚本问题、危险词都会列出来；
7. 点 **保存**；**安装到本机**（写进 `user://mods/<ID>/`，旧版先备份；回标题/重启游戏后生效）；**导出 zip**（`user://BetterModMaker/exports/<ID>_<版本>.zip`，zip 根就是 mod 文件）。

### 2. 全部积木（v0.2）

**触发事件（2）**

| 事件 | 说明 |
|---|---|
| 当按下技能键（Skill） | 按 Skill 键/手机 Skill 按钮时执行一次；`func skill()` |
| 当每帧（AI/自动时每帧） | 每帧执行，叠加在原生 AI 之后；`func _process(delta)`。慎用扣球/发球/传球（会每帧连发） |

**条件（21，每块积木可先判断）**

| 条件 | 需要填 N | 对应游戏 |
|---|---|---|
| 总是 | — | 无条件 |
| 仅闯关模式 / 非闯关模式 | — | `LevelManager.state == "Stage"` / `!= "Stage"` |
| 对手分数 ≥ N / 己方分数 < N / 己方分数 ≥ N | N | `other.score` / `own.score` |
| 球在本方半场 / 球在对方半场 | — | `ball.belonging == own` / `other` |
| 球高于网 / 球低于网 | — | 球 `y` 与 `Game.web_height` |
| 球速 ≥ N | N | `ball.speed` |
| 触球次数 ≥ N / 触球次数 = N | N | `ball.hit_times` |
| 我在地面 / 我在空中 | — | `player.is_on_floor()` |
| 我可以扣球 / 我可以冲刺 | — | `can_spike` / `can_dash` |
| 体力 ≥ N% | N（0–100） | `st_value * 100` |
| 离球距离 < N | N（像素） | `ball_dis` |
| 我是发球者 | — | `is_servicer` |
| 随机概率 < N% | N（0–100） | `randf() * 100 < N` |

**动作 / 效果（31）**

| 分类 | 动作（积木文字） | 需要填 N | 对应游戏 |
|---|---|---|---|
| 分数/关卡 | 己方分数设为 N | N | `own.score = N`（触发原生过关） |
| 分数/关卡 | 己方分数 + N | N | `own.score = int(own.score) + N` |
| 分数/关卡 | 己方分数设为 对手 + N | N | `own.score = int(other.score) + N` |
| 分数/关卡 | 对方分数设为 N | N | `other.score = N` |
| 分数/关卡 | 关卡目标分设为 N | N | `own.map.singal_target_score = N` |
| 移动 | 向左移动 / 向右移动 / 停下 | — | `player.move_dir = -1 / 1 / 0`（持续） |
| 移动 | 移动到 X 坐标 N | X | `move(N)` |
| 移动 | 跑到球下方（偏移 N） | 偏移 | `move_under_ball(N)` |
| 移动 | 回默认位置（偏移 N） | 偏移 | `move_default(N)` |
| 移动 | 防守站位 | — | `move_defend()` |
| 跳跃/冲刺 | 跳跃 | — | `jump(player.jump_force)` |
| 跳跃/冲刺 | 向左冲刺 / 向右冲刺 / 向上冲刺 / 向下冲刺 | — | `dash(Vector2(...))` / `up_dash()` / `down_dash()` |
| 跳跃/冲刺 | 冲向球 / 冲向落点 | — | `dash_ball()` / `dash_target_ball()` |
| 防守 | 张臂防守 / 放下手臂 | — | `is_defend = true/false` + `is_defend_change` |
| 进攻/传球 | 平扣（Normal） / 重扣（Kill） | — | `player.atk_rpc(Player.AtkType.Normal/Kill)` |
| 进攻/传球 | 传球（PassBall） | — | `dig(Player.DigType.PassBall)` |
| 进攻/传球 | 进攻接球（Atk） / 防守接球（Defend） / 吊球（DropBall） | — | `dig(Player.DigType.Atk/Defend/DropBall)` |
| 发球/其它 | 发球（service） | — | `service()` |
| 发球/其它 | 取消跳跃 | — | `player.cancel_jump()` |
| 发球/其它 | 技能冷却清零 | — | `player.skill_cd.stop()` |
| 发球/其它 | 体力回满 | — | `player.st_value = 1.0` |

> 张臂防守、发球、扣球/传球/接球是否生效取决于当前球权/位置/是否发球者；这些块调用的是游戏原生动作。积木只影响自己的球员/队伍与本机，不联网。
>
> **Getter 模板**自带两块：`如果 仅闯关模式，就 己方分数设为 25`；`如果 对手分数 ≥ 23，就 己方分数设为 对手 + 2`——按 Skill 直接拿关（非闯关不生效）。

### 3. 一键上架

1. 点 **一键上架**；如果没登录，会弹出 **GitHub 账号** 窗口：
   - 点 **登录 GitHub** → 浏览器打开授权页，屏幕显示 8 位码（已复制）→ 在浏览器确认这个码、点 Authorize → 游戏显示「已登录：用户名」；
   - **不用填 Token**；登录态只存在本机 `user://BetterModMaker/account.json`，不写日志、不打包进 mod；可随时「退出登录」，也可在 GitHub `Settings → Applications → Authorized OAuth Apps` 撤销；
   - 没有 GitHub 账号？点弹窗里的 **「没有 GitHub 账号？看这里！」**：内置 5 分钟注册指南，带「去注册 GitHub」「我已注册，去登录」按钮；
2. 登录后会自动继续上架（或再点一次一键上架）：创建/更新仓库 `cvmod-<你的ID>`，上传 mod 文件 + 封面 + README；
3. 成功后显示仓库链接；市场约 10 分钟刷新；以后改版本再点「一键上架」会更新同一仓库。
4. 不登录也能做 mod、试玩、导出 zip；只有上架需要 GitHub 账号。

### 4. 导入本地 mod 直接上架

1. 首页点 **导入本地 mod 上架** → 选一个本地 mod 文件夹（里面要有 `config.json`）；
2. 工坊读取 `config.json`/README/封面/文件，打开「导入的本地 mod」编辑页；原文件夹不会改；
3. 可改版本、简介、README，可上传封面（原封面缺失或比例不对时会要求换封面）；
4. 点 **校验**：扫描所有 `.gd`；
   - 联网/联机/外部程序类（`HTTPRequest`、`HTTPClient`、`WebSocket*`、`OS.execute/shell_open/create_process/kill`、`Steam.`、`Net.send`、`JavaScriptBridge`、`@rpc`、`load_resource_pack`、`ProjectSettings.save`）直接拦截；
   - 正常本地读写（`FileAccess`、`DirAccess`、`OS.get_environment`、`ResourceSaver`、`ProjectSettings.`、`ResourceLoader.load`）只提示，不拦截；
5. **导出 zip** 或 **一键上架**（没登录会先让你登录 GitHub，自动继续）。

## 已知限制（v0.2）

- 只支持 **球员** 和 **导入本地 mod**；**关卡工坊**（目标分/敌方阵容/规则）下一版做；
- 积木是“点击添加 + 行内编辑 + 上下移动”的积木栈（不是拖拽画布）；每个块是“条件 + 动作”，没有嵌套 if/循环/变量；
- 部分动作是否生效依赖当前球权/位置/是否发球者；高级脚本可写更复杂逻辑；
- 封面需要上传图片（自动裁 980 方形）；暂不自动生成封面；
- 高级脚本与积木不能双向同步：勾了高级脚本就以脚本为准；
- 导入本地 mod 只做“上架/封面/README/版本/校验”，不会反编译成积木；含联网/外部程序代码的 mod 会被拦截；
- 一键上架走 GitHub OAuth 设备码：Client ID 公开内置（`Ov23liIWJhXhxODRz357`，`scope=public_repo`），**不含 Client Secret**；玩家只需普通 GitHub 账号；没有账号按指南注册或只导出 zip；
- 市场建在 GitHub 上，**GitHub 账号绕不开**；无账号可导出 zip 找朋友/作者代上架；
- 未在真实 Steam 客户端里手动点完整浏览器授权流程；已验证：全部 31 动作与 21 条件生成脚本编译通过（含每帧事件）、设备码接口 200、导入+一键上架（种子登录态）创建/上传/更新仓库、校验、安装、导出、Getter 技能在 Stage 生效/Train 无效；完整授权流程需你第一次实际点一下。

## 文件/数据

- 项目：`user://BetterModMaker/projects/<目录>/project.json`（含封面 `cover.png`）
- 导出：`user://BetterModMaker/exports/<ID>_<版本>.zip`
- 备份：`user://BetterModMaker/backups/`（删除/覆盖旧 mod 前）
- 登录态：`user://BetterModMaker/account.json`（仅本机；退出登录会删除）
- 安装位置：`user://mods/<ID>/`

## 作者 / 版本

| 项 | 内容 |
|---|---|
| 名称 | 模组工坊（BetterModMaker） |
| 作者 | CPY |
| 版本 | 0.2.0 |
| 日期 | 2026-12-20 |
| 适配 | 赛博排球 0.70.3（0.70+） |

GitHub 注册指南（给玩家）：见本 mod 内 `BetterModMaker_GitHub注册指南.md`；游戏内点「没有 GitHub 账号？看这里！」也会显示。
