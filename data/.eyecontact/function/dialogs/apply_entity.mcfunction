# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — write the submitted entity-type settings back into ect.settings.mono
#
# Called by sync_cur_ui.mcfunction when ect.cur.ui == 3:
#   function .eyecontact:dialogs/apply_entity
#
# ── Data source: ect.ui input.<key>, one existence test per field ──────────────────────
#   Each switch on the entity page carries its own cast inside its Apply button:
#       /data modify storage ect.ui input.<key> set value $(next_value)
#   → the value already sits under its own key the moment it is clicked (which key is
#     written is hard-coded in the command).
#   This file only moves it into ect.settings.mono when LEAVING the sub-menu.
#
#   ⚠ There is therefore NO "which switch was clicked" test: a key exists only once it
#      has been clicked, and `execute if data` IS that test.
#   ⚠ The value comes from /dialog's boolean substitution, `true` / `false`, which land
#      in SNBT as 1b / 0b (valid bytes). A plain `set from` is enough — do NOT convert
#      with `store result ... int` here, that is for `/trigger set <number>`; this path
#      never goes through a scoreboard.
#
# ── Field-name alignment ──────────────────────────────────────────────────────────────
#   The storage path tail == the dialog input control's key == the key under ect.settings.mono.
#   All three must match, otherwise the UI is clickable, reports nothing, and does nothing.
#   Adding a switch: add an input, put the same key in its action template, add a line here.
#
# ── ⚠️ A symptom of a hard /dialog limit (not a bug)─────────────────────────────────
#   A `boolean` input's `initial` is [Boolean] (true/false), so a $(cur_x) interpolation
#   is rejected once the SNBT is parsed (type mismatch). Every checkbox on this page
#   therefore ALWAYS starts unchecked: it does not display the saved value, and the saved
#   value is reflected in ect.settings only.
#   user note: the real reason boolean was dropped is that every change then required
#   pressing its action button, which made the page far too long. Do not mix this up with
#   the `initial` limitation above. Note this down.
# ═══════════════════════════════════════════════════════════════════════════

# ── Can be watched by others ────────────────────────────────────────────────────────────
execute if score @s ect.settings.trigger matches 2 run data merge storage ect.settings {mono:{toplayer:1}}
execute if score @s ect.settings.trigger matches 4 run data merge storage ect.settings {mono:{toitems:1}}
execute if score @s ect.settings.trigger matches 6 run data merge storage ect.settings {mono:{tomobs:1}}
execute if score @s ect.settings.trigger matches 8 run data merge storage ect.settings {mono:{tononmobs:1}}

# ── Can watch others ──────────────────────────────────────────────────────────
execute if score @s ect.settings.trigger matches 10 run data merge storage ect.settings {mono:{playerto:1}}
execute if score @s ect.settings.trigger matches 12 run data merge storage ect.settings {mono:{itemsto:1}}
execute if score @s ect.settings.trigger matches 14 run data merge storage ect.settings {mono:{mobsto:1}}
execute if score @s ect.settings.trigger matches 16 run data merge storage ect.settings {mono:{nonmobsto:1}}

# ── Cannot be watched by others ────────────────────────────────────────────────────────────
execute if score @s ect.settings.trigger matches 1 run data merge storage ect.settings {mono:{toplayer:0}}
execute if score @s ect.settings.trigger matches 3 run data merge storage ect.settings {mono:{toitems:0}}
execute if score @s ect.settings.trigger matches 5 run data merge storage ect.settings {mono:{tomobs:0}}
execute if score @s ect.settings.trigger matches 7 run data merge storage ect.settings {mono:{tononmobs:0}}

# ── Cannot watch others ──────────────────────────────────────────────────────────
execute if score @s ect.settings.trigger matches 9 run data merge storage ect.settings {mono:{playerto:0}}
execute if score @s ect.settings.trigger matches 11 run data merge storage ect.settings {mono:{itemsto:0}}
execute if score @s ect.settings.trigger matches 13 run data merge storage ect.settings {mono:{mobsto:0}}
execute if score @s ect.settings.trigger matches 15 run data merge storage ect.settings {mono:{nonmobsto:0}}


# ── Behaviour switches ────────────────────────────────────────────────────────────────
execute if score @s ect.settings.trigger matches 19 run data merge storage ect.settings {mono:{shield:0}}
execute if score @s ect.settings.trigger matches 20 run data merge storage ect.settings {mono:{shield:1}}
execute if score @s ect.settings.trigger matches 41 run data merge storage ect.settings {contact:{crosstags:0}}
execute if score @s ect.settings.trigger matches 42 run data merge storage ect.settings {contact:{crosstags:1}}
execute if score @s ect.settings.trigger matches 17 run data merge storage ect.settings {mono:{reverse:0}}
execute if score @s ect.settings.trigger matches 18 run data merge storage ect.settings {mono:{reverse:1}}

# ── Reopen the dialog ────────────────────────────────────────────────────────────────
execute if score @s ect.settings.trigger matches 1.. run scoreboard players set @s ect.ui.trigger 4
execute if score @s ect.settings.trigger matches 17..18 run scoreboard players set @s ect.ui.trigger 0
execute if score @s ect.settings.trigger matches 41.. run scoreboard players set @s ect.ui.trigger 3
# State codes are matched from small to large, so [1,16] lands on 4, [17,18] on 0 (no
# refresh) and [41,42] on 3, without interfering with each other. (21-23 never reach this
# point: they are excluded by the `unless` above.)
