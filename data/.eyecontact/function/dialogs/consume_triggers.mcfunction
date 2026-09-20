# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话 UI 传入值的消费（每个玩家，每 tick）
#
# 工作链路：
#   对话框滑块（number_range, key="max_distance"）
#     → dynamic/run_command 模板 /trigger ect.distance.trigger set $(max_distance)
#       → 玩家以自身权限写入 ect.distance.trigger（无需管理员授权）
#         → 本文件把分值转为 data，再交给 apply_distance
#
# ⚠ 关键约束（踩过的坑）：
#   1. ect.distance.trigger 是 **trigger 计分板**，不是 data，
#      宏参数只能来自 storage/entity 的 data，故必须先 execute store 落盘。
#   2. 宏的 $ 行**必须至少含一个 $(变量)**，否则整个文件解析失败。
#   3. trigger 的 enable 是**一次性**的，消费后必须重新 enable。
#      参考：https://minecraft.wiki/w/Commands/trigger
#
# storage 分层约定（storage ect.ui）：
#   display.*  —— 供对话框显示文本用（宏注入 show.mcfunction）
#   output.*   —— 供宏命令接收输入值用（本文件写入，apply_* 消费）
#   两者分开可避免"显示用的变量名"与"输入 key"撞名——这正是第一版失败的原因。
# ═══════════════════════════════════════════════════════════════════════════

# 每 tick 清理输出层，避免上一 tick 的残留值被重复应用
data remove storage ect.ui output

# ── 消费「最大距离」滑块 ────────────────────────────────────────────────────
# 仅在确有触发（分值 >= 1）时处理；0 不是合法距离。
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui output.max_distance int 1 run scoreboard players get @s ect.distance.trigger

# 取出后立即重置，避免重复应用
scoreboard players set @a ect.distance.trigger 0

# 应用（宏参数来自 storage ect.ui output.max_distance 的 value 字段）
function .eyecontact:dialogs/apply_distance with storage ect.ui output.max_distance

# 重新启用（一次性，必须每次补）
scoreboard players enable @a ect.distance.trigger
