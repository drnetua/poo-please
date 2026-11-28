# Grade 05 Planet: level sheet (greybox: 12a loop, 12b systems, 12c look)

This is the build sheet for the greybox. Canon lives in `level-5-planet.md`, `lines-management.md` (M5.x), `lines-patch.md` (PATCH 5.x), `cutscenes.md` §5–§7, `side-lines.md` and `english-canon.md`, and wins over this sheet. **Every number here is a placeholder to be decided by playtest** (glossary rule 20). The numbers live in `data/grades/grade_05.tres` (`base_stats` and the catalog) and on the board's link nodes in `scenes/grades/Grade05Blockout.tscn`; the rules are in `scripts/systems/planet_rules.gd`.

## Arrival
PERFECT BALANCE runs the in-room ending, then cutscene 4, then **Grade 05**. The slot saves `last_grade = 5` with a fresh shift.
- The balance starts at 0.
- The visor stays on: Grade 05 has no gate step.
- M5.1 plays (`BALLAST RECEIVED.` … `THE PATH MUST BE COMPLETED.`), then PATCH 5.1 (`That is the sun.`).
- Every link on the board starts dark, so the first thing to do is light a route.

## Rooms
Style: a living world, warm sunlight, sky and sea in the window, the tower a dark stroke on the horizon (12c makes it look like it). The player stands at the same spot as before, using the same rig stations.

| Room | Contents (greybox) |
|---|---|
| N (dispatch board) | A lit map on the table: the Assembly Works (with the waiting count), NORTH PORT and SOUTH PORT on the coast, the CITADEL tower on an island in the southern ocean. Roads and sea lanes run between them, each with a switch. Cargo markers move along the links. PATCH and the cat sit at the back right. An unmarked stretch of sea between the lanes is kept free for the circle (12b). |
| E (transport control) | The fleet panel (a lamp per truck and per ship: green free, amber out), the MANIFEST and the **SEND** lever. |
| W (purchasing) | The CRT catalog terminal (no gate). |

## Manual cycle
1. Batteries from the Assembly Works arrive at `inflow` (10 per minute) and wait at the Works, up to `works_storage` (24). The flow waits and nothing is lost.
2. **Click link switches on the board** to light or darken roads and sea lanes. The **route** is the fastest chain of lit links from the Works to the citadel; it shows bright green.
   - The visor shows `ROUTE: WORKS → NORTH PORT → CITADEL · 21 S · COST 10`.
   - `NO ROUTE. LIGHT THE LINKS ON THE BOARD.` when no lit chain reaches the citadel.
   - `LINKS BUSY. WAIT, OR LIGHT ANOTHER ROUTE.` when a lit chain exists but one of its links is full.
3. **Turn to E and click the MANIFEST** to sign it. The visor shows `MANIFEST · LOAD n/cap · ROUTE · ETA · VALUE`, and the SEND lever is armed. Refusals say why: no route, `NOTHING WAITING AT THE WORKS.`, or `NO TRUCK OR SHIP IS FREE.`
4. **Pull SEND.** The load leaves with whatever can go at that moment; SEND before signing shows `SIGN THE MANIFEST FIRST.`
5. The cargo marker drives the road, waits at the port (`port_time`, 3 s) and sails the lane. On arrival at the citadel the tokens are paid (`DELIVERED: n BATTERIES. x TOKENS.`). The first delivery plays M5.2, then PATCH 5.2.
6. Tokens go on upgrades in W.

## Network and shipment rules
- **Links** (on the board nodes): `length`, `cost`, `cap` (shipments on it at once), `unlock` (the `routes` stat that opens it). A road's leg time is length / `truck_speed`; a lane's is length / `ship_speed` (both 1).

| Link | From → to | Length | Cost | Opens |
|---|---|---|---|---|
| North road | Works → North port | 6 | 5 | start |
| South road | Works → South port | 14 | 2 | start |
| Coast road | Works → South port | 7 | 3 | Routes: Coast Road |
| North lane | North port → Citadel | 12 | 5 | start |
| South lane | South port → Citadel | 10 | 2 | start |

  The north route is fast and dear (21 s, cost 10), the south one slow and cheap (27 s, cost 4). The coast road makes the south route the best of both (20 s, cost 5).
