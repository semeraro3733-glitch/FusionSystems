#############################################################################
##  stage1c.g   Stage 1 after the candidates of Stage 1a, for order 3^10:  all tests for single candidates that do not need Out(P), then the tests with Aut(S)
##              (REDUCTION.md, 11.5 and 11.7);  read by stages.g after elab310.g, crit.g, critz.g and blocks.g
##
##  S1_Excluded( S, P )   "" or the condition that shows that the candidate P is not essential:
##       crit.g        T = N_S(P)/P of order at least 9: the module tests and (J)
##       T6            P elementary abelian of index 3, |S| at least 3^10, S of class at least 3: P is not essential if O_3(F) = 1 (REDUCTION.md, Theorem 6)
##       L8            some elementary abelian normal subgroup V of S with |S:C_S(V)| = 3, on which S has at least two non-trivial Jordan blocks, is not in P (blocks.g, Lemma 8)
##       pattern32, e34, eab, table, sl29     the tests of ../../order39/scripts for T = 3^2 and for abelian P (with (AB) and lists/gl78_table.g, elab310.g)
##     All conditions except T6 hold for the essential subgroups of every saturated system on S, so they can be used for the candidates of Gautam's theorem,
##     which are essential in a subsystem on S.  In T6 P is the only abelian subgroup of index 3, so it is equal to its F-conjugates.
##
##  S1_Stage1c( S )       rec( status, reason, aut, classes ):  first (T8), Theorem 8:  O_3(F) is not 1 for every F on S (blocks.g);  the candidates of Stage 1a without the excluded ones, then
##       (R3a), (R3), (R3')   as in Stage 1a, for the remaining candidates (code of FS39_Pattern32Filter);
##       (R4)   no proto-essential subgroup is left (closure of the candidates under automorphisms, ProtoEssentialSubgroups, with S1_Excluded);
##       (R5)   a characteristic subgroup of S that lies in all of them and is characteristic in each;   (R6)  S <> [S,O^3(Aut(S))]<all of them>;
##       (Z)    the rank condition of critz.g
##
S1_Pattern32Old := FS39_Pattern32Candidates;;
S1_Excluded1 := function( S, P )
    if Size( S ) >= 3^10 and Index( S, P ) = 3 and IsElementaryAbelian( P ) and NilpotencyClassOfGroup( S ) > 2 then return "T6"; fi;
    if S1_L8( S, P ) then return "L8"; fi;
    return CR_Excluded( S, P );
end;;
# Stage 2 and the filters of ../../order39/scripts treat these candidates like those that are excluded by pattern32.g
FS39_Pattern32Candidates := function( S, P, rest... ) if S1_Excluded1( S, P ) <> "" then return []; fi; return CallFuncList( S1_Pattern32Old, Concatenation( [ S, P ], rest ) ); end;;
S1_Excluded := function( S, P )
    local r;
    r := S1_Excluded1( S, P ); if r <> "" then return r; fi;
    if S1_Pattern32Old( S, P ) = [] then return "pattern32"; fi;
    if PClassPGroup( S ) = 2 then return ""; fi;
    P := SubgroupNC( S, GeneratorsOfGroup( P ) );
    if FS39_E34Test( S, P ).excluded then return "e34"; fi;
    if FS39_EabTest( S, P ).excluded then return "eab"; fi;
    if FS39_TableTest( S, P ).excluded then return "table"; fi;
    if FS39_SL29Test( S, P ).excluded then return "sl29"; fi;
    return "";
end;;
S1_Stage1c := function( S )
    local r, ex, f, hook, h, proto, res, x, z;
    res := rec( aut := 0, classes := [], excluded := [] );
    if S1_T8( S ) then res.status := "reject"; res.reason := "two Jordan blocks on Z(M), |M:Z(M)| = 9 (T8)"; return res; fi;
    r := FS38_Cheap( S ); if r.status <> "survive" then res.status := "reject"; res.reason := Concatenation( "1a: ", r.reason ); return res; fi;
    ex := List( r.cands, c -> S1_Excluded( S, c.E ) ); res.excluded := Collected( Filtered( ex, e -> e <> "" ) );
    if ForAny( ex, e -> e <> "" ) then
        hook := FS39_Pattern32Candidates;
        FS39_Pattern32Candidates := function( X, P, rest... ) if ex[ PositionProperty( r.cands, c -> IsIdenticalObj( c.E, P ) ) ] <> "" then return []; fi; return fail; end;
        f := FS39_Pattern32Filter( S, r ); FS39_Pattern32Candidates := hook;
        if f.status = "reject" then res.status := "reject"; res.reason := f.log{[ PositionSublist( f.log, "test" ) + 6 .. Length( f.log ) ]}; return res; fi;
        r := f.cheap;
    fi;
    h := FS_AutHandle( S ); res.aut := Size( h.model );
    proto := ProtoEssentialSubgroups( S, rec( candidates := List( r.cands, c -> c.E ), test := function( X, P ) return FS_IsProtoEssentialByTests( X, P ) and S1_Excluded( X, P ) = ""; end ) );
    res.classes := List( [ 1 .. Length( proto.autreps ) ], i -> [ Size( proto.autreps[i] ), Index( Normalizer( S, proto.autreps[i] ), proto.autreps[i] ), IsElementaryAbelian( proto.autreps[i] ),
                                                                  RankPGroup( proto.autreps[i] ), Number( proto.label, l -> l = i ) ] );
    res.status := "reject";
    if Length( proto.sreps ) = 0 then res.reason := "no proto-essential subgroup (R4)"; return res; fi;
    if FS_CharacteristicSubgroupTest( proto.sreps, S ) then res.reason := "characteristic subgroup in all proto-essentials (R5)"; return res; fi;
    x := ClosureGroup( FS_CommutatorWithAutomorphisms( S, List( GeneratorsOfGroup( FS38_OpResidual( h.model, 3 ) ), h.from ) ), Concatenation( List( proto.sreps, GeneratorsOfGroup ) ) );
    if Size( x ) < Size( S ) then res.reason := "[S,O^3(Aut(S))] and the proto-essentials do not generate S (R6)"; return res; fi;
    x := List( proto.sreps, P -> CZ_Bound( S, P ) ); z := RankPGroup( Omega( Center( S ), 3 ) );
    if Sum( x ) < z then res.reason := Concatenation( "rank condition (Z): rank ", String( z ), ", bounds ", String( x ) ); return res; fi;
    res.status := "survive"; res.reason := ""; return res;
end;;
S1_Stage1cLine := function( i, r )
    local nb; nb := s -> Filtered( String( s ), c -> not c in " \n" );
    return Concatenation( String( i ), ";", r.status, ";", ReplacedString( r.reason, ";", "," ), ";|Aut(S)|=", String( r.aut ), ";excluded ", nb( r.excluded ), ";", nb( r.classes ) );
end;;
