# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对视计时与判定
#
# ---------------------------------------------------------------- 上下文事实
# 本函数由 rfront / rreverse 的第二层射线检测调用，进入时：
#     @s = 【注视者】（正看向对方的那个实体，带 look 标签）
#     @n[tag=ectgo,distance=0..0] = 【被注视者】（就在注视者所在位置）
# 注意：被注视者带 ectgo、**不带** look；注视者带 look。
#       故用 `@n[tag=ectgo,distance=0..0]` 从注视者处定位被注视者，
#       且 @n 会排除执行者自身（@s 无 ectgo 标签，二者互斥）。
#
# ---------------------------------------------------------------- 关键约束
# `execute ... run execute ...` **没有整体效果**（Java 与 Bedrock 皆然）。
# 下列两条完全等价：
#     execute as @e[type=armor_stand] as @e[type=armor_stand] run summon armor_stand
#     execute as @e[...] run execute as @e[...] run execute run execute run summon armor_stand
# 即：**嵌套 execute 不会叠加执行者上下文**，内层 @s 仍是外层切换后的实体。
# 来源：https://minecraft.wiki/w/Commands/execute
# 因此**不能**用 "外层 as 注视者 + 内层 run execute 判断被注视者" 来比较两个实体。
#
# ---------------------------------------------------------------- return 用法
# `return 0` 会**终止当前函数**的后续执行（不是仅终止该行）。
# 来源：https://minecraft.wiki/w/Commands/return
# 本文件用它实现 crosstags=0 时的提前掐断。
# ═══════════════════════════════════════════════════════════════════════════

# ── crosstags = 0：仅同类型实体可对视，不同类直接掐断 ──────────────────────
# 逐个类别判定"注视者与被注视者是否同类"；四类互斥且穷尽，
# 因此最多命中一条，命中即 return 0，不再累加 ect.contact。
#
# 每条的写法：在**同一条选择器内**用 @s（注视者）与 @n[tag=ectgo]（被注视者）
# 分别约束两个实体 —— 这是唯一能同时指代两者的方式。

execute if data storage ect.settings {mono:{crosstags:0}} unless entity @s[type=player] unless entity @n[tag=ectgo,distance=0..0,type=player] run return 0
execute if data storage ect.settings {mono:{crosstags:0}} unless entity @s[type=item] unless entity @n[tag=ectgo,distance=0..0,type=item] run return 0
execute if data storage ect.settings {mono:{crosstags:0}} unless entity @s[type=#.eyecontact:mobs] unless entity @n[tag=ectgo,distance=0..0,type=#.eyecontact:mobs] run return 0
execute if data storage ect.settings {mono:{crosstags:0}} unless entity @s[type=!player,type=!item,type=!#.eyecontact:mobs] unless entity @n[tag=ectgo,distance=0..0,type=!player,type=!item,type=!#.eyecontact:mobs] run return 0

# ── 累加对视计时，并检查是否达到惩罚阈值 ──────────────────────────────────
scoreboard players add @s ect.contact 2

$execute if score @s ect.contact matches $(timer).. run function .eyecontact:punishments/apply with storage ect.settings contact
