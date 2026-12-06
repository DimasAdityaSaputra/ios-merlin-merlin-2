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
\t\t\t\tprintf("SWEET shared_region start kr=0x%x base=0x%llx first=0x%llx ref=%u map_progress=%u check=0x%llx\\n",
\t\t\t\t    kr, (uint64_t)shared_region->sr_base_address,
\t\t\t\t    (uint64_t)shared_region->sr_first_mapping,
\t\t\t\t    shared_region->sr_ref_count, shared_region->sr_mapping_in_progress,
\t\t\t\t    (uint64_t)uap->start_address);
\t\t\t\tSHARED_REGION_TRACE_ERROR(('''
if old not in s: raise SystemExit("anchor missing")
p.write_text(s.replace(old,new,1))
PY