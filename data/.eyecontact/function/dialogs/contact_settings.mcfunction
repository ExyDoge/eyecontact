# 13. ect.settings: crosstags (19,20) decides if the entities can eye-contact with different tags
# 14. ect.settings: punish (21-) decides the punishment type, 21=tnt, 22=freeze1s, 23=damage,
# 15. ect.timer.trigger decides the time the punishment will be applied
# scoreboard players enable @s ect.distance.trigger
$dialog show @s {type:"minecraft:multi_action",columns:1,pause:false,after_action:"none",\
title:"$(t_title)",\
\
body:[{type:"minecraft:plain_message",contents:"$(t_body)"}],\
inputs:[$(cur_punish),\
{type:"minecraft:number_range",key:"timer",label:"$(t_lbl_timer)",start:0.0,end:6.0,step:1.0,initial:$(cur_timer)}],\
actions:[\
$(cur_crosstags),\
{label:"$(t_apply_punish)",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.settings.trigger set $(next_punish)"}},{label:"$(t_apply_timer)",width:140,action:{type:"dynamic/run_command",template:"/trigger ect.timer.trigger set $(next_timer)"}}],\
exit_action:{label:"$(t_back)",width:170,action:{type:"run_command",command:"/trigger ect.ui.trigger set 5"}}}
