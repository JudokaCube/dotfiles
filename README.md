# dotfiles

Nord × Hollow Knight desktop and terminal configs: dark surfaces, ivory text and frost-blue accents.

- Hyprland with **Noctalia**: desktop shell, square windows, light blue borders, launcher, media keys and screenshot menu.
- Kitty, Zsh/Bash and Starship; optional Oh My Zsh and shiny Mew shell art.
- Dark Nord Rofi and Qt6 palette, Hollow Knight Fastfetch with bundled mask artwork, Fuzzel, btop, bottom and CAVA.
- mpv video settings and uosc colors.

## Requirements

The desktop setup needs **Hyprland with Lua config support and Noctalia**. Noctalia starts automatically from the Hyprland config and provides the desktop shell. Installing these files alone does not install the desktop unless you accept the installer’s package prompts.

| Component | Required apps |
| --- | --- |
| Desktop | Hyprland, Noctalia, Kitty, Nautilus, hyprpolkitagent, Qt6ct |
| Launchers and screenshots | Rofi, Fuzzel, rofimoji, hyprpicker, grimblast, grim, slurp, wl-clipboard |
| Media and brightness keys | PipeWire/WirePlumber, playerctl, brightnessctl |
| Shell and fonts | Zsh, Starship, JetBrains Mono Nerd Font; autosuggestions and syntax highlighting |
| Optional tools | Fastfetch, btop, bottom, CAVA; mpv with uosc; pokego |

The installer offers dependencies for each selected group on Arch-based distros. Noctalia is included in the desktop group. `grimblast-git`, `mpv-uosc` and `pokego-bin` are offered through an existing AUR helper. On other distros, install the equivalent packages first.

## Install

```sh
git clone https://github.com/JudokaCube/dotfiles.git
cd dotfiles
./install.sh
```

Choose each group interactively. Existing files are moved to `~/.local/state/dotfiles/backups/` before copying. To restore one, copy its saved file back to the same relative path in your home.

On Arch-based distros, the installer offers missing official packages with `pacman -Syu` and optional AUR packages through an existing `paru` or `yay`. Package installation is optional. Other distros can install the listed apps manually.

Preview without changes: `./install.sh --dry-run`. Use `--target-home /absolute/path` to install elsewhere.

Hyprland requires a version supporting Lua configs. The keyboard layout is Spanish (`es`); edit `~/.config/hypr/hyprland-gui.lua` to change it. Noctalia provides the desktop shell. mpv uses uosc; install the optional package or re-enable `osc` and `osd-bar`. Oh My Zsh is used only if already installed; Zsh works without it.

Browser profiles, accounts, credentials, history, personal files and configs for apps under development are excluded.

## Update an existing PC

Run `./update.sh` from your checkout. It pulls the latest changes and applies Rofi,
Kitty, Starship, Qt6 colors and Hollow Knight Fastfetch, including both mask images.
Requires Git and Python 3. It replaces these theme configs, preserves Qt preferences,
and changes existing `pokego --name umbreon` commands to Mew, keeping their flags.
Hyprland, monitor/keyboard settings and other shell customizations are left alone.
No packages are installed. Changed files are backed up under
`~/.local/state/dotfiles/backups/`.

```sh
cd ~/dotfiles  # use your checkout's actual path
git pull --ff-only  # first time: get the new updater
./update.sh
```

Preview: `./update.sh --dry-run` (uses the current checkout without pulling).
Apply offline: `./update.sh --no-pull`.
Use `--target-home /absolute/path` to apply to another home directory.
