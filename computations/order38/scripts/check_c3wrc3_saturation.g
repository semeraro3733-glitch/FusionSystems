# Independent (definition-based) saturation check of the six systems on
# C3 wr C3: every F-conjugacy class of F-centric subgroups of S must contain
# a fully automized and receptive member ([BCGLO, Theorem 2.2]), and in addition every
# fully normalized member must be fully automized and receptive.  Negative
# controls: W1 without Aut_F(S), and W2's automizers with W6's Aut_F(S).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );
FS38_RSCheck := function( F )
    local S, cls, P, orb, good, allgood, Q, n;
    S := F!.S; good := true; allgood := true; n := 0;
    for cls in ConjugacyClassesSubgroups( S ) do
        P := Representative( cls );
        if Size( P ) = 1 or not IsFCentric( F, P ) then continue; fi;   # the criterion of [BCGLO, 2.2] runs over the F-centric subgroups
        orb := FConjugacyClass( F, P );
        n := n + 1;
        if not ForAny( orb, Q -> IsFullyNormalized( F, Q ) and IsReceptive( F, Q ) ) then good := false; fi;
        if ForAny( orb, Q -> IsFullyNormalized( F, Q ) and not IsReceptive( F, Q ) ) then allgood := false; fi;
    od;
    return rec( RS := good, Puig := allgood, classes := n, sylow := FS_ComplementData( F ).sylow );
end;
FS38_C3wrC3Check := function()
    local W, M, j, F, r, t, Fneg;
    W := SmallGroup( 81, 7 );
    M := AllFusionSystems( W );
    for j in [ 1 .. Length( M ) ] do
        t := Runtime();
        r := FS38_RSCheck( M[j] );
        Print( "W", j, ": ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n   RS criterion: ", r.RS, ", all fully normalized receptive: ", r.Puig,
               ", Inn(S) Sylow in Aut_F(S): ", r.sylow, " (", r.classes, " S-classes of subgroups, ", Runtime() - t, " ms)\n" );
    od;
    Fneg := FusionSystem( W, [], M[1]!.ess, M[1]!.essauts );
    r := FS38_RSCheck( Fneg );
    Print( "control W1 without Aut_F(S): RS ", r.RS, ", Puig ", r.Puig, "; IsSaturated: ", IsSaturated( Fneg ), "\n" );
    Fneg := FusionSystem( W, M[6]!.autSgens, M[2]!.ess, M[2]!.essauts );
    r := FS38_RSCheck( Fneg );
    Print( "control W2 with Aut_F(S) of W6: RS ", r.RS, ", Puig ", r.Puig, "; IsSaturated: ", IsSaturated( Fneg ), "\n" );
    Fneg := FusionSystem( W, M[2]!.autSgens, M[6]!.ess, M[6]!.essauts );
    r := FS38_RSCheck( Fneg );
    Print( "control W6 with Aut_F(S) of W2: RS ", r.RS, ", Puig ", r.Puig, "; IsSaturated: ", IsSaturated( Fneg ), "\n" );
end;
