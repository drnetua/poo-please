# Grade 02 Hall: level sheet (greybox: 9a loop, 9b systems, 9c look)

This is the build sheet for the greybox. Canon lives in `level-2-hall.md`, `lines-management.md` (M2.x), `lines-patch.md` (PATCH 2.x) and `english-canon.md`, and wins over this sheet. **Every number here is a placeholder to be decided by playtest** (glossary rule 20). The numbers live in `data/grades/grade_02.tres` (`base_stats` and the catalog); the rules are in `scripts/systems/hall_rules.gd`.

## Arrival
Buying LITTER BOX 9000 runs M1.9, then cutscene 1 and M1.10, then **Grade 02**. The slot saves `last_grade = 2` with a fresh shift.
- The balance starts at 0.
- The visor stays on: Grade 02 has no gate step, so `GradeState.visor_on` starts true.
- There are no crayon prompts.

## Rooms (no S)
The player stands at the same spot as in Grade 01 and the same rig stations are used.

| Room | Contents (greybox) |
|---|---|
| N (belt) | The belt from the habitats (a red jam lamp on a post), the scanner pad under the stopper, the red stopper button, the diverter lever with its lane lamp, three chutes (Premium yellow, Standard grey, Cleaning blue) and the cleaning line. PATCH (tracked, gray/yellow, blue and amber lenses, tabby on top) idles beside the belt; click him to call him to a jam. Beyond: three rows of habitats whose windows light up as the player buys habitats (4 → 7 → 12 → 20 → 29 lit), three of them with an amber card slot, and the player's own broken room (crayon-yellow walls, the sun, the tray) dark among them. The heated pool steams in plain view. Wet concrete with puddles, rust on the platform, light fog. One work lamp; the rest is dark. |
| E (dispatch) | The Premium and Standard crates on a shelf, the cargo hatch, the **DISPATCH** lever. |
| W (purchasing) | The CRT catalog terminal (shared with Grade 01). No gate: the catalog is open from the start. |

## Manual cycle
1. Containers arrive from the habitats at `inflow × habitats` (4 per minute per habitat). They ride the belt at `belt_speed` (0.25 m/s) and queue behind the stopper, up to 7 on the belt. The flow waits and nothing is lost.
2. **Press and hold** the front container for `scan_time` (1 s). The visor shows `VOLUME · QUALITY · CONTAMINATION`. Scanning is optional; an unscanned container is a guess.
3. **Click the diverter** to cycle Premium → Standard → Cleaning.
4. **Click the stopper** to send the container down the lane.
   - Premium and Standard fill their crate. A full or sealed crate refuses the release with a wobble.
   - Cleaning takes one container at a time for `clean_time` (4 s), lowers contamination by `clean_amount` (0.3, never quality), and puts it back at the start of the belt.
5. At E, **click a crate** to seal it. The M2.2 manifest shows on the visor; `HANDS ON SHIFT` is the habitat count.
6. **Pull DISPATCH.** Sealed crates go into the cargo hatch (1.5 s, rumble, shake), tokens are paid, and an empty crate takes each one's place.

## Lane and payout rules
- Container value is `base_value (30) × volume × quality × (1 − contamination)`, the same as Grade 01's `Economy`.
- **Premium:** a container that fits (quality ≥ 0.55 and contamination ≤ 0.3) pays ×1.6; a mis-sorted one pays ×0.6.
- **Standard:** pays ×1.0.
- **Part-full crate** (fewer than `crate_capacity`, 6 to start): −20% (user decision).
- Container quality is 0.45 ± 0.25, contamination 0.4. Sorting matters because the spread is wide; good but dirty containers are worth cleaning first.

## Systems (9b)
- **Jams.** Every release may jam the belt (`jam_chance` 0.04). The belt stops, the lamp lights, the visor reads `BELT JAMMED. CALL MAINTENANCE OR CLEAR BY HAND.` Nothing is lost.
  - **Click PATCH:** he rolls to the jam and works it off in `repair_time` (8 s).
  - **Click the jammed container:** each click removes `manual_clear` (0.1), so ten clicks clear it. This is the manual-action bonus: hands are faster than PATCH.
  - After **PATCH: Rounds** he goes by himself (`MAINTENANCE DISPATCHED.`).
  - The first repair plays PATCH 2.2.
