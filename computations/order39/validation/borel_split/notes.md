# Splitting the Borel loop of one group across machines (14 December 2026)

Stage 2 of a group (FS39_Stage2, scripts/stage2.g) has a setup, which finds the Borel subgroups 1 .. nb (the
classes of 3'-subgroups of Out(S) that can be Out_F(S)), and then a loop over them; each Borel subgroup is
written to the checkpoint when it is done, and a run continued from the checkpoint computes only the others.  For
a few groups the loop alone takes days on one core: helper A's p9.34830 has 149 Borel subgroups, 18 of them were
done at 23:11 UTC on 14 December, and the 19th had taken more than 94 minutes.  The files here let several
machines share such a loop.

## The files

* `run_part.g`: `FS39_PartRun( fam, id, code, which, tag [, dir] )` runs FS39_Stage2 for the group `fam.id`
  (built from its code with PcGroupCode, as in validation/p3_stage2/run_wq.g) and computes only the Borel subgroups
  in the list `which`.  It wraps the global function FS39_ReadCheckpoint, which FS39_Stage2 calls once, after its
  setup: the Borel subgroups outside `which` are returned as done with no systems, so the loop skips them.  The part
  has its own checkpoint `<dir>/stage2_<label>_part<tag>_ckpt.txt` (default dir `logs`), in the format and with the
  header of the checkpoint of the group, and its own log; a part run that stops (time or memory limit) is continued
  by the same command.  It writes no result log and no data/systems file.  It also writes
  `<dir>/stage2_<label>_part<tag>_keys.txt`: the header and the key (FS39_BorelKey) of every Borel subgroup, in the
  order of the run.  A part run never overwrites a part checkpoint of another Borel list: it prints `#PART ERROR`
  and stops.  (The log line `# nb Borel subgroups, m of them in the checkpoint` of a part run counts the Borel
  subgroups outside the part as well.)  `FS39_FullRun( fam, id, code, dir )` is a normal run with the log and
  checkpoint in `dir`, for tests.
  Version 2 (23:55 UTC): each line of the key file also has a fingerprint of the Borel subgroup (a hash of the
  generators of its model in Out(S) and of the images of the pcgs of S under its generators in Aut(S)), because
  the key of the checkpoint can be coarse: for p9.34830 it is the order and the abelian invariants of Out_F(S)
  (31 Borel subgroups have the key `4 2,2`), so a different order of Borel subgroups with the same keys would
  not show in the checkpoint.  And FS39_PartRun builds S as FS39_RunStage2 does (PcGroupCode, FS39_PresetAut) and
  computes nothing else with it before FS39_Stage2 (the `#S` line comes after the run).
* `merge_ckpt.py`: reads checkpoints as FS39_ReadCheckpoint does (a block cut off by the end of a run is not read)
  and writes their union (`--out`, through a `.new` file and os.replace, after a copy of the old file to
  `.bak.<time>`).  It writes nothing if the headers differ, or if a Borel subgroup in two checkpoints has a different
  key, number of systems, F: or D: lines or incomplete flag there; with `--keys`, all key files must be equal and
  every block must have the key of its number in them.  It lists the Borel subgroups in none of the checkpoints and
  those with systems.
* `test_86661.sh`, `test_86661.out`, `test_86661/`: the test below.

## Why the result is that of a normal run

1. The setup of FS39_Stage2 starts from the group's code and resets the random sources to FS39_SEED (default 1)
   before it computes anything random, so with the same files (scripts/stage2.g, scripts/stage2_wq.g and the files
   they read, the FusionSystems package) every machine finds the same Borel subgroups in the same order.  The key of
   a Borel subgroup that is not lifted yet contains a fingerprint of the generators of its image in
   Aut(S)/O_3(Aut(S)), the header a hash of all keys in order; FS39_ReadCheckpoint compares the header and the key of
   every block it reads, and merge_ckpt.py --keys compares the full key lists of the parts.
2. The computation in Borel subgroup i depends only on the setup and on i (FS_FusionSystemsForBorel( d.S, b,
   d.proto, d.classcands, d.opts )), and the systems of the group are the union of those of its Borel subgroups.
   Systems in different Borel subgroups are not isomorphic (their Out_F(S) are not conjugate in Out(S)), so the
   counts add.
3. The result log is written by a normal run of the group (its usual runner, no part) from the joined checkpoint:
   it reads all blocks, computes the Borel subgroups that are in no checkpoint, applies the test after the loop (the
   (R3) check for incomplete enumerations) to all of them, and writes the result line as always.

Caution: when FS39_Stage2 finds a block whose key is not the key of that number in its own Borel list, it starts
again with an empty checkpoint (it overwrites the file).  So the parts are joined with `--keys` of every part, the
checkpoint of the group is kept as `.bak.<time>`, and the joined checkpoint is used only if merge_ckpt.py reports
no error.

## Test on p9.86661 (14 December, 23:44 UTC)

p9.86661 (helper B's u142 group with 2 systems) has 10 Borel subgroups and takes about 10 s.  `test_86661.sh`
runs, each in a GAP process of its own: a normal run (2 systems, in Borels 8 and 10); part A (Borels 1-6, 0
systems) and part B (Borels 7-10, 2 systems); the union of A and B (the key files equal), from which a normal run
computes nothing (`10 of them in the checkpoint`) and gives the same 2 systems; a checkpoint with Borels 1-3 of the
normal run joined with part B, from which a normal run computes Borels 4-6 only and gives the same 2 systems; and a
part run on a part checkpoint with another header, which stops with `#PART ERROR` and leaves the file as it was.
The F: lines of the three normal runs are the same, and so are their checkpoints apart from the times
(test_86661.out).  The test was run again with version 2 (23:53 UTC, the output now in test_86661.out): the same
results, and the key files of parts A and B, fingerprints included, are equal.

## Use for p9.34830

The run of the group goes on as it is; other machines take parts from the end of the list, for example

    gap -q -b -o 8g -l ";<gap root>" validation/borel_split/run_part.g \
        -c 'FS39_PartRun( "p9", 34830, CODE, [ 120 .. 149 ], "x1" ); QUIT;' < /dev/null > run_34830_x1.out

When the run of the group stops (its time limit) or reaches the first Borel subgroup of a part, it is stopped; the
part checkpoints and key files go to its machine, `merge_ckpt.py --keys ... --out <ckpt> <ckpt> <parts>` joins
them, and the group's usual runner continues from the joined checkpoint and writes the result.

## Parts on another machine: the order38 paths (`redirect.g`, 15 December, 00:20 UTC)

The order38 scripts read their own files and the order38 data through the absolute prefix
`/home/user/FusionSystems/` (`order38/scripts/stage2_ckpt.g`, `stage2.g`, `reduce.g`, `known_groups.g`,
`layer_closures.g`: the GL tables, `gl56_a6_extra.g`, `fingerprints.g`, `d4_sylow_model.g`, `cyclic_closures.g`).
On a helper machine that path can lead to another clone at another commit, and a part run in a worktree at the
published commit then takes those files from that clone.  Helper B's parts b1 (Borels 112-133) and b2 (91-111) of
p9.34830 did so on 15 December: its `/home/user/FusionSystems` is an older clone whose `reduce.g` has no A6 rows in
the GL_5(3)/GL_6(3) tables (`validation/gl_a6`).  p9.34830 needs those tables: its three candidates of order 729
are elementary abelian of rank 6 with Aut_S(E) of type 3^2 (FS38_Cheap, 2.8 s).  Both parts were stopped in their
setup and are not used.  Helper A's run and the parts on this machine use the new `reduce.g` (sha256-16
f59248c3fd641a00; at helper A after the path prefix is normalized).

`redirect.g`, read before `run_part.g`, replaces Read, ReadAsFunction, InputTextFile, IsExistingFile and
IsReadableFile by versions that rewrite the prefix to the root of the checkout GAP runs in (the parent of its
`order39` directory, from PWD); other paths are passed on unchanged.  `FS39_RedirectReport()` lists the rewritten
paths and the A6 rows of the loaded tables.  Test (`test_redirect.out`): a copy of the published tree 1d9ffa92
outside the checkout, with one line added to its `order38/scripts/reduce.g` that sets a marker variable, run from
its `order39` directory with `redirect.g`:
- the 14 order38 files above were read from the copy (24 reads), the marker is set, FS39_Path points into the copy,
  and the A6 rows are loaded (n = 5: rows 3, 4; n = 6: rows 5, 7, 8, 9, 10);
- p9.86661 as one part with all 10 Borel subgroups: 2 systems, the F: lines with sha256-16 b1f5a4fbe10a83a8 as in
  the reference run of `test_86661.sh`, and a key file (fingerprints included) equal to that of its part A.

Command for a part in a worktree (in its `order39` directory):

    gap -q -b -o 8g -l ";<worktree>/gap" validation/borel_split/redirect.g validation/borel_split/run_part.g \
        -c 'FS39_RedirectReport(); FS39_PartRun( "p9", 34830, CODE, [ ... ], "x1", DIR ); QUIT;'

## Borel subgroup 19 of p9.34830: where the time goes (15 December)

Helper A's run of p9.34830 had spent more than 4 hours in Borel subgroup 19 (|Out_F(S)| = 4; three B-classes of
proto-essential subgroups, of orders 6561, 729 and 729; the two of order 729 are not maxenough and have 311 classes
of automizer candidates each).  Borel subgroup 19 alone was run here as a part, with a line at the start and the end
of each outermost call of FS_BorelCompatibleCandidates (`dbg_bcc.g`) and one line per candidate (`p9_34830/borel19/`,
each output line with the time at which it was written):

