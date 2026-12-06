#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p = Path("bsd/kern/mach_loader.c")
if not p.exists(): p = Path("xnu/bsd/kern/mach_loader.c")
s = p.read_text()
needle = """\t\tif (ret != KERN_SUCCESS) {
\t\t\treturn LOAD_NOSPACE;
\t\t}"""
if "SWEET map_segment fail" not in s:
    n=s.count(needle)
    if n < 3: raise SystemExit(f"expected map failure sites, got {n}")
    repl="""\t\tif (ret != KERN_SUCCESS) {
\t\t\tprintf(\"SWEET map_segment fail ret=0x%x vm=[0x%llx,0x%llx) file=[0x%llx,0x%llx)\\n\", ret, (uint64_t)cur_start, (uint64_t)cur_end, (uint64_t)(file_start + cur_offset), (uint64_t)(file_start + cur_offset + (cur_end - cur_start)));
\t\t\treturn LOAD_NOSPACE;
\t\t}"""
    s=s.replace(needle,repl)
    p.write_text(s)
PY