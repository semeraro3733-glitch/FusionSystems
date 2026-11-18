#############################################################################
##
##  fibre.g   The fibre products of Lemma 8 (notes.md): every group of order
##            3^9 and p-class 2 with a saturated fusion system F, O_3(F) = 1,
##            is a fibre product S = P x_{S/E} R of P = S/C~ (with the
##            elementary abelian normal subgroup N~ = [E, D~] of index 3^a)
##            and R = S/N~.
##
##  This file: the case a = 1 (essential subgroups of index 3).  For n =
##  |N~| = 3^n: P runs through the groups of order 3^(n+1) and p-class 2 with
##  an elementary abelian maximal subgroup N~ (up to Aut(P)), R through the
##  groups of order 3^(9-n) of p-class at most 2 with a maximal subgroup M =
##  C~ (up to Aut(R)), and the two identifications of P/N~ and R/M.  Each
##  S is run through Stage 1a (FS38_Cheap); one line per S:
##      n;P;N;R;M;eps;status;reason or candidates;ms
##  and the codes of the survivors are written to a family file
##      index;n;P;R:M:eps;code        (index = number of the survivor)
##  for Stage 1b and Stage 2 (family "pc2fibre").
##
##  usage: gap -q -b -l ";<repo>/gap" pclass2/fibre.g -c 'FB_Run( 2, "pclass2/fibre_n2.txt", "pclass2/fibre_n2_groups.txt", [ 1, 9310 ] ); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/stage1a.g" ) );

# the maximal subgroups of G up to Aut(G): representatives (as subgroups of G)
FB_MaximalClasses := function( G, filter )
    local A, phi, F, V, hyps, mats, gens, orbs, act, res, pcgs, d, base, U;
    phi := NaturalHomomorphismByNormalSubgroup( G, FrattiniSubgroup( G ) );
    F := Image( phi );
    pcgs := Pcgs( F );
    d := Length( pcgs );
    A := AutomorphismGroupPGroup( G );
    # the action of the automorphisms on G/Phi(G), as matrices
    mats := List( Concatenation( A.glAutos, A.agAutos ), a -> List( pcgs, x -> ExponentsOfPcElement( pcgs, Image( phi, ImagesRepresentative( a, PreImagesRepresentative( phi, x ) ) ) ) ) * One( GF( 3 ) ) );
    if Length( mats ) = 0 then mats := [ IdentityMat( d, GF( 3 ) ) ]; fi;
    # hyperplanes as the kernels of non-zero functionals (row vectors up to scalars), acted on by the transposed inverses
    orbs := Orbits( Group( mats ), NormedRowVectors( GF( 3 )^d ), function( v, m ) return NormedRowVector( v * TransposedMat( m^-1 ) ); end );
    res := [];
    for base in List( orbs, o -> o[1] ) do
        U := PreImage( phi, Subgroup( F, List( NullspaceMat( TransposedMat( [ base ] ) ), v -> PcElementByExponents( pcgs, List( v, IntFFE ) ) ) ) );
        if filter( U ) then Add( res, U ); fi;
    od;
    return res;
end;

# the fibre products of (P, N) and (R, M): for eps = 1, 2 the subgroup
# < N x 1, 1 x M, (p0, r0^eps) > of P x R
FB_FibreProducts := function( P, N, R, M )
    local D, e1, e2, p0, r0, res, eps, S;
    D := DirectProduct( P, R );
    e1 := Embedding( D, 1 ); e2 := Embedding( D, 2 );
    p0 := First( GeneratorsOfGroup( P ), x -> not x in N );
    r0 := First( GeneratorsOfGroup( R ), x -> not x in M );
    res := [];
    for eps in [ 1, 2 ] do
        S := Subgroup( D, Concatenation( List( GeneratorsOfGroup( N ), x -> Image( e1, x ) ), List( GeneratorsOfGroup( M ), x -> Image( e2, x ) ),
                                       [ Image( e1, p0 ) * Image( e2, r0^eps ) ] ) );
        Add( res, Image( IsomorphismPcGroup( S ) ) );
    od;
    return res;
end;

# the pairs (P, N): P of order 3^(n+1) and p-class 2 with an elementary abelian maximal subgroup N
FB_PairsP := function( n )
    local res, i, P, Ns;
    res := [];
    for i in [ 1 .. NrSmallGroups( 3^( n + 1 ) ) ] do
        P := SmallGroup( 3^( n + 1 ), i );
        if PClassPGroup( P ) <> 2 or IsAbelian( P ) then continue; fi;
        Ns := FB_MaximalClasses( P, U -> IsElementaryAbelian( U ) );
        Append( res, List( Ns, N -> [ i, P, N ] ) );
    od;
    return res;
end;

FB_Run := function( n, file, gfile, range )
    local pairsP, j, R, Ms, M, x, Ss, eps, S, r, t, line, nsurv, nall, k;
    pairsP := FB_PairsP( n );
    FS39_AppendLine( file, Concatenation( "# n = ", String( n ), ": ", String( Length( pairsP ) ), " pairs (P, N): ",
        String( List( pairsP, x -> x[1] ) ), "; R of order 3^", String( 9 - n ), ", numbers ", String( range ) ) );
    nsurv := 0; nall := 0;
    for j in [ range[1] .. Minimum( range[2], NrSmallGroups( 3^( 9 - n ) ) ) ] do
        R := SmallGroup( 3^( 9 - n ), j );
        if PClassPGroup( R ) > 2 then continue; fi;
        Ms := FB_MaximalClasses( R, U -> true );
        for k in [ 1 .. Length( Ms ) ] do
            M := Ms[k];
            for x in pairsP do
                Ss := FB_FibreProducts( x[2], x[3], R, M );
                for eps in [ 1, 2 ] do
                    S := Ss[eps];
                    nall := nall + 1;
                    t := Runtime();
                    r := FS38_Cheap( S );
                    line := Concatenation( String( n ), ";", String( x[1] ), ";", String( j ), ";", String( k ), ";", String( eps ), ";", r.status, ";" );
                    if r.status = "reject" then
                        Append( line, r.reason );
                    else
                        Append( line, ReplacedString( String( List( r.cands, c -> [ c.order, c.index, c.elab, c.abelian, c.rank ] ) ), " ", "" ) );
                        nsurv := nsurv + 1;
                        FS39_AppendLine( gfile, Concatenation( String( n ), ";", String( x[1] ), ";", String( j ), ":", String( k ), ":", String( eps ), ";",
                                                               String( CodePcGroup( S ) ) ) );
                    fi;
                    FS39_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
                od;
            od;
        od;
    od;
    FS39_AppendLine( file, Concatenation( "# done: ", String( nall ), " fibre products, ", String( nsurv ), " survive Stage 1a" ) );
end;
