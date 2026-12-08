<p align="center">
  <img src="docs/images/editor.png" alt="Mainframe Editor" width="800">
</p>

# Mainframe Editor

The editor for [Mainframe Engine](https://github.com/Mainframe-Games/mainframe-engine) games: scenes, the inspector,
the viewport, play and debug, export, the music editor and sound designer, and video mode.

> **Game mode is frozen** ([engine ADR 0291](https://github.com/Mainframe-Games/mainframe-engine/blob/main/memory/decisions/0291-editor-game-mode-frozen.md)).
> It gets no new features, only what keeps it building on an engine bump. Make games with the engine alone:
> [Making games without the editor](https://github.com/Mainframe-Games/mainframe-engine/blob/main/docs/design/making-games-without-the-editor.md).
> Music and Video modes are moving to their own apps, Mainframe Music and Mainframe Video; then this editor is
> archived ([Editor phase-out](https://github.com/Mainframe-Games/mainframe-engine/blob/main/docs/design/future/editor-phase-out.md)).

**[Download the editor](https://github.com/Mainframe-Games/mainframe-editor/releases/latest)** (macOS Apple silicon,
Windows x64, Linux x64). Installed editors update themselves from these releases (Help › Check for Updates…).

## Build from source

Needs the .NET SDK pinned in `global.json`, Git LFS and [just](https://github.com/casey/just).

```bash
git clone https://github.com/Mainframe-Games/mainframe-editor.git
cd mainframe-editor
git lfs install
just engine-init
just editor
```

The engine is the `engine/` submodule; each editor release names the engine release it was built against. See
[docs/index.md](docs/index.md) for the design docs and `AGENTS.md` for how to work here.

## License

MIT (`LICENSE`). Video mode's library is Cutback's, MIT (`MainframeEngine.Video/LICENSE-CUTBACK`).
