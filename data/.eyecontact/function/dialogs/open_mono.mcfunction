# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — 「单次注视设置」子对话框（占位版）
#
# 状态：占位实现。先让 route 的路由可用，细节待补。
# 计划展示/修改：mono.timer（触发所需注视时长）、mono.punish（惩罚类型）、
#                mono.reverse（方向）、mono.shield（护盾是否豁免）
#
# 调用：function .eyecontact:dialogs/open_mono
# ═══════════════════════════════════════════════════════════════════════════

# 本文件没有宏变量，故不加 $ 前缀（加了会让整个文件无法解析）
dialog show @s {type:"minecraft:notice",title:"§b§l单次注视设置",body:[{type:"minecraft:plain_message",contents:"§7看向别的实体并持续一定时间即触发惩罚。\n\n§8此页面尚在开发中。"}],action:{label:"§7返回",action:{type:"run_command",command:"/function .eyecontact:dialogs/open"}}}
