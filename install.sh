#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
target=$HOME
dry_run=false
while (($#)); do
  case "$1" in
    --dry-run) dry_run=true; shift ;;
    --target-home) [[ $# -ge 2 ]] || { echo 'Missing target directory' >&2; exit 2; }; target=$2; shift 2 ;;
    --help) echo 'Usage: ./install.sh [--dry-run] [--target-home DIRECTORY]'; exit 0 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done
[[ $target = /* && $target != / ]] || { echo 'Use an absolute home directory, not /.' >&2; exit 2; }
ask() {
  local answer
  read -r -p "$1 [y/N] " answer || return 1
  [[ $answer == [yY] || $answer == [yY][eE][sS] ]]
}
files=(); packages=(); aur=()
choose() {
  local title=$1 deps=$2 extras=$3; shift 3
  if ask "Install $title configs?"; then
    files+=("$@")
    read -r -a selected_packages <<< "$deps"
    packages+=("${selected_packages[@]}")
    read -r -a selected_aur <<< "$extras"
    aur+=("${selected_aur[@]}")
  fi
}
choose 'Zsh, Bash and Starship' 'zsh starship zsh-autosuggestions zsh-syntax-highlighting' 'pokego-bin' shell/zshrc shell/bashrc shell/bash_profile config/starship.toml
choose 'Kitty and Nord colors' 'kitty ttf-jetbrains-mono-nerd' '' config/kitty/kitty.conf config/kitty/nord.conf
choose 'Hyprland + Noctalia desktop, launchers and screenshots' 'noctalia hyprland kitty nautilus rofi fuzzel rofimoji hyprpicker hyprpolkitagent brightnessctl playerctl wireplumber grim slurp wl-clipboard qt6ct ttf-jetbrains-mono-nerd' 'grimblast-git' config/hypr/hyprland.lua config/hypr/hyprland-gui.lua config/hypr/scripts/screenshot-menu.sh config/rofi/config.rasi config/rofi/knight.png config/fuzzel/screenshot.ini config/qt6ct/qt6ct.conf config/qt6ct/colors/nord-hollow.conf
choose 'Fastfetch, btop, bottom and CAVA' 'fastfetch btop bottom cava' '' config/fastfetch/config.jsonc config/fastfetch/assets/hollow-knight.png config/btop/btop.conf config/bottom/bottom.toml config/cava/config
choose 'mpv with uosc settings' 'mpv' 'mpv-uosc' config/mpv/mpv.conf config/mpv/script-opts/uosc.conf config/mpv/scripts/system-uosc.lua
((${#files[@]})) || { echo 'Nothing selected.'; exit 0; }
backup="$target/.local/state/dotfiles/backups/$(date +%Y%m%d-%H%M%S)-$$"
echo "Target: $target"
echo "Existing files will be backed up to: $backup"
for file in "${files[@]}"; do
  case $file in
    config/*) relative=".config/${file#config/}" ;;
    shell/*) relative=".${file#shell/}" ;;
  esac
  destination="$target/$relative"
  if $dry_run; then echo "Would copy $relative"; continue; fi
  # Refuse symlinked parent directories to avoid writing outside the target home.
  parent=$(dirname "$destination")
  while [[ $parent != / && $parent != "$target" ]]; do
    [[ ! -L $parent ]] || { echo "Refusing symlinked parent: $parent" >&2; exit 1; }
    parent=$(dirname "$parent")
  done
  mkdir -p -- "$(dirname "$destination")"
  if [[ -e $destination || -L $destination ]]; then
    mkdir -p -- "$backup/$(dirname "$relative")"
    mv -- "$destination" "$backup/$relative"
  fi
  cp -p -- "$root/$file" "$destination"
  if [[ $file == config/qt6ct/qt6ct.conf ]]; then
    contents=$(<"$destination")
    printf '%s\n' "${contents//@TARGET_HOME@/$target}" > "$destination"
  fi
done
if $dry_run; then
  echo "Optional official packages: ${packages[*]}"
  echo "Optional AUR packages: ${aur[*]}"
  echo 'Dry run complete; no files or packages changed.'
  exit 0
fi
if command -v pacman >/dev/null; then
  missing=()
  while IFS= read -r package; do
    [[ -n $package ]] && { pacman -Q "$package" >/dev/null 2>&1 || missing+=("$package"); }
  done < <(printf '%s\n' "${packages[@]}" | sort -u)
  if ((${#missing[@]})); then
    echo "Missing official packages: ${missing[*]}"
    if ask 'Install these with pacman (full system update)?'; then
      sudo pacman -Syu --needed "${missing[@]}"
    fi
  fi
  missing=()
  while IFS= read -r package; do
    [[ -n $package ]] && { pacman -Q "$package" >/dev/null 2>&1 || missing+=("$package"); }
  done < <(printf '%s\n' "${aur[@]}" | sort -u)
  if ((${#missing[@]})); then
    echo "Optional AUR packages: ${missing[*]}"
    helper=''
    if command -v paru >/dev/null; then helper=paru
    elif command -v yay >/dev/null; then helper=yay; fi
    if [[ -n $helper ]] && ask "Install optional packages with $helper (review build prompts)?"; then
      "$helper" -S --needed "${missing[@]}"
    else echo 'Skipped AUR packages. Install them later with your preferred AUR helper.'; fi
  fi
else
  echo "Install the apps through your package manager: ${packages[*]}"
fi
echo 'Done. Restart your terminal to load shell settings. Existing files are in the backup directory above.'
echo 'Hyprland uses Lua configuration and a Spanish keyboard layout; adjust config/hypr/hyprland-gui.lua for your keyboard.'
echo 'mpv controls require uosc; if you skip it, set osc=yes and osd-bar=yes in ~/.config/mpv/mpv.conf.'
