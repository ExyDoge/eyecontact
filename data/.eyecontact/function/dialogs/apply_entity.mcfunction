# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 提交「实体类型设置」的值
#
# 由 consume_triggers.mcfunction 在 ect.ui.trigger == 9 时调用。
#
# ── 状态：占位 ──────────────────────────────────────────────────────────────
#   open_entity 目前还是提示页，没有任何输入控件，因此这里没有可落盘的字段。
#   保留本文件是为了：
#     ① 让 consume_triggers 的状态码 9 有确定的目标，不出现"引用了不存在的函数"
#        （引用缺失会让该行命令失败，虽不致命但会污染日志）；
#     ② 以后补实体类型开关时，照着 apply_mono.mcfunction 加行即可。
#
# ── 将来要加的字段（见 dialogs/entity_settings.mcfunction 的注释）────────────
#   ect.settings.mono 下的 8 个开关 + shield：
#     toplayer / toitems / tomobs / tononmobs   （谁**可以**被看）
#     playerto / itemsto / mobsto / nonmobsto   （谁**可以**看别人）
#     shield                                     （举盾是否豁免）
#   届时每个开关对应一个 boolean 控件，key 与目标键名同名。
# ═══════════════════════════════════════════════════════════════════════════

# 占位：暂无可落盘字段。
