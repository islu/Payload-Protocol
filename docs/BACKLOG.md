# Backlog

This file keeps each problem that is found and not fixed yet. Each item is in one place only:

- **Here**, while it is not decided or not done.
- **Nowhere**, after it is fixed. Delete it here in the same change.

## Format

```md
- **[Type · Layer] Title** (found YYYY-MM-DD, by /skill or person). The problem and a
  scenario that shows it. Then:
  To decide             Options: each choice and what it changes for the player or the code.
  To do                 Fix: what to change.
  Waiting on a trigger  Waits for: a signal that someone can check.
                        Fix then: what to change when the signal comes.
```

- **Type**: `Bug`, `Spec`, `Balance`, `Test`, `Refactor`, `Cleanup`, `UX`.
- **Layer**: `Rules`, `Scenes`, `Data`, `Locale`, `Tests`, `Docs`, `Skills`, `Build`.

## Roadmap

The goal is a game that players want to play again and again. A commercial version is an option of phase 3, not a condition. Each phase ends with a check. Go to the next phase only when the check passes.

| Phase | Work (the items of this file) | The check at the end |
| --- | --- | --- |
| 1. The update after Game Off (1.2.0) | The To Do items. "The press and the shock bay with no freight" (the dominant play of full rows). "Placement goals in contracts". "Cargo that changes". The review items: a known seed, more than one cargo, the warp motion. One new ship as a prototype. | Players from outside the jam start one more run without a request. |
| 2. The goal between runs | "Ship types and unlocks between runs" (3 ships). "Hold modules". "A crisis jump at the end of each leg". "A story" (one story line, with client relations). "Events during the warp". "The crew". "A star map". | Players play 10 runs or more to unlock the next ship. |
| 3. The decision | "A commercial release": the licenses, a Steam page, a free demo, and Steam Next Fest. | The number of wishlists. |
| 4. The commercial version | More content, the art, the music, more languages, and the builds for macOS and Windows. | - |

Give each new item a phase in this table when you add it. Keep the order: the depth of the decisions first, then more content, then the presentation.

## To Decide

- **[UX · Scenes] The tutorial** (found 2026-11-19, by the user; decided by /game-design). Players did not know how to play, and did not open How to Play. SPEC Section 23.4 adds a tutorial of 3 jumps with fixed content. Check with real players (the agents do not see the screen):
  - Is the tutorial of 5 to 8 minutes too long?
  - Does a try step block a player?
  - After the tutorial, can a newcomer play the first normal run alone?
  - Does the tutorial show how a shift breaks cargo? Two Game Off players (reviews of 2026-12-02 and 2026-12-09) needed a few runs to learn it. One asked for a tutorial step that shows a break.

- **[Balance · Data] Kit with no mass, the new mods, and the shock bay** (found 2026-11-14, by /game-design). The first values of the change of SPEC Sections 25, 27.2, and 31: kit mass 0, "within 2 cells" for Array Power and Cryo Line, Padded Walls -1, and the shock bay 2×2 for 20 and 3×2 for 30. Check in a playtest: does the player fill the hold with Shields and Batteries, does someone still select Padded Walls, and is the shock bay always the first purchase? Decided 2026-11-18 by /game-design: kit has mass as freight does, and cargo in the shock bay has no mass (SPEC Sections 25 and 31.1). See "The press and the shock bay with no freight". Playtest seed 77 (2026-11-18): nobody filled the hold with Shields. Array Power did nothing with no Shields. The shock bay was a safe box for each risky cargo (see "Full rows make the hold safe").

- **[Balance · Data] Environments, incidents, and special contracts** (found 2026-11-14, by /game-design). The first values of SPEC Sections 28 to 30: Low Gravity 2 cells, the meteor force 3, the incident chance 50% in leg 2 and 100% in leg 3, the VIP penalty, and the long contract pay. Check in a playtest: is leg 3 too hard with an incident at each jump, and does Low Gravity make leg 2 too easy? Playtest seed 77 (2026-11-18): the incidents of leg 3 did no damage to any persona. Low Gravity did not matter, because no cargo slid.

