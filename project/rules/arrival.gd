class_name Arrival
## The arrival and the cold chain (SPEC Sections 12.1 and 16).
##
## The report for the UI: {spoiled: [id], sold, total, contracts: [{client_name,
## pieces: [{id, def_id, name, state, shape, weight_value}], groups: [{def_id, name,
## state, count, ids, shape, weight_value}], pay, bonus, has_bonus, bonus_met,
## bonus_miss, breach, insurance}], ledger: {deliveries, bonuses, insurance, breaches,
## sold, scrap_cleared, salvage, fuel_fee, net}, credits_before, credits_after}
## (SPEC Section 20.4).


## Does the arrival: spoil, delivery, bonus, breach, and the report (SPEC Section 16).
static func arrive(run: Run) -> void:
	var report := {
		"spoiled": [], "sold": run.last_warp.get("sold_credits", 0), "total": 0, "contracts": []
	}
	for c in spoil_check(run):
		run.stats["scrapped"] += 1
		c.kind = Defs.KIND_SCRAP
		c.spoiled = true
		report["spoiled"].append(c.id)
	var leaving: Array[int] = []
	var carried: Array[int] = []
	for k in run.contracts:
		if not k.accepted:
			continue
		if k.jumps_left > 1:
			# A long contract: its freight stays until its last jump (SPEC Section 30.2).
			k.jumps_left -= 1
			carried.append(k.id)
			continue
		# The contract is settled: a long contract leaves the board too (SPEC Section 30.2).
		k.jumps_left = 0
		var res := {
			"client_name": k.template.client_name,
			"pieces": [],
			"pay": 0,
			"bonus": 0,
			"has_bonus": k.template.has_bonus(),
			"bonus_met": false,
			"bonus_miss": "",
			"breach": 0,
			"insurance": 0,
			"penalty": 0,
		}
		var delivered: Array[Cargo] = []
		for i in k.cargo.size():
			var id := k.cargo[i]
			var state := ""
			var c: Cargo = run.cargo.get(id)
			if id in k.breached:
				state = Defs.PIECE_BREACHED
				res["breach"] += run.cat.price("breach_fee")
			elif c == null:
				state = Defs.PIECE_LOST
				res["insurance"] += _insurance(run, k)
			elif c.spoiled:
				state = Defs.PIECE_SPOILED
				res["insurance"] += _insurance(run, k)
			elif c.kind == Defs.KIND_SCRAP:
				state = Defs.PIECE_SCRAP
				res["insurance"] += _insurance(run, k)
			else:
				state = Defs.PIECE_DELIVERED
				res["pay"] += k.template.pay
				delivered.append(c)
			var def: CargoDef = run.cat.cargo[k.template.freight[i]]
			(
				res["pieces"]
				. append(
					{
						"id": id,
						"def_id": def.id,
						"name": def.name,
						"state": state,
						"shape": Shapes.to_view(def.shape),
						"weight_value": run.cat.weight_value(def.weight),
					}
				)
			)
		# A VIP contract pays its penalty when a piece is not delivered (SPEC Section 30.1).
		if delivered.size() != k.cargo.size():
			res["penalty"] = k.template.penalty
		if k.template.has_bonus():
			res["bonus_miss"] = bonus_miss(run, k, delivered)
			res["bonus_met"] = res["bonus_miss"] == ""
			if res["bonus_met"]:
				res["bonus"] = k.template.bonus["pay"]
		for c in delivered:
			leaving.append(c.id)
		run.stats["delivered"] += delivered.size()
		report["total"] += (
			res["pay"] + res["bonus"] + res["insurance"] - res["breach"] - res["penalty"]
		)
		res["groups"] = groups(res["pieces"])
		report["contracts"].append(res)
	for id in leaving:
		run.remove_cargo(id)
	for c: Cargo in run.cargo.values():
		if not c.contract in carried:
			c.contract = 0
		c.spoiled = false
	run.credits += report["total"]
	_ledger(run, report)
	run.last_arrival = report
	# The history of the jumps (SPEC Sections 19.2 and 20.5).
	var entry := {"leg": run.leg, "jump": run.jump, "net": report["ledger"]["net"]}
	for key: String in run.stats:
		entry[key] = run.stats[key] - run.stats_at_warp.get(key, 0)
	run.history.append(entry)
	run.phase = Defs.PHASE_ARRIVAL
	run.say(_line_event(run, report))


## Returns each Perishable cargo that is not next to a Cooler (SPEC Section 12.1).
static func spoil_check(run: Run) -> Array[Cargo]:
	var out: Array[Cargo] = []
	for c in run.ship_cargo():
		if (
			c.has(Defs.TRAIT_PERISHABLE)
			and not cooled(run, c, run.bay_cargo() if c.in_bay else run.hold_cargo())
		):
			out.append(c)
	return out


## Returns the insurance of a lost piece: the percent of the Insurance mod of its pay,
## rounded down (SPEC Section 27.2).
static func _insurance(run: Run, k: Contract) -> int:
	if not run.has_mod(Defs.MOD_INSURANCE):
		return 0
	return k.template.pay * run.cat.mod_value(Defs.MOD_INSURANCE, "percent") / 100


