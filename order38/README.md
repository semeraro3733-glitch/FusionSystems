# Saturated fusion systems on groups of order 3^8

Work in progress: the search for saturated fusion systems F with O_3(F) = 1
and O^3(F) = F on the 1 396 077 groups of order 3^8, in the manner of
Parker-Semeraro (arXiv:2003.01600), using the FusionSystems GAP package in
`../gap/pkg/FusionSystems` (and the sglppow package for the groups).

* `report.tex`   the running report: reduction, surviving groups, tables
* `scripts/`     the GAP scripts (reduction stages, lookup tables, runs)
* `data/`        machine-readable results (survivor lists, lookup tables)
* `logs/`        logs of the runs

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
and merges their results), and `scripts/commit_loop.sh` (snapshots and archive
every 30 minutes).  After a reboot: restart these four (the sweep with the
`MEM`, `FIRST`, `PREFIX` settings of its header) and the separate runs of
the ids in `data/stage2_skip.txt`.
