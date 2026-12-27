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
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1a.g" ) );
# the fusion-pattern test of Stage 2 (../scripts/pattern32.g), and the candidates which cannot be
# essential on a group of p-class 2 (Lemmas 1, 4, 9 of notes.md, ../scripts/pclass2_filter.g)
Read( FS39_Path( "scripts/pattern32.g" ) );
Read( FS39_Path( "scripts/pclass2_filter.g" ) );

# FS38_Cheap followed by these two filters, which drop candidates and apply the rules (R3a),
# (R3), (R3') of Stage 1a to the others, as Stage 2 does (from 18 November 2026, 11:10 UTC;
# the lines written before have the plain Stage 1a outcome)
FB_Cheap := function( S )
    local r, f, filt;
    r := FS38_Cheap( S );
    for filt in [ FS39_Pattern32Filter, FS39_PClass2Filter ] do
        if r.status <> "survive" then return r; fi;
        f := filt( S, r );
        if f <> fail then
            if f.status = "reject" then return rec( status := "reject", reason := f.log ); fi;
            r := f.cheap;
        fi;
    od;
    return r;
end;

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

# the groups R already finished in an interrupted run of a chunk: the numbers R occurring in the
# output, except the last one, whose lines are removed (from the output and the survivors) so
# that it is done again; the counts of the finished part are returned as well
FB_Resume := function( file, gfile )
    local lines, rs, jmax, keep, w, glines, nall, nsurv;
    if not IsExistingFile( file ) then return rec( done := [], nall := 0, nsurv := 0 ); fi;
    lines := Filtered( SplitString( StringFile( file ), "\n" ), l -> Length( l ) > 0 );
    rs := List( Filtered( lines, l -> l[1] <> '#' ), l -> Int( SplitString( l, ";" )[3] ) );
    if Length( rs ) = 0 then PrintTo( file, "" ); if IsExistingFile( gfile ) then PrintTo( gfile, "" ); fi; return rec( done := [], nall := 0, nsurv := 0 ); fi;
    jmax := Maximum( rs );
    keep := Filtered( lines, l -> l[1] <> '#' and Int( SplitString( l, ";" )[3] ) <> jmax );
    PrintTo( file, "" );
    for w in keep do FS39_AppendLine( file, w ); od;
    nall := Length( keep );
    nsurv := Number( keep, l -> SplitString( l, ";" )[6] = "survive" );
    if IsExistingFile( gfile ) then
        glines := Filtered( SplitString( StringFile( gfile ), "\n" ), l -> Length( l ) > 0 );
        glines := Filtered( glines, l -> Int( SplitString( SplitString( l, ";" )[3], ":" )[1] ) <> jmax );
        PrintTo( gfile, "" );
        for w in glines do FS39_AppendLine( gfile, w ); od;
    fi;
    return rec( done := Difference( Set( rs ), [ jmax ] ), nall := nall, nsurv := nsurv );
end;

FB_Run := function( n, file, gfile, range )
    local pairsP, j, R, Ms, M, x, Ss, eps, S, r, t, line, nsurv, nall, k, resume;
    pairsP := FB_PairsP( n );
    # Lemma 10 (notes.md): for n = 2 only P = 3^(1+2)_+ = SmallGroup(27, 3), with the first
    # identification of P/N~ and R/M (eps = 1); the chunks begun before (n2_392 .. n2_5892, up to
    # R = 6157) contain all four combinations
    if n = 2 then pairsP := Filtered( pairsP, x -> x[1] = 3 ); fi;
    # (an interrupted run of this chunk is continued)
    resume := FB_Resume( file, gfile );
    FS39_AppendLine( file, Concatenation( "# n = ", String( n ), ": ", String( Length( pairsP ) ), " pairs (P, N): ",
        String( List( pairsP, x -> x[1] ) ), "; R of order 3^", String( 9 - n ), ", numbers ", String( range ),
        "; ", String( Length( resume.done ) ), " groups R finished before" ) );
    nsurv := resume.nsurv; nall := resume.nall;
    for j in [ range[1] .. Minimum( range[2], NrSmallGroups( 3^( 9 - n ) ) ) ] do
        if j in resume.done then continue; fi;
        R := SmallGroup( 3^( 9 - n ), j );
        if PClassPGroup( R ) > 2 then continue; fi;
        Ms := FB_MaximalClasses( R, U -> true );
        for k in [ 1 .. Length( Ms ) ] do
            M := Ms[k];
            for x in pairsP do
                Ss := FB_FibreProducts( x[2], x[3], R, M );
                for eps in Filtered( [ 1, 2 ], e -> n <> 2 or e = 1 ) do
                    S := Ss[eps];
                    nall := nall + 1;
                    t := Runtime();
                    r := FB_Cheap( S );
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

