# p9.89817: ingredients for deciding whether the 3 systems are exotic (as order38/scripts/exotic_psp49.g for 3^8):
#  (A) the proper non-trivial strongly closed subgroups of each system: a normal subgroup N of S is strongly closed
#      iff N is Aut_F(S)-invariant and N meet E is Aut_F(E)-invariant for the essential E (Alperin; one class);
#  (B) S is directly indecomposable (ident.out) and the invariants that separate S from the Sylow 3-subgroups of the
#      simple groups L with |L|_3 = 3^9 (|Z(S)|, class, exponent);
#  (C) the same invariants for every strongly closed subgroup found in (A).
#   run: gap -q -b -o 4g validation/p9_89817/exotic.g
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "sglppow", false );
Read( FS_Repo( "order39/validation/p9_89817/systems_seed1.g" ) );
S := PcGroupCode( P9_89817_CODE, 3^9 );
pcgs := Pcgs( S );
el := v -> PcElementByExponents( pcgs, List( v, x -> x mod 3 ) );
inv := G -> [ Size( G ), Size( Centre( G ) ), NilpotencyClassOfGroup( G ), Exponent( G ), Size( DerivedSubgroup( G ) ),
              RankPGroup( G ), IsAbelian( G ) ];
Print( "#S invariants [ order, |Z|, class, exponent, |S'|, rank, abelian ]: ", inv( S ), "\n" );
t := Runtime();
ns := NormalSubgroups( S );
Print( "#S ", Length( ns ), " normal subgroups (", Runtime() - t, " ms)\n" );
for i in [ 1 .. Length( P9_89817_SYSTEMS_SEED1 ) ] do
    sys := P9_89817_SYSTEMS_SEED1[i];
    d := sys.data;
    autS := List( d.autS, imgs -> GroupHomomorphismByImagesNC( S, S, pcgs, List( imgs, el ) ) );
    if not ForAll( autS, IsBijective ) then Error( "autS" ); fi;
    essl := [];
    for e in d.ess do
        Ess := Subgroup( S, List( e.gens, el ) );
        pE := InducedPcgsByGenerators( pcgs, List( e.gens, el ) );
        auts := List( e.auts, imgs -> GroupHomomorphismByImagesNC( Ess, Ess, AsList( pE ), List( imgs, el ) ) );
        if not ForAll( auts, IsBijective ) then Error( "ess auts" ); fi;
        Add( essl, rec( E := Ess, auts := auts ) );
    od;
    sc := [];
    for N in ns do
        if Size( N ) = 1 or Size( N ) = Size( S ) then continue; fi;
        if not ForAll( autS, a -> Image( a, N ) = N ) then continue; fi;
        ok := true;
        for e in essl do
            M := Intersection( N, e.E );
            if Size( M ) = 1 then continue; fi;
            if not ForAll( e.auts, a -> IsSubset( N, Image( a, M ) ) ) then ok := false; break; fi;
        od;
        if ok then Add( sc, N ); fi;
    od;
    Print( "#F system ", i, ": ", sys.desc, "\n" );
    # O_3(F): the largest normal subgroup of S inside E (hence inside every S-conjugate of E) that is invariant
    # under Aut_F(S) and Aut_F(E)
    o3 := Filtered( ns, N -> IsSubset( essl[1].E, N ) and ForAll( autS, a -> Image( a, N ) = N ) and
                             ForAll( essl[1].auts, a -> Image( a, N ) = N ) );
    Print( "#F   O_3(F) has order ", Maximum( List( o3, Size ) ), "\n" );
    Print( "#F   proper non-trivial strongly closed subgroups: ", Length( sc ), "\n" );
    for N in sc do
        Print( "#F     ", inv( N ), ", contains E ", IsSubset( N, essl[1].E ), ", |N meet E| = ", Size( Intersection( N, essl[1].E ) ),
               ", contains Z(S) ", IsSubset( N, Centre( S ) ), ", direct factors ", List( DirectFactorsOfGroup( N ), Size ),
               ", abelian invariants ", AbelianInvariants( N ), "\n" );
        if i = 1 then
            if Size( N ) <= 3^6 then Print( "#F       IdGroup ", IdGroup( N ), "\n" ); fi;
            if Size( N ) = 3^8 then
                # compare with Syl_3(PSp_4(9)) = SmallGroup(6561, 704128) (161 conjugacy classes)
                P := SmallGroup( 6561, 704128 );
                Print( "#F       invariants of SmallGroup(6561,704128): ", inv( P ), ", classes ", NrConjugacyClasses( P ),
                       "; of N: classes ", NrConjugacyClasses( N ), "\n" );
                if inv( P ) = inv( N ) and NrConjugacyClasses( P ) = NrConjugacyClasses( N ) then
                    Print( "#F       N isomorphic to SmallGroup(6561,704128): ", IsomorphismGroups( P, N ) <> fail, "\n" );
                fi;
            fi;
            if Size( N ) = 3^7 then Print( "#F       IdGroup of the direct factors ", List( DirectFactorsOfGroup( N ), IdGroup ), "\n" ); fi;
        fi;
    od;
od;
Print( "#DONE\n" );
QUIT;
