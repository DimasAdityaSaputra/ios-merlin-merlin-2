#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p = Path("bsd/kern/kern_mman.c")
if not p.exists(): p = Path("xnu/bsd/kern/kern_mman.c")
s = p.read_text()
needle = "\treturn error;\n}\n\nint\nmsync("
if "SWEET mmap pid1" not in s:
    if needle not in s: raise SystemExit("mmap return anchor missing")
    repl = '''\tif (proc_getpid(p) == 1 && (uap->len <= 0x4000 || error != 0)) {
\t\tprintf("SWEET mmap pid1 addr=0x%llx len=0x%llx flags=0x%x pos=0x%llx result=0x%x error=%d\\n",
\t\t    (uint64_t)uap->addr, (uint64_t)uap->len, uap->flags,
\t\t    (uint64_t)uap->pos, result, error);
\t}
\treturn error;
}

int
msync('''
    s=s.replace(needle,repl,1)
    p.write_text(s)
PY