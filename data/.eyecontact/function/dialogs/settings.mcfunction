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
#   actions      apply-distance -> 3 sub-menus -> start/pause -> language
#                (语言 / Language, state code 7 -> lang/toggle) -> reset
#   exit_action  footer close, matching each sub-menu's back
#   pause:false + after_action:"none" keeps the menu open after an action
#   Input controls cannot have differing gaps between them.
#
# ── Text: no literals here any more (i18n) ─────────────────────────
#   Every title/body/label is a $(t_*) variable, merged into ect.ui input by
#   open.mcfunction from ect.lang cur.* (lang/zh + lang/en; the string rules
#   live in lang/zh.mcfunction's header). The language button's bilingual
#   label marks the ACTIVE language in §f and the other in §8, so it doubles
#   as an indicator.
#   Use the literal § rather than \u00a7 inside those tables so preview tools
#   such as misode recognise it. To preview this dialog: inline the lang
#   subtree over the $(t_*), replace $(cur_*) with numbers, and keep the
#   second-layer $(max_distance).
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",columns:1,pause:false,after_action:"none",title:"$(t_title)",next_key:"$(next_key)",body:[{type:"minecraft:plain_message",contents:"$(t_body)"}],inputs:[{type:"minecraft:number_range",key:"max_distance",label:"$(t_lbl_distance)",start:1.0,end:32.0,step:1.0,initial:$(cur_global_max_distance)}],actions:[{label:"$(t_apply_distance)",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(next_key)"}},{label:"$(t_mono)",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 2"}},{label:"$(t_contact)",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 3"}},{label:"$(t_entity)",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 4"}},{label:"$(btn_label)",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 1"}},{label:"$(t_lang_btn)",width:140,action:{type:"run_command",command:"/trigger ect.ui.trigger set 7"}},{label:"$(t_reset)",width:140,action:{type:"run_command",command:"/function .eyecontact:reset"}}],exit_action:{label:"$(t_close)",width:170,action:{type:"run_command",command:"/trigger ect.ui.trigger set 6"}}}
