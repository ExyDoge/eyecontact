# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 应用「最大视线距离」
#
# 调用：consume_triggers.mcfunction
#   function .eyecontact:dialogs/apply_distance with storage ect.ui input
#   → 调用前已把分值写入 ect.ui.input.value
#   → 本文件用 $(value) 读取（与上行的 input.value 严格对应）
#
# 曾犯的错：函数里写 $(distance)，而传入的复合标签只有 value 字段
#           → 报"缺少传入参数"，参数名必须与投递来源的字段名一致。
#
# 用途：更新 global_max_distance（接口字段），并同步到 mono / contact 两个模式。
#       因为宏一次只能传一个复合标签，故由 to.mcfunction 的 global_max_distance
#       作为唯一入口，再向内分发到两个模式的 max_distance。
#
# ⚠ 宏语法：带 $ 前缀的行**必须至少含一个 $(变量)**，无参命令一律不加 $。
# ═══════════════════════════════════════════════════════════════════════════

# 夹取下界：低于 1 的按 1 处理（无宏参数，不加 $）
execute if data storage ect.ui input {value:..1} run data modify storage ect.settings global_max_distance set value 1

# 正常范围（2 及以上）直接采用滑块的输出值
$execute if data storage ect.ui input {value:2..} run data modify storage ect.settings global_max_distance set value $(value)

# 同步到两个模式（无宏参数，不加 $）
data modify storage ect.settings mono.max_distance set from storage ect.settings global_max_distance
data modify storage ect.settings contact.max_distance set from storage ect.settings global_max_distance
