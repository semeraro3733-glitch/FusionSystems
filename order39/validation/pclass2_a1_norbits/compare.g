# Check of the N-orbit dedup in scripts/pclass2_a1.g (FS39_A1_NORBITS, 22 November 2026): for the candidates of
# order 3^8 of the given pc2fibre groups, FS39_PClass2A1Closures with the pairwise conjugacy tests (false) and
# with the orbits of N_{C(t)}(K_0) (true); the closures in Out(P) are compared up to C_{Out(P)}(t)-conjugacy.
FS39N := rec( cands := 0, same := 0, different := 0, told := 0, tnew := 0 );
FS39N_Check := function( idx, doOld )
    local S, cheap, c, P, rold, rnew, t, outd, h, T, Tbar, tb, C, Ko, Kn, ok, told, tnew;
    S := FS39_Group( "pc2fibre", 0, idx );
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then return; fi;
    for c in Filtered( cheap.cands, c -> c.order = 6561 ) do
        P := c.E;
        FS39_A1_NORBITS := true;
        t := Runtime(); rnew := FS39_PClass2A1Closures( S, P ); tnew := Runtime() - t;
        if not doOld then
            if IsRecord( rnew ) then Print( "#N pc2fibre.", idx, " new only: ", Length( rnew.closures ), " closures (", tnew, " ms)\n" );
            else Print( "#N pc2fibre.", idx, " new only: ", rnew, " (", tnew, " ms)\n" ); fi;
            continue;
        fi;
        FS39_A1_NORBITS := false;
        t := Runtime(); rold := FS39_PClass2A1Closures( S, P ); told := Runtime() - t;
        FS39N.cands := FS39N.cands + 1; FS39N.told := FS39N.told + told; FS39N.tnew := FS39N.tnew + tnew;
        if not IsRecord( rold ) or not IsRecord( rnew ) then
            ok := rold = rnew;
        else
            outd := FS_OutData( P ); h := FS_AutHandle( P );
            T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) ); Tbar := Image( outd.q, T );
            tb := First( GeneratorsOfGroup( Tbar ), g -> not IsOne( g ) );
            C := Centralizer( outd.Mbar, tb );
            Ko := List( rold.closures, K -> Image( outd.q, K ) ); Kn := List( rnew.closures, K -> Image( outd.q, K ) );
            ok := Length( Ko ) = Length( Kn )
                  and ForAll( Kn, K -> ForAny( Ko, L -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) )
                  and ForAll( Ko, L -> ForAny( Kn, K -> Size( L ) = Size( K ) and RepresentativeAction( C, K, L ) <> fail ) );
        fi;
        if ok then FS39N.same := FS39N.same + 1; else FS39N.different := FS39N.different + 1; fi;
        Print( "#N pc2fibre.", idx, " |P| = 6561: old ", told, " ms, new ", tnew, " ms, closures ",
               List( [ rold, rnew ], function( r ) if IsRecord( r ) then return Length( r.closures ); else return r; fi; end ), "\n" );
        Print( "#N   equal: ", ok, "\n" );
    od;
end;
SetInfoLevel( InfoFusionSystems, 2 );
for idx in FS39N_GROUPS do FS39N_Check( idx, true ); Print( "#S ", FS39N, "\n" ); od;
for idx in FS39N_NEWONLY do FS39N_Check( idx, false ); od;
Print( "#S final ", FS39N, "\n" );
QUIT;
