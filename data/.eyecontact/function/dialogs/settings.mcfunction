# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — main settings dialog
#
# Call: function .eyecontact:dialogs/settings with storage ect.ui input
#
# ── Macro variables ────────────────────────────────────────────────
#   $(cur_*)       Display value, injected by the outer macro from
#                  storage ect.ui input.
#   $(next_key)    Bridge placeholder. open.mcfunction stores the literal
#                  '$(max_distance)' here; the outer macro replaces
#                  $(next_key) with it, which leaves the dialog's own
#                  $(max_distance) in the template.
#   max_distance   The inputs key, resolved only by /dialog at runtime.
#
# ── Why the bridge is required ─────────────────────────────────────
#   1. A macro line consumes EVERY $(KEY) it can see; a missing one aborts
#      the whole file.
#   2. A dialog dynamic/run_command template MUST contain a $(KEY), and that
#      key must match an inputs key.
#   3. If the two met directly the macro line would eat the dialog's
#      parameter and /dialog would fail with "No variables in macro".
#   The bridge gives the macro line a placeholder so the outer expansion
#   leaves exactly the $(max_distance) the dialog needs.
#
#   The bridge line in open.mcfunction and the next_key field in this
#   template are load-bearing; writing next_key:"$(max_distance)" inline
#   does NOT work. See docs/architecture.md §5.1.
#
# ── Distance gets its own dynamic button ───────────────────────────
#   Folding the distance apply into the start/pause button (开始/暂停) and
#   the close button (关闭) was tried twice and fails: one
#   dynamic/run_command carries exactly one command. A second line, with or
#   without a leading slash, reaches the client as chat text and raises the
#   "unknown command" confirmation prompt. The main menu must stay static
#   because the open action itself has no input values, so a dynamic main
#   menu cannot resolve its macros.
#   => Distance is committed only by the apply-distance button (应用距离).
#      ESC does run the dialog's default exit behaviour (exit_action), but a slider reports
#      its value only when a button is pressed, so a position that was never Applied is
#      never staged — that, not "ESC runs nothing", is why ESC discards it.
#
# ── Permissions ────────────────────────────────────────────────────
#   /dialog is permission level 2, so it re-confirms for non-ops. Every
#   in-dialog action therefore uses `/trigger ect.ui.trigger set <code>`
#   instead; only the initial menu open uses /dialog.
#   Close cannot use exit_action's close behaviour: with pause:false +
#   after_action:"none" an empty action still counts as "action done" and
#   swallows it. Close goes through status code 6 instead.
#
# ── Layout ─────────────────────────────────────────────────────────
#   columns:1    one button per row
#   width        button width (default 150, 140 here)
#   inputs       global max distance only
#   actions      apply-distance(应用距离) -> 3 sub-menus -> start/pause -> reset
#   exit_action  footer close(关闭), matching each sub-menu's back(返回)
#   pause:false + after_action:"none" keeps the menu open after an action
#   Input controls cannot have differing gaps between them.
#
# ── Text style ─────────────────────────────────────────────────────
#   Use the literal § rather than \u00a7 so preview tools such as misode
#   recognise it. To preview: inline the first macro layer (replace
#   $(cur_*) with numbers) and keep the second-layer $(max_distance).
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",columns:1,pause:false,after_action:"none",title:"§a§lEyeContact §r§7§l总设置",next_key:"$(next_key)",body:[{type:"minecraft:plain_message",contents:"§7看一眼就爆炸。\n§8提示：滑块的值不会实时生效，改完后请点下方「应用距离」。"}],inputs:[{type:"minecraft:number_range",key:"max_distance",label:"§f全局最大视线距离",start:1.0,end:32.0,step:1.0,initial:$(cur_global_max_distance)}],actions:[{label:"§f应用距离",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(next_key)"}},{label:"§b单次注视设置",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 2"}},{label:"§b对视设置",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 3"}},{label:"§b实体类型设置",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 4"}},{label:"$(btn_label)",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 1"}},{label:"§c重置为默认",width:140,action:{type:"run_command",command:"/function .eyecontact:reset"}}],exit_action:{label:"§7关闭",width:170,action:{type:"run_command",command:"/trigger ect.ui.trigger set 6"}}}
