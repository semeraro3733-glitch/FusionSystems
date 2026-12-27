#############################################################################
##
##  exotic_psp49.g
##
##  Ingredients of the proof that the twenty fusion systems on
##  S = Syl_3(PSp4(9)) in which E3 = 3^4 is essential are exotic:
##  (A) none of the 25 systems has a proper non-trivial strongly closed
##      subgroup (a subgroup P of S is strongly closed in F iff P is
##      normalised by Aut_F(S) and P meet E is normalised by Aut_F(E) for
##      every essential subgroup E, by Alperin's fusion theorem; the test
##      runs over the normal subgroups of S);
##  (B) S is not a direct product P x P of two groups of order 81 (so a
##      group realising one of the systems has a single component);
##  (C) (for the record) invariants of S distinguishing it from the Sylow
##      3-subgroups of the other simple groups of 3-order 3^8.
##  Output: logs/exotic_psp49.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_StronglyClosedSubgroups := function( F )
    local S, res, N, ok, a, i, E, M;
    S := F!.S;
    res := [];
    for N in NormalSubgroups( S ) do
        if Size( N ) = 1 or N = S then continue; fi;
        ok := ForAll( F!.autSgens, a -> Image( a, N ) = N );
        if not ok then continue; fi;
        for i in [ 1 .. Length( F!.ess ) ] do
            E := F!.ess[i];
            M := Intersection( N, E );
            if Size( M ) = 1 then continue; fi;
            if not ForAll( F!.essauts[i], a -> IsSubset( N, Image( a, M ) ) ) then ok := false; break; fi;
        od;
        if ok then Add( res, N ); fi;
    od;
    return res;
end;

