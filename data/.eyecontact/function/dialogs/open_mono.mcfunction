# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 「单次注视设置」子对话框（入口：快照 → 投递 → 显示）
#
# 调用：consume_triggers.mcfunction（状态码 2）或 /function .eyecontact:dialogs/open_mono
#
# ── 为什么子菜单也要重新做快照 ──────────────────────────────────────────────
#   主菜单的 ect.ui.input 里是**总设置**的字段（cur_global_max_distance 等），
#   与本界面需要的 cur_timer / cur_punish 完全不同。
#   因此这里必须先 data remove 再重建，不能复用主菜单留下的快照。
#
# ── 本文件的显示值从哪来 ────────────────────────────────────────────────────
#   一律 `execute store result storage … int 1 run data get storage …`，
#   从 ect.settings 的 mono.* 取值。
#   ⚠️ 用 `int 1` 取整：直接 `data get` 会给 80.0 这种带小数点的文本。
#
# ── input 控件的取值规则（wiki + 实测）──────────────────────────────────────
#   boolean       初始值来自 input 自身的 initial；提交时按 on_true/on_false 文本替换
#   single_option 初始值来自**某个 option 的 initial:true**（**不是** input 的 initial）
#   number_range  提交时"整数不带小数点"，故可直接写进 `/trigger … set $(x)`
#
# ── 布局与权限约定（与总设置统一）───────────────────────────────────────────
#   「返回」放**框尾**（exit_action），与总设置的「关闭」位置一致。
#   返回走 `/trigger ect.ui.trigger set 5`（= 回主菜单），**不用 /dialog** ——
#   /dialog 权限等级 2，会触发二次确认；/trigger 玩家自带权限，不弹确认。
#   两个应用按钮走状态码 7（提交单次注视设置）。
# ═══════════════════════════════════════════════════════════════════════════

data remove storage ect.ui input

# ── 显示快照（全部取自 ect.settings.mono）───────────────────────────────────
# ⚠️ 每个 cur_* 都必须被 mono_settings.mcfunction 的模板真正用到：
#    宏行要求"模板里出现的每个 $(KEY) 都传得进来"，而多余的 cur_* 虽不报错，
#    却会让"哪个字段有人用"变得难查。当前用到的是 cur_timer / cur_punish。
execute store result storage ect.ui input.cur_timer int 1 run data get storage ect.settings mono.timer
execute store result storage ect.ui input.cur_punish int 1 run data get storage ect.settings mono.punish

# ── 桥接字段（next_* 技法）──────────────────────────────────────────────────
# 把"未解析的宏变量名"递交给 /dialog（见 settings.mcfunction 的长注释）：
#   ect.ui.input.next_timer = "$(timer)"    → 模板里的 $(next_timer) 被外层宏
#     换成 $(timer) → /dialog 再把 $(timer) 解析成滑块当前值。
#   next_punish 同理，对应 single_option 的 key "punish"。
#
# ⚠️ 桥接字段名**不能**与输入控件的 key 重名（写 next_timer 而不是 timer），
#    否则外层宏会把它当成自己的参数去吃，dialog 反而拿不到。
# ⚠️ 本文件是**普通命令**，不做宏替换，所以这里写 '$(timer)' 是安全的：
#    它只是把这一串字符原样存起来，交给下一层的宏解析器。

#   用户注：其实桥接字段和输入控件key可以重名，只要让宏行能够把参数解析一次就行了，解析之后长得和原来一样也是完全可以的，不过确实需要避免input的timer 和 punish重名。所以接下来的东西，我不动。
data modify storage ect.ui input.next_timer set value '$(timer)'
data modify storage ect.ui input.next_punish set value '$(punish)'

function .eyecontact:dialogs/mono_settings with storage ect.ui input
