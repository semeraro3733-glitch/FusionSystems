#############################################################################
##
##  layer_closures.g   t-closures of Out(P) for a non-abelian proto-essential
##                     subgroup P with |Out_S(P)| = 3 through the action on
##                     the layers of P/Phi(P).
##
##  Let V = P/Phi(P) and let W be the image of Z(P) in V (or any
##  Out(P)-invariant subspace).  Every automorphism of P acts on W and on
##  V/W; the kernel of the induced map phi: Out(P) -> GL(W) x GL(V/W) is a
##  3-group.  When ker(phi) = O_3(Out(P)) =: R and phi is onto the full
##  product (the case of P = 3^{1+2} x 3^4, where Out(P)/R = GL_2(3) x
##  GL_4(3)), the closures of the image of t in Out(P)/R are the closures of
##  the product (CC_ProductClosures, from the GL_k(3) tables), and the
##  closures of Out(P) are their complements over R (FS_LiftClosures).
##  Returns fail when these conditions do not hold.
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/cyclic_closures.g" ) );

FS38_LayerClosures := function( S, P )
    local h, outd, Mbar, T, Tbar, tb, R, nat, Gbar, xb, Phi, nphi, V, pcgsV, n, W, Wbasis, k, comp, B, Binv,
          matOf, gensG, imgs, Prod, psi, F, t1, t2, Kbars, Kgens, Kb, res, cls, blockmat, img, tn, i, j, t0;
    t0 := Runtime();
    F := GF( 3 );
    h := FS_AutHandle( P );
    outd := FS_OutData( P );
    Mbar := outd.Mbar;
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) );
    Tbar := Image( outd.q, T );
    if Size( Tbar ) <> 3 then return fail; fi;
    tb := First( GeneratorsOfGroup( Tbar ), g -> not IsOne( g ) );
    R := PCore( Mbar, 3 );
    nat := NaturalHomomorphismByNormalSubgroup( Mbar, R );
    Gbar := Image( nat );
    xb := ImageElm( nat, tb );
    if IsOne( xb ) then return rec( kind := "closures", closures := [ T ], extra := [] ); fi;
    # V = P/Phi(P), W = image of Z(P)
    Phi := FrattiniSubgroup( P );
    nphi := NaturalHomomorphismByNormalSubgroup( P, Phi );
    V := Image( nphi );
    pcgsV := Pcgs( V );
    n := Length( pcgsV );
    W := Image( nphi, Center( P ) );
    if Size( W ) = 1 or Size( W ) = Size( V ) then return fail; fi;
    Wbasis := List( Pcgs( W ), w -> ExponentsOfPcElement( pcgsV, w ) * One( F ) );
    Wbasis := List( Wbasis, ShallowCopy ); TriangulizeMat( Wbasis );
    k := Length( Wbasis );
    comp := BaseSteinitzVectors( IdentityMat( n, F ), Wbasis ).factorspace;
    B := ImmutableMatrix( F, Concatenation( Wbasis, comp ) );   # new basis: W first
    Binv := B^-1;
    # the matrix of an automorphism (element of the model) on V in the new basis
    matOf := function( x )
        local aut, m;
        aut := h.from( x );
        m := List( pcgsV, v -> ExponentsOfPcElement( pcgsV, ImageElm( nphi, ImagesRepresentative( aut, PreImagesRepresentative( nphi, v ) ) ) ) * One( F ) );
        m := B * ImmutableMatrix( F, m ) * Binv;
        return m;
    end;
    blockmat := function( m )
        local r;
        r := NullMat( n, n, F );
        r{[ 1 .. k ]}{[ 1 .. k ]} := m{[ 1 .. k ]}{[ 1 .. k ]};
        r{[ k + 1 .. n ]}{[ k + 1 .. n ]} := m{[ k + 1 .. n ]}{[ k + 1 .. n ]};
        return ImmutableMatrix( F, r );
    end;
    # phi on Gbar: through preimages in Mbar and the model
    gensG := GeneratorsOfGroup( Gbar );
    imgs := [];
    for i in [ 1 .. Length( gensG ) ] do
        img := PreImagesRepresentative( outd.q, PreImagesRepresentative( nat, gensG[i] ) );
        tn := matOf( img );
        if not IsZero( tn{[ 1 .. k ]}{[ k + 1 .. n ]} ) then Error( "W is not invariant" ); fi;
        Add( imgs, blockmat( tn ) );
    od;
    Prod := Group( imgs );
    if Size( Prod ) <> Size( Gbar ) then
        Info( InfoFusionSystems, 1, "FS38_LayerClosures: the layer action is not faithful on Out(P)/O_3 (", Size( Prod ), " vs ", Size( Gbar ), ")" );
        return fail;
    fi;
    if Size( Prod ) <> Size( GL( k, 3 ) ) * Size( GL( n - k, 3 ) ) then
        Info( InfoFusionSystems, 1, "FS38_LayerClosures: the layer action is not the full product GL(", k, ",3) x GL(", n - k, ",3)" );
        return fail;
    fi;
    psi := GroupHomomorphismByImagesNC( Gbar, Prod, gensG, imgs );
    tn := matOf( PreImagesRepresentative( outd.q, tb ) );
    tn := blockmat( tn );
    t1 := ImmutableMatrix( F, tn{[ 1 .. k ]}{[ 1 .. k ]} );
    t2 := ImmutableMatrix( F, tn{[ k + 1 .. n ]}{[ k + 1 .. n ]} );
    Kbars := [];
    for Kgens in CC_ProductClosures( 3, k, n - k, t1, t2 ) do
        Kb := Group( List( Kgens, m -> PreImagesRepresentative( psi, m ) ), One( Gbar ) );
        if not xb in Kb then Error( "xbar not in the closure" ); fi;
        Add( Kbars, Kb );
    od;
    # (order 3^9, from 24 November 2026: with FS39_LAYER_FLAGLIFT the lift of ../order39/scripts/
    # flag_closures.g, FS39_FlagLift, which replaces FS_LiftClosures for the closures D<x> with
    # D = O_3'(Kbar) by the lift by elements and passes the others to FS_LiftClosures; the same
    # closures up to conjugation under C_Out(P)(t), ../order39/validation/flag_closures/layer_run1.out;
    # on by default in ../order39/scripts/flag_closures.g since 24 November 2026, about 13:15 UTC;
    # unbound, as in the order 3^8 scripts, it is off)
    if IsBound( FS39_LAYER_FLAGLIFT ) and FS39_LAYER_FLAGLIFT = true and IsBound( FS39_FlagLift ) then
        cls := FS39_FlagLift( Mbar, R, nat, Kbars, tb );
    else
        cls := FS_LiftClosures( Mbar, R, nat, Kbars, tb );
    fi;
    cls := FS_DedupConjugates( Concatenation( [ Tbar ], cls ), Centralizer( Mbar, tb ) );
    Info( InfoFusionSystems, 1, "FS38_LayerClosures: |Out(P)| = ", Size( Mbar ), ", |O_3| = ", Size( R ), ", Out/O_3 = GL(", k, ",3) x GL(", n - k, ",3): ",
          Length( Kbars ), " closures of the product, ", Length( cls ), " closures of Out(P) (", Runtime() - t0, " ms)" );
    res := rec( kind := "closures", closures := List( cls, K -> PreImage( outd.q, K ) ), extra := [] );
    return res;
end;
