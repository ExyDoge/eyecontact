# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 显示设置对话框（动态构建）
#
# 为什么用宏而不是静态 data/<ns>/dialog/*.json：
#   对话框要显示【当前设置值】（最大距离等），静态注册的 JSON 无法反映运行时
#   状态。故用 /dialog show 的**内联 SNBT** 定义 + 宏替换动态注入当前值。
#   来源：https://minecraft.wiki/w/Commands/dialog
#         https://minecraft.wiki/w/Dialog（内联定义与输入控件格式）
#
# 当前版本：仅「最大距离」滑块（第一版，先跑通机制）
#   滑块类型 minecraft:number_range，start=1 end=32（下界 1、上界 32）
#   提交时由 dynamic/run_command 执行 /trigger ect.distance.trigger set $(distance)
#   —— 用 trigger 而非 /data，这样玩家**不需要管理员授权**即可提交。
#   $(distance) 中的 distance 是该输入控件的 key。
#
# 调用：dialogs/open.mcfunction 以 as @s 传入打开者
#   @s = 玩家
#   $(distance) 由 with storage ect.settings ui 提供（当前最大距离）
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:notice",title:"\u00a7a\u00a7lEyeContact \u00a7r\u00a77设置",body:[{type:"minecraft:plain_message",contents:"\u00a77最大距离\u00a7f: \u00a7e$(distance) \u00a78(1-32) \u00a77格"}],inputs:[{type:"minecraft:number_range",key:"distance",label:"\u00a7f最大距离",start:1.0,end:32.0,step:1.0,initial:$(distance)}],action:{label:"\u00a7a\u00a7l应用",action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(distance)"}}}
