# r13_3.g   all groups E.(13:3) with |E| = 3^3, 3^6, 3^9, all chief factors in E of dimension 3 (without automorphisms, all classes of H^2 up to sign)
SetPrintFormattingStatus( "*stdout*", false );;
if not IsBound( WORK ) then Error( "WORK: directory for the output" ); fi;
Read( "sets.g" );;
h := EXT_Setup( "13" );; mods := Filtered( h.mods, x -> x.dim = 3 );;
L1 := [ [ "a", EXT_All( h, h.H, mods[1], false )[1] ] ];;      # Aut(13:3) permutes the four types transitively
next := function( L )
    local r, x, m, l, X;
    r := [];
    for x in L do for m in mods do
        l := EXT_All( h, x[2], m, false );
        Print( "#I ", x[1], m.name, ": ", Length( l ), " extensions\n" );
        for X in l do Add( r, [ Concatenation( x[1], m.name ), X ] ); od;
    od; od;
    return r;
end;;
L2 := next( L1 );; L3 := next( L2 );;
Print( Length( L2 ), " ", Length( L3 ), "\n" );
out := OutputTextFile( Concatenation( WORK, "/raw13_3_0.txt" ), false );; SetPrintFormattingStatus( out, false );;
for x in L3 do PrintTo( out, x[1], ";", CodePcGroup( x[2] ), "\n" ); od; CloseStream( out );
out := OutputTextFile( Concatenation( WORK, "/raw13_2_0.txt" ), false );; SetPrintFormattingStatus( out, false );;
for x in L2 do PrintTo( out, x[1], ";", CodePcGroup( x[2] ), "\n" ); od; CloseStream( out );
QUIT;
