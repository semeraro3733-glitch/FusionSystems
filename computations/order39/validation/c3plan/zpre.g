# The Z-mover pre-test for groups S of 3-class 3 with |P_2(S)| = 3 (2 December 2026, draft).
#
# Lemma.  Let S be a 3-group with P_3(S) = 1 and Z = P_2(S) of order 3, and F a saturated fusion system on S with
# O_3(F) = 1.  Then some F-essential subgroup E (fully normalized, as in [AKO, I.3.2]) has 3-class at most 2
# (P_2(E) = 1), and Z is not characteristic in E.
# Proof.  Z is central and characteristic in S, so it lies in every centric subgroup, in particular in every
# essential subgroup, and it is Aut_F(S)-invariant.  If Z were Aut_F(E)-invariant for every F-essential E, it would
# be normal in F [AKO, Prop. I.4.5], against O_3(F) = 1.  So some essential E has an F-automorphism moving Z; then Z
# is not characteristic in E.  P_2(E) <= P_2(S) = Z (the lower exponent-3 central series is monotone) and P_2(E) is
# characteristic in E, so P_2(E) <> Z, that is P_2(E) = 1.
#
# Every essential subgroup is S-conjugate to a candidate of Stage 1a which passes its tests for candidates (Gautam's
# theorem and Lemma R2 of the order 3^8 report: the list res of FS38_Cheap before the rules (R3), (R3'), (R3a)).
# The 3-class of E and the property "Z is characteristic in E" do not change under S-conjugation (Z is normal in S).
# So if no candidate of 3-class at most 2 in which Z is not visibly characteristic passes these tests, S supports no
# saturated fusion system with O_3(F) = 1.
#
# FS39_ZMoverPre( S ) runs FS38_Cheap with
#   * the candidate list restricted to the candidates of 3-class at most 2 (wrapper of FS38_Candidates), and
#   * with FS39_ZP_CHAR, every non-elementary-abelian candidate E with Z in FS38_CharList( E ) rejected (wrapper of
#     FS38_ExtraEarlyOrderTest, which FS38_Cheap calls for every non-elementary-abelian candidate after the class step;
#     FS38_CharList has a one-place memory, so the chain test that follows does not compute it again),
# and reports "reject" only if the list res ends empty ("no candidate essential subgroup"); any other outcome (in
# particular the rules (R3), (R3'), (R3a), which need the full list) gives "keep", and then FS38_Cheap is to be run
# as before.  It returns fail if |P_2(S)| <> 3 or 3-class <> 3, or if the computation fails.

if not IsBound( FS39_ZP_CHAR ) then FS39_ZP_CHAR := true; fi;
FS39_ZP_Counts := rec( calls := 0, rejected := 0, cands := 0, class2 := 0, zchar := 0 );

FS39_ZMoverPre := function( S )
    local P, Z, savedC, savedE, r;
    P := PCentralSeries( S, 3 );
    if Length( P ) <> 4 or Size( P[3] ) <> 3 then return fail; fi;
    Z := P[3];
    FS39_ZP_Counts.calls := FS39_ZP_Counts.calls + 1;
    savedC := FS38_Candidates; savedE := FS38_ExtraEarlyOrderTest;
    FS38_Candidates := function( s )
        local c, c2;
        c := savedC( s );
        c2 := Filtered( c, E -> PClassPGroup( E ) <= 2 );
        FS39_ZP_Counts.cands := FS39_ZP_Counts.cands + Length( c );
        FS39_ZP_Counts.class2 := FS39_ZP_Counts.class2 + Length( c2 );
        return c2;
    end;
    if FS39_ZP_CHAR then
        FS38_ExtraEarlyOrderTest := function( E, type )
            if Z in FS38_CharList( E ) then FS39_ZP_Counts.zchar := FS39_ZP_Counts.zchar + 1; return true; fi;
            return savedE <> false and savedE( E, type );
        end;
    fi;
    r := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
    FS38_Candidates := savedC; FS38_ExtraEarlyOrderTest := savedE;
    if not r[1] then return fail; fi;
    if r[2].status = "reject" and r[2].reason = "no candidate essential subgroup" then
        FS39_ZP_Counts.rejected := FS39_ZP_Counts.rejected + 1;
        return "reject";
    fi;
    return "keep";
end;
