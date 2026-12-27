# Positive control of scripts/sl29.g (13 December 2026).  In G = Sp_4(9) x C_3 with Sylow 3-subgroup
# S = P x C_3 (P a Sylow 3-subgroup of Sp_4(9), |S| = 3^9), the subgroup E = Q x C_3, Q = 9^{1+2} the unipotent
# radical of the point stabilizer N_G(Z(P)) = 9^{1+2}:(GL_1(9) x SL_2(9)), is F_S(G)-essential (Out_G(E) contains
# SL_2(9)) and satisfies the hypotheses of the SL_2(9) centre lemma; so FS39_SL29Test( S, Ec ) must return
# hyp = true and excluded = false.  (The subgroup is called Ec: E is a read-only global of GAP.)
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS39_Path( "scripts/sl29.g" ) );
SetPrintFormattingStatus( "*stdout*", false );
t0 := Runtime();
G := Sp( 4, 9 );
hom := ActionHomomorphism( G, NormedRowVectors( GF( 9 )^4 ), OnLines );
Gp := Image( hom );
Pp := SylowSubgroup( Gp, 3 );
Pa := Normalizer( Gp, Centre( Pp ) );
Qp := PCore( Pa, 3 );
Print( "# |P| = 3^", Log( Size( Pp ), 3 ), ", |N_G(Z(P))| = ", Size( Pa ), ", |Q| = 3^", Log( Size( Qp ), 3 ),
       ", Q' = Z(Q) of order ", Size( DerivedSubgroup( Qp ) ), "\n" );
iso := IsomorphismPcGroup( Pp );
Ppc := Image( iso ); Qpc := Image( iso, Qp );
S := DirectProduct( Ppc, CyclicGroup( 3 ) );
Ec := ClosureGroup( Image( Embedding( S, 1 ), Qpc ), Image( Embedding( S, 2 ) ) );
Print( "# |S| = 3^", Log( Size( S ), 3 ), ", |E| = 3^", Log( Size( Ec ), 3 ), ", E normal in S: ", IsNormal( S, Ec ),
       ", |Z(E)| = ", Size( Centre( Ec ) ), ", |Z(S)| = ", Size( Centre( S ) ), ", exponent of E: ", Exponent( Ec ), "\n" );
r := FS39_SL29Test( S, Ec );
Print( "# FS39_SL29Test( S, Ec ) = ", r, "\n" );
if IsBound( r.hyp ) and r.hyp = true and r.excluded = false then
    Print( "# control passed: the hypotheses hold and E is not excluded\n" );
else
    Print( "# CONTROL FAILED\n" );
fi;
# the Stage 1a record of S, for information (F_S(G) has O_3 <> 1, so Stage 1a may reject S)
cheap := FS38_Cheap( S );
Print( "# FS38_Cheap( S ).status = ", cheap.status );
if IsBound( cheap.cands ) then
    Print( ", candidates of orders ", List( cheap.cands, c -> c.order ), ", E among them: ",
           ForAny( cheap.cands, c -> c.E = Ec ), ", sl29 tests ", List( cheap.cands, c -> FS39_SL29Test( S, c.E ) ) );
fi;
Print( "\n# done, ", Int( ( Runtime() - t0 ) / 1000 ), " s\n" );
QUIT;
