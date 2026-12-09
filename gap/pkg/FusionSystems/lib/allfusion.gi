#############################################################################
##
##  allfusion.gi           FusionSystems package
##
##  AllFusionSystems( S [, opts ] ) follows the strategy of Parker and
##  Semeraro [arXiv:2003.01600, Section 4]:
##
##   1. find the proto-essential subgroups of S (fast method of Gautam),
##      up to Aut(S)-conjugacy, and the candidates for their automizers up
##      to Aut(P)-conjugacy;
##   2. for each "Borel subgroup" Aut_F(S) = Inn(S) x| K, K a p'-subgroup
##      of Aut(S) up to conjugacy:
##        - expand the proto-essentials to B-classes (B = Aut_F(S) x| S),
##        - determine the automizer candidates compatible with Aut_F(S),
##        - run through the subsets of proto-essentials up to the action of
##          N_{Aut(S)}(Aut_F(S)) and through the assignments of automizers
##          up to the action of the stabilizer of the subset,
##        - test O^p(F) = F and O_p(F) = 1 (if requested) and saturation,
##        - remove isomorphic systems.
##
##  Options (components of opts, all optional):
##    OpTriv      (default true)  only systems with O_p(F) = 1,
##    pPerfect    (default true)  only systems with O^p(F) = F,
##    OutFSOrders (default fail)  restrict |Out_F(S)| to this list,
##    exhaustive  (default false) examine all S-centric subgroups as
##                proto-essential candidates instead of Gautam's candidates,
##    candidates  a function (S, P) supplying automizer candidates,
##    protoCandidates  S-class representatives to start the search for the
##                proto-essential subgroups from (instead of
##                CentralSeriesCentralizers),
##    protoTest   a function (S, P): the test applied by the closure of the
##                proto-essential subgroups (see ProtoEssentialSubgroups).
##

InstallGlobalFunction( FS_AsHom, function( a, P )
    local gens;
    gens := FS_PcgsOf( P );
    return GroupHomomorphismByImagesNC( P, P, gens, List( gens, x -> ImagesRepresentative( a, x ) ) );
end );

InstallGlobalFunction( FS_IsCharacteristicIn, function( X, W )
    local autrec, gensW;
    if Size( W ) = Size( X ) or Size( W ) = 1 then return true; fi;
    if HasFSAutHandle( X ) then
        return ForAll( GeneratorsOfGroup( FSAutHandle( X ).group ), a -> ImagesSet( a, W ) = W );
    fi;
    # without a model of Aut(X): the generators of the automorphism record
    # (glAutos and agAutos generate Aut(X)) applied to the generators of W
    autrec := FS_FrattiniActionData( X ).autrec;
    gensW := GeneratorsOfGroup( W );
    return ForAll( Concatenation( autrec.glAutos, autrec.agAutos ),
                   a -> ForAll( gensW, w -> ImagesRepresentative( a, w ) in W ) );
end );

#############################################################################
##
#F  FS_CharacteristicSubgroups( <S> )
##
##  The characteristic subgroups of the p-group S (cached in S), found as
##  the normal subgroups invariant under generators of Aut(S)
##  (SubgroupsSolvableGroup with the actions option, as in GAP's own
##  CharacteristicSubgroups; the result is filtered since that function
##  may return a few non-invariant subgroups).
##
InstallGlobalFunction( FS_CharacteristicSubgroups, function( S )
    local gens, subs;
    if HasFSCharSubgroups( S ) then return FSCharSubgroups( S ); fi;
    gens := GeneratorsOfGroup( FS_AutHandle( S ).group );
    subs := SubgroupsSolvableGroup( S, rec( normal := true, actions := gens ) );
    subs := Filtered( subs, W -> IsNormal( S, W ) and FS_IsCharacteristicIn( S, W ) );
    SetFSCharSubgroups( S, subs );
    return subs;
end );

#############################################################################
##
#F  FS_CharacteristicSubgroupTest( <protos>, <S> )
##
##  True if some non-trivial subgroup of the intersection of the members of
##  protos is characteristic in S and in every member of protos; then
##  O_p(F) <> 1 for every fusion system on S whose essential subgroups are
##  among (conjugates of) the protos.
##
InstallGlobalFunction( FS_CharacteristicSubgroupTest, function( protos, S )
    local Q, P, W, gens, C, acts, subs;
    Q := S;
    for P in protos do Q := Intersection( Q, P ); od;
    if Size( Q ) = 1 then return false; fi;
    # A characteristic subgroup W of S inside Q lies in C, the largest
    # subgroup of Q invariant under Aut(S) (itself characteristic in S),
    # and the characteristic subgroups of S inside Q are the subgroups of C
    # invariant under Aut(S).  They are found inside C, which is small,
    # instead of among all characteristic subgroups of S
    # (FS_CharacteristicSubgroups, which took minutes for groups of order 7^6).
    gens := GeneratorsOfGroup( FS_AutHandle( S ).group );
    C := FS_LargestInvariantSubgroup( Core( S, Q ), gens );
    if Size( C ) = 1 then return false; fi;
    acts := List( gens, a -> FS_RestrictAut( a, C ) );
    acts := Filtered( acts, a -> not IsOne( a ) );
    if IsCyclic( C ) and IsPrimeInt( Size( C ) ) then
        subs := [ C ];
    else
        subs := SubgroupsSolvableGroup( C, rec( actions := acts ) );
        subs := Filtered( subs, W -> Size( W ) > 1 and ForAll( acts, a -> ImagesSet( a, W ) = W ) );
    fi;
    for W in subs do
        if ForAll( protos, P -> FS_IsCharacteristicIn( P, W ) ) then
            return true;
        fi;
    od;
    return false;
end );

#############################################################################
##
#F  FS_IsConjugateInto( <S>, <X>, <Y> ) . . . . is X S-conjugate to a subgroup of Y?
##
InstallGlobalFunction( FS_IsConjugateInto, function( S, X, Y )
    local s;
    if Size( X ) > Size( Y ) then return false; fi;
    for s in RightTransversal( S, Normalizer( S, X ) ) do
        if IsSubset( Y, ConjugateSubgroup( X, s ) ) then return true; fi;
    od;
    return false;
end );

#############################################################################
##
#F  FS_AutModuloPCore( <S> )
##
##  A record rec( O, q, Q ) for the model M of Aut(S): O = O_p(M), an
##  epimorphism q: M -> Q with kernel O.  For a pc group model this is the
##  natural homomorphism.  For a permutation model it is the composite of
##  the action of Aut(S) on S/Phi(S) (a matrix group Mbar over GF(p) of
##  degree rank(S), computed from the images of the generators of M) with
##  the natural homomorphism of Mbar onto Mbar/O_p(Mbar): the kernel of
##  Aut(S) -> GL(S/Phi(S)) is a normal p-subgroup, so O_p(M) is the
##  preimage of O_p(Mbar) and M/O_p(M) = Mbar/O_p(Mbar).  Cached in the
##  handle of S.
##
#############################################################################
##
#F  FS_PPrimeCovers( <Q>, <p> )
##
##  p'-subgroups Y_1, ..., Y_m of the permutation group Q such that every
##  p'-subgroup of Q is conjugate to a subgroup of some Y_j.
##
##  If R is a non-trivial normal p'-subgroup of Q (the p'-part of the
##  Fitting subgroup is used), the p'-subgroups of Q are the subgroups of
##  the preimages of the p'-subgroups of Q/R, so the preimages of covers of
##  Q/R are covers of Q.  Otherwise Q is replaced by a Hall p'-subgroup if it
##  is soluble, and by representatives of its classes of maximal subgroups
##  if not (a p'-subgroup of a group of order divisible by p is contained in
##  a maximal subgroup), and so on.
##
InstallGlobalFunction( FS_PPrimeCovers, function( Q, p )
    local dom, pr, R, r, nat, small, covers, todo, seen, X, M, Y, pi, inv;
    if Size( Q ) mod p <> 0 then return [ Q ]; fi;
    pr := Difference( PrimeDivisors( Size( Q ) ), [ p ] );
    if Length( pr ) = 0 then return [ TrivialSubgroup( Q ) ]; fi;
    if IsSolvableGroup( Q ) then return [ HallSubgroup( Q, pr ) ]; fi;
    R := TrivialSubgroup( Q );
    for r in pr do R := ClosureGroup( R, PCore( Q, r ) ); od;
    if Size( R ) > 1 then
        nat := NaturalHomomorphismByNormalSubgroup( Q, R );
        return List( FS_PPrimeCovers( Image( nat ), p ), Y -> PreImage( nat, Y ) );
    fi;
    if IsPermGroup( Q ) then
        dom := MovedPoints( Q );
        small := function( A ) return [ Size( A ), SortedList( List( Orbits( A, dom ), Length ) ) ]; end;
    else
        small := function( A ) return [ Size( A ), AbelianInvariants( A ) ]; end;
    fi;
    covers := []; todo := [ Q ]; seen := [];
    while Length( todo ) > 0 do
        X := Remove( todo );
        if Size( X ) mod p <> 0 then
            Y := X;
        elif IsSolvableGroup( X ) then
            pi := Intersection( pr, PrimeDivisors( Size( X ) ) );
            if Length( pi ) = 0 then continue; fi;
            Y := HallSubgroup( X, pi );
        else
            for M in MaximalSubgroupClassReps( X ) do
                inv := small( M );
                if not ForAny( seen, s -> s[1] = inv and RepresentativeAction( Q, s[2], M ) <> fail ) then
                    Add( seen, [ inv, M ] ); Add( todo, M );
                fi;
            od;
            continue;
        fi;
        if Size( Y ) = 1 then continue; fi;
        inv := small( Y );
        if not ForAny( covers, s -> s[1] = inv and RepresentativeAction( Q, s[2], Y ) <> fail ) then Add( covers, [ inv, Y ] ); fi;
    od;
    return List( covers, s -> s[2] );
end );