- **[Balance · Data] Events and mods** (found 2026-11-14, by /game-design). The first values of SPEC Sections 26 and 27: the costs 8, 10, 15, and 20, the drifting container +12, and the audit payment -15. Check in a playtest: are Padded Walls and Array Power always the best mod, and do 1 or 2 events in each leg make the run too slow? Playtest seed 22 (2026-11-14) found choices that are always best: Company Audit (pay 10 to cut the payment by 15), Pirate Demand (refuse for 8 of scrap cleanup, not a bribe of 15), and Ship Mechanic (a clamp for 10, but the shop sells one for 8). The event contracts pay much more than others: Smuggler Run 68 for 4 mass, Rescue Supplies 46 for 6 mass. Playtest seed 77 (2026-11-18) confirmed Company Audit (+5 each time), Pirate Demand, and Ship Mechanic. The Smuggler's Offer contract paid 17 for each point of mass.
  To do                 Fix: give each event two real choices. For example: the Ship Mechanic clamp costs less than the shop clamp, and the audit saves less than its cost on some legs. Decided 2026-11-20 by /game-design: the event change of SPEC Section 26.2 (14 new events and 5 new effects) changes these values. Playtest seed 77 round 4 (2026-11-29): the free choice was always best (Calm Corridor 10, Escort Offer 12, Pirate Demand 8), and Drifting Container was always taken. Changed 2026-11-29: Calm Corridor 6, Escort Offer 7, Pirate Demand 5, and the scrap of the events is Hull Wreckage (3 cells, clear 6). A meteor event does not show when the jump has a meteor (SPEC Section 26.1). Check in the next playtest: is each choice now a real choice?

- **[Balance · Data] The length of a run** (found 2026-11-11, by Claude). 3 legs × 3 jumps is the first value. The target is 20 to 30 minutes.
  Waiting on a trigger  Waits for: the station events of phase 2 (SPEC Section 24).
                        Fix then: measure the time of one run in a playtest.
- **[Spec · Rules] Heavy cargo in an explosion** (found 2026-11-11, by Claude). Section 11.2 says that heavy cargo is not affected. A Reactor Core is heavy and Volatile: a different explosion does not break it, but it explodes in a chain. Check that this reads clearly in the first playtest. Playtest seed 77 (2026-11-18) had no explosion, so it is not checked yet. Note: the wall jolt of a heavy cargo is 3, so a Reactor Core next to the front wall always explodes.

- **[Balance · Data] The numbers of mass, fork steps, and payments** (found 2026-11-12, by /playtest seed 2026). Playtest seed 22 (2026-11-14) had no pressure: each persona paid each leg by jump 1 or 2, and the fuel fee 2 was less than the pay per mass. The values are now payments 100 / 240 / 420 and fuel fee 3. Other values: mass limit 24, the maximum 125%, Reinforce hull +6 for 12 (+8). Check in the next playtest: can a newcomer make each payment, and is overload still always best? Playtest seed 77 (2026-11-18): the Newcomer had exactly 420 for the leg 3 payment, and found the last placement only with a brute-force script. The Optimizer and the Gambler had 209 and 101 left. A small overload was often best, and the first Reinforce (12) was better than the fee. Playtest seed 77 round 2 (2026-11-18, after the press): the Newcomer had 19 left after 420, the Gambler 35, and the Optimizer 227. The pressure of the run comes from the economy, not from the hold. The Gambler needed risky contracts (3.3 to 13.7 for each point of mass, against 1.5 to 3.5) to make 420.
  Decided 2026-11-18 by /game-design: the leg 3 payment is 380, with the kit mass (see "The press and the shock bay with no freight").
