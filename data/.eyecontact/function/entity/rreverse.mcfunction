execute if data storage ect.settings {mono:{toplayer:1}} as @s[type=player,tag=!shield] run scoreboard players add @n[tag=look] ect.timer 3
execute if data storage ect.settings {mono:{tomobs:1}} as @s[type=#.eyecontact:mobs] run scoreboard players add @n[tag=look] ect.timer 3
execute if data storage ect.settings {mono:{toitems:1}} as @s[type=item] run scoreboard players add @n[tag=look] ect.timer 3
execute if data storage ect.settings {mono:{tononmobs:1}} as @s[type=!player,type=!item,type=!#.eyecontact:mobs] run scoreboard players add @n[tag=look] ect.timer 3


execute if data storage ect.settings {mono:{shield:0}} as @s[tag=shield] run scoreboard players add @n[tag=look] ect.timer 3

execute if data storage ect.settings {mono:{shield:1}} if entity @s[tag=shield] run return 0
# second-layer raycast (mutual-gaze check): range = contact.max_distance, see entity/back_ray
function .eyecontact:entity/back_ray with storage ect.settings contact

$execute as @n[tag=look] at @s if score @s ect.timer matches $(timer).. run function .eyecontact:punishments/apply with storage ect.settings mono