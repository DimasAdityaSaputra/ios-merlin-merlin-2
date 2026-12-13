#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("osfmk/arm64/sleh.c")
if not p.exists(): p=Path("xnu/osfmk/arm64/sleh.c")
s=p.read_text()
if "sweet_dump_original_fault" in s: raise SystemExit(0)
anchor='''static arm_saved_state64_t *original_faulting_state = NULL;
'''
repl=anchor+'''void
sweet_dump_original_fault(void)
{
	arm_saved_state64_t *s = original_faulting_state;
	if (s != NULL) {
		printf("SWEET original fault pc=%p far=%p sp=%p esr=0x%x cpsr=0x%x\\n",
		    (void *)s->pc, (void *)s->far, (void *)s->sp,
		    s->esr, s->cpsr);
	}
}
'''
if anchor not in s: raise SystemExit("state anchor missing")
p.write_text(s.replace(anchor,repl,1))

p=Path("osfmk/kern/debug.c")
if not p.exists(): p=Path("xnu/osfmk/kern/debug.c")
s=p.read_text()
anchor='extern void PE_panic_hook(const char*);'
if anchor not in s: raise SystemExit("panic hook anchor missing")
s=s.replace(anchor,anchor+'\n#if defined(SWEET)\nextern void sweet_dump_original_fault(void);\n#endif',1)
anchor='\tPE_panic_hook(message);'
if anchor not in s: raise SystemExit("panic call anchor missing")
s=s.replace(anchor,anchor+'\n#if defined(SWEET)\n\tsweet_dump_original_fault();\n#endif',1)
p.write_text(s)
PY