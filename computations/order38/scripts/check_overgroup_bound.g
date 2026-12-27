#############################################################################
##
##  check_overgroup_bound.g
##
##  Audit of the overgroup (extension axiom) bound used by Stage 2 for a
##  proto-essential P that is not "maxenough".  The bound takes, for every
##  proto-essential P' containing a B-conjugate of N = N_S(P), the
##  restrictions to P of N_{A'}(P) for the candidates A' of P'.  It is
##  justified when every such P' equals N (then Aut_F(N) is a candidate of
##  P' or Aut_B(N)); for a larger P', or a B-conjugate of N other than N
##  itself, it is not.  This script lists, for each group, Borel subgroup
##  and B-class P, the proto-essentials P' <> N with |P'| >= |N| containing a
##  B-conjugate of N (a superset of the cases the enumeration meets, which
##  only uses the proto-essentials that still have candidates).
##
##  FS38_CheckOvergroups( S ) returns a list of records
##  rec( borel, P, N, Pprime, contains ) (orders, and whether P' contains P).
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reduce.g" ) );

FS38_CheckOvergroups := function( S )
    local cheap, proto, borels, b, F0, cplElts, Pess, Pinv, i, P, j, k, N, res;
    res := [];
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then return fail; fi;
    proto := ProtoEssentialSubgroups( S, rec( exhaustive := false, candidates := List( cheap.cands, c -> c.E ) ) );
    if Length( proto.sreps ) = 0 then return res; fi;
    borels := BorelSubgroups( S );
    for b in borels do
        F0 := FusionSystem( S, b.gens, [], [] );
        cplElts := FS_ComplementElements( F0 );
        Pess := []; Pinv := [];
        for i in [ 1 .. Length( proto.sreps ) ] do
            P := proto.sreps[i];
            if FS_BClassPosition( F0, Pess, Pinv, P ) <> fail then continue; fi;
            Add( Pess, P ); Add( Pinv, FS_SubgroupInvariants( S, P ) );
        od;
        for j in [ 1 .. Length( Pess ) ] do
            N := Normalizer( S, Pess[j] );
            if Size( N ) = Size( S ) then continue; fi;
            for k in [ 1 .. Length( Pess ) ] do
                if Size( Pess[k] ) < Size( N ) or Pess[k] = N then continue; fi;
                if ForAny( cplElts, c -> FS_IsConjugateInto( S, ImagesSet( c, N ), Pess[k] ) ) then
                    Add( res, rec( borel := Size( b.model ), P := Size( Pess[j] ), N := Size( N ), Pprime := Size( Pess[k] ),
                                   contains := IsSubset( Pess[k], Pess[j] ) ) );
                fi;
            od;
        od;
    od;
    return res;
end;

# FS38_CheckOvergroupsFile( idfile, outfile ): one line per group id
FS38_CheckOvergroupsFile := function( idfile, outfile )
    local f, line, id, r, t, out;
    f := InputTextFile( idfile );
    line := ReadLine( f );
    while line <> fail do
        id := Int( Chomp( line ) );
        line := ReadLine( f );
        if id = fail then continue; fi;
        t := Runtime();
        r := FS38_CheckOvergroups( SmallGroup( 6561, id ) );
        AppendTo( outfile, id, ";", r, ";", Runtime() - t, "\n" );
    od;
end;
