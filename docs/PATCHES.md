# Changes in A10MW.exe

The addresses are those of the running program (load address 0x400000). The place in the file is the address minus 0x400000. The file size stays 2,408,448 bytes.

SHA-256 of the tested unmodified exe: `9B73455C9DA1D3B01323F0EA312BF8B74C94C504C40C7E6580C3D4BB447C0925`

`fix/install.ps1` contains the exact old and new bytes. It writes only if every old byte is what it expects.

## Values that depend on your settings

| Address | What it is | Original |
|---|---|---|
| `0x444EDC` | outer height of the window | 360 |
| `0x444EE1` | outer width of the window | 480 |
| `0x444EFF` | left edge of the window | 600 |
| `0x401465`, `0x4016DF` | picture height divided by width | 0.75 |
| `0x5E1640` | field of view, a multiplier of 45 degrees (vertical) | 1.0 |

The game builds its projection from the multiplier and from the two aspect numbers (`0x457C30`). Changing the height number keeps the vertical view and adds picture at the sides.

## Closing during a video

| Address | What changes |
|---|---|
| `0x451C13` | the video loop jumps to the new code |
| `0x56BAC0` | new code: leave the program if the window was closed |

## Skipping cutscenes

| Address | What changes |
|---|---|
| `0x4DF166` | the rule "not skippable the first time" is off |
| `0x4E0219`, `0x56BAE0` | while skipping, a camera move counts as finished at once |
| `0x4E5CF0`, `0x4E5D00`, `0x4E6060`, `0x4E6070`, `0x4E64D7`, `0x4E64E7`, `0x56BB10` | while skipping, scenes do not wait for the characters to reach their places |

The scene still goes through its own steps, so points and mission progress are kept. The short arrest scene after a fist fight cannot be skipped. The game forbids it on purpose, and it stays that way.

## Fist fight keys

Two tables of 48-byte rows: `0x5C0FB0` is the live one, `0x5C07A0` is used by "Restore Defaults". Rows 36 to 42 are the fight actions, with three keys each at +36, +40 and +44. Key numbers are DirectInput scan codes; 10012, 10013 and 10014 are the left, right and middle mouse buttons. The help text is at `0x58F3C8`.

## Config.dat

40 bytes, 4-byte numbers: version (4), language, width, height, multiplayer flag, port, host address, then the player name (up to 9 letters). The installer changes only the width and the height.
