#############################################################################
##
##  identify_34049.g   SmallGroup(5^7,34049) = 5 x Y with Y = UT_3(25), a
##                     Sylow 5-subgroup of PSL_3(25) (used in the description
##                     of the twelve groups of Proposition p:abfactor).
##
##  A group Y of order 5^6, exponent 5 and class 2 with Z(Y) = Y' of order 25
##  is given by a pencil of alternating forms on Y/Z(Y) = F_5^4 (the
##  commutator map).  If every element outside Z(Y) has a centralizer of
##  order 5^4, every non-zero form of the pencil is non-degenerate; then for a
##  non-degenerate B in the pencil and another member A = B(phi -, -), the
##  B-self-adjoint map phi has characteristic polynomial p^2 with p an
##  irreducible quadratic (its elementary divisors come in pairs), so p(phi) = 0
##  makes Y/Z(Y) a 2-dimensional F_25-space on which the pencil is that of the
##  trace forms of an F_25-symplectic form.  So Y is determined by these
##  invariants, and they are those of UT_3(25), checked here.
##
##  usage: gap -q scripts/identify_34049.g < /dev/null
##
Invariants := function( Y )
    local Z;
    Z := Centre( Y );
    return [ Size( Y ), Exponent( Y ), NilpotencyClassOfGroup( Y ), Size( Z ), DerivedSubgroup( Y ) = Z,
             Collected( List( Filtered( List( RightTransversal( Y, Z ) ), y -> not y in Z ), y -> Size( Centralizer( Y, y ) ) ) ) ];
end;
S := SmallGroup( 5^7, 34049 );
Y := First( DirectFactorsOfGroup( S ), H -> Size( H ) = 5^6 );
U := Image( IsomorphismPcGroup( SylowSubgroup( SL( 3, 25 ), 5 ) ) );
Print( "direct factors of SmallGroup(5^7,34049): orders ", List( DirectFactorsOfGroup( S ), Size ), "\n" );
Print( "[ order, exponent, class, |Z|, Z = derived subgroup, centralizer orders outside Z ]\n" );
Print( "factor of order 5^6: ", Invariants( Y ), "\n" );
Print( "UT_3(25):            ", Invariants( U ), "\n" );
Print( "equal: ", Invariants( Y ) = Invariants( U ) and Invariants( Y ){[2..6]} = [ 5, 2, 25, true, [ [ 625, 5^4 - 1 ] ] ], "\n" );
QUIT;
