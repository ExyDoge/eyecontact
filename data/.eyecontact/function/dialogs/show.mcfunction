# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 显示设置对话框（动态构建）
#
# 为什么用宏 + /dialog show 内联定义，而不是静态 data/<ns>/dialog/*.json：
#   对话框要显示【当前设置值】，静态注册的 JSON 无法反映运行时状态。
#   来源：https://minecraft.wiki/w/Commands/dialog
#         https://minecraft.wiki/w/Dialog（内联定义、输入控件、动作格式）
#
# ⚠⚠ 变量名不可撞车（第一版失败的根因）：
#   外层宏注入用的变量名，与对话框 template 里引用的输入 key **不能同名**。
#   否则外层替换会把 template 里的 $(key) 一并替换掉，
#   导致对话框运行时报 "No variables in macro"。
#   故：外层显示值一律用 cur_ 前缀；输入 key 用 max_distance。
#
#   ✔ body/initial 里用 $(cur_max_distance)  → 由 with storage ect.ui display 注入
#   ✔ template 里用 $(max_distance)          → 由对话框的输入控件在运行时提供
#
# 调用：dialogs/open.mcfunction
#   function .eyecontact:dialogs/show with storage ect.ui display
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:notice",title:"\u00a7a\u00a7lEyeContact \u00a7r\u00a77设置",body:[{type:"minecraft:plain_message",contents:"\u00a77最大距离\u00a7f: \u00a7e$(cur_max_distance) \u00a78(1-32) \u00a77格"}],inputs:[{type:"minecraft:number_range",key:"max_distance",label:"\u00a7f最大距离",start:1.0,end:32.0,step:1.0,initial:$(cur_max_distance)}],action:{label:"\u00a7a\u00a7l应用",action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(max_distance)"}}}