#############################################################################
##
#F  FS_PPrimeSubgroupClasses( <Q>, <p>[, <orders>[, <filter>]] )
##
##  The conjugacy classes of p'-subgroups of the permutation group Q
##  (optionally only those whose order is in the list orders and for which
##  the function filter, which must be invariant under conjugation in Q,
##  returns true), found from above: the classes of subgroups of the covers Y_j of FS_PPrimeCovers,
##  fused under Q.  Returns rec( covers, classes ) where classes is a list
##  of records rec( U, j ): a representative U of the class, contained in
##  covers[j] (j = 0 for the trivial subgroup).  A representative inside a
##  known cover is lifted to Aut(S) without a search, and no subgroup whose
##  order is divisible by p is ever enumerated.
##
InstallGlobalFunction( FS_PPrimeSubgroupClasses, function( arg )
    local Q, p, orders, filter, dom, covers, classes, byinv, j, k, iso, reps, U, Y, inv, key, list, found, r, invof, redundant, sizes;
    Q := arg[1]; p := arg[2];
    orders := fail; filter := fail;
    if Length( arg ) > 2 then orders := arg[3]; fi;
    if Length( arg ) > 3 then filter := arg[4]; fi;
    dom := MovedPoints( Q );
    covers := ShallowCopy( FS_PPrimeCovers( Q, p ) );
    SortBy( covers, Y -> -Size( Y ) );
    classes := [];
    if orders = fail or 1 in orders then Add( classes, rec( U := TrivialSubgroup( Q ), j := 0 ) ); fi;
    byinv := NewDictionary( "", true );
    invof := function( U )
        local G;
        # an invariant of the Q-class: the orbits and the cycle structures
        # of the elements (computed in a copy of U)
        G := GroupByGenerators( GeneratorsOfGroup( U ), One( U ) );
        return [ Size( U ), SortedList( List( Orbits( G, dom ), Length ) ),
                 Collected( List( ConjugacyClasses( G ), c -> [ CycleStructurePerm( Representative( c ) ), Size( c ) ] ) ) ];
    end;
    redundant := [];
    for j in [ 1 .. Length( covers ) ] do
        if IsBound( redundant[j] ) then continue; fi;
        Y := covers[j];
        if IsSolvableGroup( Y ) then
            iso := IsomorphismPcGroup( Y );
            reps := List( ConjugacyClassesSubgroups( Image( iso ) ), c -> PreImage( iso, Representative( c ) ) );
        else
            reps := List( ConjugacyClassesSubgroups( Y ), Representative );
        fi;
        sizes := Set( List( Filtered( [ j + 1 .. Length( covers ) ], k -> not IsBound( redundant[k] ) ), k -> Size( covers[k] ) ) );
        for U in reps do
            if Size( U ) = 1 then continue; fi;
            # a later cover which is conjugate to a subgroup of this one gives nothing new
            if Size( U ) in sizes and Size( U ) < Size( Y ) then
                for k in [ j + 1 .. Length( covers ) ] do
                    if not IsBound( redundant[k] ) and Size( covers[k] ) = Size( U ) and RepresentativeAction( Q, covers[k], U ) <> fail then
                        redundant[k] := true;
                    fi;
                od;
            fi;
            if orders <> fail and not Size( U ) in orders then continue; fi;
            if filter <> fail and not filter( U ) then continue; fi;
            inv := invof( U );
            key := String( inv );
            list := LookupDictionary( byinv, key );
            if list = fail then list := []; AddDictionary( byinv, key, list ); fi;
            found := false;
            for r in list do
                if RepresentativeAction( Q, classes[r].U, U ) <> fail then found := true; break; fi;
            od;
            if not found then
                # (few generators: the generators of the lift to Aut(S) are
                # permutations of large degree)
                U := SubgroupNC( Q, SmallGeneratingSet( U ) );
                SetSize( U, inv[1] );
                Add( classes, rec( U := U, j := j ) );
                Add( list, Length( classes ) );
            fi;
        od;
    od;
    return rec( covers := covers, classes := classes );
end );

#############################################################################
##
#F  FS_PPrimeSubgroupClassesByLattice( <Q>, <p>[, <orders>[, <filter>]] )
##
##  The same classes, in the same form, from the lattice of all subgroups
##  of Q (which GAP computes through the soluble radical): the classes of
##  p'-subgroups are selected, and a representative U is replaced by a
##  conjugate inside a cover Y_j, so that it can be lifted like the
##  representatives of FS_PPrimeSubgroupClasses.  U is conjugate to a
##  subgroup of Y_j iff it fixes a point in the action of Q on the right
##  cosets of Y_j, and if it fixes the coset Y_j x then U^(x^-1) <= Y_j.
##  This is the faster way when Q has few classes of subgroups of order
##  divisible by p but the covers have many classes of subgroups which fuse
##  in Q (Q = C3 x C6 x C6 x (SL(2,7) : C2), of order 72 576 with 14 436
##  classes of 7'-subgroups: 6 minutes, against hours for the fusion of the
##  classes of the Hall 7'-subgroups).
##
InstallGlobalFunction( FS_PPrimeSubgroupClassesByLattice, function( arg )
    local Q, p, orders, filter, covers, acts, classes, c, U, V, j, gens, fp, x, found;
    Q := arg[1]; p := arg[2];
    orders := fail; filter := fail;
    if Length( arg ) > 2 then orders := arg[3]; fi;
    if Length( arg ) > 3 then filter := arg[4]; fi;
    covers := ShallowCopy( FS_PPrimeCovers( Q, p ) );
    SortBy( covers, Y -> -Size( Y ) );
    acts := List( covers, Y -> FactorCosetAction( Q, Y ) );
    classes := [];
    for c in ConjugacyClassesSubgroups( Q ) do
        U := Representative( c );
        if Size( U ) mod p = 0 then continue; fi;
        if orders <> fail and not Size( U ) in orders then continue; fi;
        if Size( U ) = 1 then Add( classes, rec( U := TrivialSubgroup( Q ), j := 0 ) ); continue; fi;
        if filter <> fail and not filter( U ) then continue; fi;
        found := false;
        for j in [ 1 .. Length( covers ) ] do
            if Size( covers[j] ) mod Size( U ) <> 0 then continue; fi;
            gens := List( GeneratorsOfGroup( U ), g -> ImagesRepresentative( acts[j], g ) );
            fp := Difference( [ 1 .. Index( Q, covers[j] ) ], MovedPoints( gens ) );
            if Length( fp ) = 0 then continue; fi;
            # the point 1 is the coset of the identity; x maps it to the fixed coset
            x := PreImagesRepresentative( acts[j], RepresentativeAction( Image( acts[j] ), 1, fp[1] ) );
            V := SubgroupNC( Q, SmallGeneratingSet( ConjugateSubgroup( U, x^-1 ) ) );
            if not IsSubset( covers[j], V ) then Error( "FS_PPrimeSubgroupClassesByLattice: conjugate not in the cover" ); fi;
            SetSize( V, Size( U ) );
            Add( classes, rec( U := V, j := j ) );
            found := true;
            break;
        od;
        if not found then Error( "FS_PPrimeSubgroupClassesByLattice: a p'-subgroup which is not conjugate into a cover" ); fi;
    od;
    return rec( covers := covers, classes := classes );
end );

#############################################################################
##
#F  FS_WriteBorelClasses( <S>, <data>, <file>, <tag> )
#F  FS_ReadBorelClasses( <S>, <file>, <tag> )
##
##  The classes of p'-subgroups of Q = Aut(S)/O_p(Aut(S)) found by
##  FS_PPrimeSubgroupClasses (data = rec( covers, classes )) in a form which
##  does not depend on the permutation representation of Q chosen in this
##  GAP session: every cover Y_j is lifted to a p'-subgroup L_j of the image
##  of Aut(S) in GL(S/Phi(S)), and Y_j and the class representatives inside
##  it are stored by the matrices (with respect to the pcgs of S modulo
##  Phi(S)) of generators of L_j and of the subgroups of L_j.  The matrices
##  of a class are also kept in its record (component fmats): they identify
##  the class in every session which reads the file.  A run which finds the
##  file reads the classes instead of enumerating them, so that several
##  processes can share one list (and its numbering) and an interrupted run
##  can be resumed although the enumeration is not reproducible.  tag is a
##  string describing the options of the enumeration; a file with another
##  tag is refused.
##
InstallGlobalFunction( FS_WriteBorelClasses, function( S, data, file, tag )
    local md, psi, covermats, coversizes, j, Y, L, gensL, classes, c, m, intmat, out;
    md := FS_AutModuloPCore( S );
    if not IsBound( md.matrixOfFrattiniAction ) then Error( "FS_WriteBorelClasses: only for a permutation model of Aut(S)" ); fi;
    intmat := m -> List( m, IntVecFFE );
    psi := []; covermats := []; coversizes := [];
    for j in [ 1 .. Length( data.covers ) ] do
        Y := data.covers[j];
        L := md.liftToFrattiniAction( Y );
        gensL := GeneratorsOfGroup( L );
        psi[j] := GroupHomomorphismByImagesNC( Y, L, List( gensL, md.frattiniActionToQ ), gensL );
        covermats[j] := List( gensL, x -> intmat( md.matrixOfFrattiniAction( x ) ) );
        coversizes[j] := Size( Y );
    od;
    classes := [];
    for c in data.classes do
        if c.j = 0 then
            c.fmats := [];
        else
            c.fmats := List( GeneratorsOfGroup( c.U ), x -> intmat( md.matrixOfFrattiniAction( ImagesRepresentative( psi[ c.j ], x ) ) ) );
        fi;
        Add( classes, [ c.j, Size( c.U ), c.fmats ] );
    od;
    out := OutputTextFile( file, false ); SetPrintFormattingStatus( out, false );
    AppendTo( out, "FS_BOREL_CLASSES := rec( order := ", Size( S ), ", tag := \"", tag, "\",\n coversizes := ", coversizes, ",\n covers := ", covermats, ",\n classes := [\n" );
    for c in classes do AppendTo( out, c, ",\n" ); od;
    AppendTo( out, "] );\n" );
    CloseStream( out );
end );

