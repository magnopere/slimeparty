# Slime Party

<img src="icon.png" alt="Slime Party app icon" width="144" align="right">

[![Status: alpha](https://img.shields.io/badge/status-alpha-orange)](#alpha-notice)
[![Godot 4.7.2](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org/)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow.svg)](LICENSE)

Slime Party is a Godot 4.7.2 desktop app that draws pixel-art characters along the bottom of a stage window. The stage can be captured in OBS with a chroma key, or on Linux published as a transparent video stream over PipeWire.

## Alpha notice

Unreleased alpha software. Features and file formats can change.

## Compatibility

- Developed and tested on Linux with Wayland (`mango`); XWayland is available on this host.
- Window behaviour may vary by compositor. Detached control and conductor windows are used.
- Not tested on Windows or macOS.
- Direct stream output is Linux-only. The bundled GDExtension only ships Linux binaries; Windows (Spout2) and macOS (Syphon) are not enabled.
- Stream output requires Godot's Mobile/Vulkan renderer (`RenderingDevice`). It does not run under the Compatibility renderer or headless.
- The project uses Godot 4.7.2.

![Slime Party stage](docs/screenshots/01-stage.png)

## Video output

### Chroma key (all platforms)

- Capture the Slime Party stage window or your display in OBS.
- Apply a chroma key matching the stage background.
- The stage background is a solid colour (green, blue, magenta, black, custom), an animated sky/space environment, or a custom image.

### Direct stream output (Linux)

- The stream contains only the stage world: characters, custom sprites, hats, accessories, balls, boxes, name tags, speech bubbles, announcements, and party effects.
- It excludes the stage background, control panel, conductor, dialogs, context menu, welcome splash, About dialog, and resize grip.
- OBS receives it through the built-in **Video Capture Device (PipeWire)** source (the PipeWire camera portal). `obs-pwvideo` does not see this node.
- The source is listed under the stream name set in the Output tab (default `Slime Party`).
- Stream resolution follows the stage window size. While OBS is attached, its camera source keeps the resolution selected for that source; the stage is scaled into that resolution instead. Reselect the source's format or re-add the source to change the OBS resolution.
- Renaming the stream while it is active saves the new name but leaves the live node running; the new name applies the next time the stream starts.
- Frame rate cap is 30 or 60 FPS (set in the Output tab).
- Stream output can be disabled in the Output tab.

## Features

- Procedural pixel slimes with name, speed, jump, scale, and body colour.
- Custom character sprites with optional blink, ouch, and happy variants.
- Hats and accessories: Santa hat, Golden crown, Ghastly Gibus, sunglasses, and custom images from the Cosmetics tab.
- Custom-sprite attachment points and hat/accessory scale controls.
- Name tags, editable speech lines, speech bubbles, and top-of-screen announcements.
- Balls and boxes with adjustable physics.
- Buffs, including **superpowered**: 3× scale, doubled speed and jump, gold outline, trailing afterimages, and a radial impulse field that pushes characters, balls, and boxes away.
- Backgrounds: solid colour, animated sky/space, or custom image (centered fill or stretch).
- Control panel with Global, Background, Characters, Cosmetics, Speaking, Interface, Output, and Import/Export tabs. Hidden at startup; open with F1 or the stage menu.
- Conductor window with Jump all, Test announcement, Give superpowered, and Party mode.
- Interface tab for windowed, full screen, or borderless window full screen, plus window size while windowed (session-only).
- Global config import/export in `saves/global/` and per-character schemas in `saves/characters/`.
- Shipped startup config `saves/global/default.json` (Slimey on the clouds background). Used on first launch; later launches load the user config.

## Run from source

Godot 4.7.2 is required.

```bash
git clone https://github.com/magnopere/slimeparty.git
cd slimeparty
godot --path .
```

Or run `./run.sh` (also usable by double-click).

On launch the stage opens at 1280×720, the control panel is hidden, and a welcome splash is shown. Right-click the stage or press **F1** to open the control panel. The user config is saved as `slimeparty_config.json` in Godot's user data directory.

## More screenshots and docs

The full feature write-up and screenshot gallery are in [docs/README.md](docs/README.md).

![Control panel](docs/screenshots/05-control-panel-characters.png)

## License

MIT — see [LICENSE](LICENSE).

The stream output addon is a fork of [SpectatorStreamExporter](https://github.com/Quiet-Terminal-Interactive/SpectatorStreamExporter) (MIT). Its license is in `addons/spectator_stream_exporter/LICENSE`; fork notes and build instructions are in `addons/spectator_stream_exporter/FORK.md`.

Version history is in [CHANGELOG.md](CHANGELOG.md).

---

**Version 0.5** · 2026 custom.fish · Not released yet — alpha source only
