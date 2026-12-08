---
summary: >-
  Game mode is frozen (engine ADR 0291): a notice in the README and the freeze rule in AGENTS.md. Music and Video move
  to their own apps, then this editor is archived.
---

# 2026-12-08: Game mode frozen

Branch `feature/game-mode-frozen`. No plan (docs only). Proposal: the engine's
[Editor phase-out](https://github.com/Mainframe-Games/mainframe-engine/blob/main/docs/design/future/editor-phase-out.md).

## What changed

- `README.md`: a "Game mode is frozen" notice linking engine ADR 0291, "Making games without the editor" and the
  phase-out proposal.
- `AGENTS.md`: the freeze rule: no new Game-mode features or fixes; keep it building on an engine bump with the
  smallest change; a Game-mode test an engine bump breaks is skipped with a pointer to the proposal; Music and Video
  work goes on until they move.

## Decisions

- [Engine ADR 0291](https://github.com/Mainframe-Games/mainframe-engine/blob/main/memory/decisions/0291-editor-game-mode-frozen.md),
  recorded in the engine repo (Mainframe-Games/mainframe-engine#233) beside ADR 0289, which it partly supersedes.

## Dead ends

None.

## Verified

- `check.sh`: ok.
- `just docs-build`: builds (one warning, an empty `i18n` collection, not from this change).

## Not verified

- The build and test gates were not run: the change is Markdown only.
- The README links point at the engine's `main`; they work once Mainframe-Games/mainframe-engine#233 merges.

## State changes

- `memory/context/current-state.md`: add "Game mode is frozen (engine ADR 0291): no new features or fixes beyond
  building on an engine bump. Music and Video move to their own apps (Mainframe Music, Mainframe Video), then this
  editor is archived."

## Next

- Phase 2 of the phase-out: Mainframe Music in its own repository.
