#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path('osfmk/arm/model_dep.c')
if not p.exists(): p=Path('xnu/osfmk/arm/model_dep.c')
s=p.read_text()
old='''\t} else if (stackshot_active()) {
'''
new='''\t} else if (stackshot_active()) {
'''
# Put SWEET guard before stackshot allocation branch, preserving nested-stackshot handling.
needle='''\t} else {
\t\t/* Align the stackshot buffer to an 8-byte address (especially important for armv7k devices) */
'''
repl='''\t}
#if defined(SWEET)
\telse {
\t\tpaniclog_append_noflush("SWEET stackshot skipped\\n");
\t}
#else
\telse {
\t\t/* Align the stackshot buffer to an 8-byte address (especially important for armv7k devices) */
'''
if needle not in s: raise SystemExit('stackshot branch missing')
s=s.replace(needle,repl,1)
# Close conditional after stackshot branch's existing closing before following code.
marker='''\t\t}
\t}
\tpanic_info->eph_panic_log_len'''
if marker not in s: raise SystemExit('stackshot close missing')
s=s.replace(marker,'''\t\t}
\t}
#endif
\tpanic_info->eph_panic_log_len''',1)
p.write_text(s)
PY