#Exclude
execute if data storage ect.settings {mono:{shield:1}} if entity @s[tag=shield] run return 0
execute if data storage ect.settings {mono:{mobsto:0}} if entity @s[type=#.eyecontact:mobs] run return 0
execute if data storage ect.settings {mono:{playerto:0}} if entity @s[type=player] run return 0
execute if data storage ect.settings {mono:{itemsto:0}} if entity @s[type=item] run return 0
execute if data storage ect.settings {mono:{nonmobsto:0}} if entity @s[type=!player,type=!item,type=!#.eyecontact:mobs] run return 0



#operate
tag @s add look
$function #bs.view:as_aimed_entity {run:"execute at @s run function .eyecontact:entity/react",with:{max_distance:$(global_max_distance)}}
tag @s remove look