- **[Balance · Rules] The press and the shock bay with no freight** (found 2026-11-18, by /game-design). The first values of SPEC Sections 10.5 and 31.1: a press has the force of the weight value of the cargo behind, a clamped cargo does not press, and freight cannot go in the shock bay. They answer the dominant play of full rows, which playtests seed 22 and seed 77 found (0 scrap for each persona). Check in the next playtest:
  - Is the press too hard for a newcomer? The Newcomer of seed 77 had exactly 420 for the leg 3 payment.
  - Is a Cushion kit next to each Fragile cargo, or a clamp on each heavy cargo, a new dominant play?
  - Does someone still select Padded Walls?
  Playtest seed 77 round 2 (2026-11-18, after the press): the press did not break the play. Each persona had 0 scrap, and no press made a reaction (all forces 1 or 2). The players learned one easy constraint: the cargo behind each Fragile or Fluid cargo is light, Cushion, clamped, or the wall ("heavy at the front wall, fragile behind"). New strong plays: the Shock Sponge (then named Foam Pad; 6, kept, 0 mass) cancels presses both ways and a meteor; a clamp is a safe roof, because a clamped cargo does not press; light scrap and debris are free isolators. Gravity Damper makes each heavy press 2. Padded Walls is still the first pick of the Optimizer. The shock bay with kit and scrap only is not worth 20: the Newcomer and the Optimizer did not buy it.
  Decided 2026-11-18 by /game-design: the cause is the free fillers. Kit had no mass, so the players filled each line from wall to wall. Now kit has mass as freight does (SPEC Section 25), and cargo in the shock bay has no mass (Section 31.1). The leg 3 payment is 380. The Shock Sponge (then named Foam Pad) and the clamps do not change yet. The feel to reach: the player sees a risk and takes it for the pay. Check in the next playtest:
  - Does a player take a small loss for the pay? Does the Optimizer still have 0 scrap?
  - Does the player still buy kit? Is a Cooler or a Shield now a load?
  - Is 380 reachable for a newcomer?
  - Is the shock bay now always the first purchase?
  Playtest seed 77 round 3 (2026-11-18, kit mass): the play changed, but the feel is not there yet. "Nothing slides, 0 scrap" is still reachable and still the best score (Optimizer 296, against 209 and 227). Freight is the filler now: a staircase in the corner for steps at 90°, and full lines for opposite steps. The hold had 25 of 36 cells at most: mass is the only limit. The Optimizer weighed one small loss (+4 credits) and declined it. The Newcomer bought only the Sensor, and the Gambler no kit. The Optimizer used the shock bay as a 0-mass place for kit; the others did not buy it. Light scrap and debris are still free fillers and meteor shields. Clamps are still strong (Gambler).
  Playtest seed 77 round 4 (2026-11-29, v1.1.0): the same. The Optimizer had 260 and the Gambler 231, with 0 scrap from shifts. Full rows or columns at the walls of the steps stop each slide, so risky contracts (3.3 to 16 for each point of mass) have no risk. Mass is the only limit. Only the Newcomer (score 10) took small losses on purpose for pay: the feel to reach.
  To decide             Options for the next /game-design: (a) a high-pay contract that is hard to place safely (a large shape, or a zone at a front wall). (b) A clear cost for 0 scrap: for example, the safe pack needs an overload that costs more than one lost cargo. (c) Hidden steps (SPEC Section 24), against the pillar of Section 1.1. Also: scrap and debris as free fillers.

- **[UX · Scenes] Shaders for the effects** (found 2026-11-13, by Claude). The pixelfx sheets are flat sprites. Three options can make them stronger:
  (a) Light with additive blend: `make_fx.mjs` exports the light buffer of pixelfx as a second sheet, and `FxLayer` draws it with `BLEND_MODE_ADD`. Low cost. The best first step.
  (b) A palette swap shader: one gray sheet, colored by the trait of the cargo. Fewer files.
  (c) Screen space: a shock wave ring at an explosion (`hint_screen_texture`), and a short color split on a heavy hit. The largest effect on the show (SPEC Section 1.1).
  To decide             Options: do (a), (c), or (b), in any order, or none. Each needs a line in SPEC Section 21.

