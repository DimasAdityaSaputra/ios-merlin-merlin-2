#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/kern/kern_exec.c")
if not p.exists(): p=Path("xnu/bsd/kern/kern_exec.c")
s=p.read_text()
needle='''signature_failure_reason = os_reason_create(OS_REASON_EXEC,
				    EXEC_EXIT_REASON_WRONG_PLATFORM);'''
if "SWEET wrong platform" not in s:
 if s.count(needle) != 2: raise SystemExit(f"expected 2 wrong-platform sites, got {s.count(needle)}")
 code='''printf("SWEET wrong platform pid=%d name=%s proc_platform=%d psa=%d\\n", proc_getpid(p), p->p_name, proc_platform(p), psa ? psa->psa_platform : -1);
				'''
 s=s.replace(needle, code+needle)
 p.write_text(s)
PY