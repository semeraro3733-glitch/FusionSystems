# Order 5^8: what the helper sessions run

The rules are those of the campaign for 3^9 (`../order39/HELPERS.md`): a helper pushes nothing and opens no pull request; it sends its
results to the main session by message.  All scripts use only relative paths; GAP 4.16.1 with the wrapper `/usr/local/bin/gap`.

The groups of order 5^8 which have to be tested (class at least 3, with an automorphism of the kind described in `THEORY.md`) are listed in
`data/lists/`: `k5`, `k6`, `k7a`, `k7b` (parents of order 5^5, 5^6, and the two halves of the parents of order 5^7).  The modes A and C are
explained in `THEORY.md`, Section 6.  Unpack a list and take one mode like this (in the directory `computations/order58/scripts`, `W` a working directory):

    xz -dc ../data/lists/k7b.txt.xz | grep ';C;' > $W/k7b_c.txt;  xz -dc ../data/lists/k7b.al.xz > $W/k7b_c.txt.al

Four stages (1n is optional), all but the last started with `run_list58.py` (see its header; every command can be started again after an interruption):

| stage | command | input |
|---|---|---|
| al: test with the automorphism | `python3 run_list58.py al $W/k7b_c.txt $W/k7b_c.sv 4 900 BFIRST BLAST` | a list; blocks of 50 entries |
| 1a: general tests | `python3 run_list58.py 1a $W/k7b_c.sv $W/k7b_c.1a 4` | the survivors of the stage al |
| 1n: general tests, then the rules (N1)-(N10) | `python3 run_list58.py 1n $W/k7b_c.sv $W/k7b_c.1n 4` | the survivors of the stage al (then the stage 1a is not needed), or the output of the stage 1a |
| 1b: general tests, rules (N1)-(N10), tests with Aut(S) | `python3 run_list58.py 1b $W/k7b_c.1a $W/k7b_c.1b 4 3600` | the survivors of the stage 1a or 1n |
| 2: enumeration of the systems | `python3 run_stage2_list58.py $W/k7b_c.1b $W/s2 4 1800` | the survivors of the stage 1b, or a file with one id per line |

At the end of a stage one report line is printed.  Send this line, and the file with the results (xz and base64, with the first 16 hex digits
of its SHA-256) if the main session asks for it.

A group can occur several times in a list (once for every class of the automorphism).  Remove the repetitions, from the output of the stage al
or from that of a later stage:

    awk -F';' '!s[$2"."$3"."$9]++' $W/k7b_c.sv > $W/k7b_c.uniq
    awk -F';' '$2=="survive" && !s[$1]++' $W/k7b_c.1a > $W/k7b_c.s1a

The rules (N1)-(N10) (`scripts/natural.g`, theory in Section 9 of `THEORY.md`) remove most of the groups that survive the stage 1a.  Since 27 December 2026, 17:29 UTC, the stage 1b applies them, too, and all stages use
the faster functions of `scripts/fast58.g`; so the survivors of the stage 1a can go directly to the stage 1b (about 5 to 60 seconds for a group).
Checks on known systems: `scripts/check_natural.g` (one run for every value of WHAT) and `scripts/check_known58.g` with `WHICH58 := "1a"` or `"1b"`; at the end there is a line `TOTAL ... failures 0 ...`.

Stage 2 writes one file `logs/stage2_<id>_result.log` for every group, the systems to `data/systems/<id>.g`, and at the end `report.txt` and `open.txt` (groups stopped
after the time limit).  Started again with a larger limit it continues the open groups.  Send `report.txt`, `open.txt` and the files in `data/systems`.

Test of the first stage (about 20 seconds on a free machine): blocks 20 to 25 of k7b, mode C, must give

    ORDER58 al k7b_c.txt blocks 20..25 entries=300 survive=34 missing_blocks=[] hash=ac3b4203a632d293

## The repetition with the final version of the programs

(Finished on 28 December 2026: `data/stage1n.txt.xz`, `data/survivors.txt`.)

`data/lists/after_al.txt.xz` contains the 6 969 groups that are left by the test with the automorphism, and the 41 further groups of `scripts/extra58.g`, one line `<id>;survive;0;0;` for each of the 7 010 groups.
The stage 1n (general tests, then the rules (N1)-(N10)) is applied to all of them.  Part I of N (I = 0, ..., N-1), in the directory `computations/order58/scripts`:

    xz -dc ../data/lists/after_al.txt.xz | awk -v n=$N -v i=$I 'NR%n==i' > $W/rep.$I
    python3 run_list58.py 1n $W/rep.$I $W/rep.$I.1n 4 3600

Send the report line and the file `rep.$I.1n` (xz, base64, with the first 16 hex digits of its SHA-256).  The groups with systems must survive, and so must 7.4145.031200000, which is excluded by Proposition 16I only.  The survivors go to the stage 1b and to the enumeration.
