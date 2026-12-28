#############################################################################
##
##  completeness.g   Which fusion systems F in ../../../results satisfy the assumptions of the theorem that the two families are complete
##                   (section on the two families in ../../../writing/addendum)?  They are: every F-essential subgroup E is abelian and
##                   not normal in S, and |N_S(E)/E| > p.
##
##  usage:  gap -q -b -o 3g -l ";../../../gap" completeness.g < /dev/null > completeness.out          (about half a minute)
##
##  The program goes through all fusion systems in the directory results and prints the numbers of those which satisfy the assumptions, for
##  each group.  It compares them with the theorem: if there is only one S-class of essential subgroups, then the group is one of the members
##  of the two families of order 3^8, 3^9, 3^10 and 5^8; the other ones are five fusion systems on S_1(25) and two on S_w(25), and all are
##  exotic.  It also tests the first lemma of the proof, for every essential subgroup E of these fusion systems: E is elementary abelian,
##  A_0 = O^{p'}(Aut_F(E)) has order q(q^2-1) with q = |N_S(E)/E|, and E is the direct product of [E,A_0], of order q^2, and C_E(A_0).
##  Finally it looks at the other fusion systems in which all essential subgroups are abelian and not normal in S (so |N_S(E)/E| = p for some E),
##  and tests that S has maximal class and all essential subgroups have order p^2.
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" ), "../../../results/load.g" ) );;
SetPrintFormattingStatus( "*stdout*", false );;

AbelianNotNormal := F -> ForAll( F!.ess, eS -> IsAbelian( eS ) and not IsNormal( F!.S, eS ) );;
OfThisKind := F -> AbelianNotNormal( F ) and ForAll( F!.ess, eS -> Index( Normalizer( F!.S, eS ), eS ) > PrimePGroup( eS ) );;
Pearls := F -> Length( LowerCentralSeriesOfGroup( F!.S ) ) = Length( Factors( Size( F!.S ) ) ) and ForAll( F!.ess, eS -> Size( eS ) = PrimePGroup( eS )^2 );;

TestLemma := function( F )
    local k, eS, p, q, pc, one, H, A0, M, C;
    for k in [ 1 .. Length( F!.ess ) ] do
        eS := F!.ess[k];  p := PrimePGroup( eS );  q := Index( Normalizer( F!.S, eS ), eS );
        if not IsElementaryAbelian( eS ) then return false; fi;
        pc := Pcgs( eS );  one := One( GF( p ) );
        H := Group( List( GeneratorsOfGroup( EssentialAutomizers( F )[k] ), a -> List( pc, y -> ExponentsOfPcElement( pc, ImagesRepresentative( a, y ) )*one ) ) );
        A0 := NormalClosure( H, SylowSubgroup( H, p ) );
        M := Concatenation( List( GeneratorsOfGroup( A0 ), g -> g-One( H ) ) );                                                     # its rows span [E,A_0]
        C := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( A0 ), g -> TransposedMat( g-One( H ) ) ) ) ) );   # a basis of C_E(A_0)
        if Size( A0 ) <> q*( q^2-1 ) or p^RankMat( M ) <> q^2 or p^Length( C ) <> Size( eS )/q^2 or RankMat( Concatenation( M, C ) ) <> Length( pc ) then return false; fi;
    od;
    return true;
end;;

# the groups with fusion systems which have one S-class of essential subgroups, and the fusion systems with two S-classes
ONECLASS := rec( 3_8 := [ "704128", "704148", "704154" ],
            3_9 := Concatenation( Filtered( List( FusionResultsGroups( "3_9" ), x -> x[1] ), x -> x{[ 1, 2 ]} = "S_" ), [ "4035406692", "4035406793", "4035413992", "4035414046" ] ),
            3_10 := List( FusionResultsGroups( "3_10" ), x -> x[1] ), 5_8 := [ "S_0", "S_1", "S_w" ] );;
TWOCLASS := [ [ "S_1", 5 ], [ "S_w", 2 ] ];;
total := [ 0, 0, 0 ];;
for d in Set( List( FusionResultsList(), x -> x.folder ) ) do
    L := Filtered( FusionResultsList(), x -> x.folder = d );;
    all := Filtered( L, x -> AbelianNotNormal( FusionResult( d, x.group, x.number ) ) );;
    good := Filtered( all, x -> OfThisKind( FusionResult( d, x.group, x.number ) ) );;
    rest := Filtered( all, x -> not x in good );;
    single := Filtered( good, x -> x.classes = 1 and x.essentials{[ Length( x.essentials )-2 .. Length( x.essentials ) ]} = "(1)" );;
    other := Filtered( good, x -> not x in single );;
    Print( d, ": ", Length( L ), " fusion systems; all essential subgroups abelian and not normal in S: ", Length( all ), "; |N_S(E)/E| > p: ", Length( good ), "; S of maximal class and |E| = p^2: ",
        Number( rest, x -> Pearls( FusionResult( d, x.group, x.number ) ) ), "\n" );
    for g in Set( List( good, x -> x.group ) ) do
        Print( "    ", g, ": ", Number( single, x -> x.group = g ), " with one S-class of essential subgroups" );
        if ForAny( other, x -> x.group = g ) then Print( ", ", Number( other, x -> x.group = g ), " with two" ); fi;
        Print( "\n" );
    od;
    if not ForAll( good, x -> x.exotic ) then Print( "FAILURE: a realizable fusion system\n" ); fi;
    if not ForAll( good, x -> TestLemma( FusionResult( d, x.group, x.number ) ) ) then Print( "FAILURE: not as in the lemma\n" ); fi;
    if Set( List( single, x -> x.group ) ) <> ( function() if IsBound( ONECLASS.( d ) ) then return Set( ONECLASS.( d ) ); else return []; fi; end )() then
        Print( "FAILURE: not the groups of the two families\n" ); fi;
    if Collected( List( other, x -> x.group ) ) <> ( function() if d = "5_8" then return TWOCLASS; else return []; fi; end )() then
        Print( "FAILURE: not the fusion systems with two S-classes\n" ); fi;
    if not ForAll( rest, x -> Pearls( FusionResult( d, x.group, x.number ) ) ) then Print( "FAILURE: another fusion system with |N_S(E)/E| = p\n" ); fi;
    total := total + [ Length( single ), Length( other ), Length( rest ) ];;
od;
Print( "total: ", total[1]+total[2], " fusion systems satisfy the assumptions, ", total[1], " with one S-class of essential subgroups and ", total[2], " with two; ",
    total[3], " others with S of maximal class and |E| = p^2\n" );
QUIT_GAP();
