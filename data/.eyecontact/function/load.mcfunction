# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 加载初始化
# ═══════════════════════════════════════════════════════════════════════════

# ── 计分板目标 ──────────────────────────────────────────────────────────────
scoreboard objectives add ect.timer dummy
scoreboard objectives add ect.contact dummy

# 计分板转 trigger：玩家以自身权限触发，无需管理员授权
scoreboard objectives add ect.settings.trigger trigger
scoreboard objectives add ect.timer.trigger trigger

# ── 对话 UI 的输入 / 显示级计分板 ───────────────────────────────────────────
# 计分板设计：用**状态码分流**，而非每个对话框各占一个 trigger。
#   ect.ui.trigger  对话导航与提交：
#                     1=开始/暂停 2=单次注视 3=对视 4=实体类型
#                     5=返回总设置 6=关闭界面
#                     7=提交单次注视 8=提交对视 9=提交实体类型
#   ect.distance.trigger  数值输入：最大视线距离（只由「应用距离」按钮写）
#   ect.timer.trigger / ect.settings.trigger
#                         子菜单的**值搬运通道**：子对话框的 dynamic 按钮把
#                         控件值 `/trigger … set $(next_x)` 写在这些目标上，
#                         由 consume_triggers 读出来搬进 ect.ui.input。
#   ect.distance          **显示级**：假玩家 #ect_distance 保存"已提交"的滑块值，
#                         供 open 写入对话框的 initial。
#                         ⚠️ 不是滑块当前位置 —— 滑块只在点按钮时才回传。
#   新增对话框只需追加状态码，无需新增 trigger 目标。
# ⚠️ 命名约定（新增子菜单控件时务必遵守）：
#    控件 key == ect.ui.input.<字段名> == ect.settings.<mode>.<目标键名>，三者同名。
#    如 key:"timer" → input.timer → mono.timer。
#    名字对不上时界面能点但改了不生效，且不会有任何报错。
scoreboard objectives add ect.ui.trigger trigger
scoreboard objectives add ect.distance.trigger trigger
scoreboard objectives add ect.distance dummy

# NOTE 1: 上述 trigger 全部用 /trigger 由玩家触发，因此**不会**触发权限确认弹窗。
#         若改用 /data merge 直接写 storage，则每次都会请求管理员授权。
# NOTE 2: trigger 的 enable 是**一次性**的，消费后必须重新 enable（见 dialogs/consume_triggers）。
# NOTE 3: scoreboard objectives add 对已存在的目标会失败，这正是 load 想要的
#         （重复 reload 不会重置数值，也不会报错中断后续命令）。

# ── 初始化设置 ──────────────────────────────────────────────────────────────

# 用户注：我们现在的crosstags仅支持对视的排除，暂不支持单向看其他实体时候的排除，于是我把mono的crosstags去除了，做其他ui的时候记得不要给它留接口。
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

# 滑块显示值初始化：与真实配置一致，避免首开界面时 initial 缺值导致宏解析失败
execute store result score #ect_distance ect.distance run data get storage ect.settings global_max_distance

# ── 为所有玩家启用 trigger ──────────────────────────────────────────────────
scoreboard players enable @a ect.settings.trigger
scoreboard players enable @a ect.timer.trigger
scoreboard players enable @a ect.distance.trigger
scoreboard players enable @a ect.ui.trigger

# ── 加载提示 ────────────────────────────────────────────────────────────────
# 只保留「打开设置界面」一个入口：开始/暂停已并入该界面，不再需要单独的点击文本。
tellraw @a "\u00a7a[ECT]已重新加载！"
tellraw @a [{text:"§a§n点击此处§r§7打开设置界面",click_event:{action:"run_command",command:"/function .eyecontact:dialogs/open"}}]
