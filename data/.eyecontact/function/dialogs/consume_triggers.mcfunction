# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话 UI 输出值的消费（每个玩家，每 tick）
#
# ── 设计要点：不用中间 output 存储，避免时序竞态 ────────────────────────────
#   trigger 的值**已经写在计分板上**，本文件直接读计分板并立即应用。
#   曾犯的错：本文件开头 data remove 清理中间存储 —— 但玩家点击对话框触发的
#   /trigger 是在本 tick **之后**才写入的，于是清理清掉的是上一 tick 写入、
#   本 tick 尚未读取的数据，等价于永久丢数据。
#   **结论：只要不用"先清理"的模式，就没有这个竞态。**
#
# ── 计分板设计：状态码分流 ──────────────────────────────────────────────────
#   ect.distance.trigger  数值输入：最大视线距离
#   ect.ui.trigger        导航状态码：1=开始游戏 2=单次注视 3=对视 4=实体类型
#
# ⚠ trigger 的 enable 是**一次性**的，消费后必须重新 enable。
# ⚠ 宏的 $ 行必须至少含一个 $(变量)，否则整个文件无法解析。
# ⚠ execute if data **不支持 NBT 数值范围**（{x:1..} 非法），
#   只能做存在性/精确值判断（{x:1}）。需要大小比较请用谓词。
# ═══════════════════════════════════════════════════════════════════════════

# ── 最大视线距离：直接把分值搬进 storage，无需宏 ────────────────────────────
# execute store result 会把数字写入指定路径的 value 字段（标量包装）。
# 滑块已限定 1–32，数据必然规范，故不做范围夹取。
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui input.count int 1 run scoreboard players get @s ect.distance.trigger
execute if data storage ect.ui input value run function .eyecontact:dialogs/apply_distance with storage ect.ui input
execute if data storage ect.ui input value run data remove storage ect.ui input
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
