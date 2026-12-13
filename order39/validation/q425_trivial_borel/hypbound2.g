#############################################################################
##
##  hypbound2.g  (13 December 2026)
##
##  The hyperfocal bound of hypbound.g for every Borel subgroup, not only Aut_F(S) = Inn(S) (notes.md,
##  "General Borel subgroups").  B = Aut_F(S) = Inn(S) K with K = borel.model a 3'-group.  For a
##  proto-essential S-class representative P (proto.sreps[i]) with T = Aut_S(P), W = N_Aut(P)(T),
##  Aut_B(P) = the automorphisms of P induced by N_B(P), and the closures of P (the candidates for
##  O^{3'}(Aut_F(P)) up to W-conjugacy, transported to P by the package):
##    U(P) = the smallest W-invariant subgroup of P containing [P, O^3(K0)] for the closures K0 such that
##           N_{K0}(T) is W-conjugate into Aut_B(P), if P is maxenough (no S-conjugate of N_S(P) lies in a
##           proto-essential subgroup of order >= |N_S(P)|) and the candidates are closures without extra data;
##    U(P) = P otherwise.
##  H = the smallest subgroup of S that is normal in S, invariant under K and contains [S, K] and all U(P).
##  Every saturated F with Aut_F(S) = B whose essential subgroups and automizers are among the setup's has
##  hyp(F) <= H; if H < S, then O^3(F) < F and the Borel subgroup is skipped (0 p-perfect systems).
##  For Aut_F(S) = Inn(S) this is the bound of hypbound.g (Aut_B(P) = T: the closures with N_{K0}(T) = T).
##  If the enumeration of automizer candidates was incomplete, nothing is skipped.
##
##  Reading this file replaces FS_FusionSystemsForBorel by a wrapper (on top of the package function; the
##  wrapper of hypbound.g, if it was read before, is bypassed since this one covers it).
##
#############################################################################

# [P, Y] for a list auts of automorphisms of P: the smallest subgroup containing the commutators
# x^-1 x^a (x in a generating set of P, a in auts) and invariant under P and auts
FS39_HB2_Comm := function( P, auts )
    local D, gens, changed, a, g, x;
    gens := AsList( Pcgs( P ) );
    D := SubgroupNC( P, Concatenation( [ One( P ) ], List( Cartesian( gens, auts ), x -> x[1]^-1 * ImagesRepresentative( x[2], x[1] ) ) ) );
    repeat
        changed := false;
        for x in ShallowCopy( GeneratorsOfGroup( D ) ) do
            for g in gens do if not x^g in D then D := ClosureGroup( D, x^g ); changed := true; fi; od;
            for a in auts do if not ImagesRepresentative( a, x ) in D then D := ClosureGroup( D, ImagesRepresentative( a, x ) ); changed := true; fi; od;
        od;
    until not changed;
    return D;
end;

# the smallest subgroup of P containing Y and invariant under the automorphisms auts and under conjugation
# by the elements of the list cgens (elements of a group containing P that normalize P)
FS39_HB2_Inv := function( P, Y, auts, cgens )
    local D, changed, x, a, g;
    D := Y;
    repeat
        changed := false;
        for x in ShallowCopy( GeneratorsOfGroup( D ) ) do
            for a in auts do if not ImagesRepresentative( a, x ) in D then D := ClosureGroup( D, ImagesRepresentative( a, x ) ); changed := true; fi; od;
            for g in cgens do if not x^g in D then D := ClosureGroup( D, x^g ); changed := true; fi; od;
        od;
    until not changed;
    return D;
end;

# O^p(K): the normal closure of the Sylow q-subgroups, q <> p
FS39_HB2_Op := function( K, p )
    return NormalClosure( K, Group( Concatenation( [ One( K ) ],
               Concatenation( List( Filtered( PrimeDivisors( Size( K ) ), q -> q <> p ), q -> GeneratorsOfGroup( SylowSubgroup( K, q ) ) ) ) ) ) );
