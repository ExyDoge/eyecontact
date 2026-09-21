# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 设置界面入口（快照 → 投递 → 显示）
#
# 存储分层：
#   ect.settings     真实配置（实际执行效果用）
#   ect.ui.input     显示层：本文件从 ect.settings 快照，供对话框宏读取
#                    （对话框提交的值立即写成配置，不再另设输出层）
#
# ── 调用时机（三种，行为一致）───────────────────────────────────────────────
#   ① 加载时的可点击文本（状态码 5）
#   ② 开始/暂停后刷新（状态码 1 由 consume_triggers 追加调用）
#   ③ 子菜单「返回」（状态码 5）
#   三者都走本文件，因此「开始/暂停」按钮文字与滑块显示值**总是**与当前状态同步。
#
# ── ⚠ 桥接行不是宏行，不加 $ 前缀 ───────────────────────────────────────────
#   本文件的 next_key 落成字面量 '$(max_distance)'，
#   它是**给 /dialog 用的参数名，不是本文件的宏**，故不能加 $。
#   若误加 $ 前缀，宏解析器会把它当宏模板 → 整个文件无法解析
#   → 文件内所有命令都不执行（表现为快照不刷新、宏变量不解析）。
#   `data modify` 本身也不做宏替换，所以这里只会原样存下这串字符。
#
# ── 滑块显示值走计分板，不走 storage ───────────────────────────────────────
#   ect.distance 目标上的 #ect_distance 保存"已提交"的值：
#   由 load 初始化、由 dialogs/apply_distance 在每次应用后同步。
#   ⚠️ 这**不是**滑块当前位置 —— 滑块是不回传的（只有点按钮时才解析），
#      所以拖动过程中界面上的数字不会实时反映到本文件读到的值。
#      拖动后不点「应用距离」就退出（ESC / 关闭）→ 不保存任何设置，
#      下次打开界面显示的是上次提交过的值。这也是对话框里那句提示的由来。
# ═══════════════════════════════════════════════════════════════════════════

# 清除旧快照，避免残留字段干扰宏替换
data remove storage ect.ui input

# ── 从 ect.settings 建立显示快照 ────────────────────────────────────────────
# 计分板 ect.distance 上的 #ect_distance 即"上次提交过的"滑块显示值
execute store result storage ect.ui input.cur_global_max_distance int 1 run scoreboard players get #ect_distance ect.distance

# ── 开始/暂停按钮的文字（随全局 start 状态切换）─────────────────────────────
#   全局只有一个 start 开关，因此界面文字对所有玩家都是同一份状态。
execute if data storage ect.settings {start:true}  run data modify storage ect.ui input.btn_label set value '§c§l暂停游戏'
execute if data storage ect.settings {start:false} run data modify storage ect.ui input.btn_label set value '§a§l开始游戏'

# ── 桥接字段（next_key 技法）────────────────────────────────────────────────
# 链路：
#   ect.ui.input.next_key = "$(max_distance)"          ← 本行（普通命令，无 $）
#     → settings.mcfunction 的 SNBT: next_key:"$(next_key)"  由外层宏取值
#       → template 里的 $(next_key) 被替换成 $(max_distance)
#         → /dialog 运行时把 $(max_distance) 解析为滑块的值
#           → dynamic/run_command 拿到玩家**点击那一刻**的实际距离
#   ⚠ 只有「应用距离」这一个 dynamic 按钮用到它；
#     开始/暂停与关闭都是普通 run_command，不需要输入值。
#   ⚠ 桥接行删掉 → /dialog 报 "No variables in macro"；本行必须保留。
data modify storage ect.ui input.next_key set value '$(max_distance)'

# 后续设置项在此追加（同样写入 cur_* 供对话框显示）：
# execute store result storage ect.ui input.cur_reverse     int 1 run data get storage ect.settings mono.reverse
# execute store result storage ect.ui input.cur_crosstags   int 1 run data get storage ect.settings mono.crosstags
# execute store result storage ect.ui input.cur_timer       int 1 run data get storage ect.settings mono.timer
# execute store result storage ect.ui input.cur_punish      int 1 run data get storage ect.settings mono.punish

# ── 显示对话框 ──────────────────────────────────────────────────────────────
function .eyecontact:dialogs/settings with storage ect.ui input
