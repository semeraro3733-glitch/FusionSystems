# Helper A's u145 groups with systems (parent 2187#9109: p9.89816, p9.90082, p9.90184): the strongly closed subgroups
# and O_3(F) of each system, as validation/p9_6576_sys/exotic.g (copied, with the identification prints of
# validation/p9_89817/exotic.g).  A normal subgroup N of S is strongly closed in F iff N is Aut_F(S)-invariant and
# N meet E is Aut_F(E)-invariant for one fully normalized representative E of each F-class of essential subgroups
# (Alperin-Goldschmidt); O_3(F) is the largest such N that lies in every one of these E and is Aut_F(E)-invariant
# (then it lies in every F-conjugate of them).  ID9 is set on the command line:
#   gap -q -b -o 4g -c 'ID9 := 89816;' validation/p9_u145_sys/exotic.g
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
LoadPackage( "sglppow", false );
Read( Concatenation( FS_Repo( "order39/validation/p9_u145_sys/systems_" ), String( ID9 ), "_seed1.g" ) );
S := PcGroupCode( P9_CODE, 3^9 );
pcgs := Pcgs( S );
el := v -> PcElementByExponents( pcgs, List( v, x -> x mod 3 ) );
inv := G -> [ Size( G ), Size( Centre( G ) ), NilpotencyClassOfGroup( G ), Exponent( G ), Size( DerivedSubgroup( G ) ),
              RankPGroup( G ), IsAbelian( G ) ];
Print( "#S p9.", ID9, " invariants [ order, |Z|, class, exponent, |S'|, rank, abelian ]: ", inv( S ),
       ", direct factors ", List( DirectFactorsOfGroup( S ), Size ), "\n" );
t := Runtime();
ns := NormalSubgroups( S );
isoc := [];
Print( "#S ", Length( ns ), " normal subgroups (", Runtime() - t, " ms)\n" );
for i in [ 1 .. Length( P9_SYSTEMS ) ] do
    sys := P9_SYSTEMS[i];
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
    Print( "#F   essential classes: ", Length( essl ), ", orders ", List( essl, e -> Size( e.E ) ), "\n" );
    o3 := Filtered( sc, N -> ForAll( essl, e -> IsSubset( e.E, N ) and ForAll( e.auts, a -> Image( a, N ) = N ) ) );
    Print( "#F   O_3(F) has order ", Maximum( Concatenation( [ 1 ], List( o3, Size ) ) ), "\n" );
    Print( "#F   proper non-trivial strongly closed subgroups: ", Length( sc ), "\n" );
    for N in sc do
        Print( "#F     ", inv( N ), ", |N meet E| = ", List( essl, e -> Size( Intersection( N, e.E ) ) ),
               ", contains E ", List( essl, e -> IsSubset( N, e.E ) ), ", contains Z(S) ", IsSubset( N, Centre( S ) ),
               ", direct factors ", List( DirectFactorsOfGroup( N ), Size ), ", abelian invariants ", AbelianInvariants( N ), "\n" );
        if Size( N ) <= 3^6 then Print( "#F       IdGroup ", IdGroup( N ), "\n" ); fi;
        if Size( N ) = 3^7 or Size( N ) = 3^8 then
            Print( "#F       IdGroup of the direct factors of order <= 3^6: ",
                   List( Filtered( DirectFactorsOfGroup( N ), F -> Size( F ) <= 3^6 ), IdGroup ), "\n" );
        fi;
        if Size( N ) = 3^8 then
            P := SmallGroup( 6561, 704128 );
            Print( "#F       invariants of SmallGroup(6561,704128): ", inv( P ), ", classes ", NrConjugacyClasses( P ),
                   "; of N: classes ", NrConjugacyClasses( N ), "\n" );
            pos := Position( ns, N );
            if not IsBound( isoc[pos] ) then
                if inv( P ) = inv( N ) and NrConjugacyClasses( P ) = NrConjugacyClasses( N ) then
                    isoc[pos] := IsomorphismGroups( P, N ) <> fail;
                else
                    isoc[pos] := false;
                fi;
            fi;
            Print( "#F       N isomorphic to SmallGroup(6561,704128): ", isoc[pos], " (normal subgroup ", pos, " of S)\n" );
        fi;
    od;
od;
Print( "#DONE\n" );
QUIT;
