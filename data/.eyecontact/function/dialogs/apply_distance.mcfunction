# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 应用「最大视线距离」
#
# 调用：consume_triggers.mcfunction
#   function .eyecontact:dialogs/apply_distance with storage ect.ui input
#   调用前已把分值写入 ect.ui.input.count
#
#   注意投递目标必须是 ect.ui **input**（复合标签 {count:N}），
#   不能是 ect.ui input.count（那是裸数字，宏取不到 $(count)）。
#
# ── 为什么不用宏搬运 / 不做范围判断 ─────────────────────────────────────────
#   1. 数值搬运有更直接的命令：data modify ... set from ...。
#   2. **execute if data 不支持 NBT 数值范围**（{count:2..} 非法），
#      它只能做存在性检查或精确值比较 {count:1}。
#      需要真正的大小比较要用谓词(predicate) + 数值提供器(number provider)：
#        https://minecraft.wiki/w/Predicate
#        https://minecraft.wiki/w/Number_provider
#   3. 滑块已限定 1–32，数据必然规范，无需夹取。
# ═══════════════════════════════════════════════════════════════════════════

# 直接把分值写入两个模式的距离字段，并同步到接口字段
data modify storage ect.settings mono.max_distance set from storage ect.ui input.count
data modify storage ect.settings contact.max_distance set from storage ect.ui input.count
data modify storage ect.settings global_max_distance set from storage ect.ui input.count
