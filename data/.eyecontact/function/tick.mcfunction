# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 主 tick
#
# 性能改动（2026-09-20）— 仅保留**确定行为等价、零回归风险**的两处：
#   P-1b 移除 `as @a at @s` 的 `at @s`：`distance` 本就以执行者为基准，
#        该定位冗余，去掉不改变选择结果。
#   P-1c 移除 `as @e[tag=ectgo] at @s` 的 `at @s`：entity/to 内部宏
#        (`#bs.view:as_aimed_entity`) 会自行定位到每个被瞄准实体，外层定位无用。
#
# 经评估后**主动放弃**的优化（记录理由，避免重复踩坑）：
#   ✗ 按 `toXXX` 开关分流标记实体：`toXXX` 控制的是"哪些实体能看别人"，
#     不是"哪些实体能被标记"。用它筛目标池会改变行为，不是优化。
#   ✗ "无人能看时跳过射线检测"守卫：四个观察者开关全关属罕见配置，收益接近零；
#     且守卫需完整复制计时器衰减 + 标签清理，一旦漏项会造成标签残留累积。
#     收益 < 回归风险，不做。
#   ✗ 把 storage 开关镜像到计分板（P-3 深度版）：需改 entity/to + rfront + rreverse
#     三处判定，回归面大。留待有实测 profiling 数据后再评估。
#
# 结论：当前包的实际热点是每实体每 tick 一次的 `#bs.view:as_aimed_entity` 射线检测
#       （见 PERF-REVIEW.md P-2），真正的降本手段是**减少候选实体数量**，
#       而这需要按实际需求调整 45 格半径或目标类型，属功能决策，非纯优化。
# ═══════════════════════════════════════════════════════════════════════════

execute if data storage ect.settings {start:false} run return 0

execute as @a run tag @e[distance=0..45] add ectgo

scoreboard players remove @e[tag=ectgo] ect.timer 1
scoreboard players remove @e[tag=ectgo] ect.contact 1

execute as @e[tag=ectgo] if score @s ect.timer matches ..0 run scoreboard players set @s ect.timer 0
execute as @e[tag=ectgo] if score @s ect.contact matches ..0 run scoreboard players set @s ect.contact 0

execute as @a[advancements={.eyecontact:shield=true}] run tag @s add shield
execute as @e[tag=ectgo] run function .eyecontact:entity/to with storage minecraft:ect.settings

tag @a remove shield
advancement revoke @a only .eyecontact:shield
tag @e[tag=ectgo] remove ectgo
