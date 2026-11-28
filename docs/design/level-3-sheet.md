# Grade 03 Refinery: level sheet (greybox 10a)

This is the build sheet for the greybox. Canon lives in `level-3-plant.md`, `lines-management.md` (M3.x), `lines-patch.md` (PATCH 3.x), `cutscenes.md` §3 and `english-canon.md`, and wins over this sheet. **Every number here is a placeholder to be decided by playtest** (glossary rule 20). The numbers live in `data/grades/grade_03.tres` (`base_stats` and the catalog); the rules are in `scripts/systems/refinery_rules.gd`.

## Arrival
CLEAR FLOOR runs the in-room ending, then cutscene 2, then **Grade 03**. The slot saves `last_grade = 3` with a fresh shift.
- The balance starts at 0.
- The visor stays on: Grade 03 has no gate step.
- One crate is already waiting in the hopper.

## Rooms
Style: cleaner and brighter than the Hall, but still neglected industrial. Gray daylight comes through dirty skylights; there are green-gray walls, tanks and rust streaks. The player stands at the same spot as before, using the same rig stations.

| Room | Contents (greybox) |
|---|---|
| N (reactor) | The intake hopper (crates from the Halls), the sample tray, the reactor (a window with the crystal, a heat thermometer, an out chute). Along the front edge: the FEED wheel, the RESONANCE dial, the COOLANT lever and the RUN trigger. PATCH (with a cosmetic dent) and the cat sit beside the reactor. |
| E (cells) | Waiting cartridges, the STABILIZER, the PRESS, the rack, the cargo hatch, the **DISPATCH** lever. |
| W (laboratory and purchasing) | The CRT catalog terminal (no gate), the lab bench with flasks, and the paper stack. In 10a the stack is a prop; Lerato's note arrives in 10b. |

## Manual cycle
1. Crates arrive at `inflow` (3 per minute) and wait in the hopper, up to `hopper_capacity` (4). The flow waits and nothing is lost.
2. **Click the hopper:** a sample goes into the tray. The visor shows `MASS · POTENTIAL · CONTAMINATION`.
3. **Drag the RESONANCE dial** left and right; 500 px covers the full sweep. The hum's pitch (0.6× → 1.5×) and the crystal's glow rise as the dial nears the batch's sweet spot. The spot is set by the feedstock (`RefineryRules.sweet_spot`), so every batch sings somewhere else.
4. **Drag the FEED wheel:** more feed runs faster but is less pure and hotter.
5. **Click RUN:** the run takes `run_time × (1.5 − feed)` (12 s at the middle).
   - The crystal grows in the window.
   - The sweet spot drifts by `drift` (0.01 per second), so a small correction mid-run pays.
   - The visor shows `RUN %` and `HEAT %`.
6. **Heat:** feed heats at `heat_rate × 2 × feed` per second and the loop cools at `cooling` per second. **Click COOLANT** to vent `vent` (0.3). Above 100% the run throttles to half speed; nothing is destroyed.
7. **The run ends:** a cartridge goes to E and the M3.2 run summary shows (`SEED RECOVERED`, `PURITY`, `HEAT`, `UNRECOVERED`). The first cartridge plays PATCH 3.2 after 4 s.
8. **At E:**
   1. Click the **stabilizer** to stabilize the oldest cartridge (`stabilize_time`, 3 s).
   2. Click the **press** to turn it into cells on the rack. The first cell plays M3.3, then PATCH 3.3.
   3. Click the **rack** to seal it; the M3.5 manifest shows `DESTINATION: HARBOR`.
   4. Pull **DISPATCH**.

## Run and cell rules
- **Match:** 1 at the spot, falling to 0 at ±`res_window` (0.15). The run's quality is the average match over the run.
- **Recovered:** 30% → `yield_max` (85%) with the match. **Seed** = mass × potential × recovered; potential never grows.
- **Purity** = match × (1 − 0.5·contamination) × (1 − 0.3·feed).
- **Heat label:** `NOMINAL` up to 80% peak; above that, `HIGH` and `OVERHEATED` (both placeholder words).
- **Cells:** ⌈seed / `cell_seed` (0.25)⌉ cells, all of one class: **A** at purity ≥ 0.8, **B** at ≥ 0.6, otherwise **C**. The press refuses if the rack can't take them all.
- **Payout:** `base_value` (12) × 1.0 / 1.5 / 2.2 for C / B / A. A part-full rack goes at −20%, the same rule as Grade 02. The manifest's `CLASS` is the most common class on the rack.

## Catalog (10a starter, 8 steps)

| Branch | Step | Cost | Effect |
|---|---|---|---|
| Intake | Larger Hopper → Fast Metering → **OPEN INTAKE** | 40 → 90 → 600 | hopper_capacity =8; inflow ×1.5; key (`Accepts any feedstock.`) |
| Resonance | Better Instruments | 60 | res_window ×1.4 |
| Cooling | Pump | 50 | cooling ×2 |
| Extraction | Efficient Chamber | 80 | yield_max +0.07 |
| Stabilization | Fast Stabilizer | 45 | stabilize_time ×0.5 |
| Cell press | Larger Rack | 70 | rack_capacity =12 |

`tests/sim/refinery_sim.gd` puts OPEN INTAKE at about **14.7 min**. Its player:
- dials to within ±0.06 of the spot at feed 0.4;
- vents above 80% heat;
- walks to E for every cartridge.

## Messages

| When | Lines |
|---|---|
| Start | M3.1 (`FREIGHT RECEIVED. CONDITION: ACCEPTABLE.` …), then PATCH 3.1 |
| Every run | M3.2 run summary. If a beat is playing it stays in the readings line instead. |
| First cartridge | PATCH 3.2 (the Seed) |
| First cell | M3.3 (`YIELD PER SMALL HUNTER HAS DECLINED AGAIN.` …), then PATCH 3.3 (light) |
| Every seal | M3.5 manifest |
| OPEN INTAKE | M3.6 interleaved with PATCH 3.8 (click to advance), then cutscene 3's draft card, then the main menu while Grade 04 has no data |

## Open questions: defaults used in this greybox
- **Cell classes:** three (C / B / A).
- **Processes:** only *balanced* in 10a. Fast and precision come in 10b.
- **Tuning:** drag dials with a hum (user decision). No match number is shown; the hum and the glow are the readout.
- **Part-full racks:** allowed, at −20%.
- **Not saved mid-run:** the sample in the tray and a running batch. The hopper, waiting cartridges, rack, seal and dispatches are saved.
- **PATCH:** idles (the shared `scripts/gameplay/patch_unit.gd`, now belt-optional).

## 10b adds
- The full catalog of about 36–40 steps over the nine branches of `level-3-plant.md`.
- The fast and precision processes; recipes; auto-tuning (PATCH 3.5); a second line (M3.4 quota +100%, PATCH 3.4).
- PATCH's repair and cooling, calibration (less drift), overheating forecast, and run report.
- Plans; PATCH 3.6 on a large dispatch.
- **Lerato's note** in the W paper stack: secret piece #1, PATCH 3.7.
- Residue reprocessing; the manual-action bonuses; minimal offline.

## 10c adds
- The look and installed looks, and sound (a real hum, crystal song, press).
- The in-room OPEN INTAKE staging: the ride through the line, the slow-motion cat.
