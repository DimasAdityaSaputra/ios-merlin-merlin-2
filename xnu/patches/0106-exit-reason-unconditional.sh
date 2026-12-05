#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/kern/kern_sig.c")
if not p.exists(): p=Path("xnu/bsd/kern/kern_sig.c")
s=p.read_text()
if "SWEET exit reason all" not in s:
 a="\tset_thread_extra_flags(targ_task, targ_uth, exit_reason);"
 if a not in s: raise SystemExit("extra flags anchor missing")
 code='''    {
        arm_saved_state_t *ss = get_user_regs((thread_t)th);
        if (ss != NULL) printf("SWEET exit reason all pid=%d ns=%d code=0x%llx pc=%p far=%p lr=%p esr=0x%llx\\n", proc_getpid((proc_t)get_bsdtask_info(targ_task)), exit_reason->osr_namespace, (unsigned long long)exit_reason->osr_code, (void *)get_saved_state_pc(ss), (void *)get_saved_state_far(ss), (void *)get_saved_state_lr(ss), (unsigned long long)get_saved_state_esr(ss));
    }
'''
 s=s.replace(a,code+a,1)
 p.write_text(s)
PY