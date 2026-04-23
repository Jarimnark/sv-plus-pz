---
tags: [design, ux, mvp, "#decided"]
date: 2026-04-24
hats: Game Designer, Content Designer, UX/UI Designer
status: Proposed — greybox target for MVP vertical slice
---

# MVP Night-Defense Screen

> Greybox mockup of the MVP's riskiest screen — the Night combat view — where the Stardew × PvZ fusion has to actually feel good. Art style is **not** being locked here (see [[../../../CLAUDE|CLAUDE.md]] §7 non-goals); this is a prototype-box target for engineers to build against.

![[mvp_night_screen.svg]]

---

## Why this screen first

The Night view is the single most likely thing to feel bad in prototype. Day/Dusk/Dawn can crib from Stardew without much invention; Night is the original contribution. If this screen's read and decisions don't work, the pitch collapses — so it's the first thing we mock, spec, and build.

---

## As Game Designer

**Minute-to-minute decision:** where do I spend Sun, and which lane is most at risk *right now*. Every element on screen is in service of that decision.

- **Failure state:** Farm HP reaches 0. Visualised as the green bar, top-right.
- **Pacing read:** Wave progress bar, center-top. A player glancing once per 5 seconds should know "am I safe or behind."
- **Resource tension:** Sun pill is the spend currency, Seeds pill is the crop inventory from Day farming. Two currencies deliberately — Stardew crops became Night defenders, so farming success *directly* feeds defense capability.

**Playtest success signal:** testers spontaneously say something like "I had to choose between a second Peashoot or a wall." If nobody says a variant of that, the decision space is too narrow — revisit before polish.

## As Content Designer

MVP content is locked at **3 defenders × 2 enemies × 1 season (Spring) × 3 waves**.

| Defender | Role | Sun cost | Notes |
|---|---|---|---|
| Peashoot Pea | Damage | 100 | Ground lanes only; one tile; linear projectile |
| Turnip Wall | Stall / tank | 50 | Blocks, no attack; soaks 3× Peashoot HP |
| Sunflower | Economy | 50 | Generates Sun on a cooldown; zero damage |

| Enemy | Role | Lane | Notes |
|---|---|---|---|
| Husk Scarecrow | Generic pressure | Ground (mid, low) | Slow; melee attack on first obstacle |
| Bat Sprite | Forces lane-specialization choice | Sky only | Ignores ground-lane defenders; forces tall-planting or accepted chip damage |

**Wave 1 tuning target:** 14 enemies, 80% Husk / 20% Bat, spawn over ~90s. Exact numbers live in [[../content/waves|waves.md]] (to be written).

**Two locked tray slots** (Pepper Pop, Scare-Owl) are visible to telegraph progression — players need to feel "there's more" even in the vertical slice.

## As UX/UI Designer

**Reading hierarchy**, top-down by a player glancing for 0.3 s:
1. Farm HP (right-top green bar) — the failure state
2. Wave progress (center-top) — pacing
3. Sun / Seeds pills — am I able to act
4. Tray (bottom) — what can I spend on

**Atmospheric anchors:** Night uses cool purples; the Farmhouse is the **one warm element** on the screen so the eye snaps to "that's what I'm protecting." Lane stripes alternate contrast so projectiles and enemies are legible against any lane.

**Cursor locality:** tray lives at the bottom because the cursor lives there during Night. We don't want players dragging across the full screen between "decide" and "place."

---

## Design tokens (MVP colour palette)

| Token | Hex | Usage |
|---|---|---|
| `color-night-bg` | `#2A2647` | Play-area background |
| `color-lane-alt` | `#3C3485` @ 22 / 35 / 22 % | Lane stripes (1, 2, 3) |
| `color-spawn` | `#1F1B4A` | Left spawn column |
| `color-farm-warm` | `#FAC775` | Right farmhouse base |
| `color-defender-green` | `#C0DD97` fill / `#27500A` stroke | All plant defenders |
| `color-enemy-coral` | `#D85A30` fill / `#4A1B0C` stroke | All enemies |
| `color-projectile` | `#97C459` | Pea projectiles |
| `color-hp-ok` | `#97C459` | Farm HP > 50 % |
| `color-hp-warn` | `#EF9F27` | Farm HP 20–50 % |
| `color-hp-danger` | `#D85A30` | Farm HP < 20 % |
| `font-hud` | sans 11 / 13 | HUD labels / tray titles |
| `spacing-lane-h` | 184 px + 12 px gap | 3-lane vertical stack |

