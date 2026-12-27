# Realizability of the five systems on UT_3(9) = SmallGroup(729,469) = Syl_3(PSL_3(9)) (30 November 2026): the fusion
# systems of PSL_3(9).X for X <= Out(PSL_3(9)) = <phi> x <gamma> (field automorphism of order 2, graph automorphism;
# gcd(3, 9 - 1) = 1, so there are no diagonal automorphisms), each compared with the five systems found by the Stage 2
# machinery of order38 (FS38_Stage2) on SmallGroup(729,469).  PSL_3(9) = SL_3(9) acts on the 91 points and 91 lines of
# PG(2,9); phi acts on coordinates, gamma interchanges each point with the line of the same coordinate vector (so it
# induces g -> g^(-T)).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
out := FS_Repo( "order39/validation/pclass2_known/ut39_realize.out" );
PrintTo( out, "" );
Q := SmallGroup( 729, 469 );
r := FS38_Stage2( Q, "SmallGroup(729,469)", FS_Repo( "order39/validation/pclass2_known/ut39_stage2.log" ), rec() );
L := r.systems;
AppendTo( out, "SmallGroup(729,469): ", Length( L ), " systems (incomplete: ", r.incomplete, ")\n" );
for i in [ 1 .. Length( L ) ] do AppendTo( out, "  #", i, ": ", FS38_DescLine( FS38_Describe( L[i] ) ), "\n" ); od;
q := 9; Fq := GF( q );
pts := Set( List( Filtered( Elements( Fq^3 ), v -> not IsZero( v ) ), NormedRowVector ) );
n := Length( pts );
permOf := function( g )
    local gi;
    gi := TransposedMat( g )^-1;
    return PermList( Concatenation( List( pts, v -> Position( pts, NormedRowVector( v * g ) ) ),
                                    List( pts, w -> n + Position( pts, NormedRowVector( w * gi ) ) ) ) );
end;
Lgens := List( GeneratorsOfGroup( SL( 3, q ) ), permOf );
frob := PermList( Concatenation( List( pts, v -> Position( pts, NormedRowVector( List( v, x -> x^3 ) ) ) ),
                                 List( pts, w -> n + Position( pts, NormedRowVector( List( w, x -> x^3 ) ) ) ) ) );
graph := PermList( Concatenation( List( [ 1 .. n ], i -> n + i ), [ 1 .. n ] ) );
L39 := Group( Lgens );
AppendTo( out, "PSL_3(9) on ", NrMovedPoints( L39 ), " points, order ", Size( L39 ), "; phi and gamma normalize it: ",
          ForAll( Lgens, g -> g^frob in L39 and g^graph in L39 ), "\n" );
for pr in [ [ "PSL_3(9)", [] ], [ "PSL_3(9).2 (field)", [ frob ] ], [ "PSL_3(9).2 (graph)", [ graph ] ],
            [ "PSL_3(9).2 (field x graph)", [ frob * graph ] ], [ "PSL_3(9).2^2", [ frob, graph ] ] ] do
    t0 := Runtime();
    H := ClosureGroup( L39, pr[2] );
    F := GroupFusionSystem( H, 3 );
    S := F!.S;
    AppendTo( out, pr[1], " (order ", Size( H ), "): S = SmallGroup", IdGroup( S ), "; O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ",
              IsPPerfectFusionSystem( F ), "; ", FS38_DescLine( FS38_Describe( F ) ), " (", Runtime() - t0, " ms)\n" );
    AppendTo( out, "   isomorphic to the systems #", Filtered( [ 1 .. Length( L ) ], i -> IsomorphismFusionSystems( F, L[i] ) <> fail ), " of SmallGroup(729,469)\n" );
od;
AppendTo( out, "DONE\n" );
QUIT;