- **[Balance · Data] The cargo shapes of the images** (found 2026-11-13, by /game-design). The images changed four shapes: Cargo Crate and Shield Generator are 1 cell (mass 2), Coolant Pipe is an L (mass 6), and Specimen Tube is a line of 2 (mass 4). Check in the next playtest: do the contracts still fill the mass limit, and is packing still hard?
- **[UX · Scenes] Pixel density of the cargo and the effects** (found 2026-11-13, by /game-design). The cargo images show at half their size, with fine pixels. The effects show at 3 times their size, with large pixels. Check with `task shots` and players that the two look good together.
- **[Balance · Data] The 24 new freight** (found 2026-11-13, by /game-design). The themes medical, contraband, weapons, robots, and Earth relics added 24 freight and 21 contracts. Check in the next playtest: is the Black Market pay (about 1.5 times) worth the risk, and is the Mech Suit (heavy, Thruster, a square) a wall that is always best? Playtest seed 77 (2026-11-18): the Black Market pay is 3.5 to 4.5 times the pay of safe freight (13.7 to 17 for each point of mass, against 3 to 4). Risky contracts paid 3.2 to 17 for each point of mass, and safe contracts 1.5 to 3.5.
  To do                 Fix: lower the Black Market pay to about 1.5 times the pay of safe freight. Run `task test -- data`. Playtest seed 77 round 4 (2026-11-29): Black Market 7.9 for each point of mass, Embassy VIP 16.
- **[Balance · Data] The 4 new mods and the event filter** (found 2026-11-22, by /game-design). SPEC Section 27.2 adds Blast Doors, Sealed Wiring, Salvage Arm, and Trade License: 10 mods in all. SPEC Section 26.1 selects only events whose choices can all happen, so leg 1 has fewer events (for example no Escort Offer). Check in a playtest: does the player always select Trade License, is Sealed Wiring useless in a run with no Fluid or Electronic freight, and do the events of leg 1 repeat too much? Playtest seed 77 round 4 (2026-11-29): Trade License and Salvage Arm were not offered in 3 runs. Sealed Wiring helped the Newcomer. Insurance and Blast Doors are worth 0 to a player with 0 scrap. Shock Floor with Gravity Damper is close to a dominant pair (Optimizer and Gambler).
- **[Spec · Rules] Events during the warp** (found 2026-11-22, by /game-design; asked again 2026-12-13 by the user). The warp has no events (decided 2026-11-22). The incidents of SPEC Section 29 are the only surprise of a warp, and the station shows them. The user wants more to happen during the travel. Each option must keep the pillar of SPEC Section 1.1: the player sees each risk before the warp.
  To decide             Options: (a) a short line of the pilot or the radio, with no effect on the result (add the lines to `project/data/lines/`, and show them in the warp banner); (b) a choice in the warp between two known routes, and the station shows both; (c) a story line that a story contract or a ship starts (see "A story"); (d) none. (b) changes SPEC Sections 9 and 18.
- **[Spec · Rules] Ship types and unlocks between runs** (found 2026-12-13, by the user; partly decided by /game-design). After a win, the player has no reason to play again. Decided:
  - A run stays 20 to 30 minutes. The pillar "the player sees each risk before the warp" stays (SPEC Section 1.1).
  - The goal between runs is ship types: the standard ship and 3 ships to unlock.
  - Each ship has a different hold shape and one rule of its own.
  - A ship is different, not stronger. Each ship has a gain and a cost.
  - Each run gives points, a loss too. The ships unlock in a fixed order at a number of points.
  - Only ships unlock. Difficulty levels come later.
  Candidates for the 3 ships. Each one stops the dominant play of full rows (see "The press and the shock bay with no freight"):
  - A. Tug: the right side has no wall. Cargo that slides out of the hold is lost. A right step can also throw out scrap.
  - B. Pillar ship: a hold of 7×6 with a pillar of 2×2 in the center. The pillar stops a slide as a wall does.
  - C. Salvager: a cross-shaped hold with no corner cells. The player can sell scrap at a station.
  - D. Heavy Lifter: a hold of 5×5 with a higher mass limit. Heavy cargo does not slide. Space is the limit, not mass.
  To decide             Options: which 3 ships; the point formula (for example the legs paid and the freight delivered); the point for each unlock (all ships in 10 to 20 runs); the save of the progress (`user://`; in a browser, a clear of the site data deletes it). Then change SPEC Section 3 ("Nothing stays after a run"), Section 5 (the hold is 6×6), and Section 24, and add a new section "Ships".