#############################################################################
##
##  a = 1, n = 7, 8: P = N <t> with N = 3^n elementary abelian, constructed
##  directly (SmallGroups of order 3^8 would have to be searched): t acts on
##  N as u with k Jordan blocks of size 2 (quadratic, p-class 2), and t^3 = c
##  in C_N(u): c = 1, c in [N, u] \ 1, or c in C_N(u) \ [N, u] (the orbits of
##  C_GL(N)(u) on C_N(u); c does not depend on the choice of t in its coset,
##  as (tm)^3 = t^3 m^(1 + u + u^2) and 1 + u + u^2 = (u - 1)^2 = 0).
##
FB_DirectP := function( n, k, ctype )
    local F, g, coll, i, P, N;
    F := FreeGroup( n + 1 );
    g := GeneratorsOfGroup( F );          # g[1] = t, g[1 + i] = e_i
    coll := SingleCollector( F, List( [ 1 .. n + 1 ], i -> 3 ) );
    for i in [ 1 .. k ] do
        SetConjugate( coll, 2 * i, 1, g[ 2 * i ] * g[ 2 * i + 1 ] );      # e_{2i-1}^t = e_{2i-1} e_{2i}
    od;
    if ctype = 2 then SetPower( coll, 1, g[3] ); fi;                       # t^3 = e_2 in [N, u]
    if ctype = 3 then
        if n <= 2 * k then return fail; fi;
        SetPower( coll, 1, g[ 2 * k + 2 ] );                               # t^3 = e_{2k+1}, fixed, not in [N, u]
    fi;
    P := GroupByRwsNC( coll );
    N := Subgroup( P, Pcgs( P ){[ 2 .. n + 1 ]} );
    return [ P, N ];
end;

FB_RunDirect := function( n, file, gfile )
    local k, ctype, x, P, N, Rs, R, M, Ss, eps, S, r, t, line, nall, nsurv, lab;
    nall := 0; nsurv := 0;
    for k in [ 1 .. Int( n / 2 ) ] do
        for ctype in [ 1, 2, 3 ] do
            x := FB_DirectP( n, k, ctype );
            if x = fail then continue; fi;
            P := x[1]; N := x[2];
            if n = 8 then
                Rs := [ [ "C3", CyclicGroup( IsPcGroup, 3 ), TrivialSubgroup( CyclicGroup( IsPcGroup, 3 ) ) ] ];
            else
                Rs := [];
                for R in [ CyclicGroup( IsPcGroup, 9 ), ElementaryAbelianGroup( IsPcGroup, 9 ) ] do
                    Add( Rs, [ StructureDescription( R ), R, FB_MaximalClasses( R, U -> true )[1] ] );
                od;
            fi;
            for R in Rs do
                if n = 8 then
                    Ss := [ P ];
                else
                    Ss := FB_FibreProducts( P, N, R[2], R[3] );
                fi;
                for eps in [ 1 .. Length( Ss ) ] do
                    S := Ss[eps];
                    nall := nall + 1;
                    lab := Concatenation( String( n ), ";k", String( k ), "c", String( ctype ), ";", R[1], ";1;", String( eps ) );
                    if Size( S ) <> 3^9 or PClassPGroup( S ) <> 2 then
                        FS39_AppendLine( file, Concatenation( lab, ";skip;order ", String( Size( S ) ), ", p-class ", String( PClassPGroup( S ) ) ) );
                        continue;
                    fi;
                    t := Runtime();
                    r := FB_Cheap( S );
                    line := Concatenation( lab, ";", r.status, ";" );
                    if r.status = "reject" then
                        Append( line, r.reason );
                    else
                        Append( line, ReplacedString( String( List( r.cands, c -> [ c.order, c.index, c.elab, c.abelian, c.rank ] ) ), " ", "" ) );
                        nsurv := nsurv + 1;
                        FS39_AppendLine( gfile, Concatenation( lab, ";", String( CodePcGroup( S ) ) ) );
                    fi;
                    FS39_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
                od;
            od;
        od;
    od;
    FS39_AppendLine( file, Concatenation( "# done: ", String( nall ), " groups, ", String( nsurv ), " survive Stage 1a" ) );
