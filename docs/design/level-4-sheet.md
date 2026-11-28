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
| N (assembly) | Along the bench: the cell rack (four shelves of five), the TESTER with its CHECK button, the DISCARD chute, the battery frame (one line of slots on a rail that runs on toward E), the BALANCE gauge, and the BALANCER dial. PATCH and the cat sit at the back right. |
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
- **Payout** = `base_value` (10) × capacity / 100 × the class multiplier (C 1, B `mult_b` 1.5, A `mult_a` 2.2) × (1 + `line_value`). Only a full frame goes to the stand.

## Systems (11b)
- **Breakdowns** (`machine_fault.gd`):
  - Each use may break a machine (`fault_chance`, 4%): a test, a frame reaching the balancer full, or a stand run.
  - One machine is down at a time. Sparks hang over it and the visor says `TESTER DOWN. CALL MAINTENANCE OR CLEAR BY HAND.`
  - Click PATCH and he rolls over and repairs it (`repair_time`, 8 s), or click the sparks ten times. With PATCH: Rounds he goes by himself.
- **Tester:**
  - The Precise Tester shows a defect in the quick test half the time.
  - PATCH's Defect Detection shows every one, including cells already tested.
  - The Automatic Tester tests the rack's cells one per `test_time` without the plate.
- **Sorting:**
  - Charge Bins keep tested cells in order of charge on the rack.
  - With the Charge Matcher, a click on an empty slot with an empty hand fills it with the usable cell nearest the line's charge.
  - Auto-Sorting fills empty slots every 0.5 s, but its pick is blurred by `sort_error` (±8 charge), so matching by hand stays better.
- **Intake:** Auto-Feed removes cells known to be defective from the rack.
- **Balancer:** with Auto-Balancing it runs by itself at rate 0.6 while the dial is at 0, but stops at `auto_balance_cap` (90%; 93% with the Precision Balancer). Only fine balancing by hand reaches class A (95%).
- **Stand:** Continuous Testing sends a full frame by itself 1.5 s after balancing stops.
- **Dispatch:**
  - PATCH's Automatic Passports seal a passed battery by themselves (PATCH 4.8). Their passport line never cuts off a beat.
  - Auto-Dispatch ships a sealed battery after 1.5 s; a pull by hand pays +10% (`manual_bonus`).
- **Frames:**
  - 8 → 16 (M4.5, PATCH 4.4) → 32 slots (M4.6, PATCH 4.6). A long line packs its slots closer and smaller so it stays within 0.76 m of bench.
  - Longer lines are worth more: `line_value` +25% / +60% / +110% on the payout.
- **Plans:** 40 / 100 / 200 cells shipped, paying 60 / 120 / 220; the next round doubles. The Eight-Slot Frame raises the quota by half (M4.3: `QUOTA IS INCREASED.`).
- **The Deep Archive reader** (W): each click shows the next record. Three old entries come first, then the navigation entry with no destination: `I have not put it away.` Reading it records **secret piece #2** (`tarek_line`) and, 3 s later the first time, PATCH 4.7.
- **Offline** (`AssemblyOffline`): only a fully automated line works while away (auto test, sort, balance, stand, passports, dispatch), for at most 300 s, and never above the automatic balancer's target. A breakdown stops it unless PATCH has Rounds. The visor shows `AUTOMATION REPORT: N BATTERIES DISPATCHED, N TOKENS.`

## Catalog (37 steps)
| Branch | Steps (cost) |
|---|---|
| Intake | More Shelves (24): 12 cells → Faster Feed (56) → Clean Supply (88): fewer defects → Cell Store (128): 20 cells → Better Suppliers (192): more B and A → Auto-Feed (240) → Express Feed (440) |
| Tester | Faster Tester (32) → Test Rig (72) → Precise Tester (120) → Deep Scanner (168) → Automatic Tester (260) |
| Sorting | Charge Bins (52) → Charge Matcher (136) → Auto-Sorting (280) |
| Frame | Eight-Slot Frame (100) → Sixteen-Slot Frame (320) → Thirty-Two-Slot Frame (800) |
| Balancer | Faster Balancer (40) → Lower Losses (80) → Auto-Balancing (220) → Fine Balancer (300) → Precision Balancer (480) → **PERFECT BALANCE** (2400, `Everything in the Works is brought level.`) |
| Stand | Faster Stand (36) → Second Stand (168) → Continuous Testing (272) → Load Bank (380): passes at 70% |
| Dispatch | Faster Dock (24) → Second Dock (144) → Auto-Dispatch (288) → Premium Contracts (520): B and A pay more |
| PATCH | Faster Repair (60) → Rounds (128) → Maintenance (180): half the breakdowns → Defect Detection (240) → Automatic Passports (340) |

