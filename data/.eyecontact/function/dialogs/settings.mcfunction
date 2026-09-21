# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 总设置对话框
#
# 调用：function .eyecontact:dialogs/settings with storage ect.ui input
#
# ── 宏变量的三层分工 ────────────────────────────────────────────────────────
#   $(cur_*)       显示值，由 storage ect.ui input 在外层宏注入
#   $(next_key)    **桥接占位符**，其值在 open.mcfunction 中为 '$(max_distance)'
#                  外层宏解析后，template 里就得到 $(max_distance)，
#                  从而被 /dialog 视为它自己的输入参数
#   max_distance   inputs 的 key，仅由 /dialog 在运行时解析
#
# ── 宏嵌套 / 桥接为什么不可省（关键）────────────────────────────────────────
#   ① 宏行会把**所有** $(KEY) 当成自己的参数；传不足就报错并**废掉整个文件**。
#   ② /dialog 的 dynamic/run_command 的 template **必须**含 $(KEY)，
#      且该 KEY 必须对应 inputs 里的某个 key。
#   ③ 两者直接相遇时，宏行会把 dialog 的参数吃掉 → dialog 报 No variables。
#   → 故给宏行一个**占位符**（这里叫 next_key，名字任意），
#     让外层解析后正好留下 dialog 需要的 $(max_distance)。
#
#   ⚠️ 桥接行（open.mcfunction 的 data modify ... next_key）**不可删除**；
#      本文件 SNBT 里的 next_key 字段也**不是脏字段**，而是桥接的载体。
#   ❌ 直接在 /dialog 里写 next_key:"$(max_distance)" **不能**取代桥接行。
#
# ── 为什么只保留「应用距离」一个 dynamic 按钮（2026-09-21 回撤）──────────────
#   曾试图让「开始/暂停」和「关闭」也走 dynamic，好把距离一并应用，
#   从而取消「应用距离」按钮。**两次实测都不成立**，理由是硬的：
#
#   ① **一个 dynamic/run_command 只能有一条命令。**
#      写 template:"…set $(next_key)\n/trigger ect.ui.trigger set 1" 时，
#      客户端只把第一行当命令，第二行连同前导 `/` 变成聊天内容，
#      弹出「你尝试执行的命令无法识别或无效，确定要执行吗？」确认框（用户截图）。
#      用 `/` 接在同一行也不行 —— 斜杠处会被当成命令分隔，检测不到。
#
#   ② **主菜单必须是 static 的。**
#      想靠"点按钮时写 trigger、由函数执行 /dialog show"绕开①，是行不通的：
#      那等于整个菜单由 dynamic 驱动，而打开菜单这个动作本身
#      没有可用的输入控件值（inputs 只在动作被点击时才解析）。
#      static 的 /dialog show 里，**不存在的宏参数无法预判会被解析成空串**，
#      赌空串一旦失败就是"宏未提供 → 整个界面不显示"。
#      → 主菜单保持 static，「应用距离」按钮保留。
#
#   结论：距离只在**点「应用距离」**时落盘。开始/暂停与关闭**不**写距离。
#   （「按 ESC 不保存任何设置」因此天然成立。）
#
# ── 权限联动技巧（避免二次确认）─────────────────────────────────────────────
#   /dialog 权限等级 = 2 → 放在动作按钮里会**弹二次确认**。故：
#     · 子菜单 / 返回 / 开始游戏 / **关闭** → `/trigger ect.ui.trigger set <码>`
#       （玩家自带权限，**不弹确认**）
#     · 只有**打开主菜单**必须用 /dialog（第一个界面没有别的入口），
#       由 load 时的可点击文本或函数调起。
#
#   ⚠️ 为什么「关闭」不能用 exit_action 的 close 行为（实测结论）：
#     本对话框设了 pause:false + after_action:"none" 让动作执行后不关闭界面；
#     但 after_action 是**对话框级**的 —— 空操作也算"完成了操作"，
#     于是 exit_action 的 close 行为被一起吞掉。→ 关闭改走状态码 6。
#
# ── 布局 ────────────────────────────────────────────────────────────────────
#   columns:1    每个按钮独占一行
#   width        按钮宽度（默认 150，这里 220）
#   body         只留描述行（滑块自身已显示当前值，不重复）
#   inputs       只有全局最大视线距离
#   actions      应用距离 → 三个子设置 → 开始游戏
#   exit_action  **框尾**的「关闭」，与子菜单的「返回」位置统一
#   pause:false + after_action:"none" → 动作执行后**主菜单不关闭**，
#                 便于观察参数变化（`none` 仅在 pause:false 时可用）。
#   ⚠️ input 控件之间**无法插入不同间隔**（实测结论）。
#
# ── 文本样式 ────────────────────────────────────────────────────────────────
#   直接使用 § 而非 \u00a7：可被 misode 等预览工具正确识别。
#   预览：勾选内联(inline)，手动解析第一层宏（$(cur_*) 换数值），
#        保留第二层参数（$(max_distance)）即可看到真实布局。
# ═══════════════════════════════════════════════════════════════════════════

$dialog show @s {type:"minecraft:multi_action",columns:1,pause:false,after_action:"none",title:"§a§lEyeContact §r§7§l总设置",next_key:"$(next_key)",body:[{type:"minecraft:plain_message",contents:"§7看一眼就爆炸。\n§8提示：滑块的值不会实时生效，改完后请点下方「应用距离」。"}],inputs:[{type:"minecraft:number_range",key:"max_distance",label:"§f全局最大视线距离",start:1.0,end:32.0,step:1.0,initial:$(cur_global_max_distance)}],actions:[{label:"§f应用距离",width:220,action:{type:"dynamic/run_command",template:"/trigger ect.distance.trigger set $(next_key)"}},{label:"§b单次注视设置",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 2"}},{label:"§b对视设置",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 3"}},{label:"§b实体类型设置",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 4"}},{label:"$(btn_label)",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 1"}}],exit_action:{label:"§7关闭",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 6"}}}
