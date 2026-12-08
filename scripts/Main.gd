extends Control

# =========================================================
# DARKHIDE - Main Controller
# A simple screen-based state machine for the prologue, six dungeons,
# and the separate Chapter 1 boss fight.
# =========================================================

enum Screen { TITLE, CHAR_CREATE, TOWN, COMBAT, RESULTS, GAME_OVER, PROLOGUE }

var current_screen: int = Screen.TITLE
var prologue_page: int = 0

var root_vbox: VBoxContainer
var title_label: Label
var title_rule: ColorRect
var lore_label: Label
var menu_bg_rect: TextureRect
var menu_bg_overlay: ColorRect
var log_panel_container: PanelContainer
var log_label: RichTextLabel
var button_box: VBoxContainer
var status_bar: PanelContainer
var status_label: Label
var save_button: Button

var enemies: Array = []
var battle_focus_active: bool = false
var in_boss_fight: bool = false
var store_open: bool = false


func _ready() -> void:
	_build_layout()
	_show_main_menu()


func _build_theme() -> Theme:
	var t := Theme.new()

	var gold := Color(0.72, 0.58, 0.28)
	var gold_bright := Color(0.85, 0.72, 0.4)
	var cream := Color(0.92, 0.88, 0.78)
	var panel_fill := Color(0.12, 0.10, 0.09, 0.94)
	var panel_fill_hover := Color(0.17, 0.14, 0.11, 0.96)
	var panel_fill_pressed := Color(0.08, 0.07, 0.06, 0.96)

	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = panel_fill
	btn_normal.border_color = gold
	btn_normal.set_border_width_all(2)
	btn_normal.set_corner_radius_all(6)
	btn_normal.set_content_margin_all(14)

	var btn_hover := btn_normal.duplicate()
	btn_hover.bg_color = panel_fill_hover
	btn_hover.border_color = gold_bright
	btn_hover.shadow_color = Color(0.72, 0.58, 0.28, 0.25)
	btn_hover.shadow_size = 4

	var btn_pressed := btn_normal.duplicate()
	btn_pressed.bg_color = panel_fill_pressed
	btn_pressed.border_color = gold_bright

	var btn_disabled := btn_normal.duplicate()
	btn_disabled.bg_color = Color(0.1, 0.1, 0.1, 0.6)
	btn_disabled.border_color = Color(0.35, 0.32, 0.28)

	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("focus", "Button", btn_hover)
	t.set_stylebox("disabled", "Button", btn_disabled)
	t.set_color("font_color", "Button", cream)
	t.set_color("font_hover_color", "Button", gold_bright)
	t.set_color("font_pressed_color", "Button", gold_bright)
	t.set_color("font_disabled_color", "Button", Color(0.5, 0.47, 0.42))
	t.set_font_size("font_size", "Button", 18)

	t.set_color("font_color", "Label", cream)
	t.set_color("default_color", "RichTextLabel", cream)
	t.set_font_size("normal_font_size", "RichTextLabel", 17)

	var log_panel := StyleBoxFlat.new()
	log_panel.bg_color = panel_fill
	log_panel.border_color = gold
	log_panel.set_border_width_all(2)
	log_panel.set_corner_radius_all(6)
	log_panel.set_content_margin_all(18)
	t.set_stylebox("normal", "PanelContainer", log_panel)

	return t


