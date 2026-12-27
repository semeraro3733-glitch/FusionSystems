#############################################################################
##
##  identify_automisers_hs.g   The automisers of E_2 = 3^6 in the two
##                             Henke-Shpectorov systems on Syl_3(PSp4(9))
##                             = 704128 (orders 80640 and 161280).
##
##  For M = Out_F(E_2) acting on E_2, D = 2.PSL_3(4) is the perfect residuum
##  and M/Z(D) = PSL_3(4).X with X <= Out(PSL_3(4)) = 2 x S_3.  The extension
##  is identified by comparing the element orders and class lengths of
##  M/Z(D) with the ATLAS character tables of PSL_3(4).2_1, .2_2, .2_3 and
##  .2^2 (CTblLib).  Output: ../data/automisers/identify_automisers_hs.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_ClassData := function( G )
    return Collected( List( ConjugacyClasses( G ), c -> [ Order( Representative( c ) ), Size( c ) ] ) );
end;

FS38_TableData := function( name )
    local t;
    t := CharacterTable( name );
    return Collected( List( [ 1 .. NrConjugacyClasses( t ) ], i -> [ OrdersClassRepresentatives( t )[i], SizesConjugacyClasses( t )[i] ] ) );
end;

FS38_RunHS := function()
    local out, Say, S, r, F, nsys, comps, i, E, c, auts, mats, M, D, Z, Q, hom, names, n, data;
    out := OutputTextFile( FS_Repo( "order38/data/automisers/identify_automisers_hs.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    names := [ "L3(4).2_1", "L3(4).2_2", "L3(4).2_3", "L3(4).2^2" ];
    data := List( names, FS38_TableData );
    S := SmallGroup( 6561, 704128 );
    r := FS38_Stage2( S, "704128", FS_Repo( "order38/logs/identify_automisers_hs_stage2.log" ), rec() );
    nsys := 0;
    for F in r.systems do
        nsys := nsys + 1;
        comps := [];
        for i in [ 1 .. Length( F!.ess ) ] do
            E := F!.ess[i];
            c := Set( FS_ComponentOf( F, FS_NodeOf( F, E )[1] ) );
            if c in comps then continue; fi;
            Add( comps, c );
            if not FS_IsGenuineEssentialNode( F, c[1] ) then continue; fi;
            if not ( Size( E ) = 729 and IsElementaryAbelian( E ) ) then continue; fi;
            auts := Concatenation( FS_AutSGenerators( F, E ), FS_AutFGenerators( F, E ) );
            mats := List( auts, a -> List( Pcgs( E ), b -> ExponentsOfPcElement( Pcgs( E ), Image( a, b ) ) * One( GF(3) ) ) );
            M := Group( mats );
            D := PerfectResiduum( M );
            if Size( D ) <> 40320 then continue; fi;
            Z := Center( D );
            hom := NaturalHomomorphismByNormalSubgroup( M, Z );
            Q := Image( hom );
            Say( "704128 F", nsys, ": |Out_F(E_2)| = ", Size( M ), ", D = ", StructureDescription( D ), ", |Z(D)| = ", Size( Z ),
                 ", Z(M) of order ", Size( Center( M ) ), ", C_M(D) of order ", Size( Centralizer( M, D ) ), "\n" );
            for n in [ 1 .. Length( names ) ] do
                if Sum( data[n], x -> x[1][2] * x[2] ) = Size( Q ) then
                    Say( "   M/Z(D) has the class data of ", names[n], ": ", FS38_ClassData( Q ) = data[n], "\n" );
                fi;
            od;
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;

FS38_RunHS();
QUIT;
