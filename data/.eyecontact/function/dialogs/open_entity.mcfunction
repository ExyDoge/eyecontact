# TODO(maintainer): this page is due for a major rework — the current version is far too long.
# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — the "entity types" sub-dialog (entry: snapshot -> deliver -> display)
#
# Called by consume_triggers.mcfunction (state code 4) or by
# /function .eyecontact:dialogs/open_entity
#
# ── Why a sub-menu must rebuild the snapshot ────────────────────────────────────────────────
#   The ect.ui.input left behind by the main menu holds GENERAL settings fields
#   (cur_global_max_distance and friends), nothing like the cur_* this screen needs, so it is
#   removed first and rebuilt.
#
# ── Layer marker (ect.cur.ui = 3)──────────────────────────────────────────────
#   The value lives until the player leaves this screen: sync_cur_ui uses it to decide to sync
#   ect.ui into ect.settings.mono (every switch on this page lives under mono).
#   0 = not in a sub-menu, 1 = mono, 2 = mutual gaze, 3 = entity types.
#   (A defensive `set 0` before the real value was considered and dropped: the layer is already
#    0 whenever this runs outside the dialog path.)
#
# ── Bridge fields: this page needs ONE PER SWITCH ──────────────────────────────────────
#   Every button on this page has the template `/trigger ect.settings.trigger set $(next_x)`,
#   and the `x` in `$(next_x)` MUST be the key of the control it belongs to, because /dialog
#   only substitutes a variable that appears in the template AND shares its name with one of
#   the inputs' keys.
#   → ten switches = ten bridge fields; miss one and you get "No variables in macro", or a
#     button that does nothing.
#   ⚠ The cur_* fields are the concatenated labels: each switch has two pre-written SNBT
#     fragments (current state shown, opposite code sent), stored per language in the i18n
#     table as cur.entity.<key>_<on|off> (lang/zh & lang/en); exactly one is copied in.
# ═══════════════════════════════════════════════════════════════════════════
# (dropped) scoreboard players set @s ect.cur.ui 0 — not needed, see the maintainer note in open_mono.mcfunction
data remove storage ect.ui input
# ── Layer marker (ect.cur.ui = 3, matching sync_cur_ui's criterion)────────────────────
#   0 = not in a sub-menu, 1 = mono, 2 = mutual gaze, 3 = entity types.
#   Layer 3 feeds sync_cur_ui's 1/2/3 dispatch; this page commits on click, so that branch is
#   idempotent.
scoreboard players set @s ect.cur.ui 3

# ── Display snapshot (all of it read from ect.settings)───────────────────────────────────
execute store result storage ect.ui input.cur_toplayer int 1 run data get storage ect.settings mono.toplayer
execute store result storage ect.ui input.cur_toitems int 1 run data get storage ect.settings mono.toitems
execute store result storage ect.ui input.cur_tomobs int 1 run data get storage ect.settings mono.tomobs
execute store result storage ect.ui input.cur_tononmobs int 1 run data get storage ect.settings mono.tononmobs
execute store result storage ect.ui input.cur_playerto int 1 run data get storage ect.settings mono.playerto
execute store result storage ect.ui input.cur_itemsto int 1 run data get storage ect.settings mono.itemsto
execute store result storage ect.ui input.cur_mobsto int 1 run data get storage ect.settings mono.mobsto
execute store result storage ect.ui input.cur_nonmobsto int 1 run data get storage ect.settings mono.nonmobsto
execute store result storage ect.ui input.cur_shield int 1 run data get storage ect.settings mono.shield
execute store result storage ect.ui input.cur_crosstags int 1 run data get storage ect.settings contact.crosstags

