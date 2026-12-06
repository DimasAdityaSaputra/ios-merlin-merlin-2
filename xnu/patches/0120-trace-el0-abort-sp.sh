#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("osfmk/arm64/sleh.c")
if not p.exists(): p=Path("xnu/osfmk/arm64/sleh.c")
s=p.read_text()
if "SWEET EL0 abort context" in s:
    raise SystemExit(0)
needle='''\tif (is_user && class == ESR_EC_DABORT_EL0) {
\t\tthread_reset_pcs_will_fault(thread);
\t}
'''
repl='''\tif (is_user && class == ESR_EC_DABORT_EL0) {
\t\tprintf("SWEET EL0 abort context pc=%p far=%p sp=%p esr=0x%x\\n",
\t\t    (void *)get_saved_state_pc(state), (void *)far,
\t\t    (void *)get_saved_state_sp(state), esr);
\t\tthread_reset_pcs_will_fault(thread);
\t}
'''
if needle not in s:
    raise SystemExit("synchronous abort anchor missing")
p.write_text(s.replace(needle,repl,1))
PY