func _build_layout() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = _build_theme()

	var backdrop := ColorRect.new()
	backdrop.color = Color(0.055, 0.05, 0.07)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	menu_bg_rect = TextureRect.new()
	menu_bg_rect.texture = load("res://menu_bg.png")
	menu_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	menu_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	menu_bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_bg_rect.visible = false
	add_child(menu_bg_rect)

	menu_bg_overlay = ColorRect.new()
	menu_bg_overlay.color = Color(0.03, 0.025, 0.04, 0.55)
	menu_bg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	menu_bg_overlay.visible = false
	add_child(menu_bg_overlay)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 24)
	add_child(margin)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)

	root_vbox = VBoxContainer.new()
	root_vbox.custom_minimum_size = Vector2(560, 0)
	root_vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root_vbox.add_theme_constant_override("separation", 14)
	center.add_child(root_vbox)

	title_label = Label.new()
	title_label.text = "DARKHIDE"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.custom_minimum_size = Vector2(0, 82)
	title_label.add_theme_font_size_override("font_size", 56)
	title_label.add_theme_color_override("font_color", Color(0.85, 0.72, 0.4))
	title_label.visible = false
	root_vbox.add_child(title_label)

	title_rule = ColorRect.new()
	title_rule.color = Color(0.72, 0.58, 0.28, 0.9)
	title_rule.custom_minimum_size = Vector2(280, 2)
	title_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_rule.visible = false
	root_vbox.add_child(title_rule)

	lore_label = Label.new()
	lore_label.text = "Darkhide lies hidden in the mountains near ancient Athens, sealed away by a curse.\nCaves below hide gates torn open by fallen gods. Claim their vessels; your consciousness endures."
	lore_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lore_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lore_label.add_theme_font_size_override("font_size", 16)
	lore_label.visible = false
	root_vbox.add_child(lore_label)

	status_bar = PanelContainer.new()
	status_bar.custom_minimum_size = Vector2(0, 58)
	root_vbox.add_child(status_bar)

	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", 12)
	status_bar.add_child(status_row)

	status_label = Label.new()
	status_label.text = ""
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_row.add_child(status_label)

	save_button = Button.new()
	save_button.text = "Save"
	save_button.custom_minimum_size = Vector2(96, 44)
	save_button.visible = false
	save_button.pressed.connect(_save_current_game)
	status_row.add_child(save_button)

	log_panel_container = PanelContainer.new()
	log_panel_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_vbox.add_child(log_panel_container)

	log_label = RichTextLabel.new()
	log_label.custom_minimum_size = Vector2(0, 240)
	log_label.bbcode_enabled = true
	log_label.fit_content = false
	log_label.scroll_active = true
	log_label.scroll_following = true
	log_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	log_panel_container.add_child(log_label)

	button_box = VBoxContainer.new()
	button_box.custom_minimum_size = Vector2(300, 0)
	button_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button_box.add_theme_constant_override("separation", 8)
	root_vbox.add_child(button_box)


func _clear_buttons() -> void:
	for child in button_box.get_children():
		button_box.remove_child(child)
		child.queue_free()


func _add_button(text: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 52)
	btn.pressed.connect(callback)
	button_box.add_child(btn)
	return btn


func _log(text: String) -> void:
	log_label.append_text(text + "\n")


func _clear_log() -> void:
	log_label.clear()


func _update_status() -> void:
	var gs := GameState
	status_bar.visible = true
	save_button.visible = true
	log_panel_container.visible = true
	status_label.text = "%s the %s | Lv.%d | HP %d/%d | MP %d/%d | XP %d/%d | Gold %d" % [
		gs.player_name, gs.profession, gs.level,
		gs.hp, gs.max_hp, gs.mp, gs.max_mp,
		gs.xp, gs.xp_to_next, gs.gold
	]


# ---------------- MAIN MENU ----------------

func _show_main_menu() -> void:
	current_screen = Screen.TITLE
	title_label.visible = true
	title_rule.visible = true
	lore_label.visible = true
	menu_bg_rect.visible = true
	menu_bg_overlay.visible = true
	status_label.text = ""
	status_bar.visible = false
	save_button.visible = false
	log_panel_container.visible = false
	_clear_log()
	_clear_buttons()
	var continue_button := _add_button("CONTINUE", _continue_game)
	continue_button.disabled = not SaveManager.has_save()
	_add_button("NEW GAME", _show_prologue)
	_add_button("QUIT", _quit_game)


func _quit_game() -> void:
	get_tree().quit()


# ---------------- CHARACTER CREATION ----------------

func _show_prologue() -> void:
	prologue_page = 0
	_show_prologue_page()


