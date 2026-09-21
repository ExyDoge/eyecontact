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
#   ect.distance.trigger  数值输入：最大视线距离（滑块值）
#   ect.ui.trigger        导航状态码
#
#     1 = 开始 / 暂停（先应用距离，再切换 start）
#     2 = 单次注视   3 = 对视   4 = 实体类型
#     5 = **返回总设置**（子菜单的「返回」用）
#     6 = **关闭界面**（主菜单框尾的「关闭」用）
#
#   ⚠️ 为什么导航**全部**走 trigger 而不用 /dialog：
#     /dialog 权限等级 = 2，放在动作按钮里会触发**二次确认**；
#     /trigger 是玩家自带权限的命令，**不弹确认**。
#   ⚠️ 为什么「关闭」也必须走 trigger（实测）：
#     主菜单为了让动作执行后界面不关闭，设了 pause:false + after_action:"none"；
#     但 after_action 是**对话框级**的 —— 空操作也算"完成了操作"，
#     于是 exit_action 的按钮会被一起吞掉，close / none 都无法只放行"关闭"。
#   → 唯一能同时满足两者的做法：**动作区与框尾都走 trigger，由函数执行**。
#
# ── 顺序铁律：先接距离，再分派导航 ──────────────────────────────────────────
#   dynamic template 会**连续**执行两行：
#       /trigger ect.distance.trigger set <滑块值>
#       /trigger ect.ui.trigger set <状态码>
#   距离必须**先**接住（写进 ect.ui distance），再让 route_* 去应用；
#   否则等分派完再取分值时，route_close 已经 /dialog clear 过了。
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

# ── ① 接住滑块分值 ──────────────────────────────────────────────────────────
# 只**收下**分值，不在这里应用：因为「按 ESC 退出」必须"不保存任何设置"，
# 而 ESC 不会写任何 trigger，于是本站不会产生 ect.ui distance。
# 只有经 dynamic 按钮提交的路径才会有值 → 由 route_* 应用。
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui distance.count int 1 run scoreboard players get @s ect.distance.trigger
scoreboard players set @a ect.distance.trigger 0

# ── ② 导航状态码：按分值直接分派 ────────────────────────────────────────────
#   1 = 开始 / 暂停（route_toggle：应用距离 + 取反）
#   6 = 关闭（route_close：应用距离 + 关界面）
#   注意 1 与 6 都在 route_* 内部完成距离应用，故不需要额外的统一应用点。
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/route_toggle
execute as @a if score @s ect.ui.trigger matches 2 run function .eyecontact:dialogs/open_mono
execute as @a if score @s ect.ui.trigger matches 3 run function .eyecontact:dialogs/open_contact
execute as @a if score @s ect.ui.trigger matches 4 run function .eyecontact:dialogs/open_entity
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/open
execute as @a if score @s ect.ui.trigger matches 6 run function .eyecontact:dialogs/route_close

# ── ③ 开始 / 暂停后刷新界面 ─────────────────────────────────────────────────
# 重新走 open：它会重建快照 → 按钮文字跟随新的 start 状态，
# 滑块 initial 也重新对齐计分板（即 route_toggle 刚应用的那个值）。
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/open

# ── ④ 清理与复位 ────────────────────────────────────────────────────────────
# distance 无论用没用上都要清，避免残留到下一次打开界面被误应用。
data remove storage ect.ui distance

scoreboard players set @a ect.ui.trigger 0

# ── ⑤ 重新启用（一次性，必须每次补）────────────────────────────────────────
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.ui.trigger
