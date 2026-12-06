# Current state

What is true and changes slowly, one fact per line. No dates, PR numbers or per-feature status: that lives in `docs/milestones.md`. Only a state sync edits this file.

- The Mainframe Editor (`MainframeEngine.Editor`) and its video library (`MainframeEngine.Video`), .NET 11, in `MainframeEditor.slnx`.
- The engine is the `engine/` submodule, built from source; central package versions are the engine's plus Whisper.net.
- The editor has its own version line (`EditorInfo.Version`); `EngineInfo.Version` is the engine release it was built against.
- Releases are self-contained editor archives per platform; installed editors update from this repository's latest release.
- Build and test with `just` (`just engine-init`, `just build`, `just test`, `just test-render`); Git LFS holds images and binaries.
- Engine changes go to the engine repo; this repo only bumps `engine/`.
