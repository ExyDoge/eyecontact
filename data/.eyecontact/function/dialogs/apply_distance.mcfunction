# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — apply the "max view distance" setting
#
# Called from one place:
#   consume_triggers.mcfunction (when ect.distance.trigger reads as valid):
#       function .eyecontact:dialogs/apply_distance with storage ect.ui distance
#
# ── Key: the argument path must stop on the compound tag CONTAINING count ─────────────────────────
#   `with storage <source> <path>` uses the value at that path as the argument
#   table, and a macro looks up $(count) — so the path must stop at the compound:
#       OK  with storage ect.ui distance       → {count:32} → $(count) = 32
#       BAD with storage ect.ui distance.count → 32 (bare int) → no $(count)
#   Official wording (/Commands/function): the path "Should be a path of a single
#   compound tag". The pitfall we hit: `with storage ect.ui input.count`.
#
# ── Why there is no range check ──────────────────────────────────────────────────────
#   1. The slider is already bounded to 1-32, so the data is always valid.
#   2. `execute if data` supports NO numeric range ({count:2..} is invalid): it
#      can only test existence or an exact value ({count:1}). A real comparison
#      would need a predicate + number provider:
#        https://minecraft.wiki/w/Predicate
#        https://minecraft.wiki/w/Number_provider
#
# ── The slider display value is written back only on success ──────────────────────────────────────────────────
#   The function ends with `return 1`; the #ect_distance scoreboard sync is
#   described in load / open.
#   ⚠ That scoreboard holds the last SUBMITTED value, not the slider's live
#   position (the slider never reports back).
# ═══════════════════════════════════════════════════════════════════════════

# Write the value into both modes' distance fields and into the interface field
#
# ── Consumers (as of 2026-09-25) ───────────────────────────────────────────
#   global_max_distance  gates the FIRST raycast (entity/to, layer 1)
#   contact.max_distance gates the SECOND raycast (entity/back_ray, the
#                        mutual-gaze check)
#   mono.max_distance    currently has NO reader — it used to feed the layer-2
#                        raycast, which now correctly reads the contact side.
#                        It is still kept in sync here so a future per-mode
#                        layer-1 range can adopt it without a migration; drop
#                        it if that never happens.
data modify storage ect.settings mono.max_distance set from storage ect.ui distance.count
data modify storage ect.settings contact.max_distance set from storage ect.ui distance.count
data modify storage ect.settings global_max_distance set from storage ect.ui distance.count

# Sync the slider display value (the scoreboard is an int; for 1-32 it equals the original value)
execute store result score #ect_distance ect.distance run data get storage ect.settings global_max_distance
return 1
