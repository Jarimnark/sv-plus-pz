# Development phases — scope of work per phase

**Audience:** Godot developers (Programmer + Tech Lead hats) working on this project. Designers and UX read this to know what fidelity the team is currently operating at.

**What this is:** the contract between Producer and Engineering for each fidelity phase. Tells a developer opening the repo: *"We're in phase X. These systems are in scope. These are out of scope. We exit this phase when Y is true."*

**What this is not:** a task tracker. Day-to-day work lives in a tracker; milestone detail lives in [[milestones]]; research-phase steps (reference teardowns through MVP build) live in [[workflow]].

Phases are **fidelity-based, not calendar-based.** A phase ends when its exit criteria are met, not when a date passes. If a phase drags, the fix is cutting scope, not moving the bar.

> See [[../../CLAUDE]] §2 for hat definitions and §4 for the research-before-design workflow. [[scope_must_should_could_wont]] is the canonical source for what counts as Must / Should / Could / Won't.

---

## Phase map at a glance

| # | Phase | Exit criterion (one line) | Primary hats |
|---|-------|---------------------------|--------------|
| 0 | Pre-production | [[workflow]] phases 1–5 signed off; scope locked | Designer, Tech Lead, Producer |
| 1 | Prototype | Core loop is fun with boxes — no art, no polish | Programmer, Designer |
| 2 | Vertical slice | One full day→night→dawn cycle is representative of the shipped game, in one biome | Programmer, UX, Tech Lead |
| 3 | Alpha | All Must-list systems are in and feature-complete; content is rough but present | Programmer, Content Designer |
| 4 | Beta | Feature-complete, content-complete; only bugs, balance, and polish remain | QA, Programmer, Designer |
| 5 | Ship | Zero Sev-1 bugs open; store build signed; launch checklist green | Producer, QA, Programmer |

---

## Phase 0 — Pre-production

**Goal.** Stop guessing. Lock the hypothesis for the core loop, the data model, the architecture, and the Must list on paper before any production code is written. This phase is almost entirely covered by [[workflow]] phases 1–5.

**In scope for engineering.**
- Review [[../engineering/architecture]] and [[../engineering/data_schema]]; raise ADRs for anything load-bearing that isn't captured.
- Stand up the Godot project shell: `project.godot`, folder layout per [[../../CLAUDE]] §5, `.gitignore`, formatter config.
- Pick the minimum autoload set (`GameState`, `EventBus`, `SaveSystem`, `AudioDirector`) and stub them.
- Confirm GDScript vs. C# decision — default GDScript, ADR required to deviate.

**Out of scope.** Any gameplay code. Any art beyond placeholder boxes. Any tuning.

**Exit criteria.**
- [[workflow]] phases 1–5 status = done.
- [[scope_must_should_could_wont]] Must list exists and is ≤ 8 items.
- `godot/` project opens, runs an empty scene, and pushes a clean git commit on every dev machine.
- ADR 0001 (resource-based data) and ADR 0002 (architecture deviations, if any) are merged.

**Risk to watch.** Skipping this phase is the #1 way indie games die. If a developer feels the urge to start coding before the Must list is locked, that urge is the signal this phase isn't done. `#open-question` whether we need an ADR on input handling before Phase 1.

---

## Phase 1 — Prototype

**Goal.** Prove the **core loop is fun** using boxes, cylinders, and debug text. No art direction, no UI polish, no narrative. The one question this phase answers: *"Is the day→night→dawn loop interesting enough to build a game around?"*

**In scope for engineering.**
- **Day loop (farming):** 1 crop type; plant → grow-over-time → harvest → inventory. Crop data driven by `CropData.tres`.
- **Night loop (lane defense):** 1 lane; 1 defender plant (shooter); 1 enemy type; enemy spawns, walks, dies, or reaches the farm.
- **Day/night clock:** time advances; phase transitions fire via `EventBus`.
- **Save/load:** round-trip farm state + inventory. **Versioned `v1` from commit one.** See [[../engineering/save_system]].
- **HUD v0:** time, energy, inventory count, wave number — text only, per [[../design/ux]] wireframe.
- **Debug tooling:** cheat console or hotkeys to advance time, spawn enemies, give items. Non-negotiable for playtest velocity.

