# ADR 0002 — Lane count for MVP (3 vs 2)

**Date:** 2026-04-24
**Status:** Proposed — pending playtest data
**Decider:** Game Designer hat + UX/UI Designer hat
**Linked:** [[../../design/ux/mvp_night_screen|MVP night screen]], [[../../design/combat_lanes|combat_lanes.md]] (to be written)

---

## Context

The PvZ side of the fusion needs a lane count. Lanes are the *primary* spatial unit of night combat: enemy pathing, plant placement, wave design, and UI layout all key off it. Changing lane count after Godot scene work starts means rewriting the combat scene, the HUD, and every wave table.

This decision also gates a content decision: whether a **sky lane** exists. A sky lane demands an airborne enemy (Bat Sprite) and implies a dedicated anti-air defender (Scare-Owl, currently post-MVP). Without a sky lane, Bat and Scare-Owl both disappear from the content roadmap.

PvZ shipped with 5–6 lanes. That's too many for our MVP: more lanes means more plants to author, more enemies per wave, more screen real-estate that isn't doing work yet. The real question is 2 vs 3.

---

## Options considered

### Option A — 3 lanes (sky / mid / low)

- **Placement decision space:** rich. Ground-only defenders don't cover the sky lane → forces tall-planting or accepted chip damage, which creates the "specialize by lane" decision.
- **Content cost:** needs the Bat Sprite enemy and implicitly promises Scare-Owl as an unlock.
- **Wave tuning:** 3 lanes × 3 waves × 14 enemies ≈ 126 enemy-spawn slots to tune for MVP.
- **UI fit:** 184 px lane height at 1200 × 800 — readable but tight.
- **Fusion legibility:** aligns with PvZ expectations; multi-lane is what the reference audience recognises.

### Option B — 2 lanes (ground-only, no sky)

- **Placement decision space:** narrower. All defenders are eligible for all lanes, so the interesting choice becomes "which lane gets the wall first" — still a choice, but shallower.
- **Content cost:** drops Bat Sprite and Scare-Owl entirely. One less enemy to author, one less post-MVP unlock to design.
- **Wave tuning:** 2 lanes × 3 waves × 10 enemies ≈ 60 spawn slots — ~50 % less tuning work.
- **UI fit:** 260 px lane height — very legible, lots of breathing room for plant/enemy sprites.
- **Fusion legibility:** lanes still read as PvZ-derived, but the "multi-lane" fantasy is weaker. Risks feeling like "auto-battler with farming" rather than a fusion.

### Option C — Variable per night (2 on early nights, 3 later)

- Interesting pedagogically — teaches the player lanes before adding the sky layer — but **doubles** the UI and content surface (two combat scene variants, two wave-tuning passes, two UI layouts).
- Rejected for MVP; revisit post-vertical-slice.

---

## Recommendation

**Lean toward Option A (3 lanes)** on design merit (richer decision space, stronger fusion legibility) — but the content cost is real, and we have no playtest data yet.

**Decide after a paper prototype.** Run a tabletop test with 2-lane and 3-lane variants using index cards for defenders and dice for enemy pathing. Target signal: "did testers talk about making meaningful lane-level choices?" Playtest notes go in [[../../playtest/]].

**Until paper prototype results come in, freeze scene-authoring work** that bakes the lane count in (combat scene, HUD anchor positions, wave table schema's lane-index field width).

---

## Consequences if A is chosen

**Positive:**
- Richer placement decision; stronger match to PvZ fantasy
- Clear post-MVP expansion (Scare-Owl, flying enemy variants)

**Negative:**
- ~50 % more content authoring in the MVP
- Bat Sprite must ship in MVP or the sky lane feels empty
- Tighter UI vertical budget → less room to iterate lane height later

## Consequences if B is chosen

**Positive:**
- Sharply lower MVP content cost
- Cleaner screen; easier to land a clean "first impression"
- Simpler wave-tuning loop means faster iteration to a fun feel

**Negative:**
- Narrower decision space during Night; risk of testers saying "I just filled every lane the same way"
- Bat Sprite / Scare-Owl cut from MVP roadmap; reintroducing them later means retroactively adding the sky lane (a scene-level change)

---

## Revisit triggers

Revisit this decision if any of the following become true:

- Paper prototype playtests land on the opposite of the current lean
- Content-authoring velocity during MVP build lags more than a week — consider falling back to B
- Post-MVP playtests show players routinely ignoring one of the 3 lanes — consolidate to 2

---

## Status history

- 2026-04-24 — Proposed; pending paper prototype (Game Designer hat + UX/UI Designer hat)
