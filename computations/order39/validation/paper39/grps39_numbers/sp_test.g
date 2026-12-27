# Does the standard presentation of ANUPQ give back the codes of the GRPS39 library? Test on random copies of library groups
LoadPackage( "anupq" );; LoadPackage( "autpgrp" );;
Read( "<scratch>/libcmp/test_codes.g" );
rc := function( G )   # a copy of G on another pc sequence
    local pcgs, l, g, H, iso;
    repeat
        l := List( [ 1 .. RankPGroup( G ) + 1 ], i -> Random( G ) );
    until Size( Subgroup( G, l ) ) = Size( G );
    iso := IsomorphismPcGroup( Group( l ) );
    return Image( iso );
end;
for t in TESTC do
    G := PcGroupCode( t[3], 3^9 );
    H := PcGroupWithPcgs( PcgsByPcSequence( ElementsFamily( FamilyObj( G ) ), Pcgs( Group( Reversed( MinimalGeneratingSet( G ) ) ) ) ) );
    t0 := Runtime();
    F := StandardPresentation( H : Prime := 3 );
    c := CodePcGroup( PcGroupFpGroup( F ) );
    Print( "TEST ", t[1], " ", t[2], " code of H differs from the library code: ", CodePcGroup( H ) <> t[3], ", standard code = library code: ", c = t[3], ", ", Runtime() - t0, " ms\n" );
od;
QUIT;
