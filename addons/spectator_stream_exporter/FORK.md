# Slime Party fork of SpectatorStreamExporter

This addon is a fork of [SpectatorStreamExporter](https://github.com/Quiet-Terminal-Interactive/SpectatorStreamExporter) v1.0.1, MIT licensed (see `LICENSE`). The functional changes make a SubViewport resize safe with the PipeWire node and with consumers that pin the stream format:

- `SpectatorStreamExporter.resize()` asks the backend to change size without tearing down the node.
- `IStreamBackend::resize()` defaults to unsupported; `PipeWireBackend::resize()` records the new stage size. With no consumer attached it updates the stream's `EnumFormat` through `pw_stream_update_params()`; while a consumer is attached it defers the format change so the connected consumer is not forced into a failed renegotiation.
- The advertised format has two choices: a fixed entry at the current stage size (preferred, so flexible consumers follow the stage), and a wide range fallback. OBS's built-in **Video Capture Device (PipeWire)** source pins the resolution selected for the source; the range fallback lets it reconnect at its pinned size instead of failing with `no more input formats`.
- Frames are letterboxed and nearest-neighbor scaled into the negotiated size when the stage size and stream size differ, so the whole stage stays visible while a pinned consumer keeps its format.
- Backends that cannot resize in place fall back to the original `restart()` behavior.
- The null backend implements resize for tests.

Keeping the PipeWire node alive matters because OBS's existing PipeWire source is bound to that node; tearing it down disconnects the source. Even with the node kept alive, OBS keeps the format selected for its source, so a live resize does not change the OBS source's resolution until the format is reselected (or the source is re-added).

Linux binaries in `bin/` were built from this source with godot-cpp `10.0.0-stable`, `api_version=4.7`:

```bash
git clone --depth 1 --branch 10.0.0-stable https://github.com/godotengine/godot-cpp.git godot-cpp
python3 -m venv .venv && .venv/bin/pip install scons
.venv/bin/scons platform=linux target=template_debug api_version=4.7 -j"$(nproc)"
.venv/bin/scons platform=linux target=template_release api_version=4.7 -j"$(nproc)"
```

Run the commands from this directory (placement of `godot-cpp/` and `.venv/` is local and untracked). Only Linux binaries are included in this repo; the Windows/macOS backends do not implement `resize()` and fall back to `restart()`.
