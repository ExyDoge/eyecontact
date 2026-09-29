# ═══════════════════════════════════════════════════════════════════════════
# eyecontact — i18n string table, English (en)
#
# Mirror of lang/zh.mcfunction — read that file first for the storage layout
# and the splice rules (double-quoted values, \" for structural quotes only,
# \\n for line breaks, no $( sequences, key-for-key parity).
# Because the values are double-quoted literals, English apostrophes
# (can't / doesn't) need NO escaping anywhere in this file.
#
# zh → en term mapping used here:
#   单次注视  one-way gaze      对视  mutual gaze
#   可被看 / 不可被看  can / can't be seen (this type as the WATCHED side)
#   可注视 / 不可注视  can / can't watch   (this type as the WATCHING side)
#   掉落物 items (dropped items)   怪物 monsters (hostile mobs)
#   其他实体 others (everything not player/item/monster)
#   举盾者 shield holder — label shortened to "Shield" for the two-column page
#   重伤倒地 badly injured      原地爆炸 explode on the spot
#
# Layout constraint: the entity page is columns:2 with width:140 buttons and
# the maintainer requires SHORT labels there (they truncate otherwise), so the
# English switch labels are tighter than the Chinese ones. Longer bodies are
# fine on the single-column pages.
# ═══════════════════════════════════════════════════════════════════════════

# ── shared across screens ──────────────────────────────────────────────────
# t_lang_btn: bilingual label, CURRENT language in §f, the other in §8
# (opposite of the zh table, so the button shows which one is active)
data modify storage ect.lang en.common set value {t_back:"§7Back",t_close:"§7Close",t_lang_btn:"§8语言 / §fLanguage",\
punish_21:"{type:\"minecraft:single_option\",key:\"punish\",label:\"§fPunishment type\",options:[{id:\"21\",display:\"Explode on the spot\"},{id:\"22\",display:\"§8WIP\"},{id:\"23\",display:\"Badly injured\"}]}",\
punish_22:"{type:\"minecraft:single_option\",key:\"punish\",label:\"§fPunishment type\",options:[{id:\"22\",display:\"§8WIP\"},{id:\"23\",display:\"Badly injured\"},{id:\"21\",display:\"Explode on the spot\"}]}",\
punish_23:"{type:\"minecraft:single_option\",key:\"punish\",label:\"§fPunishment type\",options:[{id:\"23\",display:\"Badly injured\"},{id:\"21\",display:\"Explode on the spot\"},{id:\"22\",display:\"§8WIP\"}]}"}

# ── main settings screen ───────────────────────────────────────────────────
data modify storage ect.lang en.settings set value {t_title:"§a§lEyeContact §r§7§lSettings",\
t_body:"§7It blows up when you look at it.\\n§8Note: sliders do not apply live; click Apply distance below.",\
t_lbl_distance:"§fGlobal max view distance",\
t_apply_distance:"§fApply distance",\
t_mono:"§bOne-way gaze settings",\
t_contact:"§bMutual gaze settings",\
t_entity:"§bEntity type settings",\
t_reset:"§cReset to defaults",\
btn_start:"§a§lStart",\
btn_pause:"§c§lPause"}

# ── one-way gaze screen ────────────────────────────────────────────────────
data modify storage ect.lang en.mono set value {t_title:"§b§lOne-way gaze settings",\
t_body:"§7Keeping your eyes on another entity for a while triggers a punishment.\\n\\n§8Gaze duration unit: seconds\\n§8None of the settings apply live; click each Apply button below after changing.",\
t_lbl_timer:"§fGaze duration threshold",\
t_lbl_reverse:"§fReverse direction (if checked, the watcher gets punished)",\
t_apply_punish:"§aApply punishment",\
t_apply_timer:"§aApply gaze duration",\
t_apply_reverse:"§aApply direction"}

# ── mutual gaze screen ─────────────────────────────────────────────────────
data modify storage ect.lang en.contact set value {t_title:"§b§lMutual gaze settings",\
t_body:"§7When two entities hold eye contact for a while, BOTH sides get punished.\\n\\n§8Gaze duration unit: seconds\\n§8None of the settings apply live; click each Apply button below after changing.",\
t_lbl_timer:"§fGaze duration threshold",\
t_apply_punish:"§aApply punishment",\
t_apply_timer:"§aApply gaze duration",\
crosstags_on:"{label:\"Cross-type gaze: §aon\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 41\"}}",\
crosstags_off:"{label:\"Cross-type gaze: §coff\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 42\"}}"}

# ── entity types screen (columns:2 — short labels, see zh counterpart) ────
data modify storage ect.lang en.entity set value {t_title:"§b§lEntity type settings",\
t_body:"§7This datapack supports entity A looking at entity B; this page sets the types of A and B.\\n\\n§8Example: set players to can-watch but not can-be-watched, and players (A) can look at other entities (B) while B cannot look at players (A).\\n\\n§8Special case: a shield holder blocks sight both ways, as A (cannot look) and as B (cannot be looked at)",\
toplayer_on:"{label:\"§bPlayers: §acan be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 1\"}}",\
toplayer_off:"{label:\"§bPlayers: §ccan't be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 2\"}}",\
toitems_on:"{label:\"§bItems: §acan be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 3\"}}",\
toitems_off:"{label:\"§bItems: §ccan't be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 4\"}}",\
tomobs_on:"{label:\"§bMonsters: §acan be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 5\"}}",\
tomobs_off:"{label:\"§bMonsters: §ccan't be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 6\"}}",\
tononmobs_on:"{label:\"§bOthers: §acan be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 7\"}}",\
tononmobs_off:"{label:\"§bOthers: §ccan't be seen\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 8\"}}",\
playerto_on:"{label:\"§5Players: §acan watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 9\"}}",\
playerto_off:"{label:\"§5Players: §ccan't watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 10\"}}",\
itemsto_on:"{label:\"§5Items: §acan watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 11\"}}",\
itemsto_off:"{label:\"§5Items: §ccan't watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 12\"}}",\
mobsto_on:"{label:\"§5Monsters: §acan watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 13\"}}",\
mobsto_off:"{label:\"§5Monsters: §ccan't watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 14\"}}",\
nonmobsto_on:"{label:\"§5Others: §acan watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 15\"}}",\
nonmobsto_off:"{label:\"§5Others: §ccan't watch\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 16\"}}",\
shield_on:"{label:\"Shield: §cblocks sight\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 19\"}}",\
shield_off:"{label:\"Shield: §adoesn't block\",width:140,action:{type:\"run_command\",command:\"/trigger ect.settings.trigger set 20\"}}"}

# ── load message (components, see zh counterpart) ─────────────────────────
data modify storage ect.lang en.load set value {reloaded:{text:"§a[ECT] Reloaded!"},\
open_hint:{text:"§a§nClick here§r§7 to open the settings",click_event:{action:"run_command",command:"/function .eyecontact:dialogs/open"}}}

# ── punishment 21 flavour name ─────────────────────────────────────────────
data modify storage ect.lang en.punish21 set value {name:"The Awkward Stare"}
