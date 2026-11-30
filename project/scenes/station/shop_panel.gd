class_name ShopPanel
extends VBoxContainer
## The shop of the station: the kit offers, Reroll, and the services (SPEC Sections 17 and 20.2).

const BUY_TEXT := "Buy · {price} cr"
const SOLD_TEXT := "Sold"
const REROLL_TEXT := "Reroll ({price} cr)"
const KIT_POOL_TEXT := "A reroll can offer"
const SERVICES_TEXT := "Services"
const PRICE_TEXT := "{price} cr"
const CLAMP_SERVICE_TEXT := "Clamps {now}/{max} → {after}/{max}"
const BAY_SERVICE_TEXT := "Stasis bay {now} → {after}"
const BAY_SIZE_TEXT := "{columns}×{rows}"
const BAY_NONE_TEXT := "none"
const BAY_MAX_TEXT := "Stasis bay {now} (maximum)"
const HULL_SERVICE_TEXT := "Mass limit {now} → {after}"
## The cell of a kit image in the shop (SPEC Section 20.2).
const OFFER_CELL := 56.0

var screen: StationScreen
## What the panel shows: the kit offers and Reroll, or the services. The right
## column has one panel of each (SPEC Section 20.2).
var show_services := false
## The parts of each kit offer card, for the checks: {buy: Button, text: String}.
var offer_cards: Array = []
## The text of each service row, by service: clamp, hold, hull.
var service_texts: Dictionary = {}


func _init() -> void:
	add_theme_constant_override("separation", 8)


func refresh() -> void:
	var run: Dictionary = screen.run_data
	Ui.clear(self)
	var s: Dictionary = run["shop"]
	offer_cards.clear()
	if show_services:
		_build_services(s)
		return
	for o: Dictionary in s["offers"]:
		_offer_card(o)
	# The tutorial has fixed kit offers: no Reroll (SPEC Section 23.4).
	if not screen.view_data.get("tutorial", {}).is_empty():
		return
	var reroll := _price_button(
		self,
		tr(REROLL_TEXT).format({"price": s["reroll_price"]}),
		s["reroll_afford"],
		func() -> void: screen.act(GameState.reroll(), "coin")
	)
	# The tooltip shows the kit pool of the leg (SPEC Section 17.1).
	var pool := PackedStringArray()
	for n: String in s["kit_pool"]:
		pool.append(tr(n))
	screen.tip_on(
		reroll,
		func() -> void:
			screen.show_text_tip(tr(KIT_POOL_TEXT), PackedStringArray([", ".join(pool)]))
	)


func _build_services(s: Dictionary) -> void:
	# Each service shows the value now and after the purchase (SPEC Section 20.2).
	Ui.label(self, SERVICES_TEXT, TextSize.HEADING, Palette.ACCENT)
	var box := Ui.panel(self)
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 6)
	box.add_child(list)
	service_texts.clear()
	var clamp_text := tr(CLAMP_SERVICE_TEXT).format(
		{"now": s["clamps"], "after": s["clamps_after"], "max": s["clamp_max"]}
	)
	var clamp_row := _service_row(list, "clamp", clamp_text)
	_price_button(
		clamp_row,
		tr(PRICE_TEXT).format({"price": s["clamp_price"]}),
		s["clamp_afford"],
		func() -> void: screen.act(GameState.buy_clamp(), "coin"),
		s["can_buy_clamp"]
	)
	# The stasis bay: none → 2×2 → 2×3 (SPEC Sections 17.2 and 31).
	var bay: Dictionary = s["bay"]
	if bay["after"].is_empty():
		_service_row(list, "bay", tr(BAY_MAX_TEXT).format({"now": _bay_size(bay["now"])}))
	else:
		var bay_text := tr(BAY_SERVICE_TEXT).format(
			{"now": _bay_size(bay["now"]), "after": _bay_size(bay["after"])}
		)
		_price_button(
			_service_row(list, "bay", bay_text),
			tr(PRICE_TEXT).format({"price": bay["price"]}),
			bay["afford"],
			func() -> void: screen.act(GameState.buy_shock_bay(), "coin")
		)
	var hull_text := tr(HULL_SERVICE_TEXT).format(
		{"now": s["mass_limit"], "after": s["mass_limit_after"]}
	)
	var hull_row := _service_row(list, "hull", hull_text)
	_price_button(
		hull_row,
		tr(PRICE_TEXT).format({"price": s["reinforce_price"]}),
		s["reinforce_afford"],
		func() -> void: screen.act(GameState.reinforce_hull(), "coin")
	)


func _bay_size(size: Dictionary) -> String:
	return tr(BAY_NONE_TEXT) if size.is_empty() else tr(BAY_SIZE_TEXT).format(size)


## A kit offer: its image, the icons of its traits, how it helps, and Buy. Its tooltip
## shows the rules of the traits: the mouse on the card or the focus on Buy shows it
## (SPEC Sections 20.2 and 20.10).
func _offer_card(o: Dictionary) -> void:
	var card := Ui.panel(self)
	screen.tip_on(card, screen.show_tip.bind(o), true)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	card.add_child(row)
	var chip := CargoChip.new().setup(o, OFFER_CELL)
	chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.mouse_filter = Control.MOUSE_FILTER_PASS
	row.add_child(chip)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 2)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(info)
	var text := PackedStringArray()
	# The Buy button is on the row of the name, so that the card is short (SPEC Section 4.2).
	var head := HBoxContainer.new()
	info.add_child(head)
	var title := Ui.label(head, "", TextSize.BODY)
	title.text = tr(o["name"])
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.clip_text = true
	text.append(title.text)
	var icons := HBoxContainer.new()
	icons.add_theme_constant_override("separation", 6)
	info.add_child(icons)
	for t: String in o["traits"]:
		icons.add_child(trait_icon(t))
	if not o["helps"].is_empty():
		var helps := Ui.label(info, "", TextSize.SMALL, Palette.GOOD)
		helps.text = GameText.format(o["helps"])
		text.append(helps.text)
	var buy: Button
	if o["bought"]:
		buy = screen.add_button(head, tr(SOLD_TEXT), func() -> void: pass, false)
	else:
		var index: int = o["index"]
		buy = _price_button(
			head,
			tr(BUY_TEXT).format({"price": o["price"]}),
			o["afford"],
			func() -> void: screen.act(GameState.buy_kit(index), "coin")
		)
	screen.tip_on(buy, screen.show_tip.bind(o))
	offer_cards.append({"card": card, "buy": buy, "text": "\n".join(text)})


## A button with a price. A price that is more than the credits shows in red (SPEC Section 20.2).
func _price_button(
	parent: Control, text: String, afford: bool, action: Callable, enabled := true
) -> Button:
	var b := screen.add_button(parent, text, action, enabled)
	if not afford:
		b.add_theme_color_override("font_color", Palette.BAD)
		b.add_theme_color_override("font_hover_color", Palette.BAD)
	return b


## A row of a service with its text. It returns the row, for a price button.
func _service_row(parent: Control, key: String, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)
	var l := Ui.label(row, "", TextSize.BODY)
	l.text = text
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	service_texts[key] = text
	return row


## A small square with the icon of a trait.
static func trait_icon(trait_id: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(18, 18)
	c.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	var color: Color = Palette.trait_color(trait_id)
	c.draw.connect(func() -> void: CargoDraw.draw_icon(c, trait_id, Vector2(9, 9), 16.0, color))
	return c
