#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/uxkern/ux_exception.c")
s=p.read_text()
if "SWEET initproc ux_exception" in s: raise SystemExit(0)
anchor='''\tint ux_signal = ux_exception(exception, code, subcode);'''
if anchor not in s: raise SystemExit("anchor missing")
code='''\tif (p == initproc) {
\t\tarm_saved_state_t *ss = get_user_regs(thread);
\t\tif (ss != NULL) printf("SWEET initproc ux_exception signal=%d exception=%d code=%llu subcode=%llu pc=%p far=%p sp=%p lr=%p esr=0x%llx\\n", ux_signal, exception, (unsigned long long)code, (unsigned long long)subcode, (void *)get_saved_state_pc(ss), (void *)get_saved_state_far(ss), (void *)get_saved_state_sp(ss), (void *)get_saved_state_lr(ss), (unsigned long long)get_saved_state_esr(ss));
\t}
'''
inc='#include <mach/arm/thread_status.h>\n\nextern struct arm_saved_state *get_user_regs(thread_t);\n'
include='#include <sys/ux_exception.h>\n'
if include not in s: raise SystemExit("include anchor missing")
s=s.replace(include, include+inc, 1)
s=s.replace(anchor, anchor+"\n"+code, 1)
p.write_text(s)
PY