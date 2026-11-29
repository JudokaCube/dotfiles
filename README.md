# dotfiles

Nord-inspired Linux desktop and terminal configs.

- Hyprland: square windows, light blue borders, launcher, media keys and screenshot menu.
- Kitty, Zsh/Bash and Starship; optional Oh My Zsh and Umbreon shell art.
- Rofi, Fuzzel, Qt6, Fastfetch, btop, bottom and CAVA.
- mpv video settings and uosc colors.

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
