# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 主 tick
#
# ⚠ 重要：下方的 `at @s` **不可移除**。
#
#   我曾误判其为冗余并删除，导致整个效果失效（2026-09-20，已回滚）。
#   原因是 Minecraft 的命令上下文语义：
#       `execute as @a` 只改变**执行者**，**不改变执行位置**。
#   因此 `@e[distance=0..45]` 会相对"命令执行位置"（此处为函数触发点，
#   通常接近世界出生点）计算距离，而非相对玩家。
#   加上 `at @s` 后，执行位置才移到每个玩家身上，距离判定才正确。
#
#   同理 `execute as @e[tag=ectgo] at @s run function ...` 的 `at @s`
#   把执行位置移到被标记的实体身上，是 entity/to 内射线检测所依赖的前提。
#
# 教训：数据包中凡是依赖坐标的选择器（distance / dx,dy,dz / 局部坐标 ^），
#       都必须先确认执行位置已通过 at / positioned 设定正确。
# ═══════════════════════════════════════════════════════════════════════════

# ── 对话 UI 触发器消费（置于 start 闸门之前）────────────────────────────────
# 设置界面应在效果未启动时也能使用，故不受 {start:false} 影响。
# 参考 dialogs/consume_triggers.mcfunction 中的顺序说明。
function .eyecontact:dialogs/consume_triggers

execute if data storage ect.settings {start:false} run return 0

# ⚠ at @s 必需：把执行位置移到每个玩家，使 distance 相对玩家计算
execute as @a at @s run tag @e[distance=0..45] add ectgo

scoreboard players remove @e[tag=ectgo] ect.timer 1
scoreboard players remove @e[tag=ectgo] ect.contact 1

execute as @e[tag=ectgo] if score @s ect.timer matches ..0 run scoreboard players set @s ect.timer 0
execute as @e[tag=ectgo] if score @s ect.contact matches ..0 run scoreboard players set @s ect.contact 0

execute as @a[advancements={.eyecontact:shield=true}] run tag @s add shield

# ⚠ at @s 必需：把执行位置移到被标记实体，射线检测依赖该位置
execute as @e[tag=ectgo] at @s run function .eyecontact:entity/to with storage minecraft:ect.settings

tag @a remove shield
advancement revoke @a only .eyecontact:shield
tag @e[tag=ectgo] remove ectgo
