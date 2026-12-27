#############################################################################
##
##  borels_goursat.g   The classes of 3'-subgroups of Q = Aut(S)/O_3(Aut(S))
##                     (the Borel subgroups of Stage 2) when Q = Q1 x C with
##                     C central and elementary abelian of order 2^k.
##
##  The cover method of the package (FS_PPrimeSubgroupClasses) fuses the
##  classes of subgroups of the covers under Q by conjugacy tests.  For the
##  group r6c4.8, Q = GL_4(3) x C_2 x C_2 (order 97044480), a Sylow
##  2-subgroup has 12548 classes of subgroups, and the fusion did not finish
##  in two hours.  The central factor is split off instead (Goursat):
##
##  A subgroup U of Q1 x C is determined by U1 = its projection to Q1,
##  N2 = U meet C, and the homomorphism phi: U1 -> C/N2 with
##  U = { u c : u in U1, c N2 = phi(u) }.  Conjugation by g in Q1 (C is
##  central) maps (U1, N2, phi) to (U1^g, N2, phi o c_g^-1).  So the classes
##  of 3'-subgroups of Q are the triples with U1 running over the classes of
##  3'-subgroups of Q1 (FS_PPrimeSubgroupClasses on Q1), N2 over the
##  subgroups of C, and phi over the orbits of N_Q1(U1) on
##  Hom(U1, C/N2) = Hom(U1/(U1' U1^2), C/N2).  A representative lies in the
##  3'-subgroup Y x C, Y the cover of Q1 containing U1, which serves as its
##  cover.
##
##  FS39_BorelClassesGoursat( S ) returns rec( covers, classes ) in the form
##  of FS_PPrimeSubgroupClasses, or fail if Q does not split off a
##  non-trivial central elementary abelian 2-subgroup.
##  FS39_WriteBorelsGoursat( S, file ) writes the list with
##  FS_WriteBorelClasses (read by Stage 2 through FS_Options.borelListFile).
##

# a decomposition Q = Q1 x C with C <= Z(Q) elementary abelian 2-group, as
# large as possible: [ Q1, C ], or fail
FS39_CentralDirectFactor := function( Q )
    local Z, Om, D, best, C, hom, QQ, CQ, H, Q1, cls;
    Z := Centre( Q );
    if Size( Z ) mod 2 <> 0 then return fail; fi;
    Om := Omega( SylowSubgroup( Z, 2 ), 2 );
    D := DerivedSubgroup( Q );
    best := fail;
    for C in Reversed( List( ConjugacyClassesSubgroups( Om ), Representative ) ) do
        if Size( C ) = 1 or Size( Intersection( C, D ) ) > 1 then continue; fi;
        if best <> fail and Size( C ) <= Size( best[2] ) then continue; fi;
        # Q1 = the preimage of a complement H of C D / D in Q / D
        hom := NaturalHomomorphismByNormalSubgroup( Q, D );
        QQ := Image( hom ); CQ := Image( hom, C );
        for H in List( ConjugacyClassesSubgroups( QQ ), Representative ) do
            if Size( H ) * Size( CQ ) <> Size( QQ ) or Size( Intersection( H, CQ ) ) > 1 then continue; fi;
            Q1 := PreImage( hom, H );
            if Size( Intersection( Q1, C ) ) = 1 then best := [ Q1, C ]; break; fi;
        od;
    od;
    return best;
end;

