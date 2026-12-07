#!/usr/bin/env python3
"""Build writeup/order39_working.tex: order38/addendum_v2/order39.tex with the drafts of this directory merged in.

The drafts stay the sources; rerun this script after changing them.  At the end of the campaign the working copy
(with the final numbers, and no \\red left except where intended) replaces order38/addendum_v2/order39.tex.

    python3 writeup/build_working.py            (from order39/)
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.normpath(os.path.join(HERE, '..', '..', 'order38', 'addendum_v2', 'order39.tex'))
OUT = os.path.join(HERE, 'order39_working.tex')


def draft(name):
    """The draft without its comment lines (the DRAFT headers and the notes at the end)."""
    lines = open(os.path.join(HERE, name)).read().split('\n')
    keep = [l for l in lines if not l.lstrip().startswith('%')]
    return '\n'.join(keep).strip('\n') + '\n'


def replace_once(s, old, new, what):
    n = s.count(old)
    if n != 1:
        sys.exit('build_working.py: %s: found %d times' % (what, n))
    return s.replace(old, new)


s = open(SRC).read()

# 1. Header comment.
start = s.index('\\section{Groups of order $3^9$}')
header = ('%' * 77 + '\n'
          '%%  The groups of order 3^9.  WORKING COPY built by order39/writeup/build_working.py from\n'
          '%%  order38/addendum_v2/order39.tex and the drafts in order39/writeup/.  Numbers marked \\red\n'
          '%%  are filled in at the end of the computation (r4c4 is still running).\n'
          + '%' * 77 + '\n\n')
s = header + s[start:]

# 2. The scope paragraph: the figures of 3-class 2 and the final statement.
s = replace_once(s, 'which reduces them to a list of $2\\,006$ groups and $\\mathrm{UT}_3(27)$',
                 'which reduces them to a list of $2\\,247$ groups and $\\mathrm{UT}_3(27)$', 'scope: 2006')
s = replace_once(
    s, '\\red{[Final statement of what is covered; the descendants of $2187\\#9302$; CPU time.]}',
    'So Theorem~\\ref{Thmp^9} covers all groups of order $3^9$ except the $1\\,022\\,837\\,842$ groups of $3$-class $3$ '
    'and rank $3$, $4$ and $5$ (Section~\\ref{3^9.notcovered}). The computation took about \\red{??} years of CPU time, '
    'most of it in Stage 1a of the two families of $3$-class $4$ and rank $3$ and $4$.',
    'scope: final statement')

# 3. The closures through a flag: the third item is replaced by the two items of flag_draft.tex.
i = s.index('\\textit{The closures through a flag.}')
j = s.index('\\end{itemize}', i)
k = s.index('\\item Suppose that $t$ acts non-trivially on a single layer', i)
if not i < k < j:
    sys.exit('build_working.py: flag paragraph not as expected')
s = s[:k] + draft('flag_draft.tex') + s[j:]

# 3a. The tests before the Stage 2 setup and before Stage 1b (filters39_draft.tex, 7 December 2026), after the
#     paragraph on Out_S(E) = 3^2, at the end of Section s:3^9method.
s = replace_once(s, '\\subsection{Groups of $3$-class $2$}\\label{s:3^9pc2}',
                 draft('filters39_draft.tex') + '\n\\subsection{Groups of $3$-class $2$}\\label{s:3^9pc2}',
                 'filters: before 3-class 2')

# 4. The figures of 3-class 2 after Theorem t:pc2.
s = replace_once(
    s, '$2\\,006$ groups remain (not necessarily pairwise non-isomorphic; $86$ of them are not needed by '
       'Lemma~\\ref{l:pc2splitting}), among them $\\mathrm{UT}_3(3)\\times\\mathrm{UT}_3(9)$ and $\\mathrm{UT}_3(3)^3$; '
       '$629$ of them survive Stage 1b, and Stage 2 finds \\red{??} systems on them. For one of them,',
    '$2\\,247$ groups remain (not necessarily pairwise non-isomorphic; $86$ of them are not needed by '
    'Lemma~\\ref{l:pc2splitting}, and three are isomorphic to $\\mathrm{UT}_3(3)\\times\\mathrm{UT}_3(9)$ or '
    '$\\mathrm{UT}_3(3)^3$, whose systems are determined in Section~\\ref{3^9.pc2}). Of the other $2\\,158$, $731$ '
    'survive Stage 1b, and Stage 2 finds no system on $730$ of them. For the last one,',
    'pc2 figures')

# 5. The Results subsection.
i = s.index('\\subsection{Results}\\label{s:3^9results}')
results = '\n'.join([draft('results39_draft.tex'), draft('r2c8_draft.tex'), draft('r3c5_draft.tex'),
                     draft('r3c4_draft.tex'), draft('products39_draft.tex'), draft('pc2_known_draft.tex'),
                     draft('r3c3_draft.tex'), draft('scope39_draft.tex')])
s = s[:i] + results

open(OUT, 'w').write(s)
print('wrote', OUT, len(s), 'bytes;', s.count('\\red{'), 'occurrences of \\red')
