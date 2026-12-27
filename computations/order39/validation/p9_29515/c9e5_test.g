# The candidates of scripts/c9e5.g for the abelian candidates P = C9 x 3^5 of one group (CODE, NAME), 13 Dec 2026.
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
if not IsBound( FS39_C9E5Candidates ) then Read( FS39_Path( "scripts/c9e5.g" ) ); fi;
FS39_USE_C9E5 := true;
SetInfoLevel( InfoFusionSystems, 2 );
t := Runtime();
mods := FS39_M11Modules5();
Print( "#C9E5 M11 modules of dimension 5: ", Length( mods ), " (", Runtime() - t, " ms)\n" );
S := PcGroupCode( CODE, 3^9 );
cheap := FS38_Cheap( S );
for c in cheap.cands do
    P := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
    if Size( P ) <> 3^7 or not IsAbelian( P ) then continue; fi;
    t := Runtime();
    FS39_C9E5Diag := rec();
    r := FS39_C9E5Candidates( S, P );
    if r = fail then Print( "#C9E5 ", NAME, " invariants ", AbelianInvariants( P ), ": not of this kind\n" ); continue; fi;
    Print( "#C9E5 ", NAME, " invariants ", AbelianInvariants( P ), ": ", Length( r ), " candidates, orders ", List( r, Size ),
           " (", Runtime() - t, " ms)\n" );
    Print( "#C9E5 diagnostics ", FS39_C9E5Diag, "\n" );
    for x in r do
        Print( "#C9E5   candidate of order ", Size( x ), ": ", StructureDescription( x ), ", strongly 3-embedded ",
               HasStronglyPEmbeddedSubgroup( x, 3 ), "\n" );
    od;
od;
Print( "#C9E5 DONE\n" );
QUIT;
