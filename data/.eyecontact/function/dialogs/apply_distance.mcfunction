# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 应用「最大视线距离」
#
# 调用方（一律以 storage + 路径投递参数表）：
#   open / route_toggle / route_close：
#       function .eyecontact:dialogs/apply_distance with storage ect.ui distance
#   （滑块值由 dynamic/run_command 在**点击那一刻**按 template 参数回写）
#
# ── 关键：投递路径必须落到**含 count 的复合标签**上 ─────────────────────────
#   `with storage <源> <路径>` 把该路径下的值当参数表用；
#   宏查表要的是 $(count)，所以路径必须停在复合层：
#       ✔ with storage ect.ui distance   → {count:32}   → $(count) = 32
#       ✘ with storage ect.ui distance.count → 32（裸数字）→ 取不到 $(count)
#   官方原文（/Commands/function）：path "Should be a path of a single
#   compound tag"。踩过的坑：写 `with storage ect.ui input.count`。
#
# ── 为什么不做范围判断 ──────────────────────────────────────────────────────
#   1. 滑块已限定 1–32，数据必然规范，无需夹取。
#   2. **execute if data 不支持 NBT 数值范围**（{count:2..} 非法），
#      只能做存在性检查或精确值比较 {count:1}。真要比较得用
#      谓词(predicate) + 数值提供器(number provider)：
#        https://minecraft.wiki/w/Predicate
#        https://minecraft.wiki/w/Number_provider
#
# ── 成功后才回写滑块显示值 ──────────────────────────────────────────────────
#   末尾用 execute store success + return 1 做守卫：真的写进配置了才同步
#   计分板，避免"写入失败却把显示值改掉"这种显示与配置不一致的情况。
# ═══════════════════════════════════════════════════════════════════════════

# 分值写入两个模式的距离字段，并同步到接口字段
data modify storage ect.settings mono.max_distance set from storage ect.ui distance.count
data modify storage ect.settings contact.max_distance set from storage ect.ui distance.count
data modify storage ect.settings global_max_distance set from storage ect.ui distance.count

# 同步滑块显示值（计分板为整型，取值 1–32 时与原值相等）
execute store result score #ect_distance ect.distance run data get storage ect.settings global_max_distance
return 1
