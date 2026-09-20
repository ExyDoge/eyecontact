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
#   ect.distance.trigger  数值输入：最大视线距离
#   ect.ui.trigger        导航状态码：1=开始游戏 2=单次注视 3=对视 4=实体类型
#
# ── execute 语法要点（曾在这里连错三次）─────────────────────────────────────
#   ① if data 的语法是：  (if|unless) data <block|entity|storage> <source> <path>
#      **只有 source 和 path 两个参数**。不存在 value 之类的东西：
#          execute if data storage ect.ui input.count          ← 检查该路径是否存在
#          execute if data storage ect.ui input {count:1}      ← 精确值比较
#      注意 {x:2..} 这类 **数值范围写法非法**，if data 不支持。
#   ② execute store result storage <t> <path> int 1 run ... 会把数字写到 <path>，
#      **不会**额外产生 value 字段。
#   ③ with storage <t> <path> 传入的是该路径的**值**；
#      若该值是数字（裸标量），宏无法取值，必须传入**复合标签**才有 $(字段名)。
#      所以投递要用 with storage ect.ui input（得到 {count:32}），
#      函数里用 $(count)。
#      参考：https://minecraft.wiki/w/Commands/execute
# ═══════════════════════════════════════════════════════════════════════════

# ── 最大视线距离：直接把分值搬进 storage，无需宏 ────────────────────────────
# 滑块已限定 1–32，数据必然规范，故不做范围夹取。
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui input.count int 1 run scoreboard players get @s ect.distance.trigger
execute if data storage ect.ui input.count run function .eyecontact:dialogs/apply_distance with storage ect.ui input
execute if data storage ect.ui input.count run data remove storage ect.ui input.count
scoreboard players set @a ect.distance.trigger 0

# ── 导航状态码：按分值直接分派 ──────────────────────────────────────────────
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/route_start
execute as @a if score @s ect.ui.trigger matches 2 run function .eyecontact:dialogs/open_mono
execute as @a if score @s ect.ui.trigger matches 3 run function .eyecontact:dialogs/open_contact
execute as @a if score @s ect.ui.trigger matches 4 run function .eyecontact:dialogs/open_entity
scoreboard players set @a ect.ui.trigger 0

# ── 重新启用（一次性，必须每次补）──────────────────────────────────────────
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.ui.trigger
