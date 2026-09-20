# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话导航路由
#
# 由 consume_triggers.mcfunction 调用（仅当 ect.ui.output.ui 存在时）。
# 读取 ect.ui.output.ui 的状态码，分派到对应动作或子对话框。
#
# 状态码表（新增项在此追加即可，无需新增计分板目标）：
#   1 = 开始游戏
#   2 = 打开「单次注视设置」
#   3 = 打开「对视设置」
#   4 = 打开「实体类型设置」
#
# ⚠ 每个分支处理完必须 return，否则会继续往下执行其它分支。
# ═══════════════════════════════════════════════════════════════════════════

# 1 = 开始游戏
execute if data storage ect.ui output {ui:1} run data merge storage ect.settings {start:true}
execute if data storage ect.ui output {ui:1} run tellraw @a "§a[ECT]已开始运行"
execute if data storage ect.ui output {ui:1} run return 0

# 2 = 单次注视设置
execute if data storage ect.ui output {ui:2} run function .eyecontact:dialogs/open_mono
execute if data storage ect.ui output {ui:2} run return 0

# 3 = 对视设置
execute if data storage ect.ui output {ui:3} run function .eyecontact:dialogs/open_contact
execute if data storage ect.ui output {ui:3} run return 0

# 4 = 实体类型设置
execute if data storage ect.ui output {ui:4} run function .eyecontact:dialogs/open_entity
execute if data storage ect.ui output {ui:4} run return 0
