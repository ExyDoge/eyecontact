# 命令与存储速查

面向维护者：怎么查当前状态、怎么手改配置、怎么定位一个开关为什么没生效。

---

## 一、入口命令

```mcfunction
# 打开设置界面（所有玩家的界面各自独立）
/function .eyecontact:dialogs/open

# 重置为默认（删初始化标记 → 关界面 → reload）
/function .eyecontact:reset

# 手动跑一次配置同步（把 ect.ui.input 的暂存值落盘到 ect.settings）
/function .eyecontact:dialogs/sync_cur_ui
```

> `/dialog` 本身的权限等级是 2，所以界面**只**在 `open` 里调用一次；
> 界面内的所有按钮一律走 `/trigger`（玩家自带权限，不会弹二次确认框）。

---

## 二、查看当前配置

```mcfunction
# 整个配置树
/data get storage ect.settings

# 单看某一项
/data get storage ect.settings mono.timer
/data get storage ect.settings mono.punish
/data get storage ect.settings mono.reverse
/data get storage ect.settings mono.max_distance
/data get storage ect.settings contact.max_distance
/data get storage ect.settings contact.crosstags
/data get storage ect.settings global_max_distance
/data get storage ect.settings start

# 界面快照（打开界面时的配置副本）
/data get storage ect.ui
/data get storage ect.ui input

# 字符串表（当前语言的那棵树）
/data get storage ect.lang cur
```

## 三、手改配置

```mcfunction
# 改单次注视阈值
/data modify storage ect.settings mono.timer set value 120

# 改惩罚种类（21 爆炸 / 22 占位 / 23 伤害）
/data modify storage ect.settings mono.punish set value 23

# 反向模式（谁被惩罚）
/data modify storage ect.settings mono.reverse set value 1

# 对视跨类型开关
/data modify storage ect.settings contact.crosstags set value 0

# 全局最大距离
/data modify storage ect.settings global_max_distance set value 64

# 开始 / 暂停
/data modify storage ect.settings start set value true

# 切换语言（zh / en；界面里的「语言 / Language」按钮做的是同一件事）
/data modify storage ect.settings lang set value "en"
/function .eyecontact:lang/select
```

> 手改之后如果界面正开着，**界面上的显示不会立刻变**——需要重新打开一次界面。
> 配置本身立即生效（`tick` 每 tick 都读 `ect.settings`）。
> 改 `lang` 后必须手动跑一次 `lang/select`（按钮路径会自动跑），再重开界面。

---

## 四、查看计分板

```mcfunction
# 单个玩家
/scoreboard players get @s ect.timer
/scoreboard players get @s ect.contact
/scoreboard players get @s ect.distance
/scoreboard players get @s ect.cur.ui

# 全部玩家
/scoreboard players list @a

# 某个目标的全部持有者
/scoreboard players list *        # 需要点开列表

# 手动清分（调试用）
/scoreboard players set @s ect.timer 0
/scoreboard players set @s ect.contact 0
```

### 调试用：直接触发一条链路

```mcfunction
# 模拟「按了开始/暂停」
/scoreboard players set @s ect.ui.trigger 1

# 模拟「打开单次注视页」
/scoreboard players set @s ect.ui.trigger 2

# 模拟「点了编号 17 的开关」（reverse = 关）
/scoreboard players set @s ect.settings.trigger 17

# 模拟「滑块提交 1 秒」（阈值变为 40 分 = 恰好 1 秒）
/scoreboard players set @s ect.timer.trigger 1

# 模拟「切换语言」（zh ↔ en，并重开当前页）
/scoreboard players set @s ect.ui.trigger 7
```

> **注意**：trigger 目标必须在 `enable` 状态才收分。
> 正常运行时每 tick 收尾会重新 enable，所以直接在游戏里敲 `set` 是有效的；
> 但如果某个函数中途 `return` 了，可能停留到下一 tick 才被消费。

---

## 五、计分板目标总表（18 个）

