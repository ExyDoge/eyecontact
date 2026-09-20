scoreboard objectives add ect.timer dummy
scoreboard objectives add ect.contact dummy

scoreboard objectives add ect.settings.trigger trigger
scoreboard objectives add ect.timer.trigger trigger
scoreboard objectives add ect.distance.trigger trigger
#All triggers as below:
# ect.distance.trigger：供对话 UI 的「最大距离」滑块使用（数值提供器）
#                      建议范围 1–32（下界 1、上界 32）

# 1. ect.settings: toplayer (1,2) decides if the players can be looked at
# 3. ect.settings: toitems (3,4) decides if the items can be looked at
# 4. ect.settings: tomobs (5,6) decides if the mobs can be looked at
# 5. ect.settings: tononmobs (7,8) decides if the non-mobs can be looked at
# 5. ect.settings: playerto (9,10) decides if the players can look at smth
# 7. ect.settings: itemsto (11,12) decides if the items can look at smth
# 8. ect.settings: mobsto (13,14) decides if the mobs can look at smth
# 9. ect.settings: nonmobsto (15,16) decides if the non-mobs can look at smth

# 11 ect.settings: shield (17,18) decides if the player who is holding shield can look or be looked at
# 12 ect.settings: reverse (-1,-2) decides if the punishment will be applied in reverse

# 13. ect.settings: crosstags (19,20) decides if the entities can eye-contact with different tags


# 14. ect.settings: punish (21-) decides the punishment type, 21=tnt, 22=freeze1s, 23=damage,


# 15. ect.timer.trigger decides the time the punishment will be applied



#initialize the settings
execute unless data storage ect.settings init run data merge storage ect.settings \
    {mono:{\
        toplayer:1,\
        toitems:1,\
        tomobs:1,\
        tononmobs:1,\
        playerto:1,\
        itemsto:1,\
        mobsto:1,\
        nonmobsto:1,\
        timer:80,\
        punish:21,\
        reverse:0,\
        shield:1,\
        key:'timer',\
        max_distance:32\
    },\
    contact:{\
        crosstags:1,\
        timer:5,\
        punish:21,\
        key:'contact',\
        max_distance:32\
    },\
    \
    init:1,\
    global_max_distance:32\
    }
    
data merge storage ect.settings {start:false}

# trigger 计分板必须逐个玩家 enable，玩家才能用自己的权限 /trigger
scoreboard players enable @a ect.settings.trigger
scoreboard players enable @a ect.timer.trigger
scoreboard players enable @a ect.distance.trigger

tellraw @a "\u00a7a[ECT]已重新加载！\n\u00a7c[WARNING]数据包处于初期开发阶段，遇到任何bug，作者概不负责\n"
tellraw @a [{text:"\u00a7a\u00a7n点击\u00a7c\u00a7l\u00a7n此处\u00a7r\u00a7a\u00a7n以开始游戏",click_event:{action:"run_command",command:"/data merge storage ect.settings {start:true}"}}]
