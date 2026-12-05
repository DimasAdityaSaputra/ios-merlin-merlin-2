#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/kern/kern_sig.c")
if not p.exists(): p=Path("xnu/bsd/kern/kern_sig.c")
s=p.read_text()
if "SWEET launchd SIGSEGV signal" not in s:
    anchor="#include <kern/thread.h>\n"
    if anchor not in s: raise SystemExit("sig include anchor missing")
    s=s.replace(anchor,anchor+"#include <mach/arm/thread_status.h>\n\nextern struct arm_saved_state *get_user_regs(thread_t);\n",1)
    anchor="\t\t\tset_thread_exit_reason(sig_actthread, signal_reason, TRUE);"
    if anchor not in s: raise SystemExit("signal exit anchor missing")
    code='''            if (p == initproc && signum == SIGSEGV) {
                arm_saved_state_t *ss = get_user_regs(sig_actthread);
                if (ss != NULL) printf("SWEET launchd SIGSEGV signal pc=%p far=%p lr=%p esr=0x%llx\\n", (void *)get_saved_state_pc(ss), (void *)get_saved_state_far(ss), (void *)get_saved_state_lr(ss), (unsigned long long)get_saved_state_esr(ss));
            }
'''
    s=s.replace(anchor,code+anchor,1)
    p.write_text(s)
PY