| 目标 | 类型 | 谁在用 |
|---|---|---|
| `ect.timer` | dummy | 被看者的注视累计分 |
| `ect.contact` | dummy | 对视累计分 |
| `ect.distance` | dummy | `#ect_distance` 存上次提交的全局距离 |
| `ect.cur.ui` | dummy | 当前层级 0/1/2/3 |
| `ect.ui.trigger` | trigger | 状态码 1–7（7 = 切换语言） |
| `ect.settings.trigger` | trigger | 设置项编号（§6 表） |
| `ect.timer.trigger` | trigger | 滑块提交的秒数（×40 后落盘为阈值） |
| `ect.distance.trigger` | trigger | 滑块提交的距离 |
| `load.status` / `bs.*` 若干 | — | 第三方（Bookshelf / load 框架） |

---

## 六、编号表（跨文件契约）

改任何一项都要**同时**改这三处：

1. `load.mcfunction` 的注释表
2. 对应 `*_settings.mcfunction` 里按钮的 `/trigger ... set <编号>`
3. `apply_entity.mcfunction` / `consume_triggers.mcfunction` 的分支

| 编号 | 字段 | 编号 | 字段 |
|---|---|---|---|
| 1 / 2 | `toplayer` | 11 / 12 | `itemsto` |
| 3 / 4 | `toitems` | 13 / 14 | `mobsto` |
| 5 / 6 | `tomobs` | 15 / 16 | `nonmobsto` |
| 7 / 8 | `tononmobs` | 17 / 18 | `reverse` |
| 9 / 10 | `playerto` | 19 / 20 | `shield` |
| | | 21 / 22 / 23 | `punish` |
| | | 41 / 42 | `crosstags`(contact) |

**奇数 = 关(0)，偶数 = 开(1)**；惩罚是三个独立编号。

---

## 七、排查清单

| 症状 | 先查这里 |
|---|---|
| 界面不显示 | `/dialog` 是否权限不足；`settings.mcfunction` 宏行里 `$(变量)` 是否都有对应 inputs 键 |
| 按了按钮没反应 | `ect.ui.trigger` 是否处于 enable；状态码是否被前面的 `return` 吃掉 |
| 开关点了没落盘 | `ect.settings.trigger` 编号是否在 `1..20 / 41..42` 内；`apply_entity` 是否有对应分支 |
| 滑块不生效 | 按了「应用」没有？滑块**不会**实时生效 |
| 改了没保存 | 按了 ESC？ESC 走的是 `exit_action`（默认退出行为），本工程不把它当数据通道，等于放弃未点「应用」的改动 |
| 整个函数不加载 | 查双空格、UTF-8 BOM、行首 `$` 但无 `$(变量)` |
| 计分不动 | `ect.settings.start` 是不是 `false`（`tick` 会在 start 为假时 return） |
| 对视不累计（crosstags=0 时） | 注视者与被看者是否同类（玩家 / 物品 / 怪物标签 / 其他，见 `entity/contact` 头注） |
| 面板「开始游戏」点了没变红 | `route_toggle` 里的时序：必须用中间变量承接，不能两条互补 `if` 相邻 |
| 界面文字变回另一种语言 / 文案改了没生效 | `ect.settings.lang` 是什么；改过 lang 树后有没有 `/reload`（zh/en 每次 load 重写） |
| 某个界面整页不显示（只在该语言下） | `lang/zh` 与 `lang/en` 键位是否一一对应：缺键的那棵树会让宏行整体失效 |

---

## 八、静态检查

```bash
python projects/minecraft/tools/dpverify/dpverify.py <datapack> --jar <26.2 jar>
```

它按「加载即错」优先：JSON 合法性、实体 ID 真实性、函数/标签引用、宏 `$` 与 `with` 配对、
计分板目标定义 vs 使用、双空格、UTF-8 BOM。
**脚本过 ≠ 行为对**：语义（时序、状态码路由）仍要进游戏点一遍。
