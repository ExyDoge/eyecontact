# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 总设置对话框
#
# ⚠ 宏套娃解法（next_key 技法）——本数据包踩过两次的坑：
#
#   对话框 action.template 必须在**运行时**保留一个未解析的 $(变量)，
#   但本文件自身是宏函数，外层解析会把 template 里的 $(变量) 一并吃掉，
#   于是对话框运行时报 "No variables in macro"。
#
#   解法：
#     ① template 写死为   /trigger ect.distance.trigger set $(next_key)
#     ② 在 SNBT 里放一个字符串字段  next_key:"$(next_key)"
#        —— 外层解析把它的内容替换成字面量  $(max_distance)
#     ③ 该字面量作为 next_key 的值交给对话框；
#        对话框运行时再把 template 里的 $(next_key) 替换成 $(max_distance)
#     ④ inputs 里的 key 正是 max_distance，于是最终命令是
#        /trigger ect.distance.trigger set <滑块的值>
#
#   于是 $(next_key) 起到了"把未解析的宏变量递交给对话框"的桥接作用。
#
#   本文件里三种 $() 的分工：
#     $(cur_*)     → 显示值，由 storage ect.ui input 在外层注入
#     $(next_key)  → 桥接字段，外层注入后把自己变成 $(max_distance)
#     max_distance → inputs 的 key，仅对话框运行时使用
#
# 存储分层（与 ect.settings 分离）：
#   ect.ui.input.*   ← 显示层：从 ect.settings 快照
#   ect.ui.output.*  ← 输出层：接收对话框提交，再写回 ect.settings
#
# 调用：function .eyecontact:dialogs/settings with storage ect.ui input
# ═══════════════════════════════════════════════════════════════════════════

# ⚠ 动作类型选择说明：
#   dynamic/run_command 的 template **必须含宏变量**，否则同样报 No variables。
#   故本文件所有按钮一律用 $(next_key) 桥接，即使某些按钮并不真的需要输入值
#   —— 这样每行都合法，且不依赖 dynamic/custom 的服务端支持（原版未验证）。
#
# 调用：function .eyecontact:dialogs/settings with storage ect.ui input
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",title:"\u00a7a\u00a7lEyeContact \u00a7r\u00a77\u00a7l总设置",next_key:"$(next_key)",body:[{type:"minecraft:plain_message",contents:"\u00a77看一眼就爆炸。\n\u00a77当前最大视线距离\u00a7f: \u00a7e$(cur_global_max_distance) \u00a78格"}],inputs:[{type:"minecraft:number_range",key:"max_distance",label:"\u00a7f全局最大视线距离",start:1.0,end:32.0,step:1.0,initial:$(cur_global_max_distance)}],actions:[{label:"\u00a7a\u00a7l开始游戏",action:{type:"dynamic/run_command",template:"/trigger ect.start.trigger set $(next_key)"}},{label:"\u00a7f\u00a7l应用距离",action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(next_key)"}},{label:"\u00a7b单次注视设置",action:{type:"dynamic/run_command",template:"/trigger ect.mono.trigger set $(next_key)"}},{label:"\u00a7b对视设置",action:{type:"dynamic/run_command",template:"/trigger ect.contact.trigger set $(next_key)"}},{label:"\u00a7b实体类型设置",action:{type:"dynamic/run_command",template:"/trigger ect.entity.trigger set $(next_key)"}},{label:"\u00a77关闭",action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(next_key)"}}]}
