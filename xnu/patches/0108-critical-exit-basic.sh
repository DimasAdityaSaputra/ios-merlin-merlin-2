#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/kern/kern_exit.c")
if not p.exists(): p=Path("xnu/bsd/kern/kern_exit.c")
s=p.read_text()
if "SWEET critical exit basic" not in s:
 a="\tconst char *prefix_str;"
 if a not in s: raise SystemExit("critical exit anchor missing")
 code='''    printf("SWEET critical exit basic pid=%d ns=%d code=0x%llx\\n", proc_getpid(p), p->p_exit_reason->osr_namespace, (unsigned long long)p->p_exit_reason->osr_code);
    {
        arm_saved_state_t *ss = get_user_regs(current_thread());
        if (ss != NULL) printf("SWEET critical exit regs pc=%p far=%p lr=%p esr=0x%llx\\n", (void *)get_saved_state_pc(ss), (void *)get_saved_state_far(ss), (void *)get_saved_state_lr(ss), (unsigned long long)get_saved_state_esr(ss));
    }

'''
 s=s.replace(a,code+a,1)
 inc="#include <mach/arm/thread_status.h>\n\nextern struct arm_saved_state *get_user_regs(thread_t);\n"
 anchor="#include <kern/thread.h>\n"
 if anchor in s and "get_user_regs(thread_t)" not in s: s=s.replace(anchor,anchor+inc,1)
 p.write_text(s)
PY