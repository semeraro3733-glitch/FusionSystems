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