end;

#############################################################################
##
##  a = 2 (essential subgroups of index 9): N~ = 3^4 is a natural SL_2(9)-module
##  (Lemma 8: [V_E, D] for the central involution z of SL_2(9)), P = S/C~ of
##  order 3^6 with P/N~ = 3^2 acting on N~ as a Sylow 3-subgroup of SL_2(9),
##  and R = S/N~ of order 3^5 with R/C~ = 3^2.  S is the fibre product of P and
##  R over an isomorphism theta: P/N~ -> R/C~, taken up to the actions of the
##  stabilisers of N~ in Aut(P) and of C~ in Aut(R) (double cosets in GL_2(3)).
##

# the stabiliser of the normal subgroup H in Aut(G), acting on G/H, as matrices
# w.r.t. the pcgs pcQ of G/H (a modulo pcgs)
FB_StabImage := function( G, H, pcQ )
    local A, auts, AG, St, mat;
    A := AutomorphismGroupPGroup( G );
    auts := Concatenation( A.glAutos, A.agAutos );
    if Length( auts ) = 0 then return Group( IdentityMat( Length( pcQ ), GF( 3 ) ) ); fi;
    AG := Group( auts );
    St := Stabilizer( AG, H, function( U, a ) return Image( a, U ); end );
    mat := a -> List( pcQ, x -> ExponentsOfPcElement( pcQ, ImagesRepresentative( a, x ) ) ) * One( GF( 3 ) );
    return Group( List( GeneratorsOfGroup( St ), mat ), IdentityMat( Length( pcQ ), GF( 3 ) ) );
end;

# P of order 3^6, p-class 2, with N elementary abelian normal of order 81, P/N = 3^2,
# C_N(P) = [N, P] of order 9 and C_N(x) = C_N(P) for every x outside N (the action of a
# Sylow 3-subgroup of SL_2(9) on its natural module, see notes.md, Lemma 6)
FB_PairsPA2 := function()
    local res, i, P, Ns, N, pcN, ok, x, CN, reps;
    res := [];
    for i in [ 1 .. NrSmallGroups( 729 ) ] do
        P := SmallGroup( 729, i );
        if PClassPGroup( P ) <> 2 then continue; fi;
        Ns := Filtered( NormalSubgroups( P ), U -> Size( U ) = 81 and IsElementaryAbelian( U ) and IsElementaryAbelian( P / U ) );
        reps := [];
        for N in Ns do
            CN := Centralizer( N, P );
            if Size( CN ) <> 9 or CommutatorSubgroup( N, P ) <> CN then continue; fi;
            if not ForAll( Filtered( Elements( P ), y -> not y in N ), y -> Size( Centralizer( N, y ) ) = 9 ) then continue; fi;
            Add( reps, N );
        od;
        # up to Aut(P)
        if Length( reps ) > 1 then
            x := Group( Concatenation( AutomorphismGroupPGroup( P ).glAutos, AutomorphismGroupPGroup( P ).agAutos ) );
            reps := List( OrbitsDomain( x, reps, function( U, a ) return Image( a, U ); end ), o -> o[1] );
        fi;
        Append( res, List( reps, N -> [ i, P, N ] ) );
    od;
    return res;
end;

