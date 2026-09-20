execute if data storage ect.settings {mono:{toplayer:1}} as @s[type=player,tag=!shield] run scoreboard players add @n[tag=look] ect.timer 3
execute if data storage ect.settings {mono:{tomobs:1}} as @s[type=#.eyecontact:mobs] run scoreboard players add @n[tag=look] ect.timer 3
execute if data storage ect.settings {mono:{toitems:1}} as @s[type=item] run scoreboard players add @n[tag=look] ect.timer 3
execute if data storage ect.settings {mono:{tononmobs:1}} as @s[type=!player,type=!item,type=!#.eyecontact:mobs] run scoreboard players add @n[tag=look] ect.timer 3


execute if data storage ect.settings {mono:{shield:0}} as @s[tag=shield] run scoreboard players add @n[tag=look] ect.timer 3

execute if data storage ect.settings {mono:{shield:1}} if entity @s[tag=shield] run return 0
$function #bs.view:as_aimed_entity {run:"execute at @s[tag=look] run function .eyecontact:entity/contact_if_same_type with storage ect.settings contact",with:{max_distance:$(max_distance)}}

$execute as @n[tag=look] at @s if score @s ect.timer matches $(timer).. run function .eyecontact:punishments/apply with storage ect.settings mono