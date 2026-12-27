# The essential subgroups of the systems on the five subdirect products: P^(1) = { (g,h) in S : g in P C_That(P) } ?
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( "<scratch>/fam2/codes5.g" );
LAB := [ "p9.119950", "p9.119975", "p9.119983", "r3c4.116444", "r3c4.124374" ];
for q in [ 5 ] do
    j := JOBS[q]; S := PcGroupCode( j[2], 3^9 ); pc := Pcgs( S );
    Read( Concatenation( FS_Repo( "order39/data/systems/" ), LAB[q], ".g" ) );
    ns := Filtered( NormalSubgroups( S ), N -> Size( N ) = 81 );
    prs := Filtered( Combinations( [ 1 .. Length( ns ) ], 2 ), c -> Size( Intersection( ns[c[1]], ns[c[2]] ) ) = 1 and IdGroup( ns[c[1]] )[2] = j[4] and IdGroup( ns[c[2]] )[2] = j[4] );
    for i in [ 1 .. Length( FS39_SYSTEMS ) ] do
        ess := List( FS39_SYSTEMS[i].data.ess, e -> Subgroup( S, List( e.gens, v -> PcElementByExponents( pc, v ) ) ) );
        res := [];
        for c in prs do
            r := [];
            for e5 in ess do
                w := Filtered( [ 1, 2 ], k -> IsSubset( e5, ns[c[k]] ) );
                if Length( w ) <> 1 then Add( r, "no" ); continue; fi;
                k := w[1]; T2 := ns[c[k]]; T1 := ns[c[3-k]];           # e5 >= T2: project to S/T2 = That, T = T1 T2/T2
                p := NaturalHomomorphismByNormalSubgroup( S, T2 ); H := Image( p ); T := Image( p, T1 ); Eh := Image( p, e5 );
                P := Intersection( Eh, T );
                Add( r, [ Size( e5 ), IdGroup( P ), "Phat = P C(P)", ClosureGroup( P, Centralizer( H, P ) ) = Eh, "C_T(P) = Z(P)", Centralizer( T, P ) = Centre( P ), "Phat", IdGroup( Eh ), "|C_H(P)|", Size( Centralizer( H, P ) ) ] );
            od;
            Add( res, r );
        od;
        Print( "#P ", j[1], " system ", i, " pairs ", Length( prs ), " : ", Collected( List( res, r -> Collected( r ) ) ), "\n" );
    od;
od;
Print( "#DONE\n" ); QUIT;
