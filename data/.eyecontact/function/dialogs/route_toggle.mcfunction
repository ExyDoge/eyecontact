# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 开始 / 暂停游戏（先应用距离，再切换状态）
#
# 由 consume_triggers.mcfunction 在 ect.ui.trigger == 1 时调用。
#
# ── 数据来源 ────────────────────────────────────────────────────────────────
#   ect.settings      真实配置
#   ect.ui distance   本 tick 由「开始/暂停」按钮的 dynamic template 写入的距离
#
# ── 为什么走 dynamic/run_command ────────────────────────────────────────────
#   原「开始游戏」是 command:"run_command"，**无法把滑块的值带回来**。
#   改成 dynamic + 宏桥接后，点开始/暂停时顺手把距离也应用了，
#   于是独立的「应用距离」按钮可以取消；「关闭」同理也应用距离。
#
# ── 为什么不用 pending 中间存储 ─────────────────────────────────────────────
#   曾设计 ect.ui.pending 承接滑块值，但那是**跨 tick 的状态**：
#   若某次点击的收尾没跑到，残留值会在下一次打开界面时被误用。
#   现在改成"点击那一刻由 /dialog 把值直接写进 ect.ui distance"，
#   消费完立即清掉 count，不再有跨 tick 的中间态。
#
# ── 取反为什么用"先真后假"两条互补条件 ──────────────────────────────────────
#   `execute if` 逐条求值：第二条会看到第一条刚落下的新值。
#   所以必须**先判 true → 置 false**，再判 false → 置 true；
#   若顺序颠倒，刚置为 true 的值会被第二条立刻改回 false。
# ═══════════════════════════════════════════════════════════════════════════

# ① 应用距离（消费本 tick 的滑块值）
execute if data storage ect.ui distance run function .eyecontact:dialogs/apply_distance with storage ect.ui distance
execute if data storage ect.ui distance run data remove storage ect.ui distance

# ② 切换 start —— 当前为 true → 置 false（必须写在前面）
execute if data storage ect.settings {start:true} run data merge storage ect.settings {start:false}
execute if data storage ect.settings {start:false} run data merge storage ect.settings {start:true}
