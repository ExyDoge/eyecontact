# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 把「对视设置」提交的值写回 ect.settings.contact
#
# 调用（由 consume_triggers.mcfunction 在 ect.ui.trigger == 8 时投递）：
#   function .eyecontact:dialogs/apply_contact with storage ect.ui input
#
# 字段名对齐 / 逐键写死 / execute if data 的规则同 apply_mono.mcfunction，
# 那边有完整说明，这里不重复。
#
# ── contact 目前有哪些可配置项 ──────────────────────────────────────────────
#   ect.settings.contact = {crosstags:1, timer:5, punish:21, key:'contact',
#                           max_distance:32}
#   命中逻辑见 entity/rreverse.mcfunction（反向）与 entity/contact.mcfunction。
#   ⚠️ contact.timer 的语义与 mono.timer 不同：
#      contact.timer 是**被看者在计分板上被扣减的计数器**（每 tick -1），
#      而 mono.timer 是阈值（每 tick +3 后与阈值比较）。
#      所以两者的取值范围与调参手感完全不同，界面文案要分开写。
# ═══════════════════════════════════════════════════════════════════════════

execute if data storage ect.ui input.timer run data modify storage ect.settings contact.timer set from storage ect.ui input.timer
execute if data storage ect.ui input.punish run data modify storage ect.settings contact.punish set from storage ect.ui input.punish
execute if data storage ect.ui input.crosstags run data modify storage ect.settings contact.crosstags set from storage ect.ui input.crosstags
