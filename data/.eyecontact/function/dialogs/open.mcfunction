# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — settings UI entry point (snapshot -> bridge -> show)
#
# Storage layers:
#   ect.settings     real config, read by the gameplay logic
#   ect.ui.input     display layer: this file snapshots ect.settings into it
#                    so the dialog macros can read it
#
# ── Called from three places, all identical ────────────────────────
#   1. the clickable chat text written at load (status 5)
#   2. the start/pause refresh (status 1, appended by consume_triggers)
#   3. a sub-menu's back button (status 5)
#   Hence the start/pause label and the slider value are always in sync
#   with the current state.
#
# ── The bridge line is NOT a macro line ────────────────────────────
#   It stores the literal '$(max_distance)', a parameter name meant for
#   /dialog, not a macro of this file, so it must NOT carry a $
#   prefix. With a $ the macro parser would treat it as a template and the
#   whole file would fail to parse (every command in it silently skipped).
#   `data modify` does not expand macros, so the string is stored verbatim.
#
# ── The slider display value lives on the scoreboard ───────────────
#   #ect_distance on the ect.distance objective holds the last SUBMITTED
#   value; load initialises it and dialogs/apply_distance syncs it.
#   It is not the slider's current position: the slider reports nothing
#   until its action button is clicked, so dragging and then leaving without
#   clicking Apply saves nothing, and the next open shows the previously
#   submitted value.
# ═══════════════════════════════════════════════════════════════════════════

# Drop the previous snapshot so stale fields cannot reach the macros
data remove storage ect.ui input

# ── Reset the layer marker ─────────────────────────────────────────
# The main menu is layer 0. sync_cur_ui only syncs when ect.cur.ui is
# 1/2/3, so returning here must zero it; otherwise closing from the main
# menu would be treated as leaving a sub-menu and re-sync the old snapshot.
scoreboard players set @s ect.cur.ui 0

# ── Build the display snapshot from ect.settings ───────────────────
# #ect_distance is the last submitted slider value
execute store result storage ect.ui input.cur_global_max_distance int 1 run scoreboard players get #ect_distance ect.distance

# ── i18n: pull the display strings (subtree layout: lang/zh.mcfunction) ────
# One merge per subtree; everything language-specific in the dialog comes from
# ect.lang cur.*, so no open_*/dialog file ever tests the language.
data modify storage ect.ui input merge from storage ect.lang cur.common
data modify storage ect.ui input merge from storage ect.lang cur.settings

# ── Start/pause button label (follows the global start flag) ───────
# There is one global start flag, so every player sees the same label.
execute if data storage ect.settings {start:true} run data modify storage ect.ui input.btn_label set from storage ect.lang cur.settings.btn_pause
execute if data storage ect.settings {start:false} run data modify storage ect.ui input.btn_label set from storage ect.lang cur.settings.btn_start

# ── Bridge field (next_key technique) ──────────────────────────────
# Chain:
#   ect.ui.input.next_key = "$(max_distance)"        <- this line (no $)
#     -> settings.mcfunction SNBT next_key:"$(next_key)" picks it up
#       -> the template's $(next_key) becomes $(max_distance)
#         -> /dialog resolves $(max_distance) to the slider value
#           -> dynamic/run_command gets the distance at click time
# Only the distance-apply button uses it; start/pause and close need no
# input value. Deleting this line makes /dialog fail with
# "No variables in macro".
data modify storage ect.ui input.next_key set value '$(max_distance)'

# Future settings go here (snapshot into cur_* for the dialog to show):
# execute store result storage ect.ui input.cur_reverse     int 1 run data get storage ect.settings mono.reverse
# execute store result storage ect.ui input.cur_timer       int 1 run data get storage ect.settings mono.timer
# execute store result storage ect.ui input.cur_punish      int 1 run data get storage ect.settings mono.punish

# ── Show the dialog ────────────────────────────────────────────────
function .eyecontact:dialogs/settings with storage ect.ui input
