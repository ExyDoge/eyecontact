# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 应用「最大视线距离」
#
# 调用：consume_triggers.mcfunction
#   function .eyecontact:dialogs/apply_distance with storage ect.ui input
#   调用前已把分值写入 ect.ui.input.count
#
# ── 为什么不用宏 / 不做范围判断 ──────────────────────────────────────────────
#   1. 数值搬运有更直接的命令：data modify ... set from ...，
#      不需要 execute store result + 宏注入这一圈。
#   2. **execute if data 不支持 NBT 数值范围**（{value:2..} 这类写法非法）。
#      它只能做存在性 / 精确值判断，例如 {value:1}。
#      需要真正的大小比较时，要用谓词(predicate) + 数值提供器(number provider)：
#        https://minecraft.wiki/w/Predicate
#        https://minecraft.wiki/w/Number_provider
#   3. 本例的滑块已限定 1–32，数据必然规范，无需再夹取。
# ═══════════════════════════════════════════════════════════════════════════

# 直接把分值写入两个模式的距离字段
data modify storage ect.settings mono.max_distance set from storage ect.ui input.count
data modify storage ect.settings contact.max_distance set from storage ect.ui input.count

# 同步到接口字段（to.mcfunction 的唯一入口）
data modify storage ect.settings global_max_distance set from storage ect.ui input.count
