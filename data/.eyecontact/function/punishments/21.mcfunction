# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — punishment 21: a primed creeper (the original punishment)
#
# ── Why the CustomName is written in a second command ──────────────────────
#   The name follows the language setting (ect.lang cur.punish21.name), and a
#   summon literal cannot reference storage. So: summon WITHOUT the name but
#   with a one-off tag, then copy the name in with `data modify entity … set
#   from storage` and drop the tag. Same-tick ordering runs these commands
#   before the creeper's first tick, so the name lands before the Fuse:0
#   explosion; if that assumption ever broke, the fallback would be a nameless
#   creeper — harmless.
# ⚠ Untested in game (i18n rework 2026-09-25); the pre-i18n version carried the
#   Chinese name inline in the summon. (zh: 眼神互动の社恐 / en: The Awkward
#   Stare — edit the wording in lang/zh & lang/en, not here.)
# ═══════════════════════════════════════════════════════════════════════════

summon creeper ~ ~ ~ {Fuse:0,ExplosionRadius:2,ignited:1b,Tags:["ect.punish21_name"]}
data modify entity @e[type=creeper,tag=ect.punish21_name,limit=1] CustomName set from storage ect.lang cur.punish21.name
tag @e[type=creeper,tag=ect.punish21_name,limit=1] remove ect.punish21_name
