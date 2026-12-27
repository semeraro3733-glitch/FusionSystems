# Realizability of the four systems on SmallGroup(729,479) = C3^2 x (C3 wr C3) = Syl_3(Alt(15)) (30 November 2026):
# their fusion systems of Alt(15), Sym(15), Sp(10,2) and Omega^-(10,2) (whose Sylow 3-subgroups are 3^5 : C3 = C3^2 x
# (C3 wr C3), with the Weyl groups 2^5:S5 resp. 2^4:S5 on the torus 3^5), each compared with the four systems found by the
# Stage 2 machinery of order38 (FS38_Stage2) on SmallGroup(729,479).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
out := FS_Repo( "order39/validation/r6c3_52310/realize.out" );
PrintTo( out, "" );
Q := SmallGroup( 729, 479 );
r := FS38_Stage2( Q, "SmallGroup(729,479)", FS_Repo( "order39/validation/r6c3_52310/realize_stage2.log" ), rec() );
L := r.systems;
AppendTo( out, "SmallGroup(729,479): ", Length( L ), " systems (incomplete: ", r.incomplete, ")\n" );
for i in [ 1 .. Length( L ) ] do AppendTo( out, "  #", i, ": ", FS38_DescLine( FS38_Describe( L[i] ) ), "\n" ); od;
perm := function( M )
    local V, orb;
    V := Filtered( Elements( GF( 2 )^10 ), v -> not IsZero( v ) );
    return Action( M, V, OnRight );
end;
for pr in [ [ "Alt(15)", AlternatingGroup( 15 ) ], [ "Sym(15)", SymmetricGroup( 15 ) ],
            [ "Sp(10,2)", perm( Sp( 10, 2 ) ) ], [ "Omega^-(10,2)", perm( Omega( -1, 10, 2 ) ) ] ] do
    t0 := Runtime();
    F := GroupFusionSystem( pr[2], 3 );
    S := F!.S;
    AppendTo( out, pr[1], ": S = SmallGroup", IdGroup( S ), "; O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ),
              "; ", FS38_DescLine( FS38_Describe( F ) ), " (", Runtime() - t0, " ms)\n" );
    if IdGroup( S ) = [ 729, 479 ] then
        iso := IsomorphismGroups( S, Q );
        AppendTo( out, "   isomorphic to the systems #", Filtered( [ 1 .. Length( L ) ], i -> IsomorphismFusionSystems( F, L[i] ) <> fail ), " of SmallGroup(729,479)\n" );
    fi;
od;
QUIT;
