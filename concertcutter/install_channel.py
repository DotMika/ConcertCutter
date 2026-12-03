"""Recognize the sidecar installed by the Windows setup, not the portable EXE."""
from __future__ import annotations

from pathlib import Path


def is_installed(executable: Path) -> bool:
    # Resolve first so starting the executable through a link doesn't turn on
    # portable self-replacement for an installed copy.
    return executable.resolve().with_name(".concertcutter-installed").is_file()
