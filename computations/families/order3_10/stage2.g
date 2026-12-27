# Stage 2 of the pipeline ../../order39 on the groups T(b1,b2,c) of order 3^10: all saturated fusion systems F with
# O_3(F) = 1 and O^3(F) = F.
# usage: gap -q -b -o 4g -l ";../../../gap" -c 'TR := ["w0","w1","0"];' stage2.g < /dev/null
Read( "../../order39/scripts/stage2.g" );
Read( "model.g" );
Read( "../wtest.g" );
# the candidates of Stage 1a are restricted by the W-test (../wtest.g)
T10_Cheap := FS38_Cheap;;
FS38_Cheap := function( S )
    local r, n;
    r := T10_Cheap( S );
    if r.status <> "survive" then return r; fi;
    n := Length( r.cands );
    r.cands := Filtered( r.cands, c -> FSW_Test( 3, c.E, Normalizer( S, c.E ), FS38_CharList( c.E ), FS38_CoveringPairs, FS38_StabilityKernel ) );
    Print( "#I  W-test: ", Length( r.cands ), " of ", n, " candidates left, orders ", List( r.cands, c -> c.order ), "\n" );
    if Length( r.cands ) = 0 then r.status := "reject"; r.reason := "no candidate essential subgroup (W-test)"; fi;
    return r;
end;
SetInfoLevel( InfoFusionSystems, 1 );
# TR := [ b1, b2, c ] as names ("0", "w0", ..., "w7"; wi = om^i)
par := function( n ) if n = "0" then return 0*om; fi; return om^Int( n{[ 2 .. Length( n ) ]} ); end;
S := CallFuncList( Model10, List( TR, par ) );
name := Concatenation( "T(", JoinStringsWithSeparator( TR, "," ), ") of order 3^10" );
label := Concatenation( "T_", JoinStringsWithSeparator( TR, "_" ) );
res := FS39_Stage2( S, name, Concatenation( "logs/stage2_", label, ".log" ), Concatenation( "logs/stage2_", label, "_ckpt.txt" ) );
line := Concatenation( label, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
PrintTo( Concatenation( "logs/stage2_", label, "_result.log" ), "" );
FS39_AppendLine( Concatenation( "logs/stage2_", label, "_result.log" ), line );
out := OutputTextFile( Concatenation( "data/systems/", label, ".g" ), false ); SetPrintFormattingStatus( out, false );
AppendTo( out, "# the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on ", name, " (model.g): for each the description and the data of FS39_SystemData (../../order39/scripts/stage2.g)\nFS39_SYSTEMS := [\n" );
for k in [ 1 .. Length( res.data ) ] do
  AppendTo( out, "rec( desc := \"", res.descriptions[k], "\",\n     data := ", res.data[k], " ),\n" );
od;
AppendTo( out, "];\n" ); CloseStream( out );
QUIT;