func _show_prologue_page() -> void:
	current_screen = Screen.PROLOGUE
	title_label.visible = false
	title_rule.visible = false
	lore_label.visible = false
	menu_bg_rect.visible = false
	menu_bg_overlay.visible = false
	status_bar.visible = false
	save_button.visible = false
	log_panel_container.visible = true
	_clear_log()

	match prologue_page:
		0:
			_log("[b]Prologue: The city called Darkhide[/b]")
			_log("In ancient Greece, a small city lay hidden in the mountains near Athens, missing from maps and stories.")
			_log("Foreign travelers found it and named it Darkhide, struck by its darkness. Greeks dismissed it as a foreign-named fable.")
		1:
			_log("[b]Born beneath the curse[/b]")
			_log("You are an adventurer born in Darkhide, cut off from the world. A curse keeps its people from leaving.")
			_log("Years ago, godly conflict tore open otherworldly gates in the caves beneath the mountains.")
		2:
			_log("[b]Vessel Swap[/b]")
			_log("Some residents gained Vessel Swap: the power to take on the godly souls within them and gain their powers.")
			_log("They descend into the portal-caves to stop monsters entering our world.")
			_log("Your mission is to defeat the minions, make a name for yourself, and stop the King of Monsters.")

	_clear_buttons()
	var next_text := "Continue"
	if prologue_page == 2:
		next_text = "Choose Profession"
	_add_button(next_text, _advance_prologue)


func _advance_prologue() -> void:
	if prologue_page < 2:
		prologue_page += 1
		_show_prologue_page()
	else:
		_show_char_create()


func _show_char_create() -> void:
	current_screen = Screen.CHAR_CREATE
	title_label.visible = false
	title_rule.visible = false
	lore_label.visible = false
	menu_bg_rect.visible = false
	menu_bg_overlay.visible = false
	status_bar.visible = false
	save_button.visible = false
	log_panel_container.visible = true
	_clear_log()
	_log("Choose your profession:")
	_log("[b]Warrior[/b] - swords, shields, axes, spears. Tanky and strong.")
	_log("[b]Archer[/b] - bows and daggers. Precise, high crit chance.")
	_log("[b]Sorcerer[/b] - staffs and magic. Fragile, but hits hardest with magic.")
	_clear_buttons()
	_add_button("Warrior", func(): _finish_char_create("Warrior"))
	_add_button("Archer", func(): _finish_char_create("Archer"))
	_add_button("Sorcerer", func(): _finish_char_create("Sorcerer"))


func _finish_char_create(profession: String) -> void:
	GameState.reset_game(profession)
	_show_town(true)


# ---------------- TOWN ----------------

func _show_town(first_time: bool = false) -> void:
	current_screen = Screen.TOWN
	store_open = false
	_update_status()
	_clear_log()
	if first_time:
		_log("You return to Darkhide, the city where you were born.")
		_log("A curse hides this city near ancient Athens, cutting it off from the world.")
		_log("Caves beneath the mountains conceal gates torn open by fallen gods.")
		_log("Your mission: stop the King of Monsters from reaching our world.")
	elif GameState.first_boss_defeated:
		_log("Word of your triumph over Polimichanous spreads through Darkhide.")
	elif GameState.dungeons_cleared >= 6:
		_log("The sixth dungeon is cleared. Polimichanous waits beyond it.")
	elif GameState.dungeons_cleared > 0:
		_log("Dungeon %d of 6 is cleared. The next passage has opened." % GameState.dungeons_cleared)
	else:
		_log("You are back in town.")
	_clear_buttons()

	if not GameState.skills.has("Battle Focus"):
		_add_button("Visit the Guild", _visit_guild)
	elif GameState.dungeons_cleared < 6:
		var next_dungeon := GameState.dungeons_cleared + 1
		_add_button("Enter %s (%d/6)" % [Monsters.get_dungeon_name(next_dungeon), next_dungeon], _start_dungeon)
	elif not GameState.first_boss_defeated:
		_add_button("Enter Polimichanous's Chamber", _start_boss_fight)
	else:
		_add_button("Rest (Chapter 1 prototype complete)", func(): _show_town(false))

	_add_button("Visit the Store", _visit_store)


func _visit_guild() -> void:
	_clear_log()
	_log("The guildmaster nods. \"Every adventurer needs a first skill.\"")
	_log("You learn [b]Battle Focus[/b] — a self-buff that empowers your attacks for one round.")
	_log("You take your first bounty: enter the caves and stop the monsters crossing into our world.")
	GameState.skills.append("Battle Focus")
	_clear_buttons()
	_add_button("Continue", func(): _show_town(false))


const POTION_COST := 20
const FLASK_COST := 15


