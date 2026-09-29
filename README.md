# EyeContact

> 「看一眼就爆炸。」

一个 Minecraft **26.2** 数据包：当实体与实体之间持续对视（或单方面持续注视）达到阈值时，
对视双方会触发惩罚。适用于整活地图、PVP 场景、多人服务器恶作剧。

- **包格式**：`min_format [90,1]` – `max_format 107` → 覆盖 26.1 ～ 26.2
- **依赖**：Bookshelf v4.1.0（`bs.view` / `bs.raycast` / `bs.hitbox` / `bs.load`，已内嵌，请勿修改）
- **命名空间**：自有逻辑全部位于 `.eyecontact`（约 22 个文件）；`bs.*` 为第三方库，不参与本项目维护

---

## 一、玩法与规则

### 1.1 三种对视

| 概念 | 含义 | 计分对象 |
|---|---|---|
| **单次注视**（mono） | 甲看向乙并持续一段时间 | 被看者计分（默认） |
| **对视**（contact） | 甲乙互相看着彼此 | 双方都计分 |
| **实体类型设置** | 规定「谁能被看」「谁能去看」 | 群体开关 |

### 1.2 计分

- `ect.timer` —— 单次注视累计分。被看者每 tick **+3**（正在举盾豁免时为 0），随后每 tick **−1**。
- `ect.contact` —— 对视累计分。每 tick **+3**(2026-09-25 由 +2 上调，与 mono 同速)，双方同时累积。
- 达到阈值后调用 `punishments/apply`，并把对应的计数器**清零**。

> 时长换算：两种模式每 tick 均净增 **+2**（累计 +3、衰减 −1），阈值 = 滑块秒数 × 40，
> 对两页滑块都精确成立（阈值 40 = 恰好 1 秒）。默认 `contact.timer` = 5（≈0.1 秒）是有意设置的灵敏档。

### 1.3 惩罚

| 编号 | 效果 | 状态 |
|---|---|---|
| `21` | 原地生成一只点燃的爬行者（`Fuse:0`, `ExplosionRadius:2`） | 已实现 |
| `22` | 「冻结一秒」 | **占位，未实现**（`say im not done`） |
| `23` | `damage @s 15 arrow by @n[tag=look]` | 已实现 |

惩罚编号 = `punishments/<n>.mcfunction` 的文件名后缀。新增档位只需加一个文件。

### 1.4 反向模式（mono.reverse）

- `0`（默认）：**被看者**计分（「谁被盯着看谁倒霉」）
- `1`：**注视者**计分（「谁乱看谁倒霉」）

---

## 二、怎么用

### 2.1 打开设置界面

```
/function .eyecontact:dialogs/open
```

`/reload` 后聊天栏也会出现一行可点击文本作为入口。

### 2.2 界面结构

```
总设置（第 0 层）
├── 全局最大视线距离（滑块 1–32）
├── 单次注视设置（第 1 层）
│   ├── 注视时长阈值（滑块）
│   ├── 惩罚种类（下拉单选项）
│   └── 是否反向作用（勾选框）
├── 对视设置（第 2 层）
│   ├── 注视时长阈值（滑块）
│   ├── 惩罚种类（下拉单选项）
│   └── 不同类型实体是否可对视（切换按钮）
├── 实体类型设置（第 3 层）
│   └── 10 个「可被看 / 可去注视」开关
├── 开始游戏 / 暂停游戏
└── 重置为默认
```

### 2.3 三条关键交互约定

1. **滑块的值不会实时生效**。对话框的输入控件只在**点击带该控件的动作按钮**时才回传，
   所以每个可调项下面都有自己的「应用」按钮。
2. **按 ESC = 放弃未提交的更改**。ESC 会走对话框的**默认退出行为**（即 `exit_action`
   那个按钮），而 `exit_action` 一次只带得动一条命令；要借它回传多项数据，
   命令权限必然超过 2、会弹确认框。所以本工程不把 `exit_action` 当数据通道——
   没点过「应用」的改动都不会落盘。
3. **子菜单的「应用」按钮就是重开本页**。点是之后界面原地刷新，控件对齐刚提交的值。

### 2.4 重置

主菜单的「重置为默认」按钮执行：

```mcfunction
data remove storage ect.settings init   # 抹掉初始化标记
dialog clear @a                         # 关闭所有玩家的界面
reload                                  # 重新执行 load，写回默认值
```

---

## 三、文件结构

