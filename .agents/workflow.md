---
decisions: memory/decisions
decision_naming: dated
proposals: docs/design/future
plans: memory/plans
logs: memory/logs
state: memory/context/current-state.md
milestones: docs/milestones.md
state_max_lines: 100
---

# Project workflow

This project's settings for the [workflow](https://github.com/Mainframe-Games/workflow/blob/main/workflow/README.md). They win over the workflow pages.

In the block above, paths are relative to the repo root and a blank value means unused. `decision_naming` is `numbered`, `dated` or `slug`. Only a [state sync](https://github.com/Mainframe-Games/workflow/blob/main/workflow/state-sync.md) edits `state` and `milestones`.

## Gates

Commands that must pass before shipping. The engine submodule must be checked out (`just engine-init`).

- `just build`
- Release: `dotnet build MainframeEditor.slnx -c Release -warnaserror -p:CompileShaders=false`
- `just test`
- `just test-render` (needs a GPU and the display awake)
- `just format-check`
- `just docs-build`
- `just workflow-check`

## Shipping

`move`

Use `move` when finished proposals move to a current-state doc. Engine changes the editor needs are not made here: they
are an issue and a PR in [mainframe-engine](https://github.com/Mainframe-Games/mainframe-engine) (the
[engine bug](https://github.com/Mainframe-Games/workflow/blob/main/workflow/engine-bug.md) flow), then a bump of `engine/`. Nothing under `engine/` is
edited in this repository.

## Commits

Commit and push only when the owner asks. Subjects are plain: `Area: outcome` (`Editor: …`, `Video: …`, `Music: …`,
`Engine: bump to vX.Y.Z`), and the PR number lands with the merge.

## Git

PRs squash-merge, and their branch is deleted on merge. GitHub enforces both.

- `main` is PR-only and `ci-success` must pass. No force pushes.
- Branches are `feature/<slug>` or `fix/<slug>`.
- Releases come from `publish.yml`, with `engine/` on an engine release tag. Never bump versions in files.
- GitHub Actions minutes are scarce: run things locally first.

## Human checks

- Inspect re-recorded goldens (`just golden-update`) and README screenshots (`just readme-screenshots`) before committing.
- After an engine bump: open the Demo in the editor (`just qa-editor`), play a scene, check the Project Manager.
- Self-update across releases on macOS, Windows and Linux (Help › Check for Updates…).
- `just bench` counts only on the machine that recorded `Tests/MainframeEngine.Editor.Benchmarks/baseline.json`, when it is quiet.