- **[Spec · Data] A story** (found 2026-12-13, by the user). The game has events and speakers (SPEC Section 26), but no story from start to end. The user wants a story, with deliveries of special cargo.
  To decide             Options: (a) story contracts: a chain of contracts from one client over the legs of a run, with a special cargo and lines of the speaker at each station (it builds on the long contract and the VIP contract of SPEC Section 30); (b) a story for each ship: the first runs with a new ship tell its story (it ties to "Ship types and unlocks between runs"); (c) a story mode of fixed runs, as the tutorial of SPEC Section 23.4 is; (d) client relations: some clients come back, and each one has a reputation. A contract for one client can make another client angry. The reputation unlocks story contracts and endings. (e) none. Each option needs text in English and zh-TW. The user likes (d) (2026-12-13).

- **[Spec · Rules] Cargo that changes** (found 2026-12-13, by /game-design). A cargo changes after each jump: an egg grows a cell, ice melts into a Fluid cargo, a battery becomes Volatile when it is full. The player plans for the next jumps. The Alien Egg event of SPEC Section 24 is one example.
  To decide             Options: a new trait with a counter; which changes; the station shows the next change of each cargo.

- **[Spec · Rules] Hold modules** (found 2026-12-13, by /game-design). A module goes on a cell or a wall of the hold, and changes the slide there. Examples: a turntable turns a cargo by 90°; a hatch throws out a cargo; a belt moves a cargo 1 more cell. Each run builds a different hold.
  To decide             Options: modules replace the mods of SPEC Section 27, or they are a second kind; where the player gets them (the shop, the mod choice); which modules. Each module must show its effect on the station before the warp.

- **[Spec · Rules] A crisis jump at the end of each leg** (found 2026-12-13, by /game-design). The last jump of a leg is a crisis: a black hole (diagonal slides), a pirate chase (5 steps), or a gravity flip. The station shows the crisis of the leg from the first jump. A run gets a peak in each leg.
  To decide             Options: which crises; the reward for a crisis jump; does it replace the fork step of SPEC Section 18 there.

- **[Spec · Rules] The crew** (found 2026-12-13, by /game-design). A crew member is a light, Fragile cargo of 1 cell with a skill. For example, an engineer stops a short next to them. A hit injures them, and they leave the crew. The crew gives the world faces and lines (see "The game world feels abstract").
  To decide             Options: how the player gets crew; the skills; an injury or a loss; portraits and lines for each member.

- **[Spec · Scenes] A star map** (found 2026-12-13, by /game-design). Before each leg, the player selects one of 2 or 3 routes. Each route shows its environment, its events, and its pay. Example: a pirate zone with high pay and meteors. All risks show before the choice.
  To decide             Options: a choice for each leg or for each jump; what a route sets; the time that it adds to a run (SPEC Section 1.1: 20 to 30 minutes).
- **[UX · Scenes] The warp motion does not agree with the shift direction** (found 2026-12-06, by a Game Off player review). The player said: "The cargo hold's movement animation doesn't seem to match the actual direction of movement." The slides come from the log and are correct. Two possible causes: the stars always move to the left (`starfield.gd`), for each direction of a step. The ship tilts only for left and right (`WarpScreen._tilt`), not for up and down.
  To decide             Options: (a) the stars move against the direction of each step; (b) up and down steps get a motion too (a short push of the hold); (c) both; (d) none, until a player tells which motion is wrong. (a) and (b) change SPEC Section 20.3.
