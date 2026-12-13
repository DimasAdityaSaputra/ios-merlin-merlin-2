#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("osfmk/arm64/sleh.c")
if not p.exists(): p=Path("xnu/osfmk/arm64/sleh.c")
s=p.read_text()
old='''\tprintf("SWEET panic state pc=%p far=%p sp=%p lr=%p esr=0x%x cpsr=0x%x\\n",
\t    (void *)state->pc, (void *)state->far, (void *)state->sp,
\t    (void *)state->lr, state->esr, state->cpsr);

\tpanic_plain("%s at pc 0x%016llx, lr 0x%016llx (saved state: %p%s)\\n"'''
new='''#if defined(SWEET)
\tpanic_plain("SWEET panic state pc=0x%016llx far=0x%016llx sp=0x%016llx lr=0x%016llx esr=0x%08x cpsr=0x%08x\\n",
\t    state->pc, state->far, state->sp, state->lr, state->esr, state->cpsr);
#else
\tpanic_plain("%s at pc 0x%016llx, lr 0x%016llx (saved state: %p%s)\\n"'''
if old not in s: raise SystemExit("direct dump anchor missing")
s=s.replace(old,new,1)
# Close non-SWEET branch after existing argument list.
needle='''\t    state->pc, state->cpsr, state->esr, state->far);
}'''
repl='''\t    state->pc, state->cpsr, state->esr, state->far);
#endif
}'''
if needle not in s: raise SystemExit("panic close anchor missing")
s=s.replace(needle,repl,1)
p.write_text(s)
PY