# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — consume dialog UI output (per player, every tick)
#
# ── Design note: no intermediate output storage, so there is no timing race ────────────────────────────
#   A trigger value is ALREADY on the scoreboard, so this file reads the scoreboard and
#   applies it immediately.
#   Past mistake: this file used to `data remove` an intermediate store at the top, but a
#   /trigger fired by a dialog click is written AFTER that tick, so the cleanup wiped data
#   written last tick that had not been read yet — i.e. the value was lost forever.
#
# ── Scoreboard roles ──────────────────────────────────────────────────────────────
#   ect.ui.trigger        action state code (see the table below) — a plain int, no sentinel
#   ect.distance.trigger  slider value: maximum sight distance; set to 0 as soon as it is read
#                         (0 = no value)
#   ect.timer.trigger     slider value: gaze-duration threshold; sentinel -1 = no value
#   ect.settings.trigger  option values: punishment kind; 0 = no value, 21-23 = punish, and
#                         every other value is RESERVED for other interfaces — this file
#                         neither reads nor clears those
#
#     1 = start / pause        2 = mono    3 = mutual gaze    4 = entity types
#     5 = back to main settings        6 = close the screen
#     7 = toggle language (lang/toggle: flips ect.settings.lang, re-copies
#         ect.lang.cur and reopens the current screen via its layer marker)
#
#   ⚠ A sub-menu's Apply button REUSES the very code that opened that sub-menu (2/3/4): it
#     is the same screen, merely reopened with new values — so 8/9 are not needed at all.
#     Back uses 5 and is kept completely separate from Apply.
#
#   ⚠ Why ALL navigation goes through trigger instead of /dialog:
#     /dialog requires permission level 2 and would raise a SECOND CONFIRMATION when used as
#     an action; /trigger is available to every player and never prompts.
#   ⚠ Why Close must go through a trigger too (measured):
#     to keep the screen open after an action the main menu sets
#     pause:false + after_action:"none"; but after_action is DIALOG-LEVEL — a no-op still
#     counts as "an action was performed", which swallows exit_action's close behaviour as
#     well. → Close uses state code 6.
#
# ── Ordering rules (this is where bugs were found)──────────────────────────────────────────────
#   1. COMMIT FIRST, REOPEN THE SCREEN SECOND.
#      open_* starts with `data remove storage ect.ui input` to rebuild the snapshot; if the
#      screen were reopened first, the value just submitted would be wiped.
#   2. A sub-menu's apply must be called HERE (right after the triggers are read), NOT after
#      the dispatch in step 4 — by then input has already been cleared by open_*.
#   3. Never insert a command that touches the same scoreboard between reading a value and
#      clearing it.
#
# ── execute syntax (got it wrong three times here)─────────────────────────────────────
#   1. The `if data` syntax is:  (if|unless) data <block|entity|storage> <source> <path>
#      ONLY source and path exist. There is no `value` or anything of the sort:
#          execute if data storage ect.ui input.count          <- does that path exist?
#          execute if data storage ect.ui distance {count:1}   <- exact value comparison
#      Note that a numeric RANGE such as {x:2..} is NOT valid: `if data` cannot do it.
#   2. `execute store result storage <t> <path> int 1 run ...` writes a number to <path>
#      and does NOT create an extra `value` field.
#   3. `with storage <t> <path>` passes arguments to a MACRO function only. Passing it to a
#      plain (non-macro) function means nothing and wrongly suggests a macro lives there —
#      do not write it.
#      (Real accident: `function ...:apply_distance with storage ect.ui distance`, while
#       apply_distance contains not a single `$` line.)
#      Reference: https://minecraft.wiki/w/Commands/function
# ═══════════════════════════════════════════════════════════════════════════

# ── 1. Distance slider → commit ───────────────────────────────────────────────────────
# "Apply distance" is a dynamic button whose template is
#   /trigger ect.distance.trigger set $(max_distance)
# so the value lands on the scoreboard directly and this file only has to apply it.
execute as @a if score @s ect.distance.trigger matches 1.. run execute store result storage ect.ui distance.count int 1 run scoreboard players get @s ect.distance.trigger
execute if data storage ect.ui distance run function .eyecontact:dialogs/apply_distance
data remove storage ect.ui distance
scoreboard players set @a ect.distance.trigger 0

