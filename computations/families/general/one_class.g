#############################################################################
##
##  one_class.g   Which fusion systems in ../../../results have a single S-class of essential subgroups as in the theorem that the two
##                families contain all fusion systems of this kind (section on the two families in ../../../writing/addendum)?
##
##  usage:  gap -q -b -o 3g -l ";../../../gap" one_class.g < /dev/null > one_class.out          (about 15 seconds)
##
##  For every fusion system F with one S-class of essential subgroups E the program tests whether E is elementary abelian,
##  A_0 = O^{p'}(Aut_F(E)) has a Sylow p-subgroup of order q > p and the order of SL_2(q), and [E,A_0] has order q^2.  It prints the number of
##  these fusion systems for each group and compares the groups with the members of the two families of order 3^8, 3^9, 3^10 and 5^8.
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
SetPrintFormattingStatus( "*stdout*", false );;

OfThisKind := function( F )
    local eS, p, pc, one, H, P, A0, q, M;
    eS := F!.ess[1];  p := PrimePGroup( eS );
    if not IsElementaryAbelian( eS ) then return false; fi;
    pc := Pcgs( eS );  one := One( GF( p ) );
    H := Group( List( GeneratorsOfGroup( EssentialAutomizers( F )[1] ), a -> List( pc, y -> ExponentsOfPcElement( pc, ImagesRepresentative( a, y ) )*one ) ) );
    P := SylowSubgroup( H, p );  A0 := NormalClosure( H, P );  q := Size( P );
    M := Concatenation( List( GeneratorsOfGroup( A0 ), g -> g-One( H ) ) );
    return q > p and Size( A0 ) = q*( q^2-1 ) and p^RankMat( M ) = q^2;
end;;

EXPECTED := rec( 3_8 := [ "704128", "704148", "704154" ],
                 3_9 := Concatenation( Filtered( List( FusionResultsGroups( "3_9" ), x -> x[1] ), x -> x{[ 1, 2 ]} = "S_" ), [ "4035406692", "4035406793", "4035413992", "4035414046" ] ),
                 3_10 := List( FusionResultsGroups( "3_10" ), x -> x[1] ), 5_8 := [ "S_0", "S_1", "S_w" ] );;
total := 0;;
for d in [ "3_8", "3_9", "3_10", "5_7", "5_8", "7_6", "7_7" ] do
    L := Filtered( FusionResultsList(), x -> x.folder = d and x.classes = 1 and x.essentials{[ Length( x.essentials )-2 .. Length( x.essentials ) ]} = "(1)" );;
    good := Filtered( L, x -> OfThisKind( FusionResult( d, x.group, x.number ) ) );;
    groups := Set( List( good, x -> x.group ) );;
    Print( d, ": ", Length( L ), " fusion systems with one S-class of essential subgroups; ", Length( good ), " of them are of this kind, on ", Length( groups ), " groups\n" );
    for g in groups do Print( "    ", g, ": ", Number( good, x -> x.group = g ), "\n" ); od;
    if not ForAll( good, x -> x.exotic ) then Print( "FAILURE: a realizable fusion system\n" ); fi;
    if groups <> ( function() if IsBound( EXPECTED.( d ) ) then return Set( EXPECTED.( d ) ); else return []; fi; end )() then Print( "FAILURE: not the groups of the two families\n" ); fi;
    total := total + Length( good );;
od;
Print( "total: ", total, "\n" );
QUIT_GAP();
