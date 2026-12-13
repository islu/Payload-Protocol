# Payload Protocol Spec: The Run

This file is part of the [game specification](../spec.md). The section numbers are the same in all spec files.

## 14. The Run

- A run starts with these values (`rules.json`):
  - Credits: 40.
  - Clamps: 1.
  - The hold: 6 columns and 6 rows, empty.
  - Stasis bay: none (Section 31).
  - Kit: none.
- A new run gets a random seed. The run end screen shows the seed (Section 19.2).
- The first station of the run has contracts and the shop, as each station has.

## 15. Contracts

### 15.1 The Contract Board

- At each station, the contract board offers 4 contracts. Together they have more mass than the ship can carry, so the player cannot take all of them with no fuel fee (Section 25).
- The player can accept 0 to 4 contracts. When the player accepts a contract, its freight goes to the dock.
- The player can cancel an accepted contract before the warp. Then its freight leaves the hold and the dock, with no fee.
- The seed and the leg select the contracts from the templates in `project/data/contracts/`.
- The contracts of a later leg have more freight, more traits, and more pay.

### 15.2 Contract Contents

Each contract has:

- A client name.
- A list of freight. Each piece is a cargo definition.
- The **pay** for each intact piece at the arrival.
- A **bonus** (optional): one condition and a bonus pay. The bonus pays when the condition is true at the arrival.

### 15.3 Bonus Conditions

| Condition | True when |
| --- | --- |
| `all_intact` | Each piece of the contract is delivered. |
| `zone` | Each delivered piece of the contract has all its cells in the zone of the contract: a set of columns or a set of rows. |
| `not_next_to` | No delivered piece of the contract is next to a cargo with the trait of the contract. |
| `slide` | Each delivered piece of the contract slid the number of cells of the contract or more. The count adds the distances of all shift steps of the warp (Section 10.1). |
| `space` | Each delivered piece of the contract has the number of open cells of the contract or more (Section 4.4). |
| `together` | The delivered pieces of the contract make one group: each piece is next to another piece of the group. |

- A bonus pays only when each piece of the contract is delivered. One piece that is scrap, spoiled, lost, or breached cancels the bonus.
- The contract card shows its condition. The station shows the zone of a `zone` bonus on the hold during a drag of its freight.
- The conditions `slide`, `space`, and `together` are **placement goals**. A placement goal pays for a position that is not the safest. A full row that does not slide cannot make it true.
- A placement goal checks the hold after the last shift step, before the delivery (Section 16).
- Each freight of a contract with a placement goal shows the icon of its goal in the hold.
- The station does not show if a placement goal will be true. The player reads the steps and finds the result. The arrival report shows each bonus that paid and each bonus that did not pay (Section 20.4).
- The contracts of a later leg have more placement goals (Section 15.1).

### 15.4 Breach

- When the player warps with freight of an accepted contract on the dock, each piece on the dock pays the **breach fee** (5 credits) at the arrival.
- That freight stays at the station. The player does not see it again.
- The bonus of that contract cannot pay.

## 16. Arrival

The arrival has these steps, in this order:

1. **Spoil:** each Perishable cargo that no Cooler keeps fresh becomes scrap (Section 12.1).
2. **Delivery:** each intact freight leaves the hold. Its contract pays its pay. The freight of a long contract stays until its last jump (Section 30.2).
3. **Bonus:** each contract with a true condition pays its bonus.
4. **Breach:** each breach fee is paid (Section 15.4).
5. **Penalty:** each VIP contract with a piece that is not delivered pays its penalty (Section 30.1).
6. **Report:** the arrival report shows the result (Section 20.4).

- Scrap stays in the hold. Kit stays in the hold.
- The Insurance mod pays for lost freight at the arrival (Section 27.2).

## 17. The Shop

### 17.1 Kit Offers

- At each station, the shop offers 3 kit definitions. The seed and the leg select them from the kit pool in `rules.json`.
- A purchase puts the kit on the dock. Each offer can be bought one time.
- **Reroll** replaces the 3 offers. The first reroll at a station costs 2 credits. Each next reroll at the same station costs 2 credits more.
- The tooltip of the Reroll button shows the kit pool of the leg: each kit that a reroll can offer.

### 17.2 Services

| Service | Rule | First price |
| --- | --- | --- |
| **Buy a clamp** | Adds 1 clamp. The maximum is 4 clamps. | 8 credits |
| **Stasis bay** | The first purchase installs a stasis bay of 2×2 cells. The second purchase makes it 2×3: 2 columns and 3 rows (Section 31). | 20 credits. The second purchase costs 30 credits. |
| **Reinforce hull** | Adds 6 to the mass limit (Section 25). | 12 credits. Each one costs 8 credits more than the last one. |

### 17.3 Sell