- **Automation, by branch:**
  - **Inspection:** the automatic scanner reads the front container by itself, within ±`scan_noise` (0.12); the reading is tagged `· AUTO`. A hand scan still reads exactly and can lift a borderline container to Premium. **PATCH: Rescan** rescans doubtful readings (within the noise of a threshold) exactly.
  - **Sorting:** the powered diverter releases by itself every `release_time` (2 s) down the lane the player set. Automatic classification throws the diverter from the reading: a fit goes Premium, good but dirty goes to Cleaning, the rest Standard.
  - **Dispatch:** with auto-seal, full crates seal themselves. With auto-dispatch, sealed crates go out after 2 s; a pull by hand pays +10% (`manual_bonus`). Crates grow with their capacity.
- **PATCH's report.** Every 3 minutes: `PATCH: Shift report. Flow {n} per minute. Rejects {n}. Downtime {n} s.` Rejects are mis-sorted containers dispatched. The report is also logged ("the same summary goes upward"). It waits while a beat is playing.
- **Diagnostics** (`PATCH: Diagnostics`): the visor shows `BOTTLENECK:`, checked in this order:
  - `BELT JAM`;
  - `DISPATCH` (a crate full or sealed);
  - `CLEANING` (2+ waiting);
  - `INSPECTION` (belt full);
  - `INFLOW` (belt empty);
  - `NONE`.
- **Plans and quota.** Plans are issued from the start: Standard 30, Extra 70, Overtime 120 containers dispatched, paying 60 / 120 / 200, ×2 each round. The first completed plan plays M2.4 (`BONUS AWARDED: 60 TOKENS.`). Habitats · 4 raises the quota by 25% (M2.3, the `quota` stat).
- **Predecessor cards.** Click a lit habitat with a card slot to read M2.6 on the visor:
  - 14-3-0611, 187% (canon);
  - 14-3-0274, 164% (placeholder);
  - 14-3-0938, 151% (placeholder).

  The first card sends PATCH to stand by it for 6 s, and plays PATCH 2.7.
- **Offline (minimal).** Only a fully automated line works while the player is away: auto scan, classification, release, seal and dispatch. It runs for at most 300 s, the same as Grade 01's arm. Cleaning-bound containers are washed once and re-sorted, and only full crates go out. A jam stops it unless PATCH: Rounds is bought. The visor reads `AUTOMATION REPORT: … CONTAINERS SORTED, … CRATES DISPATCHED, … TOKENS.`
- **Not saved:** the belt queue, the cleaner queue and the report period. The crates, seals, dispatches and plans are saved.

## Catalog (36 steps)

Prices are the generator's base list × 0.45 (`gen_grade02.py`, default `PRICE`).

| Branch | Steps (cost) | Effects |
|---|---|---|
| Habitats | Habitats · 2 (27) → Fresh Bedding (40) → Habitats · 4 (90) → Better Diet (117) → Habitats · 8 (270) → Climate Control (360) → Habitats · 16 (810) | habitats =2/4/8/16; contamination −0.05; quality +0.05; quality +0.04 and contamination −0.05; Habitats · 4 also quota ×1.25 |
| Belt | Faster Belt (36) → Belt Buffer (68) → Belt Guides (135) → Fast Belt (225) → Parallel Belt (630) | belt_speed ×1.5; belt_buffer =12; jam_chance ×0.7; belt_speed ×1.5; release_time ×0.5 and belt_buffer +6 |
| Inspection | Fast Scanner (32) → Faster Scanner (99) → Automatic Scanner (202) → Calibrated Scanner (405) | scan_time ×0.5, ×0.6; auto_scan; scan_noise ×0.4 |
| Sorting | Powered Diverter (158) → Automatic Classification (315) → Fast Classification (495) → Grading Table (675) | auto_release; auto_sort (PATCH 2.6); release_time ×0.6; premium_mult +0.3 |
| Cleaning | Second Cleaning Line (40) → Strong Wash (108) → Third Cleaning Line (234) → Continuous Cleaning (450) | clean_time ×0.5; clean_amount +0.1; clean_time ×0.6; clean_time ×0.4 and clean_amount +0.1 |
| Dispatch | Small Crate (45) → Large Crate (112) → Auto-Seal (180) → Fast Hatch (248) → Auto-Dispatch (540) → Freight Crate (900) → **CLEAR FLOOR** (2700) | crate_capacity =10/16; auto_seal; dispatch_time ×0.5; auto_dispatch; crate_capacity =24; key |
| PATCH | Faster Repair (54) → Rounds (135) → Diagnostics (81) → Preventive Repair (292) → Rescan (450) | repair_time ×0.5; patch_auto; diagnostics; jam_chance ×0.5; rescan |

