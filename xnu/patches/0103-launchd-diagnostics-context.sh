#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p = Path("bsd/uxkern/ux_exception.c")
if not p.exists(): p = Path("xnu/bsd/uxkern/ux_exception.c")
s = p.read_text()
if "SWEET initproc signal ux=" not in s:
    inc = "#include <mach/arm/thread_status.h>\n\nextern struct arm_saved_state *get_user_regs(thread_t);\n"
    anchor = "#include <sys/ux_exception.h>\n"
    if anchor not in s: raise SystemExit("ux include anchor missing")
    s = s.replace(anchor, anchor + inc, 1)
    anchor = "\t\tut->uu_exception = exception;"
    if anchor not in s: raise SystemExit("ux body anchor missing")
    code = """        if (p == initproc && ux_signal == SIGSEGV) {
                arm_saved_state_t *ss = get_user_regs(thread);
                if (ss != NULL) printf(\"SWEET launchd SIGSEGV ux pc=%p far=%p lr=%p esr=0x%llx\\n\", (void *)get_saved_state_pc(ss), (void *)get_saved_state_far(ss), (void *)get_saved_state_lr(ss), (unsigned long long)get_saved_state_esr(ss));
        }
        if (p == initproc) {
                arm_saved_state_t *ss = get_user_regs(thread);
                if (ss != NULL) printf(\"SWEET initproc signal ux=%d exception=%d code=%llu subcode=%llu pc=%p far=%p lr=%p esr=0x%llx\\n\", ux_signal, exception, (unsigned long long)code, (unsigned long long)subcode, (void *)get_saved_state_pc(ss), (void *)get_saved_state_far(ss), (void *)get_saved_state_lr(ss), (unsigned long long)get_saved_state_esr(ss));
        }
"""
    p.write_text(s.replace(anchor, code + anchor, 1))
PY