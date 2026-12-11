extends Control

# =========================================================
# DARKHIDE - Main Controller
# A simple screen-based state machine for the prologue, chapters, and combat.
# =========================================================

enum Screen {
	TITLE, CHAR_CREATE, TOWN, COMBAT, RESULTS, GAME_OVER, PROLOGUE, STATUS,
	WEAPON_SELECT, ARMOR_SELECT, ADMIN_CONSOLE
}

const WeaponCatalog = preload("res://scripts/Weapons.gd")
const ArmorCatalog = preload("res://scripts/Armors.gd")

var current_screen: int = Screen.TITLE
var prologue_page: int = 0

var root_vbox: VBoxContainer
var title_label: Label
var title_rule: ColorRect
var lore_label: Label
var log_panel_container: PanelContainer
var log_label: RichTextLabel
var button_box: VBoxContainer
var status_bar: PanelContainer
var status_label: Label
var save_button: Button
var save_exit_button: Button
var admin_command_input: LineEdit

var enemies: Array = []
var battle_focus_active: bool = false
var in_boss_fight: bool = false
var store_open: bool = false
var boss_scroll_name: String = ""


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_layout()
	_show_main_menu()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_autosave_current_game()


func _build_theme() -> Theme:
	var t := Theme.new()

	var accent := Color(0.68, 0.56, 0.37)
	var accent_bright := Color(0.86, 0.74, 0.52)
	var text_primary := Color(0.91, 0.90, 0.87)
	var text_muted := Color(0.65, 0.66, 0.69)
	var panel_fill := Color(0.075, 0.083, 0.10, 0.98)
	var panel_fill_hover := Color(0.12, 0.13, 0.155, 0.99)
	var panel_fill_pressed := Color(0.055, 0.061, 0.075, 0.99)
	var panel_border := Color(0.20, 0.22, 0.26)

	var btn_normal := StyleBoxFlat.new()
	btn_normal.bg_color = panel_fill
	btn_normal.border_color = panel_border
	btn_normal.set_border_width_all(1)
	btn_normal.set_corner_radius_all(8)
	btn_normal.content_margin_left = 18
	btn_normal.content_margin_right = 18
	btn_normal.content_margin_top = 12
	btn_normal.content_margin_bottom = 12

	var btn_hover := btn_normal.duplicate()
	btn_hover.bg_color = panel_fill_hover
	btn_hover.border_color = accent

	var btn_pressed := btn_normal.duplicate()
	btn_pressed.bg_color = panel_fill_pressed
	btn_pressed.border_color = accent_bright

	var btn_focus := btn_normal.duplicate()
	btn_focus.border_color = accent_bright

	var btn_disabled := btn_normal.duplicate()
	btn_disabled.bg_color = Color(0.065, 0.07, 0.08, 0.9)
	btn_disabled.border_color = Color(0.16, 0.17, 0.20)

	t.set_stylebox("normal", "Button", btn_normal)
	t.set_stylebox("hover", "Button", btn_hover)
	t.set_stylebox("pressed", "Button", btn_pressed)
	t.set_stylebox("focus", "Button", btn_focus)
	t.set_stylebox("disabled", "Button", btn_disabled)
	t.set_color("font_color", "Button", text_primary)
	t.set_color("font_hover_color", "Button", accent_bright)
	t.set_color("font_pressed_color", "Button", accent_bright)
	t.set_color("font_disabled_color", "Button", text_muted)
	t.set_font_size("font_size", "Button", 16)

	t.set_color("font_color", "Label", text_primary)
	t.set_color("default_color", "RichTextLabel", text_primary)
	t.set_font_size("normal_font_size", "RichTextLabel", 16)

	var log_panel := StyleBoxFlat.new()
	log_panel.bg_color = panel_fill
	log_panel.border_color = panel_border
	log_panel.set_border_width_all(1)
	log_panel.set_corner_radius_all(10)
	log_panel.set_content_margin_all(20)
	t.set_stylebox("normal", "PanelContainer", log_panel)

	return t