`tests/sim/hall_sim.gd` puts CLEAR FLOOR at about **33.4 min** after 36 purchases, inside the draft's 25–40 minutes. Grade 01 stays at 19.5. The sim:
- models hand play, then the powered diverter, then the self-running line;
- includes jams (cleared by hand, then by PATCH), cleaning, plans and dispatch trips;
- buys the cheapest affordable step each time.

## Looks (9c)
Purchases change how the Hall looks (`installed_look.gd`: a node shows once a stat crosses a threshold and grows in):

| Look | Appears with |
|---|---|
| Buffer hopper | Belt Buffer |
| Second band | Parallel Belt |
| Yellow guide rails | Belt Guides |
| Scan arch and eye | Automatic Scanner |
| Green calibration bar | Calibrated Scanner |
| Diverter motor | Powered Diverter |
| Lane-light board | Classification |
| Second and third tanks | Second and Third Cleaning Lines |
| Loop pipe | Continuous Cleaning |
| Seal press | Auto-Seal |
| Hoist over the hatch | Auto-Dispatch |
| Tool rack at PATCH's spot | Rounds |
| Screen on PATCH's back | Diagnostics |

Habitat windows light with the habitat count, and the crates grow with capacity.

## Messages

| When | Lines |
|---|---|
| Start | M2.1 (`ASSIGNMENT: COLLECTION SUPERVISOR, GRADE 02.` …), then PATCH 2.1 |
| Every seal | M2.2 manifest |
| First repair by PATCH | PATCH 2.2 |
| Third dispatch | PATCH 2.3 (the question; stage directions dropped) |
| First completed plan | M2.4 |
| Habitats · 4 | M2.3 (`REVISED TARGETS.` …), then PATCH 2.4 (Zara) |
| Habitats · 8 | M2.5 (`THE CONSULTATION POOL IS CLOSED FOR MAINTENANCE.`), then PATCH 2.5 |
| Automatic Classification (the first auto-sorter) | PATCH 2.6 (the door) |
| First predecessor card | M2.6 card, then PATCH 2.7 while he lingers |
| Habitats · 16 | PATCH 2.8 (Zara) |
| Every 3 min | PATCH's shift report |
| CLEAR FLOOR | M2.7 interleaved with PATCH 2.9 (click to advance), staged in the room (cutscene 2, shots 1–5); then cutscene 2's draft card, then the main menu while Grade 03 has no data |

**The CLEAR FLOOR ending in the room** (`clear_floor_ending.gd`). The camera turns back to N, and the visor clears to the key lines only. Each line stages one shot:

| Line | Shot |
|---|---|
| `ITEM INSTALLED` | Yellow clamps rise around the belt, scanner, cleaner and crates (hydraulics) |
| `PATCH: You are on the floor.` | Clamps rise around the console and PATCH; he looks down |
| `CLASSIFIED AS FREIGHT` | Rumble and shake |
| `PATCH: I am also on the floor.` | Everything, the console included, lifts and swings toward the hatch |
| `DISPATCHING.` | Slow motion: the cat leaves his casing and sails past the camera, legs spread, with a stretched meow; then a fade to black |

PATCH lines show on the visor tagged `PATCH:` in sentence case: keys starting with `PATCH_` get the PATCH speaker.

## Open questions: defaults used in this greybox
- **Part-full crates:** allowed, at −20%.
- **Discard lane:** none (glossary: jams stop flow, nothing is destroyed).
- **PATCH branch:** Faster Repair → Rounds → Diagnostics → Preventive Repair → Rescan. This is the table's repair → diagnostics → rescan, with an extra step at each end.
- **Predecessor cards:** open on the habitat in the Hall. Two of the three unit numbers and yields are placeholders; only 14-3-0611 / 187% is canon.
- **Scanner:** the manual scanner is the default, not a purchase.
- **`HANDS ON SHIFT`:** the habitat count.
- **Jams:** one kind (the belt). Sensor faults are not modelled.
- **Hand-clearing:** ten clicks. That beats PATCH by design ("manual action helps"); he matters when the player is away from N.
- **Habitat care** (bedding, diet, climate) sits in the Habitats branch: "habitats are sources with parameters".
- **Offline:** needs full automation, capped at 300 s.
- **Unsaved state:** the belt and cleaner queues are not saved.
- **Sound:** the new cues are ToneSynth placeholders: jam, repair, tracks, report, hydraulic, meow_slow.
