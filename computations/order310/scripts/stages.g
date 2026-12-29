#############################################################################
##  stages.g   Stage 1a, Stage 1b and Stage 2 (the programs for order 3^9 in ../../order39/scripts) for groups given by codes; no information on a member
##             E of E* is used here
##
##    1a  all candidates of Gautam's theorem and the cheap necessary conditions (FS38_Cheap)
##    1c  all further tests for single candidates, then the tests with Aut(S) (stage1c.g)
##    2   the enumeration of all saturated systems with O_3(F) = 1 and O^3(F) = F (FS39_Stage2 with elab310.g, closures3.g and tree.g)
##    (1b, 1p: the earlier form of 1c:  FS39_PreFilter1b, which is all of 1p, then FS38_Stage1b)
##
##  To be set before:  INFILE (lines <name>;...;<code>, the code is the entry number CODEPOS, default: the last one), OUT, NN (default 10),
##                     STAGES (default [ "1a", "1c" ]; without "1a": the groups are known to survive Stage 1a; ...),
##                     MODD, RESD (only the lines with number mod MODD = RESD; default all),  LINES (a list of line numbers; default: all; then OUT is not
##                     emptied),  WORK (directory for the logs, checkpoints and systems of Stage 2)
##  For long lists use run_stages.py, which starts this file with a time limit for every group.
##  Output:  1a;<line number>;<name>;<line of FS38_Line>;<ms>
##           1c;<line number>;<name>;<line of S1_Stage1cLine>;<ms>               (for the survivors of 1a)
##           2;<line number>;<name>;<line number>;<done|incomplete>;<number of systems>;<number of Borel subgroups>;<ms>   (for the survivors of 1c)
##           and, if there are systems, WORK/sys_<line number>.txt with the lines  F: <description>  and  D: <generators>  for each of them
##
if not IsBound( NN ) then NN := 10; fi; if not IsBound( MODD ) then MODD := 1; RESD := 0; fi; if not IsBound( STAGES ) then STAGES := [ "1a", "1c" ]; fi;
if not IsBound( CODEPOS ) then CODEPOS := 0; fi; if not IsBound( LINES ) then LINES := fail; fi;
S1_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/" );;
Read( Concatenation( S1_REPO, "order39/scripts/stage1b.g" ) );; Read( Concatenation( S1_REPO, "order39/scripts/stage2_batch.g" ) );;
Read( Concatenation( S1_REPO, "order39/scripts/stage1a.g" ) );;
# (the accelerated Stage 1a delays some automorphism groups: they are completed before the test that needs their generators)
S1_CharTestOld := FS39_CharacteristicSubgroupTestCands;;
FS39_CharacteristicSubgroupTestCands := function( cands, S )
    local c;
    for c in cands do if IsBound( c.aut ) and IsRecord( c.aut ) and not IsBound( c.aut.glAutos ) then
        FS38_IsCharUnderAut( c.aut, TrivialSubgroup( c.E ) ); if not IsBound( c.aut.glAutos ) then c.aut := AutomorphismGroupPGroup( c.E ); fi;
    fi; od;
    return S1_CharTestOld( cands, S );
end;;
# Aut(P) for special groups P of rank at least 6 without AutPGrp
Read( "autclass2.g" );;
# abelian candidates (rank 7 and 8, and those that are not normal in S)
Read( "elab310.g" );;
# candidates P with |N_S(P):P| = 3 that are not elementary abelian: without Out(P)
Read( "closures3.g" );; Read( "closures9.g" );;
# the enumeration for one Borel subgroup, essential subgroups in decreasing order, with the saturation test of saturation.g
Read( "saturation.g" );; Read( "tree.g" );; Read( "borels.g" );;
# single candidates: the module tests for |N_S(P):P| at least 9; the rank condition; Stage 1c
Read( "crit.g" );; Read( "critz.g" );; Read( "blocks.g" );; Read( "stage1c.g" );;
# For |S| = 3^10 the group T = N_S(E)/E can be 3^{1+2}_- = 9:3, the Sylow 3-subgroup of L_2(8):3 (on E/Phi(E) of order 3^7); this type is not known to
# FS38_SylowType, because it is not possible for |S| < 3^10.
S1_SylowTypeOld := FS38_SylowType;; S1_RequiredDivisorOld := FS38_RequiredDivisor;;
FS38_SylowType := function( Q ) local t; t := S1_SylowTypeOld( Q ); if t = fail and Size( Q ) = 27 and not IsAbelian( Q ) and Exponent( Q ) = 9 then return "3^{1+2}_-"; fi; return t; end;;
FS38_RequiredDivisor := function( type ) if type = "3^{1+2}_-" then return 7; fi; return S1_RequiredDivisorOld( type ); end;;
# Lemma 8 and Theorem 8 (blocks.g) before the tests of the candidates:  a subgroup that does not contain V is not essential in any saturated system on S, so it can be left out of
# the list of Gautam's theorem;  this also avoids the automorphism groups of large subgroups like 3^{1+2}_+ x 3^6
S1_CandidatesOld := FS38_Candidates;;
FS38_Candidates := function( X ) local c; c := S1_CandidatesOld( X ); if ForAny( S1_Blocks( X ), r -> r.blocks >= 2 ) then c := Filtered( c, P -> not S1_L8( X, P ) ); fi; return c; end;;
# The module tests of crit.g for a candidate P with |N_S(P):P| at least 9 before its characteristic subgroups and Aut(P) are computed (80-90% of the time of Stage 1a was
# spent there, mostly for candidates that Stage 1c excludes by these tests in some milliseconds).  A subgroup that fails them is not essential in any saturated system on S.
S1_Group := fail;; S1_EarlyOld := FS38_ExtraEarlyOrderTest;;
FS38_ExtraEarlyOrderTest := function( E, type )
    if S1_Group <> fail and type <> "C3" and CR_Excluded( S1_Group, E ) <> "" then return true; fi;
    return S1_EarlyOld <> false and S1_EarlyOld( E, type );
