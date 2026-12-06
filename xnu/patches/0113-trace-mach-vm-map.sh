#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p = Path("osfmk/ipc/mach_kernelrpc.c")
if not p.exists(): p = Path("xnu/osfmk/ipc/mach_kernelrpc.c")
s = p.read_text()
needle = """\trv = mach_vm_map_external(task->map, &addr, args->size,
\t    args->mask, args->flags, IPC_PORT_NULL, 0, FALSE,
\t    args->cur_protection, VM_PROT_ALL, VM_INHERIT_DEFAULT);"""
if "SWEET vm_map trap" not in s:
    if needle not in s: raise SystemExit("mach vm map trap anchor missing")
    repl = needle + """
\tif (current_proc() && proc_getpid(current_proc()) == 1 && (args->size <= 0x4000 || rv != KERN_SUCCESS)) {
\t\tprintf("SWEET vm_map trap pid=1 addr=0x%llx size=0x%llx mask=0x%llx flags=0x%x prot=0x%x rv=0x%x\\n",
\t\t    (uint64_t)addr, (uint64_t)args->size, (uint64_t)args->mask, args->flags,
\t\t    args->cur_protection, rv);
\t}"""
    s=s.replace(needle,repl,1)
    p.write_text(s)
PY