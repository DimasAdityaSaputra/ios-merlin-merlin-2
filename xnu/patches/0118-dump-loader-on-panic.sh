#!/bin/sh
set -eu
python3 - <<'PY'
from pathlib import Path
p=Path("bsd/kern/mach_loader.c")
s=p.read_text()
if "sweet_loader_dump" in s: raise SystemExit(0)
anchor="static load_return_t\nload_segment("
state='''static uint64_t sweet_last_text_start;
static uint64_t sweet_last_text_end;
static int sweet_last_text_pid;
static char sweet_last_text_path[MAXPATHLEN];

void
sweet_loader_dump(void)
{
	if (sweet_last_text_start != 0) {
		printf("SWEET loader panic image pid=%d start=0x%llx end=0x%llx path=%s\\n",
		    sweet_last_text_pid, sweet_last_text_start, sweet_last_text_end,
		    sweet_last_text_path);
	}
}

'''
if anchor not in s: raise SystemExit("load anchor missing")
s=s.replace(anchor,state+anchor,1)
needle='''\tif (current_proc() && proc_getpid(current_proc()) == 1) {
\t\tprintf("SWEET load_segment image vmaddr=0x%llx vmsize=0x%llx fileoff=0x%llx filesize=0x%llx slide=0x%llx mapped=0x%llx\\n",
\t\t    (uint64_t)scp->vmaddr, (uint64_t)scp->vmsize,
\t\t    (uint64_t)scp->fileoff, (uint64_t)scp->filesize,
\t\t    (uint64_t)slide, (uint64_t)vm_offset);
\t}
'''
repl='''\tif (current_proc() && proc_getpid(current_proc()) == 1 &&
\t    strncmp(scp->segname, "__TEXT", sizeof(scp->segname)) == 0) {
\t\tsweet_last_text_start = (uint64_t)vm_offset;
\t\tsweet_last_text_end = (uint64_t)vm_offset + (uint64_t)scp->vmsize;
\t\tsweet_last_text_pid = 1;
\t\tint pathlen = sizeof(sweet_last_text_path);
\t\tif (vn_getpath(vp, sweet_last_text_path, &pathlen) != 0)
\t\t\tsweet_last_text_path[0] = '\\0';
\t\tprintf("SWEET load_segment image start=0x%llx end=0x%llx path=%s\\n",
\t\t    sweet_last_text_start, sweet_last_text_end, sweet_last_text_path);
\t}
'''
if needle not in s: raise SystemExit("trace block missing")
p.write_text(s.replace(needle,repl,1))

p=Path("osfmk/kern/debug.c")
s=p.read_text()
anchor='extern void PE_panic_hook(const char*);'
if anchor not in s: raise SystemExit("panic anchor missing")
s=s.replace(anchor,anchor+'\nextern void sweet_loader_dump(void);',1)
anchor='\tPE_panic_hook(message);'
s=s.replace(anchor,anchor+'\n\t#if defined(SWEET)\n\tsweet_loader_dump();\n#endif',1)
p.write_text(s)
PY