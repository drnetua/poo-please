# Poo, Please. — Glossary and shared rules (v2.5, approved)

Story: `story/game-story.md`, `story/side-lines.md`. Canon: `story/story-bible.md`. Grades: `design/level-*.md`. Style: `design/style-and-music.md`. Fixed English wording and translation table: `design/english-canon.md`. Camera, mouse and scoop feel: `design/room-feel.md`. Scope: `design/mvp.md`.

**Status:** on 27 Nov 2026 the author approved everything in the project docs. Markers such as [P], [G] or "proposal" in any doc now read as approved. Where a grade doc lists something as open that a shared rule below decides, this file wins.

## Frame
- Platform: desktop, Steam. Monetization is the sale of the game; no ads, no in-app purchases.
- Engine: Godot 4. The game is 3D, first person, from a fixed workstation.
- Core: clicker + idle with tactile actions (grip, shake, insert, pull).
- **Source language: English.** Every other language is a translation.

## World terms (from the novellas)
| Term | Meaning |
|---|---|
| the Seed | the crystals / the organism that builds them |
| the small hunters | cats |
| the Hands / the land people | humans |
| the People of the Sea | dolphins |
| the Ancestors (Teachers, gods) | the crew of the Far Current |
| the Path / the Calling | the dolphins' mission / the transmission |
| the Chorus | images and feelings sent through water |
| the Company | Poo, Please: the administration of the Accord |
| Management | the system's voice; in the game, the mask of the dolphin elite |
| habitat | a room with a cat above the ceiling |
| adjustment / the Awakening | memory removal / the first day in the room |
| the Deep Archive | the library of the Path, which PATCH can access |
| the citadel | the great tower in the southern ocean |
| Shift | a working period ("Shift One begins") |

## Game terms
| Term | Meaning |
|---|---|
| **Grade** | a level of the game and the player's rank (01–05). In code: `Grade` |
| **Place** | where a grade happens: Habitat, Hall, Refinery, Assembly Works, Planet |
| **Rank** | Poop Collector, Collection Supervisor, Refinery Manager, Assembly Director, Transport Dispatcher |
| **Room** | one view of the workstation; has a compass side |
| **Product** | the grade's single paid output |
| **Source** | the previous link as a supplier with parameters (inflow, quality, contamination) |
| **Tokens** | the only currency: Company scrip, spent only in the Company's shop; from zero in every grade. A word in the text and a number on the screen, never a physical object |
| **Scale** | the grade's order of magnitude; grows every grade |
| **Branch / Step** | the upgrade tree: a branch is made of steps; a step cannot be bought before the previous one |
| **Key upgrade** | the most expensive purchase, which ends the grade |
| **Classification** | the system's ruling on what the player is; accompanies the key upgrade |
| **Visor** | the first upgrade in the game. Adds the HUD: balance, extra readings, messages, the text of conversations |
| **Mumbling** | how Management and PATCH speak: unintelligible sound instead of words |
| **Report** | a useful document PATCH makes for the player, which also goes upward |
| **Logic block** | the part of PATCH's program that forces him to report; the "why" fault breaks it |
| **Crack** | a detail that leaves doubt about the current version of events |
| **Experimental models** | optional upgrades at the bottom of the catalog, opened by repeat shifts |
| **PATCH** | the maintenance unit, the player's partner from Grade 02 |

## Chain of grades
| Grade | Place | Rank | Input → product | Key upgrade | Classification |
|---|---|---|---|---|---|
| 01 | Habitat | Poop Collector | what falls into the tray → samples | LITTER BOX 9000 | décor |
| 02 | Hall | Collection Supervisor | containers → crates | CLEAR FLOOR | freight |
| 03 | Refinery | Refinery Manager | crates → Energy Cells | OPEN INTAKE | feedstock |
| 04 | Assembly Works | Assembly Director | Energy Cells → batteries | PERFECT BALANCE | ballast |
| 05 | Planet | Transport Dispatcher | batteries → delivered batteries | FINAL ACCELERATION | waste |

- "9000" belongs to the litter box alone.

