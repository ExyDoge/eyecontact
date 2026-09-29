# 架构与数据流

本文说明 eyecontact 的运行时结构：数据存在哪、每 tick 做什么、界面怎么把玩家操作写回配置。

---

## 一、三层数据

| 层 | 位置 | 作用 | 谁写 |
|---|---|---|---|
| **配置层** | `storage ect.settings` | 真实生效的配置 | `load.mcfunction`（默认值）、`apply_*`、`route_toggle` |
| **快照层** | `storage ect.ui.input` | 打开界面时的配置副本，供对话框宏内插 | `open*`（每层各建一份） |
| **暂存层** | `storage ect.ui`（非 input） | 跨步骤传递的值（`pending` / `output` / `apply`） | 界面路由函数 |

**为什么要有快照层**：`/dialog show` 的 SNBT 是用宏一次性拼出来的。宏只能把字符串替换进模板，
所以控件要显示的初始值必须先落到 storage 里一个**确定的路径**，宏再去读它。
直接读 `ect.settings` 也能做到，但那样「界面显示」与「配置生效」就绑死了，
而「必须按『应用』才落盘」的机制（见下）需要两者分离。

---

## 二、计分板（18 个目标）

### 2.1 业务计数器（dummy）

| 目标 | 含义 |
|---|---|
| `ect.timer` | 单次注视累计分 |
| `ect.contact` | 对视累计分 |
| `ect.distance` | 假玩家 `#ect_distance` 保存「上次提交的全局最大距离」，用于滑块默认值 |
| `ect.cur.ui` | **当前所在层级**：0=主菜单 1=单次注视 2=对视 3=实体类型 |

### 2.2 事件通道（trigger）

四个 trigger 目标都是**一次性**的：函数每 tick 收尾会把它们全部 `enable` 回来。

| 目标 | 携带什么 |
|---|---|
| `ect.ui.trigger` | 状态码：1 开始/暂停 · 2 单次注视 · 3 对视 · 4 实体类型 · 5 返回 · 6 关闭 · 7 切换语言 |
| `ect.timer.trigger` | 滑块提交的分数（消费时 `int 40` 缩放） |
| `ect.settings.trigger` | 设置项编号（见 §四 的编号表） |
| `ect.distance.trigger` | 滑块提交的全局最大距离 |

> **为什么不用带参数的 `/trigger`**：`trigger` 一次只能携带一个整数。
> 多个设置项共用一个通道，靠**编号空间**区分（`21..23` 是惩罚，`41..42` 是对视跨类型，等等）。

---

## 三、每 tick 主循环

`tick.mcfunction` 的顺序（**顺序即语义**）：

```
1. consume_triggers          ← 先于 start 闸门，界面在未开始时也能用
2. if start == false → return
3. as @a at @s: 给 45 格内实体打 ectgo（注视目标池）
4. as @e[tag=ectgo]: ect.timer -= 1, ect.contact -= 1
5. 夹到 0
6. advancement 补 shield 标签
7. as @e[tag=ectgo] at @s → entity/to with storage minecraft:ect.settings
8. 清标签 / 撤销 advancement
```

第 7 步的射线检测会**反向**给被看者加分或调用惩罚，所以计分实际发生在 `entity/r*` 里。

### 射线链路

```
entity/to          排除判据 → tag look → bs.view:as_aimed_entity → entity/react
                   （第一层射线，范围 = global_max_distance）
entity/react       mono.reverse ? rreverse : rfront
entity/rfront      被看者，+3 ect.timer；随后 → entity/back_ray
entity/rreverse    注视者，+3 ect.timer；随后 → entity/back_ray
entity/back_ray    第二层射线：被看者回看检测，范围 = contact.max_distance；
                   用 ectwatched 临时标签括号标出被看者，供 contact 引用
entity/contact     crosstags 同类校验 → @s（注视者）+3 ect.contact
```

「双方都计分」是两条链路**各记各的**：E 的链路以 `@s=E` 给 E 加，H 的链路以
`@s=H` 给 H 加；单个实体净 +2/tick（+3 累计 − 1 衰减），与 mono 同速——
滑块「阈值 = 秒 × 40」的换算对两页都成立。