- Drag a kit to the sell area of the shop to sell it. The sell price is half of the shop price, rounded down. With the Trade License mod, it is half of the lower price (Section 27.2).
- The player cannot sell freight or scrap.

### 17.4 Clear Scrap

- Drag a scrap to the sell area to clear it. It costs 2 credits for each cell of the scrap.
- With the Salvage Arm mod, a clear costs nothing and pays 1 credit for each cell of the scrap. This includes the clear of scrap on the dock at the warp (Section 26.3). It does not include the `clear_scrap` effect of an event (Section 26.2).
- A cleared scrap is removed.

### 17.5 Prices

- The player cannot buy when the price is more than the credits.
- The credits can go below 0 after a fee: the breach fee, the fuel fee, or the clear price of scrap on the dock (Sections 15.4, 25, and 26.3). Then the player cannot buy until the credits are 0 or more.
- `rules.json` has all prices.

## 18. The Hazard Forecast

- The station shows the hazard of the next jump: each shift step in order, with an arrow and a direction name. An incident comes first (Section 29).
- The hazard is fixed when the station opens. It does not change at the station.
- The number of shift steps depends on the leg:

| Leg | Shift steps |
| --- | --- |
| 1 | 1 at the first jump, 2 at the second and third jumps |
| 2 | 2. The second step is a fork step. |
| 3 | 2 or 3. The last step is a fork step. |

- Two shift steps next to each other in a hazard have different directions.
- A **fork step** has two directions. The two directions are not the same as the step before it, and they are not opposite to each other. Thus one of them is always opposite to the step before it.
  - Example: after LEFT, a fork step is UP or RIGHT, or DOWN or RIGHT.
- The station shows a fork step as "UP or RIGHT". The seed selects the direction that happens when the station opens. The station does not show it.
- Each direction of a fork step has the same chance.

### 18.1 Sensor

- When a Sensor that is not scrap is in the hold or in the stasis bay, the station shows the direction of the fork step that will happen.
- When the player takes the Sensor out of the hold, the station shows the fork step as two directions again.
- When an action takes the last Sensor out of the hold and the stasis bay, and the fork step was known, the station shows a warning: "No Sensor: the fork step is hidden again."

## 19. Payments and the End of the Run

### 19.1 Payments

- After the arrival of the last jump of a leg, the freight company takes the payment of that leg.
- The payments are 100, 240, and 380 credits. An event can make the payment of a leg smaller (Section 26.2).
- If the credits are less than the payment, the run ends in a loss.
- If not, the game takes the payment, and the next leg starts at a new station.

### 19.2 The End of the Run

- The run ends in a win when the player makes the payment of leg 3.
- The **score** is the credits after the last payment.
- The run end screen shows: win or loss, the score, the delivered freight, the scrap made, the explosions, and the best jump (the jump with the largest net).
- It shows one row for each leg that started: its payment, paid or missed, and its net.
- It shows the ship: the mods, the clamps, the size of the stasis bay, the mass limit, and the seed with a Copy button.
- The pilot speaks a line of a win or a loss.
- The run end screen has two buttons: New Run and Title.

## 26. Events

### 26.1 When Events Happen

- The second station of each leg has an event. The third station of each leg has an event with a chance of one half.
- The seed selects the event of a station from the event templates in `project/data/events/`. A run does not show the same event two times.
- The seed selects only from the templates whose choices can all happen when the station opens: no choice has an effect that cannot happen (Section 26.2). This includes the choices with no cost. Example: Helping Hand does not show when the hold has no scrap. The credits do not count, because they change at the station. When no template is left, the station has no event.
- The event shows when the station opens, before the player can act (Section 20.8).

### 26.2 Event Contents

- Each event has a name, a text, and 2 or 3 **choices**.
- Each choice has a text, an optional cost in credits, and a list of **effects**.
- Each choice has a **reply**: the line of the speaker after the player selects it (Section 20.8).
- One choice of each event has no cost.
- The player must select one choice. The player cannot select a choice when its cost is more than the credits.
- The player cannot select a choice with a cost when one of its effects cannot happen: a `clamp` effect at the maximum of clamps, a `mod` effect with no mod left, a `remove_step` effect when the next jump has 1 step, a `cancel_incident` effect when the next jump has no incident, an `add_incident` effect when the next jump has an incident of the same kind, or a `clear_scrap` effect with no scrap.
- The effects happen in the order of the list:

