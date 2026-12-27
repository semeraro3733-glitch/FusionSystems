#!/usr/bin/env python3
"""Build writeup/addendum_v2_working.tex (and .bib): order38/addendum_v2/addendum_v2.tex with the groups of order 3^9.

addendum_v2.tex is a short announcement since 23 November 2026: the theorems are in the introduction, the fusion
systems are described in words in one section per order, and one paragraph describes the computation.  This script
puts the 3^9 results into that form, from the drafts of this directory (which stay the sources):

  intro39_draft.tex      the pieces of the introduction (scope, summary sentence, table heading, Theorem Thmp^9,
                         the paragraph on the computation)
  results39_draft.tex    the rows of the table of Theorem Thmp^9
  r2c8_draft.tex, r3c5_draft.tex, r3c4_draft.tex, products39_draft.tex, pc2_known_draft.tex, scope39_draft.tex
                         the subsections of the new Section s:3^9
  bib39_draft.bib        the bibliography entries the 3^9 part adds

The long draft order38/addendum_v2/order39.tex (with the method) is not input, as order57.tex and order76.tex.
The working files replace addendum_v2.tex and addendum_v2.bib (interim version 13 December 2026, final version at the
end of the campaign).  The base is the version of addendum_v2.tex and addendum_v2.bib before the 3^9 amendment, kept
as addendum_v2_base.tex and addendum_v2_base.bib in this directory (commit 275f3dec), so that the script can be run
again after the replacement.

    python3 writeup/build_addendum.py           (from order39/)
    python3 writeup/build_addendum.py --final   (the version after the campaign: r4c3 and r5c3 treated, Subsection
                                                 3^9.r4c3r5c3 from r4c3r5c3_draft.tex in place of scope39_draft.tex)
"""
import os
import re
import sys

FINAL = '--final' in sys.argv[1:]
HERE = os.path.dirname(os.path.abspath(__file__))
ADD = os.path.normpath(os.path.join(HERE, '..', '..', 'order38', 'addendum_v2'))
OUT = os.path.join(HERE, 'addendum_v2_working.tex')
OUTBIB = os.path.join(HERE, 'addendum_v2_working.bib')


def die(msg):
    sys.exit('build_addendum.py: ' + msg)


def read(name):
    return open(os.path.join(HERE, name)).read()


def nocomments(text):
    keep = [l for l in text.split('\n') if not l.lstrip().startswith('%')]
    return '\n'.join(keep).strip('\n') + '\n'


def pieces(text):
    """The pieces of intro39_draft.tex, separated by lines '%%% PIECE <name>' (full-line comments dropped)."""
    res, name, buf = {}, None, []
    for line in text.split('\n'):
        m = re.match(r'%%% PIECE (\S+)', line)
        if m:
            if name:
                res[name] = '\n'.join(buf).strip('\n')
            name, buf = m.group(1), []
        elif name and (not line.lstrip().startswith('%') or line.startswith('%%% ROWS')):
            buf.append(line)
    if name:
        res[name] = '\n'.join(buf).strip('\n')
    return res


def replace_once(s, old, new, what):
    n = s.count(old)
    if n != 1:
        die('%s: anchor found %d times' % (what, n))
    return s.replace(old, new)


def table_rows():
    """The rows of the table in results39_draft.tex (between the heading row and the closing \\hline)."""
    lines = read('results39_draft.tex').split('\n')
    i = next(k for k, l in enumerate(lines) if l.startswith('group &'))
    j = next(k for k in range(i + 1, len(lines)) if lines[k].strip() == '\\hline')
    rows = [l for l in lines[i + 1:j] if l.strip() and not l.lstrip().startswith('%')]
    if len(rows) < 18:
        die('only %d table rows' % len(rows))
    return '\n'.join(rows)


def subsection(name):
    """A per-group draft as a subsection of Section s:3^9."""
    t = nocomments(read(name))
    return t.replace('\\subsubsection{', '\\subsection{')


s = read('addendum_v2_base.tex')
p = pieces(read('intro39_draft.tex'))
if FINAL:
    for k in [k for k in p if k.endswith('_final')]:
        p[k[:-len('_final')]] = p[k]

# The abstract.
s = replace_once(s, 'In this addendum we extend these lists to the groups of order $3^8$, $5^7$ and $7^6$, and we determine '
                    'which of the fusion systems are realized by finite groups.', p['abstractscope'], 'abstract scope')
s = replace_once(s, 'of which $101$ are realizable and $204$ are exotic; ',
                 'of which $101$ are realizable and $204$ are exotic; ' + p['abstractcount'] + ' ', 'abstract count')

# Macros the 3^9 text needs.
if '\\newcommand{\\PGU}' not in s:
    s = replace_once(s, '\\newcommand{\\PGL}{\\operatorname{PGL}}',
                     '\\newcommand{\\PGL}{\\operatorname{PGL}}\n\\newcommand{\\PGU}{\\operatorname{PGU}}', 'macro PGU')

# The introduction.
s = replace_once(s, 'Using a GAP implementation written by Claude (Anthropic), this addendum treats the groups of order '
                    '$3^8$, $5^7$ and $7^6$.', p['scope'], 'scope sentence')
s = replace_once(s, 'The results are summarized in Theorems~\\ref{Thmp^8}, \\ref{Thmp^7} and~\\ref{Thmp^6} below and '
                    'described in Sections~\\ref{s:3^8}, \\ref{s:5^7} and~\\ref{s:7^6}.', p['summary'], 'summary sentence')
