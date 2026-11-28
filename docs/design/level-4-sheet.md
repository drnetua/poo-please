# Grade 04 Assembly Works: level sheet (greybox: 11a loop, 11b systems, 11c look)

This is the build sheet for the greybox. Canon lives in `level-4-assembly.md`, `lines-management.md` (M4.x), `lines-patch.md` (PATCH 4.x), `cutscenes.md` §4 and `english-canon.md`, and wins over this sheet. **Every number here is a placeholder to be decided by playtest** (glossary rule 20). The numbers live in `data/grades/grade_04.tres` (`base_stats` and the catalog); the rules are in `scripts/systems/assembly_rules.gd`.

## Arrival
OPEN INTAKE runs the in-room ending, then cutscene 3, then **Grade 04**. The slot saves `last_grade = 4` with a fresh shift.
- The balance starts at 0.
- The visor stays on: Grade 04 has no gate step.
- Four cells already wait on the rack.
- From M4.1 the sign-off is `THE PATH MUST BE COMPLETED.` (`MGMT_PATH`), and it never changes back.

## Rooms
Style: clean and high-tech, with even, cold white light and not a mark anywhere. The wall says `THE PATH MUST BE COMPLETED.` A long, flawless line of cells stands behind the bench. The player stands at the same spot as before, using the same rig stations.

| Room | Contents (greybox) |
|---|---|
| N (assembly) | Along the bench: the cell rack (three shelves), the TESTER with its CHECK button, the DISCARD chute, the battery frame (one line of slots on a rail that runs on toward E), the BALANCE gauge, and the BALANCER dial. PATCH and the cat sit at the back right. |
| E (test and ship) | The TEST STAND (the battery slides in on the rail), SEAL with the class stamp above the stand, the cargo hatch, and the **DISPATCH** lever. |
| W (purchasing) | The CRT catalog terminal (no gate) and the Deep Archive reader. The reader is a prop until 11b. |

## Manual cycle
1. Cells arrive at `inflow` (8 per minute) and wait on the rack, up to `rack_capacity` (8). The flow waits and nothing is lost.
2. **Click a cell** to lift it; it hangs low and to the right in front of the camera. Turning is refused while a cell is in hand. Click the rack to put it back.
3. **Set it on the TESTER:** after a quick test (`test_time`, 1 s) the visor shows `CHARGE · CLASS`, and the cell gets its class colour (C gray, B blue, A gold) and a charge tag.
4. **CHECK** (optional) runs the slow deep check (`deep_check_time`, 3 s). It reveals a hidden defect (`DEFECT` / `NO DEFECT`); the tag then says `DEFECT` in red or `<charge> OK`.
   - A defective cell goes into the **DISCARD** chute (`CELL DISCARDED.`).
   - This is the risk decision: check every cell (slow), or take the chance of a failure on the stand.
5. **Lift the cell off the tester and click a frame slot.** Only a tested cell is accepted (`CELL NOT TESTED.`). A filled slot swaps: the new cell goes in, and the old one comes to hand.
6. **The gauge's needle** stands at center when the line is even and swings out with the spread. The visor shows `CAPACITY · STABILITY · CLASS`.
7. **Drag the BALANCER dial** (500 px covers the full sweep; 0 = off). While the frame is full, the charges move toward their mean. It stops by itself once the line is level.
8. **Turn to E and click the TEST STAND:** the full frame slides over and is tested under load (`stand_time`, 3 s).
   - **Passed** (`TEST PASSED.`): click **SEAL**, and the stamp drops. The **M4.2 battery passport** shows (`CELLS · CAPACITY · STABILITY · CLASS · DESTINATION: TOWER`). Pull **DISPATCH** to be paid; the frame comes back empty.
   - **Failed:** nothing is destroyed. The frame comes back and its cells return to the rack, so the defective one is still among them to be found. The first failure plays M4.4, then PATCH 4.5; later ones show `TEST FAILED. CELLS RETURNED TO THE RACK.`

## Cell and battery rules
- **Cell:** class C/B/A, weighted by the source quality (0.5 gives about 40% C, 40% B and 20% A). Its charge is `charge_mean` (100) ± `charge_spread` (20), a little higher for higher classes. It carries a hidden defect at `defect_chance` (5%).
- **Capacity** = the sum of the charges (M4.2: four cells give ≈ 412).
- **Stability** = the weakest charge / the strongest, so one weak cell drags the whole battery down.
- **Class:**
  - A: stability ≥ `class_a` (95%) and every cell A;
  - B: stability ≥ `class_b` (85%) and the worst cell at least B;
  - otherwise C.
