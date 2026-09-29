# 开发过程记录（贡献 / 教训 / 弯路）

本文记录 eyecontact 从「已有一堆手写功能函数」到「带完整游戏内设置界面」这一段的开发过程。
目标不是复述代码，而是把**踩过的坑**和**为什么这么设计**留下来，避免后来者（包括未来的我们）重走一遍。

---

## 一、我们做了什么

原包（`9772c49 baseline`，443 文件）已有一套可用的注视/对视判定与惩罚逻辑，
但**没有任何游戏内配置入口**——想改阈值只能手敲 `/data modify`。

本项目在其上补了：

1. **完整的游戏内设置界面**（总设置 + 单次注视 + 对视 + 实体类型三层），
   全部用原版 `/dialog` 实现，零资源包依赖。
2. **一套界面 ↔ 配置的同步机制**（快照 / 暂存 / 必须按「应用」才落盘），
   使「滑块不实时生效」「没点『应用』就不落盘」成为自然结果而不是额外补丁。
3. **两个核心技法**：宏桥接（让 static 主菜单拿到动态初值）、
   拼接字符串（让下拉框的选项与当前值随配置变化）。
4. **接口范围的显式框定**（哪些编号被消费、哪些留给未来），
   把「跨文件契约」变成可维护的东西。

---

## 二、Minecraft 命令语义：一定会踩的坑

### 2.1 `execute as` 不改执行位置

```mcfunction
# ✘ 错误：位置仍在函数调用点
execute as @a run function ...
# ✔ 正确：as 只换执行者，位置要另用 at
execute as @a at @s run function ...
```

**代价**：曾把 `at @s` 当成冗余删掉，整个包静默失效（选区全落在地图出生点）。
用户原话：「实际上执行 execute as @a 的执行位置仍然是世界出生点，因此 at @s 是必要的」。

### 2.2 `execute if data` 的语法陷阱

```mcfunction
# ✔ 唯一正确形式
execute if data storage ect.settings {mono:{crosstags:0}}
# ✘ 没有 value 字段这回事
execute if data ... input.value
# ✘ if data 不支持数值范围，{x:2..} 非法
execute if data ... {x:2..}
```

需要范围判断时用 predicate + number provider，或者拆成多个 `matches` 条件。

### 2.3 双空格会让**整个函数**不加载

Minecraft 命令按**单个空格**分词。连续两个空格会产生一个空参数，
后果不是「坏掉那一行」，而是**整个 `.mcfunction` 无法解析**：
不进补全列表、不报具体哪一行、该函数内所有命令都不执行。

```mcfunction
# ✘ 两个空格
execute if data storage ect.settings {start:true}  run data modify ...
```

**这个坑我们踩了两次。** 症状极隐蔽：表现为「按了暂停，按钮文字没变回开始游戏」，
看起来像逻辑错误，实际是文件根本没加载。

> `dpverify` 为此新增了 `SPACE-DOUBLE` 检查（按逻辑行拼接续行后，找引号外的连续空格）。

### 2.4 UTF-8 BOM 会让文件不被识别

带 BOM 的 `.mcfunction` 整份不被游戏读取，内容完全正确也不生效。
`dpverify` 的 `ENCODING-BOM` 检查专门盯这个。

### 2.5 无分数 ≠ 0：它是 NaN，任何 `matches` 都返回 false

**玩家没有某个计分项时，分数不是 0。** 它在比较里等价于 NaN——
`matches 0..`、`matches ..0`、`matches 0` **全部返回 false**。

```mcfunction
# 新玩家没有 ect.settings.trigger 分数时，这一条不会执行（不是「当成 0 执行」）
execute as @a if score @s ect.settings.trigger matches 0.. run ...
```

**后果**：判据只对**被明确赋过值的玩家**成立。

- 不能靠「新玩家没分数，自然等于 0」来兜底：默认状态必须是一个**真实存在的数值**，
  要么由 `load` 初始化，要么由消费端每 tick 无条件重置写入。
- 也不能反过来把「没分数」当成「关」：`unless score ... matches 0..` 对无分数者同样为 false，
  守卫会**静默不生效**——不报错，也什么都不做。

