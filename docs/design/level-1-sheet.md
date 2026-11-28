# Grade 01 Habitat: level sheet (greybox 8a + 8b + 8c)

This is the build sheet for the greybox. Canon lives in `level-1-room.md`, `room-feel.md` and `lines-management.md`, and wins over this sheet. **Every number here is a placeholder to be decided by playtest** (glossary rule 20). The numbers live in data (`data/grades/grade_01.tres`), never in code.

## Rooms (no S)
The player stands at one spot (head at 0, 1.6, 1) and turns. Clicking the outer 6% of the screen turns: right is N→E→W, left is N→W→E.

| Room | View | Contents (greybox) |
|---|---|---|
| N (work) | 38° down at the table | The tray (0.6 × 0.36 m inner at scale 1, sand) with the collection box to its right and the robotic arm (once bought) to its left. Wall crayons M1.1 and M1.2; the crayon sun. |
| E (hand-in) | Square on, 15° down | The Collector: monitor (report), insertion hatch, **lever**. Crayon M1.3 with a left arrow and the crayon cat on the wall. Armchair, cone lamp and striped rug to the left; the painted door with no opening function to the right. |
| W (shop) | Square on, 14° down; leans in 0.3 m | The CRT catalog on a stand, with the delivery hatch below it. Empty bookshelf to the left; the window with a painted garden and curtains to the right; the crayon cloud above. |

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
| Sample value | 40 tokens | `ProductDef.base_value` |
| Hand-in time | 2 s | `GradeDef.handin_seconds` |

## Catalog (8b, 46 steps)
Until the visor is bought, it is the only item listed. After that, the next step of every branch is listed. The branch sizes follow `level-1-room.md`.

Effects apply in branch order: `=` sets, `+` adds, `×` multiplies. Food and filler use `=`, so only the current one applies; toys use `+`, so they add up. Names and effects are placeholders.

| Branch | Step | Cost | Effects |
|---|---|---|---|
| Visor & skills | Visor | 15 | — |
|  | Skill: Steady Hands | 45 | clean_rate ×1.25 |
|  | Skill: Firm Grip | 68 | break_speed ×1.3 |
|  | Skill: Batch Estimate | 90 | estimate =1 |
|  | Skill: Quick Release | 112 | handin_time ×0.75 |
|  | Skill: Quality Control | 150 | qc =1 |
|  | Skill: Thorough Shake | 195 | clean_rate ×1.25 |
|  | Skill: Soft Touch | 240 | break_speed ×1.3 |
|  | Skill: Lever Technique | 300 | handin_time ×0.75 |
|  | Skill: Plan Discipline | 360 | plan_bonus ×1.5 |
| Hand & scoops | Gloves | 30 | clean_rate ×1.25 |
|  | Scoop | 60 | scoop_capacity =2 |
|  | Scoop · Deep | 120 | scoop_capacity =3 |
|  | Scoop · Wide | 210 | scoop_capacity =4 |
|  | Scoop · Pro | 338 | scoop_capacity =5 |
|  | Scoop · Executive | 525 | scoop_capacity =6 |
| Filler | Clumping Filler | 38 | contamination =0.45 |
|  | Silica Filler | 90 | contamination =0.35 |
|  | Pellet Filler | 188 | contamination =0.25 |
|  | Premium Filler | 338 | contamination =0.15 |
| Food | Premium Kibble | 52 | inflow =9 |
|  | Gourmet Pouches | 112 | inflow =12 |
|  | Fresh Fish | 225 | inflow =16 |
|  | Banquet Feeder | 390 | inflow =20 |
| Toys | Feather Toy | 30 | quality +0.04 |
|  | Bell Ball | 45 | quality +0.04 |
|  | Catnip Mouse | 64 | quality +0.04 |
|  | Laser Dot | 86 | quality +0.04 |
|  | Scratching Post | 112 | quality +0.04 |
|  | Tunnel | 142 | quality +0.04 |
|  | Climbing Tower | 180 | quality +0.04 |
|  | Puzzle Feeder | 225 | quality +0.04 |
|  | Robot Mouse | 278 | quality +0.04 |
|  | Cat Hammock | 338 | quality +0.04 |
| Box | Box · 8 | 38 | box_capacity =8, handin_time ×0.95 |
|  | Box · 12 | 90 | box_capacity =12, box_monitor =1 |
|  | Box · 20 | 195 | box_capacity =20, handin_time ×0.9 |
|  | Box · 30 | 375 | box_capacity =30, handin_time ×0.9 |
| Tray | Bigger Tray | 90 | inflow ×2, tray_capacity +6 |
|  | Family Tray | 225 | inflow ×2, tray_capacity +6 |
|  | Double Tray | 450 | inflow ×2, tray_capacity +6 |
|  | Industrial Tray | 675 | inflow ×2, tray_capacity +6 |
|  | Grand Tray | 900 | inflow ×2, tray_capacity +6 |
|  | LITTER BOX 9000 **(key)** | 1200 | — |
| Automation | Robotic Arm | 188 | arms =1 |
|  | Auto-Unload | 300 | auto_unload =1 |

The balance sim (`tests/sim/balance_sim.gd`) buys every step, cheapest first, and reaches the key upgrade at about **19.5 min** after 46 purchases; the target is 10–20 min (L1:11). It models:
- a bare hand at 6.5 s per piece and a scoop at 4 s per load;
- each load shaken for 1 s;
- an arm kept wound, and auto-unload;
- trips between rooms of 3 s.

