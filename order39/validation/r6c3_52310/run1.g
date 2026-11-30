# Identification of the 20 systems of r6c3.52310 = 3^{1+2}_+ x (C3 wr C3 x C3 x C3) (30 November 2026)
SizeScreen( [ 4096, 24 ] );
Read( "/home/user/fusionsystems/order39/validation/r6c3_52310/ident_split.g" );
t0 := Runtime();
res := FSP_IdentifySplit( "r6c3.52310", 5282461163869979421416446108416, [ 27, 3 ] );
Print( "result: ", res, " (", Runtime() - t0, " ms)\n" );
QUIT;
