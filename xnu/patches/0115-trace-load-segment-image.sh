#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/kern/mach_loader.c")
s=p.read_text()
if "SWEET load_segment image" in s: raise SystemExit(0)
needle='\tvm_size = (size_t)scp->vmsize;\n'
repl='''\tif (current_proc() && proc_getpid(current_proc()) == 1) {
		printf("SWEET load_segment image vmaddr=0x%llx vmsize=0x%llx fileoff=0x%llx filesize=0x%llx slide=0x%llx mapped=0x%llx\\n",
		    (uint64_t)scp->vmaddr, (uint64_t)scp->vmsize,
		    (uint64_t)scp->fileoff, (uint64_t)scp->filesize,
		    (uint64_t)slide, (uint64_t)vm_offset);
	}

	vm_size = (size_t)scp->vmsize;
'''
if needle not in s: raise SystemExit("anchor missing")
p.write_text(s.replace(needle,repl,1))
PY