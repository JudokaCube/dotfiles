from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]

class UpdateTests(unittest.TestCase):
    def run_update(self, home, *flags):
        return subprocess.run(['bash', str(ROOT/'update.sh'), '--no-pull',
                               '--target-home', str(home), *flags], capture_output=True, text=True)

    def test_update_preserves_settings_and_is_idempotent(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp)
            shell = home/'.zshrc'
            shell.write_text('alias hi="echo hi"\npokego --name umbreon -s --no-title\n')
            qt = home/'.config/qt6ct/qt6ct.conf'
            qt.parent.mkdir(parents=True)
            qt.write_text('[Appearance]\nstyle=Fusion\ncolor_scheme_path=old\n[Fonts]\ngeneral=custom\n')
            hypr = home/'.config/hypr/hyprland.lua'
            hypr.parent.mkdir(); hypr.write_text('pc monitor settings')
            result = self.run_update(home, '--dry-run')
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn('umbreon', shell.read_text())
            self.assertFalse((home/'.config/rofi').exists())
            result = self.run_update(home)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(shell.read_text(), 'alias hi="echo hi"\npokego --name mew -s --no-title\n')
            self.assertIn('general=custom', qt.read_text())
            self.assertIn(f'color_scheme_path={home}/.config/qt6ct/colors/nord-hollow.conf', qt.read_text())
            self.assertEqual(hypr.read_text(), 'pc monitor settings')
            self.assertTrue((home/'.config/rofi/knight.png').is_file())
            self.assertTrue(list((home/'.local/state/dotfiles/backups').glob('*/.zshrc')))
            result = self.run_update(home)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn('0 files updated', result.stdout)

    def test_symlink_rejected_before_writes(self):
        with tempfile.TemporaryDirectory() as temp:
            home=Path(temp)/'home'; home.mkdir()
            outside=Path(temp)/'outside'; outside.mkdir()
            (home/'.config').symlink_to(outside, target_is_directory=True)
            result=self.run_update(home)
            self.assertNotEqual(result.returncode, 0)
            self.assertEqual(list(outside.iterdir()), [])

if __name__ == '__main__':
    unittest.main()