# ── 2. Sub-menu input: read the dedicated triggers back into ect.ui input (STAGING ONLY, no commit)──
# A sub-menu's dynamic button writes its value onto the SCOREBOARD (template such as
#   /trigger ect.timer.trigger set $(next_timer)); this file moves it into the snapshot.
#
# ⚠ Why not let /dialog write straight into storage:
#   there is no measured evidence that input values are stored into storage automatically,
#   and betting on it is not worth the risk; `/trigger ... set <number>`, on the other hand,
#   is already proven to work by the main menu's "apply distance".
#
# ⚠ Field-name convention: storage path tail == control key == target key. All three must be
#   identical, e.g. key:"timer" → ect.ui.input.timer → mono.timer. Follow this whenever a
#   control is added.
#
# ⚠ The ranges must be FENCED OFF, otherwise values that belong to other interfaces on the
#   scoreboard get eaten by mistake:
#   timer     takes 0..      (the sentinel -1 is outside the range and excluded for free)
#   punish    takes 21..23   — only this span belongs to punish; 0/1/2...20 and 24... are
#             left to other interfaces and this file neither reads nor clears them.
#   (The punish value is the file-name suffix of punishments/<n>.mcfunction — 21 = creeper,
#    22/23 see that folder — so this range must be kept in sync with the directory.)
#
# ⚠⚠ This step STAGES ONLY; it does not write ect.settings — see step 3 below.
#
# ── Entity-type switches: state codes on ect.settings.trigger──────────────────
#   Each switch's button command is `/trigger ect.settings.trigger set <code>`; the table is
#   below. apply_entity.mcfunction merges each code into mono.* (crosstags goes to
#   contact.crosstags). Odd = write 0 (off), even = write 1 (on).
#   ⚠ That table is a CROSS-FILE CONTRACT: the notes in load.mcfunction, the button commands
#     in open_entity / entity_settings, and the branches in apply_entity.mcfunction must all
#     be changed together.
#   The test is `matches 1..` (which rules out 0 and negatives), not the old boolean
#   on_true/on_false scheme — this page now uses "concatenated button labels + a /trigger
#   code", see the notes in open_entity.

#   timer trigger
execute as @a if score @s ect.timer.trigger matches 1.. run execute store result storage ect.ui input.timer int 40 run scoreboard players get @s ect.timer.trigger
execute as @a if score @s ect.timer.trigger matches 0 run data merge storage ect.ui {input:{timer:5}}

#   settings/entities trigger
# See the whole ect.settings.trigger table in load.mcfunction.
#  Odd = write 0 (off) / even = write 1 (on)
#  1-2 toplayer   3-4 toitems    5-6 tomobs    7-8 tononmobs
#  9-10 playerto  11-12 itemsto  13-14 mobsto  15-16 nonmobsto
#  17-18 reverse  19-20 shield   21-23 punish  41-42 crosstags (contact.crosstags)
# ⚠ This table IS the interface: it and the notes in load.mcfunction must be maintained
#   together.
# 41-42 belong to the mutual-gaze page (contact.crosstags) and merely share the same table.

execute as @a if score @s ect.settings.trigger matches 1.. unless score @s ect.settings.trigger matches 21..23 run function .eyecontact:dialogs/apply_entity

execute as @a if score @s ect.settings.trigger matches 21..23 run execute store result storage ect.ui input.punish int 1 run scoreboard players get @s ect.settings.trigger

# Clear only what this file actually consumed; values owned by other interfaces stay put.
scoreboard players set @a ect.timer.trigger -1
execute as @a if score @s ect.settings.trigger matches 1.. run scoreboard players set @s ect.settings.trigger 0

# ── 3. Sync ect.ui into ect.settings (dispatched by the current layer) ──────────────────────
# Clarified by in-game testing (IMPORTANT: the earlier understanding was wrong):
#   pressing Apply touches ONLY ect.ui (it moves the control values into the snapshot) and
#   does not write ect.settings itself.
#   This call is the commit — and it is UNCONDITIONAL (tick.mcfunction calls this file every
#   tick, before the start gate), so the snapshot is merged in the SAME tick in which the
#   Apply above was consumed. There is no later "the sub-menu was left" event to wait for:
#   by the time Back or ESC is pressed the value has long since been committed.
#   `after_action:"none"` only stops the screen from closing by itself.
#
# The criterion therefore CANNOT be ect.ui.trigger (it is already 5 by then); it must be
# ect.cur.ui (the "which layer am I on" written when the sub-menu was opened).
# Details in sync_cur_ui.mcfunction.
#
# ⚠ This sits BEFORE the state-code dispatch so the ordering rule still holds: commit first,
#   then let open_* rebuild the snapshot with `data remove`; the other way round the value
#   would be wiped.
function .eyecontact:dialogs/sync_cur_ui

# ── 4. Action state codes: dispatch directly on the score ────────────────────────────────────────────
# 2/3/4 both open a sub-menu and handle Apply inside it — the same screen is reopened, so the
# controls realign with the values just staged in ect.ui and the player immediately sees what
# they changed.
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/route_toggle
execute as @a if score @s ect.ui.trigger matches 2 run function .eyecontact:dialogs/open_mono
execute as @a if score @s ect.ui.trigger matches 3 run function .eyecontact:dialogs/open_contact
execute as @a if score @s ect.ui.trigger matches 4 run function .eyecontact:dialogs/open_entity
execute as @a if score @s ect.ui.trigger matches 5 run function .eyecontact:dialogs/open
execute as @a if score @s ect.ui.trigger matches 6 run function .eyecontact:dialogs/route_close
execute as @a if score @s ect.ui.trigger matches 7 run function .eyecontact:lang/toggle

# ── 5. Refresh the screen after start / pause ─────────────────────────────────────────────────
# Go through open again: the button label follows the new start state, and the slider initial
# realigns with the scoreboard (open reads #ect_distance).
execute as @a if score @s ect.ui.trigger matches 1 run function .eyecontact:dialogs/open

scoreboard players set @a ect.ui.trigger 0

# ── 6. Re-enable (one-shot: must be restored after every consumption)────────────────────────────────────────
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.timer.trigger
scoreboard players enable @a ect.settings.trigger
scoreboard players enable @a ect.ui.trigger
