# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 设置界面入口（快照 → 投递）
#
# 存储分层：
#   ect.settings     真实配置（实际执行效果用）
#   ect.ui.input     显示层：本文件从 ect.settings 快照，供对话框宏读取
#   ect.ui.output    输出层：对话框提交的值由 consume_triggers 写入，再回写 ect.settings
#
# ⚠ 桥接行**不是宏行，不加 $ 前缀**：
#   本文件的 next_key 想要一个**固定**的参数名 $(max_distance)，
#   它是字面量，不需要按上下文变化，因此直接写死即可。
#   若误加 $ 前缀，宏解析器会把它当宏模板处理 → 整个文件无法解析
#   → 文件内所有命令都不执行（表现为快照不刷新、宏变量不解析）。
#   仅当希望 next_key 随上下文动态变化时，才需要 $ 前缀。
#
# 调用：/function .eyecontact:dialogs/settings
# ═══════════════════════════════════════════════════════════════════════════

# 清除旧快照，避免残留字段干扰宏替换
data remove storage ect.ui input

# ── 从 ect.settings 建立显示快照 ────────────────────────────────────────────
execute store result storage ect.ui input.cur_global_max_distance int 1 run data get storage ect.settings global_max_distance

# ── 桥接字段（next_key 技法）────────────────────────────────────────────────
# 链路：
#   ect.ui.input.next_key = "$(max_distance)"          ← 本行（普通命令，无 $）
#     → settings.mcfunction 的 SNBT: next_key:"$(next_key)"  由外层宏取值
#       → template 里的 $(next_key) 被替换成 $(max_distance)
#         → /dialog 运行时把 $(max_distance) 解析为输入控件的值
#           → dynamic/run_command 拿到实际滑块值
data modify storage ect.ui input.next_key set value '$(max_distance)'

# 后续设置项在此追加（同样写入 cur_* 供对话框显示）：
# execute store result storage ect.ui input.cur_reverse     int 1 run data get storage ect.settings mono.reverse
# execute store result storage ect.ui input.cur_crosstags   int 1 run data get storage ect.settings mono.crosstags
# execute store result storage ect.ui input.cur_timer       int 1 run data get storage ect.settings mono.timer
# execute store result storage ect.ui input.cur_punish      int 1 run data get storage ect.settings mono.punish

# ── 显示对话框 ──────────────────────────────────────────────────────────────
function .eyecontact:dialogs/settings with storage ect.ui input
