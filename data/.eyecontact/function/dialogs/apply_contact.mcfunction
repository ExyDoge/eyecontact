# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — write the submitted contact-settings values back into ect.settings.contact
#
# Called by consume_triggers.mcfunction right after it reads ect.ui.input.timer / .punish:
#   function .eyecontact:dialogs/apply_contact
#
# ⚠ This is a PLAIN function, not a macro one (it has no `$` line at all), so the
#   caller must NOT pass `with storage ...`: that does nothing for a plain
#   function (see apply_mono.mcfunction).
#
# Field-name alignment, per-key writes and the `execute if data` rules are the
# same as in apply_mono.mcfunction; that file explains them in full.
#
# ── What contact can currently configure ──────────────────────────────────────────────
#   ect.settings.contact = {crosstags:1, timer:5, punish:21, key:'contact',
#                           max_distance:32}
#   Hit logic: entity/rreverse.mcfunction (reverse) and entity/contact.mcfunction.
#   ⚠ contact.timer does NOT mean the same as mono.timer:
#      contact.timer is a COUNTDOWN on the watched entity's scoreboard (-1 per
#      tick), whereas mono.timer is a threshold (+3 per tick, then compared).
#      Their ranges, and how they feel to tune, are completely different — the UI
#      wording must not be copied from the mono page.
# ═══════════════════════════════════════════════════════════════════════════

execute if data storage ect.ui input.timer run data modify storage ect.settings contact.timer set from storage ect.ui input.timer
execute if data storage ect.ui input.punish run data modify storage ect.settings contact.punish set from storage ect.ui input.punish
execute if data storage ect.ui input.crosstags run data modify storage ect.settings contact.crosstags set from storage ect.ui input.crosstags