func _build_layout() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	theme = _build_theme()

	var background_art := TextureRect.new()
	background_art.texture = load("res://darkhide_background.svg")
	background_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background_art.stretch_mode = TextureRect.STRETCH_SCALE
	background_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background_art)
	background_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	root_vbox = VBoxContainer.new()
	root_vbox.custom_minimum_size = Vector2(560, 0)
	root_vbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	root_vbox.add_theme_constant_override("separation", 12)
	center.add_child(root_vbox)
	get_viewport().size_changed.connect(_fit_layout_width)
	_fit_layout_width()

	title_label = Label.new()
	title_label.text = "DARKHIDE"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.custom_minimum_size = Vector2(0, 76)
	title_label.add_theme_font_size_override("font_size", 52)
	title_label.add_theme_color_override("font_color", Color(0.84, 0.73, 0.53))
	title_label.visible = false
	root_vbox.add_child(title_label)

	title_rule = ColorRect.new()
	title_rule.color = Color(0.68, 0.56, 0.37, 0.9)
	title_rule.custom_minimum_size = Vector2(144, 1)
	title_rule.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	title_rule.visible = false
	root_vbox.add_child(title_rule)

	lore_label = Label.new()
	lore_label.text = "Darkhide lies hidden in the mountains near ancient Athens, sealed away by a curse.\nCaves below hide gates torn open by fallen gods. Claim their vessels; your consciousness endures."
	lore_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lore_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lore_label.add_theme_font_size_override("font_size", 15)
	lore_label.add_theme_color_override("font_color", Color(0.70, 0.71, 0.73))
	lore_label.visible = false
	root_vbox.add_child(lore_label)

	status_bar = PanelContainer.new()
	status_bar.custom_minimum_size = Vector2(0, 72)
	root_vbox.add_child(status_bar)

	var status_content := VBoxContainer.new()
	status_content.add_theme_constant_override("separation", 6)
	status_bar.add_child(status_content)

	status_label = Label.new()
	status_label.text = ""
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_content.add_child(status_label)

	var status_actions := HBoxContainer.new()
	status_actions.alignment = BoxContainer.ALIGNMENT_END
	status_actions.add_theme_constant_override("separation", 8)
	status_content.add_child(status_actions)

	save_button = Button.new()
	save_button.text = "Save"
	save_button.custom_minimum_size = Vector2(88, 42)
	save_button.visible = false
	save_button.pressed.connect(_save_current_game)
	status_actions.add_child(save_button)

	save_exit_button = Button.new()
	save_exit_button.text = "Save & Exit"
	save_exit_button.tooltip_text = "Save and return to the title screen"
	save_exit_button.custom_minimum_size = Vector2(136, 42)
	save_exit_button.visible = false
	save_exit_button.pressed.connect(_save_exit_to_title)
	status_actions.add_child(save_exit_button)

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

	admin_command_input = LineEdit.new()
	admin_command_input.placeholder_text = "Enter a command (try help)"
	admin_command_input.custom_minimum_size.y = 44
	admin_command_input.visible = false
	admin_command_input.text_submitted.connect(_run_admin_command)
	root_vbox.add_child(admin_command_input)

	button_box = VBoxContainer.new()
	button_box.custom_minimum_size = Vector2(0, 0)
	button_box.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button_box.add_theme_constant_override("separation", 7)
	root_vbox.add_child(button_box)


func _fit_layout_width() -> void:
	var available_width: float = get_viewport_rect().size.x - 56.0
	root_vbox.custom_minimum_size.x = minf(560.0, maxf(0.0, available_width))


func _clear_buttons() -> void:
	for child in button_box.get_children():
		button_box.remove_child(child)
		child.queue_free()


func _add_button(text: String, callback: Callable) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 48)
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
	save_exit_button.visible = true
	log_panel_container.visible = true
	status_label.text = "%s the %s  |  Lv.%d\nHP %d/%d   MP %d/%d   XP %d/%d   Gold %d" % [
		gs.player_name, gs.profession, gs.level,
		gs.hp, gs.max_hp, gs.mp, gs.max_mp,
		gs.xp, gs.xp_to_next, gs.gold
	]
	status_label.text += "\nChapter %d  |  Dungeons %d/%d" % [
		gs.current_chapter,
		gs.dungeons_cleared,
		7 if gs.current_chapter == 1 else 8
	]
	_autosave_current_game()


func _input(event: InputEvent) -> void:
	if current_screen != Screen.TOWN or store_open:
		return

	var pointer_position: Vector2
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		if not mouse_event.pressed or mouse_event.button_index != MOUSE_BUTTON_LEFT:
			return
		pointer_position = mouse_event.position
	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		if not touch_event.pressed:
			return
		pointer_position = touch_event.position
	else:
		return

	var viewport_size := get_viewport_rect().size
	var moon_center := Vector2(viewport_size.x * 0.78125, viewport_size.y * (210.0 / 900.0))
	var moon_hit_area := Rect2(
		moon_center - Vector2(viewport_size.x * 0.04, viewport_size.y * 0.065),
		Vector2(viewport_size.x * 0.08, viewport_size.y * 0.13)
	)
	if moon_hit_area.has_point(pointer_position):
		_show_admin_console()
		get_viewport().set_input_as_handled()


# ---------------- MAIN MENU ----------------