func _visit_store() -> void:
	current_screen = Screen.TOWN
	store_open = true
	_clear_log()
	_log("The shopkeeper spreads out their wares.")
	_log("[b]Healing Potion[/b] — restores 20 HP (%d gold)" % POTION_COST)
	_log("[b]Magic Flask[/b] — restores 15 MP (%d gold)" % FLASK_COST)
	_update_status()
	_show_store_actions()


func _show_store_actions() -> void:
	_clear_buttons()
	_add_button("Buy Healing Potion (%dg)" % POTION_COST, _buy_potion)
	_add_button("Buy Magic Flask (%dg)" % FLASK_COST, _buy_flask)
	_add_button("Back", func(): _show_town(false))


func _buy_potion() -> void:
	if GameState.spend_gold(POTION_COST):
		GameState.inventory.append("Healing Potion")
		_log("You buy a Healing Potion.")
	else:
		_log("You don't have enough gold for that.")
	_update_status()
	_show_store_actions()


func _buy_flask() -> void:
	if GameState.spend_gold(FLASK_COST):
		GameState.inventory.append("Magic Flask")
		_log("You buy a Magic Flask.")
	else:
		_log("You don't have enough gold for that.")
	_update_status()
	_show_store_actions()


# ---------------- DUNGEONS / COMBAT ----------------

func _start_dungeon() -> void:
	if GameState.dungeons_cleared >= 6 or GameState.first_boss_defeated:
		return
	GameState.current_wave = 0
	_next_wave()


func _next_wave() -> void:
	GameState.current_wave += 1
	if GameState.current_wave > GameState.total_waves:
		_dungeon_cleared()
		return

	var dungeon_number := GameState.dungeons_cleared + 1
	var wave_monsters: Array = Monsters.get_dungeon_wave(dungeon_number, GameState.current_wave)
	enemies.clear()
	for m_name in wave_monsters:
		var data: Dictionary = Monsters.get_monster(m_name)
		enemies.append({
			"name": data["name"],
			"hp": data["hp"],
			"max_hp": data["hp"],
			"damage": data["damage"],
			"xp": data["xp"],
			"gold": data["gold"]
		})

	battle_focus_active = false
	in_boss_fight = false
	_show_combat_intro()


func _show_combat_intro() -> void:
	current_screen = Screen.COMBAT
	_update_status()
	_clear_log()
	var dungeon_number := GameState.dungeons_cleared + 1
	_log("[b]%s — Wave %d/%d[/b]" % [
		Monsters.get_dungeon_name(dungeon_number),
		GameState.current_wave,
		GameState.total_waves
	])
	if GameState.current_wave == 1:
		if dungeon_number == 1:
			_log("You descend into a portal-cave torn open by godly conflict.")
		_log("Drive the monsters back before their King can reach our world.")
	for e in enemies:
		_log("A %s appears!" % e["name"])
	_show_combat_actions()


func _log_enemy_status() -> void:
	for e in enemies:
		if e["hp"] > 0:
			_log("%s — HP %d/%d" % [e["name"], e["hp"], e["max_hp"]])


func _show_combat_actions() -> void:
	_log_enemy_status()
	_clear_buttons()
	_add_button("Attack", _do_attack)

	if GameState.skills.has("Battle Focus") and GameState.mp >= 5:
		_add_button("Battle Focus (5 MP)", _use_battle_focus)

	if GameState.inventory.has("Healing Potion"):
		_add_button("Use Healing Potion", _use_potion)

	if GameState.inventory.has("Magic Flask"):
		_add_button("Use Magic Flask", _use_flask)


func _use_battle_focus() -> void:
	GameState.mp -= 5
	battle_focus_active = true
	_log("You focus your mind and body. Your next attack will be empowered!")
	_update_status()
	_enemy_turn()


func _use_potion() -> void:
	GameState.inventory.erase("Healing Potion")
	var heal := 20
	GameState.hp = min(GameState.hp + heal, GameState.max_hp)
	_log("You drink a Healing Potion, recovering %d HP." % heal)
	_update_status()
	_enemy_turn()


func _use_flask() -> void:
	GameState.inventory.erase("Magic Flask")
	var restore := 15
	GameState.mp = min(GameState.mp + restore, GameState.max_mp)
	_log("You drink a Magic Flask, recovering %d MP." % restore)
	_update_status()
	_enemy_turn()