Sim (`tests/sim/assembly_sim.gd`): PERFECT BALANCE at about **37 min** after all 37 purchases. That is 64 batteries, nearly all class C (61 C / 3 B / 0 A), with 3 stand failures.

## Looks (11c)
Installed looks (`installed_look.gd`):

| Look | Appears with |
|---|---|
| Cell store bin beside the rack | Cell Store |
| Feed tube over the rack | Auto-Feed |
| Lens on the tester | Precise Tester |
| Tester arm over the rack | Automatic Tester |
| Coloured bin tiles under the rack | Charge Bins |
| Green matcher screen | Charge Matcher |
| Yellow sorter gantry over the frame | Auto-Sorting |
| Long bed under the frame | Sixteen-Slot Frame |
| Motor by the balancer | Auto-Balancing |
| Second stand | Second Stand |
| Conveyor at E | Continuous Testing |
| Second hatch | Second Dock |
| Hoist | Auto-Dispatch |
| Passport printer | Automatic Passports |
| Gold plaque | Premium Contracts |
| Tool rack | PATCH: Rounds |
| Green scanner eye on PATCH | Defect Detection |

Other look changes:
- A row of gauges hangs on the back wall, and the DIRECTOR gauge sits at the front edge of the bench, under the console.
- The visor's text now has a dark outline in every grade, so it stays readable on Grade 04's white walls.
- Sound uses placeholders: the tester click, the stand hum, the electronic loop, the jam/repair cues, and the shared hum for the even tone.

## Messages
| When | Lines |
|---|---|
| Start | M4.1 (`FEEDSTOCK RECEIVED. YIELD: ONE DIRECTOR.` …), then PATCH 4.1 (the Deep Archive) |
| Every seal | M4.2 battery passport |
| First battery dispatched | PATCH 4.2 (the line) |
| Eight-Slot Frame | M4.3 (`THERE IS MORE TO PREPARE THAN WE KNEW.` …), then PATCH 4.3 (the Fall) |
| First failure on the stand | M4.4 (`A WEAK ONE BREAKS THE LINE.` …), then PATCH 4.5 (the Path) |
| Sixteen-Slot Frame | M4.5 (`ASKING IS HEAVY.` …), then PATCH 4.4 (the Gift) |
| Thirty-Two-Slot Frame | M4.6 (`THE ANCESTORS HEARD.` …), then PATCH 4.6 (gods) |
| Automatic Passports | PATCH 4.8 (the objection) |
| The archive's navigation entry | PATCH 4.7 (`A navigation entry. It has no destination.`) |
| A machine breaks down | `<MACHINE> DOWN. CALL MAINTENANCE OR CLEAR BY HAND.` (or `MAINTENANCE DISPATCHED.`) in the status lines |
| PERFECT BALANCE | M4.7 interleaved with PATCH 4.9 (click to advance), staged in the room; then cutscene 4's draft card, then the main menu while Grade 05 has no data |

**The PERFECT BALANCE ending in the room** (`perfect_balance_ending.gd`, on the shared `GradeEnding`). The camera turns back to N; the visor clears and the machines stand still. Each line stages one shot:

| Line | Shot |
|---|---|
| `ITEM INSTALLED` | Every gauge in the Works swings to center; the rhythm resolves to one even tone (the hum) |
| `You are the only thing here that is not level.` | The DIRECTOR gauge under the console swings off and will not settle |
| `CLASSIFIED AS BALLAST` | Rumble and shake |
| `I can swim. Briefly.` | **The carry:** the crane arm comes down, takes the console up and out along the line of batteries, each behind the one in front |
| `LOADING.` | Once the carry ends, the cat sails past; then a fade to black |

## Open questions: defaults used in this greybox
- **Battery classes:** three (C / B / A), like the Refinery's cells.
- **A deliberately low-class battery:** allowed. Any battery that passes the stand may be dispatched; balancing is optional above the stand's bar.
- **Testing is required before the frame:** an untested cell is refused. The deep check stays optional; that is the risk decision.
- **A part-full frame** cannot go to the stand.
- **Classes in long lines:** with 8 or more cells the worst cell is almost always C, so long batteries are nearly all class C. The `line_value` bonus pays for length instead. Class-aware matching (or bins by class) is a playtest question.
- **Two stands and several docks:** these are speed steps (stand and dispatch time halved) with a second stand or hatch as their look. There is still one battery at a time.
- **Archive records 1–3:** placeholder wording. Only the navigation entry's line and PATCH 4.7 are canon.
- **Not saved mid-action:** a battery at the stand comes back to N; a cell in hand goes back on the rack. The rack, frame, tester and dispatches are saved.
- **Words:** `CELL NOT TESTED.`, `CELL DISCARDED.`, `TEST PASSED.`, `TEST FAILED. CELLS RETURNED TO THE RACK.`, the breakdown notices, the automation report and the reading formats are mine.
