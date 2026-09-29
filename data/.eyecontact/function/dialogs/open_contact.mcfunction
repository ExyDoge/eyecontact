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

# ── i18n: pull the display strings (subtree layout: lang/zh.mcfunction) ────
# One merge per subtree; everything language-specific in the dialog comes from
# ect.lang cur.*, so no open_*/dialog file ever tests the language.
data modify storage ect.ui input merge from storage ect.lang cur.common
data modify storage ect.ui input merge from storage ect.lang cur.contact

# String concatenation: store the whole SNBT control fragment as a string and
# interpolate it from the macro line. The currently selected option is rotated to
# options[0], because a single_option defaults to its first entry — that is how the
# saved punish value stays visible. The fragments live in the i18n table
# (cur.common.punish_*, shared with the mono page; cur.contact.crosstags_*).
execute if data storage ect.ui input{cur_punish:21} run data modify storage ect.ui input.cur_punish set from storage ect.lang cur.common.punish_21
execute if data storage ect.ui input{cur_punish:22} run data modify storage ect.ui input.cur_punish set from storage ect.lang cur.common.punish_22
execute if data storage ect.ui input{cur_punish:23} run data modify storage ect.ui input.cur_punish set from storage ect.lang cur.common.punish_23

execute if data storage ect.ui input{cur_crosstags:1} run data modify storage ect.ui input.cur_crosstags set from storage ect.lang cur.contact.crosstags_on
execute if data storage ect.ui input{cur_crosstags:0} run data modify storage ect.ui input.cur_crosstags set from storage ect.lang cur.contact.crosstags_off



function .eyecontact:dialogs/contact_settings with storage ect.ui input



function .eyecontact:dialogs/contact_settings with storage ect.ui input

