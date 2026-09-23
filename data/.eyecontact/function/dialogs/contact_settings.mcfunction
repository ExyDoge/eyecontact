# 13. ect.settings: crosstags (19,20) decides if the entities can eye-contact with different tags
# 14. ect.settings: punish (21-) decides the punishment type, 21=tnt, 22=freeze1s, 23=damage,
# 15. ect.timer.trigger decides the time the punishment will be applied
# scoreboard players enable @s ect.distance.trigger
$dialog show @s {type:"minecraft:multi_action",columns:1,pause:false,after_action:"none",\
title:"§b§l对视设置",\
\
body:[{type:"minecraft:plain_message",contents:"§7两个实体对视一定时间时均触发惩罚。\n\n§8注视时长单位：秒(s)\n§8几项都不会随直接改变数值而实时生效，改完请点各自下方的「应用」按钮。"}],\
inputs:[$(cur_punish),\
{type:"minecraft:number_range",key:"timer",label:"§f注视时长阈值",start:0.0,end:6.0,step:1.0,initial:$(cur_timer)}],\
actions:[\
$(cur_crosstags),\
{label:"§a应用惩罚种类",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.settings.trigger set $(next_punish)"}},{label:"§a应用对视时长",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.timer.trigger set $(next_timer)"}}],\
exit_action:{label:"§7返回",width:170,action:{type:"run_command",command:"/trigger ect.ui.trigger set 5"}}}
