# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — pick the display language: copy zh or en into ect.lang.cur
#
# Called from two places:
#   load.mcfunction   every /reload — this is also what makes wording edits in
#                     lang/zh / lang/en propagate after a reload
#   lang/toggle       after the 语言 / Language button flipped ect.settings.lang
#
# ── Criterion ──────────────────────────────────────────────────────────────
#   ect.settings.lang == "en"  → English
#   anything else              → Chinese; `unless` also covers the field being
#   missing entirely (worlds configured before the i18n layer existed), which
#   is why load still seeds the default separately.
#
# ── Why a full copy instead of a second indirection ────────────────────────
#   The dialog files reference $(t_*) straight out of ect.ui input, and the
#   open_* files read ONE fixed source path (ect.lang cur.…). Doing the
#   language branch HERE — once, in a single pair of commands — keeps every
#   other file language-blind; no open_*/dialog file ever tests the language.
# ═══════════════════════════════════════════════════════════════════════════

execute if data storage ect.settings {lang:"en"} run data modify storage ect.lang cur set from storage ect.lang en
execute unless data storage ect.settings {lang:"en"} run data modify storage ect.lang cur set from storage ect.lang zh
