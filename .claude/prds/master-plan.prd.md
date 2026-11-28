# Poo, Please. — MVP Master Plan

## Problem
The *Poo, Please.* MVP is fully designed and approved on paper (scope, rules, canon, style, per-grade levels, every line of text) but no build exists. The whole MVP is a large, interdependent surface — 5 grades, 6 menu screens, 7 cutscenes, a shop/economy, a visor HUD, a dialogue system, saves and a secret — and without an explicit decomposition it cannot be planned, built, reviewed or merged in independent pieces. The cost of leaving it unsolved: work stalls on an all-or-nothing build, grade length and feel can't be validated until very late, and approved names/rules drift as they are re-invented ad hoc.

## Evidence
- Author creative vision, grounded in the two source novellas (*The Path*, *The Fall of Humanity*).
- Full design doc set approved by the author on 27 Nov 2026 — scope (`mvp.md`), shared rules (`glossary.md`), style (`style-and-music.md`), canon (`english-canon.md`), per-grade levels (`level-1..5`), and all draft text (`lines-management.md`, `lines-patch.md`).
- No external user research — the problem/solution fit is an **assumption, to be validated via a playable build and playtest** (per `mvp.md` rule 20, balance and length wait for the MVP).

## Users
- **Primary**: the project's builders (the author + Claude Code) who need the MVP sliced into units each small enough to plan with `/plan`, implement, test and merge on its own, without re-deriving approved design.
- **Downstream**: playtesters, who exercise each unit as it lands.
- **Not for**: end-game players as a *requirements* audience (this is an internal build-decomposition PRD, not a marketing or store document); and not for post-MVP scope — translations, final art/music, generated voices, Steam, repeat shifts and experimental models are all excluded.

## Hypothesis
We believe **decomposing the MVP into one shared backbone plus one independently-plannable milestone per menu, grade and cutscene** will **let each piece be planned, greyboxed, tested and merged on its own while keeping approved names and rules intact** for **the project's builders**.
We'll know we're right when **every milestone below can be taken through `/plan` → implementation → test → merge independently, and a first full greybox playthrough is assembled from merged units rather than a single monolithic build**.

## Success Metrics
| Metric | Target | How measured |
|---|---|---|
| Independently shippable units | Each milestone plans & merges on its own | One `/plan` doc + one merged change-set per milestone |
| Per-grade length | 10–20 min to the key upgrade (reference, not locked) | Headless balance simulation per grade |
| Full MVP playthrough length | TBD — needs validation via playtest | Playtest timing once units are assembled |
| Core-loop clarity per grade | "understood what to do / noticed the crack" | Per-grade playtest checklist + event log |

## Scope
**MVP** — Everything in `mvp.md`: all five grades with their loops, upgrade branches, key upgrades, the visor, PATCH (from Grade 02), Management's 38 and PATCH's 37 text scenes, the shop/economy, tokens, saves, the three-piece dark-circle secret, the six menu screens, and seven **draft** cutscenes. English only. **Placeholder art, music and voices** — the build is greybox + placeholder audio.

**Delivery approach (applies to every grade milestone)**: each grade is produced in order — (1) a worked-out **detailed level sheet** first, then (2) a **greybox blockout** with simplified primitive geometry wired to the real loop and data. Real **3D models and sound are a later pass** (placeholder for the MVP).

**Out of scope**
- Translations — English is the source; the key/string pipeline is in, the other languages are not.
- Final art and final music — MVP is placeholder; the models/audio pass comes later.
- Generated voices for Management and PATCH — placeholders only.
- Repeat shifts (Shift Two/Three) and experimental models — the secret does not depend on them.
- Final cutscenes (drafts are in), Steam integration.

## Delivery Milestones
<!-- Business/build outcomes, not engineering tasks. /plan turns each into a plan. -->
<!-- Status: pending | in-progress | complete -->
<!-- Dependency: all menu/grade/cutscene milestones depend on #1 Shared Backbone. -->

