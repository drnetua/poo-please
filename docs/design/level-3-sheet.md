# Grade 03 Refinery: level sheet (greybox: 10a loop, 10b systems, 10c look)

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
| W (laboratory and purchasing) | The CRT catalog terminal (no gate), the lab bench with flasks, and the paper stack, which holds Lerato's note. |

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

## Systems (10b)
- **Processes** (Laboratory):

  | Process | Time | Purity | Recovery |
  |---|---|---|---|
  | Balanced | ×1 | ×1 | — |
  | Fast | ×0.6 | ×0.8 | — |
  | Precision | ×1.5 | ×1.15 | +5% |

  A process switch appears by the tray once a second process exists; click it to cycle.
- **Laboratory:**
  - *Analysis* adds `RESONANCE ≈ n` to the sample readings, off by up to ±`lab_error`.
  - *Forecasting* shows `FORECAST: CLASS x` during a run.
- **Resonance:**
  - *Recipes:* a loaded batch puts the dial within ±0.05 of its spot.
  - *Auto-Tuning* (PATCH 3.5): the dial follows the drifting spot, but `auto_error` (0.06) off it. A hand on the dial overrides it and does better; that is the manual-action bonus.
- **Intake:** *Auto-Loading* loads the next batch and starts the run by itself.
- **Extraction:** the *Second Line* (M3.4, PATCH 3.4, quota ×2) runs a second crate alongside on the automatic tuner. It shares heat: ×1.5 heat rate.
- **Stabilization:** *Automatic Transfer* stabilizes and presses by itself.
- **Cell press:** *Auto-Dispatch* sends a rack that is full, or can't take the next cartridge, after 2 s. A pull by hand pays +10%.
- **Coolant leaks:** a run may spring one (`leak_chance` 0.1). While it leaks the loop does not cool; vent by hand. The visor reads `COOLANT LEAK. CALL MAINTENANCE OR CLEAR BY HAND.`
  - Click PATCH to send him (`repair_time` 8 s), or click the pipe ten times.
  - *PATCH: Rounds* sends him by himself. He also picks up a fault that happened while he was busy; this fix applies to the Hall too.
- **PATCH branch:**
  - Calibration: drift ×0.4.
  - Overheating Forecast: `OVERHEAT IN n S` under 20 s; the lab estimate also gets tighter.
  - The run report every fourth run: `Run report. Lost to tuning / feed / contamination`.
- **Heat** stops at 150% on the gauge.
- **Residue:** a run that recovers under 60% sends half the batch back to the hopper, with the unrecovered potential. It is reprocessed before new crates (stored in `GradeState.box`). Potential never grows.
- **Plans:** issued from the start. Standard 20, Extra 50, Overtime 90 cells dispatched, paying 40 / 80 / 150, ×2 each round.
- **Lerato's note** (secret piece 1 of 3; scene 3.7, optional):
  - Click the paper stack at W: three routine forms (R-3, R-7, R-12), then `PAPER, IN PENCIL: …it is still there. It has not moved. It is close. It has been close for a very long time.`
  - Reading it records `lerato_note` in `ProfileState.secret_pieces` and saves at once.
  - The first time, PATCH says `That is not a refinery document.`
- **Offline (minimal):** only with auto-loading, auto-tuning, auto-transfer and auto-dispatch. At most 300 s, balanced process at medium feed, the tuner's match. Only full racks go out. A leak stops it unless PATCH: Rounds is bought.

## Catalog (37 steps)
Prices are the generator's base list × 0.35.

| Branch | Steps (cost) |
|---|---|
| Intake | Larger Hopper (14) → Fast Metering (31) → Intake Silo (77) → Auto-Loading (140) → **OPEN INTAKE** (1750) |
| Separation | Better Screens (21) → Pre-Wash (52) → Automatic Separation (122) — contamination −0.05 / −0.08 / −0.1 |
| Extraction | Efficient Chamber (28) → Higher Feed (63) → Second Line (175) → Chamber Lining (315) |
| Resonance | Better Instruments (21) → Recipes (56) → Auto-Tuning (158) → Fine Instruments (280) |
| Cooling | Pump (18) → Heat Exchanger (49) → Recovery Loop (133) → Cryo Jacket (262) |
| Stabilization | Fast Stabilizer (16) → Larger Cartridges (59) → Automatic Transfer (147) → Quick Cure (245) |
| Cell press | Larger Rack (24) → Quality Test (70) → Auto-Dispatch (168) → Big Rack (227) → Higher Classes (350) |
| Laboratory | Analysis (24) → Fast Process (66) → Precision Process (140) → Forecasting (227) |
| PATCH | Faster Repair (31) → Rounds (77) → Calibration (126) → Overheating Forecast (192) |