Sample value is 40 tokens (`ProductDef.base_value`).

## Scoops
- A scoop replaces the bare hand at N. It is the pointer there: it follows at rate 22 and the cursor is hidden; the edge cursors still show.
- Press and hold to dig. The dig is 4 steps of 0.4 s, and the load is captured at 0.8 s. It takes up to the scoop's capacity of pieces within head length × 1.2 of the dig point (head 8 cm, growing with capacity).
- While carrying, shaking cleans every piece, and each can break.
- Releasing pours (roll 100° right; 0.18 s out, 0.15 s hold, 0.30 s back). Over the box the pieces go in one by one; anywhere else they fall back.

## Plans (after the visor)
- Standard 20, Extra 35 and Overtime 50 units handed in, with bonuses of 30 / 60 / 100 tokens. A bonus is paid at the hand-in that crosses its line.
- After Overtime a new round starts with targets and bonuses ×2.
- Progress shows on the visor and at the top of the CRT.

## Robotic arm and auto-unload
- Each click on the arm winds 30 s, up to 300 s.
- While wound it moves one tray piece into the box every 6 s, uncleaned, and waits when the box is full.
- Auto-unload pulls the lever when the box fills. The camera shakes only if the player is at E.

## Saving and offline
- The shift is saved with the slot: tokens, bought steps, box pieces, plans, arm wind and events already fired.
- It is saved on each hand-in, on each purchase, every 30 s, on Esc (which goes back to the main menu) and when the window closes. Continue resumes mid-grade. Finishing the grade clears it, and debug jumps never save.
- **Offline**, only the wound arm works, for at most its remaining wind (≤ 5 min; rule 19: minimal). With auto-unload it hands in full boxes.
- An `AUTOMATION REPORT` line shows on return. The wording is new [G] and needs the author's review.

## Messages

| When | Where | Key |
|---|---|---|
| Grade start | Crayon, N wall | `MGMT_1_1` |
| Box reaches capacity (first time) | Crayon, N wall | `MGMT_1_2` |
| First payout | Crayon, E wall, left arrow | `MGMT_1_3` |
| Every hand-in | Collector monitor | `MGMT_1_5` |
| Visor bought | Visor, auto-advance every 3 s | `MGMT_1_4_1..3`, `MGMT_THANK_YOU`, `MGMT_POO_PLEASE` |
| Plans issued (after M1.4) | Visor, auto | `MGMT_1_6_1..5` |
| First larger tray bought | Visor, auto | `MGMT_1_7_1..3`, `MGMT_POO_PLEASE` |
| Box · 12 bought (the third box) | Visor, auto; the box monitor bar turns on | `MGMT_1_8_1..2` |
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

## Polish (8c)
**Sound.** Named cues come from `data/audio/sound_bank.tres`. Every cue is a code-made placeholder until the author drops a file into its `stream`.

| Cue | When |
|---|---|
| `meow` | A piece drops |
| `plop` | A piece lands in the box |
| `rustle` | A dig, or a shake faster than 3 |
| `crack` | A piece breaks |
| `whoosh` | Turning |
| `lever`, `rumble` | The hand-in |
| `hatch` | The Collector hatch or the delivery flap |
| `rattle` | An order in the tube |
| `visor` | Putting the visor on |
| `chime` | Box · 12 (M1.8) |
| `purr` | Food or toys installed, heard from above |
| `scratch` | A crayon prompt or drawing |
| `shutters` | The filler drain |
| `music_habitat` | The 16-note loop; it drags and stops with the ending |

**Hand-in trip at E.**
- Turning to E with pieces in the box makes it rise into view, and N's box is gone meanwhile.
- Click the box to slide it into the hatch; the lever refuses (wobbles) until then.
- After the rumble the empty box sinks back to N. Turning away un-inserted sends it back too.
- Auto-unload inserts and pulls by itself.

**Delivery.**
- `DELIVERY IN PROGRESS` and a rattle, then after 1.5 s:
  - hand tools (visor, gloves, scoops) wait in the hatch (`DELIVERED. PLEASE COLLECT.`, [G] wording) and apply when clicked;
  - everything else is installed out of sight.
- Taking the visor plays the put-on (a frame rises, the screen dims), then the HUD and M1.4.

**Installed looks**, seen on turning back to N:
- the tray grows 8% per tray step (rebuilt, so its collisions stay correct);
- the box grows with capacity;
- the sand takes the filler's colour (`GradeDef.sand_colors`, indexed by the `sand_tint` stat).

**Filler replacement** plays on the first look at N after a filler purchase: rows of holes, the old sand drains, the shutters, new sand pours in its colour, and the marks are cleared. Pieces stay where they are (default for the open question).

**Sand marks.** Holding the bare hand on the sand draws a groove. A scoop dig leaves a furrow, and once the scoop is level, a spill. Marks are capped at 200.

**Hover and lean-in.** Pieces, the lever, the risen box, the hatch item, catalog rows and drawings highlight under the pointer. The store view leans 0.3 m toward the CRT (0.45 s) and leans back before a turn.

**Crayon drawings.** The sun (N), cloud (W) and cat (E) wobble and print a message for 3 s. `CRAYON_SUN/CLOUD/CAT` are placeholder lines for the author.

**For the author:**
- real sound files and the habitat tune;
- the three drawing messages and the `DELIVERED. PLEASE COLLECT.` / `AUTOMATION REPORT` wording;
- furniture placement and the overall look.
