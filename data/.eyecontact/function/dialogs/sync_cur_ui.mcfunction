# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — sync the ect.ui snapshot into ect.settings (dispatched by the current layer)
#
# Called from two places, both at the moment a sub-menu is LEFT:
#   consume_triggers.mcfunction  at the end of every tick (covers Back / reopened by a function / every other path)
#   route_close.mcfunction       when Close is pressed (an explicit extra call, clearer intent)
#
# ── Why this exists, and why ect.cur.ui is the criterion ───────────────────────────────
#   Confirmed by in-game testing: pressing Apply touches ONLY ect.ui (control values
#   move into the snapshot) and leaves ect.settings untouched — THIS file is that write.
#   It is called unconditionally once per tick (tick → consume_triggers → here), so the
#   merge happens in the same tick as the Apply; nothing waits for the sub-menu to close.
#   ect.ui.trigger can NOT pick the target: here it is already 5 or 6 (Back / Close), and
#   consume_triggers clears it every tick anyway.
#   → only ect.cur.ui (the layer number written when the sub-menu opened) can.
#
#   The four values (unified numbering; open_entity currently writes 3):
#     0 = main menu / not in any sub-menu  → NO sync
#         (when Close is pressed on the main menu the snapshot may still hold values
#          from an earlier sub-menu, and syncing them would "change settings for no reason")
#     1 = mono settings  2 = contact settings  3 = entity-type settings
#   The entity page commits on click and its apply_entity branch is idempotent, so if the
#   entity page later gains a setting that needs staging / delayed commit, this file needs
#   no new branch for it to work.
#   ⚠ ESC is NOT "runs no command": ESC runs the dialog's default exit behaviour, i.e. the
#   exit_action button (here `/trigger ect.ui.trigger set 5` = Back, or 6 = Close on the main
#   menu). What it can never be is a DATA channel: one action carries exactly one command,
#   and sending more would need permission level > 2, which raises a confirmation prompt.
#   So ESC adds nothing by itself — an Applied value was already merged above, and an
#   un-Applied control value (a slider that was never submitted) was never staged at all.
#
# ⚠ All three apply_* files are PLAIN functions (no `$` line), so do NOT pass
#    `with storage ...` when calling them: it does nothing for a plain function.
# ═══════════════════════════════════════════════════════════════════════════

execute as @a if score @s ect.cur.ui matches 1 run function .eyecontact:dialogs/apply_mono
execute as @a if score @s ect.cur.ui matches 2 run function .eyecontact:dialogs/apply_contact
execute as @a if score @s ect.cur.ui matches 3 run function .eyecontact:dialogs/apply_entity
