# Mainframe Editor — local commands. `just` lists them. CI calls dotnet directly (see .github/workflows/ci.yml).
# The editor builds against the engine submodule at engine/ (`just engine-init` after a clone).

set windows-shell := ["powershell.exe", "-NoLogo", "-NoProfile", "-Command"]

solution := "MainframeEditor.slnx"
artifacts := justfile_directory() / "artifacts"

# List recipes
default:
    @just --list

# Check out the engine submodule and the one engine submodule a build needs (Spine), with the engine's LFS content
engine-init:
    git submodule update --init engine
    git -C engine submodule update --init Plugins/Spine
    git -C engine lfs pull

# Build the solution (0 warnings enforced: warnings are errors)
build config="Debug":
    dotnet build {{solution}} -c {{config}}

# Unit tests (no GPU): the editor and the video library
test:
    dotnet test Tests/MainframeEngine.Editor.Tests
    dotnet test Tests/MainframeEngine.Video.Tests

# The video timeline's export graphs through the real ffmpeg (opt-in, not CI): lavfi sources, each preset kind, ffprobe checks
test-video-ffmpeg:
    MAINFRAME_VIDEO_FFMPEG_TESTS=1 MAINFRAME_VIDEO_FFMPEG_OUT="{{justfile_directory()}}/artifacts/video-ffmpeg" dotnet test Tests/MainframeEngine.Video.Tests --filter "FullyQualifiedName~TimelineFfmpegTests"

# Editor render tests: the smoke run, the editor goldens, validation and allocation gates (needs a Vulkan device + display)
test-render:
    dotnet test Tests/MainframeEngine.Editor.RenderTests

# Re-record the editor goldens for this machine's driver (moltenvk, lavapipe, ...); review before committing
golden-update $UPDATE_GOLDENS="1":
    dotnet test Tests/MainframeEngine.Editor.RenderTests

# Run the editor (extra args are passed through, e.g. just editor engine/Examples/Demo)
editor *args:
    dotnet run --project MainframeEngine.Editor -- {{args}}

# Render a song (.mfsong) into its project headless, like the song tab's Render: the output and its .mfmeta
render-song path:
    dotnet run --project MainframeEngine.Editor -c Release -- --render-song {{path}}

# Bake an adaptive song headless into its project: stems + the .mfmusic manifest (CI, batch bakes; only changed stems render)
bake-song path:
    dotnet run --project MainframeEngine.Editor -c Release -- --bake-song {{path}}

# Scripted editor QA: input + captures into artifacts/qa-editor (opens the engine's Demo; default script: the walkthrough of its Basic 3D scene)
qa-editor script="Tests/QA/editor-walkthrough.qa":
    dotnet build engine/Examples/Demo/Demo.slnx -v q -nologo
    dotnet run --project MainframeEngine.Editor -c Release -- engine/Examples/Demo --hidden --qa-script {{script}} --qa-out {{artifacts / "qa-editor"}}

# Workflow QA: create a game from the editor, edit, save, play (game screenshot), change its C#, reload (artifacts/qa-projects)
qa-projects:
    dotnet run --project MainframeEngine.Editor -c Release -- --project-manager --hidden --qa-script Tests/QA/project-workflow.qa --qa-out {{artifacts / "qa-projects"}}

# Export QA: create a game, add an export preset for this machine, export it from File › Export (artifacts/qa-export; needs the .NET SDK)
qa-export:
    dotnet run --project MainframeEngine.Editor -c Release -- --project-manager --hidden --qa-script Tests/QA/export.qa --qa-out {{artifacts / "qa-export"}}

# Regenerate the README's editor screenshots (docs/images/editor*.png): Tests/QA/readme-screenshots.qa captures at 2x,
# ImageMagick downscales to 1600x960. macOS/Linux; needs the display awake, `magick`, ffmpeg and `say` or `espeak-ng` (the
# video-mode shot's narrated Demo recording, build/readme-video-clip.sh). Review the PNGs before committing.
readme-screenshots:
    #!/usr/bin/env bash
    set -euo pipefail
    # Neutral project folder (no user paths on screen): the Demo project is linked in, MyGame is created there, and the
    # video-mode shot imports Recordings/demo.mp4 into the Demo (and removes it again).
    projects=/tmp/MainframeProjects
    out="{{artifacts}}/readme-screenshots"
    rm -rf "$projects" "$out"
    mkdir -p "$projects/Recordings"
    ln -s "{{justfile_directory()}}/engine/Examples/Demo" "$projects/Demo"
    # SpaceMiner is a package project, for the Project Manager's engine badge (the Demo shows "source", PuzzleBox is missing).
    mkdir -p "$projects/SpaceMiner"
    printf '{ "format": 4, "name": "SpaceMiner" }\n' > "$projects/SpaceMiner/project.mfproj"
    printf '<Project><PropertyGroup><MainframeEngineVersion>1.1.5</MainframeEngineVersion></PropertyGroup></Project>\n' \
      > "$projects/SpaceMiner/Directory.Build.props"
    build/readme-video-clip.sh "$projects/Recordings"
    dotnet build engine/Examples/Demo/Demo.slnx -v q -nologo
    dotnet run --project MainframeEngine.Editor -c Release -- --project-manager --hidden --scale 2 \
      --qa-script Tests/QA/readme-screenshots.qa --qa-out "$out"
    for name in editor editor-joints editor-joint-limits editor-physical-skeleton editor-add-node editor-box-select editor-range-handles editor-resource-menu editor-simulate editor-sprite-frames editor-sheet-slicer editor-tilemap editor-tileset editor-navigation editor-terrain editor-river editor-crash editor-crash-dialog editor-export editor-game-project editor-profiler editor-project-manager editor-sound-designer editor-song editor-song-adaptive editor-song-effects editor-song-browser editor-song-synth editor-video editor-tree; do
      magick "$out/$name.png" -filter Lanczos -resize 1600x960 -strip -define png:compression-level=9 \
        -define png:compression-filter=5 "docs/images/$name.png"
    done
    ls -la docs/images/editor*.png

