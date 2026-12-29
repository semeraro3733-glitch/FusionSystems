#############################################################################
##  stage1.g   Stage 1a (all candidates of Gautam's theorem, the cheap necessary conditions, FS38_Cheap) and Stage 1b (FS38_Stage1b with the filters of
##             ../../order39/scripts/stage1b.g) for groups of order 3^10 given by codes; no information on a member E of E* is used here
##
##  To be set before:  INFILE (lines <name>;...;<code>, the code is the entry number CODEPOS, default: the last one), OUT, NN (default 10),
##                     MODD, RESD (only the lines with number mod MODD = RESD; default all),  ONLY1A (default false)
##  Output:  1a;<line number>;<name>;<line of FS38_Line>;<ms>      and for the survivors   1b;<line number>;<name>;<line of FS38_Stage1bLine>;<ms>
##
if not IsBound( NN ) then NN := 10; fi; if not IsBound( MODD ) then MODD := 1; RESD := 0; fi; if not IsBound( ONLY1A ) then ONLY1A := false; fi;
if not IsBound( CODEPOS ) then CODEPOS := 0; fi;
S1_REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/" );;
Read( Concatenation( S1_REPO, "order39/scripts/stage1b.g" ) );; Read( Concatenation( S1_REPO, "order39/scripts/stage1a.g" ) );;
# For |S| = 3^10 the group T = N_S(E)/E can be 3^{1+2}_- = 9:3, the Sylow 3-subgroup of L_2(8):3 (on E/Phi(E) of order 3^7); this type is not known to
# FS38_SylowType, because it is not possible for |S| < 3^10.
S1_SylowTypeOld := FS38_SylowType;; S1_RequiredDivisorOld := FS38_RequiredDivisor;;
FS38_SylowType := function( Q ) local t; t := S1_SylowTypeOld( Q ); if t = fail and Size( Q ) = 27 and not IsAbelian( Q ) and Exponent( Q ) = 9 then return "3^{1+2}_-"; fi; return t; end;;
FS38_RequiredDivisor := function( type ) if type = "3^{1+2}_-" then return 7; fi; return S1_RequiredDivisorOld( type ); end;;
S1_Line := function( file, line ) local o; o := OutputTextFile( file, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, line, "\n" ); CloseStream( o ); end;;
S1_Run := function()
    local s, l, i, x, S, t, r, n, m;
    s := InputTextFile( INFILE ); l := Filtered( SplitString( ReadAll( s ), "\n" ), x -> Length( x ) > 0 ); CloseStream( s ); n := 0; m := 0;
    for i in [ 1 .. Length( l ) ] do
        if i mod MODD <> RESD then continue; fi;
        x := SplitString( l[i], ";" ); if CODEPOS = 0 then S := x[ Length( x ) ]; else S := x[ CODEPOS ]; fi; S := PcGroupCode( Int( S ), 3^NN ); n := n + 1;
        # nilpotency class at most 2: the order of S is a power of 27 by the theorem of van Beek (arXiv:2409.18870), if there is a system with O_3(F) = 1
        # (so the filter for p-class 2 of order 3^9, which contains a clause for |S| = 3^9, is never used here)
        if NN mod 3 <> 0 and NilpotencyClassOfGroup( S ) <= 2 then S1_Line( OUT, Concatenation( "1a;", String( i ), ";", x[1], ";", String( i ), ";reject;class at most 2 (van Beek);;0" ) ); continue; fi;
        t := Runtime(); r := FS38_Cheap( S );
        S1_Line( OUT, Concatenation( "1a;", String( i ), ";", x[1], ";", FS38_Line( i, r ), ";", String( Runtime() - t ) ) );
        if r.status <> "survive" then continue; fi; m := m + 1;
        if ONLY1A then continue; fi;
        t := Runtime(); r := FS39_PreFilter1b( S );
        if r <> fail then S1_Line( OUT, Concatenation( "1b;", String( i ), ";", x[1], ";reject;", String( r ), ";", String( Runtime() - t ) ) ); continue; fi;
        r := FS38_Stage1b( S ); S1_Line( OUT, Concatenation( "1b;", String( i ), ";", x[1], ";", FS38_Stage1bLine( i, r ), ";", String( Runtime() - t ) ) );
    od;
    return [ n, m ];
end;;
PrintTo( OUT, "" );
Print( "GROUPS, SURVIVORS OF 1a: ", S1_Run(), "\nCHUNKEND\n" );
QUIT;