func _do_attack() -> void:
	var target = null
	for e in enemies:
		if e["hp"] > 0:
			target = e
			break
	if target == null:
		return

	var dmg: int = GameState.get_attack_damage(battle_focus_active)
	battle_focus_active = false
	target["hp"] = max(0, target["hp"] - dmg)
	_log("You strike the %s for %d damage!" % [target["name"], dmg])

	if target["hp"] == 0:
		_log("The %s falls!" % target["name"])
		GameState.add_xp(target["xp"])
		GameState.add_gold(target.get("gold", 0))

	_update_status()

	if _all_enemies_dead():
		if in_boss_fight:
			_boss_defeated()
		else:
			_wave_cleared()
	else:
		_enemy_turn()


func _all_enemies_dead() -> bool:
	for e in enemies:
		if e["hp"] > 0:
			return false
	return true


func _enemy_turn() -> void:
	for e in enemies:
		if e["hp"] > 0:
			GameState.hp -= e["damage"]
			_log("The %s hits you for %d damage." % [e["name"], e["damage"]])

	_update_status()

	if GameState.hp <= 0:
		GameState.hp = 0
		_game_over()
		return

	_show_combat_actions()


func _wave_cleared() -> void:
	_log("Wave %d cleared!" % GameState.current_wave)
	_clear_buttons()
	_add_button("Continue", _next_wave)


func _dungeon_cleared() -> void:
	current_screen = Screen.RESULTS
	var dungeon_number := GameState.dungeons_cleared + 1
	GameState.dungeons_cleared = dungeon_number
	GameState.tutorial_dungeon_cleared = true
	GameState.current_wave = 0
	_clear_log()
	_log("[b]You have cleared %s![/b]" % Monsters.get_dungeon_name(dungeon_number))
	if GameState.dungeons_cleared < 6:
		_log("Dungeon %d of 6 is complete. The next passage has opened." % GameState.dungeons_cleared)
	else:
		_log("All six dungeons are cleared. Polimichanous waits in a separate chamber.")
		_log("The boss fight begins on its own, without dungeon waves.")
	_update_status()
	_clear_buttons()
	_add_button("Return to Town", func(): _show_town(false))


# ---------------- BOSS FIGHT ----------------

func _start_boss_fight() -> void:
	if GameState.dungeons_cleared < 6 or GameState.first_boss_defeated:
		return
	var data: Dictionary = Monsters.get_boss("Polimichanous")
	enemies.clear()
	enemies.append({
		"name": data["name"],
		"hp": data["hp"],
		"max_hp": data["hp"],
		"damage": data["damage"],
		"xp": data["xp"],
		"gold": data["gold"]
	})
	battle_focus_active = false
	in_boss_fight = true
	_show_boss_intro()


func _show_boss_intro() -> void:
	current_screen = Screen.COMBAT
	_update_status()
	_clear_log()
	var boss: Dictionary = enemies[0]
	_log("[b]BOSS: %s[/b]" % boss["name"])
	_log("Polimichanous, the Bone Warden, guards the gate at the heart of the dungeon.")
	_log("Defeating the boss will reveal the first godly vessel in a Soul Box.")
	_show_combat_actions()


func _boss_defeated() -> void:
	var defeated_boss_name: String = enemies[0]["name"]
	GameState.first_boss_defeated = true
	in_boss_fight = false
	current_screen = Screen.RESULTS
	_clear_log()
	_log("[b]The %s collapses into dust![/b]" % defeated_boss_name)
	_log("A Soul Box materializes where it fell. As you open it, a surge of divine power floods through you...")

	GameState.apply_vessel_upgrade(defeated_boss_name)
	var new_skill: String = GameState.skills[GameState.skills.size() - 1]

	_log("You have inherited the vessel of [b]%s[/b]. Strength and Crit surge within you." % defeated_boss_name)
	_log("Your body changes, but your consciousness remains your own.")
	_log("You have learned a new skill: [b]%s[/b]!" % new_skill)
	_update_status()
	_clear_buttons()
	_add_button("Continue", func(): _show_town(false))


