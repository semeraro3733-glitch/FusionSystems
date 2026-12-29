#############################################################################
##  crit.g   necessary conditions for a candidate P (essential in a saturated fusion system on S, |S| at most 3^10) that are read off the action of
##           T = N_S(P)/P, |T| at least 9, on M = P/Phi(P) (and, for T = 3^2, on characteristic sections of P)
##
##  This is the module test V4_ModuleTest of v4.g (REDUCTION.md, Section 8), with a sharper condition for cyclic T:
##    (J)  a generator x of T = C_9 has a Jordan block of size at least 6 on M, that is (x-1)^5 is not 0  (v4.g asks only for rank (x-1) at least 5).
##  Proof of (J).  X = Out_F(P) acts faithfully on M, T is a Sylow 3-subgroup of X, dim M is at most 8.  Let X_0 = O^{3'}(X), R = O_{3'}(X_0); O_3(X_0) = 1.
##    (i)  If x^3 does not centralise R, then O_3(RT) = 1, and Theorem B of Hall and Higman for RT gives the minimal polynomial (X-1)^r with r at least 6.
##    (ii) Let x^3 centralise R.  Then X_0 is not 3-soluble, and in X_0/R also O_3 = 1 (if the subgroup of order 3 of the image of T were normal, its centraliser
##         would have a normal 3-complement by Burnside's theorem and index at most 2, and X_0 would be 3-soluble).  So F*(X_0/R) = J is simple with cyclic
##         Sylow 3-subgroups, x^3 lies in J modulo R, and C(R) covers J: it contains a quasisimple L with L/Z(L) = J.  |J|_3 = 9 (otherwise x induces a field
##         automorphism of order 3 on J = L_2(q^3), L_3(q^3) or U_3(q^3), but these groups have order divisible by 9).  The simple groups with cyclic Sylow
##         3-subgroups are L_2(q), L_3(q) with q = -1 mod 3, U_3(q) with q = 1 mod 3, and J_1; with |J|_3 = 9 the bounds of Landazuri and Seitz for modules
##         of dimension at most 8 leave L_2(8) and L_2(17), and 17 does not divide |GL_8(3)|.  So L = L_2(8), X_0 = R x L and x is in L.  The irreducible
##         GF(3)L-modules have the dimensions 1, 7 and 27, and x is one block of size 7 on the module of dimension 7.
##
##  CR_Excluded( S, P ) returns "" or the name of the condition that fails: "J" (T = C_9), "M" (T of order 9 or more, not cyclic of order 9), "T" (type of T)
##
CR_F := GF( 3 );;
CR_ModuleTest := function( N, P, Phi, idx, type )
    local d, pc, gens, one, act, t1, t2, reps, vec, sec, x, U, r, T, ok, m, z, els, M;
    pc := ModuloPcgs( P, Phi ); d := Length( pc ); one := IdentityMat( d, CR_F );
    if idx >= 81 then return false; fi;
    act := n -> ImmutableMatrix( CR_F, List( pc, x -> ExponentsOfPcElement( pc, x^n ) * One( CR_F ) ) );
    if type = "C9" then
        # Q_8^3:9 on 3^6 (one block J_6), L_2(8) on 3^7 (J_7), 2^{1+6}_-:9 on 3^8 (J_8)
        if d < 6 then return false; fi;
        x := First( GeneratorsOfGroup( N ), g -> not g^3 in P );
        return not IsZero( ( act( x ) - one )^5 );                    # (J)
    fi;
    if type = "3^2" then
        # the four subgroups of order 3 of N/P
        gens := Filtered( GeneratorsOfGroup( N ), g -> not g in P ); t1 := gens[1]; t2 := First( gens, g -> not g in ClosureGroup( P, t1 ) );
        reps := [ t1, t2, t1*t2, t1*t2^2 ];
        r := List( reps, t -> RankMat( act( t ) - one ) );
        if Minimum( r ) < 2 then return false; fi;
        vec := List( [ 1 .. 4 ], i -> [ r[i] ] );
        # further characteristic sections
        sec := [];
        if d < 8 and Size( Phi ) > 1 then
            U := Omega( Center( P ), 3 ); Add( sec, [ U, TrivialSubgroup( P ) ] );
            U := DerivedSubgroup( P ); if Size( U ) > 1 then Add( sec, [ U, ClosureGroup( CommutatorSubgroup( U, P ), Agemo( U, 3 ) ) ] ); fi;
            Add( sec, [ Phi, ClosureGroup( CommutatorSubgroup( Phi, P ), Agemo( Phi, 3 ) ) ] );
        fi;
        for x in sec do
            pc := ModuloPcgs( x[1], x[2] ); one := IdentityMat( Length( pc ), CR_F );
            for r in [ 1 .. 4 ] do Add( vec[r], RankMat( List( pc, y -> ExponentsOfPcElement( pc, y^reps[r] ) * One( CR_F ) ) - one ) ); od;
        od;
        return ( vec[1] = vec[2] and vec[3] = vec[4] ) or ( vec[1] = vec[3] and vec[2] = vec[4] ) or ( vec[1] = vec[4] and vec[2] = vec[3] );
    fi;
    if idx = 27 then
        if d < 6 then return false; fi;
        M := List( GeneratorsOfGroup( N ), act );
        T := Group( Filtered( M, m -> m <> one ) ); if Size( T ) <> 27 then return false; fi;
        els := Filtered( Elements( T ), m -> Order( m ) = 3 );
        if type = "3^3" then
            return ForAll( els, m -> RankMat( m - one ) = 3 ) and RankMat( Concatenation( List( GeneratorsOfGroup( T ), m -> m - one ) ) ) = 3;
        elif type = "3^{1+2}_-" then
            return d >= 7 and ForAll( els, m -> RankMat( m - one ) >= 4 );
        else  # U_3(3)
            z := Center( T );
            return ForAll( els, m -> RankMat( m - one ) >= 2 and ( m in z or RankMat( m - one ) >= 4 ) );
        fi;
    fi;
    return true;
end;;
CR_Excluded := function( S, P )
    local N, idx, type;
    N := Normalizer( S, P ); idx := Index( N, P ); if idx < 9 then return ""; fi;
    if idx = 9 then if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in P ) then type := "C9"; else type := "3^2"; fi; else type := FS38_SylowType( N / P ); fi;
    if type = fail then return "T"; fi;
    if CR_ModuleTest( N, P, FrattiniSubgroup( P ), idx, type ) then return ""; fi;
    if type = "C9" then return "J"; else return "M"; fi;
end;;
