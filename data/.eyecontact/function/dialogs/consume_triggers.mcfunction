# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话 UI 输出值的消费（每个玩家，每 tick）
#
# ── 设计要点：不用中间 output 存储，避免时序竞态 ────────────────────────────
#   trigger 的值**已经写在计分板上**，本文件直接读计分板并立即应用。
#   曾犯的错：本文件开头 data remove 清理中间存储 —— 但玩家点击对话框触发的
#   /trigger 是在本 tick **之后**才写入的，于是清理掉的是上一 tick 写入、
#   本 tick 尚未读取的数据，等价于永久丢数据。
#
# ── 计分板设计：状态码分流 ──────────────────────────────────────────────────
#   ect.ui.trigger        导航 / 提交状态码（见下表）
#   ect.distance.trigger  数值输入：最大视线距离（只由「应用距离」按钮写）
#
#     1 = 开始 / 暂停          2 = 打开单次注视   3 = 打开对视   4 = 打开实体类型
#     5 = **返回总设置**       6 = **关闭界面**
#     7 = **提交单次注视的值** 8 = **提交对视的值** 9 = **提交实体类型的值**
#
#   ⚠️ 7/8/9 与 2/3/4 分开是有意的：
#     打开子菜单（2）不该顺手把界面里的值落盘，只有**点应用**（7）才落盘。
#     落盘后统一再调一次对应的 open_* 刷新界面 —— 既给玩家"生效了"的反馈，
#     也让控件重新对齐真实配置。
#
#   ⚠️ 为什么导航**全部**走 trigger 而不用 /dialog：
#     /dialog 权限等级 = 2，放在动作按钮里会触发**二次确认**；
#     /trigger 是玩家自带权限的命令，**不弹确认**。
#   ⚠️ 为什么「关闭」也必须走 trigger（实测）：
#     主菜单为了让动作执行后界面不关闭，设了 pause:false + after_action:"none"；
#     但 after_action 是**对话框级**的 —— 空操作也算"完成了操作"，
#     于是 exit_action 的 close 行为被一起吞掉。→ 关闭改走状态码 6。
#
# ── 为什么距离只有一条 trigger，且只有一个按钮写它 ──────────────────────────
#   曾试图把距离搭在「开始/暂停」「关闭」的 dynamic 动作上，从而取消
#   「应用距离」按钮。实测不成立（见 settings.mcfunction 的说明）：
#     · 一个 dynamic 动作只能带一条命令（多行会被拆成聊天并弹确认框，
#       同行用 `/` 拼接也不被识别）；
#     · 主菜单必须保持 static（打开菜单时没有输入控件的值可用）。
#   → 距离仍只由「应用距离」一个 dynamic 按钮写 ect.distance.trigger。
#
# ── execute 语法要点（曾在这里连错三次）─────────────────────────────────────
#   ① if data 的语法是：  (if|unless) data <block|entity|storage> <source> <path>
#      **只有 source 和 path 两个参数**。不存在 value 之类的东西：
#          execute if data storage ect.ui input.count          ← 检查该路径是否存在
#          execute if data storage ect.ui distance {count:1}   ← 精确值比较
#      注意 {x:2..} 这类 **数值范围写法非法**，if data 不支持。
#   ② execute store result storage <t> <path> int 1 run ... 会把数字写到 <path>，
#      **不会**额外产生 value 字段。
#   ③ with storage <t> <path> 传入的是该路径的**值**；
#      若该值是数字（裸标量），宏无法取值，必须传入**复合标签**才有 $(字段名)。
#      所以投递要用 with storage ect.ui distance（得到 {count:32}），
#      函数里用 $(count)。
#      参考：https://minecraft.wiki/w/Commands/function
# ═══════════════════════════════════════════════════════════════════════════

# ── ① 距离滑块 → 落盘 ───────────────────────────────────────────────────────
# 「应用距离」是 dynamic 按钮，template 里写的就是
#   /trigger ect.distance.trigger set $(max_distance)
# 于是分值直接落在计分板上，本文件读出来应用即可。
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui distance.count int 1 run scoreboard players get @s ect.distance.trigger
execute if data storage ect.ui distance run function .eyecontact:dialogs/apply_distance
#用户注：这条命令原本使用了with注入宏参数，但是.eyecontact:dialogs/apply_distance不是宏函数，所以没意义，已删除。

