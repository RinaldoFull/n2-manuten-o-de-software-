import re
import unittest
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent


class TestVersao(unittest.TestCase):
    def test_marcador_igual_ao_arquivo_version(self):
        versao = (RAIZ / "VERSION").read_text().strip()
        html = (RAIZ / "app" / "index.html").read_text(encoding="utf-8")
        m = re.search(r'<meta name="app-version" content="([^"]+)"', html)
        self.assertIsNotNone(m, "marcador app-version ausente em index.html")
        self.assertEqual(m.group(1), versao)

    def test_span_visivel_igual_ao_arquivo_version(self):
        versao = (RAIZ / "VERSION").read_text().strip()
        html = (RAIZ / "app" / "index.html").read_text(encoding="utf-8")
        m = re.search(r'<span id="versao">([^<]+)</span>', html)
        self.assertIsNotNone(m)
        self.assertEqual(m.group(1), versao)


if __name__ == "__main__":
    unittest.main()