InstallGlobalFunction( FS_ReadBorelClasses, function( S, file, tag )
    local md, d, F, toQ, covers, classes, c, U, j;
    md := FS_AutModuloPCore( S );
    if not IsBound( md.frattiniMatrixToQ ) then Error( "FS_ReadBorelClasses: only for a permutation model of Aut(S)" ); fi;
    Read( file );
    d := ValueGlobal( "FS_BOREL_CLASSES" );
    if d.order <> Size( S ) or d.tag <> tag then
        Error( "FS_ReadBorelClasses: the file ", file, " belongs to another group or to other options (tag \"", d.tag, "\")" );
    fi;
    F := GF( PrimePGroup( S ) );
    toQ := m -> md.frattiniMatrixToQ( ImmutableMatrix( F, m * One( F ) ) );
    covers := List( d.covers, mats -> SubgroupNC( md.Q, List( mats, toQ ) ) );
    for j in [ 1 .. Length( covers ) ] do
        if Size( covers[j] ) <> d.coversizes[j] then Error( "FS_ReadBorelClasses: a cover of the wrong order" ); fi;
    od;
    classes := [];
    for c in d.classes do
        if c[1] = 0 then
            Add( classes, rec( U := TrivialSubgroup( md.Q ), j := 0, fmats := [] ) );
        else
            U := SubgroupNC( md.Q, List( c[3], toQ ) );
            SetSize( U, c[2] );
            Add( classes, rec( U := U, j := c[1], fmats := c[3] ) );
        fi;
    od;
    return rec( covers := covers, classes := classes );
end );

InstallGlobalFunction( FS_SmallerOrbitAction, function( Q )
    local orbs, dom, o, hom;
    if not IsPermGroup( Q ) or NrMovedPoints( Q ) <= 200 then return IdentityMapping( Q ); fi;
    orbs := ShallowCopy( Orbits( Q, MovedPoints( Q ) ) );
    if Length( orbs ) = 1 then return IdentityMapping( Q ); fi;
    SortBy( orbs, Length );
    dom := [];
    for o in orbs do
        Append( dom, o );
        if 2 * Length( dom ) > NrMovedPoints( Q ) then break; fi;
        hom := ActionHomomorphism( Q, dom, OnPoints, "surjective" );
        if Size( Image( hom ) ) = Size( Q ) then return hom; fi;
    od;
    return IdentityMapping( Q );
end );

InstallGlobalFunction( FS_AutModuloPCore, function( S )
    local h, M, p, d, gens, mats, Mm, iso, Mp, Op, q2, q3, Q, q, r;
    h := FS_AutHandle( S );
    if IsBound( h.modpcore ) then return h.modpcore; fi;
    M := h.model; p := h.p;
    if h.ispc or Size( M ) = 1 then
        r := rec( O := PCore( M, p ) );
        r.q := NaturalHomomorphismByNormalSubgroup( M, r.O );
        r.Q := Image( r.q );
    else
        d := FS_FrattiniActionData( S );
        gens := GeneratorsOfGroup( M );
        mats := List( gens, x -> d.matrixOf( g -> ImagesRepresentative( h.from( x ), g ) ) );
        Mm := Group( mats, d.one );
        iso := IsomorphismPermGroup( Mm );
        Mp := Image( iso );
        Op := PCore( Mp, p );
        q2 := NaturalHomomorphismByNormalSubgroup( Mp, Op );
        Q := Image( q2 );
        # a faithful action of Q on few of its orbits, if there is one: the
        # classes of p'-subgroups of Q are computed in this representation
        # (for S = 7^{1+2}_+ x 7^{1+2}_+ the group Q = GL_2(7) wr C_2 acts
        # faithfully on 96 of the 2400 non-zero vectors of S/Phi(S))
        q3 := FS_SmallerOrbitAction( Q );
        Q := Image( q3 );
        q := GroupHomomorphismByImagesNC( M, Q, gens, List( mats, m -> ImagesRepresentative( q3, ImagesRepresentative( q2, ImagesRepresentative( iso, m ) ) ) ) );
        r := rec( O := KernelOfMultiplicativeGeneralMapping( q ), q := q, Q := Q );
        # for a p'-subgroup Kbar of Q: a p'-subgroup L of the permutation
        # group Mp (the image of Aut(S) in GL(S/Phi(S))) which maps
        # isomorphically onto Kbar (unique up to conjugacy in Mp), and the
        # matrix on S/Phi(S) (with respect to FS_FrattiniActionData( S ).pcgsQ)
        # of an element of Mp
        r.liftToFrattiniAction := function( Kbar )
            local Khat, pr;
            Khat := PreImage( q2, PreImage( q3, Kbar ) );
            if Size( Op ) = 1 then return Khat; fi;
            pr := Difference( PrimeDivisors( Size( Khat ) ), [ p ] );
            if Length( pr ) = 0 then return TrivialSubgroup( Mp ); fi;
            if IsSolvableGroup( Khat ) then return HallSubgroup( Khat, pr ); fi;
            return ComplementClassesRepresentatives( Khat, Op )[1];
        end;
        r.matrixOfFrattiniAction := x -> PreImagesRepresentative( iso, x );
        # the image in Q of an element of Mp and of a matrix of the image of
        # Aut(S) in GL(S/Phi(S))
        r.frattiniActionToQ := x -> ImagesRepresentative( q3, ImagesRepresentative( q2, x ) );
        r.frattiniMatrixToQ := m -> ImagesRepresentative( q3, ImagesRepresentative( q2, ImagesRepresentative( iso, m ) ) );
        if Size( r.O ) * Size( Q ) <> Size( M ) or not IsPrimePowerInt( Size( r.O ) * p ) then
            Error( "FS_AutModuloPCore: the kernel of the action on the Frattini quotient is not as expected" );
        fi;
    fi;
    h.modpcore := r;
    return r;
end );

