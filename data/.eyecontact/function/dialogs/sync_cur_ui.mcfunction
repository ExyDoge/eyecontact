# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — sync the ect.ui snapshot into ect.settings (dispatched by the current layer)
#
# Called from two places, both at the moment a sub-menu is LEFT:
#   consume_triggers.mcfunction  at the end of every tick (covers Back / reopened by a function / every other path)
#   route_close.mcfunction       when Close is pressed (an explicit extra call, clearer intent)
#
# ── Why this exists, and why ect.cur.ui is the criterion ───────────────────────────────
#   Confirmed by in-game testing: pressing Apply touches ONLY ect.ui (control values
#   move into the snapshot) and leaves ect.settings untouched. The real sync into
#   ect.settings happens when the sub-menu is LEFT (Back pressed, or ESC).
#   At that moment ect.ui.trigger is already 5 or 6, so it can NOT be used to tell which
#   sub-menu was just open.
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
#   ESC closes the screen client-side and runs no command, so it does NOT trigger a sync
#   (as intended: ESC = discard changes).
#
# ⚠ All three apply_* files are PLAIN functions (no `$` line), so do NOT pass
#    `with storage ...` when calling them: it does nothing for a plain function.
# ═══════════════════════════════════════════════════════════════════════════

execute as @a if score @s ect.cur.ui matches 1 run function .eyecontact:dialogs/apply_mono
execute as @a if score @s ect.cur.ui matches 2 run function .eyecontact:dialogs/apply_contact
execute as @a if score @s ect.cur.ui matches 3 run function .eyecontact:dialogs/apply_entity
