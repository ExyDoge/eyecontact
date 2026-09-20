# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话 UI 输出值的消费（每个玩家，每 tick）
#
# 工作链路：
#   对话框按钮 / 滑块
#     → dynamic/run_command 模板  /trigger ect.<name>.trigger set <值>
#       → 玩家以自身权限写入对应 trigger 计分板（无管理员授权弹窗）
#         → 本文件把分值落为 data 到 ect.ui.output，再分派处理
#
# storage 分层：
#   ect.ui.output.*  输出层：本文件写入，apply_* / 各对话框处理器消费
#
# ⚠ 三个约束（都踩过）：
#   1. trigger 是**计分板**不是 data，宏参数只能来自 storage，故必须先
#      execute store result 落盘。
#   2. 宏的 $ 行**必须至少含一个 $(变量)**，否则整个文件无法解析。
#   3. trigger 的 enable 是**一次性**的，消费后必须重新 enable。
#      参考：https://minecraft.wiki/w/Commands/trigger
# ═══════════════════════════════════════════════════════════════════════════

# 每 tick 清理输出层，避免上一 tick 的残留值被重复应用
data remove storage ect.ui output

# ── 各 trigger → data ───────────────────────────────────────────────────────
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui output.distance int 1 run scoreboard players get @s ect.distance.trigger
execute as @a if score @s ect.start.trigger    matches 1.. run execute store result storage ect.ui output.start    int 1 run scoreboard players get @s ect.start.trigger
execute as @a if score @s ect.mono.trigger     matches 1.. run execute store result storage ect.ui output.mono     int 1 run scoreboard players get @s ect.mono.trigger
execute as @a if score @s ect.contact.trigger  matches 1.. run execute store result storage ect.ui output.contact  int 1 run scoreboard players get @s ect.contact.trigger
execute as @a if score @s ect.entity.trigger   matches 1.. run execute store result storage ect.ui output.entity   int 1 run scoreboard players get @s ect.entity.trigger

# ── 分派处理 ────────────────────────────────────────────────────────────────
execute if data storage ect.ui output.distance run function .eyecontact:dialogs/apply_distance with storage ect.ui output
# 以下子设置的处理函数待实现（对应 mono / contact / entity 三个子对话框）
# execute if data storage ect.ui output.mono    run function .eyecontact:dialogs/apply_mono
# execute if data storage ect.ui output.contact run function .eyecontact:dialogs/apply_contact
# execute if data storage ect.ui output.entity  run function .eyecontact:dialogs/apply_entity

# ── 重置并重新启用全部 trigger ──────────────────────────────────────────────
scoreboard players set @a ect.distance.trigger 0
scoreboard players set @a ect.start.trigger 0
scoreboard players set @a ect.mono.trigger 0
scoreboard players set @a ect.contact.trigger 0
scoreboard players set @a ect.entity.trigger 0

scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.start.trigger
scoreboard players enable @a ect.mono.trigger
scoreboard players enable @a ect.contact.trigger
scoreboard players enable @a ect.entity.trigger
