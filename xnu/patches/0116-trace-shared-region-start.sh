#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/vm/vm_unix.c")
s=p.read_text()
if "SWEET shared_region start" in s: raise SystemExit(0)
old='''\t\t\tif (kr != KERN_SUCCESS) {
\t\t\t\tSHARED_REGION_TRACE_ERROR(('''
new='''\t\t\tif (kr != KERN_SUCCESS) {
\t\t\t\tprintf("SWEET shared_region start kr=0x%x region=0x%llx check=0x%llx\\n",
\t\t\t\t    kr, (uint64_t)(uintptr_t)shared_region,
\t\t\t\t    (uint64_t)uap->start_address);
\t\t\t\tSHARED_REGION_TRACE_ERROR(('''
if old not in s: raise SystemExit("anchor missing")
p.write_text(s.replace(old,new,1))
PY