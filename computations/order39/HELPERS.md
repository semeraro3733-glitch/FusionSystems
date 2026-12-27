# Helper sessions: how their results reach this branch

Some families of the second campaign (r3c4, r5c4, r4c4, and parts of r3c5) are computed by helper
sessions, each in its own container, with the scripts of this directory.  From 18 November 2026
only the main session pushes to GitHub, on the branch `claude/order39-remaining`.  The helpers
push nothing: no branches, no pull requests.  Their results come here as reports, and the main
session checks them, records them and pushes them.  (Before that date the helpers pushed their own
branches, `claude/order39-helper-<family>`, and `scripts/import_helpers.sh` imported them.
Everything those branches held was imported on 18 November 2026, about 08:00 UTC.)

## The reports

The main session sends a helper a message "FS39 REPORT REQUEST <family> since=<k>", with `k` the
number of the last report of that family it has recorded.  The helper runs, in its checkout,

    python3 scripts/helper_report.py <family> <helper letter> <k>

and sends the output unchanged to the main session as a cross-session message.  The output goes
in one fenced code block per family, with nothing else inside the block.  (If a helper cannot send
messages, it puts the blocks into the final message of that turn, and the main session reads them
from its transcript.)  The main session copies each block into a file and runs
`scripts/ingest_report.py` on it.  "FS39 REPORT
RESEND <family> <seq>" asks for an earlier report again (`helper_report.py resend <family> <seq>`).

A report holds every record of the family's finished work which was not in a report numbered `k`
or lower, so a report that went missing is sent again with the next one.  It is limited to
about 30 KB; what does not fit goes into the next report.  The records:

| record | meaning |
|---|---|
| `A j n nsurv nerr h1a survivors` | unit `j` (`data/stage1a/<family>_units.txt`) finished in Stage 1a: `n` groups, `nsurv` survivors, `nerr` errors, the hash `h1a` of its lines, the survivors (group numbers) or `-` |
| `B j nb h1b survivors1b` | Stage 1b finished for all survivors of unit `j`: `nb` lines with hash `h1b`, the groups that survive Stage 1b, `all` (all survivors of `A j`), or `-` |
| `S j num:k,...` | Stage 2 finished, with a complete result, for all Stage 1b survivors of unit `j`: `k` systems for group `num`; `S j all:0` means `k = 0` for all of them |
| `D num descriptions` | the systems found on a group with `k > 0` (this branch recomputes such a group) |
| `I num stage reason` | an error line of Stage 1a or 1b, or an INCOMPLETE result of Stage 2 |
| `P text` | a remark |

`h1a` and `h1b` are the first 16 hex digits of the SHA-256 of the unit's lines (the Stage 1a lines
of `u<j>.txt.gz`, or the Stage 1b lines of its survivors), sorted by group number.  Each line
loses its last field (the time) and ends with a newline.  The time is the only field that changes
when a group is computed again, so anyone who recomputes a unit can compare it with the record.
A report starts with `FS39-REPORT v1 <family> seq=<k+1> since=<k> helper=<letter> <time>`.  It ends
with `END <family> seq=<k+1> lines=<l> sha=<h>`, where `h` is the hash of the `l` lines before the
END line.  The END line catches copying errors.

From 9 December 2026:
- `helper_report.py` writes each run of at least 3 consecutive group numbers in a survivor list as `a-b`.  A unit
  of q425 has up to 3000 survivors, and this makes its report about 60 times shorter.  `RANGES=0` gives the old
  form.  `ingest_report.py` accepts both forms and records the numbers written out, so records stay comparable.
- Besides `r<rank>c<class>`, the family can be a named family with the same file layout: `q425`, `q453`, `q469`,
  `q440` or `p9`.

## What the main session does with a report

`scripts/ingest_report.py FILE` refuses a report if any of these checks fails:

- the END line (line count and hash);
- the numbering;
- the format of every record;
- consistency: `B j` must match the survivors of `A j`, `S j` the Stage 1b survivors of `B j`,
  and every `D` needs a group with systems;
- a record must equal any record already recorded under the same key.

The abbreviations `all` and `all:0` are written out in full when a report is recorded.  The
script also compares each record with the files of this checkout where they exist.  Those are the
units imported from the helper branches, and the groups recomputed here.  It then adds the
records to `data/helpers/<family>.txt` and the report to `data/helpers/<family>_reports.txt`.
`scripts/progress.py` counts these records together with the files of this branch.
`scripts/run_units.sh` skips a unit that has an `A` record.  The main session recomputes a
sample of the reported units and every group with systems or with an `I` record, and records
the outcome in the README log.

The first reports (seq=1, since=0) cover all the finished work of each helper.  So for the units
imported before 18 November they repeat the imported files, which tests the protocol: their
records must agree with these files.

## A pitfall: absolute paths in the Stage 2 scripts

(Solved: since the reorganisation of the repository on 27 December 2026 the programs contain no absolute paths.)

(29 November 2026, found by helper A.)  `order38/scripts/stage2.g` reads `reduce.g`, `known_groups.g` and
`layer_closures.g` through the absolute path `/home/user/FusionSystems/order38/...`, and
`order39/scripts/stage2_ckpt.g` reads `stage2.g` the same way.  In the main session's container that path is a
link to the live clone at the head of the branch.  On a helper machine it may point to an older clone, whose
`reduce.g` (Stage 1a hooks) and `layer_closures.g` (no FS39_LAYER_FLAGLIFT) differ from the branch head.  These
differences change speed, not results.  A Stage 2 working copy should therefore either update that path's
order38 files, or replace the path in its own copy of the `.g` files.  Helper A replaced 184 occurrences in 81
files of its copy `/home/user/fs2main`, with nothing else changed, and checked with strace that no file of the
live clone is opened.
