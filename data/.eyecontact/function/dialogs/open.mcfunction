# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 设置界面入口（快照 → 投递）
#
# 存储分层：
#   ect.settings     真实配置（实际执行效果用）
#   ect.ui.input     显示层：本文件从 ect.settings 快照，供对话框宏读取
#   ect.ui.output    输出层：对话框提交的值由 consume_triggers 写入，再回写 ect.settings
#
# 为什么要快照而不是直接读 ect.settings：
#   宏参数只能是一整棵复合标签，而对话框里需要多个动态值（当前距离、当前反向、
#   当前跨标签……）。把需要的字段挑进 ect.ui.input 再一次性 with，最省事。
#
# 为什么快照键用 cur_ 前缀：
#   与本文件、settings.mcfunction 的宏变量名严格对应，避免与 inputs 的 key 撞车。
#
# 调用：/function .eyecontact:dialogs/settings
# ═══════════════════════════════════════════════════════════════════════════

# 清除旧快照，避免残留字段干扰宏替换
data remove storage ect.ui input

# ── 从 ect.settings 建立显示快照 ────────────────────────────────────────────
execute store result storage ect.ui input.cur_global_max_distance int 1 run data get storage ect.settings global_max_distance

# 桥接字段（next_key 技法的关键）：
#   ⚠ 本行**必须**有 $ 前缀，否则 $(next_key) 不会被替换成字面量，
#     桥接失效，对话框运行时仍会报 No variables in macro。
#   外层展开后，这里的值变成字符串  $(max_distance) ，
#   交给 settings.mcfunction 的 template 在运行时做第二次替换。
$data modify storage ect.ui input.next_key set value '$(next_key)'

# 后续设置项在此追加：
# execute store result storage ect.ui input.cur_reverse     int 1 run data get storage ect.settings mono.reverse
# execute store result storage ect.ui input.cur_crosstags   int 1 run data get storage ect.settings mono.crosstags
# execute store result storage ect.ui input.cur_timer       int 1 run data get storage ect.settings mono.timer
# execute store result storage ect.ui input.cur_punish      int 1 run data get storage ect.settings mono.punish

# ── 显示对话框 ──────────────────────────────────────────────────────────────
function .eyecontact:dialogs/settings with storage ect.ui input
