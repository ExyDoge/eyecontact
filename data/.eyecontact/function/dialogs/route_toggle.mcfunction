# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — start / pause the effect
#
# Called by consume_triggers.mcfunction when ect.ui.trigger == 1.
#
# ── Why this file no longer applies the distance (reverted 2026-09-21)──────────────────────────────
#   The plan was to make Start/Pause a dynamic/run_command button that also
#   applied the slider value, which would have retired the separate "apply
#   distance" button. Testing disproved it:
#     · a dynamic action may carry only ONE command (extra lines are split into
#       chat by the client and raise a confirmation prompt);
#     · joining them into one line with `/` does not work either (the slash is
#       taken as a separator and never detected);
#     · the main menu must stay static (no input value exists when it opens, and
#       betting on "an empty macro argument parses as an empty string" makes the
#       whole screen fail to appear).
#   → distance is applied only by the dedicated button again; this file only
#     flips the state.
#
# ── Why the flip needs two complementary tests, "true first, false second" ──────────────────────────────────────
#   `execute if` is evaluated command by command, so the second test sees the
#   value the first one has just written. The order must therefore be
#     test true  → set false
#     test false → set true
#   Reversed, the value just set to true would be flipped straight back to false.
# ── Note from the maintainer ─────────────────────────────────────────────────────
#   This ordering bug was found and fixed by the maintainer, not by the agent.
#
#   The buggy version was:
#   execute if data storage ect.settings {start:true} run data merge storage ect.settings {start:false}
#   execute if data storage ect.settings {start:false} run data merge storage ect.settings {start:true}
#
#   After a datapack load or /reload, start is false by default, so the first
#   command is skipped and the second one runs — fine.
#   But once the effect has been started, start is true: the first command runs
#   and immediately afterward the second one runs too, flipping start straight
#   back to false. Nothing changes.
#   Two ways to avoid that in this architecture:
#     1. carry the new value in a different variable so the two tests cannot see
#        each other's write (what this file does);
#     2. test whether the first command SUCCEEDED, with
#   execute store success storage ect.ui output.start_success run data merge storage ect.settings {start:false}
#   execute if data storage ect.ui output{start_success:true} run data merge storage ect.settings {start:true}
#   Both cost about the same; method 1 is used here because it is shorter.
#
#   Maintainer's note: the timing issue above belongs in the global AGENTS.md — it
#   matters beyond this pack and should be recorded there.
# ═══════════════════════════════════════════════════════════════════════════

execute if data storage ect.settings {start:true} run data merge storage ect.ui {output:false}
execute if data storage ect.settings {start:false} run data merge storage ect.ui {output:true}
data modify storage ect.settings start set from storage ect.ui output