**本工程的解法**：所有 trigger 目标都由消费端每 tick **无条件重置**为一个哨兵值
（`ect.timer.trigger` → `-1`；`ect.settings.trigger` / `ect.ui.trigger` → `0`），
于是「没有提交」和「提交了恰好等于哨兵的值」不会混淆。

### 2.6 时序：互补条件不能相邻

```mcfunction
# ✘ 永远切不动：第二条看到的是第一条改过的状态
execute if data storage ect.settings {start:true} run data merge storage ect.settings {start:false}
execute if data storage ect.settings {start:false} run data merge storage ect.settings {start:true}
```

`execute if` 是**逐条求值**的，前半段改了数据，后半段立刻就看见了。

**解法**：用中间变量承接后统一落地（用户给的写法）：

```mcfunction
execute if data storage ect.settings {start:true}  run data merge storage ect.ui {output:false}
execute if data storage ect.settings {start:false} run data merge storage ect.ui {output:true}
data modify storage ect.settings start set from storage ect.ui output
```

等价写法：`execute store success storage ... out.run1 run data merge ...`，再据 `run1` 判断。

> 同一类坑还出现在「刷新码」上：`apply_entity` 结尾写的 `ect.ui.trigger` 刷新码，
> 必须**先被分派段读到**，再在最后无条件清零。
> 曾误判「被清零覆盖所以不刷新」，实际顺序是：apply_entity 执行到底 → 写刷新码 →
> 分派段读它 → 最后才清零。**清零不能提到分派之前。**

### 2.7 `with storage` 的两条前提：只对宏函数有效 + 必须是复合标签

`with storage` **只对宏函数（带 `$` 行的函数）有意义**。对普通函数传参毫无意义，
还会白白增加一次数据传递的成本，并且误导后来人以为那里有接口。

```mcfunction
# ✔ 复合标签 → 宏能取到 $(count)，因为键值对才是宏能用的东西
function .eyecontact:x with storage ect.ui input
# ✘ 裸标量 → 宏取不到 $(count)
function .eyecontact:x with storage ect.ui input.count
```

> 一句话：**宏的传入层必须是复合标签**，这样才能用里面的键值对做事。

### 2.8 宏引用只认顶层键：没有点路径

宏行里的 `$(KEY)` 只能引用参数表**顶层**的键，键名字符限定 `a-z A-Z 0-9 _`——
`$(contact.max_distance)` 这种写法**不存在**，宏也没有「沿路径嵌套取值」的语法。
（来源：https://minecraft.wiki/w/Function_(Java_Edition)#Macros ；Bookshelf 全库也只用顶层键，可作旁证。）

所以「一个函数要同时用两个 compound 里的值」只有一个干净解法：
**为另一个来源新建一个一行宏函数**，用 `with storage` 指向那个 compound。
实体链路的 `entity/back_ray` 就是这么来的：rfront/rreverse 的参数表是 mono
compound（阈值检查要 `$(timer)`），而第二层射线的范围必须读 `contact.max_distance`，
于是把第二层射线拆进 back_ray，单独 `with storage ect.settings contact`。

> 连带的架构事实：`apply_distance` 写入的三个距离里，`mono.max_distance` 现在
> **没有任何消费者**（第一层射线读 `global_max_distance`，第二层读
> `contact.max_distance`）；保留写入是为了将来给第一层做分模式限距，否则可删。

### 2.9 `@n` 不排除执行者自己

`@n` 就是 `@e[sort=nearest,limit=1]`，**完全可以选中 `@s` 自己**——选择器没有任何
「排除执行者」的隐含规则。因此 `@n[tag=ectgo,distance=0..0]` 在注视者的执行位置上
找到的是注视者自己（注视者必然有 ectgo：只有带 ectgo 的实体才会跑 `entity/to`），
而不是当初注释里想象的被看者。

> crosstags 守卫第一版就死在这上面：头注声称「注视者无 ectgo、二者互斥、
> `@n` 会排除执行者」，三条全不成立，守卫实际拿到的是「自己 vs 自己」。
> 要在同一条命令里同时指代两个实体，可靠的做法是给其中一方打**临时标签**
> （现在由 `entity/back_ray` 用 `ectwatched` 括号完成）。

---

## 三、`/dialog` 的硬性约束

### 3.1 一切「点击执行命令」都只能带一条命令

