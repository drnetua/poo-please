# Grade 01 Habitat: level sheet (greybox 8a)

This is the build sheet for the greybox. Canon lives in `level-1-room.md`, `room-feel.md` and `lines-management.md`, and wins over this sheet. **Every number here is a placeholder to be decided by playtest** (glossary rule 20). The numbers live in data (`data/grades/grade_01.tres`), never in code.

## Rooms (no S)
The player stands at one spot (head at 0, 1.6, 1) and turns. Clicking the outer 6% of the screen turns: right is N→E→W, left is N→W→E.

| Room | View | Contents (greybox) |
|---|---|---|
| N (work) | 38° down at the table | The tray (0.6 × 0.36 m inner, sand) with the collection box to its right. Wall crayons M1.1 and M1.2. |
| E (hand-in) | Square on, 15° down | The Collector: monitor (report), insertion hatch, **lever**. Crayon M1.3 with a left arrow on the wall. |
| W (shop) | Square on, 10° down | The CRT catalog on a stand, with the delivery hatch below it. |

## Loop
1. A piece drops into the tray at the **inflow** rate. The tray holds at most 12 pieces.
2. Press and hold a piece to lift it. Shake the mouse to clean it: contamination drops by 0.1 per screen height of shaking, times the clean rate. The shake speed is smoothed over about 0.1 s. A shake faster than 9 screen heights per second kept up for 0.35 s breaks the piece: it falls back with +0.3 contamination.
3. Release over the box to put the piece in; release anywhere else and it falls back into the tray. A full box refuses the piece, which goes back into the tray with +0.15 contamination.
4. At E, pull the lever. Any box with at least one piece can be handed in, full or not. The machine is busy for 2 s, the camera shakes, and turning is refused meanwhile. The box empties and the monitor shows the M1.5 report.
5. At W, click a catalog row. "DELIVERY IN PROGRESS" shows for 1.5 s, then the step is bought.

Payout per piece = `base_value × volume × quality × (1 − contamination)`.

## Base stats

| Stat | Base | Source |
|---|---|---|
| Box capacity | **5** (user's choice; the docs say 3, 5 or 12) | `GradeDef.box_capacity` |
| Inflow | 6 pieces per minute | `SourceDef.inflow` |
| Quality | 0.30 mean, ±0.1 | `SourceDef.quality` |
| Starting contamination | 0.60 | `SourceDef.contamination` |
| Volume | 0.8–1.2 | `PieceState` |
| Sample value | 20 tokens | `ProductDef.base_value` |
| Hand-in time | 2 s | `GradeDef.handin_seconds` |

## Catalog (8a, 10 steps)
Until the visor is bought, it is the only item listed. After that, the next step of every branch is listed.

| Branch | Step | Cost | Effect |
|---|---|---|---|
| Visor & skills | Visor | 15 | Turns the HUD on; the catalog unlocks; M1.4 plays |
| | Skill: Steady Hands | 60 | Clean rate ×1.5 |
| Hand | Gloves | 40 | Clean rate ×1.5 |
| Filler | Clumping Filler | 50 | Starting contamination set to 0.35 |
| Food | Premium Kibble | 70 | Inflow set to 10 per minute |
| Toys | Feather Toy | 60 | Quality +0.1 |
| Box | Box · 8 → Box · 12 | 50 → 120 | Capacity set to 8, then 12 |
| Tray | Bigger Tray → **LITTER BOX 9000** | 120 → 200 | Inflow ×2; then the key upgrade |

The balance sim (`tests/sim/balance_sim.gd`) puts the key upgrade at about **20 min**. It models a hand-only player at 8 pieces a minute who shakes each piece for 1 s. The target is 10–20 min (L1:11).

## Messages

| When | Where | Key |
|---|---|---|
| Grade start | Crayon, N wall | `MGMT_1_1` |
| Box reaches capacity (first time) | Crayon, N wall | `MGMT_1_2` |
| First payout | Crayon, E wall, left arrow | `MGMT_1_3` |
| Every hand-in | Collector monitor | `MGMT_1_5` |
| Visor bought | Visor, auto-advance every 3 s | `MGMT_1_4_1..3`, `MGMT_THANK_YOU`, `MGMT_POO_PLEASE` |
| Key upgrade bought | Visor, click to advance; input locked | `MGMT_1_9_1..8` |
| After cutscene 1 | White on black | `MGMT_1_10` |

After M1.10 the game returns to the main menu. Continue replays Grade 01 until Grade 02 has data. The MVP is English only: the `uk` cells for this grade's text are left empty.

## Open questions: defaults used in this greybox
- **Box capacity:** 5.
- **Hand in a part-full box:** yes.
- **"Box full" for M1.2:** the box reaches capacity for the first time.
- **Hand-in:** the box stays at N and the lever hands it in remotely; the box rising into view at E is 8b.
- **Text on the CRT before the visor:** the visor row is readable. "No text before the visor" applies to the HUD.
- **Breaking:** the thresholds above are placeholders (RF:42).

## 8b adds
- Scoops with the dig and pour feel (RF), plans (M1.6) and M1.7.
- Robotic arms and auto-unload, and minimal offline progress.
- The full catalog of about 40 items: 9 skills, 5 scoops, 4 fillers, 4 foods, 10 toys, 4 boxes, 6 trays.
- The box-fullness bar from the new device (M1.8), filler draining, the delivery hatch and tube, the box rising at E.
- Clickable crayon drawings, furniture, sound and music.