## Shared rules
1. **From zero.** Every grade starts with a zero balance and a new scale. Earlier grades do not stay running.
2. **One product.** A grade has one product. Intermediate states are not sold separately.
3. **Pay on completion.** Tokens are paid only for product handed in, dispatched or delivered.
4. **Three rooms.** Center (N) is the work; left (W) is purchasing; right (E) is hand-in and dispatch.
5. **Compass navigation.** Turning right: N → E → S → W. Turning left: N → W → S → E. Missing rooms are skipped. Near the screen edge the cursor becomes an arrow.
6. **The commit control is a lever.** In every grade the player hands in, dispatches or sends by pulling a lever in room E. There are no commit buttons.
7. **Sources with parameters.** The player does not manage people; earlier links are just suppliers.
8. **Manual action helps.** After automation, stepping in by hand always adds something.
9. **Jams destroy nothing.** A fault stops the flow but nothing is lost.
10. **Five phases.** Learn → improve → struggle → master → key upgrade.
11. **PATCH's work is the report.** In every grade he repairs and produces a document the player cannot do without.
12. **About 36–40 purchases** per grade; upgrades change how the place looks, not just the numbers.
13. **All text comes through the visor.** Before the visor there is no HUD. Balance, readings, Management's messages and other characters' words appear only on it.
14. **Nobody speaks in words.** Only Management and PATCH have voices, and both mumble; the player reads the meaning on the visor. People have no voice and no text.
15. **The player never speaks.** No reply choices.
16. **The prompting voice.** It starts friendly and childlike, turns into Management's dry voice, and takes on more and more of the sea's speech.
17. **Style.** Every grade changes the visual style, the music and the main menu.
18. **Tokens are a number.** The word appears in text; the balance is a number on the visor. Tokens are never shown as objects and never explained: nobody remarks on the word or plays on its other meanings.
19. **Minimal offline progress.** Every grade has some offline progress, kept small. Automation keeps running for a limited time while the game is closed; the game is played, not left.
20. **Balance waits for the MVP.** Box capacity, grade length, the number of cell and battery classes and all prices are decided by playtesting a minimum playable build, not on paper.

## Running devices
- **Classification.** Each time, the system names the player a thing and so pushes them onward. The fifth time PATCH does it, to save them.
- **The visor.** Everything the player "understands" reaches them through a device bought from the system. It stays for the whole game and dies in static at the end.
- **The cat in Grade 01** is unseen: only sound and what falls into the tray.
- **PATCH's cat** is a constant companion from Grade 02; at the end she stays with the player.
- **The slow-motion cat.** From Grade 02, every time everything collapses and the player is dragged or dispatched, the cat sails past the camera in slow motion with a wild face: "meeeoooow".
- **Other cats** may appear from Grade 02 as NPCs or background.
- **No dolphins on screen.**

## Replay
- A grade can be played again: Shift Two, Shift Three.
- Repeat shifts open experimental models; they must be bought again in every shift.
- Replay is outside the MVP. The dark-circle secret does not depend on it: all three pieces are available in the first playthrough (`story/side-lines.md`).

## Godot naming
- `Resource` is the engine's base class in Godot, so the word is not used for game concepts in code.
- `*Def`: static data in `.tres` files (`extends Resource`): `GradeDef`, `RoomDef`, `ProductDef`, `SourceDef`, `UpgradeDef`, `BranchDef`, `BeatDef`.
- `GradeState`: the state of the current shift, reset each time: tokens, stock, bought steps.
- `ProfileState`: permanent state: grades completed, shift counts, story scenes seen, secret pieces found.
- GDScript `float` is 64-bit; no separate big-number type is needed, only a formatter (K, M, B…).
- Scenes: `Boot`, `MainMenu`, `Gameplay` (one scene renders any grade), `Cutscene`. The shop is part of room W, not an overlay.
- Steam: GodotSteam for achievements and cloud saves.

## Open
- Nothing here is open. Controls are decided in `design/room-feel.md`; the MVP scope is in `design/mvp.md`.
