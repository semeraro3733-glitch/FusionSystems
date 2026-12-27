#############################################################################
##
##  check_1b58.g   Check of Stage 1b (stage1b58.g) on groups with known fusion systems F ( O_5(F) = 1, O^5(F) = F ): S must survive, and every essential subgroup of F must be S-conjugate to one of
##                 the proto-essential subgroups that are left.  Used by check_known58.g with WHICH58 := "1b" (orders 5^3 to 5^8).
##
##  FS58_CheckSystem( S, d, name ):  d = rec( autS, ess := [ rec( gens, auts ) ] ) with exponent vectors as in FS76_SystemData;  returns [ number of failures, 0 ]
##
FS58_C1b := rec( S := fail );;
FS58_CheckSystem := function( S, d, name )
  local pc, r, bad, info, e, E, t;
  if not IsIdenticalObj( S, FS58_C1b.S ) then t := Runtime(); r := FS76_Stage1b( S ); FS58_C1b := rec( S := S, r := r, ess := [] );
    PrintTo( "*errout*", "# ", name, ": ", r.status, ", " ); if r.status = "survive" then PrintTo( "*errout*", Length( r.sreps ), " S-classes left of ", r.nclosure, ", |Aut(S)| = ", r.autorder, ", " ); else PrintTo( "*errout*", r.reason, ", " ); fi;
    PrintTo( "*errout*", "time ", Runtime()-t, "\n" ); fi;
  r := FS58_C1b.r; if r.status <> "survive" then PrintTo( "*errout*", name, " FAILURE: rejected\n" ); return [ 1, 0 ]; fi; pc := Pcgs( S ); bad := 0; info := [];
  for e in d.ess do E := SubgroupNC( S, List( e.gens, v -> PcElementByExponentsNC( pc, v ) ) );
    if ForAny( FS58_C1b.ess, X -> X = E ) then Add( info, LogInt( Size( E ), 5 ) ); continue; fi;
    if ForAny( r.sreps, X -> Size( X ) = Size( E ) and IsConjugate( S, X, E ) ) then Add( FS58_C1b.ess, E ); Add( info, LogInt( Size( E ), 5 ) ); else bad := bad+1; Add( info, -LogInt( Size( E ), 5 ) ); fi; od;
  if bad > 0 then PrintTo( "*errout*", name, " FAILURE: essential subgroups ", info, " (negative: not found)\n" ); fi; return [ bad, 0 ]; end;;
