# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — second-layer raycast (the mutual-gaze / back-gaze check)
#
# Called from rfront / rreverse at the exact point where the layer-2 raycast
# used to sit inline. It exists as a separate file because of a macro limit:
#   * mcfunction macro references accept TOP-LEVEL keys only (a-z A-Z 0-9 _,
#     no dot paths), so a caller whose argument table is the mono compound
#     (rfront/rreverse, whose argument table IS the mono compound) cannot
#     also read contact.max_distance from that table.
#   * This file is called `with storage ect.settings contact`, so its
#     $(max_distance) resolves to contact.max_distance — the back-gaze ray
#     range is now really the contact-side setting. (It used to read
#     mono.max_distance; apply_distance writes both equal, so there is no
#     behaviour change today, but the key is now the intended one and
#     mono.max_distance no longer has any reader.)
#
# ── Context on entry ───────────────────────────────────────────────────────
#   @s = the WATCHED entity (the raycast origin; the same executor rfront /
#        rreverse had). It is bracketed with the transient `ectwatched` tag so
#        that contact.mcfunction — which runs as the WATCHER, at the watcher's
#        position, and therefore cannot pick the watched entity by distance —
#        can address it as @n[tag=ectwatched] for the crosstags check.
#   The tag exists ONLY inside this call (added here, removed here), and at
#   most one entity holds it at any moment: entity/to chains run sequentially,
#   one entity's to-call completing before the next starts.
# ═══════════════════════════════════════════════════════════════════════════

tag @s add ectwatched
$function #bs.view:as_aimed_entity {run:"execute at @s[tag=look] run function .eyecontact:entity/contact with storage ect.settings contact",with:{max_distance:$(max_distance)}}
tag @s remove ectwatched
