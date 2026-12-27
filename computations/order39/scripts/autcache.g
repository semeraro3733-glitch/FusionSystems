#############################################################################
##
##  autcache.g   Aut(P) and Out(P) for P = 3^{1+2}_+ x 3^k (exponent 3)
##               transported from the first such P of the same order met in
##               the GAP process (9 December 2026; FS39_AUTCACHE).  Read
##               and switched on by scripts/stage2.g since 9 December 2026,
##               after the checks of validation/autcache/README.md; read
##               on its own it stays off unless FS39_AUTCACHE is true.
##
##  Lemma.  Let X be a 3-group of order 3^n (n >= 4) with |X'| = 3,
##  |Z(X)| = 3^(n-2) and exponent 3.  Let x1, x2 represent a basis of
##  X/Z(X), and e1, ..., ek (k = n - 3) represent a basis of Z(X)/X'.  Then
##  z = [x1, x2] generates X', and x1, x2, e1, ..., ek generate X subject
##  to the relations of 3^{1+2}_+ x 3^k (exponent 3, [x1, x2] central of
##  order 3, the e_i central of order 3); so for two such groups X, X0 of
##  the same order the map on these generators extends to an isomorphism.
##  Proof.  The commutator map is an alternating form on X/Z(X) = 3^2 with
##  values in X' = 3, non-zero as X is not abelian, so [x1, x2] <> 1.  Z(X)
##  has exponent 3, so it is elementary abelian and <e1, ..., ek> is a
##  complement of X' in it.  The subgroup H = <x1, x2> has H' = X' and
##  H/H' of order 9 (x1, x2 are independent modulo Z(X) >= X'), so |H| = 27
##  and H = 3^{1+2}_+ (exponent 3); H meets <e_i> trivially (an element of
##  H in Z(X) lies in Z(H) = X'), and H <e_i> has order 27 * 3^k = |X|, a
##  central product which is direct.  The same holds in X0, and an
##  isomorphism of the factors gives one of the products.
##
##  The handle of X (FS_AutHandle) is then that of X0 conjugated by the
##  isomorphism phi : X -> X0: the same model and Inn (Inn(X) corresponds to
##  Inn(X0)), to(a) = to0(phi^-1 a phi), from(x) = phi from0(x) phi^-1, and
##  Out(X) = Out(X0) with the same homomorphism q of the model (FS_OutData).
##  The package and the scripts only use the handle through these maps, the
##  model, Inn and Out (and autrec.glAutos/agAutos, which are transported).
##  For the q425 groups of r4c3 this saves Aut(P) and Out(P) of the two
##  classes 3^{1+2}_+ x 3^4 (about 17 s each, mostly Out(P) through a
##  permutation representation of degree 972).
##
if not IsBound( FS39_AUTCACHE ) then FS39_AUTCACHE := false; fi;
if not IsBound( FS39_AutCacheReps ) then FS39_AutCacheReps := []; fi;
if not IsBound( FS39_AutCacheHits ) then FS39_AutCacheHits := 0; fi;

# [x1, x2, e1, ..., ek] as in the lemma, or fail if X is not 3^{1+2}_+ x 3^k of exponent 3
FS39_HeisenbergProductGens := function( X )
    local Z, D, xs, es;
    if not IsPcGroup( X ) and not ( HasParent( X ) and IsPcGroup( Parent( X ) ) ) then return fail; fi;
    if Size( X ) < 3^4 or PrimePGroup( X ) <> 3 then return fail; fi;
    D := DerivedSubgroup( X );
    if Size( D ) <> 3 then return fail; fi;
    Z := Centre( X );
    if Size( Z ) * 9 <> Size( X ) or Exponent( X ) <> 3 then return fail; fi;
    xs := AsList( ModuloPcgs( X, Z ) );
    es := AsList( ModuloPcgs( Z, D ) );
    if Length( xs ) <> 2 or Length( es ) <> LogInt( Size( X ), 3 ) - 3 or IsOne( Comm( xs[1], xs[2] ) ) then return fail; fi;
    return Concatenation( xs, es );