| Run | Code | Class 6561 | First class 729 | Second class 729 |
|---|---|---|---|---|
| d19 (from 00:47 UTC) | `scripts/stage2_wq.g` (wquot3.g) | 13179 ms, 1 candidate | 872654 ms, 0 candidates | no output after 01:10:49 UTC, 20 s into the class, at a candidate of order 2880 (5 subgroups sw of order 18); stopped at 01:16 |
| w19t (from 01:17 UTC) | with wquot4.g and the timers of wquot4t.g | 15022 ms, 1 candidate | 543971 ms, 0 candidates | at the same candidate, the step RepresentativeAction( W, sw, Aut_B(P) ) began at 01:38:16 and had not ended at 01:42:13 (stopped) |
| w19u (from 01:42 UTC) | with wquot5.g | | | killed at about 01:51 UTC, in the setup, by the memory cgroup of this session (below) |

In w19t, the 311 candidates of the first class of order 729 took 543971 ms.  The subgroups sw took 66072 ms, the
exact conjugacy test 122058 ms, RepresentativeAction 6565 ms (180 candidates reached it: 31 ms per candidate in the
median, at most 396 ms), the normalizers and transversals 14703 ms, and the 68931 conjugates X = A^(w n) that were
tested 332588 ms (81 to 972 for each of the 180 candidates).  For example, a candidate of order 46080 took 2440 ms:
the subgroups sw 330, the exact conjugacy test 677, RepresentativeAction 30, the normalizer and the transversal 88,
and its 243 conjugates 1313 ms (about 5 ms each; about 11 ms each in d19, where FS_CoreCompatible
computes Normalizer( X, T ) for every conjugate).  W is a permutation group of order 3265173504 and |N_W(Aut_B(P))| =
4478976.  The two changes (`../wquot/notes.md`): wquot4.g gives each conjugate X its N_X(T) = N_A(T)^(w n), and
wquot5.g builds the conjugating element from W/O_3(W) instead of RepresentativeAction in W.

The setup of p9.34830 holds about 5.25 GB (the resident memory at the start of the Borel loop in d19 and w19t).  All
processes of this session share one memory cgroup of 13.35 GiB (memory.limit_in_bytes 14338273280), as at helper B;
with two such setups, the p3 lane w4 (3.7 GB) and the other runs, the cgroup killed the GAP process of w19u.

### The parts of p9.34830 from 15 December

All parts read `../q425_trivial_borel/wquot5.g` (which reads wquot4.g) after `run_part.g`:

| Borel subgroups | Part | Where |
|---|---|---|
| 1-18 | the group's own run | helper A (done, 0 systems) |
| 19-54, 55-90 | a1, a2 | helper A |
| 91-111 | r2 (`p9_34830/launch_r2.sh`, with one line per candidate in the classes that are not maxenough) | here, when the memory cgroup has room for it |
| 112-133 | r1 | helper B |
| 134-149 | m1w (`p9_34830/launch_m1w.sh`, from 01:43 UTC) | here |

The checkpoints and key files of the parts are joined with `merge_ckpt.py --keys` (with helper A's checkpoint of
Borel subgroups 1-18), and a last normal run here writes the result from the joined checkpoint.


### The parts of p9.34830 from 25 December

All sessions stopped at about 02:36 UTC on 15 December and every container was replaced; of the parts above only the
checkpoint of m1w was published (Borel subgroups 134 and 135, 0 systems, `p9_34830/stage2_p9.34830_partm1w_ckpt.txt`).
The other 147 Borel subgroups are interleaved over six parts (`p9_34830/launch_x.sh`: part x_j has the j-th,
(j+6)-th, ... of 1-133 and 136-149), with the code of the tip of 25 December (682ef1cf, order39 as in 5fc3ea6:
`scripts/stage2_wq.g` with wquot4.g and wquot5.g; no timing or check additions):

