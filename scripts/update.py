#!/usr/bin/env python3
"""Apply the shared theme without replacing machine-specific desktop or shell settings."""
import argparse
import datetime
import os
from pathlib import Path
import re
import shutil

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('--target-home', type=Path, default=Path.home())
parser.add_argument('--dry-run', action='store_true', help='preview local files without pulling or writing')
parser.add_argument('--no-pull', action='store_true', help='apply this checkout without pulling')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
home = args.target_home
if not home.is_absolute() or home == Path('/') or not home.is_dir():
    parser.error('--target-home must be an existing absolute home directory')
home = home.resolve()
files = ['rofi/config.rasi', 'rofi/knight.png', 'kitty/kitty.conf', 'kitty/nord.conf',
         'starship.toml', 'qt6ct/colors/nord-hollow.conf',
         'fastfetch/config.jsonc', 'fastfetch/assets/hollow-knight.png']
changes = {home / '.config' / f: (root / 'config' / f).read_bytes() for f in files}

def check_path(path):
    current = path
    while current != home:
        if current.is_symlink():
            parser.error(f'refusing symlink: {current}')
        current = current.parent

# Preserve Qt fonts, icons and other preferences; change only palette settings.
qt = home / '.config/qt6ct/qt6ct.conf'
check_path(qt)
text = qt.read_text() if qt.exists() else (root / 'config/qt6ct/qt6ct.conf').read_text()
settings = {'color_scheme_path': str(home / '.config/qt6ct/colors/nord-hollow.conf'),
            'custom_palette': 'true'}
lines = text.splitlines()
start = next((i for i, line in enumerate(lines) if line.strip() == '[Appearance]'), None)
if start is None:
    lines.extend(['', '[Appearance]']); start = len(lines) - 1
end = next((i for i in range(start + 1, len(lines)) if lines[i].startswith('[')), len(lines))
section = lines[start + 1:end]
for key, value in settings.items():
    section = [line for line in section if not line.strip().startswith(key + '=')]
    section.append(f'{key}={value}')
changes[qt] = ('\n'.join(lines[:start + 1] + section + lines[end:]) + '\n').encode()

# Keep aliases, plugins and startup commands. Only switch the existing Pokémon.
for name in ['.zshrc', '.bashrc', '.bash_profile']:
    path = home / name
    check_path(path)
    if path.exists():
        text = path.read_text()
        updated = re.sub(r'(\bpokego\s+--name\s+)umbreon\b', r'\1mew', text)
        if updated != text:
            changes[path] = updated.encode()

backup = home / '.local/state/dotfiles/backups' / (datetime.datetime.now().strftime('%Y%m%d-%H%M%S') + f'-{os.getpid()}')
# Validate all destinations before writing any file.
for path in changes:
    check_path(path)
check_path(backup)
changed = 0
for path, data in changes.items():
    if path.exists() and path.read_bytes() == data:
        continue
    relative = path.relative_to(home)
    print(('Would update ' if args.dry_run else 'Updating ') + str(relative))
    changed += 1
    if args.dry_run:
        continue
    if path.exists():
        saved = backup / relative
        saved.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(path, saved)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
if args.dry_run:
    print(f'{changed} files would change. No files written or repository updates fetched.')
else:
    print(f'{changed} files updated. Reopen Kitty, Rofi and Qt apps.')
    if backup.exists():
        print(f'Previous files: {backup}')
