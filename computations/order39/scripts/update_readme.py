#!/usr/bin/env python3
"""Put the two tables of scope_table.py into README.md, between the markers
<!-- scope:begin --> ... <!-- scope:end --> and <!-- families:begin --> ... <!-- families:end -->.

usage: update_readme.py [DIR]      (after assemble.py)
"""
import os, re, subprocess, sys

def main():
    d = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
    out = subprocess.run([sys.executable, os.path.join(d, 'scripts', 'scope_table.py'), d], capture_output=True, text=True, check=True).stdout
    scope, families = out.strip('\n').split('\n\n')
    p = os.path.join(d, 'README.md')
    s = open(p).read()
    for name, table in (('scope', scope), ('families', families)):
        a = '<!-- %s:begin -->' % name; b = '<!-- %s:end -->' % name
        i = s.index(a) + len(a); j = s.index(b)
        s = s[:i] + '\n' + table + '\n' + s[j:]
    open(p, 'w').write(s)

main()
