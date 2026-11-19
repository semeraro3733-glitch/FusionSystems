##  Stage 1b and Stage 2 for one member of the 2187#9302 family given by its parameters (sample.g).
##  usage: FS39_9302Survivor( par, label )  -- writes work/r6c3_9302/<label>_1b.txt, stage2 log/result
Read( "r6c3_9302/sample.g" );
FS39_9302Survivor := function( par, label )
    local S, pre, res, line, f, r2;
    S := FS39_9302PcGroup( par );
    f := Concatenation( "work/r6c3_9302/", label );
    pre := FS39_PreFilter1b( S );
    if pre <> fail then FS39_AppendLine( Concatenation( f, "_1b.txt" ), Concatenation( label, ";reject (pre-filter);", pre ) ); return; fi;
    res := FS38_Stage1b( S );
    line := FS38_Stage1bLine( 0, res );
    FS39_AppendLine( Concatenation( f, "_1b.txt" ), Concatenation( label, ";", line ) );
    if res.status <> "survive" then return; fi;
    r2 := FS39_Stage2( S, Concatenation( "the member ", label, " of the 2187#9302 family" ), Concatenation( f, "_stage2.log" ), Concatenation( f, "_ckpt.txt" ) );
    FS39_AppendLine( Concatenation( f, "_result.txt" ), Concatenation( label, ";", String( Length( r2.descriptions ) ), ";", String( r2.time ), ";", JoinStringsWithSeparator( r2.descriptions, " | " ), ";", String( r2.incomplete ) ) );
end;
