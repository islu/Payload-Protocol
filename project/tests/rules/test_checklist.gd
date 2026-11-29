extends RuleTest
## The warp checklist of the station (SPEC Section 20.2).


func test_checklist_values() -> void:
	# The first step is RIGHT: the glass at the right wall breaks in the jolt.
	run.hazard = PackedStringArray([Defs.DIR_RIGHT, Defs.DIR_UP])
	run.fork_options = PackedStringArray()
	put("glass", 5, 0)
	put("glass", 2, 4)
	on_dock("box")
	on_dock("bar")
	var v := RunView.view(run)
	eq(
		v["checklist"],
		{
			"fee": v["mass"]["fee"],
			"dock": 2,
			"kit_sale": 0,
			"breach": 0,
			"breach_fee": 0,
			"jolts": 1,
			"incident": ""
		},
		"the checklist has the fee, the dock, the jolt warnings, and no incident (SPEC Section 20.2)"
	)


func test_checklist_fee() -> void:
	run.mass_limit = 1
	put("bar", 0, 0)
	var v := RunView.view(run)
	check(
		v["checklist"]["fee"] > 0,
		"the checklist shows the fuel fee over the mass limit (SPEC Section 20.2)"
	)
	eq(
		v["checklist"]["fee"],
		run.fuel_fee(),
		"the fee is the fuel fee of the warp (SPEC Section 25)"
	)


func test_checklist_incident() -> void:
	run.incident = {"kind": Defs.INCIDENT_METEOR, "x": 2}
	eq(
		RunView.view(run)["checklist"]["incident"],
		Defs.INCIDENT_METEOR,
		"the checklist names the incident of the jump (SPEC Sections 20.2 and 29.3)"
	)


func test_checklist_dock_kit_sale() -> void:
	eq(
		RunView.view(run)["checklist"]["kit_sale"],
		0,
		"with no kit on the dock, no sale (SPEC Section 20.2)"
	)
	var kit := on_dock("cooler")
	on_dock("box")
	eq(
		RunView.view(run)["checklist"]["kit_sale"],
		run.sell_price(kit.def),
		"the checklist shows the sale of the kit on the dock at the warp (SPEC Sections 9 and 20.2)"
	)


func test_payments_of_all_legs() -> void:
	var payments := []
	for leg: Dictionary in run.cat.legs:
		payments.append(int(leg["payment"]))
	run.leg = 2
	eq(
		RunView.view(run)["payments"],
		[payments[0], run.payment(), payments[2]],
		"the view has the payment of each leg, with this leg now (SPEC Section 20.2)"
	)


func test_checklist_breach() -> void:
	accept(["k_boxes"])
	var c: Dictionary = RunView.view(run)["checklist"]
	eq(
		c["breach"],
		2,
		"the checklist counts the freight that the warp breaches (SPEC Section 20.2)"
	)
	eq(
		c["breach_fee"],
		2 * run.cat.price("breach_fee"),
		"the checklist shows the breach fees (SPEC Section 20.2)"
	)
	eq(run.place_cargo(run.dock[0], Vector2i(0, 5), 0), "", "place a box")
	eq(RunView.view(run)["checklist"]["breach"], 1, "freight in the hold is not breached")