func _show_main_menu(notice: String = "") -> void:
	current_screen = Screen.TITLE
	admin_command_input.visible = false
	title_label.visible = true
	title_rule.visible = true
	lore_label.visible = true
	lore_label.text = "Darkhide lies hidden in the mountains near ancient Athens, sealed away by a curse.\nCaves below hide gates torn open by fallen gods. Claim their vessels; your consciousness endures."
	if not notice.is_empty():
		lore_label.text += "\n\n" + notice
	status_label.text = ""
	status_bar.visible = false
	save_button.visible = false
	save_exit_button.visible = false
	log_panel_container.visible = false
	_clear_log()
	_clear_buttons()
	var continue_button := _add_button("CONTINUE", _continue_game)
	continue_button.disabled = not SaveManager.has_save()
	_add_button("NEW GAME", _show_prologue)
	_add_button("QUIT", _quit_game)


func _quit_game() -> void:
	_autosave_current_game()
	get_tree().quit()


# ---------------- CHARACTER CREATION ----------------

func _show_prologue() -> void:
	prologue_page = 0
	_show_prologue_page()


func _show_prologue_page() -> void:
	current_screen = Screen.PROLOGUE
	admin_command_input.visible = false
	title_label.visible = false
	title_rule.visible = false
	lore_label.visible = false
	status_bar.visible = false
	save_button.visible = false
	save_exit_button.visible = false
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
	admin_command_input.visible = false
	title_label.visible = false
	title_rule.visible = false
	lore_label.visible = false
	status_bar.visible = false
	save_button.visible = false
	save_exit_button.visible = false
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
	boss_scroll_name = ""
	_show_town(true)


# ---------------- TOWN ----------------

func _chapter_wave_dungeon_count() -> int:
	return 6 if GameState.current_chapter == 1 else 7


func _chapter_dungeon_count() -> int:
	return 7 if GameState.current_chapter == 1 else 8


func _current_boss_name() -> String:
	return "Polimichanous" if GameState.current_chapter == 1 else "Pantina"


func _show_town(first_time: bool = false) -> void:
	current_screen = Screen.TOWN
	admin_command_input.visible = false
	store_open = false
	_update_status()
	_clear_log()
	if first_time:
		_log("You return to Darkhide, the city where you were born.")
		_log("A curse hides this city near ancient Athens, cutting it off from the world.")
		_log("Caves beneath the mountains conceal gates torn open by fallen gods.")
		_log("Your mission: stop the King of Monsters from reaching our world.")
	elif GameState.chapter_two_boss_defeated:
		_log("Pantina has fallen. The path beyond Chapter Two remains unknown.")
	elif GameState.current_chapter == 2 and GameState.dungeons_cleared >= 7:
		_log("The seven Organic Mass dungeons are cleared. Pantina waits in the eighth.")
	elif GameState.current_chapter == 1 and GameState.dungeons_cleared >= 6:
		_log("The six dungeons are cleared. Polimichanous waits in the seventh, boss-only dungeon.")
	elif GameState.dungeons_cleared > 0:
		_log("Chapter %d: Dungeon %d of %d is cleared. The next passage has opened." % [
			GameState.current_chapter,
			GameState.dungeons_cleared,
			_chapter_dungeon_count()
		])
	elif GameState.current_chapter == 2:
		_log("With Polimichanous's soul at peace, the world grows quiet—but not for long.")
		_log("His little sister Pantina watches as Organic Mass stirs beyond the gate.")
	else:
		_log("You are back in town.")
	_clear_buttons()

	if not GameState.skills.has("Battle Focus"):
		_add_button("Visit the Guild", _visit_guild)
	elif GameState.current_chapter == 1 and GameState.dungeons_cleared < 6:
		var next_dungeon := GameState.dungeons_cleared + 1
		_add_button("Enter %s (%d/7)" % [Monsters.get_dungeon_name(1, next_dungeon), next_dungeon], _start_dungeon)
	elif GameState.current_chapter == 1 and not GameState.first_boss_defeated:
		_add_button("Enter Polimichanous's Boss Dungeon (7/7)", _start_boss_fight)
	elif GameState.current_chapter == 2 and GameState.dungeons_cleared < 7:
		var next_dungeon := GameState.dungeons_cleared + 1
		_add_button("Enter %s (%d/8)" % [Monsters.get_dungeon_name(2, next_dungeon), next_dungeon], _start_dungeon)
	elif GameState.current_chapter == 2 and not GameState.chapter_two_boss_defeated:
		_add_button("Enter Pantina's Boss Dungeon (8/8)", _start_boss_fight)
	else:
		_add_button("Rest", func(): _show_town(false))

	_add_button("Visit the Store", _visit_store)
	_add_button("Status / Equipment", _show_status_menu)


