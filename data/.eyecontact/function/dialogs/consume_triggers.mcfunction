# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 对话 UI 传入值的消费（每个玩家，每 tick）
#
# 工作链路：
#   对话框滑块（number_range, key="distance"）
#     → dynamic/run_command 模板 /trigger ect.distance.trigger set $(distance)
#       → 玩家以自身权限写入 ect.distance.trigger（无需管理员授权）
#         → 本文件读取该分值
#           → 应用设置
#
# ⚠ 顺序陷阱：宏 $(distance) 是**在函数展开时**读取的，不是调用时。
#   因此**不能**先重置触发器再调用宏函数——那样读到的会是重置后的 0。
#   正确做法：直接用 `with entity @s` 把当前分值作为宏参数传入，
#   之后再重置。
#
# ⚠ trigger 计分板的 enable 是**一次性**的：玩家触发后会自动取消启用，
#   必须每次消费后重新 enable，否则下次无法触发。
#   参考：https://minecraft.wiki/w/Commands/trigger
# ═══════════════════════════════════════════════════════════════════════════

# ── 消费「最大距离」滑块 ────────────────────────────────────────────────────
# 仅在确有触发（分值 >= 1）时处理；0 不是合法距离。
# with entity @s 把 ect.distance.trigger 的当前值绑定给宏变量 $(distance)。
execute as @a if score @s ect.distance.trigger matches 1.. run function .eyecontact:dialogs/apply_distance with entity @s ect.distance.trigger

# 处理完毕后重置，避免重复应用
scoreboard players set @a ect.distance.trigger 0

# 重新启用（一次性，必须每次补）
scoreboard players enable @a ect.distance.trigger
