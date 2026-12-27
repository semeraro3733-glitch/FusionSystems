# od_check_test.g (helper B, 25 December 2026): test of od_check.g on the two classes of order 6561 of p3.21840, with FS39_OUTDATA_SMALLER2,
# outside the driver (another representation of Out(P) than in the run), and a negative control: the same record with Out(P)
# replaced by its quotient by O_3(Out(P)), a group of smaller order that is given the order of Out(P); the check must say false.
SetPrintFormattingStatus( "*stdout*", false );
FS39_USE_UTEST := false; FS39_OUTDATA_SMALLER2 := true;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/stage2_wq.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );
Read( FS39ODC_FILE ); Read( FS39ODC_FILE );
S := PcGroupCode( 307095747135046683575522975008612454783010154684893718281, 3^9 );
good := FS39_ODC_Orig;
bad := function( P )
    local r, hom, gi, M;
    r := good( P );
    hom := NaturalHomomorphismByNormalSubgroup( r.Mbar, PCore( r.Mbar, 3 ) );
    gi := MappingGeneratorsImages( r.q );
    M := Group( List( gi[2], x -> ImagesRepresentative( hom, x ) ) ); SetSize( M, Size( r.Mbar ) );
    return rec( q := GroupHomomorphismByImagesNC( FS_AutHandle( P ).model, M, gi[1], GeneratorsOfGroup( M ) ), Mbar := M );
end;
for c in FS39_CheapPlain( S ).cands do
    if Size( c.E ) <> 6561 or IsAbelian( c.E ) then continue; fi;
    Print( "#T with the record of FS_OutData\n" ); FS_OutData( c.E );
    h := FS_AutHandle( c.E ); Unbind( h.out );
    Print( "#T negative control\n" ); FS39_ODC_Orig := bad; FS_OutData( c.E ); FS39_ODC_Orig := good; Unbind( h.out );
od;
Print( "#T DONE\n" );
