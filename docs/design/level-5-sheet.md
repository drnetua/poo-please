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
| N (dispatch board) | A lit map on the table: the Assembly Works (with the waiting count), NORTH PORT, SOUTH PORT and the HARBOR on the coast, the CITADEL tower on an island in the southern ocean. Roads and sea lanes run between them, each with a switch; every lane bends around a small dark ring in the sea (the circle). Cargo markers move along the links; clouds mark disruptions. At the front edge: the FORECAST and SUMMARY panels. PATCH and the cat sit at the back right. |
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
| Harbor road | Works → Harbor | 16 | 2 | Routes: Harbor Road |
| North lane | North port → Citadel | 12 | 5 | start |
| South lane | South port → Citadel | 10 | 2 | start |
| Harbor lane | Harbor → Citadel | 7 | 2 | Routes: Harbor Road |
| Southern lane | South port → Citadel (wide: 2 ships) | 12 | 1 | Routes: Southern Lane |

  The north route is fast and dear (21 s, cost 10), the south one slow and cheap (27 s, cost 4). The coast road makes the south route the best of both (20 s, cost 5).
- **Load** = min(waiting, `ship_cap` 12, free trucks × `truck_cap` 6). One ship per shipment. A lane takes `cap` + `lane_cap` ships at once.
- **Payout** on arrival = load × `battery_value` (5) − the route's cost, never below 0, fixed at the send. The cost is per send, so a part-loaded ship pays less per battery: this is the **hold or send** decision. Once Automated Convoys send by themselves, a SEND by hand pays `manual_bonus` (10%) more.
- **Vehicles:** the trucks are back after twice the road time, and the ship after road + port + twice the lane time. A link is busy while a shipment drives (roads) or sails (lanes) out along it.
- A battery's class and stability do not affect transport (placeholder: open item in `level-5-planet.md`).

## Systems (12b)
- **Disruptions** (`PlanetNetwork`): a storm on a sea lane, road works on a road, or congestion at a port. They start after the first delivery, at `disruption_rate` (0.6 per minute), at most `max_disruptions` (1) at a time, each lasting `disruption_time` (25 s).
  - While one is on, its links show red and are closed: the route moves to another lit chain (`ROUTE CLOSED. LIGHT ANOTHER ROUTE.` when none is lit).
  - A shipment on a closed link, or waiting at a congested port, stands still. Nothing is lost.
  - The visor names it: `STORM: NORTH LANE CLOSED. 23 S.`; the board shows a dark cloud over it.
- **Breakdowns:** each send may break a truck (one fewer), a ship (one fewer) or the crane at its port (transfers ×3), at `fault_chance` (4%). Sparks hang over the Works, the citadel or the port, and the visor says `TRUCK DOWN. CALL MAINTENANCE OR CLEAR BY HAND.` Click PATCH to repair it (`repair_time` 8 s) or click the sparks (`manual_clear` 10% each); after PATCH: Rounds he goes by himself.
- **PATCH (network):**
  - his forecast warns `forecast_lead` (20 s) ahead (`FORECAST: ROAD WORKS, SOUTH ROAD, IN 12 S.`, a pale blinking cloud);
  - the transport summary shows deliveries (`SUMMARY: … BATTERIES DELIVERED IN … SHIPMENTS.`);
  - the FORECAST and SUMMARY panels light up.
- **Auto-Routing** relights the best open chain (best pay per ship-minute) `auto_route_delay` (6 s) after the lit route closes; by hand it is at once. It rests on the summary.
  - Radio Net cuts the delay.
  - Predictive Planning also steers off links a forecast warned of.
- **Automated Convoys** send a load by themselves once it fills the free hold, or after 8 s.
- **The confession:**
  - **Trigger:** once `confession_at` (22) steps are bought, at the next quiet moment. Play stops and the "confession" beat plays click by click (`GradeFlow.stage`), staged on its lines:
    - the board dims and the music loses its rhythm;
    - PATCH 5.5.2: PATCH turns to the player and the cat climbs down and sits apart on the table (and stays there);
    - PATCH 5.5.7 (the door): his blue lens drifts to the window;
    - M5.4: the FORECAST and SUMMARY panels go dark, one after the other, with two clicks.
  - **When play resumes:**
    - a storm is already on the south lane, with no warning;
    - the forecast and summary are gone and auto-routing is blind;
    - disruptions come twice as often, one more at a time;
    - PATCH (network) leaves the catalog and **PATCH (alone)** opens (`BranchDef.opens_on` / `closes_on`).
- **PATCH (alone):**
  - **Observation:** a late warning (4 s). The next disruption is a storm on the south lane, and its warning plays PATCH 5.7. His forecast reads `PATCH: STORM. SOUTH LANE. In 3 s. I think.`
  - **Hand Log:** the summary returns, so auto-routing sees again.
  - **Honest Forecast** (10 s): the network is restored. M5.5 and PATCH 5.8 play, the tune comes back, and disruptions are back to normal.
