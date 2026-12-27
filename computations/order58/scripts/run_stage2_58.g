#############################################################################
##
##  run_stage2_58.g   Stage 2 (enumeration of all saturated systems F with O_5(F) = 1 and O^5(F) = F, method of Parker and Semeraro) for the survivors of Stage 1b.
##  usage (in this directory):
##    gap -q -b -o 4g -l ";../../../gap" -c 'ID := "7.664.10100"; DIR := "../data/stage2";' run_stage2_58.g < /dev/null
##  ID: an id for S58_GroupOfId (stage1a58.g).  DIR: the directory for the results (DIR/logs and DIR/data/systems must exist); see FS58_RunStage2 in stage2_58.g.
##  A run that was interrupted continues from its checkpoint.
##
FS76_P := 5; FS76_N := 8; if not IsBound( FS57_Seed ) then FS57_Seed := 1; fi;
FS76_DIR := DIR;; FS76_OutFSDivisor := 1; FS76_UseBorelFilter := true; FS76_LazyBorels := true; FS76_PersistBorels := true; FS76_Part := [ 0, 1 ];
LoadPackage( "FusionSystems", false ); FS58_UseTests := true;
Read( "stage1a58.g" ); Read( "stage2_58.g" ); SetInfoLevel( InfoFusionSystems, 2 );
S58_S := S58_GroupOfId( ID );;
# S of maximal class, gamma_1(S) not abelian: |S| = 5^8 > 5^6, so S is not exceptional and gamma_1(S) = C_S( Z_2(S) ).  By [Grazian and Parker, Saturated fusion systems on p-groups of maximal class,
# arXiv:2011.05011, Theorem C] a saturated system F with O_5(F) = 1 and O^5(F) = F has only abelian pearls as essential subgroups (in case (ii) O_5(F) = Z(S), in case (iii) O^5(F) < F; if
# F = N_F( gamma_1(S) ), then O_5(F) >= gamma_1(S)), and Out_F(S) is cyclic of order 4.  A pearl is < e, Z(S) > with e of order 5 outside gamma_1(S), C_S(e) = < e, Z(S) >, so the coset
# e gamma_2(S) is one S-class: every maximal subgroup M <> gamma_1(S) contains at most one S-class of pearls.  These at most 5 subgroups are the candidates (FS58_AllCands := true switches this off).
FS58_MaxClassCheap := function( S ) local g1, res, M, e, E0, pre, c;
  if AutomorphismGroupPGroup( S ).size mod 4 <> 0 then return rec( status := "reject", reason := "maximal class, no automorphism of order 4", cands := [] ); fi;
  g1 := Centralizer( S, First( UpperCentralSeriesOfGroup( S ), U -> Size( U ) = 25 ) ); res := [];
  for M in MaximalSubgroups( S ) do if M = g1 then continue; fi; e := First( GeneratorsOfGroup( M ), x -> not x in g1 ); if Order( e ) <> 5 then continue; fi;
    E0 := ClosureGroup( Center( S ), e ); if Size( E0 ) <> 25 or Size( Centralizer( S, E0 ) ) <> 25 then Error( "pearl" ); fi;
    pre := FS76_PreTest( S, E0 ); if pre = fail then continue; fi; c := FS76_FullTest( S, E0, pre ); if c <> fail then Add( res, c ); fi; od;
  if res = [] then return rec( status := "reject", reason := "maximal class, no pearl", cands := [] ); fi; return rec( status := "survive", cands := res, pass := 2 ); end;;
if NilpotencyClassOfGroup( S58_S ) = 7 and not ForAny( MaximalSubgroups( S58_S ), IsAbelian ) and not ( IsBound( FS58_AllCands ) and FS58_AllCands = true ) then LoadPackage( "autpgrp", false );
  FS76_Cheap := FS58_MaxClassCheap; r58 := FS58_MaxClassCheap( S58_S ); PrintTo( "*errout*", "maximal class, gamma_1 not abelian: ", Length( r58.cands ), " classes of possible pearls\n" );
  if r58.status = "reject" then PrintTo( Concatenation( DIR, "/logs/stage2_", ID, "_result.log" ), ID, ";0;", Runtime(), ";", r58.reason, "\n" ); QUIT_GAP(); fi; fi;
FS58_RunStage2( ID, S58_S, DIR );;
QUIT;