func _show_admin_console() -> void:
	if current_screen != Screen.TOWN or store_open:
		return
	current_screen = Screen.ADMIN_CONSOLE
	admin_command_input.visible = true
	_update_status()
	_clear_log()
	_log("[b]Town Admin Console[/b]")
	_log("Enter a command, or choose Help to see available commands.")
	_show_admin_console_actions()
	admin_command_input.grab_focus()


func _show_admin_console_actions() -> void:
	_clear_buttons()
	_add_button("Run Command", _run_admin_command_from_button)
	_add_button("Help", _show_admin_help)
	_add_button("Back to Town", func(): _show_town(false))


func _run_admin_command_from_button() -> void:
	_run_admin_command(admin_command_input.text)


func _run_admin_command(command_text: String) -> void:
	if current_screen != Screen.ADMIN_CONSOLE:
		return
	command_text = command_text.strip_edges()
	admin_command_input.clear()
	if command_text.is_empty():
		return

	var parts := command_text.split(" ", false, 1)
	var command := parts[0].to_lower()
	var argument := parts[1].strip_edges() if parts.size() > 1 else ""
	match command:
		"help":
			if argument.is_empty():
				_show_admin_help()
			else:
				_log("Usage: help")
		"heal":
			if not argument.is_empty():
				_log("Usage: heal")
			else:
				GameState.hp = GameState.max_hp
				GameState.mp = GameState.max_mp
				_log("Restored HP and MP to full.")
		"gold":
			if not argument.is_valid_int():
				_log("Usage: gold <amount> (1–1,000,000)")
			else:
				var amount := argument.to_int()
				if amount < 1 or amount > 1000000 or GameState.gold > 1000000000 - amount:
					_log("Gold amount is outside the permitted range.")
				else:
					GameState.add_gold(amount)
					_log("Added %d gold. Current gold: %d." % [amount, GameState.gold])
		"level":
			if not argument.is_valid_int():
				_log("Usage: level <target> (1–100; levels can only increase)")
			else:
				var target_level := argument.to_int()
				if target_level < GameState.level or target_level > 100 or target_level < 1:
					_log("Target level must be at least your current level and no higher than 100.")
				else:
					while GameState.level < target_level:
						GameState.add_xp(GameState.xp_to_next - GameState.xp)
					_log("Player level is now %d." % GameState.level)
		"unlock":
			if not argument.is_empty():
				_log("Usage: unlock")
			elif GameState.dungeons_cleared >= _chapter_wave_dungeon_count():
				_log("The current chapter's boss-only dungeon is already unlocked.")
			else:
				GameState.dungeons_cleared = _chapter_wave_dungeon_count()
				GameState.current_wave = 0
				_log("Unlocked Chapter %d's boss-only dungeon (%d/%d)." % [
					GameState.current_chapter,
					GameState.dungeons_cleared,
					_chapter_dungeon_count()
				])
		_:
			_log("Unknown command: %s. Type help to list commands." % command)

	_update_status()
	_show_admin_console_actions()


func _show_admin_help() -> void:
	_clear_log()
	_log("[b]Admin Commands[/b]")
	_log("help — list available commands")
	_log("heal — restore HP and MP to full")
	_log("gold <amount> — add 1 to 1,000,000 gold")
	_log("level <target> — raise your level (1–100; cannot lower it)")
	_log("unlock — complete this chapter's regular dungeons and open its boss-only dungeon")


func _visit_guild() -> void:
	_clear_log()
	_log("The guildmaster nods. \"Every adventurer needs a first skill.\"")
	_log("You learn [b]Battle Focus[/b] — a self-buff that empowers your attacks for one round.")
	_log("You take your first bounty: enter the caves and stop the monsters crossing into our world.")
	GameState.skills.append("Battle Focus")
	_autosave_current_game()
	_clear_buttons()
	_add_button("Continue", func(): _show_town(false))


const POTION_COST := 20
const FLASK_COST := 15
const PLAYER_HIT_CHANCE := 0.9


func _visit_store() -> void:
	current_screen = Screen.TOWN
	store_open = true
	_clear_log()
	_log("The shopkeeper spreads out their wares.")
	_log("[b]Healing Potion[/b] — restores 20 HP (%d gold)" % POTION_COST)
	_log("[b]Magic Flask[/b] — restores 15 MP (%d gold)" % FLASK_COST)
	_log("[b]Weapons[/b] — permanent upgrades bought with gold; they do not level up.")
	_log("[b]Armor[/b] — buy protective sets and switch owned armor from Status.")
	_update_status()
	_show_store_actions()