**Out of scope.** Art. Audio beyond one debug SFX per event. Multiple crops/defenders/enemies. Economy tuning beyond "does a thing cost something." NPCs. Dialogue. Seasons. Weather. Multiple lanes. Multiple farms. Settings menu beyond what Godot gives for free.

**Exit criteria.**
- A new playtester sits down, plays one full day→night→dawn cycle without a guided tour, and can answer "what did I just do?"
- At least 3 external playtesters confirm the loop is interesting — written up in `research/playtest/prototype_report.md`.
- Save file round-trips a full cycle.
- Code passes the smell test in [[../engineering/oop_conventions]] — no hardcoded stat blocks, Resources for data, signals for cross-system talk.

**Risk to watch.** The temptation to add a second crop "because it's easy." Resist. One of everything until the loop is proven. If the loop isn't fun with one, it won't be fun with ten.

**Cut line.** If save/load is slipping, cut it to Phase 2 and keep the loop playable per-session.

---

## Phase 2 — Vertical slice

**Goal.** Build **one complete, representative, shippable-quality slice** of the game — one biome, one week of in-game time, final-quality art for that slice only. Everything a player experiences in the slice should look and feel like the shipped product. Everything outside it doesn't exist yet.

**In scope for engineering.**
- Expand Must list per phase 1: ~3 crops, ~2 defender plants, ~2 enemy types, ~2 lanes, 7-day week cycle, 1 NPC with basic dialogue.
- **Real HUD** per [[../design/ux]] — replace v0 text with final-quality UI for the slice.
- **Wave scripting:** first pass of `WaveData.tres` authoring pipeline; designers can write a wave without touching code.
- **Content pipeline:** art import rules, naming conventions, texture size budget, audio format — documented and automated where practical.
- **Accessibility pass 1:** colorblind-safe UI, remappable keys, subtitle support stub.
- **Performance target:** holds 60fps on the reference dev machine during a worst-case wave in the slice.

**Out of scope.** Any content outside the slice biome. Full progression system. Multiple save slots. Achievements. Localization beyond English. Controller rebinding UI (keyboard-only rebind is fine).

**Exit criteria.**
- The slice is playable end-to-end, looks and sounds like the shipped game, and a stranger would believe it's a demo of a finished title.
- Playtesters rate the slice ≥ 7/10 on "do you want to play more of this?" (written up in `research/playtest/vs_report.md`).
- A non-programmer (Content Designer hat) authors a new wave via `.tres` files alone, without engineer help.
- No regressions in Phase 1's save/load — slice save files still round-trip.

**Risk to watch.** Scope creep disguised as "we're already in the editor anyway." Every addition outside the slice biome delays Alpha. The producer hat should be most aggressive here.

**Cut line.** If perf target slips, drop one enemy type before dropping framerate.

---

## Phase 3 — Alpha

**Goal.** **Feature-complete.** Every system from the Must list is in the game and wired together. Content is rough and unbalanced, but the game is end-to-end playable from new-game to a first "win" state. No new features accepted after Alpha starts.

**In scope for engineering.**
- Full content expansion: all Must-list crops, defenders, enemies, lanes, biomes, NPCs. Should-list content if (and only if) it fits without delaying exit criteria.
- Full progression: unlock curve, seasonal cycle, story beats (if any), end-state.
- Full save system: multiple slots, versioned migration path tested with a dummy v1→v2 upgrade.
- Settings menu: graphics, audio, controls — remapping included.
- Pause, quit, options, title screen — all functional.
- Analytics/telemetry hooks if used — decide by ADR.

**Out of scope.** New features not on the Must list. Platform-specific code (console ports, mobile). Marketing features (demo mode, press build gating). Performance work beyond "nothing is pathologically slow."

**Exit criteria.**
- A new player can install the build, start a new game, play to the end-state, and save/quit/resume without a crash.
- All Must-list systems have ≥ 1 QA test case per [[workflow]] phase 8; test pass rate ≥ 80%.
- Feature freeze is declared in writing. Any post-Alpha feature request becomes a Won't or a v1.1 item — no exceptions without Producer sign-off.
- Known-bugs list exists and is triaged by severity.

