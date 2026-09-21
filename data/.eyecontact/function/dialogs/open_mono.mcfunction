# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 「单次注视设置」子对话框（占位版）
#
# 状态：占位实现（先打通导航，细节待补）
# 计划展示/修改：mono.timer（触发所需注视时长）、mono.punish（惩罚类型）、
#                mono.reverse（方向）、mono.shield（护盾是否豁免）
#
# 调用：function .eyecontact:dialogs/open_mono
#
# ── 布局与权限约定（与总设置统一）───────────────────────────────────────────
#   「返回」放**框尾**（notice 类型唯一按钮即框尾位置），与总设置的「关闭」一致。
#   返回走 `/trigger ect.ui.trigger set 5`（= 打开主菜单），**不用 /dialog** ——
#   /dialog 权限等级 2，会触发二次确认；/trigger 玩家自带权限，不弹确认。
#
# 本文件没有宏变量，故**不加 `$` 前缀**（加了会让整个文件无法解析）。
# ═══════════════════════════════════════════════════════════════════════════

dialog show @s {type:"minecraft:notice",pause:false,title:"§b§l单次注视设置",body:[{type:"minecraft:plain_message",contents:"§7看向别的实体并持续一定时间即触发惩罚。\n\n§8此页面尚在开发中。"}],action:{label:"§7返回",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 5"}}}
