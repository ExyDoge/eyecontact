# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 关闭总设置界面（先应用距离，再关）
#
# 由 consume_triggers.mcfunction 在 ect.ui.trigger == 6 时调用。
#
# ── 为什么「关闭」也走 trigger 而不是 exit_action ────────────────────────────
#   主菜单为了让动作执行后**界面不关闭**（连续调参），设了
#     pause:false + after_action:"none"
#   但 after_action 是**对话框级**的：空操作也算"完成了操作"，
#   于是 exit_action 的按钮被一起吞掉 —— close / none 都无法只放行「关闭」。
#   → 关闭统一走状态码 6，由本文件 /dialog clear @s 收尾。
#
#   `/dialog` 权限等级为 2，但这里是**由数据包函数执行**（不是玩家命令），
#   数据包内执行不受玩家权限限制，故不弹二次确认。
#
# ── 关闭也要应用距离（用户要求 2026-09-21）──────────────────────────────────
#   与开始/暂停一致：拖动滑块后直接点关闭，距离也应生效。
#   ⚠️ 必须先应用距离**再** clear —— clear 之后界面就没了。
# ═══════════════════════════════════════════════════════════════════════════

# ① 应用本 tick 的滑块值
execute if data storage ect.ui distance run function .eyecontact:dialogs/apply_distance with storage ect.ui distance
execute if data storage ect.ui distance run data remove storage ect.ui distance

# ② 关闭界面
dialog clear @s
