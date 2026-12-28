# Archive

Older parts of this repository, kept as a record.  Nothing here is needed by the present programs, and the present text is
in [`../writing/addendum`](../writing/addendum).  Links inside these files use the folder names from before the reorganisation of
27 December 2026.

| folder | what it is | replaced by |
|---|---|---|
| `writing/paper_3_8` | paper on the groups of order 3^8 alone, with the method in detail (December 2026) | [`../writing/addendum`](../writing/addendum) for the results |
| `writing/report_3_8` | working report of the computation for the order 3^8: status notes, all checks, group-by-group details | – |
| `writing/addendum_v1` | first, longer version of the addendum, for the order 3^8 | `addendum_v2`, `addendum_v3` |
| `writing/addendum_v2` | short version for the orders 3^8, 3^9, 5^7 and 7^6 (26 December 2026); `order39.tex`, `order57.tex` and `order76.tex` are long companion texts with the method and proofs which are not in the short version | [`../writing/addendum`](../writing/addendum) |
| `writing/addendum_v3` | self-contained addendum for the orders 3^8, 5^7 and 7^6 (21 December 2026) | [`../writing/addendum`](../writing/addendum), which contains its text |
| `writing/addendum_39` | self-contained paper on the groups of order 3^9 (27 December 2026) | [`../writing/addendum`](../writing/addendum), which contains its text |
| `writing/two_families` | note on two infinite families of groups with new exotic fusion systems (27 December 2026) | [`../writing/addendum`](../writing/addendum), which contains its text |
| `writing/notes_5_8_7_7` | working notes on the orders 5^8 and 7^7 (28 December 2026) | Sections 7, 9, 11 and 12 of [`../writing/addendum`](../writing/addendum), which contains their text |
| `writing/drafts_3_9` | drafts and build scripts for the part of `addendum_v2` on the order 3^9 | – |
| `fastfusion` | a program in Python for the fast search for proto-essential subgroups, independent of any computer algebra system, with a paper (`fastfusion/paper`) and its own tests | the GAP package in [`../gap`](../gap) |
| `gap_releases` | release archives of the versions 1.1.0 and 1.1.1 of the GAP package | [`../gap`](../gap) |
| `scripts` | three shell scripts that were used to publish or transfer parts of the computations | [`../computations/publish.sh`](../computations/publish.sh) |

The check scripts `writing/addendum_v3/check_addendum_v3.py` and `writing/addendum_39/check_addendum_39.py` still run (`python3 -I <script>`).
