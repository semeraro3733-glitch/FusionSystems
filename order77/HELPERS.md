# Order 7^7: what the helper sessions run

The rules are those of the campaign for 3^9 (`../order39/HELPERS.md`): a helper pushes nothing and opens no pull request; it sends its
results to the main session by message.

1. Get the branch `claude/magma-fusion-systems-fast-5tza3s` (a separate detached worktree is best).  GAP 4.16.1 with the wrapper
   `/usr/local/bin/gap` as in the earlier campaigns; if it is missing, `../order39/scripts/helper_restart.sh` shows how it is installed.
   The scripts use only relative paths.

2. Test (about one minute; expected output: the report below, with the same hash):

       cd order77/scripts && python3 run_stage1a.py 1716 1723 4

       ORDER77 1a 1716 1723 n=8 rejected=0+0+0 survive=8 problems=0 hash=1d45bd9dd4033919
       S 1716-1723
       E -

3. For every range FIRST LAST named by the main session, one after the other:

       python3 run_stage1a.py FIRST LAST 4

   The command can be started again after an interruption; it continues where it stopped.  A group that needs more than 15 minutes, or
   crashes twice, gets a line with the status `timeout`.  At the end the four parts are joined to
   `../data/stage1a/FIRST_LAST.txt`, and `../data/stage1a/FIRST_LAST.report` is written.

4. Send the text of the report file (four lines, the last one is a check sum) after every range.  Keep the `.txt` files: the main session
   recomputes a sample, and asks for the lines of the survivors when Stage 1b starts.  The hash in the report is the first 16 hex digits of
   the SHA-256 of the lines without the last field (the time).