FS39_BorelClassesGoursat := function( S )
    local md, Q, dec, Q1, C, data1, covers, classes, subsC, c, U1, j, N, gensU1, D2, hom, A1, pcA, r, basis, mats, G, N2,
          qC, CbarPc, s, cbasis, vecs, orbs, phi, o, i, gens, lift, U, F2, imgsC, cov, nc, t;
    t := Runtime();
    md := FS_AutModuloPCore( S );
    Q := md.Q;
    dec := FS39_CentralDirectFactor( Q );
    if dec = fail then return fail; fi;
    Q1 := dec[1]; C := dec[2];
    Info( InfoFusionSystems, 1, "FS39_BorelClassesGoursat: |Q| = ", Size( Q ), " = |Q1| ", Size( Q1 ), " x |C| ", Size( C ) );
    data1 := FS_PPrimeSubgroupClasses( Q1, 3 );
    Info( InfoFusionSystems, 1, "FS39_BorelClassesGoursat: ", Length( data1.classes ), " classes of 3'-subgroups of Q1 (", Runtime() - t, " ms)" );
    F2 := GF( 2 );
    covers := List( data1.covers, Y -> ClosureGroup( Y, C ) );
    nc := Length( covers );
    Add( covers, C );                     # the cover of the classes with U1 = 1
    subsC := List( ConjugacyClassesSubgroups( C ), Representative );
    classes := [];
    for c in data1.classes do
        U1 := c.U; j := c.j;
        if j = 0 then j := nc + 1; fi;      # U1 = 1: inside C
        if Size( U1 ) = 1 then
            # the subgroups of C
            for N2 in subsC do
                if Size( N2 ) = 1 then Add( classes, rec( U := TrivialSubgroup( Q ), j := 0 ) );
                else Add( classes, rec( U := N2, j := j ) ); fi;
            od;
            continue;
        fi;
        gensU1 := GeneratorsOfGroup( U1 );
        D2 := ClosureGroup( DerivedSubgroup( U1 ), List( gensU1, g -> g^2 ) );
        if Index( U1, D2 ) = 1 then
            # no homomorphism to C: U = U1 x N2
            for N2 in subsC do Add( classes, rec( U := ClosureGroup( U1, N2 ), j := j ) ); od;
            continue;
        fi;
        hom := NaturalHomomorphismByNormalSubgroup( U1, D2 );
        A1 := Image( hom );
        pcA := Pcgs( Image( IsomorphismPcGroup( A1 ) ) );
        hom := hom * IsomorphismPcGroup( A1 );
        pcA := Pcgs( Image( hom ) );
        r := Length( pcA );
        basis := List( pcA, x -> PreImagesRepresentative( hom, x ) );
        N := Normalizer( Q1, U1 );
        # the matrices of c_g (a -> a^g) on A1 = GF(2)^r, rows = images of the basis
        mats := List( GeneratorsOfGroup( N ), g -> List( basis, b -> ExponentsOfPcElement( pcA, ImagesRepresentative( hom, b^g ) ) * One( F2 ) ) );
        G := Group( mats, IdentityMat( r, F2 ) );
        for N2 in subsC do
            if Size( N2 ) = Size( C ) then Add( classes, rec( U := ClosureGroup( U1, C ), j := j ) ); continue; fi;
            qC := NaturalHomomorphismByNormalSubgroup( C, N2 );
            CbarPc := Pcgs( Image( qC ) );
            s := Length( CbarPc );
            cbasis := List( CbarPc, x -> PreImagesRepresentative( qC, x ) );
            # phi as s column vectors in GF(2)^r: phi(a)_k = a . col_k; the
            # action phi -> phi o c_g^-1 is col_k -> M_g col_k, i.e. on the
            # transposed rows v -> v M_g^T
            vecs := Tuples( List( Tuples( [ 0, 1 ], r ), v -> ImmutableVector( F2, v * One( F2 ) ) ), s );
            orbs := Orbits( Group( List( mats, TransposedMat ), IdentityMat( r, F2 ) ), vecs, OnTuples );
            for o in orbs do
                phi := o[1];          # phi[k] = the k-th column, as a row vector
                # the generators u c(u) of U for the basis lifts, and the kernel D2 and N2
                gens := [];
                for i in [ 1 .. r ] do
                    imgsC := List( [ 1 .. s ], k -> IntFFE( phi[k][i] ) );
                    lift := Product( [ 1 .. s ], k -> cbasis[k]^imgsC[k], One( Q ) );
                    Add( gens, basis[i] * lift );
                od;
                Append( gens, GeneratorsOfGroup( D2 ) );
                Append( gens, GeneratorsOfGroup( N2 ) );
                U := Subgroup( Q, gens );
                if Size( U ) <> Size( U1 ) * Size( N2 ) then Error( "FS39_BorelClassesGoursat: wrong order of a subgroup" ); fi;
                Add( classes, rec( U := U, j := j ) );
            od;
        od;
    od;
    Info( InfoFusionSystems, 1, "FS39_BorelClassesGoursat: ", Length( classes ), " classes of 3'-subgroups of Q (", Runtime() - t, " ms)" );
    return rec( covers := covers, classes := classes );
end;

FS39_WriteBorelsGoursat := function( S, file )
    local data;
    data := FS39_BorelClassesGoursat( S );
    if data = fail then return fail; fi;
    FS_WriteBorelClasses( S, data, Concatenation( file, ".tmp" ), "" );
    Exec( Concatenation( "mv \"", file, ".tmp\" \"", file, "\"" ) );
    return Length( data.classes );
end;