#############################################################################
##
#F  BorelSubgroups( <S>[, <orders>] )
##
##  The p'-subgroups K of Aut(S) up to conjugacy (optionally only those
##  with |K| in orders), as records rec( model, gens ) where model is the
##  subgroup of the model of Aut(S) and gens its generators as
##  automorphisms.  Inn(S) x| K runs through the possibilities for Aut_F(S).
##
InstallGlobalFunction( BorelSubgroups, function( arg )
    local S, orders, p, h, M, pr, cls, keep, bars, K, O, q, Q, lat, Kbar, Khat, n, res, syl, r, X, y, gens,
          sizes, invs, cover, i, j, L, psi, U, invU, inv, data, lifts, lazy, classfun, fms;
    S := arg[1];
    orders := fail;
    if Length( arg ) > 1 then orders := arg[2]; fi;
    p := PrimePGroup( S );
    h := FS_AutHandle( S );
    M := h.model;
    pr := Difference( PrimeDivisors( Size( M ) ), [ p ] );
    keep := []; bars := []; lazy := []; fms := [];
    if Length( pr ) = 0 then
        keep := [ TrivialSubgroup( M ) ];
    else
        # K -> K O_p(M) / O_p(M) is a bijection between the classes of
        # p'-subgroups of M and of M / O_p(M) (Schur-Zassenhaus: two
        # p'-subgroups K, L with K O = L O are complements of O in K O, hence
        # conjugate), so the classes are found in the small quotient (the
        # pairwise conjugacy tests in M itself took hours for |M| = 3^17 2^8)
        # (for a permutation model of Aut(S) the quotient by O_p is formed
        # through the action on the Frattini quotient of S,
        # FS_AutModuloPCore: the natural homomorphism of a permutation group
        # of degree 19 208 by a normal subgroup of order 7^10 did not finish)
        O := FS_AutModuloPCore( S ).O;
        q := FS_AutModuloPCore( S ).q;
        Q := FS_AutModuloPCore( S ).Q;
        if IsPermGroup( Q ) and ( FS_Options.borelMethod in [ "cover", "latticecover" ] or
                                  ( FS_Options.borelMethod = "auto" and Size( Q ) > FS_Options.borelCoverBound ) ) then
            # the classes of p'-subgroups from covering p'-subgroups; a
            # class representative inside the cover Y_j is lifted by the
            # inverse psi_j of q restricted to a complement of O in the
            # preimage of Y_j
            # (borelMethod "latticecover": the classes from the lattice of
            # all subgroups of Q, conjugated into the covers)
            if FS_Options.borelMethod = "latticecover" then
                classfun := FS_PPrimeSubgroupClassesByLattice;
            else
                classfun := FS_PPrimeSubgroupClasses;
            fi;
            if FS_Options.borelListFile <> fail and IsExistingFile( FS_Options.borelListFile ) then
                # the classes found by an earlier run or by another process
                data := FS_ReadBorelClasses( S, FS_Options.borelListFile, FS_Options.borelListTag );
                Info( InfoFusionSystems, 1, Length( data.classes ), " classes of p'-subgroups read from ", FS_Options.borelListFile );
            else
                if FS_Options.borelFilter = fail then
                    data := classfun( Q, p, orders );
                else
                    data := classfun( Q, p, orders, U -> Size( U ) = 1 or FS_Options.borelFilter( S, U ) );
                fi;
                if FS_Options.borelListFile <> fail then
                    FS_WriteBorelClasses( S, data, Concatenation( FS_Options.borelListFile, ".tmp" ), FS_Options.borelListTag );
                    Exec( Concatenation( "mv \"", FS_Options.borelListFile, ".tmp\" \"", FS_Options.borelListFile, "\"" ) );
                fi;
            fi;
            lifts := [];
            for i in [ 1 .. Length( data.classes ) ] do
                Kbar := data.classes[i].U; j := data.classes[i].j;
                if orders <> fail and not Size( Kbar ) in orders then continue; fi;
                if IsBound( data.classes[i].fmats ) then fms[ Length( keep ) + 1 ] := data.classes[i].fmats; fi;
                if Size( Kbar ) = 1 then
                    K := TrivialSubgroup( M );
                elif Size( O ) = 1 then
                    K := SubgroupNC( M, List( GeneratorsOfGroup( Kbar ), x -> PreImagesRepresentative( q, x ) ) );
                else
                    if not IsBound( lifts[j] ) then
                        Khat := PreImage( q, data.covers[j] );
                        if IsSolvableGroup( Khat ) then
                            L := HallSubgroup( Khat, pr );
                        else
                            L := ComplementClassesRepresentatives( Khat, O )[1];
                        fi;
                        lifts[j] := GroupHomomorphismByImagesNC( data.covers[j], M,
                                        List( GeneratorsOfGroup( L ), x -> ImagesRepresentative( q, x ) ), GeneratorsOfGroup( L ) );
                        Unbind( Khat );
                    fi;
                    if FS_Options.lazyBorels then
                        # the subgroup of the model is formed when the Borel
                        # subgroup is used (FS_RealizeBorel): the generators
                        # are permutations of large degree, and there may be
                        # thousands of classes
                        Add( keep, fail ); Add( bars, Kbar ); lazy[ Length( keep ) ] := lifts[j];
                        continue;
                    fi;
                    K := SubgroupNC( M, List( GeneratorsOfGroup( Kbar ), x -> ImagesRepresentative( lifts[j], x ) ) );
                fi;
                SetSize( K, Size( Kbar ) );
                Add( keep, K ); Add( bars, Kbar );
            od;
            cls := [];
        elif IsSolvableGroup( Q ) or Size( Q ) <= FS_Options.fullLatticeBound then
            # (the whole lattice: for an insoluble group GAP computes it
            # through the radical, which is much faster than the cyclic
            # extension method with a filter: 34 774 classes of subgroups of
            # GL_2(7) wr C_2, 10 514 of them 7'-subgroups, in 5 minutes)
            cls := List( ConjugacyClassesSubgroups( Q ), Representative );
        else
            lat := LatticeByCyclicExtension( Q, function( H ) return Size( H ) mod p <> 0; end );
            cls := List( ConjugacyClassesSubgroups( lat ), Representative );
        fi;
        cls := Filtered( cls, H -> Size( H ) mod p <> 0 );
        # a Kbar of prime power order r^a lies in a conjugate of a fixed Sylow
        # r-subgroup Pbar of Q, Kbar^y <= Pbar; a Sylow r-subgroup L of the
        # preimage of Pbar is a complement of O (|O| is a power of p), q is
        # injective on L, and K = (q|_L)^-1( Kbar^y )^(z^-1) for a preimage z
        # of y in M.  This avoids the Hall subgroup of the preimage of each
        # class (about 3 seconds each for the 12 411 classes of
        # SmallGroup(6561,1395539), most of them 2-groups)
        syl := rec( primes := [], data := [] );
        # A Kbar of composite order is lifted in the same way inside a
        # complement L of O in the preimage of a larger p'-subgroup Xbar
        # containing a conjugate Kbar^y: with psi the inverse of the
        # isomorphism q|_L: L -> Xbar and q(z) = y, the group
        # ((Kbar^y) psi)^(z^-1) is a complement to O in the preimage of Kbar.
        # The classes are treated in decreasing order; a class which is not
        # covered yet is lifted by a Hall subgroup of its preimage (about 3
        # seconds each in a permutation model of degree 19 208, for 2 266
        # classes of composite order of SmallGroup(7^6,66)), and this lift
        # then covers the classes of its subgroups.
        SortBy( cls, H -> -Size( H ) );
        sizes := List( cls, Size );
        invs := []; cover := [];
        # an invariant of the Q-class of a subgroup: for a permutation group
        # Q the cycle structures of the elements (the orders and sizes of the
        # classes alone do not separate the many classes of abelian subgroups
        # of a torus normalizer, and each failing conjugacy test is expensive)
        if IsPermGroup( Q ) then
            inv := U -> Collected( List( ConjugacyClasses( GroupByGenerators( GeneratorsOfGroup( U ), One( U ) ) ),
                                         c -> [ CycleStructurePerm( Representative( c ) ), Size( c ) ] ) );
        else
            inv := FS_ConjugacyInvariant;
        fi;
        for i in [ 1 .. Length( cls ) ] do
            Kbar := cls[i];
            if orders <> fail and not Size( Kbar ) in orders then continue; fi;
            if FS_Options.borelFilter <> fail and Size( Kbar ) > 1 and not FS_Options.borelFilter( S, Kbar ) then continue; fi;
            if Size( O ) > 1 and Size( Kbar ) = 1 then
                K := TrivialSubgroup( M );
            elif Size( O ) > 1 and IsPrimePowerInt( Size( Kbar ) ) then
                r := PrimeDivisors( Size( Kbar ) )[1];
                n := Position( syl.primes, r );
                if n = fail then
                    X := SylowSubgroup( Q, r );
                    K := SylowSubgroup( PreImage( q, X ), r );
                    Add( syl.primes, r );
                    Add( syl.data, rec( P := X, psi := GroupHomomorphismByImagesNC( X, M,
                        List( GeneratorsOfGroup( K ), x -> ImagesRepresentative( q, x ) ), GeneratorsOfGroup( K ) ) ) );
                    n := Length( syl.primes );
                fi;
                # a Sylow r-subgroup X of Q containing Kbar (normalizer chain)
                X := Kbar;
                while Size( X ) < Size( syl.data[n].P ) do
                    X := SylowSubgroup( Normalizer( Q, X ), r );
                od;
                y := RepresentativeAction( Q, X, syl.data[n].P );
                gens := List( GeneratorsOfGroup( Kbar ), x -> ImagesRepresentative( syl.data[n].psi, x^y ) );
                y := PreImagesRepresentative( q, y )^-1;
                K := SubgroupNC( M, List( gens, g -> g^y ) );
                SetSize( K, Size( Kbar ) );
            elif Size( O ) = 1 then
                K := PreImage( q, Kbar );
            else
                if not IsBound( cover[i] ) then
                    Khat := PreImage( q, Kbar );
                    if IsSolvableGroup( Khat ) then
                        L := HallSubgroup( Khat, pr );
                    else
                        L := ComplementClassesRepresentatives( Khat, O )[1];
                    fi;
                    psi := GroupHomomorphismByImagesNC( Kbar, M,
                               List( GeneratorsOfGroup( L ), x -> ImagesRepresentative( q, x ) ), GeneratorsOfGroup( L ) );
                    cover[i] := rec( psi := psi, y := One( Q ) );
                    # the classes of composite order of the subgroups of Kbar
                    for U in List( ConjugacyClassesSubgroups( Kbar ), Representative ) do
                        if Size( U ) = Size( Kbar ) or Size( U ) = 1 or IsPrimePowerInt( Size( U ) ) then continue; fi;
                        if orders <> fail and not Size( U ) in orders then continue; fi;
                        invU := fail;
                        for j in [ i + 1 .. Length( cls ) ] do
                            if sizes[j] <> Size( U ) or IsBound( cover[j] ) then continue; fi;
                            if invU = fail then invU := inv( U ); fi;
                            if not IsBound( invs[j] ) then invs[j] := inv( cls[j] ); fi;
                            if invs[j] <> invU then continue; fi;
                            y := RepresentativeAction( Q, cls[j], U );
                            if y <> fail then cover[j] := rec( psi := psi, y := y ); break; fi;
                        od;
                    od;
                fi;
                gens := List( GeneratorsOfGroup( Kbar ), x -> ImagesRepresentative( cover[i].psi, x^cover[i].y ) );
                if not IsOne( cover[i].y ) then
                    y := PreImagesRepresentative( q, cover[i].y )^-1;
                    gens := List( gens, g -> g^y );
                fi;
                K := SubgroupNC( M, gens );
                SetSize( K, Size( Kbar ) );
            fi;
            # a new subgroup of M with the same generators: K has the preimage
            # Khat as its parent, and kept for every class the preimages (with
            # their stabilizer chains) filled the memory, beyond 10 GB for the
            # 12 411 classes of SmallGroup(6561,1395539)
            if Size( O ) > 1 then
                n := Size( K );
                K := SubgroupNC( M, GeneratorsOfGroup( K ) );
                SetSize( K, n );
            fi;
            Add( keep, K ); Add( bars, Kbar );
        od;
    fi;
    # (bar: a subgroup of M / O_p(M) isomorphic to K, in the class of the
    # image of K; its invariants are cheaper than those of K in the model)
    res := [];
    for i in [ 1 .. Length( keep ) ] do
        if keep[i] = fail then
            res[i] := rec( size := Size( bars[i] ), lift := lazy[i], S := S );
        else
            res[i] := rec( model := keep[i], size := Size( keep[i] ), gens := List( GeneratorsOfGroup( keep[i] ), x -> FS_AsHom( h.from( x ), S ) ) );
        fi;
        if IsBound( bars[i] ) then res[i].bar := bars[i]; fi;
        # (the matrices on S/Phi(S) which identify the class in a list
        # shared by several sessions, see FS_WriteBorelClasses)
        if IsBound( fms[i] ) then res[i].fmats := fms[i]; fi;
    od;
    StableSortBy( res, r -> r.size );
    return res;
end );

