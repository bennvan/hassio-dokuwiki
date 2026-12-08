"""Exercise download failures without network requests or real waiting."""
import contextlib
import http.client
import importlib.util
import io
import json
import tempfile
import unittest
import urllib.error
from pathlib import Path
from unittest.mock import patch

spec = importlib.util.spec_from_file_location(
    'sources', Path(__file__).resolve().parents[1] / 'dokuwiki/tools/sources.py'
)
sources = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sources)
URL = 'https://example.org/plugin/zipball/test-commit'


class DownloadTests(unittest.TestCase):
    def setUp(self):
        self.tmp = self.enterContext(tempfile.TemporaryDirectory())
        self.root = Path(self.tmp)
        self.path = self.root / 'archive.zip'
        self.log = self.enterContext(contextlib.redirect_stdout(io.StringIO()))
        self.sleep = self.enterContext(patch.object(sources.time, 'sleep'))

    def test_timeout_and_server_error_then_success(self):
        with patch.object(sources.urllib.request, 'urlopen', side_effect=[
            TimeoutError('read timed out'),
            urllib.error.HTTPError(URL, 503, 'Unavailable', {}, None),
            io.BytesIO(b'complete archive'),
        ]) as fetch:
            sources.download_archive(URL, self.path)
        self.assertEqual(fetch.call_count, 3)
        self.assertEqual(self.path.read_bytes(), b'complete archive')
        self.assertEqual([c.args[0] for c in self.sleep.call_args_list], [2, 4])
        self.assertIn(URL, self.log.getvalue())
        self.assertIn('attempt 3/3', self.log.getvalue())

    def test_interrupted_body_is_replaced_not_appended(self):
        class Interrupted(io.BytesIO):
            def read(self, size=-1):
                if self.tell():
                    raise http.client.IncompleteRead(b'', 100)
                return super().read(size)
        with patch.object(sources.urllib.request, 'urlopen', side_effect=[
            Interrupted(b'partial'), io.BytesIO(b'complete'),
        ]):
            sources.download_archive(URL, self.path)
        self.assertEqual(self.path.read_bytes(), b'complete')

    def test_permanent_http_errors_do_not_retry(self):
        for code in (401, 403, 404):
            with self.subTest(code=code), patch.object(sources.urllib.request, 'urlopen',
                side_effect=urllib.error.HTTPError(URL, code, 'Denied or missing', {}, None)
            ) as fetch:
                with self.assertRaisesRegex(RuntimeError, 'Archive download failed') as result:
                    sources.download_archive(URL, self.path)
                self.assertIn(URL, str(result.exception))
                self.assertEqual(fetch.call_count, 1)
                self.assertFalse(self.path.exists())
        self.sleep.assert_not_called()

    def test_exhausted_retries_fail_and_remove_partial_file(self):
        self.path.write_bytes(b'partial')
        with patch.object(sources.urllib.request, 'urlopen', side_effect=TimeoutError()) as fetch:
            with self.assertRaisesRegex(RuntimeError, 'attempt 3/3'):
                sources.download_archive(URL, self.path)
        self.assertEqual(fetch.call_count, 3)
        self.assertFalse(self.path.exists())

    def test_checksum_failure_is_not_retried_or_cached(self):
        (self.root / 'sources.inventory.json').write_text(json.dumps({
            'sources_verified': True, 'components': [],
            'core': {'url': URL, 'sha256': '0' * 64},
        }))
        with patch.object(sources, 'ADDON', self.root), patch.object(
            sources.urllib.request, 'urlopen', return_value=io.BytesIO(b'wrong archive')
        ) as fetch:
            with self.assertRaisesRegex(ValueError, 'Archive checksum mismatch'):
                sources.assemble(self.root / 'output', self.root / 'cache')
        self.assertEqual(fetch.call_count, 1)
        self.assertFalse((self.root / 'cache').exists())
        self.assertFalse((self.root / 'output').exists())
        self.sleep.assert_not_called()


if __name__ == '__main__':
    unittest.main()
