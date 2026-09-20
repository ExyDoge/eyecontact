# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 总设置对话框
#
# 调用：function .eyecontact:dialogs/settings with storage ect.ui input
#
# ── 宏变量的三层分工（本文件的核心约定）─────────────────────────────────────
#   $(cur_*)     显示值，由 storage ect.ui input 在外层宏注入
#   $(next_key)  桥接字段，其值在 open.mcfunction 中固定为 '$(max_distance)'
#                外层替换后，template 里就得到 $(max_distance)
#   max_distance inputs 的 key，仅由 /dialog 在运行时解析
#
# ── 按钮类型选择原则 ────────────────────────────────────────────────────────
#   需要把输入控件的值传回来 → dynamic/run_command（template 必须含宏变量）
#   只是执行一个固定动作   → run_command（直接给命令，不需要宏）
#
#   note: dynamic/run_command 的 template 若不含任何宏变量，
#         同样会报 No variables in macro，故不适用。
#
# ── 文本样式 ────────────────────────────────────────────────────────────────
#   直接使用 § 而不是 \u00a7：可被 misode 等预览工具正确识别。
#   预览时把内联(inline)勾选，并手动解析掉第一层宏（$(cur_*) 换成数值），
#   保留第二层参数（$(max_distance) 等）即可看到真实布局。
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",title:"§a§lEyeContact §r§7§l总设置",next_key:"$(next_key)",body:[{type:"minecraft:plain_message",contents:"§7看一眼就爆炸。\n§7当前最大视线距离§f: §e$(cur_global_max_distance) §7格"}],inputs:[{type:"minecraft:number_range",key:"max_distance",label:"§f全局最大视线距离",start:1.0,end:32.0,step:1.0,initial:$(cur_global_max_distance)}],actions:[{label:"§a§l开始游戏",action:{type:"run_command",command:"/data merge storage ect.settings {start:true}"}},{label:"§f§l应用距离",action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(next_key)"}},{label:"§b单次注视设置",action:{type:"run_command",command:"/trigger ect.ui.trigger set 2"}},{label:"§b对视设置",action:{type:"run_command",command:"/trigger ect.ui.trigger set 3"}},{label:"§b实体类型设置",action:{type:"run_command",command:"/trigger ect.ui.trigger set 4"}},{label:"§7关闭",action:{type:"run_command",command:"/dialog clear @s"}}]}
