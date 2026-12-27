# Probe 3 of p9 parent 2187#6576 (13 December 2026): the split lemma (notes.md) against the package.  For the
# lines LNS of res9x_2187_6576.txt and each candidate E of order 3^7 left after Stage 1a and the prefilters:
# the conditions of the lemma (E' <= Z(E), |E'| = 9 elementary abelian, |E:Z(E)| = 3^4, |Z(E):E'| = 3), the
# anisotropy of the commutator pencil on V = E/Z(E), whether N_S(E)/Z(E) splits over E/Z(E), and (if PKG) the
# number of automizer candidates of the package for this class (as in Stage 2).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
PORD := 2187; PID := 6576;
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
if not IsBound( LNS ) then LNS := [ 1 ]; fi;
if not IsBound( PKG ) then PKG := true; fi;
PB_lines := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6576.txt" ) ), "\n" );
PB_Group := function( ln )
    local w, P;
    w := SplitString( PB_lines[ln], " " );
    P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
    return PcGroupCode( CodePcGroup( MakeS9( P ) ), 3^9 );
end;
# the conditions and the pencil: fail if a condition fails, else rec( aniso, split )
PB_Split := function( S, E )
    local Z, D, N, hom, V, pv, pd, xs, B, a, b, M, aniso, Q, q;
    Z := Centre( E ); D := DerivedSubgroup( E );
    if not IsSubset( Z, D ) or Size( D ) <> 9 or not IsElementaryAbelian( D ) or Index( E, Z ) <> 81 or Index( Z, D ) <> 3 then return fail; fi;
    hom := NaturalHomomorphismByNormalSubgroup( E, Z );
    V := Image( hom ); pv := Pcgs( V ); pd := Pcgs( D );
    xs := List( pv, v -> PreImagesRepresentative( hom, v ) );
    B := List( [ 1, 2 ], k -> List( xs, x -> List( xs, y -> ExponentsOfPcElement( pd, Comm( x, y ) )[k] ) ) * One( GF( 3 ) ) );
    aniso := ForAll( [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ], ab -> not IsZero( DeterminantMat( ab[1] * B[1] + ab[2] * B[2] ) ) );
    N := Normalizer( S, E );
    q := NaturalHomomorphismByNormalSubgroup( N, Z );
    Q := Image( q );
    return rec( aniso := aniso, split := Length( ComplementClassesRepresentatives( Q, Image( q, E ) ) ) > 0, T := IdGroup( N / E ) );
end;
for PB_ln in LNS do
    S := PB_Group( PB_ln );
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then Print( "# line ", PB_ln, ": Stage 1a ", cheap.status, "\n" ); continue; fi;
    PB_rej := false;
    for PB_f in [ FS39_Pattern32Filter, FS39_E34Filter, FS39_PClass2Filter ] do
        if PB_rej then break; fi;
        pf := PB_f( S, cheap );
        if pf <> fail then
            if pf.status = "reject" then PB_rej := true; else cheap := pf.cheap; fi;
        fi;
    od;
    if PB_rej then Print( "# line ", PB_ln, ": rejected by the prefilters\n" ); continue; fi;
    big := Filtered( cheap.cands, c -> Size( c.E ) = 2187 );
    t0 := Runtime();
    sp := List( big, c -> PB_Split( S, c.E ) );
    Print( "# line ", PB_ln, ": candidates left ", List( cheap.cands, c -> Size( c.E ) ), "; order 3^7: normal ", List( big, c -> IsNormal( S, c.E ) ),
           ", lemma data ", sp, " (", Runtime() - t0, " ms)\n" );
    if PKG and Length( big ) > 0 then
        t0 := Runtime();
        opts := rec( protoCandidates := List( cheap.cands, c -> c.E ), candidates := FS39_Stage2Candidates );
        Reset( GlobalMersenneTwister, FS39_SEED ); Reset( GlobalRandomSource, FS39_SEED );
        FS39_PECRecord := []; FS39_ProtoRecord := fail; FS39_ProtoRecords := [];
        d9 := FS_AllFusionSystemsSetup( S, opts );
        if IsBound( d9.systems ) then
            Print( "#   package: the setup gives the answer, ", Length( d9.systems ), " systems; PEC classes ", List( FS39_PECRecord, x -> Size( x.P ) ),
                   ", candidates ", List( FS39_PECRecord, x -> x.count ), " (", Runtime() - t0, " ms)\n" );
        else
            Print( "#   package: proto classes ", List( d9.proto.autreps, Size ), ", candidates ", List( d9.classcands, FS_CandCount ),
                   "; PEC classes ", List( FS39_PECRecord, x -> Size( x.P ) ), ", candidates ", List( FS39_PECRecord, x -> x.count ),
                   ", incomplete ", List( FS39_PECRecord, x -> x.incomplete ), ", ", Length( d9.borels ), " Borel subgroups (", Runtime() - t0, " ms)\n" );
        fi;
    fi;
od;
QUIT;
