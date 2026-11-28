# Poo, Please. — Grade 01: Habitat (v1.3)

Merges three sources: the Grade 1 spec v1.0 of 14 Nov 2026 ("the spec"), the author's description of 27 Nov 2026, and a playtest screenshot. **[D]** author's decision. Numbers are balance placeholders. Camera, mouse and scoop feel are detailed in `design/room-feel.md`.

## Role and intent
- Rank: **Poop Collector, Grade 01**.
- The player wakes in a small cheerful room. Collect, clean, hand in, buy.
- The grade's promise: learn an absurd trade, feel the pressure rise, and discover the room is not what it seems.
- [D] The cat is never seen: only sounds from above and what falls into the tray.
- PATCH is not in this grade.
- Target length: 10–20 minutes to the key upgrade.

## Room and camera
- [D] A 3D scene, first person from a fixed position.
- [D] Free look: the view drifts toward the mouse by up to **5° left/right and 2° up/down**.
- [D] Turning: click in the outer **6% of the screen** on either side. Refused, with a short note, while a machine is busy.
- [D] At the shop the camera leans in when there is something to read.
- [D] Style: solid props; walls with crayon drawings (a sun, clouds, a cat).
- [D] The crayon drawings also answer when clicked.
- [D] The furniture is drawn from the novella, to be tried: armchair, cone lamp, rug, bookshelf with nothing on top, a window with a painted garden, a painted door with no opening function.
- Already in the playtest build: the window with curtains, a striped rug, a scoop on the wall, the tray, the box.

| Room | What is there |
|---|---|
| **N (center)** | The litter tray, with the collection box to its right |
| **W (left)** | The shop: an old CRT and a delivery hatch below it |
| **E (right)** | The collector: a monitor, an insertion hatch, a lever |

- [D] There is no waste bin (removed after playtesting). The freed space goes to the tray.

## Material
- Each piece has: volume, **quality** (fixed), **contamination** (litter stuck to it), cohesion.
- Cleaning lowers contamination only.
- Shake too hard and a piece breaks; fragments fall back into the tray and get dirty again.
- [D] **Everything goes into the box.** There is nowhere to throw a piece away; a bad one simply lowers the payout.
- Payout depends on volume, quality and cleanliness, and is paid only at hand-in.

## The loop at center
1. "Meow!" from above. A piece falls into the tray: wet, shiny, repulsive.
2. [D] **By hand:** the player presses and holds the button on a piece to take it.
3. Shakes the mouse: litter falls off.
4. [D] Releases over the box: the piece is in.
5. [D] **With a scoop:** hold to dig and carry; letting go pours the load out.
6. The box has a capacity. Overflow falls back into the tray and gets dirty.
- [D] Click and hold on the sand itself draws a groove in it.

## Hand-in (room E)
1. Turn right. The box rises into frame from below, as if in invisible hands.
2. The player inserts it into the hatch.
3. [D] **Pulls the lever.** There is no red button: playtesters did not understand it.
4. The hatch shuts, the machine rumbles for about 2 seconds, the camera shakes a little.
5. The machine returns the empty box and the monitor shows a report. Author's example: 5 samples received, quality 15%, contamination penalty 15, payout 27.
6. [D] Tokens are paid only here. The balance is a number; no physical tokens appear.

## The shop (room W) and the visor
- [D] **The first purchase is the visor.** Until then the catalog shows nothing else.
- Delivery: `DELIVERY IN PROGRESS`, a rattle in the tube, the hatch opens, the player takes the item.
- Putting it on: the visor rises to the camera, the screen dims for a moment, the HUD comes on.
- [D] The visor adds the HUD: token balance, quality and cleanliness of the piece in hand, messages and all text.
- [D] The visor stays with the player for the whole game. At the end it dies in static.
- After the visor, the rest of the catalog, the plans and the skills unlock.
- Hand tools arrive through the hatch; everything else (food, toys, trays, filler, boxes) is installed out of sight, and the change is seen or heard on turning back to center.

## Prompts before the visor
- [D] While there is no HUD the game prompts with crayon drawings that appear on the wall by themselves: pick up, clean, collect; an arrow, "look around".
- This is the game's childlike voice. The dry voice arrives with the visor.

## Upgrade branches
| Branch | Steps | Effect |
|---|---|---|
| Visor and skills | visor + 9 skills | HUD; less breakage, better cleaning, faster hand-in, batch estimates |
| Hand and scoops | gloves → 5 scoops | more per pickup, faster and better cleaning |
| Filler | 4 paid; only the current one applies | lower starting contamination |
| Food | 4 paid; only the current one applies | [D] **quantity**: more pieces per minute |
| Toys | 10; cumulative | [D] **quality**: a better quality distribution |
| Box | 4 paid | more capacity, faster hand-in |
| Tray | 6 steps, the sixth is LITTER BOX 9000 | each step doubles the flow; the key upgrade |
| Automation | robotic arms; auto-unload | [D] see below |

- About 40 purchases.

### Special moments
- **Filler replacement.** The old litter drains through neat rows of holes in the tray floor that were never visible before; shutters click; new filler pours from above, out of frame. The first crack: the room is a mechanism.
- **`New device connected`.** On the third box a connection chime sounds and a permanent fullness bar for the box appears on the visor (in the playtest build: `COLLECTION BOX 0/12`).
- **Toys and food** are never seen: play, bells and purring are heard from above.

### Automation [D]
- **Robotic arms** help collect into the box. The player winds the robot up and it runs for a while, including offline.
- **Auto-unload** hands the box in by itself when it is full.
- Manual action still adds something (shared rule).

## Plans
- After the visor the shop shows plans: standard, extra and overtime, with token bonuses.
- Only handed-in material counts. The language is corporate, with dryer and dryer absurdity.

## Key upgrade
- [D] **LITTER BOX 9000.** The sixth and largest tray. Catalog copy, verbatim: `300% more capacity. Absolutely safe.`
- [D] Cutscene: a tray slightly wider than the screen is lowered from above. It breaks the walls, the little house falls apart, the player is buried in rubble. At the last moment a gigantic plant is visible, with thousands of identical cell-houses and belts carrying what was collected.
- [D] Black screen. `THE WEIGHT OF YOUR WORK HAS BEEN ASSESSED BY MANAGEMENT. PROMOTION.`
- Classification: the occupant is décor.
- Music: the cartoon tune drags and cuts out (`design/style-and-music.md`).

## Phases
1. **First minutes.** Bare hand, first piece, first hand-in; crayon prompts; the visor.
2. **Early.** Plans, gloves, the first larger tray: the flow doubles.
3. **Middle.** Quality and cleanliness on the visor, a scoop, filler, food, toys.
4. **Pressure.** Bigger scoop and box, the "new device", automation.
5. **LITTER BOX 9000.**

## What changed against the spec of 14 Nov
| What | Was | Now |
|---|---|---|
| Currency | credits | tokens (a number, never an object) |
| Hand-in | red COLLECT button | lever |
| Rejects | throw into the bin | no bin; everything goes into the box |
| Tray steps | 5 | 6 |
| Automation | none | robotic arms, auto-unload |
| Food and toys | quantity / quality | unchanged |

## Open (balance and prototype)
- Starting box capacity (3 in the spec, 5 in the author's description, 12 on the screenshot, which is the third step).
- Whether a part-full box can be handed in.
- Whether filler replacement waits for the tray to empty.
- How the robotic arms' wind-up works and how long it lasts offline.
- The spec's "Quality Control" skill flagged worthless pieces so they could be thrown away. Without a bin it needs a new purpose.
