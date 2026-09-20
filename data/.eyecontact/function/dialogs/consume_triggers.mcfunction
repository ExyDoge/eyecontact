# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话 UI 输出值的消费（每个玩家，每 tick）
#
# ── 计分板设计：用状态码分流，而非每个对话框一个 trigger ────────────────────
#   ect.ui.trigger       对话导航：1=开始游戏 2=单次注视 3=对视 4=实体类型
#   ect.distance.trigger 数值输入：最大视线距离
#
#   这样新增对话框只需追加一个状态码，无需新增计分板目标。
#
# ── 工作链路 ────────────────────────────────────────────────────────────────
#   对话框按钮 → run_command 或 dynamic/run_command
#     → 玩家以自身权限 /trigger 写入计分板（无管理员授权弹窗）
#       → 本文件把分值落为 data 到 ect.ui.output，再分派处理
#
# ⚠ 三个约束（都踩过）：
#   1. trigger 是**计分板**不是 data，宏参数只能来自 storage，故先 execute store。
#   2. 宏的 $ 行**必须至少含一个 $(变量)**，否则整个文件无法解析。
#   3. trigger 的 enable 是**一次性**的，消费后必须重新 enable。
#      参考：https://minecraft.wiki/w/Commands/trigger
# ═══════════════════════════════════════════════════════════════════════════

# 每 tick 清理输出层，避免上一 tick 的残留值被重复应用
data remove storage ect.ui output

# ── 计分板 → data ───────────────────────────────────────────────────────────
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui output.distance int 1 run scoreboard players get @s ect.distance.trigger
execute as @a if score @s ect.ui.trigger matches 1.. run execute store result storage ect.ui output.ui int 1 run scoreboard players get @s ect.ui.trigger

# ── 分派处理 ────────────────────────────────────────────────────────────────
execute if data storage ect.ui output.distance run function .eyecontact:dialogs/apply_distance with storage ect.ui output
execute if data storage ect.ui output.ui run function .eyecontact:dialogs/route

# ── 重置并重新启用 ──────────────────────────────────────────────────────────
scoreboard players set @a ect.distance.trigger 0
scoreboard players set @a ect.ui.trigger 0

scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.ui.trigger
