#############################################################################
##
##  ut349.g    Candidates isomorphic to UT_3(49), a Sylow 7-subgroup of SL_3(49):  the package autpgrp needs more than 10 GB for the automorphism group of this group of order 7^6,
##             so it is taken from ../../order76/scripts/aut_heisenberg.g.  This concerns the groups 44516, 44546, 44755 and 44956 of order 7^7.
##             To be read after ../../order76/scripts/reduce.g (or stage1b.g, stage2.g of that directory) and before the first group is treated.
##
if not IsBound( FS76_SetAutHandleHeisenberg ) then Read( Concatenation( FS76_REPO, "/order76/scripts/aut_heisenberg.g" ) ); fi;
if IsBound( FS_Options ) and FS_Options.autHandleHook = fail then FS_Options.autHandleHook := function( X ) if Size( X ) = FS76_P^6 and FS_IsHeisenbergOverSquareField( X ) then return FS76_SetAutHandleHeisenberg( X ); fi; return fail; end; fi;
U3_FullTest := FS76_FullTest;;
FS76_FullTest := function( S, E, pre )
  if not pre.elab and not HasFSAutRec( E ) and Size( E ) = FS76_P^6 and FS_IsHeisenbergOverSquareField( E ) then SetFSAutRec( E, FS76_SetAutHandleHeisenberg( E ).autrec ); fi;
  return U3_FullTest( S, E, pre ); end;;
