#!/usr/bin/env python3
"""Pruebas locales con comandos simulados: no cambian el sistema ni usan la red."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parent

class HealthTests(unittest.TestCase):
    def run_health(self, stubs):
        with tempfile.TemporaryDirectory() as tmp:
            directory = Path(tmp)
            for name, script in stubs.items():
                f = directory / name
                f.write_text('#!/bin/bash\n' + script + '\n')
                f.chmod(0o755)
            result = subprocess.run(['/bin/bash', str(ROOT / 'turbotux-health')],
                                    env={**os.environ, 'PATH': tmp},
                                    capture_output=True, text=True, timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            return result.stdout

    def test_normal(self):
        output = self.run_health({
            'uname': 'echo kernel-test',
            'awk': 'echo RAM-test',
            'df': 'echo espacio-test',
            'lsblk': 'echo disco-test',
            'nmcli': 'echo eth-test:ethernet:connected',
        })
        for text in ('kernel-test', 'RAM-test', 'espacio-test', 'disco-test',
                     'eth-test:ethernet:connected', 'puede ser temporal', 'Solo lectura'):
            self.assertIn(text, output)

    def test_menu_abre_revision(self):
        with tempfile.TemporaryDirectory() as tmp:
            (Path(tmp) / 'cat').symlink_to('/bin/cat')
            fake = Path(tmp) / 'turbotux-health'
            fake.write_text('#!/bin/bash\necho REVISION-DESDE-MENU\n')
            fake.chmod(0o755)
            result = subprocess.run(['/bin/bash', str(ROOT / 'turbotux-welcome')],
                                    input='5\n\n0\n', text=True, capture_output=True,
                                    env={**os.environ, 'PATH': tmp, 'TERM': 'dumb'}, timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertIn('REVISION-DESDE-MENU', result.stdout)

    def test_fallos_y_comandos_ausentes(self):
        output = self.run_health({'uname': 'exit 1', 'df': 'exit 1',
                                  'lsblk': 'exit 1', 'nmcli': 'exit 1'})
        for text in ('No se pudo leer', 'RAM: información no disponible',
                     'No se pudo consultar el espacio', 'No se pudo consultar los discos',
                     'NetworkManager no responde'):
            self.assertIn(text, output)
        output = self.run_health({'uname': 'echo ok'})
        for text in ('No se encontró df', 'No se encontró lsblk', 'No se encontró nmcli'):
            self.assertIn(text, output)

if __name__ == '__main__':
    unittest.main(verbosity=2)