#############################################################################
##
#F  FS_RealizeBorel( <borel> )
##
##  Completes a record of BorelSubgroups made with FS_Options.lazyBorels:
##  the subgroup model of the model of Aut(S) and its generators gens as
##  automorphisms, from the representative bar in Aut(S)/O_p(Aut(S)) and the
##  lift (the inverse of the restriction of Aut(S) -> Aut(S)/O_p(Aut(S)) to
##  a complement of O_p(Aut(S)) in the preimage of a p'-subgroup containing
##  bar).
##
InstallGlobalFunction( FS_RealizeBorel, function( borel )
    local h, K;
    if IsBound( borel.model ) then return borel; fi;
    h := FS_AutHandle( borel.S );
    K := SubgroupNC( h.model, List( GeneratorsOfGroup( borel.bar ), x -> ImagesRepresentative( borel.lift, x ) ) );
    SetSize( K, borel.size );
    borel.model := K;
    borel.gens := List( GeneratorsOfGroup( K ), x -> FS_AsHom( h.from( x ), borel.S ) );
    Unbind( borel.lift );
    return borel;
end );

#############################################################################
##
#F  FS_SubsystemRestrictions( <S>, <borel>, <P>, <N>, <Qs>, <cands> )
##
##  Restriction groups for the extension axiom at P (N = N_S(P)) when a
##  proto-essential subgroup larger than N contains a B-conjugate of N.
##  By Alperin's theorem every F-automorphism of N is a composite of
##  restrictions of automorphisms of S and of essential subgroups of order
##  at least |N|; so Aut_F(N) is the automizer of N in the system generated
##  by Aut_F(S) (borel) and the automizers of the essential subgroups among
##  Qs (the live proto-essentials of order >= |N|, with their Borel
##  compatible candidates cands).  For each choice (each member of Qs absent
##  or with one of its candidates) the restriction to P of the stabilizer of
##  P in that automizer is returned, as subgroups of the model of Aut(P).
##  Returns fail if there are more than FS_Options.subsystemBound choices or
##  a restriction group is all of N_{Aut(P)}(T) (no restriction).
##
InstallGlobalFunction( FS_SubsystemRestrictions, function( S, borel, P, N, Qs, cands )
    local hP, hN, choices, restr, c, ess, auts, k, Fc, G, St, Res, W, T, F0, autgens;
    choices := Product( List( cands, l -> Length( l ) + 1 ) );
    if choices > FS_Options.subsystemBound then
        Info( InfoFusionSystems, 2, "FS_SubsystemRestrictions: ", choices, " choices of overgroup automizers, bound not used" );
        return fail;
    fi;
    hP := FS_AutHandle( P ); hN := FS_AutHandle( N );
    F0 := FusionSystem( S, borel.gens, [], [] );
    T := FS_AutSubgroup( hP, FS_AutSGenerators( F0, P ) );
    if IsBound( hP.closureNT ) and hP.closureNT.T = T then
        W := hP.closureNT.W;
    else
        W := Normalizer( hP.model, T );
        hP.closureNT := rec( T := T, W := W );
    fi;
    restr := [];
    for c in Cartesian( List( cands, l -> [ 0 .. Length( l ) ] ) ) do
        ess := []; auts := [];
        for k in [ 1 .. Length( Qs ) ] do
            if c[k] = 0 then continue; fi;
            Add( ess, Qs[k] );
            Add( auts, List( GeneratorsOfGroup( cands[k][ c[k] ] ), x -> FS_AsHom( FS_AutHandle( Qs[k] ).from( x ), Qs[k] ) ) );
        od;
        Fc := FusionSystem( S, borel.gens, ess, auts );
        autgens := Concatenation( FS_AutSGenerators( Fc, N ), FS_AutFGenerators( Fc, N ) );
        G := SubgroupNC( hN.model, Concatenation( [ One( hN.model ) ], List( autgens, a -> hN.to( FS_AsHom( a, N ) ) ) ) );
        St := Stabilizer( G, P, function( X, a ) return ImagesSet( hN.from( a ), X ); end );
        Res := SubgroupNC( hP.model, Concatenation( [ One( hP.model ) ], List( GeneratorsOfGroup( St ), a -> hP.to( FS_RestrictAut( hN.from( a ), P ) ) ) ) );
        if Size( Res ) = Size( W ) then
            Info( InfoFusionSystems, 2, "FS_SubsystemRestrictions: a restriction group is N_{Aut(P)}(T), bound not used" );
            return fail;
        fi;
        if not ForAny( restr, X -> Size( X ) = Size( Res ) and X = Res ) then Add( restr, Res ); fi;
    od;
    Info( InfoFusionSystems, 2, "FS_SubsystemRestrictions: ", choices, " choices, ", Length( restr ), " restriction groups, orders ", Collected( List( restr, Size ) ),
          ", |N_{Aut(P)}(T)| = ", Size( W ) );
    return restr;
end );

#############################################################################
##
#F  FS_TransportedCandidates( <proto>, <classcands>, <i> )
##
##  The automizer candidates of the Aut(S)-class representative
##  proto.autreps[ proto.label[i] ] transported to the S-class
##  representative proto.sreps[i].  They depend only on i, not on the Borel
##  subgroup, and are kept in proto (for these classcands), so that the data
##  cached in them (FSClosureData: N_{N(T)}(K), which can take a minute) is
##  computed once and not again for every Borel subgroup.
##
InstallGlobalFunction( FS_TransportedCandidates, function( proto, classcands, i )
    local l, A0, P, a, s, theta, cc, hP, hQ, res;
    if not IsBound( proto.transported ) or not IsIdenticalObj( proto.transported.classcands, classcands ) then
        proto.transported := rec( classcands := classcands, cands := [] );
    fi;
    if IsBound( proto.transported.cands[i] ) then return proto.transported.cands[i]; fi;
    l := proto.label[i]; A0 := proto.autreps[l]; P := proto.sreps[i]; cc := classcands[l];
    # theta: autrep -> P, x -> alpha(x)^s
    a := proto.path[i][1]; s := proto.path[i][2];
    theta := GroupHomomorphismByImagesNC( A0, P, FS_PcgsOf( A0 ), List( FS_PcgsOf( A0 ), x -> ImagesRepresentative( a, x )^s ) );
    if IsIdenticalObj( P, A0 ) and IsOne( theta ) then
        res := cc;
    else
        hP := FS_AutHandle( A0 );
        hQ := FS_AutHandle( P );
        if IsRecord( cc ) and IsBound( cc.kind ) and cc.kind = "closures" then
            res := rec( kind := "closures",
                        closures := List( cc.closures, A -> FS_TransportCandidate( A, hP, hQ, theta ) ),
                        extra := List( cc.extra, A -> FS_TransportCandidate( A, hP, hQ, theta ) ) );
        elif IsRecord( cc ) then
            res := FS_TransportFrameData( cc, theta );
            res.extra := List( cc.extra, A -> FS_TransportCandidate( A, hP, hQ, theta ) );
        else
            res := List( cc, A -> FS_TransportCandidate( A, hP, hQ, theta ) );
        fi;
    fi;
    proto.transported.cands[i] := res;
    return res;
end );

#############################################################################
##
#F  FS_BorelCompatibleCandidatesAtRep( <F0>, <borel>, <proto>, <classcands>, <i>, <maxenough> )
##
##  FS_BorelCompatibleCandidates for the S-class representative
##  P = proto.sreps[i] and its transported candidates, computed at the
##  Aut(S)-class representative A0 = proto.autreps[ proto.label[i] ]
##  instead: with beta in Aut(S) mapping A0 to P (proto.path[i]), the
##  candidates for P compatible with B are the beta-transports of the
##  candidates for A0 compatible with beta B beta^-1 (all the conditions are
##  Aut(S)-invariant).  So the data cached with the candidates of A0
##  (FSClosureData, the W-classes of FS_SylowNormalizerClass) serve all the
##  S-classes of the Aut(S)-class: kept for each S-class, they filled the
##  memory for SmallGroup(6561,1395495), with 8 S-classes of a 3^7 and
##  1.5 GB of closure data each.  No restriction bound (the caller uses
##  FS_BorelCompatibleCandidates with the transported candidates then).
##
InstallGlobalFunction( FS_BorelCompatibleCandidatesAtRep, function( F0, borel, proto, classcands, i, maxenough )
    local S, l, A0, P, a, s, pcS, beta, betainv, F1, res, theta;
    S := F0!.S;
    l := proto.label[i]; A0 := proto.autreps[l]; P := proto.sreps[i];
    a := proto.path[i][1]; s := proto.path[i][2];
    pcS := FS_PcgsOf( S );
    beta := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, x -> ImagesRepresentative( a, x )^s ) );
    if IsIdenticalObj( P, A0 ) and IsOne( beta ) then
        return FS_BorelCompatibleCandidates( F0, P, classcands[l], maxenough );
    fi;
    betainv := GroupHomomorphismByImagesNC( S, S, pcS, List( pcS, y -> PreImagesRepresentative( beta, y ) ) );
    F1 := FusionSystem( S, List( borel.gens, g -> FS_ComposeHoms( [ beta, g, betainv ] ) ), [], [] );
    # the conjugate of the complement borel.model is the complement of F1
    # (FS_ComplementData would compute a Hall subgroup of the conjugate of Aut_F(S))
    if Length( F1!.autSgens ) = Length( borel.gens ) then
        F1!.cpl := rec( sylow := true, gens := F1!.autSgens,
                        model := SubgroupNC( FS_AutHandle( S ).model, List( F1!.autSgens, FS_AutHandle( S ).to ) ) );
    fi;
    res := FS_BorelCompatibleCandidates( F1, A0, classcands[l], maxenough );
    theta := GroupHomomorphismByImagesNC( A0, P, FS_PcgsOf( A0 ), List( FS_PcgsOf( A0 ), x -> ImagesRepresentative( beta, x ) ) );
    return List( res, A -> FS_TransportCandidate( A, FS_AutHandle( A0 ), FS_AutHandle( P ), theta ) );
