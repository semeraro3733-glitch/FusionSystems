# Structure of the candidates of order 3^7 of p9.29515 / p9.29516 (INCOMPLETE Stage 2, |G| = 2|GL_5(3)|), 13 Dec 2026.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SecMats := function( N, A, B )
    # matrices of the conjugation action of generators of N on the elementary abelian section A/B
    local hom, Q, pc, mats;
    hom := NaturalHomomorphismByNormalSubgroup( A, B );
    Q := Image( hom );
    pc := Pcgs( Q );
    return List( GeneratorsOfGroup( N ), g -> List( pc, x -> ExponentsOfPcElement( pc, Image( hom, PreImagesRepresentative( hom, x )^g ) ) * One( GF(3) ) ) );
end;
for x in CODES do
    S := PcGroupCode( x[2], 3^9 );
    Print( "### ", x[1], "\n" );
    cheap := FS38_Cheap( S );
    Print( "# status ", cheap.status, ", candidate orders ", List( cheap.cands, c -> Size( c.E ) ), "\n" );
    for c in cheap.cands do
        P := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
        N := Normalizer( S, P );
        Print( "# |P| = 3^", LogInt( Size( P ), 3 ), ", abelian ", IsAbelian( P ), ", invariants ", AbelianInvariants( P ),
               ", |Z(P)| = ", Size( Centre( P ) ), ", |Phi(P)| = ", Size( FrattiniSubgroup( P ) ), ", normal ", IsNormal( S, P ),
               ", |N:P| = ", Index( N, P ), ", N/P ", IdGroup( N / P ), ", centric ", IsSubset( P, Centralizer( S, P ) ), "\n" );
        if Size( P ) = 3^7 then
            secs := [ [ "P/Phi(P)", P, FrattiniSubgroup( P ) ] ];
            if IsAbelian( P ) and not IsElementaryAbelian( P ) then
                W := Omega( P, 3, 1 ); L := Agemo( P, 3, 1 );
                Add( secs, [ "Omega_1(P)", W, TrivialSubgroup( P ) ] );
                Add( secs, [ "L = Agemo_1(P)", L, TrivialSubgroup( P ) ] );
                if IsSubgroup( W, L ) then Add( secs, [ "U = W/L", W, L ] ); Add( secs, [ "V = P/L", P, L ] ); fi;
            else
                Add( secs, [ "Z(P)", Centre( P ), TrivialSubgroup( P ) ] );
                Add( secs, [ "P/Z(P)", P, Centre( P ) ] );
                Add( secs, [ "P'", DerivedSubgroup( P ), TrivialSubgroup( P ) ] );
            fi;
            for sec in secs do
                if not IsElementaryAbelian( sec[2] / sec[3] ) then Print( "#   ", sec[1], ": not elementary abelian\n" ); continue; fi;
                if Size( sec[2] ) = Size( sec[3] ) then continue; fi;
                mats := SecMats( N, sec[2], sec[3] );
                one := IdentityMat( Length( mats[1] ), GF(3) );
                T := Group( mats, one );
                Print( "#   ", sec[1], ": dim ", Length( one ), ", |T| = ", Size( T ), ", ranks of t-1 and (t-1)^2 for t <> 1: ",
                       Collected( List( Filtered( Elements( T ), t -> t <> one ), t -> [ RankMat( t - one ), RankMat( ( t - one )^2 ) ] ) ), "\n" );
            od;
        fi;
    od;
od;
QUIT;
