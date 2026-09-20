# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 打开设置对话框
#
# 职责：把当前配置快照写入 storage ect.ui display，再以宏形式显示对话框。
#       快照与投递分开，是因为宏只能传一个复合标签，
#       而对话框里会有多个动态值（后续加入反向、跨标签等）。
#
# storage 分层约定（storage ect.ui）：
#   display.*  —— 供对话框显示文本用（本文件写入，show.mcfunction 消费）
#   output.*   —— 供宏命令接收输入值用（consume_triggers.mcfunction 写入）
#   分层可避免显示变量名与输入 key 撞名。
#
# 调用：/function .eyecontact:dialogs/open
# ═══════════════════════════════════════════════════════════════════════════

# 清除旧快照，避免残留字段干扰宏替换
data remove storage ect.ui display

# ── 建立当前值快照 ──────────────────────────────────────────────────────────
# 键名与 show.mcfunction 中 $(cur_*) 的变量名对应
execute store result storage ect.ui display.cur_max_distance int 1 run data get storage ect.settings global_max_distance

# 后续设置项在此追加，例如：
# execute store result storage ect.ui display.cur_reverse int 1 run data get storage ect.settings mono.reverse
# execute store result storage ect.ui display.cur_crosstags int 1 run data get storage ect.settings mono.crosstags

# ── 显示对话框 ──────────────────────────────────────────────────────────────
function .eyecontact:dialogs/show with storage ect.ui display
