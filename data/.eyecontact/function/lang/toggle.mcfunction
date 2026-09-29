# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — flip the display language and reopen the current screen
#
# Called by consume_triggers.mcfunction on ect.ui.trigger state code 7 — the
# 语言 / Language button on the main menu. Global setting (like every other
# entry in ect.settings), not per player: the whole server switches together.
#
# ── The flip needs an intermediate variable (same trap as route_toggle) ────
#   Two complementary `if data` in a row would see each other's write
#   (en → zh → en again) and nothing would change. Stage the NEW value in
#   ect.ui output, then commit once — exactly route_toggle's method 1.
#
# ── Reopen: which screen? ──────────────────────────────────────────────────
#   ect.cur.ui is the layer marker written when a screen opened
#   (0 main / 1 mono / 2 contact / 3 entity), so re-running the matching
#   open_* rebuilds the snapshot — now from the other language's tree — and
#   re-shows the dialog. This is the same reopen path the other state codes
#   use, so no new refresh machinery is needed.
#
# ⚠ Untested in game (i18n rework 2026-09-25). Because zh/en are key-for-key
#   copies, the reopen cannot miss a macro variable if the zh UI worked.
# ═══════════════════════════════════════════════════════════════════════════

execute if data storage ect.settings {lang:"en"} run data modify storage ect.ui output set value "zh"
execute if data storage ect.settings {lang:"zh"} run data modify storage ect.ui output set value "en"
data modify storage ect.settings lang set from storage ect.ui output
function .eyecontact:lang/select

# Reopen whichever screen the player is on (layer marker, see open_mono's notes)
execute if score @s ect.cur.ui matches 0 run function .eyecontact:dialogs/open
execute if score @s ect.cur.ui matches 1 run function .eyecontact:dialogs/open_mono
execute if score @s ect.cur.ui matches 2 run function .eyecontact:dialogs/open_contact
execute if score @s ect.cur.ui matches 3 run function .eyecontact:dialogs/open_entity