func _show_store_actions(category: String = "") -> void:
	_clear_buttons()
	if category.is_empty():
		_add_button("Buy Healing Potion (%dg)" % POTION_COST, _buy_potion)
		_add_button("Buy Magic Flask (%dg)" % FLASK_COST, _buy_flask)
		_add_button("Weapons", func(): _show_store_actions("weapons"))
		_add_button("Armor", func(): _show_store_actions("armor"))
		_add_button("Status / Equipment", _show_status_menu)
		_add_button("Back", func(): _show_town(false))
	elif category == "weapons":
		for weapon in WeaponCatalog.get_for_profession(GameState.profession):
			if GameState.owned_weapons.has(weapon["name"]):
				continue
			_add_button(
				"Buy %s — %d damage (%dg)" % [
					weapon["name"], weapon["damage"], weapon["cost"]
				],
				_buy_weapon.bind(weapon)
			)
		_add_button("Back to Store", _visit_store)
	elif category == "armor":
		for armor in ArmorCatalog.get_all():
			if GameState.owned_armors.has(armor["name"]):
				continue
			_add_button(
				"Buy %s — %d protection (%dg)" % [
					armor["name"], armor["protection"], armor["cost"]
				],
				_buy_armor.bind(armor)
			)
		_add_button("Back to Store", _visit_store)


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


func _buy_weapon(weapon: Dictionary) -> void:
	if GameState.owned_weapons.has(weapon["name"]):
		_log("You already own the %s." % weapon["name"])
	elif GameState.spend_gold(weapon["cost"]):
		GameState.owned_weapons.append(weapon["name"])
		GameState.weapon = weapon["name"]
		GameState.weapon_base_damage = weapon["damage"]
		_log("You buy and equip the %s. Its damage is fixed; weapon power does not level up." % weapon["name"])
	else:
		_log("You don't have enough gold for that weapon.")
	_update_status()
	_show_store_actions("weapons")


func _buy_armor(armor: Dictionary) -> void:
	if GameState.owned_armors.has(armor["name"]):
		_log("You already own the %s." % armor["name"])
	elif GameState.spend_gold(armor["cost"]):
		GameState.owned_armors.append(armor["name"])
		GameState.armor = armor["name"]
		_log("You buy and equip the %s." % armor["name"])
	else:
		_log("You don't have enough gold for that armor.")
	_update_status()
	_show_store_actions("armor")


func _format_list(items: Array) -> String:
	var labels := PackedStringArray()
	for item in items:
		labels.append(str(item))
	return ", ".join(labels) if not labels.is_empty() else "None"


func _show_status_menu() -> void:
	current_screen = Screen.STATUS
	store_open = false
	_update_status()
	_clear_log()
	var armor_data: Dictionary = ArmorCatalog.get_by_name(GameState.armor)
	_log("[b]STATUS & EQUIPMENT[/b]")
	_log("Name: %s the %s  |  Level %d" % [
		GameState.player_name, GameState.profession, GameState.level
	])
	_log("HP %d/%d  |  MP %d/%d  |  XP %d/%d" % [
		GameState.hp, GameState.max_hp, GameState.mp, GameState.max_mp,
		GameState.xp, GameState.xp_to_next
	])
	_log("Strength %d  |  Defence %d  |  Magic %d  |  Crit %d" % [
		GameState.strength, GameState.defence, GameState.magic, GameState.crit
	])
	_log("Weapon: %s (%d damage)" % [
		GameState.weapon, GameState.weapon_base_damage
	])
	_log("Armor: %s (+%d protection)  |  Gold %d" % [
		GameState.armor, armor_data["protection"], GameState.gold
	])
	_log("Owned weapons: %s" % _format_list(GameState.owned_weapons))
	_log("Owned armor: %s" % _format_list(GameState.owned_armors))
	_log("Inventory: %s" % _format_list(GameState.inventory))
	_log("Skills: %s" % _format_list(GameState.skills))
	_clear_buttons()
	_add_button("Change Weapon", _show_weapon_selection)
	_add_button("Change Armor", _show_armor_selection)
	_add_button("Back to Town", func(): _show_town(false))


func _show_weapon_selection() -> void:
	current_screen = Screen.WEAPON_SELECT
	_update_status()
	_clear_log()
	_log("Choose an owned weapon to equip.")
	for weapon_name in GameState.owned_weapons:
		if weapon_name != GameState.weapon:
			var weapon_data: Dictionary = WeaponCatalog.get_by_name(GameState.profession, weapon_name)
			if not weapon_data.is_empty():
				_add_button("Equip %s (%d damage)" % [
					weapon_name, weapon_data["damage"]
				], _equip_weapon.bind(weapon_name))
	_add_button("Back to Status", _show_status_menu)


