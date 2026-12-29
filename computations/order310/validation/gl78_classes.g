#############################################################################
##  gl78_classes.g   comparison of lists/gl78_table.g with an independent list (REDUCTION.md, 11.2)
##
##  classes_T_gl78.txt was made by another session with its own programs, without knowledge of the table: all classes in GL_n(3), n = 7, 8, of groups
##  T = 3^2 and T = C_9 that are Sylow 3-subgroups of a group K = O^{3'}(K) with O_3(K) = 1 and a strongly 3-embedded subgroup.  Lines:
##     <E9 or C9>;<n>;<number>;<Jordan types of the subgroups of order 3, or of a generator>;<groups K with their chief factors>;<generators of T, entries row by row>
##  For every group K of the table with n = 8 the class of its Sylow 3-subgroup is determined.  Expected: each K belongs to exactly one class, and the classes that
##  are not used are only realised by groups K that are irreducible of dimension 8.
##  Start:  gap -q -b -o 3g -l ";../../../gap" gl78_classes.g < /dev/null     (in this directory)
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );;
LoadPackage( "FusionSystems", false );;
GC_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/" );;
Read( Concatenation( GC_REPO, "order39/scripts/stage1b.g" ) );; Read( Concatenation( GC_REPO, "order39/scripts/stage2_batch.g" ) );;
Read( "../scripts/elab310.g" );;
GC_Mat := function( str, n ) return ImmutableMatrix( GF( 3 ), List( [ 0 .. n-1 ], i -> List( [ 1 .. n ], j -> Int( [ str[ i*n + j ] ] ) * One( GF( 3 ) ) ) ) ); end;;
GC_L := List( Filtered( SplitString( StringFile( "classes_T_gl78.txt" ), "\n" ), x -> Length( x ) > 0 ), l -> SplitString( l, ";" ) );;
GC_L := List( GC_L, l -> rec( type := l[1], n := Int( l[2] ), no := l[3], jordan := l[4], groups := l[5], gens := List( SplitString( l[6], " " ), x -> GC_Mat( x, Int( l[2] ) ) ) ) );;
GC_Used := [];; GC_Bad := 0;;
for r in GL78 do
    if r.n <> 8 then continue; fi;
    T0 := List( r.Tgens, m -> ImmutableMatrix( GF( 3 ), m * One( GF( 3 ) ) ) );;
    hit := Filtered( GC_L, c -> c.n = r.n and S1_Conj( T0, Group( c.gens ) ) <> fail );;
    if Length( hit ) <> 1 then GC_Bad := GC_Bad + 1; fi;
    for c in hit do AddSet( GC_Used, Concatenation( c.type, " #", c.no ) ); od;
    Print( "K ", r.name, " (", r.Ttype, "): ", List( hit, c -> Concatenation( c.type, " #", c.no, " [", c.groups, "]" ) ), "\n" );
od;
for c in GC_L do if c.n = 8 and not Concatenation( c.type, " #", c.no ) in GC_Used then Print( "not used: ", c.type, " #", c.no, " [", c.groups, "]\n" ); fi; od;
# the classes of the list are different
for i in [ 1 .. Length( GC_L ) ] do for j in [ 1 .. i-1 ] do if GC_L[i].n = GC_L[j].n and S1_Conj( GC_L[i].gens, Group( GC_L[j].gens ) ) <> fail then GC_Bad := GC_Bad + 1; Print( "conjugate: ", i, " ", j, "\n" ); fi; od; od;
Print( "END ", Length( Filtered( GL78, r -> r.n = 8 ) ), " groups K, ", Length( GC_Used ), " classes used, errors ", GC_Bad, "\n" );
QUIT;
