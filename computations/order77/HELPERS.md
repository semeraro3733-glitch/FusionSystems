# Order 7^7: what the helper sessions run

The rules are those of the campaign for 3^9 (`../order39/HELPERS.md`): a helper pushes nothing and opens no pull request; it sends its
results to the main session by message.

1. Get the branch `claude/magma-fusion-systems-fast-5tza3s` (a separate detached worktree is best).  GAP 4.16.1 with the wrapper
   `/usr/local/bin/gap` as in the earlier campaigns; if it is missing, `../order39/scripts/helper_restart.sh` shows how it is installed.
   The scripts use only relative paths.

2. Test (about one minute; expected output: the report below, with the same hash; version of 27 December 2026, 15:45 UTC, with the rule (R8)):

       cd computations/order77/scripts && python3 run_stage1a.py 4001 4060 4

       ORDER77 1a 4001 4060 n=60 rejected=36+20+0 survive=4 problems=0 hash=44069f6ebf71b82a
       S 4011,4031,4040,4060
       E -
       END sha=ec23a38530f227b0

3. For every range FIRST LAST named by the main session, one after the other:

       python3 run_stage1a.py FIRST LAST 4

   The command can be started again after an interruption; it continues where it stopped.  A group that needs more than 15 minutes, or
   crashes twice, gets a line with the status `timeout`.  At the end the four parts are joined to
   `../data/stage1a/FIRST_LAST.txt`, and `../data/stage1a/FIRST_LAST.report` is written.

4. Send the text of the report file (four lines, the last one is a check sum) after every range.  Keep the `.txt` files: the main session
   recomputes a sample, and asks for the lines of the survivors when Stage 1b starts.  The hash in the report is the first 16 hex digits of
   the SHA-256 of the lines without the last field (the time).

5. The rules (N1)-(N10) for the survivors of Stage 1a (`stage1n.g`).  `LIST` is a file with one number per line, or the output of Stage 1a:

       for w in 0 1 2 3; do gap -q -b -o 3g -l ";../../../gap" -c "FI := \"$LIST\"; OUTFI := \"$LIST.1n.$w\"; WORKER := $w; NWORKERS := 4;" stage1n.g < /dev/null > $LIST.run.$w 2>&1 & done; wait

   One line per group: `<number>;reject;<reason>;<ms>` or `<number>;survive;<remaining candidates>;<ms>`.  The commands can be started again after an interruption.

6. Everything was repeated with the final version of the programs: Stage 1a for all numbers (point 3; `../data/stage1a_reports.txt` has the ranges and check sums), then the rules (point 5) for the 554 groups in
   `../data/after_stage1a.txt`, and Stage 2 for 19 of the groups that are left.  Stage 1a needs about 35 seconds for each of the groups 44516, 44546, 44755 and 44956 (`scripts/ut349.g`); most other groups need a fraction of a second.