这条限制**不只属于** `dynamic/run_command`：所有让玩家点击后执行命令的载体——
文本组件的 `click_event`、dialog 的 `run_command` 与 `dynamic/run_command`——
都只能带**一行**命令。

```mcfunction
# ✘ 第二行会被当聊天内容，弹出「命令无法识别」确认框
template: "...set $(next_key)\n/trigger ect.ui.trigger set 6"
```

用 `/` 拼成同一行**也不被识别**。一个按钮要干两件事时，只能用一条命令，
其余动作交给「消费 trigger 的函数」在下一 tick 完成。

### 3.2 主菜单必须保持 static

想用「点按钮写 trigger → 函数 `/dialog show`」绕开 3.1，等于整个菜单由 dynamic 驱动。
但**打开菜单这个动作本身没有可用的输入控件值**；且 static 的 `/dialog show` 里
引用当时不存在的宏参数，失败即 `No variables in macro`、整个界面不显示，极难排查。

**结论**：主菜单 static，按钮一律 `/trigger` 回传。

### 3.3 template 必须含与 inputs 同名的 `$(KEY)`

`/dialog show` 的 `dynamic/run_command` 里，template 必须存在至少一个 `$(KEY)`，
且 `KEY` 与 `inputs` 里的 key 同名，否则报 `No variables in macro`。

这就是**宏桥接**存在的理由（见 §四）。

### 3.4 宏行会吃掉所有 `$(KEY)`

一行里只要带 `$` 前缀，该行**所有** `$(KEY)` 都会被替换掉。
所以「让外层留下一个 `$(max_distance)` 给对话框」需要桥接字段：

```mcfunction
settings.mcfunction:  inputs:[..., {..., initial:"$(max_distance)"}]   # 宏行，SNBT 里留坑
open.mcfunction:      data modify storage ect.ui input.next_key set value '$(max_distance)'
                      # ↑ 普通命令（无 $ 前缀），把要填的字面量预先算好
settings.mcfunction:  next_key:"$(next_key)"                          # 同一宏行里的桥接字段
```

外层宏把 `$(next_key)` 换成字面量 `$(max_distance)`；对话框再把它换成实际数值。

**桥接行不能加 `$` 前缀**，否则它自己先展开，就得不到字面量了。

### 3.5 `exit_action` / `after_action` / `pause` 三者的关系

关键前提：**空操作也算「完成了操作」**。由此推出：

- `exit_action` 可以留成**空操作**，配合 `after_action:"close"`，点一下就把对话框关掉
  ——这是最省事的关闭写法。
- 但如果 `after_action:"none"`，为避免界面关不掉，必须同时写 `pause:false`。
- 万一对话框卡死：退出并重进游戏即可取消它的显示。

**本工程为什么不用这条捷径**：关闭前还要把待提交的设置落盘（见 §五），
所以关闭走状态码 6 + 消费函数里的 `/dialog clear @s`，让关闭也过一遍自己的逻辑。

### 3.6 权限等级 2 会弹二次确认

`/dialog` 是 oplevel 2。放在动作按钮里，非 op 玩家会弹确认框。
**因此界面内所有交互一律走 `/trigger`**（trigger 目标玩家自带权限）。

### 3.7 输入控件能提交什么值

| 控件 | 提交值 | 能否携带任意字符串 |
|---|---|---|
| `boolean` | `on_true` / `on_false` | ✅ 可以写编号 |
| `single_option` | `options[].id` | ✅ 可以写编号 |
| `number_range` | 数值（整数不带小数点） | ❌ 只有数 |
| `text` | 字符串 | — |

**这是「mono 页走快照 / entity 页直接落盘」双路径的根因**：
滑块没有地方挂编号，只能绕 `/trigger ect.timer.trigger set $(next_timer)` 走计分板——
值先写成 `ect.ui.input`，再由 `sync_cur_ui` 分派给 `apply_mono`；
实体页用 boolean 能把编号当字符串直接写进 `ect.settings.trigger`，
由 `consume_triggers` 在同一 tick 里 `apply_entity` 掉。
**两条路径都是「点了按钮才落盘」**，区别只在中间过不过一层快照。

