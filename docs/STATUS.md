# Pirate Skies Status

Last updated: 2027-01-02 (handover session)

## Current milestone

Handover (section 5 of the plan). Preparing the integrate/handover PR. Not yet in M1.

## What's done

- Merged PR #62 (P20: Cannons on deck) after checks passed. Main is now at the post-merge commit.
- Converted (or requested conversion of) PRs #63 (P23), #64 (P11), #65 (P15) to drafts to stop auto-merge. Branches kept for reusable code. (Confirmation forms shown to James.)
- Created integrate/handover branch from updated main.
- Added docs/PLAN.md, docs/STATUS.md, rewrote AGENTS.md, CLAUDE.md, LOOP.md, prompts for new roles.
- Updated README.md links.
- Recorded section 6 decisions in docs/GDD.md under Competition demo.
- Updated tools/check.sh to ignore harmless Godot debug adapter 'ERROR: Malformed message!'.
- Removed auto-PR job from check.yml; merge.yml to be disabled/removed.
- Moved docs/TASKS.md content toward docs/ROADMAP.md (post-Feb backlog).

## What's next

- James merges the handover PR (it changes CI and permissions).
- After merge: close stale PRs #42–#45 with a one-line note (branches left in place). Leave stuck grok/P37, grok/P71, grok/P82 branches.
- Pause hourly Grok automation and three-hourly ChatGPT schedule (James to confirm/pause ChatGPT).
- Start M1: Rough theft and sale in game/demo/demo.tscn (greybox layout, flight, walking/stations, theft/sale, retry/entry).
- Confirm working agreement: Grok may merge its own PRs once CI passes, review blockers fixed, and definition of done met (proposed default; confirm in this PR).

## Open questions

- Confirm Grok self-merge default after review and DoD.
- Pause automations: Grok hourly and ChatGPT 3-hourly. (Grok may pause its own via connected tools if available; ChatGPT needs James.)
- Budget checks: ask James to check usage after two days.
- Sunfish risks (section 6): model extents, fixed sail visibility, gun aiming, wheel marker, triangle count. Screenshot needed early.
- Screenshot pipeline in this environment: Vulkan software driver missing; plan is web export + headless Chromium with SwiftShader. Needs implementation for reliable shots. tools/shot.sh still requires the driver for now.

## Decisions and playtest log

### 2027-01-02 Handover

- Adopted plan defaults for D1–D4 and other topics (hook range 65 m with aim assist, manual stations, Hull as source of truth, etc.). Recorded in GDD under Competition demo.
- P20 merged as reusable for M2 cannons.
- P15, P11, P23 converted to drafts; code kept on branches for later reuse if useful (line riding is stretch, landing/collision needs rework, DeckArms for guards).
- Retired automatic task selection and auto-merge. Future work is milestone steps on integrate/* branches, one per PR, reviewed, then James plays for acceptance.
- Honesty rule strengthened: no "James hasn't played this yet" waiver for closing playtest work. Milestones accepted only after James plays.

No playtests yet. First playable target is M1 after handover.