func _game_over() -> void:
	current_screen = Screen.GAME_OVER
	save_button.visible = false
	_clear_log()
	_log("[b]You have fallen...[/b]")
	_log("Darkness takes you.")
	_clear_buttons()
	_add_button("Restart", _show_char_create)


func _save_current_game() -> void:
	var data := {
		"game_state": GameState.to_save_data(),
		"main_state": {
			"screen": current_screen,
			"enemies": enemies.duplicate(true),
			"battle_focus_active": battle_focus_active,
			"in_boss_fight": in_boss_fight,
			"store_open": store_open
		}
	}
	if SaveManager.save_game(data):
		_log("[color=#d9b86a]Game saved.[/color]")
	else:
		_log("[color=#ff7777]Save failed: %s[/color]" % SaveManager.last_error)


func _continue_game() -> void:
	var data := SaveManager.load_game()
	if data.is_empty():
		_show_load_error(SaveManager.last_error)
		return
	if typeof(data.get("game_state")) != TYPE_DICTIONARY:
		_show_load_error("Player data is missing.")
		return
	if typeof(data.get("main_state")) != TYPE_DICTIONARY:
		_show_load_error("Game progress is missing.")
		return

	var saved_main: Dictionary = data["main_state"]
	if not _is_valid_main_save(saved_main):
		_show_load_error("Game progress is invalid.")
		return
	if not GameState.load_save_data(data["game_state"]):
		_show_load_error("Player data is invalid.")
		return

	current_screen = saved_main["screen"]
	enemies = saved_main["enemies"].duplicate(true)
	battle_focus_active = saved_main["battle_focus_active"]
	in_boss_fight = saved_main["in_boss_fight"]
	store_open = saved_main["store_open"]
	title_label.visible = false
	title_rule.visible = false
	lore_label.visible = false
	menu_bg_rect.visible = false
	menu_bg_overlay.visible = false

	match current_screen:
		Screen.TOWN:
			if store_open:
				_visit_store()
			else:
				_show_town()
		Screen.COMBAT:
			if _all_enemies_dead():
				_wave_cleared()
			elif in_boss_fight:
				_show_boss_intro()
			else:
				_show_combat_intro()
		Screen.RESULTS:
			_show_saved_results()


func _show_load_error(message: String) -> void:
	log_panel_container.visible = true
	_clear_log()
	_log("[color=#ff7777]Could not load save: %s[/color]" % message)


func _is_valid_main_save(data: Dictionary) -> bool:
	var screen: Variant = data.get("screen")
	var saved_enemies: Variant = data.get("enemies")
	var focus: Variant = data.get("battle_focus_active")
	var boss: Variant = data.get("in_boss_fight")
	var saved_store_open: Variant = data.get("store_open")
	if typeof(screen) != TYPE_INT or not [Screen.TOWN, Screen.COMBAT, Screen.RESULTS].has(screen):
		return false
	if typeof(saved_enemies) != TYPE_ARRAY:
		return false
	if typeof(focus) != TYPE_BOOL or typeof(boss) != TYPE_BOOL or typeof(saved_store_open) != TYPE_BOOL:
		return false
	for enemy in saved_enemies:
		if typeof(enemy) != TYPE_DICTIONARY:
			return false
		for key in ["name", "hp", "max_hp", "damage", "xp", "gold"]:
			if not enemy.has(key):
				return false
		if typeof(enemy["name"]) != TYPE_STRING:
			return false
		for key in ["hp", "max_hp", "damage", "xp", "gold"]:
			if typeof(enemy[key]) != TYPE_INT:
				return false
		if enemy["max_hp"] < 1 or enemy["hp"] < 0 or enemy["hp"] > enemy["max_hp"]:
			return false
	return true


func _show_saved_results() -> void:
	current_screen = Screen.RESULTS
	_update_status()
	_clear_log()
	if GameState.first_boss_defeated:
		_log("[b]The first chapter boss has fallen![/b]")
		_log("You inherited the vessel of %s and its power." % GameState.vessel_name)
	else:
		_log("[b]You have cleared %d of 6 dungeons.[/b]" % GameState.dungeons_cleared)
		_log("Continue through the caves to reach the separate boss chamber.")
	_clear_buttons()
	_add_button("Return to Town", func(): _show_town(false))