FB_RunA2 := function( file, gfile )
    local pairsP, j, R, phiR, FR, pcF, d, A, mats, subs, orbs, Cs, C, x, P, N, pcQP, pcQR, AP, AR, GL2, dcs, th, D,
          e1, e2, gensP, gensR, S, r, t, line, nall, nsurv, k, base, m, lab, imgs;
    pairsP := FB_PairsPA2();
    FS39_AppendLine( file, Concatenation( "# a = 2: ", String( Length( pairsP ) ), " pairs (P, N~): ", String( List( pairsP, x -> x[1] ) ) ) );
    GL2 := GL( 2, 3 );
    nall := 0; nsurv := 0;
    for j in [ 1 .. NrSmallGroups( 243 ) ] do
        R := SmallGroup( 243, j );
        if PClassPGroup( R ) > 2 or RankPGroup( R ) < 2 then continue; fi;
        # the normal subgroups C >= Phi(R) with R/C = 3^2, up to Aut(R): codimension-2 subspaces of R/Phi(R)
        phiR := NaturalHomomorphismByNormalSubgroup( R, FrattiniSubgroup( R ) );
        FR := Image( phiR ); pcF := Pcgs( FR ); d := Length( pcF );
        A := AutomorphismGroupPGroup( R );
        mats := List( Concatenation( A.glAutos, A.agAutos ), a -> List( pcF, y -> ExponentsOfPcElement( pcF, Image( phiR, ImagesRepresentative( a, PreImagesRepresentative( phiR, y ) ) ) ) ) * One( GF( 3 ) ) );
        if Length( mats ) = 0 then mats := [ IdentityMat( d, GF( 3 ) ) ]; fi;
        subs := List( AsList( Subspaces( GF( 3 )^d, d - 2 ) ), U -> ShallowCopy( BasisVectors( CanonicalBasis( U ) ) ) );
        orbs := OrbitsDomain( Group( mats ), subs, function( b, m ) local c; c := List( b, v -> v * m ); return ShallowCopy( BasisVectors( CanonicalBasis( VectorSpace( GF( 3 ), c, Zero( GF( 3 )^d ) ) ) ) ); end );
        Cs := List( orbs, o -> PreImage( phiR, Subgroup( FR, List( o[1], v -> PcElementByExponents( pcF, List( v, IntFFE ) ) ) ) ) );
        if d = 2 then Cs := [ FrattiniSubgroup( R ) ]; fi;
        for k in [ 1 .. Length( Cs ) ] do
            C := Cs[k];
            pcQR := Pcgs( R ) mod InducedPcgs( Pcgs( R ), C );
            AR := FB_StabImage( R, C, pcQR );
            for x in pairsP do
                P := x[2]; N := x[3];
                pcQP := Pcgs( P ) mod InducedPcgs( Pcgs( P ), N );
                AP := FB_StabImage( P, N, pcQP );
                # theta given by a matrix th: the generator pcQP[i] goes to the element of R/C with exponents th[i]
                dcs := List( DoubleCosets( GL2, Subgroup( GL2, GeneratorsOfGroup( AP ) ), Subgroup( GL2, GeneratorsOfGroup( AR ) ) ), Representative );
                for th in dcs do
                    D := DirectProduct( P, R ); e1 := Embedding( D, 1 ); e2 := Embedding( D, 2 );
                    gensP := List( [ 1, 2 ], i -> Image( e1, pcQP[i] ) * Image( e2, Product( [ 1, 2 ], l -> pcQR[l]^IntFFE( th[i][l] ) ) ) );
                    S := Subgroup( D, Concatenation( List( GeneratorsOfGroup( N ), y -> Image( e1, y ) ), List( GeneratorsOfGroup( C ), y -> Image( e2, y ) ), gensP ) );
                    S := Image( IsomorphismPcGroup( S ) );
                    nall := nall + 1;
                    lab := Concatenation( "a2;", String( x[1] ), ";", String( j ), ";", String( k ), ";", String( Position( dcs, th ) ) );
                    if Size( S ) <> 3^9 or PClassPGroup( S ) > 2 then
                        FS39_AppendLine( file, Concatenation( lab, ";skip;order ", String( Size( S ) ), ", p-class ", String( PClassPGroup( S ) ) ) );
                        continue;
                    fi;
                    t := Runtime();
                    r := FB_Cheap( S );
                    line := Concatenation( lab, ";", r.status, ";" );
                    if r.status = "reject" then
                        Append( line, r.reason );
                    else
                        Append( line, ReplacedString( String( List( r.cands, c -> [ c.order, c.index, c.elab, c.abelian, c.rank ] ) ), " ", "" ) );
                        nsurv := nsurv + 1;
                        FS39_AppendLine( gfile, Concatenation( lab, ";", String( CodePcGroup( S ) ) ) );
                    fi;
                    FS39_AppendLine( file, Concatenation( line, ";", String( Runtime() - t ) ) );
                od;
            od;
        od;
    od;
    FS39_AppendLine( file, Concatenation( "# done: ", String( nall ), " fibre products, ", String( nsurv ), " survive Stage 1a" ) );
end;
