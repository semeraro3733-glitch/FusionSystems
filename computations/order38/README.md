# Saturated fusion systems on groups of order 3^8

The classification of the saturated fusion systems F with O_3(F) = 1 and
O^3(F) = F on the 1 396 077 groups of order 3^8, in the manner of
Parker-Semeraro (arXiv:2003.01600), with the GAP package FusionSystems in
`../gap/pkg/FusionSystems` (release archive `../gap/FusionSystems-1.1.0.tar.gz`)
and the sglppow package for the groups.  The computation is complete
(4 November 2026): 16 groups carry 305 such systems, 101 realised by finite
groups and 204 exotic.

* `paper/paper.pdf` the paper (sources `paper/*.tex`, generated tables in
  `paper/tables/`, built with `pdflatex paper.tex` in `paper/`)
* `addendum_v3/addendum_v3.pdf` the addendum to [PS] for the orders 3^8, 5^7
  and 7^6 as a single self-contained file describing all fusion systems (21
  December 2026; see `addendum_v3/README.md`); `addendum_v2/` is the shorter
  announcement, which also has the interim results for the order 3^9
* `report.tex`     the working report kept during the computation (status
  notes, all checks, group-by-group details)
* `scripts/`       the GAP and Python scripts (reduction stages, look-up
  tables, Stage 2, identifications, exoticity computations, paper tables)
* `data/`          machine-readable results: the Stage 1a outcome of every
  group (`data/archive/stage1a_*.txt.gz`), Stage 1b (`data/snapshot/stage1b.txt`),
  the survivors (`data/snapshot/stage1b_survivors.txt`), the Stage 2
  descriptions of all systems (`data/snapshot/stage2.txt`), the look-up tables
  (`data/gl*_table.g`) and the checks of Proposition 4.3 of the paper
  (`data/obstruction_1396034.out`)
* `logs/`          logs of the runs (not all tracked)

## Reproducing the computation

With GAP and the package installed (see below):

1. Stage 1a over library numbers FIRST..LAST in NPROC processes (resumable):
   `MEM=4g FIRST=1 sh scripts/run_stage1a.sh 4 1396077`; the outcome per group
   is written to `data/stage1a/part_*.txt` (`scripts/analyze.py` collects the
   survivors and writes `tables/stage1a_stats.tex`;
   `scripts/check_stage1a_complete.py` checks that every number occurs once).
2. Stage 1b and Stage 2 on the survivors: `scripts/run_pipeline_loop.sh`
   (or directly `scripts/run_stage1b.g` and `scripts/stage2.g`; Stage 2 of a
   single group with checkpoints: `sh scripts/run_stage2_separate.sh <id>`).
3. The tables of the paper: `python3 -I scripts/paper_stats.py` and
   `python3 -I scripts/paper_tables.py` (after `gap scripts/borel_counts.g`); the survivors table:
   `python3 -I scripts/survivors_table.py`.  `data/stage2.txt` describes the
   automisers only up to order 2000; the larger ones are identified by
   recomputing the systems: `scripts/identify_automisers.g` (704128, 704148,
   704154: the subgroups SL_2(9).<X> of GammaL_2(9) and A_6.<X> of
   (8 x PGL_2(9)):2), `scripts/identify_automisers_hs.g` (the two
   Henke-Shpectorov systems), `scripts/identify_automisers_a18.g` (528387),
   `scripts/identify_automisers_diag.g` (the diagonal systems on 1387745) and
   `scripts/identify_outfs.g` (SmallGroup ids of the groups Out_F(S) whose
   descriptions are ambiguous), all run as `gap -q -b -l ";../gap" <script>`
   with output in `data/automisers/`, which `paper_tables.py` reads.
   `python3 -I scripts/check_tables.py` checks the generated tables against
   the Stage 2 data and the factor tables.
   The addendum to [PS]: `addendum/` (first, longer version; tables by
   `paper_tables.py --addendum`, checked by `check_tables.py --addendum`) and
   `addendum_v2/` (the short version in the style of the appendix of [PS];
   its tables are converted from those of `addendum/` by
   `python3 -I scripts/addendum_v2_tables.py`).  Supporting data for it:
   `scripts/blackburn_maxclass.g` and `blackburn_vperm.g` (the maximal class
   groups as Blackburn groups, the essential V_i and E_i),
   `scripts/strongly_closed_maxclass.g` and `strongly_closed_81.g` (strongly
   closed subgroups for the exoticity arguments) and
   `scripts/summary_invariants.g` (sectional ranks), output in `data/`.
4. The groups 1396034-1396036 (no Stage 2): `gap -q -b -l ";../gap"
   scripts/obstruction_1396034.g`.
5. Completeness of the proto-essential subgroups under the correct
   (F-conjugacy) form of Gautam's theorem: `sh scripts/run_closure.sh` runs
   Gautam's Algorithm 3.9 (`scripts/closure_check.g`) on the Stage 1a
   survivors and on the groups whose only candidate is normal in S
   (`data/closure_ids_all.txt`); the output in `data/closure/part_*.txt` has
   one line `id;status;|C|;|P|;|C*|;extra;missing;containments;...;ms` per
   group, and `extra = missing = 0` means that the list used by the
   pipeline is the closed list C*.

