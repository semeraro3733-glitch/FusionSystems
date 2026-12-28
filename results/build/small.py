"""The smaller orders: the groups S of order p^3, 3^4, ..., 3^7, 5^4, 5^5, 5^6, 7^4 and 7^5 that have saturated fusion systems F with O_p(F) = 1 and
O^p(F) = F.  The classifications are not new:

    [RV04]  A. Ruiz, A. Viruel, The classification of p-local finite groups over the extraspecial group of order p^3 and exponent p, Math. Z. 248 (2004)
    [PS21]  C. Parker, J. Semeraro, Algorithms for fusion systems with applications to p-groups of small order, Math. Comp. 90 (2021)

GROUPS contains for each order the groups (their numbers in the SmallGroups library), names or types, the number of fusion systems and of exotic ones, and
the section of [PS21] with the table.  The numbers of the fusion systems in ../<order>/<group>.g are those of the tables, and small.tsv contains the last
column of the tables, the finite groups.  On the groups in index.PRODUCTS the fusion systems are described by their constituents.

FACTORS: the names of the fusion systems on those groups that are factors of direct products (index.FACTOR).
"""
import os

here = os.path.dirname(os.path.abspath(__file__))
GROUPS = {
    "3_3": [("3", "PSL_3(3), 3^{1+2}_+", 4, 0, "")],
    "3_4": [("7", "PSp_4(3), 3 wr 3", 6, 2, "A.3.1"), ("8", "B(3,4;0,0,2,0)", 2, 2, "A.3.2"), ("9", "PSL_3(19), B(3,4;0,0,0,0)", 7, 4, "A.3.3")],
    "3_5": [("26", "PGL_3(19), B(3,5;0,0,0,0)", 7, 5, "A.4.1"), ("51", "Alt(12), (3 wr 3) x 3", 9, 3, "A.4.2")],
    "3_6": [("95", "PSL_3(109), B(3,6;0,0,0,0)", 7, 4, "A.5.1"), ("97", "B(3,6;0,0,1,0)", 2, 2, "A.5.2"), ("98", "B(3,6;0,0,2,0)", 2, 2, "A.5.3"), ("99", "B(3,6;0,1,0,0)", 1, 1, "A.5.4"),
            ("100", "B(3,6;0,1,1,0)", 3, 3, "A.5.5"), ("149", "G_2(3)", 2, 0, "A.5.6"), ("307", "PSL_4(3)", 10, 0, "A.5.7"), ("321", "PSU_4(3)", 13, 0, "A.5.8"),
            ("453", "PSL_3(3) x PSL_3(3)", 21, 0, "A.5.9"), ("469", "PSL_3(9)", 5, 0, "A.5.10"), ("479", "Alt(15), (3 wr 3) x 3^2", 4, 0, "A.5.11")],
    "3_7": [("366", "PSU_4(8), 9 wr 3", 2, 0, "A.6.1"), ("386", "PGU_3(53), B(3,7;0,0,0,0)", 7, 5, "A.6.2"), ("2007", "Suz, Ly", 3, 0, "A.6.3"), ("8705", "PSL_3(3) x PSp_4(3)", 30, 10, "A.6.4"),
            ("8707", "PSL_3(3) x B(3,4;0,0,2,0)", 10, 10, "A.6.5"), ("8709", "PSL_3(3) x PSL_3(19)", 34, 20, "A.6.6"), ("8713", "PGammaL_6(4)", 1, 0, "A.6.7"), ("9035", "Co_3", 1, 0, "A.6.8")],
    "5_3": [("3", "PSL_3(5), 5^{1+2}_+", 3, 0, "")],
    "5_4": [("7", "PSp_4(5), B(5,4;0,1,0,0)", 30, 24, "A.3.4")],
    "5_5": [("30", "PGL_5(11), B(5,5;0,0,0,0)", 58, 55, "A.4.3")],
    "5_6": [("240", "PSL_3(5) x PSL_3(5)", 12, 0, "A.5.12"), ("276", "PSL_3(25)", 10, 0, "A.5.13"), ("609", "PSL_4(5)", 8, 0, "A.5.14"), ("616", "PSU_4(5)", 5, 0, "A.5.15"),
            ("630", "B(5,6;0,0,0,0)", 5, 5, "A.5.16"), ("631", "Alt(25), 5 wr 5", 37, 29, "A.5.17"), ("632", "B(5,6;0,0,2,0)", 5, 5, "A.5.18"), ("633", "B(5,6;0,0,3,0)", 5, 5, "A.5.19"),
            ("634", "B(5,6;0,0,4,0)", 5, 5, "A.5.20"), ("636", "B(5,6;0,1,0,0)", 1, 1, "A.5.21"), ("639", "B(5,6;0,1,1,0)", 1, 1, "A.5.22"), ("640", "B(5,6;0,1,2,0)", 1, 1, "A.5.23"),
            ("641", "B(5,6;0,1,3,0)", 1, 1, "A.5.24"), ("642", "B(5,6;0,1,4,0)", 1, 1, "A.5.25"), ("643", "G_2(5)", 5, 0, "A.5.26")],
    "7_3": [("3", "PSL_3(7), 7^{1+2}_+", 13, 3, "")],
    "7_4": [("7", "PSp_4(7), B(7,4;0,1,0,0)", 8, 6, "A.3.5")],
    "7_5": [("32", "B(7,5;0,0,0,0)", 10, 10, "A.4.4"), ("37", "B(7,5;0,1,0,0)", 1, 1, "A.4.5")],
}
FACTORS = {"3_3/3": "E", "3_4/7": "W", "3_4/8": "X", "3_4/9": "Y", "3_5/26": "B", "3_5/51": "C", "3_6/95": "F(3^6,95,%d)", "3_6/97": "F(3^6,97,%d)", "3_6/98": "F(3^6,98,%d)", "3_6/99": "F(3^6,99,%d)",
           "3_6/100": "F(3^6,100,%d)", "3_6/149": "F(3^6,149,%d)", "3_6/479": "F(3^6,479,%d)", "5_3/3": "L", "5_4/7": "F(5^4,7,%d)", "5_5/30": "F(5^5,30,%d)", "7_3/3": "E7", "7_4/7": "F(7^4,7,%d)"}


def finite_groups():
    """folder/group -> for each fusion system the entry in small.tsv: finite groups, or - for the exotic ones"""
    out = {}
    with open(os.path.join(here, "small.tsv")) as f:
        for l in f:
            if l[0] != "#":
                g, j, x = l.rstrip("\n").split("\t")
                assert int(j) == len(out.setdefault(g, [])) + 1, l
                out[g].append(x)
    return out