FS38_ExoticPSp49 := function()
    local out, Say, K, S, t, r, L, i, F, sc, P, D, abel, ns, inv, invS, Dr, Z, C, q, Q, K2, isot, maxiso, E1;
    out := OutputTextFile( FS_Repo( "order38/logs/exotic_psp49.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    K := FS_KnownGroups38();
    S := K[2].group;
    Say( "S = ", K[2].name, ": order ", Size( S ), ", |Z(S)| = ", Size( Center( S ) ), ", rank ", RankPGroup( S ),
         ", class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ), ", |S'| = ", Size( DerivedSubgroup( S ) ), "\n" );
    # (B) direct squares: cheap invariants first, IsomorphismGroups only if
    # they agree (none does)
    inv := G -> [ Size( Center( G ) ), Size( DerivedSubgroup( G ) ), Size( FrattiniSubgroup( G ) ), Exponent( G ),
                  NilpotencyClassOfGroup( G ), RankPGroup( G ), Collected( List( ConjugacyClasses( G ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) ];
    invS := inv( S );
    for i in [ 1 .. NumberSmallGroups( 81 ) ] do
        P := SmallGroup( 81, i );
        if IsAbelian( P ) then continue; fi;
        D := DirectProduct( P, P );
        if inv( D ) <> invS then
            Say( "S isomorphic to SmallGroup(81,", i, ")^2 (", StructureDescription( P ), "): false (invariants differ)\n" );
        else
            Say( "S isomorphic to SmallGroup(81,", i, ")^2 (", StructureDescription( P ), "): ", IsomorphismGroups( D, S ) <> fail, "\n" );
        fi;
    od;
    # (C) the abelian subgroups of order >= 3^6.  An abelian subgroup A has
    # an image in Q = S/S' which is isotropic for the commutator pairing
    # Q x Q -> S'/[S,S'] (for x, y in S and s, t in S', [xs,yt] = [x,y]
    # modulo [S,S']); if every isotropic subgroup of Q has order <= 9 then
    # |A meet S'| >= |A|/9, so an abelian A of order >= 3^6 contains S'
    # (|S'| = 81) and lies in C_S(S').
    ns := NormalSubgroups( S );
    Say( "number of normal subgroups: ", Length( ns ), "\n" );
    abel := Filtered( ns, N -> IsAbelian( N ) and Size( N ) >= 729 );
    Say( "abelian normal subgroups of order >= 3^6: ", List( abel, N -> [ Size( N ), AbelianInvariants( N ) ] ), "\n" );
    Dr := DerivedSubgroup( S ); Z := Center( S ); C := Centralizer( S, Dr );
    Say( "|S'| = ", Size( Dr ), ", [S,S'] = Z(S): ", CommutatorSubgroup( S, Dr ) = Z, ", |[S,S']| = ", Size( CommutatorSubgroup( S, Dr ) ),
         ", C_S(S'): order ", Size( C ), ", elementary abelian ", IsElementaryAbelian( C ), "\n" );
    q := NaturalHomomorphismByNormalSubgroup( S, Dr ); Q := Image( q );
    K2 := CommutatorSubgroup( S, Dr );
    isot := function( I )   # is the preimage of I abelian modulo K ?
        local gens, a, b;
        gens := List( GeneratorsOfGroup( I ), x -> PreImagesRepresentative( q, x ) );
        for a in gens do for b in gens do if not Comm( a, b ) in K2 then return false; fi; od; od;
        return true;
    end;
    maxiso := Maximum( List( Filtered( List( ConjugacyClassesSubgroups( Q ), Representative ), isot ), Size ) );
    Say( "Q = S/S' of order ", Size( Q ), "; largest isotropic subgroup of Q for the commutator pairing into S'/[S,S']: order ", maxiso, "\n" );
    Say( "hence every abelian subgroup of order >= 3^6 contains S' and lies in C_S(S') = E2: ", maxiso <= 9 and Size( C ) = 729 and IsElementaryAbelian( C ), "\n" );
    # (D) E1 = 9^{1+2} (the non-abelian proto-essential subgroup of order
    # 3^6) is directly indecomposable: it is not 3^{1+2} x 3^{1+2} (the only
    # possible decomposition: a direct factor is non-abelian, as an abelian
    # factor would lie in Z(E1) = E1')
    E1 := Filtered( ProtoEssentialSubgroups( S ).sreps, E -> Size( E ) = 729 and not IsAbelian( E ) );
    Say( "E1: ", Length( E1 ), " S-class(es); |Z| = ", List( E1, E -> Size( Center( E ) ) ), ", Z = E1': ", List( E1, E -> Center( E ) = DerivedSubgroup( E ) ),
         ", exponent ", List( E1, Exponent ), ", centraliser orders of non-central elements ",
         List( E1, E -> Set( List( Filtered( Elements( E ), x -> not x in Center( E ) ), x -> Size( Centralizer( E, x ) ) ) ) ),
         "; E1 isomorphic to 3^{1+2}_+ x 3^{1+2}_+: ", List( E1, E -> IsomorphismGroups( DirectProduct( ExtraspecialGroup( 27, 3 ), ExtraspecialGroup( 27, 3 ) ), E ) <> fail ), "\n" );
    # (A) the systems and their strongly closed subgroups
    t := Runtime();
    r := FS38_Stage2( S, K[2].name, FS_Repo( "order38/logs/stage2_psp49_exotic.log" ), rec() );
    L := r.systems;
    Say( Length( L ), " fusion systems on S (", Runtime() - t, " ms), incomplete = ", r.incomplete, "\n" );
    for i in [ 1 .. Length( L ) ] do
        F := L[i];
        sc := FS38_StronglyClosedSubgroups( F );
        Say( "  F", i, ": ", FS38_DescLine( r.descriptions[i] ), "\n" );
        Say( "       proper non-trivial strongly closed subgroups: ", Length( sc ), " ",
             List( sc, N -> [ Size( N ), IsAbelian( N ), Size( Center( N ) ), Exponent( N ), ForAny( E1, E -> E = N ) ] ), " (order, abelian, |Z|, exponent, = E1)\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
