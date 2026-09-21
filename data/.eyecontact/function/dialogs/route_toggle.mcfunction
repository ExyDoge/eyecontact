# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 开始 / 暂停游戏
#
# 由 consume_triggers.mcfunction 在 ect.ui.trigger == 1 时调用。
#
# ── 本文件为什么不再应用距离（2026-09-21 回撤）──────────────────────────────
#   曾想把「开始/暂停」做成 dynamic/run_command，顺手把滑块值也应用掉，
#   从而取消「应用距离」按钮。实测不成立：
#     · 一个 dynamic 动作只能带一条命令（多行会被客户端拆成聊天并弹确认框）；
#     · 用 `/` 拼成同一行也不行（斜杠处会被当成分隔，检测不到）；
#     · 主菜单必须保持 static（打开菜单时没有可用的输入控件值，
#       static 里赌"空宏参数解析为空串"失败就整个界面不显示）。
#   → 距离改回只由「应用距离」按钮落盘，本文件只做状态取反。
#
# ── 取反为什么用"先真后假"两条互补条件 ──────────────────────────────────────
#   `execute if` 逐条求值：第二条会看到第一条刚落下的新值。
#   所以必须**先判 true → 置 false**，再判 false → 置 true；
#   若顺序颠倒，刚置为 true 的值会被第二条立刻改回 false。
# ═══════════════════════════════════════════════════════════════════════════

# 切换 start —— 当前为 true → 置 false（必须写在前面）
execute if data storage ect.settings {start:true} run data merge storage ect.settings {start:false}
execute if data storage ect.settings {start:false} run data merge storage ect.settings {start:true}