end;

FS39_AutCacheHandle := function( X )
    local gens, n, r, h0, X0, gens0, phi, psi, pX, p0, toX0, fromX0, h;
    if not FS39_AUTCACHE then return fail; fi;
    gens := FS39_HeisenbergProductGens( X );
    if gens = fail then return fail; fi;
    n := LogInt( Size( X ), 3 );
    r := First( FS39_AutCacheReps, r -> r.n = n );
    if r = fail then
        # the first group of this order: its handle is computed as usual (the hook returns fail)
        Add( FS39_AutCacheReps, rec( n := n, X0 := X, gens0 := gens ) );
        return fail;
    fi;
    X0 := r.X0; gens0 := r.gens0;
    if IsIdenticalObj( X0, X ) then return fail; fi;
    h0 := FS_AutHandle( X0 );
    phi := GroupHomomorphismByImagesNC( X, X0, gens, gens0 );
    psi := GroupHomomorphismByImagesNC( X0, X, gens0, gens );
    pX := AsList( Pcgs( X ) ); p0 := AsList( Pcgs( X0 ) );
    # an automorphism a of X as the automorphism phi^-1 a phi of X0, and back
    toX0 := a -> GroupHomomorphismByImagesNC( X0, X0, p0,
                     List( p0, y -> ImagesRepresentative( phi, ImagesRepresentative( a, ImagesRepresentative( psi, y ) ) ) ) );
    fromX0 := b -> GroupHomomorphismByImagesNC( X, X, pX,
                     List( pX, x -> ImagesRepresentative( psi, ImagesRepresentative( b, ImagesRepresentative( phi, x ) ) ) ) );
    h := rec( X := X, p := 3, ispc := h0.ispc, model := h0.model, inn := h0.inn, cachedFrom := X0, phi := phi );
    h.to := a -> h0.to( toX0( a ) );
    h.from := x -> fromX0( h0.from( x ) );
    h.group := GroupByGenerators( List( GeneratorsOfGroup( h0.group ), fromX0 ), IdentityMapping( X ) );
    SetIsGroupOfAutomorphisms( h.group, true );
    if HasSize( h0.group ) then SetSize( h.group, Size( h0.group ) ); fi;
    if IsBound( h0.autrec ) and IsRecord( h0.autrec ) and IsBound( h0.autrec.glAutos ) and IsBound( h0.autrec.agAutos ) then
        h.autrec := rec( glAutos := List( h0.autrec.glAutos, fromX0 ), agAutos := List( h0.autrec.agAutos, fromX0 ) );
        if IsBound( h0.autrec.glOrder ) then h.autrec.glOrder := h0.autrec.glOrder; fi;
        if IsBound( h0.autrec.size ) then h.autrec.size := h0.autrec.size; fi;
    fi;
    # Out(X) = Out(X0): the same homomorphism of the model (computed for X0 now if it was not yet)
    h.out := FS_OutData( X0 );
    FS39_AutCacheHits := FS39_AutCacheHits + 1;
    Info( InfoFusionSystems, 2, "autcache.g: Aut and Out of 3^{1+2}_+ x 3^", n - 3, " transported from the first such subgroup of the process" );
    return h;
end;

# the hook, after the hooks set before (3^{1+2n}_+ in extraspecial.g, UT_3(27) in stage2.g); read once
if not IsBound( FS39_AutHandleHookBeforeCache ) then
    FS39_AutHandleHookBeforeCache := FS_Options.autHandleHook;
    FS_Options.autHandleHook := function( X )
        local h;
        if FS39_AutHandleHookBeforeCache <> fail then
            h := FS39_AutHandleHookBeforeCache( X );
            if h <> fail then return h; fi;
        fi;
        return FS39_AutCacheHandle( X );
    end;
fi;
