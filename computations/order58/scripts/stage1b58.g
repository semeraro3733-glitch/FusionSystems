#############################################################################
##
##  stage1b58.g   Stage 1b for the groups of order 5^8: the functions of ../../order57/scripts/stage1b.g with the Stage 1a of tests58.g (and fast58.g) and the rules (N1)-(N10) of natural.g.
##                Read by run_stage1b58.g and check_known58.g.   FS76_Stage1b( S )  returns a record; if its component status is "survive", sreps contains representatives of the S-classes
##                of the proto-essential subgroups that are left.
##
Read( "stage1a58.g" ); Read( "tests58.g" ); Read( "../../order57/scripts/stage1b.g" ); if not IsBound( FAST58 ) or FAST58 then Read( "fast58.g" ); fi; Read( "natural.g" ); LoadPackage( "autpgrp", false );;
# Stage 1a, then the rules (N1)-(N10) of natural.g; only the candidates which are left are used below
FS76_Cheap := function( S ) local c, r; c := FS58_Cheap( S ); if c.status <> "survive" then return c; fi; r := FSN_Reduce( S, FSN_Cands( c.cands ) );
  if r.reason <> fail then return rec( status := "reject", pass := 3, reason := r.reason ); fi; c.cands := c.cands{ r.left }; return c; end;;