**Risk to watch.** "Just one more system." Every system added in Alpha competes with bug-fixing time in Beta. If the Must list wasn't right, the fix is to rewrite the Must list, not to sneak things in.

**Cut line.** Should-list content is the first thing to drop. Tuning can also slide to Beta.

---

## Phase 4 — Beta

**Goal.** **Feature-complete and content-complete.** Only bugs, balance, polish, and accessibility work. The game must be shippable at any point in Beta if a hard deadline appeared — each Beta build is a potential release candidate.

**In scope for engineering.**
- Bug fixing, prioritized by severity: Sev-1 (crash, data loss, progression blocker) > Sev-2 (wrong behavior, visible glitch) > Sev-3 (polish).
- Balance tuning driven by playtest data — numbers only, no mechanic changes.
- Performance work: hit 60fps on min-spec, not just the reference dev machine. Memory budget enforced.
- Localization drop-in (if shipping localized) — string table frozen, translator hand-off.
- Accessibility pass 2: full WCAG-adjacent audit via `design:accessibility-review`. Color contrast, font size, motion sensitivity toggles.
- Build pipeline: automated builds for each target platform, signed where required.
- Crash reporting and telemetry live; dashboard to triage.

**Out of scope.** New mechanics. New content. Architectural changes. Any change that requires a save-file migration unless it's fixing data loss.

**Exit criteria.**
- Zero open Sev-1 bugs. Zero open Sev-2 bugs at or above 5% repro rate.
- Playtest NPS ≥ target (set by Producer at Alpha exit).
- Hits perf target on min-spec hardware for 30 minutes of continuous play.
- Store page assets ready (screenshots, trailer source clips, description text).
- Ratings board submissions (ESRB, PEGI, etc.) filed if required.

**Risk to watch.** Scope creep disguised as "this is a bug." If a fix requires redesigning a system, it's a feature change — defer to v1.1. Producer adjudicates.

**Cut line.** Localization can slide to v1.1 if the translator pipeline breaks down.

---

## Phase 5 — Ship

**Goal.** Release the game without setting anything on fire.

**In scope for engineering.**
- Code freeze at RC1. Any post-freeze change requires producer sign-off + re-test.
- Store submission: build upload, metadata, pricing, age gates.
- Day-one patch plan: what's in it, how it ships, who pushes the button.
- Launch-day oncall rotation: someone watches crash reports in real time for the first 72 hours.
- Post-launch hotfix branch strategy in git — documented and rehearsed.

**Out of scope.** Everything that isn't shipping the build.

**Exit criteria.**
- Build is live on the target storefront(s).
- Launch-day crash rate below the threshold set in Beta exit.
- Retrospective doc written within 2 weeks of launch: what went right, what broke, what the v1.1 roadmap looks like.

**Risk to watch.** Silent day-one blockers: EULA text, privacy policy, third-party license attribution, analytics opt-in flows. These kill launches quietly. Keep a launch checklist separate from the engineering task list.

---

## How to use this document

1. The top of every engineering standup starts with "we are in phase X." If anyone disagrees, that's the first thing to resolve.
2. Before taking on a task, check whether it's in-scope for the current phase. Out-of-scope tasks go to the backlog with a phase tag.
3. When a phase's exit criteria are met, the Producer declares the phase closed in writing (commit to this file). No sliding back.
4. If an exit criterion turns out to be wrong, update it here *in the same change* as the work it contradicts. Stale production docs are worse than no production docs.

---

## Status tracker

- [ ] Phase 0 — Pre-production (see [[workflow]] for sub-status)
- [ ] Phase 1 — Prototype
- [ ] Phase 2 — Vertical slice
- [ ] Phase 3 — Alpha
- [ ] Phase 4 — Beta
- [ ] Phase 5 — Ship

---

## Open questions

> **Open:** Target platform list for Ship (Steam only vs. Steam + itch.io + consoles) — decides whether Phase 4 needs console-specific cert prep. `#open-question`
> **Open:** Does this project have a hard launch date, or is it "done when it's done"? Fidelity-based phasing assumes the latter; if the former, Producer needs to overlay a calendar. `#open-question`
> **Open:** Is telemetry/analytics in scope at all? Decided by ADR before Alpha. `#open-question`
