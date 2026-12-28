#############################################################################
##
##  one_class.g   Which fusion systems F in ../../../results satisfy the assumptions of the theorem that the two families are complete
##                (section on the two families in ../../../writing/addendum)?  They are: the F-essential subgroups are the S-conjugates of
##                an abelian subgroup E with |N_S(E)/E| > p.
##
##  usage:  gap -q -b -o 3g -l ";../../../gap" one_class.g < /dev/null > one_class.out          (about 15 seconds)
##
##  The program prints the number of these fusion systems for each group and compares the groups with the members of the two families of order
##  3^8, 3^9, 3^10 and 5^8.  For each of the fusion systems it also tests the first lemma of the proof: E is elementary abelian and not normal
##  in S, A_0 = O^{p'}(Aut_F(E)) has order q(q^2-1) with q = |N_S(E)/E|, and E is the direct product of [E,A_0], of order q^2, and C_E(A_0).
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
SetPrintFormattingStatus( "*stdout*", false );;

OfThisKind := function( F )
    local eS, p, q, pc, one, H, A0, M, C;
    eS := F!.ess[1];  p := PrimePGroup( eS );  q := Index( Normalizer( F!.S, eS ), eS );
    if q = p or not IsAbelian( eS ) then return false; fi;
    if not IsElementaryAbelian( eS ) or IsNormal( F!.S, eS ) then Print( "FAILURE: not as in the lemma\n" ); return true; fi;
    pc := Pcgs( eS );  one := One( GF( p ) );
    H := Group( List( GeneratorsOfGroup( EssentialAutomizers( F )[1] ), a -> List( pc, y -> ExponentsOfPcElement( pc, ImagesRepresentative( a, y ) )*one ) ) );
    A0 := NormalClosure( H, SylowSubgroup( H, p ) );
    M := Concatenation( List( GeneratorsOfGroup( A0 ), g -> g-One( H ) ) );                                                     # its rows span [E,A_0]
    C := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( A0 ), g -> TransposedMat( g-One( H ) ) ) ) ) );   # a basis of C_E(A_0)
    if Size( A0 ) <> q*( q^2-1 ) or p^RankMat( M ) <> q^2 or p^Length( C ) <> Size( eS )/q^2 or RankMat( Concatenation( M, C ) ) <> Length( pc ) then
        Print( "FAILURE: not as in the lemma\n" ); fi;
    return true;
end;;

EXPECTED := rec( 3_8 := [ "704128", "704148", "704154" ],
                 3_9 := Concatenation( Filtered( List( FusionResultsGroups( "3_9" ), x -> x[1] ), x -> x{[ 1, 2 ]} = "S_" ), [ "4035406692", "4035406793", "4035413992", "4035414046" ] ),
                 3_10 := List( FusionResultsGroups( "3_10" ), x -> x[1] ), 5_8 := [ "S_0", "S_1", "S_w" ] );;
total := 0;;
for d in [ "3_8", "3_9", "3_10", "5_7", "5_8", "7_6", "7_7" ] do
    L := Filtered( FusionResultsList(), x -> x.folder = d and x.classes = 1 and x.essentials{[ Length( x.essentials )-2 .. Length( x.essentials ) ]} = "(1)" );;
    good := Filtered( L, x -> OfThisKind( FusionResult( d, x.group, x.number ) ) );;
    groups := Set( List( good, x -> x.group ) );;
    Print( d, ": ", Length( L ), " fusion systems with one S-class of essential subgroups; ", Length( good ), " of them satisfy the assumptions, on ", Length( groups ), " groups\n" );
    for g in groups do Print( "    ", g, ": ", Number( good, x -> x.group = g ), "\n" ); od;
    if not ForAll( good, x -> x.exotic ) then Print( "FAILURE: a realizable fusion system\n" ); fi;
    if groups <> ( function() if IsBound( EXPECTED.( d ) ) then return Set( EXPECTED.( d ) ); else return []; fi; end )() then Print( "FAILURE: not the groups of the two families\n" ); fi;
    total := total + Length( good );;
od;
Print( "total: ", total, "\n" );
QUIT_GAP();