- **Balancing** at dial rate r: each charge moves toward the mean by `balance_speed` (0.25) × r per second, and loses `balance_loss` (1.0) × r² per second. Faster is dearer: a high rate wastes capacity, and fine slow balancing is the way to A.
- **The stand** passes a battery with no defective cell and stability ≥ `pass_stability` (75%).
- **Payout** = `base_value` (10) × capacity / 100 × the class multiplier (C 1, B `mult_b` 1.5, A `mult_a` 2.2). Only a full frame goes to the stand.

## Catalog (11a: 9 steps)
| Branch | Steps (cost) |
|---|---|
| Intake | More Shelves (60): 12 cells → Faster Feed (140): inflow ×1.5 |
| Tester | Faster Tester (80): tests and checks in half the time |
| Frame | Eight-Slot Frame (250): 8 slots (M4.3, PATCH 4.3) |
| Balancer | Faster Balancer (100) → Lower Losses (200) → **PERFECT BALANCE** (800, `Everything in the Works is brought level.`) |
| Stand | Faster Stand (90) |
| Dispatch | Faster Dock (60) |

Sim (`tests/sim/assembly_sim.gd`): PERFECT BALANCE at about **19 min**, 34 batteries, 4 stand failures.

## Messages
| When | Lines |
|---|---|
| Start | M4.1 (`FEEDSTOCK RECEIVED. YIELD: ONE DIRECTOR.` …), then PATCH 4.1 (the Deep Archive) |
| Every seal | M4.2 battery passport |
| First battery dispatched | PATCH 4.2 (the line) |
| Eight-Slot Frame | M4.3 (`THERE IS MORE TO PREPARE THAN WE KNEW.` …), then PATCH 4.3 (the Fall) |
| First failure on the stand | M4.4 (`A WEAK ONE BREAKS THE LINE.` …), then PATCH 4.5 (the Path) |
| PERFECT BALANCE | M4.7 interleaved with PATCH 4.9 (click to advance); the cat sails past, fade; cutscene 4's draft card; the main menu while Grade 05 has no data |

## 11b adds (systems)
- **Catalog:** about 36–40 steps over the eight branches (Intake, Tester, Sorting, Frame, Balancer, Stand, Dispatch, PATCH).
- **The 16- and 32-slot frames:** M4.5 and M4.6, PATCH 4.4 and 4.6.
- **Automation:**
  - Tester: accuracy → automatic;
  - Sorting: bins by charge → auto-sorting;
  - auto-feed;
  - auto-balancing, which stops short of A;
  - two stands, then continuous testing;
  - several docks, then auto-dispatch with the manual speed bonus.
- **PATCH:**
  - repairs the tester, balancer and stand;
  - defect detection;
  - automatic passports (PATCH 4.8); a battery without a passport gets no class.
- **The Deep Archive reader:** PATCH's archive lines, and **Tarek's record** (secret piece #2, PATCH 4.7).
- Plans and minimal offline.

## 11c adds (look)
- Installed looks, sound and music.
- The in-room PERFECT BALANCE staging (cutscenes.md §4):
  - every gauge swings to center;
  - the one under the console stays off;
  - a crane arm carries the console along the line of batteries;
  - the slow-motion cat;
  - the hold.

## Open questions: defaults used in this greybox
- **Battery classes:** three (C / B / A), like the Refinery's cells.
- **A deliberately low-class battery:** allowed. Any battery that passes the stand may be dispatched; balancing is optional above the stand's bar.
- **Testing is required before the frame:** an untested cell is refused. The deep check stays optional; that is the risk decision.
- **A part-full frame** cannot go to the stand.
- **Offline:** none in 11a (the default offline model does nothing here); 11b decides.
- **Not saved mid-action:** a battery at the stand comes back to N; a cell in hand goes back on the rack. The rack, frame, tester and dispatches are saved.
- **Words:** `CELL NOT TESTED.`, `CELL DISCARDED.`, `TEST PASSED.`, `TEST FAILED. CELLS RETURNED TO THE RACK.` and the reading formats are mine.
- **Sound:** placeholders (ToneSynth): the tester click, the stand's hum, an electronic loop at 128 bpm, plus the shared cues.
