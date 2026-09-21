# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 「单次注视设置」对话框
#
# 调用：function .eyecontact:dialogs/mono_settings with storage ect.ui input
#       （入口是 open_mono.mcfunction：它负责建快照 + 桥接字段）
#
# ── 这个界面管什么 ──────────────────────────────────────────────────────────
#   只看 ect.settings.mono.*，命中逻辑见 entity/rfront.mcfunction：
#     timer    注视计数阈值。被看者每 tick 给 ect.timer +3，
#              达到 $(timer).. 就调 punishments/apply。默认 80。
#     punish   惩罚种类，值是函数名后缀：21 / 22 / 23
#              （forward: .eyecontact:punishments/21|22|23）
#
# ── 宏变量的三层分工（与 settings.mcfunction 同构）──────────────────────────
#   $(cur_timer) / $(cur_punish)  显示值，由 storage ect.ui input 在外层宏注入
#   $(next_timer) / $(next_punish) 桥接占位符 → 外层解析后留下 $(timer) / $(punish)
#   timer / punish                inputs 的 key，仅由 /dialog 在运行时解析
#
#   ⚠️ 一个宏行会把**所有** $(KEY) 当成自己的参数，少一个就报错并废掉整个文件；
#      所以 open_mono 写下的两个桥接字段一个都不能少，
#      且两个都必须在模板里被用到（保持一一对应，便于以后增删）。
#
# ── 一个 dynamic/run_command 只能带一条命令（实测）──────────────────────────
#   多行会被客户端拆开，第二行连同前导 `/` 变成聊天内容并弹
#   「你尝试执行的命令无法识别或无效」确认框（用户实测截图，本文件因此返工两次）。
#   故：**一个按钮只干一件事**，每个输入控件配一个自己的应用按钮。
#
# ── 输入值是怎么送出界面的（关键）───────────────────────────────────────────
#   /dialog 处理动作时，会把 template 里**所有** $(key) 用对应控件的当前值替换，
#   再把整条命令交给服务端执行。模板形如：
#       计时 → /trigger ect.timer.trigger set $(next_timer)
#              外层宏先把 $(next_timer) 换成 $(timer)，/dialog 再换成具体数字，
#              最终就是 `/trigger ect.timer.trigger set 42`（单行、可执行）。
#       惩罚 → /trigger ect.settings.trigger set $(next_punish)
#
#   于是两个值都落在**计分板**上，由 consume_triggers 读出来落盘：
#       ect.timer.trigger      → ect.ui.input.timer  → mono.timer
#       ect.settings.trigger   → ect.ui.input.punish → mono.punish
#   ⚠️ 这与主菜单「应用距离」走 ect.distance.trigger 是同一套机制 ——
#      不依赖"输入值会自动进 storage"这种没实测过的行为。
#
# ── 落盘字段名对齐（重要）───────────────────────────────────────────────────
#   consume_triggers 用 **template 里的控件 key** 作为写入 ect.ui.input 的字段名，
#   而 apply_fields 是按 ect.settings.<mode> 下的目标键名逐行读的。
#   所以 key 必须与目标键名同名：
#       key:"timer"  → input.timer  → mono.timer
#       key:"punish" → input.punish → mono.punish
#   曾把 key 写成 "value"，而 apply_fields 找的是 input.timer —— 名字对不上，
#   界面上改了不生效。**新增控件时两个名字必须一致。**
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",columns:1,pause:false,after_action:"none",title:"§b§l单次注视设置",next_timer:"$(next_timer)",next_punish:"$(next_punish)",body:[{type:"minecraft:plain_message",contents:"§7看向别的实体并持续一定时间即触发惩罚。\n\n§8注视时长：计数每刻 +3，达到阈值就触发。默认 80（约 4 秒）。\n§8两项都不会随拖动实时生效，改完请点各自下方的「应用」按钮。"}],inputs:[{type:"minecraft:single_option",key:"punish",label:"§f惩罚种类",options:[{id:"21",display:"§f21 · 点燃的苦力怕"},{id:"22",display:"§8 22 · 冻结（占位，未实现）"},{id:"23",display:"§8 23 · 直接伤害（占位，未实现）"}]},{type:"minecraft:number_range",key:"timer",label:"§f注视时长阈值",start:1.0,end:240.0,step:1.0,initial:$(cur_timer)}],actions:[{label:"§a应用注视时长",width:220,action:{type:"dynamic/run_command",template:"/trigger ect.timer.trigger set $(next_timer)"}},{label:"§a应用惩罚种类",width:220,action:{type:"dynamic/run_command",template:"/trigger ect.settings.trigger set $(next_punish)"}}],exit_action:{label:"§7返回",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 5"}}}
