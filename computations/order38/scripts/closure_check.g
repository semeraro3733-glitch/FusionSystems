#############################################################################
##
##  closure_check.g   Completeness of the proto-essential subgroups under the
##                    correct form of Gautam's theorem.
##
##  [Gautam, Theorem 3.6] says that every essential subgroup E of a saturated
##  fusion system F on S is F-conjugate (not necessarily S-conjugate) to a
##  member E0 of C = { C_S(xA/A) } which is proto-essential (E0 is essential
##  in the saturated subsystem SC_F(A)).  The candidates of Stage 1a are the
##  members of C passing our necessary conditions, so they contain every such
##  E0.  To obtain every essential subgroup up to S-conjugacy, [Gautam,
##  Algorithm 3.9 and Corollary 3.10] closes C under Aut(S) and under Aut(X)
##  for proto-essential overgroups X:
##
##     while C is not empty:
##       remove E0 of largest order from C; if E0 is proto-essential, add the
##       Aut(S)-orbit of E0 to C*;
##       for every X in C* containing E0 properly, add the Aut(X)-orbit of E0
##       to C.
##
##  Then C* contains every essential subgroup of every saturated fusion
##  system on S.  This file runs the closure on S-classes, with two harmless
##  restrictions: only S-centric subgroups are added to C (an F-conjugate of
##  an essential subgroup is F-centric), and abelian X are skipped (an
##  abelian X has no proper S-centric subgroup).  "Proto-essential" is
##  decided by the tests of ProtoEssentialSubgroups (S-centric, not cyclic,
##  E < N_S(E), the cheap tests, the radical test and the insolubility test)
##  and, for subgroups which are not Stage 1a candidates, also by the tests
##  of Stage 1a (FS38_Cheap with the subgroup as the only candidate); all of
##  them are necessary conditions.
##
##  For each group the result is compared with the list of S-classes used
##  by the pipeline (ProtoEssentialSubgroups with the Stage 1a candidates,
##  which discards Aut(S)-orbits leaving the candidate list).
##
##  Usage:  Read( "closure_check.g" );  FS38_RunClosure( ids, outfile );
##  Output per group:  id;|C|;|P pipeline|;|C*|;extra;containments;details;ms
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reduce.g" ) );

# the tests of ProtoEssentialSubgroups for one subgroup U of S
FS38_PackageTests := function( S, U )
    local N;
    if U = S or IsCyclic( U ) or not FS_IsCentricIn( S, U ) then return false; fi;
    N := Normalizer( S, U );
    if N = U then return false; fi;
    if not FS_CheapProtoEssentialTest( S, U ) then return false; fi;
    if not FS_RadicalTest( S, U ) then return false; fi;
    if not FS_IsQuaternionOrCyclic( N / U ) and FS_AutIsSolvable( U ) then return false; fi;
    return true;
end;

# the tests of Stage 1a (reduce.g) for one subgroup U of S: FS38_Cheap with
# U as the only candidate (U passes iff it is returned as a candidate)
FS38_FullTests := function( S, U )
    local save, r;
    save := FS38_Candidates;
    FS38_Candidates := s -> [ U ];
    r := FS38_Cheap( S );
    FS38_Candidates := save;
    return IsBound( r.cands ) and Length( r.cands ) = 1;
end;

# the S-class position of U in the list cls (records with E, inv), or fail
FS38_ClassOf := function( S, cls, U )
    local p;
    p := FS_ClassPosition( S, List( cls, c -> c.E ), List( cls, c -> c.inv ), U );
    if p = fail then return fail; fi;
    return p[1];
end;

