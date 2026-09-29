# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — i18n string table, Chinese (zh)
#
# Storage layout:  ect.lang = {zh:{…}, en:{…}, cur:{…}}
#   zh / en  every user-facing string, one subtree per dialog screen. This
#            file writes zh on every /reload, so wording edits here propagate
#            without touching any other file.
#   cur      the language actually displayed; lang/select copies zh or en
#            into it (criterion: ect.settings.lang).
#
# Consumers:
#   dialogs/open*.mcfunction  merge a subtree into ect.ui input, the dialog
#                             macro lines splice the strings via $(t_*)
#   load.mcfunction           tellraw reads cur.load.* as {nbt,storage}
#   punishments/21            copies cur.punish21.name onto the creeper
#
# ── Rules for the strings in here (breaking one breaks the whole dialog) ──
#   1. Every value is a double-quoted SNBT string; structural double quotes
#      inside a value (control fragments) are written \". Nothing else ever
#      needs escaping — in particular ' is content and stays bare.
#   2. t_* strings are spliced VERBATIM into the dialog SNBT by the macro
#      layer: a line break is the two-character pair \\n (it survives storage
#      as backslash+n and is only turned into a real newline by /dialog's own
#      SNBT parser — byte-identical to the pre-i18n literals; a real newline
#      would land raw inside the dialog's quoted string instead).
#   3. No $( sequence anywhere (the outer macro would eat it).
#   4. Control fragments (single_option / action buttons) are stored as whole
#      SNBT strings and are the only values containing \" — they splice into
#      the dialog line as complete, self-contained SNBT objects (same
#      technique as before i18n, see architecture.md §5.2).
#   5. zh and en must stay KEY-FOR-KEY identical: select swaps whole
#      subtrees, so a key missing in the displayed language aborts that
#      dialog's macro line and the screen never shows.
#
# en counterpart: lang/en.mcfunction — keep the two files line-aligned.
# ═══════════════════════════════════════════════════════════════════════════

# ── shared across screens ──────────────────────────────────────────────────
# t_back/t_close  footer buttons; punish_*  the three option orderings of the
# punish dropdown (current value rotated to options[0]); t_lang_btn is
# bilingual in BOTH languages and doubles as the active-language indicator:
# the CURRENT language is §f (white), the other one §8 (dark gray)
data modify storage ect.lang zh.common set value {t_back:"§7返回",t_close:"§7关闭",t_lang_btn:"§f语言 / §8Language",\
punish_21:"{type:\"minecraft:single_option\",key:\"punish\",label:\"§f惩罚种类\",options:[{id:\"21\",display:\"原地爆炸\"},{id:\"22\",display:\"§8待开发\"},{id:\"23\",display:\"重伤倒地\"}]}",\
punish_22:"{type:\"minecraft:single_option\",key:\"punish\",label:\"§f惩罚种类\",options:[{id:\"22\",display:\"§8待开发\"},{id:\"23\",display:\"重伤倒地\"},{id:\"21\",display:\"原地爆炸\"}]}",\
punish_23:"{type:\"minecraft:single_option\",key:\"punish\",label:\"§f惩罚种类\",options:[{id:\"23\",display:\"重伤倒地\"},{id:\"21\",display:\"原地爆炸\"},{id:\"22\",display:\"§8待开发\"}]}"}

# ── main settings screen ───────────────────────────────────────────────────
data modify storage ect.lang zh.settings set value {t_title:"§a§lEyeContact §r§7§l总设置",\
t_body:"§7看一眼就爆炸。\\n§8提示：滑块的值不会实时生效，改完后请点下方「应用距离」。",\
t_lbl_distance:"§f全局最大视线距离",\
t_apply_distance:"§f应用距离",\
t_mono:"§b单次注视设置",\
t_contact:"§b对视设置",\
t_entity:"§b实体类型设置",\
t_reset:"§c重置为默认",\
btn_start:"§a§l开始游戏",\
btn_pause:"§c§l暂停游戏"}

