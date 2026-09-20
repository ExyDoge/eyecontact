execute if data storage ect.settings {start:false} run return 0

execute as @a at @s run tag @e[distance=0..45] add ectgo

scoreboard players remove @e[tag=ectgo] ect.timer 1
scoreboard players remove @e[tag=ectgo] ect.contact 1

execute as @e[tag=ectgo] if score @s ect.timer matches ..0 run scoreboard players set @s ect.timer 0
execute as @e[tag=ectgo] if score @s ect.contact matches ..0 run scoreboard players set @s ect.contact 0

execute as @a[advancements={.eyecontact:shield=true}] run tag @s add shield
execute as @e[tag=ectgo] at @s run function .eyecontact:entity/to with storage minecraft:ect.settings

tag @a remove shield
advancement revoke @a only .eyecontact:shield
tag @e[tag=ectgo] remove ectgo