#############################################################################
##
##  check_torus58.g   Rule (N8) (torus.g) for the candidates that are left by Stage 1a and the rules (N1)-(N10).
##  usage (in this directory):  gap -q -b -o 3g -l ";../../../gap" -c 'IDS := [ "7.22394.100000000" ];' check_torus58.g < /dev/null
##
Read( "stage1a58.g" ); Read( "tests58.g" ); Read( "fast58.g" ); Read( "natural.g" ); LoadPackage( "autpgrp", false );; Read( "torus.g" );
CT_Run := function( id ) local S, r, n, a, i, E, x, t0, I, u; t0 := Runtime(); S := S58_GroupOfId( id ); r := FS58_Cheap( S ); if r.status <> "survive" then Print( "RESULT ", id, " ", r.reason, "\n" ); return; fi;
  n := FSN_Reduce( S, FSN_Cands( r.cands ) ); if n.reason <> fail then Print( "RESULT ", id, " ", n.reason, "\n" ); return; fi; a := AutomorphismGroupPGroup( S );
  Print( "# ", id, ": |Aut(S)| = ", Collected( Factors( a.size ) ), ", |Z(S)| = ", Size( Center( S ) ), "; sets ", n.sets, "\n" );
  for i in n.left do E := r.cands[i].E; I := n.info[i]; x := "-"; if I.natural or I.idx = 25 then x := TT_Test( S, a, E ); if x.ok = true then Unbind( x.al ); Unbind( x.U ); fi; fi;
    Print( "# class ", i, ": |E| = 5^", LogInt( Size( E ), 5 ), ", |T| = ", I.idx, ", blocks on V ", I.VT, ", on W ", I.WT, ", natural ", I.natural, ", classes that contain N_S(E): ", I.into, ", excluded by (N2): ", n.conf[i], ", torus: ", x, "\n" ); od;
  Print( "RESULT ", id, " done (", Runtime()-t0, " ms)\n" ); end;;
for id in IDS do CT_Run( id ); od; QUIT;
