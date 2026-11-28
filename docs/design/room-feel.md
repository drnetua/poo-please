# Poo, Please. — Room feel: camera, mouse and the scoop (v1.2)

Author's handoff of 27 Nov 2026, describing the playtest build of Grade 01, with the author's decisions of the same day applied. Numbers are the real values from the game. **On camera, mouse and scoop feel this document wins over `design/level-1-room.md`.** The same camera and mouse rules are the baseline for the workstations of Grades 02–05.

A plain-language handoff of how the room *feels* to use — how the camera sits and moves, what the mouse does, and how the scoop digs. Numbers are given so the feel can be reproduced or tuned without reading code.

---

## The camera

You never fly the camera. It sits at one of three fixed workstations and you turn between them. It is a fairly narrow lens (**50° field of view**), so the view feels like looking *at* something rather than a wide wandering gaze.

**The three spots**

- **Centre station** — looks down at the sand tray from a **38° downward tilt**, from just above and slightly in front, so you see into the litter.
- **Store** (turn left) and **Collector** (turn right) — the camera looks dead straight at the screen, square-on, so the CRT is easy to read. The frame is then slid *downward* (without tilting the camera) so the hatch below the screen comes into view from a gentle top-down-ish angle.

**Turning between spots**
Clicking a screen edge swings the whole camera over to the neighbour in **0.55 seconds**, with a soft ease in and out (no hard start or stop) and a "whoosh" sound. While it is swinging, nothing else responds.

**At the store, leaning in**
When there is something worth reading, the store view glides *closer* to the screen in **0.45 seconds**, and steps back out again the same way when it's done. It's a small move — about halfway between the normal distance and filling the frame.

**Free look (the life in the shot)**
Even standing still, the view drifts slightly towards wherever the mouse is: up to **5° left/right** and **2° up/down**, no more, so the picture never swims. It eases toward the target smoothly rather than snapping — it takes a fraction of a second to catch up to a mouse that has jumped across the screen. It's switched off while turning, and during the ending.

**Camera shake**
Heavy events (like the collector hatch slamming) give a short judder — up to about **0.9°** of random wobble that decays away in well under a second. A full-strength bang is a value of 1.0; smaller events pass a smaller strength.

---

## The mouse

There is no visible crosshair most of the time — the cursor itself tells you what a click will do, and it's decided in one place.

**Edge zones — turning**
The left and right **6% of the screen width** are "turn zones". Put the cursor there and the cursor becomes a turn arrow (left or right) showing which way a click will send you. If you're not allowed to leave yet (a machine is mid-task), it becomes a "forbidden" sign instead and the click is refused with a short note explaining why.

**At the centre station**
- Hover over a piece of litter and it highlights.
- **Decision (differs from the playtest build):** **press and hold** on a piece to pick it up by hand; **release over the box** to put it in. The build's click-to-pick, click-to-drop is to be replaced.
- While a piece is held, by hand or in a scoop, **shaking the mouse** shakes the litter off it. How hard to shake, and where a piece breaks, is balance.
- **Click on the sand** (not on a piece) and hold to draw a groove in it with your finger; let go to stop.
- With a nose-pointing scoop equipped, the scoop *is* the pointer, so the normal mouse cursor is hidden — the turn arrows and the "forbidden" sign still appear.
- With a scoop: hold to carry, let go to pour the load out (see below).

**Everywhere**
Clicks are judged by *where the click landed*, not where the cursor happened to be a moment earlier, so a fast click always does what's under it. The decorative crayon drawings on the wall also answer when clicked.

---

## The scoop animation

Two kinds of scoop exist. The newer **nose-pointing** scoops lead with their nose (the tip is the pointer) and play a full four-step dig. The older one-piece models just lean their lip into the sand. The old ones are being retired as each is redesigned.

### The pointer follow
When simply held, the scoop chases the pointer rather than sticking to it exactly — it catches up at a rate that closes most of the gap in a fraction of a second (**follow rate 22**). This gives it a little weight, so it trails and settles instead of feeling glued to the mouse.

### The dig (nose-pointing scoops) — four steps, ~1.6 seconds total

Distances below are in "head lengths" (the length of the scoop's own head), so they scale with the size of the scoop.

1. **Draw back & tip down** — *0.4s.* Pulls back **1 head length** while tipping the nose down to **45°**.
2. **Plunge** — *0.4s.* Drives forward and down along that 45° tilt, travelling **2.5 head lengths**, ending with the middle of the head sitting right on the piece. This is the moment the load goes in and the sand gets a dent.
3. **Lift out** — *0.4s.* Rises straight back up to the starting height while levelling the nose back out.
4. **Carry home** — *0.4s.* Returns to wherever you're now pointing. Because the whole move is anchored on the piece (not the mouse), it *steers* back to the current pointer on this last step instead of snapping at the end.

Each step eases rather than moving at a constant speed, so it reads as a deliberate scooping gesture. The lowest point of the plunge — where the load is captured — is reached at **0.8 seconds** in (steps 1 + 2).

### Tipping the load out
Let go while carrying and the scoop empties: it abandons any dig in progress and **rolls 100° to the right** to pour, taking a small sideways step left at the same time so the load clears the side wall. Timing: **0.18s** to roll out, **0.15s** held over, **0.30s** to roll back level.

### The older scoops (being phased out)
These are held by their middle and simply lean in: the lip dips and pushes forward about **4cm**, tilting **34°**, over **0.13s** going down and **0.30s** swinging back up with a slight overshoot. No multi-step dig.

### Aftermath, both kinds
A dig leaves a shallow furrow in the sand (about **1.3cm** deep for the new scoops), and once the scoop is level again any loose sand slides off as a little spill of particles.

---

## Decisions of 27 Nov 2026
| Topic | Decided |
|---|---|
| Free look | 5° left/right, 2° up/down |
| Picking up by hand | hold the button, release over the box (the build changes to match) |
| Cleaning | shake the mouse while holding, by hand or with a scoop |
| Scoop | hold to carry, let go to pour out |
| Turning | outer 6% of the screen; refused while a machine is busy |
| Groove in the sand | click and hold on the sand |
| Crayon drawings | also answer when clicked |
| Store camera | leans in when there is something to read |
