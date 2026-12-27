Q := SmallGroup(729, 425);
Print("exponent ", Exponent(Q), ", class ", NilpotencyClassOfGroup(Q), ", rank ", RankPGroup(Q), ", |Q'| ", Size(DerivedSubgroup(Q)), ", |Z(Q)| ", Size(Centre(Q)), ", |Phi| ", Size(FrattiniSubgroup(Q)), "\n");
A := AutomorphismGroup(Q);
Print("|Aut(Q)| = ", Size(A), " = ", Collected(Factors(Size(A))), "\n");
# abelian planes: 2-dim subspaces P of V = Q/Phi with [P, P] = 1
F := FrattiniSubgroup(Q);
hom := NaturalHomomorphismByNormalSubgroup(Q, F);
V := Image(hom);
pl := Filtered(List(ConjugacyClassesSubgroups(Q), Representative), x -> Size(x) = 81 and IsSubset(x, F));
Print("subgroups of order 81 containing Phi (up to conjugacy, normal anyway): ", Length(pl), "\n");
allpl := Filtered(NormalSubgroups(Q), x -> Size(x) = 81 and IsSubset(x, F));
Print("all planes: ", Length(allpl), ", abelian: ", Number(allpl, IsAbelian), "\n");
hyp := Filtered(NormalSubgroups(Q), x -> Size(x) = 243 and IsSubset(x, F));
Print("hyperplanes: ", Length(hyp), ", abelian: ", Number(hyp, IsAbelian), ", elementary abelian: ", Number(hyp, IsElementaryAbelian), "\n");
Print("centre equals Phi: ", Centre(Q) = F, "\n");
# commutator rank of elements: |[V, y]|
Print("sizes of [Q, y] for y outside Phi: ", Collected(List(Filtered(Elements(Q), y -> not y in F), y -> Size(CommutatorSubgroup(Q, Subgroup(Q, [y]))))), "\n");
QUIT;
