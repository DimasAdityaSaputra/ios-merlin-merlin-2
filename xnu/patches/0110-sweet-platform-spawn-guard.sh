#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p = Path("bsd/kern/kern_exec.c")
if not p.exists(): p = Path("xnu/bsd/kern/kern_exec.c")
s = p.read_text()
old = "#if XNU_TARGET_OS_OSX\n\t/* Check for platform passed in spawn attr if iOS binary is being spawned */"
new = "#if XNU_TARGET_OS_OSX && !defined(ARM64_BOARD_CONFIG_SWEET)\n\t/* Check for platform passed in spawn attr if iOS binary is being spawned */"
if old not in s: raise SystemExit("platform guard anchor missing")
if "SWEET platform spawn guard" not in s:
    s = s.replace(old, "\t/* SWEET platform spawn guard: this is not macOS posix_spawn. */\n" + new, 1)
p.write_text(s)
PY