end;

# per proto record: the subgroups [P, O^3(K0)] of the closures K0 of proto.sreps[i] and W, which do not
# depend on the Borel subgroup
if not IsBound( FS39_HB2_CACHE ) then FS39_HB2_CACHE := rec( proto := fail, data := [] ); fi;

FS39_HB2_ClassData := function( S, F0, proto, classcands, i )
    local p, P, cc, h, T, W, Wauts, comms, nts, K0;
    if not IsIdenticalObj( FS39_HB2_CACHE.proto, proto ) then
        FS39_HB2_CACHE := rec( proto := proto, data := [] );
    fi;
    if IsBound( FS39_HB2_CACHE.data[i] ) then return FS39_HB2_CACHE.data[i]; fi;
    p := PrimePGroup( S );
    P := proto.sreps[i];
    cc := FS_TransportedCandidates( proto, classcands, i );
    if not ( IsRecord( cc ) and IsBound( cc.kind ) and cc.kind = "closures" and IsBound( cc.closures )
             and IsBound( cc.extra ) and Length( cc.extra ) = 0 ) then
        FS39_HB2_CACHE.data[i] := rec( closures := false );
        return FS39_HB2_CACHE.data[i];
    fi;
    h := FS_AutHandle( P );
    T := FS_AutSubgroup( h, FS_AutSGenerators( F0, P ) );
    if IsBound( h.closureNT ) and h.closureNT.T = T then W := h.closureNT.W; else W := Normalizer( h.model, T ); fi;
    Wauts := List( GeneratorsOfGroup( W ), x -> FS_AsHom( h.from( x ), P ) );
    comms := []; nts := [];
    for K0 in cc.closures do
        Add( comms, FS39_HB2_Comm( P, List( GeneratorsOfGroup( FS39_HB2_Op( K0, p ) ), x -> FS_AsHom( h.from( x ), P ) ) ) );
        Add( nts, Normalizer( K0, T ) );
    od;
    FS39_HB2_CACHE.data[i] := rec( closures := true, h := h, T := T, W := W, Wauts := Wauts, comms := comms, nts := nts );
    return FS39_HB2_CACHE.data[i];
end;

FS39_BorelHypBound := function( S, borel, proto, classcands )
    local p, F0, kgens, U, info, me, i, P, N, d, AB, Hc, subs, Y, nk, j, NK, ok, m, SK, H, Hold;
    p := PrimePGroup( S );
    FS_RealizeBorel( borel );
    F0 := FusionSystem( S, borel.gens, [], [] );
    F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    kgens := borel.gens;
    U := []; info := []; me := [];
    for i in [ 1 .. Length( proto.sreps ) ] do
        P := proto.sreps[i];
        N := Normalizer( S, P );
        me[i] := not ForAny( proto.sreps, Q -> Size( Q ) >= Size( N ) and
                     ForAny( RightTransversal( S, Normalizer( S, Q ) ), g -> IsSubset( Q^g, N ) ) );
        if not me[i] then
            U[i] := P; Add( info, [ Size( P ), "not maxenough" ] ); continue;
        fi;
        d := FS39_HB2_ClassData( S, F0, proto, classcands, i );
        if not d.closures then
            U[i] := P; Add( info, [ Size( P ), "not closures" ] ); continue;
        fi;
        AB := FS_AutSubgroup( d.h, FS_AutBGenerators( F0, P ) );
        if not IsSubset( AB, d.T ) or Size( AB ) mod Size( d.T ) <> 0 then
            Error( "hypbound2.g: Aut_S(P) not in Aut_B(P)" );
        fi;
        subs := fail;
        Y := TrivialSubgroup( P ); nk := 0;
        for j in [ 1 .. Length( d.comms ) ] do
            NK := d.nts[j];
            if Size( NK ) = Size( d.T ) then
                ok := true;
            elif Size( AB ) mod Size( NK ) <> 0 then
                ok := false;
            else
                # is some W-conjugate of N_{K0}(T) contained in Aut_B(P)?  (T is a normal Sylow 3-subgroup of
                # both; the candidates are T C0 for the subgroups C0 of a complement of T in Aut_B(P))
                if subs = fail then
                    Hc := ComplementClassesRepresentatives( AB, d.T );
                    if Length( Hc ) = 0 then Error( "hypbound2.g: no complement of T in Aut_B(P)" ); fi;
                    subs := List( AllSubgroups( Hc[1] ), C0 -> ClosureGroup( d.T, C0 ) );
                fi;
                m := Size( NK );
                ok := ForAny( subs, Z -> Size( Z ) = m and RepresentativeAction( d.W, NK, Z ) <> fail );
            fi;
            if ok then
                nk := nk + 1;
                Y := ClosureGroup( Y, d.comms[j] );
            fi;
        od;
        U[i] := FS39_HB2_Inv( P, Y, d.Wauts, [] );
        Add( info, [ Size( P ), Size( AB ) / Size( d.T ), Length( d.comms ), nk, Size( U[i] ) ] );
    od;
    # [S, K], normal in S and K-invariant
    SK := FS39_HB2_Comm( S, kgens );
    H := ClosureGroup( SK, Concatenation( [ One( S ) ], Concatenation( List( U, GeneratorsOfGroup ) ) ) );
    repeat
        Hold := Size( H );
        H := NormalClosure( S, H );
        H := FS39_HB2_Inv( S, H, kgens, [] );
    until Size( H ) = Hold;
    return rec( H := H, SK := SK, classes := info, maxenough := me, sizes := List( U, Size ) );