func _show_armor_selection() -> void:
	current_screen = Screen.ARMOR_SELECT
	_update_status()
	_clear_log()
	_log("Choose owned armor to equip.")
	for armor_name in GameState.owned_armors:
		if armor_name != GameState.armor:
			var owned_armor_data: Dictionary = ArmorCatalog.get_by_name(armor_name)
			_add_button("Equip %s (+%d protection)" % [
				armor_name, owned_armor_data["protection"]
			], _equip_armor.bind(armor_name))
	_add_button("Back to Status", _show_status_menu)


func _equip_weapon(weapon_name: String) -> void:
	if not GameState.owned_weapons.has(weapon_name):
		return
	var weapon_data: Dictionary = WeaponCatalog.get_by_name(GameState.profession, weapon_name)
	if weapon_data.is_empty():
		return
	GameState.weapon = weapon_name
	GameState.weapon_base_damage = weapon_data["damage"]
	_show_status_menu()


func _equip_armor(armor_name: String) -> void:
	if not GameState.owned_armors.has(armor_name):
		return
	GameState.armor = armor_name
	_show_status_menu()


# ---------------- DUNGEONS / COMBAT ----------------

func _start_dungeon() -> void:
	if GameState.dungeons_cleared >= _chapter_wave_dungeon_count():
		return
	GameState.current_wave = 0
	_next_wave()


func _next_wave() -> void:
	GameState.current_wave += 1
	if GameState.current_wave > GameState.total_waves:
		_dungeon_cleared()
		return

	var dungeon_number := GameState.dungeons_cleared + 1
	var wave_monsters: Array = Monsters.get_dungeon_wave(
		GameState.current_chapter, dungeon_number, GameState.current_wave
	)
	enemies.clear()
	for m_name in wave_monsters:
		var data: Dictionary = Monsters.get_monster(m_name)
		enemies.append(_create_enemy(data))

	battle_focus_active = false
	in_boss_fight = false
	_show_combat_intro()


func _show_combat_intro() -> void:
	current_screen = Screen.COMBAT
	_update_status()
	_clear_log()
	var dungeon_number := GameState.dungeons_cleared + 1
	_log("[b]%s — Wave %d/%d[/b]" % [
		Monsters.get_dungeon_name(GameState.current_chapter, dungeon_number),
		GameState.current_wave,
		GameState.total_waves
	])
	if GameState.current_wave == 1:
		if GameState.current_chapter == 1 and dungeon_number == 1:
			_log("You descend into a portal-cave torn open by godly conflict.")
		elif GameState.current_chapter == 2 and dungeon_number == 1:
			_log("The Organic Mass has spread through the caves beyond the first fallen god's gate.")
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
	if randf() >= PLAYER_HIT_CHANCE:
		_log("Your attack misses the %s!" % target["name"])
		_enemy_turn()
		return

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
		if e["hp"] <= 0:
			continue
		if randf() >= float(e["hit_chance"]):
			_log("The %s misses you!" % e["name"])
			continue
		var damage: int = randi_range(e["min_damage"], e["max_damage"])
		var armor_data: Dictionary = ArmorCatalog.get_by_name(GameState.armor)
		var protection: int = int(floor(float(GameState.defence) / 3.0)) + int(armor_data["protection"])
		damage = max(1, damage - protection)
		GameState.hp -= damage
		_log("The %s hits you for %d damage." % [e["name"], damage])

	if GameState.hp <= 0:
		GameState.hp = 0
		_game_over()
		return

	_update_status()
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
	_log("[b]You have cleared %s![/b]" % Monsters.get_dungeon_name(GameState.current_chapter, dungeon_number))
	if GameState.dungeons_cleared < _chapter_wave_dungeon_count():
		_log("Dungeon %d of %d is complete. The next passage has opened." % [
			GameState.dungeons_cleared,
			_chapter_dungeon_count()
		])
	elif GameState.current_chapter == 1:
		_log("All six wave dungeons are cleared. Polimichanous waits in the boss-only seventh dungeon.")
	else:
		_log("All seven wave dungeons are cleared. Pantina waits in the boss-only eighth dungeon.")
	_update_status()
	_clear_buttons()
	_add_button("Return to Town", func(): _show_town(false))


# ---------------- BOSS FIGHT ----------------

func _start_boss_fight() -> void:
	if GameState.dungeons_cleared < _chapter_wave_dungeon_count():
		return
	if (GameState.current_chapter == 1 and GameState.first_boss_defeated) or \
		(GameState.current_chapter == 2 and GameState.chapter_two_boss_defeated):
		return
	var boss_name := _current_boss_name()
	var data: Dictionary = Monsters.get_boss(boss_name)
	enemies.clear()
	enemies.append(_create_enemy(data))
	battle_focus_active = false
	in_boss_fight = true
	_show_boss_intro()


