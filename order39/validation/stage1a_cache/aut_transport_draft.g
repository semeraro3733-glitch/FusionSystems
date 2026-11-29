#############################################################################
##
##  aut_transport.g   (draft, 29 November 2026)  Item 4 of stage1a_cache.g: Aut(E) of a candidate
##                    taken from an earlier candidate with the same presentation.
##
##  Two candidates E (of S) and E' (of S') with the same key1 of item 2 have canonical pcgs c and c'
##  with the same code (CodePcgs), so c_i -> c'_i defines an isomorphism phi: E -> E', and
##  Aut(E') = phi^-1 Aut(E) phi.  When AutomorphismGroupPGroup( E ) is computed inside the wrapper,
##  the file keeps |Aut(E)|, glOrder, agOrder and, for each generator alpha in glAutos and agAutos,
##  the exponent vectors of alpha(c_i) with respect to c.  For E' with the same key1 it returns the
##  record with the same size and orders and the automorphisms c'_i -> phi(alpha(c_i)) (as
##  autpgrp builds its automorphisms: GroupHomomorphismByImagesNC on a pcgs, marked bijective).
##  These generate Aut(E'), so the tests that use the record (the order tests, the radical test
##  through the action on E'/Phi(E'), (R3') through FS38_IsCharUnderAut) give the same answers.
##
##  FS39_AUT_TRANSPORT := false switches it off; FS39_AT_VERIFY := true computes Aut(E') as well and
##  compares the size and the images in GL(E'/Phi(E')) (for the tests only).
##
if not IsBound( FS39_AUT_TRANSPORT ) then FS39_AUT_TRANSPORT := true; fi;
if not IsBound( FS39_AT_VERIFY ) then FS39_AT_VERIFY := false; fi;
FS39_AT_Store := rec();     # hash of key1 -> list of [ key1, data ]
FS39_AT_Counts := rec( stored := 0, transported := 0, verified := 0 );

# the data of the record a = AutomorphismGroupPGroup( E ) relative to the canonical pcgs c of E
FS39_AT_Data := function( a, c )
    local ims;
    ims := alpha -> List( c, x -> ExponentsOfPcElement( c, ImagesRepresentative( alpha, x ) ) );
    return rec( size := a.size, glOrder := a.glOrder, agOrder := a.agOrder,
                gl := List( a.glAutos, ims ), ag := List( a.agAutos, ims ) );
end;

# the record for the group E' with canonical pcgs c' from the data
FS39_AT_Record := function( E, c, d )
    local auto, L;
    auto := function( v )
        local f;
        f := GroupHomomorphismByImagesNC( E, E, AsList( c ), List( v, e -> PcElementByExponentsNC( c, e ) ) );
        SetIsBijective( f, true );
        return f;
    end;
    return rec( glAutos := List( d.gl, auto ), glOrder := d.glOrder, agAutos := List( d.ag, auto ), agOrder := d.agOrder,
                one := IdentityMapping( E ), group := E, size := d.size, transported := true );
end;

# the images in GL(E/Phi(E)) of the automorphisms of a record, as a matrix group
FS39_AT_Mats := function( E, a )
    local pcgsQ, one;
    pcgsQ := ModuloPcgs( E, FrattiniSubgroup( E ) );
    one := IdentityMat( Length( pcgsQ ), GF( 3 ) );
    return Group( List( Concatenation( a.glAutos, a.agAutos ), aut -> FS38_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( aut, g ) ) ), one );
end;

# (verification only) is c_i -> the elements with exponents v an automorphism of E?
FS39_AT_IsAuto := function( E, c, v )
    local f;
    f := GroupHomomorphismByImages( E, E, AsList( c ), List( v, e -> PcElementByExponentsNC( c, e ) ) );
    return f <> fail and Size( Image( f ) ) = Size( E );
end;

FS39_AT_MAX := 5000;        # entries kept; the store is emptied when it is full

# Aut(E) for the candidate E with canonical pcgs c and key1 (hash h1): from the store or computed
FS39_AT_Aut := function( E, c, key1, h1 )
    local d, a, b, e;
    if FS39_AUT_TRANSPORT and IsBound( FS39_AT_Store.( h1 ) ) then
        for e in FS39_AT_Store.( h1 ) do
            if e[1] = key1 then
                a := FS39_AT_Record( E, c, e[2] );
                FS39_AT_Counts.transported := FS39_AT_Counts.transported + 1;
                if FS39_AT_VERIFY then
                    b := FS39_EC_AutOrig( E );
                    if b.size <> a.size or FS39_AT_Mats( E, a ) <> FS39_AT_Mats( E, b )
                       or not ForAll( Concatenation( e[2].gl, e[2].ag ), v -> FS39_AT_IsAuto( E, c, v ) ) then
                        Error( "aut_transport.g: the transported automorphism group differs" );
                    fi;
                    FS39_AT_Counts.verified := FS39_AT_Counts.verified + 1;
                fi;
                return a;
            fi;
        od;
    fi;
    a := AutomorphismGroupPGroup( E );
    if FS39_AUT_TRANSPORT and not IsBound( a.deferred ) then
        if FS39_AT_Counts.stored mod FS39_AT_MAX = 0 then FS39_AT_Store := rec(); fi;
        d := FS39_AT_Data( a, c );
        if not IsBound( FS39_AT_Store.( h1 ) ) then FS39_AT_Store.( h1 ) := []; fi;
        Add( FS39_AT_Store.( h1 ), [ key1, d ] );
        FS39_AT_Counts.stored := FS39_AT_Counts.stored + 1;
    fi;
    return a;
end;
