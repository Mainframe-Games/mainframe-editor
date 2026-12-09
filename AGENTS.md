# Mainframe Editor

Instructions for any coding agent, or person, working here. Read `.agents/workflow.md` before starting work. This project follows the
[Mainframe workflow](https://github.com/Mainframe-Games/workflow): its `mf-*` skills are installed once per machine,
and `mf-start` begins every piece of work. `CLAUDE.md` only imports this file.

The editor for [Mainframe Engine](https://github.com/Mainframe-Games/mainframe-engine) games. It moved here from the
engine repo with its history (engine ADR 0289).

**Game mode is frozen** (engine ADR 0291, `engine/docs/design/future/editor-phase-out.md`): no new Game-mode features
or fixes. Keep it building on an engine bump with the smallest change; a Game-mode test an engine bump breaks is
skipped with a pointer to the proposal, not repaired. Music and Video modes move to their own apps (Mainframe Music,
Mainframe Video), then the editor is archived. Work on Music and Video goes on until they move.

The repository:

- `MainframeEngine.Editor/` — the editor exe: `EditorApp : Engine` runs the tree in `SceneTree.EditMode` with an
  `EditorWorkspace` node; RmlUi panels in `Assets/Editor/`; `Projects/` (Project Manager, New Project, code reload),
  `Play/`, `Music/`, `Video/`, `Updates/` (self-update from this repository's releases), `Qa/` (`--qa-script`,
  `--smoke`, `--validate-demo-zip`). See `docs/design/editor.md`.
- `MainframeEngine.Video/` — video mode's logic, an editor-only MIT library copied from Cutback (`LICENSE-CUTBACK`).
- `Native/PluginHost/` — `mfplughost`, the music editor's helper executable (VST3, MIDI, Vorbis), built by
  `natives.yml` into `MainframeEngine.Editor/runtimes/<rid>/native/` (`Native/natives.lock`).
- `Tests/` — unit tests (`MainframeEngine.Editor.Tests`, `MainframeEngine.Video.Tests`), the editor render tests and
  their goldens (`MainframeEngine.Editor.RenderTests`, helpers copied from the engine's), the synth benchmarks, and
  the editor QA scripts (`Tests/QA/*.qa`, run against the engine's Demo).

## Build & Run

The engine is the git submodule `engine/`, referenced from source (`engine/MainframeEngine`, `engine/Tools/MainframeEngine.Export`,
`engine/Tests/MainframeEngine.RenderTests.Host`). After a clone:

```bash
git lfs install
just engine-init       # engine/, its Spine submodule and its LFS content
just build             # MainframeEditor.slnx, warnings are errors
just test              # editor + video unit tests (no GPU)
just test-render       # editor render tests: smoke run, goldens, gates (GPU, display awake: caffeinate -u -t 600 &)
just editor [project]  # the editor (no argument: the Project Manager)
just qa-editor         # scripted QA on engine/Examples/Demo → artifacts/qa-editor
just demo-zip-check    # the engine's Demo zip, opened the way Download Demo does
just publish-local     # the release archive for this machine
just docs              # the docs site
```

- Versions: `EditorInfo.Version` is the editor's (`-p:MainframeEditorVersion`), `EngineInfo.Version` the engine's
  (`-p:MainframeEngineVersion`, the engine release `engine/` is on). New Project and the example downloads use the
  engine's; the window title, About, the updater and crash reports the editor's. Never pass a global `-p:Version`.
- Package versions come from the engine (`Directory.Packages.props` imports `engine/Directory.Packages.props`), plus
  Whisper.net for video mode. Do not add packages without discussing them first.
- Never change files under `engine/`. An engine feature or fix the editor needs is an issue and a PR in the engine
  repo, then a bump of `engine/` here (`git -C engine checkout <tag>`, commit the submodule).
- Engine rules apply here too: content is read through `ContentFiles`, per-frame code does not allocate, editor UI is
  icon buttons with tooltips (see the engine's `AGENTS.md`). Code reload re-creates scenes that use game code: editor
  code must not keep game nodes or types in fields or statics past `ReleaseEditorReferences`.
- The editor references the engine core only, never its generator as an analyzer: editor nodes stay unregistered.
- Rendering changes must keep the editor render tests green; if output changes on purpose, `just golden-update`,
  inspect the PNGs and commit them.

## Project memory

Read `memory/README.md` and `memory/context/current-state.md` before starting work. The editor's decisions before the
move are the engine's ADRs (`engine/memory/decisions/`).