func _create_enemy(data: Dictionary) -> Dictionary:
	return {
		"name": data["name"],
		"hp": data["hp"],
		"max_hp": data["hp"],
		"damage": data["damage"],
		"min_damage": data["min_damage"],
		"max_damage": data["max_damage"],
		"hit_chance": data["hit_chance"],
		"xp": data["xp"],
		"gold": data["gold"]
	}


func _show_boss_intro() -> void:
	current_screen = Screen.COMBAT
	_update_status()
	_clear_log()
	var boss: Dictionary = enemies[0]
	_log("[b]BOSS: %s[/b]" % boss["name"])
	if GameState.current_chapter == 1:
		_log("Polimichanous, the Bone Warden, guards the gate at the heart of the dungeon.")
		_log("Defeating the boss will reveal the first godly vessel in a Soul Box.")
	else:
		_log("Pantina, the all-seeing god, awaits in the final dungeon.")
		_log("Her huge eye, arms, legs, and supernova-topped staff mark her presence.")
		_log("Defeating the boss will reveal her vessel in a Soul Box.")
	_show_combat_actions()


func _boss_defeated() -> void:
	var defeated_boss_name: String = enemies[0]["name"]
	if defeated_boss_name == "Unnamed Goddess":
		defeated_boss_name = "Pantina"
		enemies[0]["name"] = defeated_boss_name
	if GameState.current_chapter == 1:
		GameState.first_boss_defeated = true
		GameState.chapter_one_dungeons_cleared = 7
		GameState.current_chapter = 2
		GameState.dungeons_cleared = 0
	else:
		GameState.chapter_two_boss_defeated = true
		GameState.dungeons_cleared = 8
	in_boss_fight = false
	current_screen = Screen.RESULTS
	boss_scroll_name = defeated_boss_name
	_clear_log()
	if defeated_boss_name == "Polimichanous":
		_log("[b]The %s collapses into dust![/b]" % defeated_boss_name)
	else:
		_log("[b]%s is defeated![/b]" % defeated_boss_name)
	_log("A Soul Box materializes where it fell. As you open it, a surge of divine power floods through you...")

	var skill_count_before_upgrade := GameState.skills.size()
	GameState.apply_vessel_upgrade(defeated_boss_name)

	_log("You have inherited the vessel of [b]%s[/b]. Strength and Crit surge within you." % defeated_boss_name)
	_log("Your body changes, but your consciousness remains your own.")
	if GameState.skills.size() > skill_count_before_upgrade:
		_log("You have learned a new skill: [b]%s[/b]!" % GameState.skills[-1])
	_autosave_current_game()
	_update_status()
	_show_boss_scroll_prompt()


func _show_boss_scroll_prompt() -> void:
	_clear_buttons()
	_log("A weathered scroll rests within the Soul Box.")
	_add_button("Read %s's Lore Scroll" % boss_scroll_name, _read_boss_scroll)
	_add_button("Return to Town", _return_from_boss_scroll)


func _read_boss_scroll() -> void:
	var lore: String = Monsters.get_boss_lore(boss_scroll_name)
	log_label.add_theme_color_override("default_color", Color(0.16, 0.13, 0.10))
	var scroll_style := StyleBoxFlat.new()
	scroll_style.bg_color = Color(0.79, 0.70, 0.51)
	scroll_style.border_color = Color(0.48, 0.34, 0.18)
	scroll_style.set_border_width_all(2)
	scroll_style.set_corner_radius_all(10)
	scroll_style.set_content_margin_all(24)
	log_panel_container.add_theme_stylebox_override("panel", scroll_style)
	log_label.custom_minimum_size.y = 320
	_clear_log()
	_log("[center][color=#493616]━━━━━━━━━━━━━━━━━━━━━━━━━━━━[/color]")
	_log("[center][color=#493616][b]ANCIENT SCROLL[/b][/color]")
	_log("[center][color=#493616]THE FALLEN GOD: %s[/color][/center]" % boss_scroll_name)
	_log("")
	if lore.is_empty():
		_log("[center][i]The scroll awaits its words. Send this boss's lore to have it written here.[/i][/center]")
	else:
		_log(lore)
	_clear_buttons()
	_add_button("Return to Town", _return_from_boss_scroll)


func _return_from_boss_scroll() -> void:
	boss_scroll_name = ""
	log_panel_container.remove_theme_stylebox_override("panel")
	log_label.remove_theme_color_override("default_color")
	log_label.custom_minimum_size.y = 240
	_show_town(false)


