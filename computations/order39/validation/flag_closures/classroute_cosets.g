# classroute_cosets.g (helper B, 25 December 2026): the lift of p3.21840 for which flaglift_class.g was written, checked
# against ALL cosets of C = C_R(Dt) in R = O_3(Out(P)).  For every coset C r and every t_j the element n = t_j^(r^-1) is
# formed; those in N = N_OK(Dt) must be exactly the members of the class of t_j under R in N, each |C_R(t_j) : C| times
# (|C_R(t_j)| / |C|: r is determined by n up to C_R(t_j) on the right).  RightTransversal( R, C ) does not return here
# (39 minutes), so the representatives r = x_1^e1 ... x_k^ek, e_i in {0,1,2}, come from a chain C = C_0 < ... < C_k = R of
# subgroups of index 3, C_i = <C_(i-1), x_i>, found in a pc image of R and checked by its orders in the permutation group.
#   run (in order39): gap -q -b -o 1800m -l ";<gap root>" validation/flag_closures/classroute_cosets.g -c 'QUIT;'
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );
if not IsBound( FS39CR_FILE ) then FS39CR_FILE := FS39_Path( "scripts/flaglift_class.g" ); fi;
Read( FS39CR_FILE ); FS39_FLAG_DEBUG := true;
FS39CR_Cosets := function( R, psi, Kbar, t )
    local A, aj, D, OK, OD, Dt, N, C, iso, Rpc, Cur, x, xs, inv, i, j, g, tj, cls, pts, mult, tested, passed, walk, want, ok, all;
    A := PreImage( psi, Centralizer( Range( psi ), ImageElm( psi, t ) ) );
    aj := List( RightTransversal( A, ClosureGroup( Centralizer( A, t ), R ) ), a -> a );
    D := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod 3 <> 0 ); D := D[ PositionMaximum( List( D, Size ) ) ];
    OK := PreImage( psi, Kbar ); OD := PreImage( psi, D ); Dt := SylowSubgroup( OD, PrimeDivisors( Size( D ) )[1] );
    if Size( Dt ) <> Size( D ) or Size( Kbar ) <> 3 * Size( D ) then Error( "Kbar is not of the form treated here" ); fi;
    N := Normalizer( OK, Dt ); C := Intersection( N, R );
    iso := IsomorphismPcGroup( R ); Rpc := Image( iso ); Cur := Image( iso, C ); xs := [];
    while Size( Cur ) < Size( Rpc ) do
        x := First( GeneratorsOfGroup( Normalizer( Rpc, Cur ) ), g -> not g in Cur );
        while not x^3 in Cur do x := x^3; od;
        Add( xs, PreImagesRepresentative( iso, x ) ); Cur := ClosureGroup( Cur, x );
    od;
    Cur := C;
    for i in [ 1 .. Length( xs ) ] do Cur := ClosureGroup( Cur, xs[i] ); if Size( Cur ) <> 3^i * Size( C ) then Error( "chain" ); fi; od;
    if Size( Cur ) <> Size( R ) or not IsSubset( R, Cur ) then Error( "chain" ); fi;
    Print( "#R |Kbar| = ", Size( Kbar ), ", |R| = ", Size( R ), ", |C| = ", Size( C ), ", |R:C| = ", Index( R, C ), ", chain of length ", Length( xs ), "\n" );
    inv := List( xs, x -> [ x^-1, x^-2 ] ); all := true;
    for j in [ 1 .. Length( aj ) ] do
        tj := t^aj[j]; cls := [ tj ]; i := 1;
        while i <= Length( cls ) do
            for g in GeneratorsOfGroup( R ) do x := cls[i]^g; if not x in cls then Add( cls, x ); fi; od; i := i + 1;
        od;
        pts := Filtered( cls, n -> n in N ); mult := List( pts, x -> 0 ); tested := 0; passed := 0; ok := true;
        walk := function( k, n )
            local p;
            if k > 0 then walk( k - 1, n ); walk( k - 1, n^inv[k][1] ); walk( k - 1, n^inv[k][2] ); return; fi;
            tested := tested + 1;
            if n in N then
                passed := passed + 1; p := Position( pts, n );
                if p = fail then ok := false; else mult[p] := mult[p] + 1; fi;
            fi;
        end;
        walk( Length( xs ), tj );
        want := Size( Centralizer( R, tj ) ) / Size( C ); ok := ok and tested = Index( R, C ) and ForAll( mult, m -> m = want ); all := all and ok;
        Print( "#R t_", j, ": ", tested, " cosets tested, ", passed, " pass; class of ", Length( cls ), " elements, ", Length( pts ), " in N, found ", mult,
               " times, expected ", want, " each: ", ok, "\n" );
    od;
    return all;
end;
FS39CR_New := FS39_FlagLift;
FS39_FlagLift := function( G, R, psi, Kbars, t )
    local res, K;
    res := FS39CR_New( G, R, psi, Kbars, t );
    for K in Kbars do if Size( K ) <> 3 then Print( "#R |Kbar| = ", Size( K ), ": the class route agrees with all cosets: ", FS39CR_Cosets( R, psi, K, t ), "\n" ); fi; od;
    return res;
end;
S := PcGroupCode( 307095747135046683575522975008612454783010154684893718281, 3^9 );    # p3.21840
for c in FS39_CheapPlain( S ).cands do
    if Size( c.E ) <> 6561 or IsAbelian( c.E ) or Size( FS_OutData( c.E ).Mbar ) <> 469962748704384 then continue; fi;
    r := FS39_FlagClosures( S, c.E );
    Print( "#R p3.21840, |P| = 6561: closures of Out(P) of orders ", List( r.closures, K -> Size( Image( FS_OutData( c.E ).q, K ) ) ), "\n" );
od;
Print( "#R DONE\n" );