**另一个前提**：`input` 控件**自身没有 action 字段**，它只能接受值。
要把输入值传出去，必须让**框尾（footer）的 action** 用 `dynamic/run_command` 去读它
（template 里的 `$(KEY)` 与 inputs 的 key 同名，见 3.3）。

**推论**：如果参数取值是**有限确定**的，除非有排版上的需求，
最方便的做法是干脆不放输入控件，直接**用框尾的动作按钮 + 点击切换**。

### 3.8 排版权限：input 间隙统一，按钮 xy 只能靠资源包

- 所有 `input` 控件的间隙是**统一**的，无法在其中插入不同间隔。
- 冷知识（本项目暂时用不上）：想在原版里改按钮的 xy 位置，需要**资源包 + 负空格**配合，
  过于麻烦。除非有特定需求，否则不考虑；真要做可以找支持库辅助。
  - 香草图书馆（原版模组常用前置库索引）：
    <https://vanillalibrary.mcfpp.top/datapack-index/index/%E5%89%8D%E8%A8%80.html>
  - Bookshelf：<https://docs.mcbookshelf.dev/en/latest/>

---

## 四、两个核心技法详解

### 4.1 宏桥接（next_key）

**问题**：static SNBT 里需要一个随玩家变化的初值。

**解法**：用「普通命令行」把一个**字面量字符串** `'$(max_distance)'` 预先写进 storage，
再在宏行里用 `next_key:"$(next_key)"` 承接，外层宏替换后恰好留下对话框需要的 `$(max_distance)`。

**为什么绕**：宏只能做一次文本替换；要让「待填的变量名」本身成为可替换对象，
就得先把它的**字面形式**存起来。这是「两级展开」。

### 4.2 拼接字符串

**问题**：下拉框的选项列表、以及当前选中项，都要随配置变化，但宏只能替换一次。

**解法**：把整个控件的 SNBT 片段存成**字符串**：

```mcfunction
execute if data storage ect.ui input{cur_punish:21} run data merge storage ect.ui {input:{cur_punish:'{type:"minecraft:single_option",key:"punish",label:"§f惩罚种类",options:[{id:"21",display:"原地爆炸"},…]}'}}
```

宏行写 `inputs:[$(cur_punish), ...]` 内插。

**为什么必须存字符串**：`§`、引号、逗号都包在字符串里，词法不与外层 SNBT 冲突。

**显示当前值的手法**：把当前项排到 `options[0]`——文档明确 `single_option` 默认选中第一项，
省掉 `initial:true`，也就跟着配置变化了。

**用户对它的定位**（原话）：
> 「解决了我们需要对这个框尾的 static run_command 做动态变化的问题……
> 在这个我们已经良好定义接口，只需要按键切换的框尾里，直接点一下就切换是最方便的。」

---

## 五、架构决策

### 5.1 快照 / 暂存 /「延迟落盘」

> **术语澄清（2026-09-23，用户原话）**：「延迟落盘」指的是
> **玩家必须要按应用按钮才会同步数据**，
> 而不是说**按了应用之后按 ESC 可以回撤更改**。

- 打开子菜单只把配置**拷一份**到 `ect.ui.input`（快照）。
- 控件自身的值**不会**自动进快照——输入控件没有 action 字段，只有框尾的动作按钮
  （点「应用」）才会把值读出来写成 `ect.ui.input.*`。**这就是「延迟」的全部含义。**
- 从快照写进 `ect.settings` 的是 `sync_cur_ui`，按 `ect.cur.ui` 分派到 `apply_*`。
  它由 `tick` → `consume_triggers` **每 tick 无条件**调用，所以按「应用」的
  **那一 tick** 值就进 `ect.settings` 了——没有「离开子菜单才写」这回事。

**为什么**：滑块提交有多条链路（mono / contact / entity），统一由 `sync_cur_ui`
按层分派，可以避免「半改状态」，以后加一层也不用动消费端。

**关于 ESC（这里曾经写错，特此更正）**：ESC **不是**「什么都不执行」——
它会走对话框的**默认退出行为**，也就是 `exit_action` 那个按钮
（`confirmation` 类型是它的 no 按钮，`multi_action` / `dialog_list` /
`server_list` 是各自的 `exit_action` 按钮）。
但 `exit_action` 一次只带得动**一条**命令；想借它回传多项数据，
命令的执行等级必然超过 2，就会弹出确认框，做不到无感退出。
所以本工程**不把 `exit_action` 当数据通道**，
ESC 因此天然等于「放弃本次未点『应用』的更改」。

