# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 「实体类型设置」子对话框（占位版）
#
# 状态：占位实现。先让 route 的路由可用，细节待补。
# 计划展示/修改：toplayer/toitems/tomobs/tononmobs（哪些实体可被看）
#                playerto/itemsto/mobsto/nonmobsto（哪些实体可以看）
#
# 调用：function .eyecontact:dialogs/open_entity
# ═══════════════════════════════════════════════════════════════════════════

# 本文件没有宏变量，故不加 $ 前缀（加了会让整个文件无法解析）
dialog show @s {type:"minecraft:notice",title:"§b§l实体类型设置",body:[{type:"minecraft:plain_message",contents:"§7自定义哪些实体可以看、哪些可以被看。\n\n§8此页面尚在开发中。"}],action:{label:"§7返回",action:{type:"run_command",command:"/function .eyecontact:dialogs/open"}}}
