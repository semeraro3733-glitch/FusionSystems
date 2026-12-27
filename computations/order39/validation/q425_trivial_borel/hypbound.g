#############################################################################
##
##  hypbound.g  (13 December 2026)
##
##  The hyperfocal bound for the Borel subgroup with Aut_F(S) = Inn(S) (notes.md in this directory), as a
##  wrapper around FS_FusionSystemsForBorel:  for p = 3, opts.pPerfect and a Borel subgroup with trivial
##  complement, FS39_TrivialBorelBound computes a normal subgroup H of S containing hyp(F) for every saturated
##  F on S with Aut_F(S) = Inn(S) whose essential subgroups and automizers are among the proto-essential
##  classes and candidates of the setup.  If H < S, every such F has O^3(F) < F, and the Borel subgroup is
##  skipped (0 systems); otherwise the package runs as before.  (The package itself skips this Borel subgroup
##  only for p >= 5.)
##
##  For a proto-essential class with representative A0, T = Aut_S(A0) and W = N_Aut(A0)(T):
##    U(A0) = the smallest W-invariant subgroup of A0 containing [A0, O^3(K)] for the closures K with
##            N_K(T) = T (a maxenough essential subgroup has N_{Aut_F(P)}(T) = T, so Aut_F(P) = K^w with
##            N_K(T) = T, w in W);  U(A0) = A0 if the candidates of the class are not given as closures
##            (or have extra data);
##  for an S-class representative P (path theta: A0 -> P):  U(P) = theta(U(A0)) if P is maxenough (no
##  S-conjugate of N_S(P) lies in a proto-essential subgroup of order >= |N_S(P)|; tested against all
##  proto-essential S-classes), and U(P) = P otherwise.  H = the normal closure in S of all U(P).
##  If the enumeration of automizer candidates was incomplete (FS_Diagnostics.incomplete, or a class of
##  FS39_PECRecord marked incomplete by the setup of scripts/stage2.g), nothing is skipped.
##
#############################################################################

# [P, Y] for a list auts of automorphisms of P: the smallest subgroup containing the commutators
# x^-1 x^a (x in a generating set of P, a in auts) and invariant under P and auts
FS39_HB_Comm := function( P, auts )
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

# the smallest subgroup of P containing Y and invariant under the automorphisms auts
FS39_HB_Inv := function( P, Y, auts )
    local D, changed, x, a;
    D := Y;
    repeat
        changed := false;
        for x in ShallowCopy( GeneratorsOfGroup( D ) ) do
            for a in auts do if not ImagesRepresentative( a, x ) in D then D := ClosureGroup( D, ImagesRepresentative( a, x ) ); changed := true; fi; od;
        od;
    until not changed;
    return D;
end;

# O^p(K): the normal closure of the Sylow q-subgroups, q <> p
FS39_HB_Op := function( K, p )
    return NormalClosure( K, Group( Concatenation( [ One( K ) ],
               Concatenation( List( Filtered( PrimeDivisors( Size( K ) ), q -> q <> p ), q -> GeneratorsOfGroup( SylowSubgroup( K, q ) ) ) ) ) ) );
end;

