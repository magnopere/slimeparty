# Slime Party

<img src="icon.png" alt="Slime Party app icon" width="144" align="right">

[![Status: alpha](https://img.shields.io/badge/status-alpha-orange)](#alpha-notice)
[![Godot 4.7.2](https://img.shields.io/badge/Godot-4.7.2-478cbf?logo=godotengine&logoColor=white)](https://godotengine.org/)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow.svg)](LICENSE)

**A little chroma-key cast for your stream.**

Slime Party is a desktop toy built with Godot 4.7.2. It puts pixel-art slimes — or your own custom sprites — along the bottom of a chroma-key stage. Capture the stage in OBS, key out the background, and let the little guys hang out over your stream or desktop.

## Alpha notice

**Slime Party is alpha software and has not been released yet.** Expect rough edges, unfinished features, and breaking changes. The source is public so you can try it, poke at it, and follow along while it comes together.

**Platform note:** Slime Party is built in Godot, so there shouldn't be compatibility issues across systems. However, it is currently being developed on Linux with Wayland. Window behavior may vary with different compositors, so you may run into window issues while it is alpha; those will be addressed in proper releases for different systems. Direct stream output is currently Linux-only.

![Slime Party stage with slimes, hats, speech bubbles, a box, and a ball](docs/screenshots/01-stage.png)

## What it does

- **Slimes and custom sprites** — procedural pixel slimes with adjustable name, speed, jump, scale, and body color, plus custom character sprites with optional blink, ouch, and happy variants.
- **Hats and accessories** — Santa hats, Golden crowns, Ghastly Gibuses, and sunglasses, plus custom hat and accessory images from the **Cosmetics** tab. Custom sprites get a drag-to-place attachment editor with separate hat and accessory scale controls.
- **Name tags and speech** — configurable name tags, editable global speech lines, speech bubbles, and top-of-screen announcements. Characters occasionally chatter on their own, or when you click them.
- **Buffs and physics toys** — balls and boxes with adjustable physics. Characters hop, bounce, squish, collide, get dragged around, and bounce off each other. The **superpowered** buff makes a character huge, fast, and magnetic, pushing nearby characters, balls, and boxes away with an impulse field.
- **Windows 95 controls** — a tabbed control panel (hidden at startup; open with F1 or the stage menu) for global, background, character, cosmetics, speaking, interface, output, and import/export settings, with a scrollable character list and a live square character preview, plus a separate Conductor window for firing stage events. The Interface tab switches the stage between windowed, full screen, and borderless window full screen, and lets you set the window size when windowed. Both the control panel and conductor can also be opened in-stage from the context menu for full-screen use.
- **Config import/export** — save/load full global snapshots (including every character) under `saves/global`, and reusable per-character schemas under `saves/characters` from the Characters tab.
- **Conductor events** — **Jump all**, **Test announcement**, **Give superpowered**, and **Party mode** (colored spotlights, falling confetti, and temporary sunglasses for everyone).
- **Backgrounds** — solid chroma-key colors (green, blue, magenta, black, or custom), animated environments (drifting clouds, twinkling stars), or a custom image with centered fill or stretch scaling.
- **Direct stream output (Linux)** — publishes the stage as a transparent video source over PipeWire for OBS, using OBS's built-in **Video Capture Device (PipeWire)** source. The background, control panel, conductor, dialogs, and other UI are left out of the stream; slimes, boxes, balls, speech, name tags, announcements, and party effects are included. The stream size follows the stage window, and OBS keeps the format selected for its PipeWire source while attached. The stream can be capped at 30 or 60 FPS.
- **Default startup config** — ships as `saves/global/default.json`: Slimey, a red slime in sunglasses, on the animated Sky with clouds background. First launch loads it; after that Slime Party remembers your own saved config. The default also appears in the Import/Export list as `default.json`.

![Party mode with spotlights, confetti, and sunglasses](docs/screenshots/02-party-mode.png)

## Run from source

You'll need [Godot 4.7.2](https://godotengine.org/) (the standard build is fine).

```bash
git clone https://github.com/magnopere/slimeparty.git
cd slimeparty
godot --path .
```

Or double-click **`run.sh`** in the project folder (or run `./run.sh` in a terminal).

Slime Party opens to the stage, windowed at 1280×720, with the control panel hidden. Dismiss the welcome splash, then right-click the stage or press **F1** to open the control panel. On first launch it loads the shipped `saves/global/default.json` (Slimey on the clouds background, also listed as `default.json` in Import/Export); after that it loads and saves your own config in Godot's user data directory as `slimeparty_config.json`.

To use it as an overlay, capture the Slime Party stage window (or your display) in OBS and apply a chroma key that matches the stage background. On Linux, you can instead use the direct stream output: add a **Video Capture Device (PipeWire)** source in OBS and pick the stream name shown in the Output tab. That source is transparent and contains only the stage, so no chroma key is needed.

## More screenshots and docs

The full feature overview and screenshot gallery are in [docs/README.md](docs/README.md). The documentation screenshots live in [docs/screenshots](docs/screenshots).

![Control panel with character list, live preview, and custom sprite attachments](docs/screenshots/05-control-panel-characters.png)

## License

MIT — see [LICENSE](LICENSE). Do whatever you like with it.

The stream output addon is a fork of [SpectatorStreamExporter](https://github.com/Quiet-Terminal-Interactive/SpectatorStreamExporter) (MIT); its license is in `addons/spectator_stream_exporter/LICENSE`, and fork notes/build instructions are in `addons/spectator_stream_exporter/FORK.md`.

Version history is in [CHANGELOG.md](CHANGELOG.md).

---

**Version 0.5** · 2026 custom.fish · Not released yet — alpha source only
