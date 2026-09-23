# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — the "mono gaze" dialog
#
# Called as: function .eyecontact:dialogs/mono_settings with storage ect.ui input
#        (open_mono.mcfunction is the entry point: it builds the snapshot + bridge fields)
#
# ── What this page controls ──────────────────────────────────────────────────────────
#   Only ect.settings.mono.*, and the hit logic lives in entity/rfront.mcfunction:
#     timer    the gaze-count threshold. The watched entity adds 3 to ect.timer every tick,
#              and reaching $(timer).. calls punishments/apply. Default 80.
#     punish   the punishment kind, used as a function-name suffix: 21 / 22 / 23
#              (forwarded to .eyecontact:punishments/21|22|23)
#
# ── The three layers of macro variables (same shape as settings.mcfunction)──────────────────────────
#   $(cur_timer) / $(cur_punish)    display values, injected from storage ect.ui input by the
#                                   outer macro
#   $(next_timer) / $(next_punish)  bridge placeholders -> once the outer pass is done they
#                                   leave $(timer) / $(punish) behind
#   timer / punish                  the inputs' keys, resolved only by /dialog at run time
#
#   ⚠ A macro line treats EVERY $(KEY) on it as one of its own arguments; miss one and it
#     raises an error and makes the whole file unusable. So none of the bridge fields written
#     by open_mono may be dropped, and each one must actually be used by the template (keep
#     them 1:1 so fields stay easy to add or remove).
#
# ── A dynamic/run_command carries ONE command only (measured)──────────────────────────
#   Extra lines are split off by the client: the second line, leading `/` and all, lands in
#   chat and raises the "unknown or invalid command" confirmation box (seen in game by the
#   maintainer; this file was reworked twice because of it). So: ONE job per button, and every
#   input control gets its own apply button.
#
# ── How input values leave the dialog (the key part)───────────────────────────────────────────
#   When /dialog handles an action it substitutes EVERY $(key) in the template with the current
#   value of the matching control and hands the whole command to the server:
#       timer  -> /trigger ect.timer.trigger set $(next_timer)
#                 the outer macro turns $(next_timer) into $(timer), /dialog turns that into a
#                 number, so the server finally runs `/trigger ect.timer.trigger set 42`
#                 (single line, valid).
#       punish -> /trigger ect.settings.trigger set $(next_punish)
#
#   Both values therefore land on SCOREBOARDS, and consume_triggers reads them back out:
#       ect.timer.trigger      -> ect.ui.input.timer  -> mono.timer
#       ect.settings.trigger   -> ect.ui.input.punish -> mono.punish
#   ⚠ This is the same mechanism as the main menu's "apply distance" button going through
#     ect.distance.trigger: it does NOT rely on the untested idea that input values are written
#     into storage by themselves.
#
# ── Field-name alignment for the commit (important)───────────────────────────────────────────────────
#   consume_triggers uses the CONTROL KEY from the template as the field name it writes into
#   ect.ui.input, while apply_mono / apply_contact read the target key names under
#   ect.settings.<mode> line by line. So the key must equal the target key name:
#       key:"timer"  -> input.timer  -> mono.timer
#       key:"punish" -> input.punish -> mono.punish
#   A key written as "value" while the applier looked for input.timer produced a page where
#   edits did nothing at all. ALWAYS KEEP THE TWO NAMES IDENTICAL when adding a control.
# ── user note: ────────────────────────────────────────────────────
#   The punish id does not reorder the dialog by itself: the stored value does not change which
#   option is displayed first. While testing, the display never changed even though the storage
#   value HAD changed. That is why this single control is built by string concatenation instead
#   — I ran out of patience, so —
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",columns:1,pause:false,after_action:"none",\
title:"§b§l单次注视设置",\
\
body:[{type:"minecraft:plain_message",contents:"§7看向别的实体并持续一定时间即触发惩罚。\n\n§8注视时长单位：秒(s)\n§8几项都不会随直接改变数值而实时生效，改完请点各自下方的「应用」按钮。"}],\
inputs:[$(cur_punish),\
{type:"minecraft:number_range",key:"timer",label:"§f注视时长阈值",start:0.0,end:6.0,step:1.0,initial:$(cur_timer)},\
{type:"minecraft:boolean",key:"reverse",label:"§f是否反向作用（若勾选，则注视者受惩罚）",initial:$(cur_reverse),on_false:'17',on_true:'18'}],\
actions:[\
{label:"§a应用惩罚种类",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.settings.trigger set $(next_punish)"}},{label:"§a应用注视时长",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.timer.trigger set $(next_timer)"}},\
{label:"§a应用作用对象",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.settings.trigger set $(next_reverse)"}}],\
exit_action:{label:"§7返回",width:170,action:{type:"run_command",command:"/trigger ect.ui.trigger set 5"}}}

