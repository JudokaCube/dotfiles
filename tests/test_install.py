"""Run without changing the user's home or installing packages."""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT=Path(__file__).resolve().parents[1]

class InstallerTests(unittest.TestCase):
    def test_dry_run_and_backup(self):
        with tempfile.TemporaryDirectory() as temp:
            home=Path(temp)/'home';home.mkdir()
            original=home/'.zshrc';original.write_text('existing config\n')
            command=['bash',str(ROOT/'install.sh'),'--target-home',str(home)]
            subprocess.run(command+['--dry-run'],input='y\n'*5,text=True,capture_output=True,check=True)
            self.assertEqual(original.read_text(),'existing config\n')
            self.assertFalse((home/'.config').exists())
            subprocess.run(command,input='y\n'*5+'n\n'*10,text=True,capture_output=True,check=True)
            self.assertTrue((home/'.config/hypr/hyprland.lua').is_file())
            self.assertTrue((home/'.config/mpv/scripts/system-uosc.lua').is_file())
            palette=home/'.config/qt6ct/colors/nord-hollow.conf'
            self.assertTrue(palette.is_file())
            self.assertIn(f'color_scheme_path={palette}', (home/'.config/qt6ct/qt6ct.conf').read_text())
            self.assertTrue((home/'.config/fastfetch/assets/hollow-knight.png').is_file())
            saved=list((home/'.local/state/dotfiles/backups').glob('*/.zshrc'))
            self.assertEqual(len(saved),1)
            self.assertEqual(saved[0].read_text(),'existing config\n')

    def test_symlinked_parent_is_not_written(self):
        with tempfile.TemporaryDirectory() as temp:
            home=Path(temp)/'home';home.mkdir()
            elsewhere=Path(temp)/'elsewhere';elsewhere.mkdir()
            (home/'.config').symlink_to(elsewhere,target_is_directory=True)
            result=subprocess.run(['bash',str(ROOT/'install.sh'),'--target-home',str(home)],input='n\ny\nn\nn\nn\n',text=True,capture_output=True)
            self.assertNotEqual(result.returncode,0)
            self.assertFalse(list(elsewhere.iterdir()))

if __name__=='__main__':unittest.main()