# ── one-way gaze screen ────────────────────────────────────────────────────
data modify storage ect.lang zh.mono set value {t_title:"§b§l单次注视设置",\
t_body:"§7看向别的实体并持续一定时间即触发惩罚。\\n\\n§8注视时长单位：秒(s)\\n§8几项都不会随直接改变数值而实时生效，改完请点各自下方的「应用」按钮。",\
t_lbl_timer:"§f注视时长阈值",\
t_lbl_reverse:"§f是否反向作用（若勾选，则注视者受惩罚）",\
t_apply_punish:"§a应用惩罚种类",\
t_apply_timer:"§a应用注视时长",\
t_apply_reverse:"§a应用作用对象"}

# ── mutual gaze screen ─────────────────────────────────────────────────────
data modify storage ect.lang zh.contact set value {t_title:"§b§l对视设置",\
t_body:"§7两个实体对视一定时间时均触发惩罚。\\n\\n§8注视时长单位：秒(s)\\n§8几项都不会随直接改变数值而实时生效，改完请点各自下方的「应用」按钮。",\
t_lbl_timer:"§f注视时长阈值",\
t_apply_punish:"§a应用惩罚种类",\
t_apply_timer:"§a应用对视时长",\
crosstags_on:"{label:\"不同类型实体：§a可对视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 41\"}}",\
crosstags_off:"{label:\"不同类型实体：§c不可对视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 42\"}}"}

# ── entity types screen (columns:2 — keep every label SHORT, see
#    entity_settings.mcfunction's layout note) ─────────────────────────────
data modify storage ect.lang zh.entity set value {t_title:"§b§l实体类型设置",\
t_body:"§7数据包支持实体A看向实体B，本页调整的是实体A和实体B的类型。\\n\\n§8举例：如果将玩家调为可注视且不可被看，则玩家(实体A)可以看到其他实体(实体B)，但实体B不可以看到玩家(实体A)。\\n\\n特别地，举盾者阻挡视线时，举盾者既无法看到别的实体(作为实体A)，也无法被看到(作为实体B)",\
toplayer_on:"{label:\"§b玩家：§a可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 1\"}}",\
toplayer_off:"{label:\"§b玩家：§c不可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 2\"}}",\
toitems_on:"{label:\"§b掉落物：§a可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 3\"}}",\
toitems_off:"{label:\"§b掉落物：§c不可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 4\"}}",\
tomobs_on:"{label:\"§b怪物：§a可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 5\"}}",\
tomobs_off:"{label:\"§b怪物：§c不可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 6\"}}",\
tononmobs_on:"{label:\"§b其他实体：§a可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 7\"}}",\
tononmobs_off:"{label:\"§b其他实体：§c不可被看\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 8\"}}",\
playerto_on:"{label:\"§5玩家：§a可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 9\"}}",\
playerto_off:"{label:\"§5玩家：§c不可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 10\"}}",\
itemsto_on:"{label:\"§5掉落物：§a可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 11\"}}",\
itemsto_off:"{label:\"§5掉落物：§c不可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 12\"}}",\
mobsto_on:"{label:\"§5怪物：§a可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 13\"}}",\
mobsto_off:"{label:\"§5怪物：§c不可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 14\"}}",\
nonmobsto_on:"{label:\"§5其他实体：§a可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 15\"}}",\
nonmobsto_off:"{label:\"§5其他实体：§c不可注视\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 16\"}}",\
shield_on:"{label:\"举盾者：§c阻挡视线\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 19\"}}",\
shield_off:"{label:\"举盾者：§a不阻挡视线\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 20\"}}"}

# ── load message (read via {nbt,storage,interpret:true}, NOT macro-spliced:
#    both values are text components ({text:...}) — a bare string would need
#    interpretation too, and the compound shape is the in-game-verified one) ─
data modify storage ect.lang zh.load set value {reloaded:{text:"§a[ECT]已重新加载！"},\
open_hint:{text:"§a§n点击此处§r§7打开设置界面",click_event:{action:"run_command",command:"/function .eyecontact:dialogs/open"}}}

# ── punishment 21 flavour name (the creeper's CustomName) ─────────────────
data modify storage ect.lang zh.punish21 set value {name:"眼神互动の社恐"}
