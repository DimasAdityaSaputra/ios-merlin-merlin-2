#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/kern/kern_sig.c")
if not p.exists(): p=Path("xnu/bsd/kern/kern_sig.c")
s=p.read_text()
if "SWEET exit reason" not in s:
 a="#include <kern/thread.h>\n"
 if a not in s: raise SystemExit("include anchor missing")
 s=s.replace(a,a+"#include <mach/arm/thread_status.h>\n\nextern struct arm_saved_state *get_user_regs(thread_t);\n",1)
 a="\tif (reason->osr_namespace == OS_REASON_SIGNAL &&"
 if a not in s: raise SystemExit("reason anchor missing")
 code='''    if (get_bsdtask_info(targ_task) == initproc) {
        arm_saved_state_t *ss = get_user_regs((thread_t)th);
        if (ss != NULL) printf("SWEET exit reason ns=%d code=0x%llx pc=%p far=%p lr=%p esr=0x%llx\\n", exit_reason->osr_namespace, (unsigned long long)exit_reason->osr_code, (void *)get_saved_state_pc(ss), (void *)get_saved_state_far(ss), (void *)get_saved_state_lr(ss), (unsigned long long)get_saved_state_esr(ss));
    }
'''
 # insert before set_thread_extra_flags call, after reason null check
 a2="\tset_thread_extra_flags(targ_task, targ_uth, exit_reason);"
 if a2 not in s: raise SystemExit("extra flags anchor missing")
 s=s.replace(a2,code+a2,1)
 p.write_text(s)
PY