i = s.index('\\item \\textit{group $\\#$}:')
j = s.index('\n', i)
s = s[:i] + p['groupnumber'] + s[j:]
theorem = p['theorem'].replace('%%% ROWS', table_rows())
i = s.index('\\label{Thmp^8}')
j = s.index('\\end{Thm}', i) + len('\\end{Thm}')
s = s[:j] + '\n\n' + theorem + s[j:]
anchor = '\\subsection*{Acknowledgement}'
s = replace_once(s, anchor, p['computation'] + '\n\n' + anchor, 'computation paragraph')

# The section on the groups of order 3^9, before the one on 5^7.
src39 = open(os.path.join(HERE, 'order39_source.tex')).read()   # see build_working.py
i = src39.index('\\begin{table}[H]', src39.index('\\section{Groups of order $3^9$}'))
j = src39.index('\\end{table}', i) + len('\\end{table}')
scope_table = src39[i:j]
if FINAL:
    intro39 = ('Table~\\ref{t:3^9scope} gives the numbers of groups of order $3^9$ by the number $d(S)$ of generators '
               '(the ``rank\'\' of the families, not the sectional rank of the tables) and the $3$-class. The families in '
               'bold face were treated by the computation, those of $3$-class $3$ after reductions, described in the '
               'introduction for rank $3$ and in Section~\\ref{3^9.r4c3r5c3} for ranks $4$ and $5$; the groups of '
               '$3$-class $2$ were reduced to $2\\,247$ groups by the argument described in the introduction. '
               'Theorem~\\ref{Thmp^9} lists the groups with fusion systems.')
else:
    intro39 = ('Table~\\ref{t:3^9scope} gives the numbers of groups of order $3^9$ by the number $d(S)$ of generators '
               '(the ``rank\'\' of the families, not the sectional rank of the tables) and the $3$-class. The families in '
               'bold face were treated by the computation, the groups of $3$-class $2$ and the family of $3$-class $3$ and '
               'rank $3$ after the reductions described in the introduction; Theorem~\\ref{Thmp^9} lists the groups with '
               'fusion systems. The other two families, of $3$-class $3$ and rank $4$ and $5$, are discussed at the end of '
               'this section.')
scope_table = (scope_table.replace('bold: treated by the computation; $3$-class $2$: Section~\\ref{s:3^9pc2}',
                                   'bold: treated by the computation')
                          .replace('& $88\\,957\\,516$ &', '& $\\mathbf{88\\,957\\,516}$ &')
                          .replace('\\renewcommand{\\arraystretch}{1.2}',
                                   '\\small\\setlength{\\tabcolsep}{3pt}\\renewcommand{\\arraystretch}{1.2}'))
if FINAL:
    for n in ('248\\,989\\,396', '684\\,890\\,930'):
        scope_table = replace_once(scope_table, '& $%s$ &' % n, '& $\\mathbf{%s}$ &' % n, 'scope table, ' + n)
section = ['\\section{Groups of order $3^9$}\\label{s:3^9}',
           intro39,
           scope_table,
           'Table~\\ref{t:3^9groups} gives the parents of the groups of Theorem~\\ref{Thmp^9} and some of their '
           'invariants.',
           nocomments(read('parents39_draft.tex')),
           subsection('r2c8_draft.tex'), subsection('r3c5_draft.tex'), subsection('r3c4_draft.tex'),
           subsection('products39_draft.tex'), subsection('pc2_known_draft.tex'),
           subsection('r4c3r5c3_draft.tex' if FINAL else 'scope39_draft.tex')]
if '\\mathbf{88\\,957\\,516}' not in section[2]:
    die('scope table: r3c3 not set in bold')
anchor = '\\section{Groups of order $5^7$}'
s = replace_once(s, anchor, '\n\n'.join(section) + '\n\n' + anchor, 'section s:3^9')

# With the 3^9 section the float of Table "Saturated fusion systems on a Sylow 5-subgroup of Alt(30)" (placement
# [ht]) lands at the top of the page of the [H] table of Section s:7^6, which then runs over the bottom of the
# page (13 December 2026: "Overfull \\vbox (183pt too high)", rows 7-13 of that table cut off).  The pending floats
# are output before Section s:7^6 instead.
s = replace_once(s, '\n\\section{Groups of order $7^6$}', '\n\\clearpage\n\\section{Groups of order $7^6$}', 'clearpage before s:7^6')

# The final version treats the groups of order 3^9 completely, so the title names them (26 December 2026).
if FINAL:
    s = replace_once(s, '\\title[Saturated fusion systems on groups of order $3^8$, $5^7$ and $7^6$]{Saturated fusion systems on '
                        'groups of order $3^8$, $5^7$ and $7^6$:',
                     '\\title[Saturated fusion systems on groups of order $3^8$, $3^9$, $5^7$ and $7^6$]{Saturated fusion '
                     'systems on groups of order $3^8$, $3^9$, $5^7$ and $7^6$:', 'title')

open(OUT, 'w').write(s)
bib = read('addendum_v2_base.bib').rstrip('\n') + '\n\n' + nocomments(read('bib39_draft.bib'))
open(OUTBIB, 'w').write(bib)
print('wrote', OUT, '(%d bytes, %d \\red) and' % (len(s), s.count('\\red{')), OUTBIB)
