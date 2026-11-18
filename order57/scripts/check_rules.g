#############################################################################
##
##  check_rules.g   A check of the rules of Stage 1a and Stage 1b on the
##                  groups of order 5^n (n = 4, 5, 6) which carry saturated
##                  fusion systems with O_5(F) = 1 and O^5(F) = F (Parker and
##                  Semeraro): all of them must survive Stage 1b.
##
##  usage: gap -l ";<repo>/gap" -c 'FS76_N := 6;' scripts/stage1b.g scripts/check_rules.g -c 'FS57_CheckRules( [ 240, 276, ... ] ); QUIT;'
##
FS57_CheckRules := function( ids )
    local id, r, ok;
    ok := true;
    for id in ids do
        r := FS76_Stage1b( SmallGroup( FS76_ORDER, id ) );
        Print( "SmallGroup(", FS76_ORDER, ",", id, "): ", r.status );
        if r.status <> "survive" then Print( " (", r.reason, ")" ); ok := false; fi;
        Print( "\n" );
    od;
    Print( "all groups survive Stage 1b: ", ok, "\n" );
    return ok;
end;
