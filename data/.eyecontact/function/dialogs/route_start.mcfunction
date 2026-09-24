# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 开始游戏
#
# 由 consume_triggers.mcfunction 在 ect.ui.trigger == 1 时调用。
# 单独成文件而不是塞进 route.mcfunction：route 已改为按状态码直接分派，
# 不再需要读取中间存储。
#
# （用户注：该函数现在没有被任何文件引用，所以已经弃用）
# ═══════════════════════════════════════════════════════════════════════════

data merge storage ect.settings {start:true}
tellraw @a "§a[ECT]已开始运行"