## Components

| Component | Variant | States | Notes |
|---|---|---|---|
| Phase filmstrip | 4-cell | Inactive · active (purple fill + 500 weight) | Active cell pulses at 1 Hz |
| Farm HP bar | 120 × 26 | > 50 green · 20–50 amber · < 20 red + shake on damage tick | Driven by `HealthComponent` |
| Wave bar | 320 × 26 | Fills with `enemies_defeated / wave_total` | Tick marks between waves → post-MVP |
| Sun / Seeds pill | 74 × 26 | Default · gain (+N float up) · spend (shake) | Resource events via `EventBus` |
| Defender tile (on lane) | 52 × 52 inside 60 × 60 grid cell | Ready · cooling · insufficient Sun (dim) · locked (dashed) | Hit-area is the full 60 × 60 cell |
| Enemy sprite | Husk · Bat · (reserved: Armored Husk) | Spawn · walking · attacking · dying | Bat targets sky lane only |
| Tray slot | 200 × 110 | Filled · cooling · locked | Hotkeys 1–5 |

## States and interactions

| Element | Trigger | Behaviour |
|---|---|---|
| Tray tile | Click / hotkey with enough Sun | Select → cursor enters placement mode |
| Tray tile | Click / hotkey, insufficient Sun | Flash red once, no placement, no selection |
| Lane cell | Click while placement active | Place defender, deduct Sun, start cooldown on tray tile |
| Farm HP | Drops below 20 % | Bar turns coral, screen-edge pulse vignette |
| Phase filmstrip | Phase transition | Old cell fades out (200 ms), new cell fades in + pulse |
| Pause | `Esc` / click | Dim play area 40 %, HUD stays full-lit |

## Edge cases

- **Farm HP 0** — trigger Dawn screen with loss result; no modal. The loop always lands on Dawn regardless of outcome.
- **Two enemies on same lane tile** — stack visually with 8 px horizontal offset; z-order by spawn order.
- **Bat in sky lane, no sky defender** — chip damage each pass; players learn the Scare-Owl unlock matters.
- **Last enemy killed before wave bar fills** — snap bar to full, then transition to Dawn after 1.5 s.
- **Player places defender on occupied tile** — reject silently, tile ghost turns coral.

## Responsive behaviour

| Breakpoint | Changes |
|---|---|
| Desktop 16:10 (≥ 1280 px) | Default layout (shown) |
| Desktop 16:9 | Lanes stretch vertically; bottom tray stays 160 px |
| Mobile / narrow | **Out of scope for MVP** — see [[../../../CLAUDE|CLAUDE.md]] §1 (desktop first) |

## Accessibility

- Lanes distinguishable by contrast as well as colour; add subtle diagonal stripes in the engine for colourblind mode (not in mockup).
- Hotkeys 1–5 make the tray fully keyboard-operable.
- All HUD text ≥ 11 px at 1 : 1; scale with UI-scale option in settings (post-MVP).
- Farm HP warning uses colour **and** a screen-edge pulse so red-green colourblind players aren't disadvantaged.

## Cut line (Producer)

If scope tightens, cut in this order:

1. **Sky lane and Bat Sprite** — ship 2 ground lanes, 1 enemy type. See [[../../engineering/adr/0002-lane-count|ADR-0002]].
2. **Sunflower economy** — give players a fixed Sun budget per night instead of a generator.
3. **Phase filmstrip visual** — replace with plain text label "Night · Wave 1 / 3".

The farmhouse visual and lane alternation stay — they do load-bearing UX work for the screen read.

## Open questions

> **Open:** Is 3 lanes the right count for MVP, or does 2 lanes sharpen the placement decision? — tracked in [[../../engineering/adr/0002-lane-count|ADR-0002]] `#open-question`
>
> **Open:** Tray anchor — bottom bar (shown) vs PvZ-style top-left seedbank vs cursor-floating. Decide before Godot scene work starts on the Combat HUD. `#open-question`
>
> **Open:** Minimap for MVP? Currently cut. Revisit if playtests show players losing track of distant lanes. `#open-question`

---

## Links

- [[../../../CLAUDE|CLAUDE.md]] — project north-star
- [[../../engineering/adr/0001-resource-based-data|ADR-0001]] — data lives in `.tres`; this screen's defenders/enemies will be `Resource` subclasses
- [[../../engineering/adr/0002-lane-count|ADR-0002]] — lane count decision (stub)
- [[../content/waves|waves.md]] — wave composition tables (to be written)