**判据用独立的 `ect.cur.ui`**（0/1/2/3），而不是去读 trigger——
trigger 是瞬时的、会被清零，不可作为「我在第几层」的状态。

### 5.2 状态码复用

子菜单「应用」按钮**复用打开它的状态码**（2/3/4），界面原地重开即刷新。
「返回」单独用 5。所以没有 7/8/9 这些码，菜单表的理解成本更低。

### 5.3 接口范围框死

消费者只读：`timer` 取 `0..`（哨兵 -1）、`punish` 只取 `21..23`、
实体开关取 `1..20` 与 `41..42`。**范围外的值既不读也不清**。

**为什么**：一个 trigger 通道要被多个设置面板共用，把范围写清才不会互相干扰，
也给未来接口留了空间。

---

## 六、走过的弯路（别再走）

| 弯路 | 结果 | 教训 |
|---|---|---|
| 想把距离应用合并进开始/暂停与关闭按钮 | 两次实测失败——`dynamic/run_command` 只能一条命令 | 先确认客户端行为的硬限制，再动架构 |
| 删掉疑似冗余的 `at @s` | 整包静默失效 | 「疑似冗余」不等于冗余，命令上下文要查文档 |
| 发明 `if data ... value` 字段 | 命令无效 | 不确定的语法先查 wiki，别臆造 |
| 把 `#bs.view:as_aimed_entity` 当注释 | dpverify 误报，浪费排查 | 标签引用以 `#` 开头，工具也在这一步学乖了 |
| 用 boolean 承载编号后又弃用 | 每次都要按「应用」，交互太长 | 用户裁定：boolean 的 `on_true`/`on_false` 可直接承载编号，更紧凑 |
| 给实体页写「奇数/偶数除 2 取整」的换算 | 算错，能对表才对 | 编号映射宁可笨拙地写全，也要一眼可对 |
| 把 mono 的 crosstags 当成有效接口 | 实际已约定失效 | 约定要写进注释，不然下一个人（包括自己）会再读一遍 |
| crosstags 守卫写成 `unless @s unless @n` | 四行合起来要求一对实体覆盖全部四个类别，不可能满足；crosstags=0 等于关掉所有对视 | 「同类才放行」要写成 `if @s[C] unless @n[C]`（注视者是 C 而对方不是才掐断）；复合条件逐行验一遍真值表 |

---

## 七、验证工具

### dpverify

`projects/minecraft/tools/dpverify/dpverify.py`，纯标准库，检查「加载即错」类问题：

- JSON 合法性、实体 ID 真实性（对照 jar 内注册表）
- 函数 / 标签引用完整性
- 宏 `$` 与 `with` 配对（`MACRO-NO-VARIABLE` / `MACRO-NO-DOLLAR`）
- 计分板目标「定义 vs 使用」
- 双空格（`SPACE-DOUBLE`）、UTF-8 BOM（`ENCODING-BOM`）

```bash
python projects/minecraft/tools/dpverify/dpverify.py <datapack> --jar <26.2 jar>
```

**边界**：脚本过 ≠ 行为对。时序、状态码路由、控件交互语义只能进游戏点。

### 手测优先级

1. 打开三层界面，每层点一遍「应用 / 返回」
2. 滑块：调值 → 应用 → 返回 → 确认 `/data get storage ect.settings` 已变
3. ESC：改值后**不点「应用」**直接 ESC，确认配置**未变**
4. 开始/暂停：按钮文字切换、界面刷新
5. 关闭：确认距离也被应用（`route_close` 补调一次同步）

---

## 八、给维护者的几条纪律

1. **改编号必改三处**：`load` 注释表 / 按钮命令 / 消费端分支。
2. **新设置项先想清楚编号空间**，别占用已框定范围之外的值。
3. **注释写「为什么」而不是「是什么」**：代码已经说了做什么，注释要留住约束与理由。
4. **静态检查必跑**，尤其是手改了 `.mcfunction` 之后。
5. **不确定的语义先查文档/实测**，不要靠推测改结构——这个项目里推测改结构代价最大的两次都是返工。