func _game_over() -> void:
	current_screen = Screen.GAME_OVER
	_update_status()
	save_button.visible = false
	save_exit_button.visible = false
	_clear_log()
	_log("[b]You have fallen...[/b]")
	_log("Darkness takes you.")
	_clear_buttons()
	_add_button("Restart", _show_char_create)


func _save_current_game() -> void:
	if SaveManager.save_game(_get_save_data()):
		_log("[color=#d9b86a]Game saved.[/color]")
	else:
		_log("[color=#ff7777]Save failed: %s[/color]" % SaveManager.last_error)


func _save_exit_to_title() -> void:
	if not SaveManager.save_game(_get_save_data()):
		_log("[color=#ff7777]Save failed; staying in the game: %s[/color]" % SaveManager.last_error)
		return
	_show_main_menu("Game saved. You can continue from the title screen.")


func _autosave_current_game() -> void:
	if not [Screen.TOWN, Screen.COMBAT, Screen.RESULTS, Screen.STATUS,
		Screen.WEAPON_SELECT, Screen.ARMOR_SELECT, Screen.ADMIN_CONSOLE].has(current_screen):
		return
	SaveManager.save_game(_get_save_data())


func _get_save_data() -> Dictionary:
	return {
		"game_state": GameState.to_save_data(),
		"main_state": {
			"screen": Screen.TOWN if current_screen == Screen.ADMIN_CONSOLE else current_screen,
			"enemies": enemies.duplicate(true),
			"battle_focus_active": battle_focus_active,
			"in_boss_fight": in_boss_fight,
			"store_open": store_open,
			"boss_scroll_name": boss_scroll_name
		}
	}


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
	boss_scroll_name = saved_main.get("boss_scroll_name", "")
	_migrate_saved_enemies()
	title_label.visible = false
	title_rule.visible = false
	lore_label.visible = false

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
		Screen.STATUS:
			_show_status_menu()
		Screen.WEAPON_SELECT:
			_show_weapon_selection()
		Screen.ARMOR_SELECT:
			_show_armor_selection()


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
	if typeof(screen) != TYPE_INT or not [Screen.TOWN, Screen.COMBAT, Screen.RESULTS,
		Screen.STATUS, Screen.WEAPON_SELECT, Screen.ARMOR_SELECT].has(screen):
		return false
	if typeof(saved_enemies) != TYPE_ARRAY:
		return false
	if typeof(focus) != TYPE_BOOL or typeof(boss) != TYPE_BOOL or typeof(saved_store_open) != TYPE_BOOL:
		return false
	if data.has("boss_scroll_name") and typeof(data["boss_scroll_name"]) != TYPE_STRING:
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
		for key in ["min_damage", "max_damage"]:
			if enemy.has(key) and typeof(enemy[key]) != TYPE_INT:
				return false
		if enemy.has("hit_chance") and typeof(enemy["hit_chance"]) not in [TYPE_INT, TYPE_FLOAT]:
			return false
		if enemy.has("min_damage") != enemy.has("max_damage"):
			return false
		if enemy.has("hit_chance") != enemy.has("min_damage"):
			return false
		if enemy.has("min_damage") and enemy["min_damage"] > enemy["max_damage"]:
			return false
		if enemy.has("hit_chance") and (enemy["hit_chance"] < 0.0 or enemy["hit_chance"] > 1.0):
			return false
		if enemy["max_hp"] < 1 or enemy["hp"] < 0 or enemy["hp"] > enemy["max_hp"]:
			return false
	return true


func _migrate_saved_enemies() -> void:
	for index in range(enemies.size()):
		var enemy: Dictionary = enemies[index]
		if enemy.has("min_damage") and enemy.has("max_damage") and enemy.has("hit_chance"):
			continue
		var stats: Dictionary
		if in_boss_fight:
			stats = Monsters.get_boss(enemy["name"])
		else:
			stats = Monsters.get_monster(enemy["name"])
		enemy["min_damage"] = stats["min_damage"]
		enemy["max_damage"] = stats["max_damage"]
		enemy["hit_chance"] = stats["hit_chance"]
		enemies[index] = enemy


func _show_saved_results() -> void:
	current_screen = Screen.RESULTS
	_update_status()
	_clear_log()
	if not boss_scroll_name.is_empty():
		_log("[b]The %s has fallen![/b]" % boss_scroll_name)
		_log("You inherited its vessel and power.")
	else:
		_log("[b]You have cleared %d of %d Chapter %d dungeons.[/b]" % [
			GameState.dungeons_cleared,
			_chapter_dungeon_count(),
			GameState.current_chapter
		])
		_log("The final dungeon contains the chapter boss and has no waves.")
	_clear_buttons()
	if not boss_scroll_name.is_empty():
		_show_boss_scroll_prompt()
	else:
		_add_button("Return to Town", func(): _show_town(false))
