# run from order39 as:
#   gap -q -b -o 3g -l ";/home/user/fusionsystems/gap" scripts/unit1a.g -c 'LISTF := "validation/r4c3_gen/list_tail60.txt"; OUTF := "validation/r4c3_gen/retrycheck.out"; UNIT1A := "scripts/unit1a.g";' validation/r4c3_gen/retrycheck.g < /dev/null
# For each parent of LISTF (lines k;order;id;nd): the descendants by FS39_PqDescendantsSeeded (UNIT1A) with
# FS39_GenAttempt = 0 and = 1 (other seeds and first initialisation, so other retry histories); compares the counts
# with the metadata and the two lists of codes.
SetPrintFormattingStatus( "*stdout*", false );
Read( UNIT1A );
nok := 0; nbad := 0;
for line in SplitString( StringFile( LISTF ), "\n" ) do
    w := List( SplitString( line, ";" ), Int );
    if Length( w ) < 4 then continue; fi;
    res := [];
    for a in [ 0, 1 ] do
        FS39_GenAttempt := a;
        r0 := FS39_GenStats.retries; t := Runtime();
        d := FS39_PqDescendantsSeeded( w{[ 2 .. 4 ]} );
        Add( res, rec( codes := List( d, CodePcGroup ), retries := FS39_GenStats.retries - r0, ms := Runtime() - t ) );
    od;
    if Length( res[1].codes ) = w[4] and res[1].codes = res[2].codes then nok := nok + 1; s := "same"; else nbad := nbad + 1; s := "DIFFERENT"; fi;
    AppendTo( OUTF, w[1], ";", w[2], "#", w[3], ";", w[4], ";attempt 0: ", Length( res[1].codes ), " descendants, ", res[1].retries,
              " retries, ", res[1].ms, " ms;attempt 1: ", Length( res[2].codes ), " descendants, ", res[2].retries, " retries, ",
              res[2].ms, " ms;", s, "\n" );
od;
AppendTo( OUTF, "# ", nok, " parents with the same codes under both attempts and the count of the metadata, ", nbad, " otherwise\n" );
QUIT;
