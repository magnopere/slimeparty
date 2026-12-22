# Slime Party

<img src="../icon.png" alt="Slime Party app icon" width="128" align="right">

**Slime Party** is a small desktop toy for streams, recordings, and desktop overlays. It puts pixel-art slimes — or your own custom character sprites — along the bottom of a chroma-key stage. They hop, idle, talk, wear hats and accessories, and can be poked, dragged, bounced, and celebrated.

The stage window is intended to be captured in OBS (or another recorder) and keyed out, leaving the characters over whatever is behind them. Its background can be a solid chroma-key color (green, blue, magenta, black, or custom), an animated environment (sky with clouds or space with stars), or a custom image.

On Linux, Slime Party can also publish a transparent, stage-only video stream over PipeWire. OBS receives it through its built-in **Video Capture Device (PipeWire)** source, so the background and window UI are left out without chroma keying.

- **Version:** 0.42 (alpha — not yet released)
- **Changelog:** [CHANGELOG.md](../CHANGELOG.md)
- **By:** 2026 custom.fish
- **Built with:** Godot 4.7.2 (Mobile/Vulkan renderer)
- **Style:** Windows 95-inspired control windows
- **Platform:** Built and tested on Linux with Wayland; window behavior may vary by compositor. Direct stream output is currently Linux-only.

![Slime Party stage](screenshots/01-stage.png)

## What's in the box

### Stage

The stage is a borderless, always-on-top window, 1280×720 by default. Content is rendered at a fixed 1:1 pixel scale, so resizing the stage changes how much stage space is visible rather than stretching the characters. The stage has a bottom-right resize grip; resizing smaller crops the stage (characters are kept within bounds), and resizing larger reveals more room. The ground stays anchored to the bottom.

The **Interface** tab can switch the stage between **Windowed** (default), **Full screen**, and **Borderless window full screen**. While windowed, the stage can be resized with the grip or by typing a width and height in Interface → Window size and pressing Apply; the fields update to match manual grip resizes. Interface settings are session-only and are not saved to the config.

On first launch, Slime Party loads the shipped `saves/global/default.json` startup config: the animated **Sky with clouds** background and one red slime wearing sunglasses named **Slimey**. It immediately saves that as the user config, so later launches load whatever you last changed; exiting also saves the current state. A welcome splash explains the tip: right-click the stage or press F1 to open the control panel. Dismissing the welcome splash fires a **Welcome to Slime Party!** announcement.

Characters are simulated rather than animated by hand: they hop around, settle, idle, squish and stretch on landings and jumps, blink, and show happy or ouch expressions. Slimes collide with the floor, the sides, the upper bound, each other, balls, and boxes.

### Characters

Each character is configured independently:

- Name and optional name tag
- Active buffs show a small icon to the right of the character's name on the name tag; multiple buffs appear as a row of icons, and an icon flashes during the last 10 seconds of its buff
- Move speed, jump strength, and scale
- Body color (procedural slimes)
- Hat: Santa hat, Golden crown, or Ghastly Gibus, plus any custom hats added in Cosmetics
- Accessory: Sunglasses, plus any custom accessories added in Cosmetics
- Custom sprite path, plus optional Blink, Ouch, and Happy sprite variants with per-variant toggles
- Custom-sprite attachment points for the hat and accessory
- Hat and accessory scale for custom sprites

Hats and accessories follow the character's facing direction, squash/stretch, and scale. Custom sprites get an interactive attachment selector for placing the hat (H marker) and accessory (A marker) directly on the sprite; positions are stored per character as normalized coordinates. The hat and accessory scale sliders (0.25×–3.00×) apply to custom sprites.

Custom hats and accessories are managed in the **Cosmetics** tab. Each imported image is listed alongside the built-in items, has its own preview, can be renamed, and can be removed if it was added by the user. Default hats and accessories cannot be removed. Removing a custom item clears it from any character using it. Imported images are automatically scaled to match the default cosmetics.

### Speech, announcements, and emotes

The **Speaking** tab holds a global voice-line list. Lines can be added, removed, and edited. Each character periodically rolls for a chance to say one of the lines, and left-clicking a character has a small chance to make it speak immediately. Lines appear in speech bubbles above the character's name tag.

Speaking settings control:

- Bubble scale (0.5×–2.0×)
- How long bubbles stay on screen (1–10 seconds)
- Speech bubble font (Sporty, ChiKareGo, or Symphony)