| # | Milestone | Outcome | Status | Plan |
|---|---|---|---|---|
| 1 | Shared Backbone | Boot → menu flow runs; save slots, settings/flags, localization (keys→text), debug tools, camera/room navigation, the generic shop/economy/visor-HUD/dialogue systems, greybox primitives, and the test + CI harness all exist. Everything else depends on this. | pending | — |
| 2 | Main Menu | A player reaches New Game · Continue · Options · Credits · Quit · Debug and each routes correctly. | complete | committed 6896841; live-verified on 4.7.2 |
| 3 | New Game / Slot Select | A player picks one of three save slots (empty/occupied shown) and starts a fresh profile. | complete | Slot Select screen; overwrite asks Yes/No (No focused); new game saves at once; live-verified on 4.7.2 |
| 4 | Continue | A player resumes the most recently saved slot directly. | complete | Menu Continue → `latest_index()`; shown only when a save exists |
| 5 | Options | A player adjusts SFX and Music, toggles the flags page, and on a Display page picks a windowed resolution (≥ 1280×720, sizes that fit the screen) and toggles fullscreen; settings persist. | complete | Display, Audio (Master/Music/SFX) and Flags pages; persist to user://settings.cfg; live-verified on 4.7.2 |
| 6 | Credits | A placeholder credits screen displays and returns to menu. | complete | Scrollable credits (names TBD) + engine-supplied Godot licence; live-verified |
| 7 | Debug Menu | A builder jumps to any Grade 01–05 (temporary) and plays any cutscene from a list. | complete | Grades gated on data (01 only today); cutscenes show a draft title card and return here; debug runs never write saves |
| 8 | Grade 01 — Habitat | Poop Collector loop playable end-to-end in greybox: collect → clean → hand-in (lever) → shop; the visor is the first purchase; crayon prompts; ends at LITTER BOX 9000. | complete | 8a loop + 8b systems (46-step catalog, scoops, plans, arm, mid-grade save/offline) + 8c polish (placeholder sound cues + music, box trip at E, delivery hatch, visor put-on, installed looks, filler drain, sand marks, hover, lean-in, crayon drawings, furniture); level sheet `docs/design/level-1-sheet.md`; live-verified |
| 9 | Grade 02 — Hall | Collection Supervisor loop playable in greybox; PATCH introduced; dispatch via lever; predecessor cards; ends at CLEAR FLOOR. | complete | Level sheet `docs/design/level-2-sheet.md`. 9a: manual belt loop (scan → diverter → lanes/crates → seal + M2.2 → DISPATCH lever), Grade 01 → Grade 02. 9b: 36-step catalog in 7 branches, jams with PATCH repair (on call, then Rounds) and hand-clearing, auto scan/classification/release/seal/dispatch with manual bonuses, diagnostics + shift report, plans/quota + M2.4, predecessor cards (M2.6 + PATCH 2.7), PATCH 2.2/2.5/2.6/2.8 + M2.5, minimal offline. 9c: installed looks, habitats light up, broken room, wet concrete, in-room CLEAR FLOOR staging (clamps, lift, slow-motion cat). Sim 33.4 min; live-verified |
| 10 | Grade 03 — Refinery | Refinery Manager loop playable in greybox; reactor runs; secret piece #1 (Lerato's note); ends at OPEN INTAKE. | complete | Level sheet `docs/design/level-3-sheet.md`. 10a: manual run (hopper → drag FEED/RESONANCE with a hum → RUN, drift, heat/COOLANT → cartridge + M3.2 → stabilizer → press → C/B/A rack → M3.5 → DISPATCH), Grade 02 → Grade 03. 10b: 37-step catalog in 9 branches, processes, lab analysis/forecast, recipes and auto-tuning, auto-loading, second line (M3.4, quota ×2), auto-transfer/dispatch with manual bonus, coolant leaks with PATCH, run report, residue, plans, Lerato's note (secret piece 1, PATCH 3.7), PATCH 3.4–3.6, minimal offline. 10c: installed looks, in-room OPEN INTAKE staging (ride through the line, slow-motion cat) on a shared GradeEnding. Sim 36 min; live-verified |
| 11 | Grade 04 — Assembly Works | Assembly Director loop playable in greybox; tester/line; Deep Archive + secret piece #2 (Tarek's line); ends at PERFECT BALANCE. | complete | Level sheet `docs/design/level-4-sheet.md`. 11a: manual battery cycle (rack → click-to-carry cells → TESTER / CHECK deep check → DISCARD → one-line frame, swaps → BALANCE gauge + drag BALANCER dial → TEST STAND pass/fail → SEAL + M4.2 passport → DISPATCH), Grade 03 → Grade 04, new sign-off. 11b: 37-step catalog in 8 branches, machine breakdowns with PATCH repair or hand clearing, precise tester and PATCH defect detection, charge bins / matcher / auto-sorting, auto-test and auto-feed, auto-balancing short of A, continuous testing, automatic passports (PATCH 4.8), auto-dispatch with manual bonus, 8/16/32-slot frames with line value (M4.3/4.5/4.6, PATCH 4.3/4.4/4.6), plans, the Deep Archive reader with Tarek's line (secret piece 2, PATCH 4.7), minimal offline. 11c: installed looks, visor text outline, in-room PERFECT BALANCE staging (gauges level, the director's gauge stays off, crane carry along the battery line, slow-motion cat). Sim 37 min; live-verified |
| 12 | Grade 05 — Planet | Transport Dispatcher loop playable in greybox; confession beat; network rebuild; secret piece #3 (dispatch-board circle); ends at FINAL ACCELERATION. | complete | Level sheet `docs/design/level-5-sheet.md`. 12a: dispatch board (link switches, fastest lit chain, NO ROUTE / LINKS BUSY), MANIFEST + SEND lever at E, cargo markers, pay on arrival with cost per send (hold or send), Grade 04 → Grade 05, FINAL ACCELERATION → cutscene 6 → cutscene 7 card when all three pieces are found (cutscene queue). 12b: 36-step catalog in 9 branches; disruptions (storms, road works, congested ports) closing links and stopping cargo; truck/ship/crane breakdowns with PATCH repair or hand clearing; PATCH forecast and transport summary; auto-routing, radio net, predictive planning; automated convoys with manual bonus; M5.3/PATCH 5.3, PATCH 5.4; the confession at 22 steps (pause, PATCH 5.5 click by click, M5.4, panels dark, storm on the south lane, network blind, PATCH (network) closes and PATCH (alone) opens); observation (PATCH 5.7), hand log, honest forecast → network restored (M5.5, PATCH 5.8); the circle on the board (secret piece 3); plans; minimal offline. 12c: installed looks, gulls and wind, broken tune until restored, in-room Part A (race to the citadel, balance spin, six clunks to 999999, slot-machine win cut off, M5.6). Sim 39.5 min (confession 18.1); live-verified |
| 13 | Cutscene 1 — LITTER BOX 9000 | Draft, skippable: tray lowered → walls break → the Hall glimpsed → black → promotion line. | pending | — |
| 14 | Cutscene 2 — CLEAR FLOOR | Draft, skippable: classification → lifted as freight → slow-motion cat → arrival at the Refinery. | pending | — |
| 15 | Cutscene 3 — OPEN INTAKE | Draft, skippable: classification → ride through the line → slow-motion cat → arrival at the Assembly Works. | pending | — |
| 16 | Cutscene 4 — PERFECT BALANCE | Draft, skippable: classification → loaded as ballast → slow-motion cat → the ship, first real sky. | pending | — |
| 17 | Cutscene 5 — The confession | Draft, skippable: pause; PATCH's text on the visor; the network cut. | pending | — |
| 18 | Cutscene 6 — Finale | Draft, skippable: balance spin → 999999 → launch film → siren → last report → lift → slow-motion cat → teleport → pulse → visor static → memory returns → surface in silence → the cat. | pending | — |
| 19 | Cutscene 7 — The secret shot | Draft, skippable: night sky with a small dark circle and no stars; shown only when all three pieces were found. | pending | — |