FS39_TrivialBorelBound := function( S, borel, proto, classcands )
    local p, F0, U, l, A0, cc, h, T, W, Y, K, nk, US, me, i, P, N, a, s, H, info;
    p := PrimePGroup( S );
    FS_RealizeBorel( borel );
    F0 := FusionSystem( S, borel.gens, [], [] );
    F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    U := []; info := [];
    for l in [ 1 .. Length( proto.autreps ) ] do
        A0 := proto.autreps[l];
        cc := classcands[l];
        if not ( IsRecord( cc ) and IsBound( cc.kind ) and cc.kind = "closures" and IsBound( cc.closures )
                 and IsBound( cc.extra ) and Length( cc.extra ) = 0 ) then
            U[l] := A0; Add( info, [ Size( A0 ), "not closures" ] ); continue;
        fi;
        h := FS_AutHandle( A0 );
        T := FS_AutSubgroup( h, FS_AutSGenerators( F0, A0 ) );
        W := Normalizer( h.model, T );
        Y := TrivialSubgroup( A0 ); nk := 0;
        for K in cc.closures do
            if Size( Normalizer( K, T ) ) = Size( T ) then
                nk := nk + 1;
                Y := ClosureGroup( Y, FS39_HB_Comm( A0, List( GeneratorsOfGroup( FS39_HB_Op( K, p ) ), x -> FS_AsHom( h.from( x ), A0 ) ) ) );
            fi;
        od;
        U[l] := FS39_HB_Inv( A0, Y, List( GeneratorsOfGroup( W ), x -> FS_AsHom( h.from( x ), A0 ) ) );
        Add( info, [ Size( A0 ), Length( cc.closures ), nk, Size( U[l] ) ] );
    od;
    US := []; me := [];
    for i in [ 1 .. Length( proto.sreps ) ] do
        P := proto.sreps[i];
        N := Normalizer( S, P );
        me[i] := not ForAny( proto.sreps, Q -> Size( Q ) >= Size( N ) and
                     ForAny( RightTransversal( S, Normalizer( S, Q ) ), g -> IsSubset( Q^g, N ) ) );
        if me[i] then
            l := proto.label[i]; a := proto.path[i][1]; s := proto.path[i][2];
            US[i] := SubgroupNC( S, Concatenation( [ One( S ) ], List( GeneratorsOfGroup( U[l] ), x -> ImagesRepresentative( a, x )^s ) ) );
        else
            US[i] := P;
        fi;
    od;
    H := NormalClosure( S, SubgroupNC( S, Concatenation( [ One( S ) ], Concatenation( List( US, GeneratorsOfGroup ) ) ) ) );
    return rec( H := H, classes := info, maxenough := me, sizes := List( US, Size ) );
end;

if not IsBound( FS39_HB_OrigForBorel ) then
    FS39_HB_OrigForBorel := FS_FusionSystemsForBorel;
    FS39_HB_LOG := [];
    MakeReadWriteGlobal( "FS_FusionSystemsForBorel" );
    FS_FusionSystemsForBorel := function( S, borel, proto, classcands, opts )
        local r, t, msg, out;
        FS_RealizeBorel( borel );
        if PrimePGroup( S ) = 3 and Size( borel.model ) = 1 and IsBound( opts.pPerfect ) and opts.pPerfect = true
           and not FS_Diagnostics.incomplete
           and not ( IsBound( FS39_PECRecord ) and IsList( FS39_PECRecord ) and ForAny( FS39_PECRecord, x -> IsRecord( x ) and IsBound( x.incomplete ) and x.incomplete = true ) ) then
            t := Runtime();
            r := FS39_TrivialBorelBound( S, borel, proto, classcands );
            msg := Concatenation( "# hypbound.g, Borel subgroup with Aut_F(S) = Inn(S): classes [|A0|, closures, with N_K(T) = T, |U(A0)|] ",
                       String( r.classes ), ", S-classes maxenough ", String( r.maxenough ), ", |U(P)| ", String( r.sizes ),
                       "; normal closure H of order ", String( Size( r.H ) ), " of ", String( Size( S ) ), " (", String( Runtime() - t ), " ms)" );
            if Size( r.H ) < Size( S ) then
                msg := Concatenation( msg, ": hyp(F) <= H < S, so O^3(F) < F for every saturated F here; Borel subgroup skipped" );
            fi;
            Add( FS39_HB_LOG, msg );
            Print( msg, "\n" );
            if IsBound( FS39_HB_LOGFILE ) then
                out := OutputTextFile( FS39_HB_LOGFILE, true ); SetPrintFormattingStatus( out, false );
                AppendTo( out, msg, "\n" ); CloseStream( out );
            fi;
            if Size( r.H ) < Size( S ) then return []; fi;
        fi;
        return FS39_HB_OrigForBorel( S, borel, proto, classcands, opts );
    end;
    MakeReadOnlyGlobal( "FS_FusionSystemsForBorel" );
fi;