# ── Bridge fields (the next_* technique, one per switch)────────────────────────────────────
# ⚠ This page uses ect.settings.trigger (NOT the retired ect.toggle.trigger):
#     the table is in load.mcfunction / consume_triggers (1-20 entity switches, 41-42
#     crosstags). Odd = write 0 (off), even = write 1 (on).
#     NOTE: with the switch to concatenated strings the next_* bridge may no longer be needed,
#     because the whole SNBT fragment — command included — is built as a string.
data modify storage ect.ui input.next_toplayer set value '$(toplayer)'
data modify storage ect.ui input.next_toitems set value '$(toitems)'
data modify storage ect.ui input.next_tomobs set value '$(tomobs)'
data modify storage ect.ui input.next_tononmobs set value '$(tononmobs)'
data modify storage ect.ui input.next_playerto set value '$(playerto)'
data modify storage ect.ui input.next_itemsto set value '$(itemsto)'
data modify storage ect.ui input.next_mobsto set value '$(mobsto)'
data modify storage ect.ui input.next_nonmobsto set value '$(nonmobsto)'
data modify storage ect.ui input.next_shield set value '$(shield)'
data modify storage ect.ui input.next_crosstags set value '$(crosstags)'

# ── String concatenation, then show the dialog ───────────────────────────────────────────────────

# ── i18n: pull the display strings (subtree layout: lang/zh.mcfunction) ────
# One merge per subtree; everything language-specific in the dialog comes from
# ect.lang cur.*, so no open_*/dialog file ever tests the language. The switch
# fragments below come from cur.entity.<key>_<on|off>; the EN labels are kept
# deliberately short for the two-column layout (see lang/en.mcfunction).
data modify storage ect.ui input merge from storage ect.lang cur.common
data modify storage ect.ui input merge from storage ect.lang cur.entity

execute if data storage ect.ui input{cur_toplayer:1} run data modify storage ect.ui input.cur_toplayer set from storage ect.lang cur.entity.toplayer_on
execute if data storage ect.ui input{cur_toplayer:0} run data modify storage ect.ui input.cur_toplayer set from storage ect.lang cur.entity.toplayer_off
execute if data storage ect.ui input{cur_toitems:1} run data modify storage ect.ui input.cur_toitems set from storage ect.lang cur.entity.toitems_on
execute if data storage ect.ui input{cur_toitems:0} run data modify storage ect.ui input.cur_toitems set from storage ect.lang cur.entity.toitems_off
execute if data storage ect.ui input{cur_tomobs:1} run data modify storage ect.ui input.cur_tomobs set from storage ect.lang cur.entity.tomobs_on
execute if data storage ect.ui input{cur_tomobs:0} run data modify storage ect.ui input.cur_tomobs set from storage ect.lang cur.entity.tomobs_off
execute if data storage ect.ui input{cur_tononmobs:1} run data modify storage ect.ui input.cur_tononmobs set from storage ect.lang cur.entity.tononmobs_on
execute if data storage ect.ui input{cur_tononmobs:0} run data modify storage ect.ui input.cur_tononmobs set from storage ect.lang cur.entity.tononmobs_off

execute if data storage ect.ui input{cur_playerto:1} run data modify storage ect.ui input.cur_playerto set from storage ect.lang cur.entity.playerto_on
execute if data storage ect.ui input{cur_playerto:0} run data modify storage ect.ui input.cur_playerto set from storage ect.lang cur.entity.playerto_off
execute if data storage ect.ui input{cur_itemsto:1} run data modify storage ect.ui input.cur_itemsto set from storage ect.lang cur.entity.itemsto_on
execute if data storage ect.ui input{cur_itemsto:0} run data modify storage ect.ui input.cur_itemsto set from storage ect.lang cur.entity.itemsto_off
execute if data storage ect.ui input{cur_mobsto:1} run data modify storage ect.ui input.cur_mobsto set from storage ect.lang cur.entity.mobsto_on
execute if data storage ect.ui input{cur_mobsto:0} run data modify storage ect.ui input.cur_mobsto set from storage ect.lang cur.entity.mobsto_off
execute if data storage ect.ui input{cur_nonmobsto:1} run data modify storage ect.ui input.cur_nonmobsto set from storage ect.lang cur.entity.nonmobsto_on
execute if data storage ect.ui input{cur_nonmobsto:0} run data modify storage ect.ui input.cur_nonmobsto set from storage ect.lang cur.entity.nonmobsto_off

execute if data storage ect.ui input{cur_shield:1} run data modify storage ect.ui input.cur_shield set from storage ect.lang cur.entity.shield_on
execute if data storage ect.ui input{cur_shield:0} run data modify storage ect.ui input.cur_shield set from storage ect.lang cur.entity.shield_off


function .eyecontact:dialogs/entity_settings with storage ect.ui input