A single group, e.g. the Sylow 3-subgroup of PSp(4,9):

    gap> LoadPackage( "FusionSystems" );; LoadPackage( "sglppow" );;
    gap> Read( "order38/scripts/stage2.g" );;
    gap> S := SmallGroup( 6561, 704128 );;
    gap> cheap := FS38_Cheap( S );;
    gap> L := AllFusionSystems( S, rec( protoCandidates := List( cheap.cands, c -> c.E ),
    >                                   candidates := FS38_Stage2Candidates ) );; Length( L );
    25

(`FS38_Stage2Candidates` supplies the automizer candidates of elementary
abelian proto-essential subgroups from the GL_n(3) tables.)

The GAP scripts refer to the repository by the absolute path
`/home/user/FusionSystems` (the shell scripts find it themselves).  In a clone
elsewhere run, from the root of the clone,

    sed -i "s|/home/user/FusionSystems|$PWD|g" order38/scripts/*.g

before using them.

## Setting up a fresh container

The runs since 25 October use GAP 4.16.1 from the `passagemath-gap` wheel on
PyPI, which bundles AutPGrp, sglppow (with its data), ClassicalMaximals,
forms and recog (the Ubuntu GAP 4.12 lacks a ClassicalMaximals that runs on
it, and the GAP package servers may be blocked by the network policy):

    python3 -m venv /opt/gapenv
    /opt/gapenv/bin/pip install passagemath-gap==10.8.13 passagemath-gap-pkg-sglppow-data==10.8.13 \
        passagemath-gap-pkg-ctbllib-data==10.8.13 passagemath-gap-pkg-tomlib-data==10.8.13 \
        passagemath-gap-pkg-transgrp-data==10.8.13 passagemath-gap-pkg-irredsol-data==10.8.13

and a wrapper `/usr/local/bin/gap` that puts the wheel's `gap` directory
(`/opt/gapenv/lib/python3.11/site-packages/gap`) in front of every `-l`
argument (the binary has no built-in root); see `scripts/gap_wrapper.sh`.
Checks: `tst/testall.g` of the package (0 failures) and Stage 2 on
Syl_3(PSp4(9)) = SmallGroup(6561,704128) (25 systems).

## Data

The Stage 1a part files (`data/stage1a/part_*.txt`) are not tracked; complete
blocks of 50 000 library numbers are archived in `data/archive/` by
`scripts/archive_stage1a.py` (run by the pipeline loop), and
`scripts/archive_stage1a.py --restore` rebuilds the part files from them.
The survivor lists and the Stage 1b and Stage 2 results (`data/stage1a_survivors.txt`,
`data/stage1b.txt`, `data/stage1b_survivors.txt`, `data/stage2.txt`) are
committed as copies in `data/snapshot/` by the pipeline loop at every
iteration (and restored from there by the loop if missing).  Running: the sweep (`scripts/run_stage1a.sh`, see its header), the
pipeline loop (`scripts/run_pipeline_loop.sh`, which also defers groups taking
over two hours in Stage 2 to separate runs, `scripts/run_stage2_separate.sh`,
and merges their results), `scripts/commit_loop.sh` (snapshots and archive
every 30 minutes) and `scripts/slow_stage2_scheduler.py` (see its header: it
keeps at most one of the slow Stage 2 groups of `data/stage2_skip.txt`
running, pausing the others with SIGSTOP and giving the core to the one with
least CPU time so far, and starts their separate runs, so that the sweep
keeps two of the four cores; arguments: the number of slow groups running, the
interval, the length of a turn in CPU seconds, e.g. `1 300 10800`; the groups
listed in `data/stage2_deferred.txt`, e.g. those whose Stage 2 exceeds the
memory, are not started; the separate runs keep checkpoints, one per Borel
subgroup, in `logs/stage2_<id>_ckpt.txt` (`scripts/stage2_ckpt.g`), so that a
run interrupted by a restart resumes where it was).  A deferred group can
run beside the scheduler's queue, with the same checkpoint and result files,
by `scripts/run_stage2_deferred.sh <id>`, if the memory allows it (it did not
for 1395495: started so on 31 October, 23:51, it was killed by the kernel
for memory at 3.8 GB on 1 November, 00:23, beside the scheduler's run and
the pipeline's, and went back into the scheduler's queue).  The processes
started from one shell share its memory cgroup, limited to 14.3 GB
(`memory.limit_in_bytes` under `/sys/fs/cgroup/memory/process_api/`); the
sweep takes about 4 GB of it, the pipeline's Stage 2 up to 4 GB, and the
kernel kills the largest process when the sum exceeds the limit (as for
1396041 at 6.5 GB on 1 November).  After a
reboot: restart these (the sweep with
the `MEM`, `FIRST`, `PREFIX` settings of its header; the scheduler restarts
the skip list by itself; deferred runs, if any, with
`nohup sh scripts/run_stage2_deferred.sh <id> > /dev/null 2>&1 &`).  The scheduler treats every GAP process whose
command line contains `SmallGroup( 6561, <id> )` (with these spaces) as a
separate run, so ad hoc GAP sessions should write it differently;
`scripts/run_stage2_separate.sh` skips an id for which such a GAP process
exists (only processes named `gap` count: before 1 November a shell
merely quoting the pattern in a `grep` made it skip 1395495 twice, and
the scheduler deferred the group).  After a restart of
the Claude session alone (the machine keeps running) the loops started in the
old session can no longer push (`push failed` in `logs/commit_loop.log`):
restart `scripts/commit_loop.sh`, and the pipeline loop between two rounds.
