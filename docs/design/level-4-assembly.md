# Poo, Please. — Grade 04: Assembly Works (mechanics, draft v1.2)

Designed from scratch; the drafts of 14 Nov 2026 had no such grade. **[D]** author's decision; the rest is a proposal until approved. Shared rules as in Grades 02–03.

## Role and scale
- [D] One gigantic assembly enterprise: the **Assembly Works**.
- [D] Rank: **Assembly Director, Grade 04**. The player arrives through their own line, as feedstock.
- [D] A battery is a distinct product with its own properties: **capacity, stability, class**.
- [D] The main feel: **charge balancing and quality control**.
- Everything from zero: balance 0, a new scale. Refineries are sources with parameters.

## Workstation (three rooms by compass)
| Room | What is there |
|---|---|
| **N (center)** | Cell rack, tester, battery frame with slots, balance gauge, balancer |
| **W (left)** | Purchasing terminal: frames, equipment, plans, battery passports |
| **E (right)** | Test stand, sealing, class stamp, cargo hatch, DISPATCH lever |

## Product
- Input: an **Energy Cell** from a Refinery. Properties: charge, class, hidden defect (present or not).
- Output: a **battery**.
  - **Capacity**: the sum of the cells' charges.
  - **Stability**: how even the cells are with one another. One weak cell drags the whole battery down.
  - **Class**: derived from stability and the class of the worst cell.
- Tokens are paid only for a dispatched battery that has passed the stand.

## The frame
- [D] **One line.** Cells in a frame stand one after another; there are no parallel rows.
- Difficulty grows with the length of the line (4 → 8 → 16 → 32), not with the shape of the layout.

## One manual cycle
1. Cells arrive on the rack.
2. The player puts a cell on the tester and sees its charge and class.
3. Picks a frame (4 slots at first) and places cells in the slots.
4. The balance gauge shows the spread between cells. The player matches like with like and swaps out the ones that stand apart.
5. The balancer: a dial evens the charge between cells. It costs time and a little capacity.
6. Turn to E: frame onto the stand, a test under load. The stand shows stability.
7. Passed: seal, class stamp, pull the DISPATCH lever. Tokens are paid.
8. Failed: the frame comes back for disassembly; the defective cell must be found and discarded.
9. Tokens go on upgrades in W.

## The player's main decision
- **Matching:** which cells go together. Even cells make a stable battery without long balancing.
- **Time against class:** balance longer for a higher class, or dispatch now at a lower one.
- **Risk:** check every cell for a defect (slow), or take the chance and get a failure on the stand.
- Bottlenecks: cell inflow, tester, balancer, stand, dispatch.
- A failure on the stand destroys nothing: the battery is disassembled and the sound cells go back on the rack.

## Manual action after automation
- Manual action helps (shared rule).
- Manual matching gives higher stability than automatic.
- Fine manual balancing is the only way to the top class.
- Manual dispatch earns a speed bonus.

## PATCH in this grade
- Principle: his useful work is the report.
- **Repair:** tester, balancer, stand.
- **Defect detection:** he sees hidden defects in cells that the tester does not show.
- **Battery passport:** he draws up a passport for every battery (composition, spread, stand result). Without a passport a battery gets no class. The same passport goes upward.
- PATCH's upgrade branch: faster repair → defect detection → automatic passports.

## Upgrade branches
| Branch | Steps (indicative) |
|---|---|
| Intake | larger rack → faster feed → auto-feed |
| Tester | faster → more accurate → automatic |
| Sorting | bins by charge → more bins → auto-sorting |
| Frame | 4 → 8 → 16 → 32 slots |
| Balancer | faster → lower losses → auto-balancing → **PERFECT BALANCE** |
| Stand | faster → two stands → continuous testing |
| Dispatch | one dock → several → auto-dispatch |
| PATCH | repair → defect detection → passports |

- Target: 36–40 purchases, as in other grades.

## Key upgrade
- [D] **PERFECT BALANCE.** Top-class balancer: the last and most expensive step of the Balancer branch. Catalog line (proposal): `Everything in the Works is brought level.`
- [D] The only unbalanced thing in the Assembly Works is the director. `DIRECTOR IS CLASSIFIED AS BALLAST. NO LIST IS PROJECTED.`
- [D] The player and console are loaded as ballast onto a ship carrying batteries. That is how they reach the planetary grade. Promotion to Grade 05.
- [D] The slow-motion cat sails past the camera.

## Five phases
1. **First battery.** Four cells, everything by hand; the first stand test.
2. **Spread.** Cells differ; sorting and the balancer appear.
3. **Defects.** First failures on the stand; disassembly; PATCH's defect detection.
4. **The long line.** 16–32 slots, automation, several stands; manual action remains for the top class.
5. **PERFECT BALANCE.** The ship; arrival at the planetary grade.

## Story in this grade
- PATCH tells the Ancestors' line from the Deep Archive: the Fall, the Gift, the Path, "gods".
- The player believes: the machine only does the sums for the dolphins.
- Crack: notices no longer end with `POO, PLEASE.` but with `THE PATH MUST BE COMPLETED.` Quotas are dogma, not arithmetic.
- Link to canon: **the line**. Cells in a battery stand one after another like dolphins, herds and generations; one weak link breaks the whole line.
- Optional: Tarek's line "I have not put it away" in the archive (`story/side-lines.md`).
- Cats may appear as background.
- Scenes: `story/patch-scenes.md` 4.1–4.9, `story/management-scenes.md` M4.1–M4.7.

## Open (can wait for the prototype)
- How many battery classes.
- Whether a lower-class battery can be dispatched deliberately without balancing.
- Offline progress; length.
