# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — the "mono gaze" sub-dialog (entry: snapshot -> deliver -> display)
#
# Called by consume_triggers.mcfunction (state code 2) or by
# /function .eyecontact:dialogs/open_mono
#
# ── Why a sub-menu rebuilds the snapshot too ──────────────────────────────────────────────
#   The main menu's ect.ui.input holds GENERAL settings fields (cur_global_max_distance and
#   friends), nothing like the cur_timer / cur_punish / cur_reverse this screen needs, so it is
#   removed and rebuilt here; the snapshot left by the main menu must not be reused.
#
# ── Where this file's display values come from ────────────────────────────────────────────────────
#   Every one of them uses `execute store result storage … int 1 run data get storage …` to read
#   from ect.settings mono.*.
#   ⚠ The `int 1` (and `int 0.025` for the timer) casts the value: a bare `data get` yields text
#     such as 80.0, whose decimal point the controls cannot consume.
#
# ── Control value rules (wiki + measured)──────────────────────────────────────
#   boolean        the initial value comes from the input's own `initial`; on submit the
#                  substitution uses the on_true / on_false text
#   single_option  the initial value comes from an option's `initial:true` (NOT the input's
#                  `initial`)
#   number_range   submits an integer with no decimal point, so it can go straight into
#                  `/trigger … set $(x)`
#
# ── Layout and permission rules (kept the same as the main settings)───────────────────────────────────────────
#   "Back" sits at the FOOT of the box (exit_action), matching the main menu's "Close".
#   Back goes through `/trigger ect.ui.trigger set 5` (= return to the main menu) and NOT through
#   /dialog — /dialog is permission level 2 and raises a second confirmation, while /trigger
#   runs under the player's own permission and never prompts.
#   The apply buttons send their OWN triggers (ect.timer.trigger / ect.settings.trigger) rather
#   than a navigation code: this page is not reopened by them, the dialog simply stays open
#   because it uses `pause:false` with `after_action:"none"`.
# ═══════════════════════════════════════════════════════════════════════════

# (The old code set the layer marker to 0 first, in case this function was called outside the
#  dialog path; dropped as redundant — the real layer is written below.)
# user note: if the function is run by hand the layer is 0 anyway, because ect.cur.ui is reset
# to 0 when the player finally leaves the dialog — so this line was always redundant and only
# ate tokens. Besides, nothing between `set 0` and `set 1` ever reads ect.cur.ui.
# (dropped) scoreboard players set @s ect.cur.ui 0

data remove storage ect.ui input

# ── Marking "I am on layer 1" ───────────────────────────────────────────────────
# The value lives until the player leaves this sub-menu: the tail of consume_triggers and
# route_close use it to decide which ect.settings.<mode> to sync ect.ui into
# (see sync_cur_ui.mcfunction).
#   1 = mono   2 = mutual gaze   3 = entity types   0 = not in a sub-menu
scoreboard players set @s ect.cur.ui 1

# ── Display snapshot (used for the dialog's initial values)────────────────────────────────────────
# ⚠ Every cur_* must actually be used by mono_settings.mcfunction's template.
execute store result storage ect.ui input.cur_timer int 0.025 run data get storage ect.settings mono.timer
execute store result storage ect.ui input.cur_punish int 1 run data get storage ect.settings mono.punish
execute store result storage ect.ui input.cur_reverse int 1 run data get storage ect.settings mono.reverse

# ── The reverse convention (state codes 17/18) ──────────────────────────────
#   The reverse control in mono_settings carries the codes themselves:
#       on_false:'17', on_true:'18'
#   → pressing "apply direction" resolves $(next_reverse) to 17 or 18 rather than true/false,
#     and the template hands that straight to the scoreboard:
#       /trigger ect.settings.trigger set $(next_reverse)
#     apply_entity then merges it:
#       17 -> mono.reverse = 0
#       18 -> mono.reverse = 1
#   → this file needs NO cast target for reverse; it only has to provide `cur_reverse` (the
#     initial value) and `next_reverse` (the bridge).
#   ✅ Using state codes instead of true/false lets punish, the entity switches and reverse all
#      share ONE interface table (see the numbering in load.mcfunction), so the consumer needs a
#      single table.

# ── Bridge fields (the next_* technique)──────────────────────────────────────────────────
# Handing an UNRESOLVED macro variable name to /dialog (see the long comment in
# settings.mcfunction):
#   ect.ui.input.next_timer = "$(timer)"  → the template's $(next_timer) is replaced by the
#     outer macro with $(timer) → /dialog then resolves $(timer) into the slider's current value.
#
# ⚠ Note (corrected this round): the outer macro's argument name MAY be the same as the input
#    control's key. A macro line resolves only one layer, and whatever is left is handed to
#    /dialog to resolve again. Using different names merely makes it easier to see which layer
#    is for the macro and which is for the dialog. What must really be avoided is a duplicate
#    name WITHIN one layer (e.g. an input holding both `timer` and `punish` referred to by the
#    same template with different meanings).
# ⚠ This file is made of PLAIN commands, so no macro substitution happens here: writing
#    '$(timer)' is safe. It merely stores that text verbatim for the next macro layer to read.
data modify storage ect.ui input.next_timer set value '$(timer)'
data modify storage ect.ui input.next_reverse set value '$(reverse)'
data modify storage ect.ui input.next_punish set value '$(punish)'

# ── i18n: pull the display strings (subtree layout: lang/zh.mcfunction) ────
# One merge per subtree; everything language-specific in the dialog comes from
# ect.lang cur.*, so no open_*/dialog file ever tests the language.
data modify storage ect.ui input merge from storage ect.lang cur.common
data modify storage ect.ui input merge from storage ect.lang cur.mono

# String concatenation
# PUNISH
# Only the option list is pre-written; the current value is moved to options[0], because a
# single_option's initial selection is the option marked `initial:true` — and this is the whole
# reason the current value must be shown by string concatenation instead of a boolean input.
# The three ordered fragments (one per rotated list) live in the i18n table
# (cur.common.punish_*) so both the mono and the contact page reuse them.
execute if data storage ect.ui input{cur_punish:21} run data modify storage ect.ui input.cur_punish set from storage ect.lang cur.common.punish_21
execute if data storage ect.ui input{cur_punish:22} run data modify storage ect.ui input.cur_punish set from storage ect.lang cur.common.punish_22
execute if data storage ect.ui input{cur_punish:23} run data modify storage ect.ui input.cur_punish set from storage ect.lang cur.common.punish_23
# REVERSE needs no concatenation: cur_reverse is stored as an int 1/0 and SNBT parses 1 as true
# and 0 as false for a boolean field. See https://minecraft.wiki/w/NBT_format#Data_types or
# https://zh.minecraft.wiki/w/SNBT%E6%A0%BC%E5%BC%8F#%E5%B8%83%E5%B0%94%E5%80%BC


function .eyecontact:dialogs/mono_settings with storage ect.ui input
