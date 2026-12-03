"""Le programme installé se met à jour par Setup, pas par échange d'EXE."""
from __future__ import annotations

import tempfile
import unittest
from pathlib import Path
from unittest import mock

from concertcutter import update, video
from concertcutter.install_channel import is_installed


class InstallChannelTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        self.directory = Path(temporary.name)
        self.payload = self.directory / "ConcertCutter.exe"
        self.payload.write_bytes(b"old")
        self.marker = self.directory / ".concertcutter-installed"
        self.marker.touch()
        self.cache = self.directory / "updates"

    def test_marker_identifies_installed_copy_only(self):
        self.assertTrue(is_installed(self.payload))
        other = self.directory / "portable" / "ConcertCutter.exe"
        other.parent.mkdir()
        other.touch()
        self.assertFalse(is_installed(other))

    def test_installed_channel_uses_manual_release_link_never_github_downloader(self):
        opener = mock.Mock(side_effect=AssertionError("unexpected network check"))
        browser = mock.Mock(return_value=True)
        updater = update.Updater(
            "4.1.0", root=self.cache, executable=self.payload,
            frozen=True, platform="win32", opener=opener, browser=browser,
        )
        self.assertFalse(updater.supported)
        for status in (updater.status(), updater.check()):
            self.assertTrue(status["updateViaInstaller"])
            self.assertFalse(status["canAutoUpdate"])
        opener.assert_not_called()
        with self.assertRaises(update.UpdateError):
            updater.download(object())
        with self.assertRaises(update.UpdateError):
            updater.prepare_restart()
        self.assertFalse(self.cache.exists())
        updater.open_site()
        browser.assert_called_once_with(update.RELEASES_URL)

    def test_portable_helper_does_not_replace_installed_binary(self):
        staged = self.directory / "new.exe"
        staged.write_bytes(b"new")
        backup = self.directory / "old.exe"
        status = self.directory / "status.json"
        process = mock.Mock()
        result = update.apply_staged_update(0, self.payload, staged, backup, status, process=process)
        self.assertNotEqual(result, 0)
        self.assertEqual(self.payload.read_bytes(), b"old")
        self.assertTrue(staged.exists())
        self.assertFalse(backup.exists())
        self.assertFalse(status.exists())
        process.assert_not_called()

    def test_ffmpeg_stays_outside_app_directory_when_installed(self):
        local = self.directory / "user-data"
        with (
            mock.patch.object(video.sys, "frozen", True, create=True),
            mock.patch.object(video.sys, "executable", str(self.payload)),
            mock.patch.dict(video.os.environ, {"LOCALAPPDATA": str(local)}),
        ):
            self.assertEqual(video.install_dir(), local / "ConcertCutter")
            self.marker.unlink()
            self.assertEqual(video.install_dir(), self.directory.resolve())
