# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — the "entity types" dialog
#
# Called as: function .eyecontact:dialogs/entity_settings with storage ect.ui input
#        (open_entity.mcfunction is the entry point: it builds the snapshot, the bridge fields
#         and the layer marker)
#
# ── What this page controls (all of it lives under ect.settings)─────────────────────────────
#   Hit logic lives in entity/to.mcfunction (the "can look" side) and in
#   entity/rfront / rreverse (the "can be looked at" side).
#     toplayer / toitems / tomobs / tononmobs   these entities CAN BE looked at by others
#     playerto / itemsto / mobsto / nonmobsto   these entities CAN look at others
#     shield    1 = a shield user is exempt (neither counted nor looking at anyone)
#     crosstags when off, only same-class entities start mutual-gaze timing
#
#   ⚠ reverse (direction) is NOT on this page: it lives on the mono page as codes 17/18.
#     That numbering table is a cross-file contract, so the two pages must agree.
#
# ── Interface: state codes on ect.settings.trigger (in sync with load.mcfunction)──
#   Every switch is a pair of adjacent codes: odd = write 0 (OFF), even = write 1 (ON).
#     1/2 toplayer   3/4 toitems   5/6 tomobs   7/8 tononmobs
#     9/10 playerto  11/12 itemsto  13/14 mobsto  15/16 nonmobsto
#     19/20 shield   41/42 crosstags
#   (17/18 are reverse, on the mono page — do not take them.)
#
#   Each switch's button action carries the code it sends:
#       action:{type:"run_command",command:"/trigger ect.settings.trigger set 3"}
#   so ONE command per control is enough — no cast target, no staging, no on_true/on_false
#   pair, no per-switch cast into a separate storage layer. The consumer (consume_triggers ->
#   apply_entity) looks only at the code number.
#
#   ⚠ Why 0 is safe as "no value" (the old code used a -1 sentinel):
#     the consumer tests `matches 1..`, so 0 and negatives are simply ignored, and it resets
#     the score to 0 after consuming it. A code is only ever present because a button wrote
#     it, so "never clicked" can never be read as "clicked off".
#
#   ✅ That is the "trigger + numbering" idea: the numbering IS the interface.
#      The price is that the table becomes a CROSS-FILE CONTRACT — all three places must be
#      changed together:
#        1. the code in this file's button actions
#        2. the `next_<key>` bridge fields in open_entity.mcfunction
#        3. the branches in apply_entity.mcfunction
#      Miss any one of them and the switch simply does nothing, without any error.
#
# ── Why action-label buttons instead of boolean inputs (maintainer decision)────────────────────────
#   Measured: a boolean input cannot display the saved value (`initial` is [Boolean], so a
#   $(cur_x) interpolation is rejected once the SNBT is parsed), and every change then needs
#   its own action button — which made this page far too tall.
#   → the switches are run_command buttons whose LABEL shows the current state and which send
#     the OPPOSITE code, so one click both flips the value and shows the result. Only controls
#     that must display a value out of a list (punish) use string concatenation.
#
# ── Layout: two columns + narrow buttons (maintainer requirement)──────────────────────────────────────────
#   `columns:2` folds the ten buttons into two columns and halves the height.
#   Give both the input `width` and each button's `width` small values (the button default of
#   150 is too wide and the two columns would crowd each other) and keep the labels short so
#   they are not truncated.
#   ⚠ i18n: the labels are $(t_*) / $(cur_*) fragments from ect.lang (lang/zh + lang/en);
#     the EN table must respect the same short-label rule — see lang/en.mcfunction's header.
# ⚠ input controls CANNOT have differing gaps between them (measured), so the height can only
#   be reduced with columns.
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",columns:2,pause:false,after_action:"none",\
title:"$(t_title)",\
body:[{type:"minecraft:plain_message",contents:"$(t_body)",width:300}],\
actions:[\
$(cur_toplayer),\
$(cur_playerto),\
$(cur_toitems),\
$(cur_itemsto),\
$(cur_tomobs),\
$(cur_mobsto),\
$(cur_tononmobs),\
$(cur_nonmobsto),\
$(cur_shield),\
],\
exit_action:{label:"$(t_back)",width:170,action:{type:"run_command",command:"/trigger ect.ui.trigger set 5"}}}
