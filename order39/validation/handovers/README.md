# Stage 2 handovers computed by the main session

## r4c4.2088408 (helper B, unit u697; 2 December 2026)

B's Stage 2 (code 790483d3, -o 6g) reached the memory limit at 03:24-03:27 UTC while forming Out(P) for the class of
order 3^7, P = 3^{1+2}_+ x 3^4 (|Out(P)| = 618880985948160 = 3^12 |GL_2(3)| |GL_4(3)|), through the smaller permutation
representation of scripts/outdata_smaller.g (degree 729 instead of 2184).  Here the same step reached 11 GB in two
minutes (`r4c4_2088408_run_smaller.g`, `r4c4_2088408_smaller.out`).  With FS39_OUTDATA_DEGREE := 100000 (the package's
own FS_OutData on the model of degree 2184; the same Out(P) up to the permutation representation, so the outcome of
Stage 2 is the same) Stage 2 finishes in 36 s: all 5 classes of proto-essential subgroups (orders 2187, 729, 729, 729,
729) have 0 classes of automizer candidates, so **0 systems** (`r4c4_2088408_run.g`, `r4c4_2088408.out`;
logs/stage2_r4c4.2088408_result.log: `r4c4.2088408;0;36319;`).  (For r4c4.6326339, with a P of the same type, the
smaller representation had degree 972 and Out(P) took about 20 s; which degree SmallerDegreePermutationRepresentation
returns varies.)
