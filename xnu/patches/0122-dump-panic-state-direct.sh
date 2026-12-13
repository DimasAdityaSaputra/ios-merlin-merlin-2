#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("osfmk/arm64/sleh.c")
if not p.exists(): p=Path("xnu/osfmk/arm64/sleh.c")
s=p.read_text()
needle='''\tpanic_plain("%s at pc 0x%016llx, lr 0x%016llx (saved state: %p%s)\\n"'''
insert='''\tprintf("SWEET panic state pc=%p far=%p sp=%p lr=%p esr=0x%x cpsr=0x%x\\n",
	    (void *)state->pc, (void *)state->far, (void *)state->sp,
	    (void *)state->lr, state->esr, state->cpsr);

'''
if "SWEET panic state pc=" in s: raise SystemExit(0)
if needle not in s: raise SystemExit("panic_plain anchor missing")
p.write_text(s.replace(needle,insert+needle,1))
PY