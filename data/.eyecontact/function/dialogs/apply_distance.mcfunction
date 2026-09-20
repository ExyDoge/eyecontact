# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 应用「最大距离」设置
#
# 调用：consume_triggers.mcfunction
#   function .eyecontact:dialogs/apply_distance with storage ect.ui output.max_distance
#   → $(value) = 本 tick 从 trigger 取出的分值（已由 execute store 落为 data）
#
# 为什么不是 with entity：
#   ect.distance.trigger 是 **trigger 类计分板**，不是 data，
#   不能直接作为宏参数来源。必须先 execute store 到 storage，再 with 该 storage。
#
# 用途：更新 global_max_distance（接口字段），并同步到 mono / contact 两个模式。
#       因为宏一次只能传一个复合标签，故由 to.mcfunction 的 global_max_distance
#       作为唯一入口，再向内分发到两个模式的 max_distance。
#
# ⚠ 宏语法：**带 $ 前缀的行必须至少含一个 $(变量)**，否则整个文件无法解析。
#   故本文件的无参命令一律不加 $。
# ═══════════════════════════════════════════════════════════════════════════

# 夹取下界：低于 1 的按 1 处理（本行无宏参数，故不加 $）
execute if score @s ect.distance.trigger matches ..1 run data modify storage ect.settings global_max_distance set value 1

# 正常范围（2 及以上）直接采用滑块的输出值
$execute if score @s ect.distance.trigger matches 2.. run data modify storage ect.settings global_max_distance set value $(value)

# 同步到两个模式（无宏参数，故不加 $）
data modify storage ect.settings mono.max_distance set from storage ect.settings global_max_distance
data modify storage ect.settings contact.max_distance set from storage ect.settings global_max_distance
