"""The numbers of the sections and statements of the paper, read off from its source.

    from paper import NUMBER          NUMBER["s:constructions"] = "3.2", NUMBER["Thmp^9"] = "2.2", NUMBER["t:A"] = "A"

The programs in this folder and ../../writing/addendum/check_addendum.py use it, so that references to the paper stay correct when
sections are moved.
"""
import os
import re

here = os.path.dirname(os.path.abspath(__file__))
SOURCE = os.path.join(here, "..", "..", "writing", "addendum", "addendum.tex")


def numbers(tex):
    """label -> number: for a section or subsection and for a numbered statement (theorem, proposition, ...) its number, for the theorems
    with letters the letter, for all other labels (tables, equations) the number of the section or subsection in which they stand"""
    head, tex = tex.split(r"\begin{document}")
    statements = set(re.findall(r"\\newtheorem\{(\w+)\}\{[^}]*\}\[section\]", head)) | set(re.findall(r"\\newtheorem\{(\w+)\}\[\w+\]", head))
    lettered = dict.fromkeys(re.findall(r"\\renewcommand\{\\the(\w+)\}\{\\Alph\{\w+\}\}", head), 0)
    out, sec, sub, count, inside = {}, 0, 0, 0, None
    for l in tex.split("\n"):
        if l.startswith("%"):
            continue
        for x in re.finditer(r"\\section\{|\\subsection\{|\\begin\{(\w+)\}|\\end\{(\w+)\}|\\label\{([^}]*)\}", l):
            begin, end, label = x.groups()
            if x.group(0) == r"\section{":
                sec, sub, count = sec + 1, 0, 0
            elif x.group(0) == r"\subsection{":
                sub += 1
            elif begin in statements:
                count += 1
                inside = "%d.%d" % (sec, count)
            elif begin in lettered:
                lettered[begin] += 1
                inside = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"[lettered[begin] - 1]
            elif end in statements or end in lettered:
                inside = None
            elif label is not None:
                out[label] = inside or ("%d.%d" % (sec, sub) if sub else str(sec))
    return out


NUMBER = numbers(open(SOURCE).read())
