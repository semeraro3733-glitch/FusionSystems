# make_flaglift_class.py (helper B, 25 December 2026): writes flaglift_class.g from scripts/flag_closures.g
#   python3 make_flaglift_class.py scripts/flag_closures.g scripts/flaglift_class.g
import sys, hashlib
t = open(sys.argv[1]).read()
sha = lambda s: hashlib.sha256(s.encode()).hexdigest()[:16]
assert sha(t) == '477af9e4e2ed0786', 'another version of flag_closures.g'
def rep(a, b):
    global t
    assert t.count(a) == 1, a
    t = t.replace(a, b)
rep('''FS39_FlagLift := function( G, R, psi, Kbars, t )
    local p,''', '''FS39_FlagLift := function( G, R, psi, Kbars, t )
    local lcls, p,''')
rep('''    Q := fail; cls := fail;
''', '''    Q := fail; cls := fail; lcls := fail;
''')
line = '''        if Index( R, C ) * Length( reps ) > FS_Options.liftDirectBound then Add( other, [ Kbar, ki ] ); continue; fi;
'''
rep(line, '''        if FS39_FLAG_CONJ and FS39_FLAG_CLASSROUTE and Index( R, C ) * Length( reps ) > FS39_FLAG_CONJ_MINCOSETS then
            # (|C| > FS39_FLAG_CONJ_MAXC here) through the class of t under R
            if lcls = fail then lcls := Size( R ) / Size( Centralizer( R, t ) ); fi;
            if lcls <= maxorb then
                if cls = fail or cls.big then cls := FS39_RClass( R, t ); fi;
                if Length( cls.orb ) <> lcls then Error( "FS39_FlagLift: the class of t under R has the wrong length" ); fi;
                for j in [ 1 .. Length( reps ) ] do
                    orb := [];
                    for m in cls.orb do y := m^aj[j]; if y in N then Add( orb, y ); fi; od;
                    orbs := Orbits( C, orb, OnPoints );
                    if IsBound( FS39_FLAG_DEBUG ) and FS39_FLAG_DEBUG then
                        Print( "#FLAG lift by the class: |C| = ", Size( C ), ", class of t under R: ", lcls, " elements, ",
                               Sum( orbs, Length ), " of the class of t_", j, " in N, ", Length( orbs ), " C-classes\\n" );
                    fi;
                    for o in orbs do
                        k := LookupDictionary( cls.dict, o[1]^( aj[j]^-1 ) );
                        u := cls.conj( k )^aj[j];
                        if reps[j]^u <> o[1] then Error( "FS39_FlagLift: wrong conjugating element (class)" ); fi;
                        K := ( ClosureGroup( Dt, o[1] )^( u^-1 ) )^( aj[j]^-1 );
                        if not t in K then Error( "FS39_FlagLift: t not in the lifted closure (class)" ); fi;
                        if FS_PPart( Size( K ), p ) = p and Size( NormalClosure( K, Group( t ) ) ) = Size( K ) then Add( res, K ); Add( origin, ki ); fi;
                    od;
                od;
                continue;
            fi;
        fi;
''' + line)
head = '''# flaglift_class.g (25 December 2026, helper B): FS39_FlagLift of scripts/flag_closures.g with a third way to find the
# complements, through the class of t under R = O_3(G).  To be read after scripts/stage2_wq.g.  Written by
# make_flaglift_class.py from scripts/flag_closures.g (sha256-16 477af9e4e2ed0786): the same text with one branch added.
# The branch is reached only where the text as it is would take the coset route with more than FS39_FLAG_CONJ_MINCOSETS
# cosets, that is where C = C_R(Dt) has more than FS39_FLAG_CONJ_MAXC elements, and only if the class of t under R has at
# most maxorb elements (the bound of the breadth-first searches); every other call runs as before.
# Reason: p3.21840, |R| = 3^21, |C| = 3^11: RightTransversal( R, C ) had not returned after 39 minutes.  The class of t
# under R has 729 elements.
#   The coset C r passes iff n = t_j^(r^-1) lies in N.  The element n depends only on the coset r C_R(t_j), it runs
# through the class of t_j under R, and c in C on the left of r replaces n by n^(c^-1).  So the C_R(t_j)-orbits of cosets
# that pass correspond to the C-classes of the elements of N in the class of t_j under R, which is the class of t under R
# moved by a_j (R is normal).  For a representative n = t_j^u, u in R, the complement is ( Dt <n> )^(u^-1), as in the
# lift by elements (whose C-orbits on n0 C that pass are the same): |R : C_R(t)| elements instead of |C|.
if not IsBound( FS39_FLAG_CLASSROUTE ) then FS39_FLAG_CLASSROUTE := true; fi;
# the class of t under R, breadth first, with a Schreier vector: t^(conj( k )) = orb[k] (as in the lift by elements)
FS39_RClass := function( R, t )
    local rgens, cls, i, k, y;
    rgens := GeneratorsOfGroup( R );
    cls := rec( orb := [ t ], parent := [ 0 ], gen := [ 0 ], dict := NewDictionary( t, true ), big := false );
    AddDictionary( cls.dict, t, 1 );
    i := 1;
    while i <= Length( cls.orb ) do
        for k in [ 1 .. Length( rgens ) ] do
            y := cls.orb[i]^rgens[k];
            if LookupDictionary( cls.dict, y ) = fail then
                Add( cls.orb, y ); Add( cls.parent, i ); Add( cls.gen, k ); AddDictionary( cls.dict, y, Length( cls.orb ) );
            fi;
        od;
        i := i + 1;
    od;
    cls.conj := function( k )
        local path, u, g;
        path := [];
        while k > 1 do Add( path, cls.gen[k] ); k := cls.parent[k]; od;
        u := One( R );
        for g in Reversed( path ) do u := u * rgens[g]; od;
        return u;
    end;
    return cls;
end;

'''
a = t.index('FS39_FlagLift := function( G, R, psi, Kbars, t )')
b = t.index('\nend;\n', a) + 6
new = head + t[a:b] + 'Print( "#CLASSROUTE flaglift_class.g read: FS39_FLAG_CLASSROUTE = ", FS39_FLAG_CLASSROUTE, "\\n" );\n'
open(sys.argv[2], 'w').write(new)
print('sha256-16 of', sys.argv[2], sha(new), len(new.encode()), 'bytes')