- **Load** = min(waiting, `ship_cap` 12, free trucks × `truck_cap` 6). One ship per shipment.
- **Payout** on arrival = load × `battery_value` (5) − the route's cost, never below 0. The cost is per send, so a part-loaded ship pays less per battery: this is the **hold or send** decision.
- **Vehicles:** the trucks are back after twice the road time, and the ship after road + port + twice the lane time. A link is busy while a shipment drives (roads) or sails (lanes) out along it.
- A battery's class and stability do not affect transport (placeholder: open item in `level-5-planet.md`).

## Catalog (12a: 9 steps, prices at 0.55 of the first draft)
| Branch | Steps |
|---|---|
| Land | Second Truck (2 trucks) 33 · Faster Trucks (×1.4) 77 |
| Ports | Faster Cranes (port time ×0.5) 28 |
| Fleet | Larger Ship (24) 88 · Faster Ships (×1.4) 121 |
| Storage | Works Yard (48 waiting, inflow ×1.5) 55 |
| Routes | Coast Road 66 |
| Dispatch room | Route Hints (point at a link: `ROAD: 7 S · COST 3`) 16 |
| Final | **FINAL ACCELERATION** (`Everything arrives at once.`) 660, the key |

`tests/sim/planet_sim.gd` (best route per ship-minute, hold up to 20 s for a full load, cheapest step first) reaches FINAL ACCELERATION at **19.6 min** after 9 purchases. 12b's full catalog targets about 40 minutes.

## Messages
| Moment | Lines |
|---|---|
| Start | M5.1, then PATCH 5.1 |
| First delivery | M5.2, then PATCH 5.2 |
| FINAL ACCELERATION | M5.6 (click to advance), then the cutscene 6 draft card; the cutscene 7 card follows when all three secret pieces were found; then the main menu |

From M5.2 on, Management's lines carry no sign-off (`lines-management.md`: "the frames of officialese are gone").

## Ending (12a)
Buying FINAL ACCELERATION locks input; M5.6 plays; then the cards. There is no Grade 06, so `Game.complete_grade` returns the menu, and the profile records five grades completed. The secret shot follows only with all three pieces (`GradeDef.secret_cutscene`, `GradeDef.cutscenes_after`).

## Mid-grade save
The slot keeps the waiting batteries, the lit links and every shipment under way with its progress (`ShiftSave.waiting`, `links_on`, `shipments`). On Continue the markers resume where they were.

## Open questions: defaults used in this greybox
- A battery's class does not change transport: placeholder.
- Management answers PATCH's silence with M5.4 only: placeholder for 12b.
- Minimal offline comes with 12b's automation; 12a has none.
- Length: 12a's loop takes about 20 minutes; the full grade aims at about 40 (the doc's draft says 35–50).
- The board lies on the table, not on the wall, so it fits the fixed N view.

## What 12b adds
The full catalog (about 36–40 steps over Land, Ports, Fleet, Storage, Routes, Dispatch room, PATCH (network), PATCH (alone), FINAL ACCELERATION):
- several Works;
- disruptions (storm, road repairs, a congested port) with rerouting, and cargo waiting in port storage;
- PATCH repair of trucks, ships and cranes; his forecast and the transport summary; auto-routing; manual priority and rerouting bonuses;
- M5.3/PATCH 5.3 (quota) and PATCH 5.4 (at auto-routing);
- **the confession** at a progress threshold: the pause, PATCH 5.5 one line at a time, the board dimming, M5.4, forecast and summary going dark, auto-routing going blind, and a storm already on the south lane;
- the PATCH (alone) branch (PATCH 5.7) up to network restored (M5.5, PATCH 5.8);
- **the circle** on the board (secret piece #3: every route goes around it);
- plans and minimal offline.

## What 12c adds
- Installed looks.
- The warm look and sound: wind, gulls, and the music losing its rhythm after the confession, then returning.
- In-room Part A of the finale (A1–A7):
  - the camera turns to the board and every marker races south;
  - the balance spins and locks on 999999 with six clunks;
  - the slot-machine win cuts off.
