#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
# Export early text sink after patch 0010 has created these files.
def find_source(name):
    candidates=[Path("osfmk/arm64")/name, Path("xnu/osfmk/arm64")/name]
    candidates += list(Path(".").rglob(name))
    candidates=[x for x in candidates if x.is_file()]
    if len(candidates) != 1:
        raise SystemExit(f"expected one {name}, found: {candidates}")
    return candidates[0]
p=find_source("sweet_early.c")
s=p.read_text()
s=s.replace("static void\nsweet_early_string", "void\nsweet_early_string", 1)
p.write_text(s)
p=find_source("sweet_early.h")
s=p.read_text()
if "sweet_early_string" not in s:
    s=s.replace("void sweet_early_panic", "void sweet_early_string(const char *s);\nvoid sweet_early_panic", 1)
p.write_text(s)
p=find_source("mach_loader.c")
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