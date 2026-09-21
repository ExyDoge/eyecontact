# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 「对视设置」子对话框（占位版）
#
# 状态：占位实现（先打通导航，细节待补）
# 计划展示/修改：contact.timer（对视时长）、contact.punish（惩罚类型）、
#                contact.crosstags（是否允许跨类型对视）
#
# 调用：function .eyecontact:dialogs/open_contact
#
# 「返回」放框尾，走 `/trigger ect.ui.trigger set 5`，不用 /dialog（避免二次确认）。
# 本文件没有宏变量，故**不加 `$` 前缀**。
# ═══════════════════════════════════════════════════════════════════════════

dialog show @s {type:"minecraft:notice",pause:false,title:"§b§l对视设置",body:[{type:"minecraft:plain_message",contents:"§7双方互相看见时触发的惩罚。\n\n§8此页面尚在开发中。"}],action:{label:"§7返回",width:220,action:{type:"run_command",command:"/trigger ect.ui.trigger set 5"}}}
