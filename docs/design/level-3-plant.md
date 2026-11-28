# Poo, Please. — Grade 03: Refinery (mechanics, draft v1.2)

Base: the drafts of 14 Nov 2026 (Grades 2–5 Proposal, Grade 3 Core Loop Spike), adapted to the decisions in `story/game-story.md` and `design/level-2-hall.md`. **[D]** author's decision; the rest is a proposal until approved.

## Role and scale
- [D] Rank: **Refinery Manager, Grade 03**. The player arrives as freight, together with the console.
- Task: extract crystals from the crates arriving from the Halls and press them into **Energy Cells**.
- The challenge moves from "where to send the batch" to "how to process it and where to find capacity".
- [D] Everything from zero: balance 0, a new scale.
- [D] Halls are sources with parameters (inflow, quality, contamination).

## Workstation (three rooms by compass)
| Room | What is there |
|---|---|
| **N (center)** | Hopper, sample tray, reactor window, resonance dial, feed wheel, coolant lever, trigger |
| **W (left)** | Laboratory and purchasing terminal: batch properties, recipes, upgrades, plans |
| **E (right)** | Stabilizer, cell press, quality test, rack, cargo hatch, DISPATCH lever |

## Product
- Input: a **crate** from a Hall. Properties: mass, potential (fixed), contamination.
- [D] Output: **Energy Cells only**. Crystals are an intermediate state and are not sold separately.
- Four separate quantities: **yield** (how much potential was recovered), product **purity**, **throughput**, **heat**. No single upgrade raises all of them.
- A batch's potential never grows: processing only decides what share of it is recovered and how pure.
- Tokens are paid only for dispatched cells.

## One manual cycle
1. A crate arrives. The player pulls a sample into the tray.
2. The laboratory shows mass, potential, contamination.
3. The player picks a process: **fast**, **balanced** or **precision** (only balanced at first).
4. Meters material into the separator with the feed wheel.
5. Tunes the reactor: **resonance** (find the point where the crystals "sing"), **feed** (speed against quality), **coolant** (keep it from overheating). Crystals are seen growing in the window.
6. Trigger. The machine issues a crystal cartridge and a summary: recovered, purity, time, heat, unrecovered potential.
7. Turn to E: cartridge → stabilizer → press → finished cell → test → rack.
8. A full rack: seal, pull the DISPATCH lever. Tokens are paid.
9. Tokens go on upgrades in W.

## The player's main decision
- Different batches and plans call for different processes: fast fills a routine shipment, precision yields a higher-class cell.
- Shared limits (cooling, stabilizer, press, storage) decide which choice is best right now.
- Overheating throttles the machines but destroys nothing. A poor run leaves residue that can be reprocessed.

## Keeping the tuning from getting old
- The feedstock shifts the useful resonance range; it is a skill, not a guess.
- The reactor drifts slowly and needs occasional small corrections, not twitch reactions.
- Good settings are saved as a recipe. Later upgrades reduce drift; then auto-tuning arrives.

## Manual action after automation
- [D] Manual action helps.
- Manual tuning gives higher yield and purity than automatic.
- Reallocating coolant between lines by hand saves a valuable run.
- Manual dispatch earns a speed bonus.

## PATCH in this grade
- Principle: his useful work is the report.
- **Repair and cooling:** maintains the loop, fixes leaks and overheating.
- **Calibration:** reduces reactor drift.
- **Run report:** explains where potential was lost and why. The player needs it to improve the next run. The same report goes upward.
- PATCH's upgrade branch: faster repair → calibration → overheating forecast.

## Upgrade branches
| Branch | Steps (indicative) |
|---|---|
| Intake | hopper capacity → fast metering → auto-loading → **OPEN INTAKE** |
| Separation | better screens → pre-wash → automatic separation |
| Extraction | more efficient chamber → higher feed → second line |
| Resonance | better instruments → recipes → auto-tuning |
| Cooling | pump → heat exchanger → recovery loop |
| Stabilization and storage | faster stabilizer → larger cartridges → automatic transfer |
| Cell press | basic press → quality test → higher cell classes |
| Laboratory | analysis accuracy → new processes → forecasting |
| PATCH | repair → calibration → forecast |

- Target from the draft: 36–40 purchases.

## Key upgrade
- [D] **OPEN INTAKE.** Top-class intake: the last and most expensive step of the Intake branch. Catalog line (proposal): `Accepts any feedstock.`
- [D] `MANAGER IS CLASSIFIED AS FEEDSTOCK. NO LOSS IS PROJECTED.`
- [D] The player, with the console, rides through their own line from the inside and comes out the far end, at the Assembly Works. Promotion to Grade 04.
- The cutscene is a chance to show from inside everything the player tuned from outside: separator, reactor, stabilizer, press.
- [D] The slow-motion cat sails past the camera.
- Open: what the player sees inside that cannot be seen from the console.

## Five phases
1. **First crystal.** One batch, one reactor, everything by hand. The player sees a crystal for the first time.
2. **Yield against purity.** Analysis, varied batches, new processes, the first cooling loop.
3. **Cells.** Stabilizer and press; extraction speed runs into what is further down the line.
4. **Parallel refinery.** A second line, shared heat and storage, recipes, auto-tuning.
5. **OPEN INTAKE.** The ride through the line; arrival at the Assembly Works.

## Story in this grade
- PATCH tells the official version about the dolphins: the Walk, the Accord of the Shore, the Mira.
- The player believes: there is an Accord; we are partners.
- Cracks: finished cells go to the sea, not to the lights; quotas rise with no calculation; the documents say "Seed" where they should say "feedstock".
- Link to canon: the reactor descends from Noor's copper cavity; in the novella the crystals in it "sang".
- Optional: a fragment of Lerato's note among the papers (`story/side-lines.md`).
- Cats may appear as background.
- Scenes: `story/patch-scenes.md` 3.1–3.8, `story/management-scenes.md` M3.1–M3.6.

## Open (can wait for the prototype)
- How many cell classes.
- Offline progress in this grade.
- Length: 30–45 minutes in the draft.