end );

#############################################################################
##
#F  FS_ProtoClassAction( <S>, <proto> )
##
##  The action of Aut(S), on the model M of Aut(S), on the S-classes of the
##  proto-essential subgroups (the members of proto.sreps, a union of
##  Aut(S)-classes): a homomorphism from M to the symmetric group on
##  [ 1 .. Length( proto.sreps ) ], computed once and kept in the handle of
##  S (fail if the classes are not permuted).  For a Borel subgroup B with
##  complement C to Inn(S), the B-classes of proto-essentials are then the
##  orbits of C, and the elements of C fixing the S-class of P a stabilizer,
##  where FS_BClassPosition and FS_AutBGenerators ran through all the
##  elements of C, with a conjugacy test in S for each: 98% of the time of
##  a Borel subgroup of order 128 of SmallGroup(6561,1395539), and growing
##  with |C|.  Used when |C| >= FS_Options.classActionBound.
##
InstallGlobalFunction( FS_ProtoClassAction, function( S, proto )
    local h, reps, invs, gens, perms, x, a, img, i, pos, n;
    h := FS_AutHandle( S );
    if IsBound( h.protoClassAct ) and IsIdenticalObj( h.protoClassAct.reps, proto.sreps ) then
        return h.protoClassAct.act;
    fi;
    reps := proto.sreps; n := Length( reps );
    invs := List( reps, P -> FS_SubgroupInvariants( S, P ) );
    gens := GeneratorsOfGroup( h.model );
    perms := [];
    for x in gens do
        a := h.from( x );
        img := [];
        for i in [ 1 .. n ] do
            pos := FS_ClassPosition( S, reps, invs, ImagesSet( a, reps[i] ) );
            if pos = fail then img := fail; break; fi;
            img[i] := pos[1];
        od;
        if img = fail or not IsDuplicateFreeList( img ) then
            h.protoClassAct := rec( reps := reps, act := fail );
            return fail;
        fi;
        Add( perms, PermList( img ) );
    od;
    h.protoClassAct := rec( reps := reps, act := GroupHomomorphismByImagesNC( h.model, SymmetricGroup( n ), gens, perms ) );
    return h.protoClassAct.act;
end );

#############################################################################
##
#F  FS_ComplementClassPerms( <F>, <act> )
##
##  The images under act (FS_ProtoClassAction) of the generators of the
##  model of the complement C of F (FS_ComplementData), kept with C.
##
InstallGlobalFunction( FS_ComplementClassPerms, function( F, act )
    local cpl;
    cpl := FS_ComplementData( F );
    if not IsBound( cpl.classPerms ) or not IsIdenticalObj( cpl.classPerms.act, act ) then
        cpl.classPerms := rec( act := act, perms := List( GeneratorsOfGroup( cpl.model ), x -> ImagesRepresentative( act, x ) ) );
    fi;
    return cpl.classPerms.perms;
end );