## Reports whether a Cooler of the hold keeps a cargo fresh (SPEC Section 12.1).
static func cooled(run: Run, c: Cargo, hold: Array[Cargo]) -> bool:
	for o in hold:
		if cools(run, o, c):
			return true
	return false


## Reports whether a Cooler keeps a Perishable cargo fresh: next to it, or within
## the range of the Cryo Line mod (SPEC Sections 12.1 and 27.2).
static func cools(run: Run, cooler: Cargo, c: Cargo) -> bool:
	if not cooler.has(Defs.TRAIT_COOLER) or not c.has(Defs.TRAIT_PERISHABLE):
		return false
	if run.has_mod(Defs.MOD_CRYO_LINE):
		return Cargo.within(cooler, c, run.cat.mod_value(Defs.MOD_CRYO_LINE, "range"))
	return Cargo.next_to(cooler, c)


## Returns why the bonus of a contract with a bonus does not pay at the arrival: a
## Defs.MISS_* constant, or "" when it pays. delivered has the pieces that are
## delivered (SPEC Sections 15.3 and 20.4).
static func bonus_miss(run: Run, k: Contract, delivered: Array[Cargo]) -> String:
	var b := k.template.bonus
	# Each piece must be delivered: one piece that is scrap, spoiled, lost, or
	# breached cancels the bonus.
	if delivered.size() != k.cargo.size() or not k.breached.is_empty():
		return Defs.MISS_NOT_DELIVERED
	match b["type"]:
		Defs.BONUS_ZONE:
			for d in delivered:
				for cell in d.cells():
					if not k.template.in_zone(cell, run.columns, run.rows):
						return Defs.MISS_ZONE
		Defs.BONUS_NOT_NEXT_TO:
			for d in delivered:
				for o in run.ship_cargo():
					if o.has(b["trait"]) and Cargo.next_to(d, o):
						return Defs.MISS_NEXT_TO
	return ""


## Selects the line event of an arrival (SPEC Section 22).
static func _line_event(run: Run, report: Dictionary) -> String:
	var explosions := 0
	var leaks := 0
	var breaks := 0
	# The reactions of the incident count too (SPEC Section 29.2).
	var groups: Array = run.last_warp.get("steps", []).duplicate()
	groups.append(run.last_warp.get("incident", {}))
	for s: Dictionary in groups:
		for r: Dictionary in s.get("reactions", []):
			match r["kind"]:
				Defs.REACT_EXPLOSION:
					explosions += 1
				Defs.REACT_LEAK:
					leaks += 1
				Defs.REACT_BREAK, Defs.REACT_SHORT, Defs.REACT_BLAST:
					breaks += 1
	var pieces := 0
	for c: Dictionary in report["contracts"]:
		pieces += c["pieces"].size()
	if explosions >= 2:
		return Defs.LINE_CHAIN
	if explosions == 1:
		return Defs.LINE_EXPLOSION
	if leaks > 0:
		return Defs.LINE_LEAK
	if not report["spoiled"].is_empty():
		return Defs.LINE_SPOIL
	if breaks > 0:
		return Defs.LINE_BREAK
	if pieces == 0:
		return Defs.LINE_EMPTY
	return Defs.LINE_ALL_INTACT


## Returns the pieces in groups of the same freight and the same state, in the order
## of the pieces: [{def_id, name, state, count, ids}] (SPEC Section 20.4).
static func groups(pieces: Array) -> Array:
	var out := []
	for p: Dictionary in pieces:
		var found := false
		for g: Dictionary in out:
			if g["def_id"] == p["def_id"] and g["state"] == p["state"]:
				g["ids"].append(p["id"])
				g["count"] += 1
				found = true
				break
		if not found:
			(
				out
				. append(
					{
						"def_id": p["def_id"],
						"name": p["name"],
						"shape": p.get("shape", []),
						"weight_value": p.get("weight_value", 0),
						"state": p["state"],
						"count": 1,
						"ids": [p["id"]],
					}
				)
			)
	return out


## Adds the ledger and the credits before and after to the report (SPEC Section 20.4).
static func _ledger(run: Run, report: Dictionary) -> void:
	var ledger := {"deliveries": 0, "bonuses": 0, "insurance": 0, "breaches": 0, "penalties": 0}
	for res: Dictionary in report["contracts"]:
		ledger["deliveries"] += res["pay"]
		ledger["bonuses"] += res["bonus"]
		ledger["insurance"] += res["insurance"]
		ledger["breaches"] += res["breach"]
		ledger["penalties"] += res["penalty"]
	ledger["sold"] = report["sold"]
	ledger["scrap_cleared"] = run.last_warp.get("scrap_cleared", 0)
	ledger["salvage"] = run.last_warp.get("salvage", 0)
	ledger["fuel_fee"] = run.last_warp.get("fuel_fee", 0)
	report["credits_before"] = run.last_warp.get("credits", run.credits)
	report["credits_after"] = run.credits
	ledger["net"] = report["credits_after"] - report["credits_before"]
	report["ledger"] = ledger
