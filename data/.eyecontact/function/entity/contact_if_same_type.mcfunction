# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 同类型判定 + contact 调用（实现 mono.crosstags 语义）
#
# crosstags = 1 → 允许不同类型的实体对视，直接执行 contact
# crosstags = 0 → 仅当【注视者】与【被注视者】属于同一类型类别时才执行 contact
#
# 调用点（rfront / rreverse 的第 12 行）：
#   $function #bs.view:as_aimed_entity {run:"execute at @s[tag=look] run function
#       .eyecontact:entity/contact_if_same_type with storage ect.settings contact", ...}
#
# 进入本函数时的上下文：
#   执行位置/@s = 【被注视者】（第二层射线命中的实体）
#   @n[tag=look] = 【注视者】（仍带 look 标签的实体）
#   $(timer)    = 由 `with storage ect.settings contact` 提供（contact 组的阈值）
#
# 为什么用 @n[tag=look] 重查注视者：
#   本函数从被注视者上下文进入，注视者无法作为参数传入（宏只传一个复合标签），
#   故用 look 标签重新定位。与 rfront / rreverse 中既有的 @n[tag=look] 用法一致。
#
# 类型类别（与 toXXX / XXXto 设置一致，四类互斥且穷尽）：
#   player  = 玩家
#   item    = 掉落物
#   mob     = 由 #.eyecontact:mobs 标签界定
#   nonmob  = 其余（非 player、非 item、非 mob）
#
# ⚠ 同类判定按上述【四个类别】比较，不是精确实体类型：
#   因此箭矢与船同属 nonmob，会被判为同类。
# ═══════════════════════════════════════════════════════════════════════════

# ── 允许跨类型对视：直接执行 ────────────────────────────────────────────────
execute if data storage ect.settings {mono:{crosstags:1}} \
    run function .eyecontact:entity/contact with storage ect.settings contact

# ── 仅同类型对视（crosstags = 0）────────────────────────────────────────────
# 遍历注视者所在类别，判断被注视者是否同类；命中即执行 contact。
# 四类互斥且穷尽，最多命中一次。

# 同为玩家
execute if data storage ect.settings {mono:{crosstags:0}} \
    as @n[tag=look] if entity @s[type=player] \
    run execute if entity @s[type=player] \
        run function .eyecontact:entity/contact with storage ect.settings contact

# 同为掉落物
execute if data storage ect.settings {mono:{crosstags:0}} \
    as @n[tag=look] if entity @s[type=item] \
    run execute if entity @s[type=item] \
        run function .eyecontact:entity/contact with storage ect.settings contact

# 同为 mob
execute if data storage ect.settings {mono:{crosstags:0}} \
    as @n[tag=look] if entity @s[type=#.eyecontact:mobs] \
    run execute if entity @s[type=#.eyecontact:mobs] \
        run function .eyecontact:entity/contact with storage ect.settings contact

# 同为 nonmob（非玩家、非掉落物、非 mob）
execute if data storage ect.settings {mono:{crosstags:0}} \
    as @n[tag=look] if entity @s[type=!player,type=!item,type=!#.eyecontact:mobs] \
    run execute if entity @s[type=!player,type=!item,type=!#.eyecontact:mobs] \
        run function .eyecontact:entity/contact with storage ect.settings contact