| Part | Borel subgroups | Where |
|---|---|---|
| m1w | 134, 135 | done (15 December), 0 systems |
| r1 | 112, 113 | done (15 December, helper B), 0 systems; checkpoint rebuilt by B from its messages (`p9_34830/stage2_p9.34830_partr1_ckpt.txt`, 76 bytes, sha256-16 93a60a272f67f62d; key file that of m1) |
| x1, x2 | 25 each | here, from 07:37 UTC on 25 December; at 11:20 UTC 17 of 25 each, all with 0 systems (left: x1 103, 109, ..., 147; x2 104, 110, ..., 148); at 14:37 UTC x1 24 of 25 (147 running since 13:57 UTC) and x2 24 of 25 (148 left; 142 took 2330379 ms), all with 0 systems.  **x1 ended at 14:40:19 UTC: 25 of 25, 0 systems** ("#PART p9.34830 part x1: 0 systems in its Borel subgroups, incomplete false, 22079476 ms"; checkpoint 51 lines, sha256-16 79a0db4dda9f36b7; 147 took 2399340 ms); **x2 ended at 15:16:32 UTC: 25 of 25, 0 systems** ("#PART p9.34830 part x2: 0 systems in its Borel subgroups, incomplete false, 24598077 ms (this run 23281674 ms)"; checkpoint 51 lines, 721 bytes, sha256-16 5c61abaae4358efa, header "H 149 3420009"; 148, with |Out_F(S)| 32 and 4 B-classes of proto-essential subgroups of orders 6561, 729, 729, 729, took 3145352 ms); its core went to part u1 of p9.131080 at 15:17 UTC |
| x3, x4 | 25, 24 | helper B, from 07:45:09 UTC (x4 includes 112, as a check of r1); setups ended about 07:54, key files 65ee3b819c21aae0; at 08:40 UTC x3 had 12 Borels done (3, 9, ..., 69) and x4 8 (4, 10, ..., 46); at 09:36 UTC x3 had 15 of 25 (to 87) and x4 11 of 24 (to 64); at 10:19 UTC x3 had 17 of 25 (to 99) and x4 15 of 24 (to 88), all with 0 systems, key files unchanged.  **x4 ended at 13:45 UTC: 24 of 24, 0 systems** ("#PART p9.34830 part x4: 0 systems
in its Borel subgroups, incomplete false"; checkpoint 49 lines, sha256-16 b9d375b7dd26abfe, rebuilt here from B's
messages and checked, `p9_34830/stage2_p9.34830_partx4_ckpt.txt`).  **x3 ended at 14:28 UTC: 25 of 25, 0
systems** ("#PART p9.34830 part x3: 0 systems in its Borel subgroups, incomplete false, 24133741 ms"; checkpoint 51
lines, sha256-16 aede66827f977809, rebuilt here from B's messages and checked, `p9_34830/stage2_p9.34830_partx3_ckpt.txt`;
key file unchanged; 149, with |Out_F(S)| = 64, took 1883855 ms) | (copies of B's checkpoints in `p9_34830/stage2_p9.34830_partx3_ckpt.txt` and `..._partx4_ckpt.txt`) |
| x5 | 23 (without 113, since 07:55 UTC) | helper C, from 11:21:12 UTC (worktree at b58fcbc8, launch_x.sh `4f06924ebceb5da6`, run_part.g `cedf298018c544bd`; C lowered its p9h workers from 3 to 2 for the memory), all 23: the plan of 11:24 UTC (C stops x5 at 119, and its last four, 125, 131, 139 and 145, run here as x5t1 and x5t2 with `p9_34830/launch_x5t.sh` when x1 and x2 end) was dropped at 12:44 UTC, since x1 and x2 end later than expected (about 15:30 UTC) and x5t1/x5t2 would each need a setup of 57 min at 5.2 GB; C stopped its watcher at 12:43:22 UTC, so x5 runs to the end of its own list (13 of 23 done at 12:42 UTC, 0 systems); `launch_x5t.sh` is not used.  At 13:44 UTC 18 of 23, 0 systems (left 119, 125, 131 with |Out_F(S)| = 16, 139, 145 with 32; end between about 16:30 and 18:30 UTC, C's message of 13:50 UTC) |
| x6 | 24 | (block 1, A's copy of 10:20 UTC: 10 Borel subgroups, 6-60, 0 systems; 260 bytes, sha256-16 f8ba512db157663a, rebuilt with its E lines and checked; `p9_34830/stage2_p9.34830_partx6_ckpt.txt`) helper A (agreed 08:27 UTC): started 08:54:25 UTC in the slot freed by p9.30813 (`launch_x.sh` of d5b8ac77, sha256-16 90b566b32ccf1e85, -o 8g, timeout 172800 s; first lines as in `run_x1.out`); setup 8 min 45 s, key file 65ee3b819c21aae0 at 09:03:10, Borel loop from 09:03:16 UTC; block 2 (A's message of 12:47 UTC): the B lines of 66-114 (9 Borel subgroups, 0 systems; 78, 90 and 96 in 0.4-1.5 s, the others 15-35 min), A's checkpoint copy of 12:46 UTC 39 lines, 516 bytes, sha256-16 47edb58d1feed064, rebuilt here from block 1 and these lines with their E lines and checked; key file unchanged; so 19 of 24 done at 12:46 UTC, on 120 since 12:38:49 UTC (RSS 5.0 GB, flat), left 126, 132, 140, 146.  **x6 ended at 14:57:23 UTC: 24 of 24, 0 systems** ("#PART p9.34830 part x6: 0 systems in its Borel subgroups, incomplete false, 21648109 ms"; A's message of 14:59 UTC): its final checkpoint, 49 lines, 675 bytes, sha256-16 f8a5bb7a6754c40f (checked after decoding; its first 39 lines are the copy of 12:46 UTC; B ms sum 21129947, plus the setup 518162 ms gives the #PART total), is in `p9_34830/stage2_p9.34830_partx6_ckpt.txt`; key file unchanged (sha256-16 65ee3b819c21aae0) |

The checkpoints and key files are joined with `merge_ckpt.py --keys`, and a last normal run here writes the result.

Times (25 December, 11:20 UTC; the B lines of x1-x4 here): Borel subgroups 1-90 take 0-1800 s each (many 0 s),
those from 91 on 1300-2900 s.  Of the 149, 70 were done at 11:20 UTC (all 0 systems); the 79 left are mostly of index
above 90.  So x1 and x2 end around 15:00 UTC, and x5 (15 Borel subgroups below 90 and 8 above) needs about 6.5 h:
started here after x1/x2 it would end late on 25 December, so it became the critical path, and helper C was asked at
11:19 UTC to start it beside its p9h work.  Around 14:30-15:00 UTC (B's x3/x4 and x1/x2 here end), the Borel subgroups
of x5 and x6 not yet begun can be moved to new parts in the freed slots.

Merge check at 11:24 UTC (`merge_ckpt.py --keys`, no output written): the checkpoints of m1w, r1, x1-x4 (x3/x4 as
reported at 10:19 UTC) and x6 (block 1) have the same header, and the key files of x1-x4, x6, m1w and r1 the same 149
keys; the union has 80 of the 149 Borel subgroups (13.5 h of Borel time), 0 systems, none incomplete.
At 11:30 UTC helper C reported the setup of x5 done: its key file (4710 bytes) has sha256-16 65ee3b819c21aae0, the same
bytes as that of x1, and its header is H 149 3420009.  At 11:35 UTC helper B sent the new lines of x3 (105, 111) and
x4 (94, 100, 106, 112), all with 0 systems, appended to the copies here; the merge check at 11:36 UTC: 88 of 149 Borel
subgroups (15.5 h), 0 systems, none incomplete.

## Use for p9.42162 (25 December 2026)

Helper C started p9.42162 from scratch at 10:27:38 UTC (a normal run, tree `fsp9rr` at 682ef1cf, -o 8g; setup 578800
ms, RSS 1702 MB).  It has 149 Borel subgroups with the same orders of Out_F(S) by index as p9.34830 (1, 2 for 2-12, 4
for 13-43, 8 for 44-90, 16 for 91-133, 32 for 134-148, 64 for 149), so it would take about 40 h on one core: in
p9.34830 the 51 Borel subgroups done in 23-90 took 586 s on average, and those in 91-149 mostly 1300-2900 s.
Its Borel loop is split in the same way:

- **C's run** computes 1-90 in increasing order; a watcher at C stops it once "E 90" is in its checkpoint.  At 11:29 UTC
  (C's message): 22 Borel subgroups done (2734893 ms; 15, 21, 16 and 17 took 1113, 876, 332 and 338 s, the others at
  most 38 s), all with 0 systems, on 23 since 11:23:02 UTC; header `H 149 3409703`.  That checkpoint, 514 bytes,
  sha256-16 `eb9b49acf826615f` (checked), is `p9_42162/c_ckpt_1129.txt`.
- **The parts y1-y6** (`p9_42162/launch_y.sh`, -o 2500m) take 91-149, interleaved by 6 (y6 has 9 Borel subgroups, the
  others 10).  The code is line 2 of C's `data/stage1a/p9/uheld_codes.txt` (from the two lines this session sent at
  07:41 UTC; sha256-16 of the code with a newline `884f97d42bfec189`, checked).  The part checkpoints must have C's
  header (the hash of the 149 keys), and the key files the same keys as C's checkpoint where both have them.

| part | Borel subgroups | where, when |
|---|---|---|
| y1 | 91, 97, ..., 145 | here, from 11:32:19 UTC (the core and memory of the second-seed run of p3.20218, stopped at 11:32:11 UTC; it resumes later from its checkpoint) |
| y2 | 92, 98, ..., 146 | helper B, from 11:37:13 UTC on its idle core; 7 of 10 at 14:28 UTC (left 134, 140, 146; 92-122 took 25-27 min each, 128 less than a second), 0 systems |
| y3-y5 | 93, ..., 147; 94, ..., 148; 95, ..., 149 | helper B: y3 from 13:45:59 UTC (on the core of x4; setup 506 s, RSS 1.72 GB,
header H 149 3409703, key file sha256-16 7d7a8281d493b313 as y1 and y2; 2 of 10 at 14:28 UTC), y4 from 14:01:11 UTC (on
the core of B's comparison run of p3.21840 without FS39_OUTDATA_SMALLER2, which ended at 14:00; setup 502 s, RSS
1.73 GB, the same header and key file; at 94 at 14:28 UTC), y5 from 14:28:45 UTC (on the core of x3; setup 531 s, RSS
1.73 GB, the same header and key file).  B's memory at 14:38 UTC: y2-y5 6.92 GB in all, container 7.17 GB of 14.34 GB
(B's guard acts above 12.84 GB); with the final run of p9.34830 on y2's core about 10.8 GB.  B's guard stops the y parts
before the final run |
| y6 | 96, 102, ..., 144 | here, when part y1 ends (about 17:15 UTC; from 13:25 UTC: the cores and memory freed by x1/x2 go to p9.131054 first, and C's part of 1-90 ends later than y6 even so) |

y1's setup ended at 11:41:22 UTC (about 9 min, VmHWM 1688 MB): its header is "H 149 3409703", the same as C's, and its
key file (4698 bytes, sha256-16 7d7a8281d493b313) has the same keys as C's checkpoint for Borel subgroups 1-22.  Helper
B started y2 at 11:37:13 UTC (a new detached worktree at 279d18e6, launch_y.sh `3c00416d25592893` checked, -o 2500m).  Its setup
ended at 11:45:42 UTC (about 8.5 min, RSS 1733 MB), with the same header "H 149 3409703" and the same key file
(7d7a8281d493b313) as y1 (B's message of 11:46 UTC).

At the end merge_ckpt.py --keys joins C's checkpoint and the part checkpoints, and a last normal run (setup about 10
min) writes the result.

C's message of 13:14 UTC: C's run of 42162 had E 1-38 at 13:10 UTC; Borel subgroup 36 (|Out_F(S)| = 4) took
1875503 ms, so this group too has single slow Borel subgroups among the fast ones.  (Part x5 of p9.34830 at C had E 89,
15 of 23; Borel subgroup 83, |Out_F(S)| = 8, took 960828 ms.)

## Use for p9.131054 (25 December 2026)

p9.131054 (parent 2187#9106; 3'-part of |Aut(S)| 512) is one of the 13 survivors of helper C's rerun of units 188-190
(`data/helpers/p9_batches.md`) whose Stage 2 did not end within the limits of C's batch processes.  It has 1816 Borel
subgroups.  C's only run (08:46:52-09:41 UTC, stopped by the 3600 s limit) has Borel subgroups 1-38 in its
checkpoint (header "H 1816 642961271"; setup 436124 ms; |Out_F(S)| 1, 2 and 4; all with 0 systems; 2728720 ms in all,
of which Borel subgroups 31 and 32, both with |Out_F(S)| = 4, took 1328974 and 1369548 ms, the other 36 between 0.1
and 26 s).  Copy: `data/helpers/p9h_hold/c_ckpts_1255.txt` (the 13 checkpoints of C's snapshot of 12:55 UTC, 606
lines, sha256-16 9cbd977859f1f820).  C gave the group to this session at 12:51 UTC (a "held" line in its
`logs/stage2_unfinished.txt`).  Other parents with as many Borel subgroups end in minutes (p9.118474: 1400 Borel
subgroups, 372 s in all), so the cost is the time of single Borel subgroups in this parent, not their number.

- **Parts w1-w8** (`p9_131054/launch_w.sh`, -o 3500m, timeout 72 h) take 39-1816, interleaved by 8: part wj has
  38 + j, 46 + j, ... (222 or 223 Borel subgroups each), so that each part meets all orders of Out_F(S).
- **Memory:** w1's first run here (from 14:40:54 UTC) stopped at 14:53:46 UTC in the setup, with "reached the pre-set
  memory limit (setup of stage2.g, U-test attempt)" after FS38_LayerClosures (Out(P) through a representation of
  degree 3240 instead of 6552); its output is kept as `run_w1_try1.out` and `stage2_p9.131054_partw1_try1.log`.  C's
  batch run had passed the setup under -o 4g, so the default of launch_w.sh is 4500m since 14:57 UTC (sha256-16
  b6731852188d3b10), and w1 ran again from 14:56:40 UTC with -o 4500m.  It stopped in the same way at 15:08:57 UTC
  (`run_w1_try2.out`), about 1.5 min after the FS38_LayerClosures line.  A third run without the U-test attempt
  (UTEST=0 in launch_w.sh, that is FS39_USE_UTEST := false; 15:12:00-15:24:38 UTC, `run_w1_try3.out`) reached
  -o 4500m as well, so the memory goes to the setup itself, not to the U-test.  Part u1 of p9.131080, with the same
  Out(P) of degree 3240 and the same FS38_LayerClosures line, passed this point with 1.8 GB; the 3'-part of
  |Aut(S)| is 512 for p9.131054 and 128 for p9.131080.  So w1 runs with C's settings and -o 8g from 15:24:58 UTC,
  with its memory sampled every 20 s, to find the size of the setup.  Helper A holds w3 (message of 15:12 UTC).
  Helper A ran w3 at -o 4500m from 14:58:06 UTC (stopped at 15:11:49 UTC in the same way; `run_w3_try1.out` at A) and
  then at -o 6g from 15:13:46 UTC with the default settings (U-test on): the setup ended at 15:30:58 UTC with C's
  header "H 1816 642961271" (setup 1028354 ms; RSS 5529108 kB after the setup, also the peak; the U-test did not
  hold; automizer candidates: order 6561 3 classes, order 2187 none (|G| = 134068444202678083338240 too large for the
  enumeration), order 729 311 classes; keys file 1817 lines, 62486 bytes, sha256-16 6582fb2445ce64df).  |Out_F(S)|
  over the 1816 Borel subgroups: 1 once, 2 17 times, 4 87, 8 238, 16 420, 32 472, 64 370, 128 179, 256 31, 512 once.
  So the setup needs about 5.3 GiB; the default of launch_w.sh is 6g since 15:37 UTC (sha256-16 4aed58e6bb3a3972),
  and A's 6g run stays as part w3.
  The container of this session restarted at about 15:31 UTC, with this run still in its setup (RSS 408 MB at
  15:30:40 UTC; `run_w1_try4.out`); w1 started again at 15:32:03 UTC with -o 8g.  Parts u1 of p9.131080 and y1 of
  p9.42162 were started again at the same time and resume from their checkpoints.
- **Placement:** w1 here when the first of the parts x1/x2 of p9.34830 ends (alone: the other x part still holds about
  5 GB, and the memory of the session must stay below 13.35 GiB), w2 when the second
  ends (about 15:30 UTC; waiting script `after_x12g.sh` in the scratch directory, from 13:25 UTC); the others as cores
  free up here
  and at the helpers.  The first parts show the times for the larger orders of Out_F(S); the number of parts in use
  is chosen from them.
- **w3 at helper A** from about 14:50 UTC, on the core that part x6 of p9.34830 frees (message of 13:20 UTC).  A's
  tree (a git archive of 682ef1cf; between it and af4e5219 nothing read by Stage 2 changed, A checked) has the same
  run_part.g and stamp.py; A has copied launch_w.sh (sha256-16 138b0ec03164c037, A's message of 13:22 UTC) and
  sends the #PART and H lines, the setup time and RSS, the sha256-16 of its keys file (compared with that of w1
  here) and then its B lines.  data/aut/p9.txt has no line for 131054, so each run computes Aut(S) with autpgrp; the
  header check covers this.
- **Checks:** each part checkpoint must have C's header, and its key file the keys of C's B lines for 1-38; at the
  end merge_ckpt.py --keys joins C's checkpoint and the part checkpoints, and a last normal run writes the result.

## Use for p9.131075 (25 December 2026)

p9.131075 (parent 2187#9106; 3'-part of |Aut(S)| 128) is another of the 13 survivors of helper C's rerun of units
188-190.  It has 746 Borel subgroups.  C's run in a p9h batch process (stopped by the 3600 s limit of that process)
has Borel subgroups 1-93 in its checkpoint (header "H 746 100303718"; setup 662 s; |Out_F(S)| 1, 2 and 4; all with
0 systems; 2034118 ms in all, of which Borel subgroups 47, 65 and 72 took 787, 598 and 584 s, the others less than
60 s; copy in `data/helpers/p9h_hold/c_ckpts_1255.txt`).  C holds it for this session since 13:06 UTC.

- **Parts v1-v8** (`p9_131075/launch_v.sh`, -o 3500m, timeout 72 h; sha256-16 393f30497f6fa747) take 94-746,
  interleaved by 8: part vj has 93 + j, 101 + j, ... (81 or 82 Borel subgroups; the union is exactly 94-746,
  checked).  Code: the line of p9.131075 in data/groups/p9.txt (sha256-16 with its newline e9595a339d157824).
- **Placement:** after the parts of p9.131054 that have started, as cores free up here and at the helpers; the times
  of the first parts of p9.131054 for |Out_F(S)| of 8 and more decide the order.
- **Checks and end:** as for p9.131054 (header, keys of 1-93 against C's B lines, merge_ckpt.py --keys, last normal
  run).

## Use for p9.131080 (25 December 2026)

p9.131080 (parent 2187#9106; 3'-part of |Aut(S)| 128) is another of the survivors of helper C's rerun of units 188-190.
It has 238 Borel subgroups.  C's run in a p9h batch process (stopped by the 3600 s limit of that process at 13:21 UTC)
has Borel subgroups 1-25 in its checkpoint (header "H 238 9152939"; setup 1195 s; |Out_F(S)| 1, 2 and 4; all with 0
systems; 16 and 25 took 1192986 and 976442 ms, the others less than 17 s; 51 lines, sha256-16 1745905bf9202624,
checked, copy in `data/helpers/p9h_hold/c_ckpt_131080_1318.txt`; its first 31 lines are those of the snapshot of
12:55 UTC).  The other 213 have |Out_F(S)| from 4 to 128 (C's messages of 14:03 and 14:09 UTC).  C asked at
14:03 UTC whether to split it; it is held for this session since 14:09 UTC.

- **Parts u1-u4** (`p9_131080/launch_u.sh`, -o 3500m by default, timeout 72 h; sha256-16 28a17e21f0deae94) take
  26-238, interleaved by 4: part uj has 25 + j, 29 + j, ... (u1 54 Borel subgroups, u2-u4 53; the union is exactly
  26-238, checked).  (First written at 14:08 UTC for 16-238, from C's snapshot of 12:55 UTC; changed at 14:11 UTC,
  before any part started.)  Memory: C's batch process had VmRSS 1725 MB after the setup (in Borel 16).  Code: the line of p9.131080 in data/groups/p9.txt (sha256-16 with its newline ba58118635c7535e).
- **Placement:** with the parts of p9.131054 and p9.131075, as cores free up here and at the helpers (helper B from
  about 18:00 UTC).
- **u1 here from 15:16:56 UTC** (started by `slot2.sh` of `after_x12g.sh` on the core of part x2 of p9.34830, in place
  of part w2 of p9.131054, whose setup needs more than -o 4500m); RSS 1.8 GB at 15:24 UTC, past the
  FS38_LayerClosures line, Borel subgroups with |Out_F(S)| = 4 from 15:22:55 UTC.  Checked at 15:27 UTC: its header is
  C's "H 238 9152939", and the keys of 1-25 in its keys file (238 lines, sha256-16 3a4d27b647c1101e) are those of C's
  B lines.
- **Checks and end:** as for p9.131054 (header, keys of 1-25 against C's B lines, merge_ckpt.py --keys, last normal
  run).

## The last normal run of a split group: final.sh (25 December 2026)

`final.sh FAM ID CODE JOINED SHA16` checks the sha256-16 of the joined checkpoint, keeps a differing
`logs/stage2_<label>_ckpt.txt` as `.bak.<time>`, copies the joined checkpoint there and runs `FS39_RunStage2` through
`final.g` (after `run_part.g`, so with `scripts/stage2_wq.g` as the parts).  The code given is put in the family list
when the session has no line for the group (the helper sessions' `data/groups/p9.txt` does not have every group).
Test (`test_final/`): the checkpoint of the normal run of p9.86661 under the test label tst.86661 gave "10 Borel
subgroups, 10 of them in the checkpoint", the same two systems and the same systems file up to the label.

## p9.34830 joined (25 December 2026, 17:00 UTC)

Part x5 (helper C) ended at 16:29:02 UTC with 23 of 23 Borel subgroups and 0 systems (checkpoint 47 lines, 634 bytes,
sha256-16 dc39a72115d9bab0, checked; `p9_34830/stage2_p9.34830_partx5_ckpt.txt`; key file unchanged).
`merge_ckpt.py --keys` (key files of m1, m1w, x1, x2, x3, x4, x6, all 65ee3b819c21aae0) over the checkpoints of m1w,
r1 and x1-x6: all headers "H 149 3420009", 112 in r1 and x4 with the same result, union 149 of 149 Borel subgroups,
0 systems, none missing, 37.7 h in all.  Joined checkpoint `p9_34830/stage2_p9.34830_merged_ckpt.txt` (299 lines,
4143 bytes, sha256-16 c811e9d5afac515b).  The last normal run goes to helper B (final.sh, -o 8g).

**Result.**  Helper B's last normal run (final.sh, in a new worktree at 20385bf3 with the expected sha256-16 of
final.sh, final.g, run_part.g, stage2.g and stage2_wq.g) started at 17:08:51 UTC and ended at 17:16:28 UTC: setup
451907 ms, "149 Borel subgroups, 149 of them in the checkpoint", 0 fusion systems, not INCOMPLETE, no error.  The
classes of automizer candidates (3 of order 6561, 0 of order 2187 by the transvection rule, 311 of order 729) are those
of the setups of x3 and x4, and the checkpoint was byte for byte the joined one after the run.  Result line
`p9.34830;0;136304510;` (the time is the sum over the checkpoint), in `logs/stage2_p9.34830_result.log`; the log in
`logs/stage2_p9.34830.log`, the joined checkpoint as `logs/stage2_p9.34830_ckpt.txt`, and B's output as
`p9_34830/run_final.out` (7861 bytes, sha256-16 d92d045999887ca0; all checked here).  **p9.34830 has 0 saturated
fusion systems with O_3(F) = 1, complete.**

## p9.42162: part y1 done, y6 started (25 December 2026)

y1 (here) ended at 16:59:43 UTC: 10 of 10, 0 systems (the Borel subgroups with |Out_F(S)| = 16 took 1571-2824 s
each, except 109 with less than a second; 139 and 145, with 32, took 2217 and 2436 s).  y2 (helper B) ended at 16:05:25 UTC: 10 of 10, 0
systems (checkpoint at B: 21 lines, 332 bytes, sha256-16 0f85f56c2bda390d; B sends it).  y6 started here at
17:00:19 UTC (`after_y1.sh`).

y2's whole checkpoint came from helper B at 17:10 UTC (332 bytes, 0f85f56c2bda390d, checked;
`p9_42162/stage2_p9.42162_party2_ckpt.txt`).  y3 (helper B) ended at 18:05:32 UTC: 10 of 10, 0 systems, "incomplete
false", 15546023 ms; its whole checkpoint (325 bytes, b3bdf8944369f053, checked; header "H 149 3409703" as y1, y2 and
y6) is `p9_42162/stage2_p9.42162_party3_ckpt.txt`.  B's key file of the y parts is 7d7a8281d493b313, the same as
that of y1 and y6 here.  At 18:06 UTC y4 had 7 and y5 8 of their 10 Borel subgroups (B), and y6 1 of 9 (here).

## p9.131054: parts e1-e8 with the candidates of `scripts/e7gen.g` (25 December 2026)

The class E = 3^7 now gets the 467 candidates of the cache `validation/p9_131054_e7/cands_cache.g` (sha256-16
d1a5cba5bef11acd; `validation/p9_131054_e7/notes.md`).  Part e1 started here at 17:52:08 UTC.  Its setup ended
at 18:12:20 UTC with RSS 5469364 kB and these counts of classes of automizer candidates:
* order 6561: 3;
* order 2187: 467;
* order 729: 311.
The header is "#PART H 1816 642961271: 1816 Borel subgroups; this part has 227 of them". The key file is 62486 bytes
with sha256-16 6582fb2445ce64df. Both are byte for byte those of the stopped part w1, so the Borel list did not
change.  The first Borel subgroups took 0.1-26 s each.  The earlier runs (C's Borel subgroups 1-38, w1) show that a
few of those with |Out_F(S)| = 4 take 13-23 minutes.

Parts e2 (helper A, from 18:14:45 UTC) and e3 (helper B, from 18:14:30 UTC) run in trees at 7e37f81b. Part e4 goes
to helper C when p9.131082 ends there.  The parts e5-e8 start as cores become free.  Each part's header and key
file must be those of e1.

## Setups at about 2 GB: `scripts/small_complements.g` (25 December 2026, 21:05 UTC)

The setups of the parts of p9.131054 (e) and p9.131075 (v) peaked at 5.3-5.5 million kB (v1 of p9.131075 failed at
-o 3500m and -o 4g).  Helper B found the step: ComplementClassesRepresentatives( N, C ) at the end of the package's
FS_ComplementsThroughPPrimeCore, with N (order 9720) and C (order 81) on the 77760 points of Out(P).  B's file
`scripts/small_complements.g` (sha256-16 e7b8ccc0c5820409) computes the same classes through a faithful action of N
on a few of its orbits (720 points).  The argument and B's checks are in `validation/small_complements/notes.md`.
With it, B's complete setups at -o 3500m peaked at 2003640 kB (p9.131054, with `e7hook.g`) and 2119892 kB
(p9.131075), with the same headers, key files and B lines as before.

* **Launchers:** `p9_131054/launch_ec.sh` (sha256-16 5005261c5b0d8bdf) and `p9_131075/launch_vc.sh` (8beb113dbeccd370)
  are launch_e.sh and launch_v.sh with the file read after `run_part.g` and -o 3500m.  A part that started without
  the file can go on from its checkpoint with the new launcher, since the header and the keys are the same:
  FS39_PartRun checks both and stops with "#PART ERROR" otherwise.
* **Here:**
  * e5 started at 21:01:29 UTC with launch_ec.sh.
  * e1 is restarted with launch_ec.sh right after its next E line (stopped by PID after a check of its last line), to
    free about 3.4 GB.
  * e6 starts when part y6 of p9.42162 ends, and v1 of p9.131075 when u1 of p9.131080 ends.  Each waits for at least
    2.8 GB of free memory.
* **Helpers:** e7 and e8, then v2-v8, as their cores become free.  Their parts e2-e4 are restarted with the file
  after an E line where the memory is needed.
* **e5 setup (here):** done at 21:14:29 UTC (13 minutes):
  * "small_complements.g: 1 classes of complements of C (order 81) in N (order 9720) through 720 of the 77760 points
    (480 ms)";
  * 3, 467 and 311 classes of automizer candidates; "#PART H 1816 642961271";
  * key file 62486 bytes, `6582fb2445ce64df`, as e1;
  * VmHWM 2030724 kB (e1 without the file: 5469364 kB).

## p9.42162: parts y1-y6 done (25 December 2026, 21:16 UTC)

Part y6 (here) ended at 21:16:37 UTC: "0 systems in its Borel subgroups, incomplete false", 15308725 ms. Borel
subgroup 144 (|Out_F(S)| 32) took 2044899 ms.  Its checkpoint has 300 bytes, sha256-16 `37a82b83be1f0f25`, 9 B lines.
All six y parts have the header "H 149 3409703" and together cover Borel subgroups 91-149, all with 0 systems:

| part | E lines | sha256-16 |
|---|---|---|
| y1 | 10 | 4cca4379af2659bd |
| y2 | 10 | 0f85f56c2bda390d |
| y3 | 10 | b3bdf8944369f053 |
| y4 | 10 | ce863f704591c88b |
| y5 | 10 | b17ab90f1f821794 |
| y6 | 9 | 37a82b83be1f0f25 |

Next: helper C's Borel subgroups 1-90, then merge_ckpt.py --keys and final.sh.  Part e6 of p9.131054 took the core
of y6 at 21:16:48 UTC, by `chain_after.sh`, with launch_ec.sh.
* **e6 setup (here, from 21:16:48 UTC):** done at 21:30:49 UTC; 3, 467 and 311 classes; "#PART H 1816 642961271"; key
  file `6582fb2445ce64df`; VmHWM 2029636 kB.
* **e1 restarted (here):** stopped by PID at 21:29:23 UTC, right after "E 249" (32 E lines; the last line checked
  while the process was stopped).  Started again with launch_ec.sh at 21:29:27 UTC from its checkpoint.
* **e1 resumed (here):** setup with the file done at 21:44:48 UTC: "#PART H 1816 642961271 ... (32 already in its
  checkpoint)", key file `6582fb2445ce64df` (62486 bytes, rewritten by the new run, unchanged), VmHWM 2080892 kB.
  Memory here at 21:45 UTC: e1, e5 and e6 at about 2.0-2.1 GB each, u1 at 1.8 GB.
* **e2 resumed (helper A):** stopped at 21:25:08 UTC right after E 194 (25 E lines), launch_ec.sh from 21:25:09 UTC in
  A's tree; setup done at 21:39:50 UTC (872623 ms): "(25 already in its checkpoint)", 3/467/311, key file
  `6582fb2445ce64df`, VmHWM 2017300 kB (before 5470784 kB).
* **e4 resumed (helper C):** stopped at 21:23:48 UTC right after E 84 (11 E lines; checkpoint 281 bytes,
  `07652e510027ad40`; the first run's part log kept as `stage2_p9.131054_parte4_try1.log`), launch_ec.sh from
  21:23:48 UTC in C's tree (7e37f81b plus the two files of c4831468); setup done at 21:37:49 UTC (830763 ms):
  "(11 already in its checkpoint)", 3/467/311, key file `6582fb2445ce64df` (byte-identical to the first run's),
  VmHWM 2076780 kB (before 5474956 kB).

## p9.42162: final run, 0 systems (26 December 2026, 01:20 UTC)

Helper C's normal run stopped after E 90 (Borel subgroups 1-90, 0 systems; checkpoint 2296 bytes, sha256-16
`398d5e36df831fde`, `data/helpers/wq6_hold/c_ckpt_42162_1to90.txt`, header "H 149 3409703").  `merge_ckpt.py` joined it
with the parts y1-y6 (key files of y1 and y6 equal, 149 keys) into `p9_42162/joined.txt`: 149 of 149 blocks, 0 systems,
sha256-16 `294aa3cfd4ad66cd`.  `final.sh p9 42162 ... p9_42162/joined.txt 294aa3cfd4ad66cd` (MEM 3g) ran from
01:10:32 to 01:20:54 UTC.  The log line is "# 149 Borel subgroups, 149 of them in the checkpoint (setup 516463 ms)", so
no Borel subgroup was computed again.  Result: `p9.42162;0;148415535;` (sha256-16 `72ee3b478ff1277c`), complete, 0
systems.  The checkpoint in `logs/` is the joined file (same sha256-16).

## p9.131054: final run, 0 systems (26 December 2026, 02:37 UTC)

* Joined checkpoint (`validation/wquot6/p9_131054/joined.txt`, sha256-16 b810b4a59813d121): helper B's whole run t6e
  with wquot6.g (1815 of the 1816 Borel subgroups; `data/helpers/wq6_hold/b_t6e_ckpt_131054.txt`) and the old parts
  e1-e7 (202 blocks, all also in t6e with the same result).  merge_ckpt.py checked the key files of e1, e5 and e6.
* Final run here (`final_x.sh`, -o 7g; read in the order run_part.g, e7hook.g, small_complements.g, wquot6.g,
  final.g, as in t6e), 02:04:50-02:34:08 UTC:
  * the log has "# 1816 Borel subgroups, 1815 of them in the checkpoint (setup 817895 ms)";
  * Borel 1816 (|Out_F(S)| = 512, 4 B-classes of proto-essential subgroups of orders 6561, 2187, 729, 729):
    "a subgroup of order 9 is normal in every system with these candidates: Borel skipped", 0 systems (340134 ms);
  * result `p9.131054;0;11544463;` (sha256-16 77bc575342a0b6a0); the log ends with "# 0 fusion systems
    (11544463 ms); systems rejected only by the complete saturation test in this run: 0" and DONE;
  * the checkpoint in logs/ has all 1816 blocks (sha256-16 ba37545d3c20551a).
* t6e had stopped at its -o 6g limit in Borel 1816.  Here the process reached 6.72 GB at the start of that Borel
  (02:33 UTC) and stayed under the 7g limit.

## p9.131057 and p9.131055: final runs, 0 systems (26 December 2026, 03:37 UTC)

Both final runs were started with `final_x.sh` and `EXTRA="scripts/small_complements.g
validation/q425_trivial_borel/wquot6.g"`, so the read order is run_part.g, small_complements.g, wquot6.g, final.g.

* p9.131057 (code 80544408544612410420082877733768987133087488, MEM 4g, 02:40:25-03:31:51 UTC):
  * Joined checkpoint `validation/wquot6/p9_131057/joined.txt` (`39733469a4826970`): helper A's run (1-17) and the
    parts a1, a2 (A) and a3 (C), 34 of 34 Borel subgroups, all 0 systems.  The part key files are all 5ee8a3a6c71bb45c.
  * The log has "# 34 Borel subgroups, 34 of them in the checkpoint (setup 1964565 ms)".
  * Result `p9.131057;0;8782800;` (`7bbe5ee1f7a4131a`); the log ends with "# 0 fusion systems (8782800 ms); systems
    rejected only by the complete saturation test in this run: 0" and DONE.
  * The checkpoint in logs/ is the joined file, unchanged (`39733469a4826970`).
* p9.131055 (code 3069202852670459064760930876675723888384, MEM 3g, 03:16:19-03:33:04 UTC):
  * Joined checkpoint `validation/wquot6/p9_131055/joined.txt` (`a06c48b274b5283d`): helper B's whole run (1-59), the
    parts m1, m3a (A), m2 (B) and m3b (C), 118 of 118 Borel subgroups, all 0 systems; merge_ckpt.py checked the
    helpers' key file (`keys_helpers.txt`, 3178fec3c409091e).
  * The log has "# 118 Borel subgroups, 118 of them in the checkpoint (setup 636684 ms)".
  * Result `p9.131055;0;13917270;` (`b897a58ea971a1e5`); the log ends with "# 0 fusion systems (13917270 ms); systems
    rejected only by the complete saturation test in this run: 0" and DONE.
  * The checkpoint in logs/ is the joined file, unchanged (`a06c48b274b5283d`).

## p9.128146: final run, 0 systems (26 December 2026, 03:56 UTC)

The final run used `final_x.sh` with `EXTRA="scripts/small_complements.g validation/q425_trivial_borel/wquot6.g"`, MEM 3g,
from 03:52:09 to 03:54:31 UTC (code 103953559280657325663364120740112129).

* Joined checkpoint `validation/wquot6/p9_128146/joined.txt` (`ff6572b6a781f94b`, 67 blocks, 1706 bytes).  It joins ten
  checkpoints with header H 67 609069, all Borel subgroups 0 systems:
  * helper B's whole run, 1-54 (`b_ckpt_128146_main1to54.txt`, d2c793db0f353c9b);
  * the parts k3b (B: 55, 59, 63, 67), k4b (here: 56, 60, 64), k1b (A: 57, 61, 65), k2b (A: 58, 62, 66), k4c (A: 60, 64)
    and k3c (C: 63, stopped in Borel 67);
  * the earlier parts k1, k2 (C: 21; 22, 26, 30) and k4 (here: 24, 28, ..., 48).
* The helpers' parts were sent as gzip/base64 and checked against their sha256-16 (files in `data/helpers/wq6_hold/`).
  The key files of the parts are all 4c80ed4c85a12800; merge_ckpt.py found the same 67 keys in both key files given.
* 14 Borel subgroups are in two checkpoints; each pair has the same result.
* The log has "# 67 Borel subgroups, 67 of them in the checkpoint (setup 137802 ms)".
* Result `p9.128146;0;22209165;` (`6b5b5ede8792ce3a`).  The log (`cd79e53347d9bb3b`) ends with "# 0 fusion systems
  (22209165 ms); systems rejected only by the complete saturation test in this run: 0" and DONE.
* The checkpoint in logs/ is the joined file, unchanged.

With this, p9.131056 is the last open p9 group.

## p9.131056: final run started early (26 December 2026, 05:09 UTC)

Code 3068994950833956577073022335860921075456, header H 78 860394, part key files cc241260f1e7c6b0 (79 lines, 2377
bytes; the same at helpers A, B and C).

* The whole run here (`run_whole.sh`, from 00:48 UTC, MEM 4g) had Borel subgroups 1-31 in its checkpoint, all 0 systems,
  when it was stopped at 05:09:39 (PID checked).  Its checkpoint is kept as
  `validation/wquot6/p9_131056/whole_ckpt_1to31.txt` (`6a8cbadd6aaf3a20`); its #WQ6 counters were not printed.
* Helper B's parts n2 (17, 22, ..., 77) and n3 (18, 23, ..., 78) ended at 05:04:12 and 05:07:04, 13 Borel subgroups each,
  0 systems (`data/helpers/wq6_hold/b_ckpt_131056_partn2.txt`, `61ba47d09640b4c2`; `..._partn3.txt`, `96253de7089b4cc3`;
  #WQ6: n2 calls 7460, listed 938, kept 1360, skipped 6522, step 1 not usable in 24 of 24; n3 calls 7762, listed 819,
  kept 1107, skipped 6943, step 1 not usable in 25 of 25).
* First joined checkpoint `validation/wquot6/p9_131056/joined.txt` (`d1698b719a98102a`, 51 of 78 blocks, 0 systems):
  the whole run and n2, n3; the 6 Borel subgroups in two of them have the same result.  Missing: 34-36, 39-41, 44-46,
  49-51, 54-56, 59-61, 64-66, 69-71, 74-76, all in helper A's part n1 (16, 21, ..., 76) and helper C's parts n4
  (19, 24, ..., 74) and n5 (20, 25, ..., 75).
* `final_x.sh` (EXTRA small_complements.g and wquot6.g, MEM 4g) started at 05:09:50 from this file.  The run reads
  its checkpoint only after the setup (scripts/stage2.g, line 416; about 90 min here), so the checkpoint in logs/ is
  replaced by the complete joined file (n1, n4, n5 added, with merge_ckpt.py --keys) as soon as it exists, before the
  setup ends.  The log line "# 78 Borel subgroups, m of them in the checkpoint" shows how many were used; Borel
  subgroups not in the file at that time are computed by the final run itself.
* The parts t1, t2, t3 here and m1-m3 at helper A run on as insurance.
* Helper A's part n1 (16, 21, ..., 76) ended at 05:12:31, 13 Borel subgroups, 0 systems
  (`data/helpers/wq6_hold/a_ckpt_131056_partn1.txt`, `77811c454221477f`; #WQ6 calls 5906, listed 817, kept 1075, skipped
  5089, step 1 not usable in 19 of 19).  Its key file is `data/helpers/wq6_hold/keys_131056.txt` (`cc241260f1e7c6b0`).
  Second joined checkpoint (merge_ckpt.py --keys, all blocks with the keys of the key file): `joined.txt`
  (`3337b111e203e879`, 60 of 78 blocks, 0 systems; the first one is kept as `joined.txt.bak.20261226T051417Z`).  It was
  put in place of logs/stage2_p9.131056_ckpt.txt at 05:14 UTC (copy and os.replace; the log of the final run had no line
  "... in the checkpoint" yet).  Missing: 34-35, 39-40, 44-45, 49-50, 54-55, 59-60, 64-65, 69-70, 74-75 (helper C's
  n4 and n5; at 05:12 n4 had 19-44 and n5 20-35 done, all 0 systems).
* Helper C's part n4 (19, 24, ..., 74) ended at 05:20:21, 12 Borel subgroups, 0 systems
  (`data/helpers/wq6_hold/c_ckpt_131056_partn4.txt`, `17502d323b9caf1b`; #WQ6 calls 6528, listed 1080, kept 1395, skipped
  5448, step 1 not usable in 21 of 21).  Third joined checkpoint `joined.txt` (`c5bf95df3a00d04c`, 69 of 78 blocks,
  0 systems; merge_ckpt.py with the helpers' key file and the key file of part t1 here, the same 78 keys), put in place
  of the final run's checkpoint at 05:21 UTC (no line "... in the checkpoint" in the log yet).  Missing: 35, 40, 45, 50,
  55, 60, 65, 70, 75 (helper C's part n5).
* Fourth joined checkpoint (`957c2e8a0ababb94`, 71 of 78 blocks, 0 systems): the checkpoints of the local parts
  t1 (61, 63, ..., 73), t2 (62, ..., 70) and t3 (36-39), copied at 05:29 UTC, merged with the key files of the helpers
  and of t1 and t2 (all the same 78 keys); they add 65 and 70, and the 14 Borel subgroups they share with the helper
  parts have the same result in both.  Put in place of the final run's checkpoint at 05:29 UTC (no line "... in the
  checkpoint" in the log yet).  Missing: 35, 40, 45, 50, 55, 60, 75 (helper C's part n5; 40 and 45 also in t3, 75 in t1,
  50, 55, 60 and 75 in helper A's parts m1-m3).
* Helper A's part m2 (47, 50, 53, 56, 59, 72, 75, 78) ended at 05:29:20, 0 systems
  (`data/helpers/wq6_hold/a_ckpt_131056_partm2.txt`, `a79ecc151e3347bf`; #WQ6 calls 3720, listed 420, kept 642, skipped
  3300, step 1 not usable in 12 of 12).  Fifth joined checkpoint (`b922a2c967670547`, 73 of 78 blocks, 0 systems; m2
  adds 50 and 75, its other six Borel subgroups have the same result as before), put in place of the final run's
  checkpoint at 05:31 UTC (no line "... in the checkpoint" in the log yet).  Missing: 35, 40, 45, 55, 60 (all in helper
  C's part n5; 40 and 45 also in t3, 55 in helper A's part m1, 60 in m3).
* Helper A's parts m1 (46, 49, 52, 55, 58, 71, 74, 77; ended 05:30:27; `a_ckpt_131056_partm1.txt`, `2df534487d0dde6e`;
  #WQ6 calls 4660, listed 437, kept 732, skipped 4223, step 1 not usable in 15 of 15) and m3 (48, 51, 54, 57, 60, 73,
  76; ended 05:31:56; `a_ckpt_131056_partm3.txt`, `ec2155f9c7033336`; #WQ6 calls 4974, listed 508, kept 757, skipped
  4466, step 1 not usable in 16 of 16), both 0 systems, the same key file.  Sixth joined checkpoint
  (`1da4f63408357438`, 75 of 78 blocks, 0 systems; m1 and m3 add 55 and 60, their other 13 Borel subgroups have the same
  result as before), put in place of the final run's checkpoint at 05:35 UTC (no line "... in the checkpoint" in the
  log yet).  Missing: 35, 40, 45 (helper C's part n5, which has 35 already; 40 and 45 also in t3).
* Helper C's part n5 (20, 25, ..., 75) ended at 05:37:46, 12 Borel subgroups, 0 systems
  (`data/helpers/wq6_hold/c_ckpt_131056_partn5.txt`, `f4640dd22e1c10f7`; #WQ6 calls 6839, listed 1310, kept 1694,
  skipped 5529, step 1 not usable in 22 of 22).  Seventh and complete joined checkpoint `joined.txt`
  (`5ae91f5aaee407d6`, 78 of 78 blocks, 0 systems, none incomplete; n5 adds 35, 40 and 45, its other nine Borel
  subgroups have the same result as before), put in place of the final run's checkpoint at 05:39 UTC (no line "... in
  the checkpoint" in the log yet).  The local parts t1 (61, 63, ..., 77; ended 05:35:50; #WQ6 calls 5278, listed 344,
  kept 536, skipped 4934) and t2 (62, ..., 78; ended 05:35:44; #WQ6 calls 5581, listed 334, kept 548, skipped 5247)
  also have 0 systems; merged into the complete checkpoint they change nothing (all 18 Borel subgroups with the same
  result).  54 of the 78 Borel subgroups (16-31, 36-40, 46-78) have now been computed at least twice, by different
  parts, with the same result (t3 had 36-40 at 05:39 UTC); part t3 still runs on 41-45 as a further cross-check.
* Part t3 here (Borel subgroups 36-45) ended at 05:58:02 UTC: "#PART p9.131056 part t3: 0 systems in its Borel
  subgroups, incomplete false, 7302284 ms"; #WQ6: 4354 calls, 829 listed, 979 kept, 3525 skipped, step 1 not usable in
  14 of 14 (checkpoint `b7f77326b950d87f`, keys `cc241260f1e7c6b0` as in the other parts).  merge_ckpt.py of
  joined.txt with this checkpoint gives a file identical to joined.txt, every one of the ten Borel subgroups "with the
  same result".  So 59 of the 78 Borel subgroups (16-31 and 36-78) have been computed at least twice, by different
  parts, with the same result; 1-15 and 32-35 once (1-15 in the whole run here, 32 and 33 in helper B's parts n2
  and n3, 34 and 35 in helper C's parts n4 and n5).
* **Final run (06:38 UTC): p9.131056 has 0 systems.**  It ended its setup at 06:38:01 (5273585 ms) and read the
  joined checkpoint: "# 78 Borel subgroups, 78 of them in the checkpoint", "# 0 fusion systems (17580597 ms)", result
  line `p9.131056;0;17580597;` (`logs/stage2_p9.131056_result.log`, `71d7302a0912e9fc`; log `7582584c1391edaf`;
  checkpoint unchanged, `5ae91f5aaee407d6`; output `validation/wquot6/p9_131056/run_final.out`, `363909c17d8443e2`).
* The final run re-creates logs/stage2_p9.131056.log, so the per-Borel lines of the whole run are not in it; their times
  are in the B lines of `whole_ckpt_1to31.txt`.

