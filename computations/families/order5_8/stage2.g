# Stage 2 of the pipeline ../../order57 on the groups S_b of order 5^8: all saturated fusion systems F with
# O_5(F) = 1 and O^5(F) = F.
# usage: gap -q -b -o 4g -l ";../../../gap" -c 'BB := "w";' stage2.g < /dev/null     (BB = "0", "1" or "w")
FS76_P := 5; FS76_N := 8;
LoadPackage( "FusionSystems", false );
REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/" );
FS76_DIR := Concatenation( REPO, "families/order5_8" );
FS76_OutFSDivisor := 1; FS76_UseBorelFilter := true; FS76_LazyBorels := true; FS76_PersistBorels := true;
FS76_Part := [ 0, 1 ]; if not IsBound( FS57_Seed ) then FS57_Seed := 1; fi;
Read( Concatenation( REPO, "order58/scripts/stage2_58.g" ) );     # with the look-up table for GL_6(5) and T = 5^2
Read( "lib.g" );
SetInfoLevel( InfoFusionSystems, 2 );
FS76_BorelListFile := Concatenation( "logs/stage2_b", BB, "_borels.g" );
b := rec( 0 := Zero( F25 ), 1 := One( F25 ), w := w0 ).( BB );
S := mk( b );
name := Concatenation( "S_", BB, " of order 5^8" ); label := Concatenation( "b", BB );
res := FS76_Stage2( S, name, Concatenation( "logs/stage2_", label, ".log" ), Concatenation( "logs/stage2_", label, "_ckpt.txt" ) );
line := Concatenation( label, ";", String( Length( res.descriptions ) ), ";", String( res.time ), ";", JoinStringsWithSeparator( res.descriptions, " | " ) );
if res.incomplete then line := Concatenation( line, ";INCOMPLETE" ); fi;
out := OutputTextFile( Concatenation( "logs/stage2_", label, "_result.log" ), false ); SetPrintFormattingStatus( out, false );
AppendTo( out, line, "\n" ); CloseStream( out );
out := OutputTextFile( Concatenation( "data/systems/", label, ".g" ), false ); SetPrintFormattingStatus( out, false );
AppendTo( out, "# the saturated fusion systems F with O_5(F) = 1 and O^5(F) = F on ", name, " (lib.g): for each the description and the data of FS76_SystemData (../../order76/scripts/stage2.g)\nFS76_SYSTEMS := [\n" );
for k in [ 1 .. Length( res.data ) ] do
  AppendTo( out, "rec( desc := \"", res.descriptions[k], "\",\n     data := ", res.data[k], " ),\n" );
od;
AppendTo( out, "];\n" ); CloseStream( out );
QUIT;
