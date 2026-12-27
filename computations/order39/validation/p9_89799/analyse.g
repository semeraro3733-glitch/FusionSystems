# p9.89799 (unit 145, parent 2187#9109; helper A, 14 December 2026, 11:42 UTC): Stage 2 INCOMPLETE with 0 systems; the
# class E = 3^7 (elementary abelian, [2187,9,true,true,7]) has |G| = |GL_7(3)|, too large for the enumeration of the
# automizer candidates, and the U-test fails.  Here: the data of E and of the U-test (T = Aut_S(E) in GL_7(3), the
# Jordan types of T#, dim C_E(T), dim C_E(N_S(E)), log_3 |Z(S)|, the other Stage 1a classes).
#   run: gap -q -b -o 4g validation/p9_89799/analyse.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
S := PcGroupCode( 120813034956100554855666976419731283499418368, 3^9 );
Print( "#S |Z(S)| = ", Size( Centre( S ) ), ", exponent ", Exponent( S ), ", class ", NilpotencyClassOfGroup( S ),
       ", rank ", RankPGroup( S ), ", S/S' ", AbelianInvariants( S ), ", |S'| = ", Size( DerivedSubgroup( S ) ),
       ", |Phi(S)| = ", Size( FrattiniSubgroup( S ) ), "\n" );
cheap := FS38_Cheap( S );
for c in cheap.cands do
    Pc := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
    N := Normalizer( S, Pc );
    Print( "#C |E| = ", Size( Pc ), ", invariants ", AbelianInvariants( Pc ), ", abelian ", IsAbelian( Pc ), ", |N_S(E):E| = ",
           Index( N, Pc ), ", normal ", IsNormal( S, Pc ), ", E >= Z(S) ", IsSubset( Pc, Centre( S ) ), "\n" );
    if IsElementaryAbelian( Pc ) and Size( Pc ) = 3^7 then
        T := FS38_AutSMatrices( S, Pc, N );
        nt := Filtered( AsList( T ), g -> not IsOne( g ) );
        Print( "#E T = Aut_S(E): order ", Size( T ), ", elementary abelian ", IsElementaryAbelian( T ), "\n" );
        for g in nt do
            Print( "#E   rank(t-1) ", RankMat( g - One( g ) ), ", rank (t-1)^2 ", RankMat( ( g - One( g ) )^2 ), "\n" );
        od;
        CT := NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( T ), t -> TransposedMat( t - t^0 ) ) ) ) );
        Print( "#E dim C_E(T) = ", Length( CT ), ", log_3 |E cap C_S(N_S(E))| = ", LogInt( Size( Intersection( Pc, Centralizer( S, N ) ) ), 3 ),
               ", dim [E, T] = ", RankMat( Concatenation( List( GeneratorsOfGroup( T ), t -> t - t^0 ) ) ), "\n" );
        Print( "#E FS39_UBoundIncomplete: ", FS39_UBoundIncomplete( S, Pc ), " (FS39_U_INCOMPLETE2 ", FS39_U_INCOMPLETE2, ", 3 ", FS39_U_INCOMPLETE3, ")\n" );
    fi;
od;
Print( "#S |Aut(S)| = ", Size( AutomorphismGroup( S ) ), " (helper A, Stage 1b: 12397455648)\n" );
Print( "#DONE\n" );
QUIT;
