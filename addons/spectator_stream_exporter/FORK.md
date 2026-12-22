# Slime Party fork of SpectatorStreamExporter

This addon is a fork of [SpectatorStreamExporter](https://github.com/Quiet-Terminal-Interactive/SpectatorStreamExporter) v1.0.1, MIT licensed (see `LICENSE`). The only functional change is an in-place resize path so the PipeWire node survives a SubViewport resize:

- `SpectatorStreamExporter.resize()` asks the backend to change size without tearing down the node.
- `IStreamBackend::resize()` defaults to unsupported; `PipeWireBackend::resize()` updates the stream's `EnumFormat` through `pw_stream_update_params()` and clears the pending frame queue while PipeWire renegotiates.
- Backends that cannot resize in place fall back to the original `restart()` behavior.
- The null backend implements resize for tests.

Keeping the PipeWire node alive matters because OBS's existing PipeWire source is bound to that node; tearing it down disconnects the source.

Linux binaries in `bin/` were built from this source with godot-cpp `10.0.0-stable`, `api_version=4.7`:

```bash
git clone --depth 1 --branch 10.0.0-stable https://github.com/godotengine/godot-cpp.git godot-cpp
python3 -m venv .venv && .venv/bin/pip install scons
.venv/bin/scons platform=linux target=template_debug api_version=4.7 -j"$(nproc)"
.venv/bin/scons platform=linux target=template_release api_version=4.7 -j"$(nproc)"
```

Run the commands from this directory (placement of `godot-cpp/` and `.venv/` is local and untracked). Only Linux binaries are included in this repo; the Windows/macOS backends do not implement `resize()` and fall back to `restart()`.
