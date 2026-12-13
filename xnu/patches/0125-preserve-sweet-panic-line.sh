#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path('osfmk/arm/model_dep.c')
if not p.exists(): p=Path('xnu/osfmk/arm/model_dep.c')
s=p.read_text()
start=s.find('\t} else {\n\t\t/* Align the stackshot buffer')
if start < 0: raise SystemExit('stackshot branch missing')
body_start=s.find('{', start)
depth=0; end=None
for i in range(body_start, len(s)):
    if s[i]=='{': depth+=1
    elif s[i]=='}':
        depth-=1
        if depth==0:
            end=i+1; break
if end is None: raise SystemExit('stackshot branch unterminated')
branch=s[start:end]
replacement='''\t}
#if defined(SWEET)
\telse {
\t\tpaniclog_append_noflush("SWEET stackshot skipped\\n");
\t}
#else
'''+branch+'''\n#endif'''
s=s[:start]+replacement+s[end:]
p.write_text(s)
PY