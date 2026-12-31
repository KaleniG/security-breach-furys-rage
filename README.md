<p align="center"><img src="icon.png" width="128" alt=""></p>

<h1 align="center">Security Breach: Fury's Rage</h1>

*Security Breach: Fury's Rage* (2021) by Scott Cawthon is a beat 'em up in the style of old arcade
games, with the characters of *Five Nights at Freddy's: Security Breach*. This runs the Windows
version on Linux with Wine.

- [What you need](#what-you-need)
- [NixOS](#nixos) · [Debian, Ubuntu, Mint](#debian-ubuntu-mint) · [Fedora](#fedora) ·
  [Arch](#arch) · [Other Linux](#other-linux) · [Windows](#windows) · [macOS](#macos)
- [Playing](#playing)
- [How it works](#how-it-works)
- [If something doesn't work](#if-something-doesnt-work)
- [Licenses](#licenses)

## What you need

The game itself, `Security Breach Fury's Rage.exe`. It is not in the git repository; the zip version
of this project has it, unpacked, in the folder `Game`.

| File | SHA-256 |
| --- | --- |
| `Security Breach Fury's Rage.exe` | `6e569b077ad62933f149383bc162b833112850f4057bba8110b45b10bf798145` |

Also about 0.6 GB of disk space. The graphics card needs a driver with Vulkan 1.3; everything from
about the last ten years has one.

## NixOS

To just try it, without installing anything on your system (needs flakes turned on):

```sh
nix run github:KaleniG/security-breach-furys-rage -- install ~/Downloads/"Security Breach Fury's Rage.exe"
nix run github:KaleniG/security-breach-furys-rage
```

To install it, add the flake and turn it on:

```nix
# flake.nix
inputs.security-breach-furys-rage = {
  url = "github:KaleniG/security-breach-furys-rage";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

```nix
# NixOS configuration
imports = [ inputs.security-breach-furys-rage.nixosModules.default ];
programs.security-breach-furys-rage.enable = true;
hardware.graphics.enable32Bit = true;  # the game is a 32-bit program
```

or, with Home Manager:

```nix
imports = [ inputs.security-breach-furys-rage.homeManagerModules.default ];
programs.security-breach-furys-rage.enable = true;
```

Rebuild, then install the game itself once:

```sh
security-breach-furys-rage install ~/Downloads/"Security Breach Fury's Rage.exe"
```

After that, *Security Breach: Fury's Rage* is in your app menu.

From the zip, without GitHub: `url = "path:/where/you/unpacked/it";`, or `nix run path:. -- install`
and then `nix run path:.` in the unpacked folder.

Options, with their defaults:

```nix
programs.security-breach-furys-rage = {
  gameFolder = null;  # where the game goes; e.g. "$HOME/Games/SecurityBreachFurysRage"
                      # null: ~/.local/share/security-breach-furys-rage
  package = …;        # the launcher itself
};
```

There is also `overlays.default`, which adds `pkgs.security-breach-furys-rage`.

## Debian, Ubuntu, Mint

```sh
sudo dpkg --add-architecture i386 && sudo apt update
sudo apt install wine wine32:i386 xdotool mesa-vulkan-drivers:i386 curl
```

Then, in the folder with this README:

```sh
./security-breach-furys-rage install    # with the file or a folder behind it, if it is somewhere else
./security-breach-furys-rage menu       # adds it to your app menu
./security-breach-furys-rage            # starts it
```

## Fedora

```sh
sudo dnf install wine xdotool mesa-vulkan-drivers.i686 curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Arch

```sh
sudo pacman -S wine xdotool lib32-vulkan-icd-loader curl
```

Then the same three commands as for [Debian](#debian-ubuntu-mint).

## Other Linux

Install Wine 10 or newer with support for 32-bit programs, and `xdotool`, a 32-bit Vulkan driver.
Then use the same three commands as for [Debian](#debian-ubuntu-mint).

## Windows

The script isn't for it. Just start `Security Breach Fury's Rage.exe`. Not tested here.

## macOS

[CrossOver](https://www.codeweavers.com/crossover) may run it, with the same steps as on Windows.
Not tested here.

## Playing

The game shows its keys, and also takes a gamepad. Escape or Alt + F4 leaves the game.

All commands:

```
security-breach-furys-rage                  start the game
security-breach-furys-rage install [FILE]   set everything up
security-breach-furys-rage menu             add the game to the app menu (not needed on NixOS)
security-breach-furys-rage status           show what is installed where
```

Everything, also your progress, is in `~/.local/share/security-breach-furys-rage`; to keep it
somewhere else, set `SECURITYBREACHFURYSRAGE_DIR` to that folder, or `gameFolder` on
[NixOS](#nixos). To remove everything, delete that folder and, if you used `menu`, also
`~/.local/share/applications/security-breach-furys-rage.desktop` and
`~/.local/share/icons/hicolor/256x256/apps/security-breach-furys-rage.png`.

## How it works

The game gets a Wine folder of its own. It is not changed in any way.

**DXVK.** With Wine's own Direct3D 9, the lower half of the picture stays black in games made with
this engine. [DXVK](https://github.com/doitsujin/dxvk) draws it right. The Nix package brings it;
elsewhere, `install` downloads it.

**Full screen.** The game makes its window as large as the desktop, but GNOME's bar would stay above
it. The script tells the desktop that the window is meant to be full screen.

Tested in December 2026 with Wine 11.21 on NixOS with GNOME. The other systems are not tested.

## If something doesn't work

- **A virus scanner complains:** ClamAV reports this program as *Win.Malware.Generic-9950729-0*. That is a false alarm: what it looks for are names of files that belong to the engine of all these games (`mmf2d3d9.dll`).
- **"the game is already open", but it isn't:** something of Wine is still running;
  `WINEPREFIX=~/.local/share/security-breach-furys-rage/wine wineserver -k` ends it.
- **To see what Wine says:** start it from a terminal with `WINEDEBUG=` in front; the messages are then
  in `wine.log` in the game's folder.

## Licenses

- The script, the Nix files and this text: [MIT](LICENSE).
- The game and its pictures, including the one in `icon.png`: © Scott Cawthon. This project has nothing to do
  with them. Please don't upload the game here or ask for it in the issues.
- DXVK: [zlib license](https://github.com/doitsujin/dxvk/blob/master/LICENSE), by its authors.

`./make-zip "Security Breach Fury's Rage.exe"` packs this project together with the game into a zip in `dist/`, or in the
folder you name behind it, for your own computers (needs `zip` and `7z`).
