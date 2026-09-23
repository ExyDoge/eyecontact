# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — close the UI (the Close button in the main menu footer)
#
# Called by consume_triggers.mcfunction when ect.ui.trigger == 6.
#
# ── Sync before closing ──────────────────────────────────────────────────────────
#   Close is pressed from the MAIN menu, but the player may have just returned from a
#   sub-menu — in which case the sync already ran when returning (see the tail of
#   consume_triggers).
#   The explicit extra call here makes "close = commit and exit" readable INSIDE this file,
#   instead of relying on "something else always ran first". sync_cur_ui dispatches on
#   ect.cur.ui and does nothing while it is 0 (genuinely in the main menu), so repeating
#   the call is safe.
#
# ── Why Close uses a trigger instead of exit_action's close behaviour ────────────────
#   To keep the UI OPEN after an action (so settings can be tuned repeatedly), the main
#   menu sets
#     pause:false + after_action:"none"
#   but after_action is DIALOG-LEVEL: a no-op still counts as "an action was performed",
#   which swallows exit_action's close behaviour along with it.
#   → Close therefore goes through state code 6 and is finished here with /dialog clear @s.
#
#   ⚠ Pressing ESC does not come through here. ESC runs the dialog's default exit behaviour
#      — this footer's exit_action, i.e. `/trigger ect.ui.trigger set 5` on a sub-menu or
#      `set 6` on the main menu — and one action carries exactly one command, so it is never
#      a data channel. ESC therefore needs no commit of its own: the unconditional per-tick
#      sync_cur_ui call in consume_triggers has already merged anything that was Applied.
#
#   `/dialog` requires permission level 2, but this runs FROM A DATAPACK FUNCTION (not a
#   player command), and function execution is not limited by player permissions, so no
#   second confirmation appears.
# ═══════════════════════════════════════════════════════════════════════════

function .eyecontact:dialogs/sync_cur_ui
dialog clear @s