- **[UX · Scenes] The game world feels abstract** (found 2026-12-09, by a Game Off player review). The player liked the clean look, but did not feel fully engaged: "It was a bit abstract". The player suggested an animated ship. The ship shows only on the title (SPEC Section 20.1) and as a point on the route bar (SPEC Sections 20.2 and 20.3).
  To decide             Options: (a) the warp shows the ship outside the hold, and it moves in the direction of each step (this can also fix "The warp motion does not agree with the shift direction"); (b) the station shows the ship at the dock; (c) both; (d) none, the hold stays the one view. (a) and (b) change SPEC Section 20.
- **[UX · Scenes] Play a run with a known seed** (found 2026-12-09, by a Game Off player review). The run end shows the seed, but the player cannot start a run with it. The player asked where to enter a previous seed.
  To decide             Options: (a) a seed field on the title, next to a new run; (b) a "Replay this seed" button on the run end; (c) both; (d) none, the seed stays for bug reports only. (a) and (b) change SPEC Section 20.
- **[UX · Scenes] Move more than one cargo at a time** (found 2026-12-09, by a Game Off player review). The player moves one cargo for each drag (SPEC Section 8.2). The player said that this "got tedious".
  To decide             Options: (a) select a group with a drag box or Shift-click, and move the group as one; (b) a button that moves all cargo of the hold back to the dock; (c) none. (a) changes SPEC Section 8.2 and the undo.

- **[UX · Data] Small clarity problems** (found 2026-11-18, by /playtest seed 77).
  - The JOLT RISK mark covers the first step only. It missed the Low Gravity slide of a fork step. Each playtest round asked for marks of each known step and both fork directions (Playtest seed 77 rounds 2 and 3). The marks do not count the debris of the incident.
  - A Game Off player (2026-12-09) asked for a preview of where the cargo ends up. The player agreed that a full preview removes the puzzle. The player suggested a preview of one step, or a mod that gives one.
  - Text player: the `rot` of `place` is absolute. A rotated kit on the dock fails with the old rotation ("rot" before the number works since 2026-11-29).
  To decide             Options: marks for each known step (the station plays the whole jump in a preview), a mod that previews the first step, or keep the first step only (SPEC Section 12.3 says why). For `rot`: keep it absolute, or make it relative.

## To Do

- **[Spec · Rules] Placement goals in contracts** (found 2026-12-13, by /game-design; decided 2026-12-13). SPEC Section 15.3 adds the placement goals `slide`, `space`, and `together`, and the term "open cell" (Section 4.4). Section 30.2 adds the `slide` count of a long contract. Section 20.4 shows the cause of a missed goal. `docs/content.md` has the bonus (about the total pay) and the share of the contracts in each leg. They answer the dominant play of full rows (see "The press and the shock bay with no freight").
  To do                 Fix: implement the 3 conditions in the rules with tests first (the `slide` count of each cargo stays over the jumps of a long contract). Show the icon of the goal on the freight, the text on the contract card, and the cause in the arrival report. Add the contracts. Run `task i18n`. Then check in a playtest:
                        - Does the Optimizer leave 0 scrap for a bonus?
                        - Are `slide` 4 and `space` 2 good first values? Is `space` 2 too easy, with about 11 empty cells in a hold?
                        - Is `together` too weak?
                        - Does a bonus of the total pay make the payments too easy?

- **[UX · Scenes] The music loop has a seam** (found 2026-12-09, by a Game Off player review). The player said that the music "didn't loop cleanly". `main.gd` loops all of `vintage_menu.ogg`. The MP3 to Ogg conversion (`docs/assets.md`) can add silence at the start or the end.
  To do                 Fix: listen to the loop point. Cut the silence, or set `loop_offset` to a clean bar. Check the result with the user.

- **[UX · Scenes] The read-only tooltips of the station need the mouse** (found 2026-11-30, by the CodeRabbit review of PR 2). SPEC Section 20.10 says that a tooltip shows when the keyboard focus is on its control. The payments group of the top bar, the stasis bay title, the clamp row, and the environment band cannot take the focus, so a keyboard player cannot see their tips.
  To do                 Fix: give these controls `FOCUS_ALL` together, and check that the Tab order of the station stays clear. Do not fix only one of them.

