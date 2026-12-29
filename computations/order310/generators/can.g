#############################################################################
##  can.g   GEN_Fp( S ): an invariant (fingerprint) of a 3-group;  GEN_Label( S ): the code of the standard presentation (package anupq), or fail
##
LoadPackage( "anupq", false );;
# a canonical label of a 3-group: the code of its standard presentation, or fail when the pq program cannot compute it
GEN_Label := function( S )
    local r, old;
    old := BreakOnError; BreakOnError := false;
    r := CALL_WITH_CATCH( function( S ) return CodePcGroup( PcGroupFpGroup( PqStandardPresentation( FpGroupPcGroup( S ) : Prime := 3 ) ) ); end, [ S ] );
    BreakOnError := old;
    if r[1] then return r[2]; fi;
    return fail;
end;;
GEN_Fp := function( S )
    local L, U;
    L := LowerCentralSeriesOfGroup( S ); U := UpperCentralSeriesOfGroup( S );
    return [ Size( S ), AbelianInvariants( S ), List( L, Size ), List( U, Size ), List( L, AbelianInvariants ), List( U, AbelianInvariants ), Exponent( S ),
             Size( Agemo( S, 3 ) ), AbelianInvariants( FrattiniSubgroup( S ) ), AbelianInvariants( Centralizer( S, DerivedSubgroup( S ) ) ),
             Collected( List( ConjugacyClasses( S ), c -> [ Order( Representative( c ) ), Size( c ), AbelianInvariants( Centralizer( c ) ) ] ) ) ];
end;;