- **Quota:** Second Works raises the inflow and the plans (M5.3, PATCH 5.3). Auto-Routing plays PATCH 5.4. Plans count batteries delivered (60 / 150 / 300, then ×2 a round).
- **The circle** (secret piece #3, `dispatch_circle`): the ring on the board that every lane goes around. Clicking it records the piece in the profile with one quiet scratch; nothing shows on the visor.
- **Minimal offline** (`PlanetOffline`): only with Automated Convoys and auto-routing that sees, for at most 300 s. Shipments under way arrive; each ship makes a trip every 30 s (at speed 1) with what the trucks carry, at an average cost of 6. Disruptions are not played out, and a breakdown stops it without PATCH: Rounds.

## Catalog (36 steps; prices at 0.27 of the first draft)
| Branch | Steps |
|---|---|
| Land | Second Truck 16 · Faster Trucks 38 · Truck Convoy (4) 103 · Heavy Trucks (10 each) 189 · Automated Convoys 243 |
| Ports | Faster Cranes 14 · Second Berth (+1 ship per lane) 81 · Crane Line 122 · Automated Transfer 216 |
| Fleet | Larger Ship (24) 43 · Faster Ships 59 · Second Ship 108 · Storm Hulls (fewer disruptions) 176 · Cargo Liner (48) 270 · Ship Convoy (3) 378 |
| Storage | Works Yard 27 · Second Works (M5.3) 70 · Large Hubs 162 · Port Buffer (shorter disruptions) 202 · Automatic Allocation (+2 a battery) 297 |
| Routes | Coast Road 32 · Harbor Road (and the harbor lane) 135 · Southern Lane 243 |
| Dispatch room | Route Hints 8 · Auto-Routing (PATCH 5.4) 94 · Radio Net 148 · Predictive Planning 230 · Express Contracts (+3 a battery) 351 |
| PATCH (network), closes at the confession | Mechanic 32 · Rounds 68 · Forecast 89 · Transport Summary 113 |
| PATCH (alone), opens at the confession | Observation 189 · Hand Log 270 · Honest Forecast 351 |
| Final | **FINAL ACCELERATION** (`Everything arrives at once.`) 1620, the key |

`tests/sim/planet_sim.gd` models a player who:
- keeps the best open chain lit, paying 2 s for each change by hand;
- holds for a full load up to 20 s, clears breakdowns by hand until PATCH's rounds, sits through the confession (60 s), and buys the cheapest step first.

Results: the confession comes at **18.1 min**, the network is restored at 33.9, and FINAL ACCELERATION at **39.5 min**, after all 36 purchases.

## Looks (12c)
- **Installed looks on the board:**
  - trucks at the Works (2, then 4), a heavy trailer, a green beacon (Automated Convoys);
  - crates (Works Yard), a shed (Large Hubs), the Second Works plant with its feeder road;
  - hulls at the ports (Larger Ship, Second Ship, Cargo Liner, Ship Convoy), a pier (Second Berth), cranes and a gantry (Crane Line, Automated Transfer).
- **Installed looks on the table:**
  - the route-hint screen, the AUTO lamp (Auto-Routing), a radar dish (Predictive Planning), a plaque (contracts);
  - PATCH's toolbox (Mechanic) and rack (Rounds), his telescope toward the window (Observation) and his log book (Hand Log).
- **Sound:** gulls and gusts of wind outside; a broken, slow tune from the confession until the network is restored; `clunk` and `slot_win` for the finale.
- **The FORECAST and SUMMARY panels** follow what PATCH can see.

## Messages
| Moment | Lines |
|---|---|
| Start | M5.1, then PATCH 5.1 |
| First delivery | M5.2, then PATCH 5.2 |
| Second Works bought | M5.3, then PATCH 5.3 |
| Auto-Routing bought | PATCH 5.4 |
| `confession_at` steps bought | PATCH 5.5 (eleven lines, click to advance), then M5.4 |
| Observation's first warning | PATCH 5.7 |
| Honest Forecast bought (network restored) | M5.5, then PATCH 5.8 |
| FINAL ACCELERATION | `ITEM INSTALLED: FINAL ACCELERATION.` (click), Part A, then M5.6, black, the cutscene 6 card; the cutscene 7 card when all three secret pieces were found; the menu |

From M5.2 on, Management's lines carry no sign-off (`lines-management.md`).

## FINAL ACCELERATION in the room (cutscenes.md §6, Part A)
| Shot | What happens |
|---|---|
| A1 | `ITEM INSTALLED: FINAL ACCELERATION.` The camera turns to the board by itself |
| A2–A3 | Every marker starts toward the citadel at once, in a stream; the tune speeds up and then doubles; the balance climbs |
| A4 | The view pushes in on the balance (the label grows to fill the top of the view) |
| A5 | The digits blur, then lock one at a time, left to right, with six clunks: **999999** |
| A6 | The slot-machine win, the number flashing |
| A7 | The win cuts off; silence; the number just sits there |
| then | M5.6 on the visor, black, the cutscene 6 card (no cat here: she flies in the cutscene) |

The in-room ending keeps the music playing (`GradeEnding.keeps_music`) instead of the usual drag-and-cut.

## Mid-grade save
The slot keeps:
- the waiting batteries, the lit links, every shipment under way with its progress;
- the disruptions and the delivered count (`ShiftSave`).

The confession is a seen event, so on Continue the cat still sits apart and the tune stays broken until the network is restored. A breakdown is fixed on resume.

## Open questions: defaults used in this greybox
- A battery's class does not change transport: placeholder.
- Management answers PATCH's silence with M5.4 and with more frequent disruptions only (no replacement unit).
- Several Works are shown as one Works fed by a second plant (Second Works raises the inflow); routing still starts at one Works.
- "Setting priority by hand moves valuable cargo first" is not modelled; the manual bonus on SEND stands in for it.
- The predecessors' names in PATCH 5.5 are the canon placeholders.
- The finale's race toward "one point in the southern ocean" runs to the citadel.
- The board lies on the table, not on the wall, so it fits the fixed N view.
