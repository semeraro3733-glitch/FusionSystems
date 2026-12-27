# known.4: a second worker for the Borel loop of Stage 2

9 December 2026.

The Stage 2 run of known.4 = Syl_3(Alt(21)) (started at about 04:53 UTC, `scripts/stage1b2_batch.g`, checkpoint
`logs/stage2_known.4_ckpt.txt`) goes through its 331 Borel subgroups in order.  By 08:20 UTC it had done 15 of them,
with 0 systems; most take seconds to a minute, but Borel subgroup 12 took 1.8 hours.  At that rate the loop needs
one or two more days.  The Borel subgroups are sorted by |Out_F(S)|: 1, then 2 (21 of them), then 4, ..., up to 64.

From 08:52 UTC a second worker goes through the list from the end:

* `rev.g` is FS39_Stage2 of `scripts/stage2.g`, copied by `mkrev.py` with four changes: it writes its own log
  (`logs/stage2_known.4_rev.log`) and checkpoint (`logs/stage2_known.4_ckpt_rev.txt`) and only reads the forward
  checkpoint; it stops if the forward checkpoint has another header (another list of Borel subgroups: the header
  holds their number and a hash of their keys); it takes the Borel subgroups from the last one down and reads the
  forward checkpoint before each one, stopping with "MET i" when the forward run already has Borel subgroup i; and
  it stops after the loop.
* `run.sh` runs it like the forward run (`FS39_RunStage1b2Batch( "known", 0, [ 4 ], ... )`, so Stage 1a and 1b
  first, 21 s), in a scheduler autogroup of its own at nice -5.  It is resumable from its checkpoint.
* The setup of the second worker found the same 331 Borel subgroups (same header) at 08:59 UTC.
* When it writes "MET i": stop the forward run, `merge.sh` (both checkpoints into the forward one, the old forward
  file kept as `logs/stage2_known.4_ckpt_fwd.txt`; it checks the headers and reports missing Borel subgroups), then
  `final.sh`, which starts the forward run again: it finds all Borel subgroups in the checkpoint and writes the log,
  `logs/stage2_known.4_result.log` and the systems file as usual.

Each Borel subgroup is handled by FS_FusionSystemsForBorel on the data of the setup alone, so the two processes
split the loop between them.  Their setups ran with different versions of `scripts/stage2.g`: the forward run
predates FS39_FLAG_CHECK_ONCE and FS39_PEC_EARLY (07:31 UTC) and `scripts/autcache.g` (08:21 UTC), which were checked
to give the same results (validation/autcache/README.md and the README log of 9 December); the identical headers
show that both found the same Borel subgroups in the same order.
