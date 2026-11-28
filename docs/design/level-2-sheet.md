# Grade 02 Hall: level sheet (greybox 9a)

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
| N (belt) | The belt from the habitats, the scanner pad under the stopper, the red stopper button, the diverter lever with its lane lamp, three chutes (Premium yellow, Standard grey, Cleaning blue) and the cleaning line. PATCH (tracked, gray/yellow, blue and amber lenses, tabby on top) idles beside the belt. Beyond: rows of lit habitats. The heated pool is in plain view. One work lamp; the rest is dark. |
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

## Catalog (9a starter, 8 steps)

| Branch | Step | Cost | Effect |
|---|---|---|---|
| Habitats | Habitats · 2 → Habitats · 4 | 60 → 200 | habitats =2 → =4 (4 plays M2.3 and PATCH 2.4) |
| Belt | Faster Belt | 80 | belt_speed ×1.5 |
| Inspection | Fast Scanner | 70 | scan_time ×0.5 |
| Cleaning | Second Cleaning Line | 90 | clean_time ×0.5 |
| Dispatch | Small Crate → Large Crate → **CLEAR FLOOR** | 100 → 250 → 800 | crate_capacity =10 → =16 → key upgrade |

`tests/sim/hall_sim.gd` puts CLEAR FLOOR at about **16.8 min**. It models a player who scans everything, sorts by true quality and cleans good-but-dirty containers.

## Messages

| When | Lines |
|---|---|
| Start | M2.1 (`ASSIGNMENT: COLLECTION SUPERVISOR, GRADE 02.` …), then PATCH 2.1 |
| Every seal | M2.2 manifest |
| Third dispatch | PATCH 2.3 (the question; stage directions dropped) |
| Habitats · 4 | M2.3 (`REVISED TARGETS.` …), then PATCH 2.4 (Zara) |
| CLEAR FLOOR | M2.7 interleaved with PATCH 2.9 (click to advance), then cutscene 2's draft card, then the main menu while Grade 03 has no data |

PATCH lines show on the visor tagged `PATCH:` in sentence case: keys starting with `PATCH_` get the PATCH speaker.

## Open questions: defaults used in this greybox
- **Part-full crates:** allowed, at −20%.
- **Discard lane:** none (glossary: jams stop flow, nothing is destroyed).
- **PATCH branch:** repair → diagnostics → rescan, per the table (9b).
- **Predecessor cards:** open on the habitat in the Hall (9b).
- **Scanner:** the manual scanner is the default, not a purchase.
- **`HANDS ON SHIFT`:** the habitat count.
- **The cleaner's queue is not saved.** Containers in cleaning at save time are lost, and so are the ones on the belt; the crates are saved.

## 9b adds
- The full catalog of about 36–40 steps: habitats 8 and 16, belt buffer and parallel, the automatic scanner, the powered and automatic diverter, continuous cleaning, auto-dispatch, the PATCH branch.
- Jams, with PATCH repair, diagnostics and the shift report.
- Predecessor cards (M2.6 plus PATCH 2.7), PATCH 2.5, 2.6 and 2.8, M2.4 and M2.5, plans and the quota.
- The manual-action bonuses and minimal offline progress.

## 9c adds
The look (wet concrete, rust, the habitats growing with purchases), sound, and cutscene 2's detail.
