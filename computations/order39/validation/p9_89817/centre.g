# p9.89817: is C_E(O^{3'}(Aut_F(E))) (order 3) normal in S and Aut_F(S)-invariant, i.e. Z(F) = O_3(F) <> 1?
#   run: gap -q -b -o 4g validation/p9_89817/centre.g
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
Read( FS_Repo( "order39/validation/p9_89817/systems_seed1.g" ) );
S := PcGroupCode( P9_89817_CODE, 3^9 );
pcgs := Pcgs( S );
el := v -> PcElementByExponents( pcgs, List( v, x -> x mod 3 ) );
ZS := Centre( S );
for i in [ 1 .. Length( P9_89817_SYSTEMS_SEED1 ) ] do
    d := P9_89817_SYSTEMS_SEED1[i].data;
    e := d.ess[1];
    pE := InducedPcgsByGenerators( pcgs, List( e.gens, el ) );
    Ess := GroupByGenerators( List( e.gens, el ) );
    mats := List( e.auts, imgs -> List( imgs, v -> ExponentsOfPcElement( pE, el( v ) ) * One( GF(3) ) ) );
    A := Group( mats );
    K := NormalClosure( A, SylowSubgroup( A, 3 ) );
    CK := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( K ), k -> TransposedMat( k - One( k ) ) ) ) ) );
    Q := Subgroup( S, List( CK, v -> PcElementByExponents( pE, List( v, IntFFE ) ) ) );
    auts := List( d.autS, m -> GroupHomomorphismByImagesNC( S, S, pcgs, List( m, el ) ) );
    inv := ForAll( auts, a -> Image( a, Q ) = Q );
    Print( "#Z system ", i, ": |C_E(K)| = ", Size( Q ), ", in Z(S) ", IsSubgroup( ZS, Q ), ", Aut_F(S)-invariant ", inv,
           ", A acts on C_E(K) by ", List( mats, m -> CK[1] * m = CK[1] ), "\n" );
    if IsSubgroup( ZS, Q ) and inv then
        H := S / Q;
        Print( "#Z   S/C_E(K): order ", Size( H ), ", IdGroup? ", IdGroup( H ), "\n" );
    fi;
od;
Print( "#DONE\n" );
QUIT;