#############################################################################
##
#F  FS_FusionSystemsForBorel( <S>, <borel>, <proto>, <classcands>, <opts> )
##
InstallGlobalFunction( FS_FusionSystemsForBorel, function( S, borel, proto, classcands, opts )
    local p, F0, hS, cplGens, clact, cperms, bcl, nrmgens, Pess, Pinv, Plabel, Pidx, i, j, k, pos, P, cand, candsrc, candmax, order, changed, maxenough, N, hP, hQ, theta,
          A0, Nrm, nrmauts, perms, perm, a, img, Pi, subsets, D, results, Ess, lists, stabgens, alpha, sig, act,
          tuples, nt, idx, t, orbrep, uf, find, union, tup, imgtup, c, s, Aimg, F, essauts, r, kept, iso, t0, total, nsat,
          prod, ok, SdS, deferred, progress, bound, over, L, restr, X, auts, radix, actcache;
    p := PrimePGroup( S );
    hS := FS_AutHandle( S );
    FS_RealizeBorel( borel );
    F0 := FusionSystem( S, borel.gens, [], [] );
    # borel.model is a complement to Inn(S) in Aut_F(S): it is used as the
    # complement of F0 and of every system built below (FS_ComplementData
    # would compute a Hall subgroup of Aut_F(S) for each of them)
    F0!.cpl := FS_ComplementDataOfBorel( S, borel );
    if p >= 5 and Size( borel.model ) = 1 and opts.pPerfect then
        Info( InfoFusionSystems, 1, "Borel with Aut_F(S) = Inn(S) skipped (p >= 5, O^p(F) < F)" );
        return [];
    fi;
    # C-invariance is tested on the generators of the complement C (its
    # elements are formed only where they are needed)
    cplGens := FS_ComplementData( F0 ).gens;
    # B-classes of the proto-essential S-classes; for a large complement C
    # the orbits of C on the S-classes (FS_ProtoClassAction), bcl[i] being
    # the B-class of proto.sreps[i]
    Pess := []; Pinv := []; Plabel := []; Pidx := [];
    clact := fail; bcl := fail;
    if Size( FS_ComplementData( F0 ).model ) >= FS_Options.classActionBound then
        clact := FS_ProtoClassAction( S, proto );
    fi;
    if clact <> fail then
        cperms := Group( FS_ComplementClassPerms( F0, clact ), () );
        bcl := List( proto.sreps, P -> 0 );
    fi;
    for i in [ 1 .. Length( proto.sreps ) ] do
        P := proto.sreps[i];
        if bcl <> fail then
            if bcl[i] <> 0 then continue; fi;
            for k in Orbit( cperms, i ) do bcl[k] := Length( Pess ) + 1; od;
        elif FS_BClassPosition( F0, Pess, Pinv, P ) <> fail then
            continue;
        fi;
        Add( Pess, P ); Add( Pinv, FS_SubgroupInvariants( S, P ) ); Add( Plabel, proto.label[i] ); Add( Pidx, i );
    od;
    Info( InfoFusionSystems, 1, "Borel with |Out_F(S)| = ", Size( borel.model ), ": ", Length( Pess ),
          " B-classes of proto-essential subgroups of orders ", List( Pess, Size ) );
    if opts.pPerfect then
        SdS := FS_CommutatorWithAutomorphisms( S, Concatenation( FS_InnerAutGenerators( S ), borel.gens ) );
        if Size( ClosureGroup( SdS, Concatenation( List( Pess, GeneratorsOfGroup ) ) ) ) < Size( S ) then
            Info( InfoFusionSystems, 1, "  focal subgroup cannot be S: Borel skipped" );
            return [];
        fi;
    fi;
    # transport the class candidates to the B-class representatives
    cand := []; candsrc := []; candmax := [];
    for j in [ 1 .. Length( Pess ) ] do
        candsrc[j] := FS_TransportedCandidates( proto, classcands, Pidx[j] );
        cand[j] := fail; candmax[j] := fail;
    od;
    # Borel compatible candidates, iterated until stable (the set of live
    # proto-essentials determines the "maxenough" condition)
    changed := true;
    # the proto-essentials in increasing order of the number of candidates
    order := ShallowCopy( [ 1 .. Length( Pess ) ] );
    SortBy( order, j -> FS_CandCount( candsrc[j] ) );
    deferred := false; progress := true;
    while changed or ( deferred and progress ) do
        changed := false; deferred := false; progress := false;
        for j in order do
            if cand[j] <> fail and Length( cand[j] ) = 0 then continue; fi;
            # with O_p(F) = 1 a proto-essential which is normal in B cannot be
            # the only essential subgroup
            if opts.OpTriv and cand[j] = fail and IsNormal( S, Pess[j] )
               and ForAll( cplGens, c -> ImagesSet( c, Pess[j] ) = Pess[j] )
               and ForAll( [ 1 .. Length( Pess ) ], k -> k = j or ( cand[k] <> fail and Length( cand[k] ) = 0 ) ) then
                cand[j] := []; candmax[j] := fail;
                Info( InfoFusionSystems, 2, "  proto-essential of order ", Size( Pess[j] ), " skipped (normal, O_p(F) = 1)" );
                continue;
            fi;
            N := Normalizer( S, Pess[j] );
            maxenough := true;
            for k in [ 1 .. Length( Pess ) ] do
                if cand[k] <> fail and Length( cand[k] ) = 0 then continue; fi;
                if Size( Pess[k] ) < Size( N ) then continue; fi;
                for c in FS_ComplementElements( F0 ) do
                    if FS_IsConjugateInto( S, ImagesSet( c, N ), Pess[k] ) then maxenough := false; break; fi;
                od;
                if not maxenough then break; fi;
            od;
            if cand[j] <> fail and candmax[j] = maxenough then continue; fi;
            # closure data and N = N_S(P) inside another proto-essential P':
            # by the extension axiom N_{Aut_F(P)}(T) lies in the restriction
            # to P of N_{Aut_F(N)}(P).  If every such P' is N itself, then
            # Aut_F(N) is a candidate of P' or Aut_B(N), so wait for the
            # candidates of P' and pass them; otherwise (an overgroup larger
            # than N, through which Aut_F(N) can receive further
            # automorphisms, or a B-conjugate of N other than N) Aut_F(N) is
            # the automizer of N in the subsystem generated by Aut_F(S) and
            # the essential subgroups of order >= |N| (Alperin)
            bound := fail;
            if not maxenough and IsRecord( candsrc[j] ) and IsBound( candsrc[j].kind ) and candsrc[j].kind = "closures" then
                over := [];
                for k in [ 1 .. Length( Pess ) ] do
                    if k = j or ( cand[k] <> fail and Length( cand[k] ) = 0 ) then continue; fi;
                    if Size( Pess[k] ) < Size( N ) then continue; fi;
                    if ForAny( FS_ComplementElements( F0 ), c -> FS_IsConjugateInto( S, ImagesSet( c, N ), Pess[k] ) ) then Add( over, k ); fi;
                od;
                # (the overgroups are larger than P, so waiting cannot cycle; once
                # their candidates are known, those without candidates drop out)
                if ForAny( over, k -> cand[k] = fail ) then deferred := true; continue; fi;
                if ForAll( over, k -> Pess[k] = N ) then
                    bound := rec( kind := "overgroups", list := List( over, k -> rec( P := Pess[k], cands := cand[k] ) ) );
                else
                    # Aut_F(N) from the automizers of the essential subgroups of
                    # order >= |N| (FS_SubsystemRestrictions), else Aut_F(N) <= Aut(N)
                    L := Filtered( [ 1 .. Length( Pess ) ], k -> k <> j and Size( Pess[k] ) >= Size( N )
                                   and not ( cand[k] <> fail and Length( cand[k] ) = 0 ) );
                    if ForAny( L, k -> cand[k] = fail ) then deferred := true; continue; fi;
                    if not IsBound( FS_Diagnostics.normaliserBounds ) then FS_Diagnostics.normaliserBounds := 0; fi;
                    FS_Diagnostics.normaliserBounds := FS_Diagnostics.normaliserBounds + 1;
                    Info( InfoFusionSystems, 2, "  proto-essential of order ", Size( Pess[j] ), ": overgroups of orders ",
                          List( over, k -> Size( Pess[k] ) ), " of N_S(P) of order ", Size( N ), ", bound from the subsystems" );
                    restr := FS_SubsystemRestrictions( S, borel, Pess[j], N, Pess{ L }, cand{ L } );
                    if restr = fail then
                        bound := rec( kind := "normaliser", N := N );
                    else
                        bound := rec( kind := "restrictions", restr := restr );
                    fi;
                fi;
            fi;
            if bound = fail and IsRecord( candsrc[j] ) and IsBound( candsrc[j].kind ) and candsrc[j].kind = "closures" then
                cand[j] := FS_BorelCompatibleCandidatesAtRep( F0, borel, proto, classcands, Pidx[j], maxenough );
            else
                cand[j] := FS_BorelCompatibleCandidates( F0, Pess[j], candsrc[j], maxenough, bound );
            fi;
            candmax[j] := maxenough; progress := true;
            Info( InfoFusionSystems, 2, "  proto-essential of order ", Size( Pess[j] ), ": ", Length( cand[j] ),
                  " compatible automizer candidates (maxenough = ", maxenough, ")" );
            if Length( cand[j] ) = 0 then changed := true; fi;
        od;
    od;
    idx := Filtered( [ 1 .. Length( Pess ) ], j -> Length( cand[j] ) > 0 );
    if Length( idx ) = 0 then return []; fi;
    Pess := Pess{ idx }; Pinv := Pinv{ idx }; cand := cand{ idx };
    if opts.OpTriv and Length( Pess ) = 1 and IsNormal( S, Pess[1] ) and ForAll( cplGens, c -> ImagesSet( c, Pess[1] ) = Pess[1] ) then
        return [];
    fi;
    # necessary conditions on the classes which still have candidates
    # (the tests made for every candidate system below, applied once to all
    # candidates together): the focal subgroup of a system with essential
    # subgroups in these classes lies in < [S, Aut_F(S)], P_j >, and a
    # subgroup of the intersection of the cores of the P_j which is
    # invariant under Aut_F(S) and under all candidates of all classes is
    # normal in each of these systems
    if opts.pPerfect and Size( ClosureGroup( SdS, Concatenation( List( Pess, GeneratorsOfGroup ) ) ) ) < Size( S ) then
        Info( InfoFusionSystems, 1, "  focal subgroup cannot be S (classes with candidates): Borel skipped" );
        return [];
    fi;
    if opts.OpTriv then
        X := S;
        for P in Pess do X := Intersection( X, Core( S, P ) ); od;
        auts := Concatenation( FS_InnerAutGenerators( S ), borel.gens );
        X := FS_LargestInvariantSubgroup( X, auts );
        if Size( X ) > 1 then
            for j in [ 1 .. Length( Pess ) ] do
                hP := FS_AutHandle( Pess[j] );
                for A0 in cand[j] do Append( auts, List( GeneratorsOfGroup( A0 ), x -> FS_AsHom( hP.from( x ), Pess[j] ) ) ); od;
            od;
            X := FS_LargestInvariantSubgroup( X, auts );
        fi;
        if Size( X ) > 1 then
            Info( InfoFusionSystems, 1, "  a subgroup of order ", Size( X ), " is normal in every system with these candidates: Borel skipped" );
            return [];
        fi;
    fi;
    # the normalizer of Aut_F(S) in Aut(S) acts on the B-classes
    if IsPermGroup( hS.model ) and NrMovedPoints( hS.model ) > FS_Options.normalizerDegreeBound
       and not IsBound( F0!.cpl.normalizer ) then
        # In a permutation model of large degree the normalizer is expensive
        # (it did not finish in 15 minutes in degree 100 842).  It only
        # serves to treat the sets of B-classes and the assignments of
        # automizers up to symmetry, so it may be replaced by a subgroup;
        # here by Aut_F(S) itself: all sets and assignments are treated, and
        # isomorphic systems are removed at the end.
        nrmgens := [];
    else
        Nrm := FS_AutFSNormalizer( F0 );
        nrmgens := GeneratorsOfGroup( Nrm );
    fi;
    nrmauts := List( nrmgens, x -> FS_AsHom( hS.from( x ), S ) );
    perms := []; ok := true;
    for k in [ 1 .. Length( nrmauts ) ] do
        a := nrmauts[k];
        if bcl <> fail then sig := ImagesRepresentative( clact, nrmgens[k] ); fi;
        perm := [];
        for j in [ 1 .. Length( Pess ) ] do
            if bcl <> fail then
                # the B-class of a(Pess[j]), whose S-class is Pidx[ idx[j] ]^sig
                pos := Position( idx, bcl[ Pidx[ idx[j] ]^sig ] );
                if pos <> fail then pos := [ pos ]; fi;
            else
                pos := FS_BClassPosition( F0, Pess, Pinv, ImagesSet( a, Pess[j] ) );
            fi;
            if pos = fail then ok := false; break; fi;
            perm[j] := pos[1];
        od;
        if not ok then break; fi;
        Add( perms, PermList( perm ) );
    od;
    if not ok then perms := []; nrmauts := []; fi;
    Pi := Group( perms, () );
    # (1.2.11) the action of the i-th generator on the candidates of the B-class c
    # (actcache[i][c]) depends only on i and c, not on the set D of classes
    # below: it is computed once for all sets D containing c
    actcache := List( perms, x -> [] );
    subsets := Filtered( Combinations( [ 1 .. Length( Pess ) ] ), D -> Length( D ) > 0 );
    subsets := List( Orbits( Pi, subsets, OnSets ), o -> o[1] );
    SortBy( subsets, D -> -Length( D ) );
    results := [];
    total := 0; nsat := 0;
    for D in subsets do
        if opts.OpTriv and Length( D ) = 1 and IsNormal( S, Pess[ D[1] ] )
           and ForAll( cplGens, c -> ImagesSet( c, Pess[ D[1] ] ) = Pess[ D[1] ] ) then
            continue;
        fi;
        Ess := Pess{ D };
        lists := cand{ D };
        prod := Product( List( lists, Length ) );
        # the stabilizer of D acts on the tuples of candidates
        stabgens := [];
        if Length( perms ) > 0 then
            for i in [ 1 .. Length( perms ) ] do
                if OnSets( D, perms[i] ) = D then Add( stabgens, i ); fi;
            od;
            if Length( stabgens ) = 0 and Size( Pi ) > 1 then
                # use generators of the set stabilizer and express them as words? simpler: take elements of Stabilizer
                stabgens := [];
            fi;
        fi;
        tuples := Cartesian( List( lists, l -> [ 1 .. Length( l ) ] ) );
        if prod <= FS_Options.tupleBound and Length( stabgens ) > 0 then
            # precompute the action of each stabilizing generator on candidate indices
            act := [];
            for i in stabgens do
                alpha := nrmauts[i]; sig := perms[i];
                act[i] := [];
                for j in [ 1 .. Length( D ) ] do
                    P := Ess[j];
                    k := Position( D, D[j]^sig );
                    if not IsBound( actcache[i][ D[j] ] ) then
                        pos := FS_BClassPosition( F0, Pess, Pinv, ImagesSet( alpha, P ) );
                        c := pos[2]; s := pos[3];
                        theta := GroupHomomorphismByImagesNC( P, Ess[k], FS_PcgsOf( P ),
                                     List( FS_PcgsOf( P ), x -> ImagesRepresentative( c, ImagesRepresentative( alpha, x ) )^s ) );
                        hP := FS_AutHandle( P ); hQ := FS_AutHandle( Ess[k] );
                        actcache[i][ D[j] ] := List( lists[j], A -> Position( lists[k], FS_TransportCandidate( A, hP, hQ, theta ) ) );
                    fi;
                    act[i][j] := actcache[i][ D[j] ];
                    if fail in act[i][j] then ok := false; fi;
                od;
            od;
            if ok then
                # (1.2.11) tuples is the Cartesian product of the index ranges in
                # lexicographic order, so the position of a tuple is computed from
                # its entries (mixed radix) instead of being searched for in the
                # list, and the representatives are taken from the list formed once
                # (before, each image was located by a linear search and the
                # Cartesian product formed again for each representative: time
                # quadratic in prod)
                radix := List( [ 1 .. Length( D ) ], j -> Product( List( lists{ [ j + 1 .. Length( D ) ] }, Length ) ) );
                uf := [ 1 .. Length( tuples ) ];
                find := function( x ) while uf[x] <> x do uf[x] := uf[ uf[x] ]; x := uf[x]; od; return x; end;
                union := function( x, y ) x := find( x ); y := find( y ); if x <> y then uf[ Maximum( x, y ) ] := Minimum( x, y ); fi; end;
                for nt in [ 1 .. Length( tuples ) ] do
                    tup := tuples[ nt ];
                    for i in stabgens do
                        sig := perms[i];
                        imgtup := [];
                        for j in [ 1 .. Length( D ) ] do
                            k := Position( D, D[j]^sig );
                            imgtup[k] := act[i][j][ tup[j] ];
                        od;
                        union( nt, 1 + Sum( [ 1 .. Length( D ) ], j -> ( imgtup[j] - 1 ) * radix[j] ) );
                    od;
                od;
                tuples := tuples{ Filtered( [ 1 .. Length( tuples ) ], nt -> find( nt ) = nt ) };
            fi;
        fi;
        Info( InfoFusionSystems, 1, "  essentials of orders ", List( Ess, Size ), ": ", Length( tuples ),
              " automizer assignments (of ", prod, ")" );
        for tup in tuples do
            total := total + 1;
            essauts := List( [ 1 .. Length( D ) ], j -> List( GeneratorsOfGroup( lists[j][ tup[j] ] ),
                           x -> FS_AsHom( FS_AutHandle( Ess[j] ).from( x ), Ess[j] ) ) );
            F := FusionSystem( S, borel.gens, Ess, essauts );
            F!.cpl := F0!.cpl;
            if opts.pPerfect and not IsPPerfectFusionSystem( F ) then continue; fi;
            if opts.OpTriv and not IsOpFTrivial( F ) then continue; fi;
            r := FS_IsSaturatedWithReason( F );
            if r[1] then
                nsat := nsat + 1;
                SetIsSaturated( F, true );
                Add( results, F );
            else
                Info( InfoFusionSystems, 3, "    not saturated: ", r[2] );
            fi;
        od;
    od;
    Info( InfoFusionSystems, 1, "  ", total, " candidate systems tested, ", nsat, " saturated" );
    # remove isomorphic systems
    kept := [];
    for F in results do
        if ForAny( kept, G -> IsIsomorphicFusionSystems( F, G ) ) then continue; fi;
        Add( kept, F );
    od;
    Info( InfoFusionSystems, 1, "  ", Length( kept ), " isomorphism classes" );
    return kept;
end );