data remove storage ect.ui distance
scoreboard players set @a ect.distance.trigger 0

# ── ② 子菜单的输入值：从专用 trigger 读回 ect.ui input ──────────────────────
# 子菜单的 dynamic 按钮把值写在**计分板**上（template 形如
#   /trigger ect.timer.trigger set $(next_timer)），本文件负责搬进快照。
#
# ⚠️ 为什么不让 /dialog 直接把值写进 storage：
#   输入值"会自动存进 storage"这件事没有实测依据，不敢赌；
#   而 `/trigger … set <数字>` 这条路在主菜单「应用距离」上**已实测可行**。
#
# ⚠️ 字段名约定：存储路径末段 == 控件 key == 目标键名，三者必须同名。
#   如 key:"timer" → ect.ui.input.timer → mono.timer。新增控件时照此对齐。

######## 注意这里matches 1..后面出现了 run execute结构...dpverify 脚本可能已经坏掉，因此不输出警告...
execute as @a if score @s ect.timer.trigger matches 0.. run execute store result storage ect.ui input.timer int 1 run scoreboard players get @s ect.timer.trigger
execute as @a if score @s ect.settings.trigger matches 1.. run execute store result storage ect.ui input.punish int 1 run scoreboard players get @s ect.settings.trigger

function .eyecontact:dialogs/apply_mono

scoreboard players set @a ect.timer.trigger -1
scoreboard players set @a ect.settings.trigger 0

#######用户注：这一段我会大改，因为我有点疑惑。我们点完应用按钮之后，从来都没有用过7 8 9 的ect.ui.trigger的值，为什么你会这样写呢？不应该用5作为返回依据吗？
#######zhi     状态码我已经改掉了，然后这里根本没必要传参，因为后面没有任何一个东西是宏函数，你可以看到前面也没有传参。剩下的笔记你自己看着点。
# ── ③ 子菜单提交（7/8/9）：落盘 + 重开该界面 ────────────────────────────────
# 先 apply_* 落盘，再 open_* 重开。
#   ⚠️ 顺序不能反：open_* 开头会 data remove storage ect.ui input 重建快照，
#      先重开就把刚提交的值冲掉了。
#   ⚠️ 同一个控件 key 在不同模式下含义不同：状态码 7（单次注视）读 input.timer
#      写入 mono.timer；状态码 8（对视）读**同一个** input.timer 写入
#      contact.timer。**模式由状态码决定，不由字段名决定** ——
#      所以两边的控件 key 可以同名（timer / punish），少一层名字翻译。
#   execute as @a if score @s ect.ui.trigger matches 5 run 
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/open_mono
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/apply_contact with storage ect.ui input
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/open_contact
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/apply_entity with storage ect.ui input
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/open_entity
######


# ── ④ 导航状态码：按分值直接分派 ────────────────────────────────────────────
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/route_toggle
execute as @a if score @s ect.ui.trigger matches 2 run function .eyecontact:dialogs/open_mono
execute as @a if score @s ect.ui.trigger matches 3 run function .eyecontact:dialogs/open_contact
execute as @a if score @s ect.ui.trigger matches 4 run function .eyecontact:dialogs/open_entity
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/open
execute as @a if score @s ect.ui.trigger matches 6 run function .eyecontact:dialogs/route_close

# ── ⑤ 开始 / 暂停后刷新界面 ─────────────────────────────────────────────────
# 重新走 open：按钮文字跟随新的 start 状态，
# 滑块 initial 也重新对齐计分板（open 会去读 #ect_distance）。
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/open

scoreboard players set @a ect.ui.trigger 0

# ── ⑥ 重新启用（一次性，必须每次补）────────────────────────────────────────
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.timer.trigger
scoreboard players enable @a ect.settings.trigger
scoreboard players enable @a ect.ui.trigger
