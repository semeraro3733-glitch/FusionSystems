# check_copy.py (14 December 2026): the copy of FS_BorelCompatibleCandidates in
# validation/q425_trivial_borel/wquot2.g against the package function (lib/candidates.gi of FusionSystems 1.2.11):
# prints the sha256 prefix of candidates.gi and a unified diff of the two function bodies (header line normalised).
# The only differences must be the lines marked "wquot2.g".
#   run (in order39): python3 -I validation/wquot/check_copy.py > validation/wquot/check_copy.out
import sys, difflib, hashlib, os
here = os.path.dirname(os.path.abspath(__file__))
pkgfile = os.path.join(here, '..', '..', '..', 'gap', 'pkg', 'FusionSystems', 'lib', 'candidates.gi')
copyfile = os.path.join(here, '..', 'q425_trivial_borel', 'wquot2.g')
pkg = open(pkgfile).read().split('\n')
print('candidates.gi sha256 prefix', hashlib.sha256(open(pkgfile, 'rb').read()).hexdigest()[:16])
i0 = next(i for i, l in enumerate(pkg) if l.startswith('InstallGlobalFunction( FS_BorelCompatibleCandidates, function( arg )'))
j = i0
while not pkg[j].startswith('end );'):
    j += 1
orig = pkg[i0:j + 1]
cp = open(copyfile).read().split('\n')
k0 = next(i for i, l in enumerate(cp) if l.startswith('FS39_WQ2_BorelCompatibleCandidates := function( arg )'))
k = k0
while not cp[k].startswith('end;'):
    k += 1
copy = cp[k0:k + 1]
print('package function: lines', i0 + 1, '-', j + 1, '(', len(orig), 'lines ); copy:', len(copy), 'lines')
d = list(difflib.unified_diff(['HEADER'] + orig[1:-1] + ['END'], ['HEADER'] + copy[1:-1] + ['END'], lineterm='', n=0))
print('\n'.join(d))
added = [l for l in d if l.startswith('+') and not l.startswith('+++')]
removed = [l for l in d if l.startswith('-') and not l.startswith('---')]
print('#C lines added', len(added), ', removed', len(removed), ', all added lines are the wquot2.g tests:',
      len(removed) == 0 and all('wquot2.g' in l or 'FS39_WQ2_Conj' in l for l in added))