FS38_Closure := function( S, cands )
    local h, autgens, cls, add, queue, best, i, c, k, orb, j, img, pos, X, Y, AX, orbX, U, s,
          containments, Nc, stars, done, a, res;
    h := FS_AutHandle( S );
    autgens := GeneratorsOfGroup( h.group );
    # all S-classes met: records E, inv, proto (passes the tests), star (in C*),
    # queued (in C or processed)
    cls := [];
    add := function( U )
        local q;
        q := FS38_ClassOf( S, cls, U );
        if q <> fail then return q; fi;
        Add( cls, rec( E := U, inv := FS_SubgroupInvariants( S, U ), proto := fail, star := false, queued := false, initial := false ) );
        return Length( cls );
    end;
    queue := [];
    for U in cands do
        k := add( U );
        cls[k].initial := true;
        if not cls[k].queued then cls[k].queued := true; Add( queue, k ); fi;
    od;
    containments := 0;
    while Length( queue ) > 0 do
        # E0 of largest order
        best := 1;
        for i in [ 2 .. Length( queue ) ] do
            if Size( cls[ queue[i] ].E ) > Size( cls[ queue[best] ].E ) then best := i; fi;
        od;
        k := Remove( queue, best );
        c := cls[k];
        # the candidates of Stage 1a passed its tests; a new subgroup must pass
        # both the tests of Stage 1a and those of ProtoEssentialSubgroups
        if c.proto = fail then
            c.proto := FS38_PackageTests( S, c.E ) and ( c.initial or FS38_FullTests( S, c.E ) );
        fi;
        if c.proto then
            # the Aut(S)-orbit of the S-class of E0 joins C*
            orb := [ k ];
            j := 1;
            while j <= Length( orb ) do
                for a in autgens do
                    img := ImagesSet( a, cls[ orb[j] ].E );
                    pos := add( img );
                    if not pos in orb then Add( orb, pos ); fi;
                od;
                j := j + 1;
            od;
            for pos in orb do
                cls[pos].star := true;
                cls[pos].proto := true;     # Aut(S)-images pass the same tests
                if not cls[pos].queued then cls[pos].queued := true; fi;
            od;
        fi;
        # the Aut(X)-orbits of the S-conjugates of E0 inside members X of C*
        for X in Filtered( cls, x -> x.star and Size( x.E ) > Size( c.E ) and not IsAbelian( x.E ) ) do
            Nc := Normalizer( S, c.E );
            done := [];
            for s in RightTransversal( S, Nc ) do
                Y := ConjugateSubgroup( c.E, s );
                if not IsSubset( X.E, Y ) or Y in done then continue; fi;
                containments := containments + 1;
                AX := FS_AutHandle( X.E ).group;
                orbX := Orbit( AX, Y, function( V, b ) return ImagesSet( b, V ); end );
                Append( done, orbX );
                for U in orbX do
                    if not FS_IsCentricIn( S, U ) then continue; fi;
                    pos := add( U );
                    if not cls[pos].queued then cls[pos].queued := true; Add( queue, pos ); fi;
                od;
            od;
        od;
    od;
    stars := Filtered( cls, x -> x.star );
    return rec( classes := cls, star := List( stars, x -> x.E ), containments := containments );
end;

FS38_ClosureForGroup := function( S )
    local t, cheap, cands, pipe, cl, extra, U, inv, detail, r, ps, pinv;
    t := Runtime();
    cheap := FS38_Cheap( S );
    if not IsBound( cheap.cands ) then
        return rec( status := cheap.status, reason := cheap.reason, time := Runtime() - t );
    fi;
    cands := List( cheap.cands, c -> c.E );
    # the list used by the pipeline (package 1.1.0: Aut(S)-orbits leaving the
    # candidate list discarded; closure := false gives this in 1.1.1)
    pipe := ProtoEssentialSubgroups( S, rec( candidates := cands, closure := false ) ).sreps;
    cl := FS38_Closure( S, cands );
    # the classes of C* not among the pipeline's classes
    pinv := List( pipe, x -> FS_SubgroupInvariants( S, x ) );
    extra := Filtered( cl.star, U -> FS_ClassPosition( S, pipe, pinv, U ) = fail );
    # and conversely (should not happen: the pipeline's classes pass the tests)
    r := rec( status := cheap.status, ncands := Length( cands ), npipe := Length( pipe ), nstar := Length( cl.star ),
              extra := List( extra, U -> [ Size( U ), Index( Normalizer( S, U ), U ), IsAbelian( U ), IsNormal( S, U ) ] ),
              missing := Number( pipe, U -> FS_ClassPosition( S, cl.star, List( cl.star, x -> FS_SubgroupInvariants( S, x ) ), U ) = fail ),
              containments := cl.containments, star := cl.star, pipe := pipe );
    if IsBound( cheap.reason ) then r.reason := cheap.reason; fi;
    r.time := Runtime() - t;
    return r;
end;

FS38_RunClosure := function( ids, file )
    local id, S, r, line, out;
    for id in ids do
        S := SmallGroup( 6561, id );
        r := CALL_WITH_CATCH( FS38_ClosureForGroup, [ S ] );
        if not r[1] then
            line := Concatenation( String( id ), ";error;", String( r[2] ) );
        else
            r := r[2];
            if not IsBound( r.ncands ) then
                line := Concatenation( String( id ), ";", r.status, ";", r.reason, ";", String( r.time ) );
            else
                line := Concatenation( String( id ), ";", r.status, ";", String( r.ncands ), ";", String( r.npipe ), ";",
                                       String( r.nstar ), ";", String( Length( r.extra ) ), ";", String( r.missing ), ";",
                                       String( r.containments ), ";", String( r.extra ), ";", String( r.time ) );
            fi;
        fi;
        out := OutputTextFile( file, true ); SetPrintFormattingStatus( out, false );
        AppendTo( out, line, "\n" );
        CloseStream( out );
    od;
end;
