#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("osfmk/arm/model_dep.c")
if not p.exists(): p=Path("xnu/osfmk/arm/model_dep.c")
s=p.read_text()
marker="/* Align the stackshot buffer"
pos=s.index(marker)
start=s.rfind("\t} else {", 0, pos)
if start < 0: raise SystemExit("stackshot branch missing")
end_marker="\n\t}\n\n\tassert(panic_info->eph_other_log_offset != 0);"
end=s.index(end_marker, pos)+len("\n\t}")
branch=s[start:end]
s=s[:start]+"\t}\n#if defined(SWEET)\n\telse {\n\t\tpaniclog_append_noflush(\"SWEET stackshot skipped\\n\");\n\t}\n#else\n"+branch+"\n#endif"+s[end:]
p.write_text(s)
PY