两者达到各自阈值后调用：

```mcfunction
function .eyecontact:punishments/apply with storage ect.settings mono    # 或 contact
```

`apply.mcfunction` 用两个宏：

```mcfunction
$scoreboard players set @s ect.$(key) 0      # key = 'timer' 或 'contact'
$function .eyecontact:punishments/$(punish)  # punish = 21 / 22 / 23
```

**一个文件同时服务两条链路**，靠 `with storage` 传入不同的复合标签。

---

## 四、界面路由

### 4.1 状态码表（`ect.ui.trigger`）

| 码 | 动作 | 结果 |
|---|---|---|
| 1 | 开始 / 暂停 | `route_toggle` 翻转 `start`，再重新打开主菜单 |
| 2 | 打开单次注视页 | `open_mono` |
| 3 | 打开对视页 | `open_contact` |
| 4 | 打开实体类型页 | `open_entity` |
| 5 | 返回主设置 | `open` |
| 6 | 关闭 | `route_close`（先落盘再 `/dialog clear @s`） |
| 7 | 切换语言 | `lang/toggle`：翻转 `ect.settings.lang` → `lang/select` 拷树 → 按层级标记重开当前页 |

**子菜单的「应用」按钮复用打开它的码（2/3/4）** —— 界面原地重开一次即刷新。
「返回」单独用 5；7 是语言切换（2026-09-25 起），8/9 留空。

### 4.2 设置项编号表（`ect.settings.trigger`）

> ⚠️ **跨文件契约**：`load.mcfunction` 的注释、各 `open_*` / `*_settings` 里的按钮命令、
> `apply_entity.mcfunction` 的分支，三处必须同改。

| 编号 | 字段 | 含义 |
|---|---|---|
| 1 / 2 | `mono.toplayer` | 玩家能否被看：关 / 开 |
| 3 / 4 | `mono.toitems` | 物品能否被看 |
| 5 / 6 | `mono.tomobs` | 怪物能否被看 |
| 7 / 8 | `mono.tononmobs` | 其他生物能否被看 |
| 9 / 10 | `mono.playerto` | 玩家能否去看 |
| 11 / 12 | `mono.itemsto` | 物品能否去看 |
| 13 / 14 | `mono.mobsto` | 怪物能否去看 |
| 15 / 16 | `mono.nonmobsto` | 其他生物能否去看 |
| 17 / 18 | `mono.reverse` | 反向：关 / 开 |
| 19 / 20 | `mono.shield` | 举盾豁免：关 / 开 |
| 21 / 22 / 23 | `mono.punish` | 惩罚种类 |
| 41 / 42 | `contact.crosstags` | 跨类型实体能否对视：关 / 开 |

**接口范围是刻意的**：消费者只读 `0..`（timer）、`21..23`（punish）、
`1..20` 与 `41..42`（实体开关）。**范围外的值既不读也不清**，留给未来接口。

### 4.3 消费顺序

`consume_triggers.mcfunction` 内部：

```
① 距离通道   → apply_distance
② timer 通道 → ect.ui.input.timer
③ 编号通道   → apply_entity / ect.ui.input.punish
④ sync_cur_ui   ← 先落盘
⑤ 状态码分派   ← 再重开界面（读得到刚写的刷新码）
⑥ ui.trigger 清零
⑦ 四个 trigger 全部 enable
```

**④ 必须在 ⑤ 之前**：分派段会读状态码，如果先清零就什么都读不到。
`apply_entity` 结尾写的刷新码正是靠这个顺序被 ⑤ 消费掉的。

---

## 五、两个核心技法

### 5.1 宏桥接（next_key）

**问题**：主菜单的 SNBT 是 static 的字符串（写在函数文件里的宏行）。
但滑块 `initial` 需要一个**随玩家变化的数值**，而 `/dialog show` 的 `dynamic/run_command`
要求 template 中必须存在与 inputs 同名的 `$(KEY)`——直接往 static SNBT 里塞宏参数，
参数不存在时会报 `No variables in macro`，整个界面不显示。

