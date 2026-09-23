# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — write the submitted mono-settings values back into ect.settings.mono
#
# Called by consume_triggers.mcfunction right after it reads ect.ui.input.timer / .punish:
#   function .eyecontact:dialogs/apply_mono
#
# ── ⚠️ This file is a PLAIN function, not a macro one (it has no `$` line at all)───────────────
#   So the caller must NOT pass `with storage ect.ui input`: that form exists to pass
#   arguments to a MACRO function; here it does nothing, and it misleads later readers
#   into believing this file is a macro.
#   The real incident: a call was written as
#     `function ...:apply_distance with storage ect.ui distance`
#   although apply_distance has no `$` line at all.
#   This file reads its own values with `data modify ... set from storage ect.ui input.<field>`.
#
# ── Field-name alignment (important)───────────────────────────────────────────────────────
#   The tail of the storage path read here must have the SAME name as the dialog
#   input control's `key`:
#       control key:"timer"  → ect.ui.input.timer  → writes mono.timer
#       control key:"punish" → ect.ui.input.punish → writes mono.punish
#   When the names do not match, the UI stays clickable: the change has no effect
#   and NOTHING is reported.
#   Adding a control: add a line here first, then use the same key in mono_settings.mcfunction.
#
#   ⚠ The same key may be reused across modes: the contact branch reads the SAME
#      input.timer / input.punish and writes them to contact.* instead (see
#      apply_contact.mcfunction). The MODE is decided by WHICH function is called,
#      not by the field name, so both pages may use identical control keys.
#
# ── Why there is one hard-coded command per key ────────────────────────────────────────────────
#   A `data modify` path is PARSE-TIME syntax and cannot be assembled by a macro, so
#   `data modify storage ect.settings mono.$(key) set ...` is impossible.
#   The workable approach is a flat static file: one more field, one more line.
#
# ── Why existence is tested with execute if data ─────────────────────────────────────────
#   The UI may submit only some of its controls (a slider dragged, an option left
#   untouched), and a missing field must be neither written as empty nor cleared.
#   ⚠ `execute if data` supports NO numeric range ({timer:2..} is invalid): it can
#      only test existence or an exact value. Only existence is used here.
# ═══════════════════════════════════════════════════════════════════════════

execute if data storage ect.ui input.timer run data modify storage ect.settings mono.timer set from storage ect.ui input.timer
execute if data storage ect.ui input.punish run data modify storage ect.settings mono.punish set from storage ect.ui input.punish

# reverse is NOT handled here: it goes through the 17/18 state codes of
# ect.settings.trigger and is merged directly by consume_triggers (see that file's
# interface table). Keeping "this switch was clicked" and "this slider was dragged"
# on separate interfaces is much cleaner than layering more staging onto one path
# (which would also mean worrying about the rebuild order).