# Check the corrected GL_5(3)/GL_6(3) tables (../order38/scripts/reduce.g with data/gl56_a6_extra.g): every candidate
# of the grown rows has T = <row.Tmats> as Sylow 3-subgroup and a strongly 3-embedded subgroup, and no two
# candidates of a row are conjugate under N_{GL_n(3)}(T) (equivalently: GL_n(3)-conjugate, by Sylow's theorem).
#   run: gap -q -b -o 6g -l ";/home/user/fusionsystems/order39/../gap" validation/gl_a6/check_tables.g [REDUCE=path]
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/stage2.g" ) );
if IsBound( REDUCE ) then Read( REDUCE ); fi;
for n in [ 5, 6 ] do
    Print( "#T GL_", n, "(3): rows with A6 extras ", FS38_A6ExtraRows[n], "; candidates per row ",
           List( Filtered( FS38_GLTables[n], r -> IsList( r.cands ) ), r -> [ r.Ttype, Length( r.cands ) ] ), "\n" );
    G := FS38_GLGroups[n]; iso := FS38_GLIso[n];
    for k in FS38_A6ExtraRows[n] do
        row := FS38_GLTables[n][k];
        T := Group( row.Tmats );
        NT := Normalizer( G, Image( iso, T ) );
        Hs := List( row.cands, c -> Group( c ) );
        ok := ForAll( Hs, H -> IsSubset( H, T ) and FS_PPart( Size( H ), 3 ) = 9 and HasStronglyPEmbeddedSubgroup( H, 3 ) );
        dup := [];
        for i in [ 1 .. Length( Hs ) ] do
            for j in [ i + 1 .. Length( Hs ) ] do
                if Size( Hs[i] ) = Size( Hs[j] ) and IsConjugate( NT, Image( iso, Hs[i] ), Image( iso, Hs[j] ) ) then Add( dup, [ i, j ] ); fi;
            od;
        od;
        Print( "#T   row ", k, ": ", Length( Hs ), " candidates, sizes ", Collected( List( Hs, Size ) ), ", Sylow T and strongly 3-embedded ", ok,
               ", N(T)-conjugate pairs ", dup, "\n" );
    od;
od;
Print( "#DONE\n" );
QUIT;