**解法**：在 static SNBT 里写一个**

```
settings.mcfunction:   inputs:[..., {..., initial:"$(max_distance)"}]   ← 宏行，SNBT 里留坑
open.mcfunction:       data modify storage ect.ui input.next_key set value '$(max_distance)'
                       ↑ 普通命令（无 $ 前缀），把「要填的字面量」预先算好
settings.mcfunction:   next_key:"$(next_key)"                          ← 同一宏行里的桥接字段
```

外层宏先把 `$(next_key)` 替换成字面量 `$(max_distance)`，于是 SNBT 里就有了
对话框需要的变量名；对话框再把 `$(max_distance)` 替换成实际数值。

**要点**：桥接行本身**不能加 `$` 前缀**，否则它自己先被展开，就得不到字面量了。

### 5.2 拼接字符串

**问题**：下拉单选项（`single_option`）的选项列表、以及**当前选中哪一项**，
都必须随玩家配置变化。但 `inputs` 是宏行的一部分，宏只能做一次文本替换。

**解法**：把整个控件的 SNBT 片段**存成一个字符串**：

```mcfunction
# i18n 后片段统一放在字符串表里（ect.lang cur.*，按语言各存一份），open_* 按当前状态取用：
execute if data storage ect.ui input{cur_punish:21} run data modify storage ect.ui input.cur_punish set from storage ect.lang cur.common.punish_21
```

然后宏行里写 `inputs:[$(cur_punish), ...]`。

**为什么必须存成字符串**：`§`、引号、逗号都包在字符串里，词法不与外层 SNBT 冲突。

**显示当前值的手法**：把当前项排到 `options[0]`。Minecraft 文档明确：
`single_option` 默认选中第一项，因此不需要 `initial:true`，也就能随配置变化。

---

## 六、字符串表（i18n）

**问题**：数据包不能自带语言文件（`assets/lang/` 只属于资源包），也读不到玩家的客户端语言，
所以纯数据包做不到「跟随客户端语言」。能做的是把语言做成包内设置。

**结构**：`storage ect.lang = {zh:{…}, en:{…}, cur:{…}}`，每个语言一棵树、按界面分子树
（`common` / `settings` / `mono` / `contact` / `entity` / `load` / `punish21`）。

```
lang/zh.mcfunction   每次 /reload 重写 zh 树（改文案只动这里，reload 即生效）
lang/en.mcfunction   同上，en 树；与 zh 必须键位一一对应
lang/select          按 ect.settings.lang 把 zh 或 en 整树拷进 cur（load 与 toggle 都调它）
lang/toggle          状态码 7：翻转 lang → select → 按 ect.cur.ui 重开当前页
```

**数据流**（与快照层同构）：语言分支只在 select 里发生一次，下游全部语言无关——
`open_*` 把对应子树 `merge from storage ect.lang cur.<页>` 进快照，
`*_settings.mcfunction` 的宏行用 `$(t_*)` 取用；状态片段（§5.2）也存进表里，
`open_*` 按状态 `set from` 取用。

**为什么下游不需要感知语言**：语言维度在「选树」这一步就消化掉了，加第三种语言
= 复制一棵树 + toggle/select 各加一个分支，界面文件一行不改。

**键位契约**：`zh` / `en` 两棵树必须键位完全一致——select 是整树替换，
缺一个键，该语言下那个界面的宏行就会因「宏变量无值」整体失效、界面不显示。

**字符串规则**（详见 `lang/zh.mcfunction` 头注）：
- 所有值都是双引号 SNBT 字符串，片段内的结构性引号写 `\"`，除此之外不需要转义；
- `t_*` 文本会被宏原样拼进对话框 SNBT：换行必须写成 `\\n`（存两个字符，由
  /dialog 的解析器转成真换行），不得出现裸 `"` 和 `$(` 序列；
- `punish21.name`、`load.open_hint` 不走宏拼接（data modify / `{nbt}` 组件直读），不受上述限制。

**重置行为**：`reset` 删掉 `init` 标记 → load 重跑默认值，语言也回到默认中文（属于「重置为默认」的一部分）。