The overlay layer also supports top-of-screen announcements and emote images. Announcements are queued one at a time.

### Physics toys

- **Balls:** adjustable scale, gravity, bounce, and friction. Balls can be dragged, bounce off walls, the floor, the top of the stage, each other, characters, and boxes, and are affected by character landings.
- **Boxes:** solid gray blocks, 180×60 by default, with adjustable width and height. Characters can land on top of boxes, hop from them, bump their sides, and bounce off their undersides. Boxes can be dragged directly or pushed around by impulse fields.
- **Dragging:** left-click drag moves both characters and balls with physics-based velocity, and boxes directly. Dragged characters show an ouch face.
- **Impulse fields:** reusable radial push fields. Each field has a radius, strength, duration, and layer flags (characters, balls, boxes) and continuously pushes matching objects away from its center, with stronger force closer to the center. Fields can be fixed in place or follow a character.
- **Collisions:** slimes bounce off each other, balls, box sides, and box undersides; shadows land on the surface beneath them rather than on boxes overhead.

### Control panel

The **Slime Party Controls (detached)** window is hidden at startup. Open it by pressing F1 or choosing **Open control panel (detached)** from the stage context menu. It is a resizable Win95-style panel with eight main tabs. Its title bar has the close X with a `Hide (F1)` hint beside it, and F1 hides the window from the stage as well.

The same panel can be opened inside the stage from the context menu (**Open control panel**). It uses the same controls, has a title without “(detached)”, can be dragged by its title bar and resized with its corner grip inside the stage, and mirrors the detached window in real time. If the two ever disagree, the detached window is treated as the precedence copy.

- **Global:** Name tags toggle, Name size, Ouch speed, and Name tag font. Name tag fonts are Sporty, ChiKareGo, or Symphony.
- **Background:** switch between **Solid color**, **Animated**, and **Custom image**. Solid color offers Green, Blue, Magenta, Black, and Custom plus a color picker (best for chroma keying). Animated offers two environments: **Sky with clouds** (clouds drift in from off screen and cross the stage in both directions) and **Space with stars** (stars subtly change size and brightness as they twinkle). Custom image takes a PNG/JPG/WebP path (Browse/Clear) and can use **Centered fill** (preserve proportions, crop to fit) or **Stretch** (fill the stage directly).
- **Characters:** character list on the left with its own scrollbar; the list's height adapts to the control window, and a square live preview sits under the list showing the selected character with all current appearance options (body/sprite, hat, accessory, attachment points, and scales), facing direction, and live expression (blink, happy, ouch). The selected character's options are on the right, split into sub-tabs:
  - **Edit:** all of the per-character options described above (name, stats, hat, accessory, sprite paths/variants, attachment selector, scales, body color).
  - **Import/Export:** save the selected character's setup as a reusable JSON schema in `saves/characters/`, or load a saved schema onto them. Loading replaces their settings but keeps their current position and facing.
- **Cosmetics:** lists of **Hats** and **Accessories**, with a preview box for the selected item. **Add hat...** and **Add accessory...** import an image from the computer. Built-in items cannot be removed; custom items can be renamed, re-pathed, and removed. A reserved settings section sits below the preview for future per-item options.
- **Speaking:** two sub-tabs:
  - **Lines:** the global voice-line list editor.
  - **Settings:** bubble scale, bubble time, and speech font.
- **Interface:** Render style — **Windowed** (default), **Full screen**, or **Borderless window full screen** — plus window width/height fields with Apply when windowed. The fields track manual grip resizes. These settings are session-only and are not saved to the config.
- **Output:** enable or disable the direct stream output, set the stream name, choose a 30 or 60 FPS cap, and see the current stream status. The stream size follows the stage window.
- **Import/Export:** save the current global settings and all character setups to a simple JSON file in `saves/global/`, or load a previously saved file. Saved global configs are listed in the tab — including the shipped `default.json` — clicking a file fills in its name, and double-clicking it loads it. Character-specific schemas are managed by the Characters → Import/Export subtab.

The panel can be hidden with F1 from the stage or with its title bar X (labelled `Hide (F1)`).

### Stream output

The stage world is rendered into its own transparent viewport, which is both shown in the stage window and published as the stream. The stage window still shows the background, the world, and the UI; the stream contains only the world: slimes, custom sprites, hats and accessories, name tags, speech bubbles, announcements, boxes, balls, and party-mode effects. The background, the in-stage control panel, the conductor, dialogs, the context menu, the welcome and About splashes, and the resize grip stay out of the stream. Detached control and conductor windows are separate windows and are never part of the stage.

