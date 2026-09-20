# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话 UI 输出值的消费（每个玩家，每 tick）
#
# ── 设计要点：不引入中间存储，避免时序竞态 ──────────────────────────────────
#   trigger 的值是**已经写在计分板上**的，本文件直接读计分板并立即应用，
#   不需要先落到某个 storage 再清理。
#
#   曾犯过的错：本文件开头执行 data remove 清理中间存储 —— 但玩家点击对话框
#   触发的 /trigger 是在**本 tick 之后**才写入的，于是清理动作清掉的是
#   上一 tick 写入、本 tick 尚未读取的数据，等价于永久丢数据。
#   **结论：只要不用"先清理"的模式，就没有这个竞态。**
#
# ── 计分板设计：状态码分流 ──────────────────────────────────────────────────
#   ect.distance.trigger  数值输入：最大视线距离
#   ect.ui.trigger        导航状态码：1=开始游戏 2=单次注视 3=对视 4=实体类型
#   新增对话框只需追加状态码，无需新增计分板目标。
#
# ⚠ trigger 的 enable 是**一次性**的，消费后必须重新 enable。
# ⚠ 宏的 $ 行必须至少含一个 $(变量)，否则整个文件无法解析。
# ═══════════════════════════════════════════════════════════════════════════

# ── 最大视线距离：直接应用，不经中间存储 ────────────────────────────────────
# apply_distance 从 ect.ui input 取 $(value)，故先把分值存进 input.value。
# 用完即删，避免下次误判到残留的旧值。
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui input.value int 1 run scoreboard players get @s ect.distance.trigger
execute if data storage ect.ui input value run function .eyecontact:dialogs/apply_distance with storage ect.ui input
execute if data storage ect.ui input value run data remove storage ect.ui input.value
scoreboard players set @a ect.distance.trigger 0

# ── 导航状态码：按分值直接分派 ──────────────────────────────────────────────
# 用 `if score @s ... matches` 判定，读的正是玩家刚写入的分值。
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/route_start
execute as @a if score @s ect.ui.trigger matches 2 run function .eyecontact:dialogs/open_mono
execute as @a if score @s ect.ui.trigger matches 3 run function .eyecontact:dialogs/open_contact
execute as @a if score @s ect.ui.trigger matches 4 run function .eyecontact:dialogs/open_entity
scoreboard players set @a ect.ui.trigger 0

# ── 重新启用（一次性，必须每次补）──────────────────────────────────────────
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.ui.trigger
