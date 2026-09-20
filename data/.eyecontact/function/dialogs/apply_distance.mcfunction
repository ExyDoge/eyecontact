# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 应用「最大距离」设置
#
# 调用：consume_triggers.mcfunction
#   function .eyecontact:dialogs/apply_distance with entity @s ect.distance.trigger
#   → $(distance) = 触发者 ect.distance.trigger 的当前分值（调用时快照，不受后续重置影响）
#
# 用途：更新 global_max_distance（接口字段），并同步到 mono / contact 两个模式。
#       因为宏一次只能传一个复合标签，故由 to.mcfunction 的 global_max_distance
#       作为唯一入口，再向内分发到两个模式的 max_distance。
#
# 边界：UI 滑块已限定 1–32，此处再夹一次以防越界（trigger 可被 /trigger 手动设大）。
# ═══════════════════════════════════════════════════════════════════════════

# 夹取下界：低于 1 的按 1 处理
$execute if score @s ect.distance.trigger matches ..1 run data modify storage ect.settings global_max_distance set value 1

# 正常范围（2 及以上）直接采用
$execute if score @s ect.distance.trigger matches 2.. run data modify storage ect.settings global_max_distance set value $(distance)

# 同步到两个模式
data modify storage ect.settings mono.max_distance set from storage ect.settings global_max_distance
data modify storage ect.settings contact.max_distance set from storage ect.settings global_max_distance