## Open Questions
- [ ] Target length of a full MVP playthrough (`mvp.md` lists this as open).
- [ ] Starting box capacity and other Grade 01 balance (3 / 5 / 12 appear across docs) — and all prices, grade lengths, cell/battery class counts (`glossary.md` rule 20: decided by playtest).
- [ ] Whether a part-full box can be handed in (Grade 01 open).
- [ ] How the robotic-arms wind-up works and how long automation runs offline (Grade 01 open; `glossary.md` rule 19: offline kept minimal).
- [ ] The spec's "Quality Control" skill needs a new purpose now that there is no bin.
- [ ] Whether PATCH and the cat are drawn the same in every style or redrawn per grade (`style-and-music.md` open).

## Risks
| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Balance/length unknowable until playable | High | Medium | Headless balance simulation per grade; treat all numbers as data from day one so tuning never touches code. |
| MVP surface is large for a small team | High | High | This decomposition: ship each unit independently; greybox-first so the loop is validated before art. |
| Greybox → models/audio swap destabilises logic | Medium | Medium | Per-grade visuals referenced as swappable data; models/sound are a later pass that replaces assets, not logic. |
| Idle/offline-progress and save/secret state break silently | Medium | High | Backbone includes unit tests for economy, offline, grade reset, save/load and three-piece secret tracking, run in CI. |
| Approved names/rules drift during build | Medium | Medium | `CLAUDE.md` + `english-canon.md`/`glossary.md` are authority; text lives behind stable keys, not inline strings. |

---
*Status: DRAFT — requirements only. Implementation planning pending via /plan.*
