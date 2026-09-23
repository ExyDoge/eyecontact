# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — load / initialization
# ═══════════════════════════════════════════════════════════════════════════

# ── Scoreboard objectives ──────────────────────────────────────────────────────────────
scoreboard objectives add ect.timer dummy
scoreboard objectives add ect.contact dummy

# Trigger objectives: players fire these with their own permission level, so no operator grant is needed
scoreboard objectives add ect.settings.trigger trigger
scoreboard objectives add ect.timer.trigger trigger

# ── Dialog UI input / display objectives ───────────────────────────────────────────
# Design: route actions through STATE CODES on shared objectives instead of
# giving every dialog its own trigger.
#   ect.ui.trigger  dialog ACTION state code (a press resets it to 0):
#                     1=start/pause 2=open mono 3=open contact 4=open entity
#                     5=back to main settings 6=close
#                     ⚠ No 7/8/9: a sub-menu's Apply REUSES the code that
#                     opened it (2/3/4) — same dialog, just reopened.
#   ect.cur.ui      which layer is currently open (dummy, persists):
#                     0=not in a sub-menu (main menu / closed)
#                     1=mono settings  2=contact settings  3=entity settings
#                   ⚠ Only this identifies which sub-menu is submitting:
#                     Apply merely stages values in ect.ui, and the real sync
#                     into ect.settings happens when LEAVING the sub-menu
#                     (back button or ESC), when ect.ui.trigger is already 5.
#   ect.distance.trigger  number input: max view distance (written only by the
#                         Apply-distance button)
#   ect.timer.trigger     number: mono gaze-duration threshold (-1 = no value)
#   ect.settings.trigger  1-2 toplayer / 3-4 toitems / 5-6 tomobs / 7-8 tononmobs / 9-10 playerto / 11-12 itemsto / 13-14 mobsto / 15-16 nonmobsto / 17-18 reverse / 19-20 shield / 21-23 punish / 41-42 crosstags(contact)
#   user note: keep this information in sync with the code. reverse keeps a boolean; the other boolean controls are to be dropped in favour of action-label buttons.
#   ect.distance          DISPLAY level: fake player #ect_distance holds the
#                         last SUBMITTED slider value, read by open to seed the
#                         dialog `initial`.
#                         ⚠ Not the slider's live position — the slider only
#                         reports back when its button is pressed.
#   A new dialog only needs a new state code, never a new trigger objective.
# ⚠ Naming rule for new sub-menu controls:
#     control key == ect.ui.input.<field> == ect.settings.<mode>.<target key>
#     e.g. key:"timer" → input.timer → mono.timer.
#     A mismatch is clickable, silently ineffective, and reports no error.
scoreboard objectives add ect.ui.trigger trigger
scoreboard objectives add ect.distance.trigger trigger
scoreboard objectives add ect.distance dummy
scoreboard objectives add ect.cur.ui dummy

# NOTE 1: every trigger above is fired by the player through /trigger, so it does
#         NOT raise the permission confirmation prompt. Writing storage directly
#         with /data merge would request operator approval every time.
# NOTE 2: a trigger enable is ONE-SHOT: it must be re-enabled after being consumed
#         (see dialogs/consume_triggers).
# NOTE 3: `scoreboard objectives add` fails on an objective that already exists,
#         which is what load wants: a repeated reload neither resets values nor
#         aborts the commands that follow.

# ── Initial settings ──────────────────────────────────────────────────────────────

# user note: crosstags currently supports exclusion on the mutual-gaze side only,
# not for one-way looking at other entities, so mono's crosstags was removed —
# do not expose an interface for it when building other UI.
execute unless data storage ect.settings init run data merge storage ect.settings \
    {mono:{\
        toplayer:1,\
        toitems:1,\
        tomobs:1,\
        tononmobs:1,\
        playerto:1,\
        itemsto:1,\
        mobsto:1,\
        nonmobsto:1,\
        timer:80,\
        punish:21,\
        reverse:0,\
        shield:1,\
        key:'timer',\
        max_distance:32\
    },\
    contact:{\
        crosstags:1,\
        timer:5,\
        punish:21,\
        key:'contact',\
        max_distance:32\
    },\
    init:1,\
    global_max_distance:32\
    }

data merge storage ect.settings {start:false}

# Slider display value: mirror the real config so the first open never has a missing
# `initial` (which would break macro resolution).
execute store result score #ect_distance ect.distance run data get storage ect.settings global_max_distance

# ── Enable triggers for all players ──────────────────────────────────────────────────
scoreboard players enable @a ect.settings.trigger
scoreboard players enable @a ect.timer.trigger
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.ui.trigger

# ── Load message ────────────────────────────────────────────────────────────────
# Only one entry point is kept (open the settings UI): start/pause now lives inside
# that dialog, so the separate clickable text is no longer needed.
tellraw @a "\u00a7a[ECT]已重新加载！"
tellraw @a [{text:"§a§n点击此处§r§7打开设置界面",click_event:{action:"run_command",command:"/function .eyecontact:dialogs/open"}}]