`tests/sim/refinery_sim.gd` puts OPEN INTAKE at about **36 min** after 37 purchases, inside the draft's 30–45. Grade 01 is at 19.5 and the Hall at 33.4.

## Looks (10c)
Purchases change how the Refinery looks (`installed_look.gd`):

| Look | Appears with |
|---|---|
| Intake silo | Intake Silo |
| Loader arm | Auto-Loading |
| Three separator boxes | The Separation steps |
| Second reactor with a lit window | Second Line |
| Tuner motor | Auto-Tuning |
| Recipe cards | Recipes |
| Heat-exchanger fins | Heat Exchanger |
| Blue loop ring | Recovery Loop |
| Cryo jacket on the reactor | Cryo Jacket |
| Transfer band at E | Automatic Transfer |
| Hoist over the hatch | Auto-Dispatch |
| Quality tester | Quality Test |
| Lab analyzer at W | Analysis |
| Tool rack | PATCH: Rounds |
| Forecast screen on PATCH's back | Overheating Forecast |

## Messages

| When | Lines |
|---|---|
| Start | M3.1 (`FREIGHT RECEIVED. CONDITION: ACCEPTABLE.` …), then PATCH 3.1 |
| Every run | M3.2 run summary. If a beat is playing it stays in the readings line instead. |
| Every 4th run | PATCH's run report |
| Second Line | M3.4 (`ALL REFINING QUOTAS ARE INCREASED BY 100%` …), then PATCH 3.4 (the Accord) |
| Auto-Tuning | PATCH 3.5 (the Walk) |
| First rack of 12+ cells | PATCH 3.6 (`A long way.`) |
| Lerato's note | PATCH 3.7 |
| First cartridge | PATCH 3.2 (the Seed) |
| First cell | M3.3 (`YIELD PER SMALL HUNTER HAS DECLINED AGAIN.` …), then PATCH 3.3 (light) |
| Every seal | M3.5 manifest |
| OPEN INTAKE | M3.6 interleaved with PATCH 3.8 (click to advance), staged in the room; then cutscene 3's draft card, then the main menu while Grade 04 has no data |

**The OPEN INTAKE ending in the room** (`open_intake_ending.gd`, on the shared `GradeEnding`). The camera turns back to N; the visor clears and the machines stand still. Each line stages one shot:

| Line | Shot |
|---|---|
| `ITEM INSTALLED` | The hopper's walls fold open and it glows amber |
| `QUERY` | The console creeps toward the intake |
| `I would step back.` | PATCH backs away |
| `CLASSIFIED AS FEEDSTOCK` | Rumble and shake |
| `Keep your arms inside the console.` | **The ride:** into the hopper, past the reactor, turning to E, through the stabilizer and the press |
| `ACCEPTING.` | Once the ride ends, the cat leaves PATCH and sails past the camera; then a fade to black |

## Open questions: defaults used in this greybox
- **Cell classes:** three (C / B / A).
- **Tuning:** drag dials with a hum (user decision). No match number is shown; the hum, the glow and, once bought, the lab estimate are the readout.
- **Part-full racks:** allowed, at −20%.
- **Second line:** runs on the automatic tuner even before Auto-Tuning is bought. The player tunes one line by hand.
- **Leaks:** the Refinery's only fault. Hand-clearing takes ten clicks.
- **PATCH branch:** Faster Repair → Rounds → Calibration → Overheating Forecast. This is the table's repair → calibration → forecast, with Rounds added.
- **Forms R-3, R-7, R-12:** placeholder wording. Only the note and PATCH 3.7 are canon.
- **Words:** `HIGH` / `OVERHEATED`, the leak notice, and the run-report wording are mine.
- **Not saved mid-run:** the sample in the tray, a running batch and the run-report counter. The hopper, residue, waiting cartridges, rack, seal, dispatches and plans are saved.
- **Sound:** placeholders (ToneSynth): the hum, crystal, press, plus the shared cues.
- **Sound now starts off by default** (Master 0 in `Settings`); the player turns it up in Options.
