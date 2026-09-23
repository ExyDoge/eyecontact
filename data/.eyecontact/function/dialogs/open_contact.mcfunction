# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — "mutual gaze" sub-dialog (entry: snapshot → deliver → display)
#
# Called by consume_triggers.mcfunction (state code 3) or by
# /function .eyecontact:dialogs/open_contact
#
# STATUS: implemented — in-game testing still pending.
# Shows / edits: contact.timer (gaze duration), contact.punish (punishment type),
# contact.crosstags (allow cross-class mutual gaze).
#   ⚠ contact.timer and mono.timer do NOT mean the same thing:
#      contact.timer is the counter decremented on the WATCHED entity's scoreboard (-1 per
#      tick), while mono.timer is a threshold (the watcher's ect.timer gains 3 per tick and is
#      compared against it). Ranges and wording must not be copied from the mono page.
#
# ── Layer marker (ect.cur.ui = 2)──────────────────────────────────────────────
#   sync_cur_ui uses it to decide "on leaving this screen, sync ect.ui into
#   ect.settings.contact".
#   0 = not in a sub-menu  1 = mono  2 = mutual gaze  3 = entity types
#   ⚠ Zero first, then the real value: if this function is ever called outside
#     the dialog path, no stale layer number is left behind.
#
# The Back button sits at the end of the form and goes through
# `/trigger ect.ui.trigger set 5` instead of /dialog (avoids the second
# confirmation).
# ═══════════════════════════════════════════════════════════════════════════

data remove storage ect.ui input
#   (dropped) scoreboard players set @s ect.cur.ui 0 — redundant, see the maintainer note in open_mono.mcfunction
scoreboard players set @s ect.cur.ui 2

# ── Display snapshot (feeds the dialog's initial values)────────────────────────────────────────
# ⚠ Every cur_* below MUST actually be referenced by a template in contact_settings.mcfunction.
execute store result storage ect.ui input.cur_timer int 0.025 run data get storage ect.settings contact.timer
execute store result storage ect.ui input.cur_punish int 1 run data get storage ect.settings contact.punish
execute store result storage ect.ui input.cur_crosstags int 1 run data get storage ect.settings contact.crosstags

# ── Bridge fields (the next_* technique)──────────────────────────────────────────────────
data modify storage ect.ui input.next_timer set value '$(timer)'
data modify storage ect.ui input.next_punish set value '$(punish)'

# String concatenation: store the whole SNBT control fragment as a string and
# interpolate it from the macro line. The currently selected option is rotated to
# options[0], because a single_option defaults to its first entry — that is how the
# saved punish value stays visible.
execute if data storage ect.ui input{cur_punish:21} run data merge storage ect.ui {input:{cur_punish:'{type:"minecraft:single_option",key:"punish",label:"§f惩罚种类",options:[{id:"21",display:"原地爆炸"},{id:"22",display:"§8待开发"},{id:"23",display:"重伤倒地"}]}'}}
execute if data storage ect.ui input{cur_punish:22} run data merge storage ect.ui {input:{cur_punish:'{type:"minecraft:single_option",key:"punish",label:"§f惩罚种类",options:[{id:"22",display:"§8待开发"},{id:"23",display:"重伤倒地"},{id:"21",display:"原地爆炸"}]}'}}
execute if data storage ect.ui input{cur_punish:23} run data merge storage ect.ui {input:{cur_punish:'{type:"minecraft:single_option",key:"punish",label:"§f惩罚种类",options:[{id:"23",display:"重伤倒地"},{id:"21",display:"原地爆炸"},{id:"22",display:"§8待开发"}]}'}}

execute if data storage ect.ui input{cur_crosstags:1} run data merge storage ect.ui {input:{cur_crosstags:'{label:"不同类型实体：§a可对视",width:140,action:{type:"run_command",command:"/trigger ect.settings.trigger set 41"}}'}}
execute if data storage ect.ui input{cur_crosstags:0} run data merge storage ect.ui {input:{cur_crosstags:'{label:"不同类型实体：§c不可对视",width:140,action:{type:"run_command",command:"/trigger ect.settings.trigger set 42"}}'}}



function .eyecontact:dialogs/contact_settings with storage ect.ui input

