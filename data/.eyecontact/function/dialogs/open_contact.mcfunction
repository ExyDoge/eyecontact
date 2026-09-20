# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 「对视设置」子对话框（占位版）
#
# 状态：占位实现。先让 route 的路由可用，细节待补。
# 计划展示/修改：contact.timer（对视时长）、contact.punish（惩罚类型）、
#                contact.crosstags（是否允许跨类型对视）
#
# 调用：function .eyecontact:dialogs/open_contact
# ═══════════════════════════════════════════════════════════════════════════

# 本文件没有宏变量，故不加 $ 前缀（加了会让整个文件无法解析）
dialog show @s {type:"minecraft:notice",title:"§b§l对视设置",body:[{type:"minecraft:plain_message",contents:"§7双方互相看见时触发的惩罚。\n\n§8此页面尚在开发中。"}],action:{label:"§7返回",action:{type:"run_command",command:"/function .eyecontact:dialogs/open"}}}