end;;
# the candidates of Stage 1a are computed once for each group
S1_CheapInner := FS38_Cheap;; S1_Memo := fail;;
FS38_Cheap := function( X )
    local r, old;
    if S1_Memo <> fail and IsIdenticalObj( S1_Memo[1], X ) then return S1_Memo[2]; fi;
    if S1_T8( X ) then r := rec( status := "reject", reason := "two Jordan blocks on Z(M), |M:Z(M)| = 9 (T8)" ); else old := S1_Group; S1_Group := X; r := S1_CheapInner( X ); S1_Group := old; fi;
    S1_Memo := [ X, r ]; return r;
end;;
S1_Line := function( file, line ) local o; o := OutputTextFile( file, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, line, "\n" ); CloseStream( o ); end;;
S1_Stage2 := function( i, name, S )
    local r, f, k, st;
    r := FS39_Stage2( S, name, Concatenation( WORK, "/st2_", String( i ), ".log" ), Concatenation( WORK, "/st2_", String( i ), "_ckpt.txt" ) );
    if Length( r.descriptions ) > 0 then
        f := Concatenation( WORK, "/sys_", String( i ), ".txt" ); PrintTo( f, "" ); S1_Line( f, Concatenation( "S: ", name, ";", String( CodePcGroup( S ) ) ) );
        for k in [ 1 .. Length( r.descriptions ) ] do S1_Line( f, Concatenation( "F: ", r.descriptions[k] ) ); S1_Line( f, Concatenation( "D: ", r.data[k] ) ); od;
    fi;
    if r.incomplete then st := "incomplete"; else st := "done"; fi;
    S1_Line( OUT, Concatenation( "2;", String( i ), ";", name, ";", String( i ), ";", st, ";", String( Length( r.descriptions ) ), ";", String( r.nborel ), ";", String( r.time ) ) );
end;;
S1_Run := function()
    local s, l, i, x, S, t, r, st1, st2;
    s := InputTextFile( INFILE ); l := Filtered( SplitString( ReadAll( s ), "\n" ), x -> Length( x ) > 0 ); CloseStream( s );
    st1 := State( GlobalMersenneTwister ); st2 := State( GlobalRandomSource );
    for i in [ 1 .. Length( l ) ] do
        if i mod MODD <> RESD or ( LINES <> fail and not i in LINES ) then continue; fi;
        Reset( GlobalMersenneTwister, st1 ); Reset( GlobalRandomSource, st2 );
        x := SplitString( l[i], ";" ); if CODEPOS = 0 then S := x[ Length( x ) ]; else S := x[ CODEPOS ]; fi; S := PcGroupCode( Int( S ), 3^NN );
        # nilpotency class at most 2: the order of S is a power of 27 by the theorem of van Beek (arXiv:2409.18870), if there is a system with O_3(F) = 1
        # (so the filter for p-class 2 of order 3^9, which contains a clause for |S| = 3^9, is never used for |S| = 3^10)
        if NN mod 3 <> 0 and NilpotencyClassOfGroup( S ) <= 2 then S1_Line( OUT, Concatenation( "1a;", String( i ), ";", x[1], ";", String( i ), ";reject;class at most 2 (van Beek);;0" ) ); continue; fi;
        if "1a" in STAGES then
            t := Runtime(); r := FS38_Cheap( S );
            S1_Line( OUT, Concatenation( "1a;", String( i ), ";", x[1], ";", FS38_Line( i, r ), ";", String( Runtime() - t ) ) );
            if r.status <> "survive" then continue; fi;
        fi;
        if "1p" in STAGES then
            t := Runtime(); r := FS39_PreFilter1b( S );
            if r <> fail then S1_Line( OUT, Concatenation( "1p;", String( i ), ";", x[1], ";", String( i ), ";reject;before Aut(S): ", ReplacedString( String( r ), ";", "," ), ";", String( Runtime() - t ) ) ); continue; fi;
            S1_Line( OUT, Concatenation( "1p;", String( i ), ";", x[1], ";", String( i ), ";survive;;", String( Runtime() - t ) ) );
        fi;
        if "1b" in STAGES then
            t := Runtime(); r := FS39_PreFilter1b( S );
            if r <> fail then S1_Line( OUT, Concatenation( "1b;", String( i ), ";", x[1], ";", String( i ), ";reject;before Aut(S): ", ReplacedString( String( r ), ";", "," ), ";", String( Runtime() - t ) ) ); continue; fi;
            r := FS38_Stage1b( S ); S1_Line( OUT, Concatenation( "1b;", String( i ), ";", x[1], ";", FS38_Stage1bLine( i, r ), ";", String( Runtime() - t ) ) );
            if r.status <> "survive" then continue; fi;
        fi;
        if "1c" in STAGES then
            t := Runtime(); r := S1_Stage1c( S ); S1_Line( OUT, Concatenation( "1c;", String( i ), ";", x[1], ";", S1_Stage1cLine( i, r ), ";", String( Runtime() - t ) ) );
            if r.status <> "survive" then continue; fi;
        fi;
        if "2" in STAGES then S1_Stage2( i, x[1], S ); fi;
    od;
end;;
if LINES = fail then PrintTo( OUT, "" ); fi;
S1_Run(); Print( "CHUNKEND\n" );
QUIT;