- **[Balance · Data] Tune the 24 events** (found 2026-11-21, by the user). The 18 new events of SPEC Section 26.2 have first values only. The user will tune all events later.
  To do                 Fix: play each event in a playtest, and give each one two real choices.

- **[UX · Scenes] Sounds and music that are not found yet** (found 2026-11-20, by the user). The user listened to the Kenney CC0 candidates and kept none of these: a sound for an accepted contract, an engine sound at the warp start, the whoosh of a meteor, and a win and a loss jingle. The tense music loop of the warp (SPEC Section 4.3) is not found either. Each sound must be 2 seconds or less. A Game Off player (2026-12-09) turned the music off, because one loop "started to feel samey". The tense loop gives a second track.
  To do                 Fix: find candidates in other CC0 sources (OpenGameArt, freesound CC0), and play them to the user before they go in the game.

- **[Cleanup · Docs] Link the rating page of Game Off in the README** (found 2026-11-20, by islu). The README links the jam page of GitHub Game Off 2026, because the voting is not open yet.
  Waiting on a trigger  Waits for: the voting of <https://itch.io/jam/game-off-2026> opens.
                        Fix then: add "Rate it here" with the rating page of the entry (`itch.io/jam/game-off-2026/rate/<id>`). After the voting, change the line to "An entry of GitHub Game Off 2026", and add the result.

- **[Balance · Rules] Insurance pays for a spoil, and the Sensor sells at the last station** (found 2026-11-18, by Playtest seed 77 round 3 (2026-11-18, kit mass)). The Gambler took Perishable freight with no Cooler on purpose, and Insurance paid 16 for the spoil. The Optimizer sold the Sensor at the last station for 7: the fork is set when the station opens, so the reveal is already used.
  To decide             Options: (a) Insurance does not pay for a spoil. (b) Insurance pays less for a spoil. (c) Keep it. For the Sensor: decided 2026-11-29: keep the sale at the last station, a small reward. Undo cannot go back past the purchase of a Sensor now (SPEC Section 20.2). Needs a change of SPEC Section 27.2 for Insurance.
- **[Balance · Data] The offer rate of the new contracts** (found 2026-11-14, by /playtest seed 22). The 3 personas saw 27 stations, and only `greenhouse` was offered (once). `prosthetics` and `warp_core` were not offered. The pay of `prosthetics` (now 4 each) and `greenhouse` (now 13 each) changed from the data, not from play. `warp_core` (24 + 10) pays 5.7 for each point of mass, more than the leg 3 median 4.7, but a wall jolt explodes it. Playtest seed 77 (2026-11-18): none of the 3 contracts was offered in 27 stations again.
  To do                 Fix: count the offers of each contract over many seeds, and play the 3 contracts in a playtest.

- **[Build · Docs] A commercial release** (found 2026-12-13, by the user). The user thinks about a commercial version after Game Off. The gaps that are not in other items:
  - The licenses: check that each FreePixel image and the music loop permit commercial use, and record it in `docs/assets.md`.
  - A save of the run between jumps (SPEC Section 24).
  - More languages: for example Simplified Chinese, Japanese, and Korean. The i18n flow of `task i18n` is ready.
  - More content for a long life: mods, events, and kit, so that a run can have a build.
  - A Steam page, a trailer, and a free demo.
  Waiting on a trigger  Waits for: the decision of the user to make a commercial version, and a playtest that shows "one more run".
                        Fix then: make an item for each gap, and start with the licenses.

- **[Build · Build] Builds for macOS and Windows** (found 2026-11-12, by the first plan). Only the web build exists. These builds are optional.
  Waiting on a trigger  Waits for: a player who asks for a download, or a second playtest round.
                        Fix then: add the export presets, a task for each, and sign or note the macOS build.
