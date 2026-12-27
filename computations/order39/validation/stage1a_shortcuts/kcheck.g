# Step check of FS39_KERNEL_CM (24 November 2026): every call of FS39_CentralizingPart (in FS38_StabilityKernel and in
# the chain search of FS38_ExtraRadicalTest) is compared with the subgroup computed through the quotient of <C, D'>
# by D, as in reduce.g and radical_chains.g before.  Read after the settings, before ab_test.g.
FS39_KC := rec( calls := 0, same := 0, different := 0 );
FS39_CentralizingPartCM := FS39_CentralizingPart;
FS39_CentralizingPart := function( N, C, D, D2 )
    local r1, H, q, r0;
    r1 := FS39_CentralizingPartCM( N, C, D, D2 );
    H := ClosureGroup( C, D2 );
    q := NaturalHomomorphismByNormalSubgroup( H, D );
    r0 := Intersection( C, PreImage( q, Centralizer( Image( q, C ), Image( q, D2 ) ) ) );
    FS39_KC.calls := FS39_KC.calls + 1;
    if r0 = r1 then FS39_KC.same := FS39_KC.same + 1; else FS39_KC.different := FS39_KC.different + 1; Print( "#KC different: |C| = ", Size( C ), ", |D| = ", Size( D ), ", |D'| = ", Size( D2 ), "\n" ); fi;
    return r1;
end;