| Effect | Result |
| --- | --- |
| `credits` | Adds a number of credits. The number can be less than 0. |
| `kit` | Puts a kit of a definition on the dock, at no cost. |
| `clamp` | Adds 1 clamp, up to the maximum (Section 17.2). |
| `scrap` | Puts a scrap of a cargo definition on the dock. It has the shape of that definition. The events use Hull Wreckage: a line of 3 cells that no contract has. |
| `contract` | Adds the contract of a template to the contract board. The player can accept it or not (Section 15). |
| `mod` | Starts a mod choice (Section 27.1). |
| `payment` | Makes the payment of this leg smaller by a number of credits. The number can be less than 0: then the payment is larger. |
| `add_step` | Adds a shift step in a direction at the end of the next jump. When the next jump has a fork step, the new step goes before it: the fork step stays last (Section 18). |
| `remove_step` | Removes the last shift step of the next jump. The next jump keeps 1 step at least. When the last step is a fork step, the next jump has no fork step. |
| `add_incident` | Sets the incident of the next jump to a kind of incident. The seed selects its place (Section 29.1). It replaces the incident that the jump has. |
| `cancel_incident` | The next jump has no incident. |
| `clear_scrap` | Removes each scrap in the hold and on the dock, at no cost. |

- A contract that only events give has no leg. The station does not offer it at other times.

### 26.3 Scrap on the Dock

- The player can move a scrap from the dock into the hold.
- At the warp, each scrap on the dock is cleared. The player pays its clear price (Section 17.4).

## 27. Mods

A **mod** is a permanent part of the ship. It uses no cell of the hold. The player keeps each mod until the end of the run.

### 27.1 Mod Choice

- After the payment of leg 1 and the payment of leg 2, the player gets a mod choice. An event can give a mod choice too (Section 26.2).
- A mod choice shows 3 mods that the player does not have. The seed selects them. When fewer than 3 are left, it shows the mods that are left.
- The player selects one mod (Section 20.9). When no mod is left, the mod choice does not happen.
- A run has no maximum number of mods.

### 27.2 The Mods

| Mod | Rule |
| --- | --- |
| **Shock Floor** | A cargo with a cell in the bottom row takes each hit with a force 1 less, and 0 at least. This includes the wall jolt. |
| **Cryo Line** | A Cooler keeps each Perishable cargo within 2 cells fresh, not only the cargo next to it (Section 12.1). |
| **Padded Walls** | Each wall jolt has a force 1 less, and 0 at least (Section 10.4). |
| **Gravity Damper** | The weight value of heavy cargo is 2 for the force of its hits, its wall jolt, and its presses. Its mass does not change. |
| **Array Power** | A Battery powers each Shield within 2 cells, not only the Shields next to it (Section 12.2). |
| **Insurance** | At the arrival, each piece of an accepted contract that is scrap, spoiled, or lost pays half of its pay, rounded down. A breached piece does not pay. |
| **Blast Doors** | The blast area of an explosion has no diagonal cells (Section 11.2). |
| **Sealed Wiring** | A leak does not short an Electronic cargo (Section 11.3). An Ion Pulse and the Radiation Belt still short it (Sections 28.2 and 29.2). |
| **Salvage Arm** | A clear of scrap costs nothing, and pays 1 credit for each cell of the scrap (Section 17.4). |
| **Trade License** | Each kit offer of the shop costs 2 credits less, and 1 credit at least. Reroll and the services do not change (Sections 17.1 to 17.3). |

- **Within 2 cells**: a cell of one cargo is at a distance of 2 or less from a cell of the other cargo. A diagonal step counts as 1. The Blast Doors mod does not change this distance.
- The hold shows the area of a mod with an area: the bottom row for Shock Floor.

## 30. Special Contracts

A special contract is a contract template with more fields. The contract board offers it as other contracts (Section 15.1). Its card shows a mark.

### 30.1 VIP Contract

- A VIP contract has a **penalty**.
- At the arrival, when a piece of the contract is not delivered, the contract pays its penalty. A piece that is scrap, spoiled, lost, or breached is not delivered.
- The penalty is in addition to the breach fees.

### 30.2 Long Contract

- A long contract has a number of jumps: 2.
- The contract board does not offer a long contract when the run has fewer jumps left than the contract needs. The jump of the station counts.
- Its freight stays in the hold at the arrival of each jump but the last. It is not delivered, and it does not pay.
- At the arrival of the last jump, the contract is delivered as other contracts (Section 16). Then it leaves the contract board, as other contracts.
- The contract stays accepted at the stations between. The player can move its freight in the hold. Freight of the contract on the dock at the warp is breached (Section 15.4).
- The station shows the contract with the jumps that are left.
- The `slide` count of a long contract adds the distances of all its jumps. The contract card shows the count so far.

### 30.3 Large Freight

- Some freight has a shape of 5 cells. It has no other rule. Its contracts pay more (content.md).

### 30.4 Black Market Contract

- A black market contract has the tag `black_market`. Its client is the Black Market.
- Its card shows a purple "Black Market" tag on its second line, and a purple border.
- The tag changes only the look. The contract has the rules of other contracts.
