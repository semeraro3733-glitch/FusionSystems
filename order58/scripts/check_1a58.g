#############################################################################
##
##  check_1a58.g   Check of the general tests (tests58.g, with the radical test of stage1a58.g) on groups with known fusion systems F ( O_5(F) = 1, O^5(F) = F ):
##                 S must survive, and every essential subgroup of F must be S-conjugate to a candidate.  Used by check_known58.g with WHICH58 := "1a" (orders 5^4 to 5^8).
##
##  FS58_CheckSystem( S, d, name ):  d = rec( autS, ess := [ rec( gens, auts ) ] ) with exponent vectors as in FS76_SystemData;  returns [ number of failures, 0 ]
##
FS58_C1a := rec( S := fail );;
FS58_CheckSystem := function( S, d, name )
  local pc, r, bad, info, e, E, t, pcS;
  if not IsIdenticalObj( S, FS58_C1a.S ) then t := Runtime(); r := FS58_Cheap( S ); FS58_C1a := rec( S := S, r := r, t := Runtime()-t, ess := [] );
    PrintTo( "*errout*", "# ", name, ": ", r.status, " pass ", r.pass, ", " ); if r.status = "survive" then PrintTo( "*errout*", Length( r.cands ), " candidates of ", r.n1, " after pass 1, " ); else PrintTo( "*errout*", r.reason, ", " ); fi;
    PrintTo( "*errout*", "time ", FS58_C1a.t, "\n" ); fi;
  r := FS58_C1a.r; if r.status <> "survive" then PrintTo( "*errout*", name, " FAILURE: rejected\n" ); return [ 1, 0 ]; fi; pc := Pcgs( S ); bad := 0; info := [];
  for e in d.ess do E := SubgroupNC( S, List( e.gens, v -> PcElementByExponentsNC( pc, v ) ) );
    if ForAny( FS58_C1a.ess, X -> X = E ) then Add( info, LogInt( Size( E ), 5 ) ); continue; fi;
    if ForAny( r.cands, c -> Size( c.E ) = Size( E ) and IsConjugate( S, c.E, E ) ) then Add( FS58_C1a.ess, E ); Add( info, LogInt( Size( E ), 5 ) ); else bad := bad+1; Add( info, -LogInt( Size( E ), 5 ) ); fi; od;
  if bad > 0 then PrintTo( "*errout*", name, " FAILURE: essential subgroups ", info, " (negative: not found)\n" ); fi; return [ bad, 0 ]; end;;
