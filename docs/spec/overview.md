# Payload Protocol Spec: Overview

This file is part of the [game specification](../spec.md). The section numbers are the same in all spec files.

## 1. Concept

Payload Protocol is a single-player puzzle game about cargo in the hold of a spaceship. The player is a freight pilot.

- At each station, the player accepts contracts and packs their freight into the hold. The hold is a grid. Each cargo has a shape.
- Then the player warps to the next station. The warp shifts the hold: all cargo slides in one direction, then in the next direction.
- Cargo that slides hits walls and other cargo. Hits break fragile cargo, explode volatile cargo, and make fluid cargo leak.
- At the next station, intact freight leaves the hold and pays credits. Broken cargo stays in the hold as scrap.
- The player flies a ship that a freight company lent. At the end of each leg, the company takes a payment. A player who cannot pay loses the run.

### 1.1 Design Pillars

- **The player can read each risk before the warp.** The station shows each shift step of the next warp, in order. In leg 1, each step is known. From leg 2, the last step is a fork: one of two directions that the station shows (Section 18). A shift has no other random parts. The same hold and the same directions always give the same result.
- **Space is always tight.** The contracts of a station have more mass than the ship can carry, so the player selects (Section 25). Freight leaves at each station, but scrap stays. Kit stays too. The player must decide what to keep.
- **A disaster is a show.** A break, a chain of explosions, or a leak has strong feedback and a line from the pilot. A loss must be funny, not only a loss.
- **A run is short.** A run takes about 20 to 30 minutes.

## 2. References

These games are references for mechanics only. Do not copy their art, names, items, or text.

- Backpack Hero (Thunder Lotus): a grid inventory, cargo with shapes, rotation, and items that act on their neighbors.
- 2048 (Gabriele Cirulli): all tiles slide in one direction until a wall or another tile stops them.

## 3. Game Structure

- A **run** has 3 **legs**. Each leg has 3 **jumps**. A run has 9 jumps.
- Each jump has three phases, in this order:
  1. **Station:** the player accepts contracts, uses the shop, and packs the hold (Sections 15 and 17). Some stations open with an event first (Section 26).
  2. **Warp:** the incident and the shift steps of the jump play (Sections 9 to 12, and 29).
  3. **Arrival:** freight is delivered and pays (Section 16).
- After the arrival of the last jump of a leg, the player makes the payment of that leg (Section 19). After the payments of legs 1 and 2, the player selects a mod (Section 27.1).
- The run ends in a win when the player makes the payment of the last leg. It ends in a loss when the player cannot make a payment.
- Nothing stays after a run. Version 1 has no unlocks between runs (Section 24).
- Each run has a **seed**. The seed sets the contracts, the shop offers, the hazards, the events, the mod offers, the environments, and the incidents. Two runs with the same seed and the same player actions have the same result.
- The game uses no random numbers in a shift step.

## 4. Platform, Art, and Sound

### 4.1 Platform

- The first platform is the web: the game runs in a browser on itch.io. Builds for macOS and Windows are a second option.
- The controls are the mouse and the keyboard.
- The base resolution is 1920×1080. The screen scales with the window and keeps its aspect.
- The languages are English and Traditional Chinese (zh-TW). English is the source language.
- The zh-TW text uses the words of Taiwan. Do not use the words of mainland China (for example 刷新, 點擊, 飛船).

### 4.2 Art

- The art style is a clean sci-fi dashboard: a dark navy background, thin bright lines, and flat panels.
- Each cargo shows one pixel art image over its cells, at 100 pixels for each cell. The images come from freepixel.art (`docs/assets.md`). A cargo with no image shows a drawn shape.
- A cargo keeps its image upright when its cells allow it. A cargo of 1 cell does not turn its image. A line or a square turns its image by 0 or 90 degrees only. An L or a T turns its image with the cargo.
- The cells of each cargo have a faint floor color. When the mouse is on a cargo, a bright frame shows its cells.
- Scrap shows the image of its cargo in gray, with cracks.
- The effects of Section 21 are pixel art animations. `task fx` makes them with pixelfx (MIT). They play at 3 times their pixel size, with no smoothing.
- A cargo shows one dot for each weight value at its bottom right corner, on a dark disc.
- The hold has a frame of metal plates with rivets.
- Each trait has one color and one icon. Each cargo shows a small badge with the icon of each trait at its top left corner. Do not show a trait with a color only.
- A **CRT filter** draws scanlines and a vignette on the full screen. It does not bend the image, so that the mouse points at the cell that the player sees. A setting turns it off (Section 23.1).
- The font is jf open huninn 2.1 (SIL Open Font License 1.1). It has Latin and Traditional Chinese glyphs.
- The text has four sizes only: heading 28, body 22, small 18, and button 24 pixels. The sizes are for a screen of 1920 by 1080 pixels.
- Text with no other size has the body size.
- Display text is the exception: the title of the game and its tagline, the Launch button, the arrows of the hazard cards, the title of each panel, the name of an event, and the banners and the numbers of the warp.
- When a text does not fit at its size, make the text shorter. Do not make the size smaller. Put the full text in the tooltip.

