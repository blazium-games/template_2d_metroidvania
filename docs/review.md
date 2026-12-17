# Review: Metroidvania starter (phase 2)

## What was missing or weak

- Art: every object was a flat ColorRect. The runner was a white box, the dash pickup a blue square, the gate a red bar, and the rooms two dark rectangles. Nothing said "castle" or "metroidvania".
- Readability: the gate state only showed as a colour change (red to green). Taking the dash had no visible pickup moment, and the dash itself did nothing you could see or feel.
- Feedback: a refused leap only changed the hint text. There was no sound, no motion, and no notice. Leaping into room B was an instant scene cut.
- Audio: none.
- HUD: one default-font label. No ability display, no pause screen (Esc paused the tree with nothing on screen), no title.
- Room B: one white box and a hint line; the climb it grants was not shown anywhere.
- Demo: no captions, and real mouse or key input could disturb a recording.

## What changed

- Art (Kings and Pigs, CC0): the king with idle, run, jump, door-in, and door-out strips; a real door for the gate (shut, then the opening strip); a blue diamond for the dash pickup with a glow and a gentle bob; nine-patch castle walls cut from the terrain sheet; windows, a pennant, and a shelf as decoration. Pixel art uses nearest filtering (project setting).
- Gate readability: the door is tinted red with a LOCKED sign. Taking the dash opens it, tints it green, and the sign reads OPEN. Room B is visible through the gap in green so you can see where you are going.
- Dash: the gem flies to the king and bursts into small gems; the DASH slot lights up; the king moves 1.7x faster and leaves a purple afterimage trail. Leaping through the open gate dashes the king to the door (trail included), plays the door-in strip, and fades to room B.
- Refusals: a refused leap makes the king hop and bump the door, the door shudders and flashes red, the screen shakes, two sounds play, and a red notice says "LOCKED: the gate needs the DASH." Pressing F again after taking the dash says "You already own the dash."
- Room B: same castle art, the king steps out of a door, DASH and CLIMB slots light up, a notice says the climb was gained, and a marked shelf shows where the next ledge goes.
- HUD (`scenes/overlay.tscn`, shared by both rooms): m5x7 font, #231C37 bar with an #AD41DE accent line, title, hint line (still `Hud/Hint`), ability slots, notice line, "Paused / Esc or Start to resume" veil, fade between rooms, and "Made with Blazium".
- Sound (Ninja Adventure, CC0): gem taken, gate refused, door bump, dash whoosh, room reached, and a quiet castle music loop (-24 dB) that carries on across the room change.
- Demo driver: captions (hidden with `DEMO_NO_CAPTIONS=1`), real mouse and keys ignored, longer beats for the new animations, and the click now aims at a sprite instead of a ColorRect.
- README: header, screenshot, and video as absolute URLs; feature list and controls updated; Publish on Blazium Games and Credits sections.

Rules (`scripts/rules.gd`), tests, input actions, and MCP tools are unchanged.

## Still left

- Movement is still free top-down movement inside a flat rectangle. There is no gravity, no floor collision, and no real jump arc; the leap is a scripted move to the door. A proper side-view room with a CharacterBody2D and a TileMapLayer is the next step for a real metroidvania.
- Primary takes the dash from anywhere in room A, not only next to the gem (kept so the README rule stays true). Requiring the king to touch the gem would read better.
- Room B has no movement and no ledge logic yet; `cross_ledge()` is tested but not used in a scene.
- BootGuard prints "No current camera" once when the capture scene starts, because the capture root has no camera for its first frame. It is harmless.
