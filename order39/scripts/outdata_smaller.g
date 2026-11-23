#############################################################################
##
##  outdata_smaller.g   Out(P) through a smaller permutation representation of
##                      the model of Aut(P) (23 November 2026; read by
##                      scripts/stage2.g, on by default since 23 November 2026,
##                      05:00 UTC, FS39_USE_OUTDATA_SMALLER).
##
##  FS_OutData( P ) (package FusionSystems, lib/candidates.gi) forms Out(P) as
##  the image of NaturalHomomorphismByNormalSubgroup( model, Inn(P) ).  For the
##  candidate P of order 3^8 of pc2fibre.235 (rank 6, |Z(P)| = 3^5) the model is
##  a permutation group of degree 1692 and order 2^8 3^24 13, and this did not
##  finish in an hour.  The action on the orbits of Inn(P) has a kernel of order
##  3 |Inn(P)| (a class-preserving outer automorphism), so it is not enough;
##  but through SmallerDegreePermutationRepresentation( model ) (degree 652,
##  4 s) the natural homomorphism takes 58 s (Out(P) of degree 378).
##
##  The override below does this for permutation models of degree above
##  FS39_OUTDATA_DEGREE (default 1000) and returns the same record as the
##  package (q: model -> Mbar with kernel Inn(P), Mbar = Out(P)); q is the
##  homomorphism of the model given on its generators, with the kernel set.
##  Out(P) and q are the same up to the choice of the permutation
##  representation of Mbar, so the results of Stage 2 do not change.
##
if not IsBound( FS39_OUTDATA_DEGREE ) then FS39_OUTDATA_DEGREE := 1000; fi;
# (the package version is kept once, so that reading this file twice does not wrap the override in itself)
if not IsBound( FS39_OutDataPackage ) then FS39_OutDataPackage := FS_OutData; fi;
MakeReadWriteGlobal( "FS_OutData" );
FS_OutData := function( P )
    local h, iso, M2, q2, gens, q;
    h := FS_AutHandle( P );
    if IsBound( h.out ) then return h.out; fi;
    if IsPermGroup( h.model ) and NrMovedPoints( h.model ) > FS39_OUTDATA_DEGREE then
        iso := SmallerDegreePermutationRepresentation( h.model );
        M2 := Image( iso );
        if NrMovedPoints( M2 ) < NrMovedPoints( h.model ) then
            q2 := NaturalHomomorphismByNormalSubgroup( M2, Image( iso, h.inn ) );
            gens := GeneratorsOfGroup( h.model );
            q := GroupHomomorphismByImagesNC( h.model, Image( q2 ), gens, List( gens, g -> ImagesRepresentative( q2, ImagesRepresentative( iso, g ) ) ) );
            SetKernelOfMultiplicativeGeneralMapping( q, h.inn );
            h.out := rec( q := q, Mbar := Image( q2 ) );
            Info( InfoFusionSystems, 1, "outdata_smaller.g: Out(P) through a representation of degree ", NrMovedPoints( M2 ),
                  " instead of ", NrMovedPoints( h.model ), " (|Out(P)| = ", Size( h.out.Mbar ), ")" );
            return h.out;
        fi;
    fi;
    return FS39_OutDataPackage( P );
end;
MakeReadOnlyGlobal( "FS_OutData" );
