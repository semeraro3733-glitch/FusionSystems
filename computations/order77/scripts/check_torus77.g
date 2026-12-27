#############################################################################
##
##  check_torus77.g   The candidates of a group of order 7^7 that are left by Stage 1a and the rules (N1)-(N10), with the possible sets of essential subgroups and some invariants.
##  usage (in this directory):  gap -q -b -o 3g -l ";../../../gap" -c 'IDS := [ 2320 ];' check_torus77.g < /dev/null
##
Read( "common.g" ); Read( Concatenation( FS76_REPO, "/order76/scripts/reduce.g" ) ); Read( "tests77.g" ); Read( "../../order58/scripts/natural.g" ); LoadPackage( "autpgrp", false );;
CT_Run := function( id ) local S, r, n, a, i, E, I, ser, L, b, mp; S := SmallGroup( FS76_ORDER, id ); r := FS58_Cheap( S ); if r.status <> "survive" then Print( "RESULT ", id, " ", r.reason, "\n" ); return; fi;
  L := FSN_Cands( r.cands ); n := FSN_Reduce( S, L ); if n.reason <> fail then Print( "RESULT ", id, " ", n.reason, "\n" ); return; fi; a := AutomorphismGroupPGroup( S ); ser := U -> List( U, x -> LogInt( Size( x ), 7 ) );
  Print( "# ", id, ": |Aut(S)| = ", Collected( Factors( a.size ) ), ", lower series ", ser( LowerCentralSeriesOfGroup( S ) ), ", upper series ", ser( UpperCentralSeriesOfGroup( S ) ), ", |S:Phi(S)| = ", Index( S, FrattiniSubgroup( S ) ), ", exponent ", Exponent( S ), "; sets ", n.sets, "\n" );
  for i in n.left do E := L[i]; I := n.info[i]; Print( "# class ", i, ": |E| = 7^", LogInt( Size( E ), 7 ), ", |T| = ", I.idx, ", blocks on V ", I.VT, ", on W ", I.WT, ", natural ", I.natural, ", classes that contain N_S(E): ", I.into, ", excluded by (N2): ", n.conf[i], ", lower series ", ser( LowerCentralSeriesOfGroup( E ) ), ", upper series ", ser( UpperCentralSeriesOfGroup( E ) ), "\n" );
    if not IsElementaryAbelian( E ) then b := AutomorphismGroupPGroup( E ); mp := ModuloPcgs( E, FrattiniSubgroup( E ) ); Print( "#    |Aut(E)| = ", Collected( Factors( b.size ) ), ", composition factors on V: ", List( MTX.CompositionFactors( GModuleByMats( List( Concatenation( b.glAutos, b.agAutos ), f -> ImmutableMatrix( GF( 7 ), TT_Mat( mp, f ) ) ), GF( 7 ) ) ), m -> m.dimension ), "\n" ); fi;
    if IsBound( I.torQ ) then Print( "#    (N9): ", I.torQ, "\n" ); fi; od; end;;
for id in IDS do CT_Run( id ); od; QUIT;