end;

if not IsBound( FS39_HB2_OrigForBorel ) then
    if IsBound( FS39_HB_OrigForBorel ) then
        FS39_HB2_OrigForBorel := FS39_HB_OrigForBorel;
    else
        FS39_HB2_OrigForBorel := FS_FusionSystemsForBorel;
    fi;
    FS39_HB2_LOG := [];
    MakeReadWriteGlobal( "FS_FusionSystemsForBorel" );
    FS_FusionSystemsForBorel := function( S, borel, proto, classcands, opts )
        local r, t, msg, out;
        FS_RealizeBorel( borel );
        if PrimePGroup( S ) = 3 and IsBound( opts.pPerfect ) and opts.pPerfect = true
           and not FS_Diagnostics.incomplete
           and not ( IsBound( FS39_PECRecord ) and IsList( FS39_PECRecord ) and ForAny( FS39_PECRecord, x -> IsRecord( x ) and IsBound( x.incomplete ) and x.incomplete = true ) ) then
            t := Runtime();
            r := FS39_BorelHypBound( S, borel, proto, classcands );
            msg := Concatenation( "# hypbound2.g, Borel subgroup with |Out_F(S)| = ", String( Size( borel.model ) ),
                       ": S-classes [|P|, |Aut_B(P):T|, closures, closures used, |U(P)|] ", String( r.classes ),
                       ", |[S, K]| = ", String( Size( r.SK ) ), "; H of order ", String( Size( r.H ) ), " of ", String( Size( S ) ),
                       " (", String( Runtime() - t ), " ms)" );
            if Size( r.H ) < Size( S ) then
                msg := Concatenation( msg, ": hyp(F) <= H < S, so O^3(F) < F for every saturated F here; Borel subgroup skipped" );
            fi;
            Add( FS39_HB2_LOG, msg );
            Print( msg, "\n" );
            if IsBound( FS39_HB_LOGFILE ) then
                out := OutputTextFile( FS39_HB_LOGFILE, true ); SetPrintFormattingStatus( out, false );
                AppendTo( out, msg, "\n" ); CloseStream( out );
            fi;
            if Size( r.H ) < Size( S ) then return []; fi;
        fi;
        return FS39_HB2_OrigForBorel( S, borel, proto, classcands, opts );
    end;
    MakeReadOnlyGlobal( "FS_FusionSystemsForBorel" );
fi;
