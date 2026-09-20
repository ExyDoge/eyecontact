# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 打开设置对话框
#
# 职责：把当前配置快照写入 storage ect.settings.ui，再以宏形式显示对话框。
#       快照与投递分开，是因为宏只能传一个复合标签，
#       而对话框里可能有多个动态值（后续会加上反向、跨标签等）。
#
# 调用：玩家在游戏内执行 /function .eyecontact:dialogs/open（或用对话框按钮）
# ═══════════════════════════════════════════════════════════════════════════

# 清除旧快照，避免残留字段干扰宏替换
data remove storage ect.settings ui

# 建立当前值快照（键名与对话框输入控件的 key 对应）
execute store result storage ect.settings ui.distance int 1 run data get storage ect.settings global_max_distance

# 显示对话框（宏注入快照值）
function .eyecontact:dialogs/show with storage ect.settings ui
