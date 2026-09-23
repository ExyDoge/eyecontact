# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — main tick driver
#
# ⚠ The `at @s` below is NOT optional.
#   `execute as @a` changes the EXECUTOR only, never the execution POSITION.
#   Without `at @s`, `@e[distance=0..45]` is measured from the function's
#   trigger position (near world spawn), not from each player. `at @s` moves
#   the position onto each player, which is what the distance check needs.
#   The same holds for `execute as @e[tag=ectgo] at @s` before entity/to:
#   the raycast inside depends on the execution position being that entity.
#   Rule: every coordinate-dependent selector (distance / dx,dy,dz / local ^)
#   requires the position to be set by at / positioned first.
# ═══════════════════════════════════════════════════════════════════════════

# ── Dialog trigger consumption (must run before the start gate) ────────────
# The settings UI has to work while the effect is stopped, so this is not
# subject to the {start:false} early return. Ordering notes live in
# dialogs/consume_triggers.mcfunction.
function .eyecontact:dialogs/consume_triggers

execute if data storage ect.settings {start:false} run return 0

# ⚠ at @s required: move the position onto each player so distance is player-relative
execute as @a at @s run tag @e[distance=0..45] add ectgo

scoreboard players remove @e[tag=ectgo] ect.timer 1
scoreboard players remove @e[tag=ectgo] ect.contact 1

execute as @e[tag=ectgo] if score @s ect.timer matches ..0 run scoreboard players set @s ect.timer 0
execute as @e[tag=ectgo] if score @s ect.contact matches ..0 run scoreboard players set @s ect.contact 0

execute as @a[advancements={.eyecontact:shield=true}] run tag @s add shield

# ⚠ at @s required: move the position onto the tagged entity (raycast depends on it)
execute as @e[tag=ectgo] at @s run function .eyecontact:entity/to with storage minecraft:ect.settings

tag @a remove shield
advancement revoke @a only .eyecontact:shield
tag @e[tag=ectgo] remove ectgo
