#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
# Export early text sink after patch 0010 has created these files.
p=Path("osfmk/arm64/sweet_early.c")
if not p.exists(): p=Path("xnu/osfmk/arm64/sweet_early.c")
s=p.read_text()
s=s.replace("static void\nsweet_early_string", "void\nsweet_early_string", 1)
p.write_text(s)
p=Path("osfmk/arm64/sweet_early.h")
if not p.exists(): p=Path("xnu/osfmk/arm64/sweet_early.h")
s=p.read_text()
if "sweet_early_string" not in s:
    s=s.replace("void sweet_early_panic", "void sweet_early_string(const char *s);\nvoid sweet_early_panic", 1)
p.write_text(s)
p=Path("bsd/kern/mach_loader.c")
if not p.exists(): p=Path("xnu/bsd/kern/mach_loader.c")
s=p.read_text()
if "sweet_early_string(\"SWEET loader panic image" not in s:
    s=s.replace("#include <", "#include <arm64/sweet_early.h>\n#include <", 1)
    old='''\t\tprintf("SWEET loader panic image pid=%d start=0x%llx end=0x%llx path=%s\\n",
\t\t    sweet_last_text_pid, sweet_last_text_start, sweet_last_text_end,
\t\t    sweet_last_text_path);'''
    new='''\t\tprintf("SWEET loader panic image pid=%d start=0x%llx end=0x%llx path=%s\\n",
\t\t    sweet_last_text_pid, sweet_last_text_start, sweet_last_text_end,
\t\t    sweet_last_text_path);
\t\tsweet_early_string("SWEET loader panic image\\n");'''
    if old not in s: raise SystemExit("dump anchor missing")
    s=s.replace(old,new,1)
p.write_text(s)
PY