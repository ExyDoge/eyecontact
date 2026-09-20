# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 加载初始化
# ═══════════════════════════════════════════════════════════════════════════

# ── 计分板目标 ──────────────────────────────────────────────────────────────
scoreboard objectives add ect.timer dummy
scoreboard objectives add ect.contact dummy

# 计分板转 trigger：玩家以自身权限触发，无需管理员授权
scoreboard objectives add ect.settings.trigger trigger
scoreboard objectives add ect.timer.trigger trigger

# ── 对话 UI 的输入级 trigger（对话框按钮 / 滑块提交用）──────────────────────
scoreboard objectives add ect.distance.trigger trigger
scoreboard objectives add ect.start.trigger trigger
scoreboard objectives add ect.mono.trigger trigger
scoreboard objectives add ect.contact.trigger trigger
scoreboard objectives add ect.entity.trigger trigger

# NOTE 1: 上述 trigger 全部用 /trigger 由玩家触发，因此**不会**触发权限确认弹窗。
#         若改用 /data merge 直接写 storage，则每次都会请求管理员授权。
# NOTE 2: trigger 的 enable 是**一次性**的，消费后必须重新 enable（见 dialogs/consume_triggers）。

# ── 初始化设置 ──────────────────────────────────────────────────────────────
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
        crosstags:1,\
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

# ── 为所有玩家启用 trigger ──────────────────────────────────────────────────
scoreboard players enable @a ect.settings.trigger
scoreboard players enable @a ect.timer.trigger
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.start.trigger
scoreboard players enable @a ect.mono.trigger
scoreboard players enable @a ect.contact.trigger
scoreboard players enable @a ect.entity.trigger

# ── 加载提示 ────────────────────────────────────────────────────────────────
tellraw @a "\u00a7a[ECT]已重新加载！\n\u00a7c[WARNING]数据包处于初期开发阶段，遇到任何bug，作者概不负责\n"
tellraw @a [{text:"\u00a7a\u00a7n点击\u00a7c\u00a7l\u00a7n此处\u00a7r\u00a7a\u00a7n以开始游戏",click_event:{action:"run_command",command:"/data merge storage ect.settings {start:true}"}}]
tellraw @a [{text:"\u00a7a\u00a7n或点击此处\u00a7r\u00a77打开设置界面",click_event:{action:"run_command",command:"/function .eyecontact:dialogs/settings"}}]
