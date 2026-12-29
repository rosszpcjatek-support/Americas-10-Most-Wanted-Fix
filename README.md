# America's 10 Most Wanted Fix

Makes the 2004 PC game **America's 10 Most Wanted** (also sold as **Fugitive Hunter: War on Terror**) run properly on Windows 10 and 11, without dgVoodoo.

**English:** The game starts in 640x480, stretches the picture on wide screens, has no frame rate limit and keeps running after you close it during a video. This fix sets your own resolution, the right aspect ratio and a wider view, limits the frame rate, gives you a proper window, lets you skip the cutscenes, and moves the fist fights from the numpad to the mouse. One file installs it, another one removes it.

**Magyarul:** A játék 640x480-ban indul, széles kijelzőn széthúzza a képet, nincs FPS-korlátja, és videó közben bezárva a háttérben tovább fut. Ez a javítás a saját felbontásodat, a helyes képarányt és szélesebb látószöget állít be, korlátozza az FPS-t, rendes ablakos módot ad, átugorhatóvá teszi az átvezetőket, és a verekedést a számbillentyűzetről az egérre teszi át. Egy fájl telepíti, egy másik eltávolítja. [Teljes magyar leírás](README.hu.md)

![Before and after the fix, the first beach level](docs/before-after.jpg)

## What it fixes

| Problem | With the fix |
|---|---|
| Starts in 640x480 | Your desktop resolution, or any other you type in |
| Stretched picture on wide screens | Correct aspect ratio, adjustable field of view |
| No frame rate limit | 60 FPS, or any limit you like (120 was tested too) |
| Tiny window in windowed mode | Large, sharp, resizable window |
| Closing the game during a video leaves it running in the background | It really closes |
| Most cutscenes cannot be skipped | Esc skips them |
| Fist fights are controlled with the numpad | Mouse, Q, E and Space (optional) |

The menus and the in-game display are still stretched to the screen, as in the original.

## Screenshots

All taken with the fix, at 2560x1600 and 120 FPS.

| | |
|---|---|
| ![Beach](docs/beach.jpg) | ![Jungle](docs/jungle.jpg) |
| ![Hacienda](docs/hacienda.jpg) | ![Thunder Rock](docs/thunder-rock.jpg) |
| ![Paris](docs/paris.jpg) | ![Catacombs](docs/catacombs.jpg) |

## What you need

- The game, installed.
- An `A10MW.exe` **without copy protection**, 2,408,448 bytes. The exe on the original disc has SafeDisc protection, which Windows 10 and 11 cannot run, and it cannot be patched. This project does not contain one and does not help you find one.
- A graphics card and driver that [DXVK 3](https://github.com/doitsujin/dxvk) supports. An up-to-date driver is usually enough.

No game files are included here. The installer changes your own copy.

## Install

1. Download the zip from **Releases** and unpack it anywhere.
2. Double-click `Install.cmd`. If it does not find the game, select `A10MW.exe` in the `MAKE` folder of the game.
3. Answer the questions. Enter accepts the suggested value.

Run `Install.cmd` again at any time to change the settings. `Uninstall.cmd` puts the original files back.

If the game is in `Program Files`, right-click the `.cmd` file and choose "Run as administrator".

## Play

The installer can put two shortcuts on your desktop, one for full screen and one for a window. By hand: `A10MW.exe` starts full screen, `A10MW.exe w` starts in a window.

Fist fight keys (they can be changed in the game under Control Options):

| Action | Keys |
|---|---|
| Left punch | left mouse button, Q |
| Right punch | right mouse button, E |
| Kick | Space, middle mouse button |
| Block | left or right Shift |
| Crouch | C, left Ctrl |
| Lean away | R |
| Help | F1, H |

The old numpad keys still work next to the new ones.

## Settings without the installer

`dxvk.conf` in the `MAKE` folder is a text file:

| Line | Meaning |
|---|---|
| `d3d9.maxFrameRate = 60` | frame rate limit, 0 = none |
| `d3d9.samplerAnisotropy = 16` | texture sharpness, 0 to 16 |
| `dxvk.hud = fps` | frame rate counter, a `#` in front switches it off |

All installer options, for use without questions:

```
powershell -ExecutionPolicy Bypass -File fix\install.ps1 -Quiet -Game "D:\Games\America's 10 Most Wanted" -Width 1920 -Height 1080 -WindowWidth 1280 -Fps 60 -Fov 1.1 -ShowFps -OriginalFightKeys -DesktopShortcuts
```

## Tested

On one Windows 11 computer, 2560x1600 display: menus, cutscenes and the start of several levels, in a window and full screen, at 120 FPS.

Not tested: Windows 10, a complete playthrough, a controller, the original network multiplayer. The new fight keys were checked in the game's fight mode, but not in a whole fight. If you find a problem, please open an issue and write down the level and what you did.

## If something goes wrong

- **"This A10MW.exe has already been changed"**: another patch is in it. Put the unmodified exe back first.
- **The game does not start**: update your graphics driver, then look at `A10MW_d3d9.log` in the `MAKE` folder.
- **Full screen stays black**: choose a resolution your display lists in the Windows display settings.
- **You already use the FOV Fix (.asi)**: the installer notices it and leaves the field of view to it.

## How it works

The installer replaces 33 small pieces of the exe, writes the resolution into `Config.dat`, and copies DXVK next to the game. Every address is listed in [docs/PATCHES.md](docs/PATCHES.md).

## Credits

- [DXVK](https://github.com/doitsujin/dxvk) by Philip Rebohle and contributors translates the old Direct3D 8 calls to Vulkan. Its two DLL files are included unchanged, see [THIRD-PARTY.md](THIRD-PARTY.md).
- The rest of this project is under the [MIT license](LICENSE).

This is a fan project. It is not connected to the makers or publishers of the game. All names belong to their owners.
