# Poo, Please. — Grade 02: Hall (mechanics, draft v1.2)

Base: the drafts of 14 Nov 2026 (Grades 2–5 Proposal, Grade 2 Core Loop Spike), adapted to the decisions in `story/game-story.md`. **[D]** author's decision; the rest is a proposal until approved.

## Role and scale
- [D] Rank: **Collection Supervisor, Grade 02** (Deon's rank in the novella).
- The player no longer works a scoop. They run the flow of containers from the habitats: receiving, inspection, sorting, cleaning, packing into crates, dispatch.
- The challenge moves from the piece to the batch and the bottleneck.
- [D] Everything from zero: balance 0, a new scale.

## Workstation (three rooms by compass)
| Room | What is there |
|---|---|
| **N (center)** | The belt, a stopper, a scanner, a diverter lever, three lanes |
| **W (left)** | Purchasing terminal: habitats, equipment, plans |
| **E (right)** | Crates for dispatch, the manifest, the DISPATCH lever, the cargo hatch |

## Product
- [D] **Habitats are simply sources with parameters** (inflow, quality, contamination). The player does not manage people; there is no Staff branch.
- Input: a **container** from a habitat. Properties: volume, quality (fixed), contamination.
- Output: a **crate**, a packed batch of one grade of material.
- Cleaning lowers contamination only, never quality.
- Tokens are paid only for a dispatched crate.

## One manual cycle
1. A container arrives on the belt; the stopper engages.
2. The player puts it on the scanner and holds the control.
3. The scanner shows volume, quality, contamination.
4. The player picks a lane with the diverter lever: **Premium**, **Standard** or **Cleaning**.
5. Releases the stopper. The container goes down the chosen lane.
6. The lanes fill crates. Cleaning has limited throughput and returns the batch to the belt.
7. A full crate: turn to E, manifest, seal, pull the DISPATCH lever. The crate goes into the cargo hatch. Tokens are paid.
8. Tokens go on upgrades in W.

## The player's main decision
- Four independent limits: inflow, inspection speed, cleaning capacity, dispatch speed.
- Strengthen one and the jam appears at another. The player chooses which bottleneck to widen next and where to send mixed batches.
- Jams stop the flow but destroy nothing.

## Manual action after automation
- [D] **Manual action helps.** Automation runs by itself, but the player's hands always add something.
- Proposed forms:
  - a manual scan is more accurate than the automatic one and can lift a batch to Premium;
  - throwing the diverter by hand clears a jam faster than the automation;
  - manual dispatch earns a speed bonus.

## PATCH in this grade
- Principle: his useful work is the report.
- **Repair:** clears belt jams and sensor faults. At first on the player's call, later by himself.
- **Diagnostics:** shows where the bottleneck is right now and why.
- **Shift report:** at the end of a cycle he issues a summary (flow, rejects, downtime). The player needs it to decide what to buy. The same summary goes upward.
- PATCH's upgrade branch: faster repair → preventive repair → automatic rescan of doubtful batches.

## Upgrade branches
| Branch | Steps (indicative) |
|---|---|
| Habitats | 2 → 4 → 8 → 16 sources |
| Belt | faster → buffer → parallel |
| Inspection | manual scanner → fast → automatic |
| Sorting | lever → powered → automatic classification |
| Cleaning | one line → two → continuous |
| Dispatch | small crate → large → auto-dispatch → **CLEAR FLOOR** |
| PATCH | repair → diagnostics → rescan |

- Target from the draft: 36–40 purchases.

## Key upgrade
- [D] **CLEAR FLOOR.** Top-class auto-dispatch: the last and most expensive step of the Dispatch branch. Catalog line (proposal): `Dispatches everything on the floor.`
- [D] It dispatches everything standing in the Hall, including the player's workstation.
- [D] On the visor: `SUPERVISOR IS CLASSIFIED AS FREIGHT. NO INJURY IS PROJECTED.`
- [D] The player is dispatched to the Refinery together with the console. Promotion to Grade 03.
- Mirror with the novella: `OCCUPANT = DÉCOR (FUNCTIONAL).`
- [D] The slow-motion cat sails past the camera.

## Five phases
1. **Welcome to the Hall.** PATCH introduces the place. One habitat, everything by hand.
2. **More habitats.** The queue grows; first purchases for inspection and the belt.
3. **Industrial jams.** Dirty batches and the cleaning line appear; jams.
4. **Automation.** Auto-sorting, auto-dispatch; manual action remains as a bonus.
5. **CLEAR FLOOR.** The supervisor is dispatched; arrival at the Refinery.

## Story in this grade
- PATCH tells Zara's line: why the habitats exist, why they look childish, why the door does not open.
- The player believes: a machine runs everything.
- Cracks: "the Hands", "the small hunters", "It is remembered" slip into Management's notices; the Hall has a heated pool with no explanation.
- From the belt the player can see the rows of habitats, among them their own broken room.
- A few high-yield habitats carry the card `PROMOTION REVERSED. RESULTS UNSATISFACTORY.` (`story/side-lines.md`).
- Scenes: `story/patch-scenes.md` 2.1–2.9, `story/management-scenes.md` M2.1–M2.7.

## Open (balance, can wait for the prototype)
- Whether a third action for rejects (discard) is needed or three lanes are enough.
- Offline progress in this grade.
- Whether a part-full crate can be dispatched at a penalty.
- Length: 25–40 minutes in the draft.
