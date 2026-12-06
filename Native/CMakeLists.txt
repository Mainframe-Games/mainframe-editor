# Mainframe Editor native helper (built per RID by .github/workflows/natives.yml): mfplughost, the music editor's helper
# executable. The engine's native libraries (enet, mfrmlui, mfsvg, mfmeshopt) are built in the engine repository.
#
#   cmake -S Native -B Native/build -G Ninja -DCMAKE_BUILD_TYPE=Release
#   cmake --build Native/build
#   ctest --test-dir Native/build --output-on-failure
#
# macOS universal: add -DCMAKE_OSX_ARCHITECTURES="arm64;x86_64" -DCMAKE_OSX_DEPLOYMENT_TARGET=11.0
# See https://github.com/Mainframe-Games/mainframe-engine/blob/main/docs/design/natives.md.
cmake_minimum_required(VERSION 3.25)

project(MainframeEditorNatives LANGUAGES C CXX)

include(CTest)

add_subdirectory(PluginHost)