# The engine's Demo zip, packaged and opened like Download Demo does (zip layout, engine path, dotnet build; CI job "demo-zip")
demo-zip-check:
    #!/usr/bin/env bash
    set -euo pipefail
    out="{{artifacts}}/demo-zip"
    rm -rf "$out"
    engine/build/package-demo.sh 0.0.0-ci "$out"
    dotnet run --project MainframeEngine.Editor -c Release -- --validate-demo-zip "$out/MainframeEngine.Demo-v0.0.0-ci.zip" --build

# Run the benchmarks and compare with baseline.json (fails on >10% slower or more allocation)
bench filter="*":
    dotnet run -c Release --project Tests/MainframeEngine.Editor.Benchmarks -- --filter '{{filter}}' --artifacts {{artifacts / "bench"}} --baseline-compare Tests/MainframeEngine.Editor.Benchmarks/baseline.json

# Re-record baseline.json on this machine (all benchmarks)
bench-baseline:
    dotnet run -c Release --project Tests/MainframeEngine.Editor.Benchmarks -- --filter '*' --artifacts {{artifacts / "bench"}} --baseline-write Tests/MainframeEngine.Editor.Benchmarks/baseline.json

# Publish + package the editor exactly like the release workflow (default RID: this machine's). The engine's version is
# its exact vX.Y.Z tag (build/engine-version.sh), else 0.0.0-dev.
publish-local rid="" version="0.0.0-local":
    #!/usr/bin/env bash
    set -euo pipefail
    rid="{{rid}}"
    if [[ -z "$rid" ]]; then rid="$(dotnet --info | awk '/ RID:/{print $2; exit}')"; fi
    engine_version="$(build/engine-version.sh 2>/dev/null || echo 0.0.0-dev)"
    dotnet publish MainframeEngine.Editor/MainframeEngine.Editor.csproj -c Release -r "$rid" --self-contained \
      -p:MainframeEditorVersion={{version}} -p:MainframeEngineVersion="$engine_version" -p:PublishReadyToRun=true \
      -o "{{artifacts}}/publish/$rid"
    build/package-editor.sh "$rid" "{{version}}" "{{artifacts}}/publish/$rid" "{{artifacts}}/release"

# Next release version the publish workflow would create (patch bump of the latest vX.Y.Z tag)
next-version bump="patch":
    git fetch -q --tags origin && build/next-version.sh {{bump}}

# Rebuild the editor icon atlas (MainframeEngine.Editor/Assets/icons) from icons.txt and the vendored Tabler SVGs (needs inkscape)
editor-icons:
    python3 build/editor-icons/make_atlas.py

# Vendor the SVGs of newly listed icons from the @tabler/icons npm package (needs npm), then rebuild the atlas
editor-icons-fetch version="3.48.0":
    #!/usr/bin/env bash
    set -euo pipefail
    work="{{artifacts}}/tabler-icons"
    rm -rf "$work" && mkdir -p "$work"
    (cd "$work" && npm pack "@tabler/icons@{{version}}" >/dev/null && tar xzf tabler-icons-*.tgz)
    python3 build/editor-icons/make_atlas.py --tabler "$work/package"

# Build mfplughost (Native/PluginHost) for this machine; --stage copies it into MainframeEngine.Editor/runtimes and
# refreshes Native/natives.lock (docs: engine/docs/design/natives.md)
natives *args:
    Native/build.sh {{args}}

# Apply dotnet format (the engine submodule is excluded: it is formatted in its own repository)
format:
    dotnet format {{solution}} --exclude engine

# Verify formatting without changing files (what CI runs)
format-check:
    dotnet format {{solution}} --verify-no-changes --exclude engine

# Status changes merged since the last state sync: each new log's "## State changes"
state-pending:
    bash "${MAINFRAME_WORKFLOW:-$HOME/.claude/plugins/marketplaces/mainframe}/scripts/check.sh" --pending

# The workflow's check on this branch (the mainframe-workflow plugin's clone; MAINFRAME_WORKFLOW overrides it)
workflow-check:
    bash "${MAINFRAME_WORKFLOW:-$HOME/.claude/plugins/marketplaces/mainframe}/scripts/check.sh"

# The docs site (docs-site/, Astro Starlight) with live reload (needs Node 22.12+; installs its npm packages on first run)
docs *args:
    npm --prefix docs-site run dev -- {{args}}

# Build the docs site into docs-site/dist exactly like the Pages workflow
docs-build:
    npm --prefix docs-site ci --no-audit --no-fund
    npm --prefix docs-site run build

# Remove build outputs and artifacts
clean:
    dotnet clean {{solution}} -v q
    {{ if os_family() == "windows" { "if (Test-Path artifacts) { Remove-Item -Recurse -Force artifacts }" } else { "rm -rf artifacts" } }}
