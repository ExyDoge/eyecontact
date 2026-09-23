# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — mutual-gaze timing and verdict
#
# ---------------------------------------------------------------- Context facts
# Called by the second raycast layer of rfront / rreverse. On entry:
#     @s = the WATCHER (the entity looking at the other one; it holds the look tag)
#     @n[tag=ectgo,distance=0..0] = the WATCHED entity (at the watcher's position)
# Note: the watched entity has ectgo and does NOT have look; the watcher has look.
#       `@n[tag=ectgo,distance=0..0]` therefore locates the watched entity from the
#       watcher, and @n excludes the executor itself (the watcher has no ectgo tag:
#       the two tag sets are mutually exclusive).
#
# ---------------------------------------------------------------- Key constraint
# `execute ... run execute ...` has NO combined effect (true on both Java and Bedrock).
# The following two lines are exactly equivalent:
#     execute as @e[type=armor_stand] as @e[type=armor_stand] run summon armor_stand
#     execute as @e[...] run execute as @e[...] run execute run execute run summon armor_stand
# i.e. NESTED execute does not stack executor context: an inner @s is still the entity
# the outer clause switched to.
# Source: https://minecraft.wiki/w/Commands/execute
# Two entities therefore CANNOT be compared by "outer as the watcher + inner run execute
# to test the watched one".
#
# ---------------------------------------------------------------- How return behaves
# `return 0` TERMINATES the rest of the current function (not merely that line).
# Source: https://minecraft.wiki/w/Commands/return
# This file uses it for the early bail when crosstags = 0.
# ═══════════════════════════════════════════════════════════════════════════

# ── crosstags = 0: only same-class entities may hold a mutual gaze; different classes bail ──────────────────────
# Test "are the watcher and the watched entity of the same class?" once per class; the
# four classes are mutually exclusive and exhaustive, so at most one can hit, and a hit
# returns 0 immediately without adding to ect.contact.
#
# Each line constrains both entities inside ONE selector, using @s (the watcher) and
# @n[tag=ectgo] (the watched one) — the only way to refer to both at the same time.

execute if data storage ect.settings {contact:{crosstags:0}} unless entity @s[type=player] unless entity @n[tag=ectgo,distance=0..0,type=player] run return 0
execute if data storage ect.settings {contact:{crosstags:0}} unless entity @s[type=item] unless entity @n[tag=ectgo,distance=0..0,type=item] run return 0
execute if data storage ect.settings {contact:{crosstags:0}} unless entity @s[type=#.eyecontact:mobs] unless entity @n[tag=ectgo,distance=0..0,type=#.eyecontact:mobs] run return 0
execute if data storage ect.settings {contact:{crosstags:0}} unless entity @s[type=!player,type=!item,type=!#.eyecontact:mobs] unless entity @n[tag=ectgo,distance=0..0,type=!player,type=!item,type=!#.eyecontact:mobs] run return 0

# ── Accumulate the gaze timer and test the punishment threshold ──────────────────────────────────
scoreboard players add @s ect.contact 2

$execute if score @s ect.contact matches $(timer).. run function .eyecontact:punishments/apply with storage ect.settings contact
