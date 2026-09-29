# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — mutual-gaze timing and verdict
#
# ---------------------------------------------------------------- Context facts
# Called by the second raycast layer (entity/back_ray) of rfront / rreverse:
#     @s = the WATCHER (the entity looking at the other one; it holds the look
#          tag — it is the ONLY look-holder while its own to-call is running,
#          which is what makes a hit here a strict same-tick mutual gaze)
#     @n[tag=ectwatched] = the WATCHED entity (the raycast origin; back_ray
#          brackets the raycast with the tag, so it is the only holder here)
#     execution position = the watcher's position (back_ray's callback does
#          `execute at @s[tag=look]`), which is why the watched entity must be
#          addressed by tag, not by distance.
#   Nested `execute` does NOT stack executor context, so two entities cannot
#   be compared by "outer as A + inner run execute as B" — the tag above is
#   the only way to have both entities selectable at the same time.
#
#   ⚠ Two earlier assumptions in this header were WRONG and cost a dead
#     feature (fixed 2026-09-25):
#     1. "the watcher has no ectgo tag" — false: only ectgo-tagged entities
#        ever run entity/to, so the watcher always holds ectgo.
#     2. "@n excludes the executor" — false: @n is @e[sort=nearest,limit=1]
#        and happily selects @s itself. The old @n[tag=ectgo,distance=0..0]
#        therefore resolved to the WATCHER, never to the watched entity.
#
# ---------------------------------------------------------------- How return behaves
# `return 0` TERMINATES the rest of the current function (not merely that
# line). Source: https://minecraft.wiki/w/Commands/return
# The crosstags guard below uses it; because the guard lives HERE and not in
# rfront/rreverse, an early bail only skips the contact accumulation — the
# caller still reaches its own mono threshold check afterwards.
# ═══════════════════════════════════════════════════════════════════════════

# ── crosstags = 0: only same-class pairs may hold a mutual gaze ────────────
# The watcher and the watched entity each belong to exactly one of four
# mutually exclusive, exhaustive classes (player / item / #.eyecontact:mobs /
# everything else). "Same class" therefore means: for the ONE class C of @s,
# the watched entity must also be C — one line per class:
#     bail  iff  @s is C  AND  @n[tag=ectwatched] is NOT C
# At most one line's `if` can match; a same-class partner then fails that
# line's `unless` and the pair passes through.
#
# ⚠ Logic note (the previous version was a dead branch, fixed 2026-09-25):
#   writing the test as `unless @s[C] unless @n[C]` — bail when NEITHER is C —
#   ANDs four such lines into "the pair must cover all four classes", which is
#   impossible with two entities. Every pair bailed, so crosstags=0 silenced
#   ALL contact scoring instead of restricting it to same-class pairs. The
#   direction of the first test is the whole difference: `if @s[C]` (the
#   watcher is C but the partner is not), not `unless`.
execute if data storage ect.settings {contact:{crosstags:0}} if entity @s[type=player] unless entity @n[tag=ectwatched,type=player] run return 0
execute if data storage ect.settings {contact:{crosstags:0}} if entity @s[type=item] unless entity @n[tag=ectwatched,type=item] run return 0
execute if data storage ect.settings {contact:{crosstags:0}} if entity @s[type=#.eyecontact:mobs] unless entity @n[tag=ectwatched,type=#.eyecontact:mobs] run return 0
execute if data storage ect.settings {contact:{crosstags:0}} if entity @s[type=!player,type=!item,type=!#.eyecontact:mobs] unless entity @n[tag=ectwatched,type=!player,type=!item,type=!#.eyecontact:mobs] run return 0

# ── Accumulate the gaze timer and test the punishment threshold ────────────
# Each side of a mutual gaze gets its own +3 through its OWN to-call chain
# (E's chain credits E, H's chain credits H). Per-entity the net gain is
# +3 here minus the -1 decay in tick.mcfunction = +2/tick — the SAME rate as
# mono, which is what makes the ×40 slider conversion in
# dialogs/consume_triggers (threshold = slider seconds × 40) exact for BOTH
# modes. (Raised from +2 on 2026-09-25: at +2 the net rate was +1/tick and
# this page's slider took twice the labelled seconds; verified in game.)
# Default contact.timer=5 now crosses on the 2nd gaze tick (≈0.1 s) — an
# intentional sensitivity bump accepted with this change.
scoreboard players add @s ect.contact 3

$execute if score @s ect.contact matches $(timer).. run function .eyecontact:punishments/apply with storage ect.settings contact
