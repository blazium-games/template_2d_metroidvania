# Metroidvania

![Metroidvania](https://raw.githubusercontent.com/blazium-games/template_2d_metroidvania/master/docs/media/header.png)

![Metroidvania screenshot](https://raw.githubusercontent.com/blazium-games/template_2d_metroidvania/master/docs/media/screenshot.png)

[Watch the preview (MP4)](https://github.com/blazium-games/template_2d_metroidvania/blob/master/docs/media/preview.mp4)

Two rooms and a gate. Primary takes the dash. Leap crosses only after the dash is owned.

Follow-on scene: `scenes/room_b.tscn`.

## What you get

- Room A, a pixel-art castle hall: the king (the runner), a glowing blue gem (the dash pickup), and a red door marked LOCKED (the gate). A hint line at the top says what to do next, and DASH / CLIMB slots light up as you gain them.
- The gate rule: leaping before you own the dash is refused. The king bumps the door, the screen shakes, a sound plays, and a red notice says why. Take the dash and the gem flies to the king, the door swings open and turns green, and the sign reads OPEN.
- With the dash the king moves faster and leaves a purple dash trail.
- Room B: leaping through the open gate dashes the king into the door, carries your run over (`stash_run`), and grants the climb. A marked shelf shows where to build the next ledge.
- Pixel font HUD, a pause veil, short sound effects, and a quiet castle music loop.
- Autowork tests for the rules, a name check, and a scripted demo in `tools/capture/` that plays the loop and prints `DEMO ... ok` lines.

## How to play

1. Press Space. The gate stays shut because you have no dash yet.
2. Walk with WASD (or the gamepad d-pad) inside room A.
3. Press F, left click, or the west gamepad button to take the dash.
4. Press Space (or the south gamepad button) to leap into room B.

Escape or Start pauses and resumes.

## Where to start editing

- `scripts/rules.gd` holds the gate, dash, and climb rules. The tests in `tests/gdscript/test_loop.gd` cover it.
- `scripts/presenter.gd` reads input in room A, moves the runner, and updates the hint.
- `scenes/opener.tscn` is the room A layout. `scenes/room_b.tscn` with `scripts/follow.gd` is room B.
- `scenes/overlay.tscn` with `scripts/overlay.gd` is the HUD both rooms share (hint, ability slots, notices, pause veil, fade, music). `scripts/flipbook.gd` plays the sprite strips.
- `assets/` holds the CC0 art, sounds, and font. See [Credits](#credits).
- `tools/capture/demo_driver.gd` is the scripted demo. Run `blazium --path . res://tools/capture/capture.tscn` to watch it. Set `DEMO_NO_CAPTIONS=1` to hide its captions.

## Open

Download the editor from [blazium.app/download](https://blazium.app/download), or install it with:

```text
blazium-cli install latest-release
```

Open this folder and press Play. The main scene is `scenes/opener.tscn`.

## Controls

WASD or the gamepad d-pad moves the king inside room A (faster once the dash is owned). Space or the south gamepad button leaps. Escape or Start pauses. F, left click, or the west gamepad button is the primary action.

## Tests

From this folder, with `blazium` on your PATH:

```text
blazium --headless --path . -s res://run_tests.gd
python tools/check_names.py
```

Exit code 0 on both is the pass. Crash reporting is in [docs/crash-reporting.md](docs/crash-reporting.md). How to extend this starter is in [docs/engineer.md](docs/engineer.md).

Game MCP tools: `read_metro, reset_metro, set_halt, exercise_metro`. `exercise_*` calls one public rule method. Pass `action` and an `args` array. It is not eval. Headless Autowork does not start MCP unless you also pass `--enable-mcp`.

## Publish on Blazium Games

Games made from this starter can be published on [Blazium Games](https://blazium.games). The docs are at [docs.blazium.games](https://docs.blazium.games). Upload builds with `chauffeur`, the `@blazium-games/cli` package. The Blazium engine and the Blazium Games store are independent: a game on the store does not have to use the engine, and the engine does not require the store.

## Credits

Art, sounds, and the font are CC0. The full list (packs, authors, links, and files) is in [assets/CREDITS.md](assets/CREDITS.md): Kings and Pigs by pixelfrog-assets, Ninja Adventure by pixel-boy, and m5x7 by managore.

## Blazium Engine

[Blazium Engine](https://blazium.app) is the free MIT game engine. The editor belongs to it. `blazium-cli` installs editors, manages projects, remote-controls a running editor, and deploys to Steam and itch.io. Two lines ship: `blazium-dev` is the Godot 4.3+ line, and `blazium_4.8` is the Godot 4.8+ line. Hub, the crash reporter, skills, and subagents track `blazium_4.8`.

## Blazium Games

[Blazium Games](https://blazium.games) is a separate store, operated by Divine Games, Inc. It is the platform for playing and publishing games, applications, mods, and assets. A game on that store does not have to be made with the Blazium engine, and the engine does not require that store. `chauffeur` is the only upload tool for Blazium Games. Docs are at [docs.blazium.games](https://docs.blazium.games).

## Community

- Official website: [https://blazium.app/](https://blazium.app/)
- IndieDB blog: [https://www.indiedb.com/engines/blazium-engine](https://www.indiedb.com/engines/blazium-engine)
- Official community: [Discord](https://blazium.app/chat)
- Docs: [docs.blazium.app](https://docs.blazium.app)

## Platform

- Docs: [docs.blazium.app](https://docs.blazium.app) and [docs.blazium.games](https://docs.blazium.games)
- Skills: `npm install @blazium-engine/skills`
- Editor MCP: http://127.0.0.1:6506/mcp for scenes, scripts, and Autowork tools
- Game MCP: http://127.0.0.1:6507/mcp for this starter only
- CLI: [blazium-cli](https://github.com/blazium-games/blazium-cli) installs the editor. It is not the Games uploader.
- Hub: [BlaziumHub](https://github.com/blazium-games/blazium-hub) opens projects in the editor
- Launcher: [BlaziumLauncher](https://github.com/blazium-games/games_launcher) plays store games. It does not open this starter.
- Support: [blazium-games/support](https://github.com/blazium-games/support/issues). Status: [status.blazium.games](https://status.blazium.games)

Run one starter at a time. Every starter uses ports 6506 and 6507.

## Support

- Bugs in this starter: open an issue on this repository.
- Engine bugs: [blazium-games/blazium](https://github.com/blazium-games/blazium/issues).
- Store, account, or payment issues: [blazium-games/support](https://github.com/blazium-games/support/issues) or [blazium.games/support](https://blazium.games/support). Email [support@blazium.games](mailto:support@blazium.games) for account and payment problems. Do not post passwords, login codes, API keys, or payment details.
- Security reports: use the private advisory on [blazium-games/support](https://github.com/blazium-games/support/security/advisories/new). Do not open a public issue.
- Status: [status.blazium.games](https://status.blazium.games).

## License

Licensed under the MIT License. See [LICENSE](LICENSE).