### 4.3 Sound

- Sounds and music come from CC0 sources, for example Kenney. Record each file in [assets.md](../assets.md).
- Each event in Section 21 has a sound.
- A setting sets the volume of the music and of the sounds (Section 23.1).
- Two music loops play: a calm loop on the title, the station, and the other screens, and a tense loop in the warp. A change of loop fades the old loop out and the new loop in, in 1 second. The music plays during the pause too. A browser starts it after the first click, because it blocks sound before.

### 4.4 Terms

Use these terms in the spec, the code, the data, and the text of the game. Do not use other words for them.

| Term | Meaning |
| --- | --- |
| **hold** | The grid of the ship where cargo goes (Section 5). |
| **cell** | One square of the hold or of the stasis bay. |
| **stasis bay** | A small area of cells next to the hold. The warp does not move or hit the cargo in it (Section 31). |
| **cargo** | Each thing that can be in the hold: freight, kit, or scrap. |
| **freight** | Cargo of a contract. It leaves the hold at the arrival (Section 6.2). |
| **kit** | Cargo that the player buys. It stays in the hold until the player sells it (Section 6.3). |
| **scrap** | Broken cargo. It stays in the hold until the player clears it (Section 6.4). |
| **debris** | A scrap of 1 cell that a Hull Breach puts in an empty cell (Section 29.2). |
| **trait** | A property of cargo that gives it a rule (Section 7). |
| **dock** | The area at a station for cargo that is not in the hold (Section 8.1). |
| **station** | The place between two jumps. |
| **jump** | One travel from a station to the next station. |
| **leg** | A group of 3 jumps that ends with a payment. |
| **hazard** | The list of shift steps of a jump (Section 18). |
| **fork step** | A shift step with two possible directions. The warp shows which one happens (Section 18). |
| **mass** | The load of a cargo: its weight value multiplied by its cells. Cargo in the stasis bay has no mass (Section 25). |
| **mass limit** | The mass that the ship can carry with no fuel fee (Section 25). |
| **fuel fee** | The credits that the player pays at the warp for each point of mass over the mass limit (Section 25). |
| **route bar** | The row above the hold that shows the next jump as a route: depart, the incident, the shift steps, and arrive (Section 20.2). |
| **shift step** | One direction of a hazard. All cargo slides in that direction (Section 10). |
| **slide** | The movement of cargo in a shift step. |
| **slide limit** | The most cells that a cargo can slide in a shift step (Section 10.2). |
| **hit** | What happens when cargo stops after a slide (Section 10.3). |
| **force** | The strength of a hit (Section 10.3). |
| **front wall** | The wall in the direction of a shift step (Section 10.4). |
| **wall jolt** | The hit that a cargo at the front wall takes when it does not slide (Section 10.4). |
| **press** | The hit that a cargo that does not slide makes on the cargo directly in front of it (Section 10.5). |
| **next to** | Two cargo are next to each other when a cell of one shares an edge with a cell of the other. Diagonal cells are not next to each other. |
| **open cell** | An empty cell of the hold that shares an edge with a cell of a cargo. A wall is not an open cell (Section 15.3). |
| **credits** | The money of the player. |
| **contract** | An order to carry freight to the next station for pay (Section 15). |
| **payment** | The credits that the freight company takes at the end of a leg (Section 19). |
| **lost** | The state of a freight that an explosion removed. It is not delivered (Section 11.2). |
| **breached** | The state of a freight that stayed on the dock at the warp (Section 15.4). |
| **clamp** | A lock that stops a cargo from a slide (Section 13). |
| **pilot** | The ship AI that speaks lines (Section 22). |
| **speaker** | The character who speaks in an event. It has a portrait (Section 20.8). |
| **event** | A card at a station with choices. Each choice has effects (Section 26). |
| **mod** | A permanent part of the ship that changes a rule (Section 27). |
| **environment** | A rule of the route for all jumps of a leg (Section 28). |
| **tutorial** | A short run with fixed content that teaches the core rules step by step (Section 23.4). |
| **try step** | A step of the tutorial with a goal. When the goal fails, the tutorial goes back to the station before the warp (Section 23.4). |
| **incident** | An event of the route before the first shift step of a warp (Section 29). |
