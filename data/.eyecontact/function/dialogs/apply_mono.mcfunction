# ===========================================================================
# eyecontact - 把「单次注视设置」提交的值写回 ect.settings.mono
#
# 调用（由 consume_triggers.mcfunction 在 ect.ui.trigger == 7 时投递）：
#   function .eyecontact:dialogs/apply_mono with storage ect.ui input
#
# ── 字段名对齐（重要）───────────────────────────────────────────────────────
#   左侧读的 storage 路径末段，必须与对话框输入控件的 key **同名**：
#       控件 key:"timer"  -> ect.ui.input.timer  -> 写 mono.timer
#       控件 key:"punish" -> ect.ui.input.punish -> 写 mono.punish
#   名字对不上时界面照样能点，只是改了不生效，**且不会有任何报错**。
#   新增控件时：先在本文件加一行，再去 mono_settings.mcfunction 用同名 key。
#
#   ⚠ 同一个 key 在不同模式下含义不同：状态码 8（对视）读的是**同一个**
#      input.timer / input.punish，只是写到 contact.* 去（见 apply_contact）。
#      **模式由状态码决定，不由字段名决定**，所以两边控件可以同名。
#
# ── 为什么逐个键写死一条命令 ────────────────────────────────────────────────
#   `data modify` 的路径是**解析期语法**，不能由宏拼接，
#   所以写不出 `data modify storage ect.settings mono.$(key) set ...` 这种形式。
#   可行做法就是"字段多了加一行"的扁平静态文件。
#
# ── 为什么用 execute if data 判存在 ─────────────────────────────────────────
#   界面可能只提交了部分控件，缺的字段不该被写成空值。
#   ⚠ execute if data **不支持 NBT 数值范围**（{timer:2..} 非法），
#      它只能做存在性检查或精确值比较；这里只用存在性检查。
# ===========================================================================

execute if data storage ect.ui input.timer run data modify storage ect.settings mono.timer set from storage ect.ui input.timer
execute if data storage ect.ui input.punish run data modify storage ect.settings mono.punish set from storage ect.ui input.punish
execute if data storage ect.ui input.reverse run data modify storage ect.settings mono.reverse set from storage ect.ui input.reverse
execute if data storage ect.ui input.shield run data modify storage ect.settings mono.shield set from storage ect.ui input.shield
execute if data storage ect.ui input.crosstags run data modify storage ect.settings mono.crosstags set from storage ect.ui input.crosstags