```
eyecontact/
├── pack.mcmeta
├── README.md                      ← 本文件
├── docs/
│   ├── architecture.md            ← 架构与数据流
│   ├── commands.md                ← 命令与存储速查
│   └── dev-notes.md               ← 开发过程记录（贡献 / 教训 / 弯路）
└── data/
    ├── .eyecontact/               ← 自有命名空间
    │   ├── advancement/shield.json
    │   ├── function/
    │   │   ├── load.mcfunction    ← 计分板 / 默认设置 / 加载提示
    │   │   ├── tick.mcfunction    ← 主循环
    │   │   ├── reset.mcfunction
    │   │   ├── entity/            ← 射线检测与命中逻辑
    │   │   │   ├── to.mcfunction       排除判据 → 发出射线
    │   │   │   ├── react.mcfunction    按 reverse 分流
    │   │   │   ├── rfront.mcfunction   被看者侧命中
    │   │   │   ├── rreverse.mcfunction 注视者侧命中
    │   │   │   ├── back_ray.mcfunction 第二层射线（回看检测；范围读 contact.max_distance）
    │   │   │   └── contact.mcfunction  对视判定与计时（含 crosstags 同类校验）
    │   │   ├── punishments/       ← 21 / 22 / 23 + apply
    │   │   └── dialogs/           ← 全部界面逻辑
    │   └── tags/entity_type/mobs.json   ← 怪物类型标签
    ├── bs.hitbox/  bs.load/  bs.raycast/  bs.view/   ← 第三方库
    ├── load/                       ← 第三方加载框架
    └── minecraft/tags/function/    ← load / tick 挂载点
```

> `.vscode/` 与 `PERF-REVIEW.md`（开发期的性能评审批注）已列入 `.gitignore`，不随仓库分发。

---

## 四、验证

静态检查工具（不属于本仓库）：

```bash
python projects/minecraft/tools/dpverify/dpverify.py <datapack> --jar <26.2 jar>
```

它会检查：JSON 合法性、实体 ID 真实性、函数/标签引用完整性、宏 `$` 标记与 `with` 配对、
计分板目标定义 vs 使用、双空格、UTF-8 BOM 等「加载即错」类问题。

**结论：脚本能拦住绝大多数加载错误；行为语义仍需进游戏验证。**

### 4.1 游戏内单人验证配方（对视 / crosstags）

生物 AI 不可控，但对视只依赖**沿视线方向的射线**，用盔甲架可以稳定复现：

```mcfunction
# 面对面摆两只盔甲架（相距 2 格、中间无遮挡），Rotation 互相朝向对方
summon minecraft:armor_stand ~2 ~ ~ {Tags:["ect_a"],Rotation:[90f,0f]}
summon minecraft:armor_stand ~ ~ ~ {Tags:["ect_b"],Rotation:[-90f,0f]}
```

（`~2` 在 +X 方向，yaw 90 朝 −X、yaw −90 朝 +X，正好面对面；两只都在玩家
45 格内即可进入 ectgo 池。两只盔甲架都属 `#.eyecontact:mobs`，是**同类**。）

打开设置 → 开始游戏后：

1. **默认 crosstags=1**：默认对视阈值 5（≈0.25 秒），几 tick 内其中一只脚下应生成
   爬行者；`/scoreboard players get @e[tag=ect_a] ect.contact` 应逐 tick 上涨。
2. **设置页切「不同类型实体：不可对视」（crosstags=0）**：两只同类盔甲架**仍应**
   累计/触发——这是 crosstags 修复的主验收项。
3. **跨类对照（crosstags=0）**：玩家自己注视其中一只（把该盔甲架 Rotation 设成朝向
   玩家），双方的 `ect.contact` 都应保持 0。注意盔甲架的 `ect.timer` 仍会因 mono
   涨分、约 2 秒后触发单次注视惩罚——这是正常现象，看 contact 分数区分。

---

## 五、已知问题

| 项 | 说明 |
|---|---|
| `punishments/22` | 占位实现（`say im not done`），菜单里显示为「§8待开发」 |
| 半径 45 | `tick.mcfunction` 的标记半径是 45，而配置里的 `global_max_distance` 默认 32 |
| 性能 | 每实体每 tick 一次 Bookshelf 射线检测是主要开销，详见 `docs/dev-notes.md` |

---

## 致谢

- **作者**：豆子ExyDoge
- **依赖**：[Bookshelf](https://docs.mcbookshelf.dev/)（`bs.view` / `bs.raycast` / `bs.hitbox`）
- **开发协助**：AI 结对（deepseek-v4 系列），开发过程见 `docs/dev-notes.md`
