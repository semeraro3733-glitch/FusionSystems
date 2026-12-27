# For each stored system on the groups JOBS := [ [ name, label, code ], ... ]: IdGroup of Out_F(S) and of Out_F(E), and for the
# groups with two normal subgroups T_1, T_2 of order 81 with T_1 meet T_2 = 1: the types of T_i, S/T_i and of P meet T_i.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
idg := function( G ) if Size( G ) = 1 then return "1"; elif Size( G ) <= 767 and Size( G ) <> 512 then return Concatenation( String( Size( G ) ), "#", String( IdGroup( G )[2] ) ); else return Concatenation( "order ", String( Size( G ) ), " ", "(big)" ); fi; end;
OutGrp := function( P, A ) return Image( FS_OutData( P ).q, A ); end;
CMP := function( q )      # which subgroups of index <= 2 of (2 wr S4) x 2^2 are isomorphic to q?
    local W, D, H, l, m, i;
    W := WreathProduct( CyclicGroup( IsPermGroup, 2 ), SymmetricGroup( 4 ) ); D := DirectProduct( W, CyclicGroup( IsPermGroup, 2 ), CyclicGroup( IsPermGroup, 2 ) );
    H := Concatenation( [ D ], Filtered( MaximalSubgroups( D ), M -> Index( D, M ) = 2 ) ); H := Filtered( H, M -> Size( M ) = Size( q ) );
    l := [];
    for i in [ 1 .. Length( H ) ] do
        if FINGER( H[i] ) = FINGER( q ) and IsomorphismGroups( Image( SmallerDegreePermutationRepresentation( H[i] ) ), Image( SmallerDegreePermutationRepresentation( Image( IsomorphismPermGroup( q ) ) ) ) ) <> fail then
            m := H[i];
            Add( l, [ "projects onto 2wrS4", Size( Image( Projection( D, 1 ), m ) ) = 384, "contains 2wrS4", IsSubset( m, Image( Embedding( D, 1 ) ) ), "meets 2wrS4 in", Size( Intersection( m, Image( Embedding( D, 1 ) ) ) ) ] );
        fi;
    od;
    return Collected( l );
end;
FINGER := function( G ) return [ Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), Collected( List( ConjugacyClasses( G ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ), AbelianInvariants( G ) ]; end;
for j in JOBS do
    S := PcGroupCode( j[3], 3^9 );
    Read( Concatenation( FS_Repo( "order39/data/systems/" ), j[2], ".g" ) );
    ns := fail;
    if TT then
        NN := Filtered( NormalSubgroups( S ), N -> Size( N ) = 81 );
        ns := Filtered( Combinations( NN, 2 ), p -> Size( Intersection( p[1], p[2] ) ) = 1 );
        Print( "#TT ", j[1], " ", Length( NN ), " normal subgroups of order 81, ", Length( ns ), " pairs with trivial intersection\n" );
        cnt := Collected( List( ns, p -> [ SortedList( List( p, idg ) ), idg( S / p[1] ), idg( S / p[2] ) ] ) );
        Print( "#TT ", j[1], " types ", cnt, "\n" );
    fi;
    for i in [ 1 .. Length( FS39_SYSTEMS ) ] do
        if WHICH <> fail and not i in WHICH then continue; fi;
        F := FS39_SystemFromData( S, FS39_SYSTEMS[i].data );
        oS := FS_ComplementData( F ).model;
        l := [];
        for ee in F!.ess do
            hE := FS_AutHandle( ee );
            A := FS_AutSubgroup( hE, Concatenation( FS_AutSGenerators( F, ee ), FS_AutFGenerators( F, ee ) ) );
            Add( l, [ idg( ee ), ee, A ] );
        od;
        Print( "#ID ", j[1], " system ", i, " Out_F(S) ", idg( oS ), " ", StructureDescription( oS ) );
        for e in l do
            q := OutGrp( e[2], e[3] );
            Print( " | E |", Size( e[2] ), "| |Z(E)| ", Size( Centre( e[2] ) ), " Out ", idg( q ) ); if Size( q ) <= 767 then Print( " ", StructureDescription( q ) ); elif Size( q ) in [ 768, 1536 ] then Print( " in the list ", CMP( q ) ); fi;
            if ns <> fail and Length( ns ) > 0 then
                Print( " meets T1,T2 of a pair: ", Collected( List( ns, p -> List( p, T -> idg( Intersection( T, e[2] ) ) ) ) ) );
            fi;
        od;
        Print( "\n" );
    od;
od;
Print( "#DONE\n" );
QUIT;