The stream is enabled by default and can be turned off in the **Output** tab. It starts at launch when enabled; data is only read back and sent while a receiver is connected. The preferred stream size follows the stage window, and the frame rate is capped at 30 or 60 FPS. OBS's PipeWire camera source keeps the resolution selected for the source, so while it is attached the stage is scaled into the existing stream size; reselect the source's format (or re-add the source) after resizing to change the stream resolution.

Slime Party runs with vsync disabled and caps itself at 60 FPS; this keeps the stream updating while the stage window is hidden on Wayland compositors that do not force hidden windows to suspend.

On Linux, use OBS's built-in **Video Capture Device (PipeWire)** source. Add that source and choose the Slime Party stream name (default **Slime Party**) as the device. The source is transparent; no chroma key filter is needed. The older window-capture + chroma-key workflow still works.

The bundled addon also supports Windows (Spout2) and macOS (Syphon), but only the Linux binaries are included in this release; Windows and macOS stream output are not enabled yet. Stream output requires a Vulkan-capable GPU (the project uses Godot's Mobile renderer).

### Conductor

The **Slime Party Conductor (detached)** window is a separate resizable window for firing stage events. A matching in-stage conductor can be opened from the context menu (**Open conductor**); it is draggable and resizable inside the stage and mirrors the detached conductor’s party-mode toggle and status messages in real time.

- **Jump all:** adds an upward impulse to every character's current vertical velocity. It also affects characters already in the air, and stacks if pressed repeatedly.
- **Test announcement:** fires the test announcement message at the top of the stage.
- **Give superpowered:** gives one random character that does not already have it the **superpowered** buff for 60 seconds. The character grows to 3× size with a bright gold outline and a small gold lightning-bolt icon beside its name tag, and leaves up to three trailing afterimages as it moves, which fade to gold and disappear quickly; its hop speed and jump are doubled. While the buff is active it continuously repels nearby characters, balls, and boxes away from itself, stronger the closer they are. An announcement says, for example, **Maple is now superpowered!** When the 60 seconds run out the buff wears off and the character returns to normal.
- **Party mode:** a toggle. While active it:
  - Temporarily overrides every character's accessory to sunglasses (without changing the saved accessories)
  - Projects five colored spotlight beams from the top of the stage (fairly opaque so they survive chroma keying)
  - Drops animated confetti from the ceiling

  Turning party mode off clears the confetti and spotlights immediately and restores each character's previous accessory. Party mode is not saved between sessions.

### Context menu and About

Right-clicking empty stage background opens a context menu with **Open control panel**, **Open conductor**, **Open control panel (detached)**, **Open conductor (detached)**, **Spawn slime**, **Spawn ball**, **Spawn box**, **About**, and **Exit**. Right-clicking characters, balls, or boxes opens object-specific menus for deleting or editing that object.

The welcome splash shown at startup is a centered Win95-style dialog with a blue panel containing the CRT-and-slime logo, the Slime Party title, and tagline. Below the blue panel is the tip: **Right-click the stage or press F1 to open the control panel.** It closes via OK, the X, Escape/Enter/Space, clicking outside, or F1/right-click (which also opens the control panel or menu); dismissing it fires a **Welcome to Slime Party!** announcement. On a fresh install the stage behind it shows Slimey on the clouds background from `saves/global/default.json`.

The About splash is a centered Win95-style dialog with a blue panel containing the CRT-and-slime logo, the Slime Party title, tagline, and version line **Version 0.42 • 2026 custom.fish**. Below the blue panel, before the OK button, are the latest changelog entries. It closes via OK, the X, Escape/Enter/Space, or clicking outside. As a small easter egg, hovering over **Exit** makes every slime show its ouch face.

### Persistence

Settings and character data are saved to `user://slimeparty_config.json` in the Godot user data directory (the machine-facing custom user dir `slimeparty`). This includes background mode/environment/image/fit, global settings, speech lines, character definitions, custom hat and accessory definitions, custom sprite paths, hats, accessories, attachment points, and scales, plus the stream output settings (enabled, stream name, and FPS cap). Party mode, active buffs, and physics state are transient. Interface settings (render style and window size) are session-only and are not saved; the stage opens windowed at 1280×720 each launch.

When no user config exists yet, the app first loads `saves/global/default.json` (a normal `slimeparty-global` version 2 file) and saves it as the user config. It contains the animated Sky with clouds environment and one character: **Slimey**, red, wearing sunglasses. Later launches use the user config; to see the shipped default again, remove or rename the user config file, or load `default.json` from the Import/Export tab.

Global settings can also be saved and loaded as simple JSON files in a `saves/` folder in the project directory:

- `saves/global/` — full global snapshots (global Import/Export tab)
- `saves/characters/` — reusable per-character schemas (Characters → Import/Export subtab)

Global export files contain the background mode/environment/image/fit and color, name tag settings, ouch speed, speech lines, bubble scale/time/font, name tag font, custom hat and accessory definitions, and every character setup (names, stats, colors, hats, accessories, attachment points/scales, sprite paths, and variants). Local save files under `saves/` are gitignored. Older global-only files still load their global settings but leave the current characters alone.

Character schemas contain one character's editable setup — name, stats, body color, hat/accessory, attachment points/scales, and sprite paths/variants/toggles — without position data. Loading a schema onto the selected character replaces those settings and keeps the character where they are. Schema files use `"format": "slimeparty-character"` and a `character` object.

## Screenshots

All screenshots are in [screenshots/](screenshots/). The sample custom sprite used in the custom-sprite shots is [assets/custom-sprite-sample.png](assets/custom-sprite-sample.png).

| Screenshot | What it shows |
| --- | --- |
| [01-stage.png](screenshots/01-stage.png) | The chroma-key stage with slimes, a custom sprite, name tags, hats, sunglasses, speech bubbles, a box, and a ball |
| [02-party-mode.png](screenshots/02-party-mode.png) | Party mode: forced sunglasses, colored spotlights, and confetti |
| [03-context-menu.png](screenshots/03-context-menu.png) | The background right-click menu with in-stage and detached panel options |
| [04-control-panel-global.png](screenshots/04-control-panel-global.png) | Control panel, Global tab |
| [05-control-panel-characters.png](screenshots/05-control-panel-characters.png) | Control panel, Characters tab with scrollable list, live square preview, and custom sprite editor |
| [06-control-panel-speaking-lines.png](screenshots/06-control-panel-speaking-lines.png) | Control panel, Speaking → Lines |
| [07-control-panel-speaking-settings.png](screenshots/07-control-panel-speaking-settings.png) | Control panel, Speaking → Settings |
| [08-conductor.png](screenshots/08-conductor.png) | Conductor events window |
| [09-slime-settings.png](screenshots/09-slime-settings.png) | The in-stage Slime settings dialog |
| [10-about.png](screenshots/10-about.png) | The About splash |
| [11-import-export.png](screenshots/11-import-export.png) | Control panel, Import/Export tab for global config files (including `default.json`) |
| [12-character-import-export.png](screenshots/12-character-import-export.png) | Characters tab, Import/Export subtab for reusable character schemas |
| [13-background-tab.png](screenshots/13-background-tab.png) | Control panel, Background tab with Animated mode selected |
| [14-sky-background.png](screenshots/14-sky-background.png) | Stage with the Sky with clouds animated environment |
| [15-space-background.png](screenshots/15-space-background.png) | Stage with the Space with stars animated environment |
| [16-background-solid.png](screenshots/16-background-solid.png) | Background tab, Solid color mode |
| [17-background-image.png](screenshots/17-background-image.png) | Background tab, Custom image mode with scaling options |
| [18-welcome.png](screenshots/18-welcome.png) | Welcome splash over the default Slimey-on-clouds startup stage |
| [19-startup-default.png](screenshots/19-startup-default.png) | Default startup stage at 1280×720: Slimey on the clouds background |
| [20-interface-tab.png](screenshots/20-interface-tab.png) | Control panel Interface tab: render style and window size |
| [21-in-stage-control-panel.png](screenshots/21-in-stage-control-panel.png) | Control panel opened inside the stage |
| [22-in-stage-conductor.png](screenshots/22-in-stage-conductor.png) | Conductor opened inside the stage |
| [23-output-tab.png](screenshots/23-output-tab.png) | Control panel, Output tab with the direct stream output enabled |
| [24-cosmetics-tab.png](screenshots/24-cosmetics-tab.png) | Control panel, Cosmetics tab with hats and accessories lists and preview |

![Control panel with custom sprite attachments](screenshots/05-control-panel-characters.png)

![Party mode active](screenshots/02-party-mode.png)
