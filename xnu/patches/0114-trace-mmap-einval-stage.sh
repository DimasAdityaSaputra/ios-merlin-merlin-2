#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p = Path("bsd/kern/kern_mman.c")
if not p.exists(): p = Path("xnu/bsd/kern/kern_mman.c")
s = p.read_text()
if "SWEET mmap EINVAL stage" in s:
    raise SystemExit(0)
needle = "\tif (flags & MAP_FIXED) {\n\t\t/*\n\t\t * The specified address must have the same remainder"
if needle not in s:
    raise SystemExit("fixed mmap anchor missing")
repl = '''\tif (flags & MAP_FIXED) {
\t\tif (proc_getpid(p) == 1 && (user_size <= 0x4000 || (user_addr & vm_map_page_mask(user_map)))) {
\t\t\tprintf("SWEET mmap EINVAL stage=fixed-before addr=0x%llx len=0x%llx flags=0x%x pos=0x%llx pageoff=0x%llx mask=0x%llx\\n",
\t\t\t    (uint64_t)user_addr, (uint64_t)user_size, flags, (uint64_t)file_pos,
\t\t\t    (uint64_t)pageoff, (uint64_t)vm_map_page_mask(user_map));
\t\t}
\t\t/*
\t\t * The specified address must have the same remainder'''
s = s.replace(needle, repl, 1)
p.write_text(s)
PY