#############################################################################
##
#F  FS_AllFusionSystemsSetup( <S>[, <opts>] )
##
##  The first part of AllFusionSystems: the options, the proto-essential
##  subgroups, their automizer candidates and the Borel subgroups.  Returns
##  rec( systems := <list> ) if the answer is found before the Borel
##  subgroups are treated, otherwise rec( S, opts, proto, classcands, borels,
##  t0 ); AllFusionSystems then runs FS_FusionSystemsForBorel for each Borel
##  subgroup (a caller can do the same Borel subgroup by Borel subgroup, e.g.
##  with checkpoints, since the systems of different Borel subgroups are
##  never isomorphic).
##
InstallGlobalFunction( FS_AllFusionSystemsSetup, function( arg )
    local S, opts, p, h, proto, classcands, i, keep, borels, t0, x, copts;
    S := arg[1];
    opts := rec( OpTriv := true, pPerfect := true, OutFSOrders := fail, exhaustive := false );
    if Length( arg ) > 1 then
        for x in RecNames( arg[2] ) do opts.( x ) := arg[2].( x ); od;
    fi;
    if not IsPcGroup( S ) then
        Error( "<S> must be a pc group; use Image( IsomorphismPcGroup( S ) )" );
    fi;
    p := PrimePGroup( S );
    t0 := Runtime();
    borels := fail;
    if IsAbelian( S ) then
        if opts.OpTriv then return rec( systems := [] ); fi;
        borels := BorelSubgroups( S, opts.OutFSOrders );
        return rec( systems := List( borels, b -> FusionSystem( S, FS_RealizeBorel( b ).gens, [], [] ) ) );
    fi;
    # Parker-Semeraro Lemma 7.1: no saturated F with O_p(F) = 1 if |S:Z(S)| <= p^2 and |S| >= p^4
    if opts.OpTriv and Index( S, Center( S ) ) <= p^2 and Size( S ) >= p^4 then return rec( systems := [] ); fi;
    h := FS_AutHandle( S );
    # Diaz-Glesser-Mazza-Park, Corollary 6.2
    if opts.OpTriv and p >= 5 and IsPrimePowerInt( Size( h.model ) ) and PrimePGroup( h.model ) = p then
        return rec( systems := [] );
    fi;
    copts := rec( exhaustive := opts.exhaustive );
    if IsBound( opts.protoCandidates ) then copts.candidates := opts.protoCandidates; fi;
    if IsBound( opts.protoTest ) then copts.test := opts.protoTest; fi;
    proto := ProtoEssentialSubgroups( S, copts );
    Info( InfoFusionSystems, 1, Length( proto.autreps ), " Aut(S)-classes of proto-essential subgroups of orders ",
          List( proto.autreps, Size ), " (", Runtime() - t0, " ms)" );
    if Length( proto.sreps ) = 0 then
        if opts.OpTriv then return rec( systems := [] ); fi;
        borels := BorelSubgroups( S, opts.OutFSOrders );
        return rec( systems := List( borels, b -> FusionSystem( S, FS_RealizeBorel( b ).gens, [], [] ) ) );
    fi;
    if opts.OpTriv and FS_CharacteristicSubgroupTest( proto.sreps, S ) then
        Info( InfoFusionSystems, 1, "a characteristic subgroup lies in all proto-essentials: O_p(F) <> 1 always" );
        return rec( systems := [] );
    fi;
    if opts.pPerfect then
        x := ClosureGroup( FS_CommutatorWithAutomorphisms( S, GeneratorsOfGroup( h.group ) ),
                 Concatenation( List( proto.sreps, GeneratorsOfGroup ) ) );
        if Size( x ) < Size( S ) then
            Info( InfoFusionSystems, 1, "the proto-essentials and [S,Aut(S)] do not generate S: O^p(F) < F always" );
            return rec( systems := [] );
        fi;
    fi;
    # automizer candidates for the Aut(S)-class representatives
    classcands := [];
    copts := rec();
    if IsBound( opts.candidates ) then copts.candidates := opts.candidates; fi;
    for i in [ 1 .. Length( proto.autreps ) ] do
        classcands[i] := ProtoEssentialAutomizerCandidates( S, proto.autreps[i], copts );
        Info( InfoFusionSystems, 1, "proto-essential of order ", Size( proto.autreps[i] ), ": ",
              FS_CandCount( classcands[i] ), " classes of automizer candidates (", Runtime() - t0, " ms)" );
    od;
    keep := Filtered( [ 1 .. Length( proto.autreps ) ], i -> FS_CandCount( classcands[i] ) > 0 );
    if Length( keep ) = 0 then
        if opts.OpTriv then return rec( systems := [] ); fi;
        borels := BorelSubgroups( S, opts.OutFSOrders );
        return rec( systems := List( borels, b -> FusionSystem( S, FS_RealizeBorel( b ).gens, [], [] ) ) );
    fi;
    if Length( keep ) < Length( proto.autreps ) then
        i := Filtered( [ 1 .. Length( proto.sreps ) ], j -> proto.label[j] in keep );
        proto := rec( autreps := proto.autreps{ keep }, sreps := proto.sreps{ i },
                      label := List( proto.label{ i }, l -> Position( keep, l ) ), path := proto.path{ i } );
        classcands := classcands{ keep };
        if opts.OpTriv and FS_CharacteristicSubgroupTest( proto.sreps, S ) then return rec( systems := [] ); fi;
    fi;
    # opts.borelFilter( S, proto, classcands ) may return a function
    # ( S, Kbar ) -> true/false on the subgroups Kbar of Aut(S)/O_p(Aut(S)),
    # invariant under conjugation, which holds for the image of Out_F(S) for
    # every saturated F with the properties asked for (a necessary
    # condition derived from the automizer candidates); only the classes
    # passing it are lifted to Borel subgroups
    if IsBound( opts.borelFilter ) and opts.borelFilter <> fail then
        i := FS_Options.borelFilter;
        FS_Options.borelFilter := opts.borelFilter( S, proto, classcands );
        borels := BorelSubgroups( S, opts.OutFSOrders );
        FS_Options.borelFilter := i;
    else
        borels := BorelSubgroups( S, opts.OutFSOrders );
    fi;
    Info( InfoFusionSystems, 1, Length( borels ), " Borel subgroups, |Out_F(S)| in ", List( borels, b -> b.size ),
          " (", Runtime() - t0, " ms)" );
    return rec( S := S, opts := opts, proto := proto, classcands := classcands, borels := borels, t0 := t0 );
end );

#############################################################################
##
#F  AllFusionSystems( <S>[, <opts>] )
##
InstallGlobalFunction( AllFusionSystems, function( arg )
    local d, res, b;
    d := CallFuncList( FS_AllFusionSystemsSetup, arg );
    if IsBound( d.systems ) then return d.systems; fi;
    res := [];
    for b in d.borels do
        Append( res, FS_FusionSystemsForBorel( d.S, b, d.proto, d.classcands, d.opts ) );
        Info( InfoFusionSystems, 1, Length( res ), " fusion systems so far (", Runtime() - d.t0, " ms)" );
    od;
    if not d.opts.OpTriv then
        # the systems without essential subgroups
        Append( res, List( d.borels, b -> FusionSystem( d.S, b.gens, [], [] ) ) );
    fi;
    return res;
end );
