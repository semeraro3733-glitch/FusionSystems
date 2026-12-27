# A/B test of scripts/sl29.g (13 December 2026): FS39_Stage2 on lines LNS of ../c3gen/res9x_2187_6576.txt with
# FS39_USE_SL29 false and true; the results (number of systems, incomplete) must agree.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
PORD := 2187; PID := 6576;
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
if not IsBound( LNS ) then LNS := [ 1478 ]; fi;
PB_lines := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6576.txt" ) ), "\n" );
PB_Group := function( ln )
    local w, P;
    w := SplitString( PB_lines[ln], " " );
    P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
    return PcGroupCode( CodePcGroup( MakeS9( P ) ), 3^9 );
end;
AB_DIR := FS_Repo( "order39/validation/p9_6576/ab/" );
for AB_ln in LNS do
    for AB_flag in [ true, false ] do
        FS39_USE_SL29 := AB_flag;
        S := PB_Group( AB_ln );
        AB_name := Concatenation( "6576.", String( AB_ln ), "_", String( AB_flag ) );
        AB_t := Runtime();
        AB_r := FS39_Stage2( S, AB_name, Concatenation( AB_DIR, AB_name, ".log" ), Concatenation( AB_DIR, AB_name, ".ck" ) );
        Print( "# line ", AB_ln, ", FS39_USE_SL29 = ", AB_flag, ": ", Length( AB_r.descriptions ), " systems, incomplete ", AB_r.incomplete,
               ", ", AB_r.nborel, " Borel subgroups, ", Runtime() - AB_t, " ms\n" );
    od;
od;
QUIT;
